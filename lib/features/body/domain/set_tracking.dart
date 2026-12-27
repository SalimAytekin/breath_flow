import 'body_models.dart';
import 'session_builder.dart';

/// Gerçek set takibi: hangi set nasıl biter, hangisinde ağırlık yazılır.

/// Tekrarın nereden geldiği: kişinin yazdığı, tempo sayımı, kamera ya da kameranın
/// sayısını kişinin düzeltmesi. [unverified]: kamera açıktı ama hiç tekrar görmedi ve
/// kişi de yazmadı; tekrar bilinmiyor.
enum PerfSource { self, tempo, camera, corrected, unverified }

/// Yapılan tek bir set: gerçek tekrar (süreli harekette saniye) ve varsa ağırlık.
class SetResult {
  final int amount;

  /// Dambılda tek dambılın, halterde bar dahil toplamın kilosu.
  final double? kg;

  /// Kaç dambılla yapıldı (1 ya da 2). null: eski kayıt, bilinmiyor.
  final int? dumbbells;

  /// null: eski kayıt (bilinmiyor) ya da süreli set (süreyi sayaç tutar).
  final PerfSource? source;
  const SetResult(this.amount, {this.kg, this.dumbbells, this.source});

  /// Tekrarı bilinmeyen set: hedef yapılmış sayılmaz, ortalamaya ve rekora girmez.
  bool get verified => source != PerfSource.unverified;

  SetResult copyWith({int? amount, double? kg, int? dumbbells, PerfSource? source}) =>
      SetResult(amount ?? this.amount, kg: kg ?? this.kg, dumbbells: dumbbells ?? this.dumbbells, source: source ?? this.source);

  /// Kişi tekrarı yazdı ya da onayladı. Kameranın saydığını değiştirdiyse düzeltmedir.
  SetResult entered(int amount) =>
      copyWith(amount: amount, source: source == PerfSource.camera || source == PerfSource.corrected ? PerfSource.corrected : PerfSource.self);

  @override
  bool operator ==(Object other) =>
      other is SetResult && other.amount == amount && other.kg == kg && other.dumbbells == dumbbells && other.source == source;
  @override
  int get hashCode => Object.hash(amount, kg, dumbbells, source);
  @override
  String toString() => [verified ? '$amount' : '?', if (kg != null) '@$kg', if (dumbbells != null) '×$dumbbells', if (source != null) '(${source!.name})'].join();
}

/// Ağırlık yazılan hareketler: dambıl ya da halter kullananlar.
bool tracksLoad(Exercise e) => usesDumbbells(e) || usesBarbell(e);
bool usesDumbbells(Exercise e) => e.equipment.contains(Equipment.dumbbell);
bool usesBarbell(Exercise e) => e.equipment.contains(Equipment.barbell);

/// Esneklik, eklem ve nefes hareketleri: rehberle kendiliğinden akar.
bool isGuided(Exercise e) =>
    e.isBreathing || const {MovementPattern.mobility, MovementPattern.flexibility, MovementPattern.breathing}.contains(e.pattern);

/// Bu harekette seti KİŞİ bitirir: tempo yalnız yol gösterir, set hedefte
/// kendiliğinden kapanmaz ve gerçek tekrar yazılır. Isınma, soğuma, esneklik ve
/// eklem hareketleri eskisi gibi kendiliğinden akar (elde telefon gerekmez).
bool userEndsSet(BuiltItem it) =>
    it.block == BlockKind.main && it.dosage.type == DosageType.reps && !isGuided(it.exercise);

/// Ağırlık düğmesinin adımı: hafif dambılda yarım kilo, halterde 2,5 kilo.
double loadStep(Exercise e, double kg) => usesBarbell(e) ? 2.5 : (kg < 5 ? 0.5 : 1);

/// − ve + düğmesi: evdeki dambılları biliyorsak bir önceki ya da bir sonraki dambıl
/// ([owned]), yoksa [loadStep] kadar.
double stepLoad(Exercise e, double kg, int by, [List<double> owned = const []]) {
  final have = usesBarbell(e) ? null : (by > 0 ? nextDumbbell(owned, kg) : prevDumbbell(owned, kg));
  return (have ?? kg + by * loadStep(e, by > 0 ? kg : kg - 0.01)).clamp(minLoadKg, maxLoadKg).toDouble();
}

/// Evdeki bir sonraki / bir önceki dambıl; liste boşsa ya da yoksa null.
double? nextDumbbell(List<double> have, double kg) => have.where((x) => x > kg + 0.01).fold<double?>(null, (m, x) => m == null || x < m ? x : m);
double? prevDumbbell(List<double> have, double kg) => have.where((x) => x < kg - 0.01).fold<double?>(null, (m, x) => m == null || x > m ? x : m);

const minLoadKg = 0.5, maxLoadKg = 300.0, maxSetReps = 200;

/// Hareketin normal çalışma ağırlığı: en çok sette kullanılan; eşitse daha ağır olanı.
/// Her set başka ağırlıkla yapıldıysa ortadaki (iki setse hafifi): tek ağır set denemedir,
/// normal ağırlık olmaz.
double? mainLoad(Iterable<SetResult> sets) {
  final kgs = [for (final s in sets) if (s.kg != null) s.kg!]..sort();
  if (kgs.isEmpty) return null;
  final count = <double, int>{};
  for (final kg in kgs) {
    count[kg] = (count[kg] ?? 0) + 1;
  }
  final most = count.values.reduce((a, b) => b > a ? b : a);
  return most < 2 ? kgs[(kgs.length - 1) ~/ 2] : count.keys.lastWhere((kg) => count[kg] == most);
}

/// Bir set aynı sayıda dambılla mı yapıldı: bilinmeyen (eski) kayıt karşılaştırılır,
/// tek dambılla yapılan iki dambılla yapılanla yarışmaz.
bool sameDumbbells(int? a, int? b) => a == null || b == null || a == b;
