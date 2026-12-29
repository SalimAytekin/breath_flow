import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/exercise_goal.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/progression.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Hazır programda hedef, kişinin o harekette gerçekten yaptığından çıkar (K-46).
final _start = DateTime(2026, 9, 7, 18);
DateTime _day(int d) => _start.add(Duration(days: d));

Exercise _ex(String id) => uxContent.exercise(id)!;
Program _program(String id) => uxContent.program(id)!;

const _press = 'dumbbell_floor_press';

ExerciseLog _log(
  String id,
  DateTime at,
  List<(int, double?)> sets, {
  int target = 10,
  int? planned,
  ItemEffort? effort,
  bool pain = false,
  bool offPlan = true,
  bool lowEnergy = false,
  int? dumbbells = 2,
  PerfSource? source = PerfSource.self,
  RepStyle style = RepStyle.normal,
}) {
  final s = [for (final (n, kg) in sets) SetResult(n, kg: kg, dumbbells: kg == null ? null : dumbbells, source: source)];
  return ExerciseLog(
    exerciseId: id,
    family: _ex(id).family,
    at: at,
    index: 0,
    setsPlanned: planned ?? sets.length,
    setsDone: pain ? 0 : sets.length,
    target: target,
    done: ExerciseLog.averageOf(s),
    loadKg: mainLoad(s),
    sets: s,
    style: style,
    effort: effort,
    discomfort: pain,
    offPlan: offPlan,
    lowEnergy: lowEnergy,
  );
}

/// Haftada bir, 3 set: her hafta programın verdiği hedef ve ağırlık okunur, [does] ne
/// yapıldığını söyler. Dönen satırlar: "kilo×tekrar" (yavaş inişte sonuna "y").
List<String> _weeks(
  int n, {
  String id = _press,
  String program = 'dumbbell_strength',
  List<double> owned = const [8, 10, 12],
  double first = 10,
  required ExerciseLog Function(ExerciseGoal g, double kg, DateTime at, int week) does,
  List<ExerciseLog>? log,
}) {
  final all = log ?? <ExerciseLog>[];
  final out = <String>[];
  for (var w = 0; w < n; w++) {
    final at = _day(w * 7);
    final g = ExerciseGoal.forProgram(_program(program), _ex(id), all, dumbbells: owned, now: at);
    final kg = g.loadKg ?? first;
    out.add('${kgText(kg)}×${g.target}${g.style == RepStyle.normal ? '' : 'y'}');
    all.add(does(g, kg, at, w));
  }
  return out;
}

String kgText(double kg) => kg == kg.roundToDouble() ? '${kg.round()}' : '$kg';

/// Kamera seti hedefte kapatır: kişi hiçbir zaman hedefi aşmaz.
ExerciseLog _exact(ExerciseGoal g, double kg, DateTime at, int w) => _log(_press, at, [for (var i = 0; i < 3; i++) (g.target, kg)], target: g.target, style: g.style, source: PerfSource.camera);

