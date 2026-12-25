// "Kaçken kaç oldu": hareket gelişimi, en çok gelişen hareket, seansın kayıtları,
// haftalık kas setleri, kilonun gidişi ve kayıt sınırında ilk günün korunması.
import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/strength.dart';
import 'package:flutter_test/flutter_test.dart';

import '../review/fixtures/audit_profiles.dart';

final _now = DateTime(2026, 12, 25, 19);
DateTime _ago(int days, [int minutes = 0]) => DateTime(_now.year, _now.month, _now.day - days, 18, minutes);

ExerciseLog _log(String id, DateTime at, List<SetResult> sets, {bool timed = false, RepStyle style = RepStyle.normal, bool offPlan = false, bool discomfort = false, bool skipped = false, int? setsDone}) =>
    ExerciseLog(
      exerciseId: id, at: at, index: 0, setsPlanned: 3, setsDone: setsDone ?? sets.length, target: 10, done: ExerciseLog.averageOf(sets),
      timed: timed, loadKg: mainLoad(sets), sets: sets, style: style, offPlan: offPlan, discomfort: discomfort, skipped: skipped,
    );

List<SetResult> _kg(double kg, int reps) => [SetResult(reps, kg: kg), SetResult(reps - 1, kg: kg)];
List<SetResult> _reps(int n) => [SetResult(n), SetResult(n - 1)];

