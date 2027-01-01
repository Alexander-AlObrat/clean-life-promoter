// lib/core/config/app_config.dart
class AppConfig {
  AppConfig._();

  /// Compile-time flag: pass `--dart-define=DEMO_MODE=true` when building the Demo APK.
  static const bool isDemoMode = bool.fromEnvironment('DEMO_MODE', defaultValue: false);
}
