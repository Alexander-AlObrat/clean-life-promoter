// lib/core/config/supabase_config.dart
/// Supabase connection. Override at build time without editing code:
///   flutter build apk --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
/// Only the PUBLIC anon key belongs here (never the service_role key).
/// Security comes from Supabase Auth + RLS (supabase/FULL_DATABASE_SETUP.sql).
class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://YOUR_PROJECT_REF.supabase.co',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'YOUR_SUPABASE_ANON_KEY',
  );
}
