// lib/features/advance/advance_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/db/app_database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';

const advanceStatusAr = {
  'pending': ('قيد المراجعة', AppTheme.warnYellow),
  'approved': ('موافق عليها', AppTheme.primary),
  'paid': ('تم الصرف', AppTheme.primary),
  'repaid': ('تم الخصم من الراتب', AppTheme.textMuted),
  'rejected': ('مرفوضة', AppTheme.alertRed),
};

class AdvanceScreen extends ConsumerStatefulWidget {
  const AdvanceScreen({super.key});
  @override
  ConsumerState<AdvanceScreen> createState() => _AdvanceScreenState();
}

class _AdvanceScreenState extends ConsumerState<AdvanceScreen> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = double.tryParse(_amount.text.trim().replaceAll(',', '')) ?? 0;
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).requestAdvance(amount, _reason.text.trim().isEmpty ? null : _reason.text.trim());
      _amount.clear();
      _reason.clear();
      if (mounted) showOk(context, 'تم حفظ طلب السلفة ⏳ سيُرسل للإدارة تلقائياً');
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avail = ref.watch(advanceAvailableProvider);
    final profile = ref.watch(profileProvider).value ?? const {};
    final settings = ref.watch(settingsProvider).value ?? const {};
    final list = ref.watch(advancesProvider).value ?? const <Advance>[];
    final minBal = (profile['min_bal_for_advance'] as num?)?.toDouble() ?? 0;
    final wallet = (profile['wallet_balance'] as num?)?.toDouble() ?? 0;
    final blocked = minBal > 0 && wallet >= minBal;
    final maxMonth = settings['max_advances_month'] ?? '2';

    return Scaffold(
      appBar: AppBar(title: const Text('السلف')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider).kick(),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                const Text('سقف السلفة المتاح لك', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                const SizedBox(height: 6),
                Text(money(avail), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primaryDark)),
                const SizedBox(height: 6),
                Text('بحد أقصى $maxMonth طلبات شهرياً • يُخصم المصروف من الراتب القادم',
                    textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ]),
            ),
          ),
          if (blocked)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.amber.shade50, borderRadius: BorderRadius.circular(12)),
              child: Text(
                'رصيد محفظتك (${money(wallet)}) يتجاوز ${money(minBal)}؛ يمكنك طلب سحب من المحفظة بدلاً من السلفة.',
                style: TextStyle(color: Colors.amber.shade900, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          const SectionTitle('طلب سلفة جديد'),
          TextField(
            controller: _amount,
            enabled: !blocked,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'المبلغ ($currency) *', prefixIcon: Icon(Icons.payments_outlined)),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _reason,
            enabled: !blocked,
            decoration: const InputDecoration(labelText: 'السبب (اختياري)', prefixIcon: Icon(Icons.edit_note)),
          ),
          const SizedBox(height: 14),
          BusyButton(label: 'إرسال الطلب', busy: _busy, onPressed: blocked ? null : _submit, icon: Icons.send),
          const SectionTitle('طلباتي'),
          if (list.isEmpty) const EmptyState('لا توجد طلبات سلف'),
          for (final a in list)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(money(a.amount), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15))),
                    StatusChip(advanceStatusAr[a.status]?.$1 ?? a.status, advanceStatusAr[a.status]?.$2 ?? AppTheme.textMuted),
                    const SizedBox(width: 6),
                    SyncBadge(a.syncState),
                  ]),
                  Text('${a.reason ?? 'سلفة'} • ${fmtDate(parseLocal(a.clientTime))}',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                  if (a.status == 'rejected' && (a.rejectReason ?? '').isNotEmpty)
                    Text('سبب الرفض: ${a.rejectReason}', style: const TextStyle(fontSize: 12, color: AppTheme.alertRed)),
                  if (a.syncState == 'rejected')
                    RejectedNote(a.syncError, onDiscard: () => ref.read(repoProvider).discardRejected('advances', a.id)),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
