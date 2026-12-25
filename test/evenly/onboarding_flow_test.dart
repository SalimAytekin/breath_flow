// Tanışma akışı: geri dönünce cevaplar durur, sistem geri tuşu uygulamadan
// atmaz, sağlık sorularının tamamı ekrandadır ve sonuç cevaplardan çıkar.
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/screening.dart';
import 'package:breathe_flow/features/body/ui/journey_v2_widgets.dart' show showScreeningSheet;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'onboarding_helpers.dart';
import 'ux_harness.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

bool _enabledIn(WidgetTester t) => t.widget<EvButton>(find.byType(EvButton, skipOffstage: false).last).onPressed != null;

void main() {
  setUpAll(uxSetUpAll);

  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('${size.width.toInt()}: geri dönünce cevaplar durur, sağlık soruları eksiksiz', (t) async {
      await pumpOnboarding(t, profile: BodyProfile(), progress: BodyProgress(persist: false), size: size);
      expect(find.text('ev.onb.hello'.tr()), findsOneWidget);
      expect(find.text('ev.onb.helloSub'.tr()), findsOneWidget);
      expect(mainButton(t).label, 'ev.onb.makePlan'.tr());
      expect(t.getBottomLeft(find.text('ev.onb.haveAccount'.tr())).dy, lessThanOrEqualTo(size.height));
      await nextOnb(t);
      expect(mainButton(t).onPressed, isNull, reason: 'hedef seçilmeden devam edilmez');
      await pickOnb(t, 'ev.goal.posture');
      await nextOnb(t);
      expect(find.text('ev.onb.expTitle'.tr()), findsOneWidget);
      expect(mainButton(t).onPressed, isNull, reason: 'deneyim varsayılmaz, sorulur');

      // Sistem geri tuşu bir önceki adıma döner; seçim durur.
      await t.binding.handlePopRoute();
      await settleOnb(t);
      expect(find.text('ev.onb.goalsTitle'.tr()), findsOneWidget);
      expect(mainButton(t).onPressed, isNotNull);
      await nextOnb(t);
      await pickOnb(t, 'ev.exp.returning');
      expect(mainButton(t).onPressed, isNull, reason: 'mevcut aktivite de cevaplanır');
      await pickOnb(t, 'ev.onb.active1');
      await nextOnb(t);
      await nextOnb(t);
      expect(find.text('ev.onb.eqTitle'.tr()), findsOneWidget);
      await nextOnb(t);
      expect(find.text('ev.onb.safetyTitle'.tr()), findsOneWidget, reason: 'vücut ölçüleri sorulmaz');

      // Soruların sonu görülmeden onay açılmaz.
      final below = find.text('ev.screen.q.${ScreeningQ.pregnancySurgery.name}'.tr());
      if (below.evaluate().isEmpty || t.getBottomLeft(below).dy > size.height - 90) {
        expect(mainButton(t).onPressed, isNull, reason: 'görülmeyen soru hayır sayılmaz');
      }
      for (final q in ScreeningQ.values) {
        final f = find.text('ev.screen.q.${q.name}'.tr());
        await t.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
        expect(f, findsOneWidget);
      }
      await seeAllHealthQuestions(t);
      expect(mainButton(t).onPressed, isNotNull);
      expect(mainButton(t).label, 'ev.screen.none'.tr());
      await pickOnb(t, 'ev.screen.q.${ScreeningQ.pregnancySurgery.name}');
      expect(mainButton(t).label, 'ev.screen.done'.tr());
      await nextOnb(t);
      expect(find.text('ev.onb.readyTitle'.tr()), findsOneWidget);
      final full = find.text('ev.plan.full'.tr());
      expect(t.getBottomLeft(full).dy, lessThanOrEqualTo(size.height), reason: 'düğmeler hep ekranda');
      expect(t.takeException(), isNull);
      await closeOnb(t);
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

  testWidgets('ilk kurulumda en fazla iki hedef; plan düzenlerken üçüncü eklenir', (t) async {
    await pumpOnboarding(t, profile: BodyProfile(), progress: BodyProgress(persist: false), size: const Size(412, 1400));
    await nextOnb(t);
    for (final g in Goal.values.take(3)) {
      await t.tap(find.text('ev.goal.${g.name}'.tr()));
      await settleOnb(t);
    }
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsNothing);
    await closeOnb(t);

    final done =
        BodyProfile()
          ..onboardingDone = true
          ..goals = Goal.values.take(2).toList();
    // Düzenlemede karşılama ekranı atlanır: doğrudan hedefler.
    await pumpOnboarding(t, profile: done, progress: BodyProgress(persist: false), size: const Size(412, 1400));
    for (final g in Goal.values.skip(2).take(2)) {
      await t.tap(find.text('ev.goal.${g.name}'.tr()));
      await settleOnb(t);
    }
    expect(find.text('3'), findsOneWidget);
    expect(find.text('4'), findsNothing);
    await closeOnb(t);
  });
}
