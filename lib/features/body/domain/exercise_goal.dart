/// Ortak egzersiz performansı (K-46): bir hareketin bugünkü hedefi, kişinin o harekette
/// yaptığı bütün doğrulanmış çalışmalardan (kişisel plan, hazır program, kendi seansı) çıkar.
///
/// Durum saklanmaz, kayıtlardan her seferinde türetilir: aynı başarı iki kez ilerletmez,
/// programı yeniden başlatan kaldığı yerden sürer. Ağırlıklı harekette ilerleme kuralları
/// kişisel planınkiyle aynıdır ([familyState]); burada yalnız hangi kaydın sayılacağına karar
/// verilir. Diğer hareketlerde programın kendi haftalık basamakları kullanılır ([_Steps]).
library;

import 'dart:math' as math;

import '../../../core/calendar.dart' show daysBetween;
import 'body_models.dart';
import 'home_weights.dart' show PlannedLoad;
import 'journey_v2/capacity.dart';
import 'journey_v2/clinical_rules.dart';
import 'journey_v2/day_types.dart' show Role;
import 'journey_v2/dose.dart';
import 'journey_v2/families.dart' show isWeighted;
import 'journey_v2/performance.dart';
import 'journey_v2/progression.dart';
import 'set_tracking.dart';

/// Tekrar aralığı; [reach]: sıradaki ağırlık için gereken tekrara kadar uzar.
typedef RepRange = (int, int) Function(RepStyle style, int? reach);

/// Ekranda gösterilen tek satırlık tavsiye: metin anahtarı ('ev.load.…') ve sayısı.
typedef MoveTip = ({String key, double? kg, int? reps});

class ExerciseGoal {
  final int target;
  final RepStyle style;

  /// Normal çalışma ağırlığı ve bugün önerilen ağırlık; doğrulanmış çalışma yoksa null.
  final double? workKg, loadKg;
  final LoadAdvice advice;

  /// Daha ağırına geçince başlanacak tekrar; öneriye rağmen normal ağırlığında kalanın hedefi.
  final int low, same;
  const ExerciseGoal({required this.target, required this.low, required this.same, this.style = RepStyle.normal, this.workKg, this.loadKg, this.advice = LoadAdvice.same});

  /// Kişi ağırlığı elle seçtiyse ([plan]) hedef ona uyar: ağırlık ile tekrar birlikte artmaz.
  int targetFor(PlannedLoad? plan) {
    final kg = plan?.kg, work = workKg;
    if (kg == null || work == null) return target;
    if (kg > work + 0.01) return low;
    return advice == LoadAdvice.lighter && kg < work - 0.01 ? target : same;
  }

  Dosage dosage(Exercise e, PlannedLoad? plan) =>
      Dose(sets: 1, lo: low, hi: same, target: targetFor(plan), timed: e.dosage.type == DosageType.time, rest: 0, style: style).dosageOf(e);

  /// Hazır programdaki hareketin hedefi. Hiç yapılmadıysa programın ilk hafta dozudur;
  /// esneme, eklem ve nefes hareketlerinde ve tek seanslık programlarda hep öyle kalır.
  static ExerciseGoal forProgram(Program p, Exercise e, Iterable<ExerciseLog> log, {List<double> dumbbells = const [], required DateTime now}) {
    final base = e.dosage.amount;
    if (!p.isPlan || isGuided(e)) return ExerciseGoal(target: base, low: base, same: base);
    if (!isWeighted(e) || e.dosage.type != DosageType.reps) return _Steps.of(e, p.weekFactors).goal(_days(e, log), now);
    return _replayed(e, log, start: e.dosage.amount, goal: p.goals.firstOrNull, dumbbells: dumbbells).goal(now);
  }

  /// Tek seanslık antrenmandaki (K-52) hareketin hedefi: ağırlıklıda hazır programdakiyle aynı
  /// kural, diğerlerinde hazır programların haftalık basamakları. Esneme ve eklem hareketi
  /// kartın dozunda kalır.
  static ExerciseGoal forSession(Exercise e, Iterable<ExerciseLog> log, {Goal? goal, List<double> dumbbells = const [], required DateTime now}) {
    final base = e.dosage.amount;
    if (isGuided(e)) return ExerciseGoal(target: base, low: base, same: base);
    if (!isWeighted(e) || e.dosage.type != DosageType.reps) return _Steps.of(e, _sessionWeeks).goal(_days(e, log), now);
    return _replayed(e, log, start: base, goal: goal, dumbbells: dumbbells).goal(now);
  }

