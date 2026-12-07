// lib/features/requests/product_requests_screen.dart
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

const requestStatuses = ['new', 'in_review', 'approved', 'preparing', 'shipped', 'delivered'];
const requestStatusAr = {
  'new': 'جديد',
  'in_review': 'قيد المراجعة',
  'approved': 'معتمد',
  'preparing': 'قيد التجهيز',
  'shipped': 'تم الشحن',
  'delivered': 'تم التسليم',
  'rejected': 'مرفوض',
};

class ProductRequestsScreen extends ConsumerStatefulWidget {
  const ProductRequestsScreen({super.key});
  @override
  ConsumerState<ProductRequestsScreen> createState() => _ProductRequestsScreenState();
}

class _ProductRequestsScreenState extends ConsumerState<ProductRequestsScreen> {
  int _limit = 30;

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(requestsProvider(_limit)).value ?? const <ProductRequest>[];
    final stores = ref.watch(allSupermarketsProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: const Text('طلبات البضاعة')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductRequestEditor())),
        icon: const Icon(Icons.add),
        label: const Text('طلب جديد'),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider).kick(),
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
          if (list.isEmpty) const EmptyState('لا توجد طلبات بعد'),
          for (final r in list) _RequestCard(r: r, store: stores[r.supermarketId]),
          LoadMoreButton(visible: list.length >= _limit, onTap: () => setState(() => _limit += 30)),
        ]),
      ),
    );
  }
}

class _RequestCard extends ConsumerWidget {
  const _RequestCard({required this.r, this.store});
  final ProductRequest r;
  final Supermarket? store;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = jsonDecode(r.itemsJson) as List;
    final formal = r.type == 'formal_order';
    final step = requestStatuses.indexOf(r.status);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: formal ? AppTheme.alertRed.withValues(alpha: 0.5) : AppTheme.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            if (formal) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: AppTheme.alertRed, borderRadius: BorderRadius.circular(4)),
                child: const Text('FORMAL', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(formal ? 'أمر شراء ${r.poNumber ?? ''}' : 'طلب بضاعة',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
            StatusChip(requestStatusAr[r.status] ?? r.status, r.status == 'rejected' ? AppTheme.alertRed : AppTheme.primary),
            const SizedBox(width: 6),
            SyncBadge(r.syncState),
          ]),
          const SizedBox(height: 4),
          Text(
            [
              if (store != null) store!.name,
              fmtDate(parseLocal(r.clientTime)),
              if (r.neededBy != null) 'مطلوب قبل ${r.neededBy}',
            ].join(' • '),
            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
          ),
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(items.map((i) => '${i['name']} × ${i['qty']}').join('، '), style: const TextStyle(fontSize: 12)),
            ),
          if ((r.notes ?? '').isNotEmpty) Text(r.notes!, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          if (r.statusNote != null && r.statusNote!.isNotEmpty)
            Text('ملاحظة المستودع: ${r.statusNote}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          if (r.status != 'rejected' && r.syncState == 'synced') ...[
            const SizedBox(height: 10),
            Row(children: [
              for (var i = 0; i < requestStatuses.length; i++) ...[
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: i <= step ? AppTheme.primary : AppTheme.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                if (i < requestStatuses.length - 1) const SizedBox(width: 3),
              ],
            ]),
          ],
          if (r.syncState == 'rejected')
            RejectedNote(r.syncError, onDiscard: () => ref.read(repoProvider).discardRejected('product_requests', r.id)),
        ]),
      ),
    );
  }
}

class ProductRequestEditor extends ConsumerStatefulWidget {
  const ProductRequestEditor({super.key});
  @override
  ConsumerState<ProductRequestEditor> createState() => _ProductRequestEditorState();
}

