import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Haftalık yolculuk hatırlatmasının ayarı (yalnızca cihazda). Bildirimi
/// mevcut NotificationService kurar; burada yalnızca tercih ve zaman hesabı var.
class JourneyReminderPrefs {
  static const key = 'evenly_journey_reminder_v1';

  final bool on;
  final int weekday; // 1 = Pazartesi
  final int hour;
  final int minute;
  const JourneyReminderPrefs({this.on = false, this.weekday = DateTime.monday, this.hour = 9, this.minute = 0});

  JourneyReminderPrefs copyWith({bool? on, int? weekday, int? hour, int? minute}) =>
      JourneyReminderPrefs(on: on ?? this.on, weekday: weekday ?? this.weekday, hour: hour ?? this.hour, minute: minute ?? this.minute);

  Map<String, dynamic> toJson() => {'on': on, 'weekday': weekday, 'hour': hour, 'minute': minute};

  factory JourneyReminderPrefs.fromJson(Map<String, dynamic> j) => JourneyReminderPrefs(
        on: j['on'] == true,
        weekday: ((j['weekday'] as num?)?.toInt() ?? DateTime.monday).clamp(1, 7),
        hour: ((j['hour'] as num?)?.toInt() ?? 9).clamp(0, 23),
        minute: ((j['minute'] as num?)?.toInt() ?? 0).clamp(0, 59),
      );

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
