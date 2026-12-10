/// Hedef Yolculuğu seansı: hazır şablon yerine hareket kalıbı yuvaları
/// (docs/journey/JOURNEY_PROPOSAL.md bölüm 5–7).
///
/// Her gün odağının yuva listesi vardır. Her yuva, fazın seviyesine uyan ve
/// kullanıcının ekipman/tercihiyle çakışmayan hareketlerden biriyle doldurulur;
/// seçim iki haftada bir döner. Süre, onboarding'deki dakikaya sığdırılır.
library;

import 'body_models.dart';
import 'journey.dart';
import 'session_builder.dart';

class Slot {
  final Set<MovementPattern> patterns;
  final Set<String> areas; // boşsa hepsi
  final bool optional;
  const Slot(this.patterns, {this.areas = const {}, this.optional = false});
}

class JourneySessionBuilder {
  static const programId = 'journey';

  final Map<String, Exercise> exercises;
  final SessionBuilder _builder;
  JourneySessionBuilder(this.exercises) : _builder = SessionBuilder(exercises);

  // ── yuvalar ──
  static const _sq = {MovementPattern.squat};
  static const _lu = {MovementPattern.lunge};
  static const _hi = {MovementPattern.hinge};
  static const _ph = {MovementPattern.pushH};
  static const _loadedGear = {Equipment.dumbbell, Equipment.barbell, Equipment.band};
  static const _pv = {MovementPattern.pushV};
  static const _pu = {MovementPattern.pullH};
  static const _ae = {MovementPattern.coreAntiExt};
  static const _ar = {MovementPattern.coreAntiRot};
  static const _cf = {MovementPattern.coreFlex};
  static const _ca = {MovementPattern.carry};
  static const _cd = {MovementPattern.cardio};
  static const _mo = {MovementPattern.mobility};
  static const _fl = {MovementPattern.flexibility};
  static const _ba = {MovementPattern.balance};

  /// Uzun seans isteyene ana bloğun sonuna eklenen bitiriş yuvaları.
  static const _finisher = [
    Slot(_ae, optional: true),
    Slot(_cd, optional: true),
    Slot(_ar, optional: true),
    Slot(_cf, optional: true),
    Slot(_cd, optional: true),
    Slot(_mo, optional: true),
    Slot(_ba, optional: true),
    Slot({MovementPattern.accessory}, optional: true),
  ];
  static const _lightExtras = [Slot(_mo, optional: true), Slot(_fl, optional: true), Slot(_ba, optional: true), Slot(_mo, optional: true)];

  static const Map<DayFocus, List<Slot>> mainSlots = {
    DayFocus.lowerCore: [Slot(_sq), Slot(_hi), Slot(_lu), Slot(_ae), Slot(_ar, optional: true)],
    DayFocus.lower: [Slot(_sq), Slot(_hi), Slot(_lu), Slot(_hi, optional: true), Slot({MovementPattern.accessory}, optional: true)],
    DayFocus.upper: [Slot(_ph), Slot(_pu), Slot(_pv), Slot(_ar), Slot(_pu, optional: true)],
    DayFocus.fullA: [Slot(_sq), Slot(_ph), Slot(_hi), Slot(_pu), Slot(_ae, optional: true)],
    DayFocus.fullB: [Slot(_lu), Slot(_pv), Slot(_pu), Slot(_ar), Slot(_ca, optional: true)],
    DayFocus.fullConditioning: [Slot(_sq), Slot(_cd), Slot(_ph), Slot(_pu), Slot(_cd), Slot({MovementPattern.lunge, MovementPattern.carry}, optional: true)],
    DayFocus.conditioningCore: [Slot(_cd), Slot(_ae), Slot(_cd), Slot(_ar), Slot(_cd, optional: true), Slot(_cf, optional: true)],
    DayFocus.activeRecovery: [Slot(_mo), Slot(_mo), Slot(_ba), Slot(_fl), Slot(_mo, optional: true)],
    DayFocus.postureBack: [Slot(_pu), Slot(_hi), Slot(_pu), Slot(_ar), Slot(_mo, areas: {'upper_back'}, optional: true)],
    DayFocus.postureNeck: [Slot(_mo, areas: {'neck'}), Slot(_pu), Slot(_mo, areas: {'upper_back', 'shoulders'}), Slot(_ae), Slot(_ph, optional: true)],
    DayFocus.coreHips: [Slot(_hi), Slot(_ae), Slot(_ar), Slot(_lu, optional: true), Slot(_mo, areas: {'hips', 'pelvis'}, optional: true)],
    DayFocus.mobilityFlow: [Slot(_mo), Slot(_mo), Slot(_fl), Slot(_mo), Slot(_fl), Slot(_ba, optional: true)],
    DayFocus.balanceLegs: [Slot(_ba), Slot(_sq), Slot(_ba), Slot(_lu), Slot(_ar, optional: true)],
  };

