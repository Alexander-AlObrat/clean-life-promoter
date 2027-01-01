// lib/core/auth/demo_seeder.dart
import 'dart:convert';
import 'package:drift/drift.dart';
import '../db/app_database.dart';
import '../auth/secure_local_storage.dart';

class DemoSeeder {
  DemoSeeder._();

  static Future<void> seedIfNeeded(AppDatabase db) async {
    final existing = await (db.select(db.syncMeta)..where((t) => t.key.equals('profile'))).getSingleOrNull();
    if (existing != null) return;

    const demoProfile = {
      'id': 'demo-promoter-001',
      'full_name': 'أحمد المروج (نسخة تجريبية)',
      'phone': '770000000',
      'city': 'صنعاء',
      'role': 'promoter',
      'active': true,
      'daily_target': 50000,
      'wallet_balance': 85000,
      'late_grace_min': 15,
      'biometric_required': false,
      'must_change_password': false,
      'shifts': [
        {'idx': 1, 'name': 'الفترة الصباحية', 'start': '08:00', 'end': '13:00'},
        {'idx': 2, 'name': 'الفترة المسائية', 'start': '16:00', 'end': '21:00'},
      ],
    };

    await db.into(db.syncMeta).insertOnConflictUpdate(
          SyncMetaCompanion.insert(key: 'profile', value: jsonEncode(demoProfile)),
        );
    await db.into(db.syncMeta).insertOnConflictUpdate(
          SyncMetaCompanion.insert(
            key: 'settings',
            value: jsonEncode({
              'advance_max_pct': '50',
              'max_advances_month': '2',
              'late_grace_minutes': '15',
              'selfie_required': 'false',
            }),
          ),
        );
    await db.into(db.syncMeta).insertOnConflictUpdate(
          SyncMetaCompanion.insert(
            key: 'salary_structure',
            value: jsonEncode({'basic': 150000, 'commission_rate': 0.05, 'working_days': 26}),
          ),
        );

    await SecureLocalStorage.storage.write(key: 'logged_in_profile', value: 'demo-promoter-001');

    // Seed demo supermarkets
    await db.into(db.supermarkets).insertOnConflictUpdate(
          SupermarketsCompanion.insert(
            id: 'demo-sm-1',
            name: 'سوبرماركت الهدى (تجريبي)',
            lat: 15.3694,
            lng: 44.1910,
            radiusM: const Value(200),
            assigned: const Value(true),
          ),
        );
    await db.into(db.supermarkets).insertOnConflictUpdate(
          SupermarketsCompanion.insert(
            id: 'demo-sm-2',
            name: 'سوبرماركت النخيل (تجريبي)',
            lat: 15.3547,
            lng: 44.2066,
            radiusM: const Value(200),
            assigned: const Value(true),
          ),
        );

    // Seed demo products
    await db.into(db.products).insertOnConflictUpdate(
          ProductsCompanion.insert(
            id: 'demo-prod-1',
            name: 'منظف أرضيات كلين لايف 1 لتر',
            sku: const Value('CL-101'),
            price: const Value(1500),
          ),
        );
    await db.into(db.products).insertOnConflictUpdate(
          ProductsCompanion.insert(
            id: 'demo-prod-2',
            name: 'سائل غسيل الصحون 750 مل',
            sku: const Value('CL-102'),
            price: const Value(1200),
          ),
        );

    // Seed a welcome notification
    await db.into(db.notifications).insertOnConflictUpdate(
          NotificationsCompanion.insert(
            id: 'demo-notif-1',
            title: const Value('مرحباً بك في النسخة التجريبية (Demo)'),
            body: const Value('يمكنك تجربة كافة ميزات التطبيق هنا بحرية. البيانات محلية ولا تُرسل للخادم.'),
            createdAt: DateTime.now().toUtc().toIso8601String(),
          ),
        );
  }
}
