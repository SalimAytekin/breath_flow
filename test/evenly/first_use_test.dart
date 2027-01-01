// İlk kez kullanan kişi (K-69): tur, kamera seçimi, "Hazırım", nasıl yapılır, gün değiştirme, yarım gün.
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/shell/evenly_nav_bar.dart';
import 'package:breathe_flow/evenly/today/today_cards.dart';
import 'package:breathe_flow/evenly/today/today_tab.dart';
import 'package:breathe_flow/evenly/today/today_tour.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/journey_reminder.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/how_to.dart';
import 'package:breathe_flow/features/body/ui/reminder_widgets.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/training_days.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

BuiltItem _it(String id, {int sets = 2, BlockKind block = BlockKind.main}) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: block == BlockKind.main ? 40 : 5);
}

SessionPlayerController _ctrl(List<BuiltItem> items) => SessionPlayerController(items: items, library: uxContent.exercises);

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _wait(WidgetTester t, int s) async {
  for (var i = 0; i < s; i++) {
    await t.pump(const Duration(seconds: 1));
  }
}

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    CoachLauncher.debugPlatform = 'android';
  });
  tearDownAll(() => CoachLauncher.debugPlatform = null);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? <Object>[] : 1,
    );
  });

  group('tur', () {
    Future<void> home(WidgetTester t, {BodyProgress? progress, Size size = const Size(390, 844), double text = 1, Locale locale = const Locale('tr', 'TR')}) async {
      t.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      final p = progress ?? BodyProgress(persist: false);
      if (!p.onJourney) await t.runAsync(p.startJourney);
      await pumpUx(
        t,
        Scaffold(extendBody: true, body: const TodayTab(), bottomNavigationBar: EvenlyNavBar(currentIndex: 0, onTap: (_) {})),
        profile: BodyProfile()
          ..onboardingDone = true
          ..goals = [Goal.posture],
        progress: p,
        size: size,
        locale: locale,
      );
      await t.pump(const Duration(seconds: 2));
      TodayTour.maybeShow(t.element(find.byType(TodayTab)));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 200));
      }
    }

    String k(TourSpot s, String part) => 'ev.tour.${s.name}.$part'.tr();

    testWidgets('tanışmadan gelende bir kez: hafta, antrenman, menü; eski kullanıcıda çıkmaz', (t) async {
      await home(t);
      expect(find.text(k(TourSpot.week, 't')), findsNothing, reason: 'eski kullanıcı');
      await TodayTour.arm();
      await home(t);
      for (final s in TourSpot.values) {
        expect(find.text(k(s, 't')), findsOneWidget);
        expect(find.text('ev.tour.skip'.tr()), s == TourSpot.menu ? findsNothing : findsOneWidget);
        await _tap(t, find.text((s == TourSpot.menu ? 'ev.tour.done' : 'ev.tour.next').tr()));
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(find.text(k(TourSpot.menu, 't')), findsNothing);
      expect(Scrollable.of(t.element(find.byType(TodayWeek))).position.pixels, 0, reason: 'tur bitince Bugün baştan görünür');
      await home(t);
      expect(find.text(k(TourSpot.week, 't')), findsNothing, reason: 'ikinci kez çıkmaz');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('geçilir; sağlık onayı bekleyende antrenman adımı yoktur', (t) async {
      await TodayTour.arm();
      await home(t);
      await _tap(t, find.text('ev.tour.skip'.tr()));
      expect(find.text('ev.tour.next'.tr()), findsNothing);
      await t.pumpWidget(const SizedBox());
      await TodayTour.arm();
      final p = BodyProgress(persist: false);
      await t.runAsync(p.startJourney);
      await p.setScreening('needsClearance');
      await home(t, progress: p);
      await _tap(t, find.text('ev.tour.next'.tr()));
      expect(find.text(k(TourSpot.menu, 't')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    for (final locale in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('küçük ekran, büyük yazı: açıklama ekranda kalır (${locale.languageCode})', (t) async {
        await TodayTour.arm();
        const size = Size(320, 568);
        await home(t, size: size, text: 1.4, locale: locale);
        for (final s in TourSpot.values) {
          final button = find.text((s == TourSpot.menu ? 'ev.tour.done' : 'ev.tour.next').tr());
          for (final f in [find.text(k(s, 't')), find.text(k(s, 'b')), button]) {
            final r = t.getRect(f);
            expect(r.top >= 0 && r.bottom <= size.height && r.left >= 0 && r.right <= size.width, isTrue, reason: '${s.name} $r');
          }
          expect(t.takeException(), isNull);
          await _tap(t, button);
          await t.pump(const Duration(milliseconds: 400));
        }
        await t.pumpWidget(const SizedBox());
      });
    }
  });

  group('hazırlık', () {
    test('"Hazırım" demeden süre, tekrar ve hareket işlemez', () {
      final c = _ctrl([_it('squat'), _it('plank')])..holdReady = true;
      addTearDown(c.dispose);
      for (var i = 0; i < 600; i++) {
        c.tick();
      }
      expect((c.phase, c.totalSeconds, c.reps), (PlayerPhase.ready, 0, 0));
      c.confirmReady();
      for (var i = 0; i < SessionPlayerController.placeSeconds; i++) {
        expect(c.phase, PlayerPhase.ready);
        c.tick();
      }
      expect(c.phase, PlayerPhase.work);
    });

    test('ısınma atlanırsa ya da hareket bırakılırsa yeni harekette de beklenir', () {
      final c = _ctrl([_it('march_in_place', block: BlockKind.warmup), _it('squat'), _it('plank')])..holdReady = true;
      addTearDown(c.dispose);
      c.skipBlock();
      expect((c.item.exercise.id, c.waitsReady), ('squat', true));
      c.skipItem();
      expect((c.item.exercise.id, c.waitsReady), ('plank', true));
      c.confirmReady();
      expect(c.waitsReady, isFalse);
    });

    test('ayaktan yere ve yerden ayağa geçerken ara en az 15 saniye; aynı duruşta değişmez', () {
      int gap(String a, String b) {
        final c = _ctrl([_it(a, sets: 1, block: BlockKind.warmup), _it(b, sets: 1, block: BlockKind.warmup)]);
        addTearDown(c.dispose);
        c.skip();
        while (c.itemIndex == 0) {
          c.skip();
        }
        expect(c.phase, PlayerPhase.rest);
        return c.remaining;
      }

      expect(uxContent.exercise('glute_bridge')!.position, Position.floor);
      expect(gap('march_in_place', 'glute_bridge'), SessionPlayerController.postureSeconds);
      expect(gap('glute_bridge', 'march_in_place'), SessionPlayerController.postureSeconds);
      expect(gap('march_in_place', 'hip_hinge_drill'), 5 + SessionBuilder.transitionSeconds);
    });

    test('sete dönerken 3, 2, 1: bu sırada kalan süre azalmaz', () {
      final c = _ctrl([_it('plank')])..skip();
      addTearDown(c.dispose);
      c.tick();
      final left = c.remaining;
      c.startLeadIn();
      for (var i = 0; i < SessionPlayerController.leadInSeconds; i++) {
        c.tick();
        expect(c.remaining, left);
      }
      c.tick();
      expect(c.remaining, left - 1);
    });

    testWidgets('ekranda: pozisyonunu al, hazırım; nasıl yapılır süreyi durdurur', (t) async {
      await pumpUx(
        t,
        SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'Deneme', 'en': 'Try'}), items: [_it('squat'), _it('plank')])),
        access: EvenlyAccess(premium: true),
      );
      final c = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
      await _wait(t, 20);
      expect(c.phase, PlayerPhase.ready);
      expect(find.text('ev.player.position'.tr()), findsOneWidget);
      expect(find.text('ev.player.readyHint'.tr()), findsOneWidget);
      await tapReady(t);
      await _wait(t, 8);
      expect(c.phase, PlayerPhase.work);
      final reps = c.reps, sec = c.totalSeconds;
      expect(find.byType(ExerciseHowTo), findsNothing, reason: 'kendiliğinden açılmaz');
      await _tap(t, find.text('ev.player.howTo'.tr()));
      final e = uxContent.exercise('squat')!;
      expect(find.text(e.steps.of('tr').first), findsOneWidget);
      expect(find.text('ev.ex.watch'.tr()), findsOneWidget);
      await _wait(t, 20);
      expect((c.reps, c.totalSeconds), (reps, sec));
      await _tap(t, find.text('ev.player.howToClose'.tr()));
      await _wait(t, 2);
      expect((c.reps, c.leadIn > 0 || c.totalSeconds > sec), (reps, true));
      await _wait(t, 6);
      expect(c.reps, greaterThan(reps));
      await t.pumpWidget(const SizedBox());
    });
  });

  group('kamera', () {
    Future<void> preview(WidgetTester t, BodyProfile profile, BodyProgress progress) => pumpUx(
      t,
      SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0),
      profile: profile,
      progress: progress,
      access: EvenlyAccess(premium: true),
    );

    testWidgets('hiç seçmeyende antrenman kamerasız başlar, "Kamerayla yap" görünür', (t) async {
      await preview(t, BodyProfile()..onboardingDone = true, BodyProgress(persist: false));
      expect(find.text('ev.start.go'.tr()), findsOneWidget);
      expect(find.text('ev.start.withCamera'.tr()), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('kamerayı kullanan kişide kameralı sürer, kamerasız başlamak tek dokunuş', (t) async {
      BodyProgress used() => BodyProgress(persist: false)..history.add(SessionRecord(at: DateTime(2026, 12, 1), title: 'a', seconds: 600, exercises: 5, camera: true));
      for (final (profile, progress) in [(BodyProfile(), used()), (BodyProfile()..camera = true, BodyProgress(persist: false))]) {
        await preview(t, profile..onboardingDone = true, progress);
        expect(find.text('ev.start.goCamera'.tr()), findsOneWidget);
        expect(find.text('ev.player.noCamera'.tr()), findsOneWidget);
        await t.pumpWidget(const SizedBox());
      }
      await preview(t, BodyProfile()..onboardingDone = true..camera = false, used());
      expect(find.text('ev.start.go'.tr()), findsOneWidget, reason: 'son seçim geçerlidir');
      await t.pumpWidget(const SizedBox());
    });

    test('seçim yedekte saklanır', () async {
      final p = BodyProfile()..camera = false;
      final q = BodyProfile();
      await q.applyBackup(p.toBackup());
      expect(q.camera, isFalse);
      expect(BodyProfile().toBackup().containsKey('camera'), isFalse);
    });
  });

  group('günler', () {
    test('gün değişir, yapılan antrenmanlar ve sıra kalır', () async {
      final profile = BodyProfile()..daysPerWeek = 3, progress = BodyProgress(persist: false);
      await progress.startJourney();
      for (var i = 0; i < 4; i++) {
        await progress.recordSession(SessionRecord(at: DateTime.now(), title: 'a', programId: BodyProgress.journeyId, sessionIndex: i, seconds: 900, exercises: 6));
      }
      final at = progress.journeyIndex;
      await saveTrainingDays(profile, progress, [2, 4, 6]);
      expect(profile.weekdays, [2, 4, 6]);
      expect((profile.daysPerWeek, progress.journeyIndex), (3, at));
      await saveTrainingDays(profile, progress, [1, 2, 4, 6]);
      expect(profile.weekdays, [1, 2, 4, 6]);
      expect(progress.journeyIndex, BodyProgress.indexAfterEdit(at, oldDays: 3, newDays: 4));
      expect(progress.history, hasLength(4));
    });

    testWidgets('haftaya dokununca günler açılır; iki günden az kaydedilmez', (t) async {
      final profile = BodyProfile()
        ..onboardingDone = true
        ..daysPerWeek = 3
        ..trainingDays = [1, 3, 5];
      final progress = BodyProgress(persist: false);
      await t.runAsync(progress.startJourney);
      await pumpUx(t, const Scaffold(body: TodayTab()), profile: profile, progress: progress, size: const Size(390, 1200));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('ev.days.change'.tr()), findsOneWidget);
      await _tap(t, find.byType(TodayWeek));
      final picker = find.byType(TrainingDaysPicker);
      Finder day(String d) => find.descendant(of: picker, matching: find.text(d));
      for (final d in ['Pzt', 'Çar']) {
        await _tap(t, day(d));
      }
      expect(find.text('ev.onb.daysMin'.tr()), findsOneWidget);
      await _tap(t, find.text('ev.days.save'.tr()));
      expect(picker, findsOneWidget, reason: 'tek gün kaydedilmez');
      for (final d in ['Sal', 'Cmt']) {
        await _tap(t, day(d));
      }
      await _tap(t, find.text('ev.days.save'.tr()));
      expect(picker, findsNothing);
      expect(profile.weekdays, [2, 5, 6]);
      await t.pumpWidget(const SizedBox());
    });

    test('yarım kalan gün yarımdır; aynı gün tamı yapılınca tamdır', () {
      final now = DateTime.now();
      SessionRecord r(bool full) => SessionRecord(at: now, title: 'a', seconds: 300, exercises: 2, full: full);
      final p = BodyProgress(persist: false)..history.add(r(false));
      final i = now.weekday - 1;
      expect((p.weekDays(now)[i], p.halfDays(now)[i]), (true, true));
      p.history.add(r(true));
      expect((p.weekDays(now)[i], p.halfDays(now)[i]), (true, false));
      expect(p.halfDays(now).where((h) => h), isEmpty);
    });

    testWidgets('hatırlatma Bugün\'de sorulur, cevaplanınca kalkar', (t) async {
      final progress = BodyProgress(persist: false);
      await t.runAsync(progress.startJourney);
      await pumpUx(t, const Scaffold(body: TodayTab()), profile: BodyProfile()..onboardingDone = true, progress: progress, size: const Size(390, 1400));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('ev.reminder.ask'.tr()), findsOneWidget);
      // Başka yerde cevaplandı (antrenman sonucu, Profil).
      await const JourneyReminderPrefs(on: true).save();
      await t.pump();
      await t.pump();
      expect(find.byType(ReminderOffer), findsOneWidget);
      expect(find.text('ev.reminder.ask'.tr()), findsNothing);
      await t.pumpWidget(const SizedBox());
    });
  });
}