  /// Yuva dolmazsa (ekipman/tercih yüzünden) aynı aileden yedek kalıplar.
  static Set<MovementPattern> _fallback(Set<MovementPattern> p) {
    const core = {MovementPattern.coreAntiExt, MovementPattern.coreAntiRot, MovementPattern.coreFlex};
    const legs = {MovementPattern.squat, MovementPattern.lunge, MovementPattern.hinge};
    const push = {MovementPattern.pushH, MovementPattern.pushV};
    if (p.any(core.contains)) return core;
    if (p.any(legs.contains)) return legs;
    if (p.any(push.contains)) return push;
    return p;
  }

  static bool _isLight(DayFocus f) => f == DayFocus.activeRecovery || f == DayFocus.mobilityFlow;

  /// Isınma: alt vücut günlerinde kalça/ayak bileği, üst vücutta omuz/sırt.
  static Set<String> _warmAreas(DayFocus f) => switch (f) {
        DayFocus.upper || DayFocus.postureBack || DayFocus.postureNeck => const {'shoulders', 'upper_back', 'neck'},
        DayFocus.lower || DayFocus.lowerCore || DayFocus.balanceLegs || DayFocus.coreHips => const {'hips', 'ankles', 'pelvis', 'hamstrings'},
        _ => const {},
      };

  static Set<String> _coolAreas(DayFocus f) => switch (f) {
        DayFocus.upper || DayFocus.postureBack || DayFocus.postureNeck => const {'chest', 'shoulders', 'neck'},
        DayFocus.lower || DayFocus.lowerCore || DayFocus.balanceLegs || DayFocus.coreHips => const {'hips', 'hamstrings', 'quads', 'calves', 'glutes'},
        _ => const {},
      };

  // ── faz yükü ──
  /// (set, doz çarpanı)
  static (int, double) _load(JourneyPlan plan, int week) {
    final phase = plan.phaseAt(week).phase;
    var (sets, factor) = switch (phase) {
      JourneyPhase.foundation => (2, 1.0),
      JourneyPhase.development => (3, 1.1),
      JourneyPhase.strength => (3, 1.2),
      JourneyPhase.maintenance => (2, 1.1),
    };
    if (plan.isRecoveryWeek(week)) {
      sets = sets > 1 ? sets - 1 : 1;
      factor *= 0.8;
    }
    return (sets, factor);
  }

  /// Fazın tercih ettiği seviye ve izin verilen en yüksek seviye.
  static (int, int) _levels(JourneyPlan plan, int week) {
    final phase = plan.phaseAt(week).phase;
    final regular = plan.experience == Experience.regular;
    return switch (phase) {
      JourneyPhase.foundation => (1, regular ? 2 : 1),
      JourneyPhase.development => (plan.phaseProgress(week) < 0.5 && !regular ? 1 : 2, 2),
      JourneyPhase.strength => (2, regular ? 3 : 2),
      JourneyPhase.maintenance => (regular ? 2 : 1, regular ? 3 : 2),
    };
  }

