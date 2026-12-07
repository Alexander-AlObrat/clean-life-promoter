// lib/features/salary/salary_screen.dart
// Wallet (balance, payout requests, company transfers), salary (live estimate
// + approved payslips) and financial objections.
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/db/app_database.dart';
import '../../core/logic/rules.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';

const payoutChannels = <String, List<String>>{
  'محفظة إلكترونية': ['جوالي', 'ون كاش', 'فلوسك', 'كاش', 'شامل موني', 'بيس'],
  'حوالة عبر شبكة صرافة': ['الكريمي إكسبرس', 'النجم للحوالات', 'الامتياز إكسبرس', 'التضامن كاش'],
  'حساب بنكي': ['بنك الكريمي', 'بنك التضامن الإسلامي', 'بنك اليمن والكويت', 'البنك الأهلي اليمني'],
  'تسليم نقدي مباشر': ['صندوق الإدارة العامة', 'أمين صندوق الفرع'],
};

const objectionCategories = [
  'اعتراض على خصم غياب',
  'اعتراض على خصم تأخير',
  'اعتراض على العمولة',
  'اعتراض على قسيمة الراتب',
  'استفسار عن حوالة',
  'استفسار عام',
];

final _estimateProvider = FutureProvider.autoDispose<SalaryEstimate?>((ref) {
  // recompute whenever the underlying local data changes
  ref.watch(reportsProvider(200));
  ref.watch(attendanceProvider(200));
  ref.watch(advancesProvider);
  ref.watch(salaryStructureProvider);
  return ref.read(repoProvider).salaryEstimate();
});

class SalaryScreen extends ConsumerWidget {
  const SalaryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المحفظة والراتب'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [Tab(text: 'المحفظة'), Tab(text: 'الراتب'), Tab(text: 'الاعتراضات')],
          ),
        ),
        body: const TabBarView(children: [_WalletTab(), _SalaryTab(), _ObjectionsTab()]),
      ),
    );
  }
}

// ----------------------------------------------------------------------------- wallet
class _WalletTab extends ConsumerWidget {
  const _WalletTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).value ?? const {};
    final available = ref.watch(walletAvailableProvider);
    final payouts = ref.watch(payoutsProvider).value ?? const <PayoutRequest>[];
    final transfers = ref.watch(transfersProvider).value ?? const <CompanyTransfer>[];
    final wallet = (profile['wallet_balance'] as num?)?.toDouble() ?? 0;

    final tx = <(String date, Widget w)>[
      for (final t in transfers)
        (
          t.createdAt,
          _TxTile(
            icon: t.type == 'company_deposit' ? Icons.south_west : Icons.north_east,
            color: t.type == 'company_deposit' ? AppTheme.primary : AppTheme.accent,
            title: t.title,
            subtitle: '${t.method}${t.referenceNo != null ? ' • مرجع ${t.referenceNo}' : ''} • ${fmtDate(parseLocal(t.createdAt))}',
            amount: '${t.type == 'company_deposit' ? '+' : '-'}${money(t.amount)}',
          )
        ),
      for (final p in payouts)
        (
          p.clientTime,
          _TxTile(
            icon: Icons.outbox,
            color: p.status == 'rejected' ? AppTheme.alertRed : AppTheme.warnYellow,
            title: 'طلب سحب عبر ${p.subChannel}',
            subtitle: '${p.recipientName} • ${p.accountOrPhone} • ${fmtDate(parseLocal(p.clientTime))}'
                '${p.referenceNo != null ? '\nمرجع: ${p.referenceNo}' : ''}${p.adminNotes != null ? '\n${p.adminNotes}' : ''}',
            amount: money(p.amount),
            status: switch (p.status) {
              'completed' => const StatusChip('تم التحويل', AppTheme.primary),
              'rejected' => const StatusChip('مرفوض', AppTheme.alertRed),
              _ => const StatusChip('قيد التنفيذ', AppTheme.warnYellow),
            },
            syncState: p.syncState,
            rejectedCode: p.syncState == 'rejected' ? p.syncError : null,
            onDiscard: () => ref.read(repoProvider).discardRejected('payout_requests', p.id),
          )
        ),
    ]..sort((a, b) => b.$1.compareTo(a.$1));

    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider).kick(),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(16)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('رصيد المحفظة', style: TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 4),
            Text(money(wallet), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
            Text('المتاح للسحب بعد الطلبات المعلقة: ${money(available)}',
                style: const TextStyle(color: Colors.white, fontSize: 12)),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AppTheme.primaryDark),
                icon: const Icon(Icons.send_to_mobile),
                label: const Text('طلب سحب'),
                onPressed: available > 0
                    ? () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => const _PayoutSheet(),
                        )
                    : null,
              ),
            ),
          ]),
        ),
        const SectionTitle('سجل العمليات'),
        if (tx.isEmpty) const EmptyState('لا توجد عمليات بعد'),
        for (final t in tx) t.$2,
      ]),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.status,
    this.syncState,
    this.rejectedCode,
    this.onDiscard,
  });
  final IconData icon;
  final Color color;
  final String title, subtitle, amount;
  final Widget? status;
  final String? syncState, rejectedCode;
  final VoidCallback? onDiscard;
  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.12), child: Icon(icon, color: color, size: 18)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, height: 1.4)),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(amount, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                if (status != null) Padding(padding: const EdgeInsets.only(top: 4), child: status!),
                if (syncState != null) Padding(padding: const EdgeInsets.only(top: 4), child: SyncBadge(syncState!)),
              ]),
            ]),
            if (rejectedCode != null) RejectedNote(rejectedCode, onDiscard: onDiscard),
          ]),
        ),
      );
}

