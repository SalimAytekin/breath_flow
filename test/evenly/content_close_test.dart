// İçerik kapanışı (K-56): tek süre hesabı, program iddiaları, havlu cevabı.
import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/body_regions.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/v2_engine.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final parsed = BodyContent.parseContent(
    File('assets/content/body/exercises.json').readAsStringSync(),
    File('assets/content/body/programs.json').readAsStringSync(),
  );
  final ex = {for (final e in parsed.$1) e.id: e};
  Program program(String id) => parsed.$2.firstWhere((p) => p.id == id);
  final builder = SessionBuilder(ex);
  const home = BuildContextData(equipment: {Equipment.chair, Equipment.band}), bare = BuildContextData(equipment: {Equipment.none});
  bool towel(Exercise e) => SupportRules.supportOf(e) == HomeSupport.towel;

  group('süre', () {
    test('Esnek ve Hareketli: A ve B, sandalyeyle ve aletsiz', () {
      int s(int i, BuildContextData c) => builder.build(program('flexible_mobile'), i, c).totalSeconds;
      expect((s(0, home), s(1, home)), (423, 372));
      expect((s(0, bare), s(1, bare)), (273, 372));
    });

    test('hesap, oynatıcının geçirdiği süredir: taraf değişimi var, son dinlenme ve ikinci sağ-sol çarpımı yok', () {
      for (final id in ['flexible_mobile', 'morning_opener', 'desk_break', 'low_back_hips_break', 'evening_unwind']) {
        for (var i = 0; i < program(id).sessions.length; i++) {
          final s = builder.build(program(id), i, home), c = SessionPlayerController(items: s.items, library: ex)..start();
          var n = 0;
          while (c.phase != PlayerPhase.done && n < 3600) {
            c.tick();
            n++;
          }
          // Yere iniş ve kalkışta oynatıcı arayı uzatır; plan süresi bunu saymaz (K-70).
          var floor = 0;
          for (var k = 1; k < s.items.length; k++) {
            floor += SessionPlayerController.gapBetween(s.items[k - 1], s.items[k]) - s.items[k - 1].restSeconds - SessionBuilder.transitionSeconds;
          }
          expect(floor, lessThanOrEqualTo(20), reason: '$id $i');
          expect(n - SessionPlayerController.readySeconds, closeTo(s.totalSeconds + floor, 2), reason: '$id $i');
        }
      }
    });

    test('nefes hareketleri yarım döngüde bitmez', () {
      for (final p in parsed.$2) {
        for (var i = 0; i < p.sessions.length; i++) {
          for (final it in builder.build(p, i, home).items.where((x) => x.exercise.isBreathing)) {
            final cycle = MindCatalog.cycleSeconds(MindCatalog.forBodyExercise(it.exercise.id)!);
            expect(it.dosage.workSeconds % cycle, 0, reason: '${p.id} ${it.exercise.id}');
          }
        }
      }
    });

    test('süreli sette kamera sayımı süreyi bitirmez; kayda saniye yazılır', () {
      final e = ex['standing_knee_drive']!;
      expect((e.dosage.type, e.dosage.perSide, e.dosage.workSeconds), (DosageType.time, true, 2 * e.dosage.amount));
      final c = SessionPlayerController(items: [BuiltItem(exercise: e, block: BlockKind.main, sets: 1, dosage: e.dosage, restSeconds: 0)], library: ex)
        ..start()
        ..setCameraMode(true);
      while (c.phase != PlayerPhase.work) {
        c.tick();
      }
      c.setCameraReps(500);
      expect((c.phase, c.side, c.remaining), (PlayerPhase.work, 0, e.dosage.amount));
      for (var i = 0; i < 200 && c.phase != PlayerPhase.done; i++) {
        c.tick();
      }
      expect(c.results[0]!.single.amount, e.dosage.amount);
    });
  });

  group('zıplamasız', () {
    test('Aktif Başlangıç hiçbir tercih ve ekipmanda zıplatmaz', () {
      for (final prefs in [<MovementPreference>{}, for (final p in MovementPreference.values) {p}]) {
        for (final gear in [home.equipment, bare.equipment]) {
          for (var i = 0; i < 12; i++) {
            final s = builder.build(program('active_start'), i, BuildContextData(equipment: gear, preferences: prefs));
            expect(s.items.where((x) => x.exercise.highImpact), isEmpty, reason: '$prefs');
          }
        }
      }
    });

    test('Tempo: zıplamak istemeyene bütün zıplayan hareketlerin yerine sakini gelir', () {
      final p = program('tempo_up');
      final jumps = {for (final s in p.sessions) for (final i in [...s.warmup, ...s.main]) if (ex[i.exerciseId]!.highImpact) i.exerciseId};
      expect(jumps, containsAll(['jumping_jack', 'skater_jump', 'jump_squat']));
      for (final pref in [MovementPreference.noJumping, MovementPreference.quiet]) {
        for (final length in SessionLength.values) {
          for (var i = 0; i < p.sessions.length; i++) {
            final s = builder.build(p, i, BuildContextData(equipment: const {Equipment.none}, preferences: {pref}), length: length);
            expect(s.items.where((x) => x.exercise.highImpact), isEmpty);
            expect(s.removedCount, 0);
          }
        }
      }
    });
  });

  group('havlu', () {
    final engine = V2JourneyEngine(ex);
    List<Exercise> moves({required bool noTowel, Set<Equipment> gear = const {Equipment.none}}) {
      final u = JourneyUser(goals: const [Goal.buildMuscle], experience: Experience.newcomer, minutes: 20, daysPerWeek: 3, equipment: gear, noTowel: noTowel);
      return [
        for (var i = 0; i < 24; i++)
          ...() {
            final main = engine.session(u, JourneyHistory.empty, i, now: DateTime(2026, 12, 28)).built.block(BlockKind.main);
            expect(main.length, greaterThanOrEqualTo(3), reason: '$i');
            return main.map((x) => x.exercise);
          }(),
      ];
    }

    test('"havlum yok" diyene Yolculuk havlu hareketi vermez; seans yine kurulur', () {
      expect(moves(noTowel: false).any(towel), isTrue);
      expect(moves(noTowel: true).any(towel), isFalse);
    });

    test('hazır programda bandın yerine havlu hareketi de gelmez', () {
      for (final p in parsed.$2) {
        for (var i = 0; i < p.sessions.length; i++) {
          final s = builder.build(p, i, const BuildContextData(equipment: {Equipment.none}, noTowel: true));
          expect(s.items.where((x) => towel(x.exercise)), isEmpty, reason: p.id);
        }
      }
    });

    test('yalnız sorulup işaretlenmeyen destek "yok" sayılır; cevap saklanır ve değişebilir', () async {
      SharedPreferences.setMockInitialValues({});
      final p = BodyProfile();
      expect(p.buildContext().noTowel, isFalse);
      await p.setSupports({HomeSupport.lean}, asked: {HomeSupport.lean});
      expect(p.noSupports, isEmpty, reason: 'havlu sorulmadı');
      await p.setSupports({HomeSupport.lean}, asked: {HomeSupport.towel, HomeSupport.lean});
      expect(p.noSupports, {HomeSupport.towel});
      final q = BodyProfile();
      await q.applyBackup(jsonDecode(jsonEncode(p.toBackup())) as Map<String, dynamic>);
      expect(q.supports, {HomeSupport.lean});
      expect(q.noSupports, {HomeSupport.towel});
      expect(q.buildContext().noTowel, isTrue);
      await q.setSupports({...q.supports, HomeSupport.towel});
      expect(q.noSupports, isEmpty);
      expect(q.buildContext().noTowel, isFalse);
    });
  });
}
