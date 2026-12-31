import 'package:breathe_flow/core/analytics/analytics_service.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/plan_ready_view.dart';
import 'package:breathe_flow/providers/user_preferences_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'ux_harness.dart';

/// Yalnız "ilk açılış" bayrağını tutar; Firebase'e dokunmaz.
class FakePrefs extends ChangeNotifier implements UserPreferencesProvider {
  bool first = true;
  @override
  Future<void> setIsFirstLaunch(bool value) async => first = value;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

/// Gönderilecek Analytics olayları (temizlenmiş hâliyle).
List<(String, Map<String, Object>)> captureEvents() {
  final out = <(String, Map<String, Object>)>[];
  AnalyticsService.debugSink = (n, p) => out.add((n, p));
  addTearDown(() => AnalyticsService.debugSink = null);
  return out;
}

Future<void> settleOnb(WidgetTester t) async {
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 300));
  }
}

Future<void> pumpOnboarding(
  WidgetTester t, {
  required BodyProfile profile,
  required BodyProgress progress,
  Size size = const Size(412, 915),
  Locale locale = const Locale('tr', 'TR'),
  FakePrefs? prefs,
}) async {
  await pumpUx(
    t,
    ChangeNotifierProvider<UserPreferencesProvider>.value(value: prefs ?? FakePrefs(), child: const BodyOnboardingScreen(root: true)),
    profile: profile,
    progress: progress,
    size: size,
    locale: locale,
  );
  await settleOnb(t);
}

EvButton mainButton(WidgetTester t) => t.widget<EvButton>(find.byType(EvButton).last);

Future<void> nextOnb(WidgetTester t) async {
  await t.tap(find.byType(EvButton).last);
  await settleOnb(t);
}

Future<void> pickOnb(WidgetTester t, String key, {List<String> args = const []}) async {
  final f = find.text(key.tr(args: args.isEmpty ? null : args));
  if (f.evaluate().isEmpty) {
    // Aranan satır yukarıda kalmış olabilir: önce listenin başına.
    await t.drag(find.byType(Scrollable).last, const Offset(0, 3000));
    await t.pump(const Duration(milliseconds: 300));
  }
  await t.scrollUntilVisible(f, 120, scrollable: find.byType(Scrollable).last);
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await settleOnb(t);
}

/// Plan ekranındaki isteğe bağlı bağlantıdan sağlık sorusu [q] işaretlenir.
Future<void> answerHealth(WidgetTester t, String q) async {
  final link = find.text('ev.plan.healthLink'.tr());
  for (var i = 0; i < 20 && link.evaluate().isEmpty; i++) {
    await t.drag(find.byType(PlanReadyView), const Offset(0, -350));
    await t.pump(const Duration(milliseconds: 100));
  }
  await t.ensureVisible(link);
  await t.pump();
  await t.tap(link);
  await settleOnb(t);
  for (var i = 0; i < 4; i++) {
    await t.drag(find.byType(Scrollable).last, const Offset(0, -500));
    await t.pump(const Duration(milliseconds: 200));
  }
  await pickOnb(t, 'ev.screen.q.$q');
  await pickOnb(t, 'ev.screen.done');
}

/// Karşılamadan plan ekranına kadar; [yes] verilirse o sağlık sorusu plan
/// ekranından işaretlenir. Dambıl seçildiyse kiloları "sonra" der, beden adımını geçer.
Future<void> toPlan(
  WidgetTester t, {
  List<String> goals = const ['posture'],
  String exp = 'newcomer',
  int days = 3,
  List<String> gear = const [],
  List<String> prefs = const [],
  String? yes,
  String home = 'adjust',
  String? bar,
  List<String> focus = const [],
  String? sex,
  VoidCallback? onFocus,
}) async {
  await nextOnb(t);
  for (final g in goals) {
    await pickOnb(t, 'ev.goal.$g');
  }
  await nextOnb(t);
  await pickOnb(t, 'ev.exp.$exp');
  await pickOnb(t, 'ev.onb.active0');
  if (sex != null) await pickOnb(t, 'ev.sex.$sex');
  await nextOnb(t);
  await pickOnb(t, 'ev.onb.daysN', args: ['$days']);
  await nextOnb(t);
  for (final g in gear) {
    await pickOnb(t, 'ev.eq.$g');
  }
  for (final p in prefs) {
    await pickOnb(t, 'ev.pref.$p');
  }
  await nextOnb(t);
  // Dambıl ya da halter seçildiyse evdeki ağırlıklar kendi adımında sorulur.
  if (gear.contains('dumbbell') || gear.contains('barbell')) {
    if (gear.contains('dumbbell')) await pickOnb(t, 'ev.home.$home');
    if (bar != null) {
      final f = find.widgetWithText(EvChip, bar);
      await t.ensureVisible(f);
      await t.pump();
      await t.tap(f);
      await settleOnb(t);
    }
    await nextOnb(t);
  }
  // Kas geliştirmek ya da kilo vermek isteyene odak bölgesi de sorulur (K-63).
  if (find.text('ev.focus.title'.tr()).evaluate().isNotEmpty) onFocus?.call();
  for (final f in focus) {
    await t.tap(find.text('ev.focus.region.$f'.tr()).first);
    await settleOnb(t);
  }
  if (find.text('ev.focus.title'.tr()).evaluate().isNotEmpty) await nextOnb(t);
  await nextOnb(t);
  if (yes != null) await answerHealth(t, yes);
}

Future<void> closeOnb(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 2));
}
