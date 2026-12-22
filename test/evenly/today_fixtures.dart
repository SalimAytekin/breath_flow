import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';

import 'ux_harness.dart';

/// Bugün ekranının her kullanıcı durumu için gerçek model verisi. Hangi gün
/// çalıştırılırsa çalıştırılsın aynı ana görev çıkacak şekilde kurulur
/// (kaçırılan gün yalnız Pazartesi dışında mümkündür).
enum TodayCase {
  onboarding,
  baseline,
  planned,
  missed,
  rest,
  partial,
  resume,
  completed,
  checkpoint,
  program,
  suggested;

  bool get possibleToday => this != TodayCase.missed || DateTime.now().weekday > 1;
}

class TodayFixture {
  final BodyProfile profile;
  final BodyProgress progress;
  final ResumePoint? resume;
  const TodayFixture(this.profile, this.progress, [this.resume]);
}

CheckpointResult _check(int week, int daysAgo, int push, int sit, int plank) => CheckpointResult(
  at: DateTime.now().subtract(Duration(days: daysAgo)),
  week: week,
  values: {CheckTest.pushUp: push, CheckTest.sitToStand: sit, CheckTest.plank: plank},
  pushUpVariant: PushUpVariant.wall,
);

SessionRecord _session(int daysAgo, {bool full = true}) => SessionRecord(
  at: DateTime.now().subtract(Duration(days: daysAgo)),
  title: 'Alt vücut',
  programId: BodyProgress.journeyId,
  sessionIndex: 12,
  seconds: 17 * 60,
  exercises: 7,
  full: full,
);

ResumePoint resumePoint({DateTime? savedAt}) {
  final ex = uxContent.exerciseList.where((e) => !e.isBreathing).take(6).toList();
  return ResumePoint(
    key: 'k',
    title: const LText({'tr': 'Sabah seansı', 'en': 'Morning session', 'de': 'Morgeneinheit', 'es': 'Sesión de mañana'}),
    items: [
      for (var i = 0; i < ex.length; i++)
        BuiltItem(exercise: ex[i], block: i == 0 ? BlockKind.warmup : BlockKind.main, sets: 2, dosage: ex[i].dosage, restSeconds: 20),
    ],
    itemIndex: 3,
    seconds: 300,
    workSeconds: 150,
    completedItems: 3,
    savedAt: savedAt ?? DateTime.now().subtract(const Duration(minutes: 3)),
  );
}

TodayFixture todayFixture(TodayCase c) {
  final d = DateTime.now().weekday;
  if (c == TodayCase.onboarding) return TodayFixture(BodyProfile(), BodyProgress(persist: false));
  final profile =
      BodyProfile()
        ..goals = [Goal.buildMuscle, Goal.loseWeight]
        ..onboardingDone = true
        ..daysPerWeek = 3
        ..minutes = 20
        ..trainingDays =
            (d == 1
                ? [1, 3, 5]
                : d <= 5
                ? [d - 1, d, d + 2]
                : [1, d - 1, d]);
  if (c == TodayCase.rest) {
    final others = [1, 2, 3, 4, 5, 6, 7].where((i) => i != d && i.isOdd == d.isEven);
    profile.trainingDays = others.take(3).toList();
  }
  if (c == TodayCase.suggested) return TodayFixture(profile, BodyProgress(persist: false));
  if (c == TodayCase.program) {
    final p = BodyProgress(persist: false)..activeProgramId = 'active_start';
    p.completed['active_start'] = 4;
    if (d > 1) p.history.add(_session(1));
    return TodayFixture(profile, p);
  }
  final p =
      BodyProgress(persist: false)
        ..activeProgramId = BodyProgress.journeyId
        ..journeyAt = DateTime.now().subtract(Duration(days: c == TodayCase.baseline ? 0 : 30));
  if (c == TodayCase.baseline) return TodayFixture(profile, p);
  // Kontrol haftası (dizin 4) testi yapılmadıysa "checkpoint" durumu doğar.
  p.completed[BodyProgress.journeyId] = 13;
  p.checkpoints.addAll([if (c != TodayCase.checkpoint) _check(4, 1, 12, 13, 45), _check(0, 29, 8, 9, 30)]);
  if (c == TodayCase.completed) p.history.add(_session(0));
  if (c == TodayCase.partial) p.history.add(_session(0, full: false));
  if (c != TodayCase.missed && d > 1) p.history.add(_session(1));
  return TodayFixture(profile, p, c == TodayCase.resume ? resumePoint() : null);
}