  /// Hazır programlardaki en uzun haftalık artış.
  static const _sessionWeeks = [1.0, 1.1, 1.2, 1.25, 1.3, 1.35];

  /// [forSession]'ın ağırlıksız harekette çıktığı en yüksek hedef.
  static int sessionTop(Exercise e) => _Steps.of(e, _sessionWeeks).rungs.last;

  /// Kendi seansındaki hareket için isteğe bağlı tek öneri: ağırlık ya da tekrar, ikisi birden
  /// değil (K-49). [reps] kişinin yazdığı tekrar, [kg] seçili ağırlık; ikisi de değiştirilmez.
  /// Doğrulanmış çalışma yoksa, ağrı beklemesindeyse ya da kişi zaten fazlasını seçtiyse null.
  static MoveTip? tip(Exercise e, Iterable<ExerciseLog> log, {required int reps, double? kg, Goal? goal, List<double> dumbbells = const [], required DateTime now}) {
    const still = {MovementPattern.balance, MovementPattern.cardio};
    if (e.dosage.type != DosageType.reps || isGuided(e) || e.highImpact || still.contains(e.pattern)) return null;
    final r = _replayed(e, log, start: reps, goal: goal, dumbbells: dumbbells);
    if (r.seen.isEmpty) return null;
    final g = r.goal(now);
    if (isWeighted(e)) {
      final work = g.workKg, next = g.loadKg;
      if (kg == null || work == null || next == null) return null;
      final up = g.advice == LoadAdvice.heavier;
      if (up || g.advice == LoadAdvice.lighter) {
        if (up ? kg > work + 0.01 : kg < work - 0.01) return null;
        final known = up ? next > kg + 0.01 : next < kg - 0.01;
        return known ? (key: 'tipKg', kg: next, reps: null) : (key: g.advice.name, kg: null, reps: null);
      }
      if ((kg - work).abs() > 0.01) return null;
    }
    return g.style == RepStyle.normal && g.target > reps ? (key: 'tipReps', kg: null, reps: g.target) : null;
  }

  static _Replay _replayed(Exercise e, Iterable<ExerciseLog> log, {required int start, Goal? goal, required List<double> dumbbells}) {
    final ctx = DoseContext(goal: goal ?? Goal.buildMuscle, phaseIndex: 0, cap: const Capacity(Tier.c1, 1)), days = _days(e, log);
    final r = _Replay(e, (style, reach) {
      final d = doseFor(e, Role.primary, ctx, style: style, reach: reach);
      return (d.lo, d.hi);
    }, dumbbells, start: start, count: _dumbbellsOf(days));
    days.forEach(r.add);
    return r;
  }

  /// Hesaba katılan en çok çalışma günü.
  static const _maxDays = 40;

  /// Hareketin çalışma günleri, eskiden yeniye: aynı gün yapılan aynı hareket tek çalışmadır.
  static List<List<ExerciseLog>> _days(Exercise e, Iterable<ExerciseLog> log) {
    final mine = [for (final l in log) if (l.exerciseId == e.id && !l.skipped && (l.discomfort || l.setsDone > 0)) l]..sort((a, b) => a.at.compareTo(b.at));
    final days = <List<ExerciseLog>>[];
    for (final l in mine) {
      days.isNotEmpty && daysBetween(days.last.last.at, l.at) == 0 ? days.last.add(l) : days.add([l]);
    }
    return days.length > _maxDays ? days.sublist(days.length - _maxDays) : days;
  }
}

/// Kişisel plandaki hareketin durumu, başka akışlardaki (hazır program, kendi seansı)
/// karşılaştırılabilir çalışmalarla birlikte (K-48). Planın kendi kayıtları olduğu gibi
/// kalır; [elsewhere] kayıtları planın o günkü hedefine göre değerlendirilip araya eklenir.
/// Eklenecek kayıt yoksa null: planın kendi durumu geçerlidir.
FamilyState? sharedState(
  Exercise e, {
  required Iterable<ExerciseLog> plan,
  required Iterable<ExerciseLog> elsewhere,
  required int start,
  required RepRange range,
  required Headroom Function(double? load, bool noHeavier) room,
  required bool current,
  List<double> dumbbells = const [],
  required DateTime now,
}) {
  if (isGuided(e) || !elsewhere.any((l) => !l.discomfort && _fair(l))) return null;
  final days = ExerciseGoal._days(e, [...plan, for (final l in elsewhere) if (!l.discomfort) l]);
  final r = _Replay(e, range, dumbbells,
      start: start, count: _dumbbellsOf(days), room: room, pains: [for (final l in elsewhere) if (l.discomfort) l.at], inPlan: true);
  days.forEach(r.add);
  // Planın yeni getirdiği hareket uzun süredir yapılmadıysa planın kendi başlangıcı geçerlidir.
  return r.joined && (current || !r._away(now)) ? r.state : null;
}

