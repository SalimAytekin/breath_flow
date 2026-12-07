// Geliştirici aracı: test yardımcılarını (sahte depolama, görsel listesi) bilerek kullanır.
// ignore_for_file: invalid_use_of_visible_for_testing_member
import 'dart:async';
import 'dart:ui' as ui;
import 'dart:io';

import 'package:breathe_flow/features/coach/application/coach_history.dart';
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/mind/sleep/sleep_center_screen.dart';
import 'package:breathe_flow/models/sleep_entry.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/checkpoint.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/checkpoint_screen.dart';
import 'package:breathe_flow/features/body/ui/journey_widgets.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/ui/live_coach_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

/// Ekran görüntüsü üretici (geliştirici aracı, CI'da çalışmaz).
/// Gerçek yazı tipi, simgeler ve mevcut görsellerle Evenly ekranlarını tam boy
/// PNG olarak `docs/design/screens/` altına yazar. Görsel üretimi (ör. ChatGPT)
/// için bağlam: hangi görsel hangi kartta, metin nereye biniyor.
///
/// Çalıştırma: flutter test tool/screenshots/capture_screens_test.dart
late BodyContent content;
final _boundary = GlobalKey();

Widget _app(Widget child, {required Size size, required double scale, String locale = 'tr'}) {
  return RepaintBoundary(key: _boundary, child: EasyLocalization(
    supportedLocales: const [Locale('tr', 'TR'), Locale('en', 'US')],
    path: 'assets/translations',
    fallbackLocale: const Locale('tr', 'TR'),
    startLocale: locale == 'tr' ? const Locale('tr', 'TR') : const Locale('en', 'US'),
    useOnlyLangCode: false,
    saveLocale: false,
    child: MultiProvider(
      providers: [
        ChangeNotifierProvider<BodyContent>.value(value: content),
        ChangeNotifierProvider(create: (_) => BodyProfile()),
        ChangeNotifierProvider(create: (_) => BodyProgress(persist: false)),
        ChangeNotifierProvider(create: (_) => CoachAccess()),
        ChangeNotifierProvider(create: (_) => CoachHistory(persist: false)),
        ChangeNotifierProvider(create: (_) => EvenlyAccess()),
      ],
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
          child: MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            theme: EvenlyTheme.dark,
            home: Scaffold(body: child),
            debugShowCheckedModeBanner: false,
          ),
        ),
      ),
    ),
  ));
}

/// Yolculuktaki kullanıcı: kas hedefi, 5. hafta (kontrol noktası haftası).
BodyProfile _journeyProfile() {
  final p = BodyProfile()
    ..goals = [Goal.buildMuscle, Goal.loseWeight]
    ..onboardingDone = true
    ..daysPerWeek = 3
    ..minutes = 20;
  final now = DateTime.now();
  for (var i = 0; i < 5; i++) {
    BodyProfile.addWeightEntry(p.weightLog, WeightEntry(now.subtract(Duration(days: 28 - i * 7)), 84 - i * 0.6));
  }
  return p;
}

BodyProgress _journeyProgress({bool results = true}) {
  final now = DateTime.now();
  final p = BodyProgress(persist: false)
    ..activeProgramId = BodyProgress.journeyId
    ..journeyAt = now.subtract(const Duration(days: 30));
  p.completed[BodyProgress.journeyId] = 13; // 5. hafta, 2. gün
  if (results) {
    p.checkpoints.addAll([
      CheckpointResult(
        at: now.subtract(const Duration(days: 1)),
        week: 4,
        values: {CheckTest.pushUp: 12, CheckTest.sitToStand: 13, CheckTest.plank: 45},
        pushUpVariant: PushUpVariant.wall,
      ),
      CheckpointResult(
        at: now.subtract(const Duration(days: 29)),
        week: 0,
        values: {CheckTest.pushUp: 8, CheckTest.sitToStand: 9, CheckTest.plank: 30},
        pushUpVariant: PushUpVariant.wall,
      ),
    ]);
  }
  return p;
}

Widget _journey(Widget child, {bool results = true, BodyProgress? progress}) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => _journeyProfile()),
        ChangeNotifierProvider(create: (_) => progress ?? _journeyProgress(results: results)),
      ],
      child: child,
    );

