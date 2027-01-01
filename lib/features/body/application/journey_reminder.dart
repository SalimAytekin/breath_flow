import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/calendar.dart';

/// Hatırlatma ayarı (yalnızca cihazda). Bildirimi NotificationService kurar;
/// burada tercih ve takvim ([ReminderPlanner]) var.
class JourneyReminderPrefs {
  static const key = 'evenly_journey_reminder_v1';

  final bool on;

  /// Her gün mü (dinlenme günlerinde nefes, mola ya da uyku), yalnız antrenman günleri mi.
  final bool daily;
  final int hour;
  final int minute;
  const JourneyReminderPrefs({this.on = false, this.daily = true, this.hour = 19, this.minute = 0});

  JourneyReminderPrefs copyWith({bool? on, bool? daily, int? hour, int? minute}) =>
      JourneyReminderPrefs(on: on ?? this.on, daily: daily ?? this.daily, hour: hour ?? this.hour, minute: minute ?? this.minute);

  Map<String, dynamic> toJson() => {'on': on, 'daily': daily, 'hour': hour, 'minute': minute};

  factory JourneyReminderPrefs.fromJson(Map<String, dynamic> j) => JourneyReminderPrefs(
    on: j['on'] == true,
    daily: j['daily'] != false,
    hour: ((j['hour'] as num?)?.toInt() ?? 19).clamp(0, 23),
    minute: ((j['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
  );

  /// Kullanıcıya hatırlatma soruldu mu (evet ya da hayır, ayar kaydedildi).
  /// Ayar kaydedildikçe artar: soru bir yerde cevaplanınca öbür yerlerden de kalkar.
  static final changes = ValueNotifier<int>(0);

  static Future<bool> asked() async => (await SharedPreferences.getInstance()).containsKey(key);

  static Future<JourneyReminderPrefs> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(key);
      if (raw != null) return JourneyReminderPrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
    return const JourneyReminderPrefs();
  }

  Future<void> save() async {
    await (await SharedPreferences.getInstance()).setString(key, jsonEncode(toJson()));
    changes.value++;
  }
}

enum ReminderKind {
  /// Antrenman günü.
  train,

  /// Antrenman günü ve hafta hedefine bir antrenman kaldı.
  lastOne,

  /// Dünkü antrenman yapılmadı (bir takvimde en çok bir kez).
  missed,

  breath,
  pause,
  sleep,

  /// Pazar: haftanın sayıları.
  week,

  /// Uygulama günlerdir açılmadı.
  back,
}

class Reminder {
  final DateTime at;
  final ReminderKind kind;

  /// Aynı türün cümleleri arasında sıra; metin sayısına göre kalanı alınır.
  final int variant;

  /// O hafta yapılan antrenman ve toplam dakikası.
  final int weekDone, weekMinutes;
  const Reminder(this.at, this.kind, {this.variant = 0, this.weekDone = 0, this.weekMinutes = 0});

  @override
  String toString() => '$at ${kind.name}#$variant';
}

/// Önümüzdeki haftaların bildirim takvimi. Her kayıtta ve uygulama her öne gelişte
/// baştan kurulur; bu yüzden ilerideki günler "o güne kadar başka bir şey yapılmadı"
/// varsayımıyla yazılır ve hep doğru çıkar.
///
/// - Günde en çok bir bildirim; o gün yapıldıysa hiç yok.
/// - [everyDayFor] gün uygulama açılmazsa haftada en çok ikiye iner.
/// - [silentAfter] günden sonra susar: açılmayan bildirim insanı kaçırır.
abstract final class ReminderPlanner {
  static const everyDayFor = 5;
  static const silentAfter = everyDayFor + 28;

  static List<Reminder> plan({
    required DateTime now,
    required JourneyReminderPrefs prefs,
    required List<int> trainingDays,
    required int goal,

    /// Antrenmanların anı ve süresi (sn), nefes ve kısa molaların anı
    /// (dinlenme gününü susturur, antrenmanın yerine geçmez): son iki hafta yeter.
    Iterable<(DateTime, int)> workouts = const [],
    Iterable<DateTime> breaths = const [],
  }) {
    final out = <Reminder>[];
    final today = DateTime(now.year, now.month, now.day);
    bool on(DateTime t, DateTime day) => t.year == day.year && t.month == day.month && t.day == day.day;
    DateTime at(DateTime day) => DateTime(day.year, day.month, day.day, prefs.hour, prefs.minute);
    bool trained(DateTime day) => workouts.any((w) => on(w.$1, day));
    // Dün gerçekten kaçtı mı: programa bugün başlayan kişi dün bir şey kaçırmadı.
    bool began(DateTime day) => workouts.any((w) => w.$1.isBefore(day));
    (int, int) week(DateTime day) {
      final from = addDays(day, 1 - day.weekday), to = addDays(from, 7);
      final done = workouts.where((w) => !w.$1.isBefore(from) && w.$1.isBefore(to));
      return (done.length, (done.fold<int>(0, (s, w) => s + w.$2) / 60).round());
    }

    var missedSaid = false;
    for (var i = 0; i <= everyDayFor; i++) {
      final day = addDays(today, i);
      if (!at(day).isAfter(now) || trained(day)) continue;
      final (done, minutes) = week(day);
      final serial = _serial(day), ordinal = trainingDays.where((d) => d < day.weekday).length;
      void add(ReminderKind k, int variant) => out.add(Reminder(at(day), k, variant: variant, weekDone: done, weekMinutes: minutes));
      // Hafta hedefi dolduysa kalan günler dinlenme sayılır.
      final left = goal - done;
      if (trainingDays.contains(day.weekday) && left > 0) {
        add(left == 1 && done > 0 ? ReminderKind.lastOne : ReminderKind.train, serial + ordinal);
        continue;
      }
      if (!prefs.daily || breaths.any((b) => on(b, day))) continue;
      final yesterday = addDays(day, -1);
      if (day.weekday == DateTime.sunday && done > 0) {
        add(ReminderKind.week, serial);
      } else if (!missedSaid && left > 0 && day.weekday > 1 && trainingDays.contains(yesterday.weekday) && !trained(yesterday) && (i > 0 || began(yesterday))) {
        missedSaid = true;
        add(ReminderKind.missed, serial);
      } else {
        final slot = serial + day.weekday - 1 - ordinal;
        final pool = _mind(prefs.hour);
        add(pool[slot % pool.length], slot ~/ pool.length);
      }
    }

    for (var from = everyDayFor + 1, w = 0; from + 6 <= silentAfter; from += 7, w++) {
      final days = trainingDays.isEmpty ? const [DateTime.monday] : trainingDays;
      final first = [for (var i = from; i < from + 7; i++) i].firstWhere((i) => days.contains(addDays(today, i).weekday));
      final calm = first + 3 < from + 7 ? first + 3 : first - 3;
      final pool = _mind(prefs.hour);
      final pair = [
        Reminder(at(addDays(today, first)), ReminderKind.back, variant: w),
        if (prefs.daily) Reminder(at(addDays(today, calm)), pool[w % pool.length], variant: w ~/ pool.length),
      ]..sort((a, b) => a.at.compareTo(b.at));
      out.addAll(pair);
    }
    return out;
  }

  /// Dinlenme gününün önerileri: akşam uyku da girer, gündüz girmez.
  static List<ReminderKind> _mind(int hour) =>
      hour >= 18 || hour < 4 ? const [ReminderKind.breath, ReminderKind.sleep, ReminderKind.pause] : const [ReminderKind.breath, ReminderKind.pause];

  /// Haftanın sıra numarası: cümleler haftadan haftaya değişir, yeniden kurulunca değişmez.
  static int _serial(DateTime day) => DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2024)).inDays ~/ 7;
}
