// lib/core/data/repository.dart
// All feature writes: ONE drift transaction = local row (sync_state=pending)
// + outbox entry (SPEC §4 write path). Then the sync engine is kicked.
// Client-side checks here are UX only — the server re-validates everything.
import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import '../db/app_database.dart';
import '../logic/rules.dart';
import '../sync/sync_service.dart';

class UserFacingException implements Exception {
  final String message;
  UserFacingException(this.message);
  @override
  String toString() => message;
}

class LineItem {
  final String productId;
  final String name;
  final int qty;
  final double unitPrice;
  const LineItem(this.productId, this.name, this.qty, this.unitPrice);
  Map<String, dynamic> toJson() => {'product_id': productId, 'name': name, 'qty': qty, 'unit_price': unitPrice};
}

/// A picked file waiting to be attached. [existingId]/[remotePath] are set for
/// attachments that already belong to the row (edit mode).
class PendingFile {
  final String localPath;
  final String? existingId;
  final String? remotePath;
  const PendingFile(this.localPath, {this.existingId, this.remotePath});
}

class Repository {
  Repository(this.db, this.sync);
  final AppDatabase db;
  final SyncService sync;
  static const _uuid = Uuid();

  String _nowUtc() => DateTime.now().toUtc().toIso8601String();
  void _kick() => sync.kick(pull: false);

