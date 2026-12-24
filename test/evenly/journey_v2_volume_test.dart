// Haftalık kas grubu hacmi: sayım kuralı, dengeli program, alternatif kalitesi.
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/capacity.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/families.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../review/fixtures/audit_profiles.dart';
import '../review/metrics.dart';
import '../review/sim/virtual_user.dart';

void main() {
  final ex = loadExercises();
  final eng = V2JourneyEngine(ex);
  final start = DateTime(2026, 1, 5);

  group('sayım kuralı', () {
    test('birincil 1, sinerjist 0,5; sabitleyici ve kavrama sayılmaz', () {
      expect(setShare(ex['dumbbell_floor_press']!), {'chest': 1.0, 'triceps': 0.5, 'shoulders': 0.5});
      expect(setShare(ex['dumbbell_row']!), {'back': 1.0, 'biceps': 0.5});
      // Squat'ta hamstring ve gövde sabitlemesi sayılmaz.
      expect(setShare(ex['goblet_squat']!), {'quads': 1.0, 'glutes': 1.0});
      expect(setShare(ex['dumbbell_rdl']!), {'hamstrings': 1.0, 'glutes': 1.0});
      expect(setShare(ex['plank']!).keys, ['core']);
    });

    test('mobilite, esneme, kondisyon ve aktivasyon çalışma seti değildir', () {
      for (final id in ['cat_cow', 'doorway_chest_stretch', 'jumping_jack', 'quad_set', 'short_arc_quad', 'straight_leg_raise']) {
        expect(setShare(ex[id]!), isEmpty, reason: id);
      }
      expect(volumeOf([(ex['dumbbell_floor_press']!, 3, 'mobility')]), isEmpty);
      expect(volumeOf([(ex['dumbbell_floor_press']!, 3, 'primary')])['chest'], 3);
    });

    test('hedef kademeye göre ölçeklenir; küçük gruba yarı hedef', () {
      expect(volumeTarget('chest', Tier.c3, 1, 1).min, 12);
      expect(volumeTarget('chest', Tier.c0, 0, 1).min, 4);
      expect(volumeTarget('biceps', Tier.c3, 1, 1).min, 6);
      expect(volumeTarget('chest', Tier.c3, 1, 0).min, 0);
    });
  });

  group('dengeli program', () {
    Map<String, double> week(String id, int w) {
      final p = [...profiles, ...edgeProfiles].firstWhere((x) => x.id == id);
      final steps = simulate(eng, p, scenarios.first, weeks: w + 1);
      return weeklySets(steps.where((s) => s.session.week == w).map((s) => s.session));
    }

    test('P02 (kas, dambıl, 4 gün): büyük gruplar hedef aralığında, omuz göğsü ezmez', () {
      final v = week('P02', 5);
      for (final g in ['chest', 'back', 'quads', 'hamstrings']) {
        expect(v[g]!, greaterThanOrEqualTo(9), reason: '$g $v');
      }
      expect(v['shoulders']!, lessThanOrEqualTo(20), reason: '$v');
      expect(v['shoulders']! / v['chest']!, lessThan(1.6), reason: '$v');
    });

    test('kas hedefli profillerde hiçbir grup üst sınırın %25 fazlasını aşmaz', () {
      for (final p in [...profiles, ...edgeProfiles].where((p) => p.goals.first == Goal.buildMuscle)) {
        final steps = simulate(eng, p, scenarios.first, weeks: 8);
        final cap = eng.capacityOf(JourneyUser(goals: p.goals, experience: p.exp, activeDays: p.activeDays, minutes: p.minutes, daysPerWeek: p.days), JourneyHistory.empty).tier;
        for (var w = 0; w < 8; w++) {
          final v = weeklySets(steps.where((s) => s.session.week == w).map((s) => s.session));
          v.forEach((g, x) => expect(x, lessThanOrEqualTo(volumeTarget(g, cap, 2, 1).max * 1.25 + 0.01), reason: '${p.id} hf$w $g'));
        }
      }
    });

    test('diz rehabilitasyonu aktivasyonları yalnız diz hassasiyetinde', () {
      const regular = JourneyUser(goals: [Goal.buildMuscle], experience: Experience.regular, activeDays: 3, minutes: 45, daysPerWeek: 4, equipment: {Equipment.dumbbell});
      for (var i = 0; i < 12; i++) {
        final s = eng.session(regular, JourneyHistory.empty, i, now: start);
        for (final it in s.built.items) {
          expect(rehabFamilies.contains(it.exercise.family), isFalse, reason: '#$i ${it.exercise.id}');
        }
      }
      const fresh = JourneyUser(goals: [Goal.loseWeight], experience: Experience.newcomer, minutes: 30, daysPerWeek: 4, equipment: {Equipment.mat});
      for (var i = 0; i < 12; i++) {
        final s = eng.session(fresh, JourneyHistory.empty, i, now: start);
        for (final it in s.built.items) {
          expect(rehabFamilies.contains(it.exercise.family), isFalse, reason: 'yeni #$i ${it.exercise.id}');
        }
      }
    });
  });

  group('alternatif kalitesi', () {
    const u = JourneyUser(goals: [Goal.posture], experience: Experience.newcomer, minutes: 20, daysPerWeek: 3);
    test('ısınma alternatifi aynı tip ve aynı bölgeden; ilgisiz bölge yok', () {
      for (var i = 0; i < 6; i++) {
        final s = eng.session(u, JourneyHistory.empty, i, now: start);
        for (final it in s.built.block(BlockKind.warmup)) {
          for (final o in eng.alternatives(u, JourneyHistory.empty, s, i, it.exercise.id, now: start)) {
            expect(o.exercise.pattern, it.exercise.pattern, reason: '${it.exercise.id} → ${o.exercise.id}');
            expect(o.exercise.areas.any(it.exercise.areas.contains), isTrue, reason: '${it.exercise.id} → ${o.exercise.id}');
          }
        }
      }
    });

    test('ana bölüm alternatifleri ortak kas ya da aynı çok eklemli kalıp (baldır yerine biceps yok)', () {
      const m = JourneyUser(goals: [Goal.buildMuscle], experience: Experience.regular, activeDays: 3, minutes: 20, daysPerWeek: 4, equipment: {Equipment.dumbbell, Equipment.mat});
      for (var i = 0; i < 8; i++) {
        final s = eng.session(m, JourneyHistory.empty, i, now: start);
        for (final it in s.built.block(BlockKind.main)) {
          final pg = primaryGroups(it.exercise);
          for (final o in eng.alternatives(m, JourneyHistory.empty, s, i, it.exercise.id, now: start)) {
            final shared = primaryGroups(o.exercise).intersection(pg).isNotEmpty;
            final sameCompound = o.exercise.pattern == it.exercise.pattern && compoundPatterns.contains(o.exercise.pattern);
            expect(shared || sameCompound || o.exercise.family == it.exercise.family, isTrue, reason: '${it.exercise.id} → ${o.exercise.id}');
          }
        }
      }
    });

    test('çene içe çekme yerine ayak bileği önerilmez (ağrı sonrası da)', () {
      for (var i = 0; i < 12; i++) {
        final s = eng.session(u, JourneyHistory.empty, i, now: start);
        if (!s.built.items.any((it) => it.exercise.id == 'chin_tuck')) continue;
        for (final after in [false, true]) {
          final ids = eng.alternatives(u, JourneyHistory.empty, s, i, 'chin_tuck', now: start, afterDiscomfort: after).map((o) => o.exercise.id);
          expect(ids, isNot(contains('ankle_circles')));
        }
      }
    });
  });
}
