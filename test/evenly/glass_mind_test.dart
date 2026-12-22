import 'dart:io';

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_cards.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_favorites.dart';
import 'package:breathe_flow/evenly/mind/mind_scene.dart';
import 'package:breathe_flow/evenly/mind/mind_tab.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_center_screen.dart';
import 'package:breathe_flow/evenly/mind/sounds/mind_audio.dart';
import 'package:breathe_flow/evenly/mind/sounds/now_playing_bar.dart';
import 'package:breathe_flow/evenly/mind/sounds/saved_mixes.dart';
import 'package:breathe_flow/evenly/mind/sounds/sound_library_screen.dart';
import 'package:breathe_flow/evenly/mind/sounds/sound_player_screen.dart';
import 'package:breathe_flow/evenly/premium/evenly_paywall.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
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

/// Yeni kullanıcı; geçmişi olan düzenli kullanıcı; favorileri ve karışımları olan.
enum _User { fresh, regular, rich }

Future<void> _pump(
  WidgetTester t,
  _User u, {
  Size size = const Size(412, 2600),
  Locale locale = const Locale('tr', 'TR'),
  int hour = 20,
  int mixes = 2,
  bool still = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final store = SavedMixStore.instance;
  await t.runAsync(() async {
    await store.load();
    if (u != _User.rich) return;
    for (var i = mixes - 1; i >= 0; i--) {
      await store.save('Karışım $i', {'light_rain': 0.5, 'forest': 0.4});
    }
  });
  final f = todayFixture(u == _User.fresh ? TodayCase.onboarding : TodayCase.planned);
  if (u != _User.fresh) {
    for (final e in MindCatalog.exercises().take(2)) {
      f.progress.history.add(
        SessionRecord(
          at: DateTime.now(),
          title: e.name,
          programId: 'mind',
          kind: SessionRecord.kindMind,
          sessionIndex: 0,
          seconds: 180,
          exercises: 0,
        ),
      );
    }
  }
  final rich = u == _User.rich;
  final tab = RepaintBoundary(
    key: _boundary,
    child: Scaffold(
      body: MindTab(
        hour: hour,
        favoriteExerciseIds: rich ? const ['boxBreathing', 'extendedExhale'] : null,
        favoriteSoundIds: rich ? const ['forest', 'light_rain'] : null,
      ),
    ),
  );
  await pumpUx(
    t,
    still ? Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: tab)) : tab,
    profile: f.profile,
    progress: f.progress,
    size: size,
    locale: locale,
  );
  // Fotoğraflar gerçekten çözülsün: kontrast onların üstünde ölçülür.
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate().toList()) {
      await precacheImage((e.widget as Image).image, e, onError: (_, __) {});
    }
  });
  await t.pump(const Duration(seconds: 2));
}

