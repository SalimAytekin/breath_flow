import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../core/analytics/analytics_service.dart';
import '../../features/body/ui/body_info_screen.dart';
import '../../features/body/ui/body_onboarding_screen.dart';
import '../../features/body/ui/checkpoint_screen.dart';
import '../../features/body/ui/custom_session_screen.dart';
import '../../features/body/ui/exercise_detail_screen.dart';
import '../../features/body/ui/gains_widgets.dart';
import '../../features/body/ui/journey_widgets.dart';
import '../../features/body/ui/library_screen.dart';
import '../../features/body/ui/make_session_screen.dart';
import '../../features/body/ui/plan_ready_view.dart';
import '../../features/body/ui/program_detail_screen.dart';
import '../../features/body/ui/programs_screen.dart';
import '../../features/body/ui/session_player_screen.dart';
import '../../features/body/ui/session_preview_screen.dart';
import '../../features/body/ui/session_summary_screen.dart';
import '../../features/coach/ui/coach_result_screen.dart';
import '../../features/coach/ui/live_coach_screen.dart';
import '../account/account_gate_screen.dart';
import '../mind/breath_player_screen.dart';
import '../mind/breath_setup_screen.dart';
import '../mind/mind_favorites.dart';
import '../mind/mind_summary_screen.dart';
import '../mind/sleep/dream_journal_screen.dart';
import '../mind/sleep/sleep_center_screen.dart';
import '../mind/sleep/sleep_insights_screen.dart';
import '../mind/sleep/sleep_log_screen.dart';
import '../mind/sounds/sound_player_screen.dart';
import '../premium/evenly_paywall.dart';
import '../profile/evenly_profile_screen.dart';
import '../profile/safety_screen.dart';
import '../progress/history_screen.dart';
import '../progress/move_progress.dart';
import '../progress/photos/photo_capture_screen.dart';
import '../progress/photos/photos_screen.dart';
import '../progress/muscle_map.dart';
import '../progress/progress_growth.dart';
import '../progress/session_detail.dart';
import '../progress/weight_card.dart';
import '../settings/coach_voice_screen.dart';

/// Hangi ekranın açıldığını Analytics'e bildirir (`screen_view`).
///
/// Ekran adları burada TEK listede durur; sınıf adı değişse ya da sürümde
/// karıştırılsa bile Analytics'teki ad aynı kalır. Ada içerik (hareket, program,
/// ağrı) eklenmez. Yeni ekran eklenince [names] de güncellenir (test uyarır).
class ScreenTracker extends NavigatorObserver {
  ScreenTracker._();
  static final instance = ScreenTracker._();

  static const names = <Type, String>{
    AccountGateScreen: 'account_gate',
    AllMovesScreen: 'all_moves',
    BadgesScreen: 'badges',
    BodyInfoScreen: 'body_info',
    BodyOnboardingScreen: 'plan_edit',
    BreathPlayerScreen: 'breath_player',
    BreathSetupScreen: 'breath_setup',
    CameraDeniedScreen: 'camera_denied',
    CheckpointScreen: 'checkpoint',
    CoachVoiceScreen: 'coach_voice',
    CustomSessionScreen: 'custom_session',
    DreamEntryScreen: 'dream_entry',
    DreamJournalScreen: 'dream_journal',
    EvenlyPaywall: 'paywall',
    EvenlyProfileScreen: 'profile',
    ExerciseDetailScreen: 'exercise_detail',
    FullPlanScreen: 'full_plan',
    HistoryScreen: 'history',
    JourneyMapScreen: 'journey_map',
    LibraryScreen: 'library',
    MakeSessionScreen: 'make_session',
    MindFavoritesScreen: 'mind_favorites',
    MindSummaryScreen: 'breath_result',
    MoveScreen: 'move_progress',
    PhotoCaptureScreen: 'photo_capture',
    PhotoCompareScreen: 'photo_compare',
    PhotoViewScreen: 'photo_view',
    PhotosScreen: 'progress_photos',
    ProgramDetailScreen: 'program_detail',
    ProgramsScreen: 'programs',
    SafetyScreen: 'safety',
    SessionPlayerScreen: 'workout',
    SessionPreviewScreen: 'workout_preview',
    RegionScreen: 'region_progress',
    SessionScreen: 'workout_detail',
    SessionSummaryScreen: 'workout_result',
    SleepCenterScreen: 'sleep_center',
    SleepLogScreen: 'sleep_log',
    SleepInsightsScreen: 'sleep_insights',
    SoundPlayerScreen: 'sound_player',
    LiveCoachScreen: 'camera_coach',
    CoachSetupScreen: 'camera_coach_setup',
    CoachResultScreen: 'camera_coach_result',
    TestsScreen: 'check_tests',
    WeightScreen: 'weight',
  };

  String? _base, _last, _next;
  final _of = Expando<String>();

  /// Alt menüdeki sekme: üstteki ekranlar kapanınca yeniden bildirilir.
  void tab(String name) {
    _base = name;
    _show(name);
  }

  /// Sayfa ilk kez çizildi (bkz. EvPageRoute).
  void opened(Route<dynamic> route, Type screen) {
    final name = names[screen];
    if (name == null) return;
    _of[route] = name;
    _show(name);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is! PageRoute || previousRoute == null) return; // alttan açılan pencere ekran değildir
    final name = _of[previousRoute] ?? (previousRoute.isFirst ? _base : null);
    if (name != null) _show(name);
  }

  /// Aynı anda birkaç ekran kapanırsa (popUntil) yalnız sonuncusu gider.
  void _show(String name) {
    final waiting = _next != null;
    _next = name;
    if (waiting) return;
    scheduleMicrotask(() {
      final n = _next;
      _next = null;
      if (n == null || n == _last) return;
      _last = n;
      AnalyticsService.instance.logScreenView(n);
    });
  }

  @visibleForTesting
  void reset() => _base = _last = _next = null;
}
