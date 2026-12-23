import 'package:breathe_flow/evenly/widgets/word_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

const _style = TextStyle(fontSize: 20);

Future<RenderParagraph> _show(WidgetTester t, Widget text, double width, {double scale = 1}) async {
  await t.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(scale)),
      child: Directionality(textDirection: TextDirection.ltr, child: Center(child: SizedBox(width: width, child: text))),
    ),
  );
  expect(t.takeException(), isNull);
  return t.renderObject<RenderParagraph>(find.text('Alle Trainingsprogramme'));
}

void main() {
  Future<RenderParagraph> words(WidgetTester t, double w, {double scale = 1}) =>
      _show(t, const WordText('Alle Trainingsprogramme', style: _style), w, scale: scale);

  testWidgets('sığan metin Text ile birebir aynıdır', (t) async {
    await t.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 420,
            child: Column(children: [Text('Alle Trainingsprogramme', style: _style), WordText('Alle Trainingsprogramme', style: _style)]),
          ),
        ),
      ),
    );
    final both = t.renderObjectList<RenderParagraph>(find.text('Alle Trainingsprogramme')).toList();
    expect(both, hasLength(2));
    expect(both[1].size, both[0].size);
    expect(both[1].textScaler, both[0].textScaler);
  });

  testWidgets('uzun kelime bölünmez; yer açılınca eski boyuna döner', (t) async {
    final full = TextScaler.linear(1.5).scale(20);
    for (final w in [700.0, 420.0, 700.0]) {
      final p = await words(t, w, scale: 1.5);
      expect(p.getMinIntrinsicWidth(double.infinity), lessThanOrEqualTo(w + 0.5));
      expect(p.textScaler.scale(20), w == 700 ? full : lessThan(full));
    }
  });

  testWidgets('okunmayacak kadar küçülmez', (t) async {
    for (final scale in [1.0, 1.5]) {
      final p = await words(t, 40, scale: scale);
      expect(p.textScaler.scale(20), closeTo(20 * 0.8, 0.01));
    }
  });

  testWidgets('yazı boyutu ayarı değişince yeniden ölçülür', (t) async {
    await words(t, 420, scale: 1.5);
    final p = await words(t, 420);
    expect(p.textScaler.scale(20), 20);
  });
}
