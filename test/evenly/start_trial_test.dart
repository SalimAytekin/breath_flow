import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_logs.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/progression.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/start_trial.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/dumbbell_kind_form.dart';
import 'package:breathe_flow/features/body/ui/load_sheet.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_trial_view.dart';
import 'package:breathe_flow/features/body/ui/set_entry.dart';
import 'package:breathe_flow/features/body/ui/start_trial_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// "Başlangıç ağırlıklarını bul": isteğe bağlı deneme, her harekette bir kez önerilir ve
/// gerçek antrenman kaydına karışmaz.
const _curl = 'dumbbell_biceps_curl', _squat = 'goblet_squat', _row = 'dumbbell_row', _press = 'dumbbell_shoulder_press';

Exercise _ex(String id) => uxContent.exercise(id)!;

BuiltItem _it(String id, {int sets = 3, BlockKind block = BlockKind.main}) {
  final e = _ex(id);
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: 40);
}

SessionPlayerController _player(List<BuiltItem> items, Set<String> trials, {List<double> owned = const [2, 4, 5, 6, 8, 10], List<PlayerEvent>? events}) =>
    SessionPlayerController(items: items, library: uxContent.exercises, trials: trials, onEvent: (e, _) => events?.add(e))..ownedLoads = owned;

/// Denemeyi yapar ve soruyu cevaplar (iki taraflı harekette iki taraf).
void _try(SessionPlayerController c, TrialAnswer a) {
  while (c.phase != PlayerPhase.check) {
    c.skip();
  }
  c.answerTrial(a);
}

List<ExerciseLog> _logs(SessionPlayerController c) => logsFromPlayer(c, index: 0, at: DateTime(2026, 12, 27), offPlan: true);

TrialAdvice _advise(String id, List<(double, TrialAnswer)> sets, List<double> owned) =>
    TrialRules.advise(_ex(id), [for (final (kg, a) in sets) TrialSet(kg, a)], owned);

ExerciseLog _log(String id, double kg, {PerfSource source = PerfSource.self, DateTime? at}) => ExerciseLog(
  exerciseId: id,
  family: _ex(id).family,
  at: at ?? DateTime(2026, 12, 20, 18),
  index: 0,
  setsPlanned: 2,
  setsDone: 2,
  target: 12,
  done: 12,
  loadKg: kg,
  sets: [for (var i = 0; i < 2; i++) SetResult(12, kg: kg, dumbbells: 2, source: source)],
  effort: ItemEffort.easy,
);

