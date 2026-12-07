// lib/features/profile/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';
import '../auth/auth_screen.dart';
import '../splash/splash_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final pending = ref.read(pendingCountProvider).value ?? 0;
    final ok = await confirm(
      context,
      'تسجيل الخروج',
      pending > 0
          ? 'تنبيه: يوجد $pending عنصر لم يُرسل للخادم بعد وسيُحذف من الجهاز عند الخروج. اتصل بالإنترنت وانتظر المزامنة أولاً.\nهل تريد الخروج رغم ذلك؟'
          : 'سيتم حذف البيانات المحفوظة على الجهاز، وتحتاج إنترنت لتسجيل الدخول مجدداً.',
      ok: 'خروج',
      danger: true,
    );
    if (!ok) return;
    leaveApp(ref);
    await ref.read(authProvider).logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const AuthScreen()), (_) => false);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(profileProvider).value ?? const {};
    final shifts = ref.watch(shiftsProvider);
    final stores = ref.watch(assignedSupermarketsProvider).value ?? const [];
    final lastSync = ref.watch(lastSyncProvider).value;
    final pending = ref.watch(pendingCountProvider).value ?? 0;
    final rating = (p['performance_rating'] as num?)?.toDouble() ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.primary.withValues(alpha: 0.12),
                child: const Icon(Icons.person, color: AppTheme.primary, size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${p['full_name'] ?? ''}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  Text('${p['phone'] ?? ''}', style: const TextStyle(color: AppTheme.textMuted)),
                  if (p['city'] != null) Text('${p['city']}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                ]),
              ),
            ]),
          ),
        ),
        if (rating > 0 || (p['supervisor_notes'] ?? '').toString().isNotEmpty) ...[
          const SectionTitle('تقييم المشرف'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (rating > 0)
                  Row(children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(i <= rating.round() ? Icons.star : Icons.star_border, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text(rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
                  ]),
                if (p['supervisor_name'] != null) Text('المشرف: ${p['supervisor_name']}', style: const TextStyle(fontSize: 12)),
                if ((p['supervisor_notes'] ?? '').toString().isNotEmpty)
                  Text('"${p['supervisor_notes']}"', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
                if (p['evaluation_date'] != null)
                  Text('تاريخ التقييم: ${p['evaluation_date']}', style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ]),
            ),
          ),
        ],
        const SectionTitle('الدوام'),
        Card(
          child: Column(children: [
            for (final s in shifts)
              ListTile(dense: true, leading: const Icon(Icons.schedule), title: Text(s.name), trailing: Text('${s.start} - ${s.end}')),
            const Divider(height: 1),
            for (final s in stores) ListTile(dense: true, leading: const Icon(Icons.storefront_outlined), title: Text(s.name)),
            if (stores.isEmpty) const ListTile(dense: true, title: Text('لا توجد سوبرماركتات مُسندة')),
          ]),
        ),
        const SectionTitle('المزامنة'),
        Card(
          child: ListTile(
            leading: const Icon(Icons.sync),
            title: Text(lastSync == null ? 'لم تتم المزامنة بعد' : 'آخر مزامنة: ${fmtDateTime(lastSync)}'),
            subtitle: Text(pending == 0 ? 'كل البيانات مُرسلة ✓' : '$pending عنصر بانتظار الإرسال'),
            trailing: TextButton(
              onPressed: () async {
                await ref.read(syncProvider).kick();
                if (context.mounted) showOk(context, 'تمت محاولة المزامنة');
              },
              child: const Text('مزامنة الآن'),
            ),
          ),
        ),
        const SectionTitle('الأمان'),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.lock_reset),
              title: const Text('تغيير كلمة المرور'),
              subtitle: const Text('يحتاج اتصالاً بالإنترنت'),
              onTap: () async {
                final ok = await showDialog<bool>(context: context, builder: (_) => const ChangePasswordDialog());
                if (ok == true && context.mounted) showOk(context, 'تم تغيير كلمة المرور ✓');
              },
            ),
            if (p['biometric_required'] == true)
              const ListTile(leading: Icon(Icons.fingerprint), title: Text('البصمة مطلوبة عند فتح التطبيق (من الإدارة)')),
            ListTile(
              leading: const Icon(Icons.logout, color: AppTheme.alertRed),
              title: const Text('تسجيل الخروج', style: TextStyle(color: AppTheme.alertRed)),
              onTap: () => _logout(context, ref),
            ),
          ]),
        ),
      ]),
    );
  }
}
