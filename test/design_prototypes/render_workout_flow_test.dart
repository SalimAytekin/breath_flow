import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/intro/ev_intros.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/evenly/widgets/ev_sheet.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_player_controller.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/home_weights.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/domain/start_load.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/dumbbell_sheet.dart';
import 'package:breathe_flow/features/body/ui/load_sheet.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_preview_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/engine/movement_analyzer.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/engine/specs/specs.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:breathe_flow/features/coach/ui/coach_result_screen.dart';
import 'package:breathe_flow/features/coach/ui/live_coach_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../coach/synthetic_pose.dart';
import '../evenly/today_fixtures.dart';
import '../evenly/ux_harness.dart';
import 'proto_harness.dart';

/// Antrenman akışının BUGÜNKÜ ekranları: önizleme, kamera, oynatıcı, değiştirme,
/// dinlenme, duraklatma ve sonuç. Yalnız görüntü üretir; ekranlara dokunmaz.
/// `PROTO_WRITE=1 OUT=<klasör>`; `ONLY=player_reps,pause` ile daraltılır.
///
/// Kameranın kendi görüntüsü testte yoktur (native görünüm): o alan siyah çıkar.
/// Kare verisi sentetik iskelettir, ekrandaki yönlendirme gerçek motordan gelir.
const _seen = ['safety', 'camera'];

void _phone({int permission = 1}) {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (c) async {
    return switch (c.method) {
      'checkPermissionStatus' => permission,
      'requestPermissions' => {1: permission},
      _ => true,
    };
  });
  m.setMockMethodCallHandler(SystemChannels.platform_views, (c) async => c.method == 'create' ? 1 : null);
  m.setMockMethodCallHandler(
    const MethodChannel('com.breathflow.app/evenly_pose'),
    (c) async => c.method == 'start' ? {'textureId': 1, 'front': true} : null,
  );
  m.setMockMethodCallHandler(const MethodChannel('com.breathflow.app/evenly_pose_frames'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async => c.method == 'getVoices' ? <Object>[] : 1);
}

int _t = 0;

/// Sentetik kareler: ayakta duran (ya da çömelen) kişi.
Future<void> _frames(WidgetTester t, List<(int, double)> keys, {double from = 178}) =>
    _send(t, keys, (at, knee) => sideBody(at, kneeInterior: knee), from: from);

Future<void> _send(WidgetTester t, List<(int, double)> keys, PoseFrame Function(int at, double v) pose, {double from = 178}) async {
  for (final (at, v) in timeline(from, keys, t0: _t)) {
    _t = at;
    await _emit(t, pose(at, v).encode());
  }
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 300));
}

/// Kadrajda kimse yok.
Future<void> _gone(WidgetTester t, int ms) async {
  for (final (at, _) in timeline(0, [(ms, 0)], t0: _t)) {
    _t = at;
    await _emit(t, sideBody(at).encode()..[5] = 0);
  }
  await t.pump(const Duration(milliseconds: 100));
  await t.pump(const Duration(milliseconds: 300));
}

Future<void> _emit(WidgetTester t, Float64List data) => t.binding.defaultBinaryMessenger.handlePlatformMessage(
  'com.breathflow.app/evenly_pose_frames',
  const StandardMethodCodec().encodeSuccessEnvelope(data),
  (_) {},
);

Future<void> _images(WidgetTester t) async {
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate().toList()) {
      try {
        await precacheImage((e.widget as Image).image, e);
      } catch (_) {}
    }
  });
  await t.pump();
}

Future<void> _open(WidgetTester t, Widget screen, {TodayFixture? f, bool premium = false, Size size = protoSize}) async {
  final env = Platform.environment;
  if (env['SIZE'] != null) size = Size(double.parse(env['SIZE']!.split('x')[0]), double.parse(env['SIZE']!.split('x')[1]));
  if (env['TS'] != null) {
    t.platformDispatcher.textScaleFactorTestValue = double.parse(env['TS']!);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final lang = env['LOC'] ?? 'tr';
  final d = f ?? todayFixture(TodayCase.planned);
  // Bugün başlayan her yolculuk V2'dir (değiştirme, "Bugün" seçenekleri, ağrıda alternatif).
  d.progress
    ..journeyEngine = BodyProgress.engineV2
    ..screening = 'clear';
  await pumpProto(t, screen, ProtoState.first, data: () => (d.profile, d.progress), size: size, locale: Locale(lang, const {'tr': 'TR', 'en': 'US', 'de': 'DE', 'es': 'ES'}[lang]), access: EvenlyAccess(premium: premium));
}

/// Yönlendirilen ekranlar da kapsam içinde kalsın diye kendi Navigator'ıyla açılır.
class _Host extends StatelessWidget {
  final void Function(BuildContext) go;
  const _Host(this.go);
  @override
  Widget build(BuildContext context) => Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => _Once(go)));
}

class _Once extends StatefulWidget {
  final void Function(BuildContext) go;
  const _Once(this.go);
  @override
  State<_Once> createState() => _OnceState();
}

class _OnceState extends State<_Once> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.go(context));
  }

  @override
  Widget build(BuildContext context) => const Scaffold(backgroundColor: EvenlyColors.background);
}

BuiltItem _it(String id, {BlockKind block = BlockKind.main, int sets = 3, int rest = 40}) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: block, sets: sets, dosage: e.dosage, restSeconds: rest);
}

BuiltSession _session() => BuiltSession(
  title: const LText({'tr': 'Alt vücut', 'en': 'Lower body'}),
  items: [
    _it('squat'),
    _it('glute_bridge'),
    _it('split_squat', sets: 2),
    _it('plank', sets: 2),
    _it('calf_raise', sets: 2),
    _it('hamstring_stretch', block: BlockKind.cooldown, sets: 1),
  ],
);

Future<void> _tick(WidgetTester t, int seconds) async {
  for (var i = 0; i < seconds; i++) {
    await t.pump(const Duration(seconds: 1));
  }
  await _images(t);
  await t.pump(const Duration(milliseconds: 350));
}

