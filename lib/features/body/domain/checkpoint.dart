/// Kontrol noktası testleri (docs/journey/JOURNEY_PROPOSAL.md §4).
///
/// Başlangıçta (0. hafta) ve her 4 haftada bir kısa, evde güvenle yapılabilen
/// vücut ağırlığı testleri. Saf Dart; arayüz ve kayıt bilmez.
/// Kilo burada tutulmaz: kilo yalnızca cihazdaki profilde (BodyProfile) kalır.
library;

import 'body_models.dart';

/// Testin nasıl ölçüldüğü.
enum CheckKind {
  /// Süreli tekrar (ör. 30 sn otur-kalk): sayaç biter, tekrar sayısı girilir.
  timedReps,

  /// Form bozulana kadar en çok tekrar.
  maxReps,

  /// Kronometre: tutabildiği saniye.
  hold,

  /// Kendi bildirimi, küçük bir ölçek (ör. 1–10 zorlanma).
  scale,
}

enum CheckTest { sitToStand, pushUp, plank, singleLegStand, march, ytw, sitReach }

class CheckSpec {
  final CheckTest test;
  final CheckKind kind;

  /// Süreli testlerde süre, tutmada üst sınır (sn).
  final int seconds;
  final int min;
  final int max;
  final bool higherIsBetter;
  const CheckSpec(this.test, this.kind, {this.seconds = 0, this.min = 0, required this.max, this.higherIsBetter = true});
}

const checkSpecs = <CheckTest, CheckSpec>{
  // CDC STEADI 30 sn sandalyeden kalkma
  CheckTest.sitToStand: CheckSpec(CheckTest.sitToStand, CheckKind.timedReps, seconds: 30, max: 40),
  // Varyasyon deneyime göre: duvar / diz / tam şınav
  CheckTest.pushUp: CheckSpec(CheckTest.pushUp, CheckKind.maxReps, max: 60),
  CheckTest.plank: CheckSpec(CheckTest.plank, CheckKind.hold, seconds: 120, max: 120),
  CheckTest.singleLegStand: CheckSpec(CheckTest.singleLegStand, CheckKind.hold, seconds: 60, max: 60),
  // 1 dk yerinde koşu, ardından zorlanma 1–10 (düşük daha iyi)
  CheckTest.march: CheckSpec(CheckTest.march, CheckKind.scale, seconds: 60, min: 1, max: 10, higherIsBetter: false),
  CheckTest.ytw: CheckSpec(CheckTest.ytw, CheckKind.maxReps, max: 30),
  // Otur-uzan, kendi bildirimi: 0 diz, 1 kaval kemiği, 2 ayak bileği, 3 parmak ucu ve ötesi
  CheckTest.sitReach: CheckSpec(CheckTest.sitReach, CheckKind.scale, min: 0, max: 3),
};

/// Şınav varyasyonu: deneyime göre seçilir ve kayda yazılır; farklı
/// varyasyonlar birbiriyle karşılaştırılmaz.
enum PushUpVariant { wall, knee, full }

PushUpVariant pushUpVariantFor(Experience e) => switch (e) {
  Experience.newcomer => PushUpVariant.wall,
  Experience.returning => PushUpVariant.knee,
  Experience.regular => PushUpVariant.full,
};

/// Ana hedefe göre testler (en çok 3, toplam ~5 dk).
List<CheckTest> testsFor(Goal primary) => switch (primary) {
  Goal.loseWeight => const [CheckTest.sitToStand, CheckTest.march],
  Goal.buildMuscle => const [CheckTest.pushUp, CheckTest.sitToStand, CheckTest.plank],
  Goal.posture => const [CheckTest.plank, CheckTest.ytw],
  Goal.flexibility => const [CheckTest.sitReach, CheckTest.sitToStand],
  Goal.conditioning => const [CheckTest.march, CheckTest.sitToStand],
  Goal.balance => const [CheckTest.singleLegStand, CheckTest.sitToStand],
};

