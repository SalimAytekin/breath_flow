import 'package:flutter/material.dart';

import '../../../core/calendar.dart';
import '../../../models/journal_entry.dart';
import '../../../models/sleep_entry.dart';

/// Uyku ekranlarının saf hesapları. Veri [SleepEntry] listesi olarak gelir
/// (SleepProvider'dan); burada hiçbir şey saklanmaz ya da senkronlanmaz.
/// Hafta Pazartesi başlar, ay "son 30 gün"dür: SleepProvider ile aynı tanım.
class SleepStats {
  final List<SleepEntry> entries;
  final DateTime now;
  SleepStats(this.entries, {DateTime? now}) : now = now ?? DateTime.now();

  static DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
  static bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  SleepEntry? on(DateTime date) {
    for (final e in entries) {
      if (sameDay(e.date, date)) return e;
    }
    return null;
  }

  /// En yeni kayıt (tarihe göre).
  SleepEntry? get latest {
    SleepEntry? best;
    for (final e in entries) {
      if (best == null || e.date.isAfter(best.date)) best = e;
    }
    return best;
  }

  /// Tarihe göre yeniden eskiye.
  List<SleepEntry> get sorted => [...entries]..sort((a, b) => b.date.compareTo(a.date));

  DateTime get weekStart => mondayOf(now);

  /// Pazartesiden bugüne her gün ve (varsa) kaydı.
  List<(DateTime, SleepEntry?)> get week => [
    for (var i = 0; i < now.weekday; i++) (addDays(weekStart, i), on(addDays(weekStart, i))),
  ];

  List<SleepEntry> get _weekEntries => [
    for (final (_, e) in week)
      if (e != null && e.actualSleep > Duration.zero) e,
  ];

  List<SleepEntry> get _monthEntries => [
    for (var i = 0; i < 30; i++)
      if (on(addDays(now, -i)) case final e? when e.actualSleep > Duration.zero) e,
  ];

  int get weekNights => _weekEntries.length;
  int get monthNights => _monthEntries.length;
  Duration get weekAverage => _avg(_weekEntries);
  Duration get monthAverage => _avg(_monthEntries);

  /// Bu haftanın hedefe (8 sa) göre toplam farkı; eksi = eksik uyku.
  Duration get weekBalance => _weekEntries.fold(Duration.zero, (s, e) => s + e.sleepDebt);

  /// Bu haftanın ortalama uyku puanı (0–100); kayıt yoksa 0.
  int get weekScore {
    final w = _weekEntries;
    if (w.isEmpty) return 0;
    final total = w.fold<int>(0, (s, e) => s + scoreFor(e.actualSleep));
    return (total / w.length).round().clamp(0, 100);
  }

  SleepEntry? get monthLongest => _monthEntries.isEmpty ? null : _monthEntries.reduce((a, b) => b.actualSleep > a.actualSleep ? b : a);
  SleepEntry? get monthShortest => _monthEntries.isEmpty ? null : _monthEntries.reduce((a, b) => b.actualSleep < a.actualSleep ? b : a);

  static Duration _avg(List<SleepEntry> l) {
    if (l.isEmpty) return Duration.zero;
    final total = l.fold<int>(0, (s, e) => s + e.actualSleep.inMinutes);
    return Duration(minutes: total ~/ l.length);
  }

  /// Bir gecenin puanı (0–100). SleepProvider'daki aralık tabanlı hesabın aynısı
  /// (hedef 8 sa): <5 sa 0–20, 5–7 sa 20–80, 7–9 sa 80–100, 9+ sa azalır.
  static int scoreFor(Duration actual, {int targetHours = SleepEntry.standardTargetHours}) {
    final h = actual.inMinutes / 60.0;
    if (h <= 0) return 0;
    double score;
    if (h < 5.0) {
      score = (h / 5.0 * 20).clamp(0, 20);
    } else if (h >= 7.0 && h <= 9.0) {
      final distance = (targetHours.toDouble().clamp(7.0, 9.0) - h).abs();
      score = (100.0 - distance * 15.0).clamp(80, 100);
    } else if (h < 7.0) {
      score = (20.0 + (h - 5.0) / 2.0 * 60.0).clamp(20, 80);
    } else {
      score = (80.0 - (h - 9.0) * 15.0).clamp(20, 80);
    }
    return score.round().clamp(0, 100);
  }
}

