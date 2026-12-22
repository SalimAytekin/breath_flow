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

/// İlerleme ekranının kullanıcı durumları.
enum ProgressCase { fresh, breathOnly, regular, veteran }

/// Hafta hafta kayıtlar: [body] ve [mind], bugünden geriye haftalık seans sayısı
/// (ilk değer bu hafta). Bu haftanın kayıtları yalnız bugüne kadar olan günlere
/// yazılır; çalıştırıldığı güne göre haftaya sığmayan kayıt atlanmaz, aynı güne
/// düşer.
void fillWeeks(BodyProgress p, List<int> body, {List<int> mind = const []}) {
  final now = DateTime.now();
  const days = [0, 2, 4, 1, 5, 3, 6];
  const titles = ['Alt vücut', 'Üst vücut', 'Tüm vücut'];
  for (var w = 0; w < body.length; w++) {
    DateTime day(int i, int hour) {
      final d = w == 0 ? days[i].clamp(0, now.weekday - 1) : days[i];
      final at = DateTime(now.year, now.month, now.day - now.weekday + 1 - 7 * w + d, hour, 10 * i);
      return at.isAfter(now) ? now.subtract(Duration(minutes: 5 + i)) : at;
    }

    for (var i = 0; i < body[w]; i++) {
      // Beşte biri yolculuk dışı kısa seans: takvim haftasına sayılır, yolculuğu ilerletmez.
      final extra = (w + i) % 5 == 1;
      p.history.add(SessionRecord(at: day(i, 18), title: extra ? 'Masa başı molası' : titles[i % 3], programId: extra ? null : BodyProgress.journeyId, sessionIndex: extra ? null : 0, seconds: (16 + (w * 3 + i * 5) % 9) * 60, exercises: 7, kcal: 80));
    }
    for (var i = 0; i < (w < mind.length ? mind[w] : 0); i++) {
      p.history.add(SessionRecord(at: day(i, 21), title: 'Uzunca Nefes Ver', programId: 'mind', kind: SessionRecord.kindMind, seconds: 180, exercises: 0));
    }
  }
  p.history.sort((a, b) => b.at.compareTo(a.at));
  // Yolculuk sayacı, uygulamanın kaydederken yaptığı gibi yolculuk seanslarını izler.
  p.journeyAt = now.subtract(Duration(days: 7 * body.length));
  p.completed[BodyProgress.journeyId] = p.history.where((r) => r.programId == BodyProgress.journeyId).length;
}

TodayFixture progressFixture(ProgressCase c) {
  final now = DateTime.now();
  final f = todayFixture(switch (c) {
    ProgressCase.fresh || ProgressCase.breathOnly => TodayCase.baseline,
    _ => TodayCase.planned,
  });
  final p = f.progress;
  p.history.clear();
  void weights(List<double> kg, int step) {
    for (final (i, v) in kg.indexed) {
      BodyProfile.addWeightEntry(f.profile.weightLog, WeightEntry(now.subtract(Duration(days: (kg.length - 1 - i) * step)), v));
    }
  }

  switch (c) {
    case ProgressCase.fresh:
      break;
    case ProgressCase.breathOnly:
      fillWeeks(p, [0, 0], mind: [2, 1]);
    case ProgressCase.regular:
      fillWeeks(p, [2, 3, 3, 1, 2], mind: [1, 2, 0, 1, 0]);
      weights([84, 83.6, 83.1, 82.4, 81.8], 7);
    case ProgressCase.veteran:
      fillWeeks(
        p,
        [2, 3, 4, 3, 3, 3, 1, 3, 3, 4, 3, 2, 3, 3, 0, 0, 2, 3, 3, 3, 2, 3, 1, 2, 3, 2, 2, 1, 2, 3, 1, 2],
        mind: [2, 1, 3, 0, 1, 2, 1, 0, 2, 1, 1, 0, 3, 1, 0, 1, 2, 0, 1, 1, 0, 2, 0, 1, 0, 0, 1],
      );
      weights([86.2, 85.4, 84.9, 84.1, 83.8, 83.9, 82.7, 82.1, 81.6, 81.2], 23);
      p.checkpoints
        ..clear()
        ..addAll([
          for (final (i, v) in const [(18, 17, 90), (16, 16, 74), (14, 15, 75), (13, 13, 58), (11, 12, 45), (8, 9, 30)].indexed)
            _check(20 - i * 4, 3 + i * 38, v.$1, v.$2, v.$3),
        ]);
  }
  return f;
}
