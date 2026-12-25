import 'features/body/application/body_state.dart';
import 'features/body/ui/body_onboarding_screen.dart';
import 'evenly/theme/evenly_theme.dart';
import 'evenly/access/evenly_access.dart';
import 'evenly/analytics/screen_tracker.dart';
import 'evenly/account/account_gate_screen.dart';
import 'evenly/account/account_restore_screen.dart';
import 'evenly/account/owner_change_guard.dart';
import 'evenly/progress/photos/progress_photos.dart';
import 'evenly/sync/account_sync.dart';
import 'evenly/assets/evenly_assets.dart';
import 'features/coach/application/coach_dev.dart';
import 'features/coach/application/coach_history.dart';
import 'features/coach/application/coach_telemetry.dart';
import 'evenly/sync/evenly_cloud_backup.dart';
import 'evenly/sync/personal_prefs.dart';
import 'evenly/widgets/evenly_widgets.dart' show EvPageRoute;
import 'features/body/application/journey_reminder.dart';
import 'features/body/ui/reminder_widgets.dart' show ReminderKeeper, applyJourneyReminder, refreshJourneyReminder;
import 'services/user_data_sync_service.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'features/body/data/body_content.dart';
import 'package:breathe_flow/constants/app_theme.dart';
import 'package:breathe_flow/providers/audio_provider.dart';
import 'package:breathe_flow/providers/breathing_provider.dart';
import 'package:breathe_flow/providers/premium_provider.dart';
import 'package:breathe_flow/providers/sleep_provider.dart';
import 'package:breathe_flow/providers/user_preferences_provider.dart';
import 'package:breathe_flow/providers/journal_provider.dart';
import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:breathe_flow/providers/app_mode_provider.dart';
import 'package:breathe_flow/features/ai_fitness/providers/user_goal_provider.dart';
import 'package:breathe_flow/features/ai_fitness/providers/fitness_progress_provider.dart';

import 'package:breathe_flow/screens/main_navigation_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

import 'package:breathe_flow/firebase_options.dart';
import 'package:breathe_flow/providers/theme_provider.dart';
// 📦 FUTURE: Auth sistemi için
// import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:breathe_flow/core/analytics/analytics_service.dart';
import 'package:breathe_flow/core/crashlytics/crashlytics_service.dart';
import 'package:breathe_flow/services/payment_service.dart';
import 'package:breathe_flow/services/purchase_verifier.dart';
import 'package:breathe_flow/services/app_check_setup.dart';
import 'package:breathe_flow/services/ab_test_service.dart';
import 'package:breathe_flow/services/notification_service.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'utils/performance_utils.dart';

// 🚀 IMAGE PRECACHING SERVICE - LAZY LOADING STRATEGY
class ImagePrecachingService {
  /// ⚡ CRITICAL: Precaching devre dışı - performans için
  static Future<void> precacheCriticalImages(BuildContext context) async {
    // ⚠️ DISABLED: Image precaching sorun çıkarıyor
    // Görseller lazy load edilecek (ihtiyaç olduğunda)
    debugPrint('⚡ Image precaching disabled - using lazy loading');
    return;
  }
  
  /// 🌐 BACKGROUND: Precaching devre dışı
  static void startBackgroundPrecaching(BuildContext context) {
    // ⚠️ DISABLED: Arka plan precaching de devre dışı
    // Tüm görseller lazy load - sadece görüntülendiğinde yüklenecek
    debugPrint('⚡ Background precaching disabled - full lazy loading');
    return;
  }
}

/// Koyu zeminli Evenly ekranlarının sistem çubukları: şeffaf, açık simgeler
/// (iOS'ta `statusBarBrightness: dark` aynı anlama gelir).
const evenlySystemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.light,
);

