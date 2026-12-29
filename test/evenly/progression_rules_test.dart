import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_logs.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/capacity.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/clinical_rules.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/day_types.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/dose.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/families.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/progression.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/rep_style.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// İlerleme kuralları (24 Aralık 2026, fizyoterapist onayı): fazla yapan yaptığı
/// sayıdan sürer, "kolaydı" artışı büyütür, hazır olan beklemez, basamağı biten
/// harekette tekrar → yavaş iniş → bekleme, dambılda evdeki ağırlıklar.
final _t0 = DateTime(2026, 12, 1, 18);

ExerciseLog _log(
  String id,
  int day,
  int target, {
  int? done,
  int sets = 3,
  ItemEffort effort = ItemEffort.right,
  double? kg,
  RepStyle style = RepStyle.normal,
  bool pain = false,
}) {
  final e = uxContent.exercise(id)!;
  final d = done ?? target;
  return ExerciseLog(
    exerciseId: id,
    family: e.family,
    at: _t0.add(Duration(days: day)),
    index: day,
    setsPlanned: sets,
    setsDone: sets,
    target: target,
    done: d,
    loadKg: kg,
    sets: [for (var i = 0; i < sets; i++) SetResult(d, kg: kg)],
    effort: effort,
    style: style,
    discomfort: pain,
  );
}

/// Aralık: normalde 8–12, uzayınca 8–20.
FamilyState _state(List<ExerciseLog> logs, {int? reach, bool styles = false, bool heavier = true}) {
  final e = uxContent.exercise(logs.last.exerciseId)!;
  return familyState(e.family!, logs, uxContent.exercises, (e, style, r) => (8, r != null && style == RepStyle.normal ? r : 12),
      (_, _, none) => none ? const Headroom(reach: 20, styles: true, heavier: false) : Headroom(reach: reach, styles: styles, heavier: heavier));
}

