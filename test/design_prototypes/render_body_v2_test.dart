import 'dart:io';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/shell/evenly_shell.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/application/session_resume.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/custom_session.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/session_maker.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart' show SetResult;
import 'package:breathe_flow/features/body/ui/custom_session_screen.dart';
import 'package:breathe_flow/features/body/ui/library_screen.dart';
import 'package:breathe_flow/features/body/ui/make_session_data.dart';
import 'package:breathe_flow/features/body/ui/make_session_screen.dart';
import 'package:breathe_flow/features/body/ui/make_session_widgets.dart';
import 'package:breathe_flow/features/body/ui/programs_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../evenly/today_fixtures.dart';
import 'proto_harness.dart';

/// Yeni Body'nin ekranları (K-52), test motoruyla çizilir. Yalnız `PROTO_WRITE=1` ile yazar.
///
///     PROTO_WRITE=1 OUT=/tmp/x LOC=de SIZE=320x640 TS=1.3 \
///       flutter test test/design_prototypes/render_body_v2_test.dart
void main() {
  final env = Platform.environment;
  outDir = Directory(env['OUT'] ?? outDir.path);
  final loc = {'tr': const Locale('tr', 'TR'), 'en': const Locale('en', 'US'), 'de': const Locale('de', 'DE'), 'es': const Locale('es', 'ES')}[env['LOC'] ?? 'tr']!;
  final s = (env['SIZE'] ?? '412x915').split('x').map(double.parse).toList(), size = Size(s[0], s[1]);
  final only = env['ONLY'];

  setUpAll(protoSetUpAll);
  setUp(() => BodyV2Access.debugOverride = true);
  tearDown(() {
    BodyV2Access.debugOverride = false;
    SharedPreferences.setMockInitialValues({});
    ResumeStore.instance.debugReset();
  });

  (BodyProfile, BodyProgress) person({Set<Equipment> gear = const {Equipment.none}, int? dumbbells, bool worked = true}) {
    final p = journeyProfile()
      ..equipment = gear
      ..dumbbellCount = dumbbells
      ..dumbbells = dumbbells == null ? null : const [6, 8, 10, 12];
    final g = journeyProgress()..screening = 'clear';
    if (worked) {
      final day = DateTime.now().subtract(const Duration(days: 1));
      for (final (i, id) in const ['squat', 'glute_bridge'].indexed) {
        g.exerciseLog.add(ExerciseLog(
          exerciseId: id,
          at: DateTime(day.year, day.month, day.day, 18, i),
          index: 0,
          setsPlanned: 3,
          setsDone: 3,
          target: 12,
          done: 36,
          sets: [for (var k = 0; k < 3; k++) const SetResult(12)],
          source: PerfSource.self,
        ));
      }
    }
    return (p, g);
  }

  Future<void> shot(WidgetTester t, String name) async {
    await settle(t);
    await capture(t, name);
  }

  void draw(String name, Future<void> Function(WidgetTester t) f) => testWidgets(name, (t) async {
        t.platformDispatcher.textScaleFactorTestValue = double.parse(env['TS'] ?? '1');
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await f(t);
        expect(t.takeException(), isNull);
        expect(brokenWords(), isEmpty);
      }, skip: only != null && !name.contains(only));

  Widget nav(Widget child) => Navigator(onGenerateRoute: (_) => EvPageRoute(builder: (_) => child));

  draw('body', (t) async {
    await t.runAsync(() => ResumeStore.instance.save(resumePoint()));
    await captureBoth(t, () => const Scaffold(body: BodyTab()), ProtoState.journey, 'body', data: person, size: size, locale: loc);
  });

  draw('programs', (t) async {
    await captureBoth(t, () => const ProgramsScreen(), ProtoState.journey, 'programs', data: person, size: size, locale: loc);
  });

  draw('library', (t) async {
    await pumpProto(t, const LibraryScreen(favorites: true), ProtoState.journey, data: person, size: size, locale: loc);
    await shot(t, 'library');
  });

  draw('today', (t) async {
    final f = todayFixture(TodayCase.suggested);
    await captureBoth(t, () => const Scaffold(body: TodayTab()), ProtoState.journey, 'today', data: () => (f.profile, f.progress), size: size, locale: loc);
  });

  draw('edit', (t) async {
    FocusAccess.debugOverride = false;
    addTearDown(() => FocusAccess.debugOverride = null);
    await pumpProto(t, nav(const MakeSessionScreen(mode: MakerMode.region)), ProtoState.journey, data: person, size: Size(size.width, 1500), locale: loc);
    await t.tap(find.byType(MakeTile).first);
    await t.pump();
    final q = const MakeRequest(mode: MakerMode.region, regions: [BodyRegion.chest, BodyRegion.glutes], minutes: 20, equipment: {Equipment.none});
    final c = t.element(find.byType(MakeSessionScreen));
    final saved = CustomSession.built(makeSession(c, q).session!, id: 'c', name: makeTitle(q), at: DateTime(2026));
    await pumpProto(t, CustomSessionScreen(initial: saved), ProtoState.journey, data: person, size: Size(size.width, 1900), locale: loc);
    await shot(t, 'edit');
  });

  draw('region', (t) async {
    FocusAccess.debugOverride = false;
    addTearDown(() => FocusAccess.debugOverride = null);
    await pumpProto(t, nav(const MakeSessionScreen(mode: MakerMode.region)), ProtoState.journey, data: () => person(gear: {Equipment.chair, Equipment.dumbbell}, dumbbells: 2), size: Size(size.width, 1500), locale: loc);
    for (final i in const [0, 3]) {
      await t.tap(find.byType(MakeTile).at(i));
      await t.pump();
    }
    await shot(t, 'region_picked');
    await t.tap(find.byType(EvButton).last);
    await t.pumpAndSettle(const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate, const Duration(seconds: 5)).catchError((_) => 0);
    await shot(t, 'preview');
  });

  draw('issue', (t) async {
    FocusAccess.debugOverride = false;
    addTearDown(() => FocusAccess.debugOverride = null);
    await pumpProto(t, nav(const MakeSessionScreen(mode: MakerMode.region)), ProtoState.journey, data: person, size: Size(size.width, 1500), locale: loc);
    for (final i in const [0, 2]) {
      await t.tap(find.byType(MakeTile).at(i));
      await t.pump();
    }
    await shot(t, 'region_issue');
  });

  for (final u in const [GearUse.auto, GearUse.dumbbell, GearUse.custom]) {
    draw('gear_${u.name}', (t) async {
      final q = MakeRequest(mode: MakerMode.region, minutes: 20, equipment: const {Equipment.chair, Equipment.dumbbell}, dumbbells: 2, use: u, plain: true);
      await pumpProto(t, nav(const MakeSessionScreen(mode: MakerMode.region)), ProtoState.journey, data: person, size: size, locale: loc);
      showMakeGearSheet(t.element(find.byType(EvButton).last), q);
      await shot(t, 'gear_${u.name}');
    });
  }

  for (final m in const [MakerMode.full, MakerMode.cardio, MakerMode.mobility]) {
    draw(m.name, (t) async {
      await pumpProto(t, nav(MakeSessionScreen(mode: m)), ProtoState.journey, data: person, size: Size(size.width, 1100), locale: loc);
      await shot(t, m.name);
    });
  }

  draw('gear', (t) async {
    await pumpProto(t, nav(const MakeSessionScreen(mode: MakerMode.full)), ProtoState.journey, data: () => person(gear: {Equipment.dumbbell}, dumbbells: 1), size: size, locale: loc);
    final q = MakeRequest(mode: MakerMode.full, minutes: 20, equipment: const {Equipment.dumbbell, Equipment.band}, supports: const {HomeSupport.towel});
    showMakeGearSheet(t.element(find.byType(EvButton).last), q);
    await shot(t, 'gear');
  });
}
