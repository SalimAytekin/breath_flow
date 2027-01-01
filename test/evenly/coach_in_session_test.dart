import 'dart:math' as math;

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../coach/sim/body3d.dart';
import '../coach/sim/motions.dart';
import '../coach/sim/run_sim.dart';
import 'ux_harness.dart';

/// Kamera koçu seansın içinde: benzetilmiş kişi hareketi yapar, oynatıcı sayar,
/// konuşur, set değiştirir. Koç takılırsa antrenman beklemez; kamera açılıp
/// kapanınca tekrar ve süre kaybolmaz.
final List<String> _spoken = [];
bool _cameraFails = false;

void _phone() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('flutter.baseflow.com/permissions/methods'), (c) async => c.method == 'requestPermissions' ? {1: 1} : 1);
  m.setMockMethodCallHandler(SystemChannels.platform_views, (c) async => c.method == 'create' ? 1 : null);
  m.setMockMethodCallHandler(const MethodChannel('com.breathflow.app/evenly_pose'), (c) async {
    if (c.method == 'start' && _cameraFails) throw PlatformException(code: 'camera');
    return c.method == 'start' ? {'textureId': 1, 'front': true} : null;
  });
  m.setMockMethodCallHandler(const MethodChannel('com.breathflow.app/evenly_pose_frames'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async {
    if (c.method == 'speak') _spoken.add('${c.arguments is Map ? (c.arguments as Map)['text'] : c.arguments}');
    return c.method == 'getVoices' ? <Object>[] : 1;
  });
}

/// Kameranın karşısındaki kişi. Kareler gerçek hızda akar; saat de onlarla ilerler.
class _Person {
  final WidgetTester t;
  final Motion m;
  late final Cam cam;
  int _at = 1000;
  final _rnd = math.Random(3);

  _Person(this.t, this.m) {
    cam = fit(Cam(azimuth: m.az, height: m.height), [for (final f in script(m, reps: 2)) joints(f.$2, pin: f.$3, home: m.start)]);
  }

  Future<void> _show(P p, Pin pin, int ms) async {
    _at += ms;
    final f = shoot(_at, joints(p, pin: pin, home: m.start), cam, noise: .002, rnd: _rnd);
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      'com.breathflow.app/evenly_pose_frames',
      const StandardMethodCodec().encodeSuccessEnvelope(f.encode()),
      (_) {},
    );
    await t.pump(Duration(milliseconds: ms));
  }

  Future<void> still(int seconds, {P? pose}) async {
    for (var i = 0; i < seconds * 10; i++) {
      await _show(pose ?? m.start, m.pin, 100);
    }
  }

  Future<void> reps(int n, {P Function(P)? tweak, double amp = 1}) async {
    var last = 0;
    for (final (at, p, pin) in script(m, reps: n, ready: 100, amp: amp, tweak: tweak, fps: 15)) {
      await _show(p, pin, at - last);
      last = at;
    }
  }
}

BuiltItem _it(String id, {int sets = 2, int? amount, int rest = 20, bool? perSide}) {
  final e = uxContent.exercise(id)!, d = e.dosage;
  return BuiltItem(
    exercise: e,
    block: BlockKind.main,
    sets: sets,
    dosage: Dosage(type: d.type, amount: amount ?? d.amount, perSide: perSide ?? d.perSide, secondsPerRep: d.secondsPerRep),
    restSeconds: rest,
  );
}

Future<void> _open(WidgetTester t, List<BuiltItem> items, {bool coach = true}) async {
  SessionPlayerScreen.debugNow = () => t.binding.clock.now().millisecondsSinceEpoch;
  final s = BuiltSession(programId: BodyProgress.journeyId, sessionIndex: 3, title: const LText({'tr': 'Deneme', 'en': 'Try'}), items: items);
  await pumpUx(t, SessionPlayerScreen(session: s, coach: coach), access: EvenlyAccess(premium: true));
  await t.pump(const Duration(milliseconds: 50));
  await t.pump(const Duration(milliseconds: 50));
  if (!coach) await tapReady(t);
}

Finder _count(int n) => find.text('$n');

/// Tekrar sayacında yazan sayı ("5 / 12").
int _shown(WidgetTester t) {
  final all = t.widgetList<Text>(find.byType(Text)).map((w) => w.data).whereType<String>().map(int.tryParse).whereType<int>();
  return all.isEmpty ? -1 : all.first;
}

Iterable<String> _saidWith(String part) => _spoken.where((s) => s.contains(part));

