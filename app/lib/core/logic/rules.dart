// lib/core/logic/rules.dart
// Pure business rules (no Flutter / IO) so they are unit-testable.
// The SERVER is the source of truth (SPEC §0.8); these are UX pre-checks and
// local estimates that mirror the SQL in supabase/FULL_DATABASE_SETUP.sql.
import 'dart:math';

/// Great-circle distance in meters (same formula as SQL `haversine_distance`).
double haversineMeters(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371000.0;
  double rad(double d) => d * pi / 180.0;
  final dLat = rad(lat2 - lat1);
  final dLon = rad(lon2 - lon1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(rad(lat1)) * cos(rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}

/// Sync retry delay in seconds: min(2^attempts * 5s, 15 min) (SPEC §4).
int backoffSeconds(int attempts) => min(pow(2, attempts) * 5, 900).toInt();

/// A work shift configured by management (profiles.shifts json).
class Shift {
  final int idx;
  final String name;
  final String start; // "HH:mm"
  final String end;
  const Shift(this.idx, this.name, this.start, this.end);

  factory Shift.fromJson(Map<String, dynamic> j) => Shift(
        (j['idx'] as num?)?.toInt() ?? 1,
        (j['name'] ?? 'فترة ${j['idx'] ?? 1}').toString(),
        _hhmm(j['start']?.toString() ?? '09:00'),
        _hhmm(j['end']?.toString() ?? '17:00'),
      );

  static String _hhmm(String s) {
    final p = s.split(':');
    final h = int.tryParse(p[0]) ?? 0;
    final m = p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }

  int get startMinutes => _toMin(start);
  int get endMinutes => _toMin(end);
  static int _toMin(String s) {
    final p = s.split(':');
    return (int.tryParse(p[0]) ?? 0) * 60 + (p.length > 1 ? int.tryParse(p[1]) ?? 0 : 0);
  }

  static const fallback = Shift(1, 'فترة كاملة', '09:00', '17:00');

  static List<Shift> listFrom(dynamic raw) {
    if (raw is List && raw.isNotEmpty) {
      final list = raw.whereType<Map>().map((e) => Shift.fromJson(Map<String, dynamic>.from(e))).toList()
        ..sort((a, b) => a.idx.compareTo(b.idx));
      if (list.isNotEmpty) return list;
    }
    return const [fallback];
  }
}

/// Minutes late relative to the shift start (0 if on time / early).
/// Mirrors the server: very large values (> 12h) mean "before a later shift".
int lateMinutes(DateTime localSignIn, Shift shift) {
  final m = localSignIn.hour * 60 + localSignIn.minute - shift.startMinutes;
  if (m <= 0 || m > 12 * 60) return 0;
  return m;
}

bool isLate(DateTime localSignIn, Shift shift, int graceMinutes) =>
    lateMinutes(localSignIn, shift) > graceMinutes;

/// Minutes remaining before the shift ends (negative if ended).
int shiftRemainingMinutes(Shift shift, DateTime now) {
  final m = now.hour * 60 + now.minute;
  final start = shift.startMinutes;
  var end = shift.endMinutes;
  var current = m;
  if (end <= start) {
    end += 24 * 60;
    if (current < start - 12 * 60) {
      current += 24 * 60;
    }
  }
  return end - current;
}

/// A shift is eligible for sign-in if it has not ended and has MORE than 30 minutes remaining.
bool isShiftEligibleForSignIn(Shift shift, DateTime now) =>
    shiftRemainingMinutes(shift, now) > 30;

/// Picks the shift that best matches "now":
/// Prioritizes eligible shifts (> 30 min remaining) in progress or upcoming,
/// falling back to the nearest shift if none are eligible.
Shift suggestShift(List<Shift> shifts, DateTime now) {
  if (shifts.isEmpty) return Shift.fallback;
  final m = now.hour * 60 + now.minute;

  // 1. In-progress and eligible (> 30 min left)
  for (final s in shifts) {
    if (isShiftEligibleForSignIn(s, now)) {
      final end = s.endMinutes <= s.startMinutes ? s.endMinutes + 24 * 60 : s.endMinutes;
      if (m >= s.startMinutes - 60 && m < end) return s;
    }
  }

  // 2. Upcoming and eligible
  for (final s in shifts) {
    if (isShiftEligibleForSignIn(s, now) && m < s.startMinutes) {
      return s;
    }
  }

  // 3. Any upcoming
  for (final s in shifts) {
    if (m < s.startMinutes) return s;
  }

  return shifts.last;
}

/// Remaining advance the promoter may still request (UX pre-check of the
/// server rule in sync_push / advances).
double computeAdvanceAvailable({
  required double? advanceLimit,
  required double basic,
  required double maxPct,
  required double outstanding,
}) {
  final limit = advanceLimit ?? (maxPct / 100.0 * basic);
  return max(0, limit - outstanding);
}

/// Live salary estimate (SPEC §8) — same formula as `payroll_generate`.
class SalaryEstimate {
  final double basic, commissionRate, salesTotal, commission, allowances;
  final int workingDays, attendedDays, absentDays, lateCount;
  final double absenceDeduction, lateDeduction, advancesDeducted, net;

  const SalaryEstimate({
    required this.basic,
    required this.commissionRate,
    required this.salesTotal,
    required this.commission,
    required this.allowances,
    required this.workingDays,
    required this.attendedDays,
    required this.absentDays,
    required this.lateCount,
    required this.absenceDeduction,
    required this.lateDeduction,
    required this.advancesDeducted,
    required this.net,
  });

  double get totalDeductions => absenceDeduction + lateDeduction;

  static SalaryEstimate compute({
    required double basic,
    required double commissionRate,
    required double allowances,
    required double latePenalty,
    required double absencePerDay,
    required int workingDays,
    required double salesTotal,
    required int attendedDays,
    required int lateCount,
    required double paidAdvances,
  }) {
    final commission = _round2(commissionRate * salesTotal);
    final absent = max(0, workingDays - attendedDays);
    final absenceDed = absent * absencePerDay;
    final lateDed = lateCount * latePenalty;
    final net = basic + commission + allowances - absenceDed - lateDed - paidAdvances;
    return SalaryEstimate(
      basic: basic,
      commissionRate: commissionRate,
      salesTotal: salesTotal,
      commission: commission,
      allowances: allowances,
      workingDays: workingDays,
      attendedDays: attendedDays,
      absentDays: absent,
      lateCount: lateCount,
      absenceDeduction: absenceDed,
      lateDeduction: lateDed,
      advancesDeducted: paidAdvances,
      net: _round2(net),
    );
  }

  static double _round2(double v) => (v * 100).roundToDouble() / 100;
}

/// Arabic messages for the stable error codes returned by `sync_push`.
String errorMessageAr(String? code) {
  if (code == null || code.isEmpty) return 'تعذر حفظ العملية على الخادم';
  const map = {
    'ALREADY_OPEN': 'لديك دوام مفتوح بالفعل. سجّل الانصراف أولاً.',
    'NOT_ASSIGNED': 'هذا السوبرماركت غير مُسند إليك من الإدارة.',
    'OUT_OF_RANGE': 'رُفض تسجيل الحضور: أنت خارج النطاق الجغرافي للسوبرماركت.',
    'BAD_TIME': 'وقت الانصراف أقدم من وقت الحضور. تحقق من ساعة الجهاز.',
    'LOCKED': 'لا يمكن تعديل التقرير بعد مراجعته أو بعد انتهاء مهلة التعديل.',
    'NO_ITEMS': 'يجب إضافة صنف واحد على الأقل.',
    'UNKNOWN_PRODUCT': 'أحد الأصناف لم يعد متاحاً في الكتالوج.',
    'FORMAL_INCOMPLETE': 'الطلب الرسمي يتطلب رقم PO وبيانات المسؤول والسوبرماركت ومرفقاً واحداً على الأقل.',
    'BAD_AMOUNT': 'المبلغ غير صحيح.',
    'OVER_LIMIT': 'المبلغ يتجاوز سقف السلفة المتاح لك.',
    'MONTH_LIMIT': 'بلغت الحد الأقصى لعدد طلبات السلف هذا الشهر.',
    'BALANCE_SUFFICIENT': 'رصيد محفظتك يكفي؛ يمكنك طلب سحب بدلاً من السلفة.',
    'INSUFFICIENT_BALANCE': 'المبلغ أكبر من رصيدك المتاح للسحب.',
    'MISSING_FIELDS': 'يرجى تعبئة جميع الحقول المطلوبة.',
    'BAD_PATH': 'مسار المرفق غير صالح.',
    'FORBIDDEN': 'غير مسموح بهذه العملية.',
    'NOT_LINKED': 'الحساب غير مفعّل أو موقوف. راجع الإدارة.',
    'NOT_PROMOTER': 'هذا التطبيق مخصص للمروجين فقط.',
    'UNKNOWN_TABLE': 'نوع بيانات غير مدعوم.',
  };
  if (code.startsWith('SERVER_ERROR')) return 'خطأ في الخادم: ${code.replaceFirst('SERVER_ERROR: ', '')}';
  return map[code] ?? code;
}
