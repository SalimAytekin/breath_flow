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

  /// Hareketin bugünkü biçimi (K-40): normal, yavaş iniş, beklemeli.
  final RepStyle style;
  final double? lastLoad;
  final LoadAdvice loadAdvice;

  /// Aralığın tepesinde, çoklu ölçüt sağlandı: yük ya da bir sonraki basamak.
  final bool ready;

  /// Gerileme: hedef alt sınıra, gerekirse bir basamak aşağı.
  final bool regress;

  /// Rahatsızlık bildirildi: bir basamak aşağıdan (K-27).
  final bool discomfort;

  /// Daha ağır dambıl yok ya da önerilse de hiç kullanılmadı.
  final bool noHeavier;

  /// Hafifi önerildi ama ağırlık inmedi ve yine ağır geldi.
  final bool noLighter;

  const FamilyState(this.family,
      {this.currentId,
      this.exposures = 0,
      this.nextTarget,
      this.style = RepStyle.normal,
      this.lastLoad,
      this.loadAdvice = LoadAdvice.none,
      this.ready = false,
      this.regress = false,
      this.discomfort = false,
      this.noHeavier = false,
      this.noLighter = false});

  static FamilyState fresh(String f) => FamilyState(f);
}

bool _success(ExerciseLog l) => l.fullyDone && l.effort != ItemEffort.hard && !l.discomfort;

/// Hedefinden fazlasını yapan "zor" dese de başarısız sayılmaz.
bool _fail(ExerciseLog l) => l.completion < 0.8 || (l.effort == ItemEffort.hard && !l.exceeded);

bool _choseHeavier(List<ExerciseLog> at, int i) {
  final l = at[i];
  final kg = l.loadKg, was = i > 0 ? at[i - 1].loadKg : null;
  return kg != null && was != null && kg > was + 0.01 && !l.fullyDone && !l.discomfort && l.done > 0 && l.setsDone >= l.setsPlanned;
}

/// Hareketin önünde ne var (motor bilir: merdiven, güvenlik, ekipman).
class Headroom {
  /// Sonraki adımdan önce çıkılacak tekrar; null: hareketin kendi aralığı yeter.
  final int? reach;

  /// Tekrar yetmiyor (daha zor basamak yok ya da sıradaki ağırlık çok uzak):
  /// önce yavaş iniş, sonra bekleme gelir (K-40).
  final bool styles;

  /// Evde daha ağır dambıl var (ya da bilinmiyor).
  final bool heavier;
  const Headroom({this.reach, this.styles = false, this.heavier = true});
}

/// [kg] ile kaç tekrar yapan kişi [next] ile [lo] tekrar yapabilir (Epley).
int repsForJump(Exercise e, double kg, double next, int lo) {
  final body = switch (e.pattern) {
    MovementPattern.squat || MovementPattern.lunge => ClinicalRules.bodyShareSquat,
    MovementPattern.hinge => ClinicalRules.bodyShareHinge,
    _ => e.family == 'calf_raise' ? ClinicalRules.bodyShareSquat : 0.0,
  };
  const k = ClinicalRules.epley;
  return (k * ((1 + lo / k) * (next + body) / (kg + body) - 1)).ceil();
}

