// Planı düzenlemek ilerlemeyi silmez: ana hedef aynıysa yolculuk kaldığı
// haftadan sürer; motor yapılan tekrarları ve ağırlıkları unutmaz.
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/plan_ready_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'onboarding_helpers.dart';
import 'ux_harness.dart';

BodyProfile _profile() => BodyProfile()
  ..loaded = true
  ..onboardingDone = true
  ..goals = [Goal.buildMuscle]
  ..experience = Experience.regular
  ..activeDays = 3
  ..minutes = 30
  ..daysPerWeek = 3
  ..trainingDays = [1, 3, 5]
  ..equipment = {Equipment.none, Equipment.dumbbell};

/// Haftada 3 gün, [n] seans yapılmış yolculuk.
Future<BodyProgress> _progress(int n) async {
  final p = BodyProgress(persist: false)..screening = 'clear';
  final start = DateTime.now().subtract(Duration(days: n ~/ 3 * 7 + 6));
  await p.startJourney(at: start);
  for (var i = 0; i < n; i++) {
    final at = start.add(Duration(days: i ~/ 3 * 7 + i % 3 * 2, hours: 1));
    await p.recordSession(SessionRecord(programId: BodyProgress.journeyId, sessionIndex: i, title: 's', at: at, seconds: 1700, exercises: 8, effort: Effort.right));
    await p.recordExerciseLogs([
      ExerciseLog(exerciseId: 'dumbbell_floor_press', at: at, index: i, setsPlanned: 3, setsDone: 3, target: 10, done: 10, loadKg: 12),
    ]);
  }
  return p;
}

Future<void> _open(WidgetTester t, BodyProfile profile, BodyProgress progress) async {
  await pumpUx(
    t,
    Builder(
      builder: (c) => Scaffold(
        body: Center(child: TextButton(onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => const BodyOnboardingScreen())), child: const Text('duzenle'))),
      ),
    ),
    profile: profile,
    progress: progress,
  );
  await t.tap(find.text('duzenle'));
  await settleOnb(t);
}

/// Hedef adımından plan ekranına (sağlık soruları sonuna kadar görülür).
Future<void> _toEnd(WidgetTester t) async {
  for (var i = 0; i < 12 && find.byType(PlanReadyView).evaluate().isEmpty; i++) {
    if (mainButton(t).onPressed == null) {
      await t.drag(find.byType(ListView).last, const Offset(0, -900));
      await settleOnb(t);
    } else {
      await nextOnb(t);
    }
  }
}

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sıra: hafta korunur, o hafta yapılanlar sayılır', () {
    int at(int i, int a, int b) => BodyProgress.indexAfterEdit(i, oldDays: a, newDays: b);
    expect(at(25, 3, 3), 25);
    expect(at(25, 3, 5), 41, reason: '9. hafta, 1 seans yapılmış');
    expect(at(41, 5, 3), 25);
    expect(at(44, 5, 3), 27, reason: 'haftanın bütün günleri yapılmış: sonraki hafta');
    expect(at(0, 4, 2), 0);
  });

  test('gün sayısı değişince seans, kayıt ve sıradaki seans birbirini tutar', () async {
    final p = await _progress(25);
    await p.continueJourney(oldDays: 3, newDays: 5);
    expect(p.journeyIndex, 41);
    expect(p.journeyFrom + p.journeyIndex, 25, reason: 'yarım kalan seansın numarası değişmez');
    final h = p.journeyHistory();
    expect(h.sessions.last.index, 40);
    expect(h.log.last.index, 40);
    expect(h.sessions.length, 25);
    await p.continueJourney(oldDays: 5, newDays: 3);
    expect(p.journeyIndex, 25);
    expect(p.journeyHistory().log.last.index, 24);
  });

  testWidgets('süre ve gün değişince 9. haftadan devam eder; önizleme kaydedilen seansla aynı', (t) async {
    final profile = _profile(), progress = await _progress(25);
    final started = progress.journeyAt;
    await _open(t, profile, progress);
    expect(find.text('ev.goal.buildMuscle'.tr()), findsWidgets, reason: 'karşılama ekranı atlanır');
    await _toEnd(t);
    final d = t.widget<PlanReadyView>(find.byType(PlanReadyView)).data;
    expect(d.index, 25);
    expect(find.text('ev.plan.keepsWeek'.tr(args: ['9'])), findsOneWidget);
    await t.tap(find.widgetWithText(EvButton, 'ev.onb.saveEdit'.tr()));
    await settleOnb(t);
    expect(find.byType(BodyOnboardingScreen), findsNothing);
    expect(progress.journeyAt, started);
    expect(progress.journeyIndex, 25);
    final ctx = t.element(find.text('duzenle'));
    final next = buildJourneyV2(ctx).built;
    expect([for (final i in next.items) i.exercise.id], [for (final i in d.first.items) i.exercise.id]);
    expect(ctx.read<BodyProgress>().journeyHistory().log.length, 25);
  });

  testWidgets('ana hedef değişince yeni yolculuk başlar ve önceden söylenir', (t) async {
    final profile = _profile(), progress = await _progress(25);
    await _open(t, profile, progress);
    await pickOnb(t, 'ev.goal.buildMuscle');
    await pickOnb(t, 'ev.goal.loseWeight');
    await _toEnd(t);
    expect(find.text('ev.plan.restarts'.tr()), findsOneWidget);
    await t.tap(find.widgetWithText(EvButton, 'ev.onb.saveEdit'.tr()));
    await settleOnb(t);
    expect(progress.journeyIndex, 0);
    expect(progress.history.length, 25, reason: 'geçmiş silinmez');
  });
}
