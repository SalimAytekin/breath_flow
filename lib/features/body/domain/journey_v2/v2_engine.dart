/// Exercise Journey V2 motoru (plan §3–§4, docs/journey/V2_DECISIONS.md).
///
/// İki geçişte çalışır:
/// 1. YAPI: hangi yuvaların dolduğu ve set sayıları, geri bildirimden bağımsız
///    taban dozla seçilen süreye sığdırılır (dolgu yok, üst sınır kesin).
/// 2. KİŞİSELLEŞTİRME: aile ilerlemesi (basamak, tekrar, set, yük), toparlanma,
///    ara sonrası dönüş ve günün enerjisi yalnızca doza/basamağa uygulanır.
/// Böylece "kolay/zor" cevabı hareket sayısını asla değiştirmez.
library;

import 'dart:math' as math;

import '../body_models.dart';
import '../exercise_goal.dart' show sharedState;
import '../journey.dart';
import '../session_builder.dart';
import 'capacity.dart';
import 'clinical_rules.dart';
import 'day_types.dart';
import 'dose.dart';
import 'engine.dart';
import 'families.dart';
import 'focus.dart';
import 'performance.dart';
import 'progression.dart';
import 'other_work.dart';
import 'readiness.dart';
import 'recovery.dart';
import 'screening.dart';
import 'swap.dart';
import 'volume.dart';

class _Pick {
  final SlotV2 slot;

  /// 0 gün şablonu, 1 ikincil hedef, 2 üçüncül hedef, 3 uzatma.
  final int prio;
  final String family;

  /// Kesilme önceliği: büyük olan önce çıkar (0 günün ilk üç yuvası).
  final int rank;
  Exercise base;
  int sets;
  Dose dose;
  _Pick(this.slot, this.prio, this.family, this.rank, this.base, this.sets, this.dose);
}

class _Prep {
  final Capacity cap;
  final RecoveryState rec;
  final int week, day, phaseIdx;
  final DayType type;
  final DayTemplate t;
  final int minutes;
  final Set<Equipment> gear;
  final Set<MovementPreference> prefs;
  final bool hasLoadedGear;
  final Eligibility el;
  final int capLevel;
  final DoseContext dctx;

  /// Plan dışındaki gerçek kuvvet çalışması (K-54); yoksa null.
  final OtherWork? other;
  const _Prep(this.cap, this.rec, this.week, this.day, this.phaseIdx, this.type, this.t, this.minutes, this.gear, this.prefs, this.hasLoadedGear, this.el,
      this.capLevel, this.dctx, this.other);
}

class V2JourneyEngine implements JourneyEngine {
  final Map<String, Exercise> exercises;
  final Map<String, List<Exercise>> _fam = {};
  late final List<String> _famNames;
  late final List<Exercise> _breathing;

  /// Grup → o grubu birincil çalıştıran aileler (hacim dengesi için).
  final Map<String, Set<String>> _famsByGroup = {};

