import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/widgets/ev_celebration.dart';
import 'package:breathe_flow/evenly/widgets/ev_coach.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/application/workout_interruptions.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/engine.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_player_view.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/engine/pose_frame.dart';
import 'package:breathe_flow/features/coach/application/coach_dev.dart';
import 'package:breathe_flow/features/coach/platform/pose_model_store.dart';
import 'package:breathe_flow/features/coach/platform/pose_stream.dart';
import 'package:breathe_flow/features/coach/ui/coach_debug_panel.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../coach/synthetic_pose.dart';
import 'ux_harness.dart';

/// Duraklatma, çıkış ve güvenlik durdurmasının davranışı: sayaç, ses, kamera
/// sayımı ve kayıt. Görünüm testleri `session_pause_layout_test.dart`'ta.
final List<String> _spoken = [];
final List<String> _camera = [];
final List<Map> _starts = [];
int _t = 0;

void _phone() {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/permissions/methods'),
    (c) async => c.method == 'requestPermissions' ? {1: 1} : 1,
  );
  m.setMockMethodCallHandler(SystemChannels.platform_views, (c) async => c.method == 'create' ? 1 : null);
  m.setMockMethodCallHandler(const MethodChannel('com.breathflow.app/evenly_pose'), (c) async {
    _camera.add(c.method);
    if (c.method != 'start') return null;
    final a = c.arguments as Map;
    _starts.add(a);
    return {'textureId': 1, 'front': true, 'accurate': a['accurate'], 'mediapipe': a['mediapipe'] != null};
  });
  m.setMockMethodCallHandler(const MethodChannel('com.breathflow.app/evenly_pose_frames'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async {
    if (c.method == 'speak') _spoken.add('${c.arguments is Map ? (c.arguments as Map)['text'] : c.arguments}');
    return c.method == 'getVoices' ? <Object>[] : 1;
  });
}

/// Sentetik kareler: diz açısı zaman çizgisi (178 ayakta, 95 çömelmiş).
Future<void> _frames(WidgetTester t, List<(int, double)> keys, {double from = 178, PoseFrame Function(int at, double knee)? pose}) async {
  for (final (at, knee) in timeline(from, keys, t0: _t)) {
    _t = at;
    await _emit(t, (pose?.call(at, knee) ?? sideBody(at, kneeInterior: knee)).encode());
  }
  await t.pump(const Duration(milliseconds: 100));
}

/// Kadrajda kimse yok.
Future<void> _gone(WidgetTester t, int ms) async {
  for (final (at, _) in timeline(0, [(ms, 0)], t0: _t)) {
    _t = at;
    await _emit(t, sideBody(at).encode()..[5] = 0);
  }
  await t.pump(const Duration(milliseconds: 100));
}

Future<void> _emit(WidgetTester t, Float64List data) => t.binding.defaultBinaryMessenger.handlePlatformMessage(
  'com.breathflow.app/evenly_pose_frames',
  const StandardMethodCodec().encodeSuccessEnvelope(data),
  (_) {},
);

const _squat = [(700, 95.0), (300, 95.0), (700, 178.0)];

BuiltItem _it(String id, {int sets = 3, int rest = 40}) {
  final e = uxContent.exercise(id)!;
  return BuiltItem(exercise: e, block: BlockKind.main, sets: sets, dosage: e.dosage, restSeconds: rest);
}

BuiltSession _session([List<String> ids = const ['squat', 'glute_bridge', 'calf_raise']]) => BuiltSession(
  programId: BodyProgress.journeyId,
  sessionIndex: 3,
  title: const LText({'tr': 'Alt vücut', 'en': 'Lower body'}),
  items: [for (final id in ids) _it(id)],
);

Future<void> _open(WidgetTester t, {bool coach = false, BuiltSession? session, bool journey = false}) async {
  SessionPlayerScreen.debugNow = () => t.binding.clock.now().millisecondsSinceEpoch;
  final s = session ?? _session();
  final js = journey ? JourneySession(built: s, week: 1, day: 1, title: s.title) : null;
  await pumpUx(t, SessionPlayerScreen(session: s, coach: coach, journey: js), access: EvenlyAccess(premium: true));
  await t.pump(const Duration(milliseconds: 50));
  await t.pump(const Duration(milliseconds: 50));
  if (!coach) await tapReady(t);
}

Future<void> _wait(WidgetTester t, int s) async {
  for (var i = 0; i < s; i++) {
    await t.pump(const Duration(seconds: 1));
  }
}

Future<void> _tap(WidgetTester t, String text) async {
  final f = find.text(text).last;
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await t.pump();
  await t.pump(const Duration(milliseconds: 600));
}

/// İlk set başlar, kişi "Bitti" der: set arası dinlenme.
Future<void> _toRest(WidgetTester t) async {
  await _wait(t, 6);
  await _tap(t, 'ev.player.doneSet'.tr());
}

Future<void> _pause(WidgetTester t) async {
  await t.tap(find.byIcon(Icons.close_rounded).first);
  await t.pump();
  await t.pump(const Duration(milliseconds: 600));
}