  /// [week] 0'dan; [day] haftalık plandaki sıra.
  BuiltSession build(JourneyPlan plan, int week, int day, BuildContextData ctx, {required int minutes}) {
    final focus = plan.week[day % plan.week.length];
    final light = _isLight(focus);
    final (prefLevel, maxLevel) = _levels(plan, week);
    var (sets, phaseFactor) = _load(plan, week);
    if (light) {
      sets = 1;
      phaseFactor = 1.0;
    }
    // D1: süreye sığdırma yoğunluk adımı uygulanmamış taban dozla yapılır;
    // adım (kolay/zor geri bildirimi) seçimden SONRA uygulanır. Böylece
    // geri bildirim hareket sayısını asla değiştirmez, yalnızca dozu.
    final baseFactor = phaseFactor;
    final rotation = week ~/ 2;
    final used = <String>{};
    final phase = plan.phaseAt(week).phase;
    // Yeni başlayana Temel fazda zıplama yok (eklemler ve kilo için yumuşak başlangıç).
    final noImpact = phase == JourneyPhase.foundation && plan.experience != Experience.regular;

    final usedMain = <Exercise>[];
    // D7: aynı hareketin iki varyantı (aynı aile ya da doğrudan kolay/zor bağı) ana blokta yan yana gelmez.
    bool related(Exercise a, Exercise b) =>
        (a.family != null && a.family == b.family) || a.easier == b.id || a.harder == b.id || b.easier == a.id || b.harder == a.id;

    Exercise? pick(Set<MovementPattern> patterns, Set<String> areas, int salt, {int? onlyLevel, bool main = false}) {
      final all = exercises.values
          .where((e) =>
              e.pattern != null &&
              !e.manualOnly &&
              !e.v2Only &&
              !(main && usedMain.any((u) => related(u, e))) &&
              patterns.contains(e.pattern) &&
              !used.contains(e.id) &&
              (areas.isEmpty || e.areas.any(areas.contains)) &&
              !(noImpact && e.highImpact) &&
              !SessionBuilder.conflicts(e, ctx))
          .toList()
        ..sort((a, b) => a.id.compareTo(b.id));
      if (all.isEmpty) return null;
      List<Exercise> at(int l) => all.where((e) => e.level == l).toList();
      var pool = onlyLevel != null ? at(onlyLevel) : at(prefLevel);
      for (var l = prefLevel - 1; pool.isEmpty && l >= 1; l--) {
        pool = at(l);
      }
      if (pool.isEmpty) pool = all.where((e) => e.level <= maxLevel).toList();
      if (pool.isEmpty) return null;
      // Dambılı, halteri ya da bandı olan kullanıcı bunları da görsün: her iki
      // seçimden birinde yüklü hareket gelir, vücut ağırlığı da kalır.
      // Seviye sınırı fazın üst seviyesi: yeni başlayana Temel fazda yalnız kolaylar gelir.
      final loaded = all.where((e) => e.level <= maxLevel && e.equipment.any(_loadedGear.contains)).toList();
      final useLoaded = onlyLevel == null && loaded.isNotEmpty && (rotation + salt).isEven;
      final e = useLoaded ? loaded[((rotation + salt) ~/ 2) % loaded.length] : pool[(rotation + salt) % pool.length];
      used.add(e.id);
      if (main) usedMain.add(e);
      return e;
    }

    // Isınma ve soğuma
    final warm = <SessionItem>[];
    final wa = _warmAreas(focus);
    final w1 = pick(_mo, wa, day, onlyLevel: 1) ?? pick(_mo, const {}, day, onlyLevel: 1);
    if (w1 != null) warm.add(SessionItem(exerciseId: w1.id));
    if (!light) {
      final w2 = pick(_cd, const {}, day, onlyLevel: 1);
      if (w2 != null && !w2.highImpact) warm.add(SessionItem(exerciseId: w2.id));
    }
    final cool = <SessionItem>[];
    final c1 = pick(_fl, _coolAreas(focus), day) ?? pick(_fl, const {}, day);
    if (c1 != null) cool.add(SessionItem(exerciseId: c1.id));
    if (light) {
      final b = pick({MovementPattern.breathing}, const {}, day);
      if (b != null) cool.add(SessionItem(exerciseId: b.id));
    }

    // Ana blok: yuvalar
    final slots = <(Slot, Exercise)>[];
    final defs = mainSlots[focus]!;
    for (var i = 0; i < defs.length; i++) {
      final s = defs[i];
      final e = pick(s.patterns, s.areas, day * 3 + i, main: true) ?? pick(_fallback(s.patterns), const {}, day * 3 + i, main: true);
      if (e != null) slots.add((s, e));
    }

    var factor = baseFactor;
    BuiltSession assemble(List<(Slot, Exercise)> main, int setCount, List<SessionItem> warmup, List<SessionItem> cooldown) {
      final tpl = SessionTemplate(
        id: 'journey_w${week}_d$day',
        name: dayFocusNames[focus]!,
        warmup: warmup,
        main: [for (final (_, e) in main) SessionItem(exerciseId: e.id, sets: setCount)],
        cooldown: cooldown,
      );
      return _builder.buildTemplate(tpl, ctx,
          factor: factor,
          baseSets: setCount,
          rest: focus == DayFocus.conditioningCore || focus == DayFocus.fullConditioning ? 20 : 30,
          programId: programId,
          sessionIndex: week * plan.week.length + day,
          title: dayFocusNames[focus]!);
    }

    // Süreye sığdır: önce isteğe bağlı yuvalar, sonra set, sonra zorunlu yuvalar (en az 2 kalır).
    final target = minutes * 60;
    var main = List.of(slots);
    var warmup = warm, cooldown = cool;
    if (minutes <= 10) {
      warmup = warm.take(1).toList();
      cooldown = cool.take(1).toList();
    }
    var s = assemble(main, sets, warmup, cooldown);
    bool tooLong() => s.totalSeconds > target * 1.1;
    while (tooLong() && main.any((m) => m.$1.optional)) {
      main.removeAt(main.lastIndexWhere((m) => m.$1.optional));
      s = assemble(main, sets, warmup, cooldown);
    }
    while (tooLong() && sets > 1) {
      sets--;
      s = assemble(main, sets, warmup, cooldown);
    }
    while (tooLong() && main.length > 2) {
      main.removeLast();
      s = assemble(main, sets, warmup, cooldown);
    }
    if (tooLong() && cooldown.isNotEmpty) {
      cooldown = const [];
      s = assemble(main, sets, warmup, cooldown);
    }
    // Kısa kaldıysa süreyi güvenli sırayla doldur (her adım hedefin %110'unu aşmaz):
    // 1) kısaltılmış ısınma/soğuma geri gelir,
    // 2) ileri fazda set artar (en çok 4; Temel fazda ve toparlanmada sabit),
    // 3) bitiriş yuvaları eklenir (kor, kondisyon, mobilite; fazın seviyesiyle).
    // Toparlanma haftası bilerek daha hafif: seçilen sürenin ~%70'i.
    final goal = plan.isRecoveryWeek(week) ? target * 0.7 : target.toDouble();
    bool short() => s.totalSeconds < goal * 0.8;
    bool tryWith(List<(Slot, Exercise)> m, int st, List<SessionItem> wu, List<SessionItem> cd) {
      final next = assemble(m, st, wu, cd);
      if (next.totalSeconds > goal * 1.1) return false;
      s = next;
      main = m;
      sets = st;
      warmup = wu;
      cooldown = cd;
      return true;
    }

    if (short() && (warmup.length < warm.length || cooldown.length < cool.length)) tryWith(main, sets, warm, cool);
    final canAddSets = !light && phase != JourneyPhase.foundation && !plan.isRecoveryWeek(week);
    while (short() && canAddSets && sets < 4 && tryWith(main, sets + 1, warmup, cooldown)) {}
    if (short()) {
      final extras = light ? _lightExtras : _finisher;
      for (var i = 0; i < extras.length && short(); i++) {
        final x = extras[i];
        final e = pick(x.patterns, x.areas, day * 5 + i, main: true);
        if (e == null) continue;
        if (!tryWith([...main, (x, e)], sets, warmup, cooldown)) {
          used.remove(e.id);
          usedMain.remove(e);
        }
      }
    }
    // Yoğunluk adımı: hafifletme her zaman uygulanır; artırma süre sınırını
    // aşacaksa sığan en büyük adıma iner (doz yine tabandan az olmaz).
    final step = ctx.intensityStep;
    if (step < 0) {
      factor = baseFactor * (1 + 0.1 * step);
      s = assemble(main, sets, warmup, cooldown);
    } else {
      for (var k = step; k > 0; k--) {
        factor = baseFactor * (1 + 0.1 * k);
        final next = assemble(main, sets, warmup, cooldown);
        if (next.totalSeconds <= target * 1.1 || k == 0) {
          s = next;
          break;
        }
        factor = baseFactor;
      }
    }
    return s;
  }
}