  V2JourneyEngine(this.exercises) {
    for (final e in exercises.values) {
      if (e.family == null || e.manualOnly || e.isBreathing) continue;
      _fam.putIfAbsent(e.family!, () => []).add(e);
    }
    for (final l in _fam.values) {
      l.sort((a, b) => a.level != b.level ? a.level.compareTo(b.level) : a.id.compareTo(b.id));
    }
    _famNames = _fam.keys.toList()..sort();
    for (final f in _famNames) {
      for (final e in _fam[f]!) {
        setShare(e).forEach((g, w) {
          if (w == 1) _famsByGroup.putIfAbsent(g, () => {}).add(f);
        });
      }
    }
    _breathing = exercises.values.where((e) => e.isBreathing && !e.manualOnly).toList()..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  String get id => 'v2';

  Capacity capacityOf(JourneyUser u, JourneyHistory h) =>
      Capacity.of(u.experience, u.activeDays, conservative: parseScreening(h.screening)?.conservativeMode ?? false);

  /// Faz takvimi: toplam süre V1 ile aynı mantık, Temel faz kapasiteye göre.
  List<PhaseSpan> phasesFor(JourneyUser u, Capacity cap) {
    final v1 = JourneyPlanner.create(
        goals: u.goals, experience: u.experience, daysPerWeek: u.daysPerWeek, weightKg: u.weightKg, targetWeightKg: u.targetWeightKg);
    final f = cap.foundationWeeks;
    var total = v1.totalWeeks;
    if (total < f + 4) total = f + 4;
    final rest = total - f;
    final hasStrength = total >= 12;
    final dev = hasStrength ? (rest / 2).round() : rest;
    final str = hasStrength ? rest - dev : 0;
    return [
      PhaseSpan(JourneyPhase.foundation, 0, f),
      PhaseSpan(JourneyPhase.development, f, dev),
      if (str > 0) PhaseSpan(JourneyPhase.strength, f + dev, str),
      PhaseSpan(JourneyPhase.maintenance, total, 0),
    ];
  }

  static int _perWeek(JourneyUser u) => u.daysPerWeek.clamp(2, 6);

  /// Onboarding / plan düzenlemedeki en uzun seans süresi (dk).
  static const maxProfileMinutes = 45;

  /// Haftanın diğer günleri en çok bu uzunlukta tahmin edilir (kas hedefi).
  static const estimateMinutes = 30;

  @override
  JourneyOverview overview(JourneyUser u) {
    final cap = Capacity.of(u.experience, u.activeDays);
    final phases = phasesFor(u, cap);
    final tpl = weekTemplate(u.primary, _perWeek(u));
    return JourneyOverview(
      phases: phases,
      days: [for (final t in tpl) dayTypeNames[t]!],
      totalWeeks: phases.where((p) => p.phase != JourneyPhase.maintenance).fold(0, (s, p) => s + p.weeks),
      tier: cap.tier.name,
    );
  }

  /// Ekranlar için plan görünümü: V2 faz takvimi, gün adları ve takvimli toparlanma haftaları.
  JourneyPlan planView(JourneyUser u, {String? screening}) {
    final cap = Capacity.of(u.experience, u.activeDays, conservative: parseScreening(screening)?.conservativeMode ?? false);
    final phases = phasesFor(u, cap);
    final perWeek = _perWeek(u);
    final tpl = weekTemplate(u.primary, perWeek);
    final total = phases.where((p) => p.phase != JourneyPhase.maintenance).fold(0, (s, p) => s + p.weeks);
    int phaseAt(int w) => phases.firstWhere((p) => p.contains(w), orElse: () => phases.last).phase.index;
    final highTier = cap.tier == Tier.c2 || cap.tier == Tier.c3;
    final v1 = JourneyPlanner.create(
        goals: u.goals, experience: u.experience, daysPerWeek: u.daysPerWeek, weightKg: u.weightKg, targetWeightKg: u.targetWeightKg);
    return JourneyPlan(
      goals: v1.goals,
      experience: u.experience,
      daysPerWeek: perWeek,
      phases: phases,
      week: [for (final t in tpl) dayFocusOf(t)],
      weight: v1.weight,
      dayTitles: [for (final t in tpl) dayTypeNames[t]!],
      recoveryWeeks: {
        for (var w = 1; w < total; w++)
          if (highTier && (phaseAt(w) == 2 || perWeek >= 4) && phaseAt(w) < 3 && (w + 1) % ClinicalRules.plannedDeloadEvery == 0) w
      },
    );
  }

  int _depth(Exercise e) {
    var d = 0;
    var cur = e;
    final seen = <String>{};
    while (cur.easier != null && seen.add(cur.id)) {
      final n = exercises[cur.easier!];
      if (n == null || n.family != e.family) break;
      d++;
      cur = n;
    }
    return d;
  }

  /// [to], [from]'dan aile içi "daha zor" zinciriyle ulaşılan bir basamak mı.
  bool _onLadder(Exercise from, Exercise to) {
    final seen = <String>{from.id};
    var cur = exercises[from.harder ?? ''];
    while (cur != null && cur.family == from.family && seen.add(cur.id)) {
      if (cur.id == to.id) return true;
      cur = exercises[cur.harder ?? ''];
    }
    return false;
  }

  /// Seansın bağlamı: kapasite, takvim, toparlanma, uygunluk ve doz bağlamı.
  _Prep _prepare(JourneyUser u, JourneyHistory h, int index, Readiness today, DateTime at) {
    final perWeek = _perWeek(u);
    final tpl = weekTemplate(u.primary, perWeek);
    final cap = capacityOf(u, h);
    final phases = phasesFor(u, cap);
    int phaseIdxAt(int w) => phases.firstWhere((p) => p.contains(w), orElse: () => phases.last).phase.index;
    final other = OtherWork.of(h, exercises, at);
    final rec = recoveryFor(h: h, now: at, index: index, perWeek: perWeek, cap: cap, phaseIndexAt: phaseIdxAt, between: other?.days() ?? const []);
    final week = ((index ~/ perWeek) - rec.weekOffset).clamp(0, 1 << 20);
    final day = index % perWeek;
    final phaseIdx = phaseIdxAt(week);
    final type = dayTypeAt(tpl, week, day);
    final t = dayTemplates[type]!;
    final minutes = today.minutes ?? u.minutes;

    // ── Bağlam ve uygunluk
    final gear = {...u.equipment}..removeAll(today.missing);
    final prefs = {...u.preferences, if (today.quiet) MovementPreference.quiet};
    final ctx = BuildContextData(preferences: prefs, equipment: gear, noTowel: u.noTowel);
    final hasLoadedGear = gear.any(loadedGear.contains);
    final discomfort = recentDiscomfort(h.log, at);
    bool recentRegion(bool Function(Exercise) sensitive) =>
        h.log.any((l) => l.discomfort && at.difference(l.at).inDays <= ClinicalRules.discomfortPauseDays && exercises[l.exerciseId] != null && sensitive(exercises[l.exerciseId]!));
    final foundation = phaseIdx == 0;
    final el = Eligibility(
      ctx: ctx,
      noImpact: cap.conservative || (foundation && (cap.tier == Tier.c0 || cap.tier == Tier.c1)) || (week < 4 && u.experience != Experience.regular),
      sensitiveStart: week < math.max(4, cap.foundationWeeks),
      pausedFamilies: {for (final e in discomfort.entries) if (e.value >= ClinicalRules.discomfortPauseCount) e.key},
      recentKneeDiscomfort: recentRegion((e) => e.knee != Suitability.ok),
      recentBackDiscomfort: recentRegion((e) => e.back != Suitability.ok),
      excluded: h.prefs.excluded,
    );
    var capLevel = levelCap(phaseIndex: phaseIdx, cap: cap);
    if (u.experience == Experience.newcomer && week < 4) capLevel = 1;
    final dctx = DoseContext(goal: u.primary, phaseIndex: phaseIdx == 3 ? 1 : phaseIdx, cap: cap, circuit: t.circuit, light: t.light);

    return _Prep(cap, rec, week, day, phaseIdx, type, t, minutes, gear, prefs, hasLoadedGear, el, capLevel, dctx, other);
  }

  /// Kişinin [index] sırasındaki sınırları. Plan dışındaki tek seans da bunlarla kurulur
  /// (session_maker.dart, K-52): uygunluk ve seviye kuralları tek yerde kalır.
  PersonLimits limitsFor(JourneyUser u, JourneyHistory h, int index, {DateTime? now}) {
    final p = _prepare(u, h, index, Readiness.normal, now ?? DateTime.now());
    return (
      safe: p.el,
      level: p.capLevel,
      freshLevel: math.min(p.capLevel, p.cap.startLevel),
      dose: DoseContext(goal: u.primary, phaseIndex: p.phaseIdx == 3 ? 1 : p.phaseIdx, cap: p.cap),
    );
  }

  @override
  JourneySession session(JourneyUser u, JourneyHistory h, int index, {Readiness today = Readiness.normal, DateTime? now}) =>
      _build(u, h, index, today: today, now: now);

  Set<String> _groupsOfFam(String f) => {
        for (final e in _fam[f] ?? const <Exercise>[])
          for (final x in setShare(e).entries)
            if (x.value == 1) x.key
      };

  bool _shortEstimate(JourneyUser u) => u.primary == Goal.buildMuscle && u.minutes > estimateMinutes;

  /// Haftanın diğer günlerinin yapı tahmini (dengesiz): grup → çalışma seti ve grup →
  /// o grubu birincil çalıştıran gün sayısı.
  (Map<String, double>, Map<String, int>) _weekEstimate(JourneyUser u, JourneyHistory h, int index, int perWeek, DateTime at, {bool whole = false}) {
    final vol = <String, double>{};
    final serve = <String, int>{};
    final base = index - index % perWeek;
    // Uzun seansın dolgu hareketleri diğer günlerde haftalık sınıra takılır ve yapılmaz; tahminde
    // sayılırsa bugünün setleri boşuna kesilir (K-60: 45 dakika 30 dakikadan az kas işi vermesin).
    final est = !whole && _shortEstimate(u) ? const Readiness(minutes: estimateMinutes) : Readiness.normal;
    for (var i = base; i < base + perWeek; i++) {
      if (i == index) continue;
      final s = _build(u, h, i, today: est, now: at, balance: false);
      final items = [for (final it in s.built.block(BlockKind.main)) (it.exercise, it.sets, s.infoFor(it.exercise.id)?.role ?? '')];
      volumeOf(items).forEach((g, x) => vol[g] = (vol[g] ?? 0) + x);
      final prim = <String>{
        for (final (e, _, role) in items)
          if (isWorkRole(role))
            for (final x in setShare(e).entries)
              if (x.value == 1) x.key
      };
      for (final g in prim) {
        serve[g] = (serve[g] ?? 0) + 1;
      }
    }
    return (vol, serve);
  }

  JourneySession _build(JourneyUser u, JourneyHistory h, int index, {Readiness today = Readiness.normal, DateTime? now, bool balance = true}) {
    final at = now ?? DateTime.now();
    final perWeek = _perWeek(u);
    final tpl = weekTemplate(u.primary, perWeek);
    final scr = parseScreening(h.screening);
    if (scr != null && scr.blocksSessions) {
      final title = dayTypeNames[tpl[index % perWeek]]!;
      return JourneySession(
        built: BuiltSession(programId: 'journey', sessionIndex: index, title: title, items: const []),
        week: index ~/ perWeek,
        day: index % perWeek,
        title: title,
        notes: const [JourneyNote('v2.note.screeningBlocked')],
        blockedReason: 'screening',
        countsForProgression: false,
      );
    }

    final pr = _prepare(u, h, index, today, at);
    final cap = pr.cap, rec = pr.rec, week = pr.week, day = pr.day, phaseIdx = pr.phaseIdx, type = pr.type, t = pr.t;
    final minutes = pr.minutes, prefs = pr.prefs, hasLoadedGear = pr.hasLoadedGear;
    final el = pr.el, dctx = pr.dctx, other = pr.other;
    final capLevel = pr.capLevel;
    final notes = <JourneyNote>[];

    // ── Aile durumları (kayıtlardan türetilir)
    final lastByFam = <String, String>{};
    for (final l in h.log) {
      if (l.family != null && !l.skipped && !l.lowEnergy) lastByFam[l.family!] = l.exerciseId;
    }

    // Ara sonrası hafifletme. Başka akışta çalışan kişide harekete göre değişir (K-54).
    final backs = <String, Comeback>{};
    Comeback backOf(Exercise? e) => other == null || e == null
        ? (offset: rec.weekOffset, factor: rec.volumeFactor, shift: rec.levelShift, gap: rec.gapDays)
        : backs[e.id] ??= other.comebackFor(e);

    // Hazır olan fazın açılmasını beklemez (K-41): kendi ailesinde kazandığı basamakta
    // kalır, hazırsa bir basamak daha çıkar. Yeni başlayanın ilk 4 haftası, son 14 günde
    // ağrı, uzun ara dönüşü ve muhafazakâr mod hariç.
    final mayEarn = !cap.conservative &&
        !(u.experience == Experience.newcomer && week < ClinicalRules.earlyLevelFromWeek) &&
        recentDiscomfort(h.log, at).isEmpty;
    bool earned(String? fam) => mayEarn && backOf(exercises[lastByFam[fam] ?? '']).shift == 0;
    int capOf(String? fam) => fam != null && earned(fam) ? math.max(capLevel, exercises[lastByFam[fam] ?? '']?.level ?? 0) : capLevel;

    /// Ailede bir sonraki basamak: içerikte yazılı olan. O basamak bu kişiye uygun
    /// değilse (ör. sandalye yok) onun bir üstüne bakılır: duvar şınavından tam şınava
    /// atlanmaz, araya dizler yerde şınav girer. Yoksa seviyesi bir üstteki.
    Exercise? harderIn(String fam, Exercise b, SlotV2 s, bool Function(Exercise) ok) {
      final anyPattern = !s.patterns.contains(b.pattern);
      bool can(Exercise x) =>
          el.safe(x) && (anyPattern || s.patterns.contains(x.pattern)) && (s.areas.isEmpty || x.areas.any(s.areas.contains)) && ok(x);
      final seen = <String>{b.id};
      for (var x = exercises[b.harder ?? '']; x != null && x.family == fam && seen.add(x.id); x = exercises[x.harder ?? '']) {
        if (can(x)) return x;
      }
      final c = [for (final x in _fam[fam] ?? const <Exercise>[]) if (x.level > b.level && can(x)) x]
        ..sort((a, b) => a.level != b.level ? a.level.compareTo(b.level) : _depth(a).compareTo(_depth(b)));
      return c.firstOrNull;
    }

    /// Bugün geçilebilecek en üst seviye; ağırlıklı harekette yalnız yine ağırlıklı
    /// bir üst basamağa geçilir (kutuya squat → goblet squat).
    int topOf(Exercise e) => math.max(capOf(e.family), earned(e.family) ? e.level + 1 : 0);
    bool weightedStep(Exercise e, Exercise x) => x.id == e.harder && isWeighted(x) && x.level <= topOf(e);

    Headroom roomOf(Exercise e, SlotV2 s, double? load, bool noHeavier) {
      if (isWeighted(e)) {
        final room = loadRoom(e, load, noHeavier, u.dumbbells, doseFor(e, s.role, dctx).lo, conservative: cap.conservative);
        // Yine dambıllı bir üst basamağa geçebilecek olan ağırlık için tekrar biriktirmez.
        final climbs = load != null && !cap.conservative && e.equipment.contains(Equipment.dumbbell) && e.level == 1 && e.family != null;
        return climbs && harderIn(e.family!, e, s, (x) => weightedStep(e, x)) != null ? Headroom(heavier: room.heavier) : room;
      }
      final topped = !cap.conservative && e.family != null && harderIn(e.family!, e, s, (_) => true) == null;
      return Headroom(reach: topped ? repCeilingOf(e) : null, styles: topped, heavier: false);
    }

    final states = <(String, SlotV2), FamilyState>{};
    (int, int) rangeOf(Exercise e, SlotV2 s, RepStyle style, int? reach) {
      final d = doseFor(e, s.role, dctx, style: style, reach: reach);
      return (d.lo, d.hi);
    }

    List<DateTime> painsElsewhere(String id) => [for (final l in h.elsewhere[id] ?? const <ExerciseLog>[]) if (l.discomfort) l.at];
    FamilyState stateOf(String fam, SlotV2 s) => states.putIfAbsent(
        (fam, s), () => familyState(fam, h.log, exercises, (e, style, reach) => rangeOf(e, s, style, reach), (e, load, none) => roomOf(e, s, load, none), painsElsewhere));

    /// Hedef ve ağırlık için: planın durumuna ([st]) aynı hareketin hazır programda ve kendi
    /// seansında yapılan çalışmaları eklenir (K-48). Hareket seçimi yalnız [st] ile yapılır.
    FamilyState sharedOf(Exercise e, SlotV2 s, FamilyState st) => switch (h.elsewhere[e.id]) {
          null => st,
          final off => sharedState(e,
                  plan: [for (final l in h.log) if (l.exerciseId == e.id) l],
                  elsewhere: off,
                  start: doseFor(e, s.role, dctx).target,
                  range: (style, reach) => rangeOf(e, s, style, reach),
                  room: (load, none) => roomOf(e, s, load, none),
                  current: st.currentId == e.id,
                  dumbbells: u.dumbbells,
                  now: at) ??
              st,
        };

    /// Bu harekette bildirilen ağrının beklemesi, ailedeki son çalışmada hâlâ sürüyordu:
    /// ona geri çıkılmaz (K-46).
    bool sore(Exercise x) {
      final last = h.log.where((l) => l.family == x.family && !l.skipped && !l.discomfort).lastOrNull?.at;
      final pains = [for (final l in h.log) if (l.discomfort && l.exerciseId == x.id) l.at, ...painsElsewhere(x.id)];
      return pains.any((p) => last == null || p.isAfter(last) || painHolds(p, last));
    }

    /// Ağırlık fazla geldiyse hareket değişmeden ağırlık inebilir mi. Evdeki dambıllar
    /// bilinmiyorsa önce hafifi denenir; inmezse daha kolay harekete geçilir.
    bool canLighten(Exercise e, FamilyState st) =>
        st.regress &&
        !st.discomfort &&
        isWeighted(e) &&
        st.lastLoad != null &&
        (lighterLoad(e, st, u.dumbbells) != null || (u.dumbbells.isEmpty && !st.noLighter && !e.equipment.contains(Equipment.barbell)));

    // Kullanıcı genel olarak ilerlediyse yeni gelen aile de bir basamak yukarıdan başlar.
    final curLevels = [for (final id in lastByFam.values) if (exercises[id] != null) exercises[id]!.level];
    var freshLevel = cap.startLevel;
    if (curLevels.length >= 3 && curLevels.where((l) => l > freshLevel).length * 2 > curLevels.length) freshLevel++;
    // Son seanslar çoğunlukla "zor" ise yeni aile en alttan başlar (faz tavanı yükselse bile).
    final recent = h.sessions.length > 6 ? h.sessions.sublist(h.sessions.length - 6) : h.sessions;
    final hardHeavy = recent.length >= 3 && recent.where((x) => x.effort == ItemEffort.hard).length * 2 >= recent.length;
    if (hardHeavy) freshLevel = 1;

    const compoundRole = {Role.primary, Role.secondary};
    // Diz rehabilitasyon tarzı aktivasyonlar yalnız diz hassasiyetinde ya da muhafazakâr modda (K-19).
    final rehabOk = prefs.contains(MovementPreference.kneeFriendly) || cap.conservative;
    final usedFam = <String>{};
    final usedIds = <String>{};
    final moreOftenFams = {for (final id in h.prefs.moreOften) if (exercises[id]?.family != null) exercises[id]!.family!};

    var finishing = false; // kas hedefinin bitiriş bölümü: sıçramalı hareket yok (K-43)
    bool fits(Exercise e, SlotV2 s, {bool anyPattern = false, String? allow}) =>
        el.safe(e) &&
        !(finishing && e.highImpact) &&
        e.level <= capOf(e.family) &&
        (e.id == allow || !usedIds.contains(e.id)) &&
        (anyPattern || s.patterns.contains(e.pattern)) &&
        (s.areas.isEmpty || e.areas.any(s.areas.contains));

    Exercise? baseVariant(String fam, SlotV2 s, bool anyPattern, bool strict) {
      final ok = [for (final e in _fam[fam]!) if (fits(e, s, anyPattern: anyPattern)) e];
      if (ok.isEmpty) return null;
      final pref = h.prefs.preferred[fam];
      for (final e in ok) {
        if (e.id == pref) return e;
      }
      final cur = lastByFam[fam] == null ? null : exercises[lastByFam[fam]!];
      if (cur != null) {
        if (ok.contains(cur)) {
          // Zor gelen ve ailede daha kolay basamağı olmayan hareket: önce başka aile denenir.
          // Ağırlıklı hareket yerinde kalır, ağırlığı iner.
          final st = stateOf(fam, s);
          final tooHard = st.regress ? !canLighten(cur, st) : hardHeavy && !isWeighted(cur);
          if (strict && tooHard && !ok.any((e) => e.level < cur.level) && cur.level > freshLevel) return null;
          if (compoundRole.contains(s.role)) return cur;
          // Yardımcı/core/kondisyon: aynı seviyedeki kardeş varyant 4 haftada bir döner.
          // Aynı merdivenin daha kolay ya da daha zor basamağı kardeş sayılmaz: dönüş
          // kazanılan basamağı geri almaz (eğimli plank → duvarda plank olmaz).
          final sib = ok.where((e) => e.level == cur.level && !_onLadder(e, cur) && !_onLadder(cur, e)).toList()
            ..sort((a, b) => _depth(a) != _depth(b) ? _depth(a).compareTo(_depth(b)) : a.id.compareTo(b.id));
          return sib.length < 2 ? cur : sib[(week ~/ ClinicalRules.mainRotationWeeks) % sib.length];
        }
        final lower = ok.where((e) => e.level <= cur.level).toList();
        if (lower.isNotEmpty) return lower.reduce((a, b) => b.level > a.level ? b : a);
        if (strict && ok.first.level > freshLevel) return null;
        return ok.first;
      }
      var c = ok.where((e) => e.level <= freshLevel).toList();
      if (c.isEmpty) {
        if (strict) return null;
        c = [ok.first];
      }
      final top = c.map((e) => e.level).reduce(math.max);
      c = c.where((e) => e.level == top).toList();
      if (isStrengthRole(s.role) && hasLoadedGear) {
        final l = c.where(isLoaded).toList();
        if (l.isNotEmpty) c = l;
      }
      c.sort((a, b) => _depth(a) != _depth(b) ? _depth(a).compareTo(_depth(b)) : a.id.compareTo(b.id));
      final i = cap.tier == Tier.c0 || cap.conservative ? 0 : (cap.tier == Tier.c1 ? 1 : c.length - 1);
      return c[math.min(i, c.length - 1)];
    }

    int patternRank(String fam, SlotV2 s) {
      var i = 0;
      for (final p in s.patterns) {
        if (_fam[fam]!.any((e) => e.pattern == p)) return i;
        i++;
      }
      return i;
    }

    List<String> famOrder(SlotV2 s, Set<String> only, bool anyPattern, int salt) {
      final fams = [
        for (final f in _famNames)
          if ((only.isEmpty || only.contains(f)) &&
              !usedFam.contains(f) &&
              (rehabOk || !rehabFamilies.contains(f)) &&
              _fam[f]!.any((e) => fits(e, s, anyPattern: anyPattern)))
            f
      ];
      if (fams.length <= 1) return fams;
      int score(String f) => (h.prefs.preferred.containsKey(f) ? 2 : 0) + (moreOftenFams.contains(f) ? 1 : 0);
      if (compoundRole.contains(s.role)) {
        // Ana hareket tekrar eder: aile sabittir, ilerleme merdivende olur.
        int count(String f) => _fam[f]!.where((e) => fits(e, s, anyPattern: anyPattern)).length;
        return fams
          ..sort((a, b) {
            if (score(a) != score(b)) return score(b).compareTo(score(a));
            final ra = patternRank(a, s), rb = patternRank(b, s);
            if (ra != rb) return ra.compareTo(rb);
            // Yüklü ekipmanı olan kullanıcıda ana hareket yüklenebilen aileden (ör. RDL > köprü).
            if (hasLoadedGear && isStrengthRole(s.role)) {
              int loadedTop(String f) => _fam[f]!.where((e) => isLoaded(e) && fits(e, s, anyPattern: anyPattern)).fold(0, (m, e) => math.max(m, e.level));
              final la = loadedTop(a), lb = loadedTop(b);
              if (la != lb) return lb.compareTo(la);
            }
            if (count(a) != count(b)) return count(b).compareTo(count(a));
            return a.compareTo(b);
          });
      }
      // Yardımcı/core/mobilite: K-12'ye göre 2 haftada bir döner; "daha sık" iki kez sayılır.
      final pool = [for (final f in fams) ...[f, if (moreOftenFams.contains(f)) f]];
      final pinned = [for (final f in fams) if (h.prefs.preferred.containsKey(f)) f];
      final start = (week ~/ ClinicalRules.accessoryRotationWeeks + salt) % pool.length;
      final rotated = [...pinned, ...pool.sublist(start), ...pool.sublist(0, start)];
      return {...rotated}.toList();
    }

    final knee = prefs.contains(MovementPreference.kneeFriendly);
    const legPatterns = {MovementPattern.squat, MovementPattern.lunge};
    _Pick? fill(SlotV2 s, int prio, int salt, int rank) {
      // Aile listesi dolmazsa yedek: yalnız aynı kas gruplarını çalıştıran aileler (alt vücut
      // yuvasına kol hareketi gelmez); isteğe bağlı uzatmalarda yedek yok.
      final sameGroups = s.families.isEmpty || s.optional
          ? const <String>{}
          : {
              for (final f in s.families)
                for (final g in _groupsOfFam(f))
                  ...?_famsByGroup[g]
            };
      final passes = <(Set<String>, bool)>[
        (s.families, false),
        if (sameGroups.isNotEmpty) (sameGroups, false),
        if (knee && s.patterns.any(legPatterns.contains)) (kneeFriendlyLegFamilies, true),
      ];
      // Önce kullanıcının bugünkü seviyesine uyan aile; yoksa tavan içindeki en kolayı.
      for (final strict in const [true, false]) {
        for (final (only, any) in passes) {
          for (final fam in famOrder(s, only, any, salt)) {
            // "Bundan sonra bunu kullan": kullanıcı bu ailenin yerine başka bir hareketi seçti.
            final pref = exercises[h.prefs.preferred[fam] ?? ''];
            if (pref != null &&
                pref.family != fam &&
                el.safe(pref) &&
                pref.level <= capLevel &&
                !usedIds.contains(pref.id) &&
                (pref.family == null || !usedFam.contains(pref.family))) {
              usedFam.addAll([fam, if (pref.family != null) pref.family!]);
              usedIds.add(pref.id);
              final d = doseFor(pref, s.role, dctx);
              return _Pick(s, prio, pref.family ?? fam, rank, pref, d.sets, d);
            }
            final e = baseVariant(fam, s, any, strict);
            if (e == null) continue;
            usedFam.add(fam);
            usedIds.add(e.id);
            final d = doseFor(e, s.role, dctx);
            return _Pick(s, prio, fam, rank, e, d.sets, d);
          }
        }
      }
      return null;
    }

    // ── Hedef blokları (K-11): ikincil hedef haftada 2, üçüncül 1 gün
    final goals = {...u.goals}.toList();
    final weekTypes = [for (var d = 0; d < perWeek; d++) dayTypeAt(tpl, week, d)];
    bool heavyGoal(Goal g) => g == Goal.buildMuscle || g == Goal.conditioning || g == Goal.loseWeight;
    List<int> blockDays(Goal g, int n, Set<int> avoid) {
      final cand = [
        for (var d = 0; d < perWeek; d++)
          if (!servesGoals(weekTypes[d]).contains(g) && !(heavyGoal(g) && dayTemplates[weekTypes[d]]!.light)) d
      ];
      if (cand.isEmpty) return const [];
      final free = cand.where((d) => !avoid.contains(d)).toList();
      final src = free.length >= n ? free : cand;
      if (n == 1 || src.length == 1) return [src.last];
      return [src.first, src[src.length ~/ 2]];
    }

    final g2 = goals.length > 1 ? goals[1] : null;
    final g3 = goals.length > 2 ? goals[2] : null;
    final g2Days = g2 == null ? const <int>[] : blockDays(g2, ClinicalRules.secondaryBlocksPerWeek, const {});
    final g3Days = g3 == null ? const <int>[] : blockDays(g3, ClinicalRules.tertiaryBlocksPerWeek, g2Days.toSet());

    // ── 1. geçiş: yapı
    final picks = <_Pick>[];
    for (var i = 0; i < t.main.length; i++) {
      // Güvenli seçenek bulunamayan boşluk atlanır (zorla hareket eklenmez).
      final p = fill(t.main[i], 0, day + i, i < 3 ? 0 : 2);
      if (p != null) picks.add(p);
    }
    final trimmedGoals = <Goal>{};
    void addBlock(Goal? g, List<int> days, int prio) {
      if (g == null || !days.contains(day)) return;
      final b = blockFor(g);
      var first = true;
      for (var i = 0; i < b.length; i++) {
        // Bloğun dolan ilk yuvası korunur (hedef bütçesi), diğerleri süre izin verirse.
        final p = fill(b[i], prio, day + i + prio, prio == 1 ? (first ? 1 : 4) : (first ? 3 : 5));
        if (p == null) continue;
        picks.add(p);
        first = false;
      }
    }

    addBlock(g2, g2Days, 1);
    addBlock(g3, g3Days, 2);

    // Devrede hareketler kısa ve dinlenme 15 sn: bir hareket fazlası aynı süreye sığar.
    final maxMain = ClinicalRules.maxMainExercises(minutes) + (t.circuit ? 1 : 0);
    void dropPick(_Pick p) {
      picks.remove(p);
      usedFam.remove(p.family);
      usedIds.remove(p.base.id);
    }

    _Pick? lastWhere(bool Function(_Pick) f) {
      for (var i = picks.length - 1; i >= 0; i--) {
        if (f(picks[i])) return picks[i];
      }
      return null;
    }

    _Pick? highest({int minRank = 0, int maxRank = 99}) {
      _Pick? best;
      for (final p in picks) {
        if (p.rank < minRank || p.rank > maxRank) continue;
        if (best == null || p.rank >= best.rank) best = p;
      }
      return best;
    }

    while (picks.length > maxMain) {
      dropPick(highest()!);
    }

    // Isınma ve soğuma (ana hareketlerden sonra seçilir: aile tekrarı yok)
    Exercise? light(MovementPattern pat, Set<String> areas, int salt, {bool cardio = false}) {
      final slot = SlotV2(Role.mobility, {pat}, areas: areas);
      for (final fam in famOrder(slot, const {}, false, salt)) {
        final c = [
          for (final e in _fam[fam]!)
            if (e.level == 1 && !e.highImpact && fits(e, slot) && (!cardio || !isLoaded(e))) e
        ];
        if (c.isEmpty) continue;
        usedFam.add(fam);
        usedIds.add(c.first.id);
        return c.first;
      }
      return null;
    }

    final warm = <Exercise>[];
    final w1 = light(MovementPattern.mobility, t.warmAreas, day) ?? light(MovementPattern.mobility, const {}, day);
    if (w1 != null) warm.add(w1);
    if (!t.light) {
      final w2 = light(MovementPattern.cardio, const {}, day, cardio: true);
      if (w2 != null) warm.add(w2);
    }
    final cool = <Exercise>[];
    final c1 = light(MovementPattern.flexibility, t.coolAreas, day) ?? light(MovementPattern.flexibility, const {}, day);
    if (c1 != null) cool.add(c1);
    if (t.light && _breathing.isNotEmpty) cool.add(_breathing[(week + day) % _breathing.length]);
    var warmN = warm.length;
    var coolN = cool.length;

    List<BuiltItem> items(List<_Pick> main) => [
          for (final e in warm.take(warmN)) BuiltItem(exercise: e, block: BlockKind.warmup, sets: 1, dosage: e.dosage, restSeconds: 5),
          for (final p in _ordered(main, t.circuit))
            BuiltItem(
                exercise: p.base, block: BlockKind.main, sets: p.sets, dosage: p.dose.dosageOf(p.base), restSeconds: p.dose.rest),
          for (final e in cool.take(coolN)) BuiltItem(exercise: e, block: BlockKind.cooldown, sets: 1, dosage: e.dosage, restSeconds: 5),
        ];
    int dur() => SessionBuilder.durationOf(items(picks));
    final limit = minutes * 60 + ClinicalRules.durationGraceSeconds;
    final lower = minutes * 60 * ClinicalRules.durationLowerShare;

    // Küçültme sırası: ısınma → ek blok yuvaları → yardımcı setleri → üçüncül hedef →
    // ana set → ikincil hedef ve şablonun geri kalanı (en az 2) → tek set → soğuma/ısınma.
    bool dropRank(int minRank) {
      if (picks.length <= 2) return false;
      final p = highest(minRank: minRank);
      if (p == null) return false;
      dropPick(p);
      return true;
    }

    bool reduceSets(bool Function(_Pick) f, int floor) {
      final p = lastWhere((p) => f(p) && p.sets > floor);
      if (p == null) return false;
      p.sets--;
      return true;
    }

    final shrink = <bool Function()>[
      () {
        if (warmN <= 1) return false;
        warmN = 1;
        return true;
      },
      () => dropRank(4),
      () => reduceSets((p) => !compoundRole.contains(p.slot.role), 2),
      () => dropRank(3),
      () => reduceSets((p) => compoundRole.contains(p.slot.role), 2),
      () => dropRank(1),
      () => dropRank(0),
      () => reduceSets((p) => true, 1),
      () {
        if (coolN == 0) return false;
        coolN = 0;
        return true;
      },
      () {
        if (warmN == 0) return false;
        warmN = 0;
        return true;
      },
    ];
    var droppedTemplate = 0;
    for (final step in shrink) {
      while (dur() > limit) {
        final before = picks.where((p) => p.prio == 0).length;
        if (!step()) break;
        droppedTemplate += before - picks.where((p) => p.prio == 0).length;
      }
      if (dur() <= limit) break;
    }

    // ── Hacim dengesi (V2_DECISIONS, hacim): haftanın diğer günleri (yapı tahmini) + bugün.
    // Hedefin altındaki gruba bugünün payı kadar set ya da hareket eklenir; üst sınırı
    // aşan gruptan yardımcı hareket çıkar ya da set azalır. Bölge dışına taşmaz,
    // süre sınırını aşmaz; ulaşılamayan hedef zorlanmaz (dürüst not).
    final muscleW = u.primary == Goal.buildMuscle ? 1.0 : (u.goals.contains(Goal.buildMuscle) ? 0.5 : 0.0);
    final region = dayGroups(type);
    var others = const <String, double>{};
    var serve = const <String, int>{};
    final balancing = balance && region.isNotEmpty && !t.light;
    // 1. geçiş geri bildirimden bağımsızdır: denge setleri burada eklenir, zorlanan
    // kullanıcıda ya da toparlanma haftasında 2. geçişte geri alınır (monotonluk).
    final mayAddSets = !hardHeavy && !rec.deload;
    final balanceSets = <_Pick, int>{};
    if (balancing) (others, serve) = _weekEstimate(u, h, index, perWeek, at);
    Map<String, double> todayVol() => volumeOf([for (final p in picks) (p.base, p.sets, p.slot.role.name)]);
    VolumeTarget tg(String g) => volumeTarget(g, cap.tier, phaseIdx, muscleW);
    final today0 = todayVol();
    double serveOf(String g) => (serve[g] ?? 0) + 1.0;
    // Bugünün grup tavanı: haftalık boşluğun (ya da fazlanın) bugüne düşen payı.
    final todayMax = <String, double>{
      for (final g in volumeGroups) g: (today0[g] ?? 0) + (tg(g).max - (others[g] ?? 0) - (today0[g] ?? 0)) / serveOf(g),
    };
    // Bu hafta gerçekten yapılan setler tahminden fazlaysa eklerken o sayılır.
    final loggedDays = {for (final l in h.log) if (!l.offPlan && l.index < index && l.index >= index - index % perWeek) l.index};
    final did = !balancing || loggedDays.isEmpty
        ? const <String, double>{}
        : volumeOf([for (final l in h.log) if (!l.offPlan && !l.skipped && loggedDays.contains(l.index) && exercises[l.exerciseId] != null) (exercises[l.exerciseId]!, l.setsDone, Role.primary.name)]);
    // Son 7 günde plan dışında da çalışılan grupta bütün akışların gerçek setleri (K-54).
    double real(String g) => other == null || (other.extra[g] ?? 0) == 0 ? 0 : other.week[g]!;
    bool roomFor(Exercise e, int addSets) {
      final tv = todayVol();
      return setShare(e).entries.every((x) => real(x.key) == 0 || real(x.key) + (tv[x.key] ?? 0) + x.value * addSets <= tg(x.key).max + 0.01);
    }

    // Ek çalışma, eklenebilecek seti en çok kendi set sayısı kadar daraltır.
    double rest(String g) {
      final own = math.max(others[g] ?? 0, did[g] ?? 0);
      return math.max(own, math.min(real(g), own + (other?.extra[g] ?? 0)));
    }

    // Haftalık üst sınır. Açığı olan grup [forGroup] için eklerken yan gruplara %25 pay:
    // diğer günlerin tahmini henüz kesilmemiş yardımcı hareketleri de sayar.
    bool fitsMax(Exercise e, int addSets, {String? forGroup}) {
      final tv = todayVol();
      for (final x in setShare(e).entries) {
        final cap = tg(x.key).max * (forGroup != null && x.key != forGroup ? 1.25 : 1.0);
        if (rest(x.key) + (tv[x.key] ?? 0) + x.value * addSets > cap + 0.01) return false;
      }
      return true;
    }

    final eased = <String>{}; // ek çalışma nedeniyle bugün daha az yer verilen gruplar
    // Hedefinin altında kalan grubu birincil çalıştıran hareket kesilmez.
    bool servesDeficit(_Pick p) => setShare(p.base).entries.any((x) => x.value == 1 && (others[x.key] ?? 0) + (todayVol()[x.key] ?? 0) < tg(x.key).min);
    if (balancing && muscleW >= 1) {
      // Fazla (yalnız birincil hedef kas; kilo/kondisyonda süre korunur): açığı olan gruba hizmet etmeyen yardımcı yuvayı çıkar, sonra
      // setini azalt (en az 2). Devre günlerinde yapı korunur (yalnız set).
      for (final g in volumeGroups) {
        var guard = 0;
        while ((todayVol()[g] ?? 0) > todayMax[g]! + 0.01 && guard++ < 12) {
          final drop = lastWhere((p) => p.rank >= 2 && p.slot.role != Role.core && (setShare(p.base)[g] ?? 0) == 1 && !servesDeficit(p));
          if (drop != null && picks.length > 3 && !t.circuit) {
            dropPick(drop);
            continue;
          }
          final red = lastWhere((p) => (setShare(p.base)[g] ?? 0) > 0 && p.sets > 2 && !servesDeficit(p));
          if (red == null) break;
          red.sets--;
        }
      }
      // Eksik: kas hedefinde, bugünün bölgesinde, payı kadar.
      // Yapı (hareket ekleme/çıkarma) geri bildirimden bağımsızdır; zorlanan kullanıcıya
      // yalnız set eklenmez (geri bildirim monotonluğu, güvenlik).
      if (muscleW > 0 && !cap.conservative && !t.circuit) {
        final need = <String, double>{
          for (final g in region) g: math.max(0, tg(g).min - (others[g] ?? 0) - (today0[g] ?? 0)) / serveOf(g),
        };
        // Eksiği tamamlanacaktı ama ek çalışmayla haftalık sınır doldu.
        for (final g in region) {
          if (mayAddSets && need[g]! >= 1 && real(g) + (today0[g] ?? 0) + 1 > tg(g).max) eased.add(g);
        }
        final order = [...region]..sort((a, b) => need[b]!.compareTo(need[a]!));
        // Açığı kapatmak için hareket başına set tavanı: C0–C1 Temel fazda doz sabit (K-23);
        // C2–C3 Temel fazda 4, sonra 5 set (seans başına kas grubu ~6–8 set ile sınırlı).
        int setCap(_Pick p) {
          if (phaseIdx == 0 && cap.tier.index < Tier.c2.index) return p.dose.sets;
          final compound = compoundRole.contains(p.slot.role);
          if (cap.tier.index < Tier.c2.index) return compound ? 4 : 3;
          return compound ? (phaseIdx == 0 ? 4 : 5) : (phaseIdx == 0 ? 3 : 4);
        }

        // Açığı olan grup varken, hedefinin rahatça üstündeki bir grubun yardımcı hareketi
        // çıkarılır (yer ve süre açığı olan gruba geçer).
        bool comfortable(String g) => (others[g] ?? 0) + (todayVol()[g] ?? 0) >= math.max(tg(g).min * 1.3, tg(g).min + 3);
        if (order.isNotEmpty && need[order.first]! >= 1) {
          final spare = lastWhere((p) =>
              p.rank >= 2 &&
              !compoundRole.contains(p.slot.role) &&
              p.slot.role != Role.core &&
              setShare(p.base).entries.where((x) => x.value == 1).every((x) => comfortable(x.key)) &&
              setShare(p.base).isNotEmpty);
          if (spare != null && picks.length > 3) dropPick(spare);
        }

        for (final g in order) {
          if (!mayAddSets) break; // zorlanan kullanıcıya ya da toparlanma haftasında ekleme yok
          final goal = (today0[g] ?? 0) + need[g]!;
          var guard = 0;
          while ((todayVol()[g] ?? 0) < goal - 0.25 && dur() < limit && guard++ < 8) {
            _Pick? up;
            for (final p in picks) {
              if ((setShare(p.base)[g] ?? 0) == 1 && p.sets < setCap(p) && fitsMax(p.base, 1, forGroup: g) && (up == null || p.rank < up.rank)) up = p;
            }
            if (up != null) {
              up.sets++;
              if (dur() > limit) {
                up.sets--;
                break;
              }
              balanceSets[up] = (balanceSets[up] ?? 0) + 1;
              continue;
            }
            if (picks.length >= maxMain) break;
            final fams = {...?_famsByGroup[g]}..removeAll(usedFam);
            if (fams.isEmpty) break;
            // Büyük gruba önce çok eklemli, küçük gruba (kol, omuz yanı, baldır, core) önce tek eklemli.
            bool compoundFam(String f) => _fam[f]!.any((e) => compoundPatterns.contains(e.pattern));
            final groupsInOrder = [
              {for (final f in fams) if (compoundFam(f) == majorGroups.contains(g)) f},
              {for (final f in fams) if (compoundFam(f) != majorGroups.contains(g)) f},
            ];
            _Pick? added;
            for (final fs in groupsInOrder) {
              if (fs.isEmpty) continue;
              final comp = fs.any(compoundFam);
              final pats = {for (final f in fs) for (final e in _fam[f]!) if (e.pattern != null && isWorkPattern(e.pattern!)) e.pattern!};
              added = fill(SlotV2(comp ? Role.secondary : Role.accessory, pats, families: fs), 3, day + 11 + guard, 6);
              if (added != null) break;
            }
            if (added == null) break;
            picks.add(added);
            if ((setShare(added.base)[g] ?? 0) < 1 || !fitsMax(added.base, 0, forGroup: g)) {
              dropPick(added);
              break;
            }
            while (dur() > limit && added.sets > 2) {
              added.sets--;
            }
            if (dur() > limit) {
              dropPick(added);
              break;
            }
          }
        }
      }
    }

    // Ek çalışmaların yükü (K-54): son 7 günün gerçek setleri ve bugün, bir grubun haftalık üst
    // sınırını aşacaksa yalnız o grubun setleri azalır, en çok ek çalışma kadar. Tamamı fazla
    // olan hareketin yerine günün yeri olan grubundan uygun bir hareket gelir; seans boşalmaz.
    if (balance && other != null) {
      final start = todayVol();
      double over(String g) =>
          (todayVol()[g] ?? 0) - math.max(tg(g).max - real(g), (start[g] ?? 0) - (other.extra[g] ?? 0));
      bool mains(_Pick p, String g) => isWorkRole(p.slot.role.name) && mainGroups(p.base).contains(g);
      bool full(_Pick p) => mainGroups(p.base).every((g) => real(g) > 0 && over(g) > 0.01);
      bool replace(_Pick p) {
        final tv = todayVol();
        double load(String g) => (real(g) + (tv[g] ?? 0)) / tg(g).max;
        final open = [for (final g in region) if (real(g) + (tv[g] ?? 0) + 2 <= tg(g).max) g]
          ..sort((a, b) => load(a) != load(b) ? load(a).compareTo(load(b)) : a.compareTo(b));
        for (final g in open) {
          final fams = {...?_famsByGroup[g]}..removeAll(usedFam);
          if (fams.isEmpty) continue;
          final all = [for (final f in fams) ..._fam[f]!];
          final role = g == 'core' ? Role.core : (all.any((e) => compoundPatterns.contains(e.pattern)) ? Role.secondary : Role.accessory);
          final x = fill(SlotV2(role, {for (final e in all) if (e.pattern != null && isWorkPattern(e.pattern!)) e.pattern!}, families: fams), 3, day + 17, p.rank);
          if (x == null) continue;
          x.sets = 2;
          final i = picks.indexOf(p);
          picks[i] = x;
          if (mainGroups(x.base).contains(g) && roomFor(x.base, 0) && dur() <= limit) {
            usedFam.remove(p.family);
            usedIds.remove(p.base.id);
            return true;
          }
          dropPick(x);
          picks.insert(i, p);
        }
        return false;
      }

      for (final g in volumeGroups.where((g) => real(g) > 0)) {
        while (over(g) > 0.01) {
          final p = lastWhere((p) => mains(p, g) && p.sets > 2 && full(p)) ?? lastWhere((p) => mains(p, g) && p.sets > 2);
          if (p != null) {
            p.sets--;
          } else {
            // En az iki setlik hareketin yarım setlik fazlası için yapı bozulmaz.
            final low = lastWhere((p) => mains(p, g) && full(p) && (p.sets > 1 || picks.length > 3));
            if (low == null || over(g) < 1) break;
            if (over(g) < low.sets) {
              low.sets--;
            } else if (!replace(low)) {
              picks.length > 3 ? dropPick(low) : low.sets--;
            }
          }
          eased.add(g);
        }
      }
    }

    // Büyütme: günün bölgesiyle ilgili uzatmalar, sonra (Temel faz dışında) bir ek set.
    if (dur() < lower) {
      for (var i = 0; i < t.extensions.length && dur() < lower && picks.length < maxMain; i++) {
        final p = fill(t.extensions[i], 3, day + i + 7, 6);
        if (p == null) continue;
        picks.add(p);
        if (dur() > limit || !fitsMax(p.base, 0)) dropPick(p);
      }
    }
    // Ek set: Temel fazda yalnızca deneyimli kademelerde (C2–C3), K-23.
    if (dur() < lower && (phaseIdx > 0 || cap.tier.index >= Tier.c2.index) && !cap.conservative && !t.light) {
      // Kas hedefinde kol, omuz yanı ve baldır da payını alır; diğerlerinde yalnız ana hareketler.
      final grow = [
        ...picks.where((p) => compoundRole.contains(p.slot.role)),
        if (u.primary == Goal.buildMuscle && mayAddSets) ...picks.where((p) => p.slot.role == Role.accessory),
      ];
      for (final p in grow) {
        if (dur() >= lower || p.sets >= p.dose.sets + 1 || p.sets >= (phaseIdx == 0 ? 3 : 4) || !fitsMax(p.base, 1)) continue;
        p.sets++;
        if (dur() > limit) p.sets--;
      }
    }
    // Bitiriş bölümü (K-43): kas hacmi haftalık sınıra dayandığı için boş kalan süre,
    // kasa yük bindirmeyen işle dolar: gövde, tempolu hareket, esneme. 45 dakika seçene
    // 15 dakikalık seans gelmez. Hiç hareket etmeyenin ilk haftaları ve toparlanma günü
    // bilerek kısadır.
    final fillTo = type == DayType.recovery
        ? minutes * 60 * ClinicalRules.recoveryFillShare
        : cap.conservative || (phaseIdx == 0 && cap.tier == Tier.c0)
            ? minutes * 60 * ClinicalRules.gentleFillShare
            : lower;
    // Son seansları zor bulana ekleme yapılmaz; haftanın yapı tahminine girmez.
    if (balance && !hardHeavy && dur() < fillTo) {
      const core = SlotV2(Role.core, {MovementPattern.coreAntiExt, MovementPattern.coreAntiRot, MovementPattern.coreFlex}, optional: true);
      const cardio = SlotV2(Role.conditioning, {MovementPattern.cardio}, optional: true);
      const steady = SlotV2(Role.skill, {MovementPattern.balance}, optional: true);
      final move = SlotV2(Role.mobility, const {MovementPattern.mobility}, areas: t.warmAreas, optional: true);
      final stretch = SlotV2(Role.flexibility, const {MovementPattern.flexibility}, areas: t.coolAreas, optional: true);
      final gentle = t.light || cap.conservative;
      final finish = gentle
          ? [move, stretch, steady, stretch, move, stretch, move]
          : switch (u.primary) {
              Goal.loseWeight || Goal.conditioning => [cardio, core, cardio, core, cardio],
              Goal.buildMuscle => [core, cardio, core, cardio, stretch, move, stretch],
              Goal.posture || Goal.flexibility || Goal.balance => [core, move, steady, cardio, stretch, cardio],
            };
      final most = maxMain + (gentle ? 3 : 1);
      finishing = u.primary == Goal.buildMuscle;
      for (var i = 0; i < finish.length && dur() < fillTo && picks.length < most; i++) {
        final p = fill(finish[i], 3, day + i + 13, finisherRank);
        if (p == null) continue;
        picks.add(p);
        if (dur() > limit || !fitsMax(p.base, 0)) dropPick(p);
      }
      int mostSets(_Pick p) => switch (p.slot.role) {
            Role.conditioning => u.primary == Goal.buildMuscle ? 3 : (cap.tier.index >= Tier.c2.index ? 5 : 4),
            Role.core || Role.skill => 3,
            Role.mobility || Role.flexibility => gentle && type != DayType.recovery ? 3 : 2,
            _ => 0,
          };
      for (var more = true; more && dur() < fillTo;) {
        more = false;
        for (final p in picks) {
          if (dur() >= fillTo || p.sets >= mostSets(p) || !fitsMax(p.base, 1)) continue;
          p.sets++;
          if (dur() > limit) {
            p.sets--;
          } else {
            more = true;
          }
        }
      }
      finishing = false;
    }
    // Hâlâ kısaysa ısınma ve soğuma birer hareket uzar (dolgu değil, günün bölgesi).
    if (dur() < lower && warmN == warm.length) {
      final x = light(MovementPattern.mobility, t.warmAreas, day + 3);
      if (x != null) {
        warm.insert(1, x);
        warmN++;
        if (dur() > limit) {
          warm.removeAt(1);
          warmN--;
        }
      }
    }
    if (dur() < lower && coolN == cool.length) {
      final x = light(MovementPattern.flexibility, t.coolAreas, day + 3);
      if (x != null) {
        cool.insert(0, x);
        coolN++;
        if (dur() > limit) {
          cool.removeAt(0);
          coolN--;
        }
      }
    }

    // ── Odak bölgesi (K-63): yapının sonunda, seçilen sürenin içinde. Odağı olmayan kişide
    // hiçbir şey değişmez; muhafazakâr modda set eklenmez.
    final focusSets = <_Pick, int>{};
    final focused = <_Pick>{};
    if (balancing && !cap.conservative && u.focus.isNotEmpty) {
      final bonus = focusBonus(u.focus.length), groups = focusGroups(u.focus);
      bool trains(_Pick p, String g) =>
          isWorkRole(p.slot.role.name) && (g == 'glutes' ? hipFocusFamilies.contains(p.family) : (setShare(p.base)[g] ?? 0) == 1);
      bool serves(_Pick p) => groups.any((g) => trains(p, g));
      double week(String g) => rest(g) + (todayVol()[g] ?? 0);
      // Eklenen set zaten sayılıdır; üst sınırdaki pay, diğer günlerin tahmini kesilmemiş hareketleri
      // de saydığı içindir.
      bool fitsFocus(Exercise e, int add) => setShare(e).entries.every((x) =>
          week(x.key) + x.value * add <= tg(x.key).max * (groups.contains(x.key) ? 1.25 : 1.5) + (groups.contains(x.key) ? bonus : 0) + 0.01);
      // O kası çalıştıran her gün aynı kısalsa da haftalık alt sınırın altına inmez. Kas hedefi
      // olmayanda ikincil kas hedefinin alt sınırı aranır.
      double floor(String g) => volumeTarget(g, cap.tier, phaseIdx, math.max(muscleW, 0.5)).min;
      bool above(_Pick p, int less) => mainGroups(p.base).every((g) => week(g) - less * serveOf(g) >= floor(g));

      /// Bir set ya da ([slot]) bir hareketlik yer açar: önce bitiriş bölümü, sonra payı rahat olan kaslar.
      bool give({bool slot = false}) {
        final end = lastWhere((p) => p.rank == finisherRank && !serves(p) && (!isWorkRole(p.slot.role.name) || above(p, slot ? p.sets : 1)));
        if (end != null) {
          !slot && end.sets > 2 ? end.sets-- : dropPick(end);
          return true;
        }
        if (!slot) {
          final p = lastWhere((p) => !serves(p) && p.sets > 2 && above(p, 1));
          if (p != null) {
            p.sets--;
            return true;
          }
        }
        final p = lastWhere((p) => !serves(p) && !compoundRole.contains(p.slot.role) && above(p, p.sets));
        if (p == null || picks.length <= 4) return false;
        dropPick(p);
        return true;
      }

      /// [change] süreye sığmazsa her şey eski hâline döner.
      bool attempt(bool Function() change) {
        final was = [for (final p in picks) (p, p.sets)], fams = {...usedFam}, ids = {...usedIds};
        var ok = change();
        while (ok && dur() > limit) {
          ok = give();
        }
        if (ok) return true;
        picks
          ..clear()
          ..addAll([for (final (p, _) in was) p]);
        for (final (p, n) in was) {
          p.sets = n;
        }
        usedFam
          ..clear()
          ..addAll(fams);
        usedIds
          ..clear()
          ..addAll(ids);
        return false;
      }

      _Pick? add(String g) {
        final fams = (g == 'glutes' ? {...hipFocusFamilies} : {...?_famsByGroup[g]})..removeAll(usedFam);
        // Küçük gruba tek eklemli, büyük gruba çok eklemli hareket önce gelir.
        bool compound(String f) => _fam[f]?.any((e) => compoundPatterns.contains(e.pattern)) ?? false;
        for (final big in [majorGroups.contains(g) && g != 'glutes', !(majorGroups.contains(g) && g != 'glutes')]) {
          final fs = {for (final f in fams) if (compound(f) == big) f};
          if (fs.isEmpty) continue;
          final role = g == 'core' ? Role.core : (big ? Role.secondary : Role.accessory);
          final pats = {for (final f in fs) for (final e in _fam[f] ?? const <Exercise>[]) if (e.pattern != null && isWorkPattern(e.pattern!)) e.pattern!};
          final p = fill(SlotV2(role, pats, families: fs, optional: true), 3, day + 19, 6);
          if (p != null) return p;
        }
        return null;
      }

      for (final (n, g) in groups.indexed) {
        final all = [for (var d = 0; d < perWeek; d++) if (dayGroups(weekTypes[d]).isNotEmpty && !dayTemplates[weekTypes[d]]!.light) d];
        final own = [for (final d in all) if (dayGroups(weekTypes[d]).contains(g)) d];
        final days = own.isEmpty ? all : own, k = days.indexOf(day);
        if (k < 0) continue;
        final turn = (k + n) % days.length;
        // Bugün o kası çalıştıran hareket yoksa tek set eklenmez: günlerin yarısına iki setlik hareket gelir.
        var need = picks.any((p) => trains(p, g)) ? focusQuota(bonus, days.length, turn) : (turn < (bonus / 2).ceil() ? 2 : 0);
        bool grow(int most) {
          _Pick? up;
          for (final p in picks) {
            final top = compoundRole.contains(p.slot.role) ? most : most - 1;
            if (trains(p, g) && p.sets < top && fitsFocus(p.base, 1) && (up == null || p.sets < up.sets || (p.sets == up.sets && p.rank < up.rank))) up = p;
          }
          if (up == null || !attempt(() => ++up!.sets > 0)) return false;
          focusSets[up] = (focusSets[up] ?? 0) + 1;
          focused.add(up);
          return true;
        }

        while (need > 0) {
          if (grow(5)) {
            need--;
            continue;
          }
          _Pick? fresh;
          final fits = attempt(() {
            while (picks.length > maxMain) {
              if (!give(slot: true)) return false;
            }
            final p = fresh = add(g);
            if (p == null) return false;
            picks.add(p..sets = 2);
            return trains(p, g) && fitsFocus(p.base, 0);
          });
          if (fits) {
            focused.add(fresh!);
            need -= 2;
            continue;
          }
          // Ailede ikinci hareket yoksa (göğüs) aynı hareket en çok altı sete çıkar.
          if (!grow(6)) break;
          need--;
        }
      }
    }

    // ── 2. geçiş: kişiselleştirme
    final lowEnergy = today.energy == Energy.low;
    final infos = <ItemInfo>[];
    final extraSet = <_Pick>{};
    final returning = <String>{}; // uzun aradan sonra yalnız bu grupların hareketleri hafif
    final shared = <_Pick, Dose>{};
    var slotNo = 0;
    for (final p in picks) {
      final st = stateOf(p.family, p.slot);
      var e = p.base;
      var change = 0;
      final mine = st.currentId == p.base.id && h.prefs.preferred[p.family] != p.base.id;
      final okHere = [for (final x in _fam[p.family]!) if (fits(x, p.slot, allow: p.base.id, anyPattern: !p.slot.patterns.contains(p.base.pattern))) x];
      Exercise? easierOf(Exercise b) {
        final ez = b.easier == null ? null : exercises[b.easier!];
        if (ez != null && ez.family == b.family) {
          if (okHere.contains(ez)) return ez;
          // Alttaki basamak uygun değilse (ör. sandalye yok) merdivende onun altındaki.
          final below = okHere.where((x) => x.id != b.id && _onLadder(x, b)).toList();
          if (below.isNotEmpty) return below.reduce((a, c) => _depth(c) > _depth(a) ? c : a);
        }
        final lowerL = okHere.where((x) => x.level < b.level).toList();
        return lowerL.isEmpty ? null : lowerL.reduce((a, c) => c.level > a.level ? c : a);
      }

      final lighten = canLighten(p.base, st);
      final back = backOf(p.base);
      if (rec.gapDays == 0 && back.gap > 0 && isWorkRole(p.slot.role.name)) returning.addAll(mainGroups(p.base));
      if (mine && ((st.regress && !lighten) || back.shift < 0)) {
        final ez = easierOf(p.base);
        if (ez != null) {
          e = ez;
          change = -1;
        }
      } else if (mine && st.ready && !rec.deload && (!isWeighted(p.base) || p.base.level == 1)) {
        final top = topOf(p.base);
        final up = harderIn(p.family, p.base, p.slot,
            (x) => x.level <= top && !usedIds.contains(x.id) && !sore(x) && (!isWeighted(p.base) || weightedStep(p.base, x)));
        if (up != null) {
          e = up;
          change = 1;
        } else if (!isWeighted(p.base) && phaseIdx > 0 && compoundRole.contains(p.slot.role) && p.sets < 4 && roomFor(p.base, 1)) {
          extraSet.add(p);
        }
      }
      if (e.id != p.base.id) {
        usedIds
          ..remove(p.base.id)
          ..add(e.id);
      }
      final own = change == 0 ? sharedOf(e, p.slot, st) : st;
      Dose doseOf(FamilyState x) {
        final same = change == 0 && x.currentId == e.id;
        var d = doseFor(e, p.slot.role, dctx.copyWithDeload(rec.deload),
            personalTarget: same ? x.nextTarget : null,
            style: same ? x.style : RepStyle.normal,
            reach: same ? roomOf(e, p.slot, x.lastLoad, x.noHeavier).reach : null);
        if (change != 0) d = d.copyWith(target: d.lo); // K-26: yeni basamak aralığın altından
        // Ağır geldiği için inen, daha kolayında en baştan değil aralığın ortasından sürer.
        final lighter = canLighten(e, x) && lighterLoad(e, x, u.dumbbells) != null;
        if ((mine || !identical(x, st)) && x.regress && !x.discomfort && !cap.conservative && back.shift == 0 && (change < 0 || lighter)) {
          d = d.copyWith(target: (d.lo + d.hi) ~/ 2);
        }
        if (rec.deload) d = d.copyWith(target: d.lo);
        final amount = back.factor < 1 ? math.max(1, (d.target * back.factor).round()) : d.target;
        return Dose(sets: d.sets, lo: d.lo, hi: d.hi, target: amount, timed: d.timed, rest: d.rest, style: d.style);
      }

      final d = doseOf(st), mixed = identical(own, st) ? d : doseOf(own);
      var sets = p.sets;
      // Toparlanma: 3+ setli hareketlerde bir set az, hepsinde aralığın altı (K-30).
      if (rec.deload && sets >= 3) sets--;
      if (extraSet.contains(p) && !rec.deload) sets++;
      if (!mayAddSets) sets = math.max(1, sets - (balanceSets[p] ?? 0) - (focusSets[p] ?? 0));
      p
        ..base = e
        ..sets = sets
        ..dose = Dose(sets: sets, lo: d.lo, hi: d.hi, target: d.target, timed: d.timed, rest: d.rest, style: d.style);
      if (!identical(mixed, d)) shared[p] = mixed;
      // Hafif haftada ağırlık artmaz; hak kaybolmaz, haftadan sonra önerilir.
      final lighterWeek = rec.deload && own.loadAdvice == LoadAdvice.heavier;
      // Dambıllı bir üst basamağa geçen, elindeki ağırlıkla başlar.
      final load = !isWeighted(e) ? null : (own.currentId == e.id ? (lighterWeek ? own.lastLoad : suggestedLoad(e, own, u.dumbbells)) : (change > 0 && isWeighted(p.base) ? st.lastLoad : null));
      infos.add(ItemInfo(
        exerciseId: e.id,
        role: p.slot.role.name,
        family: p.family,
        goal: p.slot.goal ?? u.primary,
        min: mixed.lo,
        max: mixed.hi,
        loadKg: load,
        loadAdvice: isWeighted(e) && own.currentId == e.id ? (lighterWeek ? LoadAdvice.same : own.loadAdvice).name : null,
        levelChange: change,
        slot: 'd${day}s${slotNo++}',
      ));
    }

    // Kişiselleştirme süreyi aşarsa set azalır, tekrar değil: kişinin ulaştığı sayı
    // korunur. Sıra: ek set → denge setleri → en az 2'ye kadar set → en sonda gelen
    // yardımcı hareket (en az 4 kalır) → hedefler gerektiği kadar → tek set.
    bool cutSet(bool Function(_Pick) f) {
      final p = lastWhere(f);
      if (p == null) return false;
      p.sets--;
      p.dose = p.dose.copyWith(sets: p.sets);
      return true;
    }

    // Bitiriş bölümü her şeyden önce kısalır: ana iş ondan yer kaybetmez.
    while (dur() > limit) {
      if (cutSet((p) => p.rank == finisherRank && p.sets > 2)) continue;
      final p = lastWhere((p) => p.rank == finisherRank);
      if (p == null) break;
      dropPick(p);
      infos.removeWhere((i) => i.exerciseId == p.base.id);
    }
    while (dur() > limit && cutSet((p) => extraSet.remove(p))) {}
    // Odağa giden setler en son kısalır.
    while (dur() > limit && focused.isNotEmpty && cutSet((p) => !focused.contains(p) && p.sets > 2)) {}
    while (dur() > limit &&
        cutSet((p) {
          final n = balanceSets[p] ?? 0;
          if (n <= 0 || p.sets <= 2) return false;
          balanceSets[p] = n - 1;
          return true;
        })) {}
    while (dur() > limit && cutSet((p) => !compoundRole.contains(p.slot.role) && p.sets > 2)) {}
    while (dur() > limit && cutSet((p) => p.sets > 2)) {}
    while (dur() > limit && picks.length > 4) {
      final p = lastWhere((p) => !compoundRole.contains(p.slot.role) && !servesDeficit(p)) ?? lastWhere((p) => !compoundRole.contains(p.slot.role));
      if (p == null) break;
      dropPick(p);
      infos.removeWhere((i) => i.exerciseId == p.base.id);
    }
    while (dur() > limit) {
      // Tabanın en çok üstünde olandan, gerektiği kadar.
      _Pick? high;
      for (final p in picks) {
        if (p.dose.target > p.dose.lo && (high == null || p.dose.target * high.dose.lo >= high.dose.target * p.dose.lo)) high = p;
      }
      if (high == null) break;
      high.dose = high.dose.copyWith(target: high.dose.target - 1);
    }
    while (dur() > limit && cutSet((p) => p.sets > 1)) {}
    // Başka akıştaki performans en sonda ve yalnız hedefe uygulanır: süre aşılırsa set değil,
    // hedef planın kendi hedefine doğru iner (K-48).
    for (final p in picks) {
      final d = shared[p], mine = p.dose;
      if (d == null) continue;
      Dose at(int target) => Dose(sets: p.sets, lo: d.lo, hi: d.hi, target: target, timed: d.timed, rest: d.rest, style: d.style);
      p.dose = at(d.target);
      while (dur() > limit && p.dose.target > mine.target) {
        p.dose = at(p.dose.target - 1);
      }
      if (dur() > limit) p.dose = mine;
    }
    // Düşük enerji en son: aynı hareketler, bir set az; ilerlemeye sayılmaz (K-34).
    if (lowEnergy) {
      for (final p in picks) {
        p.sets = math.max(1, p.sets - 1);
      }
    }

    // ── Notlar (dürüst açıklama)
    if (cap.conservative) notes.add(const JourneyNote('v2.note.conservative'));
    if (rec.deload) notes.add(JourneyNote(rec.adaptiveDeload ? 'v2.note.adaptiveDeload' : 'v2.note.deload'));
    if (rec.gapDays > 0) notes.add(JourneyNote('v2.note.comeback', ['${rec.gapDays}']));
    if (returning.isNotEmpty) notes.add(JourneyNote('v2.note.comebackMoves', [for (final g in volumeGroups) if (returning.contains(g)) g]));
    if (eased.isNotEmpty) notes.add(JourneyNote('v2.note.otherWork', [for (final g in volumeGroups) if (eased.contains(g)) g]));
    if (lowEnergy) notes.add(const JourneyNote('v2.note.lowEnergy'));
    // Bugün planlanan hedef bloğundan hiçbir hareket sığmadıysa söylenir (kısmi kesme bütçedir).
    for (final (g, days) in [(g2, g2Days), (g3, g3Days)]) {
      if (g != null && days.contains(day) && !picks.any((p) => p.prio > 0 && p.prio < 3 && p.slot.goal == g)) trimmedGoals.add(g);
    }
    if (trimmedGoals.isNotEmpty) notes.add(JourneyNote('v2.note.goalsTrimmed', [for (final g in trimmedGoals) g.name]));
    if (droppedTemplate > 0) notes.add(JourneyNote('v2.note.shortened', ['$droppedTemplate']));
    if (minutes <= 10 && goals.length >= 2 && trimmedGoals.isEmpty) notes.add(const JourneyNote('v2.note.limitedTime'));
    // Haftanın ilk seansında: süre/gün kas hedefinin önerilen alt sınırına yetmiyorsa söylenir.
    if (balancing && day == 0 && muscleW == 1) {
      final tv = todayVol();
      final weekGroups = {for (var d = 0; d < perWeek; d++) ...dayGroups(dayTypeAt(tpl, week, d))};
      // Diğer günler de payını ekleyecek: bugünün eklemesi o günler için de varsayılır.
      // Not için günlerin tamamı sayılır: kısa tahmin eksik gösterir.
      final rest = _shortEstimate(u) ? _weekEstimate(u, h, index, perWeek, at, whole: true).$1 : others;
      double projected(String g) => (rest[g] ?? 0) + (tv[g] ?? 0) + math.max(0, (tv[g] ?? 0) - (today0[g] ?? 0)) * (serve[g] ?? 0);
      final low = [for (final g in volumeGroups) if (majorGroups.contains(g) && weekGroups.contains(g) && math.max(projected(g), real(g) + (tv[g] ?? 0)) < tg(g).min * 0.75) g];
      // Kullanıcının yapabileceği bir şey yoksa not gösterilmez: profildeki süre
      // zaten en uzun seçenekteyse yalnız gün eklemesi önerilir; gün de en
      // fazlaysa not hiç çıkmaz (eylemsiz uyarı kafa karıştırır).
      // Seans zaten süresini doldurmuyorsa eksik olan süre değil ekipmandır (K-43).
      final moreTime = u.minutes < maxProfileMinutes, moreDays = perWeek < 6;
      final spare = SessionBuilder.durationOf(items(picks)) < lower;
      if (low.isNotEmpty && spare) {
        if (!hasLoadedGear) notes.add(JourneyNote('v2.note.volumeLimitedGear', low));
      } else if (low.isNotEmpty && (moreTime || moreDays)) notes.add(JourneyNote(moreTime ? 'v2.note.volumeLimited' : 'v2.note.volumeLimitedDays', low));
    }
    final built = BuiltSession(programId: 'journey', sessionIndex: index, title: dayTypeNames[type]!, items: items(picks));
    if (built.totalSeconds < lower && notes.isEmpty) notes.add(JourneyNote('v2.note.short', ['${(built.totalSeconds / 60).round()}']));

    // Bilgileri son sıraya göre hizala
    final ordered = [for (final it in built.block(BlockKind.main)) infos.firstWhere((i) => i.exerciseId == it.exercise.id)];
    return JourneySession(
      built: built,
      week: week,
      day: day,
      title: dayTypeNames[type]!,
      info: ordered,
      notes: notes,
      deload: rec.deload,
      countsForProgression: !lowEnergy,
    );
  }

  // ───────────── Hareket değiştirme (plan §4.13) ─────────────

  static Role _roleOf(JourneySession s, BuiltItem it) {
    final info = s.infoFor(it.exercise.id);
    if (info != null) {
      for (final r in Role.values) {
        if (r.name == info.role) return r;
      }
    }
    return switch (it.block) {
      BlockKind.warmup => Role.mobility,
      BlockKind.cooldown => Role.flexibility,
      BlockKind.main => isStrengthPattern(it.exercise.pattern) ? Role.primary : Role.mobility,
    };
  }

  /// Rolün kabul ettiği kalıplar (çömelmenin yerine esneme önerilmez).
  static bool _compatible(Role r, BlockKind b, MovementPattern? p) {
    if (p == null) return false;
    if (b == BlockKind.warmup) return p == MovementPattern.mobility || p == MovementPattern.cardio;
    return switch (r) {
      Role.primary || Role.secondary || Role.accessory => isStrengthPattern(p),
      Role.core => coreFamilyPatterns.contains(p),
      Role.conditioning => p == MovementPattern.cardio,
      Role.skill => p == MovementPattern.balance,
      Role.mobility => p == MovementPattern.mobility,
      Role.flexibility => p == MovementPattern.flexibility,
    };
  }

  static double _jac(Set<String> a, Set<String> b) => a.isEmpty && b.isEmpty ? 0 : a.intersection(b).length / a.union(b).length;

  /// [s] seansındaki [exerciseId] yerine geçebilecek güvenli hareketler, en uygun önce.
  /// Puan: birincil/ikincil kaslar, kalıp, aile, rol, seviye, ekipman, "daha sık" tercihi
  /// ve seansın diğer hareketleriyle kas yığılması. Güvenlik süzgeci gevşemez.
  /// [afterDiscomfort]: ağrı sonrası öneri: aynı aile ve daha zor seviye hariç.
  List<SwapOption> alternatives(JourneyUser u, JourneyHistory h, JourneySession s, int index, String exerciseId,
      {Readiness today = Readiness.normal, DateTime? now, bool afterDiscomfort = false}) {
    final it = s.built.items.where((i) => i.exercise.id == exerciseId).firstOrNull;
    if (it == null) return const [];
    final orig = it.exercise;
    final pr = _prepare(u, h, index, today, now ?? DateTime.now());
    final role = _roleOf(s, it);
    final others = s.built.items.where((i) => i.exercise.id != exerciseId).toList();
    final usedIds = {for (final o in others) o.exercise.id};
    final usedFam = {for (final o in others) if (o.exercise.family != null) o.exercise.family!};
    final pg = primaryGroups(orig), sg = secondaryGroups(orig);
    final mainOthers = others.where((o) => o.block == BlockKind.main).toList();
    final dctx = pr.dctx.copyWithDeload(s.deload);
    // Ana bölümde haftalık hacim: hedefin altındaki gruba artı, üst sınırı aşan gruba eksi.
    final muscleW = u.primary == Goal.buildMuscle ? 1.0 : (u.goals.contains(Goal.buildMuscle) ? 0.5 : 0.0);
    final weekVol = <String, double>{};
    if (it.block == BlockKind.main) {
      final perWeek = _perWeek(u);
      weekVol.addAll(_weekEstimate(u, h, index, perWeek, now ?? DateTime.now()).$1);
      volumeOf([for (final o in mainOthers) (o.exercise, o.sets, s.infoFor(o.exercise.id)?.role ?? role.name)]).forEach((g, x) => weekVol[g] = (weekVol[g] ?? 0) + x);
      // Plan dışında da çalışılan grupta son 7 günün gerçek setleri (K-54).
      final today = volumeOf([for (final o in mainOthers) (o.exercise, o.sets, s.infoFor(o.exercise.id)?.role ?? role.name)]);
      for (final g in pr.other?.extra.keys ?? const <String>[]) {
        weekVol[g] = math.max(weekVol[g] ?? 0, pr.other!.week[g]! + (today[g] ?? 0));
      }
    }
    final light = it.block != BlockKind.main || role == Role.mobility || role == Role.flexibility;
    final out = <SwapOption>[];
    for (final e in exercises.values) {
      if (e.id == orig.id || e.manualOnly || e.isBreathing || usedIds.contains(e.id)) continue;
      if (e.family != null && usedFam.contains(e.family)) continue;
      if (!pr.el.safe(e) || e.level > pr.capLevel) continue;
      if (!_compatible(role, it.block, e.pattern)) continue;
      if (afterDiscomfort && (e.family == orig.family || e.level > orig.level)) continue;
      final cg = primaryGroups(e);
      final pj = _jac(pg, cg);
      final samePattern = e.pattern == orig.pattern;
      final sameFamily = e.family != null && e.family == orig.family;
      // Ana bölüm: ortak birincil kas ya da aynı aile. Kaslar ortak değilse yalnız aynı
      // çok eklemli kalıp ve aynı bölge (tek eklemli "yardımcı" kalıbı tek başına yetmez:
      // baldır yerine biceps önerilmez).
      final sameCompound = samePattern && compoundPatterns.contains(e.pattern) && e.areas.any(orig.areas.contains);
      if (it.block == BlockKind.main && !light && pj == 0 && !sameFamily && !sameCompound) continue;
      // Isınma/soğuma/mobilite: aynı tip (mobilite↔mobilite, kardiyo↔kardiyo, esneme↔esneme)
      // ve aynı bölge; ilgisiz bölge önerilmez (çene içe çekme yerine ayak bileği yok).
      if (light && (!samePattern || (orig.areas.isNotEmpty && !e.areas.any(orig.areas.contains)))) continue;
      final reasons = <String>[];
      var sc = 3 * pj + _jac(sg, secondaryGroups(e));
      if (pj > 0) reasons.add('muscles');
      if (samePattern) {
        sc += 2;
        reasons.add('pattern');
      }
      if (sameFamily) {
        sc += 1.5;
        reasons.add('family');
      }
      sc -= 0.6 * (e.level - orig.level).abs() + (e.level > orig.level ? 0.4 : 0);
      if (isLoaded(e) == isLoaded(orig)) sc += 0.5;
      if (h.prefs.moreOften.contains(e.id)) {
        sc += 0.75;
        reasons.add('moreOften');
      }
      final crowd = mainOthers.where((o) => primaryGroups(o.exercise).intersection(cg).isNotEmpty).length;
      if (crowd >= 2) sc -= 0.5 * (crowd - 1);
      if (weekVol.isNotEmpty) {
        final tier = pr.cap.tier, ph = pr.phaseIdx;
        for (final x in setShare(e).entries) {
          if (x.value < 1) continue;
          final t = volumeTarget(x.key, tier, ph, muscleW);
          final v = weekVol[x.key] ?? 0;
          if (v >= t.max) sc -= 1;
          if (muscleW > 0 && v < t.min) sc += 0.3;
        }
      }
      final dose = it.block == BlockKind.main
          ? doseFor(e, role, dctx)
          : Dose(sets: 1, lo: e.dosage.amount, hi: e.dosage.amount, target: e.dosage.amount, timed: e.dosage.type == DosageType.time, rest: 5);
      out.add(SwapOption(e, sc, dose, role, reasons));
    }
    out.sort((a, b) => a.score != b.score ? b.score.compareTo(a.score) : a.exercise.id.compareTo(b.exercise.id));
    return out;
  }

  /// K-20: beceri → ana → ikincil → kondisyon → yardımcı → core → mobilite → esneme.
  /// Devre günlerinde şablon sırası korunur (dönüşümlü kas grupları).
  /// Bitiriş bölümü yuvalarının (K-43) kesme sırası.
  static const finisherRank = 7;

  static List<_Pick> _ordered(List<_Pick> main, bool circuit) {
    if (circuit) return main;
    const rank = {
      Role.skill: 0,
      Role.primary: 1,
      Role.secondary: 2,
      Role.conditioning: 3,
      Role.accessory: 4,
      Role.core: 5,
      Role.mobility: 6,
      Role.flexibility: 7,
    };
    final idx = {for (var i = 0; i < main.length; i++) main[i]: i};
    // Bitiriş bölümünün temposu kuvvetin arasına girmez: gövdeden sonra gelir.
    double at(_Pick p) => p.rank == finisherRank && p.slot.role == Role.conditioning ? 5.5 : rank[p.slot.role]!.toDouble();
    return [...main]..sort((a, b) => at(a) != at(b) ? at(a).compareTo(at(b)) : idx[a]!.compareTo(idx[b]!));
  }
}
