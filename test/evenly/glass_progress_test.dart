import 'dart:io';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/progress/history_screen.dart';
import 'package:breathe_flow/evenly/progress/progress_growth.dart';
import 'package:breathe_flow/evenly/progress/progress_meadow.dart';
import 'package:breathe_flow/evenly/progress/progress_tab.dart';
import 'package:breathe_flow/evenly/widgets/ev_trend_chart.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/gains_widgets.dart';
import 'package:breathe_flow/features/body/ui/journey_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'glass_contrast.dart';
import 'today_fixtures.dart';
import 'ux_harness.dart';

final _boundary = GlobalKey();

Future<TodayFixture> _pump(
  WidgetTester t,
  ProgressCase c, {
  Size size = const Size(412, 3400),
  Locale locale = const Locale('tr', 'TR'),
  bool premium = false,
  void Function(TodayFixture f)? edit,
}) async {
  SharedPreferences.setMockInitialValues({});
  ResumeStore.instance.debugReset();
  final f = progressFixture(c);
  edit?.call(f);
  final tab = RepaintBoundary(key: _boundary, child: const Scaffold(body: ProgressTab()));
  await pumpUx(
    t,
    tab,
    profile: f.profile,
    progress: f.progress,
    access: EvenlyAccess(premium: premium),
    size: size,
    locale: locale,
  );
  await t.pump(const Duration(seconds: 3));
  await t.pump();
  return f;
}

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(seconds: 1));
}

CheckpointResult _check(int daysAgo, Map<CheckTest, int> v, {PushUpVariant? variant}) =>
    CheckpointResult(at: DateTime.now().subtract(Duration(days: daysAgo)), week: 0, values: v, pushUpVariant: variant);

