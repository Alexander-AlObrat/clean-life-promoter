// lib/core/auth/auth_service.dart
// Real authentication through Supabase Auth. Promoters log in with their
// phone number, which maps to a synthetic e-mail created by the admin portal
// (Edge Function `admin-users`). No password is ever stored on the device.
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../db/app_database.dart';
import 'secure_local_storage.dart';

class AuthException2 implements Exception {
  final String message;
  AuthException2(this.message);
  @override
  String toString() => message;
}

class AuthService {
  AuthService(this._db);
  final AppDatabase _db;

  /// Keep in sync with supabase/functions/admin-users (PHONE_DOMAIN).
  static const phoneDomain = 'phone.cleanlife.app';

  static String loginToEmail(String input) {
    final s = input.trim();
    if (s.contains('@')) return s.toLowerCase();
    var digits = s.replaceAll(RegExp(r'\D'), '');
    // accept local (77xxxxxxx) and international (+96777xxxxxxx / 0096777...) forms
    if (digits.startsWith('00967')) digits = digits.substring(5);
    if (digits.startsWith('967') && digits.length > 9) digits = digits.substring(3);
    if (digits.startsWith('0')) digits = digits.substring(1);
    return '$digits@$phoneDomain';
  }

  SupabaseClient get _sb => Supabase.instance.client;
  static const _profileKey = 'profile';
  static const _flagKey = 'logged_in_profile';

  /// Cached profile of the logged-in promoter (works offline).
  Future<Map<String, dynamic>?> cachedProfile() async {
    final row = await (_db.select(_db.syncMeta)..where((t) => t.key.equals(_profileKey))).getSingleOrNull();
    if (row == null) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(row.value) as Map);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveProfile(Map<String, dynamic> p) => _db
      .into(_db.syncMeta)
      .insertOnConflictUpdate(SyncMetaCompanion.insert(key: _profileKey, value: jsonEncode(p)));

  /// True if a promoter is logged in on this device (no network needed).
  Future<bool> hasLocalSession() async {
    final flag = await SecureLocalStorage.storage.read(key: _flagKey);
    if (flag == null) return false;
    final p = await cachedProfile();
    return p != null && p['id'] == flag;
  }

  /// Online login. Returns the profile. Throws [AuthException2] with Arabic text.
  Future<Map<String, dynamic>> login(String phoneOrEmail, String password) async {
    if (phoneOrEmail.trim().isEmpty || password.isEmpty) {
      throw AuthException2('يرجى إدخال رقم الهاتف وكلمة المرور');
    }
    try {
      await _sb.auth.signInWithPassword(email: loginToEmail(phoneOrEmail), password: password);
    } on AuthApiException catch (e) {
      if (e.code == 'invalid_credentials' || e.statusCode == '400') {
        throw AuthException2('رقم الهاتف أو كلمة المرور غير صحيحة');
      }
      if (e.code == 'user_banned') throw AuthException2('تم إيقاف هذا الحساب من قِبل الإدارة.');
      throw AuthException2('تعذر تسجيل الدخول: ${e.message}');
    } on AuthRetryableFetchException {
      throw AuthException2('لا يوجد اتصال بالإنترنت. أول تسجيل دخول يحتاج اتصالاً، وبعدها يعمل التطبيق بدون إنترنت.');
    } catch (e) {
      throw AuthException2('تعذر الاتصال بالخادم. تحقق من الإنترنت وحاول مجدداً.');
    }

    final uid = _sb.auth.currentUser!.id;
    final rows = await _sb.from('profiles').select().eq('auth_user_id', uid).limit(1);
    if (rows.isEmpty) {
      await _sb.auth.signOut();
      throw AuthException2('الحساب غير مرتبط بملف مروج. راجع الإدارة.');
    }
    final profile = Map<String, dynamic>.from(rows.first);
    if (profile['active'] == false) {
      await _sb.auth.signOut();
      throw AuthException2('تم إيقاف هذا الحساب من قِبل الإدارة.');
    }
    if (profile['role'] != 'promoter') {
      await _sb.auth.signOut();
      throw AuthException2('هذا التطبيق مخصص للمروجين. استخدم لوحة الإدارة لحسابات الموظفين.');
    }

    // a different user on this device: wipe the previous user's local data
    final prev = await cachedProfile();
    if (prev != null && prev['id'] != profile['id']) await _db.clearAll();

    await saveProfile(profile);
    await SecureLocalStorage.storage.write(key: _flagKey, value: profile['id'] as String);
    return profile;
  }

  Future<void> changePassword({required String currentPassword, required String newPassword}) async {
    if (currentPassword.isEmpty) throw AuthException2('يرجى إدخال كلمة المرور الحالية');
    if (newPassword.length < 6) throw AuthException2('كلمة المرور الجديدة يجب ألا تقل عن 6 خانات');
    if (currentPassword == newPassword) throw AuthException2('كلمة المرور الجديدة مطابقة للحالية');

    final user = _sb.auth.currentUser;
    var email = user?.email;
    if (email == null) {
      final p = await cachedProfile();
      final phone = p?['phone'] as String?;
      if (phone != null) {
        email = loginToEmail(phone);
      }
    }
    if (email == null) {
      throw AuthException2('تعذر تحديد حساب المستخدم. يرجى إعادة تسجيل الدخول.');
    }

    try {
      await _sb.auth.signInWithPassword(email: email, password: currentPassword);
    } on AuthApiException catch (e) {
      if (e.code == 'invalid_credentials' || e.statusCode == '400') {
        throw AuthException2('كلمة المرور الحالية غير صحيحة');
      }
      throw AuthException2('تعذر التحقق من كلمة المرور الحالية: ${e.message}');
    } catch (_) {
      throw AuthException2('التحقق من كلمة المرور يحتاج اتصالاً بالإنترنت');
    }

    try {
      await _sb.auth.updateUser(UserAttributes(password: newPassword));
      await _sb.rpc('mark_password_changed');
    } on AuthException catch (e) {
      if (e.code == 'same_password') throw AuthException2('كلمة المرور الجديدة مطابقة للحالية');
      throw AuthException2('تعذر تغيير كلمة المرور: ${e.message}');
    } catch (_) {
      throw AuthException2('تغيير كلمة المرور يحتاج اتصالاً بالإنترنت');
    }
    final p = await cachedProfile();
    if (p != null) await saveProfile({...p, 'must_change_password': false});
  }

  /// Logs out. Local data is kept only if [keepData] (pending items would be lost otherwise).
  Future<void> logout({bool keepData = false}) async {
    try {
      await _sb.auth.signOut();
    } catch (_) {
      await SecureLocalStorage().removePersistedSession();
    }
    await SecureLocalStorage.storage.delete(key: _flagKey);
    if (!keepData) await _db.clearAll();
  }
}
