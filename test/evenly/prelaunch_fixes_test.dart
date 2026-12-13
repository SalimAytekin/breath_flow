import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/mind/breath_setup_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decodeWidthFor', () {
    test('küçük kart küçük açılır', () {
      expect(decodeWidthFor(100, 100, 3), 690);
    });

    test('geniş kart genişliği kadar açılır', () {
      expect(decodeWidthFor(360, 120, 3), 1080);
    });

    test('ölçü bilinmiyorsa sınır yok', () {
      expect(decodeWidthFor(double.infinity, 200, 3), isNull);
      expect(decodeWidthFor(200, double.infinity, 3), isNull);
      expect(decodeWidthFor(0, 200, 3), isNull);
    });
  });

  group('stepHint', () {
    test('sondaki süre eki atılır', () {
      expect(stepHint('Yavaş ve yumuşak bir nefes al (4 sn)'), 'Yavaş ve yumuşak bir nefes al');
      expect(stepHint('Take a slow and soft breath (4 sec)'), 'Take a slow and soft breath');
      expect(stepHint('Atme langsam und sanft ein (4 Sek)'), 'Atme langsam und sanft ein');
      expect(stepHint('Toma un respiro lento y suave (4 seg)'), 'Toma un respiro lento y suave');
    });

    test('ek yoksa metin aynen kalır', () {
      expect(stepHint('Nefesini bırak'), 'Nefesini bırak');
      expect(stepHint(''), '');
    });
  });
}
