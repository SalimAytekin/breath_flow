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
import 'package:shared_preferences/shared_preferences.dart';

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
  // Önceki testin kaydettiği profil okunmasın.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final size in const [Size(320, 640), Size(412, 915)]) {
    testWidgets('${size.width.toInt()}: geri dönünce cevaplar durur, ölçü adımı atlanabilir, sağlık isteğe bağlı', (t) async {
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
      // Vücut ölçüleri isteğe bağlı: boş bırakıp geçilir.
      expect(find.text('ev.onb.bodyTitle'.tr()), findsOneWidget);
      expect(mainButton(t).label, 'ev.onb.bodySkip'.tr());
      await nextOnb(t);
      // Sağlık soruları yolda çıkmaz; plan ekranında sakin bir bağlantıdır.
      expect(find.text('ev.onb.readyTitle'.tr()), findsOneWidget);
      expect(find.text('ev.screen.q.${ScreeningQ.pregnancySurgery.name}'.tr()), findsNothing);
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

  testWidgets('evdeki ağırlık yalnız dambıl seçilince sorulur, sonra vücut bilgileri gelir; sağlık adımı yoktur', (t) async {
    await pumpOnboarding(t, profile: BodyProfile(), progress: BodyProgress(persist: false));
    await nextOnb(t);
    await pickOnb(t, 'ev.goal.buildMuscle');
    await nextOnb(t);
    await pickOnb(t, 'ev.exp.returning');
    await pickOnb(t, 'ev.onb.active1');
    await nextOnb(t);
    await nextOnb(t);
    // Dambılsız: ağırlık sorulmaz; odak bölgesi, sonra vücut bilgileri.
    await nextOnb(t);
    expect(find.text('ev.focus.title'.tr()), findsOneWidget);
    await nextOnb(t);
    expect(find.text('ev.onb.bodyTitle'.tr()), findsOneWidget);
    // Cinsiyet deneyim adımında soruldu; burada yeniden çıkmaz.
    expect(find.text('ev.onb.sex'.tr()), findsNothing);
    for (var i = 0; i < 2; i++) {
      await t.binding.handlePopRoute();
      await settleOnb(t);
    }
    expect(find.text('ev.onb.eqTitle'.tr()), findsOneWidget);
    await pickOnb(t, 'ev.eq.dumbbell');
    await nextOnb(t);
    expect(find.text('ev.home.title'.tr()), findsOneWidget);
    await pickOnb(t, 'ev.home.adjust');
    await nextOnb(t);
    await nextOnb(t);
    expect(find.text('ev.onb.bodyTitle'.tr()), findsOneWidget);
    await nextOnb(t);
    expect(find.text('ev.onb.readyTitle'.tr()), findsOneWidget);
    await closeOnb(t);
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
