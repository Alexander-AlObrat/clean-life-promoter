// lib/features/notifications/notifications_screen.dart
// Server-generated notifications (advance decisions, payouts, request status,
// payslips, reminders) — pulled with the normal sync, so they work even
// without push notifications (SPEC T11).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _icon(String? ref) {
    final r = ref ?? '';
    if (r.startsWith('advance')) return Icons.request_quote_outlined;
    if (r.startsWith('payout') || r.startsWith('transfer')) return Icons.account_balance_wallet_outlined;
    if (r.startsWith('payroll')) return Icons.receipt_long_outlined;
    if (r.startsWith('request')) return Icons.local_shipping_outlined;
    if (r.startsWith('objection')) return Icons.gavel_outlined;
    if (r.contains('reminder')) return Icons.alarm;
    return Icons.notifications_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(notificationsProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('الإشعارات')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider).kick(),
        child: list.isEmpty
            ? ListView(children: const [EmptyState('لا توجد إشعارات', icon: Icons.notifications_none)])
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final n = list[i];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: n.read ? null : AppTheme.primary.withValues(alpha: 0.05),
                    child: ListTile(
                      leading: Icon(_icon(n.ref), color: n.read ? AppTheme.textMuted : AppTheme.primary),
                      title: Text(n.title ?? '', style: TextStyle(fontWeight: n.read ? FontWeight.normal : FontWeight.bold, fontSize: 13)),
                      subtitle: Text('${n.body ?? ''}\n${fmtDateTime(parseLocal(n.createdAt))}', style: const TextStyle(fontSize: 12)),
                      isThreeLine: true,
                      onTap: n.read ? null : () => ref.read(repoProvider).markNotificationRead(n.id),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
