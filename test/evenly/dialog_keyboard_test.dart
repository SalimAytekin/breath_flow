// Yazı alanlı pencere, küçük telefonda klavye açıkken: yazılan alan ve
// düğmeler klavyenin üstünde kalır (hesap silme onayı gibi uzun metinlerde de).
import 'package:breathe_flow/evenly/widgets/ev_sheet.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('EvDialog: klavye açıkken alan ve düğmeler görünür', (t) async {
    t.view
      ..physicalSize = const Size(320, 640)
      ..devicePixelRatio = 1;
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder:
                (c) => TextButton(
                  onPressed:
                      () => showDialog<void>(
                        context: c,
                        builder:
                            (_) => EvDialog(
                              title: 'Konto endgültig löschen?',
                              body: Column(children: [Text('Dein Konto und alle Daten werden gelöscht. ' * 8), const TextField()]),
                              actions: [EvButton('Abbrechen', onPressed: () {}), EvTextButton('Endgültig löschen', onPressed: () {})],
                            ),
                      ),
                  child: const Text('aç'),
                ),
          ),
        ),
      ),
    );
    await t.tap(find.text('aç'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.byType(TextField));
    await t.tap(find.byType(TextField));
    // Klavye gerçek telefondaki gibi kare kare yükselir.
    for (var h = 14.0; h <= 280; h += 14) {
      t.view.viewInsets = FakeViewPadding(bottom: h);
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    for (final f in [find.byType(TextField), find.text('Abbrechen'), find.text('Endgültig löschen')]) {
      expect(t.getRect(f).bottom, lessThanOrEqualTo(360), reason: '$f');
      expect(t.getRect(f).top, greaterThanOrEqualTo(0));
    }
  });
}
