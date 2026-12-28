/// Bugün sekmesindeki kısa molaların sırası: günün saatine ve kişinin
/// durumuna göre. Saf mantık; ekran yalnızca sonucu çizer.
class QuickBreakPick {
  final List<String> ids;

  /// Bölüm başlığının altındaki kısa gerekçe (`ev.today.*`).
  final String reasonKey;
  const QuickBreakPick(this.ids, this.reasonKey);
}

abstract final class QuickBreaks {
  static const all = [
    'desk_break',
    'neck_shoulder_break',
    'low_back_hips_break',
    'breath_break',
    'morning_opener',
    'hip_opener',
    'evening_unwind',
  ];
  static const max = 5;

  /// Bugün'ün dört molası (K-53): saat sırası aynıdır. [deskDone]: masa başı molası bugün
  /// yapıldıysa listeden çıkar; aynı bölgeye ikinci öneri olarak boyun ve omuz molası gelmez (K-56).
  static const four = ['morning_opener', 'desk_break', 'low_back_hips_break', 'evening_unwind'];

  static QuickBreakPick pickFour({
    required int hour,
    bool posture = false,
    bool trainedToday = false,
    bool restDay = false,
    bool deskDone = false,
  }) {
    final base = _ordered(hour: hour, restDay: restDay, trainedToday: trainedToday);
    final day = hour >= 5 && hour < 17;
    final ids = [
      // Antrenmandan sonra esneme önce; akşam gevşemesi gündüz önerilmez.
      if (trainedToday) day ? 'low_back_hips_break' : 'evening_unwind' else if (posture && hour >= 5 && hour < 21) 'desk_break',
      for (final id in base.ids)
        if (four.contains(id) && !(day && id == 'evening_unwind')) id,
    ];
    return QuickBreakPick([for (final id in {...ids}) if (id != 'desk_break' || !deskDone) id], base.reasonKey);
  }

  /// Masa başı ile boyun ve omuz aynı bölgeye çalışır: ikisinden önde olan kalır (K-56).
  static QuickBreakPick pick({required int hour, bool posture = false, bool trainedToday = false, bool restDay = false}) {
    final all = _ordered(hour: hour, posture: posture, trainedToday: trainedToday, restDay: restDay);
    const neck = {'desk_break', 'neck_shoulder_break'};
    final first = all.ids.where(neck.contains).firstOrNull;
    return QuickBreakPick([for (final id in all.ids) if (!neck.contains(id) || id == first) id], all.reasonKey);
  }

  static QuickBreakPick _ordered({required int hour, bool posture = false, bool trainedToday = false, bool restDay = false}) {
    final (List<String> order, String reason) = switch (hour) {
      >= 5 && < 10 => (['morning_opener', 'low_back_hips_break', 'neck_shoulder_break', 'desk_break', 'breath_break'], 'ev.today.quickMorning'),
      >= 10 && < 17 => (['desk_break', 'neck_shoulder_break', 'low_back_hips_break', 'breath_break', 'hip_opener'], 'ev.today.quickWork'),
      >= 17 && < 21 => (['low_back_hips_break', 'hip_opener', 'evening_unwind', 'neck_shoulder_break', 'breath_break'], 'ev.today.quickEvening'),
      _ => (['breath_break', 'evening_unwind', 'neck_shoulder_break', 'low_back_hips_break', 'hip_opener'], 'ev.today.quickNight'),
    };
    var ids = List.of(order);
    var why = reason;
    final night = hour < 5 || hour >= 21;
    if (trainedToday) {
      // Seanstan sonra esneme öne gelir.
      ids = ['hip_opener', 'evening_unwind', ...ids.where((i) => i != 'hip_opener' && i != 'evening_unwind')];
      why = 'ev.today.quickAfter';
    } else if (posture && !night) {
      ids = ['neck_shoulder_break', ...ids.where((i) => i != 'neck_shoulder_break')];
    }
    if (restDay && !trainedToday && !night) why = 'ev.today.quickRest';
    return QuickBreakPick(ids.take(max).toList(), why);
  }
}
