import 'dart:async';
import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/account/account_gate_screen.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/intro/ev_intros.dart';
import 'package:breathe_flow/evenly/mind/breath_player_screen.dart';
import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_favorites.dart';
import 'package:breathe_flow/evenly/mind/mind_summary_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/dream_journal_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_center_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_insights_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_log_screen.dart';
import 'package:breathe_flow/evenly/mind/sounds/mixer_sheet.dart';
import 'package:breathe_flow/evenly/mind/sounds/sound_library_screen.dart';
import 'package:breathe_flow/evenly/mind/sounds/sound_player_screen.dart';
import 'package:breathe_flow/evenly/premium/evenly_paywall.dart';
import 'package:breathe_flow/evenly/premium/premium_celebration.dart';
import 'package:breathe_flow/evenly/profile/evenly_profile_screen.dart';
import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/evenly/progress/move_progress.dart';
import 'package:breathe_flow/evenly/progress/photos/photo_capture_screen.dart';
import 'package:breathe_flow/evenly/progress/photos/photos_screen.dart';
import 'package:breathe_flow/evenly/progress/photos/progress_photos.dart';
import 'package:breathe_flow/evenly/progress/progress_growth.dart';
import 'package:breathe_flow/evenly/progress/session_detail.dart';
import 'package:breathe_flow/evenly/progress/weight_card.dart';
import 'package:breathe_flow/evenly/settings/coach_voice_screen.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/widgets/ev_sheet.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/plan_ready_view.dart';
import 'package:breathe_flow/features/body/ui/body_tab.dart' show bodyCategories;
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/gains_widgets.dart' show BadgesScreen;
import 'package:breathe_flow/features/body/ui/journey_widgets.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/programs_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:breathe_flow/features/coach/ui/coach_result_screen.dart';
import 'package:breathe_flow/features/coach/ui/live_coach_screen.dart';
import 'package:breathe_flow/models/journal_entry.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:breathe_flow/models/sound_item.dart';
import 'package:breathe_flow/models/user.dart';
import 'package:breathe_flow/providers/audio_provider.dart';
import 'package:breathe_flow/providers/auth_provider.dart';
import 'package:breathe_flow/providers/breathing_provider.dart';
import 'package:breathe_flow/providers/premium_provider.dart';
import 'package:breathe_flow/main.dart' show BeautifulSplashScreen;
import 'package:easy_localization/easy_localization.dart';
import 'package:breathe_flow/features/body/ui/journey_v2_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;
import 'package:provider/provider.dart';
import 'package:breathe_flow/services/payment_service.dart';

import '../coach/synthetic_pose.dart';
import '../evenly/photo_fixtures.dart';
import '../evenly/today_fixtures.dart';
import '../evenly/ux_harness.dart';
import 'proto_harness.dart';

/// Uygulamanın TÜM alt ekranlarını gerçek yazı tipi ve görsellerle çizer
/// (önce/sonra incelemesi). Dosyaya yalnız `PROTO_WRITE=1` ile yazar.
///
///     PROTO_WRITE=1 OUT=/tmp/x ONLY=mind_,body_ LOC=de SIZE=320x640 TS=1.3 \
///       flutter test test/design_prototypes/render_all_screens_test.dart
///
/// Her ekran iki kez çekilir: telefon yüksekliği ve (kaydırılıyorsa) tüm sayfa.
/// Kontrol: taşma/istisna ve ekranda görünen çeviri anahtarı testi düşürür.
final _env = Platform.environment;

