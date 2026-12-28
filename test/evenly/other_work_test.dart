// Journey'nin diğer akışlardaki gerçek çalışmayı okuması (K-54): ara, harekete dönüş, haftalık yük.
import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/recovery.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/families.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../review/fixtures/audit_profiles.dart';

void main() {
  final ex = loadExercises();
  final eng = V2JourneyEngine(ex);
  final now = DateTime(2026, 6, 26, 18); // cuma
  DateTime ago(int d) => DateTime(2026, 6, 26 - d, 18);

  const user = JourneyUser(
    goals: [Goal.buildMuscle],
    experience: Experience.regular,
    activeDays: 3,
    minutes: 30,
    daysPerWeek: 3,
    equipment: {Equipment.none, Equipment.chair, Equipment.dumbbell},
    dumbbells: [5, 5, 10, 10, 15, 15],
  );

  ExerciseLog log(String id, int daysAgo, {int sets = 3, bool off = true, int index = 0, double? kg, PerfSource source = PerfSource.self, bool pain = false}) {
    final e = ex[id]!, timed = e.dosage.type == DosageType.time;
    return ExerciseLog(
      exerciseId: id,
      family: e.family,
      at: ago(daysAgo),
      index: index,
      setsPlanned: sets,
      setsDone: sets,
      target: timed ? 30 : 10,
      done: timed ? 30 : 10,
      timed: timed,
      loadKg: kg,
      sets: [for (var i = 0; i < sets; i++) SetResult(timed ? 30 : 10, kg: kg, source: source)],
      offPlan: off,
      discomfort: pain,
    );
  }

  /// Üç haftalık düzenli Journey; son seansı [last] gün önce.
  JourneyHistory history(int last, {List<ExerciseLog> off = const [], bool shared = true, int sessions = 9}) {
    var h = JourneyHistory(sharedLoad: shared);
    for (var i = 0; i < sessions; i++) {
      final d = last + (sessions - 1 - i) * 2, s = eng.session(user, h, i, now: ago(d));
      h = JourneyHistory(sharedLoad: shared, sessions: [
        ...h.sessions,
        SessionOutcome(at: ago(d), index: i, effort: ItemEffort.right),
      ], log: [
        ...h.log,
        for (final it in s.built.block(BlockKind.main))
          if (!isGuided(it.exercise)) log(it.exercise.id, d, sets: it.sets, off: false, index: i, kg: isWeighted(it.exercise) ? 10 : null),
      ]);
    }
    final by = <String, List<ExerciseLog>>{};
    for (final l in off) {
      (by[l.exerciseId] ??= []).add(l);
    }
    return JourneyHistory(sharedLoad: shared, sessions: h.sessions, log: h.log, elsewhere: by);
  }

  String text(JourneySession s) => [
        for (final it in s.built.items) '${it.block.name} ${it.exercise.id} ${it.sets}x${it.dosage.amount}/${it.restSeconds}',
        for (final n in s.notes) '${n.key} ${n.args}',
        'hf${s.week} g${s.day}',
      ].join('\n');
  Map<String, double> volume(JourneySession s) =>
      volumeOf([for (final it in s.built.block(BlockKind.main)) (it.exercise, it.sets, s.infoFor(it.exercise.id)?.role ?? '')]);
  List<String> notes(JourneySession s) => [for (final n in s.notes) n.key];
  JourneySession next(JourneyHistory h, [JourneyUser u = user]) => eng.session(u, h, h.sessions.length, now: now);

  group('açık ve kapalı', () {
    final busy = [for (final d in [2, 4]) for (final id in ['dumbbell_floor_press', 'dumbbell_row', 'goblet_squat']) log(id, d, kg: 10)];

    test('anahtar kapalıyken plan, ek çalışmanın yalnız hareket hedefini etkilediği hâlde kalır', () {
      final h = history(9, off: busy, shared: false), s = next(h);
      expect(s.notes.map((n) => n.key), contains('v2.note.comeback'));
      expect(comebackOf(h.sessions, now).factor, 0.8);
    });

    test('ek kuvvet çalışması yoksa anahtar hiçbir şeyi değiştirmez', () {
      final none = [log('plank', 3, source: PerfSource.unverified), log('jumping_jack', 3), log('cat_cow', 2),
        // Kısa molaların hareketleri
        for (final id in ['hip_circles', 'standing_pelvic_tilt', 'hip_hinge_drill', 'standing_quad_stretch', 'chin_tuck', 'wrist_mobility', 'arm_circles', 'seated_forward_fold']) log(id, 2, sets: 1)];
      for (final last in [2, 9, 16, 30]) {
        expect(text(next(history(last, off: none))), text(next(history(last, off: none, shared: false))), reason: '$last gün');
      }
    });
  });

  group('ara', () {
    // Bir hafta boyunca Body'de bütün vücut kuvvet çalışması.
    final body = [
      for (final d in [6, 4, 2])
        for (final id in ['dumbbell_floor_press', 'dumbbell_row', 'goblet_squat', 'dumbbell_rdl']) log(id, d, sets: 2, kg: 10),
    ];

    test('bir hafta Body kuvvet çalışan kişide genel ara cezası yok', () {
      final off = next(history(8, off: body, shared: false)), on = next(history(8, off: body));
      expect(notes(off), contains('v2.note.comeback'));
      expect(notes(on), isNot(contains('v2.note.comeback')));
    });

    test('Body haftası Journey takvimini geriye atmaz', () {
      final long = [for (var d = 14; d > 0; d -= 3) for (final id in ['dumbbell_floor_press', 'goblet_squat']) log(id, d, sets: 2, kg: 10)];
      final off = next(history(16, off: long, shared: false)), on = next(history(16, off: long));
      expect(off.week, on.week - 1);
      expect(on.built.sessionIndex, off.built.sessionIndex);
      expect(on.day, off.day);
    });

    test('mola, nefes, esneme ve tek setlik deneme sayacı sıfırlamaz', () {
      final light = [log('cat_cow', 4), log('hip_circles', 2), log('jumping_jack', 3), log('dumbbell_row', 5, sets: 1, kg: 10)];
      expect(notes(next(history(9, off: light))), contains('v2.note.comeback'));
    });

    test('yalnız biceps çalışan, uzun süredir yapmadığı squat\'a eskisi gibi hafif döner', () {
      final arms = [for (final d in [15, 12, 9, 6, 3]) log('dumbbell_biceps_curl', d, kg: 10)];
      final h = history(18, off: arms), off = next(history(18, off: arms, shared: false)), on = next(h);
      final legs = [for (final it in off.built.block(BlockKind.main)) if (mainGroups(it.exercise).any({'quads', 'glutes', 'hamstrings'}.contains)) it];
      expect(legs, isNotEmpty);
      for (final it in legs) {
        final same = on.built.block(BlockKind.main).where((x) => x.exercise.id == it.exercise.id).firstOrNull;
        if (same != null) expect(same.dosage.amount, lessThanOrEqualTo(it.dosage.amount), reason: it.exercise.id);
      }
      // Genel ara yok: takvim geri gitmez, ama hafifleyen hareketler söylenir.
      expect(notes(on), isNot(contains('v2.note.comeback')));
      expect(notes(on), contains('v2.note.comebackMoves'));
    });

    test('ek çalışma hafifletmeyi hiçbir düzende artırmaz', () {
      for (var last = 1; last < 40; last += 3) {
        for (var step = 1; step < 20; step += 2) {
          final h = history(last, sessions: 6), alone = comebackOf(h.sessions, now);
          final both = comebackOf(h.sessions, now, [for (var d = 45; d > 0; d -= step) DateTime(2026, 6, 26 - d)]);
          expect(both.offset, lessThanOrEqualTo(alone.offset));
          expect(both.factor, greaterThanOrEqualTo(alone.factor));
          expect(both.shift, greaterThanOrEqualTo(alone.shift));
        }
      }
    });
  });

  group('haftalık yük', () {
    double chestMax() => volumeTarget('chest', eng.capacityOf(user, JourneyHistory.empty).tier, 0, 1).max;

    /// Bugün göğüs çalışan bir gün: 30 dakikada bu gün göğse yer kalmayabilir.
    final long = user.copyMinutes(45);

    /// Aynı günün planı, ek göğüs çalışmasıyla ve onsuz.
    (JourneySession, JourneySession) both(List<ExerciseLog> off) => (next(history(2, off: off, shared: false), long), next(history(2, off: off), long));
    double done(JourneyHistory h, String g) {
      var n = 0.0;
      for (final l in [...h.log, ...h.elsewhere.values.expand((x) => x)]) {
        if (now.difference(l.at).inDays < 7) n += (setShare(ex[l.exerciseId]!)[g] ?? 0) * l.sets.where((s) => s.verified).length;
      }
      return n;
    }

    test('göğüs setleri bir kez sayılır, yalnız göğüs azalır, seans boşalmaz', () {
      final extra = [log('dumbbell_floor_press', 1, sets: 6, kg: 10), log('knee_push_up', 3, sets: 6)];
      final (off, on) = both(extra);
      final a = volume(off), b = volume(on);
      expect(a['chest'], greaterThan(0));
      expect(b['chest'] ?? 0, lessThan(a['chest']!));
      expect(on.built.block(BlockKind.main).length, greaterThanOrEqualTo(3));
      expect(on.notes.firstWhere((n) => n.key == 'v2.note.otherWork').args, contains('chest'));
      // İlgisiz hareketler toplu hafiflemez.
      for (final it in off.built.block(BlockKind.main)) {
        if (mainGroups(it.exercise).any({'chest'}.contains)) continue;
        final same = on.built.block(BlockKind.main).where((x) => x.exercise.id == it.exercise.id).firstOrNull;
        expect(same?.sets ?? 0, greaterThanOrEqualTo(it.sets), reason: it.exercise.id);
        expect(same!.dosage.amount, greaterThanOrEqualTo(it.dosage.amount));
      }
      expect(on.day, off.day);
      expect(on.week, off.week);
    });

    test('üst sınırın altında kalan ek çalışma planı azaltmaz', () {
      final (off, on) = both([log('dumbbell_floor_press', 1, sets: 2, kg: 10)]);
      expect(done(history(2, off: [log('dumbbell_floor_press', 1, sets: 2, kg: 10)]), 'chest') + volume(off)['chest']!, lessThanOrEqualTo(chestMax()));
      expect(volume(on), volume(off));
      expect(notes(on), isNot(contains('v2.note.otherWork')));
    });

    test('yedi günden eski, doğrulanmamış ve mükerrer kayıt yükü artırmaz', () {
      final press = log('dumbbell_floor_press', 1, sets: 6, kg: 10);
      String plan(List<ExerciseLog> l) => text(next(history(2, off: l)));
      expect(plan([press, press]), plan([press]));
      expect(plan([press, log('knee_push_up', 1, sets: 6, source: PerfSource.unverified)]), plan([press]));
      expect(notes(next(history(2, off: [log('dumbbell_floor_press', 7, sets: 12, kg: 10)]))), isNot(contains('v2.note.otherWork')));
    });

    test('her bölge sınırda olsa da oynatılabilir seans kalır; kesinti ek çalışmayı aşmaz', () {
      final all = [
        for (final id in ['dumbbell_floor_press', 'dumbbell_row', 'goblet_squat', 'dumbbell_rdl', 'dumbbell_shoulder_press', 'dumbbell_biceps_curl', 'plank', 'calf_raise'])
          log(id, 1, sets: 20, kg: 10),
      ];
      for (final u in [user, user.copyMinutes(10), user.copyMinutes(45)]) {
        final s = next(history(2, off: all), u);
        expect(s.built.block(BlockKind.main), isNotEmpty);
        expect(s.built.totalSeconds, greaterThan(120));
        expect(s.info.length, s.built.block(BlockKind.main).length);
      }
      final one = [log('dumbbell_floor_press', 1, sets: 1, kg: 10)];
      for (final last in [1, 2, 3]) {
        final a = volume(next(history(last, off: one, shared: false))), b = volume(next(history(last, off: one)));
        expect((a['chest'] ?? 0) - (b['chest'] ?? 0), lessThanOrEqualTo(1.01));
      }
    });
  });

  group('kayıtlar', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      SharedLoad.debugOverride = true;
    });
    tearDown(() => SharedLoad.debugOverride = false);

    test('düzeltilen set yeniden sayılmaz, silinen kayıt etkiden çıkar, Journey günü ilerlemez', () async {
      final p = BodyProgress();
      await p.startJourney(at: ago(20));
      final before = p.journeyIndex;
      final press = log('dumbbell_floor_press', 1, sets: 4, kg: 10);
      await p.recordExerciseLogs([press]);
      await p.updateExerciseLogs([press.withSets([...press.sets.take(3), const SetResult(8, kg: 10, source: PerfSource.corrected)])]);
      final h = p.journeyHistory();
      expect(h.sharedLoad, isTrue);
      expect(h.elsewhere['dumbbell_floor_press'], hasLength(1));
      expect(h.elsewhere['dumbbell_floor_press']!.single.sets, hasLength(4));
      expect(h.log, isEmpty);
      expect(p.journeyIndex, before);
      SharedLoad.debugOverride = false;
      expect(p.journeyHistory().sharedLoad, isFalse);
    });
  });
}

extension on JourneyUser {
  JourneyUser copyMinutes(int m) =>
      JourneyUser(goals: goals, experience: experience, activeDays: activeDays, minutes: m, daysPerWeek: daysPerWeek, equipment: equipment, dumbbells: dumbbells);
}
