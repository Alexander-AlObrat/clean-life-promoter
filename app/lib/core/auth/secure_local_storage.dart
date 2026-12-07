// lib/core/auth/secure_local_storage.dart
// Persists the Supabase session in encrypted storage (SPEC T05) instead of
// plain SharedPreferences.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecureLocalStorage extends LocalStorage {
  SecureLocalStorage();

  static const _key = 'sb_session';
  static const storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async => (await storage.read(key: _key)) != null;

  @override
  Future<String?> accessToken() => storage.read(key: _key);

  @override
  Future<void> removePersistedSession() => storage.delete(key: _key);

  @override
  Future<void> persistSession(String persistSessionString) =>
      storage.write(key: _key, value: persistSessionString);
}