void main() {
  setUpAll(uxSetUpAll);

  group('hedef', () {
    test('hedefi yapan artış kadar, fazlasını yapan yaptığı sayıdan sürer; üst sınır aşılmaz', () {
      expect(_state([_log('push_up', 0, 8)]).nextTarget, 10);
      expect(_state([_log('push_up', 0, 8, done: 11)]).nextTarget, 11);
      expect(_state([_log('push_up', 0, 8, done: 30)]).nextTarget, 12);
    });

    test('"kolaydı" artışı ikiye katlar ama tek başına seviye atlatmaz', () {
      final s = _state([_log('push_up', 0, 8, effort: ItemEffort.easy)]);
      expect(s.nextTarget, 12);
      expect(s.ready, isFalse);
      expect(_state([_log('push_up', 0, 8, effort: ItemEffort.easy), _log('push_up', 2, 12, effort: ItemEffort.easy)]).ready, isFalse);
    });

    test('hedefi yarım bırakan "kolaydı" derse hedef artmaz', () {
      expect(_state([_log('push_up', 0, 10, done: 9, effort: ItemEffort.easy)]).nextTarget, 10);
    });

    test('hepsini yapıp hep "zordu" diyen de ilerler: aynı hedef bir kez daha, sonra artış (K-59)', () {
      for (final (id, kg, step) in [('push_up', null, 2), ('dumbbell_shoulder_press', 10.0, 1)]) {
        final logs = <ExerciseLog>[], goals = <int>[];
        for (var i = 0; i < 6; i++) {
          final goal = logs.isEmpty ? 8 : _state(logs).nextTarget!;
          goals.add(goal);
          logs.add(_log(id, i * 2, goal, effort: ItemEffort.hard, kg: kg));
          expect(_state(logs).regress, isFalse, reason: id);
        }
        expect(goals, [8, 8, 8 + step, 8 + step, 8 + 2 * step, 8 + 2 * step], reason: id);
      }
      // Süreli harekette de.
      final plank = [for (var i = 0; i < 2; i++) _log('plank', i * 2, 20, effort: ItemEffort.hard)];
      int next(List<ExerciseLog> l) => familyState('plank', l, uxContent.exercises, (_, _, _) => (15, 60)).nextTarget!;
      expect((next(plank.sublist(0, 1)), next(plank)), (20, 25));
    });

    test('hep "zordu" diyen aralığın tepesinde de takılmaz', () {
      expect(_state([for (var i = 0; i < 4; i++) _log('push_up', i * 2, 12, effort: ItemEffort.hard)]).ready, isTrue);
    });

    test('kondisyonda "zordu" diyen kendiliğinden sıçramalı harekete geçirilmez', () {
      FamilyState skater(ItemEffort e) =>
          familyState('skater', [for (var i = 0; i < 6; i++) _log('skater_step', i * 2, 40, effort: e)], uxContent.exercises, (_, _, _) => (30, 40));
      expect((skater(ItemEffort.right).ready, skater(ItemEffort.hard).ready), (true, false));
      expect((skater(ItemEffort.hard).regress, skater(ItemEffort.hard).nextTarget), (false, 40));
    });

    test('eksik kalıp "zordu" diyenin hedefi bir çentik iner; araya giren eksik gün sayımı baştan başlatır', () {
      final one = _state([_log('push_up', 0, 12, done: 10, effort: ItemEffort.hard)]);
      expect((one.nextTarget, one.regress), (10, false));
      final broken = [_log('push_up', 0, 10, effort: ItemEffort.hard), _log('push_up', 2, 10, done: 9), _log('push_up', 4, 10, effort: ItemEffort.hard)];
      expect(_state(broken).nextTarget, 10);
      expect(_state([...broken, _log('push_up', 6, 10, effort: ItemEffort.hard)]).nextTarget, 12);
    });

    test('daha kolay harekete ancak en alttayken üst üste eksik kalınca geçilir', () {
      ExerciseLog short(int day) => _log('push_up', day, 8, done: 7, effort: ItemEffort.hard);
      expect(_state([short(0)]).regress, isFalse);
      expect(_state([short(0), short(2)]).regress, isTrue);
      // Arada tamamlayan gerilemez.
      expect(_state([short(0), _log('push_up', 2, 8), short(4)]).regress, isFalse);
    });

    test('hafif haftada "zordu" ne indirir ne ikinci kez sayılır', () {
      final before = [_log('push_up', 0, 8), _log('push_up', 2, 10), _log('push_up', 4, 12)];
      final light = _log('push_up', 7, 8, sets: 2, effort: ItemEffort.hard);
      expect(_state([...before, light]).nextTarget, _state(before).nextTarget);
      final hard = _log('push_up', 5, 10, effort: ItemEffort.hard), low = [_log('push_up', 0, 8), hard];
      expect(_state([...low, light]).nextTarget, 10);
      expect(_state([...low, light, _log('push_up', 9, 10, effort: ItemEffort.hard)]).nextTarget, 12, reason: 'hafif haftadan önceki tamamlama kaybolmaz');
    });

    test('yeni ağırlığın ilk günü "zordu": önce o ağırlıkta bir kez daha', () {
      ExerciseLog press(int day, double kg) => _log('dumbbell_shoulder_press', day, 8, effort: ItemEffort.hard, kg: kg);
      expect(_state([press(0, 10), press(2, 12)]).nextTarget, 8);
      expect(_state([press(0, 10), press(2, 12), press(4, 12)]).nextTarget, 9);
    });

    test('hedeften fazlasını yapıp "zordu" diyenin hedefi yaptığının bir çentik altı, ikincide artar', () {
      final first = _log('push_up', 0, 8, done: 10, effort: ItemEffort.hard);
      expect(_state([first]).nextTarget, 8);
      expect(_state([first, _log('push_up', 2, 8, done: 9, effort: ItemEffort.hard)]).nextTarget, 10);
    });

    test('hafif hafta ya da süreye sığmayan gün hedefi geriye almaz', () {
      final before = [_log('push_up', 0, 8), _log('push_up', 2, 10), _log('push_up', 4, 11)];
      expect(_state(before).nextTarget, 12);
      expect(_state([...before, _log('push_up', 7, 8, sets: 2)]).nextTarget, 12);
    });

    test('uzun aradan sonra düşük başlayan oradan sürer', () {
      expect(_state([_log('push_up', 0, 12), _log('push_up', 20, 8)]).nextTarget, 10);
    });

    test('iki kez yetişemeyen, yapabildiği sayıya iner; hareketi değişmez', () {
      final s = _state([_log('push_up', 0, 12, done: 9), _log('push_up', 2, 12, done: 9)]);
      expect(s.regress, isFalse);
      expect(s.nextTarget, 9);
    });

    test('tek taraflı dambılda taraf sınırı ağırlığa geçişi engellemez (K-50)', () {
      final row = uxContent.exercise('dumbbell_row')!;
      ({int? reach, bool styles, bool heavier}) room(double kg, List<double> owned) {
        final r = loadRoom(row, kg, false, owned, 8);
        return (reach: r.reach, styles: r.styles, heavier: r.heavier);
      }

      expect(room(10, const [10, 12]), (reach: 16, styles: false, heavier: true));
      expect(room(8, const [8, 10]), (reach: 18, styles: false, heavier: true));
      // Çok uzak ağırlık ya da daha ağırı yoksa K-40 aynen sürer: her taraf 15, sonra tempo.
      expect(room(10, const [10, 16]), (reach: 15, styles: true, heavier: true));
      expect(room(10, const [10]), (reach: 15, styles: true, heavier: false));
      const ctx = DoseContext(goal: Goal.buildMuscle, phaseIndex: 0, cap: Capacity(Tier.c1, 1));
      expect(doseFor(row, Role.primary, ctx, reach: 16).hi, 16);
      expect(doseFor(uxContent.exercise('split_squat')!, Role.primary, ctx, reach: 20).hi, lessThanOrEqualTo(15));
    });

    test('ağrıdan sonra 14 gün artış yok; sonra da yeni, ağrısız ve başarılı çalışma gerekir (K-46)', () {
      final log = [_log('push_up', 0, 10), _log('push_up', 2, 8, pain: true), _log('push_up', 9, 8), _log('push_up', 15, 8)];
      expect(_state(log).nextTarget, 8);
      expect(_state([...log, _log('push_up', 16, 8)]).nextTarget, 10);

      // Başka akışta bildirilen ağrı: bekleyen artış geri alınır, bekleme aynıdır.
      FamilyState st(List<ExerciseLog> logs, int painDay) => familyState(uxContent.exercise('push_up')!.family!, logs, uxContent.exercises, (e, style, r) => (8, 12), null,
          (id) => id == 'push_up' ? [_t0.add(Duration(days: painDay))] : const []);
      expect(st([_log('push_up', 0, 8)], 1).nextTarget, 8);
      expect(st([_log('push_up', 0, 8), _log('push_up', 10, 8)], 1).nextTarget, 8);
      expect(st([_log('push_up', 0, 8), _log('push_up', 10, 8), _log('push_up', 15, 8)], 1).nextTarget, 10);
      expect(st([_log('push_up', 0, 8)], -20).nextTarget, 10);
    });

    test('tek ağır set normal ağırlığı değiştirmez, hedefi düşürmez (K-46)', () {
      ExerciseLog sets(List<(int, double)> v) {
        final s = [for (final (n, kg) in v) SetResult(n, kg: kg)];
        return ExerciseLog(exerciseId: 'dumbbell_floor_press', family: 'horizontal_push', at: _t0, index: 0, setsPlanned: v.length, setsDone: v.length, target: 10, done: ExerciseLog.averageOf(s), loadKg: 14, sets: s);
      }

      final one = _state([sets(const [(10, 10), (10, 10), (4, 14)])]);
      expect((one.lastLoad, one.nextTarget), (10, 11));
      expect(_state([sets(const [(11, 10), (4, 14)])]).lastLoad, null, reason: 'tek set kaldı: karar çıkmaz');
      expect(mainLoad(sets(const [(12, 8), (10, 10), (8, 12)]).sets), 10);
      expect(mainLoad(sets(const [(11, 10), (4, 14)]).sets), 10);
      expect(mainLoad(sets(const [(10, 10), (10, 10), (8, 12), (8, 12)]).sets), 12);
    });

    test('ağrı bildiren eskisi gibi geri alınır', () {
      final s = _state([_log('push_up', 0, 12), _log('push_up', 2, 12, pain: true)]);
      expect(s.regress, isTrue);
      expect(s.nextTarget, 8);
    });
  });

  group('basamağı biten hareket', () {
    test('sırayla 20 tekrar → yavaş iniş → bekleme', () {
      final logs = <ExerciseLog>[];
      final seen = <String>[];
      for (var day = 0; day < 60; day += 2) {
        final s = logs.isEmpty ? null : _state(logs, reach: 20, styles: true);
        logs.add(_log('decline_push_up', day, s?.nextTarget ?? 8, style: s?.style ?? RepStyle.normal));
        seen.add('${logs.last.style.name}${logs.last.target}');
      }
      expect(seen.indexOf('normal20'), greaterThan(0));
      expect(seen.indexOf('slow8'), greaterThan(seen.indexOf('normal20')));
      expect(seen.indexOf('slow12'), greaterThan(seen.indexOf('slow8')));
      expect(seen.indexOf('pause8'), greaterThan(seen.indexOf('slow12')));
      expect(seen.last, 'pause12');
    });

    test('yavaş hâli iki kez ağır gelirse önceki biçime dönülür', () {
      final s = _state([
        for (var i = 0; i < 3; i++) _log('decline_push_up', i, 20),
        _log('decline_push_up', 4, 8, done: 4, effort: ItemEffort.hard, style: RepStyle.slow),
        _log('decline_push_up', 6, 8, done: 4, effort: ItemEffort.hard, style: RepStyle.slow),
      ], reach: 20, styles: true);
      expect(s.style, RepStyle.normal);
      expect(s.regress, isFalse);
      expect(s.nextTarget, 12);
    });

    test('yavaş harekette süre uzar, ses ve plan aynı biçimi taşır', () {
      final it = _styled('decline_push_up', RepStyle.slow);
      final c = SessionPlayerController(items: [it], library: uxContent.exercises);
      final logs = logsFromPlayer(c, index: 0, at: _t0);
      expect(logs, hasLength(1));
      expect(logs.every((l) => l.style == RepStyle.slow), isTrue);
      final back = ExerciseLog.fromJson(_log('push_up', 0, 8, style: RepStyle.pause).toJson())!;
      expect(back.style, RepStyle.pause);
      expect(Dosage.fromJson({'type': 'reps', 'amount': 8, 'style': 'slow'}).style, RepStyle.slow);
    });
  });

  group('dambıl', () {
    late final press = [for (var i = 0; i < 4; i++) _log('dumbbell_shoulder_press', i * 2, 9 + i, kg: 10)];

    test('hazır olunca evdeki bir sonraki ağırlık, tekrar aralığın altından', () {
      final s = _state(press);
      expect(s.loadAdvice, LoadAdvice.heavier);
      expect(s.nextTarget, 8);
      final e = uxContent.exercise('dumbbell_shoulder_press')!;
      expect(suggestedLoad(e, s, const [6, 10, 12, 16]), 12);
      expect(suggestedLoad(e, s), 10, reason: 'evdeki dambıllar bilinmiyorsa kilo uydurulmaz');
    });

    test('geçiş anı sıçramaya göre: bacakta 12 tekrar yeter, omuzda daha çok gerekir', () {
      final squat = uxContent.exercise('goblet_squat')!, shoulder = uxContent.exercise('dumbbell_shoulder_press')!;
      expect(repsForJump(squat, 6, 10, 8), lessThanOrEqualTo(12));
      expect(repsForJump(shoulder, 10, 12, 8), 16);
      expect(repsForJump(shoulder, 6, 10, 8), greaterThan(20), reason: 'çok uzak: önce yavaş iniş ve bekleme');
      expect(_state(press, reach: 16).loadAdvice, LoadAdvice.same);
      final s = _state([...press, for (final (i, r) in [13, 14, 15, 16].indexed) _log('dumbbell_shoulder_press', 10 + i * 2, r, kg: 10)], reach: 16);
      expect(s.loadAdvice, LoadAdvice.heavier);
      expect(s.nextTarget, 8);
    });

    test('daha ağır dambıl yoksa ağırlık önerilmez, tekrar uzar', () {
      final s = _state(press, reach: 20, styles: true, heavier: false);
      expect(s.loadAdvice, LoadAdvice.same);
      expect(s.nextTarget, 13);
    });

    test('hafif haftada aynı ağırlıkla yapan hakkını kaybetmez', () {
      final s = _state([...press, for (var i = 0; i < 3; i++) _log('dumbbell_shoulder_press', 8 + i * 2, 8, sets: 2, kg: 10)]);
      expect(s.loadAdvice, LoadAdvice.heavier);
      expect(s.nextTarget, 8);
    });

    test('öneriye rağmen hep aynı ağırlıkta kalan, tekrar ve tempoyla ilerler', () {
      final logs = [...press];
      for (var i = 0; i < 20; i++) {
        final s = _state(logs);
        logs.add(_log('dumbbell_shoulder_press', 8 + i * 2, s.nextTarget!, kg: 10, style: s.style));
      }
      final s = _state(logs);
      expect(s.loadAdvice, isNot(LoadAdvice.heavier));
      expect(logs.map((l) => l.target).reduce((a, b) => a > b ? a : b), 20);
      expect(s.style, isNot(RepStyle.normal));
    });

    test('kendi isteğiyle ağırlığı artıranın tekrarı düşerse gerileme sayılmaz', () {
      final s = _state([...press, _log('dumbbell_shoulder_press', 10, 12, done: 9, kg: 12)]);
      expect(s.regress, isFalse);
      expect(s.nextTarget, 9);
      expect(s.lastLoad, 12);
    });

    test('ağırlık iki kez fazla gelirse evdeki bir hafifi', () {
      final s = _state([
        for (var i = 0; i < 2; i++) _log('dumbbell_shoulder_press', i, 8, done: 4, effort: ItemEffort.hard, kg: 12),
      ]);
      expect(s.loadAdvice, LoadAdvice.lighter);
      expect(suggestedLoad(uxContent.exercise('dumbbell_shoulder_press')!, s, const [8, 10, 12]), 10);
    });

    test('dambıllar bilinmiyorsa önce hafifi denenir; ağırlık inmezse hafifi yok sayılır', () {
      ExerciseLog hard(int day, {double kg = 12}) => _log('dumbbell_shoulder_press', day, 8, done: 6, effort: ItemEffort.hard, kg: kg);
      final first = _state([hard(0), hard(2)]);
      expect((first.loadAdvice, first.noLighter), (LoadAdvice.lighter, false));
      expect(_state([hard(0), hard(2), hard(4)]).noLighter, isTrue);
      expect(_state([hard(0), hard(2), hard(4, kg: 10), hard(6, kg: 10)]).noLighter, isFalse);
    });

    test('evdeki dambıllar kaydedilir, yedeğe girer, yeni kullanılan eklenir', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      await p.ready;
      expect(p.dumbbells, isNull);
      await p.learnDumbbells([8]);
      expect(p.dumbbells, isNull, reason: 'sorulmamış kişiye liste uydurulmaz');
      await p.setDumbbells([12, 8, 8, 0.1]);
      expect(p.dumbbells, [8, 12]);
      expect(p.equipment, contains(Equipment.dumbbell));
      await p.learnDumbbells([10, 12]);
      final q = BodyProfile();
      await q.ready;
      expect(q.dumbbells, [8, 10, 12]);
      expect(journeyUserOf(q).dumbbells, [8, 10, 12]);
      await q.setDumbbells(const []);
      expect(q.dumbbells, isEmpty);
      await q.clearAll();
      expect(q.dumbbells, isNull);
    });
  });

  group('ağırlık artışı (K-57)', () {
    late final press = uxContent.exercise('dumbbell_floor_press')!, bar = uxContent.exercise('barbell_floor_press')!, row = uxContent.exercise('barbell_row')!;

    test('küçük adımlı dambılda takılmaz: en çok %10, aralığın altını yapabileceği en ağırı', () {
      final half = [for (var x = 2.0; x <= 30; x += 0.5) x];
      expect(raisedLoad(press, 15, half, lo: 8, reps: 12), 16.5);
      expect(raisedLoad(press, 15, half, lo: 8, reps: 20), 16.5, reason: '%10 aşılmaz');
      expect(raisedLoad(press, 15, half, lo: 8, reps: 9), 15.5, reason: 'yapamayacağı ağırlığa atlamaz');
      expect(raisedLoad(press, 15, const [10, 15, 16, 17, 18], lo: 8, reps: 12), 16);
      // Adım büyükse eskisi gibi bir sonraki dambıl.
      expect(raisedLoad(press, 15, const [15, 17.5, 20], lo: 8, reps: 14), 17.5);
      expect(raisedLoad(press, 15, const [10, 15], lo: 8, reps: 12), isNull);
      expect(raisedLoad(press, 15, const [], lo: 8, reps: 12), isNull);
    });

    test('halterde +2,5 kg; ağır barda %10\'a kadar birden çok adım', () {
      expect(raisedLoad(bar, 20, const [], lo: 8, reps: 13), 22.5);
      expect(raisedLoad(bar, 40, const [], lo: 8, reps: 12), 42.5);
      expect(raisedLoad(bar, 60, const [], lo: 8, reps: 12), 65);
      expect(raisedLoad(bar, 60, const [], lo: 8, reps: 9), 62.5);
    });

    test('hafif barda önce tekrar uzar, sonra ağırlık artar; ağır barda aralık yeter', () {
      expect(loadRoom(bar, 20, false, const [], 8).reach, 13);
      expect(loadRoom(bar, 40, false, const [], 8).reach, isNull);
      // Çok hafif barda da sınır hareketin kendi üst tekrarıdır; yavaş iniş eklenmez.
      final light = loadRoom(bar, 5, false, const [], 8);
      expect((light.reach, light.styles, light.heavier), (jumpCeilingOf(bar), false, true));
      expect(loadRoom(row, null, false, const [], 8).heavier, isTrue);
    });
  });

  group('hazır olan beklemez', () {
    late final eng = V2JourneyEngine(uxContent.exercises);

    /// [exp] kişisinin ilk [n] seansı, hedefleri tutturarak; en yüksek seviye.
    int top(Experience exp, int sessions) {
      final u = JourneyUser(goals: const [Goal.buildMuscle], experience: exp, activeDays: 3, minutes: 30, daysPerWeek: 3, equipment: const {Equipment.none, Equipment.chair});
      final log = <ExerciseLog>[], out = <SessionOutcome>[];
      var level = 0;
      for (var i = 0; i <= sessions; i++) {
        final at = _t0.add(Duration(days: i * 7 ~/ 3));
        final h = JourneyHistory(log: List.of(log), sessions: List.of(out), startedAt: _t0);
        final s = eng.session(u, h, i, now: at);
        for (final it in s.built.block(BlockKind.main)) {
          final d = it.dosage, timed = d.type == DosageType.time;
          if (i == sessions && it.exercise.level > level) level = it.exercise.level;
          log.add(ExerciseLog(
            exerciseId: it.exercise.id,
            family: it.exercise.family,
            at: at,
            index: i,
            setsPlanned: it.sets,
            setsDone: it.sets,
            target: d.amount,
            done: d.amount,
            timed: timed,
            style: d.style,
            effort: ItemEffort.easy,
          ));
        }
        out.add(SessionOutcome(at: at, index: i, effort: ItemEffort.easy));
      }
      return level;
    }

    test('deneyimli kişi faz tavanını beklemeden üst basamağa geçer; yeni başlayan ilk 4 hafta geçmez', () {
      expect(top(Experience.regular, 11), 3);
      expect(top(Experience.newcomer, 11), lessThan(3));
    });
  });

  group('"zordu" diyen dambıllı kişi', () {
    /// Hep "zordu" diyen kişinin omuz hareketleri: (hareket, tekrar, kilo). [short]: her
    /// sette eksik kalan tekrar.
    List<(String, int, double?)> press(List<double> have, double kg, {int n = 9, int short = 0}) {
      final u = JourneyUser(goals: const [Goal.buildMuscle], experience: Experience.regular, activeDays: 3, minutes: 45, daysPerWeek: 3, equipment: const {Equipment.dumbbell, Equipment.chair, Equipment.wall, Equipment.mat}, dumbbells: have);
      final eng = V2JourneyEngine(uxContent.exercises);
      var h = JourneyHistory(startedAt: _t0);
      final out = <(String, int, double?)>[];
      for (var i = 0; i < n; i++) {
        final at = _t0.add(Duration(days: i * 7 ~/ 3));
        final s = eng.session(u, h, i, now: at);
        final logs = <ExerciseLog>[];
        for (final it in s.built.block(BlockKind.main)) {
          final info = s.infoFor(it.exercise.id);
          final w = it.exercise.equipment.contains(Equipment.dumbbell) ? (info?.loadKg ?? kg) : null;
          if (it.exercise.id == 'dumbbell_shoulder_press') out.add((it.exercise.id, it.dosage.amount, w));
          logs.add(ExerciseLog(
            exerciseId: it.exercise.id,
            family: info?.family ?? it.exercise.family,
            at: at,
            index: i,
            setsPlanned: it.sets,
            setsDone: it.sets,
            target: it.dosage.amount,
            done: w == null ? it.dosage.amount : it.dosage.amount - short,
            timed: it.dosage.type == DosageType.time,
            style: it.dosage.style,
            effort: ItemEffort.hard,
            loadKg: w,
          ));
        }
        h = h.copyWith(sessions: [...h.sessions, SessionOutcome(at: at, index: i, effort: ItemEffort.hard)], log: [...h.log, ...logs]);
      }
      return out;
    }

    test('hepsini yapan ağırlığını korur, iki çalışmada bir tekrar artar (K-59)', () {
      final p = press(const [6, 8, 10], 10);
      expect(p.take(6).map((x) => (x.$2, x.$3)), [for (final n in [10, 10, 11, 11, 12, 12]) (n, 10.0)]);
    });

    test('tekrarları iki kez eksik kalan evdeki bir hafif ağırlıkla sürer; hareket düşmez', () {
      final p = press(const [6, 8, 10], 10, short: 3);
      expect(p.take(2).map((x) => (x.$2, x.$3)), everyElement((10, 10.0)), reason: 'bir kez eksik kalmak düşürmez');
      final next = p.firstWhere((x) => x.$3 != 10);
      expect(next.$3, 8);
      expect(next.$2, greaterThan(8));
    });

    test('dambılları bilinmeyene hafifi söylenir, aynı ağırlıkta tekrar artmaz', () {
      // Hafifi alınmadı: iki kez daha eksik kalınca daha kolay harekete geçilir.
      final p = press(const [], 10, n: 5, short: 3);
      expect(p.map((x) => (x.$2, x.$3)), [(10, 10.0), (10, 10.0), (8, 10.0)]);
    });
  });

  /// [u] kişisinin [n] seansı: hedefler tutuyor, [effort] diyor; [kg] verilirse ağırlıklı
  /// harekette hep o ağırlık kullanılır. Seans başına ana bölüm: (sıra, hareket, tekrar, kilo).
  List<(int, Exercise, int, double?)> run(JourneyUser u, int n, {ItemEffort Function(int i, Exercise e)? effort, int Function(Exercise e)? short, double? kg, double Function(int i)? kgOf}) {
    final eng = V2JourneyEngine(uxContent.exercises);
    var h = JourneyHistory(startedAt: _t0);
    final out = <(int, Exercise, int, double?)>[];
    for (var i = 0; i < n; i++) {
      final at = _t0.add(Duration(days: i * 7 ~/ u.daysPerWeek));
      final s = eng.session(u, h, i, now: at);
      final logs = <ExerciseLog>[];
      for (final it in s.built.block(BlockKind.main)) {
        final e = it.exercise;
        final w = isWeighted(e) ? kgOf?.call(i) ?? kg : null;
        out.add((i, e, it.dosage.amount, w));
        logs.add(ExerciseLog(
          exerciseId: e.id,
          family: s.infoFor(e.id)?.family ?? e.family,
          at: at,
          index: i,
          setsPlanned: it.sets,
          setsDone: it.sets,
          target: it.dosage.amount,
          done: it.dosage.amount - (short?.call(e) ?? 0),
          timed: it.dosage.type == DosageType.time,
          style: it.dosage.style,
          effort: effort?.call(i, e) ?? ItemEffort.right,
          loadKg: w,
        ));
      }
      h = h.copyWith(sessions: [...h.sessions, SessionOutcome(at: at, index: i, effort: ItemEffort.right)], log: [...h.log, ...logs]);
    }
    return out;
  }

  group('ekipmansız başlangıç: basamak atlanmaz', () {
    JourneyUser bare({Set<Equipment> gear = const {Equipment.none, Equipment.wall}, Goal goal = Goal.buildMuscle}) =>
        JourneyUser(goals: [goal], experience: Experience.newcomer, activeDays: 0, minutes: 20, daysPerWeek: 3, equipment: gear);

    /// Ailede sırayla gelen farklı hareketler.
    List<String> path(List<(int, Exercise, int, double?)> r, String family) {
      final out = <String>[];
      for (final (_, e, _, _) in r) {
        if (e.family == family && (out.isEmpty || out.last != e.id)) out.add(e.id);
      }
      return out;
    }

    test('duvar şınavı → dizler yerde şınav → şınav; yarım squat → squat → Tempo Squat', () {
      for (final goal in [Goal.buildMuscle, Goal.loseWeight]) {
        final r = run(bare(goal: goal), 30);
        expect(path(r, 'horizontal_push'), ['wall_push_up', 'knee_push_up', 'push_up'], reason: goal.name);
        expect(path(r, 'squat'), ['supported_partial_squat', 'squat', 'tempo_squat'], reason: goal.name);
      }
    });

    test('yeni başlayan ilk 4 hafta tam şınava ve Tempo Squat\'a geçmez', () {
      final early = run(bare(), 12).map((x) => x.$2.id).toSet();
      expect(early, isNot(contains('push_up')));
      expect(early, isNot(contains('tempo_squat')));
    });

    test('sandalyesi olanın sırası değişmez', () {
      final r = run(bare(gear: const {Equipment.none, Equipment.wall, Equipment.chair}), 30);
      expect(path(r, 'horizontal_push').take(4), ['wall_push_up', 'incline_push_up', 'knee_push_up', 'push_up']);
      expect(path(r, 'squat').take(3), ['box_squat', 'squat', 'tempo_squat']);
    });

    test('ara basamak ağır gelirse bir öncekine dönülür', () {
      const mid = {'knee_push_up', 'squat'};
      ItemEffort hard(int _, Exercise e) => mid.contains(e.id) ? ItemEffort.hard : ItemEffort.right;
      final r = run(bare(), 24, effort: hard, short: (e) => mid.contains(e.id) ? 1 : 0);
      expect(path(r, 'horizontal_push').take(3), ['wall_push_up', 'knee_push_up', 'wall_push_up']);
      expect(path(r, 'squat').take(3), ['supported_partial_squat', 'squat', 'supported_partial_squat']);
      // Tekrarları tamamlayan "zordu" dese de geri dönmez (K-59).
      final done = run(bare(), 36, effort: hard);
      expect(path(done, 'horizontal_push'), ['wall_push_up', 'knee_push_up', 'push_up']);
      expect(path(done, 'squat'), ['supported_partial_squat', 'squat', 'tempo_squat']);
    });
  });

  group('halterde ağırlık artmazsa', () {
    const id = 'barbell_rdl';
    const lifter = JourneyUser(
        goals: [Goal.buildMuscle],
        experience: Experience.regular,
        activeDays: 3,
        minutes: 45,
        daysPerWeek: 3,
        equipment: {Equipment.none, Equipment.wall, Equipment.mat, Equipment.chair, Equipment.barbell});
    List<int> reps(List<(int, Exercise, int, double?)> r) => [for (final (_, e, n, _) in r) if (e.id == id) n];

    // Planlı hafif haftalarda (5 haftada bir) tekrar bilerek düşer; onlar dışarıda.
    bool light(int i) => (i ~/ 3 + 1) % ClinicalRules.plannedDeloadEvery == 0 && i ~/ 3 > 4;

    test('önce ağırlık önerilir, sonra tekrar ilerler ve üst sınırı aşmaz', () {
      final n = reps([for (final x in run(lifter, 60, kg: 20)) if (!light(x.$1)) x]);
      expect(n.take(3), [8, 9, 10]);
      final first = n.indexOf(6);
      expect(n.sublist(first, first + 4), everyElement(6), reason: 'öneri 4 seans sürer');
      expect(n.sublist(first + 4, first + 11), [10, 11, 12, 13, 14, 15, 16], reason: 'daha önce yaptığı sayıdan, birer birer');
      expect(n.skip(first + 11), everyElement(16), reason: 'hareketin kendi dozunun iki katı');
    });

    test('hep "zordu" diyen de aynı sınıra, daha yavaş çıkar (K-59)', () {
      final n = reps([for (final x in run(lifter, 90, kg: 20, effort: (_, _) => ItemEffort.hard)) if (!light(x.$1)) x]);
      expect(n.take(6), [8, 8, 9, 9, 10, 10]);
      expect(n, everyElement(lessThanOrEqualTo(16)));
      expect(n.last, 16);
    });

    test('sonradan ağırlığı artırana yeniden kendi aralığı ve ağırlık önerisi gelir', () {
      final r = run(lifter, 60, kgOf: (i) => i < 40 ? 20 : 22.5).where((x) => x.$2.id == id).toList();
      expect(r.where((x) => x.$1 < 40).map((x) => x.$3).reduce((a, b) => a > b ? a : b), 16);
      expect(r.where((x) => x.$1 > 41).map((x) => x.$3).take(4), everyElement(lessThanOrEqualTo(10)));
    });
  });

  group('ekran', () {
    testWidgets('dambıllar bir kez sorulur; kapatılınca ya da kaydedilince bir daha gelmez', (t) async {
      SharedPreferences.setMockInitialValues({});
      final profile = BodyProfile();
      final progress = BodyProgress(persist: false);
      await t.runAsync(() async {
        await profile.ready;
        profile
          ..goals = [Goal.buildMuscle]
          ..experience = Experience.regular
          ..activeDays = 3
          ..minutes = 30
          ..equipment = {Equipment.dumbbell}
          ..onboardingDone = true;
        await progress.startJourney();
        await progress.setScreening('ok');
      });
      await pumpUx(t, const SessionPreviewScreen.journey(), progress: progress, profile: profile);
      const ask = 'Dambılın nasıl?';
      await t.scrollUntilVisible(find.text(ask), 200, scrollable: find.byType(Scrollable).first);
      await Scrollable.ensureVisible(t.element(find.text(ask)), alignment: 0.4);
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(find.text(ask));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      await t.tap(find.text('Sabit'));
      await t.pump(const Duration(milliseconds: 300));
      for (final kg in ['10', '12', '7,5']) {
        await t.enterText(find.byType(TextField), kg);
        await t.pump();
        if (kg != '7,5') await t.tap(find.text('Başka kilom da var'));
        await t.pump();
      }
      await t.tap(find.text('Kaydet'));
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await t.pump(const Duration(milliseconds: 600));
      expect(profile.dumbbells, [7.5, 10, 12], reason: 'yazılıp eklenmeden bırakılan da sayılır');
      expect(find.text(ask), findsNothing);
    });

    testWidgets('yavaş ve beklemeli tekrar dört dilde yazılır', (t) async {
      final e = uxContent.exercise('decline_push_up')!;
      Dosage d(RepStyle s) => Dosage(type: DosageType.reps, amount: 8, style: s);
      await pumpUx(t, const SizedBox());
      expect(styleCue(e, RepStyle.normal), isNull);
      expect(styleCue(e, RepStyle.slow), '3 saniyede in');
      expect(styleCue(e, RepStyle.pause), '3 saniyede in, altta 1 saniye bekle');
      expect(dosageLabel(d(RepStyle.normal)), '8 tekrar');
      expect(dosageLabel(d(RepStyle.slow)), '8 yavaş tekrar');
      for (final f in ['en-US', 'de-DE', 'es-ES', 'tr-TR']) {
        final ev = (jsonDecode(File('assets/translations/$f.json').readAsStringSync()) as Map)['ev'] as Map;
        for (final k in ['down', 'lower', 'release', 'bottom', 'top', 'pulled']) {
          expect((ev['style'] as Map)[k], isNotEmpty, reason: '$f $k');
        }
        for (final k in ['tryKg', 'ownTitle', 'ownSub']) {
          expect((ev['load'] as Map)[k], isNotEmpty, reason: '$f $k');
        }
        expect((ev['unit'] as Map)['slowReps'], contains('{}'));
        expect((ev['unit'] as Map)['pauseReps'], contains('{}'));
      }
    });
  });

  group('ipucu', () {
    test('inişin ve beklemenin yeri harekete göre', () {
      expect(slowPhaseOf(uxContent.exercise('decline_push_up')!), SlowPhase.down);
      expect(slowPhaseOf(uxContent.exercise('dumbbell_biceps_curl')!), SlowPhase.lower);
      expect(slowPhaseOf(uxContent.exercise('dumbbell_shoulder_press')!), SlowPhase.lower);
      expect(slowPhaseOf(uxContent.exercise('band_row')!), SlowPhase.release);
      expect(pausePointOf(uxContent.exercise('bulgarian_split_squat')!), PausePoint.bottom);
      expect(pausePointOf(uxContent.exercise('single_leg_glute_bridge')!), PausePoint.top);
      expect(pausePointOf(uxContent.exercise('dumbbell_row')!), PausePoint.pulled);
    });

    test('normal biçimde ipucu yok; beklemede iki parça', () {
      final e = uxContent.exercise('decline_push_up')!;
      expect(styleCueKeys(e, RepStyle.normal), isEmpty);
      expect(styleCueKeys(e, RepStyle.pause), ['ev.style.down', 'ev.style.bottom']);
    });
  });
}

BuiltItem _styled(String id, RepStyle style) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(
    exercise: e,
    block: BlockKind.main,
    sets: 3,
    dosage: Dosage(type: DosageType.reps, amount: 8, secondsPerRep: 5, style: style),
    restSeconds: 40,
  );
}