/// Ailenin durumu, kayıtlar baştan oynatılarak bulunur. [logs] eskiden yeniye.
///
/// Kişinin hedefi yalnız kendi performansıyla değişir: hafif hafta, süreye
/// sığmayan gün ya da kısa bir ara hedefi geriye almaz, kaldığı yerden sürer.
/// [rangeOf] hareketin bugünkü tekrar/süre aralığı, [roomOf] önündeki seçenekler.
FamilyState familyState(String family, List<ExerciseLog> logs, Map<String, Exercise> ex,
    (int, int) Function(Exercise e, RepStyle style, int? reach) rangeOf,
    [Headroom Function(Exercise e, double? load, bool noHeavier)? roomOf]) {
  final rel = [for (final l in logs) if (l.family == family && !l.skipped && !l.lowEnergy && ex[l.exerciseId] != null) l];
  if (rel.isEmpty) return FamilyState.fresh(family);
  final last = rel.last;
  final cur = ex[last.exerciseId]!;
  final at = <ExerciseLog>[];
  for (var i = rel.length - 1; i >= 0 && rel[i].exerciseId == cur.id; i--) {
    at.insert(0, rel[i]);
  }
  final rule = ProgressRule.of(cur);
  final weighted = isWeighted(cur);

  var style = at.first.style;
  var goal = at.first.target;
  var since = 0; // bu biçimde kaç kez yapıldı
  var ready = false, regress = false;
  // Daha ağırı önerildi ama aynı ağırlıkla yapılan seanslar (hafif hafta da olabilir).
  var offered = false, ignored = 0;
  bool noHeavier() => ignored >= ClinicalRules.ignoredLoadOffers;
  var eased = false, noLighter = false;
  for (var i = 0; i < at.length; i++) {
    final l = at[i];
    if (l.style != style) {
      style = l.style;
      goal = l.target;
      since = 0;
    }
    since++;
    final was = i > 0 ? at[i - 1].loadKg : null;
    final raised = l.loadKg == null || was == null || l.loadKg! > was + 0.01;
    if (raised) ignored = 0;
    final lowered = l.loadKg != null && was != null && l.loadKg! < was - 0.01;
    if (lowered) eased = noLighter = false;
    if (offered && !raised) ignored++;
    final room = roomOf?.call(cur, l.loadKg, noHeavier()) ?? const Headroom();
    final (lo, hi) = rangeOf(cur, style, room.reach);
    // Uzun aradan sonra (K-29) düşen hedef yeni başlangıçtır; diğer hafif günler değildir.
    final back = i > 0 && l.at.difference(at[i - 1].at).inDays >= ClinicalRules.gapMedium;
    if (l.target > goal || back) goal = l.target;
    ready = false;
    // Kendi isteğiyle daha ağırını alanın tekrarı düşer; bu başarısızlık değildir:
    // yeni ağırlıkta yaptığı sayıdan sürer (K-33).
    if (_choseHeavier(at, i)) {
      goal = l.done.clamp(lo, hi);
      regress = false;
      continue;
    }
    // Ağırlık artmadıysa kazanılan hak kaybolmaz: öneri sürer. Hep aynı ağırlıkta
    // kalanın daha ağırı yok sayılır; tekrar ve tempo ile ilerler.
    if (offered && !raised && (_success(l) || l.exceeded)) {
      if (room.heavier) {
        ready = true;
        continue;
      }
      goal = rangeOf(cur, style, null).$2;
      offered = false;
      continue;
    }
    offered = false;
    // "Zordu" hedefi bir çentik indirir. Daha kolay harekete ya da daha hafif ağırlığa
    // ancak hedef en alttayken iki kez üst üste ağır gelirse geçilir.
    final hard = l.effort == ItemEffort.hard;
    final again = i > 0 && !lowered && _fail(l) && _fail(at[i - 1]) && !_choseHeavier(at, i - 1);
    regress = l.discomfort || (again && (rule.step == 0 || goal <= lo || (l.done < l.target && l.done < lo)));
    if (regress) {
      // Yavaş ya da beklemeli hâli ağır geldiyse önceki biçime dönülür, hareket değişmez.
      if (!l.discomfort && style != RepStyle.normal) {
        style = RepStyle.values[style.index - 1];
        goal = rangeOf(cur, style, null).$2;
        since = 0;
        regress = false;
      } else {
        if (l.discomfort) style = RepStyle.normal;
        noLighter = eased;
        eased = true;
        goal = lo;
      }
    } else if (_success(l) || l.exceeded) {
      // Hedeften fazla yapan yaptığı sayıdan sürer; "kolaydı" artışı iki katına çıkarır.
      // Fazlasını yapıp "zordu" diyenin hedefi yaptığının bir çentik altıdır.
      final reached = l.exceeded ? l.done - (hard ? rule.step : 0) : l.target;
      final step = hard ? 0 : rule.step * (l.effort == ItemEffort.easy ? 2 : 1);
      if (l.target >= goal || reached > goal) goal = l.exceeded ? _max(l.target + step, reached) : l.target + step;
      goal = goal.clamp(lo, hi);
      final from = i - 2 < i - since + 1 ? i - since + 1 : i - 2;
      ready = _success(l) && since >= rule.minExposures && at.sublist(from, i + 1).where(_success).length >= 2 && reached >= hi;
      if (ready && room.styles && cur.dosage.secondsPerRep < ClinicalRules.holdTempo && style != RepStyle.pause && canSlow(cur)) {
        style = RepStyle.values[style.index + 1];
        goal = rangeOf(cur, style, null).$1;
        since = 0;
        ready = false;
      } else if (ready && weighted && room.heavier) {
        goal = lo;
        offered = true;
      }
    } else {
      // Hafif günde hedefin altında çalışılmıştır; çentik kişinin kendi hedefinden iner.
      if (hard || (again && l.done >= l.target)) goal -= rule.step;
      if (again && l.done < goal) goal = l.done;
      goal = goal.clamp(lo, hi);
    }
  }
  final room = roomOf?.call(cur, last.loadKg, noHeavier()) ?? const Headroom();
  final advice = !weighted
      ? LoadAdvice.none
      : (regress ? LoadAdvice.lighter : (ready && room.heavier ? LoadAdvice.heavier : LoadAdvice.same));
  return FamilyState(family,
      currentId: cur.id,
      exposures: at.length,
      nextTarget: goal,
      style: ready && weighted && room.heavier ? RepStyle.normal : style,
      lastLoad: last.loadKg,
      loadAdvice: advice,
      ready: ready,
      regress: regress,
      discomfort: last.discomfort,
      noHeavier: noHeavier(),
      noLighter: noLighter);
}