class _Audio extends ChangeNotifier implements AudioProvider {
  final List<SoundItem> sounds;
  _Audio(this.sounds);
  @override
  List<SoundItem> get mixerSounds => sounds;
  @override
  double getVolume(String soundId) => soundId.length.isEven ? 0.7 : 0.35;
  @override
  bool get isTimerActive => true;
  @override
  int get remainingSeconds => 1805;
  @override
  int get timerDuration => 30;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Auth extends ChangeNotifier implements AuthProvider {
  final bool signedIn;
  _Auth(this.signedIn);
  @override
  AppUser? get user =>
      signedIn
          ? AppUser(uid: 'u', email: 'deniz@example.com', displayName: 'Deniz', createdAt: DateTime(2026), lastLoginAt: DateTime(2026))
          : null;
  @override
  bool get isAuthenticated => signedIn;
  @override
  bool get isSignedIn => signedIn;
  @override
  bool get authResolved => true;
  @override
  bool get isLoading => false;
  @override
  String? get errorMessage => null;
  @override
  bool get isGoogleOnly => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Prem extends ChangeNotifier implements PremiumProvider {
  final bool on;
  _Prem(this.on);
  @override
  bool get isPremiumUser => on;
  @override
  bool get isTestMode => false;
  @override
  bool get justPurchased => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// Sentetik poz kaynağı: kamera yok, kareler testten beslenir.
class _Feed implements PoseSource {
  final ctrl = StreamController<PoseStreamEvent>.broadcast();
  final bool fail;
  _Feed({this.fail = false});
  @override
  Stream<PoseStreamEvent> get events => ctrl.stream;
  @override
  Future<PoseStreamStart> start({bool front = true, PoseModel model = PoseModel.mlkitBase}) async {
    if (fail) throw PlatformException(code: 'CAMERA_START');
    return const PoseStreamStart(1, true);
  }

  @override
  Future<void> stop() async {}
}

late _Feed _feed;
int _at = 0;

Widget _live({bool fail = false}) {
  _feed = _Feed(fail: fail);
  _at = 0;
  return LiveCoachScreen(exercise: _ex('squat'), spec: CoachSpecs.squat, source: _feed);
}

/// Çömelen kişi: (süre ms, diz açısı) adımları.
Future<void> _squat(WidgetTester t, List<(int, double)> keys) async {
  await t.pump(const Duration(milliseconds: 50));
  for (final (at, v) in timeline(178, keys, t0: _at)) {
    _at = at;
    _feed.ctrl.add(PoseFrameEvent(sideBody(at, kneeInterior: v), at));
  }
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> _nobody(WidgetTester t, int ms) async {
  for (final (at, _) in timeline(0, [(ms, 0)], t0: _at)) {
    _at = at;
    _feed.ctrl.add(PoseFrameEvent(null, at));
  }
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

const _reps = [(3500, 178.0), (700, 95.0), (300, 95.0), (700, 178.0), (700, 95.0), (300, 95.0), (700, 178.0), (500, 120.0)];

List<SleepEntry> _sleep() {
  final n = DateTime.now();
  SleepEntry night(int ago, int bh, int bm, int wh, int wm) {
    final d = DateTime(n.year, n.month, n.day - ago);
    return SleepEntry(date: d, bedTime: DateTime(d.year, d.month, d.day, bh, bm), wakeTime: DateTime(d.year, d.month, d.day, wh, wm));
  }

  return [night(0, 23, 10, 6, 45), night(1, 0, 30, 5, 20), night(2, 22, 0, 8, 40), night(4, 23, 45, 7, 0), night(9, 23, 0, 7, 0)];
}

List<JournalEntry> _journal() => [
  JournalEntry(
    date: DateTime.now(),
    mood: 'great',
    dream: 'Uzun bir deniz kıyısında yürüyordum; dalgalar çok yavaştı ve gökyüzü turuncuydu. Sonra bir trene bindim.',
    note: 'Akşam kahve içmedim.',
  ),
  JournalEntry(date: DateTime.now().subtract(const Duration(days: 2)), mood: 'tired', dream: '', note: 'Geç yattım, sık uyandım.'),
];

MovementSummary _camera({int reps = 8, double coverage = 0.92}) => MovementSummary(
  specId: 'squat',
  reps: reps,
  partialAttempts: 2,
  durationMs: 64000,
  activeMs: 60000,
  trackingCoverage: coverage,
  repRecords: const [],
  faultCounts: reps == 0 ? const {} : const {'chestUp': 3, 'heelsDown': 1},
  lowConfidenceFaults: const {'heelsDown'},
  romMetric: 'knee',
  romValues: reps == 0 ? const [] : const [72, 80, 78],
);

CustomSession _custom() => CustomSession(
  id: 'c1',
  name: 'Sabah kuvvet seansı',
  items: const [
    CustomItem(exerciseId: 'squat', sets: 3, amount: 12),
    CustomItem(exerciseId: 'bird_dog', sets: 2, amount: 8),
    CustomItem(exerciseId: 'plank', sets: 2, amount: 30),
  ],
  updatedAt: DateTime(2026),
);

Exercise _ex(String id) => uxContent.exercise(id)!;

Widget _summary({int? sessionIndex = 14, int seconds = 1140, int? done, bool safety = false}) {
  final s = uxContent.builder.build(uxContent.program('upright_easy')!, 0, const BuildContextData());
  return SessionSummaryScreen(
    session: BuiltSession(programId: BodyProgress.journeyId, sessionIndex: sessionIndex ?? 14, title: s.title, items: s.items, removedCount: 0),
    seconds: seconds,
    workSeconds: seconds * 6 ~/ 10,
    completedItems: done ?? s.items.length,
    stoppedForSafety: safety,
  );
}

class _Case {
  final Widget Function() build;
  final bool premium, signedIn, veteran, fresh, v2, trained, beginner;
  final Future<void> Function(WidgetTester)? act;
  const _Case(this.build, {this.premium = false, this.signedIn = true, this.veteran = false, this.fresh = false, this.v2 = false, this.trained = false, this.beginner = false, this.act});
}

/// Hatırlatma açıkken ayarlar.
class _ReminderOn extends StatelessWidget {
  final Widget child;
  const _ReminderOn(this.child);

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: const JourneyReminderPrefs(on: true).save(),
    builder: (_, s) => s.connectionState == ConnectionState.done ? child : const SizedBox(),
  );
}

/// Bir düğmeyle açılan pencere/sayfa: arkada boş sayfa, önünde gerçek pencere.
Widget _host(void Function(BuildContext) open) => _Host(open);

class _Host extends StatefulWidget {
  final void Function(BuildContext) open;
  const _Host(this.open);
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => const EvPage(child: SizedBox.expand());
}

Future<void> _text(WidgetTester t, String key) async {
  final f = find.text(tr(key));
  if (f.evaluate().isEmpty) await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await t.ensureVisible(f.last);
  await settle(t);
  await t.tap(f.last, warnIfMissed: false);
  await settle(t);
}

Future<void> _firstRow(WidgetTester t) async {
  final f = find.text('Akşam kuvvet ve esneme seansı');
  await t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  await t.ensureVisible(f);
  await settle(t);
  await t.tap(f);
  await settle(t);
}

Future<void> _checkRun(WidgetTester t) async {
  await _text(t, 'ev.check.begin');
  await _text(t, 'ev.check.skip');
  await _text(t, 'ev.check.startTimer');
}

Future<void> _checkResult(WidgetTester t) async {
  await _text(t, 'ev.check.begin');
  await t.scrollUntilVisible(find.byTooltip('+1'), 120, scrollable: find.byType(Scrollable).first);
  await settle(t);
  for (var k = 0; k < 11; k++) {
    await t.tap(find.byTooltip('+1'));
  }
  await _text(t, 'ev.check.saveNext');
  await _text(t, 'ev.check.skip');
  await _text(t, 'ev.check.startTimer');
  await t.pump(const Duration(seconds: 5));
  await _text(t, 'ev.check.stop');
  await _text(t, 'ev.check.finish');
}

Future<void> _icon(WidgetTester t, IconData i) async {
  for (var k = 0; k < 40 && find.byIcon(i).evaluate().isEmpty; k++) {
    await t.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await t.pump();
  }
  await Scrollable.ensureVisible(t.element(find.byIcon(i).last), alignment: 0.5);
  await settle(t);
  await t.tap(find.byIcon(i).last, warnIfMissed: false);
  await settle(t);
}

const _shots = [
  (PhotoPose.front, 3),
  (PhotoPose.front, 31),
  (PhotoPose.front, 62),
  (PhotoPose.front, 90),
  (PhotoPose.side, 3),
  (PhotoPose.side, 90),
  (PhotoPose.back, 3),
];

Widget _photos(Widget child, [List<(PhotoPose, int)> shots = _shots]) {
  final loaded = photoStore(shots).load();
  return FutureBuilder(future: loaded, builder: (_, s) => s.connectionState == ConnectionState.done ? child : const SizedBox());
}

Future<void> _tapText(WidgetTester t, String key) async {
  await t.tap(find.text(key.tr()).last);
  await settle(t);
}

Future<void> _shoot(WidgetTester t, {int seconds = 11}) async {
  await t.tap(find.bySemanticsLabel('ev.photo.shutter'.tr()));
  for (var i = 0; i < seconds; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  if (seconds > 9) await settle(t);
}

final _cases = <String, _Case>{
  'photo_empty': _Case(() => _photos(const PhotosScreen(), const [])),
  'photo_one': _Case(() => _photos(const PhotosScreen(), const [(PhotoPose.front, 33)]), trained: true),
  'photo_none_in_pose': _Case(() => _photos(const PhotosScreen(), const [(PhotoPose.front, 3)]), act: (t) => _tapText(t, 'ev.photo.back')),
  'photo_list': _Case(() => _photos(const PhotosScreen()), trained: true),
  'photo_compare': _Case(() => _photos(const PhotoCompareScreen(pose: PhotoPose.front)), trained: true),
  'photo_pick': _Case(() => _photos(const PhotoCompareScreen(pose: PhotoPose.front)), trained: true, act: (t) async {
    await t.tap(find.byIcon(Icons.unfold_more_rounded).first);
    await settle(t);
  }),
  'photo_view': _Case(() => _photos(Builder(builder: (_) => PhotoViewScreen(ProgressPhotos.instance.mine.first))), trained: true),
  'photo_capture_first': _Case(() => _photos(PhotoCaptureScreen(pose: PhotoPose.front, camera: FakePhotoCamera()), const [])),
  'photo_capture_ghost': _Case(() => _photos(PhotoCaptureScreen(pose: PhotoPose.front, camera: FakePhotoCamera()))),
  'photo_capture_count': _Case(() => _photos(PhotoCaptureScreen(pose: PhotoPose.front, camera: FakePhotoCamera())), act: (t) => _shoot(t, seconds: 7)),
  'photo_capture_review': _Case(() => _photos(PhotoCaptureScreen(pose: PhotoPose.front, camera: FakePhotoCamera())), act: _shoot),
  'photo_capture_next': _Case(() => _photos(PhotoCaptureScreen(pose: PhotoPose.front, camera: FakePhotoCamera()), const []), act: (t) async {
    await _shoot(t);
    await _tapText(t, 'ev.photo.keep');
  }),
  'photo_capture_failed': _Case(() => _photos(PhotoCaptureScreen(pose: PhotoPose.front, camera: FakePhotoCamera(works: false)), const [])),
  'photo_denied': _Case(() => const CameraDeniedScreen(body: 'ev.photo.permission', skip: 'ev.common.later')),
  // Bugün/Body/Mind/İlerleme: onaylı; yalnız istemeden değişmediğini görmek için.
  'tab_today': _Case(() => const TodayTab()),
  'tab_body': _Case(() => const BodyTab()),
  'tab_mind': _Case(() => const MindTab()),
  'tab_progress': _Case(() => const ProgressTab(), trained: true),
  'tab_progress_week1': _Case(() => const ProgressTab(), beginner: true),
  'tab_progress_nosets': _Case(() => const ProgressTab(), veteran: true),
  'tab_progress_fresh': _Case(() => const ProgressTab(), fresh: true),
  'tab_progress_fresh_goal': _Case(
    () => ChangeNotifierProvider(
      create: (_) => BodyProfile()
        ..goals = [Goal.loseWeight]
        ..equipment = {Equipment.dumbbell},
      child: const ProgressTab(),
    ),
    fresh: true,
  ),
  // Aşama 3
  'cam_setup': _Case(() => CoachSetupScreen(exercise: _ex('squat'), spec: CoachSpecs.squat)),
  'cam_setup_front': _Case(() => CoachSetupScreen(exercise: _ex('jumping_jack'), spec: CoachSpecs.byAnalyzerKey('jumping_jack')!)),
  'cam_setup_floor': _Case(() => CoachSetupScreen(exercise: _ex('glute_bridge'), spec: CoachSpecs.byAnalyzerKey('glute_bridge')!)),
  'cam_intro_floor': _Case(() => Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.camera(_ex('glute_bridge'))))),
  'cam_live': _Case(_live),
  'cam_live_active': _Case(_live, act: (t) => _squat(t, _reps)),
  'cam_live_lost': _Case(
    _live,
    act: (t) async {
      await _squat(t, _reps);
      await _nobody(t, 3000);
    },
  ),
  'cam_live_help': _Case(_live, act: (t) => _nobody(t, 30000)),
  'cam_live_paused': _Case(
    _live,
    act: (t) async {
      await _squat(t, _reps);
      await _icon(t, Icons.pause_rounded);
    },
  ),
  'cam_error': _Case(() => _live(fail: true)),
  'cam_denied': _Case(() => const CameraDeniedScreen()),
  'cam_intro2': _Case(() => Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.camera())), act: (t) => _icon(t, Icons.arrow_forward_rounded)),
  'cam_intro': _Case(() => Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.camera()))),
  'cam_result': _Case(() => CoachResultScreen(exercise: _ex('squat'), spec: CoachSpecs.squat, summary: _camera())),
  'cam_result_none': _Case(() => CoachResultScreen(exercise: _ex('squat'), spec: CoachSpecs.squat, summary: _camera(reps: 0, coverage: 0.2))),
  // Aşama 4
  'result_full': _Case(() => _summary(sessionIndex: 13), premium: true),
  'result_week': _Case(() => _summary(), premium: true),
  'result_partial': _Case(() => _summary(done: 3, seconds: 560), premium: true),
  'result_short': _Case(() => _summary(done: 1, seconds: 45), premium: true),
  'result_safety': _Case(() => _summary(done: 2, seconds: 372, safety: true), premium: true),
  'result_free': _Case(() => _summary(sessionIndex: 13)),
  'result_goal': _Case(() => _summary(sessionIndex: 13), premium: true, veteran: true),
  'result_rated': _Case(() => _summary(sessionIndex: 13), premium: true, veteran: true, act: (t) => _icon(t, Icons.thumb_up_alt_outlined)),
  // Aşama 5
  'preview_journey': _Case(() => const SessionPreviewScreen.journey()),
  'preview_v2': _Case(() => const SessionPreviewScreen.journey(), premium: true, v2: true),
  'preview_v2_low': _Case(() => const SessionPreviewScreen.journey(), premium: true, v2: true, act: (t) => _icon(t, Icons.battery_2_bar_rounded)),
  'preview_locked': _Case(() => SessionPreviewScreen(program: uxContent.program('lower_body')!, sessionIndex: 3)),
  'preview_cameras': _Case(() => const SessionPreviewScreen.journey(), premium: true, v2: true, act: (t) => _icon(t, Icons.videocam_outlined)),
  'swap_open': _Case(() => const SessionPreviewScreen.journey(), premium: true, v2: true, act: (t) => _icon(t, Icons.swap_horiz_rounded)),
  'swap_picked': _Case(
    () => const SessionPreviewScreen.journey(),
    premium: true,
    v2: true,
    act: (t) async {
      await _icon(t, Icons.swap_horiz_rounded);
      final option = find.byIcon(Icons.radio_button_off_rounded).first;
      await t.ensureVisible(option);
      await t.tap(option);
      await settle(t);
      await settle(t);
    },
  ),
  'preview_program': _Case(() => SessionPreviewScreen(program: uxContent.program('upright_easy')!, sessionIndex: 0)),
  // Aşama 6
  'body_library': _Case(() => const LibraryScreen()),
  'body_library_cat': _Case(() => LibraryScreen(category: bodyCategories.first)),
  'body_library_pick': _Case(() => const LibraryScreen(picked: {'squat', 'plank'})),
  'body_exercise_squat': _Case(() => ExerciseDetailScreen(exercise: _ex('squat'))),
  'body_exercise_neck': _Case(() => ExerciseDetailScreen(exercise: _ex('neck_side_bend'))),
  'body_exercise_plank': _Case(() => ExerciseDetailScreen(exercise: _ex('plank'))),
  'body_exercise_row': _Case(() => ExerciseDetailScreen(exercise: _ex('dumbbell_row'))),
  'body_exercise_side': _Case(() => ExerciseDetailScreen(exercise: _ex('side_plank'))),
  'body_filters': _Case(() => const LibraryScreen(), act: (t) => _icon(t, Icons.tune_rounded)),
  'body_add_to_session': _Case(() => ExerciseDetailScreen(exercise: _ex('squat')), act: (t) => _icon(t, Icons.playlist_add_rounded)),
  'body_custom_leave': _Case(
    () => CustomSessionScreen(initial: _custom()),
    act: (t) async {
      await _icon(t, Icons.close_rounded);
      await _icon(t, Icons.arrow_back_rounded);
    },
  ),
  'body_weight': _Case(() => _host(showWeightSheet)),
  'body_programs': _Case(() => const ProgramsScreen()),
  'body_program': _Case(() => ProgramDetailScreen(program: uxContent.program('active_start')!)),
  'body_custom_new': _Case(() => const CustomSessionScreen()),
  'body_custom_edit': _Case(() => CustomSessionScreen(initial: _custom())),
  // Aşama 7
  'mind_setup': _Case(() => BreathSetupScreen(exercise: MindCatalog.exercises().first)),
  'mind_setup_mood': _Case(() => BreathSetupScreen(exercise: MindCatalog.moods.first.exercise!, mood: MindCatalog.moods.first)),
  'mind_player': _Case(
    () => BreathPlayerScreen(exercise: MindCatalog.exercises().first, minutes: 3),
    act: (t) async {
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(seconds: 1));
      }
    },
  ),
  'mind_summary': _Case(() => MindSummaryScreen(exercise: MindCatalog.exercises().first, seconds: 180, cycles: 11)),
  'mind_favorites': _Case(
    () => MindFavoritesScreen(
      exerciseIds: MindCatalog.exercises().take(3).map((e) => e.type.name).toList(),
      soundIds: MindCatalog.sounds().reversed.take(3).map((s) => s.id).toList(),
    ),
  ),
  'mind_favorites_empty': _Case(() => const MindFavoritesScreen()),
  'mind_sounds': _Case(() => const SoundLibraryScreen()),
  'mind_sound_player': _Case(() => SoundPlayerScreen(sound: MindCatalog.sounds().first)),
  'mind_mixer': _Case(
    () => _host(
      (c) => showEvSheet<void>(
        c,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        builder:
            (_) => ChangeNotifierProvider<AudioProvider>.value(value: _Audio(MindCatalog.sounds().take(3).toList()), child: const MixerSheet()),
      ),
    ),
  ),
  'mind_sleep': _Case(() => const SleepCenterScreen()),
  'mind_sleep_log': _Case(() => const SleepLogScreen()),
  'mind_sleep_insights': _Case(() => const SleepInsightsScreen(), premium: true),
  'mind_dreams_empty': _Case(() => const DreamJournalScreen(), fresh: true),
  'mind_dream_new': _Case(() => const DreamEntryScreen()),
  'mind_time': _Case(() => const SleepLogScreen(), act: (t) => _icon(t, Icons.bedtime_outlined)),
  'mind_timer': _Case(() => SoundPlayerScreen(sound: MindCatalog.sounds().first), act: (t) => _icon(t, Icons.bedtime_outlined)),
  'mind_dreams': _Case(() => const DreamJournalScreen()),
  // Aşama 8
  'prog_map': _Case(() => const JourneyMapScreen()),
  'prog_checkpoint': _Case(() => const CheckpointScreen(week: 8)),
  'prog_check_start': _Case(() => const CheckpointScreen(week: 8), act: (t) => _text(t, 'ev.check.begin')),
  'prog_check_run': _Case(() => const CheckpointScreen(week: 8), act: _checkRun),
  'prog_check_result': _Case(() => const CheckpointScreen(week: 8), act: _checkResult),
  'prog_badge_sheet': _Case(() => const BadgesScreen(), veteran: true, act: (t) => _text(t, 'ev.badge.streak3')),
  'prog_session': _Case(() => const HistoryScreen(), veteran: true, act: (t) async {
    await t.scrollUntilVisible(find.byType(HistoryRow).first, 200, scrollable: find.byType(Scrollable).first);
    await t.ensureVisible(find.byType(HistoryRow).first);
    await settle(t);
    await t.tap(find.byType(HistoryRow).first);
    await settle(t);
  }),
  'prog_moves': _Case(() => const AllMovesScreen(), trained: true),
  'prog_move_kg': _Case(() => const MoveScreen(id: 'goblet_squat'), trained: true),
  'prog_move_reps': _Case(() => const MoveScreen(id: 'push_up'), trained: true),
  'prog_workout': _Case(() => Builder(builder: (c) => SessionScreen(record: c.read<BodyProgress>().bodyHistory.first)), trained: true),
  'prog_tests': _Case(() => const TestsScreen(), trained: true),
  'prog_weight': _Case(() => const WeightScreen(), trained: true),
  'prog_badges': _Case(() => const BadgesScreen(), veteran: true),
  'prog_history': _Case(() => const HistoryScreen(), veteran: true),
  'prog_history_empty': _Case(() => const HistoryScreen(), fresh: true),
  // Aşama 9
  'acc_profile': _Case(() => const EvenlyProfileScreen()),
  'acc_profile_premium': _Case(() => const EvenlyProfileScreen(), premium: true),
  'acc_language': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.translate_rounded)),
  'acc_contact': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.mail_outline_rounded)),
  'acc_about': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.info_outline_rounded)),
  'acc_licenses': _Case(
    () => const EvenlyProfileScreen(),
    act: (t) async {
      await _icon(t, Icons.info_outline_rounded);
      await _text(t, 'ev.profile.licenses');
    },
  ),
  'acc_safety': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.health_and_safety_outlined)),
  'acc_logout': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.logout_rounded)),
  'acc_delete': _Case(() => const EvenlyProfileScreen(), act: (t) => _text(t, 'ev.profile.delete')),
  'acc_voice': _Case(() => const CoachVoiceScreen()),
  'acc_gate': _Case(() => const AccountGateScreen(), signedIn: false, fresh: true),
  'acc_legal': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.description_outlined)),
  'acc_login': _Case(() => const AccountGateScreen(), signedIn: false, fresh: true, act: (t) => _text(t, 'ev.account.loginTab')),
  'acc_celebrate': _Case(() => _host(showPremiumCelebration)),
  'acc_expired': _Case(
    () => _host(
      (c) => showEvConfirm(c, title: tr('ev.pay.expiredTitle'), body: tr('ev.pay.expiredBody'), action: tr('ev.pay.renew'), cancel: tr('ev.common.later')),
    ),
  ),
  // Örnek fiyatlar: gerçek fiyat mağazadan gelir.
  'acc_paywall_prices': _Case(() {
    ProductDetails p(String id, String price, double raw) =>
        ProductDetails(id: id, title: id, description: '', price: price, rawPrice: raw, currencyCode: 'TRY', currencySymbol: '₺');
    PaymentService.instance.debugSetProducts([p('premium_yearly', '₺1.199,99', 1199.99), p('premium_monthly', '₺199,99', 199.99)]);
    addTearDown(() => PaymentService.instance.debugSetProducts([], available: false));
    return const EvenlyPaywall(source: 'coach');
  }),
  'acc_paywall': _Case(() => const EvenlyPaywall()),
  // Pencereler ve alttan açılan sayfalar
  'acc_reminder_on': _Case(() => const _ReminderOn(EvenlyProfileScreen())),
  'dlg_custom_menu': _Case(() => const BodyTab(), act: _firstRow),
  'dlg_custom_delete': _Case(
    () => const BodyTab(),
    act: (t) async {
      await _firstRow(t);
      await _text(t, 'ev.custom.delete');
    },
  ),
  'dlg_screening': _Case(() => _host((c) => showScreeningSheet(c))),
  'dlg_mix_save': _Case(() => _host((c) => showDialog<String>(context: c, useRootNavigator: false, builder: (_) => const SaveMixDialog()))),
  'dlg_breath_quit': _Case(
    () => BreathPlayerScreen(exercise: MindCatalog.exercises().first, minutes: 3),
    act: (t) async {
      for (var i = 0; i < 45; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      await _icon(t, Icons.close_rounded);
    },
  ),
  'dlg_sleep_date': _Case(() => const SleepLogScreen(), act: (t) => _icon(t, Icons.calendar_today_rounded)),
  'dlg_sleep_delete': _Case(() => SleepLogScreen(existing: _sleep().first), act: (t) => _icon(t, Icons.delete_outline_rounded)),
  'dlg_privacy': _Case(() => const EvenlyProfileScreen(), act: (t) => _icon(t, Icons.shield_outlined)),
  'dlg_dream_delete': _Case(() => DreamEntryScreen(existing: _journal().first), act: (t) => _icon(t, Icons.delete_outline_rounded)),
  'dlg_dream_leave': _Case(
    () => const DreamEntryScreen(),
    act: (t) async {
      await t.enterText(find.byType(TextField).first, 'Deniz kıyısında yürüyordum.');
      await settle(t);
      await _icon(t, Icons.arrow_back_rounded);
    },
  ),
  'dlg_reminder': _Case(
    () => _host(
      (c) => showEvTimePicker(c, title: tr('ev.reminder.tile'), initial: const TimeOfDay(hour: 18, minute: 30), action: tr('ev.sleep.pick')),
    ),
  ),
  'dlg_scope': _Case(
    () => const SessionPreviewScreen.journey(),
    premium: true,
    v2: true,
    act: (t) async {
      await _icon(t, Icons.swap_horiz_rounded);
      final option = find.byIcon(Icons.radio_button_off_rounded).first;
      await t.ensureVisible(option);
      await t.tap(option);
      await settle(t);
      await settle(t);
      await _icon(t, Icons.today_rounded);
    },
  ),
  // Aşama 10
  'onb_splash': _Case(() => const DefaultTextStyle(style: TextStyle(decoration: TextDecoration.none), child: BeautifulSplashScreen()), fresh: true),
  'onb_start': _Case(() => const BodyOnboardingScreen(root: true), fresh: true),
  for (var n = 1; n <= 6; n++)
    'onb_step$n': _Case(() => const BodyOnboardingScreen(root: true), fresh: true, act: (t) => _onbStep(t, n)),
  'onb_dumbbells': _Case(
    () => const BodyOnboardingScreen(root: true),
    fresh: true,
    act: (t) async {
      await _onbStep(t, 4);
      await t.tap(find.text('ev.eq.dumbbell'.tr()));
      await t.pump(const Duration(milliseconds: 300));
    },
  ),
  'onb_edit_goals': _Case(() => const BodyOnboardingScreen()),
  'onb_edit_plan': _Case(
    () => Builder(
      builder: (c) {
        c.read<BodyProgress>().journeyEngine = BodyProgress.engineV2;
        return const BodyOnboardingScreen();
      },
    ),
    act: (t) async {
      for (var k = 0; k < 14 && find.byType(PlanReadyView).evaluate().isEmpty; k++) {
        if (t.widget<EvButton>(find.byType(EvButton).last).onPressed == null) {
          await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
        } else {
          await t.tap(find.byType(EvButton).last);
        }
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
      }
      await settle(t);
    },
  ),
  'onb_intro_mind': _Case(() => Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.forTab(EvenlyTabs.mind)!)), fresh: true),
};

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    // Mağaza eklentisi testte yok: bağlantı isteği sessizce yanıtsız kalır.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'dev.flutter.pigeon.in_app_purchase_android.InAppPurchaseApi.startConnection',
      (_) => Completer<ByteData?>().future,
    );
    CoachLauncher.debugPlatform = 'android';
    if (_env['OUT'] != null) outDir = Directory(_env['OUT']!);
    await protoSetUpAll();
  });

  final only = _env['ONLY']?.split(',');
  final lang = _env['LOC'] ?? 'tr';
  final locale = Locale(lang, const {'tr': 'TR', 'en': 'US', 'de': 'DE', 'es': 'ES'}[lang]);
  final wh = (_env['SIZE'] ?? '412x915').split('x').map(double.parse).toList();
  final size = Size(wh[0], wh[1]);
  final scale = double.parse(_env['TS'] ?? '1');
  final long = _env['LONG'] != '0';
  protoKeyboard = double.parse(_env['KB'] ?? '0');

  for (final e in _cases.entries) {
    if (only != null && !only.any((o) => e.key.startsWith(o))) continue;
    testWidgets(e.key, (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final c = e.value;
      Future<void> draw(Size s) async {
        // Kök pencereler (tarih seçici, onay) ölçüyü ve yönü görünümden okur.
        t.view.physicalSize = s * t.view.devicePixelRatio;
        addTearDown(t.view.resetPhysicalSize);
        // Aynı widget türünde eski durum kalmasın (kaydırma, açık pencere).
        await t.pumpWidget(const SizedBox());
        await pumpProto(
          t,
          MultiProvider(
            providers: [
              ChangeNotifierProvider<AuthProvider>(create: (_) => _Auth(c.signedIn)),
              ChangeNotifierProvider<PremiumProvider>(create: (_) => _Prem(c.premium)),
              ChangeNotifierProvider(create: (_) => BreathingProvider()),
              Provider<List<SleepEntry>>.value(value: _sleep()),
              Provider<List<JournalEntry>>.value(value: _journal()),
            ],
            child: _Nested(child: Builder(builder: (_) => c.build())),
          ),
          c.fresh ? ProtoState.first : ProtoState.journey,
          data:
              c.trained || c.beginner
                  ? () {
                    final f = trainedFixture(beginner: c.beginner);
                    return (f.profile, f.progress);
                  }
                  : c.veteran
                  ? () {
                    final p = journeyProgress();
                    fillWeeks(p, const [2, 3, 3, 2, 3, 1, 3, 2], mind: const [1, 2, 1, 0, 1]);
                    return (journeyProfile(), p);
                  }
                  : c.v2
                  ? () => (
                    journeyProfile()..equipment = {Equipment.none, Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band},
                    journeyProgress()
                      ..journeyEngine = BodyProgress.engineV2
                      ..screening = 'clear',
                  )
                  : null,
          size: s,
          locale: locale,
          access: EvenlyAccess(premium: c.premium),
        );
        await c.act?.call(t);
      }

      await draw(size);
      // Mağaza bağlantısı testte yok; fiyat sorgusunun hatası görünümle ilgili değil.
      final ex = t.takeException();
      if (ex != null && !'$ex'.contains('channel')) fail('$ex');
      expect(find.textContaining(RegExp(r'\bev\.[a-z]|^[a-z]+(_[a-z0-9]+){2,}$')), findsNothing, reason: 'çeviri anahtarı ekranda');
      await capture(t, e.key);
      final broken = brokenWords();
      if (long) {
        var h = size.height;
        for (var i = 0; i < 4; i++) {
          final more = t
              .stateList<ScrollableState>(find.byType(Scrollable))
              .where((s) => s.position.axis == Axis.vertical && s.position.hasContentDimensions)
              .fold(0.0, (m, s) => s.position.maxScrollExtent > m ? s.position.maxScrollExtent : m);
          if (more < 1) break;
          h += more;
          await draw(Size(size.width, h.ceilToDouble()));
        }
        if (h > size.height) await capture(t, '${e.key}__long');
        broken.addAll(brokenWords().where((w) => !broken.contains(w)));
      }
      expect(broken, isEmpty, reason: 'kelime ortadan bölündü');
      await t.binding.setSurfaceSize(protoSize);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
      t.takeException();
    });
  }
}

