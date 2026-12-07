// lib/features/sales/sales_report_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/data/repository.dart';
import '../../core/db/app_database.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/device.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';

class SalesReportScreen extends ConsumerStatefulWidget {
  const SalesReportScreen({super.key});
  @override
  ConsumerState<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends ConsumerState<SalesReportScreen> {
  int _limit = 30;

  bool _editable(SalesReport r, int lockHours) {
    if (r.status != 'submitted') return false;
    if (r.syncState == 'pending') return true;
    final t = parseLocal(r.clientTime);
    return t != null && DateTime.now().difference(t).inHours < lockHours;
  }

  @override
  Widget build(BuildContext context) {
    final reports = ref.watch(reportsProvider(_limit)).value ?? const <SalesReport>[];
    final stores = ref.watch(allSupermarketsProvider).value ?? const {};
    final lock = int.tryParse('${ref.watch(settingsProvider).value?['report_edit_lock_hours'] ?? 24}') ?? 24;
    final monthKey = todayKey().substring(0, 7);
    final monthTotal =
        reports.where((r) => r.reportDate.startsWith(monthKey) && r.syncState != 'rejected').fold<double>(0, (s, r) => s + r.total);

    return Scaffold(
      appBar: AppBar(title: const Text('تقارير المبيعات')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SalesReportEditor())),
        icon: const Icon(Icons.add),
        label: const Text('تقرير جديد'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider).kick(),
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
          Card(
            child: ListTile(
              leading: const Icon(Icons.bar_chart, color: AppTheme.primary),
              title: const Text('إجمالي مبيعات الشهر'),
              trailing: Text(money(monthTotal), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            ),
          ),
          const SectionTitle('تقاريري'),
          if (reports.isEmpty) const EmptyState('لا توجد تقارير بعد. اضغط "تقرير جديد".'),
          for (final r in reports)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _editable(r, lock)
                    ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => SalesReportEditor(existing: r)))
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(stores[r.supermarketId]?.name ?? 'سوبرماركت',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
                      ),
                      Text(money(r.total), style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryDark)),
                      const SizedBox(width: 6),
                      SyncBadge(r.syncState),
                    ]),
                    const SizedBox(height: 4),
                    Row(children: [
                      Text('${r.reportDate} • ${(jsonDecode(r.itemsJson) as List).length} صنف • ${(jsonDecode(r.photosJson) as List).length} صورة',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                      const Spacer(),
                      if (r.status == 'reviewed') const StatusChip('تمت المراجعة', AppTheme.primary),
                      if (r.status == 'rejected') const StatusChip('مرفوض', AppTheme.alertRed),
                      if (_editable(r, lock)) const Icon(Icons.edit, size: 14, color: AppTheme.textMuted),
                    ]),
                    if (r.reviewNote != null && r.reviewNote!.isNotEmpty)
                      Text('ملاحظة المشرف: ${r.reviewNote}', style: const TextStyle(fontSize: 11)),
                    if (r.syncState == 'rejected')
                      RejectedNote(r.syncError, onDiscard: () => ref.read(repoProvider).discardRejected('sales_reports', r.id)),
                  ]),
                ),
              ),
            ),
          LoadMoreButton(visible: reports.length >= _limit, onTap: () => setState(() => _limit += 30)),
        ]),
      ),
    );
  }
}

class SalesReportEditor extends ConsumerStatefulWidget {
  const SalesReportEditor({super.key, this.existing});
  final SalesReport? existing;
  @override
  ConsumerState<SalesReportEditor> createState() => _SalesReportEditorState();
}

