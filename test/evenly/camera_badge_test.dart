import 'package:breathe_flow/features/body/ui/body_common.dart';
import 'package:breathe_flow/features/body/ui/body_labels.dart';
import 'package:breathe_flow/features/body/ui/exercise_detail_screen.dart';
import 'package:breathe_flow/features/body/ui/program_detail_screen.dart';
import 'package:breathe_flow/features/coach/ui/coach_launcher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// F6: hareket satırlarında platform jargonu yok. Kamera koçu bu cihazda
/// açılabiliyorsa metinsiz küçük kamera ikonu; açılamıyorsa hiçbir şey.
void main() {
  setUpAll(uxSetUpAll);
  tearDown(() => CoachLauncher.debugPlatform = null);

  const badge = ValueKey('coach-camera-badge');

  void expectNoJargon() {
    expect(find.textContaining('Android'), findsNothing);
    expect(find.textContaining('iOS'), findsNothing);
    expect(find.textContaining('bu cihazda henüz yok'), findsNothing);
  }

  Widget tiles() => ListView(children: [
        ExerciseTile(exercise: uxContent.exercise('squat')!),
        ExerciseTile(exercise: uxContent.exercise('plank')!),
      ]);

  for (final platform in ['android', 'ios']) {
    testWidgets('$platform: satırda metinsiz kamera ikonu, platform adı yok', (t) async {
      CoachLauncher.debugPlatform = platform;
      await pumpUx(t, Scaffold(body: tiles()));
      expect(find.byKey(badge), findsNWidgets(2));
      expect(find.descendant(of: find.byKey(badge), matching: find.byType(Text)), findsNothing);
      expect(find.bySemanticsLabel(RegExp('Kamera')), findsWidgets, reason: 'ekran okuyucu etiketi korunur');
      expectNoJargon();
      expect(find.textContaining('Kamera ·'), findsNothing, reason: 'satırda metin yok, yalnız ikon');
    });
  }

  testWidgets('web / desteklemeyen cihaz: rozet yok, "Android" yok', (t) async {
    CoachLauncher.debugPlatform = 'web';
    await pumpUx(t, Scaffold(body: tiles()));
    expect(find.byKey(badge), findsNothing);
    expect(find.byIcon(Icons.videocam_outlined), findsNothing);
    expectNoJargon();
    expect(find.textContaining('Kamera ·'), findsNothing);
    expect(coachTagOf(uxContent.exercise('squat')!), isNull);
  });

  testWidgets('hareket detayı: Android\'de kamera kartı var; desteklemeyen cihazda "bu cihazda yok" kutusu yok', (t) async {
    final squat = uxContent.exercise('squat')!;
    CoachLauncher.debugPlatform = 'android';
    await pumpUx(t, ExerciseDetailScreen(exercise: squat));
    expect(find.text('AI Hareket Koçu'), findsWidgets);
    expectNoJargon();

    CoachLauncher.debugPlatform = 'web';
    await pumpUx(t, ExerciseDetailScreen(exercise: squat));
    expect(find.byIcon(Icons.center_focus_weak_rounded), findsNothing);
    expect(find.text('AI Hareket Koçu'), findsNothing);
    expectNoJargon();
  });

  for (final platform in ['android', 'web']) {
    testWidgets('program detayı ($platform): platform jargonu yok', (t) async {
      CoachLauncher.debugPlatform = platform;
      final program = uxContent.programs.first;
      await pumpUx(t, ProgramDetailScreen(program: program));
      await t.pump(const Duration(seconds: 1));
      expectNoJargon();
      if (platform == 'web') expect(find.byKey(badge), findsNothing);
      expect(t.takeException(), isNull);
    });
  }
}