class _PayoutSheet extends ConsumerStatefulWidget {
  const _PayoutSheet();
  @override
  ConsumerState<_PayoutSheet> createState() => _PayoutSheetState();
}

class _PayoutSheetState extends ConsumerState<_PayoutSheet> {
  String _cat = payoutChannels.keys.first;
  String _sub = payoutChannels.values.first.first;
  final _amount = TextEditingController();
  late final TextEditingController _name;
  late final TextEditingController _acct;
  final _notes = TextEditingController();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profileProvider).value ?? const {};
    _name = TextEditingController(text: p['full_name']?.toString() ?? '');
    _acct = TextEditingController(text: p['phone']?.toString() ?? '');
  }

  @override
  void dispose() {
    for (final c in [_amount, _name, _acct, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).requestPayout(
            category: _cat,
            subChannel: _sub,
            recipientName: _name.text,
            accountOrPhone: _acct.text,
            amount: double.tryParse(_amount.text.trim().replaceAll(',', '')) ?? 0,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      if (!mounted) return;
      Navigator.pop(context);
      showOk(context, 'تم حفظ طلب السحب ✓ سيتم التحويل بعد اعتماد المحاسبة');
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final avail = ref.watch(walletAvailableProvider);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Text('طلب سحب — المتاح ${money(avail)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 14),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'المبلغ ($currency) *', prefixIcon: Icon(Icons.payments_outlined)),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _cat,
            decoration: const InputDecoration(labelText: 'طريقة التحويل'),
            items: [for (final k in payoutChannels.keys) DropdownMenuItem(value: k, child: Text(k))],
            onChanged: (v) => setState(() {
              _cat = v!;
              _sub = payoutChannels[v]!.first;
            }),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _sub,
            decoration: const InputDecoration(labelText: 'الجهة'),
            items: [for (final s in payoutChannels[_cat]!) DropdownMenuItem(value: s, child: Text(s))],
            onChanged: (v) => setState(() => _sub = v!),
          ),
          const SizedBox(height: 10),
          TextField(controller: _name, decoration: const InputDecoration(labelText: 'اسم المستلم *')),
          const SizedBox(height: 10),
          TextField(
            controller: _acct,
            keyboardType: _cat == 'حساب بنكي' ? TextInputType.text : TextInputType.phone,
            decoration: InputDecoration(labelText: _cat == 'حساب بنكي' ? 'رقم الحساب *' : 'رقم الهاتف / المحفظة *'),
          ),
          const SizedBox(height: 10),
          TextField(controller: _notes, decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)')),
          const SizedBox(height: 16),
          BusyButton(label: 'إرسال طلب السحب', busy: _busy, onPressed: _submit, icon: Icons.send),
        ]),
      ),
    );
  }
}

