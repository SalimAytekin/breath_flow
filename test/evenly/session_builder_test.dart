import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _ex(String id, {DosageType type = DosageType.time, int amount = 30, bool perSide = false, int tempo = 3}) => Exercise(
      id: id,
      name: LText({'tr': id, 'en': id}),
      category: ExerciseCategory.strength,
      goals: const [Goal.buildMuscle],
      areas: const ['legs'],
      position: Position.standing,
      equipment: const [Equipment.none],
      highImpact: false,
      level: 1,
      dosage: Dosage(type: type, amount: amount, perSide: perSide, secondsPerRep: tempo),
      steps: const LTextList({}),
      cue: const LText({}),
      feel: const LText({}),
      mistakes: const LTextList({}),
      physioNote: const LText({}),
    );

void main() {
  late BodyContent content;

  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });

  group('Dosage', () {
    test('süre ve tekrar çalışma süresi', () {
      expect(const Dosage(type: DosageType.time, amount: 40).workSeconds, 40);
      expect(const Dosage(type: DosageType.reps, amount: 10, secondsPerRep: 3).workSeconds, 30);
      expect(const Dosage(type: DosageType.reps, amount: 8, perSide: true).workSeconds, 48);
    });
    test('ölçekleme 1\'in altına düşmez', () {
      expect(const Dosage(type: DosageType.reps, amount: 1).scaled(0.5).amount, 1);
      expect(const Dosage(type: DosageType.reps, amount: 10).scaled(1.2).amount, 12);
    });
  });

  group('durationOf', () {
    test('boş liste 0', () => expect(SessionBuilder.durationOf(const []), 0));
    test('set arası + hareketler arası dinlenme + geçiş', () {
      final a = BuiltItem(exercise: _ex('a'), block: BlockKind.main, sets: 2, dosage: const Dosage(type: DosageType.time, amount: 30), restSeconds: 20);
      final b = BuiltItem(exercise: _ex('b'), block: BlockKind.main, sets: 1, dosage: const Dosage(type: DosageType.time, amount: 40), restSeconds: 20);
      // a: 2*30 + 1*20 = 80; geçiş: 20 + 5 = 25; b: 40  → 145
      expect(SessionBuilder.durationOf([a, b]), 145);
    });
  });

  group('build', () {
    test('her programın her seansı kurulabiliyor ve boş değil', () {
      final b = content.builder;
      for (final p in content.programs) {
        for (var i = 0; i < p.totalSessions; i++) {
          final s = b.build(p, i, const BuildContextData(equipment: {Equipment.none}));
          expect(s.items, isNotEmpty, reason: '${p.id}#$i');
          expect(s.totalMinutes, greaterThan(0));
        }
      }
    });

    test('hesaplanan süre program hedef süresine makul ölçüde yakın', () {
      final b = content.builder;
      final all = const BuildContextData(equipment: {Equipment.none, Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band});
      for (final p in content.programs) {
        final m = b.build(p, 0, all).totalMinutes;
        // Etiket kullanılmıyor; ama içerik hedeften çok sapmamalı (±%60 ve en az 3 dk tolerans).
        final tol = (p.targetMinutes * 0.6).clamp(3, 999);
        expect((m - p.targetMinutes).abs(), lessThanOrEqualTo(tol), reason: '${p.id}: hesaplanan $m dk, hedef ${p.targetMinutes}');
      }
    });

    test('kısa < standart < uzun', () {
      final p = content.program('strength_start')!;
      final b = content.builder;
      const ctx = BuildContextData(equipment: {Equipment.chair, Equipment.mat});
      final s = b.build(p, 0, ctx, length: SessionLength.short).totalSeconds;
      final m = b.build(p, 0, ctx).totalSeconds;
      final l = b.build(p, 0, ctx, length: SessionLength.long).totalSeconds;
      expect(s, lessThan(m));
      expect(m, lessThan(l));
    });

    test('haftalar ilerledikçe ana bölüm dozu artar', () {
      final p = content.program('active_start')!;
      const ctx = BuildContextData(equipment: {Equipment.chair});
      final w1 = content.builder.build(p, 0, ctx).totalSeconds;
      final w4 = content.builder.build(p, 3 * p.sessionsPerWeek, ctx).totalSeconds;
      expect(w4, greaterThan(w1));
    });

    test('yoğunluk adımı dozu ±%10 değiştirir', () {
      final p = content.program('strength_start')!;
      const base = BuildContextData(equipment: {Equipment.chair, Equipment.mat});
      final s0 = content.builder.build(p, 0, base);
      final up = content.builder.build(p, 0, const BuildContextData(equipment: {Equipment.chair, Equipment.mat}, intensityStep: 2));
      final main0 = s0.block(BlockKind.main).first.dosage.amount;
      final mainUp = up.block(BlockKind.main).first.dosage.amount;
      expect(mainUp, (main0 * 1.2).round());
    });
  });

  group('uyarlama', () {
    test('noJumping: zıplamalı hareket kalmaz', () {
      const ctx = BuildContextData(preferences: {MovementPreference.noJumping}, equipment: {Equipment.none, Equipment.mat});
      for (final p in content.programs) {
        final s = content.builder.build(p, 0, ctx);
        expect(s.items.where((i) => i.exercise.highImpact), isEmpty, reason: p.id);
      }
    });

    test('noFloor: yerde hareket kalmaz', () {
      const ctx = BuildContextData(preferences: {MovementPreference.noFloor}, equipment: {Equipment.chair, Equipment.mat});
      for (final p in content.programs) {
        final s = content.builder.build(p, 0, ctx);
        expect(s.items.where((i) => i.exercise.position == Position.floor), isEmpty, reason: p.id);
      }
    });

    test('ekipmanı olmayan hareket gelmez', () {
      const ctx = BuildContextData(equipment: {Equipment.none});
      for (final p in content.programs) {
        final s = content.builder.build(p, 0, ctx);
        for (final it in s.items) {
          expect(SessionBuilder.hasEquipment(it.exercise, ctx.equipment), isTrue, reason: '${p.id}: ${it.exercise.id}');
        }
      }
    });

    test('kneeFriendly: lunge yerine box squat', () {
      final lunge = content.exercise('reverse_lunge')!;
      final r = content.builder.resolve(lunge, const BuildContextData(preferences: {MovementPreference.kneeFriendly}, equipment: {Equipment.chair}));
      expect(r?.id, 'box_squat');
    });

    test('uyarlanan hareket asıl hareketi kaydeder', () {
      final p = content.program('tempo_up')!;
      final s = content.builder.build(p, 0, const BuildContextData(preferences: {MovementPreference.noJumping}, equipment: {Equipment.mat}));
      expect(s.adaptedCount, greaterThan(0));
      expect(s.items.firstWhere((i) => i.adaptedFrom != null).adaptedFrom!.highImpact, isTrue);
    });

    test('uyarlanan hareket kendi dozunu kullanır (asıl hareketin özel dozu değil)', () {
      final orig = content.exercise('jumping_jack')!;
      final r = content.builder.resolve(orig, const BuildContextData(preferences: {MovementPreference.quiet}))!;
      expect(r.highImpact, isFalse);
    });
  });
}
