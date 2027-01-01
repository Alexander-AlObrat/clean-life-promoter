// lib/features/auth/auth_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/auth/demo_seeder.dart';
import '../../core/auth/session_manager.dart';
import '../../core/config/app_config.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/widgets.dart';
import '../splash/splash_screen.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.message});
  final String? message;
  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  bool _canBiometric = false;

  @override
  void initState() {
    super.initState();
    if (widget.message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => showErr(context, widget.message!));
    }
    _initDefaults();
  }

  Future<void> _initDefaults() async {
    final auth = ref.read(authProvider);
    final hasSession = await auth.hasLocalSession();
    final profile = await auth.cachedProfile();
    if (profile != null && profile['phone'] != null && _phone.text.isEmpty) {
      if (mounted) setState(() => _phone.text = '${profile['phone']}');
    }
    if (hasSession) {
      final la = LocalAuthentication();
      try {
        final supported = await la.isDeviceSupported() && await la.canCheckBiometrics;
        if (mounted) setState(() => _canBiometric = supported);
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _phone.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    try {
      final auth = ref.read(authProvider);
      final profile = await auth.login(_phone.text, _pass.text);
      if (!mounted) return;
      if (profile['must_change_password'] == true) {
        final changed = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => const ChangePasswordDialog(mandatory: true),
        );
        if (changed != true) {
          await auth.logout();
          return;
        }
      }
      SessionManager.instance.unlock();
      await _explainAndAskPermissions();
      if (!mounted) return;
      await enterApp(ref);
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _loginWithBiometrics() async {
    FocusScope.of(context).unfocus();
    final la = LocalAuthentication();
    try {
      final ok = await la.authenticate(
        localizedReason: 'تأكيد الهوية بالبصمة للدخول إلى Clean Life',
        options: const AuthenticationOptions(stickyAuth: true, biometricOnly: false),
      );
      if (!ok) return;
      setState(() => _busy = true);
      final auth = ref.read(authProvider);
      if (!await auth.hasLocalSession()) {
        throw Exception('لا توجد جلسة محفوظة على هذا الجهاز. يرجى الدخول بكلمة المرور أولاً.');
      }
      SessionManager.instance.unlock();
      await _explainAndAskPermissions();
      if (!mounted) return;
      await enterApp(ref);
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enterDemo() async {
    setState(() => _busy = true);
    try {
      await DemoSeeder.seedIfNeeded(ref.read(databaseProvider));
      SessionManager.instance.unlock();
      if (!mounted) return;
      await enterApp(ref);
    } catch (e) {
      if (mounted) showErr(context, e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// First run: short Arabic explanation before the OS permission prompt (SPEC T05).
  Future<void> _explainAndAskPermissions() async {
    final perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.always || perm == LocationPermission.whileInUse) return;
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('أذونات مطلوبة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        content: const Text(
          '• الموقع: للتحقق من وجودك في السوبرماركت عند تسجيل الحضور والانصراف فقط (لا يتم تتبعك بشكل مستمر).\n'
          '• الكاميرا: لتصوير الرفوف وأوامر الشراء.',
          style: TextStyle(fontSize: 13, height: 1.6),
        ),
        actions: [ElevatedButton(onPressed: () => Navigator.pop(ctx), child: const Text('متابعة'))],
      ),
    );
    try {
      await Geolocator.requestPermission();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.eco_rounded, size: 72, color: AppTheme.primary),
              const SizedBox(height: 12),
              const Text('Clean Life',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppTheme.primaryDark)),
              const Text('بوابة المروجين الميدانيين',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: AutofillGroup(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      TextField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textDirection: TextDirection.ltr,
                        autofillHints: const [AutofillHints.telephoneNumber],
                        decoration: const InputDecoration(
                          labelText: 'رقم الهاتف',
                          hintText: '77xxxxxxx',
                          prefixIcon: Icon(Icons.phone_android),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _pass,
                        obscureText: _obscure,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => _login(),
                        decoration: InputDecoration(
                          labelText: 'كلمة المرور',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      BusyButton(label: 'تسجيل الدخول', busy: _busy, onPressed: _login, icon: Icons.login),
                      if (AppConfig.isDemoMode) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: AppTheme.accent, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.play_circle_outline, color: AppTheme.accent, size: 24),
                          label: const Text('تجربة النسخة التجريبية (Demo)',
                              style: TextStyle(color: AppTheme.accent, fontSize: 14, fontWeight: FontWeight.bold)),
                          onPressed: _busy ? null : _enterDemo,
                        ),
                      ],
                      if (_canBiometric) ...[
                        const SizedBox(height: 16),
                        Row(children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            child: Text('أو الدخول السريع', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ]),
                        const SizedBox(height: 14),
                        OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(color: AppTheme.primary, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.fingerprint, color: AppTheme.primary, size: 26),
                          label: const Text('الدخول بالبصمة (Passkey)',
                              style: TextStyle(color: AppTheme.primary, fontSize: 14, fontWeight: FontWeight.bold)),
                          onPressed: _busy ? null : _loginWithBiometrics,
                        ),
                      ],
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'أول تسجيل دخول يحتاج اتصالاً بالإنترنت، وبعدها يعمل التطبيق بدون اتصال.\nلنسيان كلمة المرور تواصل مع مشرفك.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: AppTheme.textMuted, height: 1.6),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class ChangePasswordDialog extends ConsumerStatefulWidget {
  const ChangePasswordDialog({super.key, this.mandatory = false});
  final bool mandatory;
  @override
  ConsumerState<ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends ConsumerState<ChangePasswordDialog> {
  final _current = TextEditingController();
  final _a = TextEditingController();
  final _b = TextEditingController();
  bool _busy = false;
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  String? _err;

  @override
  void dispose() {
    _current.dispose();
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_current.text.isEmpty) {
      return setState(() => _err = 'يرجى إدخال كلمة المرور الحالية');
    }
    if (_a.text.length < 6) {
      return setState(() => _err = 'كلمة المرور الجديدة يجب ألا تقل عن 6 خانات');
    }
    if (_a.text != _b.text) {
      return setState(() => _err = 'كلمتا المرور الجديدتان غير متطابقتين');
    }
    if (_current.text == _a.text) {
      return setState(() => _err = 'كلمة المرور الجديدة يجب أن تكون مختلفة عن الحالية');
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await ref.read(authProvider).changePassword(
            currentPassword: _current.text,
            newPassword: _a.text,
          );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.mandatory ? 'تعيين كلمة مرور جديدة' : 'تغيير كلمة المرور',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (widget.mandatory)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('كلمة المرور الحالية مؤقتة من الإدارة. يجب تعيين كلمة مرور خاصة بك.',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
            ),
          TextField(
            controller: _current,
            obscureText: _obscureCurrent,
            decoration: InputDecoration(
              labelText: 'كلمة المرور الحالية',
              prefixIcon: const Icon(Icons.lock_clock_outlined),
              suffixIcon: IconButton(
                icon: Icon(_obscureCurrent ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _a,
            obscureText: _obscureNew,
            decoration: InputDecoration(
              labelText: 'كلمة المرور الجديدة',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscureNew ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _b,
            obscureText: _obscureConfirm,
            decoration: InputDecoration(
              labelText: 'تأكيد كلمة المرور الجديدة',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
          if (_err != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(_err!, style: const TextStyle(color: AppTheme.alertRed, fontSize: 12)),
            ),
        ]),
      ),
      actions: [
        TextButton(onPressed: _busy ? null : () => Navigator.pop(context, false), child: Text(widget.mandatory ? 'خروج' : 'إلغاء')),
        ElevatedButton(onPressed: _busy ? null : _save, child: Text(_busy ? '...' : 'حفظ')),
      ],
    );
  }
}