void main() async {
  // 🚨 Crashlytics Global Error Handler - Debug modda sadece local log
  FlutterError.onError = (errorDetails) {
    if (kDebugMode) {
      debugPrint('🚨 [DEBUG] Flutter Error: ${errorDetails.exceptionAsString()}');
      debugPrint('${errorDetails.stack}');
    } else {
      FirebaseCrashlytics.instance.recordFlutterFatalError(errorDetails);
    }
  };
  
  // 🚨 Platform Error Handler - Debug modda sadece local log
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('🚨 [DEBUG] Platform Error: $error');
      debugPrint('$stack');
    } else {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    return true;
  };

  // 😨 Zone içinde çalıştır - Uncaught exception'ı yakala
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Uygulama yalnız dikey tasarlandı; yan çevrilince kamera ve sonuç ekranı
    // bozuluyordu (cihaz testi 2026-12-06).
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    
    // 🔤 Google Fonts - Bundle'dan oku, internet indirme kapalı
    GoogleFonts.config.allowRuntimeFetching = false;
    LicenseRegistry.addLicense(() async* {
      yield LicenseEntryWithLineBreaks(const ['Manrope'], await rootBundle.loadString('google_fonts/Manrope-OFL.txt'));
    });
    
    // 🌍 Easy Localization başlat
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
  await EvenlyAssets.init();
    
    // Geliştirici menüsünde seçilen poz modeli, ilk antrenmandan önce okunmuş olsun.
    unawaited(CoachDevSettings.instance.load());

    // ⚡ Sadece Firebase'i bekle - UI'yı bloklamadan
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // App Check (varsayılan kapalı; sunucu doğrulaması açıkken etkin).
    await AppCheckSetup.activate();
    
    // System UI overlay style
    SystemChrome.setSystemUIOverlayStyle(evenlySystemBars);

    // 🌐 HEMEN UYGULAMAYI BAŞLAT - Splash screen göster
    // Splash screen'de diğer servisler yüklenecek
    EvPageRoute.onOpened = ScreenTracker.instance.opened;
    runApp(
      EasyLocalization(
        supportedLocales: const [
          Locale('tr', 'TR'),
          Locale('en', 'US'),
          Locale('de', 'DE'),
          Locale('es', 'ES'),
        ],
        path: 'assets/translations',
        // Desteklenmeyen bir telefon dilinde (ör. Fransızca) Türkçe değil İngilizce açılır.
        fallbackLocale: const Locale('en', 'US'),
        useOnlyLangCode: false, // tr-TR.json formatı için
        child: const MyApp(),
      ),
    );
  }, (error, stack) {
    // 🚨 Zone içindeki uncaught error'ları yakala - Debug modda sadece local log
    if (kDebugMode) {
      debugPrint('🚨 [DEBUG] Zone Error: $error');
      debugPrint('$stack');
    } else {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AppModeProvider()),
        ChangeNotifierProvider(create: (_) => UserPreferencesProvider()),
        ChangeNotifierProxyProvider<UserPreferencesProvider, AudioProvider>(
          create: (context) {
            final audioProvider = AudioProvider();
            final userPrefs = Provider.of<UserPreferencesProvider>(context, listen: false);
            audioProvider.setUserPreferencesProvider(userPrefs);
            return audioProvider;
          },
          update: (context, userPrefs, previousAudio) {
            if (previousAudio != null) {
              previousAudio.setUserPreferencesProvider(userPrefs);
              return previousAudio;
            }
            final audioProvider = AudioProvider();
            audioProvider.setUserPreferencesProvider(userPrefs);
            return audioProvider;
          },
        ),
        ChangeNotifierProvider(create: (_) => BreathingProvider()),
        ChangeNotifierProvider(create: (_) => SleepProvider()),
        ChangeNotifierProvider(create: (_) => JournalProvider()),
        ChangeNotifierProvider(create: (_) => PremiumProvider()),
        // ChangeNotifierProvider(create: (_) {
        //   final provider = AnalyticsProvider();
        //   provider.initialize();
        //   return provider;
        // }),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
        ChangeNotifierProvider(create: (_) {
          final provider = ABTestProvider();
          provider.initialize();
          return provider;
        }),
        // 🔐 Auth sistemi aktif
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        // 🏋️ AI Fitness — Kullanıcı Hedef Yönetimi
        ChangeNotifierProvider(create: (_) => UserGoalProvider()),
        ChangeNotifierProvider(create: (_) => FitnessProgressProvider()),
        // Evenly Body ve AI Koç
        // Hareket içeriği uygulama açılırken yüklenmeye başlar (tanışmadaki plan
        // ekranı onu ilk okuyan yer olunca liste boş görünüyordu).
        ChangeNotifierProvider(create: (_) => BodyContent(), lazy: false),
        ChangeNotifierProvider(create: (_) => BodyProfile()),
        ChangeNotifierProvider(create: (_) => BodyProgress()),
        ChangeNotifierProxyProvider<BodyProgress, CoachAccess>(
          // Sunucu doğrulaması açıksa kamera hakkı sunucu saatiyle de kaydedilir.
          // Misafirde (bağlı hesap yok) sunucuya gidilmez.
          create: (_) => CoachAccess(
            remote: PurchaseVerifier.instance == null
                ? null
                : (id) async => UserDataSyncService.claimedUid == null ? null : await PurchaseVerifier.instance?.claimCoachSession(id),
          ),
          update: (_, progress, access) => (access ?? CoachAccess())..bind(progress),
        ),
        ChangeNotifierProvider(create: (_) => CoachHistory()),
        // Cihazdaki veri hangi hesaba ait: misafir, giriş, çıkış, hesap değişimi.
        ChangeNotifierProvider(
          lazy: false,
          create: (context) {
            final prefs = context.read<UserPreferencesProvider>();
            final premium = context.read<PremiumProvider>();
            final sleep = context.read<SleepProvider>();
            final journal = context.read<JournalProvider>();
            return AccountSync(
              personal: PersonalPrefs(
                cancelReminders: NotificationService.instance.cancelAllReminders,
                scheduleReminders: () async {
                  if (!context.mounted) return;
                  await applyJourneyReminder(context, await JourneyReminderPrefs.load());
                },
              ),
              onClaim: (uid) {
                UserDataSyncService.claimedUid = uid;
                ProgressPhotos.instance.ownerChanged();
              },
              backup: EvenlyCloudBackup(
                cloud: () => UserDataSyncService(),
                progress: context.read<BodyProgress>(),
                profile: context.read<BodyProfile>(),
                coach: context.read<CoachHistory>(),
              ),
              scopes: [
                AccountScope(sync: prefs.performFullSync, clear: prefs.clearAllDataOnLogout, hasData: () => prefs.hasPersonalData),
                AccountScope(sync: sleep.performFullSync, clear: sleep.clearAllDataOnLogout, hasData: () => sleep.sleepEntries.isNotEmpty, ready: () => sleep.ready, key: 'sleep', unsent: () => sleep.unsent, addUnsent: sleep.addUnsent),
                AccountScope(sync: journal.performFullSync, clear: journal.clearAllDataOnLogout, hasData: () => journal.entries.isNotEmpty, ready: () => journal.ready, key: 'journal', unsent: () => journal.unsent, addUnsent: journal.addUnsent),
                AccountScope(
                  sync: () async {
                    await premium.performFullSync();
                    await premium.restorePurchases();
                  },
                  clear: premium.clearAllDataOnLogout,
                ),
                ProgressPhotos.instance.accountScope,
              ],
            );
          },
        ),
        ChangeNotifierProxyProvider2<PremiumProvider, BodyProgress, EvenlyAccess>(
          create: (_) => EvenlyAccess(),
          update: (_, premium, progress, access) {
            // Premium sürerken özel seans seçim beklemesi sıfırlanır (bkz. notePremiumActive).
            if (premium.isPremiumUser) progress.notePremiumActive();
            return (access ?? EvenlyAccess())..update(premium.isPremiumUser);
          },
        ),

      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Evenly',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            // Hesap değişince açık ekranlar kapanır; hesap silme ekranı kendisi kapanır.
            home: Builder(
              builder: (context) => OwnerChangeGuard(
                skip: () => context.read<AccountSync>().deleting,
                child: const AppInitializer(),
              ),
            ),
            debugShowCheckedModeBanner: false,
            navigatorObservers: [ScreenTracker.instance],
            // 📱 Responsive tasarım - Sistem yazı boyutunu sınırla
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaleFactor: MediaQuery.of(context).textScaleFactor.clamp(0.8, 1.5),
                ),
                // Debug FPS göstergesi kapatıldı: sağ üstteki profil/favori düğmelerini
                // kapatıp dokunuşları yutuyordu (cihaz/emülatör testi 2026-12-06/07).
                // Evenly ekranları koyu zeminli: sistem simgeleri (saat, Wi-Fi, pil)
                // açık renk. Android'in açık teması bunları siyaha çeviriyordu.
                // Kendi AppBar'ı olan açık zeminli ekranlar kendi ayarını kullanır.
                child: AnnotatedRegion<SystemUiOverlayStyle>(value: evenlySystemBars, child: child!),
              );
            },
            // 🌍 Çoklu dil desteği - easy_localization
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
          );
        },
      ),
    );
  }
}

