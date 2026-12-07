// lib/core/sync/sync_service.dart
// Offline-first sync engine (SPEC §4):
//   * push: outbox -> RPC sync_push (batches of 20, mutex, exponential backoff)
//   * pull: master data (full, small) + per-table delta by updated_at (pages of 50)
//   * files: one upload at a time to Storage, retried, local file deleted after success
// The UI never calls the network directly; it only reads drift streams.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../db/app_database.dart';
import '../logic/rules.dart';

/// Server table -> local drift table name (for syncState updates).
const _localTableOf = {
  'attendance': 'attendance',
  'sales_reports': 'sales_reports',
  'product_requests': 'product_requests',
  'advances': 'advances',
  'payout_requests': 'payout_requests',
  'financial_objections': 'objections',
};

/// Server errors that are NOT final (retry later).
bool _isRetryable(String? code) => code == null || code.startsWith('SERVER_ERROR');

class SyncService {
  SyncService(this.db);
  final AppDatabase db;

  SupabaseClient get _sb => Supabase.instance.client;
  bool _pushing = false;
  bool _pulling = false;
  bool _uploading = false;
  Timer? _pushTimer;
  Timer? _pullTimer;
  StreamSubscription<List<ConnectivityResult>>? _connSub;
  bool online = true;

  /// Called when the server says this account is disabled / not a promoter.
  void Function(String code)? onAccountRejected;

  final _lastSync = StreamController<DateTime>.broadcast();
  Stream<DateTime> get lastSyncStream => _lastSync.stream;

  void start() {
    _pushTimer?.cancel();
    _pullTimer?.cancel();
    _pushTimer = Timer.periodic(const Duration(seconds: 60), (_) => kick(pull: false));
    _pullTimer = Timer.periodic(const Duration(minutes: 5), (_) => kick());
    _connSub?.cancel();
    _connSub = Connectivity().onConnectivityChanged.listen((r) {
      final wasOnline = online;
      online = !r.contains(ConnectivityResult.none) || r.isEmpty;
      if (online && !wasOnline) kick();
    });
    kick();
  }

  void stop() {
    _pushTimer?.cancel();
    _pullTimer?.cancel();
    _connSub?.cancel();
  }

  /// push -> pull -> files. Safe to call any time (each step has a mutex).
  Future<void> kick({bool pull = true}) async {
    if (!await _ensureSession()) return;
    await push();
    if (pull) await pullAll();
    unawaited(uploadFiles());
  }

  Future<bool> _ensureSession() async {
    try {
      final s = _sb.auth.currentSession;
      if (s == null) return false;
      if (s.isExpired) await _sb.auth.refreshSession();
      return _sb.auth.currentSession != null;
    } catch (_) {
      return false; // offline: keep local session, try later
    }
  }

  // ---------------------------------------------------------------------------
  // OUTBOX
  // ---------------------------------------------------------------------------

  /// Adds/replaces the outbox entry for row [id]. Must be called inside the
  /// same transaction as the local write (SPEC §4 write path).
  static Future<void> enqueue(AppDatabase db, String tbl, String id, Map<String, dynamic> payload) async {
    final existing = await (db.select(db.outbox)..where((t) => t.id.equals(id))).getSingleOrNull();
    final body = jsonEncode({...payload, 'id': id});
    if (existing == null) {
      await db.into(db.outbox).insert(OutboxCompanion.insert(
            id: id,
            tbl: tbl,
            payload: body,
            createdAt: DateTime.now().millisecondsSinceEpoch,
          ));
    } else {
      // coalesce: newest payload wins; a newer version invalidates an in-flight send
      await (db.update(db.outbox)..where((t) => t.id.equals(id))).write(OutboxCompanion(
        payload: Value(body),
        version: Value(existing.version + 1),
        status: const Value('pending'),
        attempts: const Value(0),
        nextTryAt: const Value(0),
      ));
    }
  }