/// Kalkış saati yatıştan önceyse uyku gece yarısını geçer (ertesi güne biter).
bool crossesMidnight(TimeOfDay bed, TimeOfDay wake) => wake.hour * 60 + wake.minute <= bed.hour * 60 + bed.minute;

/// Yeni kaydın varsayılan gecesi: kayıt, yatılan günün gecesine aittir. Gün
/// içinde girilen kayıt dün gecenindir; gece yarısından sonra henüz yatmamış
/// olanın son uykusu bir önceki gecedir. Henüz yaşanmamış gece önerilmez.
DateTime defaultSleepNight(DateTime now) => addDays(DateTime(now.year, now.month, now.day), now.hour < 4 ? -2 : -1);

/// Uyku kaydı girişi: eski `sleep_input_screen.dart` ile aynı kurallar.
class SleepInput {
  SleepInput._();

  static const minMinutes = 60;
  static const maxHours = 16;

  static DateTime combine(DateTime date, TimeOfDay t) => DateTime(date.year, date.month, date.day, t.hour, t.minute);

  /// Yatış ve kalkış saati arası; kalkış yatıştan önceyse ertesi gün sayılır.
  static Duration span(DateTime date, TimeOfDay bed, TimeOfDay wake) {
    final start = combine(date, bed);
    var end = combine(date, wake);
    if (end.isBefore(start)) end = addDays(end, 1);
    return end.difference(start);
  }

  /// Geçersizse hata metninin anahtarı, geçerliyse null.
  static String? validate(Duration d) {
    if (d.inMinutes < minMinutes) return 'ev.sleep.tooShort';
    if (d.inHours > maxHours) return 'ev.sleep.tooLong';
    return null;
  }

  /// Kalkış henüz gelmediyse kayıt olmaz (yarının uykusu bugünden yazılmaz).
  static bool inFuture(DateTime date, TimeOfDay bed, TimeOfDay wake, DateTime now) =>
      combine(date, bed).add(span(date, bed, wake)).isAfter(now);

  /// Kaydedilecek giriş: saklama biçimi eskisiyle aynı (yatış ve kalkış seçilen güne yazılır).
  static SleepEntry entry(DateTime date, TimeOfDay bed, TimeOfDay wake) =>
      SleepEntry(date: date, bedTime: combine(date, bed), wakeTime: combine(date, wake));

  /// Süreye göre kısa yorumun anahtarı (7–9 sa sağlıklı aralık).
  static String verdictKey(Duration d) {
    final h = d.inHours;
    if (h < 7) return 'ev.sleep.verdictShort';
    if (h > 9 || (h == 9 && d.inMinutes % 60 > 0)) return 'ev.sleep.verdictLong';
    return 'ev.sleep.verdictGood';
  }
}

/// Rüya günlüğündeki "Nasıl uyandın?" seçenekleri. Kimlikler eski ekranla aynı
/// (saklanan `mood` değeri değişmez).
class JournalMood {
  final String id;
  final String labelKey;
  final IconData icon;
  const JournalMood(this.id, this.labelKey, this.icon);

  static const all = [
    JournalMood('great', 'ev.journal.moodGreat', Icons.sentiment_very_satisfied_rounded),
    JournalMood('good', 'ev.journal.moodGood', Icons.sentiment_satisfied_rounded),
    JournalMood('neutral', 'ev.journal.moodNeutral', Icons.sentiment_neutral_rounded),
    JournalMood('tired', 'ev.journal.moodTired', Icons.bedtime_outlined),
    JournalMood('bad', 'ev.journal.moodBad', Icons.sentiment_dissatisfied_rounded),
  ];

  static JournalMood of(String id) => all.firstWhere((m) => m.id == id, orElse: () => all[2]);
}

/// Ücretsiz kullanıcının aylık günlük sınırı (eski ekrandaki kural: ayda 5 yeni kayıt).
class JournalLimit {
  JournalLimit._();
  static const freePerMonth = 5;

  static int thisMonth(Iterable<JournalEntry> entries, DateTime now) =>
      entries.where((e) => e.date.year == now.year && e.date.month == now.month).length;

  /// Yeni kayıt sınırı aştıysa true. Düzenleme ve premium sınırsız.
  static bool blocks({required bool premium, required bool isNew, required Iterable<JournalEntry> entries, required DateTime now}) =>
      !premium && isNew && thisMonth(entries, now) >= freePerMonth;
}
