// lib/features/attendance/attendance_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/db/app_database.dart';
import '../../core/logic/rules.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/device.dart';
import '../../core/utils/format.dart';
import '../../core/utils/widgets.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key});
  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  String? _storeId;
  int? _shiftIdx;
  bool _busy = false;
  bool _locating = false;
  GpsFix? _fix;
  String? _locError;
  int _limit = 30;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate(silent: true));
  }

  Supermarket? _nearest(List<Supermarket> stores, GpsFix f) {
    Supermarket? best;
    var bestD = double.infinity;
    for (final s in stores) {
      final d = haversineMeters(f.lat, f.lng, s.lat, s.lng);
      if (d < bestD) {
        bestD = d;
        best = s;
      }
    }
    return best;
  }

  Future<GpsFix?> _locate({bool silent = false}) async {
    setState(() {
      _locating = true;
      _locError = null;
    });
    try {
      final f = await getLocation(requestPermission: !silent);
      if (!mounted) return f;
      setState(() => _fix = f);
      final stores = ref.read(assignedSupermarketsProvider).value ?? const [];
      if (f != null && _storeId == null && stores.isNotEmpty) {
        setState(() => _storeId = _nearest(stores, f)?.id);
      }
      if (f == null) setState(() => _locError = 'تعذر تحديد الموقع. اخرج لمكان مفتوح وحاول مجدداً.');
      return f;
    } catch (e) {
      if (mounted) setState(() => _locError = e.toString());
      return null;
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _verifyBiometricForAttendance({required String reason}) async {
    final la = LocalAuthentication();
    try {
      final supported = await la.isDeviceSupported() && await la.canCheckBiometrics;
      if (supported) {
        final ok = await la.authenticate(
          localizedReason: reason,
          options: const AuthenticationOptions(stickyAuth: true, biometricOnly: false),
        );
        if (!ok) {
          throw Exception('تم إلغاء أو فشل التحقق من البصمة. لم يتم استكمال العملية.');
        }
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('فشل التحقق من الهوية: $e');
    }
  }

  Future<void> _signIn(Supermarket store, Shift shift) async {
    setState(() => _busy = true);
    try {
      // 1. Shift eligibility check (Issue 4)
      if (!isShiftEligibleForSignIn(shift, DateTime.now())) {
        throw Exception('لا يمكن تسجيل الحضور لهذه الفترة لأنها انتهت أو يتبقى 30 دقيقة أو أقل على انتهائها.');
      }

      // 2. Strict Location check (Issue 5)
      final locationEnabled = await Geolocator.isLocationServiceEnabled();
      if (!locationEnabled) {
        throw Exception('خدمة الموقع الجغرافي (GPS) متوقفة في جهازك. يجب تشغيل الموقع أولاً لتتمكن من تسجيل الحضور.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        throw Exception('يجب منح إذن الوصول إلى الموقع الجغرافي لتسجيل الحضور.');
      }

      // 3. Biometric check strictly on attendance button press (Issue 1)
      await _verifyBiometricForAttendance(reason: 'تأكيد الهوية بالبصمة لتسجيل الحضور في ${store.name}');

      final fix = await _locate();
      if (fix == null) {
        throw Exception('تعذر تحديد موقعك الحالي. تأكد من تفعيل خدمة GPS وتوفر إشارة الموقع ثم حاول مجدداً.');
      }

      final online = ref.read(connectivityProvider).value ?? true;
      final d = haversineMeters(fix.lat, fix.lng, store.lat, store.lng);
      if (d > store.radiusM) {
        if (online) {
          throw Exception('أنت خارج نطاق ${store.name} (${d.round()} م، المسموح ${store.radiusM} م). '
              'اقترب من السوبرماركت ثم حاول مجدداً.');
        }
        if (!mounted) return;
        final go = await confirm(context, 'خارج النطاق',
            'تبعد ${d.round()} م عن السوبرماركت. لا يوجد اتصال، سيتم الحفظ وتعليم السجل للمراجعة من المشرف. متابعة؟');
        if (!go) return;
      }

      String? selfie;
      final selfieRequired = '${ref.read(settingsProvider).value?['selfie_required'] ?? 'false'}' == 'true';
      if (selfieRequired) {
        if (!mounted) return;
        selfie = await pickPhoto(context, cameraOnly: true);
        if (selfie == null) throw Exception('الصورة الشخصية مطلوبة لتسجيل الحضور');
      }

      final row = await ref.read(repoProvider).signIn(
            supermarket: store,
            shift: shift,
            lat: fix.lat,
            lng: fix.lng,
            offline: !online,
            mocked: fix.mocked,
            selfieLocalPath: selfie,
            checkShiftEligibility: true,
          );
      if (mounted) {
        showOk(context, 'تم تسجيل الحضور ${fmtTime(parseLocal(row.inClientTime))}'
            '${row.late ? ' — متأخر ${row.lateMinutes} دقيقة' : ''}${online ? '' : ' (سيُرسل عند توفر الاتصال)'}');
      }
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut(AttendanceData open, Shift? shift) async {
    final now = DateTime.now();
    final early = shift != null && now.hour * 60 + now.minute < shift.endMinutes && shift.endMinutes > shift.startMinutes;
    final go = await confirm(
      context,
      'تأكيد الانصراف',
      early ? 'نهاية ${shift.name} الساعة ${shift.end}. الانصراف الآن يُعد خروجاً مبكراً. متابعة؟' : 'هل تريد تسجيل الانصراف الآن؟',
      ok: 'تسجيل الانصراف',
      danger: true,
    );
    if (!go) return;
    setState(() => _busy = true);
    try {
      // 1. Strict Location check (Issue 5)
      final locationEnabled = await Geolocator.isLocationServiceEnabled();
      if (!locationEnabled) {
        throw Exception('خدمة الموقع الجغرافي (GPS) متوقفة في جهازك. يجب تشغيل الموقع لتسجيل الانصراف.');
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        throw Exception('يجب منح إذن الوصول إلى الموقع الجغرافي لتسجيل الانصراف.');
      }

      // 2. Biometric check strictly on attendance button press (Issue 1)
      await _verifyBiometricForAttendance(reason: 'تأكيد الهوية بالبصمة لتسجيل الانصراف');

      final fix = await getLocation(requestPermission: false);
      await ref.read(repoProvider).signOut(open, lat: fix?.lat, lng: fix?.lng);
      final mins = now.difference(DateTime.parse(open.inClientTime).toLocal()).inMinutes;
      if (mounted) showOk(context, 'تم تسجيل الانصراف — مدة الدوام ${fmtDuration(mins)}');
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stores = ref.watch(assignedSupermarketsProvider).value ?? const <Supermarket>[];
    final allStores = ref.watch(allSupermarketsProvider).value ?? const {};
    final shifts = ref.watch(shiftsProvider);
    final open = ref.watch(openAttendanceProvider).value;
    final history = ref.watch(attendanceProvider(_limit)).value ?? const <AttendanceData>[];

    final now = DateTime.now();
    final shiftIdx = _shiftIdx ?? suggestShift(shifts, now).idx;
    final shift = shifts.firstWhere((s) => s.idx == shiftIdx, orElse: () => shifts.first);
    final isCurrentShiftEligible = isShiftEligibleForSignIn(shift, now);
    final store = stores.where((s) => s.id == _storeId).firstOrNull ?? stores.firstOrNull;
    final dist = (_fix != null && store != null) ? haversineMeters(_fix!.lat, _fix!.lng, store.lat, store.lng) : null;
    final inside = dist != null && store != null && dist <= store.radiusM;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الحضور والانصراف'),
        actions: [
          IconButton(
            tooltip: 'تحديد موقعي',
            onPressed: _locating ? null : () => _locate(),
            icon: const Icon(Icons.my_location),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(syncProvider).kick(),
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (open != null) ...[
            _OpenCard(
              open: open,
              store: allStores[open.supermarketId],
              shift: shifts.where((s) => s.idx == open.shiftIdx).firstOrNull,
              busy: _busy,
              onSignOut: () => _signOut(open, shifts.where((s) => s.idx == open.shiftIdx).firstOrNull),
            ),
          ] else if (stores.isEmpty) ...[
            const EmptyState('لا توجد سوبرماركتات مُسندة إليك. تواصل مع المشرف ثم اسحب للتحديث.', icon: Icons.store_outlined),
          ] else ...[
            if (shifts.isNotEmpty) ...[
              const Text('الفترة', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, runSpacing: 6, children: [
                for (final s in shifts)
                  ChoiceChip(
                    label: Text(
                      '${s.name} (${s.start}-${s.end})${!isShiftEligibleForSignIn(s, now) ? ' (مغلقة)' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: !isShiftEligibleForSignIn(s, now) ? AppTheme.textMuted : null,
                      ),
                    ),
                    selected: s.idx == shiftIdx,
                    avatar: !isShiftEligibleForSignIn(s, now)
                        ? const Icon(Icons.block, size: 14, color: AppTheme.alertRed)
                        : null,
                    onSelected: (_) {
                      if (!isShiftEligibleForSignIn(s, now)) {
                        showErr(context, 'انتهت فترة ${s.name} أو يتبقى 30 دقيقة أو أقل على انتهائها (${s.end})، لا يمكن اختيارها.');
                        return;
                      }
                      setState(() => _shiftIdx = s.idx);
                    },
                  ),
              ]),
              const SizedBox(height: 12),
            ],
            DropdownButtonFormField<String>(
              value: store?.id,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'السوبرماركت', prefixIcon: Icon(Icons.storefront)),
              items: [for (final s in stores) DropdownMenuItem(value: s.id, child: Text(s.name, overflow: TextOverflow.ellipsis))],
              onChanged: (v) => setState(() => _storeId = v),
            ),
            const SizedBox(height: 12),
            _GeoBanner(locating: _locating, error: _locError, dist: dist, inside: inside, radius: store?.radiusM, fix: _fix),
            const SizedBox(height: 16),
            if (!isCurrentShiftEligible) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.alertRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.alertRed.withValues(alpha: 0.4)),
                ),
                child: Row(children: [
                  const Icon(Icons.warning_amber_rounded, color: AppTheme.alertRed, size: 22),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'فترة ${shift.name} انتهت أو يتبقى 30 دقيقة أو أقل على انتهائها (${shift.end}). لا يمكن تسجيل الحضور لها.',
                      style: const TextStyle(color: AppTheme.alertRed, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 12),
            ],
            BusyButton(
              label: isCurrentShiftEligible ? 'تسجيل الحضور — ${shift.name}' : 'الفترة غير متاحة للتسجيل',
              busy: _busy,
              icon: Icons.login,
              onPressed: (store == null || !isCurrentShiftEligible) ? null : () => _signIn(store, shift),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('بداية الفترة ${shift.start} • نهايتها ${shift.end}',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
            ),
          ],
          const SectionTitle('سجل الحضور'),
          if (history.isEmpty) const EmptyState('لا توجد سجلات حضور بعد'),
          for (final a in history) _HistoryTile(a: a, store: allStores[a.supermarketId], shifts: shifts),
          LoadMoreButton(visible: history.length >= _limit, onTap: () => setState(() => _limit += 30)),
        ]),
      ),
    );
  }
}

class _OpenCard extends StatelessWidget {
  const _OpenCard({required this.open, required this.store, required this.shift, required this.busy, required this.onSignOut});
  final AttendanceData open;
  final Supermarket? store;
  final Shift? shift;
  final bool busy;
  final VoidCallback onSignOut;
  @override
  Widget build(BuildContext context) {
    final since = parseLocal(open.inClientTime);
    final mins = since == null ? 0 : DateTime.now().difference(since).inMinutes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
          const Icon(Icons.check_circle, size: 52, color: AppTheme.primary),
          const SizedBox(height: 8),
          Text('${shift?.name ?? 'الدوام'} نشط', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          Text(store?.name ?? '', style: const TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 4),
          Text('منذ ${fmtTime(since)} • ${fmtDuration(mins)}', style: const TextStyle(fontSize: 12)),
          if (open.late) ...[
            const SizedBox(height: 6),
            StatusChip('متأخر ${open.lateMinutes} دقيقة', AppTheme.warnYellow),
          ],
          const SizedBox(height: 16),
          BusyButton(label: 'تسجيل الانصراف', busy: busy, onPressed: onSignOut, color: AppTheme.alertRed, icon: Icons.logout),
        ]),
      ),
    );
  }
}