  Future<void> push() async {
    if (_pushing) return;
    _pushing = true;
    try {
      // recover rows left in "sending" by a killed app
      await (db.update(db.outbox)..where((t) => t.status.equals('sending')))
          .write(const OutboxCompanion(status: Value('pending')));

      for (var round = 0; round < 10; round++) {
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        final rows = await (db.select(db.outbox)
              ..where((t) => t.status.equals('pending') & t.nextTryAt.isSmallerOrEqualValue(now))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
              ..limit(20))
            .get();
        if (rows.isEmpty) break;

        final sentVersion = {for (final r in rows) r.id: r.version};
        await (db.update(db.outbox)..where((t) => t.id.isIn(sentVersion.keys)))
            .write(const OutboxCompanion(status: Value('sending')));

        final sentAt = DateTime.now().toUtc().toIso8601String();
        final batch = [
          for (final r in rows)
            {
              'tbl': r.tbl,
              'op': r.op,
              'payload': {...(jsonDecode(r.payload) as Map<String, dynamic>), '_sent_at': sentAt},
            }
        ];

        List results;
        try {
          final res = await _sb.rpc('sync_push', params: {'batch': batch}).timeout(const Duration(seconds: 20));
          results = res is List ? res : const [];
        } on PostgrestException catch (e) {
          if (e.message == 'NOT_LINKED' || e.message == 'NOT_PROMOTER') {
            await _resetSending(rows, backoff: true);
            onAccountRejected?.call(e.message);
            return;
          }
          await _resetSending(rows, backoff: true, error: e.message);
          return;
        } catch (_) {
          await _resetSending(rows, backoff: true); // network: try later
          return;
        }

        final byId = {for (final r in rows) r.id: r};
        final answered = <String>{};
        for (final raw in results) {
          final res = Map<String, dynamic>.from(raw as Map);
          final id = res['id']?.toString();
          final row = byId[id];
          if (id == null || row == null) continue;
          answered.add(id);
          final ok = res['ok'] == true;
          final err = res['error']?.toString();
          if (ok || !_isRetryable(err)) {
            await db.transaction(() async {
              final deleted = await (db.delete(db.outbox)
                    ..where((t) => t.id.equals(id) & t.version.equals(sentVersion[id]!)))
                  .go();
              if (deleted == 0) {
                // edited while in flight: newer version will be sent next round
                await (db.update(db.outbox)..where((t) => t.id.equals(id)))
                    .write(const OutboxCompanion(status: Value('pending')));
                return;
              }
              await _setLocalState(row.tbl, id, ok ? 'synced' : 'rejected', ok ? null : err);
            });
          } else {
            await _backoff(row, err);
          }
        }
        // rows missing from the response: retry
        for (final r in rows.where((r) => !answered.contains(r.id))) {
          await _backoff(r, 'NO_RESULT');
        }
      }
    } finally {
      _pushing = false;
    }
  }

  Future<void> _resetSending(List<OutboxData> rows, {bool backoff = false, String? error}) async {
    for (final r in rows) {
      if (backoff) {
        await _backoff(r, error);
      } else {
        await (db.update(db.outbox)..where((t) => t.id.equals(r.id)))
            .write(const OutboxCompanion(status: Value('pending')));
      }
    }
  }

  Future<void> _backoff(OutboxData r, String? error) async {
    final attempts = r.attempts + 1;
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    await (db.update(db.outbox)..where((t) => t.id.equals(r.id))).write(OutboxCompanion(
      status: const Value('pending'),
      attempts: Value(attempts),
      nextTryAt: Value(now + backoffSeconds(attempts)),
      lastError: Value(error),
    ));
  }

  Future<void> _setLocalState(String tbl, String id, String state, String? error) async {
    final local = _localTableOf[tbl];
    if (local == null) return;
    final table = db.allTables.firstWhere((t) => t.actualTableName == local);
    await db.customUpdate(
      'UPDATE $local SET sync_state = ?, sync_error = ? WHERE id = ?',
      variables: [Variable.withString(state), Variable(error), Variable.withString(id)],
      updates: {table},
    );
  }

  // ---------------------------------------------------------------------------
  // PULL
  // ---------------------------------------------------------------------------

  Future<String?> _meta(String key) async =>
      (await (db.select(db.syncMeta)..where((t) => t.key.equals(key))).getSingleOrNull())?.value;

  Future<void> _setMeta(String key, String value) =>
      db.into(db.syncMeta).insertOnConflictUpdate(SyncMetaCompanion.insert(key: key, value: value));

  Future<Map<String, dynamic>?> _profile() async {
    final raw = await _meta('profile');
    return raw == null ? null : Map<String, dynamic>.from(jsonDecode(raw) as Map);
  }

  Future<void> pullAll() async {
    if (_pulling) return;
    _pulling = true;
    try {
      final me = (await _profile())?['id'] as String?;
      if (me == null) return;
      await _pullMaster(me);
      await _pullDelta('attendance', me, _mergeAttendance);
      await _pullDelta('sales_reports', me, _mergeReport,
          select: '*, sales_items(product_id, product_name, qty, unit_price), report_photos(id, url)');
      await _pullDelta('product_requests', me, _mergeRequest,
          select: '*, request_items(product_id, product_name, qty), request_attachments(id, url, kind)');
      await _pullDelta('advances', me, _mergeAdvance);
      await _pullDelta('payout_requests', me, _mergePayout);
      await _pullDelta('financial_objections', me, _mergeObjection);
      await _pullDelta('company_transfers', me, _mergeTransfer);
      await _pullDelta('payroll', me, _mergePayroll);
      await _pullDelta('notifications', me, _mergeNotification, ownerCol: 'user_id');
      final now = DateTime.now();
      await _setMeta('last_sync', now.toIso8601String());
      _lastSync.add(now);
    } catch (_) {
      // offline or transient: next kick will retry
    } finally {
      _pulling = false;
    }
  }

