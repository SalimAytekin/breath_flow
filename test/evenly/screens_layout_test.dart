import 'dart:async';
import 'dart:io';

import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_summary_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_favorites.dart';
import 'package:breathe_flow/evenly/mind/sleep/dream_journal_screen.dart';
import 'package:breathe_flow/models/journal_entry.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_center_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_insights_screen.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_log_screen.dart';
import 'package:breathe_flow/evenly/mind/sounds/mind_audio.dart';
import 'package:breathe_flow/evenly/mind/sounds/mixer_sheet.dart';
import 'package:breathe_flow/evenly/mind/sounds/now_playing_bar.dart';
import 'package:breathe_flow/evenly/mind/sounds/sound_library_screen.dart';
import 'package:breathe_flow/evenly/mind/sounds/sound_player_screen.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/intro/ev_intros.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/journey_widgets.dart';
import 'package:breathe_flow/features/body/ui/body_info_screen.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:breathe_flow/features/coach/ui/coach_result_screen.dart';
import 'package:breathe_flow/features/coach/ui/live_coach_screen.dart';
import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/features/body/ui/programs_screen.dart';
import 'package:breathe_flow/features/body/ui/gains_widgets.dart' show BadgesScreen;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Yeni Evenly ekranlarını dar/geniş ekran ve büyük yazı ölçeğinde çizer.
/// Bir RenderFlex taşması test hatası olarak raporlanır.
late BodyContent content;

Widget _app(Widget child, {required Size size, required double scale, String locale = 'tr'}) {
  return EasyLocalization(
    supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
    path: 'assets/translations',
    fallbackLocale: const Locale('tr', 'TR'),
    startLocale: locale == 'tr' ? const Locale('tr', 'TR') : const Locale('en', 'US'),
    useOnlyLangCode: false,
    saveLocale: false,
    child: MultiProvider(
      providers: [
        ChangeNotifierProvider<BodyContent>.value(value: content),
        ChangeNotifierProvider(create: (_) => BodyProfile()),
        ChangeNotifierProvider(create: (_) => BodyProgress(persist: false)),
        ChangeNotifierProvider(create: (_) => CoachAccess()),
        ChangeNotifierProvider(create: (_) => CoachHistory(persist: false)),
        ChangeNotifierProvider(create: (_) => EvenlyAccess()),
      ],
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
          child: MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: EvenlyTheme.dark,
            home: Scaffold(body: child),
          ),
        ),
      ),
    ),
  );
}

class _QuietSource implements PoseSource {
  @override
  Stream<PoseStreamEvent> get events => const Stream.empty();
  @override
  Future<PoseStreamStart> start({bool front = true, PoseModel model = PoseModel.mlkitBase}) async => const PoseStreamStart(1, true);
  @override
  Future<void> stop() async {}
}

MovementSummary _sampleSummary() => const MovementSummary(
      specId: 'squat',
      reps: 8,
      partialAttempts: 2,
      durationMs: 64000,
      activeMs: 60000,
      trackingCoverage: 0.92,
      repRecords: [],
      faultCounts: {'chestUp': 3, 'heelsDown': 1},
      lowConfidenceFaults: {'heelsDown'},
      romMetric: 'knee',
      romValues: [72, 80, 78],
    );

class _ActiveProgram extends StatelessWidget {
  const _ActiveProgram();
  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => BodyProgress(persist: false)..activeProgramId = 'active_start',
        child: ProgramDetailScreen(program: content.program('active_start')!),
      );
}

/// Yolculuktaki kullanıcı: kas hedefi, 5. hafta (kontrol noktası haftası).
BodyProfile _journeyProfile() {
  final p = BodyProfile()
    ..goals = [Goal.buildMuscle, Goal.loseWeight]
    ..onboardingDone = true
    ..daysPerWeek = 3
    ..minutes = 20;
  final now = DateTime.now();
  for (var i = 0; i < 5; i++) {
    BodyProfile.addWeightEntry(p.weightLog, WeightEntry(now.subtract(Duration(days: 28 - i * 7)), 84 - i * 0.6));
  }
  return p;
}

