// lib/core/auth/session_manager.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../features/auth/auth_screen.dart';
import '../../main.dart';

class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  static const Duration timeoutDuration = Duration(minutes: 5);

  DateTime? _lastActivityTime;
  Timer? _timer;
  bool _isLocked = true;
  bool _isMonitoring = false;

  bool get isLocked => _isLocked;

  /// Start monitoring user activity once the user enters the app.
  void startMonitoring() {
    _isMonitoring = true;
    _isLocked = false;
    recordActivity();
  }

  /// Stop monitoring when user voluntarily logs out or leaves the app.
  void stopMonitoring() {
    _isMonitoring = false;
    _isLocked = true;
    _timer?.cancel();
    _timer = null;
    _lastActivityTime = null;
  }

  /// Called on user interaction (tap, scroll, etc.)
  void recordActivity() {
    if (!_isMonitoring || _isLocked) return;
    _lastActivityTime = DateTime.now();
    _resetTimer();
  }

  void unlock() {
    _isLocked = false;
    startMonitoring();
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(timeoutDuration, _onTimeout);
  }

  void _onTimeout() {
    if (!_isMonitoring || _isLocked) return;
    lock(reason: 'انتهت الجلسة بسبب عدم النشاط لمدة 5 دقائق. يرجى تسجيل الدخول مجدداً.');
  }

  /// Check elapsed inactivity when app resumes from background.
  void checkResume() {
    if (!_isMonitoring || _isLocked) return;
    if (_lastActivityTime != null) {
      final elapsed = DateTime.now().difference(_lastActivityTime!);
      if (elapsed >= timeoutDuration) {
        lock(reason: 'انتهت الجلسة بسبب عدم النشاط لمدة 5 دقائق. يرجى تسجيل الدخول مجدداً.');
        return;
      }
    }
    recordActivity();
  }

  /// Lock session and redirect to AuthScreen
  void lock({String? reason}) {
    _isLocked = true;
    _timer?.cancel();
    _timer = null;
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => AuthScreen(message: reason)),
      (_) => false,
    );
  }
}
