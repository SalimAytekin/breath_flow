import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Dile göre yüzde: TR "%92", EN "92%", DE/ES "92 %".
String percentForLocale(double fraction, String locale) {
  try {
    return NumberFormat.percentPattern(locale).format(fraction);
  } catch (_) {
    return '${(fraction * 100).round()}%';
  }
}

extension LocalePercent on BuildContext {
  String percent(double fraction) {
    final l = Localizations.maybeLocaleOf(this);
    return percentForLocale(fraction, l == null ? 'en' : l.toLanguageTag().replaceAll('-', '_'));
  }

  /// Bir ondalıklı sayı: TR/DE/ES "2,4", EN "2.4".
  String decimal(double v) {
    final l = Localizations.maybeLocaleOf(this);
    try {
      return NumberFormat('0.0', l?.toLanguageTag().replaceAll('-', '_') ?? 'en').format(v);
    } catch (_) {
      return v.toStringAsFixed(1);
    }
  }
}