void main() {
  setUpAll(() async {
    await uxSetUpAll();
    GoogleFonts.config.allowRuntimeFetching = false;
    const files = {500: 'Medium', 600: 'SemiBold', 700: 'Bold', 800: 'ExtraBold'};
    for (final e in files.entries) {
      final bytes = File('google_fonts/Manrope-${e.value}.ttf').readAsBytesSync();
      await (FontLoader('Manrope_${e.key}')..addFont(Future.value(ByteData.sublistView(bytes)))).load();
    }
  });

  for (final c in ProgressCase.values) {
    for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      for (final (w, scale) in const [(320.0, 1.4), (412.0, 1.0)]) {
        testWidgets('${w.toInt()} dp, yazı $scale: ${c.name} ${l.languageCode}', (t) async {
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await _pump(t, c, size: Size(w, 5200), locale: l);
          expect(t.takeException(), isNull);
          // Kullanıcının verdiği seans adları tek satırda kısalır (geçmiş satırı).
          final rows = find.descendant(of: find.byType(HistoryRow), matching: find.byType(RichText)).evaluate().toSet();
          for (final e in find.byType(RichText).evaluate()) {
            if (rows.contains(e)) continue;
            final p = e.renderObject! as RenderParagraph;
            final text = p.text.toPlainText();
            expect(p.didExceedMaxLines, isFalse, reason: 'kesildi: $text');
            expect(p.size.width + 0.5, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)), reason: 'kelime bölündü: $text');
          }
        });
      }
    }
  }

  for (final (c, premium) in [(ProgressCase.fresh, false), (ProgressCase.breathOnly, false), (ProgressCase.regular, true), (ProgressCase.veteran, false)]) {
    testWidgets('her metin çizilmiş zemin üstünde AA (4.5): ${c.name}', (t) async {
      await _pump(t, c, premium: premium);
      final found = await measureTextContrast(t, _boundary, find.byType(ProgressTab));
      expect(found.length, greaterThan(8));
      for (final (text, k) in found) {
        expect(k, greaterThan(4.5), reason: text);
      }
    });
  }

  // ── Çayır: geçmiş olduğu gibi, uygulamanın kendi haftalık hesabıyla ──

  test('her sap o haftanın gerçek sayısı; gelecek haftalar boş yer', () {
    final p = progressFixture(ProgressCase.regular).progress;
    final now = DateTime.now();
    final weeks = MeadowWeek.of(p, now);
    expect([for (final w in weeks) w.sessions], [2, 1, 3, 3, 2, 0, 0, 0]);
    expect([for (final w in weeks) w.breaths], [0, 1, 0, 2, 1, 0, 0, 0]);
    expect([for (final w in weeks) w.ahead], [false, false, false, false, false, true, true, true]);
    expect(weeks[4].start, BodyProgress.weekStart(now));
    for (final w in weeks.where((w) => !w.ahead)) {
      expect(w.sessions, p.inWeek(w.start).length);
      expect(w.breaths, p.mindInWeek(w.start).length);
    }
  });

  test('uzun geçmiş: son 26 hafta; boş geçmiş: bu hafta ve yedi gelecek hafta', () {
    final weeks = MeadowWeek.of(progressFixture(ProgressCase.veteran).progress, DateTime.now());
    expect(weeks.length, MeadowWeek.longest);
    expect(weeks.any((w) => w.ahead), isFalse);
    final empty = MeadowWeek.of(BodyProgress(persist: false), DateTime.now());
    expect((empty.length, empty.where((w) => w.ahead).length), (8, 7));
  });

  test('saat değişimi ve yıl sınırı haftaları kaydırmaz', () {
    for (final now in [DateTime(2026, 4, 1, 12), DateTime(2026, 11, 4, 12), DateTime(2027, 1, 6, 12)]) {
      final p = BodyProgress(persist: false);
      for (var i = 0; i < 12; i++) {
        p.history.add(SessionRecord(at: DateTime(now.year, now.month, now.day - 7 * i, 9), title: 'x', seconds: 600, exercises: 1));
      }
      expect([for (final w in MeadowWeek.of(p, now)) w.sessions], List.filled(12, 1), reason: '$now');
    }
  });

  test('boy yalnız antrenmana bağlı ve hedefle aynı ölçekte', () {
    final weeks = MeadowWeek.of(progressFixture(ProgressCase.veteran).progress, DateTime.now());
    final g = MeadowLayout(const Size(412, 220), weeks, 3, 16);
    expect(g.ground - g.goalY, closeTo(g.unit * 3, 0.001));
    expect(g.ground - g.unit * 4, greaterThan(0));
    for (var i = 0; i < weeks.length; i++) {
      expect(g.at(g.x(i)), i);
    }
  });

  testWidgets('haftaya dokununca ve kaydırınca o haftanın sayıları okunur', (t) async {
    await _pump(t, ProgressCase.regular);
    final box = t.getRect(find.byType(ProgressMeadow));
    final g = MeadowLayout(const Size(412, 220), t.widget<ProgressMeadow>(find.byType(ProgressMeadow)).weeks, 3, 16);
    expect(find.textContaining('2 antrenman  ·'), findsOneWidget);
    await t.tapAt(Offset(g.x(1), box.top + 120));
    await t.pump();
    expect(find.textContaining('1 antrenman  ·'), findsOneWidget);
    await t.dragFrom(Offset(g.x(1), box.top + 120), Offset(g.x(3) - g.x(1), 0));
    await t.pump();
    expect(find.textContaining('3 antrenman  ·'), findsOneWidget);
    // Gelecek haftaya dokunmak bu haftada kalır.
    await t.tapAt(Offset(g.x(7), box.top + 120));
    await t.pump();
    expect(find.textContaining('2 antrenman  ·'), findsOneWidget);
  });

  testWidgets('ekran okuyucu haftalar arasında gezer', (t) async {
    final s = t.ensureSemantics();
    await _pump(t, ProgressCase.regular);
    SemanticsNode node() => t.getSemantics(find.bySemanticsLabel('Haftalık hedefin: 3 antrenman').first);
    expect(node().value, contains('2 antrenman'));
    node().owner!.performAction(node().id, SemanticsAction.decrease);
    await t.pump();
    expect(node().value, allOf(contains('3 antrenman'), contains('Hedef tamam')));
    s.dispose();
  });

  // ── Durumlar ──

  testWidgets('yeni kullanıcı: çayır, ilk adım; sıfırlar ve boş panolar yok', (t) async {
    await _pump(t, ProgressCase.fresh);
    expect(find.byType(ProgressMeadow), findsOneWidget);
    for (final s in ['Gelişimin burada birikecek', 'Haftalık hedefin: 3 antrenman', 'Sıradaki seansı önizle']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.textContaining(RegExp(r'^0|\b0 ')), findsNothing);
    for (final s in ['Kontrol testleri', 'Rozetlerin', 'Son seanslar']) {
      expect(find.text(s), findsNothing, reason: s);
    }
    await t.tap(find.text('Başlangıç testini yap'));
    await _settle(t);
    expect(find.byType(CheckpointScreen), findsOneWidget);
  });

  testWidgets('düzenli kullanıcı: seri, toplamlar, testler ve rozetler', (t) async {
    final f = await _pump(t, ProgressCase.regular);
    expect(find.text('hafta üst üste'), findsOneWidget);
    expect(find.text('${f.progress.bodySessions}'), findsOneWidget);
    expect(find.text('${f.progress.bodyMinutes}'), findsOneWidget);
    expect(find.text('Başlangıca göre 3 testte daha iyisin. Emeğin karşılığını veriyor.'), findsOneWidget);
    expect(find.text('%50 daha iyi'), findsNWidgets(2));
    expect(find.text('Son kazandığın'), findsOneWidget);
    expect(find.text('Sıradaki'), findsOneWidget);
  });

  testWidgets('seri yokken başlık sıfır değil, yapılan antrenmanlar', (t) async {
    await _pump(
      t,
      ProgressCase.regular,
      edit: (f) {
        f.progress.history.clear();
        fillWeeks(f.progress, [1, 1]);
      },
    );
    expect(find.text('hafta üst üste'), findsNothing);
    expect(find.text('antrenman'), findsNWidgets(2));
  });

  testWidgets('bütün bağlantılar çalışır', (t) async {
    await _pump(t, ProgressCase.veteran);
    expect(find.byType(BackdropFilter), findsNothing);
    for (final (tap, screen) in [
      (find.text('Tümünü gör (12 / 12)'), BadgesScreen),
      (find.text('Harita'), JourneyMapScreen),
      (find.text('Tümünü gör'), HistoryScreen),
    ]) {
      await t.tap(tap);
      await _settle(t);
      expect(find.byType(screen), findsOneWidget, reason: '$tap');
      Navigator.of(t.element(find.byType(screen))).pop();
      await _settle(t);
    }
    await t.tap(find.text('Kilo ekle'));
    await _settle(t);
    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('kilo yedeği rızası yalnız kullanıcı açınca açılır', (t) async {
    final f = await _pump(t, ProgressCase.regular);
    expect(f.profile.metricsConsent, isFalse);
    await t.tap(find.byType(Switch));
    await _settle(t);
    expect(f.profile.metricsConsent, isTrue);
  });

  testWidgets('teste dokununca bütün ölçümler zaman içinde açılır', (t) async {
    await _pump(t, ProgressCase.veteran);
    expect(find.descendant(of: find.byType(ProgressTests), matching: find.byType(EvTrendChart)), findsNothing);
    await t.tap(find.text('Plank'));
    await _settle(t);
    final chart = t.widget<EvTrendChart>(find.descendant(of: find.byType(ProgressTests), matching: find.byType(EvTrendChart)));
    expect([for (final p in chart.points) p.$2], [30, 45, 58, 75, 74, 90]);
  });

  test('grafik etiketi yükselen çizginin üstünde kalır', () {
    const line = [Offset(0, 100), Offset(40, 60), Offset(80, 90)];
    expect(TrendPainter.topOver(line, 0, 20), 80);
    expect(TrendPainter.topOver(line, 0, 60), 60);
    expect(TrendPainter.topOver(line, 80, 80), 90);
  });

  test('farklı şınav varyasyonları karşılaştırılmaz; düşük değerin iyi olduğu test doğru yönde', () {
    final results = [
      _check(1, {CheckTest.pushUp: 6, CheckTest.march: 4}, variant: PushUpVariant.full),
      _check(40, {CheckTest.pushUp: 20, CheckTest.march: 7}, variant: PushUpVariant.wall),
    ];
    expect(ProgressTests.deltaOf(results, CheckTest.pushUp), isNull);
    expect(ProgressTests.deltaOf(results, CheckTest.march)!.improved, isTrue);
  });

  testWidgets('gerileyen test saklanmaz, abartılmaz', (t) async {
    await _pump(
      t,
      ProgressCase.regular,
      edit: (f) {
        f.progress.checkpoints
          ..clear()
          ..addAll([
            _check(1, {CheckTest.plank: 30, CheckTest.sitToStand: 10}),
            _check(30, {CheckTest.plank: 40, CheckTest.sitToStand: 10}),
          ]);
      },
    );
    expect(find.text('Bugün geride'), findsOneWidget);
    expect(find.text('Aynı'), findsOneWidget);
    expect(find.textContaining('daha iyi'), findsNothing);
  });

  testWidgets('haftalık kalori: ücretsizde değer yok, üyede var', (t) async {
    final f = await _pump(t, ProgressCase.regular);
    final kcal = f.progress.kcalInWeek(DateTime.now());
    expect(kcal, greaterThan(0));
    expect(find.text('Haftalık kalori özeti'), findsOneWidget);
    expect(find.text('Bu hafta yaklaşık $kcal kcal'), findsNothing);
    await t.pumpWidget(const SizedBox());
    await _pump(t, ProgressCase.regular, premium: true);
    expect(find.text('Bu hafta yaklaşık $kcal kcal'), findsOneWidget);
  });

  testWidgets('büyüme bir kez oynar ve durur; hareket azaltmada hiç oynamaz', (t) async {
    await _pump(t, ProgressCase.veteran);
    await t.pump(const Duration(seconds: 2));
    expect(t.hasRunningAnimations, isFalse);
    await t.pumpWidget(const SizedBox());
    final f = progressFixture(ProgressCase.veteran);
    await pumpUx(
      t,
      Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: const Scaffold(body: ProgressTab()))),
      profile: f.profile,
      progress: f.progress,
      size: const Size(412, 915),
    );
    expect(t.hasRunningAnimations, isFalse);
    expect(find.byType(GlassPanel), findsWidgets);
  });
}
