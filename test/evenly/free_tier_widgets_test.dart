import 'dart:convert';
import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/custom_session_widgets.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart' show KcalLockedNote;
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

late BodyContent content;

Widget app(Widget child, {required BodyProgress progress, bool premium = false}) => EasyLocalization(
      key: UniqueKey(), // her çağrı yeni ağaç (sağlayıcılar yeniden kurulur)
      supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
      path: 'assets/translations',
      fallbackLocale: const Locale('tr', 'TR'),
      startLocale: const Locale('tr', 'TR'),
      useOnlyLangCode: false,
      saveLocale: false,
      child: MultiProvider(
        providers: [
          ChangeNotifierProvider<BodyContent>.value(value: content),
          ChangeNotifierProvider(create: (_) => BodyProfile()),
          ChangeNotifierProvider<BodyProgress>.value(value: progress),
          ChangeNotifierProvider(create: (_) => CoachAccess()..bind(progress)),
          ChangeNotifierProvider(create: (_) => CoachHistory(persist: false)),
          ChangeNotifierProvider(create: (_) => EvenlyAccess(premium: premium)),
        ],
        child: Builder(
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: EvenlyTheme.dark,
            home: Scaffold(body: child),
          ),
        ),
      ),
    );

SessionRecord rec(int day, {String? program, bool full = true, bool kcalOpen = false}) => SessionRecord(
      at: DateTime(2026, 12, day, 9),
      title: 's$day',
      programId: program,
      sessionIndex: program == null ? null : 0,
      seconds: 900,
      exercises: 6,
      kcal: 80,
      full: full,
      kcalOpen: kcalOpen,
    );

Future<void> pump(WidgetTester t, Widget w) async {
  t.view.physicalSize = const Size(412, 915);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.runAsync(() async {
    await t.pumpWidget(w);
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 400));
}

late Map<String, dynamic> _trJson;

/// Türkçe metin (çeviri dosyasından; {} sırayla doldurulur).
String tr(String key, [List<String> args = const []]) {
  Object? v = _trJson;
  for (final k in key.split('.')) {
    v = (v as Map)[k];
  }
  var out = v as String;
  for (final a in args) {
    out = out.replaceFirst('{}', a);
  }
  return out;
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    _trJson = jsonDecode(File('assets/translations/tr-TR.json').readAsStringSync()) as Map<String, dynamic>;
    GoogleFonts.config.allowRuntimeFetching = false;
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
  });

  group('ön izleme ücretsiz, kilit "Başla"da', () {
    testWidgets('premium programın ilk seansı açık', (t) async {
      final progress = BodyProgress(persist: false);
      await pump(t, app(SessionPreviewScreen(program: content.program('active_start')!, sessionIndex: 0), progress: progress));
      expect(find.text(tr('ev.player.start')), findsOneWidget);
      expect(find.text(tr('ev.pay.unlockStart')), findsNothing);
    });

    testWidgets('ilk seanstan sonra ön izleme görünür, başlatma premium', (t) async {
      final progress = BodyProgress(persist: false);
      await progress.recordSession(rec(1, program: 'active_start'));
      await pump(t, app(SessionPreviewScreen(program: content.program('active_start')!, sessionIndex: 1), progress: progress));
      expect(find.text(tr('ev.pay.unlockStart')), findsOneWidget);
      expect(find.text(tr('ev.plan.lockedPreview')), findsOneWidget);
      expect(find.text(tr('ev.player.start')), findsNothing);
      expect(find.byType(ListView), findsWidgets, reason: 'hareket listesi görünür');
    });

    testWidgets('yolculuk: 2 tamamlanmış seanstan sonra kilit; yarım seans sayılmaz', (t) async {
      final progress = BodyProgress(persist: false);
      await progress.recordSession(rec(1, program: BodyProgress.journeyId));
      await progress.recordSession(rec(2, program: BodyProgress.journeyId, full: false));
      await pump(t, app(const SessionPreviewScreen.journey(), progress: progress));
      expect(find.text(tr('ev.pay.unlockStart')), findsNothing, reason: '1 tam + 1 yarım');

      await progress.recordSession(rec(3, program: BodyProgress.journeyId));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text(tr('ev.pay.unlockStart')), findsOneWidget);
      expect(find.text(tr('ev.journey.freeUsed', ['2'])), findsOneWidget);
    });

    testWidgets('premium kullanıcıda kilit yok', (t) async {
      final progress = BodyProgress(persist: false);
      for (var d = 1; d <= 3; d++) {
        await progress.recordSession(rec(d, program: BodyProgress.journeyId));
      }
      await pump(t, app(const SessionPreviewScreen.journey(), progress: progress, premium: true));
      expect(find.text(tr('ev.pay.unlockStart')), findsNothing);
    });
  });

  group('kalori', () {
    BuiltSession session() => content.builder.build(content.program('upright_easy')!, 0, const BuildContextData());

    testWidgets('ilk 3 tamamlanmış seansta kalori görünür, sonra kilitli (değer üretilmez)', (t) async {
      final progress = BodyProgress(persist: false);
      await pump(t, app(SessionSummaryScreen(session: session(), seconds: 900, workSeconds: 600, completedItems: session().items.length), progress: progress));
      expect(find.byType(KcalLockedNote), findsNothing);
      expect(progress.history.single.kcalOpen, isTrue);

      final used = BodyProgress(persist: false);
      for (var d = 1; d <= 3; d++) {
        await used.recordSession(rec(d, kcalOpen: true));
      }
      await pump(t, app(SessionSummaryScreen(session: session(), seconds: 900, workSeconds: 600, completedItems: session().items.length), progress: used));
      expect(find.byType(KcalLockedNote), findsOneWidget);
      expect(find.text(tr('ev.summary.kcal')), findsNothing);
      expect(used.history.first.kcalOpen, isFalse);
    });

    testWidgets('yarım kalan seans tamamlanmış sayılmaz', (t) async {
      final progress = BodyProgress(persist: false);
      final s = session();
      await pump(t, app(SessionSummaryScreen(session: s, seconds: 600, workSeconds: 300, completedItems: s.items.length - 1), progress: progress));
      expect(progress.history.single.full, isFalse);
    });
  });

  group('özel seans', () {
    testWidgets('ücretsiz kullanıcıda yalnız etkin seans açık; diğerleri kilitli ama silinmez', (t) async {
      final progress = BodyProgress(persist: false);
      for (final id in ['a', 'b']) {
        await progress.saveCustomSession(CustomSession(id: id, name: id, items: const [CustomItem(exerciseId: 'squat', sets: 2, amount: 10)], updatedAt: DateTime(2026)));
      }
      await pump(t, app(const CustomSessionRow(), progress: progress));
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.byIcon(Icons.play_circle_fill_rounded), findsOneWidget);
      expect(progress.customSessions.length, 2);

      await pump(t, app(const CustomSessionRow(), progress: progress, premium: true));
      expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
    });
  });
}
