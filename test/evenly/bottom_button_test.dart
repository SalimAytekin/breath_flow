import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';

// Cihaz testi (2026-12-06): EvPage.bottom içindeki EvButton tüm ekranı kaplıyordu
// (Center yükseklik faktörü yoktu). Taşma olmadığı için ekran testleri yakalamamıştı.
void main() {
  testWidgets('alt düğme kendi yüksekliğinde kalır', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.6;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: EvPage(
        title: 'x',
        bottom: EvButton('Tamam', onPressed: () {}),
        child: const SizedBox.shrink(),
      ),
    ));
    final h = tester.getSize(find.byType(EvButton)).height;
    expect(h, lessThan(120));
  });
}