int _max(int a, int b) => a > b ? a : b;

/// Yavaş iniş ve bekleme anlamlı mı: iniş ya da bırakış fazı olan kuvvet hareketi.
bool canSlow(Exercise e) =>
    !e.highImpact &&
    e.dosage.type == DosageType.reps &&
    const {
      MovementPattern.squat,
      MovementPattern.hinge,
      MovementPattern.lunge,
      MovementPattern.pushH,
      MovementPattern.pushV,
      MovementPattern.pullH,
      MovementPattern.accessory,
    }.contains(e.pattern);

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

/// Evdeki bir sonraki / bir önceki dambıl; liste boşsa ya da yoksa null.
double? nextDumbbell(List<double> have, double kg) => have.where((x) => x > kg + 0.01).fold<double?>(null, (m, x) => m == null || x < m ? x : m);
double? prevDumbbell(List<double> have, double kg) => have.where((x) => x < kg - 0.01).fold<double?>(null, (m, x) => m == null || x > m ? x : m);

/// Önerilen yük: son kullanılan ağırlık ve tavsiyeye göre (K-33). [dumbbells] evdeki
/// dambıllar; bilinmiyorsa yeni bir kg uydurulmaz: "bir üst ağırlığı dene" denir.
/// Halterde güvenli küçük artış (+2,5 kg, ≤%10) önerilir.
double? suggestedLoad(Exercise e, FamilyState s, [List<double> dumbbells = const []]) {
  final last = s.lastLoad;
  if (last == null) return null;
  final barbell = e.equipment.contains(Equipment.barbell);
  if (s.loadAdvice == LoadAdvice.heavier) {
    if (!barbell) return nextDumbbell(dumbbells, last) ?? last;
    const inc = ClinicalRules.barbellIncrementKg;
    // +2,5 kg yalnızca son yükün %10'unu aşmıyorsa (≥25 kg); hafifte aynı yük, tekrar artar.
    return inc <= last * ClinicalRules.maxLoadIncreaseShare ? last + inc : last;
  }
  if (s.loadAdvice == LoadAdvice.lighter) return lighterLoad(e, s, dumbbells) ?? last;
  return last;
}

/// Bir hafif ağırlık: evdeki bir önceki dambıl; halterde −2,5 kg. Yoksa ya da
/// bilinmiyorsa null.
double? lighterLoad(Exercise e, FamilyState s, [List<double> dumbbells = const []]) {
  final last = s.lastLoad;
  if (last == null) return null;
  if (!e.equipment.contains(Equipment.barbell)) return prevDumbbell(dumbbells, last);
  const inc = ClinicalRules.barbellIncrementKg;
  return last > 4 * inc ? last - inc : null;
}