void main() {
  setUpAll(uxSetUpAll);
  setUp(() {
    SharedPreferences.setMockInitialValues({for (final id in ['safety', 'camera']) EvIntro.key(id): true});
    ResumeStore.instance.debugReset();
    CoachLauncher.debugPlatform = 'android';
    _spoken.clear();
    _cameraFails = false;
    _phone();
  });
  tearDown(() {
    CoachLauncher.debugPlatform = null;
    SessionPlayerScreen.debugNow = null;
  });

  testWidgets('doğru yapılan set: sayılır, son tekrarlar duyurulur, kendiliğinden dinlenmeye geçer, koç gevezelik etmez', (t) async {
    await _open(t, [_it('dumbbell_biceps_curl', amount: 10), _it('squat')]);
    final p = _Person(t, motions['dumbbell_biceps_curl']!);
    await p.still(20);
    expect(_saidWith('ev.voice.goReps'.tr(args: ['10'])), hasLength(1), reason: '$_spoken');
    await p.reps(10);
    expect(find.text('ev.player.rest'.tr()), findsWidgets);
    expect(_spoken, contains('3'));
    expect(_spoken, contains('7. ${'ev.voice.last3'.tr()}'));
    expect(_spoken, contains('9. ${'ev.voice.lastOne'.tr()}'));
    expect(_spoken, contains('10'));
    final praise = 'ev.cue.reached'.tr(args: ['ev.cue.guide.lowerSlow'.tr()]);
    expect(_spoken.where((s) => s == praise).length, inInclusiveRange(1, 2), reason: '$_spoken');
    expect(_spoken.where((s) => s == 'ev.cue.elbowsStill'.tr() || s == 'ev.cue.noSwing'.tr()), isEmpty);
    // İkinci set, yerini kaybetmeyen kişiyi bekletmeden başlar.
    _spoken.clear();
    await p.still(21);
    expect(_saidWith('ev.voice.goReps'.tr(args: ['10'])), hasLength(1), reason: '$_spoken');
    await p.reps(2);
    expect(_count(2), findsWidgets);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('yanlış form: uyarılır, düzelince söylenir, sonraki setten önce hatırlatılır', (t) async {
    await _open(t, [_it('squat', amount: 6), _it('dumbbell_biceps_curl')]);
    final p = _Person(t, motions['squat']!);
    await p.still(6);
    await p.reps(3, tweak: (x) => {...pose(x), 't': pose(x)['t']! * 1.75});
    expect(_spoken, contains('ev.cue.chestUp'.tr()), reason: '$_spoken');
    await p.reps(3);
    expect(_spoken, contains('ev.cue.corrected'.tr()), reason: '$_spoken');
    expect(_spoken, contains('ev.voice.nextSetCare'.tr(args: ['ev.cue.chestUp'.tr()])), reason: '$_spoken');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('sırayla yapılan harekette iki taraf tek settir; "taraf değiştir" denmez', (t) async {
    await _open(t, [_it('dead_bug', amount: 3), _it('squat')]);
    final p = _Person(t, motions['dead_bug']!);
    await p.still(6);
    expect(_saidWith('ev.voice.goAlternate'.tr(args: ['6'])), hasLength(1), reason: '$_spoken');
    await p.reps(5);
    expect(_count(5), findsWidgets);
    expect(find.text('ev.player.rest'.tr()), findsNothing);
    await p.reps(1);
    expect(find.text('ev.player.rest'.tr()), findsWidgets);
    expect(_spoken, isNot(contains('ev.voice.switchSide'.tr())));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('boyun eğme: sağ ve sol ayrı sayılır, set iki kez yaptırılmaz', (t) async {
    await _open(t, [_it('neck_side_bend', amount: 2), _it('squat')]);
    final p = _Person(t, motions['neck_side_bend']!);
    await p.still(6);
    await p.reps(4);
    expect(find.text('ev.player.rest'.tr()), findsWidgets, reason: '$_spoken');
    expect(_spoken.where((s) => s == '1' || s == '3'), isNotEmpty);
    expect(_spoken, isNot(contains('ev.voice.switchSide'.tr())));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera set ortasında açılırsa kalınan tekrardan sayar; kapanırsa tempo kaldığı yerden sürer', (t) async {
    await _open(t, [_it('dumbbell_biceps_curl', amount: 12), _it('squat')], coach: false);
    for (var i = 0; i < 5 + 10; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(_count(3), findsWidgets, reason: 'tempo 3 saniyede bir');
    await t.tap(find.byTooltip('ev.player.coachToggle'.tr()).first);
    await t.pump(const Duration(milliseconds: 600));
    final p = _Person(t, motions['dumbbell_biceps_curl']!);
    await p.still(6);
    await p.reps(2);
    expect(_count(5), findsWidgets, reason: '3 tempo + 2 kamera');
    await t.tap(find.text('ev.live.noCamera'.tr()));
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(seconds: 1));
    for (var i = 0; i < 3 + 3; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(_shown(t), inInclusiveRange(6, 7));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera açılmazsa antrenman beklemez, kamerasız sürer', (t) async {
    _cameraFails = true;
    await _open(t, [_it('squat'), _it('dumbbell_biceps_curl')]);
    for (var i = 0; i < 15; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    expect(_spoken, contains('ev.voice.cameraOff'.tr()));
    expect(_saidWith('ev.voice.goReps'.tr(args: ['${uxContent.exercise('squat')!.dosage.amount}'])), hasLength(1));
    expect(_shown(t), inInclusiveRange(1, 4));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kişi görülüyor ama hareket sayılamıyorsa set takılmaz: tempo devralır', (t) async {
    await _open(t, [_it('dumbbell_biceps_curl', amount: 10), _it('squat')]);
    final p = _Person(t, motions['dumbbell_biceps_curl']!);
    await p.still(18);
    // Kol neredeyse hiç kıpırdamıyor: kamera bir şey sayamaz.
    await p.reps(9, amp: .12);
    expect(_spoken, contains('ev.voice.tempoNow'.tr()), reason: '$_spoken');
    expect(find.textContaining('/ 10'), findsWidgets);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera saymayan harekette (kitap açma) tempo sayar, set biter', (t) async {
    await _open(t, [_it('open_book', amount: 5, perSide: false), _it('squat')]);
    final p = _Person(t, motions['open_book']!);
    await p.still(10);
    await p.reps(12);
    expect(find.text('ev.player.rest'.tr()), findsWidgets, reason: '$_spoken');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('süreli tekrarlı harekette süre ilk saniyeden işler', (t) async {
    await _open(t, [_it('high_knees'), _it('squat')]);
    final p = _Person(t, motions['high_knees']!);
    await p.still(5);
    await p.reps(12);
    final total = uxContent.exercise('high_knees')!.dosage.amount;
    final shown = [for (var i = 1; i <= total; i++) i].where((n) => _count(n).evaluate().isNotEmpty);
    expect(shown.isNotEmpty && shown.first < total, isTrue, reason: '$shown');
    await t.pumpWidget(const SizedBox());
  });
}
