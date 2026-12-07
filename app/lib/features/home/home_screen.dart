// lib/features/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/connectivity_banner.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';
import '../advance/advance_screen.dart';
import '../attendance/attendance_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profile/profile_screen.dart';
import '../requests/product_requests_screen.dart';
import '../salary/salary_screen.dart';
import '../sales/sales_report_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> with WidgetsBindingObserver {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // pull on app open/resume (SPEC T11 fallback for push)
    if (state == AppLifecycleState.resumed) ref.read(syncProvider).kick();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _Dashboard(onTab: (i) => setState(() => _tab = i)),
      const SalesReportScreen(),
      const ProductRequestsScreen(),
      const AdvanceScreen(),
      const SalaryScreen(),
    ];
    return Scaffold(
      body: Column(children: [
        const SafeArea(bottom: false, child: ConnectivityBanner()),
        Expanded(child: IndexedStack(index: _tab, children: pages)),
      ]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        height: 64,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.point_of_sale_outlined), selectedIcon: Icon(Icons.point_of_sale), label: 'المبيعات'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'الطلبات'),
          NavigationDestination(icon: Icon(Icons.request_quote_outlined), selectedIcon: Icon(Icons.request_quote), label: 'سلفة'),
          NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined), selectedIcon: Icon(Icons.account_balance_wallet), label: 'المحفظة'),
        ],
      ),
    );
  }
}

/// Bell icon with unread badge — reused by every tab's AppBar.
class NotificationsAction extends ConsumerWidget {
  const NotificationsAction({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final n = ref.watch(unreadCountProvider);
    return IconButton(
      tooltip: 'الإشعارات',
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen())),
      icon: Badge(isLabelVisible: n > 0, label: Text('$n'), child: const Icon(Icons.notifications_outlined)),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({required this.onTab});
  final ValueChanged<int> onTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value ?? const {};
    final open = ref.watch(openAttendanceProvider).value;
    final stores = ref.watch(allSupermarketsProvider).value ?? const {};
    final assigned = ref.watch(assignedSupermarketsProvider).value ?? const [];
    final todayAtt = ref.watch(attendanceProvider(30)).value ?? const [];
    final reports = ref.watch(reportsProvider(30)).value ?? const [];
    final lastSync = ref.watch(lastSyncProvider).value;
    final wallet = ref.watch(walletAvailableProvider);
    final advAvail = ref.watch(advanceAvailableProvider);

    final today = todayKey();
    final todaySales = reports
        .where((r) => r.reportDate == today && r.syncState != 'rejected')
        .fold<double>(0, (s, r) => s + r.total);
    final target = (profile['daily_target'] as num?)?.toDouble() ?? 0;
    var minutes = 0;
    var sessions = 0;
    for (final a in todayAtt) {
      final inT = parseLocal(a.inClientTime);
      if (inT == null || todayKey(inT) != today || a.syncState == 'rejected') continue;
      sessions++;
      minutes += a.status == 'open' ? DateTime.now().difference(inT).inMinutes : (a.minutes ?? 0);
    }
    final openStore = open == null ? null : stores[open.supermarketId];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clean Life'),
        actions: [
          const NotificationsAction(),
          IconButton(
            tooltip: 'حسابي',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider).kick(),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Text('مرحباً، ${profile['full_name'] ?? ''}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          Text(
            lastSync == null ? 'لم تتم المزامنة بعد — اسحب للتحديث' : 'آخر مزامنة: ${fmtDateTime(lastSync)}',
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          const SizedBox(height: 14),

          // Attendance card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: open != null ? const Color(0xFF0D9488) : AppTheme.primary,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(open != null ? 'أنت في الدوام الآن' : 'لم تسجل الحضور بعد',
                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 4),
              Text(
                open != null
                    ? (openStore?.name ?? 'سوبرماركت')
                    : (assigned.isEmpty ? 'لا توجد سوبرماركتات مُسندة إليك بعد' : assigned.map((s) => s.name).join(' • ')),
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (open != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('منذ ${fmtTime(parseLocal(open.inClientTime))}',
                      style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.primaryDark),
                  icon: Icon(open != null ? Icons.logout : Icons.login),
                  label: Text(open != null ? 'تسجيل الانصراف' : 'تسجيل الحضور'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen())),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 12),

          Row(children: [
            Expanded(
              child: _StatCard(
                title: 'مبيعات اليوم',
                value: money(todaySales),
                icon: Icons.trending_up,
                progress: target > 0 ? (todaySales / target).clamp(0, 1).toDouble() : null,
                footer: target > 0 ? 'الهدف: ${money(target)}' : 'لا يوجد هدف يومي محدد',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                title: 'ساعات العمل اليوم',
                value: fmtDuration(minutes),
                icon: Icons.timer_outlined,
                footer: '$sessions جلسة حضور',
              ),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: _StatCard(
                title: 'المتاح للسحب',
                value: money(wallet),
                icon: Icons.account_balance_wallet_outlined,
                footer: 'حسب آخر مزامنة',
                onTap: () => onTab(4),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatCard(
                title: 'سقف السلفة المتاح',
                value: money(advAvail),
                icon: Icons.request_quote_outlined,
                footer: 'يتحقق الخادم عند الإرسال',
                onTap: () => onTab(3),
              ),
            ),
          ]),

          const SectionTitle('إجراءات سريعة'),
          Wrap(spacing: 10, runSpacing: 10, children: [
            _Quick(Icons.add_shopping_cart, 'تقرير مبيعات', () => onTab(1)),
            _Quick(Icons.assignment_late_outlined, 'طلب رسمي PO', () => onTab(2)),
            _Quick(Icons.history, 'سجل الحضور',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AttendanceScreen()))),
            _Quick(Icons.manage_accounts_outlined, 'حسابي',
                () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()))),
          ]),
        ]),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.title, required this.value, required this.icon, this.footer, this.progress, this.onTap});
  final String title, value;
  final IconData icon;
  final String? footer;
  final double? progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(title, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))),
                Icon(icon, size: 18, color: AppTheme.primary),
              ]),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              ),
              if (progress != null) ...[
                const SizedBox(height: 6),
                LinearProgressIndicator(value: progress, minHeight: 5, backgroundColor: AppTheme.border),
              ],
              if (footer != null) ...[
                const SizedBox(height: 6),
                Text(footer!, style: const TextStyle(fontSize: 10, color: AppTheme.textMuted), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ]),
          ),
        ),
      );
}

class _Quick extends StatelessWidget {
  const _Quick(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => SizedBox(
        width: (MediaQuery.of(context).size.width - 42) / 2,
        child: Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Row(children: [
                Icon(icon, color: AppTheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
              ]),
            ),
          ),
        ),
      );
}
