// 26 Aralık 2026 egzersiz kütüphanesi kararları (docs/review/KARAR_KONTROLU.md):
// süreler, yer filtresi, kaldırılan ve birleşen hareketler, bağlantılar, kamera.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/sync/evenly_backup_merge.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/library_search.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/merged_exercises.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final content = () {
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    return BodyContent.fromData(p.$1, p.$2);
  }();
  Exercise ex(String id) => content.exercise(id)!;

  group('süre', () {
    test('bir tekrarı üç saniyeye sığmayan hareketlerin süresi yazılı (telefon ölçümüne kadar geçici)', () {
      const seconds = {
        'ytw_raise': 9, // üç kaldırış
        'clock_reach': 9, // üç dokunuş
        'plank_to_push_up': 4,
        'floor_to_stand': 12,
        'step_back_burpee': 6,
        'burpee': 5,
      };
      seconds.forEach((id, s) => expect(ex(id).dosage.secondsPerRep, s, reason: id));
      expect((ex('ytw_raise').dosage.amount, ex('ytw_raise').dosage.workSeconds), (4, 36), reason: 'başlangıç 4 tam tur');
      expect(ex('clock_reach').dosage.workSeconds, 72);
    });

    test('kutu nefesi tam tura bölünür: 4 tur, 64 saniye', () {
      expect(ex('box_breathing').dosage.amount, 64);
      expect(ex('box_breathing').dosage.amount % 16, 0);
    });

    test('quad set her bacakta beş kez; toplam süre eskisi gibi', () {
      final d = ex('quad_set').dosage;
      expect((d.amount, d.perSide, d.workSeconds), (5, true, 60));
    });
  });

  group('yer filtresi', () {
    const noFloor = {MovementPreference.noFloor};
    test('eller yere inen burpee yer hareketidir; yere inmeyene ayakta seçenek gelir', () {
      const ctx = BuildContextData(preferences: noFloor, equipment: {Equipment.none});
      for (final id in ['step_back_burpee', 'burpee']) {
        expect(ex(id).position, Position.floor, reason: id);
        expect(SessionBuilder.conflicts(ex(id), ctx), isTrue, reason: id);
        final to = content.builder.resolve(ex(id), ctx);
        expect(to?.id, 'step_jack', reason: id);
      }
    });

    test('adımlarında ya da ipucunda "yere koy" diyen hareket ayakta kayıtlı değildir', () {
      final raw = (jsonDecode(File('assets/content/body/exercises.json').readAsStringSync()) as List).cast<Map<String, dynamic>>();
      for (final e in raw.where((e) => e['position'] != 'floor')) {
        final t = (e['steps']['tr'] as List).join(' ').toLowerCase();
        expect(t.contains(RegExp(r'(ellerini|önkollarını|dizlerini)[^.]*\byere koy')), isFalse, reason: '${e['id']}: $t');
      }
    });
  });

  group('birleşen tek kol çekişi', () {
    const old = 'supported_dumbbell_row', now = 'dumbbell_row';
    final at = DateTime(2026, 12, 20, 18);
    Map<String, dynamic> log(String id, {DateTime? t, double kg = 14}) => {
          'ex': id, 'fam': 'horizontal_pull', 'at': (t ?? at).toIso8601String(), 'i': 3, 'sp': 3, 'sd': 3, 't': 10, 'd': 10, 'kg': kg, 'r': [10, 10, 9],
        };
    Map<String, dynamic> saved(String id) => {
          'xlog': [log(id), {...log('squat', t: at.add(const Duration(minutes: 5))), 'sw': id}],
          'favorites': ['plank', id],
          'favoritesAt': at.toIso8601String(),
          'xprefs': {'x': <String>[], 'p': {'horizontal_pull': id}, 'm': [id], 'at': at.toIso8601String()},
          'custom': [
            {'id': 'c1', 'name': 'Benim', 'rest': 45, 'at': at.toIso8601String(), 'items': [{'id': id, 'sets': 4, 'amount': 12}]},
          ],
          'customAt': at.toIso8601String(),
        };

    test('eski kimlik kütüphanede yok; yeni kart yaşayan kimlikte, 1. seviye, yalnız dambıl ister', () {
      mergedExercises.forEach((from, to) {
        expect(content.exercise(from), isNull, reason: from);
        expect(content.exercise(to), isNotNull, reason: to);
      });
      final e = ex(now);
      expect(e.level, 1);
      expect(e.equipment, [Equipment.dumbbell]);
      expect(e.back, Suitability.later, reason: 'bel hassasiyetinde koşulsuz uygun değil');
      expect(e.steps.values['tr']!.first, allOf(contains('Sağlam'.toLowerCase()), contains('kaymayan'), contains('ağırlığını taşıyan')));
    });

    test('beline nazik isteyene ilk 4 hafta oturarak havlu çekişi ve Y-T-W gelmez, sırtı yine çalışır; sonra dambıllı çekişe geçer', () {
      const user = JourneyUser(
        goals: [Goal.buildMuscle], experience: Experience.returning, activeDays: 1, minutes: 30, daysPerWeek: 3,
        equipment: {Equipment.none, Equipment.chair, Equipment.mat, Equipment.dumbbell},
        preferences: {MovementPreference.backFriendly}, dumbbells: [4, 6, 8, 10, 12],
      );
      final eng = V2JourneyEngine(content.exercises);
      var h = JourneyHistory(startedAt: DateTime(2026, 1, 5));
      final rows = <int, Set<String>>{}, all = <int, Set<String>>{};
      for (var i = 0; i < 24; i++) {
        final day = DateTime(2026, 1, 5).add(Duration(days: (i ~/ 3) * 7 + (i % 3) * 2));
        final s = eng.session(user, h, i, now: day);
        all.putIfAbsent(i ~/ 3, () => {}).addAll(s.built.items.map((x) => x.exercise.id));
        for (final it in s.built.items.where((x) => x.block == BlockKind.main && x.exercise.pattern == MovementPattern.pullH)) {
          rows.putIfAbsent(i ~/ 3, () => {}).add(it.exercise.id);
        }
        h = h.copyWith(sessions: [...h.sessions, SessionOutcome(at: day, index: i, effort: ItemEffort.right)], log: [
          ...h.log,
          for (final it in s.built.items.where((x) => x.block == BlockKind.main))
            ExerciseLog(exerciseId: it.exercise.id, family: s.infoFor(it.exercise.id)?.family ?? it.exercise.family, at: day, index: i, setsPlanned: it.sets, setsDone: it.sets,
                target: it.dosage.amount, done: it.dosage.amount, timed: it.dosage.type == DosageType.time, loadKg: it.exercise.equipment.contains(Equipment.dumbbell) ? 8 : null, effort: ItemEffort.right),
        ]);
      }
      expect(ex('seated_towel_row').back, Suitability.later);
      expect(ex('ytw_raise').back, Suitability.later);
      expect({for (var w = 0; w < 4; w++) ...?all[w]}, allOf(isNotEmpty, isNot(contains('ytw_raise'))), reason: 'ısınma ve soğuma dahil');
      expect({for (var w = 0; w < 4; w++) ...?rows[w]}, allOf(isNotEmpty, isNot(contains('seated_towel_row')), isNot(contains(now))));
      for (var w = 0; w < 4; w++) {
        expect(rows[w], isNotNull, reason: '$w. hafta sırt hareketi yok');
      }
      expect({for (var w = 5; w < 8; w++) ...?rows[w]}, contains(now));
    });

    test('kayıtlı ağırlık, favori, tercih ve kişisel seans yeni kimlikle açılır', () async {
      SharedPreferences.setMockInitialValues({'evenly_body_progress_v1': jsonEncode(saved(old))});
      final p = BodyProgress();
      await p.ready;
      expect(p.exerciseLog.map((l) => l.exerciseId), [now, 'squat']);
      expect(p.exerciseLog.last.swappedFrom, now);
      expect((p.lastResult(now)!.loadKg, p.lastResult(now)!.sets.length), (14, 3));
      expect(p.favorites, ['plank', now]);
      expect(p.isFavorite(now), isTrue);
      expect(p.exercisePrefs.preferred, {'horizontal_pull': now});
      expect(p.exercisePrefs.moreOften, {now});
      final s = p.customSessions.single.build(content.exercise);
      expect((s.items.single.exercise.id, s.items.single.sets, s.items.single.dosage.amount), (now, 4, 12));
      expect(jsonEncode(p.toBackup()), isNot(contains(old)));
    });

    test('iki kart da favorideyse tek favori kalır', () async {
      SharedPreferences.setMockInitialValues({'evenly_body_progress_v1': jsonEncode({'favorites': [old, 'plank', now]})});
      final p = BodyProgress();
      await p.ready;
      expect(p.favorites, [now, 'plank']);
    });

    test('hesaptaki eski yedekle birleşince aynı kayıt iki kez sayılmaz', () {
      final m = mergeProgress(saved(now), saved(old));
      expect((m['xlog'] as List), hasLength(2));
      expect(jsonEncode(m), isNot(contains(old)));
      // Yalnız hesapta olan eski kayıt da kaybolmaz.
      final only = mergeProgress({'xlog': []}, saved(old));
      expect((only['xlog'] as List).map((l) => l['ex']), containsAll([now, 'squat']));
      expect(only['favorites'], ['plank', now]);

      Map<String, dynamic> coach(String id) => {'ex': id, 'at': at.toIso8601String(), 'src': 'camera', 'beta': true, 's': {'reps': 10}};
      final c = mergeCoachSplit([coach(now)], [coach(old)]);
      expect((c.device.length, c.account.length), (1, 1));
      expect(c.device.single['ex'], now);
    });

    test('kamera kaydı eski kimlikle de okunur', () async {
      SharedPreferences.setMockInitialValues({
        'evenly_coach_history_v1': jsonEncode([{'ex': old, 'at': at.toIso8601String(), 'src': 'camera', 'beta': true, 's': {'reps': 10}}]),
      });
      final h = CoachHistory();
      await h.ready;
      expect(h.forExercise(now).single.reps, 10);
    });

    test('uygulama güncellenirken yarım kalan seans açılır', () async {
      final item = {'ex': old, 'block': 'main', 'sets': 3, 'rest': 60, 'dosage': {'type': 'reps', 'amount': 10, 'perSide': true, 'tempo': 3}};
      final store = ResumeStore();
      await store.replace({
        'owner': null,
        'key': 'journey|3|$old,squat',
        'title': {'tr': 'Üst vücut'},
        'items': [item, {...item, 'ex': 'squat', 'from': old}],
        'itemIndex': 1,
        'savedAt': at.toIso8601String(),
        'discomfort': [old],
        'logs': [log(old)],
      });
      final p = ResumePoint.fromJson(store.raw!, content.exercises)!;
      expect(p.items.first.exercise.id, now);
      expect(p.items.last.adaptedFrom!.id, now);
      expect(p.discomfortIds, {now});
      expect(p.logs.single.exerciseId, now);
      expect(p.key, 'journey|3|$now,squat');
    });

    test('çevirme yalnız tam kimliğe dokunur; eski kimlik yoksa nesne aynıdır', () {
      final a = {'ex': 'dumbbell_row', 'n': [1, 2, 2], 'my_${old}_x': 'my_${old}_x'};
      expect(identical(withCurrentIds(a), a), isTrue);
      expect(withCurrentIds('$old@2026-12-20'), '$now@2026-12-20');
      expect(withCurrentIds<Object?>(null), isNull);
    });
  });

  group('kütüphaneden kaldırılanlar', () {
    const retired = ['chair_dip', 'barbell_floor_press'];

    test('listede, aramada, kategoride ve programlarda yok', () {
      for (final id in retired) {
        final e = ex(id);
        expect((e.retired, e.manualOnly), (true, true), reason: id);
        expect(content.exerciseList.map((x) => x.id), isNot(contains(id)));
        expect(content.byCategory(e.category).map((x) => x.id), isNot(contains(id)));
        expect(content.withCamera().map((x) => x.id), isNot(contains(id)));
        expect(searchLibrary(content.exerciseList, const LibraryFilter(), e.name.of('tr'), 'tr').map((x) => x.id), isNot(contains(id)));
        for (final x in content.exercises.values) {
          expect([x.easier, x.harder, ...x.adaptations.values], isNot(contains(id)), reason: '${x.id} → $id');
        }
        for (final p in content.programs) {
          for (final s in p.sessions) {
            expect([...s.warmup, ...s.main, ...s.cooldown].map((i) => i.exerciseId), isNot(contains(id)), reason: p.id);
          }
        }
      }
      final main = content.program('bodyweight_strength')!.sessions.first.main.map((i) => i.exerciseId);
      expect(main, ['squat', 'push_up', 'reverse_lunge', 'prone_elbow_row', 'side_plank']);
    });

    test('geçmişteki kayıt, favori ve kişisel seans açılmaya devam eder', () async {
      SharedPreferences.setMockInitialValues({
        'evenly_body_progress_v1': jsonEncode({
          'xlog': [ExerciseLog(exerciseId: 'barbell_floor_press', at: DateTime(2026, 12, 1), index: 0, setsPlanned: 3, setsDone: 3, target: 8, done: 8, loadKg: 40).toJson()],
          'favorites': ['chair_dip'],
          'custom': [
            {'id': 'c', 'name': 'Kol', 'at': '2026-12-01T10:00:00.000', 'items': [{'id': 'chair_dip', 'sets': 3, 'amount': 8}]},
          ],
        }),
      });
      final p = BodyProgress();
      await p.ready;
      expect(p.lastResult('barbell_floor_press')!.loadKg, 40);
      expect(p.favorites.map(content.exercise), everyElement(isNotNull));
      expect(p.customSessions.single.build(content.exercise).items.single.exercise.id, 'chair_dip');
    });
  });

  group('bağlantılar', () {
    test('kaldırılan "daha zor" ve değişen "daha kolay" bağlantıları', () {
      for (final id in [
        'dumbbell_split_squat',
        'sit_to_stand',
        'barbell_rdl',
        'towel_pull_apart',
        'dead_bug',
        'plank',
        'standing_side_crunch',
        'standing_knee_drive',
        'single_leg_stand',
        'chin_tuck',
      ]) {
        expect(ex(id).harder, isNull, reason: id);
      }
      expect({
        for (final id in ['high_knees', 'single_leg_rdl', 'band_row', 'dumbbell_row', 'incline_mountain_climber']) id: ex(id).easier,
      }, {
        'high_knees': 'march_in_place',
        'single_leg_rdl': 'hip_hinge_drill',
        'band_row': 'seated_towel_row',
        'dumbbell_row': 'band_row',
        'incline_mountain_climber': 'march_in_place',
      });
    });

    final builder = SessionBuilder(content.exercises);
    String? got(String id, Set<MovementPreference> prefs, [Set<Equipment> eq = const {}]) =>
        builder.resolve(ex(id), BuildContextData(preferences: prefs, equipment: eq))?.id;
    const noFloor = MovementPreference.noFloor, back = MovementPreference.backFriendly, knee = MovementPreference.kneeFriendly;

    test('yatarak arka kol: yere inmeyene kickback, belini de koruyana duvarda şınav', () {
      const id = 'dumbbell_lying_triceps_extension';
      const dumbbell = {Equipment.dumbbell};
      expect(got(id, {}, dumbbell), id);
      expect(got(id, {noFloor}, dumbbell), 'dumbbell_kickback');
      expect(got(id, {noFloor, back}, dumbbell), 'wall_push_up');
      expect(got(id, {back, noFloor}, dumbbell), 'wall_push_up');
    });

    test('aleti olmayan ya da yere inmeyen kişi karşılıksız kalmaz', () {
      expect(got('dumbbell_row', {}), 'seated_towel_row');
      expect(got('barbell_row', {back}, {Equipment.barbell}), 'seated_towel_row');
      expect(got('band_row', {noFloor}), 'towel_pull_apart');
      // Omuz presin kolayı artık şınav değil; dambılı olmayanda programdan çıkar.
      expect(ex('dumbbell_shoulder_press').easier, isNull);
      expect(got('dumbbell_shoulder_press', {}), isNull);
      expect(got('reverse_lunge', {knee}), 'supported_partial_squat');
      expect(got('reverse_lunge', {knee}, {Equipment.chair}), 'box_squat');
      expect(got('plank', {noFloor}), 'wall_plank');
      expect(got('plank', {noFloor}, {Equipment.chair}), 'incline_plank');
      expect(got('plank_jack', {noFloor}), 'march_in_place');
    });
  });

  group('gerekenler satırı', () {
    test('alet listesinde olmayan ama gereken şey dört dilde yazılı', () {
      final with_ = content.exercises.values.where((e) => !e.requires.isEmpty).toList();
      expect(with_.map((e) => e.id).toSet(), {
        'barbell_glute_bridge',
        'pick_up_hinge',
        'quad_set',
        'ankle_circles',
        'chin_tuck',
        'upper_trap_stretch',
        'short_arc_quad',
        'band_row',
        'pallof_press',
        'seated_towel_row',
        'towel_pull_apart',
        'prone_elbow_row',
        'thoracic_extension_chair',
        'doorway_chest_stretch',
        'dumbbell_row',
        'dumbbell_calf_raise',
        'standing_bird_dog',
        'hip_circles',
        // Aleti olmayanlar için (29 Aralık 2026).
        'towel_biceps_curl',
        'backpack_curl',
        'bottle_lateral_raise',
        'backpack_press',
      });
      for (final e in with_) {
        expect(e.requires.values.keys.toSet(), {'tr', 'en', 'de', 'es'}, reason: e.id);
        expect(e.requires.values.values.every((t) => t.trim() == t && t.isNotEmpty), isTrue, reason: e.id);
      }
    });
  });
}