/// Son günlerin örnek uyku kayıtları (biri kısa, biri uzun gece).
List<SleepEntry> _sampleSleep() {
  final now = DateTime.now();
  SleepEntry night(int daysAgo, int bedH, int bedM, int wakeH, int wakeM) {
    final d = DateTime(now.year, now.month, now.day).subtract(Duration(days: daysAgo));
    return SleepEntry(
      date: d,
      bedTime: DateTime(d.year, d.month, d.day, bedH, bedM),
      wakeTime: DateTime(d.year, d.month, d.day, wakeH, wakeM),
    );
  }

  return [night(0, 23, 10, 6, 45), night(1, 0, 30, 5, 20), night(2, 22, 0, 8, 40), night(4, 23, 45, 7, 0), night(9, 23, 0, 7, 0)];
}

Widget _withSleep(Widget child) => Provider<List<SleepEntry>>.value(value: _sampleSleep(), child: child);

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final l = FontLoader(name);
    for (final f in files) {
      l.addFont(File(f).readAsBytes().then((b) => ByteData.view(b.buffer)));
    }
    await l.load();
  }

  final flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '/opt/flutter';
  await family('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  await family('Roboto', ['$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf']);
  // google_fonts'un kullandığı aile adları: Manrope_regular, Manrope_700 ...
  const weights = {'regular': 'Regular', '500': 'Medium', '600': 'SemiBold', '700': 'Bold', '800': 'ExtraBold'};
  for (final e in weights.entries) {
    final f = File('google_fonts/Manrope-${e.value}.ttf');
    final file = f.existsSync() ? f.path : 'google_fonts/Manrope-Bold.ttf';
    await family('Manrope_${e.key}', [file]);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final outDir = Directory('docs/design/screens')..createSync(recursive: true);

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
    await _loadFonts();
    final p = BodyContent.parseContent(
      File('assets/content/body/exercises.json').readAsStringSync(),
      File('assets/content/body/programs.json').readAsStringSync(),
    );
    content = BodyContent.fromData(p.$1, p.$2);
    EvenlyAssets.debugSetAvailable({
      for (final f in Directory('assets/evenly').listSync(recursive: true).whereType<File>()) f.path.replaceAll(r'\', '/'),
    });
  });

  // ad: (ekran, yükseklik). Uzun sayfalar tam boy çekilir.
  final screens = <String, (Widget Function(), double)>{
    '01_bugun': (() => _journey(const TodayTab()), 1900),
    '02_body': (() => _journey(const BodyTab()), 2600),
    '03_koc': (() => const CoachTab(), 1700),
    '04_mind': (() => const MindTab(), 1700),
    '05_ilerleme': (() => _journey(const ProgressTab()), 2600),
    '06_yolculuk_haritasi': (() => _journey(const JourneyMapScreen()), 2600),
    '07_kontrol_noktasi': (() => _journey(const CheckpointScreen(week: 4), results: false), 915),
    '08_seans_ozeti': (
      () {
        final s = content.builder.build(content.program('upright_easy')!, 0, const BuildContextData());
        return _journey(SessionSummaryScreen(
          session: BuiltSession(programId: BodyProgress.journeyId, sessionIndex: 14, title: s.title, items: s.items, removedCount: 0),
          seconds: 900,
          workSeconds: 600,
          completedItems: 6,
        ));
      },
      1100
    ),
    '09_program_detay': (() => ProgramDetailScreen(program: content.program('active_start')!), 2200),
    '10_seans_onizleme': (() => _journey(const SessionPreviewScreen.journey()), 2200),
    '11_hareket_detay': (() => ExerciseDetailScreen(exercise: content.exercise('squat')!), 2200),
    '12_kutuphane': (() => const LibraryScreen(), 1900),
    '13_onboarding': (() => const BodyOnboardingScreen(), 915),
    '14_uyku': (() => _withSleep(const SleepCenterScreen()), 1600),
    '15_koc_kurulum': (() => CoachSetupScreen(exercise: content.exercise('squat')!, spec: CoachSpecs.squat), 1300),
  };

  for (final e in screens.entries) {
    testWidgets(e.key, (tester) async {
      final size = Size(412, e.value.$2);
      tester.view.physicalSize = size * 2;
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.reset);
      await tester.runAsync(() async {
        await tester.pumpWidget(MediaQuery(
          data: MediaQueryData(size: size, devicePixelRatio: 2, disableAnimations: true),
          child: _app(e.value.$1(), size: size, scale: 1),
        ));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      // Görsellerin çözülmesi gerçek zamanda olur.
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
        await tester.pump(const Duration(milliseconds: 600));
      }
      await tester.runAsync(() async {
        final ro = _boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 2);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File('${outDir.path}/${e.key}.png').writeAsBytesSync(png!.buffer.asUint8List());
      });
      tester.takeException();
    });
  }
}
