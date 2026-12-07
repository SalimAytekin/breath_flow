import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/gains.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:flutter_test/flutter_test.dart';

SessionRecord _rec(DateTime at, {int seconds = 600, String kind = SessionRecord.kindBody}) =>
    SessionRecord(at: at, title: 't', seconds: seconds, exercises: 5, kind: kind);

void main() {
  test('kazanım aşaması haftaya göre', () {
    expect(Gains.stageFor(0), GainStage.early);
    expect(Gains.stageFor(1), GainStage.early);
    expect(Gains.stageFor(2), GainStage.middle);
    expect(Gains.stageFor(5), GainStage.middle);
    expect(Gains.stageFor(6), GainStage.late);
  });

  test('en iyi gelişim: başlangıçla son ölçüm karşılaştırılır', () {
    expect(Gains.bestImprovement(const []), isNull);
    final base = CheckpointResult(at: DateTime(2026, 1, 1), week: 0, values: const {CheckTest.sitToStand: 10, CheckTest.plank: 30});
    final last = CheckpointResult(at: DateTime(2026, 2, 1), week: 4, values: const {CheckTest.sitToStand: 14, CheckTest.plank: 30});
    final d = Gains.bestImprovement([last, base]);
    expect(d, isNotNull);
    expect(d!.test, CheckTest.sitToStand);
    expect(d.from, 10);
    expect(d.to, 14);
  });

  test('rozetler: seans sayısı, dakika ve nefes ayrı sayılır', () async {
    final p = BodyProgress(persist: false);
    final now = DateTime(2026, 12, 9, 12); // Çarşamba
    expect(Milestones.earned(Milestones.evaluate(p, weeklyGoal: 3, journeyDays: 3, now: now)), isEmpty);
    for (var i = 0; i < 3; i++) {
      await p.recordSession(_rec(now.subtract(Duration(days: i))));
    }
    for (var i = 0; i < 5; i++) {
      await p.recordSession(_rec(now.subtract(Duration(hours: i + 1)), seconds: 60, kind: SessionRecord.kindMind));
    }
    final got = Milestones.earned(Milestones.evaluate(p, weeklyGoal: 3, journeyDays: 3, now: now));
    expect(got, containsAll({Milestone.first, Milestone.three, Milestone.mind5}));
    expect(got, isNot(contains(Milestone.ten)));
    expect(got, isNot(contains(Milestone.minutes100)));
    final ten = Milestones.evaluate(p, weeklyGoal: 3, journeyDays: 3, now: now).firstWhere((s) => s.m == Milestone.ten);
    expect(ten.ratio, closeTo(0.3, 1e-9));
  });

  test('hafta özeti yalnız Pazartesi–Çarşamba ve geçen hafta seans varsa', () async {
    final p = BodyProgress(persist: false);
    final mon = DateTime(2026, 12, 7, 9);
    expect(WeekRecap.of(p, weeklyGoal: 2, now: mon), isNull);
    await p.recordSession(_rec(DateTime(2026, 12, 1, 9)));
    await p.recordSession(_rec(DateTime(2026, 12, 3, 9)));
    await p.recordSession(_rec(DateTime(2026, 11, 25, 9)));
    final r = WeekRecap.of(p, weeklyGoal: 2, now: mon)!;
    expect(r.sessions, 2);
    expect(r.minutes, 20);
    expect(r.previousSessions, 1);
    expect(r.goalMet, isTrue);
    expect(WeekRecap.of(p, weeklyGoal: 3, now: mon)!.goalMet, isFalse);
    expect(WeekRecap.of(p, weeklyGoal: 2, now: DateTime(2026, 12, 10, 9)), isNull); // Perşembe
  });
}