T? _byName<T extends Enum>(List<T> values, String? name) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}

/// Bir kontrol noktasının sonuçları. Atlanan test kayıtta yer almaz.
class CheckpointResult {
  final DateTime at;

  /// Yolculuk haftası (0 = başlangıç).
  final int week;
  final Map<CheckTest, int> values;
  final PushUpVariant? pushUpVariant;

  const CheckpointResult({required this.at, required this.week, required this.values, this.pushUpVariant});

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'week': week,
        'values': {for (final e in values.entries) e.key.name: e.value},
        if (pushUpVariant != null) 'pushUp': pushUpVariant!.name,
      };

  static CheckpointResult? fromJson(Map<String, dynamic> j) {
    final at = j['at'] is String ? DateTime.tryParse(j['at'] as String) : null;
    if (at == null) return null;
    final raw = j['values'];
    final values = <CheckTest, int>{};
    if (raw is Map) {
      raw.forEach((k, v) {
        final t = _byName(CheckTest.values, '$k');
        if (t != null && v is num) {
          final s = checkSpecs[t]!;
          values[t] = v.toInt().clamp(s.min, s.max);
        }
      });
    }
    return CheckpointResult(
      at: at,
      week: (j['week'] as num?)?.toInt() ?? 0,
      values: values,
      pushUpVariant: _byName(PushUpVariant.values, j['pushUp'] as String?),
    );
  }
}

/// İki ölçüm arasındaki fark. [percent] iyileşme yönünde pozitiftir.
class CheckDelta {
  final CheckTest test;
  final int from;
  final int to;
  const CheckDelta(this.test, this.from, this.to);

  bool get higherIsBetter => checkSpecs[test]!.higherIsBetter;
  int get change => higherIsBetter ? to - from : from - to;
  bool get improved => change > 0;

  /// Yüzde iyileşme; başlangıç 0 ise hesaplanmaz.
  int? get percent => from == 0 ? null : (change * 100 / from).round();
}

class Checkpoints {
  Checkpoints._();

  /// En eski sonuç (başlangıç testi). [results] en yeni önce ya da sırasız olabilir.
  static CheckpointResult? baseline(List<CheckpointResult> results) =>
      results.isEmpty ? null : (results.toList()..sort((a, b) => a.at.compareTo(b.at))).first;

  static CheckpointResult? latest(List<CheckpointResult> results) =>
      results.isEmpty ? null : (results.toList()..sort((a, b) => b.at.compareTo(a.at))).first;

  /// [week] için kayıtlı sonuç var mı (yolculuk başlangıcından sonra)?
  static CheckpointResult? forWeek(List<CheckpointResult> results, int week, {DateTime? since}) {
    for (final r in results) {
      if (r.week == week && (since == null || !r.at.isBefore(since))) return r;
    }
    return null;
  }

  /// Ortak testlerde fark. Şınavda varyasyon değiştiyse karşılaştırılmaz.
  static List<CheckDelta> compare(CheckpointResult from, CheckpointResult to) => [
        for (final t in CheckTest.values)
          if (from.values.containsKey(t) && to.values.containsKey(t) && (t != CheckTest.pushUp || from.pushUpVariant == to.pushUpVariant))
            CheckDelta(t, from.values[t]!, to.values[t]!),
      ];

  /// Bir testin zaman içindeki değerleri (eskiden yeniye). Şınavda yalnızca
  /// son kullanılan varyasyon (farklı varyasyonlar karşılaştırılmaz).
  static List<(DateTime, int)> series(List<CheckpointResult> results, CheckTest test) {
    final variant = test == CheckTest.pushUp ? latest([for (final r in results) if (r.values.containsKey(test)) r])?.pushUpVariant : null;
    final out = [
      for (final r in results)
        if (r.values.containsKey(test) && (test != CheckTest.pushUp || r.pushUpVariant == variant)) (r.at, r.values[test]!),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    return out;
  }
}
