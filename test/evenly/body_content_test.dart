import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/day_types.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:flutter_test/flutter_test.dart';

/// Body içerik JSON'unun yapısal doğrulaması. İçerik taslak olsa da hiçbir
/// referans kırık, hiçbir metin eksik olmamalı.
void main() {
  late List<Exercise> ex;
  late List<Program> pr;
  late Map<String, Exercise> byId;

  setUpAll(() {
    final parsed = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    ex = parsed.$1;
    pr = parsed.$2;
    byId = {for (final e in ex) e.id: e};
  });

  test('içerik sayıları korunuyor', () {
    // 121 + 13 V2 hareketi (docs/journey/V2_DECISIONS.md K-17, K-19) − birleşen tek kol çekişi.
    // + görseli beklenen üç (26 Aralık 2026) ve altı ekipmansız hareket (29 Aralık 2026).
    expect(ex.length, 142);
    expect(ex.where((e) => e.retired).length, 2, reason: 'kaldırılan');
    expect(ex.where((e) => e.hidden).length, 9, reason: 'görseli beklenen');
    expect(ex.where((e) => !e.retired && !e.hidden).length, 131, reason: 'kütüphanede görünen');
    expect(pr.length, 24);
    expect(byId.length, ex.length, reason: 'yinelenen hareket kimliği');
  });

  test('her hareketin kalıbı var; kuvvet kalıplarının hepsi ekipmansız temsil ediliyor', () {
    for (final e in ex) {
      expect(e.pattern, isNotNull, reason: e.id);
    }
    for (final p in [MovementPattern.squat, MovementPattern.lunge, MovementPattern.hinge, MovementPattern.pushH,
        MovementPattern.pullH, MovementPattern.coreAntiExt, MovementPattern.coreAntiRot]) {
      expect(ex.any((e) => e.pattern == p && e.level == 1 && e.equipment.every((q) => q == Equipment.none || q == Equipment.wall || q == Equipment.mat || q == Equipment.chair)), isTrue,
          reason: '$p için ekipmansız başlangıç hareketi yok');
    }
  });

  test('her hareket TR ve EN metinlere sahip', () {
    for (final e in ex) {
      for (final lang in ['tr', 'en']) {
        expect(e.name.values[lang], isNotEmpty, reason: '${e.id} name.$lang');
        expect(e.steps.values[lang], isNotNull, reason: '${e.id} steps.$lang');
        expect(e.steps.values[lang]!.length, greaterThanOrEqualTo(2), reason: '${e.id} steps.$lang');
        expect(e.cue.values[lang], isNotEmpty, reason: '${e.id} cue.$lang');
        expect(e.mistakes.values[lang], isNotEmpty, reason: '${e.id} mistakes.$lang');
      }
      expect(e.steps.values['tr']!.length, e.steps.values['en']!.length, reason: '${e.id} adım sayısı dillerde farklı');
      expect(e.goals, isNotEmpty, reason: '${e.id} hedef yok');
      expect(e.dosage.amount, greaterThan(0), reason: e.id);
      expect(e.level, inInclusiveRange(1, 3), reason: e.id);
    }
  });

  test('kolay/zor ve uyarlama referansları geçerli, döngü yok', () {
    for (final e in ex) {
      if (e.easier != null) expect(byId.containsKey(e.easier), isTrue, reason: '${e.id}.easier');
      if (e.harder != null) expect(byId.containsKey(e.harder), isTrue, reason: '${e.id}.harder');
      for (final a in e.adaptations.values) {
        expect(byId.containsKey(a), isTrue, reason: '${e.id} adaptation $a');
        expect(a, isNot(e.id));
      }
      // easier zinciri sonsuz döngüye girmemeli
      final seen = <String>{e.id};
      var cur = e.easier;
      while (cur != null) {
        expect(seen.add(cur), isTrue, reason: 'easier döngüsü: ${e.id}');
        cur = byId[cur]!.easier;
      }
    }
  });

  test('zıplamalı hareketlerin zıplamasız bir kolay versiyonu var', () {
    for (final e in ex.where((e) => e.highImpact)) {
      expect(e.easier, isNotNull, reason: '${e.id} high impact ama easier yok');
    }
  });

  test('kamera durumları dürüst', () {
    final validated = ex.where((e) => e.camera.status == CameraStatus.validated);
    expect(validated, isEmpty, reason: 'gerçek cihaz doğrulaması yapılmadan validated olamaz');
    for (final e in ex.where((e) => e.camera.status == CameraStatus.beta || e.camera.status == CameraStatus.inDevelopment)) {
      expect(e.camera.analyzerKey, isNotNull, reason: '${e.id} beta ama analizör yok');
      expect(e.camera.platforms, isNotEmpty, reason: e.id);
      final spec = CoachSpecs.byAnalyzerKey(e.camera.analyzerKey);
      expect(spec, isNotNull, reason: '${e.id}: analizör anahtarının motor tanımı yok');
      expect(spec!.view.name, e.camera.view, reason: '${e.id}: içerikteki kamera açısı spec ile uyuşmuyor');
    }
  });

  test('fizyo ön inceleme: program seviyesini aşan veya seviye 1 programda yüksek etkili hareket yok', () {
    for (final p in pr) {
      for (final s in p.sessions) {
        for (final it in [...s.warmup, ...s.main, ...s.cooldown]) {
          final e = byId[it.exerciseId]!;
          expect(e.level, lessThanOrEqualTo(p.level), reason: '${p.id}/${s.id}: ${e.id} seviye ${e.level} > program ${p.level}');
          if (p.level == 1) expect(e.highImpact, isFalse, reason: '${p.id}: ${e.id} yüksek etkili');
        }
      }
    }
  });

  test('programlardaki her hareket kütüphanede var', () {
    for (final p in pr) {
      expect(p.sessions, isNotEmpty, reason: p.id);
      expect(p.name.values['tr'], isNotEmpty);
      expect(p.name.values['en'], isNotEmpty);
      for (final s in p.sessions) {
        for (final it in [...s.warmup, ...s.main, ...s.cooldown]) {
          expect(byId.containsKey(it.exerciseId), isTrue, reason: '${p.id}/${s.id}: ${it.exerciseId}');
        }
      }
      if (p.isPlan) {
        expect(p.weeks, greaterThan(0), reason: p.id);
        expect(p.weekFactors.length, greaterThanOrEqualTo(p.weeks), reason: p.id);
        for (var i = 1; i < p.weekFactors.length; i++) {
          expect(p.weekFactors[i], greaterThanOrEqualTo(p.weekFactors[i - 1]), reason: '${p.id} ilerleme azalıyor');
        }
      }
    }
  });

  test('her hedefin en az bir planı var', () {
    for (final g in Goal.values) {
      expect(pr.where((p) => p.isPlan && p.goals.contains(g)), isNotEmpty, reason: g.name);
    }
  });

  test('ücretsiz başlangıç sunan en az bir plan var', () {
    expect(pr.where((p) => p.isPlan && (!p.premium || p.freeWeeks > 0)), isNotEmpty);
  });

  test('premium programda ücretsiz kullanıcıya yalnız ilk seans açık', () {
    for (final p in pr) {
      expect(p.isSessionFree(doneSessions: 0), isTrue, reason: p.id);
      expect(p.isSessionFree(doneSessions: 1), !p.premium, reason: p.id);
    }
  });

  test('recommend hedefe uygun program döndürür', () {
    final content = BodyContent.fromData(ex, pr);
    for (final g in Goal.values) {
      final r = content.recommend(goals: [g], experience: Experience.newcomer, minutes: 10);
      expect(r, isNotNull);
      expect(r!.goals, contains(g), reason: g.name);
      expect(r.level, 1, reason: 'yeni başlayana ileri plan önerilmemeli (${g.name})');
    }
  });

  test('Dambılla Güç: üç gün, setler, dinlenme, süre ve kas dağılımı (K-51)', () {
    final content = BodyContent.fromData(ex, pr), p = content.program('dumbbell_strength')!;
    BuiltSession day(int i) => content.builder.build(p, i, const BuildContextData(equipment: {Equipment.dumbbell, Equipment.chair}));
    List<(String, int, int)> main(int i) => [for (final x in day(i).block(BlockKind.main)) (x.exercise.id, x.sets, x.restSeconds)];
    expect((p.weeks, p.sessionsPerWeek, p.level, p.premium), (6, 3, 2, true));
    expect(main(0), [('goblet_squat', 3, 90), ('dumbbell_floor_press', 3, 90), ('dumbbell_row', 3, 60), ('dumbbell_rdl', 2, 90), ('dead_bug', 2, 45)]);
    expect(main(1), [('dumbbell_rdl', 3, 90), ('dumbbell_shoulder_press', 3, 90), ('dumbbell_split_squat', 2, 60), ('dumbbell_biceps_curl', 3, 60), ('dumbbell_lying_triceps_extension', 3, 60)]);
    expect(main(2), [('dumbbell_floor_press', 3, 90), ('dumbbell_row', 3, 60), ('goblet_squat', 3, 90), ('dumbbell_reverse_fly', 2, 60), ('dumbbell_lateral_raise', 2, 60)]);
    for (var i = 0; i < 3; i++) {
      expect(day(i).totalMinutes, inInclusiveRange(27, 29), reason: 'gün $i');
      expect((day(i).adaptedCount, day(i).removedCount), (0, 0));
    }
    // Bant gerekmez; dambılı olmayana önerilmez.
    expect(content.gearFor(p), {Equipment.dumbbell});
    expect(content.gearOk(p, {Equipment.none}), isFalse);
    expect(volumeOf([for (var i = 0; i < 3; i++) for (final x in day(i).block(BlockKind.main)) (x.exercise, x.sets, Role.primary.name)]),
        {'quads': 8, 'glutes': 13, 'chest': 6, 'triceps': 7.5, 'shoulders': 8, 'back': 8, 'biceps': 6, 'hamstrings': 5, 'core': 2});
  });

  test('hareketin kendi dinlenmesi yoksa programınki geçerlidir', () {
    final builder = BodyContent.fromData(ex, pr).builder;
    for (final p in pr.where((p) => p.id != 'dumbbell_strength')) {
      for (var i = 0; i < p.sessions.length; i++) {
        final s = builder.build(p, i, BuildContextData(equipment: Equipment.values.toSet()));
        expect(s.block(BlockKind.main).where((x) => !x.exercise.isBreathing).every((x) => x.restSeconds == p.restSeconds), isTrue, reason: p.id);
      }
    }
  });

  test('ekipman: halter planı halter ister; ekipmanı olmayana ağırlık planı önerilmez', () {
    final content = BodyContent.fromData(ex, pr);
    final bb = content.program('barbell_basics')!;
    expect(content.gearFor(bb), {Equipment.barbell});
    expect(content.gearFor(content.program('dumbbell_strength')!), contains(Equipment.dumbbell));
    expect(content.gearOk(bb, {Equipment.none}), isFalse);
    expect(content.gearOk(bb, {Equipment.barbell}), isTrue);
    for (final exp in Experience.values) {
      final r = content.recommend(goals: [Goal.buildMuscle], experience: exp, minutes: 30, equipment: {Equipment.none});
      expect(content.gearFor(r!), isEmpty, reason: '${exp.name}: ${r.id}');
    }
    final withBar = content.recommend(goals: [Goal.buildMuscle], experience: Experience.regular, minutes: 30, equipment: {Equipment.barbell});
    expect(content.gearOk(withBar!, {Equipment.barbell}), isTrue);
  });
}
