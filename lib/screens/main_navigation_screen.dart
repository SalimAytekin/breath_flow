import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../evenly/premium/evenly_paywall.dart';
import '../evenly/premium/intro_paywall.dart';
import '../evenly/profile/evenly_profile_screen.dart';
import '../evenly/widgets/evenly_widgets.dart';
import '../evenly/analytics/screen_tracker.dart';
import '../evenly/theme/evenly_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../constants/app_spacing.dart';
import '../core/analytics/analytics_service.dart';
import '../providers/audio_provider.dart';
import '../providers/premium_provider.dart';
import '../features/body/application/body_state.dart';
import '../features/body/application/first_workout.dart';
import '../services/notification_service.dart';
import '../services/payment_service.dart';
import '../evenly/premium/premium_celebration.dart';
import '../evenly/widgets/ev_sheet.dart';
import '../evenly/glass/evenly_glass.dart';
import '../evenly/shell/evenly_shell.dart';
import '../evenly/today/today_tour.dart';
import '../evenly/intro/ev_intros.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>
with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  AudioProvider? _audioProvider; // Provider referansını sakla
  
  // 🔒 Dialog gösterildi bayrağı
  bool _hasShownExpiredDialog = false;

  static const List<Widget> _tabs = <Widget>[
    RepaintBoundary(child: TodayTab()),
    RepaintBoundary(child: BodyTab()),
    RepaintBoundary(child: MindTab()),
    RepaintBoundary(child: ProgressTab()),
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppSpacing.animationMedium,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppSpacing.easeOutQuart,
    ));
    _animationController.forward();
    GlassPerformance.instance.start();
    NotificationService.opened.addListener(_openFromReminder);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromReminder());
    ScreenTracker.instance.tab(_tabNames[_selectedIndex]);
    final progress = context.read<BodyProgress>();
    progress.ready.then((_) => FirstWorkout.reportStage(progress));
    
    // 🔔 Premium süresi doldu kontrolü (uygulama açılışında)
    _checkPremiumExpired();

    // Tanışmadan yeni gelen kişiye ekranın kısa turu.
    _maybeShowTour();

    // Kayıttan sonra ilk açılışta premium penceresi bir kez gösterilir.
    _maybeShowIntroPaywall().whenComplete(() => _maybeShowTabIntro(_selectedIndex));
    
    // 🔔 Premium süresi doldu callback'ini dinle (runtime'da)
    PaymentService.instance.onPremiumExpired = () {
      if (mounted) {
        final premiumProvider = Provider.of<PremiumProvider>(context, listen: false);
        
        // 🔒 Dialog gösterildi kontrolü
        if (_hasShownExpiredDialog) {
          if (kDebugMode) print('🔔 Expired callback ama dialog zaten gösterildi - atlanıyor');
          return;
        }
        
        // 🔔 YENİ MANTIK: Sadece gerçekten premium değilse dialog göster
        if (!premiumProvider.isPremiumUser) {
          if (kDebugMode) print('🔔 Premium expired callback - Dialog gösteriliyor');
          _hasShownExpiredDialog = true;
          _showPremiumExpiredDialog();
        } else {
          if (kDebugMode) print('🔔 Premium expired callback ama kullanıcı premium - dialog gösterilmiyor');
        }
      }
    };
  }
  
  /// İlk tam antrenman sonucu görüldü ama teklif açılamadıysa tanıtım premium
  /// ekranı bir kez: bkz. [IntroPaywall].
  Future<void> _maybeShowIntroPaywall() async {
    // Açılıştaki otomatik geri yükleme sonuçlansın diye kısa bekleme.
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final premium = context.read<PremiumProvider>().isPremiumUser;
    // Raporları premium / ücretsiz diye ayırabilmek için.
    AnalyticsService.instance.setUserProperty('is_premium', premium ? 'yes' : 'no');
    if (premium) return;
    await IntroPaywall.maybeShow(context, atLaunch: true);
  }

  /// Premium süresi dolmuş mu kontrol et ve dialog göster
  void _checkPremiumExpired() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final paymentService = PaymentService.instance;
      final premiumProvider = Provider.of<PremiumProvider>(context, listen: false);
      
      // 🔒 Dialog gösterildi kontrolü
      if (_hasShownExpiredDialog) {
        if (kDebugMode) print('🔔 Expired dialog zaten gösterildi - atlanıyor');
        paymentService.clearPremiumExpiredFlag(); // Flag'i temizle
        return;
      }
      
      // 🔔 YENİ MANTIK: Hem PaymentService hem PremiumProvider durumunu kontrol et
      // Sadece her ikisi de premium değilse expired dialog göster
      if (paymentService.premiumExpired && !premiumProvider.isPremiumUser) {
        if (kDebugMode) print('🔔 Premium süresi doldu - Dialog gösteriliyor');
        _hasShownExpiredDialog = true;
        _showPremiumExpiredDialog();
        paymentService.clearPremiumExpiredFlag();
      } else if (paymentService.premiumExpired && premiumProvider.isPremiumUser) {
        // Premium durum düzeltilmiş - flag'i sadece temizle
        if (kDebugMode) print('🔔 Premium expired flag var ama kullanıcı premium - sadece temizleniyor');
        paymentService.clearPremiumExpiredFlag();
      }
    });
  }
  
  /// Premium süresi doldu dialog’u
  Future<void> _showPremiumExpiredDialog() async {
    final renew = await showEvConfirm(
      context,
      title: 'ev.pay.expiredTitle'.tr(),
      body: 'ev.pay.expiredBody'.tr(),
      action: 'ev.pay.renew'.tr(),
      cancel: 'ev.common.later'.tr(),
    );
    if (renew == true && mounted) EvenlyPaywall.open(context, source: 'expired');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Provider referansını güvenli şekilde al
    _audioProvider = Provider.of<AudioProvider>(context, listen: false);
  }

  @override
  void dispose() {
    GlassPerformance.instance.stop();
    NotificationService.opened.removeListener(_openFromReminder);
    _animationController.dispose();
    super.dispose();
  }

  /// Bildirime dokunuldu: ilgili sekme açılır. Üstte antrenman gibi başka bir
  /// ekran varsa ona dokunulmaz.
  void _openFromReminder() {
    final name = NotificationService.opened.value;
    if (name == null || !mounted) return;
    NotificationService.opened.value = null;
    final tab = EvenlyTabs.byName(name);
    if (tab == null) return;
    AnalyticsService.instance.logEvent('reminder_open', {'tab': name});
    if (ModalRoute.of(context)?.isCurrent ?? true) _onItemTapped(tab);
  }

  void _onItemTapped(int index) {
    if (_selectedIndex != index) {
      // 🎵 Ana navigasyon değişiminde mixer seslerini durdur
      _stopMixerSoundsOnNavigation();
      
      setState(() {
        _selectedIndex = index;
      });
      ScreenTracker.instance.tab(_tabNames[index]);
      _maybeShowTabIntro(index);
    }
  }

  Future<void> _maybeShowTour() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted || _selectedIndex != EvenlyTabs.today || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
    await TodayTour.maybeShow(context);
  }

  /// Sekmeye ilk girişte kısa, atlanabilir tanıtım (bir kez).
  Future<void> _maybeShowTabIntro(int tab) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted || _selectedIndex != tab) return;
    // Üstte başka bir ekran (ödeme, seans) varsa araya girme.
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    if (tab == EvenlyTabs.today) return TodayTour.maybeShow(context);
    await EvTabIntros.maybeShow(context, tab);
  }

  static const _tabNames = EvenlyTabs.names;

  void _openProfile() {
    _stopMixerSoundsOnNavigation();
    Navigator.of(context).push(EvPageRoute(builder: (_) => const EvenlyProfileScreen()));
  }

  /// Ana navigasyon değişiminde mixer seslerini durdur
  void _stopMixerSoundsOnNavigation() {
    try {
      if (_audioProvider != null && _audioProvider!.isMixerActive) {
        _audioProvider!.stopAllSounds();
        debugPrint('✅ MainNavigation: Mixer sesleri ana navigasyon değişiminde durduruldu');
      }
    } catch (e) {
      debugPrint('❌ MainNavigation audio cleanup error: $e');
    }
  }

