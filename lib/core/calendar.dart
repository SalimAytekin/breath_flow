/// Takvim günü hesapları. Yaz saatine geçilen gün 23, dönülen gün 25 saattir;
/// `Duration(days: 1)` o günlerde yanlış güne düşer. Gün sayan her yer bunları kullanır.
library;

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// [n] gün sonrası (eksi: öncesi), saat aynı kalır.
DateTime addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n, d.hour, d.minute, d.second);

/// İki takvim günü arasındaki fark (saatlere bakılmaz).
int daysBetween(DateTime from, DateTime to) =>
    DateTime.utc(to.year, to.month, to.day).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

DateTime mondayOf(DateTime d) => DateTime(d.year, d.month, d.day - (d.weekday - 1));
