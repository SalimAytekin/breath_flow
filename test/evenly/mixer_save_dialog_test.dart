import 'package:breathe_flow/evenly/mind/sounds/mixer_sheet.dart';
import 'package:breathe_flow/evenly/mind/sounds/saved_mixes.dart';
import 'package:breathe_flow/models/sound_item.dart';
import 'package:breathe_flow/providers/audio_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';

import 'ux_harness.dart';

/// Ses karışımı kaydetme penceresi: kırmızı hata ekranı (_dependents.isEmpty) olmamalı.
class _FakeAudio extends ChangeNotifier implements AudioProvider {
  final List<SoundItem> sounds;
  _FakeAudio(this.sounds);
  @override
  List<SoundItem> get mixerSounds => sounds;
  @override
  double getVolume(String soundId) => 0.6;
  @override
  bool get isTimerActive => false;
  @override
  int get remainingSeconds => 0;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

SoundItem _s(String id) => SoundItem(
      id: id,
      name: id,
      description: '',
      assetPath: '',
      imagePath: '',
      icon: Icons.water_drop,
      color: Colors.blue,
    );

void main() {
  setUpAll(uxSetUpAll);

  Future<void> openMixer(WidgetTester tester) async {
    final audio = _FakeAudio([_s('rain'), _s('fire')]);
    await pumpUx(
      tester,
      Builder(
        builder: (c) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: c,
                isScrollControlled: true,
                builder: (_) => ChangeNotifierProvider<AudioProvider>.value(value: audio, child: const MixerSheet()),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Karışımı kaydet'));
    await tester.pumpAndSettle();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    SavedMixStore.instance.mixes.clear();
  });

  Future<void> save(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.text('Kaydet'));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
  }

  void noError(WidgetTester tester) {
    expect(tester.takeException(), isNull);
    expect(find.byType(ErrorWidget), findsNothing);
  }

  testWidgets('iptal: hata yok, kayıt yok', (tester) async {
    await openMixer(tester);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    noError(tester);
    expect(SavedMixStore.instance.mixes, isEmpty);
    expect(find.text('Karışımı kaydet'), findsOneWidget, reason: 'karıştırıcı açık kalır');
  });

  testWidgets('ad girip kaydet', (tester) async {
    await openMixer(tester);
    await tester.enterText(find.byType(TextField), '  Akşam  ');
    await tester.pump();
    await save(tester);
    noError(tester);
    expect(SavedMixStore.instance.mixes.map((m) => m.name), ['Akşam']);
    expect(SavedMixStore.instance.mixes.single.volumes.keys, containsAll(['rain', 'fire']));
  });

  testWidgets('boş ad: Kaydet pasif, kayıt yok', (tester) async {
    await openMixer(tester);
    final btn = tester.widget<TextButton>(find.widgetWithText(TextButton, 'Kaydet'));
    expect(btn.onPressed, isNull);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Kaydet')).onPressed, isNull);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    noError(tester);
    expect(SavedMixStore.instance.mixes, isEmpty);
  });

  testWidgets('sistem geri tuşu (klavye açıkken) hata vermez', (tester) async {
    await openMixer(tester);
    await tester.enterText(find.byType(TextField), 'Yarım');
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    noError(tester);
    expect(find.byType(SaveMixDialog), findsNothing);
    expect(SavedMixStore.instance.mixes, isEmpty);
  });

  testWidgets('klavyeden Tamam ile kaydet', (tester) async {
    await openMixer(tester);
    await tester.enterText(find.byType(TextField), 'Uyku');
    await tester.runAsync(() async {
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    noError(tester);
    expect(SavedMixStore.instance.mixes.map((m) => m.name), ['Uyku']);
  });

  testWidgets('iptal sonrası yeniden aç ve art arda iki kayıt', (tester) async {
    await openMixer(tester);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    for (final n in ['Bir', 'İki']) {
      await tester.tap(find.text('Karışımı kaydet'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, isEmpty, reason: 'her açılış temiz');
      await tester.enterText(find.byType(TextField), n);
      await tester.pump();
      await save(tester);
      noError(tester);
    }
    expect(SavedMixStore.instance.mixes.map((m) => m.name).toSet(), {'Bir', 'İki'});
  });

  testWidgets('diyalog koyu temada: yüzey koyu, metin açık', (tester) async {
    await openMixer(tester);
    final dialog = tester.widget<AlertDialog>(find.byType(AlertDialog));
    expect(dialog.backgroundColor, EvenlyColors.surface);
    final theme = Theme.of(tester.element(find.byType(TextField)));
    expect(theme.brightness, Brightness.dark);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style!.color, EvenlyColors.text);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
  });
}
