// Yeni üç hareket: Dar Tutuş Şınav, Hamstring Walkout, Side Plank. Kütüphanede
// yazılı; görselleri gelene kadar kimseye gösterilmez, onayları bekler.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/library_search.dart';
import 'package:breathe_flow/features/coach/application/coach_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ids = ['close_grip_push_up', 'hamstring_walkout', 'side_plank_straight'];
  final source = File('assets/content/body/exercises.json').readAsStringSync();
  final raw = {for (final j in (jsonDecode(source) as List).cast<Map<String, dynamic>>()) j['id'] as String: j};
  final content = () {
    final p = BodyContent.parseContent(source, File('assets/content/body/programs.json').readAsStringSync());
    return BodyContent.fromData(p.$1, p.$2);
  }();
  Exercise ex(String id) => content.exercise(id)!;
  bool pictured(String id) => File('assets/evenly/exercises/$id.webp').existsSync();

  test('görseli olmayan hareket kullanıcıya açık değil', () {
    expect(content.exercises.values.where((e) => e.hidden).map((e) => e.id), ids);
    for (final e in content.exerciseList) {
      expect(pictured(e.id), isTrue, reason: '${e.id}: listede ama görseli yok');
    }
    // Görselleri 30 Aralık 2026'da geldi; kütüphanede açılmaları ayrı bir içerik kararıdır.
    for (final id in ids) {
      expect(pictured(id), isTrue, reason: id);
    }
  });

  test('listede, aramada, kategoride, kamerada, bağlantılarda ve programlarda yok', () {
    for (final id in ids) {
      final e = ex(id);
      expect((e.reviewed, e.manualOnly, e.camera.status), (false, true, CameraStatus.none), reason: id);
      expect(coachSupportOf(e), CoachSupport.none, reason: id);
      expect(content.exerciseList.map((x) => x.id), isNot(contains(id)));
      expect(content.byCategory(e.category).map((x) => x.id), isNot(contains(id)));
      expect(content.withCamera().map((x) => x.id), isNot(contains(id)));
      for (final lang in ['tr', 'en', 'de', 'es']) {
        expect(searchLibrary(content.exerciseList, const LibraryFilter(), e.name.of(lang), lang).map((x) => x.id), isNot(contains(id)));
      }
      for (final x in content.exercises.values) {
        expect([x.easier, x.harder, ...x.adaptations.values], isNot(contains(id)), reason: '${x.id} → $id');
      }
      for (final p in content.programs) {
        for (final s in p.sessions) {
          expect([...s.warmup, ...s.main, ...s.cooldown].map((i) => i.exerciseId), isNot(contains(id)), reason: p.id);
        }
      }
    }
  });

  test('ad, seviye, başlangıç ve çalışma aralığı', () {
    (String, int, int, List<int>, bool) card(String id) {
      final e = ex(id);
      return (e.name.of('tr'), e.level, e.dosage.amount, (raw[id]!['dosage']['range'] as List).cast<int>(), e.dosage.perSide);
    }

    final a = card(ids[0]), b = card(ids[1]), c = card(ids[2]);
    expect((a.$1, a.$2, a.$3, a.$5), ('Dar Tutuş Şınav', 2, 8, false));
    expect(a.$4, [6, 12]);
    expect((b.$1, b.$2, b.$3, b.$5), ('Hamstring Walkout', 2, 4, false));
    expect(b.$4, [4, 8]);
    expect((c.$1, c.$2, c.$3, c.$5), ('Side Plank', 2, 15, true));
    expect(c.$4, [15, 40]);
    expect(ex(ids[2]).dosage.type, DosageType.time);
  });

  test('Side Plank yana eğilmeye direnç; karın çalışması olarak sayılır', () {
    expect(ex('side_plank_straight').pattern, MovementPattern.coreAntiLat);
    expect(setShare(ex('side_plank_straight'))['core'], 1);
  });

  test('Hamstring Walkout bel hassasiyetinde otomatik gelmez', () {
    expect(ex('hamstring_walkout').back, Suitability.avoid);
  });

  test('kolay sürümü ve yerine gelen hareket açık, seviyesi daha yüksek değil', () {
    final open = {for (final e in content.exerciseList) e.id};
    for (final id in ids) {
      final e = ex(id);
      expect(open, containsAll([e.easier, ...e.adaptations.values]), reason: id);
      expect(ex(e.easier!).level, lessThanOrEqualTo(e.level), reason: id);
      final known = {for (final x in content.exerciseList) ...x.primaryMuscles, for (final x in content.exerciseList) ...x.secondaryMuscles};
      expect(known, containsAll([...e.primaryMuscles, ...e.secondaryMuscles]), reason: id);
      expect(content.exerciseList.map((x) => x.family), contains(e.family), reason: id);
    }
  });

  test('metinler dört dilde, aynı sayıda ve ipucu 42 harfi aşmıyor', () {
    const langs = {'tr', 'en', 'de', 'es'};
    for (final id in ids) {
      final j = raw[id]!;
      for (final k in ['name', 'cue', 'feel', 'physioNote', 'steps', 'mistakes']) {
        expect((j[k] as Map).keys.toSet(), langs, reason: '$id $k');
      }
      for (final k in ['steps', 'mistakes']) {
        expect({for (final l in langs) (j[k][l] as List).length}, hasLength(1), reason: '$id $k');
      }
      expect((j['steps']['tr'] as List).length, greaterThanOrEqualTo(3), reason: id);
      for (final l in langs) {
        expect((j['cue'][l] as String).length, inInclusiveRange(5, 42), reason: '$id $l');
      }
    }
  });
}
