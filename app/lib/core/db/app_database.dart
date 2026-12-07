// lib/core/db/app_database.dart
// Local SQLite (drift) — the UI reads/writes ONLY here (SPEC §0.4 offline-first).
// Times are ISO-8601 strings (UTC for synced timestamps).
// syncState: pending | synced | rejected  (syncError holds the server code)
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

// ---------- Sync infrastructure ----------
class Outbox extends Table {
  TextColumn get id => text()(); // = id of the row being pushed (coalesces edits)
  TextColumn get tbl => text()();
  TextColumn get op => text().withDefault(const Constant('upsert'))();
  TextColumn get payload => text()(); // JSON
  TextColumn get status => text().withDefault(const Constant('pending'))(); // pending | sending
  IntColumn get version => integer().withDefault(const Constant(1))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextTryAt => integer().withDefault(const Constant(0))(); // epoch seconds
  IntColumn get createdAt => integer()(); // epoch ms
  TextColumn get lastError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class SyncMeta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

class FileQueue extends Table {
  TextColumn get id => text()();
  TextColumn get localPath => text()();
  TextColumn get bucket => text()();
  TextColumn get remotePath => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get nextTryAt => integer().withDefault(const Constant(0))();
  IntColumn get createdAt => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------- Master data (server-owned) ----------
class Supermarkets extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get chain => text().nullable()();
  TextColumn get city => text().nullable()();
  RealColumn get lat => real()();
  RealColumn get lng => real()();
  IntColumn get radiusM => integer().withDefault(const Constant(150))();
  BoolColumn get assigned => boolean().withDefault(const Constant(false))();
  TextColumn get shiftStart => text().nullable()();
  TextColumn get shiftEnd => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Products extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get sku => text().nullable()();
  RealColumn get price => real().withDefault(const Constant(0.0))();
  TextColumn get unit => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------- Promoter-owned rows ----------
class Attendance extends Table {
  TextColumn get id => text()();
  TextColumn get supermarketId => text().nullable()();
  IntColumn get shiftIdx => integer().withDefault(const Constant(1))();
  TextColumn get inClientTime => text()();
  RealColumn get inLat => real().nullable()();
  RealColumn get inLng => real().nullable()();
  BoolColumn get inOffline => boolean().withDefault(const Constant(false))();
  BoolColumn get mocked => boolean().withDefault(const Constant(false))();
  TextColumn get outClientTime => text().nullable()();
  RealColumn get outLat => real().nullable()();
  RealColumn get outLng => real().nullable()();
  IntColumn get minutes => integer().nullable()();
  TextColumn get status => text().withDefault(const Constant('open'))(); // open | closed | incomplete
  BoolColumn get late => boolean().withDefault(const Constant(false))();
  IntColumn get lateMinutes => integer().withDefault(const Constant(0))();
  BoolColumn get flagged => boolean().withDefault(const Constant(false))();
  TextColumn get flagReason => text().nullable()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get syncError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class SalesReports extends Table {
  TextColumn get id => text()();
  TextColumn get supermarketId => text().nullable()();
  TextColumn get reportDate => text()(); // yyyy-MM-dd (local)
  RealColumn get total => real().withDefault(const Constant(0.0))();
  TextColumn get notes => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('submitted'))();
  TextColumn get reviewNote => text().nullable()();
  TextColumn get itemsJson => text().withDefault(const Constant('[]'))(); // [{product_id,name,qty,unit_price}]
  TextColumn get photosJson => text().withDefault(const Constant('[]'))(); // [{id,path,local?}]
  TextColumn get clientTime => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get syncError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class ProductRequests extends Table {
  TextColumn get id => text()();
  TextColumn get supermarketId => text().nullable()();
  TextColumn get type => text().withDefault(const Constant('normal'))(); // normal | formal_order
  TextColumn get priority => text().withDefault(const Constant('normal'))();
  TextColumn get status => text().withDefault(const Constant('new'))();
  TextColumn get statusNote => text().nullable()();
  TextColumn get neededBy => text().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get poNumber => text().nullable()();
  TextColumn get contactName => text().nullable()();
  TextColumn get contactPhone => text().nullable()();
  TextColumn get itemsJson => text().withDefault(const Constant('[]'))();
  TextColumn get attachmentsJson => text().withDefault(const Constant('[]'))();
  TextColumn get clientTime => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get syncError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Advances extends Table {
  TextColumn get id => text()();
  RealColumn get amount => real()();
  TextColumn get reason => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get rejectReason => text().nullable()();
  TextColumn get clientTime => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get syncError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class PayoutRequests extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  TextColumn get subChannel => text()();
  TextColumn get recipientName => text()();
  TextColumn get accountOrPhone => text()();
  RealColumn get amount => real()();
  TextColumn get notes => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get referenceNo => text().nullable()();
  TextColumn get adminNotes => text().nullable()();
  TextColumn get clientTime => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get syncError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Objections extends Table {
  TextColumn get id => text()();
  TextColumn get category => text()();
  TextColumn get month => text()();
  TextColumn get title => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get reason => text()();
  TextColumn get payrollId => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))();
  TextColumn get adminReply => text().nullable()();
  TextColumn get clientTime => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();
  TextColumn get syncError => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

// ---------- Server-owned per-promoter rows ----------
class CompanyTransfers extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get type => text()();
  TextColumn get method => text()();
  RealColumn get amount => real()();
  TextColumn get referenceNo => text().nullable()();
  TextColumn get status => text()();
  TextColumn get createdAt => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class Payrolls extends Table {
  TextColumn get id => text()();
  TextColumn get month => text()();
  RealColumn get basic => real().nullable()();
  RealColumn get commission => real().nullable()();
  RealColumn get allowances => real().nullable()();
  RealColumn get deductions => real().nullable()();
  RealColumn get advancesDeducted => real().nullable()();
  RealColumn get net => real().nullable()();
  TextColumn get status => text()();
  TextColumn get detailJson => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

class Notifications extends Table {
  TextColumn get id => text()();
  TextColumn get title => text().nullable()();
  TextColumn get body => text().nullable()();
  TextColumn get ref => text().nullable()();
  BoolColumn get read => boolean().withDefault(const Constant(false))();
  TextColumn get createdAt => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [
  Outbox, SyncMeta, FileQueue,
  Supermarkets, Products,
  Attendance, SalesReports, ProductRequests, Advances, PayoutRequests, Objections,
  CompanyTransfers, Payrolls, Notifications,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          // v1 was an unused cache with fake seed data: rebuild from scratch.
          // Server data is re-pulled on next sync.
          for (final name in const [
            'outbox', 'sync_meta', 'file_queue', 'local_supermarkets', 'local_products',
            'local_attendance', 'local_sales_reports', 'local_sales_items', 'local_product_requests',
            'local_request_items', 'local_request_attachments', 'local_advances', 'local_payroll',
          ]) {
            await customStatement('DROP TABLE IF EXISTS $name');
          }
          await m.createAll();
        },
      );

  /// Wipes every table (used on logout so the next user starts clean).
  Future<void> clearAll() => transaction(() async {
        for (final t in allTables) {
          await delete(t).go();
        }
      });

  static QueryExecutor _openConnection() => driftDatabase(name: 'clean_life_promoter_db');
}
