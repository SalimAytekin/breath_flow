import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/today/today_cards.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/journey_widgets.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass_contrast.dart';
import 'today_fixtures.dart';
import 'ux_harness.dart';

/// Gerçek yazı genişlikleri: test fontu kelimeleri olduğundan geniş gösterir.
Future<void> _loadManrope() async {
  const files = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
  for (final e in files.entries) {
    final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
    await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}

final _boundary = GlobalKey();

class _Shell extends StatefulWidget {
  const _Shell();
  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) => EvenlyShellScope(
    currentTab: tab,
    goTab: (i) => setState(() => tab = i),
    openProfile: () {},
    child: Scaffold(
      extendBody: true,
      body: EvenlyTabStack(index: tab, children: const [TodayTab(), BodyTab(), MindTab(), ProgressTab()]),
      bottomNavigationBar: EvenlyNavBar(currentIndex: tab, onTap: (i) => setState(() => tab = i)),
    ),
  );
}

Future<TodayFixture> _pump(
  WidgetTester t,
  TodayCase c, {
  Size size = const Size(412, 915),
  Locale locale = const Locale('tr', 'TR'),
  EdgeInsets safe = const EdgeInsets.only(top: 28, bottom: 24),
  bool still = false,
  bool contrast = false,
}) async {
  final f = todayFixture(c);
  SharedPreferences.setMockInitialValues({if (f.resume != null) ResumeStore.prefKey: jsonEncode(f.resume!.toJson())});
  ResumeStore.instance.debugReset();
  await t.runAsync(() => ResumeStore.instance.load());
  await pumpUx(
    t,
    Builder(
      builder:
          (c) => MediaQuery(
            data: MediaQuery.of(c).copyWith(padding: safe, viewPadding: safe, disableAnimations: still, highContrast: contrast),
            child: RepaintBoundary(key: _boundary, child: const _Shell()),
          ),
    ),
    profile: f.profile,
    progress: f.progress,
    size: size,
    locale: locale,
  );
  await t.pump(const Duration(seconds: 2));
  return f;
}

