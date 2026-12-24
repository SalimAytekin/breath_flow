import '../core/calendar.dart';

class SleepEntry {
  final DateTime date;
  final DateTime bedTime;
  final DateTime wakeTime;

  /// Son değişiklik zamanı (cihazlar arası senkronda en yeni kazanır).
  /// Eski kayıtlarda yoktur; o zaman en eski sayılır.
  final DateTime? updatedAt;
  
  // Sabit standart: 8 saat
  static const int standardTargetHours = 8;
  
  const SleepEntry({
    required this.date,
    required this.bedTime,
    required this.wakeTime,
    this.updatedAt,
  });

  SleepEntry stamped([DateTime? at]) =>
      SleepEntry(date: date, bedTime: bedTime, wakeTime: wakeTime, updatedAt: at ?? DateTime.now());
  
  /// Gerçekte kaç saat uyuduğu
  Duration get actualSleep {
    if (wakeTime.isBefore(bedTime)) {
      // Ertesi gün uyandıysa
      final nextDayWake = addDays(wakeTime, 1);
      return nextDayWake.difference(bedTime);
    }
    return wakeTime.difference(bedTime);
  }
  
  /// Hedef uyku süresi (sabit 8 saat standart)
  Duration get targetSleep => const Duration(hours: standardTargetHours);
  
  /// Uyku borcu (negatif ise eksik, pozitif ise fazla)
  Duration get sleepDebt => actualSleep - targetSleep;
  
  /// JSON'a dönüştür
  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'bedTime': bedTime.toIso8601String(),
      'wakeTime': wakeTime.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }
  
  /// JSON'dan oluştur
  factory SleepEntry.fromJson(Map<String, dynamic> json) {
    return SleepEntry(
      date: DateTime.parse(json['date']),
      bedTime: DateTime.parse(json['bedTime']),
      wakeTime: DateTime.parse(json['wakeTime']),
      updatedAt: json['updatedAt'] is String ? DateTime.tryParse(json['updatedAt']) : null,
    );
  }
  
  @override
  String toString() {
    return 'SleepEntry(date: $date, actualSleep: ${actualSleep.inHours}h ${actualSleep.inMinutes % 60}m)';
  }
} 