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
}
