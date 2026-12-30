import 'dart:io';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/progress/muscle_map.dart';
import 'package:breathe_flow/evenly/progress/progress_tab.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/body_regions.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart' show ExerciseLog;
import 'package:breathe_flow/features/body/domain/session_builder.dart';
import 'package:breathe_flow/features/body/domain/session_maker.dart' show MakerMode;
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/focus/figure_pack.dart';
import 'package:breathe_flow/features/body/ui/focus/focus_figure.dart';
import 'package:breathe_flow/features/body/ui/focus/region_figure.dart';
import 'package:breathe_flow/features/body/ui/make_session_screen.dart';
import 'package:breathe_flow/features/body/ui/session_summary_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../evenly/today_fixtures.dart';
import '../evenly/ux_harness.dart' show uxContent;
import 'proto_harness.dart';

/// "Bölge Bölge Çalış" ve İlerleme'deki dönen vücudu çizer.
/// `PROTO_WRITE=1 OUT=<klasör> [ONLY=…] [FIGUR=kadin]`. Kayıtlar örnektir.
Future<void> main() async {
  if (Platform.environment['OUT'] case final o?) outDir = Directory(o);
  final only = Platform.environment['ONLY']?.split(',');
  final sex = Platform.environment['FIGUR'] == 'kadin' ? Sex.female : Sex.male;
  setUpAll(protoSetUpAll);
  setUp(() => BodyV2Access.debugOverride = true);
  tearDown(() => BodyV2Access.debugOverride = null);

  Future<void> tick(WidgetTester t, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 220));
    }
  }

  Future<void> open(WidgetTester t, Widget screen, ProgressCase c, {Size size = protoSize}) async {
    final f = progressFixture(c);
    f.profile
      ..sex = sex
      ..onboardingDone = true;
    await pumpProto(t, screen, ProtoState.first, data: () => (f.profile, f.progress), size: size);
    await tick(t, 10);
  }

  Future<void> tap(WidgetTester t, BodyRegion r) async {
    await t.tap(find.descendant(of: find.byType(FocusFigure), matching: find.text('ev.make.region.${r.name}'.tr())).first);
    await tick(t, 34);
  }

  Future<void> flip(WidgetTester t) async {
    await t.tap(find.text('ev.figure.back'.tr()));
    await tick(t, 14);
  }

  Future<void> map(WidgetTester t) async {
    await t.scrollUntilVisible(find.byType(RegionFigure), 300, scrollable: find.byType(Scrollable).first);
    Scrollable.ensureVisible(t.element(find.byType(RegionFigure)), alignment: 0.4);
    await tick(t, 14);
  }

  // Antrenman sonu: göğüs, sırt ve karın çalışmış, omuz ve kol yardım etmiştir.
  Widget summary() {
    ExerciseLog log(String id, List<SetResult> sets) =>
        ExerciseLog(exerciseId: id, index: 0, at: DateTime.now(), target: 10, setsPlanned: sets.length, setsDone: sets.length, done: sets.first.amount, sets: sets);
    final logs = [
      log('push_up', const [SetResult(13), SetResult(12), SetResult(10)]),
      log('dumbbell_row', const [SetResult(12, kg: 14), SetResult(11, kg: 14), SetResult(10, kg: 14)]),
      log('dead_bug', const [SetResult(10), SetResult(10)]),
    ];
    return SessionSummaryScreen(
      session: BuiltSession(
        programId: 'journey',
        sessionIndex: 14,
        title: const LText({'tr': 'Üst vücut', 'en': 'Upper body'}),
        items: [
          for (final l in logs) BuiltItem(exercise: uxContent.exercises[l.exerciseId]!, block: BlockKind.main, sets: l.setsDone, dosage: uxContent.exercises[l.exerciseId]!.dosage, restSeconds: 60),
        ],
      ),
      seconds: 27 * 60,
      workSeconds: 900,
      completedItems: logs.length,
      exerciseLogs: logs,
    );
  }

  const maker = MakeSessionScreen(mode: MakerMode.region), tab = Scaffold(body: ProgressTab());
  final shots = <String, Future<void> Function(WidgetTester)>{
    'bolge_1': (t) => open(t, maker, ProgressCase.trained),
    'bolge_2': (t) async {
      await open(t, maker, ProgressCase.trained);
      await tap(t, BodyRegion.chest);
      await tap(t, BodyRegion.biceps);
    },
    'bolge_3': (t) async {
      await open(t, maker, ProgressCase.trained);
      await flip(t);
      await tap(t, BodyRegion.back);
      await tap(t, BodyRegion.hamstrings);
    },
    'bolge_kucuk': (t) async {
      await open(t, maker, ProgressCase.fresh, size: const Size(360, 640));
      await tap(t, BodyRegion.quads);
    },
    'ilerleme_1': (t) async {
      await open(t, tab, ProgressCase.trained);
      await map(t);
    },
    'ilerleme_arka': (t) async {
      await open(t, tab, ProgressCase.trained);
      await map(t);
      await flip(t);
    },
    'ilerleme_2': (t) async {
      await open(t, tab, ProgressCase.trained);
      await map(t);
      await tap(t, BodyRegion.chest);
    },
    'ilerleme_ilk': (t) async {
      await open(t, tab, ProgressCase.fresh);
      await map(t);
    },
    'ilerleme_agirlik': (t) async {
      await open(t, tab, ProgressCase.trained);
      await map(t);
      await tap(t, BodyRegion.quads);
    },
    'gecmis_agirlik': (t) => open(t, const RegionScreen(region: BodyRegion.quads), ProgressCase.trained),
    'ilerleme_ust': (t) => open(t, tab, ProgressCase.trained),
    'son_on': (t) async {
      await open(t, summary(), ProgressCase.trained);
    },
    'son_arka': (t) async {
      await open(t, summary(), ProgressCase.trained);
      await tick(t, 11);
    },
    'son_bitti': (t) async {
      await open(t, summary(), ProgressCase.trained);
      await tick(t, 40);
    },
    'son_alt': (t) async {
      await open(t, summary(), ProgressCase.trained);
      await tick(t, 40);
      await t.drag(find.byType(ListView).first, const Offset(0, -640));
      await tick(t);
    },
    'gecmis': (t) => open(t, const RegionScreen(region: BodyRegion.chest), ProgressCase.trained),
  };
  for (final MapEntry(key: name, value: run) in shots.entries) {
    if (only != null && !only.contains(name)) continue;
    testWidgets(name, (t) async {
      await run(t);
      expect(t.takeException(), isNull);
      await capture(t, name);
    });
  }

  // Antrenman sonundaki parlamanın filmi: `ONLY=film [FROM=0 TO=250]`. Kareler 30 fps.
  testWidgets('film', (t) async {
    final from = int.parse(Platform.environment['FROM'] ?? '0'), to = int.parse(Platform.environment['TO'] ?? '250');
    final f = progressFixture(ProgressCase.trained);
    f.profile
      ..sex = sex
      ..onboardingDone = true;
    await t.runAsync(() => FigurePack.of(FigureKind.of(sex)));
    final nav = GlobalKey<NavigatorState>();
    await pumpProto(t, Navigator(key: nav, onGenerateRoute: (_) => EvPageRoute(builder: (_) => const Scaffold(body: SizedBox.expand()))), ProtoState.first, data: () => (f.profile, f.progress), size: protoSize);
    nav.currentState!.push(EvPageRoute(builder: (_) => summary()));
    for (var i = 0; i < to; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
      await t.pump(const Duration(milliseconds: 33));
      if (i >= from) await capture(t, 'film_${'$i'.padLeft(3, '0')}');
    }
  }, skip: !(only?.contains('film') ?? false), timeout: const Timeout(Duration(minutes: 6)));
}