Future<void> _onbStep(WidgetTester t, int n) async {
  for (var i = 0; i < n; i++) {
    if (i == 1) {
      for (final g in ['buildMuscle', 'loseWeight']) {
        await t.ensureVisible(find.text('ev.goal.$g'.tr()));
        await t.pump();
        await t.tap(find.text('ev.goal.$g'.tr()));
        await t.pump();
      }
    }
    if (i == 2) {
      for (final k in ['ev.exp.newcomer', 'ev.onb.active0']) {
        // Küçük ekranda alttaki soru henüz çizilmemiş olabilir.
        for (var d = 0; d < 6 && find.text(k.tr()).evaluate().isEmpty; d++) {
          await t.drag(find.byType(Scrollable).last, const Offset(0, -120));
          await t.pump(const Duration(milliseconds: 300));
        }
        await t.ensureVisible(find.text(k.tr()));
        await t.pump();
        await t.tap(find.text(k.tr()));
        await t.pump();
      }
    }
    if (i == 4) {
      await t.ensureVisible(find.text('ev.eq.dumbbell'.tr()));
      await t.pump();
      await t.tap(find.text('ev.eq.dumbbell'.tr()));
      await t.pump();
    }
    if (i == 5) {
      for (var k = 0; k < 6; k++) {
        await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
        await t.pump(const Duration(milliseconds: 300));
      }
    }
    await t.tap(find.byType(EvButton).last);
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await t.pump(const Duration(milliseconds: 100));
  }
  await settle(t);
}

/// Sağlayıcılar sayfadan itilen ekranlarda ve pencerelerde de görünsün diye
/// ekran kendi Navigator'ında açılır (uygulamada sağlayıcılar en üsttedir).
class _Nested extends StatelessWidget {
  final Widget child;
  const _Nested({required this.child});
  @override
  Widget build(BuildContext context) => HeroControllerScope.none(
    child: Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => Material(type: MaterialType.transparency, child: child))),
  );
}
