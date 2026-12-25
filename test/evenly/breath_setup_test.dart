import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
import 'package:breathe_flow/evenly/mind/mind_scene.dart';
import 'package:breathe_flow/evenly/mind/sounds/ready_mixes.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'ux_harness.dart';

/// UX V2 §6: ihtiyaçtan ve teknikten açılan nefes aynı ayarları sunar;
/// iki yolda da arka plan sesi seçilebilir ve kapatılabilir.
void main() {
  setUpAll(uxSetUpAll);

  Future<void> expectSameSettings(WidgetTester tester) async {
    expect(find.text('Süre'), findsOneWidget);
    expect(find.text('Arka plan sesi'), findsOneWidget);
    expect(find.text('Sessiz'), findsOneWidget);
    for (final m in MindCatalog.durations) {
      expect(find.text('$m dk'), findsWidgets);
    }
  }

  testWidgets('teknikten açılınca ses seçimi var, varsayılan sessiz', (tester) async {
    final calm = MindCatalog.need('calm');
    await pumpUx(tester, BreathSetupScreen(exercise: calm.exercise!));
    await expectSameSettings(tester);
    expect(find.textContaining('· önerilen'), findsOneWidget);
  });

  testWidgets('ihtiyaçtan açılınca aynı ayarlar, önerilen ses seçili gelir', (tester) async {
    final calm = MindCatalog.need('calm');
    await pumpUx(tester, BreathSetupScreen(exercise: calm.exercise!, mood: calm, initialMinutes: 3));
    await expectSameSettings(tester);
    expect(find.textContaining('· önerilen'), findsOneWidget);
  });

  testWidgets('nasıl yapılır, süre ve sesten önce gelir', (tester) async {
    await pumpUx(tester, BreathSetupScreen(exercise: MindCatalog.need('calm').exercise!));
    final how = tester.getTopLeft(find.text('Nasıl yapılır')).dy;
    expect(how, lessThan(tester.getTopLeft(find.text('Süre')).dy));
    expect(how, lessThan(tester.getTopLeft(find.text('Arka plan sesi')).dy));
  });

  test('her ihtiyacın sahnesi önerilen sesin fotoğrafı', () {
    for (final m in MindCatalog.moods) {
      expect(MindScenes.need(m), m.sound?.imagePath ?? MindScenes.of(m.id), reason: m.id);
    }
    expect(MindScenes.need(MindCatalog.need('calm')), contains('light_rain'));
  });

  test('nefes sesi kapalı başlar, antrenman sesinden ayrı saklanır', () async {
    final p = BodyProfile();
    await p.ready;
    expect((p.breathVoice, p.voiceGuide), (false, true));
    p.breathVoice = true;
    p.voiceGuide = false;
    final back = BodyProfile();
    await back.ready;
    await back.applyVault(p.toVault());
    expect((back.breathVoice, back.voiceGuide), (true, false));
  });

  test('hazır karışımlar: sesler kütüphanede, ücretsizler önce', () {
    for (final m in ReadyMix.all) {
      expect(m.sounds.length, m.volumes.length, reason: m.id);
      expect(m.sounds.length, greaterThan(1));
      expect(m.volumes.values.every((v) => v > 0 && v <= 1), isTrue);
    }
    final locks = ReadyMix.all.map((m) => m.isPremium).toList();
    expect(locks.takeWhile((l) => !l).length, 3);
    expect(locks.skip(3).every((l) => l), isTrue);
  });

  test('aynı teknik için iki yolun önerdiği ses aynı', () {
    final calm = MindCatalog.need('calm');
    final e = calm.exercise!;
    expect(MindCatalog.recommendedSoundFor(e)?.id, calm.preset.getSoundForExercise(e.type));
  });

  test('öneri kartı Premium değilken kilitli nefes önermez', () {
    for (var h = 0; h < 24; h++) {
      final m = MindCatalog.suggestionFor(h, premium: false);
      expect(m.exercise?.isPremium ?? false, isFalse, reason: 'saat $h');
    }
  });
}
