// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/auth/secure_local_storage.dart';
import 'core/auth/session_manager.dart';
import 'core/config/supabase_config.dart';
import 'core/db/app_database.dart';
import 'core/providers.dart';
import 'core/sync/sync_service.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // low-end budget: cap decoded image cache at 20 MB (SPEC §10)
  PaintingBinding.instance.imageCache.maximumSizeBytes = 20 << 20;

  // Initialisation does not need the network; the session is restored from
  // encrypted storage so the app opens offline after the first login.
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    authOptions: FlutterAuthClientOptions(localStorage: SecureLocalStorage()),
  );

  final db = AppDatabase();
  final sync = SyncService(db);

  runApp(ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      syncProvider.overrideWithValue(sync),
    ],
    child: const CleanLifePromoterApp(),
  ));
}

class CleanLifePromoterApp extends StatefulWidget {
  const CleanLifePromoterApp({super.key});
  @override
  State<CleanLifePromoterApp> createState() => _CleanLifePromoterAppState();
}

class _CleanLifePromoterAppState extends State<CleanLifePromoterApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SessionManager.instance.checkResume();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => SessionManager.instance.recordActivity(),
      onPointerMove: (_) => SessionManager.instance.recordActivity(),
      child: MaterialApp(
        title: 'Clean Life Promoter',
        navigatorKey: navigatorKey,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const SplashScreen(),
      ),
    );
  }
}