// ----------------------------------------------------------------------------- salary
class _SalaryTab extends ConsumerWidget {
  const _SalaryTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final est = ref.watch(_estimateProvider);
    final payrolls = ref.watch(payrollsProvider).value ?? const <Payroll>[];
    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider).kick(),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        const SectionTitle('تقدير راتب الشهر الحالي'),
        est.when(
          loading: () => const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator())),
          error: (e, _) => EmptyState('تعذر الحساب: $e'),
          data: (e) => e == null
              ? const EmptyState('لم تُحدد الإدارة هيكل راتبك بعد', icon: Icons.info_outline)
              : _Breakdown(rows: [
                  ('الراتب الأساسي', e.basic, false),
                  ('العمولة (${(e.commissionRate * 100).toStringAsFixed(1)}% من ${money(e.salesTotal)})', e.commission, false),
                  ('البدلات', e.allowances, false),
                  ('خصم الغياب (${e.absentDays} يوم من ${e.workingDays})', e.absenceDeduction, true),
                  ('خصم التأخير (${e.lateCount} مرة)', e.lateDeduction, true),
                  ('سلف مصروفة', e.advancesDeducted, true),
                ], net: e.net, note: 'تقدير محلي حتى اليوم؛ الكشف الرسمي تصدره المحاسبة نهاية الشهر.'),
        ),
        const SectionTitle('كشوف الرواتب المعتمدة'),
        if (payrolls.isEmpty) const EmptyState('لا توجد كشوف معتمدة بعد'),
        for (final p in payrolls) _PayrollCard(p: p),
      ]),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.rows, required this.net, this.note});
  final List<(String, double, bool)> rows;
  final double net;
  final String? note;
  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            for (final r in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text(r.$1, style: const TextStyle(fontSize: 12))),
                  Text('${r.$3 && r.$2 > 0 ? '-' : ''}${money(r.$2)}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: r.$3 && r.$2 > 0 ? AppTheme.alertRed : null)),
                ]),
              ),
            const Divider(),
            Row(children: [
              const Expanded(child: Text('الصافي', style: TextStyle(fontWeight: FontWeight.bold))),
              Text(money(net), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppTheme.primaryDark)),
            ]),
            if (note != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(note!, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
              ),
          ]),
        ),
      );
}

