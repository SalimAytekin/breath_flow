import 'body_models.dart';
import 'session_builder.dart';

/// Gerçek set takibi: hangi set nasıl biter, hangisinde ağırlık yazılır.

/// Yapılan tek bir set: gerçek tekrar (süreli harekette saniye) ve varsa ağırlık.
class SetResult {
  final int amount;
  final double? kg;
  const SetResult(this.amount, {this.kg});

  SetResult copyWith({int? amount, double? kg}) => SetResult(amount ?? this.amount, kg: kg ?? this.kg);

  @override
  bool operator ==(Object other) => other is SetResult && other.amount == amount && other.kg == kg;
  @override
  int get hashCode => Object.hash(amount, kg);
  @override
  String toString() => kg == null ? '$amount' : '$amount@$kg';
}

/// Ağırlık yazılan hareketler: dambıl ya da halter kullananlar.
bool tracksLoad(Exercise e) => e.equipment.contains(Equipment.dumbbell) || e.equipment.contains(Equipment.barbell);

/// Esneklik, eklem ve nefes hareketleri: rehberle kendiliğinden akar.
bool isGuided(Exercise e) =>
    e.isBreathing || const {MovementPattern.mobility, MovementPattern.flexibility, MovementPattern.breathing}.contains(e.pattern);

/// Bu harekette seti KİŞİ bitirir: tempo yalnız yol gösterir, set hedefte
/// kendiliğinden kapanmaz ve gerçek tekrar yazılır. Isınma, soğuma, esneklik ve
/// eklem hareketleri eskisi gibi kendiliğinden akar (elde telefon gerekmez).
bool userEndsSet(BuiltItem it) =>
    it.block == BlockKind.main && it.dosage.type == DosageType.reps && !isGuided(it.exercise);

/// Ağırlık düğmesinin adımı: hafif dambılda yarım kilo, halterde 2,5 kilo.
double loadStep(Exercise e, double kg) => e.equipment.contains(Equipment.barbell) ? 2.5 : (kg < 5 ? 0.5 : 1);

const minLoadKg = 0.5, maxLoadKg = 300.0, maxSetReps = 200;

/// Hareketin ağırlığı: en çok sette kullanılan; eşitse daha ağır olanı.
double? mainLoad(Iterable<SetResult> sets) {
  final count = <double, int>{};
  for (final s in sets) {
    if (s.kg != null) count[s.kg!] = (count[s.kg!] ?? 0) + 1;
  }
  double? best;
  count.forEach((kg, n) {
    if (best == null || n > count[best]! || (n == count[best]! && kg > best!)) best = kg;
  });
  return best;
}
