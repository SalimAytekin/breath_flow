import 'dart:io';

import 'package:breathe_flow/evenly/access/body_v2_access.dart';
import 'package:breathe_flow/evenly/progress/muscle_map.dart';
import 'package:breathe_flow/evenly/progress/progress_tab.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/body_regions.dart';
import 'package:breathe_flow/features/body/domain/session_maker.dart' show MakerMode;
import 'package:breathe_flow/features/body/ui/focus/focus_figure.dart';
import 'package:breathe_flow/features/body/ui/focus/region_figure.dart';
import 'package:breathe_flow/features/body/ui/make_session_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../evenly/today_fixtures.dart';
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
}
