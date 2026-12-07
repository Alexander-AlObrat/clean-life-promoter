// lib/features/splash/splash_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/auth/session_manager.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../main.dart';
import '../auth/auth_screen.dart';
import '../home/home_screen.dart';

/// Stops sync and session guards (before any logout, voluntary or forced).
void leaveApp(WidgetRef ref) {
  SessionManager.instance.stopMonitoring();
  final sync = ref.read(syncProvider);
  sync.onAccountRejected = null;
  sync.stop();
  _authSub?.cancel();
  _authSub = null;
}

/// Starts sync + session guards and opens the home screen.
Future<void> enterApp(WidgetRef ref) async {
  SessionManager.instance.startMonitoring();
  final sync = ref.read(syncProvider);
  final auth = ref.read(authProvider);
  sync.onAccountRejected = (code) async {
    SessionManager.instance.stopMonitoring();
    sync.onAccountRejected = null;
    sync.stop();
    await _authSub?.cancel();
    _authSub = null;
    // keep unsent rows: if the account is re-enabled nothing is lost
    await auth.logout(keepData: true);
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const AuthScreen(message: 'تم إيقاف الحساب أو فصله من الإدارة. راجع المشرف.')),
      (_) => false,
    );
  };
  _authSub?.cancel();
  _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((s) {
    // refresh token revoked on the server (password reset / account banned)
    if (s.event == AuthChangeEvent.signedOut && sync.online) {
      sync.onAccountRejected?.call('SIGNED_OUT');
    }
  }, onError: (_) {});
  sync.start();
  navigatorKey.currentState?.pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const HomeScreen()), (_) => false);
}

StreamSubscription<AuthState>? _authSub;

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _route());
  }

  Future<void> _route() async {
    // Brief splash delay to show branding cleanly
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
            child: const Center(
              child: Text('CL', style: TextStyle(color: AppTheme.primaryDark, fontSize: 40, fontWeight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Clean Life', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          const Text('نظام المروجين الميدانيين', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 32),
          const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)),
        ]),
      ),
    );
  }
}
