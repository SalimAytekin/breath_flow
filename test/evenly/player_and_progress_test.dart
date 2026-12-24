import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:flutter_test/flutter_test.dart';

Exercise _ex(String id, {String? easier, DosageType type = DosageType.time, int amount = 10, bool perSide = false, int tempo = 2}) =>
    Exercise(
      id: id,
      name: LText({'tr': id, 'en': id}),
      category: ExerciseCategory.strength,
      goals: const [Goal.buildMuscle],
      areas: const [],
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
      easier: easier,
    );

BuiltItem _item(Exercise e, {int sets = 1, int rest = 5}) =>
    BuiltItem(exercise: e, block: BlockKind.main, sets: sets, dosage: e.dosage, restSeconds: rest);

void _ticks(SessionPlayerController c, int n) {
  for (var i = 0; i < n; i++) {
    c.tick();
  }
}

void main() {
  group('SessionPlayerController', () {
    test('hazırlan → çalış → bitti (süreli)', () {
      final events = <PlayerEvent>[];
      final c = SessionPlayerController(items: [_item(_ex('a', amount: 10))], onEvent: (e, _) => events.add(e));
      expect(c.phase, PlayerPhase.ready);
      _ticks(c, SessionPlayerController.readySeconds);
      expect(c.phase, PlayerPhase.work);
      expect(c.remaining, 10);
      _ticks(c, 10);
      expect(c.phase, PlayerPhase.done);
      expect(c.completedItems, 1);
      expect(c.workSeconds, 10);
      expect(events.first, PlayerEvent.countdown);
      expect(events, contains(PlayerEvent.workStarted));
      expect(events.last, PlayerEvent.finished);
    });

    test('ısınmada tekrar: tempo ile sayılır ve hedefte kendiliğinden biter', () {
      final reps = <int>[];
      final e = _ex('r', type: DosageType.reps, amount: 5, tempo: 2);
      final c = SessionPlayerController(
        items: [BuiltItem(exercise: e, block: BlockKind.warmup, sets: 1, dosage: e.dosage, restSeconds: 5)],
        onEvent: (e, c) {
          if (e == PlayerEvent.rep) reps.add(c.reps);
        },
      );
      _ticks(c, 3 + 10);
      expect(reps, [1, 2, 3, 4, 5]);
      expect(c.phase, PlayerPhase.done);
    });

    test('kamera modu: tempo saymaz, kamera sayar ve hedefte set biter', () {
      final reps = <int>[];
      final c = SessionPlayerController(
        items: [_item(_ex('r', type: DosageType.reps, amount: 3, tempo: 2), sets: 2)],
        onEvent: (e, c) {
          if (e == PlayerEvent.rep) reps.add(c.reps);
        },
      )..setCameraMode(true);
      c.setCameraReps(1); // hazırlıkta sayılmaz
      _ticks(c, 3 + 20);
      expect(c.phase, PlayerPhase.work);
      expect(c.reps, 0, reason: 'tempo sayacı kamera modunda durur');
      c.setCameraReps(1);
      c.setCameraReps(1); // aynı sayı tekrar gelirse yok sayılır
      c.setCameraReps(2);
      expect(reps, [1, 2]);
      c.setCameraReps(3);
      expect(c.phase, PlayerPhase.rest);
      expect(c.setIndex, 1);
      c.setPaused(true);
      c.setCameraReps(5);
      expect(c.reps, 3, reason: 'duraklatılmışken sayılmaz');
    });

    test('kamera modu: koç görmeden çalışma başlamaz, pozisyon dışında süre işlemez', () {
      var sees = false;
      var inPos = false;
      final c = SessionPlayerController(items: [_item(_ex('h', amount: 5))])
        ..canStartWork = (() => sees)
        ..canCountWork = (() => inPos);
      _ticks(c, SessionPlayerController.readySeconds + 5);
      expect(c.phase, PlayerPhase.ready);
      expect(c.waitingForCoach, isTrue);
      sees = true;
      _ticks(c, 1);
      expect(c.phase, PlayerPhase.work);
      expect(c.waitingForCoach, isFalse);
      _ticks(c, 4);
      expect(c.remaining, 5, reason: 'pozisyon dışında süre durur');
      expect(c.workTimePaused, isTrue);
      inPos = true;
      _ticks(c, 2);
      expect(c.remaining, 3);
      expect(c.workTimePaused, isFalse);
      _ticks(c, 3);
      expect(c.phase, PlayerPhase.done);
      expect(c.workSeconds, 5);
    });

    test('kamera modu: beklerken "Şimdi başla" çalışmayı başlatır', () {
      final c = SessionPlayerController(items: [_item(_ex('h', amount: 5))])..canStartWork = (() => false);
      _ticks(c, 6);
      expect(c.waitingForCoach, isTrue);
      c.skip();
      expect(c.phase, PlayerPhase.work);
    });

    test('her taraf: iki çalışma ve taraf değişimi', () {
      final c = SessionPlayerController(items: [_item(_ex('s', amount: 4, perSide: true))]);
      _ticks(c, 3 + 4);
      expect(c.phase, PlayerPhase.rest);
      expect(c.restIsSideSwitch, isTrue);
      expect(c.side, 1);
      _ticks(c, SessionPlayerController.sideSwitchSeconds + 4);
      expect(c.phase, PlayerPhase.done);
    });

    test('setler arası dinlenme ve hareketler arası geçiş', () {
      final c = SessionPlayerController(items: [_item(_ex('a', amount: 3), sets: 2, rest: 4), _item(_ex('b', amount: 3))]);
      _ticks(c, 3 + 3);
      expect(c.phase, PlayerPhase.rest);
      expect(c.setIndex, 1);
      expect(c.remaining, 4);
      _ticks(c, 4 + 3);
      expect(c.itemIndex, 1);
      expect(c.remaining, 4 + SessionBuilder.transitionSeconds);
    });

    test('duraklatma zamanı durdurur', () {
      final c = SessionPlayerController(items: [_item(_ex('a'))]);
      c.setPaused(true);
      _ticks(c, 50);
      expect(c.phase, PlayerPhase.ready);
      expect(c.totalSeconds, 0);
    });

    test('atla: çalışmayı bitirir, dinlenmeyi atlar', () {
      final c = SessionPlayerController(items: [_item(_ex('a'), sets: 2), _item(_ex('b'))]);
      c.skip(); // hazırlanmayı atla
      expect(c.phase, PlayerPhase.work);
      c.skip(); // set 1 bitti
      expect(c.phase, PlayerPhase.rest);
      c.skip();
      expect(c.phase, PlayerPhase.work);
      expect(c.setIndex, 1);
    });

    test('hareketi atla sayılır, tamamlanmış sayılmaz', () {
      final c = SessionPlayerController(items: [_item(_ex('a')), _item(_ex('b'))]);
      c.skipItem();
      expect(c.itemIndex, 1);
      expect(c.skippedItems, 1);
      expect(c.completedItems, 0);
      c.skipItem();
      expect(c.phase, PlayerPhase.done);
    });

    test('kolaylaştır kütüphanedeki easier hareketiyle değiştirir', () {
      final hard = _ex('hard', easier: 'easy');
      final easy = _ex('easy', amount: 7);
      final c = SessionPlayerController(items: [_item(hard)], library: {'easy': easy});
      expect(c.easierOption?.id, 'easy');
      expect(c.makeEasier(), isTrue);
      expect(c.item.exercise.id, 'easy');
      expect(c.item.adaptedFrom?.id, 'hard');
      expect(c.item.dosage.amount, 7);
      expect(c.easierSwaps, 1);
      expect(c.easierOption, isNull);
      expect(c.makeEasier(), isFalse);
    });

    test('erken bitir', () {
      final c = SessionPlayerController(items: [_item(_ex('a'))]);
      c.finishNow();
      expect(c.phase, PlayerPhase.done);
      c.tick();
      expect(c.totalSeconds, 0);
    });

    test('dinlenmeye süre eklenebilir, çalışmada eklenemez', () {
      final c = SessionPlayerController(items: [_item(_ex('a'), sets: 2, rest: 10)]);
      c.skip();
      c.addRest(15);
      expect(c.remaining, 10);
      c.skip();
      c.addRest(15);
      expect(c.remaining, 25);
    });
  });

  group('BodyProgress', () {
    test('kolay → yoğunluk artar, zor → azalır, sınırlar -2..+2', () {
      final p = BodyProgress(persist: false);
      for (var i = 0; i < 5; i++) {
        p.applyEffort('x', Effort.easy);
      }
      expect(p.intensityFor('x'), 2);
      for (var i = 0; i < 6; i++) {
        p.applyEffort('x', Effort.hard);
      }
      expect(p.intensityFor('x'), -2);
      p.applyEffort('x', Effort.right);
      expect(p.intensityFor('x'), -2);
    });

    test('seans kaydı program ilerlemesini artırır, eski seansı tekrarlamak geriletmez', () async {
      final p = BodyProgress(persist: false);
      SessionRecord r(int i) => SessionRecord(at: DateTime(2026, 12, 1), title: 't', programId: 'x', sessionIndex: i, seconds: 600, exercises: 5);
      await p.recordSession(r(0));
      await p.recordSession(r(1));
      expect(p.completedFor('x'), 2);
      await p.recordSession(r(0));
      expect(p.completedFor('x'), 2);
      expect(p.totalSessions, 3);
      expect(p.totalMinutes, 30);
    });

    test('updateLastEffort son kaydı günceller ve yoğunluğu uygular', () async {
      final p = BodyProgress(persist: false);
      await p.recordSession(SessionRecord(at: DateTime.now(), title: 't', programId: 'x', sessionIndex: 0, seconds: 60, exercises: 1));
      await p.updateLastEffort(Effort.easy);
      expect(p.history.first.effort, Effort.easy);
      expect(p.intensityFor('x'), 1);
    });

    test('hafta başlangıcı pazartesi', () {
      expect(BodyProgress.weekStart(DateTime(2026, 12, 6)), DateTime(2026, 11, 30)); // Pazar → Pzt
      expect(BodyProgress.weekStart(DateTime(2026, 11, 30, 23)), DateTime(2026, 11, 30));
    });

    test('haftalık seri', () async {
      final p = BodyProgress(persist: false);
      final now = DateTime(2026, 12, 6);
      for (final d in [DateTime(2026, 11, 17), DateTime(2026, 11, 19), DateTime(2026, 11, 24), DateTime(2026, 11, 26)]) {
        await p.recordSession(SessionRecord(at: d, title: 't', seconds: 60, exercises: 1));
      }
      // bu hafta 0 seans (bitmedi, atlanır), önceki iki hafta 2'şer
      expect(p.weeksStreak(2, now), 2);
      expect(p.weeksStreak(3, now), 0);
      expect(p.weekDays(DateTime(2026, 11, 26)), [false, true, false, true, false, false, false]);
    });
  });
}
