// Antrenman (ya da sonucu) açıkken hesap değişirse: seans sahibinde kalır,
// ekran kapanır ve sonraki kişinin geçmişine hiçbir şey yazılmaz.
import 'package:breathe_flow/core/storage/device_only_store.dart';
import 'package:breathe_flow/core/storage/local_owner.dart';
import 'package:breathe_flow/evenly/access/evenly_access.dart';
import 'package:breathe_flow/evenly/account/owner_change_guard.dart';
import 'package:breathe_flow/evenly/intro/ev_intro.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/ui/session_player_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/phone.dart';
import 'ux_harness.dart';

BuiltSession _session({String? programId = BodyProgress.journeyId}) => BuiltSession(
  programId: programId,
  sessionIndex: programId == null ? null : 0,
  title: const LText({'tr': 'Alt vücut', 'en': 'Lower body'}),
  items: [
    for (final id in const ['squat', 'glute_bridge', 'calf_raise'])
      BuiltItem(exercise: uxContent.exercise(id)!, block: BlockKind.main, sets: 2, dosage: uxContent.exercise(id)!.dosage, restSeconds: 20),
  ],
);

final _nav = GlobalKey();

Future<Phone> _start(WidgetTester t, Widget screen) async {
  late Phone phone;
  await t.runAsync(() async {
    phone = Phone(GatedCloud());
    phone.prefs = {for (final id in ['safety', 'camera']) 'flutter.${EvIntro.key(id)}': true};
    await phone.open();
    await phone.onboard();
    await phone.login('a', isNew: true);
  });
  await pumpUx(
    t,
    OwnerChangeGuard(child: SizedBox(key: _nav)),
    progress: phone.progress,
    profile: phone.profile,
    access: EvenlyAccess(premium: true),
  );
  Navigator.of(_nav.currentContext!).push(MaterialPageRoute(builder: (_) => screen));
  await t.pump();
  await t.pump(const Duration(milliseconds: 500));
  if (screen is SessionPlayerScreen) await tapReady(t);
  return phone;
}

/// A çıkar, B girer; ekranda kalan kapanır.
Future<void> _switchTo(WidgetTester t, Phone phone, String uid, {bool logout = true}) async {
  await t.runAsync(() async {
    if (logout) await phone.logout();
    await phone.login(uid, isNew: uid == 'b');
  });
  for (var i = 0; i < 4; i++) {
    await t.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(uxSetUpAll);
  setUp(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? <Object>[] : 1,
    ),
  );
  tearDown(() {
    DeviceOnlyStore.resetForTest();
    LocalOwner.id = LocalOwner.guest;
  });

  ResumeRun? run() => ResumeStore.instance.runFor(uxContent.exercises, DateTime.now());

  for (final logout in [true, false]) {
    testWidgets('yarım antrenman açıkken ${logout ? 'çıkış yapılıp' : 'çıkış yapılmadan'} başka hesap: seans A\'da kalır', (t) async {
      final phone = await _start(t, SessionPlayerScreen(session: _session()));
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      expect(find.byType(SessionPlayerScreen), findsOneWidget);
      await _switchTo(t, phone, 'b', logout: logout);
      expect(find.byType(SessionPlayerScreen), findsNothing);
      expect(find.byType(SessionSummaryScreen), findsNothing);
      expect(ResumeStore.instance.raw, isNull, reason: 'ekran kapanırken B\'ye yazılmaz');
      expect(phone.progress.history, isEmpty);
      await _switchTo(t, phone, 'a');
      expect(run(), isNotNull, reason: 'A kaldığı yerden sürer');
      expect(run()!.point.seconds, greaterThan(50));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('yarım mola hesap değişince devam teklif etmez, sahibinin geçmişinde kalır', (t) async {
    final phone = await _start(t, SessionPlayerScreen(session: _session(programId: 'desk_break')));
    for (var i = 0; i < 60; i++) {
      await t.pump(const Duration(seconds: 1));
    }
    await _switchTo(t, phone, 'b');
    expect(ResumeStore.instance.raw, isNull);
    expect(phone.progress.history, isEmpty);
    await _switchTo(t, phone, 'a');
    expect(run(), isNull);
    await t.runAsync(() => ResumeStore.instance.settle(phone.progress, uxContent.exercises));
    expect(phone.progress.history, hasLength(1));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('sonuç ekranı açıkken hesap değişirse değerlendirme sonraki kişiye yazılmaz', (t) async {
    final s = _session();
    final phone = await _start(
      t,
      SessionSummaryScreen(
        session: s,
        seconds: 600,
        workSeconds: 400,
        completedItems: 3,
        exerciseLogs: [ExerciseLog(at: DateTime.now(), exerciseId: 'squat', index: 0, setsPlanned: 2, setsDone: 1, target: 10, done: 5, discomfort: true)],
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await t.pump();
    expect(phone.progress.history, hasLength(1));
    expect(phone.progress.hasDiscomfort, isTrue);
    await _switchTo(t, phone, 'b');
    expect(find.byType(SessionSummaryScreen), findsNothing);
    expect((phone.progress.history.length, phone.progress.exerciseLog.length), (0, 0));
    await _switchTo(t, phone, 'a');
    expect((phone.progress.history.length, phone.progress.hasDiscomfort), (1, true));
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('misafir antrenmanı sürerken yeni hesap açarsa ekran kapanmaz, seans onundur', (t) async {
    final phone = await _start(t, SessionPlayerScreen(session: _session()));
    await t.runAsync(phone.logout);
    for (var i = 0; i < 4; i++) {
      await t.pump(const Duration(milliseconds: 400));
    }
    expect(find.byType(SessionPlayerScreen), findsNothing);
    Navigator.of(_nav.currentContext!).push(MaterialPageRoute(builder: (_) => SessionPlayerScreen(session: _session())));
    await t.pump();
    await t.pump(const Duration(milliseconds: 500));
    await tapReady(t);
    await t.pump(const Duration(seconds: 5));
    await t.runAsync(() => phone.login('yeni', isNew: true));
    await t.pump(const Duration(seconds: 5));
    expect(find.byType(SessionPlayerScreen), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    expect(ResumeStore.instance.raw!['owner'], 'yeni');
  });
}

