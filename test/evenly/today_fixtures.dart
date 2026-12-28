import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';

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
enum ProgressCase { fresh, breathOnly, regular, veteran, firstWeek, trained }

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
      p.history.add(SessionRecord(at: day(i, 21), title: 'Uzun Nefes Verme', programId: 'mind', kind: SessionRecord.kindMind, seconds: 180, exercises: 0));
    }
  }
  p.history.sort((a, b) => b.at.compareTo(a.at));
  // Yolculuk sayacı, uygulamanın kaydederken yaptığı gibi yolculuk seanslarını izler.
  p.journeyAt = now.subtract(Duration(days: 7 * body.length));
  p.completed[BodyProgress.journeyId] = p.history.where((r) => r.programId == BodyProgress.journeyId).length;
}

TodayFixture progressFixture(ProgressCase c) {
  if (c == ProgressCase.firstWeek || c == ProgressCase.trained) return trainedFixture(beginner: c == ProgressCase.firstWeek);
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
    case ProgressCase.fresh || ProgressCase.firstWeek || ProgressCase.trained:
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

/// Setlerini yazarak çalışan kişi: on haftadır dambıl ve vücut ağırlığı ([beginner]:
/// ilk haftası). Kayıtlar uygulamanın yazdığı gibi: hareketler seans kaydından hemen önce.
TodayFixture trainedFixture({bool beginner = false}) {
  final ex = uxContent.exercises;
  final now = DateTime.now();
  final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
  final perWeek = beginner ? const [2] : const [3, 2, 3, 3, 1, 3, 3, 3, 3, 2]; // eskiden yeniye
  const days = [0, 2, 4];
  const plans = [
    ('Üst vücut', ['push', 'dumbbell_row', 'dumbbell_shoulder_press', 'hammer_curl', 'plank']),
    ('Alt vücut', ['goblet_squat', 'dumbbell_rdl', 'reverse_lunge', 'glute_bridge', 'dead_bug']),
    ('Tüm vücut', ['goblet_squat', 'push', 'dumbbell_row', 'dumbbell_rdl', 'plank']),
  ];
  // Hareketin n. antrenmanındaki en iyi set.
  const kg = {
    'goblet_squat': [(8, 10), (8, 12), (10, 10), (10, 10), (10, 9), (10, 12), (10, 12), (12, 9), (12, 10), (12, 10), (12, 9), (12, 11), (12, 12), (12, 12), (14, 9), (14, 9), (14, 10), (14, 10)],
    'dumbbell_row': [(8, 10), (8, 11), (8, 11), (8, 12), (10, 9), (10, 8), (10, 10), (10, 10), (10, 11), (10, 12), (10, 11), (12, 9), (12, 9), (12, 10), (12, 10), (12, 11), (12, 11)],
    'dumbbell_shoulder_press': [(6, 8), (6, 9), (6, 10), (6, 10), (6, 12), (8, 8), (8, 8), (8, 9), (8, 10), (8, 10)],
    'hammer_curl': [(6, 10), (6, 11), (6, 12), (8, 8), (8, 9), (8, 9), (8, 10), (8, 11), (8, 12), (8, 12)],
    'dumbbell_rdl': [(10, 10), (10, 12), (12, 10), (12, 10), (12, 9), (12, 12), (12, 12), (14, 10), (14, 9), (14, 11), (14, 12), (14, 12), (16, 9), (16, 10), (16, 10), (16, 11), (16, 11)],
  };
  const reps = {
    'knee_push_up': [8, 9, 10, 11, 12],
    'push_up': [5, 6, 6, 5, 7, 8, 8, 8, 9, 10, 9, 11, 12],
    'reverse_lunge': [8, 8, 9, 10, 10, 10, 11, 12, 12],
    'glute_bridge': [12, 12, 14, 14, 15, 15, 16, 16, 18],
    'dead_bug': [8, 8, 9, 10, 10, 10, 11, 12, 12],
    'plank': [25, 28, 30, 28, 30, 35, 35, 32, 38, 40, 42, 40, 45, 45, 45, 50, 50],
  };
  final count = <String, int>{};
  final p = BodyProgress(persist: false)..activeProgramId = BodyProgress.journeyId;
  var n = 0;
  for (final (w, sessions) in perWeek.indexed) {
    for (var i = 0; i < sessions; i++) {
      final last = w == perWeek.length - 1;
      final offset = last ? [0, 2][i].clamp(0, now.weekday - 1) : days[i];
      final at = DateTime(monday.year, monday.month, monday.day - 7 * (perWeek.length - 1 - w) + offset, last ? 12 + 6 * i : 18, 40); // pazartesi ikisi aynı güne düşer
      final (title, moves) = plans[n % 3];
      for (final (k, m) in moves.indexed) {
        var id = m;
        if (m == 'push') id = (count['push_up'] ?? 0) > 0 || (count['knee_push_up'] ?? 0) >= 5 ? 'push_up' : 'knee_push_up';
        final c = count[id] = (count[id] ?? 0) + 1;
        final timed = id == 'plank';
        List<SetResult> sets;
        if (kg[id] != null) {
          final (load, r) = kg[id]![(c - 1).clamp(0, kg[id]!.length - 1)];
          sets = [for (final d in const [0, 1, 1]) SetResult(r - d, kg: load.toDouble())];
        } else {
          final r = reps[id]![(c - 1).clamp(0, reps[id]!.length - 1)];
          sets = [for (final d in const [0, 1, 2]) SetResult(r - d * (timed ? 5 : 1))];
        }
        p.exerciseLog.add(ExerciseLog(
          exerciseId: id, family: ex[id]!.family, at: at.add(Duration(seconds: -3, milliseconds: k)), index: n, setsPlanned: 3, setsDone: 3,
          target: sets.first.amount, done: ExerciseLog.averageOf(sets), timed: timed, loadKg: mainLoad(sets), sets: sets,
        ));
      }
      p.history.add(SessionRecord(at: at, title: title, programId: BodyProgress.journeyId, sessionIndex: n, seconds: (24 + (n * 5) % 9) * 60, exercises: 5, kcal: 150, effort: Effort.right));
      n++;
    }
  }
  p.history.sort((a, b) => b.at.compareTo(a.at));
  p
    ..journeyAt = monday.subtract(const Duration(days: 63))
    ..completed[BodyProgress.journeyId] = n;
  final profile = BodyProfile()
    ..goals = [Goal.buildMuscle, Goal.loseWeight]
    ..onboardingDone = true
    ..daysPerWeek = 3
    ..targetWeightKg = 78;
  const noise = [0.0, 0.7, -0.4, 0.5, -0.6, 0.2, 0.8, -0.3, -0.7, 0.4, 0.1, -0.5, 0.6, -0.2];
  for (var i = beginner ? 27 : 0; i < 28; i++) {
    final kg = 85.6 - i * 0.15 + noise[i % noise.length] * 0.8;
    profile.weightLog.add(WeightEntry(now.subtract(Duration(days: ((27 - i) * 2.45).round(), hours: 10)), (kg * 10).round() / 10));
  }
  if (!beginner) {
    p.checkpoints.addAll([
      for (final (i, v) in const [(18, 17, 90), (14, 15, 75), (8, 9, 30)].indexed) _check(8 - i * 4, 5 + i * 28, v.$1, v.$2, v.$3),
    ]);
  }
  return TodayFixture(profile, p);
}