class _Models extends PoseModelStore {
  final Set<PoseModel> have;
  _Models(this.have);
  @override
  Future<String?> path(PoseModel m) async => have.contains(m) ? '/modeller/${m.id}.task' : null;
}

/// Kameralı ekranda sayılan tekrar.
Finder _count(int n) => find.text('$n');

void main() {
  setUpAll(uxSetUpAll);
  setUp(() {
    SharedPreferences.setMockInitialValues({
      for (final id in ['safety', 'camera']) EvIntro.key(id): true,
    });
    ResumeStore.instance.debugReset();
    CoachLauncher.debugPlatform = 'android';
    _spoken.clear();
    _camera.clear();
    _starts.clear();
    _t = 0;
    _phone();
  });
  tearDown(() {
    CoachLauncher.debugPlatform = null;
    SessionPlayerScreen.debugNow = null;
  });

  testWidgets('yarım seansa devamda adım numarası asıl seansınkidir (3/5, 1/3 değil)', (t) async {
    final s = _session(['squat', 'glute_bridge', 'calf_raise', 'squat', 'glute_bridge']);
    final p = ResumePoint(
      key: 'journey|3|test',
      programId: s.programId,
      sessionIndex: s.sessionIndex,
      title: s.title,
      items: s.items,
      itemIndex: 2,
      seconds: 120,
      workSeconds: 60,
      completedItems: 2,
      savedAt: DateTime.now(),
    );
    final run = ResumeRun.build(p, DateTime.now())!;
    expect(run.items.length, 3);
    await pumpUx(t, SessionPlayerScreen(session: p.session, resume: run), access: EvenlyAccess(premium: true));
    await t.pump(const Duration(milliseconds: 50));
    await t.pump(const Duration(milliseconds: 50));
    expect(find.text('ev.player.step'.tr(args: ['3', '5'])), findsOneWidget);
    expect(find.text('ev.player.step'.tr(args: ['1', '3'])), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('duraklatmada tempo sayacı ve ses durur; devamda kaldığı sayıdan sürer', (t) async {
    await _open(t);
    await _wait(t, 10);
    await _pause(t);
    _spoken.clear();
    final before = t.widgetList<Text>(find.byType(Text)).map((w) => w.data).where((d) => d != null && int.tryParse(d) != null).toList();
    await _wait(t, 30);
    final after = t.widgetList<Text>(find.byType(Text)).map((w) => w.data).where((d) => d != null && int.tryParse(d) != null).toList();
    expect(after, before);
    expect(_spoken, isEmpty);
    await _tap(t, 'ev.player.resume'.tr());
    await _wait(t, 4);
    expect(_spoken, isNotEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('duraklatmada kameranın gördüğü hareket sayılmaz, koç konuşmaz', (t) async {
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    await _frames(t, [..._squat, (300, 178)]);
    await _frames(t, [..._squat, (300, 178)]);
    expect(_count(2), findsWidgets);
    await _pause(t);
    _spoken.clear();
    for (var i = 0; i < 3; i++) {
      await _frames(t, [..._squat, (300, 178)]);
    }
    await _wait(t, 2);
    expect(_spoken, isEmpty, reason: 'duraklatmada koç konuşmamalı');
    await _tap(t, 'ev.player.resume'.tr());
    await _frames(t, [(600, 178)]);
    expect(_count(2), findsWidgets, reason: 'duraklatmadaki hareketler sonradan eklenmemeli');
    expect(_count(5), findsNothing);
    await _frames(t, [..._squat, (300, 178)]);
    expect(_count(3), findsWidgets, reason: 'devamda sayım kaldığı yerden sürer');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('antrenmanın kamerası, geliştirici menüsünde seçilen poz modeliyle açılır', (t) async {
    final dev = CoachDevSettings.instance, store = PoseModelStore.instance;
    addTearDown(() async {
      PoseModelStore.instance = store;
      await dev.update(model: PoseModel.mlkitBase);
    });
    // Varsayılan: ML Kit Base, köşede yazı yok.
    await _open(t, coach: true);
    await _wait(t, 1);
    expect(_starts.single, {'lens': 'front', 'accurate': false});
    expect(find.byType(CoachModelBadge), findsOneWidget);
    expect(find.textContaining('ML Kit'), findsNothing);
    await t.pumpWidget(const SizedBox());

    // Seçilen MediaPipe modeli telefonda: dosyası native tarafa gider.
    PoseModelStore.instance = _Models({PoseModel.mediapipeHeavy});
    await dev.update(model: PoseModel.mediapipeHeavy);
    _starts.clear();
    await _open(t, coach: true);
    await _wait(t, 1);
    expect(_starts.single['mediapipe'], '/modeller/mediapipe-heavy.task');
    expect(find.text('MediaPipe Heavy'), findsOneWidget);
    await t.pumpWidget(const SizedBox());

    // Dosya yoksa ML Kit'le sürer ve bunu yazar.
    PoseModelStore.instance = _Models(const {});
    _starts.clear();
    await _open(t, coach: true);
    await _wait(t, 1);
    expect(_starts.single.containsKey('mediapipe'), isFalse);
    expect(find.text('MediaPipe Heavy açılamadı: ML Kit Base'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('güvenlik durdurmasında kutlama sesi yok, sıradaki hareket söylenmez', (t) async {
    await _open(t);
    await _wait(t, 8);
    await _pause(t);
    _spoken.clear();
    await _tap(t, 'ev.pain.button'.tr());
    await _tap(t, 'ev.pain.severe'.tr());
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SessionSummaryScreen), findsOneWidget);
    expect(_spoken, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  /// Ekrandaki sayılar (sayaç, tempo): duraklatmada değişmemeli.
  List<String?> shown(WidgetTester t) =>
      t.widgetList<Text>(find.byType(Text)).map((w) => w.data).where((d) => d != null && int.tryParse(d) != null).toList();

  testWidgets('duraklatma paneli dışarı dokunma ve geri tuşuyla antrenmanı başlatmaz', (t) async {
    await _open(t);
    await _wait(t, 8);
    await _pause(t);
    _spoken.clear();
    final before = shown(t);
    await t.tapAt(const Offset(200, 20));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    await _wait(t, 10);
    expect(shown(t), before);
    expect(_spoken, isEmpty);
    await _tap(t, 'ev.player.resume'.tr());
    await _wait(t, 4);
    expect(find.text('ev.player.paused'.tr()), findsNothing);
    expect(_spoken, isNotEmpty, reason: 'açık "Devam et" antrenmanı sürdürür');
    await t.pumpWidget(const SizedBox());
  });

  for (final how in ['dışarı dokunma', 'geri tuşu']) {
    testWidgets('hareketi değiştir penceresi seçimsiz kapanırsa ($how) duraklatmaya dönülür', (t) async {
      await _open(t, journey: true);
      await _wait(t, 8);
      await _pause(t);
      await _tap(t, 'ev.swap.title'.tr());
      expect(find.text('ev.player.paused'.tr()), findsNothing, reason: 'değiştirme penceresi açık');
      _spoken.clear();
      final before = shown(t);
      if (how == 'geri tuşu') {
        await t.binding.handlePopRoute();
      } else {
        await t.tapAt(const Offset(200, 20));
      }
      await t.pump(const Duration(milliseconds: 600));
      expect(find.text('ev.player.paused'.tr()), findsOneWidget);
      await _wait(t, 10);
      expect(shown(t), before, reason: 'sayaç ilerlememeli');
      expect(_spoken, isEmpty, reason: 'ses başlamamalı');
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('dinlenmede, alternatifler varken değiştirme penceresi geri tuşuyla kapanırsa duraklatmaya dönülür', (t) async {
    await _open(t, journey: true);
    await _toRest(t);
    expect(find.text('ev.player.rest'.tr()), findsWidgets);
    await _pause(t);
    await _tap(t, 'ev.swap.title'.tr());
    expect(find.text('ev.swap.apply'.tr()), findsOneWidget);
    _spoken.clear();
    final before = shown(t);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    await _wait(t, 5);
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    expect(shown(t), before);
    expect(_spoken, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  // Aşama 2.1: pencere hangi anda ve nasıl kapanırsa kapansın antrenmanı yalnız açık seçim başlatır.
  final moments = <String, Future<void> Function(WidgetTester)>{
    'hazırlık': (t) async => _open(t, journey: true),
    'aktif hareket': (t) async {
      await _open(t, journey: true);
      await _wait(t, 8);
    },
    'dinlenme': (t) async {
      await _open(t, journey: true);
      await _toRest(t);
      expect(find.text('ev.player.rest'.tr()), findsWidgets);
    },
    'taraf değişimi': (t) async {
      await _open(t, journey: true, session: _session(const ['split_squat', 'push_up']));
      for (var i = 0; i < 150 && find.text('ev.player.switchSide'.tr()).evaluate().isEmpty; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      expect(find.text('ev.player.switchSide'.tr()), findsWidgets);
    },
    'kamera': (t) async {
      await _open(t, journey: true, coach: true);
      await _frames(t, [(3500, 178)]);
      await _wait(t, 4);
      await _frames(t, [..._squat, (300, 178)]);
      expect(_count(1), findsWidgets);
    },
  };
  for (final MapEntry(key: moment, value: reach) in moments.entries) {
    testWidgets('değiştirme penceresi seçimsiz kapanınca antrenman başlamaz: $moment', (t) async {
      await reach(t);
      await _pause(t);
      final before = shown(t);
      _spoken.clear();
      for (final how in ['geri', 'dış', 'sürükle']) {
        await _tap(t, 'ev.swap.title'.tr());
        expect(find.text('ev.swap.skipToday'.tr()), findsOneWidget, reason: how);
        switch (how) {
          case 'geri':
            await t.binding.handlePopRoute();
          case 'dış':
            await t.tapAt(const Offset(200, 20));
          default:
            await t.fling(find.text('ev.swap.title'.tr()).last, const Offset(0, 500), 2500);
        }
        await t.pump();
        await t.pump(const Duration(milliseconds: 700));
        expect(find.text('ev.swap.skipToday'.tr()), findsNothing, reason: how);
        // Kameralı ekran da "Duraklatıldı" yazar; paneli kendi eylemi tanıtır.
        expect(find.text('ev.swap.title'.tr()), findsOneWidget, reason: how);
        if (moment == 'kamera') await _frames(t, [..._squat, (300, 178)]);
        await _wait(t, 5);
        expect(shown(t), before, reason: how);
        expect(_spoken, isEmpty, reason: how);
      }
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('"Tercihleri sıfırla" hareket seçimi değildir: duraklatmaya dönülür', (t) async {
    await _open(t, journey: true);
    await _wait(t, 8);
    await _pause(t);
    final before = shown(t);
    _spoken.clear();
    await _tap(t, 'ev.swap.title'.tr());
    await _tap(t, 'ev.swap.reset'.tr());
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    await _wait(t, 5);
    expect(shown(t), before);
    expect(_spoken, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('duraklatma paneli sonuçsuz kapanırsa antrenman başlamaz; oynatıcı kapanırsa panel yeniden açılmaz', (t) async {
    await _open(t, journey: true);
    await _wait(t, 8);
    await _pause(t);
    await _tap(t, 'ev.swap.title'.tr());
    await t.tapAt(const Offset(200, 20));
    await t.pump(const Duration(milliseconds: 600));
    _spoken.clear();
    final before = shown(t);
    final nav = Navigator.of(t.element(find.text('ev.player.paused'.tr())));
    nav.pop(); // seçim olmadan
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    await _wait(t, 10);
    expect(shown(t), before);
    expect(_spoken, isEmpty);
    nav.pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => const Text('başka ekran')), (_) => false);
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.text('ev.player.paused'.tr()), findsNothing);
    expect(find.text('başka ekran'), findsOneWidget);
    expect(_spoken, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  Future<void> toPain(WidgetTester t) async {
    await _pause(t);
    await _tap(t, 'ev.pain.button'.tr());
    expect(find.text('ev.pain.redFlags'.tr()), findsOneWidget);
  }

  testWidgets('ağrı penceresi seçim yapılmadan kapanırsa antrenman başlamaz, duraklatmaya dönülür', (t) async {
    await _open(t);
    await _wait(t, 8);
    await toPain(t);
    _spoken.clear();
    await t.tapAt(const Offset(200, 20)); // pencerenin dışı
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    await _wait(t, 10);
    expect(_spoken, isEmpty);
    await t.tap(find.text('ev.pain.button'.tr()));
    await t.pump(const Duration(milliseconds: 600));
    await t.binding.handlePopRoute(); // geri tuşu
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.player.paused'.tr()), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('"Ağrı değil, sadece zorlandım": bildirim oluşmaz, duraklatmaya dönülür', (t) async {
    await _open(t);
    await _wait(t, 8);
    await toPain(t);
    await _tap(t, 'ev.pain.notPain'.tr());
    expect(find.text('ev.player.tooHard'.tr()), findsOneWidget);
    await _tap(t, 'ev.player.tooHard'.tr());
    expect(find.textContaining('Squat yerine'), findsOneWidget, reason: 'kolay sürüm geldi');
    await t.pumpWidget(const SizedBox());
  });

  String nameOf(String id) => uxContent.exercise(id)!.name.of('tr');

  testWidgets('kişisel antrenman: ağrı bildirilen hareket ikinci ağrıda ve normal değiştirmede geri önerilmez', (t) async {
    await _open(t, journey: true, session: _session(const ['split_squat', 'push_up', 'dead_bug']));
    await _wait(t, 8);
    await toPain(t);
    final alt = nameOf('squat');
    expect(find.text(alt), findsOneWidget);
    await _tap(t, alt);
    await _wait(t, 5);
    // Normal değiştirme: tam listede yok.
    await _pause(t);
    await _tap(t, 'ev.swap.title'.tr());
    final all = find.textContaining('ev.swap.seeAll'.tr(args: ['']).trim().split(' ').first);
    if (all.evaluate().isNotEmpty) await t.tap(all.last, warnIfMissed: false);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text(nameOf('split_squat'), skipOffstage: false), findsNothing);
    expect(find.text(nameOf('dumbbell_split_squat'), skipOffstage: false), findsNothing);
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    // İkinci ağrı.
    await _tap(t, 'ev.pain.button'.tr());
    expect(find.text('ev.pain.remove'.tr()), findsOneWidget);
    for (final id in ['split_squat', 'dumbbell_split_squat', 'goblet_squat', 'tempo_squat']) {
      expect(find.text(nameOf(id)), findsNothing, reason: id);
    }
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('hazır program ve özel seans: ağrılı hareket durur, ilerideki tekrarı da gelmez; ağrı yolculuğun hesabı dışında yazılır', (t) async {
    final s = BuiltSession(title: const LText({'tr': 'Özel'}), items: [_it('squat'), _it('push_up'), _it('goblet_squat')]);
    await _open(t, session: s);
    await _wait(t, 8);
    await toPain(t);
    await _tap(t, 'ev.pain.remove'.tr());
    expect(find.bySemanticsLabel(RegExp(nameOf('push_up'))), findsWidgets);
    final progress = Provider.of<BodyProgress>(t.element(find.byType(SessionPlayerScreen)), listen: false);
    await _pause(t);
    await _tap(t, 'ev.player.skipExercise'.tr());
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SessionSummaryScreen), findsOneWidget, reason: 'goblet squat aynı hareket: seans biter');
    final pain = progress.exerciseLog.where((l) => l.discomfort).single;
    expect((pain.exerciseId, pain.offPlan), ('squat', true));
    expect(progress.journeyHistory().log, isEmpty);
    expect(progress.journeyHistory().elsewhere['squat']!.single.discomfort, isTrue);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('bitirmek onay ister; vazgeçince seans sürer, onaylayınca yarım kaydedilir ve yer saklanır', (t) async {
    await _open(t);
    await _wait(t, 95); // iki sete yakın: çalışma süresi kayıt eşiğini geçer
    await _pause(t);
    await _tap(t, 'ev.player.end'.tr());
    expect(find.byType(SessionSummaryScreen), findsNothing, reason: 'tek dokunuş bitirmemeli');
    expect(find.textContaining('ev.player.endSaved'.tr()), findsOneWidget);
    expect(find.textContaining('ev.player.endKept'.tr()), findsOneWidget);
    // Geri: seçeneklere döner, antrenman başlamaz.
    await t.binding.handlePopRoute();
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.pain.button'.tr()), findsOneWidget);
    await _tap(t, 'ev.player.end'.tr());
    await _tap(t, 'ev.player.end'.tr());
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(SessionSummaryScreen), findsOneWidget);
    // Onayda söylenen ile sonuç ekranı ve kayıt aynı şeyi der.
    final context = t.element(find.byType(SessionSummaryScreen));
    final record = Provider.of<BodyProgress>(context, listen: false).history.single;
    expect(record.full, isFalse);
    expect(ResumeStore.instance.runFor(uxContent.exercises, DateTime.now()), isNotNull);
    expect(find.textContaining('ev.summary.resumeKept'.tr()), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('çok kısa seansta onay "kaydedilmez" der; devam yeri tutulmayan seansta ondan söz etmez', (t) async {
    await _open(t, session: _session(const ['squat', 'calf_raise'])); // devam için en az 3 adım gerekir
    await _wait(t, 8);
    await _pause(t);
    await _tap(t, 'ev.player.end'.tr());
    expect(find.text('ev.player.endShort'.tr()), findsOneWidget);
    await _tap(t, 'ev.player.end'.tr());
    await t.pump(const Duration(seconds: 1));
    final context = t.element(find.byType(SessionSummaryScreen));
    expect(Provider.of<BodyProgress>(context, listen: false).history, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('ciddi belirti: onaysız ve hemen durur; sonuçta uyarı üstte, kutlama ve değerlendirme yok, devam teklif edilmez', (t) async {
    await _open(t);
    await _wait(t, 95); // iki sete yakın: çalışma süresi kayıt eşiğini geçer
    await toPain(t);
    await t.tap(find.text('ev.pain.severe'.tr()));
    await t.pump();
    await t.pump(const Duration(milliseconds: 600));
    await t.pump(const Duration(milliseconds: 600));
    final warning = find.text('ev.pain.safetyMessage'.tr());
    expect(warning.hitTestable(), findsOneWidget);
    expect(find.byType(EvCoachAvatar), findsNothing);
    expect(find.byType(EvCelebration), findsNothing);
    expect(find.text('ev.summary.how'.tr()), findsNothing);
    expect(find.byType(EnergyNote), findsNothing);
    expect(find.byType(KcalLockedNote), findsNothing);
    expect(find.textContaining('kcal'), findsNothing);
    // Uyarının üstünde yalnız başlığı var.
    final above = find.byType(Text).evaluate().where((e) => t.getTopLeft(find.byWidget(e.widget)).dy < t.getTopLeft(warning).dy);
    expect(above.map((e) => (e.widget as Text).data), ['ev.summary.safetyTitle'.tr()]);
    // Kayıt mantığı aynı: yarım seans ve cihazdaki rahatsızlık kaydı yazılır, devam silinir.
    final context = t.element(find.byType(SessionSummaryScreen));
    final progress = Provider.of<BodyProgress>(context, listen: false);
    expect(progress.history.single.full, isFalse);
    expect(progress.exerciseLog.where((l) => l.discomfort), hasLength(1));
    expect(ResumeStore.instance.runFor(uxContent.exercises, DateTime.now()), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('son harekette ciddi belirti: yine güvenlik sonucu, devam kaydı kalmaz', (t) async {
    await _open(t, session: _session(const ['squat', 'glute_bridge', 'calf_raise']));
    for (var i = 0; i < 2; i++) {
      await _pause(t);
      await _tap(t, 'ev.player.skipExercise'.tr());
    }
    await toPain(t);
    await _tap(t, 'ev.pain.severe'.tr());
    await t.pump(const Duration(seconds: 1));
    expect(find.text('ev.pain.safetyMessage'.tr()), findsOneWidget);
    expect((await SharedPreferences.getInstance()).getString(ResumeStore.prefKey), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('duraklatılmışken arka plana gidip dönünce: pencere ve sayı yerinde, kamera yeniden açılır, sayım başlamaz', (t) async {
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    await _frames(t, [..._squat, (300, 178)]);
    await _pause(t);
    _camera.clear();
    for (final s in const [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump(const Duration(seconds: 1));
    expect(_camera, ['stop']);
    expect(ResumeStore.instance.runFor(uxContent.exercises, DateTime.now()), isNotNull, reason: 'kalınan yer yazılır');
    for (final s in const [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
    await t.pump(const Duration(seconds: 1));
    expect(_camera, ['stop', 'start']);
    expect(find.text('ev.pain.button'.tr()), findsOneWidget);
    await _frames(t, [..._squat, (300, 178)]);
    await _tap(t, 'ev.player.resume'.tr());
    await _frames(t, [(600, 178)]);
    expect(_count(1), findsWidgets);
    expect(_count(2), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  // ── Otomatik duraklatma ──
  // Pencerenin kendi içindeki ağrı satırı: "Duraklatıldı" kamera ekranında ayrıca yazar.
  late final panel = find.text('ev.pain.button'.tr());
  void life(WidgetTester t, List<AppLifecycleState> states) {
    for (final s in states) {
      t.binding.handleAppLifecycleStateChanged(s);
    }
  }

  const away = [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused];
  const back = [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed];
  List<String?> numbers(WidgetTester t) => [
    for (final w in t.widgetList<Text>(find.byType(Text)))
      if (int.tryParse(w.data ?? '') != null) w.data,
  ];

  for (final os in const [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('${os.name}: arka plana geçince durur; dönünce pencere açık, kendiliğinden başlamaz', (t) async {
      debugDefaultTargetPlatformOverride = os;
      await _open(t);
      await _wait(t, 10);
      final before = numbers(t);
      _spoken.clear();
      life(t, away);
      await _wait(t, 120);
      expect(_spoken, isEmpty);
      final saved = ResumeStore.instance.runFor(uxContent.exercises, DateTime.now())!;
      life(t, back);
      await _wait(t, 20);
      expect(panel, findsOneWidget);
      expect(numbers(t), before);
      expect(_spoken, isEmpty);
      // Arka planda geçen süre eklenmez.
      life(t, away);
      final again = ResumeStore.instance.runFor(uxContent.exercises, DateTime.now())!;
      expect((again.point.seconds, again.point.workSeconds), (saved.point.seconds, saved.point.workSeconds));
      life(t, back);
      await t.pump(const Duration(milliseconds: 600));
      await _tap(t, 'ev.player.resume'.tr());
      expect(panel, findsNothing, reason: 'tek pencere vardı');
      await _wait(t, 4);
      expect(_spoken, isNotEmpty);
      await t.pumpWidget(const SizedBox());
      debugDefaultTargetPlatformOverride = null;
    });
  }

  testWidgets('dinlenmede ve hazırlıkta da durur; otomatik geçiş olmaz', (t) async {
    await _open(t);
    await _wait(t, 1);
    life(t, away);
    await _wait(t, 30);
    life(t, back);
    await t.pump(const Duration(milliseconds: 600));
    expect(_spoken.where((s) => s.contains('ev.voice.goReps')), isEmpty);
    await _tap(t, 'ev.player.resume'.tr());
    await _wait(t, 5);
    await t.tap(find.text('ev.player.doneSet'.tr()));
    await _wait(t, 2); // set arası dinlenme
    final before = numbers(t);
    life(t, away);
    await _wait(t, 90);
    life(t, back);
    await t.pump(const Duration(milliseconds: 600));
    expect(numbers(t), before);
    expect(find.text('ev.player.startNow'.tr()), findsOneWidget, reason: 'hâlâ dinlenmede');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('üst üste olaylar: tek pencere, tek kamera durdurma ve başlatma, sayaç hızlanmaz', (t) async {
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    _camera.clear();
    life(t, [...away, AppLifecycleState.hidden, AppLifecycleState.paused]);
    await t.pump(const Duration(seconds: 1));
    life(t, [...back, AppLifecycleState.inactive, AppLifecycleState.resumed]);
    await t.pump(const Duration(seconds: 1));
    expect(_camera, ['stop', 'start']);
    expect(panel, findsOneWidget);
    for (var i = 0; i < 3; i++) {
      life(t, [...away, ...back]);
    }
    await t.pump(const Duration(seconds: 1));
    expect(_camera.length.isEven, isTrue);
    expect(_camera.last, 'start');
    expect(panel, findsOneWidget);
    await _tap(t, 'ev.player.resume'.tr());
    expect(panel, findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('üst üste kesintiden sonra sayaç saniyede bir ilerler', (t) async {
    await _open(t, session: _session(const ['plank', 'squat', 'calf_raise']));
    await _wait(t, 6);
    for (var i = 0; i < 3; i++) {
      life(t, [...away, ...back]);
    }
    await t.pump(const Duration(milliseconds: 600));
    await _tap(t, 'ev.player.resume'.tr());
    await _wait(t, 3); // sete dönmeden önce 3, 2, 1
    final a = numbers(t).map((s) => int.parse(s!)).reduce((x, y) => x > y ? x : y);
    await _wait(t, 5);
    final b = numbers(t).map((s) => int.parse(s!)).reduce((x, y) => x > y ? x : y);
    expect(a - b, 5);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera: dönüşte sayılanlar korunur, kişi yeniden görülüp kalibre olmadan sayım başlamaz', (t) async {
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    await _frames(t, [..._squat, (300, 178)]);
    await _frames(t, [..._squat, (300, 178)]);
    expect(_count(2), findsWidgets);
    life(t, away);
    await t.pump(const Duration(seconds: 1));
    life(t, back);
    await t.pump(const Duration(seconds: 1));
    await _frames(t, [..._squat, (300, 178)]);
    await _tap(t, 'ev.player.resume'.tr());
    // Devam'dan hemen sonra, daha yerine geçmeden yapılan hareket sayılmaz.
    await _frames(t, [..._squat]);
    expect(_count(2), findsWidgets);
    expect(_count(3), findsNothing);
    await _frames(t, [(4000, 178)]); // yerine geçti
    await _frames(t, [..._squat, (300, 178)]);
    expect(_count(3), findsWidgets);
    expect(_count(4), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera: dinlenmede kesinti, dönüşte hemen "şimdi başla": önceki setin tekrarları yeni sete yazılmaz', (t) async {
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    await _frames(t, [..._squat, (300, 178)]);
    await _frames(t, [..._squat, (300, 178)]);
    await t.tap(find.text('ev.player.doneSet'.tr()).last);
    await t.pump(const Duration(milliseconds: 300));
    life(t, [...away, ...back]);
    await t.pump(const Duration(seconds: 1));
    await _tap(t, 'ev.player.resume'.tr());
    _spoken.clear();
    await t.tap(find.text('ev.player.startNow'.tr()).last);
    await t.pump(const Duration(milliseconds: 300));
    await _frames(t, [(4000, 178)]);
    expect(_spoken, isNot(contains('2')), reason: 'eski tekrarlar yeni sete eklenmemeli');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('ağrı penceresi açıkken arka plan: pencere aynen kalır, üstüne ikincisi açılmaz', (t) async {
    await _open(t);
    await _wait(t, 95);
    await toPain(t);
    life(t, [...away, ...back]);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('ev.pain.redFlags'.tr()).hitTestable(), findsOneWidget);
    expect(panel, findsNothing);
    await t.tap(find.text('ev.pain.severe'.tr()));
    await _wait(t, 3);
    expect(find.text('ev.pain.safetyMessage'.tr()), findsOneWidget);
    life(t, [...away, ...back]);
    await t.pump(const Duration(seconds: 1));
    expect(panel, findsNothing, reason: 'biten seansta pencere açılmaz');
    final p = Provider.of<BodyProgress>(t.element(find.byType(SessionSummaryScreen)), listen: false);
    expect(p.history, hasLength(1));
    expect(p.exerciseLog.where((l) => l.discomfort), hasLength(1));
    expect(ResumeStore.instance.runFor(uxContent.exercises, DateTime.now()), isNull);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('Android: yalnız odak kaybı (bildirim paneli) duraklatmaz', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await _open(t);
    await _wait(t, 5);
    life(t, const [AppLifecycleState.inactive]);
    await _wait(t, 20);
    expect(panel, findsNothing);
    life(t, const [AppLifecycleState.resumed]);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iOS: kısa denetim merkezi duraklatmaz, süren kesinti (çalan arama) duraklatır', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    await _open(t);
    await _wait(t, 5);
    life(t, const [AppLifecycleState.inactive]);
    await _wait(t, 3);
    life(t, const [AppLifecycleState.resumed]);
    await _wait(t, 8);
    expect(panel, findsNothing);
    life(t, const [AppLifecycleState.inactive]);
    await _wait(t, 6);
    expect(panel, findsOneWidget);
    life(t, const [AppLifecycleState.resumed]);
    await _wait(t, 5);
    expect(panel, findsOneWidget);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('iOS: uygulamadan çıkmadan yanıtlanan arama duraklatır; yol tarifi gibi kısa ses (duck) duraklatmaz', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final audio = StreamController<AudioInterruptionEvent>.broadcast();
    WorkoutInterruptions.debugAudio = audio.stream;
    await _open(t);
    await _wait(t, 5);
    audio.add(AudioInterruptionEvent(true, AudioInterruptionType.duck));
    await _wait(t, 2);
    expect(panel, findsNothing);
    audio.add(AudioInterruptionEvent(true, AudioInterruptionType.pause));
    await _wait(t, 2);
    expect(panel, findsOneWidget);
    audio.add(AudioInterruptionEvent(false, AudioInterruptionType.pause));
    await _wait(t, 5);
    expect(panel, findsOneWidget, reason: 'arama bitince kendiliğinden sürmez');
    await t.pumpWidget(const SizedBox());
    WorkoutInterruptions.debugAudio = null;
    debugDefaultTargetPlatformOverride = null;
  });

  // ── Kişi kadrajdan çıkarsa ──
  Future<void> twoReps(WidgetTester t) async {
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    await _frames(t, [..._squat, (300, 178)]);
    await _frames(t, [..._squat, (300, 178)]);
    expect(_count(2), findsWidgets);
  }

  testWidgets('kamera: kişi birkaç saniye yoksa duraklatır, nedenini söyler; dönünce yalnız "Devam et" ile sürer', (t) async {
    await twoReps(t);
    await _gone(t, 1500);
    await t.pump(SessionPlayerScreen.lostGrace - const Duration(seconds: 1));
    expect(panel, findsNothing, reason: 'süre dolmadan duraklatmaz');
    _spoken.clear();
    await _wait(t, 2);
    expect(panel, findsOneWidget);
    expect(find.text('ev.player.lostPaused'.tr()), findsOneWidget);
    expect(_spoken, contains('ev.player.lostPaused'.tr()));
    // Kişi geri gelip hareket etse de pencere durur, sayılmaz.
    await _frames(t, [(3000, 178), ..._squat, (300, 178)]);
    await _wait(t, 3);
    expect(panel, findsOneWidget);
    expect(_count(3), findsNothing);
    await _tap(t, 'ev.player.resume'.tr());
    expect(panel, findsNothing);
    await _frames(t, [(4000, 178)]);
    await _frames(t, [..._squat, (300, 178)]);
    expect(_count(3), findsWidgets, reason: 'sayılanlar korunur, üstüne sayar');
    // Sonraki elle duraklatmada eski neden görünmez.
    await _pause(t);
    expect(find.text('ev.player.lostPaused'.tr()), findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera: kısa kayıp, dinlenme ve görünen kişinin uzaklık sorunu duraklatmaz', (t) async {
    await twoReps(t);
    await _gone(t, 1500);
    await _wait(t, 2);
    await _frames(t, [(4000, 178)]);
    await _wait(t, 8);
    expect(panel, findsNothing, reason: 'süre dolmadan geri geldi');
    // Uzakta ama görünüyor: söylenir, duraklatılmaz.
    PoseFrame far(int at, double k) {
      final f = sideBody(at, kneeInterior: k).encode();
      for (var i = PoseFrame.headerLength; i < f.length; i += 4) {
        f[i] = f[2] / 2 + (f[i] - f[2] / 2) * 0.3;
        f[i + 1] = f[3] / 2 + (f[i + 1] - f[3] / 2) * 0.3;
      }
      return PoseFrame.decode(f)!;
    }

    await _frames(t, [(3000, 178)], pose: far);
    await _wait(t, 9);
    expect(find.text('ev.cue.issue.tooFar'.tr()), findsWidgets);
    expect(panel, findsNothing);
    // Dinlenmede kadrajdan çıkmak serbest.
    await t.tap(find.text('ev.player.doneSet'.tr()).last);
    await t.pump(const Duration(milliseconds: 300));
    await _gone(t, 1500);
    await _wait(t, 10);
    expect(panel, findsNothing);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera: dinlenmede halkalı görünüm, son saniyelerde kamera; kamera yeniden kurulmaz, duraklatma yerinde kalır', (t) async {
    await twoReps(t);
    final pause = find.byKey(const ValueKey('player-pause'));
    final at = t.getRect(pause);
    _camera.clear();
    await t.tap(find.text('ev.player.doneSet'.tr()).last);
    await t.pump(const Duration(milliseconds: 600));
    expect(find.byType(SessionPlayerView), findsOneWidget);
    expect(find.text('ev.player.plus15'.tr()), findsOneWidget);
    expect(t.getRect(pause), at);
    await _wait(t, 36);
    expect(find.byType(SessionPlayerView), findsNothing, reason: 'yerini alırken kendini görür');
    expect(t.getRect(pause), at);
    expect(_camera, isEmpty, reason: 'kamera açık kalır');
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('kamera: form uyarısı komut şeridinde çıkar', (t) async {
    await twoReps(t);
    await _frames(t, [(300, 178), (1200, 100), (300, 100), (400, 145)], pose: (at, k) => sideBody(at, kneeInterior: k, extraTrunk: k < 140 ? 35 : 0));
    expect(find.descendant(of: find.byKey(const ValueKey('coach-command')), matching: find.text('ev.cue.chestUp'.tr())), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('iOS: sistem kamerayı keserse duraklatır; anlık kesinti duraklatmaz', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    Future<void> camera(String state) => t.binding.defaultBinaryMessenger.handlePlatformMessage(
      'com.breathflow.app/evenly_pose_frames',
      const StandardMethodCodec().encodeSuccessEnvelope({'type': 'camera', 'state': state, 'reason': 'inUseByAnotherClient'}),
      (_) {},
    );
    await _open(t, coach: true);
    await _frames(t, [(3500, 178)]);
    await _wait(t, 4);
    await camera('interrupted');
    await t.pump(const Duration(milliseconds: 300));
    await camera('resumed');
    await _wait(t, 3);
    expect(panel, findsNothing);
    await camera('interrupted');
    await _wait(t, 3);
    expect(panel, findsOneWidget);
    await t.pumpWidget(const SizedBox());
    debugDefaultTargetPlatformOverride = null;
  });
}