Future<void> _tap(WidgetTester t, String key, {List<String>? args}) async {
  // Kamerasız antrenman kişiyi bekler: "Şimdi başla"dan önce "Hazırım" denir.
  if (key == 'ev.player.startNow' && find.text('ev.player.ready'.tr()).evaluate().isNotEmpty) await tapReady(t);
  if (key == 'ev.player.doneSet' && find.text(key.tr()).evaluate().isEmpty) await _tap(t, 'ev.player.startNow');
  await t.tap(find.text(key.tr(args: args)).last, warnIfMissed: false);
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  await t.pump(const Duration(milliseconds: 500));
}

/// Kök gezginde açılan pencereler (dialog) ekranın bütün katmanından çekilir.
Future<void> _captureScreen(WidgetTester t, String name) async {
  if (!protoWrite) return;
  final view = t.binding.renderViews.first;
  // ignore: invalid_use_of_protected_member
  final layer = view.layer! as OffsetLayer;
  await t.runAsync(() async {
    final img = await layer.toImage(view.paintBounds, pixelRatio: protoPixelRatio / view.flutterView.devicePixelRatio);
    final png = await img.toByteData(format: ui.ImageByteFormat.png);
    outDir.createSync(recursive: true);
    File('${outDir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Önizlemeden kamerasız başlar ve ana bölüme kadar ilerler (değiştirme yalnız orada).
Future<void> _startJourney(WidgetTester t) async {
  await _tap(t, 'ev.start.go');
  await _tick(t, 1);
  SessionPlayerController player() => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
  for (var i = 0; i < 40 && !(player().phase == PlayerPhase.work && player().item.block == BlockKind.main); i++) {
    final key = player().phase != PlayerPhase.work ? 'startNow' : (player().isReps ? 'doneSet' : 'skip');
    await _tap(t, 'ev.player.$key');
  }
  await _tick(t, 5);
}

void main() {
  final only = Platform.environment['ONLY']?.split(',');
  setUpAll(() async {
    await protoSetUpAll();
    WidgetsApp.debugAllowBannerOverride = false;
    final o = Platform.environment['OUT'];
    if (o != null) outDir = Directory(o);
  });

  void shot(
    String name,
    Future<void> Function(WidgetTester t) body, {
    int permission = 1,
    Set<String> unseen = const {},
    String? platform = 'android',
    bool wholeScreen = false,
  }) {
    if (only != null && !only.contains(name)) return;
    testWidgets(name, (t) async {
      SharedPreferences.setMockInitialValues({
        for (final id in _seen)
          if (!unseen.contains(id)) EvIntro.key(id): true,
      });
      ResumeStore.instance.debugReset();
      CoachLauncher.debugPlatform = platform;
      _t = 0;
      _phone(permission: permission);
      await body(t);
      final e = t.takeException();
      for (final w in brokenWords()) {
        stdout.writeln('BOLUNDU $name: $w');
      }
      if (e != null) stdout.writeln('TASMA/HATA $name: ${'$e'.split('\n').first}');
      if (wholeScreen) {
        await _captureScreen(t, name);
      } else {
        await capture(t, name);
      }
      CoachLauncher.debugPlatform = null;
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    });
  }

  Future<void> long(WidgetTester t, Widget Function() screen, {TodayFixture Function()? f, bool premium = false, double height = 1400}) =>
      _open(t, screen(), f: f?.call(), premium: premium, size: Size(protoSize.width, height));

  Widget preview() => const SessionPreviewScreen.journey();
  Widget player({bool coach = false}) => SessionPlayerScreen(session: _session(), coach: coach);

  // 1. Önizleme
  shot('1_preview', (t) => _open(t, preview(), premium: true));
  shot('1_preview_long', (t) => long(t, preview, premium: true));
  shot('1_preview_locked', (t) async {
    final f = todayFixture(TodayCase.planned);
    for (var i = 0; i < 2; i++) {
      f.progress.history.add(
        SessionRecord(
          at: DateTime.now().subtract(Duration(days: 8 + i)),
          title: 'Alt vücut',
          programId: BodyProgress.journeyId,
          sessionIndex: i,
          seconds: 1000,
          exercises: 7,
        ),
      );
    }
    await _open(t, preview(), f: f);
  });
  shot('1_preview_scrolled', (t) async {
    await _open(t, preview(), premium: true);
    await t.drag(find.byType(ListView).first, const Offset(0, -620));
    await _tick(t, 1);
  });

  // 2. Kamera
  for (final page in [1, 2]) {
    shot('2_camera_intro_$page', unseen: {'camera'}, (t) async {
      await _open(t, Builder(builder: (_) => EvIntroScreen(spec: EvTabIntros.camera())));
      if (page == 2) {
        await t.tap(find.byType(EvButton).last);
        await t.pump();
        await t.pump(const Duration(seconds: 1));
      }
      await _tick(t, 1);
    });
  }
  shot('2_permission_denied', permission: 4, wholeScreen: true, (t) async {
    await _open(t, _Host((c) => ensureCameraPermission(c)));
  });
  shot('2_beta_sheet', (t) => _open(t, _Host((c) => CoachLauncher.start(c, uxContent.exercise('squat')!))));
  shot('2_camera_setup', (t) => _open(t, CoachSetupScreen(exercise: uxContent.exercise('squat')!, spec: CoachSpecs.squat)));
  shot('2_camera_waiting', (t) async {
    await _open(t, player(coach: true));
    await _tick(t, 4);
  });

  // 3. Oynatıcı
  shot('3_player_reps', (t) async {
    await _open(t, player());
    await _tick(t, 6);
  });
  shot('3_player_timed', (t) async {
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: [_it('plank'), _it('squat')])));
    await _tick(t, 6);
  });
  shot('3_player_breath', (t) async {
    final breath = uxContent.exerciseList.firstWhere((e) => e.isBreathing).id;
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: [_it(breath, sets: 1), _it('squat')])));
    await _tick(t, 4);
  });
  // Kamerasız oynatıcının dört görünümü, zor durumlar ve boyutlar.
  Future<void> run(WidgetTester t, List<BuiltItem> items, {int wait = 0, bool start = true, Size size = protoSize, double text = 1}) async {
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: items)), size: size);
    if (start && t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player.phase != PlayerPhase.work) await _tap(t, 'ev.player.startNow');
    await _tick(t, wait);
  }

  // Geçmişteki senle yarış: sette çizgi, dinlenmede sonuç, özette fark.
  for (final step in const ['set', 'dinlenme', 'ozet', 'ozet_gecti']) {
    shot('3_yaris_$step', wholeScreen: step.startsWith('ozet'), (t) async {
      final f = todayFixture(TodayCase.planned);
      ExerciseLog log(String id, int days, List<SetResult> sets) => ExerciseLog(
        exerciseId: id,
        at: DateTime.now().subtract(Duration(days: days)),
        index: 0,
        setsPlanned: sets.length,
        setsDone: sets.length,
        target: sets.first.amount,
        done: sets.first.amount,
        sets: sets,
        loadKg: mainLoad(sets),
        offPlan: true,
      );
      final n = uxContent.exercise('push_up')!.dosage.amount;
      f.progress.exerciseLog.addAll([
        if (step == 'ozet_gecti') log('push_up', 9, [SetResult(n + 6)]),
        if (step == 'ozet_gecti') log('dumbbell_biceps_curl', 9, const [SetResult(12, kg: 14)]),
        log('push_up', 3, [SetResult(n - 3), SetResult(n - 4)]),
        log('dumbbell_biceps_curl', 3, const [SetResult(12, kg: 8), SetResult(10, kg: 8)]),
      ]);
      await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: [_it('push_up', sets: 2), _it('dumbbell_biceps_curl', sets: 1)])), f: f, premium: true);
      Future<void> set({bool rest = true, double? kg}) async {
        if (find.text('ev.player.ready'.tr()).evaluate().isNotEmpty) await tapReady(t);
        final now = find.text('ev.player.startNow'.tr());
        if (now.evaluate().isNotEmpty) await t.tap(now.last);
        await _tick(t, 1);
        if (kg != null) t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player.setLoad(kg);
        await _tick(t, 3 * n - 4);
        if (!rest) return;
        await t.tap(find.text('ev.player.doneSet'.tr()).last);
        await _tick(t, 2);
      }

      await set(rest: step != 'set');
      if (!step.startsWith('ozet')) return;
      await set();
      await set(kg: 10);
      await _tick(t, 2);
    });
  }

  for (final (tag, size, text) in const [
    ('412x915', protoSize, 1.0),
    ('360x800', Size(360, 800), 1.0),
    ('360x640', Size(360, 640), 1.0),
    ('320x640', Size(320, 640), 1.0),
    ('320x640_yazi130', Size(320, 640), 1.3),
  ]) {
    shot('7_tekrar_$tag', (t) => run(t, [_it('squat'), _it('plank')], wait: 13, size: size, text: text));
    shot('7_sure_$tag', (t) => run(t, [_it('plank'), _it('squat')], wait: 9, size: size, text: text));
    shot('7_nefes_$tag', (t) => run(t, [_it('box_breathing', sets: 1), _it('squat')], wait: 2, size: size, text: text));
    shot('7_dinlenme_$tag', (t) async {
      await run(t, [_it('squat', sets: 1), _it('glute_bridge')], size: size, text: text);
      await _tap(t, 'ev.player.doneSet');
      await _tick(t, 7);
    });
  }
  shot('7_uzun_ad', (t) => run(t, [_it('dumbbell_single_leg_rdl'), _it('squat')], wait: 4));
  shot('7_nefes_al', (t) => run(t, [_it('box_breathing', sets: 1), _it('squat')], wait: 14));
  shot('7_nefes_tut', (t) => run(t, [_it('box_breathing', sets: 1), _it('squat')], wait: 5));
  shot('7_nefes_ver', (t) => run(t, [_it('box_breathing', sets: 1), _it('squat')], wait: 9));
  shot('7_cok_tekrar', (t) {
    final e = uxContent.exercise('jumping_jack')!;
    return run(t, [
      BuiltItem(exercise: e, block: BlockKind.main, sets: 2, dosage: Dosage(type: DosageType.reps, amount: 60, perSide: false, secondsPerRep: 1), restSeconds: 40),
      _it('squat'),
    ], wait: 23);
  });
  shot('3_player_small', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, player(), size: const Size(360, 640));
    await _tick(t, 6);
  });
  shot('3_player_camera', (t) async {
    await _open(t, player(coach: true));
    await _frames(t, [(3500, 178)]);
    await _tick(t, 1);
    await _frames(t, [(700, 95), (300, 95), (700, 178), (700, 95), (300, 95), (700, 178), (500, 120)]);
  });

  // Kameralı oynatıcının durumları ve boyutları.
  Future<void> cam(WidgetTester t, List<BuiltItem> items, {Size size = protoSize, double text = 1}) async {
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: items), coach: true), size: size);
  }

  Future<void> squatting(WidgetTester t) async {
    await _frames(t, [(3500, 178)]);
    await _tick(t, 4);
    await _frames(t, [(700, 95), (300, 95), (700, 178), (700, 95), (300, 95), (700, 178), (500, 120)]);
  }

  // Göğsü öne düşen çömelme: form uyarısı.
  Future<void> leaning(WidgetTester t) async {
    await _send(t, [(500, 178), (1200, 100), (300, 100), (400, 145)], (at, k) => sideBody(at, kneeInterior: k, extraTrunk: k < 140 ? 35 : 0), from: 120);
  }

  shot('3c_calibrating', (t) async {
    await cam(t, _session().items);
    await _tick(t, 4);
    await _frames(t, [(1300, 178)]);
  });
  shot('3c_warning', (t) async {
    await cam(t, _session().items);
    await squatting(t);
    await leaning(t);
  });
  shot('3c_lost', (t) async {
    await cam(t, _session().items);
    await squatting(t);
    await _gone(t, 1500);
  });
  shot('3c_lost_pause', wholeScreen: true, (t) async {
    await cam(t, _session().items);
    await squatting(t);
    await _gone(t, 1500);
    await t.pump(SessionPlayerScreen.lostGrace);
    await t.pump(const Duration(seconds: 1));
  });
  shot('3c_neck', (t) async {
    await cam(t, [_it('neck_side_bend'), _it('squat')]);
    await _send(t, [(3500, 0)], (at, v) => frontNeck(at, tiltDeg: v), from: 0);
    await _tick(t, 4);
    await _send(t, [(900, -32), (900, -32)], (at, v) => frontNeck(at, tiltDeg: v), from: 0);
  });
  shot('3c_neck_arrow', (t) async {
    await cam(t, [_it('neck_side_bend'), _it('squat')]);
    await _send(t, [(3500, 0)], (at, v) => frontNeck(at, tiltDeg: v), from: 0);
    await _tick(t, 4);
    await _send(t, [(600, 0)], (at, v) => frontNeck(at, tiltDeg: v), from: 0);
  });
  shot('3c_breath', (t) async {
    final breath = uxContent.exerciseList.firstWhere((e) => e.isBreathing).id;
    await cam(t, [_it(breath, sets: 1), _it('squat')]);
    await _tick(t, 5);
  });
  shot('3c_rest_last', (t) async {
    await cam(t, [_it('squat', rest: 8), _it('plank')]);
    await squatting(t);
    await _tap(t, 'ev.player.doneSet');
    await _tick(t, 4);
  });
  for (final (name, size, text) in const [
    ('320', Size(320, 640), 1.0),
    ('360', Size(360, 640), 1.0),
    ('360_text', Size(360, 640), 1.5),
    ('360x800', Size(360, 800), 1.0),
    ('412_text', Size(412, 915), 1.5),
  ]) {
    shot('3c_size_${name}_count', (t) async {
      await cam(t, [_it('split_squat'), _it('squat')], size: size, text: text);
      await squatting(t);
    });
    shot('3c_size_${name}_warning', (t) async {
      await cam(t, _session().items, size: size, text: text);
      await squatting(t);
      await leaning(t);
    });
    shot('3c_size_${name}_ready', (t) async {
      await cam(t, _session().items, size: size, text: text);
      await _tick(t, 1);
    });
    shot('3c_size_${name}_rest', (t) async {
      await cam(t, _session().items, size: size, text: text);
      await squatting(t);
      await _tap(t, 'ev.player.doneSet');
      await _tick(t, 2);
    });
  }

  // 4. Hareket değiştirme
  for (final picked in [false, true]) {
    shot(picked ? '4_swap_picked' : '4_swap', (t) async {
      await _open(t, _Host((c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => preview()))), premium: true);
      final icon = find.byIcon(Icons.swap_horiz_rounded);
      await t.scrollUntilVisible(icon.first, 200, scrollable: find.byType(Scrollable).last);
      await t.drag(find.byType(Scrollable).last, const Offset(0, -120));
      await t.pump();
      await t.tap(icon.first);
      await _tick(t, 1);
      if (picked) {
        await t.tap(find.byIcon(Icons.radio_button_off_rounded).first);
        await _tick(t, 1);
      }
    });
  }

  // 5. Dinlenme ve geçiş
  shot('5_ready', (t) async {
    await _open(t, _Host((_) {}));
    t.state<NavigatorState>(find.byType(Navigator).last).push(MaterialPageRoute<void>(builder: (_) => player()));
    await t.pump();
    await _tick(t, 1);
  });
  shot('5_rest_set', (t) async {
    await _open(t, player());
    await _tap(t, 'ev.player.doneSet');
    await _tick(t, 6);
  });
  shot('5_nasil_yapilir', wholeScreen: true, (t) async {
    await _open(t, player());
    await _tap(t, 'ev.player.startNow');
    await _tick(t, 8);
    await _tap(t, 'ev.player.howTo');
  });
  shot('5_rest_next', (t) async {
    await _open(t, player());
    for (var i = 0; i < 3; i++) {
      await _tap(t, 'ev.player.doneSet');
      if (i < 2) await _tap(t, 'ev.player.startNow');
    }
    await _tick(t, 6);
  });
  shot('5_switch_side', (t) async {
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: [_it('split_squat'), _it('squat')])));
    await _tap(t, 'ev.player.doneSet');
  });
  shot('5_rest_camera', (t) async {
    await _open(t, player(coach: true));
    await _frames(t, [(3500, 178)]);
    await _tick(t, 1);
    for (var i = 0; i < 3; i++) {
      await _tap(t, 'ev.player.doneSet');
      if (i < 2) await _tap(t, 'ev.player.startNow');
    }
    await _frames(t, [(300, 178)]);
    await _tick(t, 2);
  });

  // 5b. İlerleme: evdeki dambıllar, önerilen ağırlık, yavaş ve beklemeli tekrar
  Future<TodayFixture> gear(WidgetTester t, {List<double>? have}) async {
    final f = todayFixture(TodayCase.planned);
    f.profile
      ..goals = [Goal.buildMuscle]
      ..experience = Experience.regular
      ..activeDays = 3
      ..minutes = 30
      ..equipment = {Equipment.dumbbell}
      ..dumbbells = have;
    return f;
  }

  shot('5_dumbbell_ask', (t) async {
    await _open(t, preview(), f: await gear(t), premium: true);
    await t.drag(find.byType(ListView).first, const Offset(0, -260));
    await _tick(t, 1);
  });
  for (final (name, size, scale) in const [('5_dumbbell_sheet', protoSize, 1.0), ('5_dumbbell_sheet_small', Size(360, 640), 1.3)]) {
    shot(name, wholeScreen: true, (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(t, _Host((c) => showDumbbellSheet(c, lang: 'tr', selected: const [8, 10, 12.5])), size: size);
      await _tick(t, 1);
    });
  }
  // 5d. Yeni hareketin kilosu: hazır gelir, set sonunda "nasıl geldi?" sorulur, bulununca biter
  Future<void> finding(WidgetTester t, List<double>? have, {String id = 'dumbbell_floor_press', int sets = 4, Experience level = Experience.regular}) async {
    final f = await gear(t, have: have);
    f.profile.experience = level;
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: [_it(id, sets: sets, rest: 90), _it('dumbbell_row', sets: 4, rest: 90), _it('hammer_curl')])), f: f);
    await _tick(t, 1);
  }

  SessionPlayerController playing(WidgetTester t) => t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
  // Seti bitirir; [feel] verilirse cevaplar.
  Future<void> felt(WidgetTester t, LoadFeel? feel) async {
    final c = playing(t);
    if (c.phase == PlayerPhase.rest) c.skip();
    while (c.phase != PlayerPhase.rest || c.restIsSideSwitch) {
      c.skip();
    }
    await _tick(t, 9);
    if (feel == null) return;
    c.feel(feel);
    await _tick(t, 2);
  }

  const home = [2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0, 12.0, 13.0, 14.0, 15.0, 16.0, 18.0, 20.0];
  for (final edit in [false, true]) {
    shot(edit ? '5d_onizleme_duzenle' : '5d_onizleme', (t) async {
      final f = await gear(t, have: home);
      await _open(t, preview(), f: f, premium: true);
      await _tick(t, 1);
      if (edit) await _tap(t, 'ev.start.edit');
      await _tick(t, 1);
    });
  }
  shot('5d_onizleme_program', (t) async {
    await _open(t, SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0), f: await gear(t), premium: true);
    await _tick(t, 1);
  });
  shot('5d_hazir', (t) => finding(t, home));
  shot('5d_hazir_secilmedi', (t) => finding(t, const []));
  shot('5d_hazir_agir', (t) => finding(t, const [8, 12], level: Experience.newcomer));
  shot('5d_set', (t) async {
    await finding(t, home);
    await _tap(t, 'ev.player.startNow');
    await _tick(t, 10);
  });
  shot('5d_soru', (t) async {
    await finding(t, home);
    await felt(t, null);
  });
  shot('5d_soru_kilosuz', (t) async {
    await finding(t, const []);
    await felt(t, null);
  });
  shot('5d_artir', (t) async {
    await finding(t, home);
    await felt(t, LoadFeel.veryLight);
  });
  shot('5d_buldu', (t) async {
    await finding(t, home);
    await felt(t, LoadFeel.veryLight);
    await felt(t, LoadFeel.veryLight);
    await felt(t, LoadFeel.light);
    await felt(t, LoadFeel.right);
  });
  for (final (name, have, a) in const [
    ('ilk_tam', home, LoadFeel.right),
    ('agir', home, LoadFeel.heavy),
    ('buyuk_adim', [6.0, 12.0], LoadFeel.veryLight),
    ('en_agir', [4.0, 6.0], LoadFeel.veryLight),
    ('en_hafif', [6.0, 12.0], LoadFeel.heavy),
  ]) {
    shot('5d_$name', (t) async {
      await finding(t, have);
      await felt(t, a);
    });
  }
  shot('5d_son_set', (t) async {
    await finding(t, home, sets: 1);
    await felt(t, LoadFeel.veryLight);
  });
  for (final (name, eq) in const [('5d_tanisma', {Equipment.dumbbell}), ('5d_tanisma_halter', {Equipment.dumbbell, Equipment.barbell})]) {
    shot(name, (t) async {
      final f = await gear(t);
      f.profile
        ..equipment = eq
        ..onboardingDone = true;
      await _open(t, const BodyOnboardingScreen(), f: f);
      for (var i = 0; i < 4; i++) {
        await _tap(t, 'ev.common.continue');
      }
      await _tap(t, 'ev.home.adjust');
      if (eq.length > 1) await t.drag(find.byType(ListView).last, const Offset(0, -600));
      await _tick(t, 1);
    });
  }
  // 5e. Süre: tanışmada öneri, önizlemede ısınma ve soğuma düğmesi, seansta atlama
  shot('5e_sure', (t) async {
    final f = await gear(t, have: home);
    f.profile
      ..minutes = 45
      ..onboardingDone = true;
    await _open(t, const BodyOnboardingScreen(), f: f);
    for (var i = 0; i < 2; i++) {
      await _tap(t, 'ev.common.continue');
    }
    await _tick(t, 1);
  });
  for (final off in [false, true]) {
    shot(off ? '5e_kapali' : '5e_acik', (t) async {
      final f = await gear(t, have: home);
      f.profile
        ..minutes = 45
        ..skipEnds = off;
      await _open(t, preview(), f: f, premium: true);
      await _tick(t, 1);
      await t.drag(find.byType(ListView).first, const Offset(0, -900));
      await _tick(t, 1);
    });
  }
  for (final (name, block) in const [('5e_isinma', BlockKind.warmup), ('5e_soguma', BlockKind.cooldown)]) {
    shot(name, (t) async {
      final e = uxContent.exercise(block == BlockKind.warmup ? 'cat_cow' : 'figure_four_stretch')!;
      final end = BuiltItem(exercise: e, block: block, sets: 1, dosage: e.dosage, restSeconds: 5);
      final main = _it('dumbbell_row', sets: 1);
      await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: block == BlockKind.warmup ? [end, main] : [main, end])), f: await gear(t, have: home));
      await _tick(t, 1);
      if (block == BlockKind.cooldown) playing(t).skipItem();
      if (playing(t).phase != PlayerPhase.work) playing(t).skip();
      await _tick(t, 5);
    });
  }
  // 5f. Hazırlık seti (K-61): ısınması kapalı kişi ilk ağır hareketi önce hafif yapar.
  for (final (name, id, owned, step) in const [
    ('5f_once', 'dumbbell_row', <double>[2, 4, 6, 8, 10, 12], 0),
    ('5f_set', 'dumbbell_row', <double>[2, 4, 6, 8, 10, 12], 1),
    ('5f_sonra', 'dumbbell_rdl', <double>[2, 4, 6, 8, 10, 12], 2),
    ('5f_agirliksiz', 'goblet_squat', <double>[12], 1),
    ('5f_sirada', 'goblet_squat', <double>[2, 4, 6, 8, 10, 12], 3),
  ]) {
    shot(name, (t) async {
      final f = await gear(t, have: owned);
      f.profile
        ..skipEnds = true
        ..plannedLoads = {id: PlannedLoad(12, at: DateTime.now())};
      final items = [if (step == 3) _it('push_up', sets: 1), _it(id, sets: 4)];
      await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: items)), f: f);
      await _tick(t, 1);
      final c = playing(t);
      if (step > 0) c.skip();
      if (step > 1) c.skip();
      await _tick(t, step == 1 ? 7 : 2);
    });
  }
  for (final kind in const ['adjust', 'fixed']) {
    shot('5d_dambil_$kind', wholeScreen: true, (t) async {
      await _open(t, _Host((c) => showDumbbellSheet(c, lang: 'tr')), f: await gear(t));
      await _tick(t, 1);
      await _tap(t, 'ev.home.$kind');
    });
  }

  // 5c. Ağırlık seçimi ve kaydı: hazır program, kendi seansı, pencereler, dinlenme, zor geldi, özet
  shot('5c_program', (t) async {
    final f = await gear(t);
    f.progress.exerciseLog.add(ExerciseLog(exerciseId: 'dumbbell_row', at: DateTime.now().subtract(const Duration(days: 3)), index: 0, setsPlanned: 2, setsDone: 2, target: 10, done: 10, loadKg: 12, sets: const [SetResult(12, kg: 12), SetResult(10, kg: 12)], offPlan: true));
    await _open(t, SessionPreviewScreen(program: uxContent.program('dumbbell_strength')!, sessionIndex: 0), f: f, premium: true);
    await t.drag(find.byType(ListView).first, const Offset(0, -330));
    await _tick(t, 1);
  });
  shot('5c_kendi', (t) async {
    await _open(t, const CustomSessionScreen(firstExerciseId: 'dumbbell_biceps_curl'), f: await gear(t), premium: true);
    await _tick(t, 1);
  });
  for (final (name, size) in const [('5c_agirlik', protoSize), ('5c_agirlik_small', Size(360, 640))]) {
    shot(name, wholeScreen: true, (t) async {
      final f = await gear(t, have: [4, 6, 8, 10, 12.5]);
      await _open(t, _Host((c) => showLoadSheet(c, exercise: uxContent.exercise('dumbbell_biceps_curl')!, lang: 'tr', current: 8)), f: f, size: size);
      await _tick(t, 1);
    });
  }
  shot('5c_halter', wholeScreen: true, (t) async {
    await _open(t, _Host((c) => showLoadSheet(c, exercise: uxContent.exercise('barbell_row')!, lang: 'tr', current: 40)));
    await _tick(t, 1);
  });
  shot('5c_ayarlanabilir', wholeScreen: true, (t) async {
    final f = await gear(t);
    f.profile
      ..dumbbellCount = 2
      ..dumbbellRange = const DumbbellRange(2.5, 24, 2.5);
    await _open(t, _Host((c) => showDumbbellSheet(c, lang: 'tr')), f: f);
    await _tick(t, 1);
  });
  for (final (step, size) in const [
    ('hazir', protoSize),
    ('dinlenme', protoSize),
    ('dinlenme', Size(360, 640)),
    ('dogrula', protoSize),
    ('dogrula', Size(360, 640)),
    ('zor', protoSize),
    ('ozet', protoSize),
  ]) {
    shot('5c_${step}_${size.width.toInt()}', wholeScreen: step == 'zor' || step == 'ozet', (t) async {
      final f = await gear(t, have: [6, 8, 10, 12]);
      await _open(
        t,
        SessionPlayerScreen(session: BuiltSession(title: _session().title, items: [_it('dumbbell_biceps_curl')])),
        f: f,
        size: size,
        premium: true,
      );
      final c = t.widget<SessionPlayerView>(find.byType(SessionPlayerView)).player;
      if (step == 'hazir') return _tick(t, 1);
      c.setLoad(10);
      if (step == 'dogrula' || step == 'ozet') c.setCameraMode(true);
      await _tap(t, 'ev.player.startNow');
      await _tick(t, 32);
      if (step == 'zor') {
        await t.tap(find.byKey(const ValueKey('player-pause')));
        await _tick(t, 1);
        await _tap(t, 'ev.player.tooHard');
        return _tick(t, 1);
      }
      await _tap(t, 'ev.player.doneSet');
      await _tick(t, 2);
      if (step == 'ozet') {
        // İkinci seti kamera sayar, üçüncüsü kamerasız bitirilir.
        await _tap(t, 'ev.player.startNow');
        await _tick(t, 30);
        c.setCameraReps(9);
        await _tap(t, 'ev.player.doneSet');
        c.setCameraMode(false);
        await _tap(t, 'ev.player.startNow');
        await _tick(t, 32);
        await _tap(t, 'ev.player.doneSet');
        await _tick(t, 2);
        for (final it in c.items) {
          final row = find.widgetWithText(EvSheetOption, it.exercise.name.of('tr'));
          await t.scrollUntilVisible(row, 200, scrollable: find.byType(Scrollable).first);
          await t.tap(row);
          await _tick(t, 1);
        }
      }
    });
  }
  BuiltItem styled(String id, RepStyle style, {int amount = 10}) {
    final e = uxContent.exercise(id)!;
    return BuiltItem(
      exercise: e,
      block: BlockKind.main,
      sets: 3,
      dosage: Dosage(type: DosageType.reps, amount: amount, perSide: e.dosage.perSide, secondsPerRep: 5, style: style),
      restSeconds: 40,
    );
  }

  for (final (name, size) in const [('5_try_kg', protoSize), ('5_try_kg_small', Size(360, 640))]) {
    shot(name, (t) async {
      final s = BuiltSession(programId: 'journey', title: _session().title, items: [_it('dumbbell_shoulder_press'), _it('squat')]);
      final js = JourneySession(
        built: s,
        week: 3,
        day: 0,
        title: s.title,
        info: const [
          ItemInfo(exerciseId: 'dumbbell_shoulder_press', role: 'primary', family: 'vertical_push', slot: 'a', min: 8, max: 12, loadKg: 12, loadAdvice: 'heavier'),
        ],
      );
      final f = await gear(t, have: [10, 12]);
      f.progress.exerciseLog.add(ExerciseLog(
        exerciseId: 'dumbbell_shoulder_press',
        family: 'vertical_push',
        at: DateTime.now().subtract(const Duration(days: 3)),
        index: 0,
        setsPlanned: 3,
        setsDone: 3,
        target: 12,
        done: 12,
        loadKg: 10,
        sets: const [SetResult(12, kg: 10), SetResult(12, kg: 10), SetResult(12, kg: 10)],
      ));
      await _open(t, _Host((_) {}), f: f, size: size);
      t.state<NavigatorState>(find.byType(Navigator).last).push(MaterialPageRoute<void>(builder: (_) => SessionPlayerScreen(session: s, journey: js)));
      await t.pump();
      await _tick(t, 1);
    });
  }
  for (final (name, style, size) in const [
    ('5_slow', RepStyle.slow, protoSize),
    ('5_pause', RepStyle.pause, protoSize),
    ('5_pause_small', RepStyle.pause, Size(360, 640)),
  ]) {
    shot(name, (t) async {
      final s = BuiltSession(title: _session().title, items: [styled('decline_push_up', style), styled('single_leg_glute_bridge', style)]);
      await _open(t, SessionPlayerScreen(session: s), size: size);
      await _tick(t, 9);
    });
  }
  shot('5_pause_next', (t) async {
    final s = BuiltSession(title: _session().title, items: [styled('decline_push_up', RepStyle.pause), _it('squat')]);
    await _open(t, SessionPlayerScreen(session: s));
    await _tap(t, 'ev.player.doneSet');
    await _tick(t, 6);
  });

  // 6. Duraklatma, ağrı ve çıkış
  for (final (name, size) in const [('6_pause', protoSize), ('6_pause_small', Size(360, 640))]) {
    shot(name, (t) async {
      await _open(t, _Host((c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => preview()))), size: size, premium: true);
      await _startJourney(t);
      await t.tap(find.byIcon(Icons.close_rounded));
      await _tick(t, 1);
      stdout.writeln('BITIR $name: dokunulabilir=${find.text('ev.player.end'.tr()).hitTestable().evaluate().isNotEmpty}');
    });
  }
  // Daha kolay sürümü olan harekette bir seçenek daha çıkar.
  for (final (name, size, scale) in const [
    ('6_pause_easier', protoSize, 1.0),
    ('6_pause_easier_360x800', Size(360, 800), 1.0),
    ('6_pause_easier_360x640', Size(360, 640), 1.0),
    ('6_pause_easier_320x640', Size(320, 640), 1.3),
    ('6_pause_easier_text130', protoSize, 1.3),
  ]) {
    shot(name, (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(t, _Host((c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => preview()))), premium: true, size: size);
      await _startJourney(t);
      for (var i = 0; i < 8; i++) {
        await t.tap(find.byIcon(Icons.close_rounded));
        await _tick(t, 1);
        if (find.byIcon(Icons.south_rounded).evaluate().isNotEmpty) {
          final end = find.text('ev.player.end'.tr());
          stdout.writeln('BITIR $name: dokunulabilir=${end.hitTestable().evaluate().isNotEmpty} kutu=${t.getRect(end)}');
          return;
        }
        await _tap(t, 'ev.player.skipExercise');
        await _tap(t, 'ev.player.startNow');
      }
    });
  }
  for (final (name, size, scale) in const [
    ('6_pain', protoSize, 1.0),
    ('6_pain_360x640', Size(360, 640), 1.0),
    ('6_pain_320x640', Size(320, 640), 1.3),
  ]) {
    shot(name, (t) async {
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(t, _Host((c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => preview()))), premium: true, size: size);
      await _startJourney(t);
      await t.tap(find.byIcon(Icons.close_rounded));
      await _tick(t, 1);
      await _tap(t, 'ev.pain.button');
      await _tick(t, 1);
    });
  }
  // Bitirme onayı (yalnız yeni tasarımda var).
  for (final (name, seconds, size) in const [
    ('6_confirm', 95, protoSize),
    ('6_confirm_short', 6, protoSize),
    ('6_confirm_360x640', 95, Size(360, 640)),
  ]) {
    shot(name, (t) async {
      await _open(t, _Host((c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => player()))), size: size);
      await _tick(t, seconds);
      await t.tap(find.byIcon(Icons.close_rounded));
      await _tick(t, 1);
      await _tap(t, 'ev.player.end');
    });
  }
  shot('6_pause_camera', (t) async {
    await _open(t, _Host((c) => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => player(coach: true)))));
    await _tick(t, 1);
    await _frames(t, [(3500, 178)]);
    await _tick(t, 1);
    await _frames(t, [(700, 95), (300, 95), (700, 178)]);
    await t.tap(find.byIcon(Icons.close_rounded));
    await _tick(t, 1);
  });

  // 8. Gerçek takip: tekrar, ağırlık ve "geçen sefer".
  ExerciseLog past(String id, List<SetResult> sets, int daysAgo) => ExerciseLog(
    exerciseId: id,
    at: DateTime.now().subtract(Duration(days: daysAgo)),
    index: 0,
    setsPlanned: sets.length,
    setsDone: sets.length,
    target: 12,
    done: ExerciseLog.averageOf(sets),
    loadKg: mainLoad(sets),
    sets: sets,
    offPlan: true,
  );
  TodayFixture tracked() =>
      todayFixture(TodayCase.planned)
        ..progress.exerciseLog.addAll([
          past('push_up', const [SetResult(12), SetResult(11), SetResult(9)], 3),
          past('dumbbell_row', const [SetResult(12, kg: 10), SetResult(12, kg: 10), SetResult(9, kg: 10)], 3),
          past('dumbbell_biceps_curl', const [SetResult(12, kg: 7.5), SetResult(10, kg: 7.5)], 3),
        ]);
  Future<void> track(WidgetTester t, List<BuiltItem> items, {Size size = protoSize, double text = 1}) async {
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, SessionPlayerScreen(session: BuiltSession(title: _session().title, items: items)), f: tracked(), size: size);
    await _tick(t, 1);
  }

  Future<void> begin(WidgetTester t) async {
    if (find.text('ev.player.ready'.tr()).evaluate().isNotEmpty) await tapReady(t);
    if (find.text('ev.player.startNow'.tr()).evaluate().isNotEmpty) await _tap(t, 'ev.player.startNow');
  }

  Future<void> finishSet(WidgetTester t) async {
    await begin(t);
    await _tick(t, 2);
    await _tap(t, 'ev.player.doneSet');
    await _tick(t, 4);
  }

  for (final (tag, size, text) in const [('', protoSize, 1.0), ('_360x640', Size(360, 640), 1.0), ('_320x640', Size(320, 640), 1.3)]) {
    shot('8_hazir$tag', (t) => track(t, [_it('dumbbell_row'), _it('push_up')], size: size, text: text));
    shot('8_set$tag', (t) async {
      await track(t, [_it('dumbbell_biceps_curl'), _it('push_up')], size: size, text: text);
      await begin(t);
      await _tick(t, 20);
    });
    shot('8_hedef$tag', (t) async {
      await track(t, [_it('push_up'), _it('dumbbell_row')], size: size, text: text);
      await begin(t);
      await _tick(t, 60);
    });
    shot('8_dinlenme_ayni$tag', (t) async {
      await track(t, [_it('dumbbell_biceps_curl'), _it('push_up')], size: size, text: text);
      await finishSet(t);
    });
    shot('8_dinlenme_baska$tag', (t) async {
      await track(t, [_it('dumbbell_biceps_curl', sets: 1), _it('dumbbell_row')], size: size, text: text);
      await finishSet(t);
    });
    Future<void> toSummary(WidgetTester t) async {
      await track(t, [_it('push_up', sets: 2), _it('dumbbell_biceps_curl', sets: 2)], size: size, text: text);
      for (var i = 0; i < 4; i++) {
        await begin(t);
        await _tick(t, 24);
        await _tap(t, 'ev.player.doneSet');
      }
      await _tick(t, 3);
    }

    shot('8_ozet$tag', toSummary, wholeScreen: true);
    shot('8_ozet_liste$tag', (t) async {
      await toSummary(t);
      await t.drag(find.byType(ListView).first, const Offset(0, -900));
      await _tick(t, 1);
    }, wholeScreen: true);
    shot('8_ozet_duzelt$tag', (t) async {
      await toSummary(t);
      await t.scrollUntilVisible(find.byIcon(Icons.edit_outlined).last, 200, scrollable: find.byType(Scrollable).first);
      await t.tap(find.byIcon(Icons.edit_outlined).last);
      await _tick(t, 1);
    }, wholeScreen: true);
  }
  shot('8_kilo', (t) async {
    await track(t, [_it('dumbbell_lateral_raise'), _it('push_up')]);
    await finishSet(t);
    await t.tap(find.text('–'));
    await t.pump(const Duration(milliseconds: 600));
    await _tick(t, 1);
  }, wholeScreen: true);

  // 7. Sonuç
  BuiltSession journeySession() =>
      BuiltSession(programId: BodyProgress.journeyId, sessionIndex: 14, title: _session().title, items: _session().items);
  Widget summary({int done = 6, bool safety = false, int seconds = 1140}) => SessionSummaryScreen(
    session: journeySession(),
    seconds: seconds,
    workSeconds: seconds * 6 ~/ 10,
    completedItems: done,
    stoppedForSafety: safety,
  );
  shot('7_summary', (t) => _open(t, summary(), premium: true));
  shot('7_summary_free', (t) => _open(t, summary()));
  shot('7_summary_partial', (t) => _open(t, summary(done: 3, seconds: 560), premium: true));
  shot('7_summary_safety', (t) => _open(t, summary(done: 2, safety: true, seconds: 372), premium: true));
  shot('7_summary_safety_short', (t) => _open(t, summary(done: 0, safety: true, seconds: 38), premium: true));
  shot('7_summary_safety_320x640', (t) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await _open(t, summary(done: 2, safety: true, seconds: 372), premium: true, size: const Size(320, 640));
  });
  shot(
    '7_camera_result',
    (t) => _open(
      t,
      CoachResultScreen(
        exercise: uxContent.exercise('squat')!,
        spec: CoachSpecs.squat,
        summary: const MovementSummary(
          specId: 'squat',
          reps: 8,
          partialAttempts: 2,
          durationMs: 64000,
          activeMs: 60000,
          trackingCoverage: 0.92,
          repRecords: [],
          faultCounts: {'chestUp': 3, 'heelsDown': 1},
          lowConfidenceFaults: {'heelsDown'},
          romMetric: 'knee',
          romValues: [72, 80, 78],
        ),
      ),
    ),
  );
}