/// Titreşim çağrılarını toplar.
List<String> _haptics(WidgetTester t) {
  final out = <String>[];
  t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (m) async {
    if (m.method == 'HapticFeedback.vibrate') out.add('${m.arguments}'.split('.').last);
    return null;
  });
  addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  return out;
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadManrope();
  });
  setUp(() => GlassPerformance.instance.value = false);

  group('bütün durumlar: 320 dp, yazı 1.4, dört dil', () {
    for (final c in TodayCase.values.where((c) => c.possibleToday)) {
      for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
        testWidgets('${c.name} ${l.languageCode}', (t) async {
          t.platformDispatcher.textScaleFactorTestValue = 1.4;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await _pump(t, c, size: const Size(320, 2000), locale: l);
          expect(t.takeException(), isNull);
          expect(find.textContaining('ev.'), findsNothing);
          for (final e in find.descendant(of: find.byType(TodayTab), matching: find.bySubtype<RichText>()).evaluate()) {
            final p = e.renderObject! as RenderParagraph;
            final text = p.text.toPlainText();
            expect(p.didExceedMaxLines, isFalse, reason: 'kesildi: $text');
            expect(p.size.width + 0.5, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)), reason: 'kelime bölündü: $text');
          }
        });
      }
    }
  });

  group('Bugün', () {
    testWidgets('ana görev, koç ve bağlantılar yerinde; sürekli animasyon yok', (t) async {
      await _pump(t, TodayCase.planned, size: const Size(412, 1400));
      await t.pumpAndSettle(); // biten animasyonlar: aksi hâlde zaman aşımı
      for (final s in ['Üst vücut', 'Göğüs, sırt ve kollar', 'Önizle ve başla', 'Yolculuk haritası', 'Premium', 'Kısa molalar']) {
        expect(find.text(s), findsOneWidget, reason: s);
      }
      expect(find.text('Şınav: 8 tekrar → 12 tekrar'), findsOneWidget);
    });

    testWidgets('kart yüzeyi ve düğme önizlemeyi, bağlantı haritayı açar', (t) async {
      await _pump(t, TodayCase.planned, still: true);
      await t.tap(find.text('Yolculuk haritası'));
      await t.pump();
      await t.pump(const Duration(seconds: 1)); // haritada bulunulan hafta nabız gibi atar
      expect(find.byType(JourneyMapScreen), findsOneWidget);
      expect(find.byType(SessionPreviewScreen), findsNothing);
      Navigator.of(t.element(find.byType(JourneyMapScreen))).pop();
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.tapAt(t.getTopLeft(find.byType(GlassPhotoCard)) + const Offset(120, 80));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(SessionPreviewScreen), findsOneWidget);
    });

    testWidgets('ilk gün: antrenman önde, başlangıç testi altında isteğe bağlı', (t) async {
      await _pump(t, TodayCase.baseline);
      final test = find.textContaining('Başlangıç testi');
      expect(find.byType(JourneyNextCard), findsOneWidget);
      expect(test, findsOneWidget);
      expect(t.getTopLeft(test).dy, greaterThan(t.getTopLeft(find.byType(JourneyNextCard)).dy));
      await t.ensureVisible(test);
      await t.pump();
      await t.tap(test);
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      expect(find.byType(CheckpointScreen), findsOneWidget);
    });

    testWidgets('gün tamamlanınca onay işareti ve tek titreşim', (t) async {
      final h = _haptics(t);
      final f = await _pump(t, TodayCase.planned);
      final before = f.progress.weekDays(DateTime.now()).where((d) => d).length;
      int badges() =>
          find
              .descendant(of: find.byType(TodayWeek), matching: find.byType(CustomPaint))
              .evaluate()
              .where((e) => (e.widget as CustomPaint).painter is GlassCheckPainter)
              .length;
      expect(badges(), before);
      expect(h, isEmpty, reason: 'ilk açılışta titremez');
      f.progress.history.insert(
        0,
        SessionRecord(at: DateTime.now(), title: 'x', programId: BodyProgress.journeyId, sessionIndex: 13, seconds: 900, exercises: 6),
      );
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      f.progress.notifyListeners();
      await t.pump();
      await t.pump(const Duration(milliseconds: 60));
      expect(badges(), before, reason: 'önce daire dolar');
      await t.pump(const Duration(milliseconds: 800));
      expect(badges(), before + 1);
      expect(h, ['mediumImpact']);
      expect(find.text('Bugünkü antrenman tamam'), findsOneWidget);
    });
  });

  group('yüzen menü', () {
    for (final safe in const [0.0, 24.0, 34.0, 48.0]) {
      testWidgets('son içerik menünün üstünde biter (alt güvenli alan $safe)', (t) async {
        await _pump(t, TodayCase.planned, safe: EdgeInsets.only(top: 28, bottom: safe));
        await t.drag(find.byType(TodayTab), const Offset(0, -3000));
        await t.pump(const Duration(seconds: 1));
        final nav = t.getRect(find.byType(EvenlyNavBar));
        expect(
          t.getRect(find.descendant(of: find.byType(TodayTab), matching: find.byType(MindSuggestionCard))).bottom,
          lessThanOrEqualTo(nav.top + 8),
        );
        expect(nav.bottom, 915);
        // Android'in üç düğmeli çubuğuna binmez.
        expect(EvenlyNavBar.gapFor(48, TargetPlatform.android), greaterThan(48));
      });
    }

    testWidgets('diğer sekmelerde de liste menünün altında bitmez', (t) async {
      await _pump(t, TodayCase.planned);
      for (final (label, type) in [('Body', BodyTab), ('Mind', MindTab), ('İlerleme', ProgressTab)]) {
        await t.tap(find.descendant(of: find.byType(EvenlyNavBar), matching: find.text(label)));
        await t.pump(const Duration(seconds: 1));
        final list = find
            .descendant(of: find.byType(type), matching: find.byType(Scrollable))
            .evaluate()
            .map((e) => (e as StatefulElement).state as ScrollableState)
            .firstWhere((s) => s.position.axis == Axis.vertical);
        final pad = find
            .descendant(of: find.byType(type), matching: find.byType(SliverPadding))
            .evaluate()
            .map((e) => (e.widget as SliverPadding).padding.resolve(ui.TextDirection.ltr).bottom);
        final box = find.descendant(of: find.byType(type), matching: find.byType(SizedBox), skipOffstage: false);
        list.position.jumpTo(list.position.maxScrollExtent);
        await t.pump(const Duration(seconds: 1));
        list.position.jumpTo(list.position.maxScrollExtent);
        await t.pump();
        if (type == MindTab) {
          // Kapanış sahnesinin fotoğrafı bilerek menünün altına iner; yazısı inmez.
          final last = t.getRect(find.descendant(of: find.byType(MindTab), matching: find.text('Yatakta geçen süre, haftalık özet ve rüya günlüğü')));
          final bar = find.descendant(of: find.byType(EvenlyNavBar), matching: find.text('Mind'));
          expect(last.bottom, lessThan(t.getRect(bar).top - 24), reason: label);
          continue;
        }
        const need = EvenlyNavBar.height + 24 + 6 + 8;
        final spacer = box.evaluate().map((e) => (e.widget as SizedBox).height ?? 0);
        expect([...pad, ...spacer].any((h) => h == 32 + need), isTrue, reason: label);
      }
      expect(t.takeException(), isNull);
    });

    testWidgets('seçim akar, titreşim yalnız sekme değişince', (t) async {
      final h = _haptics(t);
      await _pump(t, TodayCase.onboarding);
      Finder item(String s) => find.descendant(of: find.byType(EvenlyNavBar), matching: find.text(s));
      Rect pill() => t.getRect(
        find.descendant(of: find.byType(EvenlyNavBar), matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter is GlassPillPainter)),
      );
      final a = pill();
      await t.tap(item('Bugün'));
      expect(h, isEmpty);
      await t.tap(item('Mind'));
      expect(h, ['selectionClick']);
      await t.pump();
      await t.pump(const Duration(milliseconds: 120));
      expect(pill().width, greaterThan(a.width + 5), reason: 'yolda uzar');
      await t.pump(const Duration(milliseconds: 600));
      expect(pill().width, closeTo(a.width, 0.5));
      expect(pill().center.dx, closeTo(t.getCenter(item('Mind')).dx, 1));
    });

    testWidgets('hareket azaltma: seçim doğrudan yerinde', (t) async {
      await _pump(t, TodayCase.onboarding, still: true);
      await t.tap(find.descendant(of: find.byType(EvenlyNavBar), matching: find.text('Body')));
      await t.pump();
      final p = t.getRect(
        find.descendant(of: find.byType(EvenlyNavBar), matching: find.byWidgetPredicate((w) => w is CustomPaint && w.painter is GlassPillPainter)),
      );
      expect(p.center.dx, closeTo(t.getCenter(find.descendant(of: find.byType(EvenlyNavBar), matching: find.text('Body'))).dx, 1));
    });

    testWidgets('her sekme düğmesi en az 48 dp', (t) async {
      final s = t.ensureSemantics();
      await _pump(t, TodayCase.planned, size: const Size(320, 640));
      for (final l in ['Bugün', 'Body', 'Mind', 'İlerleme']) {
        final n = t.getSemantics(find.descendant(of: find.byType(EvenlyNavBar), matching: find.bySemanticsLabel(l)));
        expect(n.rect.shortestSide, greaterThanOrEqualTo(48), reason: l);
      }
      s.dispose();
    });
  });

  group('kalite', () {
    testWidgets('gerçek bulanıklık yalnız menüde; lite ve yüksek kontrastta hiç yok', (t) async {
      await _pump(t, TodayCase.planned);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.descendant(of: find.byType(EvenlyNavBar), matching: find.byType(BackdropFilter)), findsOneWidget);
      expect(find.descendant(of: find.byType(TodayTab), matching: find.byType(ShaderMask)), findsNothing);
      GlassPerformance.instance.value = true;
      await t.pump();
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.text('Önizle ve başla'), findsOneWidget);
    });

    testWidgets('yüksek kontrast: opak yüzey', (t) async {
      await _pump(t, TodayCase.planned, contrast: true);
      expect(find.byType(BackdropFilter), findsNothing);
      final p = t.widgetList<CustomPaint>(find.byType(CustomPaint)).map((w) => w.painter).whereType<GlassPainter>();
      expect(p, isNotEmpty);
      expect(p.every((x) => x.quality == GlassQuality.solid), isTrue);
    });

    test('kare süresi kararı', () {
      bool? run(FrameJudge j, int n, int ms) {
        bool? v;
        for (var i = 0; i < n && v == null; i++) {
          v = j.add(Duration(milliseconds: ms));
        }
        return v;
      }

      expect(run(FrameJudge(), 2000, 6), isFalse);
      expect(run(FrameJudge(), 2000, 25), isTrue);
      // Yalnız açılıştaki takılma cihazı yavaş saymaz; tek kötü pencere de.
      final j = FrameJudge();
      expect(run(j, FrameJudge.warmup, 60), isNull);
      expect(run(j, FrameJudge.window, 30), isNull);
      expect(run(j, 2000, 7), isFalse);
    });

    for (final c in [TodayCase.resume, TodayCase.checkpoint, TodayCase.completed, TodayCase.planned, TodayCase.onboarding]) {
      testWidgets('her metin çizilmiş zemin üstünde AA (4.5): ${c.name}', (t) async {
        await _pump(t, c, size: const Size(412, 1400));
        final found = await measureTextContrast(t, _boundary, find.byType(TodayTab));
        expect(found.length, greaterThan(8));
        for (final (text, k) in found) {
          expect(k, greaterThan(4.5), reason: text);
        }
      });
    }

    test('metin kontrastı en açık zeminde de AA (4.5)', () {
      // En açık bölge: üst ton + sol üstteki ana ışık + yanındaki ikinci ışık.
      var bg = Color.alphaBlend(GlassColors.glow.withValues(alpha: GlassColors.glowPeak), GlassColors.baseTop);
      bg = Color.alphaBlend(GlassColors.glow.withValues(alpha: 0.12), bg);
      expect(_contrast(GlassColors.textSoft, bg), greaterThan(4.5), reason: 'tarih, zemin üstünde');
      expect(_contrast(GlassColors.onMint, GlassColors.mintBottom), greaterThan(7));
      expect(_contrast(GlassColors.onAmber, GlassColors.amberBottom), greaterThan(7));
      expect(_contrast(GlassColors.mintText, GlassColors.photoBody), greaterThan(7));
    });
  });

  // En kötü durum: menünün altından bembeyaz içerik geçiyor. Gerçek pikseller.
  for (final lite in [false, true]) {
    testWidgets('menü etiketleri beyaz içerik üstünde okunur (${lite ? 'sade' : 'tam'})', (t) async {
      GlassPerformance.instance.value = lite;
      final key = GlobalKey();
      await pumpUx(
        t,
        RepaintBoundary(
          key: key,
          child: Scaffold(
            extendBody: true,
            body: const ColoredBox(color: Colors.white),
            bottomNavigationBar: EvenlyNavBar(currentIndex: 0, onTap: (_) {}),
          ),
        ),
        profile: BodyProfile(),
        progress: BodyProgress(persist: false),
        size: const Size(412, 300),
      );
      await t.pump(const Duration(seconds: 1));
      final label = t.getRect(find.text('Mind')), icon = t.getRect(find.byIcon(Icons.spa_outlined));
      final data = await t.runAsync(() async {
        final img = await (key.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage();
        return (await img.toByteData())!;
      });
      Color at(Offset o) {
        final p = (o.dy.round() * 412 + o.dx.round()) * 4;
        return Color.fromARGB(255, data!.getUint8(p), data.getUint8(p + 1), data.getUint8(p + 2));
      }

      expect(
        _contrast(GlassColors.textSoft, at(label.centerLeft - const Offset(5, 0))),
        greaterThan(4.5),
        reason: 'etiket ${at(label.centerLeft - const Offset(5, 0))}',
      );
      expect(
        _contrast(GlassColors.textSoft, at(icon.centerLeft - const Offset(5, 0))),
        greaterThan(3),
        reason: 'simge ${at(icon.centerLeft - const Offset(5, 0))}',
      );
    });
  }

  group('yapı taşları', () {
    Widget host(Widget w, {bool ticker = true, bool still = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: still),
      child: Directionality(textDirection: ui.TextDirection.ltr, child: Center(child: TickerMode(enabled: ticker, child: w))),
    );

    testWidgets('örtülü ekranda değişen değer, ekran görününce oynar', (t) async {
      var rises = 0;
      double? shown;
      Widget r(double v) => GlassReveal(
        value: v,
        onRise: () => rises++,
        builder: (_, x) {
          shown = x;
          return const SizedBox();
        },
      );
      await t.pumpWidget(host(r(0)));
      await t.pumpWidget(host(r(1), ticker: false));
      await t.pump(const Duration(seconds: 2));
      expect((shown, rises), (0.0, 0));
      await t.pumpWidget(host(r(1)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 200));
      expect(shown, inExclusiveRange(0, 1));
      expect(rises, 1);
      await t.pumpAndSettle();
      expect(shown, 1);
    });

    testWidgets('hareket azaltma: değer doğrudan son hâlinde', (t) async {
      double? shown;
      await t.pumpWidget(
        host(
          GlassReveal(
            value: 1,
            from: 0,
            builder: (_, x) {
              shown = x;
              return const SizedBox();
            },
          ),
          still: true,
        ),
      );
      await t.pump();
      expect(shown, 1);
    });

    testWidgets('favori: eklenince büyür ve durur, çıkarınca hareketsiz', (t) async {
      double scale() => t.widget<ScaleTransition>(find.byType(ScaleTransition)).scale.value;
      Widget f(bool on, {bool still = false}) => host(GlassFavoriteIcon(on: on, color: Colors.green), still: still);
      await t.pumpWidget(f(false));
      expect(scale(), 1);
      await t.pumpWidget(f(true));
      await t.pump(const Duration(milliseconds: 200));
      expect(scale(), greaterThan(1.05));
      await t.pumpAndSettle();
      expect(scale(), 1);
      await t.pumpWidget(f(false));
      expect(t.hasRunningAnimations, isFalse);
      await t.pumpWidget(f(true, still: true));
      expect(t.hasRunningAnimations, isFalse);
    });
  });
}
