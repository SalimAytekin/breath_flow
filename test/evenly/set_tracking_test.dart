import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_logs.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/body/ui/set_entry.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Gerçek takip: seti kişi bitirir, yapılan tekrar ve ağırlık yazılır,
/// "geçen sefer" gösterilir. Eski kayıtlar bozulmaz, yolculuğun hesabı değişmez.
final _at = DateTime(2026, 12, 20, 18);

BuiltItem _it(String id, {int sets = 2, int rest = 40, BlockKind block = BlockKind.main}) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: rest);
}

SessionPlayerController _player(List<BuiltItem> items) => SessionPlayerController(items: items, library: uxContent.exercises);

void _ticks(SessionPlayerController c, int n) {
  for (var i = 0; i < n; i++) {
    c.tick();
  }
}

/// Seti (gerekirse iki tarafıyla) başlatıp bitirir.
void _set(SessionPlayerController c) {
  if (c.phase != PlayerPhase.work) c.skip();
  if (c.dosage.perSide) {
    c.skip();
    c.skip();
  }
  c.skip();
}

ExerciseLog _log(String id, List<SetResult> sets, {DateTime? at, bool offPlan = false, bool discomfort = false}) => ExerciseLog(
  exerciseId: id,
  at: at ?? _at,
  index: 0,
  setsPlanned: 3,
  setsDone: sets.length,
  target: 12,
  done: ExerciseLog.averageOf(sets),
  loadKg: mainLoad(sets),
  sets: sets,
  offPlan: offPlan,
  discomfort: discomfort,
);

