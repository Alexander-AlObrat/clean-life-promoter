// lib/core/providers.dart
// Riverpod wiring. Every screen reads drift STREAMS so it updates instantly
// after a local write or a background pull — no network on screen build.
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth/auth_service.dart';
import 'data/repository.dart';
import 'db/app_database.dart';
import 'logic/rules.dart';
import 'sync/sync_service.dart';

final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError('overridden in main'));
final syncProvider = Provider<SyncService>((ref) => throw UnimplementedError('overridden in main'));
final authProvider = Provider<AuthService>((ref) => AuthService(ref.watch(databaseProvider)));
final repoProvider = Provider<Repository>((ref) => Repository(ref.watch(databaseProvider), ref.watch(syncProvider)));

Stream<Map<String, dynamic>> _metaJson(AppDatabase db, String key) =>
    (db.select(db.syncMeta)..where((t) => t.key.equals(key))).watchSingleOrNull().map((r) {
      if (r == null) return <String, dynamic>{};
      try {
        return Map<String, dynamic>.from(jsonDecode(r.value) as Map);
      } catch (_) {
        return <String, dynamic>{};
      }
    });

final profileProvider = StreamProvider<Map<String, dynamic>>((ref) => _metaJson(ref.watch(databaseProvider), 'profile'));
final settingsProvider = StreamProvider<Map<String, dynamic>>((ref) => _metaJson(ref.watch(databaseProvider), 'settings'));
final salaryStructureProvider =
    StreamProvider<Map<String, dynamic>>((ref) => _metaJson(ref.watch(databaseProvider), 'salary_structure'));

final shiftsProvider = Provider<List<Shift>>((ref) => Shift.listFrom(ref.watch(profileProvider).value?['shifts']));

final lastSyncProvider = StreamProvider<DateTime?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.syncMeta)..where((t) => t.key.equals('last_sync')))
      .watchSingleOrNull()
      .map((r) => r == null ? null : DateTime.tryParse(r.value));
});

final connectivityProvider = StreamProvider<bool>((ref) async* {
  final c = Connectivity();
  final first = await c.checkConnectivity();
  yield !first.contains(ConnectivityResult.none);
  yield* c.onConnectivityChanged.map((r) => !r.contains(ConnectivityResult.none));
});

/// Items waiting to reach the server (rows + files).
final pendingCountProvider = StreamProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  final cnt = db.outbox.id.count();
  final fcnt = db.fileQueue.id.count();
  final a = (db.selectOnly(db.outbox)..addColumns([cnt])).map((r) => r.read(cnt) ?? 0).watchSingle();
  final b = (db.selectOnly(db.fileQueue)..addColumns([fcnt])).map((r) => r.read(fcnt) ?? 0).watchSingle();
  return a.asyncExpand((x) => b.map((y) => x + y));
});

final assignedSupermarketsProvider = StreamProvider<List<Supermarket>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.supermarkets)
        ..where((t) => t.assigned.equals(true))
        ..orderBy([(t) => OrderingTerm.asc(t.name)]))
      .watch();
});

final allSupermarketsProvider = StreamProvider<Map<String, Supermarket>>((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.supermarkets).watch().map((l) => {for (final s in l) s.id: s});
});

final productsProvider = StreamProvider<List<Product>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.products)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();
});

final openAttendanceProvider = StreamProvider<AttendanceData?>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.attendance)
        ..where((t) => t.status.equals('open') & t.syncState.isNotValue('rejected'))
        ..orderBy([(t) => OrderingTerm.desc(t.inClientTime)])
        ..limit(1))
      .watchSingleOrNull();
});

/// Lists are paginated: the family argument is the page limit (30, 60, ...).
final attendanceProvider = StreamProvider.family<List<AttendanceData>, int>((ref, limit) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.attendance)
        ..orderBy([(t) => OrderingTerm.desc(t.inClientTime)])
        ..limit(limit))
      .watch();
});

final reportsProvider = StreamProvider.family<List<SalesReport>, int>((ref, limit) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.salesReports)
        ..orderBy([(t) => OrderingTerm.desc(t.reportDate), (t) => OrderingTerm.desc(t.clientTime)])
        ..limit(limit))
      .watch();
});

final requestsProvider = StreamProvider.family<List<ProductRequest>, int>((ref, limit) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.productRequests)
        ..orderBy([(t) => OrderingTerm.desc(t.clientTime)])
        ..limit(limit))
      .watch();
});

final advancesProvider = StreamProvider<List<Advance>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.advances)
        ..orderBy([(t) => OrderingTerm.desc(t.clientTime)])
        ..limit(60))
      .watch();
});

final payoutsProvider = StreamProvider<List<PayoutRequest>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.payoutRequests)..orderBy([(t) => OrderingTerm.desc(t.clientTime)])).watch();
});

final transfersProvider = StreamProvider<List<CompanyTransfer>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.companyTransfers)..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
});

final objectionsProvider = StreamProvider<List<Objection>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.objections)..orderBy([(t) => OrderingTerm.desc(t.clientTime)])).watch();
});

final payrollsProvider = StreamProvider<List<Payroll>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.payrolls)..orderBy([(t) => OrderingTerm.desc(t.month)])).watch();
});

final notificationsProvider = StreamProvider<List<Notification>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.notifications)
        ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
        ..limit(100))
      .watch();
});

final unreadCountProvider = Provider<int>(
    (ref) => ref.watch(notificationsProvider).value?.where((n) => !n.read).length ?? 0);

/// Wallet balance minus pending payout requests.
final walletAvailableProvider = Provider<double>((ref) {
  final wallet = (ref.watch(profileProvider).value?['wallet_balance'] as num?)?.toDouble() ?? 0;
  final pending = ref
          .watch(payoutsProvider)
          .value
          ?.where((p) => p.status == 'pending' && p.syncState != 'rejected')
          .fold<double>(0, (s, p) => s + p.amount) ??
      0;
  return wallet - pending;
});

final advanceAvailableProvider = Provider<double>((ref) {
  final outstanding = ref
          .watch(advancesProvider)
          .value
          ?.where((a) => ['pending', 'approved', 'paid'].contains(a.status) && a.syncState != 'rejected')
          .fold<double>(0, (s, a) => s + a.amount) ??
      0;
  return Repository.advanceAvailableRule(
    ref.watch(profileProvider).value ?? const {},
    ref.watch(settingsProvider).value ?? const {},
    ref.watch(salaryStructureProvider).value ?? const {},
    outstanding,
  );
});
