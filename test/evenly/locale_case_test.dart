import 'package:breathe_flow/utils/locale_case.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('upperForLanguage', () {
    test('TR: i → İ, ı → I', () {
      expect(upperForLanguage('egzersiz', 'tr'), 'EGZERSİZ');
      expect(upperForLanguage('iyi', 'tr'), 'İYİ');
      expect(upperForLanguage('gelişim', 'tr'), 'GELİŞİM');
      expect(upperForLanguage('ılık ışık', 'tr'), 'ILIK IŞIK');
      expect(upperForLanguage('Bugün için öneri', 'tr'), 'BUGÜN İÇİN ÖNERİ');
      expect(upperForLanguage('çağrı', 'TR'), 'ÇAĞRI');
    });

    test('EN: standart dönüşüm', () {
      expect(upperForLanguage('exercise', 'en'), 'EXERCISE');
      expect(upperForLanguage('Your first stop', 'en'), 'YOUR FIRST STOP');
    });

    test('DE: umlaut ve ß', () {
      expect(upperForLanguage('übung', 'de'), 'ÜBUNG');
      expect(upperForLanguage('größe', 'de'), 'GRÖSSE');
    });

    test('ES: aksanlı harfler ve ñ', () {
      expect(upperForLanguage('sesión', 'es'), 'SESIÓN');
      expect(upperForLanguage('mañana', 'es'), 'MAÑANA');
    });

    test('dil yoksa standart dönüşüm', () {
      expect(upperForLanguage('iyi', null), 'IYI');
    });
  });

  testWidgets('upperIn etkin dili kullanır', (tester) async {
    late String tr, en;
    await tester.pumpWidget(Localizations(
      locale: const Locale('tr', 'TR'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Builder(builder: (c) {
        tr = 'egzersiz'.upperIn(c);
        return const SizedBox();
      }),
    ));
    await tester.pumpWidget(Localizations(
      locale: const Locale('en', 'US'),
      delegates: const [DefaultWidgetsLocalizations.delegate],
      child: Builder(builder: (c) {
        en = 'egzersiz'.upperIn(c);
        return const SizedBox();
      }),
    ));
    expect(tr, 'EGZERSİZ');
    expect(en, 'EGZERSIZ');
  });
}