int? _dumbbellsOf(List<List<ExerciseLog>> days) => days.expand((d) => d).expand((l) => l.sets).map((s) => s.dumbbells).nonNulls.lastOrNull;

/// Kayıt, hedefi değiştirebilecek kadar tam ve güvenilir mi: yarım kalan, tek setlik, düşük
/// enerjili, doğrulanmamış ve kaynağı bilinmeyen (eski) çalışma ne ilerletir ne geriletir.
/// Süreli sette süreyi sayaç tutar.
bool _fair(ExerciseLog l) =>
    l.sets.length >= 2 && l.setsDone >= l.setsPlanned && !l.lowEnergy && l.sets.every((s) => s.verified && (l.timed || s.source != null));

/// Vücut ağırlığı, core, bant, kardiyo, denge ve taşıma: hedef basamak basamak artar.
///
/// Basamaklar programın kendi haftalık artışlarıdır; sıradakine takvimle değil, eldeki hedef
/// tamamlanınca ve haftada en çok bir kez geçilir (kaçan haftalar sonradan toplanmaz). Haftanın
/// seans günleri kayabildiği için iki basamağın arası en az [everyDays] gündür.
/// Dengede iki başarılı çalışma gerekir; sınır kişisel plandaki denge dozudur. Yalnız süre ya da tekrar artar; set, dinlenme, tempo
/// ve ağırlık aynı kalır.
class _Steps {
  final Exercise e;
  final List<int> rungs;
  final int base, needed, everyDays;
  _Steps._(this.e, this.rungs, {this.needed = 1, this.everyDays = 5}) : base = e.dosage.amount;

  factory _Steps.of(Exercise e, List<double> weeks) {
    final base = e.dosage.amount;
    if (e.pattern == MovementPattern.balance) {
      const ctx = DoseContext(goal: Goal.balance, phaseIndex: 0, cap: Capacity(Tier.c1, 1));
      final d = doseFor(e, Role.skill, ctx), step = ProgressRule.of(e).step;
      return _Steps._(e, [for (var v = d.lo; v <= d.hi; v += step) v], needed: 2, everyDays: 0);
    }
    // İlk ikisi: ağır gelen harekette inilen basamaklar.
    return _Steps._(e, {for (final f in [0.8, 0.9, ...weeks]) math.max(1, (base * f).round())}.toList()..sort());
  }

  late int cur = base;

  /// [cur] hedefine geçilmeden önceki hedef: ağırlığını artıranın süresi artmaz.
  late int held = base;
  double? work;
  DateTime? since, lastAt, pain;
  int wins = 0, fails = 0;
  int? least;
  bool wasHard = false, wasLighter = false;

  void _reset([int? to]) {
    if (to != null) cur = held = math.min(cur, to);
    wins = fails = 0;
    least = null;
    since = null;
    wasHard = wasLighter = false;
  }

  ExerciseGoal goal(List<List<ExerciseLog>> days, DateTime now) {
    for (final d in days) {
      _open(d.first.at);
      _add(d);
      lastAt = d.last.at;
    }
    _open(now);
    return ExerciseGoal(target: cur, low: held, same: cur, workKg: work, loadKg: work);
  }

  /// [at] gününün hedefi: uzun aradan sonra başa dönülür, hak edilen basamak açılır.
  void _open(DateTime at) {
    if (lastAt != null && daysBetween(lastAt!, at) >= ClinicalRules.gapMedium) return _reset(base);
    if (wins < needed || (since != null && daysBetween(since!, at) < everyDays)) return;
    final next = rungs.where((v) => v > cur).firstOrNull ?? cur;
    held = cur;
    cur = math.max(next, math.min(least ?? 0, rungs.last));
    wins = 0;
    least = null;
    since = null;
  }

