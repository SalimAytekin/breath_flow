import 'package:flutter/widgets.dart';

/// Dile duyarlı büyük harf.
///
/// Dart'ın `toUpperCase()` metodu yerel ayarı bilmez: Türkçe'de "i" → "I"
/// olur ("EGZERSIZ"), "ı" ise "I" olur. Türkçe ve Azericede noktalı/noktasız
/// i ayrımı korunur (i → İ, ı → I); Almanca'da ß → SS; diğer dillerde
/// standart dönüşüm kullanılır.
String upperForLanguage(String text, String? languageCode) {
  final lang = languageCode?.toLowerCase();
  if (lang == 'tr' || lang == 'az') {
    return text.replaceAll('i', '\u0130').toUpperCase();
  }
  if (lang == 'de') {
    // Dart "ß" harfini değiştirmez; Almanca büyük yazımda "SS" olur.
    return text.toUpperCase().replaceAll('\u00DF', 'SS');
  }
  return text.toUpperCase();
}

extension LocaleUpperCase on String {
  /// Uygulamanın etkin diline göre büyük harfe çevirir.
  String upperIn(BuildContext context) =>
      upperForLanguage(this, Localizations.maybeLocaleOf(context)?.languageCode);
}
