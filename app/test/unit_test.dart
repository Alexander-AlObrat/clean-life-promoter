// Unit tests for the real app code (SPEC T14): geofence math, sync backoff,
// salary formula, shifts/lateness, advance limit, outbox idempotency and the
// offline write path.
import 'dart:convert';
import 'package:app/core/data/repository.dart';
import 'package:app/core/db/app_database.dart';
import 'package:app/core/logic/rules.dart';
import 'package:app/core/sync/sync_service.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

Future<void> seedProfile(AppDatabase db, {Map<String, dynamic> extra = const {}}) async {
  await db.into(db.syncMeta).insert(SyncMetaCompanion.insert(
        key: 'profile',
        value: jsonEncode({
          'id': 'p-1',
          'full_name': 'مروج',
          'shifts': [
            {'idx': 1, 'name': 'الأولى', 'start': '09:00', 'end': '13:00'},
            {'idx': 2, 'name': 'الثانية', 'start': '16:00', 'end': '21:00'},
          ],
          'late_grace_min': 15,
          'wallet_balance': 100000,
          ...extra,
        }),
      ));
  await db.into(db.syncMeta).insert(SyncMetaCompanion.insert(
        key: 'settings',
        value: jsonEncode({'advance_max_pct': '50', 'max_advances_month': '2', 'late_grace_minutes': '15'}),
      ));
  await db.into(db.syncMeta).insert(SyncMetaCompanion.insert(
        key: 'salary_structure',
        value: jsonEncode({'basic': 150000, 'commission_rate': 0.05, 'working_days': 26}),
      ));
}

const store = Supermarket(
  id: 'sm-1',
  name: 'بن داود',
  lat: 15.3265,
  lng: 44.1852,
  radiusM: 150,
  assigned: true,
);

