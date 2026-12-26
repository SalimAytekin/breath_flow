import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey.dart';
import 'package:breathe_flow/features/body/domain/journey_session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hedef Yolculuğu: süre, fazlar, haftalık plan ve kalıp yuvalı seans üretimi.
void main() {
  late BodyContent content;
  late JourneySessionBuilder gen;

  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
    gen = JourneySessionBuilder(content.exercises);
  });

  group('süre ve fazlar', () {
    test('90 → 80 kg: haftada 0,5 kg, 20 hafta; Temel 4 · Gelişim 8 · Güçlenme 8 · Sürdürme', () {
      final p = JourneyPlanner.create(
          goals: const [Goal.loseWeight, Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3, weightKg: 90, targetWeightKg: 80);
      expect(p.weight!.weeklyRate, 0.5);
      expect(p.weight!.expectedWeeks, 20);
      expect(p.weight!.minWeeks, lessThan(20));
      expect(p.weight!.maxWeeks, greaterThan(20));
      expect(p.totalWeeks, 20);
      expect([for (final s in p.phases) (s.phase, s.startWeek, s.weeks)], [
        (JourneyPhase.foundation, 0, 4),
        (JourneyPhase.development, 4, 8),
        (JourneyPhase.strength, 12, 8),
        (JourneyPhase.maintenance, 20, 0),
      ]);
      expect(p.phaseAt(25).phase, JourneyPhase.maintenance);
    });

    test('hız vücut ağırlığının %1ini geçmez; süre 8–26 hafta arasında', () {
      expect(JourneyPlanner.weightTimeline(45, 40)!.weeklyRate, closeTo(0.45, 1e-9));
      expect(JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.newcomer, daysPerWeek: 3, weightKg: 70, targetWeightKg: 68).totalWeeks, 8);
      expect(JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.newcomer, daysPerWeek: 3, weightKg: 120, targetWeightKg: 80).totalWeeks, 26);
      expect(JourneyPlanner.weightTimeline(70, 72), isNull);
      expect(JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.newcomer, daysPerWeek: 3).totalWeeks, 16);
    });

    test('hedefe göre süre; düzenli spor yapanda Temel 2 hafta', () {
      int total(Goal g, [Experience e = Experience.newcomer]) =>
          JourneyPlanner.create(goals: [g], experience: e, daysPerWeek: 3).totalWeeks;
      expect(total(Goal.buildMuscle), 16);
      expect(total(Goal.conditioning), 12);
      expect(total(Goal.posture), 8);
      expect(total(Goal.flexibility), 8);
      expect(total(Goal.balance), 8);
      final r = JourneyPlanner.create(goals: const [Goal.buildMuscle], experience: Experience.regular, daysPerWeek: 3);
      expect(r.phases.first.weeks, 2);
      final posture = JourneyPlanner.create(goals: const [Goal.posture], experience: Experience.newcomer, daysPerWeek: 3);
      expect(posture.phases.map((p) => p.phase), isNot(contains(JourneyPhase.strength)));
    });

    test('toparlanma her 4. hafta, kontrol testi 0, 4, 8…; sürdürmede toparlanma yok', () {
      final p = JourneyPlanner.create(goals: const [Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3);
      expect([for (var w = 0; w < 16; w++) if (p.isRecoveryWeek(w)) w], [3, 7, 11, 15]);
      expect([for (var w = 0; w < 20; w++) if (p.isCheckpointWeek(w)) w], [0, 4, 8, 12, 16]);
      expect(p.isRecoveryWeek(19), isFalse);
    });

    test('kas geliştirme ikinci hedef olsa da en az 12 hafta ve Güç fazı', () {
      final p = JourneyPlanner.create(
          goals: const [Goal.loseWeight, Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3, weightKg: 83, targetWeightKg: 79);
      expect(p.weight!.expectedWeeks, lessThan(JourneyPlanner.minMuscleWeeks));
      expect(p.totalWeeks, JourneyPlanner.minMuscleWeeks);
      expect(p.phases.map((s) => s.phase), contains(JourneyPhase.strength));
      // Kas hedefi yoksa kısa kilo planı kısa kalır.
      final lose = JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.newcomer, daysPerWeek: 3, weightKg: 83, targetWeightKg: 79);
      expect(lose.totalWeeks, JourneyPlanner.minLossWeeks);
    });

    test('haftalık plan seçilen gün sayısı kadar', () {
      for (final g in Goal.values) {
        for (var d = 2; d <= 6; d++) {
          expect(JourneyPlanner.weekFor(g, d).length, d, reason: '$g $d');
        }
      }
    });
  });

  group('seans üretimi', () {
    const none = BuildContextData(equipment: {Equipment.none});
    const all = BuildContextData(equipment: {Equipment.none, Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell});

    test('her hedef × gün × süre × hafta: en az 2 ana hareket, süreye sığar', () {
      for (final g in Goal.values) {
        for (final days in const [2, 3, 4, 6]) {
          for (final exp in Experience.values) {
            final plan = JourneyPlanner.create(goals: [g], experience: exp, daysPerWeek: days);
            for (final minutes in const [5, 10, 20, 30]) {
              for (final week in const [0, 3, 5, 13, 30]) {
                for (var day = 0; day < days; day++) {
                  for (final ctx in const [none, all]) {
                    final s = gen.build(plan, week, day, ctx, minutes: minutes);
                    final why = '$g $exp d$days ${minutes}dk w$week gün$day';
                    expect(s.block(BlockKind.main).length, greaterThanOrEqualTo(2), reason: why);
                    final cap = minutes * 60 * 1.1;
                    // 5 dk'da en az 2 hareket kuralı sınırı biraz aşabilir.
                    expect(s.totalSeconds, lessThanOrEqualTo(minutes <= 5 ? cap + 120 : cap), reason: '$why: ${s.totalSeconds}s');
                    expect(s.items.map((i) => i.exercise.id).toSet().length, s.items.length, reason: '$why: tekrar eden hareket');
                  }
                }
              }
            }
          }
        }
      }
    });

    test('kaldırılan ve yalnız elle eklenen hareketler yolculuğa girmez', () {
      final manual = content.exercises.values.where((e) => e.manualOnly).map((e) => e.id).toSet();
      expect(manual, containsAll(['barbell_floor_press', 'chair_dip']));
      for (final g in Goal.values) {
        for (final exp in Experience.values) {
          final plan = JourneyPlanner.create(goals: [g], experience: exp, daysPerWeek: 4);
          for (final week in const [0, 4, 8, 12, 16, 20]) {
            for (var day = 0; day < 4; day++) {
              for (final i in gen.build(plan, week, day, all, minutes: 30).items) {
                expect(manual.contains(i.exercise.id), isFalse, reason: '$g $exp w$week');
              }
            }
          }
        }
      }
      for (final p in content.plans) {
        for (final s in p.sessions) {
          for (final i in [...s.warmup, ...s.main, ...s.cooldown]) {
            expect(manual.contains(i.exerciseId), isFalse, reason: p.id);
          }
        }
      }
    });

    test('dambılı ya da halteri olan kas geliştirmede onlarla çalışır', () {
      for (final gear in const [Equipment.dumbbell, Equipment.barbell]) {
        final ctx = BuildContextData(equipment: {Equipment.none, gear});
        final plan = JourneyPlanner.create(goals: [Goal.buildMuscle], experience: Experience.regular, daysPerWeek: 3);
        final ids = <String>{};
        for (final week in const [2, 6, 10, 14, 18]) {
          for (var day = 0; day < 3; day++) {
            ids.addAll(gen.build(plan, week, day, ctx, minutes: 30).items.where((i) => i.exercise.equipment.contains(gear)).map((i) => i.exercise.id));
          }
        }
        expect(ids.length, greaterThanOrEqualTo(3), reason: '$gear: $ids');
      }
    });

    test('yalnız "ekipman yok": mat, sandalye, dambıl, bant gerektiren hareket gelmez', () {
      for (final g in Goal.values) {
        final plan = JourneyPlanner.create(goals: [g], experience: Experience.regular, daysPerWeek: 4);
        for (final week in const [0, 6, 14]) {
          for (var day = 0; day < 4; day++) {
            for (final i in gen.build(plan, week, day, none, minutes: 30).items) {
              expect(SessionBuilder.hasEquipment(i.exercise, {Equipment.none}), isTrue, reason: '$g w$week ${i.exercise.id}');
            }
          }
        }
      }
    });

    test('"zıplama olmasın": zıplamalı hareket gelmez', () {
      const ctx = BuildContextData(equipment: {Equipment.none, Equipment.mat}, preferences: {MovementPreference.noJumping});
      final plan = JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.regular, daysPerWeek: 4);
      for (final week in const [0, 8, 16]) {
        for (var day = 0; day < 4; day++) {
          expect(gen.build(plan, week, day, ctx, minutes: 30).items.where((i) => i.exercise.highImpact), isEmpty);
        }
      }
    });

    test('Temel fazda yeni başlayana seviye 1; Güçlenmede zorlaşır', () {
      final plan = JourneyPlanner.create(goals: const [Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3);
      for (var day = 0; day < 3; day++) {
        final s = gen.build(plan, 0, day, all, minutes: 30);
        expect(s.items.every((i) => i.exercise.level == 1), isTrue, reason: s.items.map((i) => '${i.exercise.id}:${i.exercise.level}').join(' '));
      }
      double avg(int week) {
        final lv = [for (var d = 0; d < 3; d++) ...gen.build(plan, week, d, all, minutes: 30).block(BlockKind.main).map((i) => i.exercise.level)];
        return lv.reduce((a, b) => a + b) / lv.length;
      }
      expect(avg(12), greaterThan(avg(0)));
    });

    test('10 dk seçen yeni başlayanın Temel seansı süreye yakın (ısınma/soğuma geri gelir)', () {
      final plan = JourneyPlanner.create(goals: const [Goal.loseWeight, Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3);
      for (var w = 0; w < 4; w++) {
        if (plan.isRecoveryWeek(w)) continue; // toparlanma haftası bilerek kısa
        for (var d = 0; d < 3; d++) {
          final s = gen.build(plan, w, d, none, minutes: 10);
          expect(s.totalSeconds, greaterThanOrEqualTo(10 * 60 * 0.7), reason: 'w$w d$d: ${s.totalSeconds}s');
        }
      }
    });

    test('30 ve 45 dk seçen gerçekten uzun seans alır; toparlanma haftası ~%70', () {
      for (final g in const [Goal.buildMuscle, Goal.posture, Goal.loseWeight]) {
        final plan = JourneyPlanner.create(goals: [g], experience: Experience.newcomer, daysPerWeek: 4);
        for (final minutes in const [30, 45]) {
          for (final week in const [5, 13]) {
            for (var d = 0; d < 4; d++) {
              final s = gen.build(plan, week, d, none, minutes: minutes);
              expect(s.totalSeconds, greaterThanOrEqualTo(minutes * 60 * 0.7), reason: '$g ${minutes}dk w$week d$d: ${s.totalSeconds}s');
            }
          }
          for (var d = 0; d < 4; d++) {
            final r = gen.build(plan, 7, d, none, minutes: minutes); // 7. hafta toparlanma
            expect(plan.isRecoveryWeek(7), isTrue);
            expect(r.totalSeconds, greaterThanOrEqualTo(minutes * 60 * 0.4), reason: '$g toparlanma ${minutes}dk d$d: ${r.totalSeconds}s');
            expect(r.totalSeconds, lessThanOrEqualTo(minutes * 60 * 0.8), reason: '$g toparlanma ${minutes}dk d$d: ${r.totalSeconds}s');
          }
        }
      }
    });

    test('Temel fazda 2 set ve yeni başlayana zıplama yok, süre uzun seçilse bile', () {
      final plan = JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.newcomer, daysPerWeek: 3);
      for (var w = 0; w < 4; w++) {
        for (var d = 0; d < 3; d++) {
          final s = gen.build(plan, w, d, all, minutes: 30);
          expect(s.block(BlockKind.main).every((i) => i.sets <= 2), isTrue, reason: 'w$w d$d');
          expect(s.items.where((i) => i.exercise.highImpact), isEmpty, reason: 'w$w d$d');
        }
      }
    });

    test('hareketler iki haftada bir döner; aynı yuva aynı hafta içinde aynıdır', () {
      final plan = JourneyPlanner.create(goals: const [Goal.loseWeight, Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3);
      List<String> ids(int w) => gen.build(plan, w, 0, all, minutes: 30).block(BlockKind.main).map((i) => i.exercise.id).toList();
      expect(ids(0), ids(1));
      expect(ids(2), isNot(ids(0)));
    });

    test('toparlanma haftasında hacim düşer; Gelişimde Temel\'den fazladır', () {
      final plan = JourneyPlanner.create(goals: const [Goal.buildMuscle], experience: Experience.newcomer, daysPerWeek: 3);
      int work(int w) => gen.build(plan, w, 0, all, minutes: 30).block(BlockKind.main).fold(0, (s, i) => s + i.sets * i.dosage.workSeconds);
      expect(work(3), lessThan(work(2)));
      expect(work(5), greaterThan(work(1)));
    });

    test('seans başlığı gün odağının adı, program kimliği "journey"', () {
      final plan = JourneyPlanner.create(goals: const [Goal.posture], experience: Experience.newcomer, daysPerWeek: 3);
      final s = gen.build(plan, 0, 0, all, minutes: 20);
      expect(s.title.of('tr'), 'Sırt ve kürek kemiği');
      expect(s.programId, 'journey');
      expect(s.sessionIndex, 0);
      expect(gen.build(plan, 2, 1, all, minutes: 20).sessionIndex, 7);
    });
  });
  group('V1 düzeltmeleri (V2 planı A1)', () {
    final plan = JourneyPlanner.create(goals: const [Goal.loseWeight], experience: Experience.newcomer, daysPerWeek: 3);
    List<String> ids(BuiltSession s) => s.block(BlockKind.main).map((i) => i.exercise.id).toList();
    int volume(BuiltSession s) => s.block(BlockKind.main).fold(0, (a, i) => a + i.sets * i.dosage.amount);

    test('D1: kolay/zor geri bildirimi hareketleri değiştirmez, doz monotondur', () {
      for (final minutes in const [10, 20, 45]) {
        BuiltSession at(int step) => gen.build(plan, 1, 0, BuildContextData(equipment: const {Equipment.none}, intensityStep: step), minutes: minutes);
        final base = at(0);
        for (final step in const [-2, -1, 1, 2]) {
          expect(ids(at(step)), ids(base), reason: '$minutes dk, adım $step');
        }
        expect(volume(at(-2)), lessThanOrEqualTo(volume(at(-1))));
        expect(volume(at(-1)), lessThanOrEqualTo(volume(base)));
        expect(volume(at(1)), greaterThanOrEqualTo(volume(base)));
        expect(volume(at(2)), greaterThanOrEqualTo(volume(at(1))));
      }
    });

    test('D2: mat zorunlu değil; ekipmansız kullanıcı zemin hareketlerini görür', () {
      final floor = content.exercises.values.where((e) => e.position == Position.floor && !e.manualOnly);
      for (final e in floor) {
        expect(e.equipment, isNot(contains(Equipment.mat)), reason: e.id);
        expect(e.recommended, contains(Equipment.mat), reason: e.id);
      }
      expect(SessionBuilder.hasEquipment(content.exercise('glute_bridge')!, const {Equipment.none}), isTrue);
      // yere inmek istemeyene yine gelmez
      expect(SessionBuilder.conflicts(content.exercise('glute_bridge')!, const BuildContextData(preferences: {MovementPreference.noFloor})), isTrue);
    });

    test('D7: ana blokta aynı aileden iki hareket yok; V2 hareketlerini V1 seçmez', () {
      for (var i = 0; i < 24; i++) {
        final s = gen.build(plan, i ~/ 3, i % 3, const BuildContextData(equipment: {Equipment.none, Equipment.dumbbell, Equipment.chair}), minutes: 45);
        final fams = s.block(BlockKind.main).map((x) => x.exercise.family).toList();
        expect(fams.toSet().length, fams.length, reason: 'seans $i: $fams');
        expect(s.items.where((x) => x.exercise.v2Only), isEmpty);
      }
    });
  });
}
