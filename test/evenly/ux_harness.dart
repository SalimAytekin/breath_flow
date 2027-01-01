import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// UX V2 widget testleri için ortak kurulum (TR, karanlık tema, sağlayıcılar).
late BodyContent uxContent;

Future<void> uxSetUpAll() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  GoogleFonts.config.allowRuntimeFetching = false;
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();
  final p = BodyContent.parseContent(
    File('assets/content/body/exercises.json').readAsStringSync(),
    File('assets/content/body/programs.json').readAsStringSync(),
  );
  uxContent = BodyContent.fromData(p.$1, p.$2);
}

Future<void> pumpUx(
  WidgetTester tester,
  Widget child, {
  BodyProgress? progress,
  BodyProfile? profile,
  EvenlyAccess? access,
  Locale locale = const Locale('tr', 'TR'),
  Size size = const Size(412, 915),
  List<SingleChildWidget> extra = const [],
}) async {
  await tester.binding.setSurfaceSize(size);
  await tester.runAsync(() async {
    await tester.pumpWidget(EasyLocalization(
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')],
      path: 'assets/translations',
      fallbackLocale: const Locale('tr', 'TR'),
      startLocale: locale,
      useOnlyLangCode: false,
      saveLocale: false,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<BodyContent>.value(value: uxContent),
          ChangeNotifierProvider(create: (_) => profile ?? BodyProfile()),
          ChangeNotifierProvider(create: (_) => progress ?? BodyProgress(persist: false)),
          ChangeNotifierProvider(create: (_) => CoachAccess()),
          ChangeNotifierProvider(create: (_) => CoachHistory(persist: false)),
          ChangeNotifierProvider(create: (_) => access ?? EvenlyAccess()),
          ...extra,
        ],
        child: Builder(
          builder: (c) => MaterialApp(
            locale: c.locale,
            supportedLocales: c.supportedLocales,
            localizationsDelegates: c.localizationDelegates,
            theme: EvenlyTheme.dark,
            home: child,
          ),
        ),
      ),
    ));
    await Future<void>.delayed(const Duration(milliseconds: 80));
  });
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

/// Kamerasız antrenman kişiyi bekler: "Hazırım"a dokunur, geri sayım başlar.
Future<void> tapReady(WidgetTester t) async {
  await t.tap(find.text('ev.player.ready'.tr()));
  await t.pump();
}