  void _add(List<ExerciseLog> day) {
    if (day.any((l) => l.discomfort)) {
      pain = day.last.at;
      return _reset(base);
    }
    final mine = [for (final l in day) if (_fair(l) && l.style == RepStyle.normal && l.timed == (e.dosage.type == DosageType.time)) l]..sort((a, b) => b.done.compareTo(a.done));
    final l = mine.firstOrNull;
    if (l == null) return;
    final kg = l.workKg;
    if (kg != null) {
      // Daha hafif gün ilkinde sayılmaz; tekrarlanırsa normal ağırlık olur.
      final lighter = work != null && kg < work! - 0.01;
      if (lighter && !wasLighter) {
        wasLighter = true;
        return;
      }
      // Ağırlık değiştiyse o çalışma yalnız yeni ağırlığı oturtur, süreyi artırmaz.
      final changed = work != null && (kg - work!).abs() > 0.01;
      work = kg;
      wasLighter = false;
      if (changed) return _reset();
    }
    since ??= l.at;
    if (l.done >= cur) {
      fails = 0;
      // Ağrıdan sonra bekleme bitmeden yapılan çalışma artış hakkı kazandırmaz.
      if (pain != null && painHolds(pain!, l.at)) return;
      // "Zordu" diyen aynı hedefi bir kez daha yapar; yine tamamlarsa ilerler.
      final hard = l.effort == ItemEffort.hard && l.done <= cur + 1;
      if (hard && !wasHard) {
        wasHard = true;
        return;
      }
      wasHard = false;
      wins++;
      least = math.min(least ?? l.done, l.done);
      // Hedeften fazlasını yapan yaptığı sayıdan sürer; dengede iki çalışma beklenir.
      if (needed == 1) cur = math.max(cur, math.min(l.done, rungs.last));
      held = cur;
      return;
    }
    // Kendi yazdığı daha küçük hedefi tamamladı: başarısızlık değildir.
    if (l.done >= l.target) return;
    wins = 0;
    least = null;
    wasHard = false;
    fails++;
    if (l.effort == ItemEffort.hard || fails >= 2) {
      cur = held = rungs.where((v) => v < cur).lastOrNull ?? cur;
      fails = 0;
      since = null;
    }
  }
}

/// Bir kaydın hesaba etkisi: motorun göreceği kayıt ([log]); yoksa neden bekletildiği.
typedef _Verdict = ({ExerciseLog? log, bool held, bool lighter});

const _Verdict _neutral = (log: null, held: false, lighter: false);

/// Günler sırayla işlenir: her çalışma, o gün verilecek hedefe göre değerlendirilir. Başka
/// akışın kendi hedefi (haftalık artış, kişinin yazdığı tekrar) hedefi değiştirmez.
class _Replay {
  final Exercise e;
  final RepRange range;
  final List<double> dumbbells;

  /// Karşılaştırılan dambıl sayısı: en son kullanılan.
  final int? count;

  /// Kişisel planda: hareketin önündeki seçenekleri plan bilir, planın kendi kayıtları
  /// değerlendirilmeden geçer, uzun arayı plan yönetir ([sharedState]).
  final bool inPlan;
  final Headroom Function(double? load, bool noHeavier)? room;

  /// Kayıt olarak eklenmeyen ağrılar: yalnız artışı bekletir.
  final List<DateTime> pains;
  _Replay(this.e, this.range, this.dumbbells, {required this.start, required this.count, this.room, this.pains = const [], this.inPlan = false});

  /// Başka akıştan en az bir çalışma hesaba katıldı.
  bool joined = false;

  /// [familyState]'in gördüğü kayıtlar; uzun aradan sonra boşalır ve [work] ağırlığında
  /// [start] tekrardan yeniden başlanır.
  List<ExerciseLog> seen = [];
  int start;
  double? work;
  RepStyle style = RepStyle.normal;

  DateTime? lastAt;

  /// Son çalışma daha hafifti; son çalışma hedefi tamamladı ama "zordu" dendi.
  bool wasLighter = false, wasHard = false;

  String get _family => e.family ?? e.id;
  int get _low => range(RepStyle.normal, null).$1;
  Headroom _room(double? load, bool noHeavier) => room?.call(load, noHeavier) ?? loadRoom(e, load, noHeavier, dumbbells, _low);
  FamilyState get state => familyState(_family, seen, {e.id: e}, (_, s, reach) => range(s, reach), (_, load, none) => _room(load, none), (_) => pains);
  bool _heavier(double a, double b) => a > b + 0.01;

