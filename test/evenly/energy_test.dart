import 'dart:io';

import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/energy.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

/// Kalori tahmini: MET aralıkları, makul seans değerleri, kiloyla orantı.
void main() {
  late BodyContent content;

  setUpAll(() {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });

  const ctx = BuildContextData(equipment: {Equipment.none, Equipment.mat, Equipment.chair, Equipment.dumbbell, Equipment.band});

  test('her hareketin MET değeri 1,5–9 aralığında; nefes en düşük, zıplamalı kardiyo en yüksek', () {
    for (final e in content.exercises.values) {
      final m = EnergyEstimate.met(e);
      expect(m, inInclusiveRange(1.5, 9.0), reason: e.id);
      if (e.isBreathing) expect(m, 1.5, reason: e.id);
      if (e.category == ExerciseCategory.cardio && e.highImpact) expect(m, greaterThanOrEqualTo(7), reason: e.id);
    }
  });

  test('programların ilk seansı 70 kg için dakikada 1,5–8 kcal', () {
    for (final p in content.programs) {
      final s = content.builder.build(p, 0, ctx);
      if (s.items.isEmpty) continue;
      final perMin = EnergyEstimate.forItems(s.items) / (s.totalSeconds / 60);
      expect(perMin, inInclusiveRange(1.5, 8.0), reason: '${p.id}: ${perMin.toStringAsFixed(1)} kcal/dk');
    }
  });

  test('kilo iki katına çıkınca tahmin de iki katı; gerçekleşen tahmin plandan büyük değil', () {
    final p = content.programs.firstWhere((p) => p.isPlan);
    final s = content.builder.build(p, 0, ctx);
    final a = EnergyEstimate.forItems(s.items, basis: const EnergyBasis(kg: 60));
    final b = EnergyEstimate.forItems(s.items, basis: const EnergyBasis(kg: 120));
    expect(b / a, closeTo(2, 0.001));
    final performed = EnergyEstimate.forPerformed(s.items, seconds: s.totalSeconds ~/ 2, workSeconds: s.totalSeconds ~/ 4);
    expect(performed, lessThan(EnergyEstimate.forItems(s.items)));
  });

  test('boy/yaş/cinsiyet varsa Harris-Benedict: 35 yaş, 165 cm, 70 kg kadın ~1454 kcal/gün', () {
    const b = EnergyBasis(kg: 70, heightCm: 165, age: 35, sex: Sex.female);
    expect(b.rmrPerDay, closeTo(1454, 2));
    expect(b.kcalPerMetMinute, lessThan(const EnergyBasis(kg: 70).kcalPerMetMinute));
    const m = EnergyBasis(kg: 80, heightCm: 180, age: 30, sex: Sex.male);
    expect(m.rmrPerDay, closeTo(1853, 2));
    const u = EnergyBasis(kg: 70, heightCm: 170, age: 40, sex: Sex.unspecified);
    final f = const EnergyBasis(kg: 70, heightCm: 170, age: 40, sex: Sex.female).rmrPerDay!;
    final ml = const EnergyBasis(kg: 70, heightCm: 170, age: 40, sex: Sex.male).rmrPerDay!;
    expect(u.rmrPerDay, closeTo((f + ml) / 2, 0.001));
    expect(const EnergyBasis(kg: 70, heightCm: 170).hasRmr, isFalse);
  });

  test('ekran değeri 5e yuvarlanır', () {
    expect(EnergyEstimate.display(0), 0);
    expect(EnergyEstimate.display(1.2), 5);
    expect(EnergyEstimate.display(63), 65);
    expect(EnergyEstimate.display(61), 60);
  });

  test('seans kaydı kcal alanını saklar; eski kayıtta yok', () {
    final r = SessionRecord(at: DateTime(2026, 12, 7), title: 't', seconds: 600, exercises: 5, kcal: 65);
    expect(SessionRecord.fromJson(r.toJson()).kcal, 65);
    final old = SessionRecord(at: DateTime(2026, 12, 7), title: 't', seconds: 600, exercises: 5).toJson();
    expect(old.containsKey('kcal'), isFalse);
    expect(SessionRecord.fromJson(old).kcal, isNull);
  });
}