  Future<Map<String, dynamic>> _metaJson(String key) async {
    final row = await (db.select(db.syncMeta)..where((t) => t.key.equals(key))).getSingleOrNull();
    if (row == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(row.value) as Map);
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> profile() => _metaJson('profile');
  Future<Map<String, dynamic>> settings() => _metaJson('settings');
  Future<Map<String, dynamic>> salaryStructure() => _metaJson('salary_structure');

  Future<String> _me() async {
    final id = (await profile())['id'] as String?;
    if (id == null) throw UserFacingException('انتهت الجلسة. يرجى تسجيل الدخول مجدداً.');
    return id;
  }

  /// Copies a picked image into app storage and queues its upload.
  Future<Map<String, dynamic>> _queueFile(String me, String bucket, PendingFile f) async {
    if (f.existingId != null && f.remotePath != null) {
      return {'id': f.existingId, 'path': f.remotePath, 'local': f.localPath};
    }
    final id = _uuid.v4();
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/pending_uploads');
    await dir.create(recursive: true);
    final dest = '${dir.path}/$id.jpg';
    await File(f.localPath).copy(dest);
    final remote = '$me/$id.jpg';
    await db.into(db.fileQueue).insert(FileQueueCompanion.insert(
          id: id,
          localPath: dest,
          bucket: bucket,
          remotePath: remote,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ));
    return {'id': id, 'path': remote, 'local': dest};
  }

  // ---------------------------------------------------------------------------
  // ATTENDANCE
  // ---------------------------------------------------------------------------

  Future<AttendanceData?> openAttendance() => (db.select(db.attendance)
        ..where((t) => t.status.equals('open') & t.syncState.isNotValue('rejected'))
        ..orderBy([(t) => OrderingTerm.desc(t.inClientTime)])
        ..limit(1))
      .getSingleOrNull();

  Future<AttendanceData> signIn({
    required Supermarket supermarket,
    required Shift shift,
    required double? lat,
    required double? lng,
    required bool offline,
    required bool mocked,
    String? selfieLocalPath,
    bool checkShiftEligibility = false,
  }) async {
    final me = await _me();
    if (await openAttendance() != null) throw UserFacingException(errorMessageAr('ALREADY_OPEN'));
    final nowLocal = DateTime.now();
    if (checkShiftEligibility && !isShiftEligibleForSignIn(shift, nowLocal)) {
      throw UserFacingException('انتهت هذه الفترة أو يتبقى 30 دقيقة أو أقل على انتهائها، ولا يمكن تسجيل الحضور لها.');
    }
    final prof = await profile();
    final set = await settings();
    final grace = (prof['late_grace_min'] as num?)?.toInt() ?? int.tryParse('${set['late_grace_minutes'] ?? 15}') ?? 15;
    final lateMin = lateMinutes(nowLocal, shift);
    final id = _uuid.v4();

    await db.transaction(() async {
      String? selfiePath;
      if (selfieLocalPath != null) {
        selfiePath = (await _queueFile(me, 'selfies', PendingFile(selfieLocalPath)))['path'] as String;
      }
      await db.into(db.attendance).insert(AttendanceCompanion.insert(
            id: id,
            supermarketId: Value(supermarket.id),
            shiftIdx: Value(shift.idx),
            inClientTime: nowLocal.toUtc().toIso8601String(),
            inLat: Value(lat),
            inLng: Value(lng),
            inOffline: Value(offline),
            mocked: Value(mocked),
            late: Value(lateMin > grace),
            lateMinutes: Value(lateMin),
          ));
      await SyncService.enqueue(db, 'attendance', id, {
        'supermarket_id': supermarket.id,
        'shift_idx': shift.idx,
        'in_client_time': nowLocal.toUtc().toIso8601String(),
        'in_lat': lat,
        'in_lng': lng,
        'in_offline': offline,
        'mocked': mocked,
        'selfie_url': selfiePath,
      });
    });
    _kick();
    return (await (db.select(db.attendance)..where((t) => t.id.equals(id))).getSingle());
  }

  Future<void> signOut(AttendanceData open, {double? lat, double? lng}) async {
    final now = DateTime.now().toUtc();
    final inTime = DateTime.parse(open.inClientTime);
    await db.transaction(() async {
      await (db.update(db.attendance)..where((t) => t.id.equals(open.id))).write(AttendanceCompanion(
        outClientTime: Value(now.toIso8601String()),
        outLat: Value(lat),
        outLng: Value(lng),
        minutes: Value(now.difference(inTime).inMinutes),
        status: const Value('closed'),
        syncState: const Value('pending'),
        syncError: const Value(null),
      ));
      // full payload: if the sign-in was never pushed, the server does both
      await SyncService.enqueue(db, 'attendance', open.id, {
        'supermarket_id': open.supermarketId,
        'shift_idx': open.shiftIdx,
        'in_client_time': open.inClientTime,
        'in_lat': open.inLat,
        'in_lng': open.inLng,
        'in_offline': open.inOffline,
        'mocked': open.mocked,
        'out_client_time': now.toIso8601String(),
        'out_lat': lat,
        'out_lng': lng,
      });
    });
    _kick();
  }

  // ---------------------------------------------------------------------------
  // SALES REPORT
  // ---------------------------------------------------------------------------

  Future<void> saveSalesReport({
    String? existingId,
    required String supermarketId,
    required List<LineItem> items,
    required List<PendingFile> photos,
    String? notes,
  }) async {
    final me = await _me();
    final lines = items.where((i) => i.qty > 0).toList();
    if (lines.isEmpty) throw UserFacingException(errorMessageAr('NO_ITEMS'));
    if (photos.length > 5) throw UserFacingException('الحد الأقصى 5 صور للتقرير');
    final id = existingId ?? _uuid.v4();
    final total = lines.fold<double>(0, (s, i) => s + i.qty * i.unitPrice);
    final now = DateTime.now();
    final date = existingId != null
        ? (await (db.select(db.salesReports)..where((t) => t.id.equals(id))).getSingle()).reportDate
        : '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    await db.transaction(() async {
      final photoRows = <Map<String, dynamic>>[];
      for (final p in photos) {
        photoRows.add(await _queueFile(me, 'reports', p));
      }
      await db.into(db.salesReports).insertOnConflictUpdate(SalesReportsCompanion.insert(
            id: id,
            supermarketId: Value(supermarketId),
            reportDate: date,
            total: Value(total),
            notes: Value(notes),
            itemsJson: Value(jsonEncode(lines.map((e) => e.toJson()).toList())),
            photosJson: Value(jsonEncode(photoRows)),
            clientTime: now.toUtc().toIso8601String(),
            syncState: const Value('pending'),
            syncError: const Value(null),
          ));
      await SyncService.enqueue(db, 'sales_reports', id, {
        'supermarket_id': supermarketId,
        'report_date': date,
        'notes': notes,
        'client_time': now.toUtc().toIso8601String(),
        'items': [for (final i in lines) {'product_id': i.productId, 'qty': i.qty}],
        'photos': [for (final p in photoRows) {'id': p['id'], 'path': p['path']}],
      });
    });
    _kick();
  }

  // ---------------------------------------------------------------------------
  // PRODUCT REQUEST
  // ---------------------------------------------------------------------------

  Future<void> submitProductRequest({
    required bool formal,
    required String? supermarketId,
    required List<LineItem> items,
    String? notes,
    DateTime? neededBy,
    String? poNumber,
    String? contactName,
    String? contactPhone,
    List<PendingFile> attachments = const [],
  }) async {
    final me = await _me();
    final lines = items.where((i) => i.qty > 0).toList();
    if (formal) {
      if ((poNumber ?? '').trim().isEmpty ||
          (contactName ?? '').trim().isEmpty ||
          (contactPhone ?? '').trim().isEmpty ||
          supermarketId == null ||
          attachments.isEmpty) {
        throw UserFacingException(errorMessageAr('FORMAL_INCOMPLETE'));
      }
    } else if (lines.isEmpty && (notes ?? '').trim().isEmpty) {
      throw UserFacingException('حدد كمية لصنف واحد على الأقل أو اكتب الأصناف في الملاحظات');
    }
    final id = _uuid.v4();
    final now = DateTime.now().toUtc().toIso8601String();
    final needed = neededBy == null
        ? null
        : '${neededBy.year}-${neededBy.month.toString().padLeft(2, '0')}-${neededBy.day.toString().padLeft(2, '0')}';

    await db.transaction(() async {
      final att = <Map<String, dynamic>>[];
      for (final a in attachments) {
        att.add({...await _queueFile(me, 'orders', a), 'kind': 'image'});
      }
      await db.into(db.productRequests).insert(ProductRequestsCompanion.insert(
            id: id,
            supermarketId: Value(supermarketId),
            type: Value(formal ? 'formal_order' : 'normal'),
            priority: Value(formal ? 'high' : 'normal'),
            neededBy: Value(needed),
            notes: Value(notes),
            poNumber: Value(poNumber?.trim()),
            contactName: Value(contactName?.trim()),
            contactPhone: Value(contactPhone?.trim()),
            itemsJson: Value(jsonEncode(lines.map((e) => e.toJson()).toList())),
            attachmentsJson: Value(jsonEncode(att)),
            clientTime: now,
          ));
      await SyncService.enqueue(db, 'product_requests', id, {
        'type': formal ? 'formal_order' : 'normal',
        'supermarket_id': supermarketId,
        'needed_by': needed,
        'notes': notes,
        'po_number': poNumber?.trim(),
        'contact_name': contactName?.trim(),
        'contact_phone': contactPhone?.trim(),
        'client_time': now,
        'items': [for (final i in lines) {'product_id': i.productId, 'qty': i.qty}],
        'attachments': [for (final a in att) {'id': a['id'], 'path': a['path'], 'kind': 'image'}],
      });
    });
    _kick();
  }

  // ---------------------------------------------------------------------------
  // ADVANCE (سلفة)
  // ---------------------------------------------------------------------------

  /// Remaining advance allowed (UX mirror of the server rule).
  Future<double> advanceAvailable() async {
    final prof = await profile();
    final set = await settings();
    final sal = await salaryStructure();
    final outstanding = (await (db.select(db.advances)
              ..where((t) => t.status.isIn(['pending', 'approved', 'paid']) & t.syncState.isNotValue('rejected')))
            .get())
        .fold<double>(0, (s, a) => s + a.amount);
    return advanceAvailableRule(prof, set, sal, outstanding);
  }

  static double advanceAvailableRule(Map prof, Map set, Map sal, double outstanding) => computeAdvanceAvailable(
        advanceLimit: (prof['advance_limit'] as num?)?.toDouble(),
        basic: (sal['basic'] as num?)?.toDouble() ?? 0,
        maxPct: double.tryParse('${set['advance_max_pct'] ?? 50}') ?? 50,
        outstanding: outstanding,
      );

  Future<void> requestAdvance(double amount, String? reason) async {
    await _me();
    if (amount <= 0) throw UserFacingException(errorMessageAr('BAD_AMOUNT'));
    final prof = await profile();
    final minBal = (prof['min_bal_for_advance'] as num?)?.toDouble() ?? 0;
    final wallet = (prof['wallet_balance'] as num?)?.toDouble() ?? 0;
    if (minBal > 0 && wallet >= minBal) throw UserFacingException(errorMessageAr('BALANCE_SUFFICIENT'));
    if (amount > await advanceAvailable()) throw UserFacingException(errorMessageAr('OVER_LIMIT'));
    final set = await settings();
    final maxMonth = int.tryParse('${set['max_advances_month'] ?? 2}') ?? 2;
    final now = DateTime.now();
    final monthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final thisMonth = (await (db.select(db.advances)
              ..where((t) => t.status.isNotValue('rejected') & t.syncState.isNotValue('rejected')))
            .get())
        .where((a) => a.clientTime.isNotEmpty && DateTime.parse(a.clientTime).toLocal().toIso8601String().startsWith(monthPrefix))
        .length;
    if (thisMonth >= maxMonth) throw UserFacingException(errorMessageAr('MONTH_LIMIT'));

    final id = _uuid.v4();
    final t = _nowUtc();
    await db.transaction(() async {
      await db.into(db.advances).insert(AdvancesCompanion.insert(id: id, amount: amount, reason: Value(reason), clientTime: t));
      await SyncService.enqueue(db, 'advances', id, {'amount': amount, 'reason': reason, 'client_time': t});
    });
    _kick();
  }

  // ---------------------------------------------------------------------------
  // WALLET
  // ---------------------------------------------------------------------------

  Future<double> walletAvailable() async {
    final wallet = ((await profile())['wallet_balance'] as num?)?.toDouble() ?? 0;
    final pending = (await (db.select(db.payoutRequests)
              ..where((t) => t.status.equals('pending') & t.syncState.isNotValue('rejected')))
            .get())
        .fold<double>(0, (s, p) => s + p.amount);
    return wallet - pending;
  }

  Future<void> requestPayout({
    required String category,
    required String subChannel,
    required String recipientName,
    required String accountOrPhone,
    required double amount,
    String? notes,
  }) async {
    await _me();
    if (amount <= 0) throw UserFacingException(errorMessageAr('BAD_AMOUNT'));
    if (recipientName.trim().isEmpty || accountOrPhone.trim().isEmpty) {
      throw UserFacingException(errorMessageAr('MISSING_FIELDS'));
    }
    if (amount > await walletAvailable()) throw UserFacingException(errorMessageAr('INSUFFICIENT_BALANCE'));
    final id = _uuid.v4();
    final t = _nowUtc();
    await db.transaction(() async {
      await db.into(db.payoutRequests).insert(PayoutRequestsCompanion.insert(
            id: id,
            category: category,
            subChannel: subChannel,
            recipientName: recipientName.trim(),
            accountOrPhone: accountOrPhone.trim(),
            amount: amount,
            notes: Value(notes),
            clientTime: t,
          ));
      await SyncService.enqueue(db, 'payout_requests', id, {
        'category': category,
        'sub_channel': subChannel,
        'recipient_name': recipientName.trim(),
        'account_or_phone': accountOrPhone.trim(),
        'amount': amount,
        'notes': notes,
        'client_time': t,
      });
    });
    _kick();
  }

  Future<void> submitObjection({
    required String category,
    required String month,
    required String title,
    double? amount,
    required String reason,
    String? payrollId,
  }) async {
    await _me();
    if (title.trim().isEmpty || reason.trim().isEmpty) throw UserFacingException(errorMessageAr('MISSING_FIELDS'));
    final id = _uuid.v4();
    final t = _nowUtc();
    await db.transaction(() async {
      await db.into(db.objections).insert(ObjectionsCompanion.insert(
            id: id,
            category: category,
            month: month,
            title: title.trim(),
            amount: Value(amount),
            reason: reason.trim(),
            payrollId: Value(payrollId),
            clientTime: t,
          ));
      await SyncService.enqueue(db, 'financial_objections', id, {
        'category': category,
        'month': month,
        'title': title.trim(),
        'amount': amount,
        'reason': reason.trim(),
        'payroll_id': payrollId,
        'client_time': t,
      });
    });
    _kick();
  }

  Future<void> markNotificationRead(String id) async {
    await db.transaction(() async {
      await (db.update(db.notifications)..where((t) => t.id.equals(id))).write(const NotificationsCompanion(read: Value(true)));
      await SyncService.enqueue(db, 'notifications', id, {});
    });
    _kick();
  }

  /// Dismiss a rejected row (it never reached the server).
  Future<void> discardRejected(String table, String id) async {
    final t = db.allTables.firstWhere((x) => x.actualTableName == table);
    await db.customStatement('DELETE FROM $table WHERE id = ? AND sync_state = ?', [id, 'rejected']);
    db.markTablesUpdated({t});
  }

  // ---------------------------------------------------------------------------
  // SALARY ESTIMATE (SPEC §8, local)
  // ---------------------------------------------------------------------------

  Future<SalaryEstimate?> salaryEstimate() async {
    final sal = await salaryStructure();
    if (sal.isEmpty || sal['basic'] == null) return null;
    final now = DateTime.now();
    final monthPrefix = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    bool inMonth(String isoUtc) => isoUtc.isNotEmpty && DateTime.parse(isoUtc).toLocal().toIso8601String().startsWith(monthPrefix);

    final reports = await (db.select(db.salesReports)
          ..where((t) => t.status.isNotValue('rejected') & t.syncState.isNotValue('rejected') & t.reportDate.like('$monthPrefix%')))
        .get();
    final att = (await (db.select(db.attendance)..where((t) => t.syncState.isNotValue('rejected'))).get())
        .where((a) => inMonth(a.inClientTime))
        .toList();
    final closedDays = att
        .where((a) => a.status == 'closed')
        .map((a) => DateTime.parse(a.inClientTime).toLocal().toIso8601String().substring(0, 10))
        .toSet()
        .length;
    final paidAdv = (await (db.select(db.advances)..where((t) => t.status.equals('paid'))).get())
        .fold<double>(0, (s, a) => s + a.amount);
    final workingDays = (sal['working_days'] as num?)?.toInt() ?? 26;
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    // pro-rated during the month; equals payroll_generate on the last day
    final elapsed = (workingDays * now.day / daysInMonth).round().clamp(0, workingDays);

    return SalaryEstimate.compute(
      basic: (sal['basic'] as num?)?.toDouble() ?? 0,
      commissionRate: (sal['commission_rate'] as num?)?.toDouble() ?? 0,
      allowances: (sal['allowances'] as num?)?.toDouble() ?? 0,
      latePenalty: (sal['late_penalty'] as num?)?.toDouble() ?? 0,
      absencePerDay: (sal['absence_deduction_per_day'] as num?)?.toDouble() ?? 0,
      workingDays: elapsed,
      salesTotal: reports.fold<double>(0, (s, r) => s + r.total),
      attendedDays: closedDays,
      lateCount: att.where((a) => a.late).length,
      paidAdvances: paidAdv,
    );
  }
}
