/// Aile bazlı ilerleme/gerileme (plan §4.8, §4.11; K-25–K-27, K-33).
///
/// Durum saklanmaz; hareket kayıtlarından her seferinde türetilir (deterministik).
/// İlerleme çoklu ölçüte bağlıdır: iki "kolay" tek başına asla seviye atlatmaz.
/// Eşikler hareket türüne göre farklıdır (izolasyon, vücut ağırlığı, yüklü, denge…).
library;

import '../body_models.dart';
import 'clinical_rules.dart';
import 'families.dart';
import 'performance.dart';

enum LoadAdvice { none, same, heavier, lighter }

/// Hareket türüne göre ilerleme kuralı.
class ProgressRule {
  final int minExposures;

  /// Bir başarılı maruziyetten sonra hedefe eklenen tekrar/saniye.
  final int step;
  const ProgressRule(this.minExposures, this.step);

  static ProgressRule of(Exercise e) {
    final timed = e.dosage.type == DosageType.time;
    if (e.highImpact) return ProgressRule(ClinicalRules.minExposuresPlyo, timed ? 5 : 1);
    if (e.pattern == MovementPattern.balance) return ProgressRule(ClinicalRules.minExposuresBalance, timed ? 5 : 1);
    if (e.pattern == MovementPattern.cardio) return ProgressRule(ClinicalRules.minExposuresBodyweight, timed ? 0 : 1);
    if (isWeighted(e)) return const ProgressRule(ClinicalRules.minExposuresLoaded, 1);
    if (e.pattern == MovementPattern.accessory) return ProgressRule(ClinicalRules.minExposuresIsolation, timed ? 5 : 2);
    if (e.pattern == MovementPattern.mobility || e.pattern == MovementPattern.flexibility) {
      return const ProgressRule(ClinicalRules.minExposuresIsolation, 0);
    }
    return ProgressRule(ClinicalRules.minExposuresBodyweight, timed ? 5 : 2);
  }
}

class FamilyState {
  final String family;

  /// En son yapılan hareket (yoksa henüz başlanmadı).
  final String? currentId;
  final int exposures;
  final int? nextTarget;
  final double? lastLoad;
  final LoadAdvice loadAdvice;

  /// Aralığın tepesinde, çoklu ölçüt sağlandı: yük ya da bir sonraki basamak.
  final bool ready;

  /// Gerileme: hedef alt sınıra, gerekirse bir basamak aşağı.
  final bool regress;

  /// Rahatsızlık bildirildi: bir basamak aşağıdan (K-27).
  final bool discomfort;

  const FamilyState(this.family,
      {this.currentId, this.exposures = 0, this.nextTarget, this.lastLoad, this.loadAdvice = LoadAdvice.none, this.ready = false, this.regress = false, this.discomfort = false});

  static FamilyState fresh(String f) => FamilyState(f);
}

bool _success(ExerciseLog l) => l.fullyDone && l.effort != ItemEffort.hard && !l.discomfort;
bool _fail(ExerciseLog l) => l.completion < 0.8 || l.effort == ItemEffort.hard;

/// [logs] eskiden yeniye. [rangeOf] hareketin bugünkü tekrar/süre aralığı.
FamilyState familyState(String family, List<ExerciseLog> logs, Map<String, Exercise> ex, (int, int) Function(Exercise) rangeOf) {
  final rel = [for (final l in logs) if (l.family == family && !l.skipped && !l.lowEnergy && ex[l.exerciseId] != null) l];
  if (rel.isEmpty) return FamilyState.fresh(family);
  final last = rel.last;
  final cur = ex[last.exerciseId]!;
  final at = <ExerciseLog>[];
  for (var i = rel.length - 1; i >= 0 && rel[i].exerciseId == cur.id; i--) {
    at.insert(0, rel[i]);
  }
  final rule = ProgressRule.of(cur);
  final (lo, hi) = rangeOf(cur);
  final recent = at.length > 3 ? at.sublist(at.length - 3) : at;
  final lastTwo = at.length >= 2 ? at.sublist(at.length - 2) : const <ExerciseLog>[];
  final discomfort = last.discomfort;
  final regress = discomfort || (lastTwo.length == 2 && lastTwo.every(_fail));
  int next;
  if (regress) {
    next = lo;
  } else if (_success(last)) {
    next = (last.target + rule.step).clamp(lo, hi);
  } else if (_fail(last)) {
    next = (last.target - (last.effort == ItemEffort.hard ? rule.step : 0)).clamp(lo, hi);
  } else {
    next = last.target.clamp(lo, hi);
  }
  final ready = !regress &&
      at.length >= rule.minExposures &&
      _success(last) &&
      recent.where(_success).length >= 2 &&
      last.target >= hi;
  final weighted = isWeighted(cur);
  final advice = !weighted
      ? LoadAdvice.none
      : (regress ? LoadAdvice.lighter : (ready ? LoadAdvice.heavier : LoadAdvice.same));
  return FamilyState(family,
      currentId: cur.id,
      exposures: at.length,
      nextTarget: ready && weighted ? lo : next,
      lastLoad: last.loadKg,
      loadAdvice: advice,
      ready: ready,
      regress: regress,
      discomfort: discomfort);
}

/// Son [days] günde rahatsızlık bildirilen aileler ve sayıları.
Map<String, int> recentDiscomfort(List<ExerciseLog> logs, DateTime now, {int days = ClinicalRules.discomfortPauseDays}) {
  final out = <String, int>{};
  for (final l in logs) {
    if (!l.discomfort || l.family == null) continue;
    if (now.difference(l.at).inDays > days) continue;
    out[l.family!] = (out[l.family!] ?? 0) + 1;
  }
  return out;
}

/// Önerilen yük: son kullanılan ağırlık ve tavsiyeye göre (K-33).
/// Envanter bilinmediği için yeni bir kg uydurulmaz: "bir üst ağırlığı dene" denir;
/// halterde güvenli küçük artış (+2,5 kg, ≤%10) önerilir.
double? suggestedLoad(Exercise e, FamilyState s) {
  final last = s.lastLoad;
  if (last == null) return null;
  if (s.loadAdvice == LoadAdvice.heavier && e.equipment.contains(Equipment.barbell)) {
    const inc = ClinicalRules.barbellIncrementKg;
    // +2,5 kg yalnızca son yükün %10'unu aşmıyorsa (≥25 kg); hafifte aynı yük, tekrar artar.
    return inc <= last * ClinicalRules.maxLoadIncreaseShare ? last + inc : last;
  }
  return last;
}