void main() {
  setUpAll(uxSetUpAll);
  setUp(() => SharedPreferences.setMockInitialValues({for (final id in ['safety', 'camera']) EvIntro.key(id): true}));

  group('kurallar', () {
    test('2–4 korur, 0–1 ve tamamlayamadım hafifletir, emin değilim değiştirmez', () {
      for (final n in [1, 2]) {
        final before = n == 1 ? <(double, TrialAnswer)>[] : [(4.0, TrialAnswer.easy)];
        final fits = _advise(_curl, [...before, (6, TrialAnswer.right)], [2, 4, 6, 8]);
        expect((fits.verdict, fits.kg, fits.retry), (TrialVerdict.fits, 6, null));
        expect(_advise(_curl, [...before, (6, TrialAnswer.unsure)], [2, 4, 6, 8]).kg, 6);
        for (final a in [TrialAnswer.hard, TrialAnswer.failed]) {
          final down = _advise(_curl, [...before, (6, a)], [2, 4, 6, 8]);
          expect((down.verdict, down.kg, down.retry), (TrialVerdict.heavy, 4, n == 1 ? 4 : null), reason: 'en çok bir ek deneme');
        }
      }
    });

    test('5+ artışı: alt vücutta %25, üst vücutta %20, izolasyonda %15; en çok 2,5 kg', () {
      // Sınır tam tutar, bir üstü önerilmez; "en az bir kilo" istisnası yoktur.
      for (final (id, kg, ok, no) in const [(_squat, 8.0, 10.0, 10.5), ('dumbbell_rdl', 6.0, 7.5, 8.0), (_row, 10.0, 12.0, 12.5), (_press, 5.0, 6.0, 6.5), (_curl, 10.0, 11.5, 12.0), ('dumbbell_calf_raise', 10.0, 11.5, 12.0)]) {
        expect(_advise(id, [(kg, TrialAnswer.easy)], [kg, ok]).retry, ok, reason: id);
        final gap = _advise(id, [(kg, TrialAnswer.easy)], [kg, no]);
        expect((gap.kg, gap.retry, gap.gap), (kg, null, true), reason: '$id: aynı ağırlık kalır');
      }
      expect(_advise(_curl, [(2, TrialAnswer.easy)], [2, 3]).retry, isNull);
      expect(_advise(_squat, [(20, TrialAnswer.easy)], [20, 22.5]).retry, 22.5);
      expect(_advise(_squat, [(20, TrialAnswer.easy)], [20, 24]).retry, isNull);
      final none = _advise(_curl, [(4, TrialAnswer.easy)], const []);
      expect((none.kg, none.retry, none.gap), (4, null, false));
      expect(_advise(_squat, [(8, TrialAnswer.easy), (10, TrialAnswer.easy)], [8, 10, 12]).kg, 10, reason: 'denenmemiş ağırlık önerilmez');
      for (final e in uxContent.exercises.values.where((e) => usesDumbbells(e) && !usesBarbell(e))) {
        for (var kg = 1.0; kg <= 40; kg += 0.5) {
          final up = TrialRules.heavier(e, kg, [for (var x = 0.5; x <= 60; x += 0.5) x]);
          if (up != null) expect(up - kg, lessThanOrEqualTo(kg * TrialRules.raiseShare(e) > 2.5 ? 2.5 : kg * TrialRules.raiseShare(e) + 0.01), reason: '${e.id} $kg');
        }
      }
    });

    test('deneme referansları: yeni başlayan / düzenli çalışan, tek dambıl', () {
      final table = {
        (4.0, 8.0): ['goblet_squat', 'goblet_box_squat', 'dumbbell_sumo_squat', 'dumbbell_glute_bridge'],
        (3.0, 6.0): ['dumbbell_rdl', 'dumbbell_row', 'dumbbell_floor_press', 'farmer_carry_march', 'dumbbell_suitcase_carry'],
        (4.0, 6.0): ['dumbbell_calf_raise'],
        (2.0, 4.0): [
          'dumbbell_reverse_lunge', 'dumbbell_split_squat', 'dumbbell_single_leg_rdl', 'dumbbell_biceps_curl', 'hammer_curl', 'concentration_curl', //
          'dumbbell_shoulder_press', 'dumbbell_thruster',
        ],
        (1.0, 2.0): ['dumbbell_lateral_raise', 'dumbbell_reverse_fly', 'dumbbell_kickback', 'dumbbell_lying_triceps_extension'],
      };
      for (final MapEntry(key: (first, regular), value: ids) in table.entries) {
        for (final id in ids) {
          expect((TrialRules.referenceKg(_ex(id)), TrialRules.referenceKg(_ex(id), trained: true)), (first, regular), reason: id);
        }
      }
      expect({for (final ids in table.values) ...ids}, {for (final e in uxContent.exerciseList) if (usesDumbbells(e)) e.id}, reason: 'değeri olmayan dambıllı hareket kalmaz');
    });

    test('evdeki hepsi referanstan ağırsa hiçbiri önerilmez', () {
      expect(TrialRules.startKg(_ex(_curl), [1, 2, 4]), 2);
      expect(TrialRules.startKg(_ex(_curl), [1, 2, 4], trained: true), 4);
      expect(TrialRules.startKg(_ex(_curl), [2.5, 5]), isNull);
      expect(TrialRules.startKg(_ex(_curl), const []), isNull, reason: 'evdekiler bilinmiyorsa kişi seçer');
      expect(_advise(_curl, [(8, TrialAnswer.failed)], [8, 12]).verdict, TrialVerdict.lightest);
      expect(_advise(_curl, [(8, TrialAnswer.hard)], const []).pick, isTrue);
    });

    test('thruster yalnız düzenli çalışanda ya da kişisel plan verdiyse denenir', () {
      final e = _ex('dumbbell_thruster');
      expect(TrialRules.suits(e, trained: false), isFalse);
      expect(TrialRules.suits(e, trained: true), isTrue);
      expect(TrialRules.suits(e, trained: false, planned: true), isTrue);
      expect(TrialRules.suits(_ex('dumbbell_single_leg_rdl'), trained: false), isTrue);
      final c = _player([_it('dumbbell_thruster')], const {});
      expect(c.canTryNow, isFalse);
      expect((c..trained = true).canTryNow, isTrue);
    });

    test('en çok iki yeni hareket; bilinen, sorulmuş, halterli ve ısınma hareketi önerilmez', () {
      final items = [_it(_curl, block: BlockKind.warmup), _it('barbell_row'), _it('squat'), _it(_squat), _it(_squat), _it(_row), _it(_press), _it(_curl)];
      List<String> offer({Set<String> known = const {}, Set<String> asked = const {}}) => [
        for (final e in TrialRules.offer(items, known: (e) => known.contains(e.id), asked: {for (final id in asked) id: StartTrial(at: DateTime(2026))})) e.id,
      ];
      expect(offer(), [_squat, _row]);
      expect(offer(known: {_squat}), [_row, _press]);
      expect(offer(known: {_squat}, asked: {_row}), [_press, _curl]);
      expect(offer(asked: {_squat, _row, _press, _curl}), isEmpty);
    });
  });

  group('akış', () {
    test('ısınma → deneme → ek deneme → ağırlıklar → ana bölüm; kayda hiçbir şey yazılmaz', () {
      final events = <PlayerEvent>[], saved = <String, StartTrial>{};
      final c = _player([_it('cat_cow', sets: 1, block: BlockKind.warmup), _it(_squat), _it(_curl), _it(_press)], {_squat, _curl}, events: events)
        ..onTrial = (e, t, _) => saved[e.id] = t;
      expect(c.trialing, isFalse, reason: 'önce ısınma');
      while (!c.trialing) {
        c.skip();
      }
      final warm = c.workSeconds;
      expect((c.item.exercise.id, c.load, c.trialNo, c.trialCount, c.remaining), (_squat, 4, 1, 2, TrialRules.readySeconds));
      expect(c.itemIndex, 1);
      c.skip();
      for (var i = 0; i < 5; i++) {
        c.tick();
      }
      _try(c, TrialAnswer.easy);
      expect(c.advice!.retry, 5);
      c.undoTrialAnswer();
      expect(c.advice, isNull);
      c.answerTrial(TrialAnswer.easy);
      for (var i = 0; i < 10; i++) {
        c.tick();
      }
      c.retryTrial();
      expect((c.phase, c.load, c.remaining, c.attempt), (PlayerPhase.rest, 5, TrialRules.minRest - 10, 2));
      _try(c, TrialAnswer.right);
      expect(c.advice!.retry, isNull);
      c.acceptTrial();
      expect((c.item.exercise.id, c.trialNo), (_curl, 2));
      _try(c, TrialAnswer.unsure);
      c.acceptTrial();
      expect(c.phase, PlayerPhase.review);
      expect(c.reviewItems, [1, 2, 3]);
      expect(c.replacedSets, {1: 3}, reason: 'yoran deneme bir setin yerine geçer');
      c.restoreSet(1);
      expect(c.items[1].sets, 3);
      c.setLoadAt(3, 8);
      expect(c.results, isEmpty);
      expect((c.setsDoneAt.length, c.workSeconds, c.trialSeconds, c.completedItems), (1, warm, 5, 1), reason: 'yalnız ısınma sayılır');
      expect(_logs(c), isEmpty);
      c.startMain();
      expect((c.phase, c.trialing, c.itemIndex, c.load, c.loadAt(2), c.loadAt(3)), (PlayerPhase.rest, false, 1, 5, 2, 8));
      c
        ..skip()
        ..skip();
      expect(c.results[1]!.single.kg, 5);
      expect(saved[_squat]!.sets.map((s) => (s.kg, s.answer)), [(4, TrialAnswer.easy), (5, TrialAnswer.right)]);
      expect(saved[_curl]!.kg, 2);
      expect(events.where((e) => e == PlayerEvent.trialsDone), hasLength(1));
    });

    test('ısınma yoksa denemeyle başlar; hepsi atlanırsa doğrudan antrenmana geçilir', () {
      final c = _player([_it(_squat), _it(_curl)], {_squat, _curl});
      expect((c.trialing, c.phase), (true, PlayerPhase.ready));
      c.skipTrial();
      expect(c.item.exercise.id, _curl);
      c.skipItem();
      expect((c.trialing, c.phase, c.itemIndex, c.skippedItems), (false, PlayerPhase.rest, 0, 0));
      expect(c.trialResults, isEmpty);
      expect(c.items.map((i) => i.sets), [3, 3]);
    });

    test('ek denemeden vazgeçilirse ilk sonuç geçerlidir', () {
      final c = _player([_it(_squat)], {_squat});
      _try(c, TrialAnswer.easy);
      c
        ..retryTrial()
        ..skipTrial();
      expect((c.phase, c.trialResults[_squat]!.kg, c.loadAt(0)), (PlayerPhase.review, 4, 4));
    });

    test('ağırlığı kişi seçer: öneri yerine kendi kilosu, isterse bir kez denenir', () {
      final c = _player([_it(_squat)], {_squat});
      _try(c, TrialAnswer.easy);
      c.chooseTrialLoad(12);
      expect((c.advice!.kg, c.advice!.retry), (12, 12));
      c.acceptTrial();
      c.startMain();
      expect(c.load, 12);
    });

    test('evdekiler bilinmiyorsa sayaç ağırlık seçilene kadar bekler', () {
      final events = <PlayerEvent>[];
      final c = _player([_it(_squat)], {_squat}, owned: const [], events: events);
      c
        ..tick()
        ..skip();
      expect((c.needsTrialLoad, c.phase, c.remaining, c.totalSeconds), (true, PlayerPhase.ready, TrialRules.readySeconds, 0));
      expect(events, contains(PlayerEvent.needLoad));
      c
        ..setLoad(6)
        ..tick();
      expect(c.remaining, TrialRules.readySeconds - 1);
      c.skip();
      expect(c.phase, PlayerPhase.work);
    });

    test('evdeki hepsi ağırsa: hafifi eklenir, kişi seçer, kolay harekete geçilir ya da atlanır', () {
      SessionPlayerController open() => _player([_it(_squat), _it(_curl)], {_squat}, owned: const [10, 12]);
      final a = open();
      expect((a.trialTooHeavy, a.load), (true, null));
      a
        ..tick()
        ..skip();
      expect((a.phase, a.remaining), (PlayerPhase.ready, TrialRules.readySeconds), reason: 'karar verilmeden başlamaz');
      a.ownedLoads = [3, 10, 12];
      expect((a.trialTooHeavy, a.load), (false, 3));

      final b = open()..setLoad(10);
      expect((b.trialTooHeavy, b.trialMayBeHeavy), (false, true));
      _try(b, TrialAnswer.failed);
      final n = b.dosage.amount;
      expect(b.advice!.verdict, TrialVerdict.lightest);
      b.acceptTrial(fewer: true);
      expect((b.items[0].dosage.amount, b.items[0].plannedAmount), (n - 2, n));

      final c = open(), easier = c.easierOption!;
      c.easierTrial();
      expect((c.items[0].exercise.id, c.trialing, c.trialResults.length), (easier.id, false, 0));

      final d = open()..skipTrial();
      expect((d.trialing, d.load, d.trialResults.length), (false, null, 0));
    });

    test('geçmişi olan harekette referans tablosu kullanılmaz', () {
      final c = _player([_it(_curl)], {_curl}, owned: const [10, 12])..lastTime = (e) => _log(e.id, 12);
      expect((c.load, c.trialTooHeavy, c.trialMayBeHeavy), (12, false, false));
    });

    test('denemede ağrı: hareket çıkar, sonucu kullanılmaz, diğer denemeye geçilir', () {
      final c = _player([_it(_squat), _it(_curl)], {_squat, _curl});
      _try(c, TrialAnswer.right);
      c.reportDiscomfort();
      expect((c.item.exercise.id, c.trialResults.length, c.replacedSets.length), (_curl, 0, 0));
      expect(c.stoppedForDiscomfort.single.$2, 0);
      _try(c, TrialAnswer.right);
      c
        ..acceptTrial()
        ..startMain();
      expect(c.itemIndex, 1);
      expect(c.removedAt, {0});
    });

    test('denemede bitirilirse ana hareket yapılmış ya da atlanmış sayılmaz', () {
      final c = _player([_it('cat_cow', sets: 1, block: BlockKind.warmup), _it(_squat)], {_squat});
      while (!c.trialing) {
        c.skip();
      }
      c.finishNow();
      expect((c.phase, c.endedAt, c.completedItems), (PlayerPhase.done, 0, 1));
      expect(_logs(c), isEmpty);
    });

    test('ağırlık penceresinden yeniden değerlendirme: ilk setten önce, seansta bir kez', () {
      final c = _player([_it(_squat), _it(_curl)], const {})..plannedLoad = (e) => e.id == _squat ? PlannedLoad(8, at: DateTime(2026, 12, 20)) : null;
      expect(c.canTryNow, isTrue);
      c.tryNow();
      expect((c.trialing, c.load, c.trialCount), (true, 8, 1));
      _try(c, TrialAnswer.right);
      c
        ..acceptTrial()
        ..startMain();
      expect(c.canTryNow, isFalse);
      c
        ..skip()
        ..skip();
      expect(c.phase, PlayerPhase.rest);
      expect(c.canTryNow, isFalse, reason: 'ilk setten sonra');
    });

    test('kamera yalnız tekrar sayar: sayılan tekrar yazılır, sayılamayan uydurulmaz', () {
      final c = _player([_it(_squat)], {_squat})..setCameraMode(true);
      c.skip();
      c.setCameraReps(7);
      c.skip();
      c.answerTrial(TrialAnswer.failed);
      c.acceptTrial();
      expect(c.trialResults[_squat]!.sets.single.reps, 7);
      final blind = _player([_it(_squat)], {_squat})..setCameraMode(true);
      _try(blind, TrialAnswer.right);
      blind.acceptTrial();
      expect(blind.trialResults[_squat]!.sets.single.reps, isNull);
      expect(blind.trialResults[_squat]!.kg, 4, reason: 'ağırlık kişinin cevabına dayanır');
    });
  });

  group('kayıt', () {
    test('deneme başlangıç referansıdır; gerçek antrenman yapılınca onun ağırlığı geçerlidir', () async {
      final p = BodyProfile(), g = BodyProgress(persist: false);
      await p.ready;
      await p.saveTrial(_curl, StartTrial(at: DateTime.now(), kg: 6, sets: const [TrialSet(6, TrialAnswer.right, reps: 12)]), dumbbells: 2);
      expect(p.loadFor(_ex(_curl)).kg, 6);
      expect(g.hasLoadHistory(_curl), isFalse);
      // Öneri 6 kg, kişi 8 kg ile çalıştı: kayıt ve sonraki öneri 8 kg'a dayanır.
      final log = _log(_curl, 8, at: DateTime.now().add(const Duration(minutes: 5)));
      expect(p.loadFor(_ex(_curl), last: log).kg, 8);
      g.exerciseLog.add(log);
      expect(g.hasLoadHistory(_curl), isTrue);
      expect(familyState(_ex(_curl).family!, [log], uxContent.exercises, (e, style, reach) => (8, 12)).lastLoad, 8);
      g.exerciseLog
        ..clear()
        ..add(_log(_curl, 8, source: PerfSource.unverified));
      expect(g.hasLoadHistory(_curl), isFalse, reason: 'kameranın sayamadığı set güvenilir geçmiş değildir');
    });

    test('atlanan ve yapılan denemeler yedekte durur; sonuç sonradan ezilmez', () async {
      final p = BodyProfile();
      await p.ready;
      await p.saveTrial(_curl, StartTrial(at: DateTime(2026, 12, 27), kg: 6, sets: const [TrialSet(4, TrialAnswer.easy), TrialSet(6, TrialAnswer.right, reps: 12)]));
      await p.askedTrials([_curl, _squat]);
      final q = BodyProfile();
      await q.ready;
      await q.applyBackup(p.toBackup());
      expect(q.startTrials.keys, {_curl, _squat});
      expect((q.startTrials[_curl]!.done, q.startTrials[_curl]!.kg, q.startTrials[_curl]!.sets.last.reps), (true, 6, 12));
      expect(q.startTrials[_squat]!.done, isFalse);
      await q.applyBackup({...p.toBackup(), 'trials': {'a': 3, 'b': {'at': 'x'}, 'c': {'at': '2026-12-27', 'kg': -4, 'sets': [1, {'kg': 5, 'a': 'yok'}]}}});
      expect(q.startTrials.keys, {'c'});
      expect((q.startTrials['c']!.kg, q.startTrials['c']!.done), (null, false));
    });
  });

  group('ekran', () {
    late BodyProfile profile;
    late BodyProgress progress;
    void fresh({List<double>? owned = const [1, 2, 3, 4, 5, 6, 8, 10]}) {
      ResumeStore.instance.debugReset();
      profile = BodyProfile()
        ..goals = [Goal.buildMuscle]
        ..equipment = {Equipment.dumbbell}
        ..dumbbells = owned;
      progress = BodyProgress(persist: false);
    }

    setUp(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (c) async => c.method == 'getVoices' ? <Object>[] : 1,
      );
      fresh();
    });

    Future<void> open(WidgetTester t, Widget w, {Size size = const Size(412, 915), Locale locale = const Locale('tr', 'TR'), double text = 1}) async {
      t.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpUx(t, w, access: EvenlyAccess(premium: true), profile: profile, progress: progress, size: size, locale: locale);
      await t.pump(const Duration(milliseconds: 50));
    }

    Future<void> tap(WidgetTester t, Finder f) async {
      await Scrollable.ensureVisible(t.element(f), alignment: 0.5);
      await t.pump();
      await t.tap(f);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    Future<void> close(WidgetTester t) async {
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    }

    // Kapanan ekran profili de kapatır: sonraki açılış kaydedilmiş hâliyle başlar.
    Future<void> reopen(WidgetTester t) async {
      final saved = profile.toBackup();
      await close(t);
      fresh();
      await profile.applyBackup(saved);
    }

    SessionPreviewScreen preview() => SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0);
    SessionPlayerController player(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
    final add = find.byType(StartTrialCard);

    testWidgets('hazır programda eklenen deneme oynatıcıya geçer; kendi seansında bir daha sorulmaz', (t) async {
      await open(t, preview());
      expect(find.text('ev.trial.title'.tr()), findsOneWidget);
      await tap(t, find.text('ev.trial.add'.tr()));
      expect(find.text('ev.trial.added'.tr()), findsOneWidget);
      expect(profile.startTrials, isEmpty, reason: 'antrenman başlamadan hak yanmaz');
      await t.tap(find.text('ev.player.start'.tr()).last);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      final c = player(t);
      expect(profile.startTrials, hasLength(2));
      while (!c.trialing) {
        c.skip();
      }
      await t.pump(const Duration(milliseconds: 500));
      final id = c.item.exercise.id;
      expect(profile.startTrials.keys, contains(id));
      expect(find.text('ev.trial.step'.tr(args: ['1', '2'])), findsOneWidget);
      while (c.phase != PlayerPhase.check) {
        c.skip();
      }
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await tap(t, find.byKey(const ValueKey('trial-right')));
      expect(find.text('ev.trial.fits'.tr()), findsOneWidget);
      final kg = c.advice!.kg;
      await tap(t, find.text('ev.player.easeTo'.tr(args: [kgLabel(kg, 'tr')])));
      expect(profile.startTrials[id]!.kg, kg);
      expect(profile.plannedLoads[id]!.kg, kg);
      c.skipTrial();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('ev.trial.review'.tr()), findsOneWidget);
      await tap(t, find.descendant(of: find.byType(TrialView), matching: find.byType(LoadChip)).first);
      await t.enterText(find.byType(TextField), '12');
      await t.pump();
      await tap(t, find.text('ev.common.save'.tr()));
      await tap(t, find.text('ev.trial.start'.tr()));
      expect((c.trialing, c.load), (false, 12));
      expect(progress.exerciseLog, isEmpty);
      await reopen(t);

      await open(t, CustomSessionScreen(firstExerciseId: id));
      expect(find.text('ev.trial.title'.tr()), findsNothing);
      expect(find.descendant(of: find.byType(PlannedLoadChip), matching: find.text('12 kg')), findsOneWidget);
      await tap(t, find.byType(PlannedLoadChip).first);
      expect(find.text('ev.trial.reference'.tr(args: [kgLabel(kg, 'tr')])), findsOneWidget, reason: 'gerçek kayıt yokken referans deneme');
      await tap(t, find.text('ev.trial.again'.tr()));
      expect(find.descendant(of: add, matching: find.text('ev.trial.added'.tr())), findsOneWidget);
      await close(t);
    });

    testWidgets('"Kendim seçerim" kartı kapatır; başlayıp atlayan da bir daha görmez, zorunlu değildir', (t) async {
      await open(t, preview());
      await tap(t, find.text('ev.trial.own'.tr()));
      expect(profile.startTrials, hasLength(2));
      expect(find.text('ev.trial.add'.tr()), findsNothing, reason: 'aynı seansta başka hareketle yeniden sorulmaz');
      await reopen(t);

      await open(t, preview());
      await t.tap(find.text('ev.player.start'.tr()).last);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.pump(const Duration(seconds: 1));
      expect(player(t).trialing, isFalse);
      await close(t);
    });

    testWidgets('evdeki dambıllar sorulmadıysa deneme eklenirken bir kez sorulur', (t) async {
      fresh(owned: null);
      await open(t, CustomSessionScreen(firstExerciseId: _curl));
      await tap(t, find.text('ev.trial.add'.tr()));
      expect(find.text('ev.load.kindPair'.tr()), findsOneWidget);
      Navigator.of(t.element(find.text('ev.load.kindPair'.tr()))).pop();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('ev.trial.added'.tr()), findsOneWidget);
      await tap(t, find.text('ev.trial.remove'.tr()));
      expect(find.text('ev.trial.add'.tr()), findsOneWidget);
      await close(t);
    });

    testWidgets('gerçek geçmişi olan hareket için deneme önerilmez', (t) async {
      progress.exerciseLog.add(_log(_curl, 8));
      await open(t, CustomSessionScreen(firstExerciseId: _curl));
      expect(find.text('ev.trial.title'.tr()), findsNothing);
      await close(t);
    });

    testWidgets('deneme sorusunda ağrı ayrı akışa gider; geri tuşu duraklatır', (t) async {
      await open(t, SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'a'}), items: [_it(_squat), _it(_curl)]), trials: const {_squat}));
      final c = player(t);
      c
        ..skip()
        ..skip();
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      await tap(t, find.text('ev.pain.button'.tr()));
      expect(c.paused, isTrue);
      expect(find.byKey(const ValueKey('trial-right')).hitTestable(), findsNothing);
      await close(t);
    });

    testWidgets('evdeki hepsi ağırsa hiçbiri önerilmez; daha hafifi eklenince deneme sürer', (t) async {
      fresh(owned: const [8, 10]);
      await open(t, SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'a'}), items: [_it(_squat), _it(_curl)]), trials: const {_squat}));
      final c = player(t);
      expect(find.text('ev.trial.tooHeavySub'.tr(args: ['4\u00A0kg', '8\u00A0kg'])), findsOneWidget);
      expect(find.text('ev.player.easeMove'.tr(args: [c.easierOption!.name.of('tr')])), findsOneWidget);
      expect(find.text('ev.trial.skip'.tr()).hitTestable(), findsOneWidget);
      await tap(t, find.text('ev.trial.addLighter'.tr()));
      await tap(t, find.descendant(of: find.byType(DumbbellKindForm), matching: find.text('4 kg')));
      await tap(t, find.text('ev.common.save'.tr()));
      expect(profile.dumbbells, contains(4));
      expect((c.load, c.trialTooHeavy), (4, false));
      expect(find.byType(TrialView), findsNothing);
      await close(t);
    });

    testWidgets('evdeki hepsi ağırsa kişi yine kendi ağırlığını seçebilir', (t) async {
      fresh(owned: const [8, 10]);
      await open(t, SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'a'}), items: [_it(_squat), _it(_curl)]), trials: const {_squat}));
      await tap(t, find.text('ev.trial.pickOwn'.tr()));
      await t.enterText(find.byType(TextField), '8');
      await t.pump();
      await tap(t, find.text('ev.common.save'.tr()));
      expect(player(t).load, 8);
      expect(find.text('ev.trial.heavyHint'.tr()), findsOneWidget);
      await close(t);
    });

    for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('küçük ekranda taşma yok: ${locale.languageCode}', (t) async {
        for (final (size, text) in const [(Size(320, 640), 1.5), (Size(320, 640), 1.0), (Size(360, 640), 1.3), (Size(412, 915), 1.0)]) {
          final where = '$size $text';
          fresh();
          await open(t, preview(), size: size, locale: locale, text: text);
          await t.drag(find.byType(ListView).first, const Offset(0, -300));
          await t.pump(const Duration(milliseconds: 300));
          expect(t.takeException(), isNull, reason: '$where kart');
          await tap(t, find.text('ev.trial.add'.tr()));
          expect(t.takeException(), isNull, reason: '$where eklendi');
          await close(t);

          for (final (owned, a) in const [([4.0, 5.0], TrialAnswer.easy), ([4.0, 20.0], TrialAnswer.easy), ([10.0], TrialAnswer.failed), (<double>[], TrialAnswer.hard)]) {
            fresh(owned: owned);
            final items = [_it(_squat), _it(_row), _it('dumbbell_lying_triceps_extension')];
            await open(t, SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'a'}), items: items), trials: const {_squat}), size: size, locale: locale, text: text);
            final c = player(t);
            expect(t.takeException(), isNull, reason: '$where hazırlık');
            if (owned.isEmpty) c.setLoad(6);
            if (c.trialTooHeavy) {
              expect(find.text('ev.trial.addLighter'.tr()), findsOneWidget);
              expect(find.text('ev.trial.skip'.tr()).hitTestable(), findsOneWidget, reason: where);
              c.setLoad(10);
            }
            c
              ..skip()
              ..skip();
            await t.pump();
            await t.pump(const Duration(milliseconds: 500));
            expect(t.takeException(), isNull, reason: '$where soru');
            await tap(t, find.byKey(ValueKey('trial-${a.name}')));
            expect(t.takeException(), isNull, reason: '$where sonuç ${a.name}');
            if (c.advice!.retry != null) {
              c.retryTrial();
              await t.pump();
              await t.pump(const Duration(milliseconds: 500));
              expect(t.takeException(), isNull, reason: '$where ek deneme');
              c
                ..skip()
                ..skip()
                ..answerTrial(TrialAnswer.right);
            }
            c.acceptTrial();
            await t.pump();
            await t.pump(const Duration(milliseconds: 500));
            expect(t.takeException(), isNull, reason: '$where ağırlıklar');
            await tap(t, find.text('ev.trial.start'.tr()));
            expect(c.trialing, isFalse);
            await close(t);
          }
        }
      });
    }
  });
}