BodyProgress _journeyProgress({bool results = true}) {
  final now = DateTime.now();
  final p = BodyProgress(persist: false)
    ..activeProgramId = BodyProgress.journeyId
    ..journeyAt = now.subtract(const Duration(days: 30));
  p.completed[BodyProgress.journeyId] = 13; // 5. hafta, 2. gün
  if (results) {
    p.checkpoints.addAll([
      CheckpointResult(
        at: now.subtract(const Duration(days: 1)),
        week: 4,
        values: {CheckTest.pushUp: 12, CheckTest.sitToStand: 13, CheckTest.plank: 45},
        pushUpVariant: PushUpVariant.wall,
      ),
      CheckpointResult(
        at: now.subtract(const Duration(days: 29)),
        week: 0,
        values: {CheckTest.pushUp: 8, CheckTest.sitToStand: 9, CheckTest.plank: 30},
        pushUpVariant: PushUpVariant.wall,
      ),
    ]);
  }
  return p;
}

Widget _journey(Widget child, {bool results = true, BodyProgress? progress}) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => _journeyProfile()),
        ChangeNotifierProvider(create: (_) => progress ?? _journeyProgress(results: results)),
      ],
      child: child,
    );

/// Son günlerin örnek uyku kayıtları (biri kısa, biri uzun gece).
List<SleepEntry> _sampleSleep() {
  final now = DateTime.now();
  SleepEntry night(int daysAgo, int bedH, int bedM, int wakeH, int wakeM) {
    final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysAgo));
    return SleepEntry(
      date: d,
      bedTime: DateTime(d.year, d.month, d.day, bedH, bedM),
      wakeTime: DateTime(d.year, d.month, d.day, wakeH, wakeM),
    );
  }

  return [night(0, 23, 10, 6, 45), night(1, 0, 30, 5, 20), night(2, 22, 0, 8, 40), night(4, 23, 45, 7, 0), night(9, 23, 0, 7, 0)];
}

Widget _withSleep(Widget child) => Provider<List<SleepEntry>>.value(value: _sampleSleep(), child: child);

Widget _premium(Widget child) => ChangeNotifierProvider(create: (_) => EvenlyAccess(premium: true), child: child);

