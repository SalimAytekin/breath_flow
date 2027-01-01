import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/strength.dart';
import 'package:breathe_flow/features/body/ui/player_gauges.dart';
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

/// "Geçmişteki senle yarış": karşılaştırma, oynatıcıdaki işaret, set sonu ve özet.
final _day = DateTime(2026, 12, 20, 18);

ExerciseLog _log(String id, List<SetResult> sets, {int daysAgo = 3, DateTime? at, RepStyle style = RepStyle.normal, bool timed = false, bool discomfort = false}) {
  return ExerciseLog(
    exerciseId: id,
    at: at ?? _day.subtract(Duration(days: daysAgo)),
    index: 0,
    setsPlanned: sets.length,
    setsDone: sets.length,
    target: 10,
    done: ExerciseLog.averageOf(sets),
    sets: sets,
    loadKg: mainLoad(sets),
    style: style,
    timed: timed,
    offPlan: true,
    discomfort: discomfort,
  );
}

SetRace? _race(List<ExerciseLog> before, {int set = 0, RepStyle style = RepStyle.normal, bool timed = false, bool loaded = false}) =>
    SetRace.of(before, 'push_up', set: set, style: style, timed: timed, loaded: loaded);

void main() {
  setUpAll(uxSetUpAll);

  group('karşılaştırma', () {
    test('ilk kez yapılanda yarış yoktur', () {
      expect(_race(const []), isNull);
      expect(_race([_log('squat', const [SetResult(12)])]), isNull);
    });

    test('rakip geçen seferin aynı seti; fazla sette sonuncusu', () {
      final h = [_log('push_up', const [SetResult(14)], daysAgo: 9), _log('push_up', const [SetResult(11), SetResult(9)])];
      expect(_race(h)!.last, const SetResult(11));
      expect(_race(h, set: 1)!.last, const SetResult(9));
      expect(_race(h, set: 4)!.last, const SetResult(9));
      expect(_race(h)!.best, const SetResult(14));
      expect(_race(h)!.lastTop, const SetResult(11));
    });

    test('yavaş tekrar, süreli set, ağırlıksız set ve ağrılı gün yarışa girmez', () {
      final h = [
        _log('push_up', const [SetResult(8)], daysAgo: 9),
        _log('push_up', const [SetResult(20)], style: RepStyle.values.firstWhere((s) => s != RepStyle.normal)),
        _log('push_up', const [SetResult(40)], timed: true),
        _log('push_up', const [SetResult(12, kg: 10)]),
        _log('push_up', const [SetResult(25)], discomfort: true),
      ];
      expect(_race(h)!.best, const SetResult(8));
      expect(_race(h, loaded: true)!.best, const SetResult(12, kg: 10));
    });

    test('rekor, geçen seferi geçme ve sessizlik', () {
      final r = _race([_log('push_up', const [SetResult(14)], daysAgo: 9), _log('push_up', const [SetResult(11)])])!;
      expect(r.win(const SetResult(16))!.record, isTrue);
      expect(r.win(const SetResult(16))!.change!.value, 2);
      final better = r.win(const SetResult(13))!;
      expect((better.record, better.change!.value), (false, 2));
      expect(r.win(const SetResult(11)), isNull);
      expect(r.win(const SetResult(7)), isNull, reason: 'kötü gün söylenmez');
    });

    test('aynı antrenmanda rekor iki kez söylenmez; geçen seferi geçmek söylenir', () {
      final r = _race([_log('push_up', const [SetResult(11), SetResult(9)])], set: 1)!;
      final w = r.win(const SetResult(12), earlier: const [SetResult(13)])!;
      expect((w.record, w.change!.value), (false, 3));
    });

    test('daha hafifle çok daha fazla tekrar rekor olabilir ama artış diye kilo farkı yazılmaz', () {
      final r = _race([_log('push_up', const [SetResult(5, kg: 10)])], loaded: true)!;
      final w = r.win(const SetResult(20, kg: 8))!;
      expect((w.record, w.change), (true, null));
      expect(r.win(const SetResult(5, kg: 12))!.change!.isKg, isTrue);
    });

    test('antrenmanın rekorları: rekor önce, hareket başına bir, esneme ve ilk kez yapılan yok', () {
      final before = [
        _log('push_up', const [SetResult(10), SetResult(9)]),
        _log('squat', const [SetResult(20)], daysAgo: 9),
        _log('squat', const [SetResult(12)]),
      ];
      final now = [
        _log('squat', const [SetResult(15)], daysAgo: 0),
        _log('push_up', const [SetResult(9), SetResult(12)], daysAgo: 0),
        _log('push_up', const [SetResult(11)], at: _day.add(const Duration(minutes: 5))),
        _log('glute_bridge', const [SetResult(15)], daysAgo: 0),
      ];
      final w = sessionWins(now, before, uxContent.exercises);
      expect([for (final (l, x) in w) (l.exerciseId, x.from.amount, x.to.amount, x.record)], [('push_up', 10, 12, true), ('squat', 12, 15, false)]);
    });
  });

  testWidgets('yazılar dört dilde', (t) async {
    for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      await pumpUx(t, const SizedBox(), locale: l);
      final now = DateTime(2026, 12, 25, 0, 30);
      final all = {
        for (final d in [0, 1, 3, 13, 14, 40]) pastYouLabel('12', DateTime(2026, 12, 25 - d, 23, 50), now: now),
        pastYouLabel('12', null, now: now),
      };
      expect(all, hasLength(6), reason: '$all');
      expect(all.any((s) => s.contains('{}') || s.contains('ev.')), isFalse, reason: '$all');
      if (l.languageCode == 'tr') {
        expect(all, containsAll(['Geçen sefer: 12', 'Dünkü sen: 12', '3 gün önceki sen: 12', '2 hafta önceki sen: 12', '5 hafta önceki sen: 12']));
        expect(winLabel(const SetWin(SetResult(10), SetResult(12), record: true), 'tr'), 'Yeni rekor: +2 tekrar');
        expect(winLabel(const SetWin(SetResult(10, kg: 10), SetResult(10, kg: 12.5), record: false), 'tr'), 'Geçen sefere göre +2,5 kg');
        expect(winLabel(const SetWin(SetResult(5, kg: 10), SetResult(20, kg: 8), record: true), 'tr'), 'Yeni rekor');
      }
    }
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

    BuiltItem item(String id, int amount, {int sets = 2}) {
      final e = uxContent.exercise(id)!, d = e.dosage;
      return BuiltItem(exercise: e, block: BlockKind.main, sets: sets, restSeconds: 60, dosage: Dosage(type: d.type, amount: amount, perSide: d.perSide, secondsPerRep: d.secondsPerRep));
    }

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

    SessionPlayerController c(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
    DateTime ago(int days) => DateTime.now().subtract(Duration(days: days));

    testWidgets('işaret geçen seferin yerinde; set sonunda rekor yazar, düzeltince silinir; özet farkı gösterir', (t) async {
      await progress.recordExerciseLogs([_log('push_up', const [SetResult(8), SetResult(8)], at: ago(3))]);
      await open(t, [item('push_up', 10)]);
      expect(find.text('3 gün önceki sen: 8 tekrar'), findsOneWidget);
      await tap(t, 'ev.player.startNow'.tr());
      expect(t.widget<PlayerGauge>(find.byType(PlayerGauge)).rival, closeTo(0.8, 0.001));
      expect(c(t).rivalReps, 8);
      await wait(t, 40);
      expect(find.text('ev.player.passed'.tr()), findsNothing, reason: 'tempo sayacı kişiyi görmez: geçtiği iddia edilmez');
      await tap(t, 'ev.player.doneSet'.tr());
      expect(find.text('Yeni rekor: +2 tekrar'), findsOneWidget);
      final minus = find.descendant(of: find.byType(SetEntry), matching: find.byIcon(Icons.remove_rounded)).first;
      await t.tap(minus);
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Yeni rekor: +1 tekrar'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await t.tap(minus);
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(c(t).editable!.$3.amount, 6);
      expect(find.textContaining('rekor'), findsNothing);
      expect(find.textContaining('Geçen sefere göre'), findsNothing);
      await tap(t, 'ev.player.startNow'.tr());
      await wait(t, 40);
      await tap(t, 'ev.player.doneSet'.tr());
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(SessionSummaryScreen), findsOneWidget);
      expect(find.text('ev.summary.win.record'.tr()), findsOneWidget);
      expect(find.text('8 → 10 tekrar'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('ilk kez yapılanda ne işaret ne rekor; geride kalınan gün sessiz', (t) async {
      await progress.recordExerciseLogs([_log('squat', const [SetResult(30)], at: ago(3))]);
      await open(t, [item('push_up', 10, sets: 1), item('squat', 10, sets: 1)]);
      expect(find.textContaining('önceki sen'), findsNothing);
      await tap(t, 'ev.player.startNow'.tr());
      expect(t.widget<PlayerGauge>(find.byType(PlayerGauge)).rival, isNull);
      await wait(t, 40);
      await tap(t, 'ev.player.doneSet'.tr());
      expect(find.byIcon(Icons.emoji_events_rounded), findsNothing);
      await tap(t, 'ev.player.startNow'.tr());
      expect(c(t).rivalReps, isNull, reason: 'bugünün hedefinden çok: çizgi hedefin dışında kalırdı');
      expect(find.text('3 gün önceki sen: 30 tekrar'), findsOneWidget);
      await wait(t, 40);
      await tap(t, 'ev.player.doneSet'.tr());
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(SessionSummaryScreen), findsOneWidget);
      expect(find.byIcon(Icons.emoji_events_rounded), findsNothing);
      expect(find.byIcon(Icons.trending_up_rounded), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('ağırlık değişince çizgi kalkar', (t) async {
      await progress.recordExerciseLogs([_log('dumbbell_biceps_curl', const [SetResult(8, kg: 10)], at: ago(1))]);
      await open(t, [item('dumbbell_biceps_curl', 10)]);
      await tap(t, 'ev.player.startNow'.tr());
      expect(find.text('Dünkü sen: 10 kg × 8'), findsOneWidget);
      expect(c(t).rivalReps, 8);
      c(t).setLoad(12);
      await t.pump();
      expect(c(t).rivalReps, isNull);
      await wait(t, 40);
      await tap(t, 'ev.player.doneSet'.tr());
      expect(find.text('Yeni rekor: +2 kg'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });

    for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('küçük ekran ve büyük yazıda rekor satırı sığar: ${locale.languageCode}', (t) async {
        for (final (size, text) in const [(Size(320, 640), 1.5), (Size(320, 640), 1.0), (Size(360, 640), 1.3), (Size(412, 915), 1.5)]) {
          progress = BodyProgress(persist: false);
          await progress.recordExerciseLogs([_log('dumbbell_lying_triceps_extension', const [SetResult(3, kg: 17.5), SetResult(3, kg: 17.5)], at: ago(40))]);
          await open(t, [item('dumbbell_lying_triceps_extension', 12)], size: size, text: text, locale: locale);
          await tap(t, 'ev.player.startNow'.tr());
          void check(String where) {
            expect(t.takeException(), isNull, reason: '$size $text $where');
            final panel = t.getRect(find.byKey(const ValueKey('player-pause')));
            final view = find.byType(SessionPlayerView);
            final texts = [for (final e in find.descendant(of: view, matching: find.byType(Text)).evaluate()) ((e.widget as Text).data, t.getRect(find.byWidget(e.widget)))];
            for (final (s, r) in texts) {
              expect(r.left >= -0.5 && r.right <= size.width + 0.5, isTrue, reason: '$size $text $where "$s" $r');
            }
            for (final f in [find.byType(SetEntry), find.byIcon(Icons.emoji_events_rounded)]) {
              if (f.evaluate().isNotEmpty) expect(t.getRect(f).bottom, lessThanOrEqualTo(panel.top), reason: '$size $text $where');
            }
            for (var i = 0; i < texts.length; i++) {
              for (var j = i + 1; j < texts.length; j++) {
                final o = texts[i].$2.intersect(texts[j].$2);
                expect(o.width > 1.5 && o.height > 1.5, isFalse, reason: '$size $text $where: "${texts[i].$1}" ile "${texts[j].$1}" üst üste');
              }
            }
          }

          check('set');
          await tap(t, 'ev.player.doneSet'.tr());
          await t.pump(const Duration(milliseconds: 500));
          expect(find.byIcon(Icons.emoji_events_rounded), findsOneWidget);
          check('dinlenme');
          await t.pumpWidget(const SizedBox());
          await t.pump(const Duration(seconds: 2));
        }
      });
    }
  });
}
