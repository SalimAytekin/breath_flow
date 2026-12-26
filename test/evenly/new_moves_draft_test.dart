// Yeni üç hareketin taslağı (docs/review/YENI_HAREKETLER_TASLAK.json): içerik
// ölçülerine uyar, ama uygulamada, programlarda ve planda yoktur.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const langs = {'tr', 'en', 'de', 'es'};
  final raw = (jsonDecode(File('docs/review/YENI_HAREKETLER_TASLAK.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
  final content = () {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    return BodyContent.fromData(p.$1, p.$2);
  }();

  test('üç taslak, onaysız ve otomatik seçime kapalı', () {
    final drafts = [for (final j in raw) Exercise.fromJson(j)];
    expect(drafts.map((e) => e.id), ['close_grip_push_up', 'hamstring_walkout', 'side_plank_straight']);
    for (final e in drafts) {
      expect((e.reviewed, e.manualOnly, e.camera.status), (false, true, CameraStatus.none), reason: e.id);
      for (final id in [e.easier, ...e.adaptations.values]) {
        final x = content.exercise(id!);
        expect(x, isNotNull, reason: '${e.id} → $id');
        expect(x!.retired, isFalse, reason: '${e.id} → $id');
      }
      expect(content.exercise(e.easier!)!.level, lessThanOrEqualTo(e.level), reason: e.id);
      final known = {for (final x in content.exercises.values) ...x.primaryMuscles, for (final x in content.exercises.values) ...x.secondaryMuscles};
      expect(known, containsAll([...e.primaryMuscles, ...e.secondaryMuscles]), reason: e.id);
      expect(content.exercises.values.map((x) => x.family), contains(e.family), reason: e.id);
    }
  });

  test('taslaklar henüz uygulamada yok', () {
    for (final j in raw) {
      expect(content.exercise(j['id'] as String), isNull, reason: '${j['id']}');
    }
  });

  test('metinler dört dilde, aynı sayıda ve ipucu 42 harfi aşmıyor', () {
    for (final j in raw) {
      final id = j['id'];
      for (final k in ['name', 'cue', 'feel', 'physioNote', 'steps', 'mistakes']) {
        expect((j[k] as Map).keys.toSet(), langs, reason: '$id $k');
      }
      for (final k in ['steps', 'mistakes']) {
        expect({for (final l in langs) (j[k][l] as List).length}, hasLength(1), reason: '$id $k');
      }
      expect((j['steps']['tr'] as List).length, greaterThanOrEqualTo(3), reason: '$id');
      for (final l in langs) {
        expect((j['cue'][l] as String).length, inInclusiveRange(5, 42), reason: '$id $l');
      }
    }
  });
}
