import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/player_gauges.dart';
import 'package:breathe_flow/features/body/ui/player_picture.dart';
import 'package:breathe_flow/features/body/ui/player_picture_bounds.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:breathe_flow/models/breathing_exercise.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ux_harness.dart';

/// Kamerasız oynatıcının görünümü: yerleşim, göstergeler ve nefes küresi.
/// Süre, ses, duraklatma ve kayıt davranışı `session_pause_behaviour_test.dart`'ta.
BuiltItem _it(String id, {int sets = 3, int rest = 40, int? amount}) {
  final e = uxContent.exercise(id)!;
  final d = e.dosage;
  return BuiltItem(
    exercise: e,
    block: BlockKind.main,
    sets: sets,
    restSeconds: rest,
    dosage: amount == null ? d : Dosage(type: d.type, amount: amount, perSide: d.perSide, secondsPerRep: d.secondsPerRep),
  );
}

void _phone() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async => c.method == 'getVoices' ? <Object>[] : 1);
}

Future<void> _open(
  WidgetTester t,
  List<BuiltItem> items, {
  Size size = const Size(412, 915),
  Locale locale = const Locale('tr', 'TR'),
  double text = 1,
}) async {
  t.platformDispatcher.textScaleFactorTestValue = text;
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  t.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 24, bottom: 16)
    ..viewPadding = const FakeViewPadding(top: 24, bottom: 16);
  addTearDown(t.view.reset);
  await pumpUx(
    t,
    SessionPlayerScreen(session: BuiltSession(title: const LText({'tr': 'Alt vücut', 'en': 'Lower body'}), items: items)),
    access: EvenlyAccess(premium: true),
    size: size,
    locale: locale,
  );
  await t.pump(const Duration(milliseconds: 50));
}

Future<void> _wait(WidgetTester t, int s) async {
  for (var i = 0; i < s; i++) {
    await t.pump(const Duration(seconds: 1));
  }
}

Future<void> _tap(WidgetTester t, String text) async {
  await t.tap(find.text(text));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}