@override
Widget build(BuildContext context) {
  return Consumer<PremiumProvider>(
    builder: (context, premiumProvider, child) {
      // 🎉 Satın alma başarılı olduğunda kutlama dialog’u göster
      if (premiumProvider.justPurchased) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showPremiumCelebration(context);
            // Bildirimi temizle
            premiumProvider.clearPurchaseNotification();
          }
        });
      }

      return PopScope(
        canPop: false, // Geri tuşu davranışını kontrol et
        onPopInvoked: (didPop) {
          if (!didPop) {
            // Başka bir sekmedeyken geri tuşu önce Bugün'e döner.
            if (_selectedIndex != EvenlyTabs.today) {
              _onItemTapped(EvenlyTabs.today);
              return;
            }
            // 🎵 Geri tuşu basıldığında mixer seslerini durdur
            _stopMixerSoundsOnNavigation();
            // Uygulamadan çık
            SystemNavigator.pop();
          }
        },
        child: EvenlyShellScope(
          currentTab: _selectedIndex,
          goTab: _onItemTapped,
          openProfile: _openProfile,
          child: Theme(
            data: EvenlyTheme.dark,
            child: Scaffold(
              backgroundColor: EvenlyColors.background,
              // İçerik yüzen cam menünün altından geçer; sekmeler alt boşluğu
              // [glassBottomInset] ile bırakır.
              extendBody: true,
              body: FadeTransition(
                opacity: _fadeAnimation,
                // Sekmeler const ve IndexedStack'te canlı: yalnız `.tr()` kullanan
                // sekmeler (ör. Mind) dil değişince yeniden çizilmiyor, eski
                // dilde kalıyordu. Dil değişince sekmeler yeniden kurulur.
                child: EvenlyTabStack(key: ValueKey(context.locale.toString()), index: _selectedIndex, children: _tabs),
              ),
              bottomNavigationBar: EvenlyNavBar(currentIndex: _selectedIndex, onTap: _onItemTapped),
            ),
          ),
        ),
      );
    },
  );
}
}
