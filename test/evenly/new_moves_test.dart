// Henüz açılmamış hareketler: Dar Tutuş Şınav, Hamstring Walkout, Side Plank (görselleri hazır) ve
// aleti olmayanlar için yazılan altı hareket (görselleri bekleniyor). Kimseye gösterilmez.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/body_regions.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/volume.dart';
import 'package:breathe_flow/features/body/domain/library_search.dart';
import 'package:breathe_flow/features/body/domain/rep_style.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/make_session_data.dart';
import 'package:breathe_flow/features/coach/application/coach_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const three = ['close_grip_push_up', 'hamstring_walkout', 'side_plank_straight'];
  const six = ['towel_biceps_curl', 'backpack_curl', 'chair_pike_push_up', 'bottle_lateral_raise', 'backpack_press', 'single_leg_calf_raise'];
  const ids = [...three, ...six];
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
    // Üçünün görseli 30 Aralık 2026'da geldi; kütüphanede açılmaları ayrı bir içerik kararıdır.
    for (final id in three) {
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

  test('altı ekipmansız hareket: seviye, başlangıç, aralık, çalıştırdığı kas', () {
    (int, int, List<int>, bool, List<String>) card(String id) {
      final e = ex(id);
      return (e.level, e.dosage.amount, (raw[id]!['dosage']['range'] as List).cast<int>(), e.dosage.perSide, e.primaryMuscles);
    }

    final want = {
      'towel_biceps_curl': (1, 10, [8, 12], false, ['biceps']),
      'backpack_curl': (1, 12, [8, 15], false, ['biceps']),
      'chair_pike_push_up': (2, 8, [6, 12], false, ['front_delts']),
      'bottle_lateral_raise': (1, 15, [12, 20], false, ['side_delts']),
      'backpack_press': (2, 10, [8, 15], false, ['front_delts']),
      'single_leg_calf_raise': (2, 10, [8, 15], true, ['calves']),
    };
    expect(want.keys, six);
    want.forEach((id, w) {
      final c = card(id);
      expect((c.$1, c.$2, c.$4), (w.$1, w.$2, w.$4), reason: id);
      expect(c.$3, w.$3, reason: id);
      expect(c.$5, w.$5, reason: id);
    });
  });

  test('evdeki eşya hareketin yanında yazar; alet sayılmaz, vücut ağırlığı seçimine de girmez', () {
    for (final id in homeLoadMoves) {
      expect(ex(id).requires.isEmpty, isFalse, reason: id);
      expect(ex(id).equipment, [Equipment.none], reason: id);
      expect(SupportRules.known(ex(id)), isTrue, reason: id);
    }
    expect(SupportRules.supportOf(ex('towel_biceps_curl')), HomeSupport.towel);
    expect(towelMoves, contains('towel_biceps_curl'));
    // Baş üstüne itişte yavaş inen gövde değil çantadır.
    expect(slowPhaseOf(ex('backpack_press')), SlowPhase.lower);
    expect(slowPhaseOf(ex('chair_pike_push_up')), SlowPhase.down);
  });

  group('görselleri gelince', () {
    final opened = {
      for (final j in raw.values) j['id'] as String: Exercise.fromJson(six.contains(j['id']) ? ({...j}..remove('hidden')) : j),
    };
    final engine = V2JourneyEngine(opened), start = DateTime(2026, 1, 5);
    List<JourneySession> weeks(Set<Equipment> gear, int days, Experience e) {
      final u = JourneyUser(goals: const [Goal.buildMuscle], experience: e, activeDays: e == Experience.regular ? 3 : 0, minutes: 45, daysPerWeek: days, equipment: gear);
      return [
        for (var w = 0; w < 8; w++)
          for (var i = 0; i < days; i++) engine.session(u, JourneyHistory(startedAt: start), w * days + i, now: start.add(Duration(days: w * 7 + i * 2))),
      ];
    }

    Set<String> used(List<JourneySession> s) => {for (final x in s) for (final i in x.built.items) i.exercise.id};

    test('aleti olmayanın omzu haftada en az 8, sporcunun pazısı en az 6 set çalışır', () {
      double sets(List<JourneySession> s, String g) => volumeOf([
            for (final x in s)
              for (final i in x.built.items)
                if (i.block == BlockKind.main) (i.exercise, i.sets, x.infoFor(i.exercise.id)?.role ?? '')
          ])[g]! / 8;
      expect(sets(weeks({Equipment.none}, 3, Experience.newcomer), 'shoulders'), greaterThanOrEqualTo(8));
      expect(sets(weeks({Equipment.none}, 4, Experience.regular), 'biceps'), greaterThanOrEqualTo(6));
    });

    test('sırt çantası ve şişe seansın gerekenlerinde bir kez yazar', () {
      final lists = [
        for (final (d, e) in [(3, Experience.newcomer), (4, Experience.regular)])
          for (final x in weeks({Equipment.none}, d, e)) homeLoadsOf(x.built, 'tr'),
      ];
      expect({for (final n in lists) ...n}, {'içi dolu bir sırt çantası', 'iki dolu su şişesi'});
      expect(lists.every((n) => n.toSet().length == n.length), isTrue);
      expect(lists.any((n) => n.length == 2), isTrue, reason: 'pazı ve omuz aynı gün: ikisi de yazılır');
    });

    test('dambılı olana çanta, şişe, havlu ya da sandalyede pike verilmez', () {
      const stand = {'towel_biceps_curl', 'backpack_curl', 'bottle_lateral_raise', 'backpack_press', 'chair_pike_push_up'};
      for (final (d, e) in [(3, Experience.newcomer), (4, Experience.regular)]) {
        expect(used(weeks({Equipment.none, Equipment.chair, Equipment.dumbbell}, d, e)).intersection(stand), isEmpty);
      }
    });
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
      expect(open, containsAll([if (e.easier != null) e.easier, ...e.adaptations.values]), reason: id);
      if (e.easier case final easier?) expect(ex(easier).level, lessThanOrEqualTo(e.level), reason: id);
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
