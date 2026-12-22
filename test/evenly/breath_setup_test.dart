import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:breathe_flow/evenly/mind/mind_catalog.dart';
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