  Future<void> _pullMaster(String me) async {
    final prof = await _sb.from('profiles').select().eq('id', me).maybeSingle().timeout(const Duration(seconds: 15));
    if (prof == null || prof['active'] == false) {
      onAccountRejected?.call('NOT_LINKED');
      return;
    }
    await _setMeta('profile', jsonEncode(prof));

    final settings = await _sb.from('settings').select('key, value');
    await _setMeta('settings', jsonEncode({for (final s in settings) s['key']: s['value']}));

    final sal = await _sb.from('salary_structures').select().eq('promoter_id', me).maybeSingle();
    await _setMeta('salary_structure', jsonEncode(sal ?? {}));

    final sms = await _sb.from('supermarkets').select('id, name, chain, city, lat, lng, radius_m').eq('active', true);
    final asg = await _sb.from('assignments').select('supermarket_id, shift_start, shift_end').eq('promoter_id', me).eq('active', true);
    final assigned = {for (final a in asg) a['supermarket_id'] as String: a};
    await db.transaction(() async {
      await db.delete(db.supermarkets).go();
      for (final s in sms) {
        final a = assigned[s['id']];
        await db.into(db.supermarkets).insert(SupermarketsCompanion.insert(
              id: s['id'] as String,
              name: s['name'] as String,
              chain: Value(s['chain'] as String?),
              city: Value(s['city'] as String?),
              lat: (s['lat'] as num).toDouble(),
              lng: (s['lng'] as num).toDouble(),
              radiusM: Value((s['radius_m'] as num?)?.toInt() ?? 150),
              assigned: Value(a != null),
              shiftStart: Value(a?['shift_start'] as String?),
              shiftEnd: Value(a?['shift_end'] as String?),
            ));
      }
    });

    final prods = await _sb.from('products').select('id, name, sku, price, unit').eq('active', true).order('name');
    await db.transaction(() async {
      await db.delete(db.products).go();
      for (final p in prods) {
        await db.into(db.products).insert(ProductsCompanion.insert(
              id: p['id'] as String,
              name: p['name'] as String,
              sku: Value(p['sku'] as String?),
              price: Value((p['price'] as num?)?.toDouble() ?? 0),
              unit: Value(p['unit'] as String?),
            ));
      }
    });
  }

  /// Keyset-paginated delta pull: (updated_at, id) > last cursor, 50 per page.
  Future<void> _pullDelta(
    String table,
    String me,
    Future<void> Function(Map<String, dynamic>) merge, {
    String select = '*',
    String ownerCol = 'promoter_id',
  }) async {
    final key = 'pull:$table';
    for (var page = 0; page < 40; page++) {
      final cursor = await _meta(key);
      var q = _sb.from(table).select(select).eq(ownerCol, me);
      if (cursor != null) {
        final i = cursor.indexOf('|');
        final ts = cursor.substring(0, i), id = cursor.substring(i + 1);
        q = q.or('updated_at.gt."$ts",and(updated_at.eq."$ts",id.gt.$id)');
      }
      final rows = await q.order('updated_at').order('id').limit(50).timeout(const Duration(seconds: 15));
      if (rows.isEmpty) return;
      await db.transaction(() async {
        for (final r in rows) {
          await merge(Map<String, dynamic>.from(r));
        }
      });
      final last = rows.last;
      await _setMeta(key, '${last['updated_at']}|${last['id']}');
      if (rows.length < 50) return;
    }
  }

  /// Client wins while its own edit is still in the outbox (SPEC §4 conflicts).
  Future<bool> _hasPendingLocal(String id) async =>
      (await (db.select(db.outbox)..where((t) => t.id.equals(id))).getSingleOrNull()) != null;

  static double? _d(dynamic v) => v == null ? null : (v as num).toDouble();
  static String? _s(dynamic v) => v?.toString();

