// Üst çubuğun arkasından geçen içerik başlıkla üst üste okunmasın; çubuk
// kaydırınca dolar, tepeye dönünce yeniden saydam olur.
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  testWidgets('EvPage.behindBar: çubuk kaydırınca dolar, tepede saydamdır', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: EvPage(
          title: 'Başlık',
          behindBar: true,
          child: ListView(children: [for (var i = 0; i < 40; i++) SizedBox(height: 60, child: Text('satır $i'))]),
        ),
      ),
    );
    double bar() {
      final boxes = t.widgetList<ColoredBox>(find.ancestor(of: find.text('Başlık'), matching: find.byType(ColoredBox)));
      return boxes.first.color.a;
    }

    expect(bar(), 0);
    await t.drag(find.byType(ListView), const Offset(0, -400));
    await t.pumpAndSettle();
    expect(bar(), greaterThan(0.9));
    await t.drag(find.byType(ListView), const Offset(0, 900));
    await t.pumpAndSettle();
    expect(bar(), 0);
  });

  test('tarih ve sayı dilin kendi kuralıyla yazılır', () async {
    await initializeDateFormatting();
    final d = DateTime(2026, 12, 21, 18);
    expect(evDateTime(d, 'tr_TR'), '21 Ara, 18:00');
    expect(evDateTime(d, 'en_US'), 'Dec 21, 18:00');
    expect(evDateTime(d, 'de_DE'), '21. Dez., 18:00');
    expect(evDateTime(d, 'es_ES'), '21 dic, 18:00');
    expect(evNumber(71.5, 'tr_TR'), '71,5');
    expect(evNumber(71.5, 'en_US'), '71.5');
    expect(evNumber(71, 'de_DE'), '71');
  });
}