ExerciseGoal _goal(List<ExerciseLog> log, {int day = 7, String id = _press, List<double> owned = const [8, 10, 12]}) =>
    ExerciseGoal.forProgram(_program('dumbbell_strength'), _ex(id), log, dumbbells: owned, now: _day(day));

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ağırlıklı program', () {
    test('yalnız verilen hedefi tamamlayan da ilerler: önce tekrar, sonra ağırlık', () {
      expect(_weeks(9, does: _exact), ['10×10', '10×11', '10×12', '10×13', '10×14', '10×15', '10×16', '12×8', '12×9']);
      expect(_weeks(6, owned: const [9, 10, 11, 12], does: _exact), ['10×10', '10×11', '10×12', '10×12', '11×8', '11×9'],
          reason: 'aradaki adım küçükse ağırlık daha erken artar');
    });

    test('her seferinde "zordu" diyen de hedefi tamamladıkça ilerler', () {
      final r = _weeks(6, does: (g, kg, at, w) => _exact(g, kg, at, w).copyWith(effort: ItemEffort.hard));
      expect(r, ['10×10', '10×10', '10×11', '10×11', '10×12', '10×12']);
    });

    test('başarılı: hedefin üstünü yapan daha çabuk ilerler', () {
      const did = [12, 14, 15, 16, 8, 9];
      expect(_weeks(6, does: (g, kg, at, w) => _log(_press, at, [for (var i = 0; i < 3; i++) (did[w], kg)], target: g.target)),
          ['10×10', '10×12', '10×14', '10×15', '12×8', '12×9']);
    });

    test('zorlanan: hedef yükselmez, ikinci kez ağır gelince ağırlık iner', () {
      const did = [(9, 8, 6), (8, 7, 6)];
      final r = _weeks(4, owned: const [6, 8, 10, 12], does: (g, kg, at, w) {
        final (a, b, c) = w < 2 ? did[w] : (g.target, g.target, g.target);
        return _log(_press, at, [(a, kg), (b, kg), (c, kg)], target: g.target, effort: w < 2 ? ItemEffort.hard : null);
      });
      expect(r, ['10×10', '10×10', '8×10', '8×11']);
    });

    test('ağırlığını kendisi artıran: tekrar yeni ağırlıkta yaptığından sürer', () {
      final r = _weeks(4, does: (g, kg, at, w) =>
          w == 1 ? _log(_press, at, const [(9, 12), (8, 12), (8, 12)], target: g.target) : _exact(g, kg, at, w));
      expect(r, ['10×10', '10×11', '12×8', '12×9']);
    });

    test('daha ağırı olmayan: tekrar 20\'ye kadar, sonra yavaş iniş', () {
      final r = _weeks(14, owned: const [10], does: _exact);
      expect(r[10], '10×20');
      expect(r.sublist(11, 13), ['10×8y', '10×9y']);
      // Halterde yavaş iniş yoktur.
      final bar = _weeks(16, id: 'barbell_row', program: 'barbell_basics', first: 20, does: (g, kg, at, w) =>
          _log('barbell_row', at, [for (var i = 0; i < 3; i++) (g.target, 20)], target: g.target, dumbbells: null));
      expect(bar.any((x) => x.endsWith('y')), isFalse);
    });

    test('önerilen ağırlığa hiç geçmeyen, verileni tamamladıkça tekrarla sürer', () {
      final r = _weeks(14, does: (g, kg, at, w) => _exact(g, 10, at, w));
      expect(r.sublist(7, 11), everyElement('12×8'));
      expect(r.sublist(11), ['10×12', '10×13', '10×14'], reason: 'daha ağırı yok sayılır');
    });

    test('halter: 25 kg ve üstünde 2,5 kg artar', () {
      final r = _weeks(6, id: 'barbell_row', program: 'barbell_basics', first: 40, does: (g, kg, at, w) =>
          _log('barbell_row', at, [for (var i = 0; i < 3; i++) (g.target, kg)], target: g.target, dumbbells: null));
      expect(r.first, '40×8');
      expect(r, contains(startsWith('42.5×')));
    });

    test('tek ağır set normal ağırlık olmaz ve hedefi düşürmez', () {
      final g = _goal([_log(_press, _day(0), const [(10, 10), (10, 10), (4, 14)])]);
      expect((g.workKg, g.loadKg, g.target), (10, 10, 11));
      // İki sette aralığın altına ulaşılan ağırlık normal ağırlık olur.
      final two = _goal([_log(_press, _day(0), const [(10, 10), (10, 10), (10, 10)]), _log(_press, _day(3), const [(10, 10), (8, 12), (8, 12)])]);
      expect((two.workKg, two.target), (12, 8));
    });

    test('yarım, tek setlik, doğrulanmamış, düşük enerjili, eski ve tek dambıllı kayıt ne artırır ne düşürür', () {
      final base = _log(_press, _day(0), const [(10, 10), (10, 10), (10, 10)]);
      final before = _goal([base], day: 6);
      for (final (name, l) in [
        ('yarım', _log(_press, _day(3), const [(20, 10), (20, 10)], planned: 3)),
        ('tek set', _log(_press, _day(3), const [(20, 10)])),
        ('doğrulanmamış', _log(_press, _day(3), const [(0, 10), (0, 10), (0, 10)], source: PerfSource.unverified)),
        ('düşük enerji', _log(_press, _day(3), const [(5, 10), (5, 10), (5, 10)], lowEnergy: true)),
        ('eski', _log(_press, _day(3), const [(20, 10), (20, 10), (20, 10)], source: null)),
        ('ağırlık yazılmamış', _log(_press, _day(3), const [(20, null), (20, null), (20, null)])),
        ('yavaş', _log(_press, _day(3), const [(8, 10), (8, 10), (8, 10)], target: 8, style: RepStyle.slow)),
      ]) {
        final g = _goal([base, l], day: 6);
        expect((g.target, g.loadKg), (before.target, before.loadKg), reason: name);
      }
      final one = _goal([_log(_press, _day(-3), const [(20, 10), (20, 10), (20, 10)], dumbbells: 1), base], day: 6);
      expect(one.target, before.target, reason: 'tek dambılla yapılan karşılaştırılmaz');
    });

    test('hafif gün ilkinde ağırlığı düşürmez, tekrarlanırsa düşürür', () {
      final base = _log(_press, _day(0), const [(10, 10), (10, 10), (10, 10)]);
      ExerciseLog light(int d) => _log(_press, _day(d), const [(12, 8), (12, 8), (12, 8)], target: 11);
      expect(_goal([base, light(3)], day: 6).loadKg, 10);
      expect(_goal([base, light(3), light(6)], day: 9).loadKg, 8);
    });

    test('ağrı: 14 gün artış yok; sonra da yeni ve başarılı bir çalışma gerekir', () {
      ExerciseLog ok(int d, int n) => _log(_press, _day(d), [for (var i = 0; i < 3; i++) (n, 10)], target: n);
      final log = [ok(0, 10), ok(7, 11), _log(_press, _day(8), const [], pain: true)];
      expect(_goal(log, day: 9).target, 8, reason: 'aralığın altından');
      expect(_goal([...log, ok(14, 8)], day: 15).target, 8);
      expect(_goal([...log, ok(14, 8), ok(21, 8)], day: 22).target, 8, reason: '13. gün: hâlâ bekler');
      expect(_goal([...log, ok(14, 8), ok(21, 8)], day: 23).target, 8, reason: 'süre doldu ama yeni çalışma yok');
      expect(_goal([...log, ok(14, 8), ok(21, 8), ok(22, 8)], day: 23).target, 9);
      expect(_goal([...log, ok(14, 12), ok(20, 12)], day: 21).advice, LoadAdvice.same);
    });

    test('aynı gün iki kez yapılan aynı hareket bir kez ilerletir; sıra değişince sonuç değişmez', () {
      final a = _log(_press, _day(0), const [(10, 10), (10, 10), (10, 10)]);
      final b = _log(_press, _day(0).add(const Duration(hours: 2)), const [(10, 10), (10, 10), (10, 10)], offPlan: false);
      expect(_goal([a, b]).target, 11);
      expect(_goal([b, a]).target, 11);
      expect(_goal([a]).target, _goal([a, b]).target);
    });

    test('14 gün yapılmayan hareket aynı ağırlıkta aralığın altından sürer', () {
      final log = [for (var w = 0; w < 4; w++) _log(_press, _day(w * 7), [for (var i = 0; i < 3; i++) (10 + w, 10)], target: 10 + w)];
      expect(_goal(log, day: 28).target, 14);
      final g = _goal(log, day: 21 + 14);
      expect((g.target, g.loadKg), (8, 10));
      expect(_goal([...log, _log(_press, _day(35), const [(8, 10), (8, 10), (8, 10)], target: 8)], day: 42).target, 9);
    });

    test('elle seçilen ağırlık her zaman önceliklidir; hedef ona uyar', () {
      final e = _ex(_press);
      final log = [for (var w = 0; w < 7; w++) _log(_press, _day(w * 7), [for (var i = 0; i < 3; i++) (10 + w, 10)], target: 10 + w)];
      final g = _goal(log, day: 49);
      expect((g.loadKg, g.target, g.advice), (12, 8, LoadAdvice.heavier));
      final stay = PlannedLoad(10, at: _day(48)), up = PlannedLoad(14, at: _day(48));
      expect(workingLoad(e, planned: stay, last: log.last, suggested: g.loadKg).kg, 10);
      expect(g.targetFor(stay), 16, reason: 'ağırlığı artırmayanın tekrarı düşmez');
      expect(g.targetFor(up), 8);
      final early = _goal(log.sublist(0, 3), day: 21);
      expect((early.target, early.targetFor(up)), (13, 8), reason: 'ağırlık ve tekrar birlikte artmaz');
    });

    test('eski kayıtlar ağırlığı hatırlatır ama artırmaz', () {
      final old = _log(_press, _day(0), const [(16, 10), (16, 10), (16, 10)], source: null, dumbbells: null);
      final g = _goal([old]);
      expect((g.target, g.loadKg), (10, null));
      expect(workingLoad(_ex(_press), last: old, suggested: g.loadKg).kg, 10);
    });
  });

  group('diğer hareketler', () {
    /// Haftada [per] kez, 2 set; [done] o günkü sonucu verir (verilmezse hedefin tamamı).
    List<int> days(String id, String program, int n, {int per = 1, int? Function(int day, int target)? done, ItemEffort? effort, double? Function(int day)? kg}) {
      final log = <ExerciseLog>[], out = <int>[];
      final p = _program(program), timed = _ex(id).dosage.type == DosageType.time;
      for (var i = 0; i < n; i++) {
        final day = (i ~/ per) * 7 + (i % per) * 2;
        final g = ExerciseGoal.forProgram(p, _ex(id), log, now: _day(day));
        out.add(g.target);
        final v = done == null ? g.target : done(i, g.target);
        if (v == null) continue;
        final l = _log(id, _day(day), [(v, kg?.call(i)), (v, kg?.call(i))], target: g.target, effort: effort, source: timed ? null : PerfSource.camera);
        log.add(timed ? ExerciseLog(exerciseId: id, family: l.family, at: l.at, index: 0, setsPlanned: 2, setsDone: 2, target: g.target, done: v, timed: true, loadKg: l.loadKg, sets: l.sets, effort: effort, offPlan: true) : l);
      }
      return out;
    }

    test('vücut ağırlığı, core ve bant: hedefi tamamlayan haftada bir basamak çıkar', () {
      expect(days('push_up', 'bodyweight_strength', 7), [10, 11, 12, 13, 14, 14, 14]);
      expect(days('plank', 'bodyweight_strength', 6), [30, 33, 36, 38, 39, 41]);
      expect(days('band_row', 'upper_posture', 5), [12, 13, 14, 15, 15]);
      // Aynı hafta içinde hedef değişmez.
      expect(days('push_up', 'bodyweight_strength', 7, per: 3), [10, 10, 10, 11, 11, 11, 12]);
    });

    test('tamamlanmayan hedef artmaz; kaçan artışlar sonradan toplanmaz', () {
      expect(days('push_up', 'bodyweight_strength', 6, done: (i, t) => i == 1 || i == 2 ? null : t), [10, 11, 10, 10, 11, 12], reason: '14 gün uzun ara: baştan');
      expect(days('push_up', 'bodyweight_strength', 7, per: 2, done: (i, t) => i >= 2 && i < 4 ? (i == 2 ? 9 : t) : t), [10, 10, 11, 11, 12, 12, 13]);
      expect(days('push_up', 'bodyweight_strength', 5, done: (i, t) => i == 1 ? t - 1 : t), [10, 11, 11, 12, 13]);
    });

    test('zorlanan bir basamak iner; "kolaydı" ikinci artış getirmez, "zordu" bir kez bekletir', () {
      expect(days('push_up', 'bodyweight_strength', 4, done: (i, t) => i < 2 ? 6 : t), [10, 10, 9, 10]);
      expect(days('push_up', 'bodyweight_strength', 3, done: (i, t) => i == 0 ? 6 : t, effort: ItemEffort.hard), [10, 9, 9]);
      expect(days('push_up', 'bodyweight_strength', 4, effort: ItemEffort.easy), [10, 11, 12, 13]);
      expect(days('push_up', 'bodyweight_strength', 4, effort: ItemEffort.hard), [10, 10, 11, 11]);
    });

    test('kardiyo: yalnız süre artar, o da tamamlanınca', () {
      expect(days('march_in_place', 'active_start', 5), [40, 44, 48, 50, 50]);
      expect(days('march_in_place', 'active_start', 3, done: (i, t) => t - 10), [40, 40, 36]);
    });

    test('denge: iki başarılı çalışmadan sonra küçük artış, en çok 40 saniye', () {
      expect(days('single_leg_stand', 'balance_daily', 12, per: 3), [20, 20, 25, 25, 30, 30, 35, 35, 40, 40, 40, 40]);
      expect(days('single_leg_stand', 'balance_daily', 5, per: 3, done: (i, t) => i == 1 ? 12 : t), [20, 20, 20, 20, 25]);
      expect(days('clock_reach', 'balance_daily', 7, per: 3), [4, 4, 5, 5, 6, 6, 6]);
    });

    test('mobilite, esneme ve nefes ile tek seanslık programlar hep aynı dozda', () {
      for (final p in uxContent.programs) {
        for (final s in p.sessions) {
          for (final it in s.main) {
            final e = _ex(it.exerciseId);
            if (p.isPlan && !isGuided(e)) continue;
            final a = e.dosage.amount;
            final log = [for (var w = 0; w < 5; w++) _log(e.id, _day(w * 7), [(a * 2, null), (a * 2, null)], target: a)];
            expect(ExerciseGoal.forProgram(p, e, log, now: _day(35)).target, a, reason: '${p.id} ${e.id}');
          }
        }
      }
    });

    test('dambıl taşıma: ağırlık arttığında süre artmaz', () {
      const id = 'dumbbell_suitcase_carry';
      expect(days(id, 'dumbbell_strength', 4, kg: (_) => 10), [30, 33, 36, 38]);
      expect(days(id, 'dumbbell_strength', 5, kg: (i) => i < 2 ? 10 : 12), [30, 33, 36, 36, 38]);
      final log = [for (var w = 0; w < 2; w++) ExerciseLog(exerciseId: id, family: 'carry', at: _day(w * 7), index: 0, setsPlanned: 3, setsDone: 3, target: 30 + 3 * w, done: 30 + 3 * w, timed: true, sets: [for (var i = 0; i < 3; i++) SetResult(30 + 3 * w, kg: 10, dumbbells: 1)], offPlan: true)];
      final g = ExerciseGoal.forProgram(_program('dumbbell_strength'), _ex(id), log, now: _day(14));
      expect((g.target, g.loadKg, g.advice), (36, 10, LoadAdvice.same));
      expect(g.targetFor(PlannedLoad(12, at: _day(13))), 33);
    });

    test('ağrı ve uzun ara: başlangıç dozuna dönülür, ağrıda 14 gün artmaz', () {
      ExerciseLog ok(int d, int n) => _log('push_up', _day(d), [(n, null), (n, null)], target: n);
      int at(List<ExerciseLog> l, int d) => ExerciseGoal.forProgram(_program('bodyweight_strength'), _ex('push_up'), l, now: _day(d)).target;
      final log = [ok(0, 10), ok(7, 11), _log('push_up', _day(8), const [], pain: true)];
      expect(at(log, 9), 10);
      expect(at([...log, ok(14, 10), ok(20, 10)], 22), 10);
      expect(at([...log, ok(14, 10), ok(22, 10)], 23), 11);
      expect(at([ok(0, 10), ok(7, 11), ok(14, 12)], 28), 10);
      expect(at([ok(0, 14)], 1), 14, reason: 'hedeften fazla yapan yaptığı sayıdan sürer');
    });
  });

  group('program', () {
    BuiltSession build(String id, int i, List<ExerciseLog> log, {SessionLength length = SessionLength.standard}) {
      final p = _program(id);
      return uxContent.builder.build(
        p,
        i,
        BuildContextData(equipment: Equipment.values.toSet()),
        length: length,
        goalOf: (e) => ExerciseGoal.forProgram(p, e, log, dumbbells: const [8, 10, 12], now: _day(200)).dosage(e, null),
      );
    }

    test('24 programda hareketler, sıra, set, dinlenme ve tempo değişmez; hedef yapılmadan artmaz', () {
      for (final p in uxContent.programs) {
        final id = p.id;
        for (var i = 0; i < (p.isPlan ? p.totalSessions : 1); i++) {
          final old = uxContent.builder.build(p, i, BuildContextData(equipment: Equipment.values.toSet()));
          final now = build(id, i, const []);
          expect([for (final x in now.items) (x.exercise.id, x.sets, x.restSeconds, x.block)], [for (final x in old.items) (x.exercise.id, x.sets, x.restSeconds, x.block)]);
          for (final (k, x) in now.items.indexed) {
            expect(x.dosage.amount, x.exercise.dosage.amount, reason: '$id $i ${x.exercise.id}: yapılmadan artmaz');
            expect((x.dosage.type, x.dosage.perSide, x.dosage.secondsPerRep, x.dosage.style), (old.items[k].dosage.type, old.items[k].dosage.perSide, old.items[k].dosage.secondsPerRep, old.items[k].dosage.style));
          }
        }
      }
    });

    test('süre uzasa da set silinmez; tahmini süre gerçek hedeften hesaplanır', () {
      final p = _program('dumbbell_strength');
      final log = [
        for (final s in p.sessions)
          for (final it in s.main)
            if (tracksLoad(_ex(it.exerciseId)) && _ex(it.exerciseId).dosage.type == DosageType.reps)
              for (var w = 0; w < 5; w++)
                _log(it.exerciseId, _day(200 - 35 + w * 7), [for (var i = 0; i < 3; i++) (20, 12)], target: 20, dumbbells: null),
      ];
      final first = build('dumbbell_strength', 0, const []), later = build('dumbbell_strength', 0, log);
      expect(later.items.map((x) => x.sets), first.items.map((x) => x.sets));
      expect(later.totalSeconds, greaterThan(first.totalSeconds));
    });

    test('programı yeniden başlatmak performansı silmez', () async {
      final p = BodyProgress(persist: false);
      await p.startProgram('dumbbell_strength');
      await p.recordExerciseLogs([for (var w = 0; w < 3; w++) _log(_press, _day(w * 7), [for (var i = 0; i < 3; i++) (10 + w, 10)], target: 10 + w)]);
      expect(_goal(p.exerciseLog, day: 21).target, 13);
      await p.startProgram('dumbbell_strength');
      expect(_goal(p.exerciseLog, day: 21).target, 13);
    });
  });
}