class _GeoBanner extends StatelessWidget {
  const _GeoBanner({required this.locating, this.error, this.dist, required this.inside, this.radius, this.fix});
  final bool locating, inside;
  final String? error;
  final double? dist;
  final int? radius;
  final GpsFix? fix;
  @override
  Widget build(BuildContext context) {
    final color = error != null ? AppTheme.alertRed : (inside ? AppTheme.primary : AppTheme.warnYellow);
    final text = locating
        ? 'جارٍ تحديد موقعك...'
        : error ??
            (dist == null
                ? 'اضغط زر الموقع لتحديد موقعك'
                : inside
                    ? 'أنت داخل نطاق السوبرماركت ✓ (${dist!.round()} م)'
                    : 'أنت خارج النطاق: ${dist!.round()} م (المسموح $radius م)');
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(children: [
        Icon(inside ? Icons.verified : Icons.location_searching, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(text, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
            if (fix?.mocked == true)
              const Text('تنبيه: تم اكتشاف موقع وهمي، سيتم إبلاغ المشرف',
                  style: TextStyle(fontSize: 11, color: AppTheme.alertRed)),
            if (fix?.lastKnown == true)
              const Text('آخر موقع معروف (قد لا يكون دقيقاً)', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
          ]),
        ),
      ]),
    );
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.a, required this.store, required this.shifts});
  final AttendanceData a;
  final Supermarket? store;
  final List<Shift> shifts;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inT = parseLocal(a.inClientTime);
    final outT = parseLocal(a.outClientTime);
    final shiftName = shifts.where((s) => s.idx == a.shiftIdx).firstOrNull?.name ?? 'فترة ${a.shiftIdx}';
    final (label, color) = switch (a.status) {
      'open' => ('نشط', AppTheme.primary),
      'incomplete' => ('لم يُسجل انصراف', AppTheme.alertRed),
      _ => ('مكتمل', AppTheme.textMuted),
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
              child: Text('${fmtDate(inT)} • $shiftName',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
            if (a.late) Padding(padding: const EdgeInsets.only(left: 6), child: StatusChip('متأخر', AppTheme.warnYellow)),
            if (a.flagged) const Padding(padding: EdgeInsets.only(left: 6), child: StatusChip('للمراجعة', AppTheme.alertRed)),
            StatusChip(label, color),
            const SizedBox(width: 6),
            SyncBadge(a.syncState),
          ]),
          const SizedBox(height: 4),
          Text(
            '${store?.name ?? ''}\nحضور ${fmtTime(inT)} • انصراف ${fmtTime(outT)}'
            '${a.minutes != null ? ' • ${fmtDuration(a.minutes!)}' : ''}',
            style: const TextStyle(fontSize: 12, color: AppTheme.textMuted, height: 1.5),
          ),
          if (a.syncState == 'rejected')
            RejectedNote(a.syncError, onDiscard: () => ref.read(repoProvider).discardRejected('attendance', a.id)),
        ]),
      ),
    );
  }
}