class _ProductRequestEditorState extends ConsumerState<ProductRequestEditor> {
  bool _formal = false;
  final _qty = <String, int>{};
  final _att = <PendingFile>[];
  final _po = TextEditingController();
  final _contact = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  String? _storeId;
  DateTime? _neededBy;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _storeId = ref.read(openAttendanceProvider).value?.supermarketId;
  }

  @override
  void dispose() {
    for (final c in [_po, _contact, _phone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(List<Product> products, String? storeId) async {
    setState(() => _busy = true);
    try {
      await ref.read(repoProvider).submitProductRequest(
            formal: _formal,
            supermarketId: storeId,
            items: [
              for (final p in products)
                if ((_qty[p.id] ?? 0) > 0) LineItem(p.id, p.name, _qty[p.id]!, p.price)
            ],
            notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
            neededBy: _neededBy,
            poNumber: _formal ? _po.text : null,
            contactName: _formal ? _contact.text : null,
            contactPhone: _formal ? _phone.text : null,
            attachments: _formal ? _att : const [],
          );
      if (!mounted) return;
      showOk(context, _formal ? 'تم حفظ أمر الشراء العاجل ✓ سيتم إشعار المستودع والإدارة فور المزامنة' : 'تم حفظ الطلب ✓');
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

    return Scaffold(
      appBar: AppBar(title: const Text('طلب جديد')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('طلب عادي'), icon: Icon(Icons.inventory_2_outlined)),
            ButtonSegment(value: true, label: Text('أمر شراء رسمي'), icon: Icon(Icons.priority_high)),
          ],
          selected: {_formal},
          onSelectionChanged: (s) => setState(() => _formal = s.first),
        ),
        if (_formal)
          Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
            child: const Text('أمر الشراء الرسمي أولوية عالية: يتطلب رقم PO وبيانات مسؤول السوبرماركت وصورة الوثيقة.',
                style: TextStyle(fontSize: 12, color: AppTheme.alertRed)),
          ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: storeId,
          isExpanded: true,
          decoration: InputDecoration(labelText: _formal ? 'السوبرماركت *' : 'السوبرماركت', prefixIcon: const Icon(Icons.storefront)),
          items: [for (final s in stores) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))],
          onChanged: (v) => setState(() => _storeId = v),
        ),
        if (_formal) ...[
          const SizedBox(height: 10),
          TextField(controller: _po, decoration: const InputDecoration(labelText: 'رقم أمر الشراء (PO) *', prefixIcon: Icon(Icons.numbers))),
          const SizedBox(height: 10),
          TextField(controller: _contact, decoration: const InputDecoration(labelText: 'اسم مسؤول السوبرماركت *', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 10),
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'هاتف المسؤول *', prefixIcon: Icon(Icons.phone)),
          ),
        ],
        const SizedBox(height: 10),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event),
          title: Text(_neededBy == null ? 'تاريخ التسليم المطلوب (اختياري)' : 'التسليم قبل: ${fmtDate(_neededBy)}'),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 90)),
              initialDate: _neededBy ?? DateTime.now().add(const Duration(days: 1)),
            );
            if (d != null) setState(() => _neededBy = d);
          },
        ),
        const SectionTitle('الأصناف'),
        if (products.isEmpty) const EmptyState('لم يتم تحميل الكتالوج بعد'),
        for (final p in products)
          Card(
            margin: const EdgeInsets.only(bottom: 6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    if (p.unit != null) Text(p.unit!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                  ]),
                ),
                QtyStepper(qty: _qty[p.id] ?? 0, onChanged: (v) => setState(() => _qty[p.id] = v)),
              ]),
            ),
          ),
        if (_formal) ...[
          SectionTitle('صورة أمر الشراء * (${_att.length})',
              trailing: TextButton.icon(
                onPressed: () async {
                  final p = await pickPhoto(context);
                  if (p != null) setState(() => _att.add(PendingFile(p)));
                },
                icon: const Icon(Icons.attach_file, size: 18),
                label: const Text('إرفاق'),
              )),
          if (_att.isNotEmpty)
            SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _att.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => LocalThumb(_att[i].localPath, onRemove: () => setState(() => _att.removeAt(i))),
              ),
            ),
        ],
        const SizedBox(height: 12),
        TextField(controller: _notes, maxLines: 2, decoration: const InputDecoration(labelText: 'ملاحظات', prefixIcon: Icon(Icons.edit_note))),
        const SizedBox(height: 16),
        BusyButton(
          label: _formal ? 'إرسال أمر الشراء العاجل' : 'إرسال الطلب',
          busy: _busy,
          color: _formal ? AppTheme.alertRed : null,
          icon: Icons.send,
          onPressed: () => _submit(products, storeId),
        ),
      ]),
    );
  }
}