class _SalesReportEditorState extends ConsumerState<SalesReportEditor> {
  final _qty = <String, int>{};
  final _photos = <PendingFile>[];
  final _notes = TextEditingController();
  final _search = TextEditingController();
  String? _storeId;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _storeId = e.supermarketId;
      _notes.text = e.notes ?? '';
      for (final i in jsonDecode(e.itemsJson) as List) {
        _qty[i['product_id'] as String] = (i['qty'] as num).toInt();
      }
      for (final p in jsonDecode(e.photosJson) as List) {
        _photos.add(PendingFile(p['local'] ?? '', existingId: p['id'], remotePath: p['path']));
      }
    } else {
      // default supermarket = the one of the open attendance
      final open = ref.read(openAttendanceProvider).value;
      _storeId = open?.supermarketId;
    }
  }

  @override
  void dispose() {
    _notes.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= 5) return showErr(context, 'الحد الأقصى 5 صور');
    try {
      final p = await pickPhoto(context);
      if (p != null) setState(() => _photos.add(PendingFile(p)));
    } catch (e) {
      if (mounted) showErr(context, 'تعذر اختيار الصورة');
    }
  }

  Future<void> _submit(List<Product> products, String? storeId) async {
    if (storeId == null) return showErr(context, 'اختر السوبرماركت');
    final items = [
      for (final p in products)
        if ((_qty[p.id] ?? 0) > 0) LineItem(p.id, p.name, _qty[p.id]!, p.price)
    ];
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).saveSalesReport(
            existingId: widget.existing?.id,
            supermarketId: storeId,
            items: items,
            photos: _photos,
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
          );
      if (!mounted) return;
      showOk(context, 'تم حفظ التقرير ✓ سيُرسل تلقائياً، والصور تُرفع بعده');
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(assignedSupermarketsProvider).value ?? const <Supermarket>[];
    final products = ref.watch(productsProvider).value ?? const <Product>[];
    final storeId = stores.any((s) => s.id == _storeId) ? _storeId : stores.firstOrNull?.id;
    final q = _search.text.trim();
    final shown = q.isEmpty ? products : products.where((p) => p.name.contains(q) || (p.sku ?? '').contains(q)).toList();
    final total = products.fold<double>(0, (s, p) => s + (_qty[p.id] ?? 0) * p.price);

    return Scaffold(
      appBar: AppBar(title: Text(widget.existing == null ? 'تقرير مبيعات جديد' : 'تعديل التقرير')),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppTheme.border))),
          child: Row(children: [
            Expanded(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('الإجمالي (تقديري)', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                Text(money(total), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primaryDark)),
              ]),
            ),
            SizedBox(width: 160, child: BusyButton(label: 'حفظ وإرسال', busy: _busy, onPressed: () => _submit(products, storeId))),
          ]),
        ),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        DropdownButtonFormField<String>(
          value: storeId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'السوبرماركت', prefixIcon: Icon(Icons.storefront)),
          items: [for (final s in stores) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))],
          onChanged: (v) => setState(() => _storeId = v),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(hintText: 'بحث عن صنف...', prefixIcon: Icon(Icons.search)),
        ),
        const SizedBox(height: 8),
        if (products.isEmpty) const EmptyState('لم يتم تحميل كتالوج الأصناف بعد. اتصل بالإنترنت مرة واحدة للمزامنة.'),
        for (final p in shown)
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    Text('${money(p.price)}${p.unit != null ? ' / ${p.unit}' : ''}',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                  ]),
                ),
                QtyStepper(qty: _qty[p.id] ?? 0, onChanged: (v) => setState(() => _qty[p.id] = v)),
              ]),
            ),
          ),
        SectionTitle('صور الرف / العرض (${_photos.length}/5)',
            trailing: TextButton.icon(onPressed: _addPhoto, icon: const Icon(Icons.add_a_photo_outlined, size: 18), label: const Text('إضافة'))),
        if (_photos.isNotEmpty)
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => LocalThumb(_photos[i].localPath, onRemove: () => setState(() => _photos.removeAt(i))),
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          controller: _notes,
          maxLines: 2,
          decoration: const InputDecoration(labelText: 'ملاحظات (حركة الزبائن، العروض، النواقص)', prefixIcon: Icon(Icons.edit_note)),
        ),
        const SizedBox(height: 8),
        const Text('الأسعار النهائية يحسبها الخادم من الكتالوج المعتمد.',
            style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
      ]),
    );
  }
}