  Future<void> _mergeAttendance(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    await db.into(db.attendance).insertOnConflictUpdate(AttendanceCompanion.insert(
          id: r['id'],
          supermarketId: Value(_s(r['supermarket_id'])),
          shiftIdx: Value((r['shift_idx'] as num?)?.toInt() ?? 1),
          inClientTime: r['in_client_time'],
          inLat: Value(_d(r['in_lat'])),
          inLng: Value(_d(r['in_lng'])),
          inOffline: Value(r['in_offline'] == true),
          outClientTime: Value(_s(r['out_client_time'])),
          outLat: Value(_d(r['out_lat'])),
          outLng: Value(_d(r['out_lng'])),
          minutes: Value((r['minutes'] as num?)?.toInt()),
          status: Value(r['status'] ?? 'open'),
          late: Value(r['late'] == true),
          lateMinutes: Value((r['late_minutes'] as num?)?.toInt() ?? 0),
          flagged: Value(r['flagged'] == true),
          flagReason: Value(_s(r['flag_reason'])),
          syncState: const Value('synced'),
          syncError: const Value(null),
        ));
  }

  Future<void> _mergeReport(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    final existing = await (db.select(db.salesReports)..where((t) => t.id.equals(r['id']))).getSingleOrNull();
    // keep local file paths of photos that are still uploading
    final localPhotos = <String, dynamic>{
      for (final p in (jsonDecode(existing?.photosJson ?? '[]') as List)) (p as Map)['id']: p['local'],
    };
    final items = (r['sales_items'] as List? ?? const [])
        .map((i) => {'product_id': i['product_id'], 'name': i['product_name'], 'qty': i['qty'], 'unit_price': i['unit_price']})
        .toList();
    final photos = (r['report_photos'] as List? ?? const [])
        .map((p) => {'id': p['id'], 'path': p['url'], if (localPhotos[p['id']] != null) 'local': localPhotos[p['id']]})
        .toList();
    await db.into(db.salesReports).insertOnConflictUpdate(SalesReportsCompanion.insert(
          id: r['id'],
          supermarketId: Value(_s(r['supermarket_id'])),
          reportDate: r['report_date'],
          total: Value(_d(r['total']) ?? 0),
          notes: Value(_s(r['notes'])),
          status: Value(r['status'] ?? 'submitted'),
          reviewNote: Value(_s(r['review_note'])),
          itemsJson: Value(jsonEncode(items)),
          photosJson: Value(jsonEncode(photos)),
          clientTime: _s(r['client_time']) ?? _s(r['received_at']) ?? DateTime.now().toUtc().toIso8601String(),
          syncState: const Value('synced'),
          syncError: const Value(null),
        ));
  }

  Future<void> _mergeRequest(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    final existing = await (db.select(db.productRequests)..where((t) => t.id.equals(r['id']))).getSingleOrNull();
    final localAtt = <String, dynamic>{
      for (final p in (jsonDecode(existing?.attachmentsJson ?? '[]') as List)) (p as Map)['id']: p['local'],
    };
    final items = (r['request_items'] as List? ?? const [])
        .map((i) => {'product_id': i['product_id'], 'name': i['product_name'], 'qty': i['qty']})
        .toList();
    final att = (r['request_attachments'] as List? ?? const [])
        .map((p) => {'id': p['id'], 'path': p['url'], 'kind': p['kind'], if (localAtt[p['id']] != null) 'local': localAtt[p['id']]})
        .toList();
    await db.into(db.productRequests).insertOnConflictUpdate(ProductRequestsCompanion.insert(
          id: r['id'],
          supermarketId: Value(_s(r['supermarket_id'])),
          type: Value(r['type'] ?? 'normal'),
          priority: Value(r['priority'] ?? 'normal'),
          status: Value(r['status'] ?? 'new'),
          statusNote: Value(_s(r['status_note'])),
          neededBy: Value(_s(r['needed_by'])),
          notes: Value(_s(r['notes'])),
          poNumber: Value(_s(r['po_number'])),
          contactName: Value(_s(r['contact_name'])),
          contactPhone: Value(_s(r['contact_phone'])),
          itemsJson: Value(jsonEncode(items)),
          attachmentsJson: Value(jsonEncode(att)),
          clientTime: _s(r['client_time']) ?? _s(r['created_at']) ?? DateTime.now().toUtc().toIso8601String(),
          syncState: const Value('synced'),
          syncError: const Value(null),
        ));
  }

  Future<void> _mergeAdvance(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    await db.into(db.advances).insertOnConflictUpdate(AdvancesCompanion.insert(
          id: r['id'],
          amount: _d(r['amount']) ?? 0,
          reason: Value(_s(r['reason'])),
          status: Value(r['status'] ?? 'pending'),
          rejectReason: Value(_s(r['reject_reason'])),
          clientTime: _s(r['client_time']) ?? _s(r['created_at']) ?? '',
          syncState: const Value('synced'),
          syncError: const Value(null),
        ));
  }

