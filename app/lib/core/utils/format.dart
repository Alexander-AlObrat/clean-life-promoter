// lib/core/utils/format.dart
const currency = 'ر.ي';

String money(num? v, {bool withCurrency = true}) {
  final n = (v ?? 0).round();
  final neg = n < 0;
  final s = n.abs().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
  return '${neg ? '-' : ''}$s${withCurrency ? ' $currency' : ''}';
}

DateTime? parseLocal(String? iso) {
  if (iso == null || iso.isEmpty) return null;
  return DateTime.tryParse(iso)?.toLocal();
}

String two(int v) => v.toString().padLeft(2, '0');

String fmtDate(DateTime? d) => d == null ? '--' : '${d.year}/${two(d.month)}/${two(d.day)}';

String fmtTime(DateTime? d) {
  if (d == null) return '--:--';
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  return '$h:${two(d.minute)} ${d.hour >= 12 ? 'م' : 'ص'}';
}

String fmtDateTime(DateTime? d) => d == null ? '--' : '${fmtDate(d)} ${fmtTime(d)}';

String fmtDuration(int minutes) {
  final h = minutes ~/ 60, m = minutes % 60;
  if (h == 0) return '$m دقيقة';
  return m == 0 ? '$h ساعة' : '$h س $m د';
}

String todayKey([DateTime? d]) {
  final n = d ?? DateTime.now();
  return '${n.year}-${two(n.month)}-${two(n.day)}';
}

const arMonths = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

String fmtMonth(String yyyyMm) {
  final p = yyyyMm.split('-');
  if (p.length < 2) return yyyyMm;
  final m = int.tryParse(p[1]) ?? 1;
  return '${arMonths[(m - 1).clamp(0, 11)]} ${p[0]}';
}