// 🚀 APP INITIALIZER WITH PRECACHING
class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;

  /// Yalnızca debug: hesap ekranını geçmek için (geliştirme ve emülatör testi).
  bool _debugSkipAccount = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Wait for first frame to be rendered
      await WidgetsBinding.instance.endOfFrame;
      
      // ⚡ OPTIMIZED: Hemen UI'yı göster
      if (mounted) {
        setState(() => _isInitialized = true);
      }
      
      // ⚡ Paralel yükleme - UI bloklanmıyor
      tz.initializeTimeZones(); // Timezone yüklemesini bekle
      // Kamera koçu ölçümü: olaylar Analytics'e (gizlilik filtresinden
      // geçerek), koç hataları Crashlytics'e "çökmeyen hata" olarak.
      CoachTelemetry.eventSink = (name, params) => AnalyticsService.instance.logEvent(name, params);
      CoachTelemetry.errorSink = (e, st, reason) =>
          CrashlyticsService.instance.recordError(e, st, reason: reason, fatal: false);
      Future.wait([
        CrashlyticsService.instance.initialize(),
        AnalyticsService.instance.initialize(),
      ]).catchError((e) {
        if (kDebugMode) debugPrint('⚠️ Servis yükleme hatası: $e');
      });
      
      // � Firestore sync callback'lerini ayarla
      _setupSyncCallbacks();
      
      // �🔙 DİĞER SERVİSLERİ HEMEN ARKA PLANDA YÜKLE (non-blocking)
      _initializeNonCriticalServices();
      
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Init error (non-critical): $e');
      // ⚡ Hata olsa bile UI'yı göster
      if (mounted) {
        setState(() => _isInitialized = true);
      }
    }
  }
  
  // 🔄 Firestore sync callback'lerini ayarla
  void _setupSyncCallbacks() {
    try {
      // Provider'ları al
      final premiumProvider = Provider.of<PremiumProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final accountSync = Provider.of<AccountSync>(context, listen: false);
      accountSync.backup.attach();

      // 🔄 Giriş: cihazdaki verinin hangi hesaba bağlanacağına AccountSync karar verir.
      authProvider.setOnUserLoggedIn((String userId) async {
        PaymentService.instance.setCurrentUserId(userId);
        await accountSync.onLogin(userId, isNew: authProvider.isNewAccount);
      });

      // 👋 Oturum yok. Gerçek çıkışta kullanıcı verisi silinir; misafirin
      // uygulamayı yeniden açması hiçbir şeyi silmez (bkz. AccountSync.onLogout).
      authProvider.setOnUserLoggedOut(() async {
        final deleted = authProvider.deletingAccount;
        PaymentService.instance.setCurrentUserId(null);
        await Future.wait([
          premiumProvider.clearAllDataOnLogout(),
          accountSync.onLogout(deleted: deleted),
        ]);
      });
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ Sync callback hatası: $e');
    }
  }
  
  // 🔄 Otomatik Premium Restore - Sadece giriş yapılmamışsa çalışır
  void _autoRestorePremium() {
    Future.microtask(() async {
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        
        // Kullanıcı giriş yapmışsa login callback zaten restore yapıyor
        if (authProvider.isAuthenticated) {
          if (kDebugMode) debugPrint('🔄 Kullanıcı giriş yapmış - login callback restore yapacak');
          return;
        }
        
        // Giriş yapılmamışsa local restore yap
        final premiumProvider = Provider.of<PremiumProvider>(context, listen: false);
        await premiumProvider.restorePurchases();
        
        if (kDebugMode) debugPrint('🔄 Otomatik Premium Restore tamamlandı');
      } catch (e) {
        if (kDebugMode) debugPrint('⚠️ Otomatik premium restore hatası: $e');
      }
    });
  }
  
  // 🌐 Kritik olmayan servisleri arka planda yükle
  void _initializeNonCriticalServices() {
    Future.microtask(() async {
      try {
        await Future.wait([
          PerformanceOptimizer.optimizeForMediaPlayback(),
          PerformanceOptimizer.preWarmAudioSystem(),
          PerformanceOptimizer.preWarmVideoSystem(),
          PaymentService.instance.initialize(),
          ABTestService.instance.initialize(),
          NotificationService.instance.initialize(),
        ]);
        
        debugPrint('✅ Arka plan servisleri hazır!');
        
        // 🔄 Otomatik Premium Restore - Uygulama açılışında
        _autoRestorePremium();

        if (!mounted) return;
        await context.read<BodyProfile>().ready;
        if (mounted) await refreshJourneyReminder(context);
      } catch (e) {
        debugPrint('⚠️ Arka plan servis hatası: $e');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return const BeautifulSplashScreen();
    }

    // Evenly girişi: tanışma ve plan, sonra ana ekran. Hesap ilk antrenmanın
    // sonucunda önerilir.
    final userPrefs = Provider.of<UserPreferencesProvider>(context);
    final body = Provider.of<BodyProfile>(context);
    final auth = Provider.of<AuthProvider>(context);

    final account = Provider.of<AccountSync>(context);

    if (!userPrefs.isLoaded || !body.loaded || !auth.authResolved || !account.loaded) {
      return const BeautifulSplashScreen();
    }
    // Giriş yapıldı ama cihaz hesaba bağlanmadı: plan geliyor, soruluyor ya da
    // hesaba ulaşılamadı. Bitmeden ne tanışma sorulur ne de bir şey yazılır.
    if (auth.isSignedIn && (!account.isClaimedBy(auth.uid) || account.phase != AccountPhase.idle)) {
      return AccountRestoreScreen(account: account, onSignOut: auth.signOut);
    }
    // Çıkış yapıldı, telefondaki kopya temizleniyor: bitmeden kimseye gösterilmez.
    if (!auth.isSignedIn && account.claimedUid != null) return const BeautifulSplashScreen();
    if (!auth.isSignedIn && account.signedOut && !_debugSkipAccount) {
      return AccountGateScreen(login: true, onBack: account.startFresh, onDebugSkip: kDebugMode ? () => setState(() => _debugSkipAccount = true) : null);
    }
    if (!body.onboardingDone) {
      return Theme(data: EvenlyTheme.dark, child: BodyOnboardingScreen(root: true, signedIn: auth.isSignedIn));
    }
    // Hesapsız: ilk antrenman, Mind ve kütüphane açık; sonraki antrenman hesap
    // ister (GuestMode). Kayıtlar yalnız cihazda, anonim hesap açılmaz.
    return const ReminderKeeper(child: MainNavigationScreen());
  }
}

/// Evenly açılış ekranı: yerel splash ile aynı zemin ve işaret; işaret
/// nefes alır gibi yavaşça büyüyüp küçülür ("animasyonları azalt"a uyar).
class BeautifulSplashScreen extends StatefulWidget {
  const BeautifulSplashScreen({super.key});

  @override
  State<BeautifulSplashScreen> createState() => _BeautifulSplashScreenState();
}

class _BeautifulSplashScreenState extends State<BeautifulSplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (!(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: EvenlyColors.background,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _c,
              builder: (_, child) => Transform.scale(scale: 0.94 + 0.08 * Curves.easeInOut.transform(_c.value), child: child),
              child: Image.asset('assets/evenly/brand/mark.png', width: 96, height: 96),
            ),
            const SizedBox(height: 22),
            Text('Evenly', style: EvenlyText.title.copyWith(fontSize: 30, decoration: TextDecoration.none)),
          ],
        ),
      ),
    );
  }
}