List<JournalEntry> _sampleJournal() {
  final now = DateTime.now();
  return [
    JournalEntry(
      date: now,
      mood: 'great',
      dream: 'Uzun bir deniz kıyısında yürüyordum; dalgalar çok yavaştı ve gökyüzü turuncuydu. Sonra bir trene bindim.',
      note: 'Akşam kahve içmedim.',
    ),
    JournalEntry(date: now.subtract(const Duration(days: 2)), mood: 'tired', dream: '', note: 'Geç yattım, sık uyandım.'),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });

  final screens = <String, Widget Function()>{
    'today': () => const TodayTab(),
    'body': () => const BodyTab(),
    'bodyCustom': () {
      final p = _journeyProgress()
        ..favorites.addAll(['squat', 'plank'])
        ..customSessions.add(CustomSession(
          id: 'c1',
          name: 'Akşam kuvvet ve esneme seansı',
          items: const [CustomItem(exerciseId: 'squat', sets: 3, amount: 12), CustomItem(exerciseId: 'plank', sets: 2, amount: 30)],
          updatedAt: DateTime(2026),
        ));
      return _journey(const BodyTab(), progress: p);
    },
    'progress': () => const ProgressTab(),
    'progressCoach': () => ChangeNotifierProvider(
          create: (_) => CoachHistory(persist: false)
            ..records.addAll([
              CoachSessionRecord(exerciseId: 'squat', at: DateTime(2026, 12, 6, 9), summary: const {'reps': 12}),
              CoachSessionRecord(exerciseId: 'neck_side_bend', at: DateTime(2026, 12, 5, 9), summary: const {'reps': 6}),
            ]),
          child: const ProgressTab(),
        ),
    'todayJourneyDue': () => _journey(const TodayTab(), results: false),
    'todayJourney': () => _journey(const TodayTab()),
    'progressJourney': () => _journey(const ProgressTab()),
    'progressMixed': () => ChangeNotifierProvider(
          create: (_) => BodyProgress(persist: false)
            ..history.addAll([
              SessionRecord(at: DateTime(2026, 12, 6, 9), title: 'Sabah nefesi', seconds: 95, exercises: 1, kind: SessionRecord.kindMind),
              SessionRecord(at: DateTime(2026, 12, 5, 9), title: 'Dik duruş · Hafta 1 seans 2', seconds: 1260, exercises: 6, camera: true, kcal: 80),
              SessionRecord(at: DateTime(2026, 12, 3, 9), title: 'Dik duruş · Hafta 1 seans 1', seconds: 1180, exercises: 6),
            ]),
          child: const ProgressTab(),
        ),
    'history': () => ChangeNotifierProvider(
          create: (_) => BodyProgress(persist: false)
            ..history.addAll([
              SessionRecord(at: DateTime.now(), title: 'Sabah nefesi', seconds: 95, exercises: 1, kind: SessionRecord.kindMind),
              SessionRecord(at: DateTime.now(), title: 'Dik duruş · Hafta 1 seans 2 uzun başlık denemesi', seconds: 1260, exercises: 6, camera: true),
            ]),
          child: const HistoryScreen(),
        ),
    'badges': () => const BadgesScreen(),
    'programs': () => const ProgramsScreen(),
    'journeyMap': () => _journey(const JourneyMapScreen()),
    'checkpoint': () => _journey(const CheckpointScreen(week: 4), results: false),
    'mind': () => const MindTab(),
    'mindSetup': () => BreathSetupScreen(exercise: MindCatalog.exercises().first),
    'mindSetupMood': () => BreathSetupScreen(
          exercise: MindCatalog.moods.first.exercise!,
          mood: MindCatalog.moods.first,
        ),
    'mindSummary': () => MindSummaryScreen(exercise: MindCatalog.exercises().first, seconds: 180, cycles: 11),
    'favorites': () => MindFavoritesScreen(
          exerciseIds: MindCatalog.exercises().take(3).map((e) => e.type.name).toList(),
          soundIds: MindCatalog.sounds().reversed.take(3).map((s) => s.id).toList(),
        ),
    'favoritesEmpty': () => const MindFavoritesScreen(),
    'sounds': () => const SoundLibraryScreen(),
    'soundPlayer': () => SoundPlayerScreen(sound: MindCatalog.sounds().first),
    'soundPlayerLong': () => SoundPlayerScreen(sound: MindCatalog.sounds().last),
    'mixerSheet': () => const MixerSheet(),
    'nowPlaying': () => Align(
          alignment: Alignment.bottomCenter,
          child: NowPlayingBar(
            state: NowPlaying(single: MindCatalog.sounds().first, timerSeconds: 1805),
            onOpen: () {},
            onToggle: () {},
            onStop: () {},
          ),
        ),
    'nowPlayingMix': () => Align(
          alignment: Alignment.bottomCenter,
          child: NowPlayingBar(state: NowPlaying(mix: MindCatalog.sounds().take(3).toList()), onOpen: () {}, onStop: () {}),
        ),
    'sleepCenterEmpty': () => const SleepCenterScreen(),
    'sleepCenter': () => _withSleep(const SleepCenterScreen()),
    'sleepLog': () => const SleepLogScreen(),
    'sleepLogEdit': () => SleepLogScreen(existing: _sampleSleep()[1]),
    'sleepInsights': () => _withSleep(const SleepInsightsScreen()),
    'sleepInsightsPremium': () => _premium(_withSleep(const SleepInsightsScreen())),
    'sleepInsightsEmptyPremium': () => _premium(const SleepInsightsScreen()),
    'dreamJournal': () => Provider<List<JournalEntry>>.value(value: _sampleJournal(), child: const DreamJournalScreen()),
    'dreamJournalEmpty': () => const DreamJournalScreen(),
    'programActive': () => const _ActiveProgram(),
    'library': () => const LibraryScreen(),
    'program': () => ProgramDetailScreen(program: content.program('active_start')!),
    'exercise': () => ExerciseDetailScreen(exercise: content.exercise('squat')!),
    'customNew': () => const CustomSessionScreen(firstExerciseId: 'squat'),
    'customEdit': () => CustomSessionScreen(
          initial: CustomSession(
            id: 'c1',
            name: 'Sabah kuvvet seansı, uzun bir ad',
            items: const [
              CustomItem(exerciseId: 'squat', sets: 3, amount: 12),
              CustomItem(exerciseId: 'bird_dog', sets: 2, amount: 8),
              CustomItem(exerciseId: 'plank', sets: 2, amount: 30),
            ],
            updatedAt: DateTime(2026),
          ),
        ),
    'exerciseNeck': () => ExerciseDetailScreen(exercise: content.exercise('neck_side_bend')!),
    'preview': () => SessionPreviewScreen(program: content.program('upright_easy')!, sessionIndex: 0),
    'onboarding': () => const BodyOnboardingScreen(),
    'onboardingRoot': () => const BodyOnboardingScreen(root: true),
    'bodyInfo': () => const BodyInfoScreen(),
    'coachSetup': () => CoachSetupScreen(exercise: content.exercise('squat')!, spec: CoachSpecs.squat),
    'coachLive': () => LiveCoachScreen(exercise: content.exercise('squat')!, spec: CoachSpecs.squat, source: _QuietSource()),
    'coachResult': () => CoachResultScreen(exercise: content.exercise('squat')!, spec: CoachSpecs.squat, summary: _sampleSummary()),
    'summaryJourney': () {
      final s = content.builder.build(content.program('upright_easy')!, 0, const BuildContextData());
      return _journey(SessionSummaryScreen(
        session: BuiltSession(programId: BodyProgress.journeyId, sessionIndex: 14, title: s.title, items: s.items, removedCount: 0),
        seconds: 900,
        workSeconds: 600,
        completedItems: 6,
      ));
    },
    for (final tab in [EvenlyTabs.mind])
      'intro$tab': () => Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.forTab(tab)!)),
    'introCamera': () => Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.camera())),
    'summary': () => SessionSummaryScreen(
          session: content.builder.build(content.program('upright_easy')!, 0, const BuildContextData()),
          seconds: 600,
          workSeconds: 400,
          completedItems: 6,
        ),
  };

  const sizes = [Size(320, 640), Size(412, 915)];
  const scales = [1.0, 1.3, 1.5];

  for (final entry in screens.entries) {
    for (final size in sizes) {
      for (final scale in scales) {
        for (final locale in ['tr', 'en']) {
          testWidgets('${entry.key} ${size.width.toInt()}w x$scale $locale', (tester) async {
            tester.view.physicalSize = size;
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            await tester.runAsync(() async {
              await tester.pumpWidget(_app(entry.value(), size: size, scale: scale, locale: locale));
              await Future<void>.delayed(const Duration(milliseconds: 50));
            });
            await tester.pump(const Duration(milliseconds: 100));
            await tester.pump(const Duration(milliseconds: 400));
            expect(tester.takeException(), isNull);
            // çevrilmemiş anahtar ekranda görünmemeli
            expect(find.textContaining('ev.'), findsNothing);
          });
        }
      }
    }
  }

  testWidgets('kontrol noktası akışı: sayaç, adım adım giriş, atlama ve kayıt', (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final progress = _journeyProgress(results: false);
    await tester.runAsync(() async {
      await tester.pumpWidget(_app(_journey(const CheckpointScreen(week: 4), progress: progress), size: const Size(412, 915), scale: 1, locale: 'tr'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teste başla'));
    await tester.pumpAndSettle();
    // 1) Duvar şınavı (yeni başlayan): sayaç yok, 3 tekrar gir
    expect(find.text('Duvar şınavı'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byTooltip('+1'));
      await tester.pump();
    }
    await tester.tap(find.text('Kaydet ve devam'));
    await tester.pumpAndSettle();
    // 2) 30 sn otur-kalk: atla
    expect(find.text('30 sn sandalyeden kalkma'), findsOneWidget);
    await tester.tap(find.text('Bu testi atla'));
    await tester.pumpAndSettle();
    // 3) Plank: kronometre 3 sn, durdur, değer otomatik gelir
    await tester.tap(find.text('Süreyi başlat'));
    for (var i = 0; i < 32; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.tap(find.text('Durdur'));
    await tester.pumpAndSettle();
    expect(find.text('3 sn'), findsOneWidget);
    await tester.ensureVisible(find.text('Sonuçları kaydet'));
    await tester.tap(find.text('Sonuçları kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Kontrol tamam'), findsOneWidget);
    final saved = progress.checkpointFor(4)!;
    expect(saved.values, {CheckTest.pushUp: 3, CheckTest.plank: 3});
    expect(saved.pushUpVariant, PushUpVariant.wall);
    expect(tester.takeException(), isNull);
  });
}
