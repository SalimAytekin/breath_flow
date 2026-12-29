/// Aile bazlı ilerleme/gerileme (plan §4.8, §4.11; K-25–K-27, K-33).
///
/// Durum saklanmaz; hareket kayıtlarından her seferinde türetilir (deterministik).
/// İlerleme çoklu ölçüte bağlıdır: iki "kolay" tek başına asla seviye atlatmaz.
/// Eşikler hareket türüne göre farklıdır (izolasyon, vücut ağırlığı, yüklü, denge…).
library;

import 'dart:math' as math;

import '../../../../core/calendar.dart' show daysBetween;
import '../body_models.dart';
import '../set_tracking.dart' show mainLoad, nextDumbbell, prevDumbbell;
import 'clinical_rules.dart';
import 'dose.dart' show jumpCeilingOf, repCeilingOf;
import 'families.dart';
import 'performance.dart';

export '../set_tracking.dart' show nextDumbbell, prevDumbbell;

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

  /// Ağırlık artışını kazandıran tekrar: ne kadar artacağı bundan hesaplanır ([suggestedLoad]).
  final int? earned;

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
      this.noLighter = false,
      this.earned});

  static FamilyState fresh(String f) => FamilyState(f);
}

/// Setlerin hepsini yapan "zordu" dese de başarısız sayılmaz: güçlendiren çalışma zaten
/// zor olur (K-57, K-59).
bool _fail(ExerciseLog l) => l.completion < 0.8 || (l.effort == ItemEffort.hard && !l.fullyDone);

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

