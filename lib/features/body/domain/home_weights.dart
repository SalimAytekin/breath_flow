import 'body_models.dart';
import 'journey_v2/performance.dart';
import 'set_tracking.dart';
import 'start_load.dart';

/// Evdeki ağırlıklar ve hareketin bugünkü ağırlığı. Kişisel plan, hazır program ve
/// kişinin kendi seansı buradan okur: üçünde de aynı hareket aynı ağırlıkla gelir.

double _round(double kg) => (kg * 100).round() / 100;

/// Ayarlanabilir dambıl: en hafif, en ağır ve aradaki adım (tek dambıl, kg).
class DumbbellRange {
  final double from, to, step;
  const DumbbellRange(this.from, this.to, this.step);

  static const initial = DumbbellRange(2.5, 20, 2.5);
  static const steps = <double>[0.5, 1, 1.25, 2, 2.5, 5];

  bool get valid => from >= minLoadKg && to <= maxLoadKg && to >= from && steps.contains(step);

  /// Kurulabilen kilolar; en ağırı adıma denk gelmese de listededir.
  List<double> get loads => [for (var i = 0; from + i * step < to - 0.01 && i < 200; i++) _round(from + i * step), _round(to)];

  DumbbellRange copyWith({double? from, double? to, double? step}) => DumbbellRange(from ?? this.from, to ?? this.to, step ?? this.step);

  List<double> toJson() => [from, to, step];

  static DumbbellRange? fromJson(Object? j) {
    if (j is! List || j.length != 3 || j.any((x) => x is! num)) return null;
    final r = DumbbellRange((j[0] as num).toDouble(), (j[1] as num).toDouble(), (j[2] as num).toDouble());
    return r.valid ? r : null;
  }

  @override
  bool operator ==(Object other) => other is DumbbellRange && other.from == from && other.to == to && other.step == step;
  @override
  int get hashCode => Object.hash(from, to, step);
}

/// Bir hareketin ağırlığı: kilo (biliniyorsa) ve dambılda kaç dambılla yapıldığı.
class WorkingLoad {
  final double? kg;
  final int? dumbbells;

  /// Bu hareketin gerçek sonucu hiç yok: ağırlık seçme rehberi gösterilir.
  final bool first;
  const WorkingLoad({this.kg, this.dumbbells, this.first = false});
}

/// Önizlemede seçilen ağırlık. Hareket yapılınca yerini gerçek kayıt alır.
class PlannedLoad {
  final double kg;
  final int? dumbbells;
  final DateTime at;
  const PlannedLoad(this.kg, {this.dumbbells, required this.at});

  Map<String, dynamic> toJson() => {'kg': kg, if (dumbbells != null) 'db': dumbbells, 'at': at.toIso8601String()};

  static PlannedLoad? fromJson(Object? j) {
    if (j is! Map || j['kg'] is! num || j['at'] is! String) return null;
    final at = DateTime.tryParse(j['at'] as String), kg = (j['kg'] as num).toDouble();
    if (at == null || kg < minLoadKg || kg > maxLoadKg) return null;
    return PlannedLoad(kg, dumbbells: j['db'] == 1 || j['db'] == 2 ? j['db'] as int : null, at: at);
  }

  /// Saklanan en çok seçim; dolunca en eskiler gider.
  static const cap = 40;

  static Map<String, PlannedLoad> trimmed(Map<String, PlannedLoad> m) {
    if (m.length <= cap) return m;
    final keep = m.entries.toList()..sort((a, b) => b.value.at.compareTo(a.value.at));
    return Map.fromEntries(keep.take(cap));
  }
}

/// Kişinin son çalışmadan sonra elle seçtiği ağırlık; her öneriden önce gelir.
PlannedLoad? freshPlan(PlannedLoad? planned, ExerciseLog? last) => planned != null && (last == null || planned.at.isAfter(last.at)) ? planned : null;

/// Hareketin bugünkü ağırlığı: önizlemede seçilen; yoksa set sonundaki cevaplarla bulunan
/// ([start], bkz. [StartLoad.holds]); yoksa motorun önerdiği ([suggested], kişisel planda ve
/// ağırlıklı hazır programda); yoksa geçen seferki; hiç yapılmadıysa ilk setin ihtiyatlı
/// referansı ([startKg]). Bilinmiyorsa kilo uydurulmaz.
///
/// Geçen seferin tekrarı doğrulanmadıysa motor onu hesaba katmamıştır: eski önerisi
/// yerine kişinin en son kullandığı ağırlık gelir.
WorkingLoad workingLoad(Exercise e, {PlannedLoad? planned, ExerciseLog? last, double? suggested, int? owned, StartLoad? start, double? startKg}) {
  if (!tracksLoad(e)) return const WorkingLoad();
  final answer = start != null && start.holds(last) ? start : null;
  final fresh = freshPlan(planned, last);
  final plan = fresh != null && answer != null && answer.at.isAfter(fresh.at) ? null : fresh;
  final lastKg = last?.workKg;
  return WorkingLoad(
    kg: plan?.kg ?? answer?.kg ?? (last != null && last.unverified ? lastKg ?? suggested : suggested ?? lastKg) ?? startKg,
    dumbbells: !usesDumbbells(e) ? null : (plan ?? fresh)?.dumbbells ?? last?.sets.map((s) => s.dumbbells).nonNulls.lastOrNull ?? usualDumbbells(e, owned),
    first: last == null,
  );
}

/// Hareket normalde kaç dambılla yapılır; evde tek dambıl varsa bir.
int usualDumbbells(Exercise e, int? owned) => owned == 1 ? 1 : e.dumbbells;
