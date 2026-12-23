// Tanışma akışı: geri dönünce cevaplar durur, sistem geri tuşu uygulamadan
// atmaz, sağlık sorularının tamamı ekrandadır ve sonuç cevaplardan çıkar.
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/screening.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/journey_v2_widgets.dart' show showScreeningSheet;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

Future<void> _next(WidgetTester t) async {
  await t.tap(find.byType(EvButton).last);
  await _settle(t);
}

Future<void> _tap(WidgetTester t, String key) async {
  final f = find.text(key.tr());
  await t.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await _settle(t);
}

bool _enabled(WidgetTester t) => t.widget<EvButton>(find.byType(EvButton).last).onPressed != null;

bool _enabledIn(WidgetTester t) => t.widget<EvButton>(find.byType(EvButton, skipOffstage: false).last).onPressed != null;

void main() {
  setUpAll(uxSetUpAll);

  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('${size.width.toInt()}: geri dönünce cevaplar durur, sağlık soruları eksiksiz', (t) async {
      await pumpUx(t, const BodyOnboardingScreen(root: true), profile: BodyProfile(), progress: BodyProgress(persist: false), size: size);
      await _settle(t);
      await _next(t);
      expect(_enabled(t), isFalse, reason: 'hedef seçilmeden devam edilmez');
      await _tap(t, 'ev.goal.posture');
      expect(_enabled(t), isTrue);
      await _next(t);
      expect(find.text('ev.onb.expTitle'.tr()), findsOneWidget);

      // Sistem geri tuşu bir önceki adıma döner; seçim durur.
      await t.binding.handlePopRoute();
      await _settle(t);
      expect(find.text('ev.onb.goalsTitle'.tr()), findsOneWidget);
      expect(_enabled(t), isTrue);

      for (var i = 0; i < 4; i++) {
        await _next(t);
      }
      expect(find.text('ev.onb.aboutTitle'.tr()), findsOneWidget);
      expect(_enabled(t), isTrue, reason: 'vücut bilgileri isteğe bağlı');
      await _next(t);

      // Soruların sonu görülmeden onay açılmaz.
      final below = find.text('ev.screen.q.${ScreeningQ.pregnancySurgery.name}'.tr());
      if (below.evaluate().isEmpty || t.getBottomLeft(below).dy > size.height - 90) {
        expect(_enabled(t), isFalse, reason: 'görülmeyen soru hayır sayılmaz');
      }
      for (final q in ScreeningQ.values) {
        final f = find.text('ev.screen.q.${q.name}'.tr());
        await t.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
        expect(f, findsOneWidget);
      }
      await t.ensureVisible(find.text('ev.screen.q.${ScreeningQ.pregnancySurgery.name}'.tr()));
      await t.pump();
      await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
      await _settle(t);
      expect(_enabled(t), isTrue);
      expect(t.widget<EvButton>(find.byType(EvButton).last).label, 'ev.screen.none'.tr());
      await t.tap(find.text('ev.screen.q.${ScreeningQ.pregnancySurgery.name}'.tr()));
      await _settle(t);
      await t.scrollUntilVisible(
        find.text(
          (evaluateScreening({ScreeningQ.pregnancySurgery}) == ScreeningResult.needsClearance ? 'ev.screen.needsClearance' : 'ev.screen.conservative')
              .tr(),
        ),
        120,
        scrollable: find.byType(Scrollable).last,
      );
      expect(t.widget<EvButton>(find.byType(EvButton).last).label, 'ev.screen.done'.tr());
      await _next(t);
      expect(find.text('ev.journey.readyTitle'.tr()), findsOneWidget);
      final go = find.widgetWithText(EvButton, 'ev.journey.begin'.tr());
      expect(t.getBottomLeft(go).dy, lessThanOrEqualTo(size.height), reason: 'başlat düğmesi hep ekranda');
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 2));
    });
  }

  testWidgets('kısa sağlık kontrolü penceresi: sona gelmeden kaydedilmez, kapatmak sonuç üretmez', (t) async {
    ScreeningResult? got;
    var closed = 0;
    await pumpUx(
      t,
      Scaffold(
        body: Builder(builder: (c) => TextButton(onPressed: () => showScreeningSheet(c).then((r) => {got = r, closed++}), child: const Text('aç'))),
      ),
      size: const Size(320, 568),
    );
    await t.tap(find.text('aç'));
    await _settle(t);
    expect(_enabledIn(t), isFalse);
    await t.tapAt(const Offset(160, 5));
    await _settle(t);
    expect((got, closed), (null, 1));
    await t.tap(find.text('aç'));
    await _settle(t);
    await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -900));
    await _settle(t);
    expect(_enabledIn(t), isTrue);
    await t.tap(find.text('ev.screen.none'.tr()));
    await _settle(t);
    expect(got, ScreeningResult.clear);
  });

  testWidgets('en fazla üç hedef seçilir', (t) async {
    await pumpUx(
      t,
      const BodyOnboardingScreen(root: true),
      profile: BodyProfile(),
      progress: BodyProgress(persist: false),
      size: const Size(412, 1400),
    );
    await _settle(t);
    await _next(t);
    for (final g in Goal.values.take(4)) {
      await t.tap(find.text('ev.goal.${g.name}'.tr()));
      await _settle(t);
    }
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 2));
  });
}