  void add(List<ExerciseLog> day) {
    final at = day.first.at;
    final g = goal(at);
    if (_away(at) && !inPlan) {
      start = g.target;
      style = g.style;
      work = g.workKg;
      seen = [];
      wasLighter = wasHard = false;
    }
    lastAt = day.last.at;
    final own = [for (final l in day) if (inPlan && !l.offPlan) l];
    if (own.isNotEmpty) {
      seen.addAll(own);
      wasLighter = wasHard = false;
      return;
    }
    final pain = day.where((l) => l.discomfort).lastOrNull;
    if (pain != null) {
      seen.add(_log(pain.at, sets: const [], target: g.target, done: 0, kg: g.workKg, style: g.style, pain: true));
      wasLighter = wasHard = false;
      return;
    }
    final all = [for (final l in day) _judge(l, g)];
    final counted = [for (final v in all) if (v.log != null) v]
      ..sort((a, b) => a.log!.loadKg != b.log!.loadKg ? b.log!.loadKg!.compareTo(a.log!.loadKg!) : b.log!.done.compareTo(a.log!.done));
    joined = joined || all.any((v) => v != _neutral);
    if (counted.isNotEmpty) {
      seen.add(counted.first.log!);
      wasHard = counted.first.held;
      wasLighter = false;
    } else if (all.any((v) => v.held)) {
      wasHard = true;
      wasLighter = false;
    } else if (all.any((v) => v.lighter)) {
      wasLighter = true;
    }
  }

  /// 14 gün yapılmayan hareket aralığın altından sürer.
  bool _away(DateTime at) => lastAt != null && daysBetween(lastAt!, at) >= ClinicalRules.gapMedium;

  ExerciseGoal goal(DateTime at) {
    final normalLo = _low;
    if (seen.isEmpty) {
      final (lo, hi) = range(style, null);
      final t = _away(at) ? lo : start.clamp(lo, hi);
      return ExerciseGoal(target: t, low: normalLo, same: t, style: style, workKg: work, loadKg: work);
    }
    final st = state, kg = st.lastLoad;
    final (lo, _) = range(st.style, null);
    if (kg == null && !_away(at) && !st.discomfort && !isWeighted(e)) {
      return ExerciseGoal(target: st.nextTarget!, low: normalLo, same: st.nextTarget!, style: st.style);
    }
    if (_away(at) || kg == null || st.discomfort) {
      return ExerciseGoal(target: lo, low: normalLo, same: lo, style: st.style, workKg: kg, loadKg: kg);
    }
    if (st.loadAdvice == LoadAdvice.heavier) {
      final top = range(RepStyle.normal, _room(kg, st.noHeavier).reach).$2;
      final next = suggestedLoad(e, st, dumbbells) ?? kg;
      // Hangi ağırlığa geçileceği bilinmiyorsa "bir üst ağırlığı dene" denir, tekrar düşürülmez.
      return ExerciseGoal(target: _heavier(next, kg) ? normalLo : top, low: normalLo, same: top, style: st.style, workKg: kg, loadKg: next, advice: LoadAdvice.heavier);
    }
    if (st.loadAdvice == LoadAdvice.lighter) {
      final less = lighterLoad(e, st, dumbbells);
      // Hafifi yoksa ağırlık kalır, tekrar aralığın altına iner; evdekiler bilinmiyorsa kişi seçer.
      final open = less == null && usesDumbbells(e) && dumbbells.isEmpty && !st.noLighter;
      final (a, b) = range(RepStyle.normal, null);
      return ExerciseGoal(target: less == null ? lo : (a + b) ~/ 2, low: normalLo, same: lo, style: st.style, workKg: kg, loadKg: less ?? kg, advice: less != null || open ? LoadAdvice.lighter : LoadAdvice.same);
    }
    return ExerciseGoal(target: st.nextTarget!, low: normalLo, same: st.nextTarget!, style: st.style, workKg: kg, loadKg: kg);
  }

