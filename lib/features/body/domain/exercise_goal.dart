/// Ortak egzersiz performansı (K-46): bir hareketin bugünkü hedefi, kişinin o harekette
/// yaptığı bütün doğrulanmış çalışmalardan (kişisel plan, hazır program, kendi seansı) çıkar.
///
/// Durum saklanmaz, kayıtlardan her seferinde türetilir: aynı başarı iki kez ilerletmez,
/// programı yeniden başlatan kaldığı yerden sürer. İlerleme kuralları kişisel planınkiyle
/// aynıdır ([familyState]); burada yalnız hangi kaydın sayılacağına karar verilir.
library;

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
      Dose(sets: 1, lo: low, hi: same, target: targetFor(plan), timed: false, rest: 0, style: style).dosageOf(e);

  /// Hazır programdaki ağırlıklı ve tekrarlı hareketin hedefi; diğerlerinde null (haftalık
  /// artış sürer). Hiç yapılmadıysa programın ilk hafta tekrarından başlanır.
  static ExerciseGoal? forProgram(Program p, Exercise e, Iterable<ExerciseLog> log, {List<double> dumbbells = const [], required DateTime now}) {
    if (!isWeighted(e) || e.dosage.type != DosageType.reps) return null;
    final ctx = DoseContext(goal: p.goals.firstOrNull ?? Goal.buildMuscle, phaseIndex: 0, cap: const Capacity(Tier.c1, 1));
    return of(e, log, start: e.dosage.amount, dumbbells: dumbbells, now: now, range: (style, reach) {
      final d = doseFor(e, Role.primary, ctx, style: style, reach: reach);
      return (d.lo, d.hi);
    });
  }

  /// Hesaba katılan en çok çalışma günü.
  static const _maxDays = 40;

  static ExerciseGoal of(Exercise e, Iterable<ExerciseLog> log, {required int start, required RepRange range, List<double> dumbbells = const [], required DateTime now}) {
    final mine = [for (final l in log) if (l.exerciseId == e.id && !l.skipped && (l.discomfort || l.setsDone > 0)) l]..sort((a, b) => a.at.compareTo(b.at));
    // Aynı gün yapılan aynı hareket tek çalışmadır.
    final days = <List<ExerciseLog>>[];
    for (final l in mine) {
      days.isNotEmpty && daysBetween(days.last.last.at, l.at) == 0 ? days.last.add(l) : days.add([l]);
    }
    final r = _Replay(e, range, dumbbells, start: start, count: mine.expand((l) => l.sets).map((s) => s.dumbbells).nonNulls.lastOrNull);
    for (final d in days.skip(days.length > _maxDays ? days.length - _maxDays : 0)) {
      r.add(d);
    }
    return r.goal(now);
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
  _Replay(this.e, this.range, this.dumbbells, {required this.start, required this.count});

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
  bool _heavier(double a, double b) => a > b + 0.01;

  void add(List<ExerciseLog> day) {
    final at = day.first.at;
    final g = goal(at);
    if (_away(at)) {
      start = g.target;
      style = g.style;
      work = g.workKg;
      seen = [];
      wasLighter = wasHard = false;
    }
    lastAt = day.last.at;
    final pain = day.where((l) => l.discomfort).lastOrNull;
    if (pain != null) {
      seen.add(_log(pain.at, sets: const [], target: g.target, done: 0, kg: g.workKg, style: g.style, pain: true));
      wasLighter = wasHard = false;
      return;
    }
    final all = [for (final l in day) _judge(l, g)];
    final counted = [for (final v in all) if (v.log != null) v]
      ..sort((a, b) => a.log!.loadKg != b.log!.loadKg ? b.log!.loadKg!.compareTo(a.log!.loadKg!) : b.log!.done.compareTo(a.log!.done));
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
    final (normalLo, _) = range(RepStyle.normal, null);
    if (seen.isEmpty) {
      final (lo, hi) = range(style, null);
      final t = _away(at) ? lo : start.clamp(lo, hi);
      return ExerciseGoal(target: t, low: normalLo, same: t, style: style, workKg: work, loadKg: work);
    }
    final st = familyState(_family, seen, {e.id: e}, (_, s, reach) => range(s, reach), (_, load, none) => loadRoom(e, load, none, dumbbells, normalLo));
    final kg = st.lastLoad;
    final (lo, _) = range(st.style, null);
    if (_away(at) || kg == null || st.discomfort) {
      return ExerciseGoal(target: lo, low: normalLo, same: lo, style: st.style, workKg: kg, loadKg: kg);
    }
    if (st.loadAdvice == LoadAdvice.heavier) {
      final top = range(RepStyle.normal, loadRoom(e, kg, st.noHeavier, dumbbells, normalLo).reach).$2;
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

  /// Yarım kalan, tek setlik, doğrulanmamış, düşük enerjili, kaynağı bilinmeyen (eski),
  /// ağırlığı yazılmamış ya da farklı biçimde / dambıl sayısıyla yapılan çalışma ne ilerletir
  /// ne geriletir.
  _Verdict _judge(ExerciseLog l, ExerciseGoal g) {
    final first = seen.isEmpty && work == null;
    final fair =
        l.sets.length >= 2 &&
        l.setsDone >= l.setsPlanned &&
        !l.lowEnergy &&
        !l.timed &&
        (l.style == g.style || first) &&
        l.sets.every((s) => s.verified && s.kg != null && s.source != null && sameDumbbells(s.dumbbells, count));
    if (!fair) return _neutral;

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
    final done = ExerciseLog.averageOf(sets), met = done >= goal;
    // Kendi yazdığı daha az tekrarı tamamladı: başarısızlık değildir, hedefi de geçirmez.
    if (!met && !raised && !first && done >= l.target) return _neutral;
    // Hedefi yapıp "zordu" diyen aynı hedefi bir kez daha yapar; yine tamamlarsa ilerler.
    // Kamera seti hedefte kapattığı için ilerleme hedefi aşmaya bağlı değildir.
    final tight = l.effort == ItemEffort.hard && met && done <= goal + 1, repeats = tight && !wasHard;
    if (repeats && !raised) return (log: null, held: true, lighter: false);
    return (
      log: _log(
        l.at,
        sets: [for (final s in sets) SetResult(s.amount, kg: kg, dumbbells: s.dumbbells, source: s.source)],
        target: met || raised || l.target > goal ? goal : l.target,
        done: repeats ? goal - 1 : done,
        kg: kg,
        style: l.style,
        effort: tight ? ItemEffort.right : l.effort,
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
        loadKg: kg,
        sets: sets,
        style: style,
        effort: effort,
        discomfort: pain,
      );
}