  Future<void> _mergePayout(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    await db.into(db.payoutRequests).insertOnConflictUpdate(PayoutRequestsCompanion.insert(
          id: r['id'],
          category: r['category'] ?? '',
          subChannel: r['sub_channel'] ?? '',
          recipientName: r['recipient_name'] ?? '',
          accountOrPhone: r['account_or_phone'] ?? '',
          amount: _d(r['amount']) ?? 0,
          notes: Value(_s(r['notes'])),
          status: Value(r['status'] ?? 'pending'),
          referenceNo: Value(_s(r['reference_no'])),
          adminNotes: Value(_s(r['admin_notes'])),
          clientTime: _s(r['client_time']) ?? _s(r['created_at']) ?? '',
          syncState: const Value('synced'),
          syncError: const Value(null),
        ));
  }

  Future<void> _mergeObjection(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    await db.into(db.objections).insertOnConflictUpdate(ObjectionsCompanion.insert(
          id: r['id'],
          category: r['category'] ?? '',
          month: r['month'] ?? '',
          title: r['title'] ?? '',
          amount: Value(_d(r['amount'])),
          reason: r['reason'] ?? '',
          payrollId: Value(_s(r['payroll_id'])),
          status: Value(r['status'] ?? 'pending'),
          adminReply: Value(_s(r['admin_reply'])),
          clientTime: _s(r['client_time']) ?? _s(r['created_at']) ?? '',
          syncState: const Value('synced'),
          syncError: const Value(null),
        ));
  }

  Future<void> _mergeTransfer(Map<String, dynamic> r) =>
      db.into(db.companyTransfers).insertOnConflictUpdate(CompanyTransfersCompanion.insert(
            id: r['id'],
            title: r['title'] ?? '',
            type: r['type'] ?? 'company_transfer',
            method: r['method'] ?? '',
            amount: _d(r['amount']) ?? 0,
            referenceNo: Value(_s(r['reference_no'])),
            status: r['status'] ?? 'completed',
            createdAt: _s(r['created_at']) ?? '',
          ));

  Future<void> _mergePayroll(Map<String, dynamic> r) =>
      db.into(db.payrolls).insertOnConflictUpdate(PayrollsCompanion.insert(
            id: r['id'],
            month: r['month'],
            basic: Value(_d(r['basic'])),
            commission: Value(_d(r['commission'])),
            allowances: Value(_d(r['allowances'])),
            deductions: Value(_d(r['deductions'])),
            advancesDeducted: Value(_d(r['advances_deducted'])),
            net: Value(_d(r['net'])),
            status: r['status'] ?? 'approved',
            detailJson: Value(r['detail'] == null ? null : jsonEncode(r['detail'])),
          ));

  Future<void> _mergeNotification(Map<String, dynamic> r) async {
    if (await _hasPendingLocal(r['id'])) return;
    await db.into(db.notifications).insertOnConflictUpdate(NotificationsCompanion.insert(
          id: r['id'],
          title: Value(_s(r['title'])),
          body: Value(_s(r['body'])),
          ref: Value(_s(r['ref'])),
          read: Value(r['read'] == true),
          createdAt: _s(r['created_at']) ?? '',
        ));
  }

  // ---------------------------------------------------------------------------
  // FILES
  // ---------------------------------------------------------------------------

  Future<void> uploadFiles() async {
    if (_uploading) return;
    _uploading = true;
    try {
      while (true) {
        final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
        final f = await (db.select(db.fileQueue)
              ..where((t) => t.nextTryAt.isSmallerOrEqualValue(now))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
              ..limit(1))
            .getSingleOrNull();
        if (f == null) return;
        final file = File(f.localPath);
        if (!await file.exists()) {
          await (db.delete(db.fileQueue)..where((t) => t.id.equals(f.id))).go();
          continue;
        }
        try {
          await _sb.storage
              .from(f.bucket)
              .upload(f.remotePath, file, fileOptions: const FileOptions(upsert: true, contentType: 'image/jpeg'))
              .timeout(const Duration(seconds: 60));
          await (db.delete(db.fileQueue)..where((t) => t.id.equals(f.id))).go();
          try {
            await file.delete();
          } catch (_) {}
        } catch (_) {
          final attempts = f.attempts + 1;
          await (db.update(db.fileQueue)..where((t) => t.id.equals(f.id))).write(FileQueueCompanion(
            attempts: Value(attempts),
            nextTryAt: Value(now + backoffSeconds(attempts)),
          ));
          return; // probably offline: stop for now
        }
      }
    } finally {
      _uploading = false;
    }
  }
}
