import 'dart:io';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/ui/body_cards.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/body/ui/custom_session_widgets.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'glass_contrast.dart';
import 'today_fixtures.dart';
import 'ux_harness.dart';

final _boundary = GlobalKey();

Future<TodayFixture> _pump(
  WidgetTester t,
  TodayCase c, {
  Size size = const Size(412, 2600),
  Locale locale = const Locale('tr', 'TR'),
  int sessions = 0,
  bool favorites = false,
}) async {
  final f = todayFixture(c);
  if (favorites) f.progress.favorites.addAll(['plank', 'squat', 'neck_side_bend']);
  for (var i = 0; i < sessions; i++) {
    f.progress.customSessions.add(
      CustomSession(id: '$i', name: 'Seans $i', items: const [CustomItem(exerciseId: 'squat', sets: 2, amount: 10)], updatedAt: DateTime(2026)),
    );
  }
  await pumpUx(t, RepaintBoundary(key: _boundary, child: const Scaffold(body: BodyTab())), profile: f.profile, progress: f.progress, size: size, locale: locale);
  await t.pump(const Duration(seconds: 2));
  return f;
}

/// Önceki Body düzeni: yalnız `EVENLY_BODY_V2=false` ile görünür (K-67). Yenisinin düzeni make_session_ui_test'te.
void _oldBody() {
  BodyV2Access.debugOverride = false;
  addTearDown(() => BodyV2Access.debugOverride = null);
}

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

  for (final c in [TodayCase.onboarding, TodayCase.program, TodayCase.planned]) {
    for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      testWidgets('320 dp, yazı 1.4: ${c.name} ${l.languageCode}', (t) async {
        t.platformDispatcher.textScaleFactorTestValue = 1.4;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await _pump(t, c, size: const Size(320, 4000), locale: l, sessions: c == TodayCase.onboarding ? 0 : 5, favorites: true);
        expect(t.takeException(), isNull);
        for (final e in find.bySubtype<RichText>().evaluate()) {
          final p = e.renderObject! as RenderParagraph;
          final text = p.text.toPlainText();
          expect(p.didExceedMaxLines, isFalse, reason: 'kesildi: $text');
          expect(p.size.width + 0.5, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)), reason: 'kelime bölündü: $text');
        }
      });
    }
  }

  testWidgets('bütün bölümler yerinde; Body içinde bulanıklık yok', (t) async {
    _oldBody();
    await _pump(t, TodayCase.program, sessions: 1, favorites: true);
    for (final s in [
      'Seanslarım',
      'Kendi seansını oluştur',
      'Bir antrenman programı seç',
      'Aktif programın',
      'Favori hareketlerin',
      'Hareket kütüphanesi',
    ]) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.byType(BodyCategoryRow), findsNWidgets(bodyCategories.length));
    expect(find.byType(BackdropFilter), findsNothing);
    expect(find.byType(Card), findsNothing);
  });

  for (final c in [TodayCase.onboarding, TodayCase.program]) {
    testWidgets('her metin çizilmiş zemin üstünde AA (4.5): ${c.name}', (t) async {
      await _pump(t, c, sessions: 2, favorites: true);
      final found = await measureTextContrast(t, _boundary, find.byType(BodyTab));
      expect(found.length, greaterThan(20));
      for (final (text, k) in found) {
        expect(k, greaterThan(4.5), reason: text);
      }
    });
  }

  testWidgets('koç daveti yalnız tanışmamış kullanıcıya', (t) async {
    _oldBody();
    await _pump(t, TodayCase.onboarding);
    expect(find.byType(BodyMeetCard), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await _pump(t, TodayCase.planned);
    expect(find.byType(BodyMeetCard), findsNothing);
  });

  testWidgets('hedef seçimi programları süzer, titreşim yalnız değişince', (t) async {
    _oldBody();
    final h = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (m) async {
      if (m.method == 'HapticFeedback.vibrate') h.add('${m.arguments}');
      return null;
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await _pump(t, TodayCase.planned);
    List<Program> shown() => t.widget<BodyProgramStrip>(find.byType(BodyProgramStrip)).programs;
    await t.tap(find.text('Tümü'));
    await t.pump(const Duration(seconds: 1));
    final all = shown().length;
    expect(h, hasLength(1));
    await t.tap(find.text('Tümü'));
    expect(h, hasLength(1));
    await t.tap(find.text(Goal.loseWeight.label));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(shown().length, lessThan(all));
    expect(shown().every((p) => p.goals.contains(Goal.loseWeight)), isTrue, reason: 'süzme');
    // Seçim göstergesi seçilen metnin arkasında.
    final pill = t.getRect(find.byWidgetPredicate((w) => w is CustomPaint && w.painter is GlassPillPainter));
    expect(pill.contains(t.getCenter(find.text(Goal.loseWeight.label))), isTrue, reason: '$pill ${t.getRect(find.text(Goal.loseWeight.label))}');
  });

  testWidgets('çok seans: ilk üçü görünür, "Tümü" kalanını açar', (t) async {
    _oldBody();
    await _pump(t, TodayCase.planned, sessions: 6);
    Finder row(int i) => find.descendant(of: find.byType(CustomSessionRow), matching: find.text('Seans $i'));
    expect(row(2), findsOneWidget);
    expect(row(3), findsNothing);
    await t.tap(find.text('Tümü (6)'));
    await t.pump();
    expect(row(5), findsOneWidget);
    // Seansa dokununca eylem sayfası (başlat / düzenle / sil) açılır.
    await t.tap(row(0));
    await t.pump(const Duration(seconds: 1));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('Düzenle'), findsOneWidget);
    expect(find.text('Sil'), findsOneWidget);
  });

  testWidgets('kategori kütüphaneyi, düğme seans önizlemesini açar', (t) async {
    _oldBody();
    await _pump(t, TodayCase.program);
    await t.tap(find.text('Önizle ve başla'));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SessionPreviewScreen), findsOneWidget);
    Navigator.of(t.element(find.byType(SessionPreviewScreen))).pop();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text(bodyCategories.first.label));
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(t.widget<LibraryScreen>(find.byType(LibraryScreen)).category, bodyCategories.first);
  });
}
