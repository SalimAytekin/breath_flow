import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_options.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _ex(String id) => Exercise(
      id: id,
      name: LText({'tr': id, 'en': id}),
      category: ExerciseCategory.strength,
      goals: const [Goal.buildMuscle],
      areas: const ['legs'],
      position: Position.standing,
      equipment: const [Equipment.none],
      highImpact: false,
      level: 1,
      dosage: const Dosage(type: DosageType.time, amount: 30),
      steps: const LTextList({}),
      cue: const LText({}),
      feel: const LText({}),
      mistakes: const LTextList({}),
      physioNote: const LText({}),
    );

BuiltItem _it(String id, BlockKind b, {int sets = 1, int amount = 30}) =>
    BuiltItem(exercise: _ex(id), block: b, sets: sets, dosage: Dosage(type: DosageType.time, amount: amount), restSeconds: 20);

BuiltSession _s(List<BuiltItem> items) => BuiltSession(title: const LText({'tr': 't'}), items: items, removedCount: 0);

/// UX V2 · D3/D4.
void main() {
  group('D3 sayım dili', () {
    test('5 ana hareket, ısınma dahil 16 adım; tekrar eden hareket bir kez', () {
      final items = [
        for (var i = 0; i < 5; i++) _it('w$i', BlockKind.warmup),
        for (var i = 0; i < 5; i++) _it('m$i', BlockKind.main),
        _it('m0', BlockKind.main), // aynı ana hareket ikinci kez
        for (var i = 0; i < 5; i++) _it('c$i', BlockKind.cooldown),
      ];
      final c = sessionCounts(_s(items));
      expect(c.mainMoves, 5);
      expect(c.totalItems, 16);
      expect(c.uniqueMoves, 15);
      expect(c.hasExtras, isTrue);
    });

    test('yalnız ana bölüm varsa toplam ayrıca gösterilmez', () {
      final c = sessionCounts(_s([_it('a', BlockKind.main), _it('b', BlockKind.main)]));
      expect(c.hasExtras, isFalse);
    });
  });

  group('D4 uzunluk seçenekleri', () {
    test('aynı içerik ve dozdaki standart/uzun birleşir; seçim temsilciye gider', () {
      final a = _s([_it('a', BlockKind.main, sets: 2), _it('b', BlockKind.main, sets: 2)]);
      final short = _s([_it('a', BlockKind.main)]);
      final choices = distinctLengths({SessionLength.short: short, SessionLength.standard: a, SessionLength.long: _s(List.of(a.items))});
      expect(choices.length, 2);
      expect(choices[1].lengths, [SessionLength.standard, SessionLength.long]);
      expect(resolveLength(choices, SessionLength.long), SessionLength.standard);
      expect(resolveLength(choices, SessionLength.short), SessionLength.short);
    });

    test('düşük enerjide üç seçenek aynıysa tek seçenek kalır', () {
      final a = _s([_it('a', BlockKind.main)]);
      final choices = distinctLengths({for (final l in SessionLength.values) l: _s(List.of(a.items))});
      expect(choices.length, 1);
      expect(choices.single.lengths.length, 3);
    });

    test('aynı dakika, farklı set: fark açıklanır', () {
      // 1 set × 60 sn ve 2 set × 25 sn (+20 sn dinlenme) ikisi de 1 dk
      final s1 = _s([_it('a', BlockKind.main, sets: 1, amount: 60)]);
      final s2 = _s([_it('a', BlockKind.main, sets: 2, amount: 25)]);
      expect(s1.totalMinutes, s2.totalMinutes);
      final choices = distinctLengths({SessionLength.standard: s1, SessionLength.long: s2});
      expect(choices.length, 2);
      expect(choices[0].sameMinutesDiff, isNull);
      expect(choices[1].sameMinutesDiff, 'sets');
    });

    test('farklı dakikalarda fark notu yok', () {
      final s1 = _s([_it('a', BlockKind.main, amount: 30)]);
      final s2 = _s([_it('a', BlockKind.main, sets: 4, amount: 60)]);
      final choices = distinctLengths({SessionLength.standard: s1, SessionLength.long: s2});
      expect(choices.every((c) => c.sameMinutesDiff == null), isTrue);
    });
  });
}