Future<void> _settle(WidgetTester t) async {
  await t.pump();
  await t.pump(const Duration(seconds: 1));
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

  for (final u in _User.values) {
    for (final l in const [Locale('tr', 'TR'), Locale('en', 'US'), Locale('de', 'DE'), Locale('es', 'ES')]) {
      for (final (w, scale) in const [(320.0, 1.4), (412.0, 1.0)]) {
        testWidgets('${w.toInt()} dp, yazı $scale: ${u.name} ${l.languageCode}', (t) async {
          t.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          await _pump(t, u, size: Size(w, 4200), locale: l);
          expect(t.takeException(), isNull);
          for (final e in find.byType(RichText).evaluate()) {
            final p = e.renderObject! as RenderParagraph;
            final text = p.text.toPlainText();
            expect(p.didExceedMaxLines, isFalse, reason: 'kesildi: $text');
            expect(p.size.width + 0.5, greaterThanOrEqualTo(p.getMinIntrinsicWidth(double.infinity)), reason: 'kelime bölündü: $text');
          }
        });
      }
    }
  }

  for (final (u, hour) in [(_User.fresh, 20), (_User.rich, 9), (_User.regular, 23)]) {
    testWidgets('her metin çizilmiş zemin üstünde AA (4.5): ${u.name}, saat $hour', (t) async {
      await _pump(t, u, hour: hour);
      final found = await measureTextContrast(t, _boundary, find.byType(MindTab));
      expect(found.length, greaterThan(20));
      for (final (text, k) in found) {
        expect(k, greaterThan(4.5), reason: text);
      }
    });
  }

  testWidgets('yeni kullanıcı: kişisel bölümler yok, bütün özellikler erişilebilir', (t) async {
    await _pump(t, _User.fresh);
    for (final s in ['Son yaptıkların', 'Kayıtlı karışımların']) {
      expect(find.text(s), findsNothing, reason: s);
    }
    for (final s in ['Neye ihtiyacın var?', 'Nefes', 'Sesler', 'Sesleri karıştır', 'Favorilerim', 'Uyku']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.byType(BackdropFilter), findsNothing);
    for (final (tap, screen) in [
      (find.text('Favorilerim'), MindFavoritesScreen),
      (find.text('Sesleri karıştır'), SoundLibraryScreen),
      (find.text('Tümü'), SoundLibraryScreen),
      (find.text('Dün geceyi kaydet'), SleepCenterScreen),
      (find.descendant(of: find.byType(MindSoundStrip), matching: find.text('Çadırda Yağmur')), SoundPlayerScreen),
      (find.descendant(of: find.byType(MindBreathStrip), matching: find.text('Kutu Nefesi')), BreathSetupScreen),
      (find.text('Odaklanmak'), BreathSetupScreen),
      (find.byType(BreathOrb), BreathSetupScreen),
    ]) {
      await t.tap(tap);
      await _settle(t);
      expect(find.byType(screen), findsOneWidget, reason: '$tap');
      Navigator.of(t.element(find.byType(screen))).pop();
      await _settle(t);
    }
  });

  testWidgets('düzenli kullanıcı: son yapılan nefes yukarıda', (t) async {
    await _pump(t, _User.regular);
    expect(t.getTopLeft(find.text('Son yaptıkların')).dy, lessThan(t.getTopLeft(find.text('Nefes')).dy));
    await t.tap(find.descendant(of: find.byType(MindRecents), matching: find.text('Kutu Nefesi')));
    await _settle(t);
    expect(find.byType(BreathSetupScreen), findsOneWidget);
  });

  testWidgets('favoriler ve karışımlar yukarıda; favori düğmesi tekrar etmez', (t) async {
    await _pump(t, _User.rich);
    final strip = find.byType(MindFavoriteStrip);
    expect(find.descendant(of: strip, matching: find.text('Kutu Nefesi')), findsOneWidget);
    expect(find.descendant(of: strip, matching: find.text('Orman Sesleri')), findsOneWidget);
    expect(find.text('Favorilerim'), findsOneWidget);
    expect(t.getTopLeft(find.text('Kayıtlı karışımların')).dy, lessThan(t.getTopLeft(find.text('Nefes')).dy));
    await t.runAsync(() async {
      await t.tap(find.byTooltip('Karışımı sil').first);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await t.pump();
    expect(find.text('Karışım 0'), findsNothing);
    expect(find.text('Karışım 1'), findsOneWidget);
  });

  testWidgets('çok karışım: ilk üçü görünür, "Tümü" kalanını açar', (t) async {
    await _pump(t, _User.rich, mixes: 6);
    expect(find.text('Karışım 3'), findsNothing);
    await t.tap(find.text('Tümü (6)'));
    await t.pump();
    expect(find.text('Karışım 5'), findsOneWidget);
  });

  testWidgets('kilitli nefes Premium olmadan açılmaz', (t) async {
    await _pump(t, _User.fresh);
    final strip = t.widget<MindBreathStrip>(find.byType(MindBreathStrip));
    final locked = strip.exercises.firstWhere((e) => e.isPremium);
    final name = find.descendant(of: find.byType(MindBreathStrip), matching: find.text(MindCatalog.shortName(locked)));
    await t.dragUntilVisible(name, find.byType(MindBreathStrip), const Offset(-120, 0));
    await t.pump();
    // Test ağacında oturum sağlayıcısı yok; pencerenin açıldığını görmek yeterli.
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    await t.tap(name);
    await _settle(t);
    final paywall = find.byType(EvenlyPaywall, skipOffstage: false).evaluate().length;
    FlutterError.onError = report;
    expect(paywall, 1);
    expect(find.byType(BreathSetupScreen), findsNothing);
  });

  testWidgets('nefes ışığı bir süre sonra durulur; hareket azaltmada hiç oynamaz', (t) async {
    await _pump(t, _User.fresh);
    expect(t.hasRunningAnimations, isTrue);
    await t.pump(const Duration(seconds: 90));
    await t.pump();
    expect(t.hasRunningAnimations, isFalse);
    await t.pumpWidget(const SizedBox());
    await _pump(t, _User.fresh, still: true);
    expect(t.hasRunningAnimations, isFalse);
  });

  testWidgets('başlat ışığı ekran okuyucuda düğme olarak okunur', (t) async {
    final s = t.ensureSemantics();
    await _pump(t, _User.fresh);
    expect(find.bySemanticsLabel(RegExp(r'^Başla\. Sakinleşmek\. ')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'^Odaklanmak\. ')), findsOneWidget);
    s.dispose();
  });

  testWidgets('çalan ses çubuğu: aç, duraklat, durdur', (t) async {
    final log = <String>[];
    await pumpUx(
      t,
      Scaffold(
        body: NowPlayingBar(
          state: NowPlaying(single: MindCatalog.soundById('forest')),
          onOpen: () => log.add('aç'),
          onToggle: () => log.add('duraklat'),
          onStop: () => log.add('durdur'),
        ),
      ),
    );
    await t.tap(find.text('Orman Sesleri'));
    await t.tap(find.byIcon(Icons.pause_rounded));
    await t.tap(find.byIcon(Icons.stop_rounded));
    expect(log, ['aç', 'duraklat', 'durdur']);
    expect(find.byType(GlassThumb), findsOneWidget);
  });
}
