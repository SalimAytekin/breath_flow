// Kurulum ve karşılama fotoğrafları: açı harekete uyar; kişi ve telefon
// kırpılmaz; metin dört dilde ve küçük ekranda kişinin üstüne binmez.
import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/intro/ev_intros.dart';
import 'package:breathe_flow/evenly/onboarding/welcome_media.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/coach/engine/movement_spec.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/ui/camera_setup_scene.dart';
import 'package:breathe_flow/features/coach/ui/live_coach_screen.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

void main() {
  setUpAll(uxSetUpAll);

  test('her kameralı hareket doğru kurulum görselini alır', () {
    CameraSetup of(String id) => CameraSetup.of(uxContent.exercise(id));
    var n = 0;
    for (final e in uxContent.exerciseList) {
      final spec = CoachSpecs.byAnalyzerKey(e.camera.analyzerKey);
      if (spec == null) continue;
      n++;
      expect(e.camera.view, spec.view.name, reason: '${e.id}: içerik ile analiz aynı açıyı söyler');
      final s = CameraSetup.of(e);
      if (s == CameraSetup.floor) {
        expect(e.position, Position.floor, reason: e.id);
      } else {
        expect(s == CameraSetup.side, spec.view == CameraView.side, reason: e.id);
      }
    }
    expect(n, greaterThan(100));
    expect(of('squat'), CameraSetup.side);
    expect(of('jumping_jack'), CameraSetup.front);
    expect(of('glute_bridge'), CameraSetup.floor);
    expect(of('side_plank'), CameraSetup.floor);
    for (final id in ['burpee', 'step_back_burpee']) {
      expect(of(id), CameraSetup.side, reason: '$id ayakta da yapılır: telefon yere konmaz');
    }
    expect(CameraSetup.of(null), CameraSetup.front);
  });

  testWidgets('kurulum fotoğrafı enine kırpılmaz; kişi ve telefon hep görünür', (t) async {
    for (final s in CameraSetup.values) {
      for (final (w, maxH) in [(272.0, 220.0), (312.0, 300.0), (372.0, 420.0), (728.0, 470.0)]) {
        await t.pumpWidget(
          MaterialApp(home: Align(alignment: Alignment.topCenter, child: SizedBox(width: w, child: CameraSetupScene(s, maxHeight: maxH)))),
        );
        final box = t.getSize(find.byType(SizedAssetImage));
        final full = box.width / s.art.aspect;
        expect(box.height, lessThanOrEqualTo(maxH + 0.1));
        expect(box.height, lessThanOrEqualTo(full + 0.1), reason: 'yanlardan kırpılmaz');
        expect(box.height / full, greaterThanOrEqualTo(CameraSetupScene.needed(s) - 0.001), reason: 'ayaklar ve telefon görünür');
      }
    }
  });

  for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
    testWidgets('${l.languageCode}: kurulumda gizlilik satırı kaydırmadan, düğmenin üstünde tam okunur', (t) async {
      for (final (size, scale) in const [(Size(320, 640), 1.0), (Size(320, 640), 1.5), (Size(360, 640), 1.0), (Size(412, 915), 1.0), (Size(768, 1024), 1.0)]) {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearAllTestValues);
        for (final id in const ['squat', 'jumping_jack', 'glute_bridge']) {
          final ex = uxContent.exercise(id)!;
          await pumpUx(t, CoachSetupScreen(exercise: ex, spec: CoachSpecs.byAnalyzerKey(ex.camera.analyzerKey)!), locale: l, size: size);
          expect(t.takeException(), isNull, reason: '$size x$scale $id');
          final safety = find.text('ev.coach.privacyShort'.tr());
          expect(find.ancestor(of: safety, matching: find.byType(ListView)), findsNothing, reason: 'kaydırmaya bağlı değil');
          expect(t.renderObject<RenderParagraph>(find.descendant(of: safety, matching: find.byType(RichText))).didExceedMaxLines, isFalse);
          final r = t.getRect(safety), b = t.getRect(find.widgetWithText(EvButton, 'ev.live.setupStart'.tr()));
          expect(r.bottom, lessThanOrEqualTo(b.top), reason: '$size x$scale $id');
          expect(b.bottom, lessThanOrEqualTo(size.height));
          expect(t.getRect(find.byType(ListView)).height, greaterThan(size.height * 0.35), reason: 'kurulum adımlarına yer kalır');
          // Normal yazıda büyük telefonda takip edilenler de solmadan görünür.
          if (size.width == 412) {
            final m = t.getRect(find.text('ev.coach.measuresTitle'.tr()));
            expect(m.bottom, lessThan(r.top - 28));
          }
        }
      }
    });

    testWidgets('${l.languageCode}: karşılama ve kamera tanıtımı küçük ve büyük ekranda okunur', (t) async {
      for (final size in const [Size(320, 640), Size(360, 640), Size(360, 800), Size(412, 915), Size(768, 1024)]) {
        t.view.devicePixelRatio = 1;
        t.view.physicalSize = size;
        addTearDown(t.view.reset);
        await pumpUx(t, const BodyOnboardingScreen(root: true), locale: l, size: size);
        expect(t.takeException(), isNull, reason: '$size');
        final title = t.getRect(find.text('ev.onb.hello'.tr()));
        final img = t.getSize(find.byType(WelcomeMedia));
        expect(img.width, size.width);
        if (size.width < 600)
          expect(title.top, greaterThan(size.width / EvenlyAssets.welcomeHero.aspect * 0.515), reason: '$size: başlık kişinin altında');
        final sub = t.getRect(find.text('ev.onb.helloSub'.tr()));
        expect(sub.bottom, lessThan(t.getRect(find.text('ev.onb.makePlan'.tr())).top), reason: '$size: açıklama düğmenin üstünde tam görünür');

        for (final id in [null, 'glute_bridge']) {
          await pumpUx(t, EvIntroScreen(spec: EvTabIntros.camera(id == null ? null : uxContent.exercise(id))), locale: l, size: size);
          expect(t.takeException(), isNull, reason: '$size');
          final photo = t.getRect(find.byType(SizedAssetImage));
          expect(t.getRect(find.text('ev.intro.camera.t1'.tr())).top, greaterThanOrEqualTo(photo.bottom - 1), reason: '$size');
        }
      }
    });
  }
}
