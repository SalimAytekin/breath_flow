import 'dart:io';

import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/features/body/data/body_content.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final p = BodyContent.parseContent(
    File('assets/content/body/exercises.json').readAsStringSync(),
    File('assets/content/body/programs.json').readAsStringSync(),
  );
  final doc = File('docs/design/ASSET_REQUIREMENTS.md').readAsStringSync();

  test('kayıttaki her yuva ASSET_REQUIREMENTS.md içinde tanımlı', () {
    final slots = <AssetSlot>[
      EvenlyAssets.todayHero,
      EvenlyAssets.dailySession,
      EvenlyAssets.coachHero,
      EvenlyAssets.coachTeaser,
      EvenlyAssets.welcomeHero,
      EvenlyAssets.cameraSetupFront,
      EvenlyAssets.cameraSetupSide,
      EvenlyAssets.cameraSetupFloor,
      EvenlyAssets.mindCard,
      EvenlyAssets.progressCard,
      EvenlyAssets.onboardingHero,
      ...p.$1.map((e) => EvenlyAssets.exercise(e.id)),
      ...p.$2.map((pr) => EvenlyAssets.program(pr.id)),
      ...Goal.values.map((g) => EvenlyAssets.goal(g.name)),
      ...ExerciseCategory.values.map((c) => EvenlyAssets.category(c.name)),
      ...{for (final e in p.$1) ...e.areas}.map(EvenlyAssets.region),
    ];
    for (final s in slots) {
      expect(doc.contains('`${s.path}`'), isTrue, reason: 'belgede yok: ${s.path}');
    }
    expect(slots.map((s) => s.path).toSet().length, slots.length, reason: 'yinelenen yol');
  });

  test('öğretici ve dekoratif görseller ayrı', () {
    expect(EvenlyAssets.exercise('squat').kind, AssetKind.instructional);
    expect(EvenlyAssets.program('active_start').kind, AssetKind.decorative);
  });

  testWidgets('dosya yoksa yer tutucu, varsa görsel çizilir', (tester) async {
    EvenlyAssets.debugSetAvailable({});
    await tester.pumpWidget(const Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: 200, height: 100, child: EvArt(EvenlyAssets.coachTeaser, fallbackIcon: Icons.star))));
    expect(find.byType(Image), findsNothing);
    EvenlyAssets.debugSetAvailable({EvenlyAssets.coachTeaser.path});
    await tester.pumpWidget(const Directionality(textDirection: TextDirection.ltr, child: SizedBox(width: 200, height: 100, child: EvArt(EvenlyAssets.coachTeaser, scrim: true))));
    expect(find.byType(Image), findsOneWidget);
    EvenlyAssets.debugSetAvailable(null);
  });
}
