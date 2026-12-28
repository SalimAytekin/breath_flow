import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/exercise_goal.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// Üç akış aynı hareketin performansını paylaşır (K-48): program ve kendi seansı kişisel
/// planın yalnız hedefini ve ağırlığını etkiler; hareket seçimi ve set sayısı aynı kalır.
final _t0 = DateTime(2026, 9, 7, 18);

const _user = JourneyUser(
  goals: [Goal.buildMuscle],
  experience: Experience.regular,
  activeDays: 3,
  minutes: 45,
  daysPerWeek: 3,
  equipment: {Equipment.dumbbell, Equipment.chair, Equipment.wall, Equipment.mat},
  dumbbells: [6, 8, 10, 12, 14, 16],
);

ExerciseLog _log(Exercise e, DateTime at, int target, {int? done, int sets = 3, double? kg, bool offPlan = true, bool pain = false, int index = 0, PerfSource? source = PerfSource.self, List<SetResult>? results}) {
  final timed = e.dosage.type == DosageType.time, d = done ?? target;
  final r = results ?? [for (var i = 0; i < sets; i++) SetResult(d, kg: kg, dumbbells: kg == null ? null : e.dumbbells, source: timed ? null : source)];
  return ExerciseLog(
    exerciseId: e.id,
    family: e.family,
    at: at,
    index: index,
    setsPlanned: r.length,
    setsDone: pain ? 0 : r.length,
    target: target,
    done: timed ? d : ExerciseLog.averageOf(r),
    timed: timed,
    loadKg: mainLoad(r),
    sets: r,
    offPlan: offPlan,
    discomfort: pain,
    effort: offPlan ? null : ItemEffort.right,
  );
}

typedef _Step = List<(String, int, int, double?)>; // hareket, set, hedef, kilo

/// [n] seanslık kişisel plan; hedefler tutuyor. [before]: o seanstan önce başka akışta yapılanlar.
List<_Step> _run(int n, {List<ExerciseLog> Function(int i, DateTime at, List<Exercise> last)? before, JourneyUser user = _user}) {
  final eng = V2JourneyEngine(uxContent.exercises);
  var h = JourneyHistory(startedAt: _t0);
  final off = <String, List<ExerciseLog>>{}, out = <_Step>[];
  var last = <Exercise>[];
  for (var i = 0; i < n; i++) {
    final at = _t0.add(Duration(days: i * 7 ~/ 3));
    for (final l in before?.call(i, at, last) ?? const <ExerciseLog>[]) {
      (off[l.exerciseId] ??= []).add(l);
    }
    h = JourneyHistory(log: h.log, sessions: h.sessions, startedAt: _t0, elsewhere: off);
    final s = eng.session(user, h, i, now: at);
    final main = s.built.block(BlockKind.main);
    if (off.isNotEmpty) {
      // Aynı plan geçmişiyle, başka akıştaki kayıtlar olmadan: hareketler, sıra ve setler aynı.
      final alone = eng.session(user, JourneyHistory(log: h.log, sessions: h.sessions, startedAt: _t0), i, now: at);
      expect([for (final it in main) (it.exercise.id, it.sets, it.restSeconds)], [for (final it in alone.built.block(BlockKind.main)) (it.exercise.id, it.sets, it.restSeconds)], reason: 'seans $i');
      expect(s.built.totalSeconds, lessThanOrEqualTo(user.minutes * 60 + 30));
    }
    double? kg(Exercise e) => tracksLoad(e) ? s.infoFor(e.id)?.loadKg ?? 10 : null;
    out.add([for (final it in main) (it.exercise.id, it.sets, it.dosage.amount, kg(it.exercise))]);
    last = [for (final it in main) it.exercise];
    h = h.copyWith(
      sessions: [...h.sessions, SessionOutcome(at: at, index: i, effort: ItemEffort.right)],
      log: [...h.log, for (final it in main) _log(it.exercise, at, it.dosage.amount, sets: it.sets, kg: kg(it.exercise), offPlan: false, index: i)],
    );
  }
  return out;
}

