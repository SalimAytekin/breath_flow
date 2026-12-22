import 'dart:typed_data';

import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/evenly/widgets/ev_celebration.dart';
import 'package:breathe_flow/evenly/widgets/ev_coach.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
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
    return c.method == 'start' ? {'textureId': 1, 'front': true} : null;
  });
  m.setMockMethodCallHandler(const MethodChannel('com.breathflow.app/evenly_pose_frames'), (c) async => null);
  m.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (c) async {
    if (c.method == 'speak') _spoken.add('${c.arguments is Map ? (c.arguments as Map)['text'] : c.arguments}');
    return c.method == 'getVoices' ? <Object>[] : 1;
  });
}

/// Sentetik kareler: diz açısı zaman çizgisi (178 ayakta, 95 çömelmiş).
Future<void> _frames(WidgetTester t, List<(int, double)> keys, {double from = 178}) async {
  for (final (at, knee) in timeline(from, keys, t0: _t)) {
    _t = at;
    final Float64List data = sideBody(at, kneeInterior: knee).encode();
    await t.binding.defaultBinaryMessenger.handlePlatformMessage(
      'com.breathflow.app/evenly_pose_frames',
      const StandardMethodCodec().encodeSuccessEnvelope(data),
      (_) {},
    );
  }
  await t.pump(const Duration(milliseconds: 100));
}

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

Future<void> _open(WidgetTester t, {bool coach = false, BuiltSession? session}) async {
  await pumpUx(t, SessionPlayerScreen(session: session ?? _session(), coach: coach), access: EvenlyAccess(premium: true));
  await t.pump(const Duration(milliseconds: 50));
  await t.pump(const Duration(milliseconds: 50));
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

Future<void> _pause(WidgetTester t) async {
  await t.tap(find.byIcon(Icons.close_rounded).first);
  await t.pump();
  await t.pump(const Duration(milliseconds: 600));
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
    _t = 0;
    _phone();
  });
  tearDown(() => CoachLauncher.debugPlatform = null);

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

  // Bulgu kaydı: duraklatmadan arka plana geçilince antrenman kendiliğinden durmuyor.
  // Ürün kararı beklediği için bugünkü davranış burada yalnız belgelenir.
  testWidgets('BUGÜNKÜ DAVRANIŞ: duraklatmadan arka plana geçince tempo sayacı sürer', (t) async {
    await _open(t);
    await _wait(t, 6);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    _spoken.clear();
    await _wait(t, 9);
    expect(_spoken, isNotEmpty);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pumpWidget(const SizedBox());
  });
}