/// Ağırlıklı hareketin önü (K-33, K-40): evdeki sıradaki ağırlık ve ondan önce gereken tekrar.
/// [lo]: yeni ağırlıkta başlanacak tekrar. Kişisel plan ve hazır program aynı hesabı kullanır.
Headroom loadRoom(Exercise e, double? load, bool noHeavier, List<double> dumbbells, int lo, {bool conservative = false}) {
  final barbell = !e.equipment.contains(Equipment.dumbbell);
  const inc = ClinicalRules.barbellIncrementKg;
  // Halter: öneriye rağmen hep aynı ağırlıkta kalanın tekrarı uzar (K-33); ağırlığı
  // artırınca hareketin kendi aralığına dönülür. Hafif barda +2,5 kg büyük bir adımdır:
  // gereken tekrar dambıldaki gibi hesaplanır (K-57).
  if (barbell && (noHeavier || load == null || inc <= load * ClinicalRules.maxLoadIncreaseShare)) {
    return Headroom(reach: noHeavier && !conservative ? repCeilingOf(e) : null, heavier: !noHeavier);
  }
  if (load == null) return const Headroom();
  if (barbell) return conservative ? const Headroom(heavier: false) : Headroom(reach: math.min(repsForJump(e, load, load + inc, lo), jumpCeilingOf(e)));
  final next = noHeavier ? null : dumbbells.isEmpty ? load + ClinicalRules.usualDumbbellStep : nextDumbbell(dumbbells, load);
  if (conservative) return Headroom(heavier: next != null);
  final need = next == null ? null : repsForJump(e, load, next, lo);
  if (need != null && need <= jumpCeilingOf(e)) return Headroom(reach: need);
  // Uygun ağırlık yok ya da sıçrama çok büyük: önce tekrar, sonra tempo (K-40).
  return Headroom(reach: repCeilingOf(e), styles: true, heavier: next != null);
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

/// Tek ağır set denemedir (bütün akışlarda): normal ağırlığı değiştirmez, tekrarı ortalamayı
/// düşürmez; hareket kalan setlerden değerlendirilir. Geriye tek set kalırsa null: karar çıkmaz.
ExerciseLog? _withoutTry(ExerciseLog l) {
  final kg = mainLoad(l.sets);
  if (kg == null || l.discomfort) return l;
  final heavy = [for (final s in l.sets) if (s.kg != null && s.kg! > kg + 0.01) s];
  final single = heavy.isNotEmpty && heavy.map((s) => s.kg).toSet().length == heavy.length;
  if (!single || heavy.every((s) => s.amount >= l.target)) return l.loadKg == kg ? l : l.copyWith(loadKg: kg);
  final rest = [for (final s in l.sets) if (!heavy.contains(s)) s];
  if (rest.length < 2) return null;
  return l.copyWith(
    sets: rest,
    done: l.timed ? l.done : ExerciseLog.averageOf(rest),
    setsPlanned: math.max(1, l.setsPlanned - heavy.length),
    setsDone: math.max(0, l.setsDone - heavy.length),
    loadKg: kg,
  );
}

/// [at] günü, [pain] gününde bildirilen ağrının bekleme süresi içinde mi (K-46).
bool painHolds(DateTime pain, DateTime at) => !pain.isAfter(at) && daysBetween(pain, at) < ClinicalRules.discomfortPauseDays;

/// Ailenin durumu, kayıtlar baştan oynatılarak bulunur. [logs] eskiden yeniye.
///
/// Kişinin hedefi yalnız kendi performansıyla değişir: hafif hafta, süreye
/// sığmayan gün ya da kısa bir ara hedefi geriye almaz, kaldığı yerden sürer.
/// Tekrarı doğrulanmamış set içeren kayıt da hedefi değiştirmez.
/// [rangeOf] hareketin bugünkü tekrar/süre aralığı, [roomOf] önündeki seçenekler.
///
/// Ağrıdan sonra hedef ve ağırlık [ClinicalRules.discomfortPauseDays] gün artmaz; sonra da
/// artış için yeni, ağrısız ve başarılı bir çalışma gerekir (K-46). [painOf]: aynı harekette
/// başka akışta (hazır program, kendi seansı) bildirilen ağrılar.
FamilyState familyState(String family, List<ExerciseLog> logs, Map<String, Exercise> ex,
    (int, int) Function(Exercise e, RepStyle style, int? reach) rangeOf,
    [Headroom Function(Exercise e, double? load, bool noHeavier)? roomOf,
    Iterable<DateTime> Function(String exerciseId)? painOf]) {
  final rel = [
    for (final l in logs)
      if (l.family == family && !l.skipped && !l.lowEnergy && (!l.unverified || l.discomfort) && ex[l.exerciseId] != null)
        if (_withoutTry(l) case final x?) x
  ];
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
  int? earned; // artışı kazandıran tekrar
  bool noHeavier() => ignored >= ClinicalRules.ignoredLoadOffers;
  var eased = false, noLighter = false;
  // Hedefi tamamlayıp "zordu" diyen aynı hedefi bir kez daha yapar; yine tamamlarsa bu
  // çalışma da başarıdır ve ilerler (K-59; hazır programlarla aynı kural).
  var wasHard = false;
  final won = List.filled(at.length, false);
  // Kondisyon ve sıçramada bir sonraki basamak çoğunlukla daha sert iner: "zordu" diyen
  // hareketi değiştirmeden sürdürür, basamağı "zordu" demediği çalışmalar açar.
  final impact = cur.highImpact || cur.pattern == MovementPattern.cardio;
  bool counts(int i) => won[i] && !(impact && at[i].effort == ItemEffort.hard);
  final elsewhere = [...?painOf?.call(cur.id)];
  final pains = [for (final l in logs) if (l.discomfort && l.exerciseId == cur.id) l.at, ...elsewhere];
  // Son çalışmadan önceki hal: ardından başka akışta ağrı bildirildiyse kazandığı artış geri alınır.
  var before = (goal, style, since);
  void undo(int i) {
    final from = at[i].at, to = i + 1 < at.length ? at[i + 1].at : null;
    if (!elsewhere.any((p) => p.isAfter(from) && (to == null || !p.isAfter(to)))) return;
    if (offered || style != before.$2 || goal > before.$1) (goal, style, since) = before;
    offered = ready = false;
  }

  for (var i = 0; i < at.length; i++) {
    final l = at[i];
    if (i > 0) undo(i - 1);
    before = (goal, style, since);
    if (l.style != style) {
      style = l.style;
      goal = l.target;
      since = 0;
      wasHard = false;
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
    // Hafif haftanın daha küçük hedefi ve yeni bir ağırlığın ilk günü ikinci kez sayılmaz.
    final hard = l.effort == ItemEffort.hard, done = l.fullyDone && !l.discomfort, full = l.target >= goal;
    final held = hard && done && !(wasHard && full && !(was != null && raised));
    if (!held || full) wasHard = held;
    won[i] = done && !held;
    ready = false;
    final hold = pains.any((p) => painHolds(p, l.at));
    // Kendi isteğiyle daha ağırını alanın tekrarı düşer; bu başarısızlık değildir:
    // yeni ağırlıkta yaptığı sayıdan sürer (K-33).
    if (_choseHeavier(at, i)) {
      goal = l.done.clamp(lo, hi);
      regress = false;
      continue;
    }
    // Ağırlık artmadıysa kazanılan hak kaybolmaz: öneri sürer. Hep aynı ağırlıkta
    // kalanın daha ağırı yok sayılır; tekrar ve tempo ile ilerler.
    if (offered && !raised && l.fullyDone) {
      if (hold) continue;
      if (room.heavier) {
        ready = true;
        continue;
      }
      goal = rangeOf(cur, style, null).$2;
      offered = false;
      continue;
    }
    offered = false;
    // Hepsini yapanın hedefi "zordu" dese de inmez. Eksik kalıp "zordu" diyenin hedefi bir
    // çentik iner; kilosu yazılı çalışmada ancak iki kez üst üste eksik kalınca (K-57). Daha
    // kolay harekete ya da daha hafif ağırlığa hedef en alttayken iki kez eksik kalınca geçilir.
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
    } else if (won[i] || l.exceeded) {
      if (hold) continue;
      // Hedeften fazla yapan yaptığı sayıdan sürer; "kolaydı" artışı iki katına çıkarır.
      // Fazlasını yapıp "zordu" diyenin hedefi ilkinde yaptığının bir çentik altıdır.
      final reached = l.exceeded ? l.done - (held ? rule.step : 0) : l.target;
      final step = held ? 0 : rule.step * (l.effort == ItemEffort.easy ? 2 : 1);
      if (l.target >= goal || reached > goal) goal = l.exceeded ? _max(l.target + step, reached) : l.target + step;
      goal = goal.clamp(lo, hi);
      final from = i - 2 < i - since + 1 ? i - since + 1 : i - 2;
      ready = counts(i) && since >= rule.minExposures && [for (var j = from; j <= i; j++) if (counts(j)) j].length >= 2 && reached >= hi;
      if (ready && room.styles && cur.dosage.secondsPerRep < ClinicalRules.holdTempo && style != RepStyle.pause && canSlow(cur)) {
        style = RepStyle.values[style.index + 1];
        goal = rangeOf(cur, style, null).$1;
        since = 0;
        ready = false;
      } else if (ready && weighted && room.heavier) {
        goal = lo;
        offered = true;
        earned = reached;
      }
    } else {
      // Hafif günde hedefin altında çalışılmıştır; çentik kişinin kendi hedefinden iner.
      if ((hard && !l.fullyDone && (l.loadKg == null || again)) || (again && l.done >= l.target)) goal -= rule.step;
      if (again && l.done < goal) goal = l.done;
      goal = goal.clamp(lo, hi);
    }
  }
  undo(at.length - 1);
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
      noLighter: noLighter,
      earned: earned);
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

/// Önerilen yük: son kullanılan ağırlık ve tavsiyeye göre (K-33). [dumbbells] evdeki
/// dambıllar; bilinmiyorsa yeni bir kg uydurulmaz: "bir üst ağırlığı dene" denir.
double? suggestedLoad(Exercise e, FamilyState s, [List<double> dumbbells = const []]) {
  final last = s.lastLoad;
  if (last == null) return null;
  return switch (s.loadAdvice) {
    LoadAdvice.heavier => raisedLoad(e, last, dumbbells, lo: s.nextTarget, reps: s.earned) ?? last,
    LoadAdvice.lighter => lighterLoad(e, s, dumbbells) ?? last,
    _ => last,
  };
}

/// Artışta geçilecek ağırlık: evdeki bir sonraki dambıl, halterde +2,5 kg. Adımlar küçükse
/// orada takılmaz (K-57): [reps] tekrar yapan kişinin [lo] tekrar yapabileceği (Epley), en
/// çok %10 fazlası olan en ağırına geçilir. Sıradaki ağırlık yoksa null.
double? raisedLoad(Exercise e, double kg, List<double> dumbbells, {int? lo, int? reps}) {
  const inc = ClinicalRules.barbellIncrementKg;
  final most = kg * (1 + ClinicalRules.maxLoadIncreaseShare) + 0.001;
  final barbell = e.equipment.contains(Equipment.barbell);
  final up = barbell ? [for (var x = kg + inc; x <= most || x == kg + inc; x += inc) x] : ([for (final x in dumbbells) if (x > kg + 0.01) x]..sort());
  if (up.isEmpty || lo == null || reps == null) return up.firstOrNull;
  return up.lastWhere((x) => x <= most && repsForJump(e, kg, x, lo) <= reps, orElse: () => up.first);
}

/// Bir hafif ağırlık: evdeki bir önceki dambıl; halterde −2,5 kg. Yoksa ya da
/// bilinmiyorsa null.
double? lighterLoad(Exercise e, FamilyState s, [List<double> dumbbells = const []]) =>
    s.lastLoad == null ? null : lighterThan(e, s.lastLoad!, dumbbells);

double? lighterThan(Exercise e, double kg, [List<double> dumbbells = const []]) {
  if (!e.equipment.contains(Equipment.barbell)) return prevDumbbell(dumbbells, kg);
  const inc = ClinicalRules.barbellIncrementKg;
  return kg > 4 * inc ? kg - inc : null;
}
