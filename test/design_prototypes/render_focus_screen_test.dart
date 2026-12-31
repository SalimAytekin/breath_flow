import 'dart:io';

import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/ui/body_onboarding_screen.dart';
import 'package:breathe_flow/features/body/ui/focus/focus_figure.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'proto_harness.dart';

/// Uygulamadaki odak bölgesi ekranını çizer. `PROTO_WRITE=1 OUT=<klasör> [ONLY=…] [FIGUR=kadin]`.
Future<void> main() async {
  if (Platform.environment['OUT'] case final o?) outDir = Directory(o);
  final only = Platform.environment['ONLY']?.split(',');
  final kind = Platform.environment['FIGUR'] == 'kadin' ? FigureKind.woman : FigureKind.man;
  setUpAll(protoSetUpAll);

  /// Resim açma motorun kendi iş parçacığındadır: gerçek zamana ihtiyaç duyar.
  Future<void> tick(WidgetTester t, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
      await t.pump(const Duration(milliseconds: 220));
    }
  }

  FocusFigureState figure(WidgetTester t) => t.state<FocusFigureState>(find.byType(FocusFigure));

  Future<void> open(WidgetTester t, {Size size = protoSize, Set<Equipment> gear = const {Equipment.dumbbell, Equipment.chair}, Locale locale = const Locale('tr', 'TR'), int? steps}) async {
    final d = (BodyProfile(), BodyProgress(persist: false));
    d.$1
      ..goals = [Goal.buildMuscle]
      ..equipment = gear
      ..minutes = 45
      ..daysPerWeek = 3
      ..trainingDays = []
      ..onboardingDone = true;
    d.$1.sex = kind == FigureKind.woman ? Sex.female : Sex.male;
    await pumpProto(t, const BodyOnboardingScreen(), ProtoState.first, data: () => d, size: size, locale: locale);
    for (var i = 0; i < (steps ?? (gear.contains(Equipment.dumbbell) ? 5 : 4)); i++) {
      await t.tap(find.text('ev.common.continue'.tr()).last);
      await tick(t, 2);
    }
    await tick(t, 12);
  }

  Future<void> label(WidgetTester t, String region) async {
    await t.tap(find.text('ev.focus.region.$region'.tr()).first);
    await tick(t, 34);
  }

  final shots = <String, Future<void> Function(WidgetTester)>{
    'deneyim': (t) async {
      await open(t, steps: 1);
      await t.drag(find.byType(ListView).last, const Offset(0, -600));
      await tick(t, 3);
    },
    'odak_1': (t) => open(t),
    'odak_2': (t) async {
      await open(t);
      await label(t, 'chest');
    },
    'odak_3': (t) async {
      await open(t);
      await label(t, 'chest');
      await label(t, 'arms');
      figure(t).settle(180);
      await tick(t, 12);
      await label(t, 'back');
    },
    'odak_4': (t) async {
      await open(t);
      figure(t).settle(-60);
      await tick(t, 12);
    },
    'odak_5': (t) async {
      await open(t);
      figure(t).settle(180);
      await tick(t, 12);
      await label(t, 'glutes');
    },
    'odak_kucuk': (t) async {
      await open(t, size: const Size(360, 640), gear: const {Equipment.none});
      await label(t, 'abs');
    },
  };
  for (final MapEntry(key: name, value: run) in shots.entries) {
    if (only != null && !only.contains(name)) continue;
    testWidgets(name, (t) async {
      await run(t);
      final e = t.takeException();
      if (e != null) stdout.writeln('TASMA $name: ${'$e'.split('\n').first}');
      await capture(t, name);
    });
  }

  // Gerçek dokunuşlarla kısa film: `ONLY=film [FROM=0 TO=420]`. Kareler 30 fps.
  testWidgets('film', (t) async {
    final from = int.parse(Platform.environment['FROM'] ?? '0'), to = int.parse(Platform.environment['TO'] ?? '415');
    await open(t);
    TestGesture? finger;
    Offset at = Offset.zero;
    // Parmak ekranda görünsün diye karenin üstüne sonradan çizilir: yerleri yazılır.
    final marks = StringBuffer();
    Offset middle(String r) => t.getCenter(find.byType(FocusFigure)) + switch (r) { 'chest' => const Offset(46, -92), _ => const Offset(40, -40) };
    const swipes = [(24, 52, 68.0, 344.0), (88, 116, 68.0, 344.0), (268, 296, 68.0, 344.0)];
    for (var i = 0; i < to; i++) {
      for (final (a, b, x0, x1) in swipes) {
        if (i == a) {
          at = Offset(x0, 640);
          finger = await t.startGesture(at);
        }
        if (i > a && i <= b) {
          final k = Curves.easeInOut.transform((i - a) / (b - a));
          final next = Offset(x0 + (x1 - x0) * k, 640);
          await finger!.moveBy(next - at, timeStamp: Duration(milliseconds: (i - a) * 33));
          at = next;
        }
        if (i == b) {
          await finger!.up(timeStamp: Duration(milliseconds: (i - a) * 33 + 8));
          finger = null;
        }
      }
      if (finger != null) marks.writeln('$i ${at.dx} ${at.dy}');
      if (i == 146) await t.tapAt(middle('chest'));
      if (i == 208) await t.tap(find.text('ev.focus.region.arms'.tr()).first);
      if (i == 336) await t.tapAt(middle('back'));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 12)));
      await t.pump(const Duration(milliseconds: 33));
      if (i >= from) await capture(t, 'film_${'$i'.padLeft(3, '0')}');
    }
    File('${outDir.path}/parmak.txt').writeAsStringSync('$marks');
  }, skip: !(only?.contains('film') ?? false), timeout: const Timeout(Duration(minutes: 6)));
}
