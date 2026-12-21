import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/intro/ev_intros.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tanıtımlar: bir kez gösterilir, atlanabilir, sayfalar arasında gezilebilir,
/// son sayfadaki eylem çağrılır.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<BuildContext> pumpHost(WidgetTester tester) async {
    late BuildContext ctx;
    await tester.runAsync(() async {
      await tester.pumpWidget(EasyLocalization(
        supportedLocales: const [Locale('tr', 'TR')],
        path: 'assets/translations',
        fallbackLocale: const Locale('tr', 'TR'),
        startLocale: const Locale('tr', 'TR'),
        saveLocale: false,
        child: Builder(
          builder: (c) => MaterialApp(
            locale: c.locale,
            supportedLocales: c.supportedLocales,
            localizationsDelegates: c.localizationDelegates,
            theme: EvenlyTheme.dark,
            home: Builder(builder: (c2) {
              ctx = c2;
              return const Scaffold();
            }),
          ),
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pump();
    return ctx;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  EvIntroSpec spec({EvIntroCta? cta}) => EvIntroSpec(
        id: 'test',
        accent: EvenlyColors.move,
        cta: cta,
        pages: const [
          EvIntroPage(art: AssetSlot('x', 'assets/none.webp', aspect: 1), overline: 'A', title: 'Birinci', body: 'b'),
          EvIntroPage(art: AssetSlot('y', 'assets/none.webp', aspect: 1), overline: 'B', title: 'İkinci', body: 'b'),
        ],
      );

  testWidgets('bir kez gösterilir ve atlanabilir', (tester) async {
    final ctx = await pumpHost(tester);
    EvIntro.maybeShow(ctx, spec());
    await settle(tester);
    expect(find.text('Birinci'), findsOneWidget);

    await tester.tap(find.text('Atla'));
    await settle(tester);
    expect(find.text('Birinci'), findsNothing);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(EvIntro.key('test')), isTrue);

    // İkinci çağrı hiçbir şey göstermez.
    EvIntro.maybeShow(ctx, spec());
    await settle(tester);
    expect(find.text('Birinci'), findsNothing);
  });

  testWidgets('Devam ile ilerler, son sayfada eylem çağrılır', (tester) async {
    final ctx = await pumpHost(tester);
    var called = 0;
    EvIntro.maybeShow(ctx, spec(cta: EvIntroCta(label: 'Dene', onTap: (_) => called++)));
    await settle(tester);

    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('İkinci'), findsOneWidget);

    await tester.tap(find.text('Dene'));
    await settle(tester);
    await settle(tester);
    expect(called, 1);
    expect(find.text('İkinci'), findsNothing);
  });

  test('Today ve Body tek sayfa, Mind etkileşimli kalır, Progress tanıtımı yok; kamera ayrı', () {
    expect(EvTabIntros.forTab(EvenlyTabs.today)!.pages.length, 1);
    expect(EvTabIntros.forTab(EvenlyTabs.body)!.pages.length, 1);
    expect(EvTabIntros.forTab(EvenlyTabs.mind), isNotNull);
    expect(EvTabIntros.forTab(EvenlyTabs.progress), isNull);
    expect(EvTabIntros.forTab(4), isNull);
    // Kamera gizliliği korunur: kurulum + gizlilik sayfası.
    expect(EvTabIntros.camera().pages.length, 2);
    expect(EvTabIntros.camera().id, 'camera');
  });

  test('Body tanıtımı kısa; ağrı bilgisi ilk antrenman anında ayrı ve kaybolmaz', () {
    final safety = EvTabIntros.safety();
    expect(safety.id, 'safety');
    expect(safety.pages.single.points.length, 2);
  });

  test('sekme adları: eski "coach" hedefi Body\'ye gider, Mind Progress\'e kaymaz', () {
    expect(EvenlyTabs.names, ['today', 'body', 'mind', 'progress']);
    expect(EvenlyTabs.byName('coach'), EvenlyTabs.body);
    expect(EvenlyTabs.byName('mind'), EvenlyTabs.mind);
    expect(EvenlyTabs.byName('progress'), EvenlyTabs.progress);
    expect(EvenlyTabs.byName('x'), isNull);
    for (var i = 0; i < EvenlyTabs.names.length; i++) {
      expect(EvenlyTabs.byName(EvenlyTabs.names[i]), i);
    }
  });
}
