// Süre (K-60): tanışmada hedefe göre hazır süre, 45 dakikanın kasa gitmesi, ısınma ile
// soğumayı kapatma ve seans içinde atlama.
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_options.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../review/fixtures/audit_profiles.dart';
import '../review/metrics.dart';
import '../review/sim/virtual_user.dart';
import 'onboarding_helpers.dart';
import 'ux_harness.dart';

BuiltItem _it(String id, BlockKind block, {int sets = 1}) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: 20);
}

BuiltSession _session() => BuiltSession(
  programId: BodyProgress.journeyId,
  sessionIndex: 3,
  title: const LText({'tr': 'Alt vücut', 'en': 'Lower body'}),
  items: [
    _it('cat_cow', BlockKind.warmup),
    _it('march_in_place', BlockKind.warmup),
    _it('squat', BlockKind.main),
    _it('glute_bridge', BlockKind.main),
    _it('calf_raise', BlockKind.main),
    _it('figure_four_stretch', BlockKind.cooldown),
  ],
);

Future<void> _play(WidgetTester t) async {
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('flutter_tts'),
    (c) async => c.method == 'getVoices' ? <Object>[] : 1,
  );
  await pumpUx(t, SessionPlayerScreen(session: _session()), access: EvenlyAccess(premium: true));
  await t.pump(const Duration(milliseconds: 100));
  await _tap(t, find.text('ev.player.skipWarmup'.tr()));
  await tapReady(t);
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.tap(f);
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({'evenly_intro_ev_camera': true}));

  group('45 dakika kasa gider', () {
    final eng = V2JourneyEngine(loadExercises());
    const big = ['chest', 'back', 'shoulders', 'quads', 'hamstrings', 'glutes'];

    // Haftada ortalama set, kas grubuna göre (toparlanma haftaları hariç).
    Map<String, double> weekly(Profile p, int minutes) {
      final u = p.copy(minutes: minutes);
      final steps = simulate(eng, u, scenarios.first, weeks: 8).where((s) => !s.session.deload).toList();
      final v = weeklySets(steps.map((s) => s.session));
      return {for (final g in volumeGroups) g: (v[g] ?? 0) / steps.length * p.days};
    }

    test('kas hedefinde hiçbir büyük grup 30 dakikadakinden az set almaz, toplam artar', () {
      for (final p in [...profiles, ...edgeProfiles].where((p) => p.goals.first == Goal.buildMuscle && p.days <= 4)) {
        final a = weekly(p, 30), b = weekly(p, 45);
        for (final g in big) {
          expect(b[g]!, greaterThanOrEqualTo(a[g]! - 0.6), reason: '${p.id} $g 30: $a 45: $b');
        }
        double sum(Map<String, double> m) => big.fold(0, (x, g) => x + m[g]!);
        expect(sum(b), greaterThanOrEqualTo(sum(a)), reason: p.id);
      }
    });
  });

  test('hedefe göre önerilen süre', () {
    expect(suggestedMinutes(const [Goal.buildMuscle], 1), 45);
    expect(suggestedMinutes(const [Goal.buildMuscle], 0), 30);
    expect(suggestedMinutes(const [Goal.loseWeight], 0), 30);
    expect(suggestedMinutes(const [Goal.flexibility], 3), 20);
    expect(suggestedMinutes(const [], null), 20);
  });

  test('iki hedefte sıra önemli değildir: çok süre isteyen hedefin süresi gelir', () {
    for (final a in Goal.values) {
      for (final b in Goal.values) {
        final both = suggestedMinutes([a, b], 1);
        expect(both, suggestedMinutes([b, a], 1), reason: '$a $b');
        expect(both, greaterThanOrEqualTo(suggestedMinutes([a], 1)), reason: '$a $b');
      }
    }
    expect(suggestedMinutes(const [Goal.posture, Goal.buildMuscle], 1), 45);
    expect(suggestedMinutes(const [Goal.posture, Goal.loseWeight], 1), 30);
  });

  testWidgets('tanışma: kas hedefinde 45 dakika hazır gelir, kişinin seçimi hedef değişse de kalır', (t) async {
    final profile = BodyProfile();
    await pumpOnboarding(t, profile: profile, progress: BodyProgress());
    await nextOnb(t);
    await pickOnb(t, 'ev.goal.buildMuscle');
    await nextOnb(t);
    await pickOnb(t, 'ev.exp.newcomer');
    await pickOnb(t, 'ev.onb.active1');
    await nextOnb(t);
    bool on(int m) => t.widgetList<EvChip>(find.byType(EvChip)).firstWhere((c) => c.label == minutesLabel(m)).selected;
    expect(on(45), isTrue);
    expect(find.text('ev.onb.timeTip'.tr(args: [minutesLabel(45)])), findsOneWidget);
    await _tap(t, find.text(minutesLabel(15)).first);
    expect(on(15), isTrue);
    expect(on(45), isFalse);
    expect(find.text('ev.onb.timeTip'.tr(args: [minutesLabel(45)])), findsOneWidget);
  });

  group('ısınma ve soğuma kapatılır', () {
    test('ana bölümü olmayan seans aynen kalır', () {
      final s = BuiltSession(title: const LText({'tr': 'Mola'}), items: [_it('cat_cow', BlockKind.warmup), _it('figure_four_stretch', BlockKind.cooldown)]);
      expect(s.mainOnly.items.length, 2);
      expect(_session().mainOnly.items.map((i) => i.block).toSet(), {BlockKind.main});
      expect(_session().mainOnly.sessionIndex, 3);
    });

    for (final (name, screen) in [
      ('kişisel plan', () => const SessionPreviewScreen.journey()),
      ('hazır program', () => SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0)),
    ]) {
      testWidgets('$name: süre kısalır, seçim saklanır ve seans ana hareketle başlar', (t) async {
        final profile = BodyProfile()
          ..onboardingDone = true
          ..goals = [Goal.buildMuscle]
          ..minutes = 45
          ..equipment = {Equipment.dumbbell, Equipment.mat}
          ..dumbbells = [2, 4, 6, 8, 10];
        final progress = BodyProgress();
        await progress.startJourney();
        await progress.setScreening('cleared');
        await pumpUx(t, screen(), profile: profile, progress: progress, access: EvenlyAccess(premium: true));
        await t.pump(const Duration(milliseconds: 400));
        final row = find.text('ev.start.ends'.tr());
        await t.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
        await t.pump();
        await t.ensureVisible(row);
        await t.pump();
        await _tap(t, find.byType(Switch));
        expect(profile.skipEnds, isTrue);
        expect(find.text('ev.start.endsOff'.tr()), findsOneWidget);
        final again = BodyProfile();
        await again.applyBackup(profile.toBackup());
        expect(again.skipEnds, isTrue, reason: 'sonraki seanslarda da geçerli');
        await _tap(t, find.text('ev.start.go'.tr()));
        for (var i = 0; i < 10 && find.byType(SessionPlayerScreen).evaluate().isEmpty; i++) {
          await t.pump(const Duration(milliseconds: 200));
        }
        final s = t.widget<SessionPlayerScreen>(find.byType(SessionPlayerScreen)).session;
        expect(s.items, isNotEmpty);
        expect(s.items.every((i) => i.block == BlockKind.main), isTrue);
        await t.pumpWidget(const SizedBox());
      });
    }

    testWidgets('kartlardaki süre de önizlemeyle aynıdır', (t) async {
      final profile = BodyProfile();
      late BuildContext ctx;
      await pumpUx(t, Builder(builder: (c) {
        ctx = c;
        return const SizedBox();
      }), profile: profile);
      final p = uxContent.program('dumbbell_strength')!;
      final whole = buildFor(ctx, p, 0);
      await profile.setSkipEnds(true);
      expect(buildFor(ctx, p, 0).totalSeconds, whole.mainOnly.totalSeconds);
      expect(buildFor(ctx, p, 0, whole: true).totalSeconds, whole.totalSeconds);
    });
  });

  group('seans içinde atlama', () {
    test('ısınmanın kalanı atlanır, ana bölümde atlanacak bir şey yoktur', () {
      final c = SessionPlayerController(items: _session().items, library: uxContent.exercises)..start();
      addTearDown(c.dispose);
      expect(c.canSkipBlock, isTrue);
      c.skipBlock();
      expect(c.item.exercise.id, 'squat');
      expect(c.phase, PlayerPhase.rest, reason: 'hazırlanma süresi verilir');
      expect(c.waivedAt, {0, 1});
      expect(c.canSkipBlock, isFalse);
      c.skipBlock();
      expect(c.item.exercise.id, 'squat');
    });

    testWidgets('ısınma ve soğuma atlanınca antrenman yarım sayılmaz', (t) async {
      await _play(t);
      expect(find.text('ev.player.skipWarmup'.tr()), findsNothing);
      expect(find.text('ev.block.main'.tr()), findsOneWidget);
      for (var i = 0; i < 400 && find.text('ev.player.skipCooldown'.tr()).evaluate().isEmpty; i++) {
        final done = find.text('ev.player.doneSet'.tr());
        if (done.evaluate().isNotEmpty) await t.tap(done, warnIfMissed: false);
        await t.pump(const Duration(seconds: 1));
      }
      await _tap(t, find.text('ev.player.skipCooldown'.tr()));
      await t.pump(const Duration(seconds: 1));
      final sum = t.widget<SessionSummaryScreen>(find.byType(SessionSummaryScreen));
      expect(sum.completedItems, 3);
      expect(sum.session.items.length, 3);
      expect(find.text('ev.summary.partialTitle'.tr()), findsNothing);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('ısınmayı atlayıp çıkan kaldığı ana hareketten devam eder', (t) async {
      await _play(t);
      await t.pump(const Duration(seconds: 2));
      await t.pumpWidget(const SizedBox());
      await t.pump();
      final p = ResumeStore.instance.point(uxContent.exercises)!;
      expect(p.items.map((i) => i.exercise.id), ['squat', 'glute_bridge', 'calf_raise', 'figure_four_stretch']);
      expect(p.itemIndex, 0);
      await ResumeStore.instance.clear(key: p.key);
    });
  });
}