void main() {
  group('rules', () {
    test('haversine: ~100 m apart is inside a 150 m geofence', () {
      final d = haversineMeters(15.3265, 44.1852, 15.3274, 44.1852);
      expect(d, inInclusiveRange(95, 105));
      expect(haversineMeters(15.3265, 44.1852, 15.3265, 44.1852), 0);
    });

    test('backoff: 2^n * 5 s capped at 15 min', () {
      expect(backoffSeconds(1), 10);
      expect(backoffSeconds(3), 40);
      expect(backoffSeconds(10), 900);
      expect(backoffSeconds(30), 900);
    });

    test('salary formula matches the SQL payroll_generate test case', () {
      // same structure/inputs style as supabase/tests/test_setup.py (payroll_generate):
      // 1 attended day of 26, 4 late, sales 3500, paid advance 30000
      final e = SalaryEstimate.compute(
        basic: 150000,
        commissionRate: 0.05,
        allowances: 25000,
        latePenalty: 2500,
        absencePerDay: 5000,
        workingDays: 26,
        salesTotal: 3500,
        attendedDays: 1,
        lateCount: 4,
        paidAdvances: 30000,
      );
      expect(e.commission, 175);
      expect(e.absentDays, 25);
      expect(e.totalDeductions, 135000);
      // 150000 + 175 + 25000 - (25*5000 + 4*2500) - 30000
      expect(e.net, closeTo(10175, 0.01));
    });

    test('absent days never negative', () {
      final e = SalaryEstimate.compute(
          basic: 1000, commissionRate: 0, allowances: 0, latePenalty: 0, absencePerDay: 10,
          workingDays: 20, salesTotal: 0, attendedDays: 25, lateCount: 0, paidAdvances: 0);
      expect(e.absentDays, 0);
      expect(e.net, 1000);
    });

    test('shifts parse from profile json, sorted, with fallback', () {
      final s = Shift.listFrom([
        {'idx': 2, 'name': 'ب', 'start': '16:00', 'end': '21:00'},
        {'idx': 1, 'name': 'أ', 'start': '9:0', 'end': '13:00'},
      ]);
      expect(s.map((e) => e.idx), [1, 2]);
      expect(s.first.start, '09:00');
      expect(Shift.listFrom(null).single.idx, 1);
      expect(Shift.listFrom('garbage').single.name, 'فترة كاملة');
    });

    test('lateness uses shift start and grace', () {
      const sh = Shift(1, 'x', '09:00', '17:00');
      expect(lateMinutes(DateTime(2026, 1, 1, 8, 50), sh), 0);
      expect(lateMinutes(DateTime(2026, 1, 1, 9, 20), sh), 20);
      expect(isLate(DateTime(2026, 1, 1, 9, 10), sh, 15), isFalse);
      expect(isLate(DateTime(2026, 1, 1, 9, 16), sh, 15), isTrue);
      // signing in at 08:00 for a 16:00 shift is not "late"
      expect(lateMinutes(DateTime(2026, 1, 1, 23, 0), const Shift(2, 'y', '06:00', '10:00')), 0);
    });

    test('suggestShift picks the running / next shift', () {
      final shifts = Shift.listFrom([
        {'idx': 1, 'start': '09:00', 'end': '13:00'},
        {'idx': 2, 'start': '16:00', 'end': '21:00'},
      ]);
      expect(suggestShift(shifts, DateTime(2026, 1, 1, 10)).idx, 1);
      expect(suggestShift(shifts, DateTime(2026, 1, 1, 14)).idx, 2);
      expect(suggestShift(shifts, DateTime(2026, 1, 1, 15, 30)).idx, 2);
      expect(suggestShift(shifts, DateTime(2026, 1, 1, 23)).idx, 2);
    });

    test('shift eligibility: blocked if <= 30 min remain or already ended', () {
      const sh = Shift(1, 'صباحية', '09:00', '12:00');
      expect(isShiftEligibleForSignIn(sh, DateTime(2026, 1, 1, 9, 0)), isTrue);
      expect(isShiftEligibleForSignIn(sh, DateTime(2026, 1, 1, 11, 29)), isTrue);
      expect(isShiftEligibleForSignIn(sh, DateTime(2026, 1, 1, 11, 30)), isFalse);
      expect(isShiftEligibleForSignIn(sh, DateTime(2026, 1, 1, 11, 45)), isFalse);
      expect(isShiftEligibleForSignIn(sh, DateTime(2026, 1, 1, 12, 0)), isFalse);
      expect(isShiftEligibleForSignIn(sh, DateTime(2026, 1, 1, 15, 0)), isFalse);
    });

    test('advance available: manager limit or % of basic, minus outstanding', () {
      expect(computeAdvanceAvailable(advanceLimit: null, basic: 150000, maxPct: 50, outstanding: 30000), 45000);
      expect(computeAdvanceAvailable(advanceLimit: 80000, basic: 150000, maxPct: 50, outstanding: 0), 80000);
      expect(computeAdvanceAvailable(advanceLimit: 10000, basic: 0, maxPct: 50, outstanding: 20000), 0);
    });

    test('every server error code has an Arabic message', () {
      for (final c in ['ALREADY_OPEN', 'OUT_OF_RANGE', 'OVER_LIMIT', 'MONTH_LIMIT', 'FORMAL_INCOMPLETE', 'INSUFFICIENT_BALANCE', 'LOCKED']) {
        expect(errorMessageAr(c), isNot(c));
      }
      expect(errorMessageAr('SERVER_ERROR: boom'), contains('boom'));
    });
  });

  group('outbox', () {
    test('enqueue is idempotent per row and coalesces edits (version bump)', () async {
      final db = memoryDb();
      await SyncService.enqueue(db, 'attendance', 'a1', {'in_client_time': 't1'});
      await SyncService.enqueue(db, 'attendance', 'a1', {'in_client_time': 't1', 'out_client_time': 't2'});
      final rows = await db.select(db.outbox).get();
      expect(rows, hasLength(1));
      expect(rows.single.version, 2);
      final p = jsonDecode(rows.single.payload) as Map;
      expect(p['id'], 'a1');
      expect(p['out_client_time'], 't2');
      await db.close();
    });

    test('edit while sending resets status to pending', () async {
      final db = memoryDb();
      await SyncService.enqueue(db, 'advances', 'x', {'amount': 1});
      await (db.update(db.outbox)..where((t) => t.id.equals('x'))).write(const OutboxCompanion(status: Value('sending')));
      await SyncService.enqueue(db, 'advances', 'x', {'amount': 2});
      final r = await db.select(db.outbox).getSingle();
      expect(r.status, 'pending');
      expect(r.attempts, 0);
      await db.close();
    });
  });

  group('offline write path', () {
    late AppDatabase db;
    late Repository repo;

    setUp(() async {
      db = memoryDb();
      await seedProfile(db);
      repo = Repository(db, SyncService(db)); // no Supabase: kick() is a no-op
    });
    tearDown(() => db.close());

    test('sign-in writes local row + outbox in one go; second sign-in is blocked', () async {
      final shift = Shift.listFrom((await repo.profile())['shifts']).first;
      final row = await repo.signIn(supermarket: store, shift: shift, lat: 15.3265, lng: 44.1852, offline: true, mocked: false);
      expect(row.status, 'open');
      expect(row.syncState, 'pending');
      final ob = await db.select(db.outbox).getSingle();
      expect(ob.tbl, 'attendance');
      expect(jsonDecode(ob.payload)['in_offline'], true);

      expect(
        () => repo.signIn(supermarket: store, shift: shift, lat: 0, lng: 0, offline: true, mocked: false),
        throwsA(isA<UserFacingException>()),
      );
      expect(await db.select(db.attendance).get(), hasLength(1));
    });

    test('sign-out offline coalesces into ONE outbox payload with in + out', () async {
      final shift = Shift.listFrom(null).first;
      final row = await repo.signIn(supermarket: store, shift: shift, lat: 1, lng: 2, offline: true, mocked: false);
      await repo.signOut(row, lat: 1, lng: 2);
      final ob = await db.select(db.outbox).get();
      expect(ob, hasLength(1));
      final p = jsonDecode(ob.single.payload) as Map;
      expect(p['in_client_time'], row.inClientTime);
      expect(p['out_client_time'], isNotNull);
      expect((await db.select(db.attendance).getSingle()).status, 'closed');
      expect(await repo.openAttendance(), isNull);
    });

    test('sales report: total from items, zero-qty lines dropped, items embedded in payload', () async {
      await repo.saveSalesReport(
        supermarketId: 'sm-1',
        items: const [LineItem('p1', 'a', 2, 3500), LineItem('p2', 'b', 0, 100)],
        photos: const [],
      );
      final r = await db.select(db.salesReports).getSingle();
      expect(r.total, 7000);
      final p = jsonDecode((await db.select(db.outbox).getSingle()).payload) as Map;
      expect(p['items'], [
        {'product_id': 'p1', 'qty': 2}
      ]);
      expect(() => repo.saveSalesReport(supermarketId: 'sm-1', items: const [], photos: const []),
          throwsA(isA<UserFacingException>()));
    });

    test('formal order requires PO, contact, store and attachment (UI check)', () async {
      expect(
        () => repo.submitProductRequest(formal: true, supermarketId: 'sm-1', items: const [], poNumber: 'PO1', contactName: 'a', contactPhone: '1'),
        throwsA(isA<UserFacingException>()),
      );
    });

    test('advance limit and monthly count are pre-checked locally', () async {
      expect(await repo.advanceAvailable(), 75000); // 50% of 150000
      expect(() => repo.requestAdvance(80000, null), throwsA(isA<UserFacingException>()));
      await repo.requestAdvance(1000, null);
      await repo.requestAdvance(1000, null);
      expect(() => repo.requestAdvance(1000, null), throwsA(isA<UserFacingException>())); // MONTH_LIMIT
      expect(await repo.advanceAvailable(), 73000);
    });

    test('payout cannot exceed wallet minus pending payouts', () async {
      await repo.requestPayout(category: 'c', subChannel: 's', recipientName: 'n', accountOrPhone: '7', amount: 60000);
      expect(await repo.walletAvailable(), 40000);
      expect(
        () => repo.requestPayout(category: 'c', subChannel: 's', recipientName: 'n', accountOrPhone: '7', amount: 50000),
        throwsA(isA<UserFacingException>()),
      );
    });

    test('rejected rows can be discarded', () async {
      await repo.requestAdvance(500, null);
      final a = await db.select(db.advances).getSingle();
      await db.customStatement("UPDATE advances SET sync_state = 'rejected' WHERE id = ?", [a.id]);
      await repo.discardRejected('advances', a.id);
      expect(await db.select(db.advances).get(), isEmpty);
    });
  });
}