  /// Güvenilir olmayan ([_fair]), ağırlığı yazılmamış ya da farklı biçimde / dambıl sayısıyla
  /// yapılan çalışma ne ilerletir ne geriletir.
  _Verdict _judge(ExerciseLog l, ExerciseGoal g) {
    final first = seen.isEmpty && work == null;
    if (!_fair(l) || l.timed != (e.dosage.type == DosageType.time) || (l.style != g.style && !first)) return _neutral;
    if (!isWeighted(e)) return _verdict(l, g, first: first, done: l.done, goal: first && l.style != g.style ? l.target : g.target, sets: l.sets);
    if (!l.sets.every((s) => s.kg != null && sameDumbbells(s.dumbbells, count))) return _neutral;

    List<SetResult> at(double kg) => [for (final s in l.sets) if ((s.kg! - kg).abs() <= 0.01) s];
    final main = mainLoad(l.sets)!, was = g.workKg;
    // Normal ağırlık olabilen en ağırı: en az iki sette aralığın altına ulaşılan.
    final loads = l.sets.map((s) => s.kg!).toSet().toList()..sort((a, b) => b.compareTo(a));
    final solid = loads.where((kg) => l.sets.where((s) => s.kg! >= kg - 0.01 && s.amount >= g.low).length >= 2).firstOrNull;

    double kg;
    List<SetResult> sets;
    var raised = false;
    if (was == null) {
      kg = solid ?? main;
      sets = at(kg);
    } else if (solid != null && _heavier(solid, was)) {
      (kg, sets, raised) = (solid, at(solid), true);
    } else if (_heavier(main, was)) {
      // Önerilen ağırlık denendi ama ağır geldi: yine de o ağırlıktan sürer. Kişinin kendi
      // denemesi normal ağırlığı değiştirmez.
      if (g.advice != LoadAdvice.heavier || at(main).length < 2) return _neutral;
      (kg, sets, raised) = (main, at(main), true);
    } else if (_heavier(was, main)) {
      // Kendi seçtiği hafif gün ilkinde ağırlığı düşürmez; önerildiyse ya da tekrarlanırsa düşürür.
      if (at(main).length < 2) return _neutral;
      if (g.advice != LoadAdvice.lighter && !wasLighter) return (log: null, held: false, lighter: true);
      (kg, sets) = (main, at(main));
    } else {
      (kg, sets) = (was, at(was));
      if (sets.length < 2 || l.sets.any((s) => _heavier(was, s.kg!))) return _neutral;
    }
    if (sets.length < 2) sets = [for (final s in l.sets) if (s.kg! >= kg - 0.01) s];

    final goal = first && l.style != g.style
        ? l.target
        : raised && g.advice == LoadAdvice.heavier
        ? g.low
        : was != null && (kg - was).abs() <= 0.01
        // Önerilen ağırlığa geçmeyen, kendisine verilen tekrarı tamamladıysa başarılıdır.
        ? (g.advice == LoadAdvice.heavier ? l.target.clamp(g.low, g.same) : g.same)
        : g.target;
    return _verdict(l, g, first: first, done: ExerciseLog.averageOf(sets), goal: goal, raised: raised, kg: kg, sets: [for (final s in sets) SetResult(s.amount, kg: kg, dumbbells: s.dumbbells, source: s.source)]);
  }

  _Verdict _verdict(ExerciseLog l, ExerciseGoal g, {required bool first, required int done, required int goal, required List<SetResult> sets, bool raised = false, double? kg}) {
    final met = done >= goal;
    // Kendi yazdığı daha az tekrarı tamamladı: başarısızlık değildir, hedefi de geçirmez.
    if (!met && !raised && !first && done >= l.target) return _neutral;
    // Hedefi yapıp "zordu" diyen aynı hedefi bir kez daha yapar; yine tamamlarsa ilerler.
    // Kamera seti hedefte kapattığı için ilerleme hedefi aşmaya bağlı değildir.
    final tight = l.effort == ItemEffort.hard && met && done <= goal + 1, repeats = tight && !wasHard;
    if (repeats && !raised) return (log: null, held: true, lighter: false);
    return (
      log: _log(
        l.at,
        sets: sets,
        // Süreli sette yapılan süre kaydın kendi hedefidir: ulaşılan süreden sürer.
        target: met && l.timed && !repeats ? done : (met || raised || l.target > goal ? goal : l.target),
        done: repeats ? goal - 1 : done,
        kg: kg,
        style: l.style,
        // Programda "Nasıl geçti?" bütün seansadır: "kolaydı" tek hareketi ayrıca artırmaz.
        effort: tight || (l.offPlan && l.effort == ItemEffort.easy) ? ItemEffort.right : l.effort,
      ),
      held: repeats,
      lighter: false,
    );
  }

  ExerciseLog _log(DateTime at, {required List<SetResult> sets, required int target, required int done, double? kg, required RepStyle style, ItemEffort? effort, bool pain = false}) => ExerciseLog(
        exerciseId: e.id,
        family: _family,
        at: at,
        index: 0,
        setsPlanned: sets.length,
        setsDone: sets.length,
        target: target,
        done: done,
        timed: e.dosage.type == DosageType.time,
        loadKg: kg,
        sets: sets,
        style: style,
        effort: effort,
        discomfort: pain,
      );
}