void main() {
  setUpAll(uxSetUpAll);

  group('oynatıcı', () {
    test('ana harekette tempo hedefte durur ama set bitmez; kişi bitirince dinlenmeye geçer', () {
      final events = <PlayerEvent>[];
      final it = _it('push_up');
      final c = SessionPlayerController(items: [it], onEvent: (e, _) => events.add(e));
      _ticks(c, 3 + it.dosage.amount * it.dosage.secondsPerRep + 40);
      expect(c.phase, PlayerPhase.work);
      expect(c.reps, it.dosage.amount, reason: 'tempo hedeften fazlasını yapılmış gibi saymaz');
      expect(c.targetMet, isTrue);
      expect(events.where((e) => e == PlayerEvent.targetMet), hasLength(1));
      c.skip();
      expect(c.phase, PlayerPhase.rest);
      expect(c.results[0], [SetResult(it.dosage.amount, source: PerfSource.self)]);
    });

    test('esneklik ve eklem hareketi ana bölümde de kendiliğinden akar', () {
      final it = _it('cat_cow', sets: 1);
      expect(userEndsSet(it), isFalse);
      final c = _player([it]);
      _ticks(c, 3 + it.dosage.workSeconds + SessionPlayerController.sideSwitchSeconds + 5);
      expect(c.phase, PlayerPhase.done);
    });

    test('iki taraflı harekette ilk taraf rehberle geçer, seti ikinci tarafta kişi bitirir', () {
      final it = _it('split_squat', sets: 1);
      expect(it.dosage.perSide, isTrue);
      final c = _player([it]);
      _ticks(c, 3 + it.dosage.amount * it.dosage.secondsPerRep);
      expect(c.restIsSideSwitch, isTrue);
      _ticks(c, 200);
      expect(c.phase, PlayerPhase.work);
      expect(c.side, 1);
      c.skip();
      expect(c.phase, PlayerPhase.done);
    });

    test('kamera sayarken hedefte set biter (telefon uzakta)', () {
      final c = _player([_it('squat')])..setCameraMode(true);
      c.skip();
      c.setCameraReps(c.dosage.amount);
      expect(c.phase, PlayerPhase.rest);
    });

    test('dinlenmede tekrar ve ağırlık düzeltilir; ağırlık sonraki sete taşınır, tekrar taşınmaz', () {
      final it = _it('dumbbell_biceps_curl', sets: 3);
      final c = _player([it]);
      _set(c);
      expect(c.editable!.$3.kg, isNull, reason: 'bilinmeyen ağırlık uydurulmaz');
      c.editLastSet(amount: 9, kg: 7.5);
      _set(c);
      expect(c.results[0], [
        const SetResult(9, kg: 7.5, dumbbells: 2, source: PerfSource.self),
        SetResult(it.dosage.amount, kg: 7.5, dumbbells: 2, source: PerfSource.self),
      ]);
      c.skip();
      expect(c.editable, isNull, reason: 'sonraki set başlayınca önceki elle değişmez');
    });

    test('hareketler arasında dinlenirken düzeltme biten harekete yazılır', () {
      final c = _player([_it('push_up', sets: 1), _it('dumbbell_row', sets: 1)]);
      _set(c);
      expect(c.itemIndex, 1);
      c.editLastSet(amount: 7);
      expect(c.results[0]!.single.amount, 7);
      expect(c.results[1], isNull);
    });

    test('ağırlık: seçilen, yoksa önerilen, yoksa geçen seferki', () {
      final c = _player([_it('dumbbell_row'), _it('push_up')]);
      expect(c.load, isNull);
      c.lastTime = (e) => _log(e.id, const [SetResult(10, kg: 8)]);
      expect(c.load, 8);
      c.suggestedLoad = (e) => 10;
      expect(c.load, 10);
      c.setLoad(12);
      expect(c.load, 12);
      expect(c.loadAt(1), isNull, reason: 'ağırlıksız harekette kilo yoktur');
    });

    test('ağırlıklı hareketle başlayan seansta hazırlık daha uzun', () {
      expect(_player([_it('dumbbell_row')]).remaining, SessionPlayerController.loadReadySeconds);
      expect(_player([_it('push_up')]).remaining, SessionPlayerController.readySeconds);
    });

    test('unutulan telefon çalışma süresini şişirmez', () {
      final it = _it('push_up', sets: 1);
      final c = _player([it]);
      _ticks(c, 3 + 3600);
      expect(c.workSeconds, it.dosage.amount * it.dosage.secondsPerRep * 3);
    });
  });

  group('kayıt', () {
    test('gerçek tekrar ve ağırlık yazılır; ortalama aşağı yuvarlanır', () {
      final c = _player([_it('dumbbell_row', sets: 3)]);
      for (final (n, kg) in const [(12, 10.0), (12, 10.0), (11, 12.0)]) {
        _set(c);
        c.editLastSet(amount: n, kg: kg);
      }
      final l = logsFromPlayer(c, index: 0, at: _at).single;
      expect(l.sets, [for (final (n, kg) in const [(12, 10.0), (12, 10.0), (11, 12.0)]) SetResult(n, kg: kg, dumbbells: 1, source: PerfSource.self)]);
      expect(l.done, 11);
      expect(l.loadKg, 10, reason: 'en çok sette kullanılan');
      expect(l.setsDone, 3);
    });

    test('kendiliğinden akan harekette tekrar "yapıldı" diye yazılmaz', () {
      final c = _player([_it('cat_cow', sets: 1)])..skip();
      c.skip();
      final l = logsFromPlayer(c, index: 0, at: _at).single;
      expect(l.sets, isEmpty);
      expect(logsFromPlayer(c, index: 0, at: _at, offPlan: true), isEmpty);
    });

    test('kendi seansında ve hazır programda yapılanlar yazılır; ağrı da yazılır ama set saymaz', () {
      final c = _player([_it('push_up', sets: 2), _it('squat', sets: 2), _it('plank', sets: 1)]);
      _set(c);
      c.reportDiscomfort();
      _set(c);
      c.finishNow();
      final logs = logsFromPlayer(c, index: 0, at: _at, offPlan: true);
      expect(logs.map((l) => l.exerciseId).toSet(), {'push_up', 'squat'});
      expect(logs.every((l) => l.offPlan), isTrue);
      final pain = logs.where((l) => l.discomfort).single;
      expect((pain.exerciseId, pain.setsDone), ('push_up', 0));
      expect(pain.sets, isEmpty);
    });

    test('yarıda kolaylaştırılan hareketin yapılmış setleri kaybolmaz, yolculuğun hesabına girmez', () {
      final c = _player([_it('push_up', sets: 3)]);
      _set(c);
      expect(c.makeEasier(), isTrue);
      final easy = c.item.exercise.id;
      _set(c);
      final logs = logsFromPlayer(c, index: 0, at: _at);
      expect(logs.firstWhere((l) => l.exerciseId == 'push_up').offPlan, isTrue);
      expect(logs.firstWhere((l) => l.exerciseId == easy).offPlan, isFalse);
      expect(logs.map((l) => l.key).toSet(), hasLength(logs.length));
    });

    test('JSON: eski kayıt aynen okunur; yeni alanlar geri döner', () {
      final old = {'ex': 'squat', 'at': _at.toIso8601String(), 'i': 2, 'sp': 3, 'sd': 3, 't': 12, 'd': 12, 'kg': 8, 'e': 'right'};
      final l = ExerciseLog.fromJson(old)!;
      expect(l.sets, isEmpty);
      expect(l.offPlan, isFalse);
      expect(l.loadKg, 8);
      expect(l.fullyDone, isTrue);
      expect(l.toJson(), old);

      for (final sets in const [
        [SetResult(12, kg: 10), SetResult(9, kg: 10)],
        [SetResult(12, kg: 10), SetResult(9, kg: 12.5), SetResult(8, kg: 12.5)],
        [SetResult(12), SetResult(9, kg: 5)],
        [SetResult(12), SetResult(11)],
      ]) {
        final j = _log('dumbbell_row', sets, offPlan: true).toJson();
        final back = ExerciseLog.fromJson(j)!;
        expect(back.sets, sets);
        expect(back.offPlan, isTrue);
      }
    });

    test('yolculuğun hesabı kendi seanslarını görmez; "geçen sefer" hepsini görür', () async {
      final p = BodyProgress(persist: false)..journeyAt = _at.subtract(const Duration(days: 30));
      await p.recordExerciseLogs([
        _log('push_up', const [SetResult(12)], at: _at),
        _log('push_up', const [SetResult(20)], at: _at.add(const Duration(days: 1)), offPlan: true),
      ]);
      expect(p.journeyHistory().log.map((l) => l.done), [12]);
      expect(p.lastResult('push_up')!.sets.single.amount, 20);
    });

    test('"geçen sefer": gerçek sonucu olmayan eski kayıttan tekrar gösterilmez, ağrılı kayıt atlanır', () async {
      final p = BodyProgress(persist: false);
      final old = ExerciseLog(exerciseId: 'squat', at: _at, index: 0, setsPlanned: 3, setsDone: 3, target: 12, done: 12);
      await p.recordExerciseLogs([old]);
      expect(p.lastResult('squat'), isNull);
      await p.recordExerciseLogs([
        _log('dumbbell_row', const [SetResult(10, kg: 8)]),
        _log('dumbbell_row', const [SetResult(4, kg: 14)], at: _at.add(const Duration(days: 2)), discomfort: true),
      ]);
      expect(p.lastResult('dumbbell_row')!.loadKg, 8);
      expect(p.recentLoads(where: (_) => true), [14, 8]);
    });

    test('yarım seans: bitmiş hareketlerin sonuçları devam kaydında durur, geçmişe yazılınca oradan silinir', () async {
      SharedPreferences.setMockInitialValues({});
      final store = ResumeStore();
      final items = [_it('push_up'), _it('squat'), _it('plank')];
      final p = ResumePoint(
        key: 'k',
        title: const LText({'tr': 'a', 'en': 'a'}),
        items: items,
        itemIndex: 1,
        seconds: 60,
        workSeconds: 40,
        completedItems: 1,
        savedAt: DateTime.now(),
        logs: [_log('push_up', const [SetResult(12), SetResult(8)])],
      );
      await store.save(p);
      await store.load();
      expect(store.point(uxContent.exercises)!.logs.single.sets, const [SetResult(12), SetResult(8)]);
      await store.attachRecord('k', DateTime.now());
      expect(store.point(uxContent.exercises)!.logs, isEmpty, reason: 'iki kez yazılmaz');
    });
  });

  group('ekran', () {
    late BodyProgress progress;
    setUp(() {
      SharedPreferences.setMockInitialValues({
        for (final id in ['safety', 'camera']) EvIntro.key(id): true,
      });
      ResumeStore.instance.debugReset();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (c) async => c.method == 'getVoices' ? <Object>[] : 1,
      );
      progress = BodyProgress(persist: false);
    });

    Future<void> open(WidgetTester t, List<BuiltItem> items, {Size size = const Size(412, 915), double text = 1, Locale locale = const Locale('tr', 'TR'), bool ready = true}) async {
      t.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpUx(
        t,
        SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'Kendi seansım', 'en': 'Mine'}), items: items)),
        access: EvenlyAccess(premium: true),
        progress: progress,
        size: size,
        locale: locale,
      );
      await t.pump(const Duration(milliseconds: 50));
      if (ready) await tapReady(t);
    }

    Future<void> tap(WidgetTester t, String text) async {
      await t.tap(find.text(text).last);
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
    }

    Future<void> wait(WidgetTester t, int s) async {
      for (var i = 0; i < s; i++) {
        await t.pump(const Duration(seconds: 1));
      }
    }

    testWidgets('kendi seansı: tekrar ve ağırlık dinlenmede yazılır, son set özette düzeltilir, geçmişe gerçek sayı girer', (t) async {
      await progress.recordExerciseLogs([
        _log('dumbbell_biceps_curl', const [SetResult(12, kg: 7.5), SetResult(10, kg: 7.5)], at: DateTime.now().subtract(const Duration(days: 1)), offPlan: true),
      ]);
      await open(t, [_it('dumbbell_biceps_curl')]);
      expect(find.text('Dünkü sen: 7,5 kg × 12'), findsOneWidget);
      expect(find.byType(LoadChip), findsOneWidget);
      await tap(t, 'ev.player.startNow'.tr());
      await wait(t, 30);
      await tap(t, 'ev.player.doneSet'.tr());
      final entry = find.byType(SetEntry);
      expect(entry, findsOneWidget);
      await t.tap(find.descendant(of: entry, matching: find.byIcon(Icons.remove_rounded)).first); // tekrar −1
      await t.pump();
      await t.tap(find.descendant(of: entry, matching: find.byIcon(Icons.add_rounded)).last); // +1 kg
      await t.pump();
      await tap(t, 'ev.player.startNow'.tr());
      expect(find.textContaining('8,5 kg'), findsWidgets, reason: 'ağırlık sonraki sette de görünür');
      expect(find.text('Dünkü sen: 7,5 kg × 10'), findsOneWidget, reason: 'aynı setin geçen seferki sonucu');
      await wait(t, 30);
      await tap(t, 'ev.player.doneSet'.tr());
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(SessionSummaryScreen), findsOneWidget);
      await t.tap(find.descendant(of: find.byType(SetEntry), matching: find.byIcon(Icons.add_rounded)).first);
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      final l = progress.exerciseLog.last;
      final target = uxContent.exercise('dumbbell_biceps_curl')!.dosage.amount;
      expect(l.sets, [for (final n in [target - 1, target + 1]) SetResult(n, kg: 8.5, dumbbells: 2, source: PerfSource.self)]);
      expect(l.offPlan, isTrue);
      expect(progress.exerciseLog, hasLength(2), reason: 'düzeltme yeni kayıt açmaz');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('ağırlık penceresi açıkken sayaç durur; yazılan ondalık kilo kaydedilir', (t) async {
      await open(t, [_it('dumbbell_row')]);
      final c = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
      await tap(t, 'ev.load.add'.tr());
      expect(c.paused, isTrue);
      final left = c.remaining;
      await wait(t, 5);
      expect(c.remaining, left);
      await t.enterText(find.byType(TextField), '12,5');
      await t.pump();
      await tap(t, 'ev.common.save'.tr());
      expect(c.load, 12.5);
      expect(c.paused, isFalse);
      expect(find.text('12,5 kg'), findsWidgets);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('pencere seçim yapılmadan kapanırsa ağırlık uydurulmaz, sayaç sürer', (t) async {
      await open(t, [_it('dumbbell_row')]);
      final c = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
      await tap(t, 'ev.load.add'.tr());
      await t.tapAt(const Offset(200, 40));
      await t.pump();
      await t.pump(const Duration(milliseconds: 600));
      await t.pump();
      expect(find.byType(TextField), findsNothing);
      expect(c.load, isNull);
      expect(c.paused, isFalse);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('küçük ekran ve büyük yazıda taşma ya da kesilme yok: ${locale.languageCode}', (t) async {
        for (final (size, text) in const [(Size(320, 640), 1.5), (Size(320, 640), 1.0), (Size(360, 640), 1.3), (Size(360, 800), 1.5), (Size(412, 915), 1.0)]) {
          // Her açılış kendi kaydıyla (ekran kapanınca kayıt da kapanır).
          progress = BodyProgress(persist: false);
          await progress.recordExerciseLogs([
            for (final id in ['dumbbell_single_leg_rdl', 'dumbbell_lying_triceps_extension'])
              _log(id, const [SetResult(12, kg: 17.5), SetResult(12, kg: 17.5), SetResult(10, kg: 20)], offPlan: true),
          ]);
          await open(t, [_it('dumbbell_single_leg_rdl', sets: 1), _it('dumbbell_lying_triceps_extension')], size: size, text: text, locale: locale);
          final at = '$size $text';
          void check(String where) {
            expect(t.takeException(), isNull, reason: '$at $where');
            final panel = t.getRect(find.byKey(const ValueKey('player-pause')));
            for (final e in find.descendant(of: find.byType(SessionPlayerView), matching: find.byType(Text)).evaluate()) {
              final r = t.getRect(find.byWidget(e.widget));
              expect(r.left >= -0.5 && r.right <= size.width + 0.5, isTrue, reason: '$at $where ${(e.widget as Text).data} $r');
            }
            for (final e in [find.byType(SetEntry), find.byType(LoadChip)]) {
              if (e.evaluate().isNotEmpty) expect(t.getRect(e).bottom, lessThanOrEqualTo(panel.top), reason: '$at $where');
            }
          }

          check('hazırlık');
          await tap(t, 'ev.player.startNow'.tr());
          check('tekrar');
          await tap(t, 'ev.player.doneSet'.tr());
          await tap(t, 'ev.player.startNow'.tr());
          await tap(t, 'ev.player.doneSet'.tr());
          expect(find.byType(SetEntry), findsOneWidget);
          expect(find.byType(LoadChip), findsOneWidget);
          check('dinlenme');
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 2));
        }
      });
    }
  });
}