void main() {
  setUpAll(uxSetUpAll);

  const press = 'dumbbell_shoulder_press';
  (String, int, int, double?)? of(_Step s, String id) => s.where((x) => x.$1 == id).firstOrNull;

  /// İlk seansta [press] hareketi yapıldı, sonraki kişisel seanstan önce [logs] eklendi.
  (int, double?) next(List<ExerciseLog> Function(Exercise e, DateTime at) logs) {
    final e = uxContent.exercise(press)!, plain = _run(9);
    final i = plain.indexWhere((s) => of(s, press) != null, 1);
    final r = _run(i + 1, before: (k, at, _) => k == i ? logs(e, at.subtract(const Duration(days: 1))) : const []);
    final x = of(r.last, press)!;
    return (x.$3, x.$4);
  }

  test('başka akıştaki kayıtlar hareket seçimini, sırayı ve set sayısını değiştirmez', () {
    // Karşılaştırma [_run] içinde, her seansta. Her seanstan bir gün önce, geçen seansın hareketleri başka akışta da yapılıyor.
    _run(18, before: (i, at, last) => [for (final e in last) _log(e, at.subtract(const Duration(days: 1)), e.dosage.amount, kg: tracksLoad(e) ? 10 : null)]);
    _run(18, before: (i, at, last) => [for (final e in last) _log(e, at.subtract(const Duration(days: 1)), 40, done: 2, kg: tracksLoad(e) ? 10 : null)]);
    const bodyweight = JourneyUser(goals: [Goal.loseWeight, Goal.balance], experience: Experience.newcomer, minutes: 20, daysPerWeek: 3, equipment: {Equipment.chair, Equipment.wall, Equipment.mat});
    _run(18, user: bodyweight, before: (i, at, last) => [for (final e in last) _log(e, at.subtract(const Duration(days: 1)), e.dosage.amount * 2)]);
  });

  test('programda yapılan tekrar ve ağırlık kişisel plana taşınır', () {
    final base = next((e, at) => const []);
    final more = next((e, at) => [_log(e, at, 10, done: base.$1 + 2, kg: base.$2)]);
    expect(more, (base.$1 + 2, base.$2), reason: 'fazlasını yapan yaptığı sayıdan sürer');
    final heavier = next((e, at) => [_log(e, at, 10, done: 9, kg: 12)]);
    expect(heavier.$2, 12);
    expect(heavier.$1, lessThanOrEqualTo(10));
  });

  test('tek ağır set, doğrulanmamış, yarım, ağrılı ve kendi yazdığı kolay kayıt artırmaz', () {
    final base = next((e, at) => const []);
    final kg = base.$2!;
    SetResult r(int n, double w, [PerfSource s = PerfSource.self]) => SetResult(n, kg: w, dumbbells: 2, source: s);
    for (final (name, logs) in <(String, List<ExerciseLog> Function(Exercise, DateTime))>[
      ('tek ağır set', (e, at) => [_log(e, at, 10, results: [r(6, kg), r(6, kg), r(6, 16)])]),
      ('doğrulanmamış', (e, at) => [_log(e, at, 10, results: [for (var i = 0; i < 3; i++) r(0, 16, PerfSource.unverified)])]),
      ('tek set', (e, at) => [_log(e, at, 10, done: 20, sets: 1, kg: 16)]),
      ('eski', (e, at) => [_log(e, at, 10, done: 20, kg: 16, source: null)]),
      ('kendi kolay hedefi', (e, at) => [_log(e, at, 5, kg: kg)]),
    ]) {
      final n = next(logs);
      expect(n.$2, kg, reason: name);
      expect(n.$1, lessThanOrEqualTo(base.$1), reason: name);
    }
    final pain = next((e, at) => [_log(e, at.subtract(const Duration(hours: 5)), 10, done: 15, kg: kg), _log(e, at, 10, pain: true)]);
    expect(pain.$1, lessThanOrEqualTo(base.$1), reason: 'ağrı artışı bekletir');
  });

  test('üç akış arasında gidip gelen kişi aynı çizgide ilerler', () {
    // Aynı hareket sırayla programda, kişisel planda ve kendi seansında; hep hedefi kadar.
    final e = uxContent.exercise('dumbbell_floor_press')!, p = uxContent.program('dumbbell_strength')!;
    final log = <ExerciseLog>[], seen = <int>[];
    for (var i = 0; i < 6; i++) {
      final at = _t0.add(Duration(days: i * 4));
      final g = ExerciseGoal.forProgram(p, e, log, dumbbells: const [8, 10, 12], now: at);
      seen.add(g.target);
      log.add(_log(e, at, g.target, kg: 10, offPlan: i % 3 != 1));
    }
    expect(seen, [10, 11, 12, 13, 14, 15]);
  });

  group('kendi seansı', () {
    final now = _t0.add(const Duration(days: 60));
    Exercise ex(String id) => uxContent.exercise(id)!;
    List<ExerciseLog> weeks(String id, List<int> done, {double? kg, bool pain = false}) => [
      for (final (i, n) in done.indexed) _log(ex(id), now.subtract(Duration(days: (done.length - i) * 7)), n, kg: kg),
      if (pain) _log(ex(id), now.subtract(const Duration(days: 1)), 10, pain: true),
    ];
    MoveTip? tip(String id, List<ExerciseLog> log, int reps, {double? kg}) => ExerciseGoal.tip(ex(id), log, reps: reps, kg: kg, dumbbells: const [8, 10, 12], now: now);

    test('tek öneri: önce tekrar, yeterince yapınca ağırlık; ikisi birden değil', () {
      const press = 'dumbbell_floor_press';
      expect(tip(press, weeks(press, const [10], kg: 10), 10, kg: 10), (key: 'tipReps', kg: null, reps: 11));
      expect(tip(press, weeks(press, const [13, 14, 15, 16], kg: 10), 16, kg: 10), (key: 'tipKg', kg: 12.0, reps: null));
      expect(tip('push_up', weeks('push_up', const [10]), 10), (key: 'tipReps', kg: null, reps: 12));
    });

    test('kişinin seçimi önce gelir: fazlasını ya da başka ağırlığı seçene öneri çıkmaz', () {
      const press = 'dumbbell_floor_press';
      expect(tip(press, weeks(press, const [10], kg: 10), 12, kg: 10), isNull);
      expect(tip(press, weeks(press, const [10], kg: 10), 10, kg: 12), isNull);
      expect(tip(press, weeks(press, const [13, 14, 15, 16], kg: 10), 8, kg: 12), isNull);
    });

    test('kaydı olmayan, ağrı bildiren, uzun ara veren ve süreli ya da rehberli harekete öneri çıkmaz', () {
      const press = 'dumbbell_floor_press';
      expect(tip(press, const [], 10, kg: 10), isNull);
      expect(tip(press, weeks(press, const [10, 11], kg: 10, pain: true), 10, kg: 10), isNull);
      expect(tip(press, [_log(ex(press), now.subtract(const Duration(days: 30)), 12, kg: 10)], 10, kg: 10), isNull);
      expect(tip(press, [_log(ex(press), now.subtract(const Duration(days: 3)), 20, kg: 10, source: null)], 10, kg: 10), isNull);
      expect(tip('plank', weeks('plank', const [30]), 30), isNull);
      expect(tip('cat_cow', weeks('cat_cow', const [10]), 10), isNull);
    });
  });

  test('planın yeni getirdiği hareket: yakında başka akışta yapıldıysa oradan, uzun süre önceyse baştan', () {
    final plain = _run(1).single;
    final it = plain.firstWhere((x) => x.$4 != null), e = uxContent.exercise(it.$1)!;
    (int, double?) first(int daysAgo) {
      final r = _run(1, before: (i, at, _) => [_log(e, at.subtract(Duration(days: daysAgo)), it.$3, done: it.$3, kg: 14)]);
      final x = of(r.single, it.$1)!;
      return (x.$3, x.$4);
    }

    expect(first(3), (it.$3 + 1, 14));
    expect(first(40).$1, it.$3);
  });
}
