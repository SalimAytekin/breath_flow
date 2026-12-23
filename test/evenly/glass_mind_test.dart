import 'dart:io';

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/mind/breath_player_screen.dart';
import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_need_card.dart';
import 'package:breathe_flow/evenly/mind/sounds/mix_actions.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/models/sound_item.dart';
import 'package:breathe_flow/providers/audio_provider.dart';
import 'package:breathe_flow/providers/breathing_provider.dart';
import 'package:breathe_flow/data/mood_presets.dart';
import 'package:breathe_flow/models/breathing_exercise.dart';
import 'package:provider/provider.dart';
import 'package:breathe_flow/evenly/mind/mind_cards.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_favorites.dart';
import 'package:breathe_flow/evenly/mind/mind_scene.dart';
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

/// Geri sayımda bekleyen nefes oynatıcısı.
class _FakeBreathing extends ChangeNotifier implements BreathingProvider {
  @override
  BreathingStep? get currentStep => null;
  @override
  bool get isCountingDown => true;
  @override
  bool get isPaused => false;
  @override
  bool get isRunning => false;
  @override
  int get preCountdown => 3;
  @override
  int get completedCycles => 0;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// Tek ses çalıyor.
class _FakeAudio extends ChangeNotifier implements AudioProvider {
  final SoundItem sound;
  _FakeAudio(this.sound);
  @override
  SoundItem? get exclusiveSound => sound;
  @override
  PlayerState get exclusivePlayerState => PlayerState.playing;
  @override
  List<SoundItem> get mixerSounds => const [];
  @override
  bool get isTimerActive => false;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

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
  bool premium = false,
  AudioProvider? audio,
  bool nav = false,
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
      extendBody: nav,
      bottomNavigationBar: nav ? EvenlyNavBar(currentIndex: EvenlyTabs.mind, onTap: (_) {}) : null,
      body: MindTab(
        hour: hour,
        favoriteExerciseIds: rich ? const ['boxBreathing', 'extendedExhale'] : null,
        favoriteSoundIds: rich ? const ['forest', 'light_rain'] : null,
      ),
    ),
  );
  // Oynatıcı nefes sağlayıcısını ister: açılan sayfalar da onu görsün diye iç gezgin.
  final page = MultiProvider(
    providers: [
      ChangeNotifierProvider<BreathingProvider>(create: (_) => _FakeBreathing()),
      if (audio != null) ChangeNotifierProvider<AudioProvider>.value(value: audio),
    ],
    child: Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => tab)),
  );
  await pumpUx(
    t,
    still ? Builder(builder: (c) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: page)) : page,
    access: EvenlyAccess(premium: premium),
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
          for (final e in find.bySubtype<RichText>().evaluate()) {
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
      (find.byIcon(Icons.tune_rounded).first, BreathSetupScreen),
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

  testWidgets('son yapılanlar yalnız favorilerle tamamen aynıysa gizlenir', (t) async {
    // rich: aynı iki nefes favori ama yanında iki ses var → ikisi de görünür.
    await _pump(t, _User.rich);
    expect(find.text('Son yaptıkların'), findsOneWidget);
    expect(find.descendant(of: find.byType(MindRecents), matching: find.text('Kutu Nefesi')), findsOneWidget);
    final all = MindCatalog.exercises(), a = all[0], b = all[1], c = all[2];
    expect(MindRecents.same([a, b], [b, a], const []), isTrue);
    expect(MindRecents.same([a, b], [a, b, c], const []), isFalse);
    expect(MindRecents.same([a, b, c], [a, b], const []), isFalse);
    expect(MindRecents.same([a, b], [a, b], [MindCatalog.sounds().first]), isFalse);
  });

  testWidgets('favoriler ve karışımlar yukarıda; favori düğmesi tekrar etmez', (t) async {
    await _pump(t, _User.rich);
    final strip = find.byType(MindFavoriteStrip);
    expect(find.descendant(of: strip, matching: find.text('Kutu Nefesi')), findsOneWidget);
    expect(find.descendant(of: strip, matching: find.text('Orman Sesleri')), findsOneWidget);
    expect(find.text('Favorilerim'), findsOneWidget);
    expect(t.getTopLeft(find.text('Kayıtlı karışımların')).dy, lessThan(t.getTopLeft(find.text('Nefes')).dy));
  });

  Future<void> deleteFirst(WidgetTester t) async {
    await t.tap(find.byType(MixMenu).first);
    await _settle(t);
    await t.tap(find.text('Karışımı sil'));
    await _settle(t);
  }

  testWidgets('karışım üç nokta menüsünden silinir ve yerine geri alınır', (t) async {
    await _pump(t, _User.rich, mixes: 3);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    await deleteFirst(t);
    expect(find.text('Karışım 0'), findsNothing);
    expect(find.text('"Karışım 0" silindi'), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString(SavedMixStore.key), isNot(contains('Karışım 0')));
    await t.tap(find.text('Geri al'));
    await _settle(t);
    expect(find.text('Geri al'), findsNothing);
    expect([for (final m in SavedMixStore.instance.mixes) m.name], ['Karışım 0', 'Karışım 1', 'Karışım 2']);
    expect((await SharedPreferences.getInstance()).getString(SavedMixStore.key), contains('Karışım 0'));
  });

  testWidgets('geri alma süresi dolunca satır kaybolur, silme kalıcıdır', (t) async {
    await _pump(t, _User.rich, mixes: 1);
    await deleteFirst(t);
    expect(find.text('Geri al'), findsOneWidget);
    await t.pump(const Duration(seconds: 11));
    await t.pump();
    expect(find.text('Geri al'), findsNothing);
    expect(find.text('Kayıtlı karışımların'), findsNothing);
    expect(SavedMixStore.instance.mixes, isEmpty);
  });

  // ── Tek dokunuşla başlatma ──

  Future<Widget> startedScreen(WidgetTester t, _User u) async {
    await _pump(t, u);
    await t.tap(find.byType(BreathOrb));
    await _settle(t);
    final player = find.byType(BreathPlayerScreen).evaluate();
    return player.isNotEmpty ? player.single.widget : find.byType(BreathSetupScreen).evaluate().single.widget;
  }

  testWidgets('ışık seansı önerilen süre ve sesle hemen başlatır', (t) async {
    final w = await startedScreen(t, _User.regular) as BreathPlayerScreen;
    final need = MindCatalog.need('calm');
    expect((w.exercise.name, w.minutes, w.sound?.id), (need.exercise!.name, MindCatalog.moodMinutes, need.sound!.id));
  });

  testWidgets('ilk nefes: güvenlik notunun olduğu hazırlık ekranı atlanmaz', (t) async {
    final w = await startedScreen(t, _User.fresh) as BreathSetupScreen;
    expect((w.mood?.id, w.initialMinutes), ('calm', MindCatalog.moodMinutes));
    expect(find.textContaining('başın dönerse ara ver'), findsOneWidget);
  });

  testWidgets('üyelik gerektiren nefes doğrudan başlamaz; üyede başlar', (t) async {
    // Bugünkü ihtiyaçların hepsi ücretsiz; katalog değişirse kural yine tutmalı.
    final locked = MindCatalog.exercises().firstWhere((e) => MindCatalog.exerciseOf(e.type)!.isPremium);
    final need = MindMood(
      'calm',
      MoodPreset(moodKey: 'x', defaultExercise: locked.type, alternativeExercises: const [], defaultSoundId: 'forest', exerciseSoundMap: const {}),
      Icons.air,
      Colors.amber,
    );
    for (final premium in [false, true]) {
      await _pump(t, _User.regular, premium: premium);
      startMindNeed(t.element(find.byType(MindHero)), need);
      await _settle(t);
      expect(find.byType(BreathSetupScreen), premium ? findsNothing : findsOneWidget);
      expect(find.byType(BreathPlayerScreen), premium ? findsOneWidget : findsNothing);
      await t.pumpWidget(const SizedBox());
    }
  });

  test('kilitli ses doğrudan başlatmada çalmaz', () {
    for (final m in MindCatalog.moods) {
      final free = mindNeedSound(m, premium: false);
      expect(free == null || !free.isPremium, isTrue, reason: m.id);
      expect(mindNeedSound(m, premium: true)?.id, m.sound?.id);
    }
  });

  testWidgets('ihtiyaç seçimi üstteki öneriyi, sahneyi ve seçili durumu değiştirir', (t) async {
    final s = t.ensureSemantics();
    await _pump(t, _User.regular);
    SemanticsNode orb(String name) => t.getSemantics(find.bySemanticsLabel(RegExp('^$name\\. ')));
    bool on(String name) => orb(name).flagsCollection.isSelected.toBoolOrNull() ?? false;
    expect((on('Sakinleşmek'), on('Uykuya geçmek')), (true, false));
    expect(find.text('Şu an için öneri'), findsOneWidget);
    await t.tap(find.text('Uykuya geçmek'));
    await _settle(t);
    expect((on('Sakinleşmek'), on('Uykuya geçmek')), (false, true));
    expect(find.text('Şu an için öneri'), findsNothing);
    expect(find.text('Uykuya geçmek'), findsNWidgets(2));
    expect(t.widget<MindAtmosphere>(find.byType(MindAtmosphere)).scene, MindScenes.of('sleep'));
    expect(find.byType(BreathSetupScreen), findsNothing);
    s.dispose();
  });

  testWidgets('ayar düğmesi: ayrı, en az 44 dp ve okunur', (t) async {
    final s = t.ensureSemantics();
    await _pump(t, _User.fresh);
    final node = t.getSemantics(find.bySemanticsLabel(RegExp(r'^Süre: 3 dk\. Arka plan sesi: ')));
    expect(node.rect.height, greaterThanOrEqualTo(44));
    s.dispose();
  });

  testWidgets('ihtiyaç adları birbirine yapışmaz: aralık en az 12 dp', (t) async {
    await _pump(t, _User.fresh);
    final row = find.byType(MindNeedRow);
    final boxes = [for (final e in find.descendant(of: row, matching: find.byType(Text)).evaluate()) t.getRect(find.byWidget(e.widget))];
    expect(boxes.length, 5);
    for (var i = 1; i < boxes.length; i++) {
      expect(boxes[i].left - boxes[i - 1].right, greaterThanOrEqualTo(12));
    }
    expect(boxes.last.right, lessThanOrEqualTo(412));
  });

  // ── Ses çubuğu ve menü birlikte ──

  for (final (w, scale) in const [(320.0, 1.4), (412.0, 1.0)]) {
    testWidgets('ses çubuğu ve menü açıkken sayfanın sonu ikisinin üstünde: ${w.toInt()} dp, yazı $scale', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(t, _User.rich, size: Size(w, 800), audio: _FakeAudio(MindCatalog.soundById('forest')!), nav: true);
      final bar = find.byType(NowPlayingBar);
      expect(bar, findsOneWidget);
      expect(t.getRect(bar).bottom, lessThanOrEqualTo(t.getRect(find.byType(EvenlyNavBar)).top + 1));
      expect(t.getSize(bar).height, closeTo(NowPlayingBar.extent(t.element(bar)), 0.6));
      final top = t.getRect(bar).top;
      final list = find.byType(ListView).first;
      final pos = t.state<ScrollableState>(find.descendant(of: list, matching: find.byType(Scrollable)).first).position;
      // Her bölüm başlığı ve içerik çubuğun üstündeki alana getirilebilmeli.
      for (final s in ['Neye ihtiyacın var?', 'Son yaptıkların', 'Favorilerim', 'Kayıtlı karışımların', 'Nefes', 'Sesler', 'Sesleri karıştır']) {
        await t.scrollUntilVisible(find.text(s), 120, scrollable: find.descendant(of: list, matching: find.byType(Scrollable)).first);
        await t.pump();
        final r = t.getRect(find.text(s));
        final room = pos.maxScrollExtent - pos.pixels;
        expect(r.bottom - room, lessThanOrEqualTo(top), reason: s);
      }
      // Yatay şeritler görünürken sayfa bir adım daha açılabilir; en sona git.
      for (var i = 0; i < 4; i++) {
        pos.jumpTo(pos.maxScrollExtent);
        await t.pump();
      }
      final sleep = t.getRect(find.text('Dün geceyi kaydet'));
      expect(sleep.bottom, lessThan(top));
      expect(t.getRect(find.text('Yatakta geçen süre, haftalık özet ve rüya günlüğü')).bottom, lessThan(top));
      expect(t.takeException(), isNull);
    });
  }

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