void main() {
  final ex = loadExercises();
  MoveTrend trend(List<ExerciseLog> logs) => MoveTrend.of(logs, ex).single;

  group('kaçken kaç oldu', () {
    test('ağırlık arttıysa kilo farkı; aynı ağırlıkta tekrar farkı', () {
      final a = trend([_log('goblet_squat', _ago(30), _kg(8, 10)), _log('goblet_squat', _ago(9), _kg(12, 10)), _log('goblet_squat', _ago(2), _kg(14, 10))]);
      expect((a.first, a.now), (const SetResult(10, kg: 8), const SetResult(10, kg: 14)));
      expect((a.change.value, a.change.isKg, a.loaded), (6, true, true));
      final b = trend([_log('goblet_squat', _ago(30), _kg(8, 8)), _log('goblet_squat', _ago(2), _kg(8, 12))]);
      expect((b.change.value, b.change.isKg), (4, false));
    });

    test('ağırlık artıp tekrar düşünce bu bir gelişimdir (10 kg × 12 → 12 kg × 9)', () {
      expect(strengthOf(const SetResult(9, kg: 12)), greaterThan(strengthOf(const SetResult(12, kg: 10))));
      final t = trend([_log('goblet_squat', _ago(7), _kg(10, 12)), _log('goblet_squat', _ago(1), _kg(12, 9))]);
      expect(t.all.last.record, isTrue);
    });

    test('bugünkü hal son üç antrenmanın en iyisi: kötü gün silmez, eski iyi gün bugün sayılmaz', () {
      final t = trend([
        for (final (d, r) in const [(40, 8), (30, 15), (20, 11), (10, 12), (3, 7)]) _log('push_up', _ago(d), _reps(r)),
      ]);
      expect(t.now.amount, 12);
      expect(t.best.top.amount, 15);
      expect((t.change.value, t.change.isKg), (4, false));
    });

    test('ağırlığı yazılmamış gün ağırlıklı günlerle kıyaslanmaz ama setleri durur', () {
      final t = trend([_log('goblet_squat', _ago(20), _reps(20)), _log('goblet_squat', _ago(9), _kg(8, 10)), _log('goblet_squat', _ago(2), _kg(10, 10))]);
      expect(t.all, hasLength(3));
      expect([for (final p in t.points) p.top.kg], [8, 10]);
      expect(t.first.kg, 8);
    });

    test('yavaş tekrara geçince normal tekrarla kıyaslanmaz (20 → 8 gerileme değildir)', () {
      final t = trend([
        _log('squat', _ago(30), _reps(20)),
        _log('squat', _ago(9), _reps(8), style: RepStyle.slow),
        _log('squat', _ago(2), _reps(11), style: RepStyle.slow),
      ]);
      expect((t.first.amount, t.now.amount), (8, 11));
      expect(t.versusLast(t.all[1]), isNull);
      expect(t.versusLast(t.all[2])!.value, 3);
    });

    test('aynı gün iki parçada biten antrenman tek kayıt', () {
      final t = trend([_log('push_up', _ago(9), _reps(8)), _log('push_up', _ago(2), _reps(9)), _log('push_up', _ago(2, 50), _reps(11))]);
      expect(t.all, hasLength(2));
      expect(t.all.last.sets, hasLength(4));
      expect(t.all.last.top.amount, 11);
    });

    test('ağrı bildirilen, atlanan, setsiz ve esneme kayıtları gelişime girmez', () {
      expect(
        MoveTrend.of([
          _log('push_up', _ago(3), _reps(8), discomfort: true),
          _log('squat', _ago(3), _reps(8), skipped: true),
          _log('glute_bridge', _ago(3), const [], setsDone: 3),
          _log('cat_cow', _ago(3), _reps(8)),
          _log('olmayan_hareket', _ago(3), _reps(8)),
        ], ex),
        isEmpty,
      );
    });

    test('rekor: önceki bütün günleri geçen gün; ilk gün ve eşitlik rekor değil', () {
      final t = trend([for (final (d, r) in const [(20, 8), (15, 10), (10, 10), (5, 9), (1, 11)]) _log('push_up', _ago(d), _reps(r))]);
      expect([for (final p in t.all) p.record], [false, true, false, false, true]);
    });
  });

  group('en çok gelişen hareket', () {
    List<ExerciseLog> run(String id, List<List<SetResult>> days, {int step = 7, int lastAgo = 2, bool timed = false}) => [
      for (final (i, s) in days.indexed) _log(id, _ago(lastAgo + (days.length - 1 - i) * step), s, timed: timed),
    ];
    MoveTrend? pick(List<List<ExerciseLog>> all) => mostImproved(MoveTrend.of(all.expand((l) => l), ex), _now);

    test('oranı en büyük olan', () {
      expect(
        pick([
          run('goblet_squat', [_kg(8, 10), _kg(12, 10), _kg(14, 10)]),
          run('push_up', [_reps(8), _reps(9), _reps(10)]),
        ])!.exercise.id,
        'goblet_squat',
      );
    });

    test('iki kayıt ya da bir haftadan kısa süre yetmez', () {
      expect(pick([run('push_up', [_reps(8), _reps(14)])]), isNull);
      expect(pick([run('push_up', [_reps(8), _reps(11), _reps(14)], step: 2)]), isNull);
    });

    test('üç haftadır yapılmayan hareket öne çıkmaz', () {
      final old = run('goblet_squat', [_kg(8, 10), _kg(12, 10), _kg(16, 10)], lastAgo: 30);
      expect(pick([old]), isNull);
      expect(pick([old, run('push_up', [_reps(8), _reps(9), _reps(10)])])!.exercise.id, 'push_up');
    });

    test('ağırlığı düşen hareket, tekrarı çok artsa da gelişim sayılmaz', () {
      expect(pick([run('goblet_squat', [_kg(12, 8), _kg(10, 20), _kg(10, 30)])]), isNull);
    });

    test('plank yalnız başka aday yokken öne çıkar', () {
      final plank = run('plank', [[const SetResult(20)], [const SetResult(40)], [const SetResult(90)]], timed: true);
      expect(pick([plank])!.exercise.id, 'plank');
      expect(pick([plank, run('push_up', [_reps(8), _reps(8), _reps(9)])])!.exercise.id, 'push_up');
    });

    test('gelişim yoksa hiçbiri', () => expect(pick([run('push_up', [_reps(10), _reps(9), _reps(10)])]), isNull));
  });

  group('antrenmanın kayıtları', () {
    final a = _ago(3), b = _ago(1);
    ExerciseLog l(String id, DateTime at, {bool off = false}) => _log(id, at, _reps(8), offPlan: off);

    test('seans kaydından saniyeler önce yazılanlar o seansındır', () {
      final s = SessionLogs([(a, true), (b, true)], [l('push_up', a.subtract(const Duration(seconds: 4))), l('squat', a.subtract(const Duration(seconds: 3))), l('push_up', b.subtract(const Duration(seconds: 1)))]);
      expect([for (final x in s.of(a)) x.exerciseId], ['push_up', 'squat']);
      expect(s.of(b), hasLength(1));
      expect(s.of(_ago(9)), isEmpty);
    });

    test('yarım kalıp akşam sürdürülen seansın iki parçası aynı seanstadır', () {
      final s = SessionLogs([(a, true)], [l('push_up', a.subtract(const Duration(seconds: 2))), l('squat', a.add(const Duration(hours: 4)))]);
      expect(s.of(a), hasLength(2));
    });

    test('uygulama kapanıp aynı gün sürdürülen seans: kayıt sondadır', () {
      final s = SessionLogs([(a, true)], [l('push_up', a.subtract(const Duration(hours: 2))), l('squat', a.subtract(const Duration(seconds: 2)))]);
      expect(s.of(a), hasLength(2));
    });

    test('başka günün ve plan dışı seansın hareketleri karışmaz', () {
      final desk = a.subtract(const Duration(minutes: 30));
      final s = SessionLogs([(a, true), (desk, false)], [l('push_up', a.subtract(const Duration(seconds: 2))), l('squat', desk.subtract(const Duration(seconds: 2)), off: true), l('plank', _ago(2))]);
      expect([for (final x in s.of(a)) x.exerciseId], ['push_up']);
      expect([for (final x in s.of(desk)) x.exerciseId], ['squat']);
    });
  });

  group('haftalık kas setleri', () {
    test('motorun sayımı, son dört haftanın ortalaması', () {
      final logs = [for (var w = 0; w < 8; w++) _log('dumbbell_row', _ago(w * 7 + 1), _kg(10, 10), setsDone: 3)];
      final r = weeklyMuscleSets(logs, ex, _now)!;
      expect(r.weeks, 4);
      expect((r.sets['back'], r.sets['biceps'], r.sets['chest']), (3, 1.5, null));
    });

    test('bir hafta dolmadan gösterilmez; iki haftalık kişi iki haftaya bölünür', () {
      expect(weeklyMuscleSets([_log('push_up', _ago(3), _reps(8))], ex, _now), isNull);
      final r = weeklyMuscleSets([for (final d in [14, 9, 5, 2]) _log('push_up', _ago(d), _reps(8), setsDone: 3)], ex, _now)!;
      expect((r.weeks, r.sets['chest']), (2, 4.5));
    });
  });

  group('kilo', () {
    List<(DateTime, double)> log(int n, double Function(int i) kg, {int step = 3}) => [for (var i = 0; i < n; i++) (_ago((n - 1 - i) * step), kg(i))];

    test('günlük oynama gider, düzgün gidiş olduğu gibi kalır', () {
      final line = log(20, (i) => 90 - i * 0.2);
      for (final (i, v) in weightTrend(line).indexed) {
        expect(v, closeTo(90 - i * 0.2, 0.02));
      }
      final wavy = log(20, (i) => 90 - i * 0.2 + (i.isEven ? 0.6 : -0.6));
      final t = weightTrend(wavy);
      for (var i = 2; i < 18; i++) {
        expect(t[i], closeTo(90 - i * 0.2, 0.25));
      }
      expect(weeklyWeightChange(wavy, t), closeTo(-0.2 / 3 * 7, 0.12));
    });

    test('az ya da kısa süreli tartıdan haftalık değişim söylenmez', () {
      final few = log(3, (i) => 80, step: 10), short = log(5, (i) => 80, step: 2);
      expect(weeklyWeightChange(few, weightTrend(few)), isNull);
      expect(weeklyWeightChange(short, weightTrend(short)), isNull);
    });

    test('tek tartı ve uzun ara çökmez', () {
      expect(weightTrend([(_ago(1), 80)]), [80]);
      expect(weightTrend([(_ago(300), 90), (_ago(1), 80)]), [90, 80]);
    });
  });

  group('kayıt sınırı', () {
    test('en eskiler gider, her hareketin ilk günü kalır; cihaz ve hesap aynı sonucu verir', () async {
      final first = _log('goblet_squat', _ago(900), _kg(8, 10));
      final logs = [first, _log('goblet_squat', _ago(899), _kg(8, 11)), for (var i = 0; i < BodyProgress.exerciseLogCap; i++) _log('push_up', _now.subtract(Duration(hours: BodyProgress.exerciseLogCap - i)), _reps(8))];
      final p = BodyProgress(persist: false);
      await p.recordExerciseLogs(logs);
      expect(p.exerciseLog, hasLength(BodyProgress.exerciseLogCap));
      expect(p.exerciseLog.first.key, first.key);
      expect(p.exerciseLog.where((l) => l.exerciseId == 'goblet_squat'), hasLength(1));
      final merged = mergeProgress({'xlog': [for (final l in logs.take(1200)) l.toJson()]}, {'xlog': [for (final l in logs.skip(1200)) l.toJson()]});
      expect([for (final m in merged['xlog'] as List) '${m['ex']}@${m['at']}'], [for (final l in p.exerciseLog.reversed) l.key]);
    });
  });
}
