import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/exercise_aliases.dart';
import 'package:breathe_flow/features/body/domain/library_search.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Egzersiz içeriği denetimi: yalnız açıklama metinleri ve Türkçe ad değişti; kimlik,
/// doz, seviye, ilişki, kamera ve onay alanları aynı kaldı.
void main() {
  final raw = (jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
  const langs = ['tr', 'en', 'de', 'es'];
  const texts = {'steps', 'cue', 'feel', 'mistakes', 'physioNote'};
  final content = () {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    return BodyContent.fromData(p.$1, p.$2);
  }();
  List<String> find(String q, String lang) => searchLibrary(content.exerciseList, const LibraryFilter(), q, lang).map((e) => e.id).toList();

  test('metin dışındaki alanlar denetimden önceki hâliyle birebir aynı', () {
    final rest = [
      for (final e in raw)
        {
          for (final k in (e.keys.toList()..sort()))
            if (!texts.contains(k)) k: k == 'name' ? ({...e[k] as Map}..remove('tr')) : e[k],
        },
    ];
    expect(
      sha256.convert(utf8.encode(jsonEncode(rest))).toString(),
      '47d7f8f0f551b3fa0b43db6762b4362cac630ae2bf74ec9800ffb1684b72c7d4',
      reason: 'Kimlik, yabancı ad, doz, seviye ya da ilişki değişti. Bilerek değiştirdiysen özeti güncelle.',
    );
  });

  test('her dilde adım ve hata sayısı aynı, metinler dolu, ipucu kısa', () {
    for (final e in raw) {
      for (final k in ['steps', 'mistakes']) {
        expect({for (final l in langs) (e[k][l] as List).length}.length, 1, reason: '${e['id']} $k');
      }
      expect((e['steps']['tr'] as List).length, greaterThanOrEqualTo(3), reason: '${e['id']}');
      for (final l in langs) {
        expect((e['cue'][l] as String).length, inInclusiveRange(5, 42), reason: '${e['id']} $l');
        for (final s in [...e['steps'][l] as List, ...e['mistakes'][l] as List, e['feel'][l], e['cue'][l]]) {
          expect((s as String).trim(), s, reason: '${e['id']} $l');
          expect(s, isNotEmpty);
          expect(s.contains(RegExp(r'[|=]|  ')), isFalse, reason: '${e['id']} $l: $s');
        }
      }
    }
  });

  test('ek adların kimlikleri gerçek ve bütün hareketleri kapsıyor', () {
    expect(exerciseAliases.keys.toSet(), raw.map((e) => e['id']).toSet());
  });

  test('bugünkü ad, eski karşılık ve özgün ad aynı hareketi bulur', () {
    const queries = {
      'ölü böcek': 'dead_bug',
      'dead bug': 'dead_bug',
      'kuş köpek': 'bird_dog',
      'dağcı': 'mountain_climber',
      'mountain climber': 'mountain_climber',
      'kalça menteşesi': 'hip_hinge_drill',
      'hip hinge': 'hip_hinge_drill',
      'sabit lunge': 'split_squat',
      'wall sit': 'wall_sit',
      'yan plank': 'side_plank',
      'side plank': 'side_plank',
      'shoulder press': 'dumbbell_shoulder_press',
      'parmak ucuna yükselme': 'calf_raise',
      'tek ayak üzerinde denge': 'single_leg_stand',
      'lateral raise': 'dumbbell_lateral_raise',
    };
    queries.forEach((q, id) => expect(find(q, 'tr').first, id, reason: q));
    for (final e in content.exerciseList.where((e) => !e.isBreathing)) {
      for (final l in langs) {
        expect(find(e.name.of(l), l).first, e.id, reason: '${e.id} $l');
      }
      for (final a in exerciseAliases[e.id]!) {
        expect(find(a, 'tr'), contains(e.id), reason: a);
      }
    }
  });

  test('ek ad eşleşmesi görünen ad eşleşmesinin önüne geçmez', () {
    final squat = content.exercise('squat')!;
    expect(nameMatchRank(squat, 'tr', 'squat'), 0);
    expect(nameMatchRank(content.exercise('dead_bug')!, 'de', 'ölü böcek'), greaterThanOrEqualTo(4));
    expect(nameMatchRank(squat, 'tr', 'xyzxyz'), isNull);
  });
}