SessionPlayerController _c(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
Rect? _pauseRect;

/// Ekran kaymaz, hiçbir yazı kesilmez, taşmaz ve üst üste binmez; duraklatma yerindedir.
void _check(WidgetTester t, String where, Size size) {
  expect(t.takeException(), isNull, reason: where);
  final view = find.byType(SessionPlayerView);
  expect(find.descendant(of: view, matching: find.byType(Scrollable)), findsNothing, reason: where);
  final panel = t.getRect(find.byKey(const ValueKey('player-pause')));
  _pauseRect ??= panel;
  expect(panel, _pauseRect, reason: '$where: duraklatma yer değiştirdi');
  expect(panel.center.dx, closeTo(size.width / 2, 0.6), reason: where);
  final top = size.height - 16 - 6 - (size.height < 700 ? 76 : 84);

  final texts = <(String, Rect)>[];
  for (final e in find.descendant(of: view, matching: find.bySubtype<RichText>()).evaluate()) {
    final p = e.renderObject! as RenderParagraph;
    final s = p.text.toPlainText();
    if (s.trim().isEmpty || s.runes.every((r) => r >= 0xE000 && r <= 0xF8FF)) continue;
    expect(p.didExceedMaxLines, isFalse, reason: '$where: "$s" kesildi');
    final r = MatrixUtils.transformRect(p.getTransformTo(null), Offset.zero & p.size);
    expect(
      r.left >= -0.5 && r.right <= size.width + 0.5 && r.top >= 23 && r.bottom <= size.height - 16,
      isTrue,
      reason: '$where: "$s" ekran dışında $r',
    );
    expect(r.bottom <= top + 0.5 || r.top >= top - 0.5, isTrue, reason: '$where: "$s" kontrol panelinin altında kaldı $r');
    texts.add((s, r));
  }
  for (var i = 0; i < texts.length; i++) {
    for (var j = i + 1; j < texts.length; j++) {
      final o = texts[i].$2.intersect(texts[j].$2);
      expect(o.width > 1.5 && o.height > 1.5, isFalse, reason: '$where: "${texts[i].$1}" ile "${texts[j].$1}" üst üste');
    }
  }

  // Görsel: kişi bütün pozlarıyla kutunun içinde; yazılara ve halkaya değmeden.
  for (final e in find.byKey(const ValueKey('player-picture')).evaluate()) {
    final r = t.getRect(find.byWidget(e.widget));
    final id = _c(t).item.exercise.id;
    final photo = PlayerPicture.place(id, r.size), f = PlayerPicture.figureFraction(id);
    expect(photo.width / photo.height, closeTo(4 / 3, 0.01), reason: '$where: görsel oranı');
    final body = Rect.fromLTRB(f.left * photo.width, f.top * photo.height, f.right * photo.width, f.bottom * photo.height).shift(photo.topLeft);
    expect(
      body.left >= -0.5 && body.top >= -0.5 && body.right <= r.width + 0.5 && body.bottom <= r.height + 0.5,
      isTrue,
      reason: '$where: kişi kırpıldı $body / ${r.size}',
    );
    final least = size.height < 700 ? 0.42 : (t.platformDispatcher.textScaleFactor > 1.3 ? 0.8 : 0.9);
    expect(photo.width, greaterThanOrEqualTo(size.width * least), reason: '$where: görsel küçük kaldı ${photo.size}');
    for (final (s, tr) in texts) {
      final o = tr.intersect(r);
      expect(o.width > 1 && o.height > 1, isFalse, reason: '$where: "$s" görselin üstünde');
    }
    final ring = find.byType(RestRing);
    if (ring.evaluate().isNotEmpty) expect(t.getRect(ring).bottom, lessThanOrEqualTo(r.top + 0.5), reason: where);
  }
}

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    const files = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in files.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });
  setUp(() async {
    _pauseRect = null;
    SharedPreferences.setMockInitialValues({
      for (final id in ['safety', 'camera']) EvIntro.key(id): true,
    });
    CoachLauncher.debugPlatform = 'android';
    _phone();
    await EvenlyAssets.init();
  });
  tearDown(() => CoachLauncher.debugPlatform = null);

  const sizes = [Size(320, 640), Size(360, 640), Size(360, 800), Size(412, 915)];
  const locales = [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')];
  for (final size in sizes) {
    for (final locale in locales) {
      testWidgets('yerleşim ${size.width.toInt()}×${size.height.toInt()} ${locale.languageCode}', (t) async {
        for (final text in const [1.0, 1.3, 1.5]) {
          _pauseRect = null;
          final at = '${size.width.toInt()}×${size.height.toInt()} ${locale.languageCode} yazı $text';
          // Uzun ad + çift taraf (dikey), yatay süreli, uzun ipucu, nefes, yüksek tekrar.
          const long = 'dumbbell_single_leg_rdl';
          await _open(
            t,
            [_it(long, sets: 1), _it('plank', sets: 2), _it('box_breathing', sets: 1), _it('box_squat', amount: 120)],
            size: size,
            locale: locale,
            text: text,
          );
          _check(t, '$at hazırlık', size);
          await tapReady(t);
          _check(t, '$at geri sayım', size);
          await _tap(t, 'ev.player.startNow'.tr());
          await _wait(t, 4);
          _check(t, '$at tekrar', size);
          await _tap(t, 'ev.player.doneSet'.tr());
          expect(_c(t).restIsSideSwitch, isTrue);
          _check(t, '$at taraf değiştirme', size);
          await _tap(t, 'ev.player.startNow'.tr());
          await _tap(t, 'ev.player.doneSet'.tr());
          _check(t, '$at hareketler arası dinlenme', size);
          await _tap(t, 'ev.player.plus15'.tr());
          await _tap(t, 'ev.player.startNow'.tr());
          await _wait(t, 2);
          _check(t, '$at süreli', size);
          await _tap(t, 'ev.player.skip'.tr());
          _check(t, '$at setler arası dinlenme', size);
          await _tap(t, 'ev.player.startNow'.tr());
          await _tap(t, 'ev.player.skip'.tr());
          _check(t, '$at nefesten önce dinlenme', size);
          await _tap(t, 'ev.player.startNow'.tr());
          for (var i = 0; i < 4; i++) {
            _check(t, '$at nefes $i', size);
            await _wait(t, 4);
          }
          await _tap(t, 'ev.player.skip'.tr());
          await _tap(t, 'ev.player.startNow'.tr());
          await _wait(t, 3);
          _check(t, '$at 120 tekrar', size);
          await t.pumpWidget(const SizedBox());
        }
      });
    }
  }

  testWidgets('kütüphanedeki her hareket küçük ekranda, büyük yazıda sığar', (t) async {
    const size = Size(320, 640);
    for (final e in uxContent.exerciseList) {
      await _open(t, [_it(e.id), _it('squat')], size: size, text: 1.3);
      _check(t, '${e.id} hazırlık', size);
      await tapReady(t);
      await _tap(t, 'ev.player.startNow'.tr());
      _check(t, '${e.id} hareket', size);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('tekrar göstergesi: her tekrar bir parça, süreli harekette kesintisiz', (t) async {
    await _open(t, [_it('squat', sets: 1, amount: 12), _it('plank', sets: 1)]);
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    PlayerGauge gauge() => t.widget<PlayerGauge>(find.byType(PlayerGauge));
    expect(gauge().segments, 12);
    expect(gauge().value, 0);
    final per = _c(t).dosage.secondsPerRep;
    await _wait(t, per * 3);
    final reps = _c(t).reps;
    expect(reps, greaterThanOrEqualTo(2));
    expect(gauge().value, closeTo(reps / 12, 1e-9));
    expect(find.text('$reps'), findsOneWidget);
    expect(find.text('/ 12'), findsOneWidget);
    expect(find.text('ev.player.pacedUser'.tr()), findsOneWidget, reason: 'sayımın tempo olduğu yazmalı');

    await _tap(t, 'ev.player.doneSet'.tr());
    expect(find.byType(PlayerGauge), findsNothing, reason: 'dinlenmede dikey çubuk yok');
    expect(find.byType(LinearProgressIndicator), findsNothing);
    await _tap(t, 'ev.player.startNow'.tr());
    expect(gauge().segments, 1);
    final v0 = gauge().value, r0 = _c(t).remaining;
    await _wait(t, 5);
    expect(_c(t).remaining, r0 - 5);
    expect(gauge().value, greaterThan(v0));
    expect(find.text('${r0 - 5}'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  test('çok tekrarda parça sayısı okunur kalır', () {
    for (final h in [150.0, 200.0, 260.0, 340.0, 420.0]) {
      for (var n = 2; n <= 600; n++) {
        final s = PlayerGauge.segmentsFor(n, h);
        expect(s, inInclusiveRange(2, 24), reason: '$n tekrar, $h');
        expect((h - 4 * (s - 1)) / s, greaterThanOrEqualTo(6.5), reason: '$n tekrar, $h');
      }
      expect(PlayerGauge.segmentsFor(10, h), 10);
    }
    expect(PlayerGauge.segmentsFor(12, 340), 12);
    expect(PlayerGauge.segmentsFor(20, 340), 20);
    expect(PlayerGauge.segmentsFor(40, 340), 20);
  });

  testWidgets('dinlenme: halka süreyle boşalır, +15 ekler, bilgiler bir kez yazar', (t) async {
    await _open(t, [_it('squat', sets: 1), _it('glute_bridge')]);
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    await _tap(t, 'ev.player.doneSet'.tr());
    RestRing ring() => t.widget<RestRing>(find.byType(RestRing));
    final v0 = ring().value, r0 = _c(t).remaining;
    await _wait(t, 10);
    expect(ring().value, lessThan(v0));
    final before = _c(t).remaining;
    expect(before, r0 - 10);
    await _tap(t, 'ev.player.plus15'.tr());
    expect(_c(t).remaining, before + 15);
    expect(ring().value, inInclusiveRange(0, 1));
    final name = uxContent.exercise('glute_bridge')!.name.of('tr');
    expect(find.textContaining(name), findsOneWidget);
    expect(find.textContaining('ev.player.setOf'.tr(args: ['1', '3'])), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('ekrana dokunmak duraklatmaz; duraklat ve çıkış duraklatır', (t) async {
    await _open(t, [_it('squat')]);
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    for (final at in const [Offset(206, 250), Offset(206, 620), Offset(206, 760)]) {
      await t.tapAt(at);
      await t.pump(const Duration(milliseconds: 400));
      expect(_c(t).paused, isFalse, reason: '$at');
    }
    await t.tap(find.byKey(const ValueKey('player-pause')));
    await t.pump(const Duration(milliseconds: 600));
    expect(_c(t).paused, isTrue);
    await _tap(t, 'ev.player.resume'.tr());
    await t.pump(const Duration(milliseconds: 600));
    expect(_c(t).paused, isFalse);
    await t.tap(find.byIcon(Icons.close_rounded).first);
    await t.pump(const Duration(milliseconds: 600));
    expect(_c(t).paused, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  test('nefes küresi: alırken büyür, tutarken sabit, verirken küçülür', () {
    for (final id in MindCatalog.bodyBreathing.keys) {
      final steps = MindCatalog.forBodyExercise(id)!.steps;
      var at = 0.0;
      for (final s in steps) {
        final a = WorkoutBreathOrb.levelAt(steps, at + 0.01), b = WorkoutBreathOrb.levelAt(steps, at + s.duration / 2);
        final z = WorkoutBreathOrb.levelAt(steps, at + s.duration - 0.01);
        switch (s.type) {
          case BreathingStepType.inhale:
            expect(a < b && b < z, isTrue, reason: '$id ${s.type}');
          case BreathingStepType.exhale:
            expect(a > b && b > z, isTrue, reason: '$id ${s.type}');
          case BreathingStepType.hold:
            expect([a, b, z], everyElement(1.0));
          case BreathingStepType.holdAfterExhale:
            expect([a, b, z], everyElement(0.0));
        }
        at += s.duration;
      }
    }
  });

  testWidgets('nefes: küre sayaçla birlikte ilerler, duraklatınca durur', (t) async {
    await _open(t, [_it('box_breathing', sets: 1), _it('squat')]);
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    final steps = MindCatalog.forBodyExercise('box_breathing')!.steps;
    WorkoutBreathOrbState orb() => t.state(find.byType(WorkoutBreathOrb));
    for (var i = 0; i < 20; i++) {
      await _wait(t, 1);
      final e = _c(t).workElapsed;
      final lo = WorkoutBreathOrb.levelAt(steps, e.toDouble()), hi = WorkoutBreathOrb.levelAt(steps, e + 1.0);
      final l = orb().level;
      expect(l, inInclusiveRange((lo < hi ? lo : hi) - 0.16, (lo < hi ? hi : lo) + 0.16), reason: '$e. sn');
    }
    expect(find.byType(PlayerGauge), findsNothing);
    await t.tap(find.byKey(const ValueKey('player-pause')));
    await t.pump(const Duration(milliseconds: 600));
    final still = orb().level;
    await _wait(t, 3);
    expect(orb().level, still);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('hareketi azalt: görsel, küre ve sayı canlanmaz; süre işler', (t) async {
    t.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await _open(t, [_it('plank', sets: 1), _it('box_breathing', sets: 1)]);
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    await t.pump();
    expect(t.binding.transientCallbackCount, 0, reason: 'süreli hareket');
    final r = _c(t).remaining;
    await _wait(t, 3);
    expect(_c(t).remaining, r - 3);
    await _tap(t, 'ev.player.skip'.tr());
    await _tap(t, 'ev.player.startNow'.tr());
    await _wait(t, 1);
    expect(t.binding.transientCallbackCount, 0, reason: 'nefes');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('ilerleme göstergesi yalnız hareket sürerken görünür', (t) async {
    await _open(t, [_it('dumbbell_single_leg_rdl', sets: 1), _it('squat')]);
    final gauge = find.byType(PlayerGauge);
    expect(gauge, findsNothing, reason: 'hazırlık');
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    expect(gauge, findsOneWidget);
    await _tap(t, 'ev.player.doneSet'.tr());
    expect(_c(t).restIsSideSwitch, isTrue);
    expect(gauge, findsNothing, reason: 'taraf değiştirme');
    await _tap(t, 'ev.player.startNow'.tr());
    expect(gauge, findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('ses her durumda üst çubukta; solda harekette "Nasıl yapılır?", dinlenmede +15', (t) async {
    await _open(t, [_it('squat', sets: 1), _it('box_breathing', sets: 1), _it('plank')]);
    final icon = find.byWidgetPredicate((w) => w is Icon && (w.icon == Icons.volume_up_rounded || w.icon == Icons.volume_off_rounded));
    final pause = t.getRect(find.byKey(const ValueKey('player-pause')));
    Future<void> toggles(String where, {String left = 'ev.player.howTo'}) async {
      expect(icon, findsOneWidget, reason: where);
      expect(t.getRect(find.byKey(const ValueKey('player-pause'))), pause, reason: where);
      final at = t.getCenter(icon);
      expect(at.dx > 300 && at.dy < 80, isTrue, reason: '$where $at');
      final action = t.getCenter(find.text(left.tr()));
      expect(action.dx < 206 && action.dy > 800, isTrue, reason: '$where $action');
      final on = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).voiceOn;
      await t.tap(icon);
      await t.pump(const Duration(milliseconds: 300));
      expect(t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).voiceOn, !on, reason: where);
      expect(_c(t).paused, isFalse);
    }

    await toggles('hazırlık');
    await tapReady(t);
    await _tap(t, 'ev.player.startNow'.tr());
    await toggles('hareket');
    await _tap(t, 'ev.player.doneSet'.tr());
    expect(find.text('ev.player.sound'.tr()), findsNothing);
    await toggles('dinlenme', left: 'ev.player.plus15');
    await _tap(t, 'ev.player.startNow'.tr());
    await toggles('nefes');
    await t.pumpWidget(const SizedBox());
  });

  test('poz geçişi 170 ms sürer, ortası eski anındadır; poz ritmi aynı kalır', () {
    expect(PlayerPicture.cycle, const Duration(milliseconds: 3000), reason: 'iki poz 3 sn');
    const slice = 1500.0;
    expect(PlayerPicture.poseMix(0), 0);
    expect(PlayerPicture.poseMix(0.8), closeTo(0.5, 1e-3));
    expect(PlayerPicture.poseMix(0.8 - 86 / slice), 0);
    expect(PlayerPicture.poseMix(0.8 - 80 / slice), greaterThan(0));
    expect(PlayerPicture.poseMix(0.8 + 80 / slice), lessThan(1));
    expect(PlayerPicture.poseMix(0.8 + 86 / slice), 1);
  });

  test('her karenin maskesi ve her hareketin kişi alanı var', () {
    for (final e in uxContent.exerciseList) {
      final frames = EvenlyAssets.exerciseFrames(e.id);
      // Doğru karesi olmayan hareket yanlış pozla gösterilmez; yer tutucusu çizilir.
      final missing = EvenlyAssets.wrongFrames.contains(e.id) && EvenlyAssets.wrongFrames.contains('${e.id}_b');
      expect(frames.isEmpty, missing, reason: e.id);
      expect(frames.map((f) => f.split('/').last.split('.').first).where(EvenlyAssets.wrongFrames.contains), isEmpty, reason: e.id);
      expect(playerPictureBounds[e.id], isNotNull, reason: e.id);
      expect(playerPictureFirstTop[e.id], isNotNull, reason: e.id);
      for (final f in frames) {
        expect(EvenlyAssets.has(EvenlyAssets.exerciseMask(f)), isTrue, reason: 'maske yok: $f (tool/exercise_masks.py)');
      }
    }
    expect(PlayerPicture.aspect, closeTo(4 / 3, 1e-9));
  });
}