class _PayrollCard extends ConsumerWidget {
  const _PayrollCard({required this.p});
  final Payroll p;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = p.detailJson == null ? const {} : jsonDecode(p.detailJson!) as Map;
    double n(String k) => (d[k] as num?)?.toDouble() ?? 0;
    final month = p.month.substring(0, 7);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ExpansionTile(
        shape: const Border(),
        title: Text(fmtMonth(month), style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('الصافي: ${money(p.net)}'),
        trailing: StatusChip(p.status == 'paid' ? 'أودع في المحفظة' : 'معتمد', AppTheme.primary),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: _Breakdown(rows: [
              ('الراتب الأساسي', p.basic ?? 0, false),
              ('العمولة (مبيعات ${money(n('sales_total'))})', p.commission ?? 0, false),
              ('البدلات', p.allowances ?? 0, false),
              ('خصم الغياب (${d['absent_days'] ?? 0} يوم)', n('absence_deduction'), true),
              ('خصم التأخير (${d['late_count'] ?? 0} مرة)', n('late_deduction'), true),
              ('السلف المخصومة', p.advancesDeducted ?? 0, true),
            ], net: p.net ?? 0),
          ),
          TextButton.icon(
            icon: const Icon(Icons.report_problem_outlined, size: 18),
            label: const Text('الإبلاغ عن مشكلة في هذا الكشف'),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (_) => ObjectionSheet(payrollId: p.id, month: month, category: 'اعتراض على قسيمة الراتب'),
            ),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------------- objections
class _ObjectionsTab extends ConsumerWidget {
  const _ObjectionsTab();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(objectionsProvider).value ?? const <Objection>[];
    return RefreshIndicator(
      onRefresh: () => ref.read(syncProvider).kick(),
      child: ListView(padding: const EdgeInsets.all(16), children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.add_comment_outlined),
          label: const Text('تقديم اعتراض أو استفسار مالي'),
          onPressed: () => showModalBottomSheet(context: context, isScrollControlled: true, builder: (_) => const ObjectionSheet()),
        ),
        const SizedBox(height: 8),
        if (list.isEmpty) const EmptyState('لا توجد اعتراضات'),
        for (final o in list)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(o.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                  StatusChip(
                    switch (o.status) { 'resolved' => 'تمت التسوية', 'rejected' => 'مرفوض', _ => 'قيد المراجعة' },
                    switch (o.status) { 'resolved' => AppTheme.primary, 'rejected' => AppTheme.alertRed, _ => AppTheme.warnYellow },
                  ),
                  const SizedBox(width: 6),
                  SyncBadge(o.syncState),
                ]),
                Text('${o.category} • ${fmtMonth(o.month)}${o.amount != null ? ' • ${money(o.amount)}' : ''}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                const SizedBox(height: 4),
                Text(o.reason, style: const TextStyle(fontSize: 12)),
                if ((o.adminReply ?? '').isNotEmpty)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(top: 6),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppTheme.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6)),
                    child: Text('رد الإدارة: ${o.adminReply}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                if (o.syncState == 'rejected')
                  RejectedNote(o.syncError, onDiscard: () => ref.read(repoProvider).discardRejected('objections', o.id)),
              ]),
            ),
          ),
      ]),
    );
  }
}

class ObjectionSheet extends ConsumerStatefulWidget {
  const ObjectionSheet({super.key, this.payrollId, this.month, this.category});
  final String? payrollId, month, category;
  @override
  ConsumerState<ObjectionSheet> createState() => _ObjectionSheetState();
}

class _ObjectionSheetState extends ConsumerState<ObjectionSheet> {
  late String _cat = widget.category ?? objectionCategories.first;
  late String _month = widget.month ?? todayKey().substring(0, 7);
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  bool _busy = false;

  List<String> get _months {
    final now = DateTime.now();
    return [for (var i = 0; i < 6; i++) DateTime(now.year, now.month - i)]
        .map((d) => '${d.year}-${two(d.month)}')
        .toList();
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).submitObjection(
            category: _cat,
            month: _month,
            title: _title.text,
            amount: double.tryParse(_amount.text.trim()),
            reason: _reason.text,
            payrollId: widget.payrollId,
          );
      if (!mounted) return;
      Navigator.pop(context);
      showOk(context, 'تم حفظ الاعتراض ✓ سيصلك الرد هنا');
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final months = {..._months, _month}.toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          const Text('اعتراض / استفسار مالي', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _cat,
            decoration: const InputDecoration(labelText: 'التصنيف'),
            items: [for (final c in objectionCategories) DropdownMenuItem(value: c, child: Text(c))],
            onChanged: (v) => setState(() => _cat = v!),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _month,
            decoration: const InputDecoration(labelText: 'الشهر'),
            items: [for (final m in months) DropdownMenuItem(value: m, child: Text(fmtMonth(m)))],
            onChanged: (v) => setState(() => _month = v!),
          ),
          const SizedBox(height: 10),
          TextField(controller: _title, decoration: const InputDecoration(labelText: 'العنوان *')),
          const SizedBox(height: 10),
          TextField(
            controller: _amount,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'المبلغ محل الاعتراض (اختياري)'),
          ),
          const SizedBox(height: 10),
          TextField(controller: _reason, maxLines: 3, decoration: const InputDecoration(labelText: 'التفاصيل *')),
          const SizedBox(height: 16),
          BusyButton(label: 'إرسال', busy: _busy, onPressed: _submit, icon: Icons.send),
        ]),
      ),
    );
  }
}
