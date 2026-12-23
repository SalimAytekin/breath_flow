import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Haftalık yolculuk hatırlatmasının ayarı (yalnızca cihazda). Bildirimi
/// mevcut NotificationService kurar; burada yalnızca tercih ve zaman hesabı var.
class JourneyReminderPrefs {
  static const key = 'evenly_journey_reminder_v1';

  final bool on;
  final int weekday; // 1 = Pazartesi; eski tek günlük ayar
  /// Antrenman günleri (1 = Pazartesi). Boş değilse her biri için ayrı
  /// hatırlatma kurulur; boşsa yalnızca [weekday].
  final List<int> weekdays;
  final int hour;
  final int minute;
  const JourneyReminderPrefs({this.on = false, this.weekday = DateTime.monday, this.weekdays = const [], this.hour = 9, this.minute = 0});

  /// Hatırlatma kurulan günler.
  List<int> get days => weekdays.isEmpty ? [weekday] : weekdays;

  JourneyReminderPrefs copyWith({bool? on, int? weekday, List<int>? weekdays, int? hour, int? minute}) => JourneyReminderPrefs(
        on: on ?? this.on,
        weekday: weekday ?? this.weekday,
        weekdays: weekdays ?? this.weekdays,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
      );

  Map<String, dynamic> toJson() => {'on': on, 'weekday': weekday, 'weekdays': weekdays, 'hour': hour, 'minute': minute};

  factory JourneyReminderPrefs.fromJson(Map<String, dynamic> j) => JourneyReminderPrefs(
        on: j['on'] == true,
        weekday: ((j['weekday'] as num?)?.toInt() ?? DateTime.monday).clamp(1, 7),
        weekdays: [
          for (final d in (j['weekdays'] as List? ?? const []))
            if (d is num && d >= 1 && d <= 7) d.toInt(),
        ],
        hour: ((j['hour'] as num?)?.toInt() ?? 9).clamp(0, 23),
        minute: ((j['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      );

  /// Kullanıcıya hatırlatma soruldu mu (evet ya da hayır, ayar kaydedildi).
  static Future<bool> asked() async => (await SharedPreferences.getInstance()).containsKey(key);

  static Future<JourneyReminderPrefs> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(key);
      if (raw != null) return JourneyReminderPrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {}
    return const JourneyReminderPrefs();
  }

  Future<void> save() async => (await SharedPreferences.getInstance()).setString(key, jsonEncode(toJson()));

  /// [now]dan sonraki ilk [weekday] günü, [hour]:[minute] (cihaz saati).
  static DateTime nextFire(DateTime now, int weekday, int hour, int minute) {
    var d = DateTime(now.year, now.month, now.day, hour, minute);
    var add = (weekday - now.weekday) % 7;
    if (add == 0 && !d.isAfter(now)) add = 7;
    d = DateTime(d.year, d.month, d.day + add, hour, minute);
    return d;
  }
}
