/// Body'nin tek seanslık antrenmanı (K-52): bölge, tüm vücut, kondisyon ya da esneme seçilir;
/// seans o günkü süreye ve eldeki alete göre kurulur. Haftalık planı kopyalamaz.
///
/// Saf Dart. Uygunluk ve seviye kişisel planın sınırlarından ([PersonLimits]), doz ve dinlenme
/// [doseFor]'dan, hedef ve ağırlık [ExerciseGoal]'den gelir; burada yalnız hangi hareketin
/// seçileceğine karar verilir. Aynı girdi hep aynı seansı verir.
library;

import 'dart:convert';
import 'dart:math' as math;

import '../../../core/calendar.dart' show daysBetween;
import 'body_models.dart';
import 'body_regions.dart';
import 'exercise_goal.dart';
import 'home_weights.dart' show PlannedLoad, freshPlan;
import 'journey_v2/capacity.dart';
import 'journey_v2/clinical_rules.dart';
import 'journey_v2/day_types.dart' show Role;
import 'journey_v2/dose.dart';
import 'journey_v2/families.dart';
import 'journey_v2/performance.dart';
import 'journey_v2/progression.dart' show familyState;
import 'journey_v2/swap.dart' show SwapOption;
import 'journey_v2/volume.dart';
import 'same_movement.dart';
import 'session_builder.dart';

export 'body_regions.dart';

enum MakerMode {
  region,
  full,
  cardio,
  mobility;

  static MakerMode? parse(Object? name) => _named(MakerMode.values, name);
}

/// Kondisyonun çalışma ve dinlenme süresi (K-07).
enum Tempo { light, medium, high }

/// Esneme ve mobilitede çalışılacak yer.
enum StretchArea { whole, neckShoulders, backTrunk, hips, legs }

T? _named<T extends Enum>(List<T> values, Object? name) => values.where((v) => v.name == name).firstOrNull;

/// Kişinin bu seans için seçtikleri. Seans buradan yeniden kurulabilir: önizleme, değiştirme ve
/// yarım kalan antrenman aynı isteği taşır.
class MakeRequest {
  final MakerMode mode;

  /// Seçim sırasıyla, en çok [maxRegions].
  final List<BodyRegion> regions;
  final int minutes;
  final Set<Equipment> equipment;

  /// Kişinin "var" dediği destekler; söylenmeyen varsayılmaz.
  final Set<HomeSupport> supports;

  /// Eldeki dambıl sayısı. Tekse iki dambıl isteyen hareket seçilmez; ayarlanabilir oluşu
  /// sayıyı değiştirmez.
  final int dumbbells;
  final Tempo tempo;
  final bool noJump;
  final StretchArea area;

  const MakeRequest({
    required this.mode,
    this.regions = const [],
    required this.minutes,
    this.equipment = const {Equipment.none},
    this.supports = const {},
    this.dumbbells = 1,
    this.tempo = Tempo.medium,
    this.noJump = false,
    this.area = StretchArea.whole,
  });

  static const maxRegions = 3;

  /// Üç bölgede bundan kısa seçilirse "20 dk seçebilirsin" denir (engel değildir).
  static const roomyMinutes = 20;
  static const minuteOptions = [10, 15, 20, 30, 45], stretchMinutes = [5, 10, 15, 20];

  bool get wantsMoreTime => mode == MakerMode.region && regions.length == maxRegions && minutes < roomyMinutes;

  MakeRequest copyWith({
    MakerMode? mode,
    List<BodyRegion>? regions,
    int? minutes,
    Set<Equipment>? equipment,
    Set<HomeSupport>? supports,
    int? dumbbells,
    Tempo? tempo,
    bool? noJump,
    StretchArea? area,
  }) =>
      MakeRequest(
        mode: mode ?? this.mode,
        regions: regions ?? this.regions,
        minutes: minutes ?? this.minutes,
        equipment: equipment ?? this.equipment,
        supports: supports ?? this.supports,
        dumbbells: dumbbells ?? this.dumbbells,
        tempo: tempo ?? this.tempo,
        noJump: noJump ?? this.noJump,
        area: area ?? this.area,
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        if (regions.isNotEmpty) 'regions': [for (final r in regions) r.name],
        'min': minutes,
        'gear': [for (final e in equipment) e.name]..sort(),
        if (supports.isNotEmpty) 'have': [for (final s in supports) s.name]..sort(),
        'db': dumbbells,
        if (mode == MakerMode.cardio) 'tempo': tempo.name,
        if (noJump) 'noJump': true,
        if (mode == MakerMode.mobility) 'area': area.name,
      };

  static MakeRequest? fromJson(Object? j) {
    if (j is! Map) return null;
    final mode = MakerMode.parse(j['mode']);
    if (mode == null || j['min'] is! num) return null;
    List<Object?> list(Object? v) => v is List ? v : const [];
    return MakeRequest(
      mode: mode,
      regions: list(j['regions']).map(BodyRegion.parse).nonNulls.toList(),
      minutes: (j['min'] as num).toInt(),
      equipment: list(j['gear']).map((e) => _named(Equipment.values, e)).nonNulls.toSet(),
      supports: list(j['have']).map(HomeSupport.parse).nonNulls.toSet(),
      dumbbells: j['db'] == 2 ? 2 : 1,
      tempo: _named(Tempo.values, j['tempo']) ?? Tempo.medium,
      noJump: j['noJump'] == true,
      area: _named(StretchArea.values, j['area']) ?? StretchArea.whole,
    );
  }

  /// Aynı seçim mi (geri dönüşte seans değişmesin diye).
  String get key => jsonEncode(toJson());
}

/// Kişinin sınırları ve kayıtları. [log] bütün akışlardan, eskiden yeniye.
class MakerPerson {
  final PersonLimits limits;
  final List<ExerciseLog> log;

  /// Evdeki dambılların kilosu; bilinmiyorsa boş.
  final List<double> dumbbells;
  final Map<String, PlannedLoad> planned;
  final ExercisePrefs prefs;
  const MakerPerson({required this.limits, this.log = const [], this.dumbbells = const [], this.planned = const {}, this.prefs = const ExercisePrefs()});
}

/// Uygun hareketin neden olmadığı: alet, bugünkü seviye ya da kişinin ayarları ve ağrı bildirimi.
enum MakerReason { gear, level, settings }

enum MakerFixKind { gear, support, pair, minutes, remove }

/// Sorunu gerçekten çözdüğü denenerek görülmüş değişiklik; [to] çözen istektir.
class MakerFix {
  final MakerFixKind kind;
  final MakeRequest to;
  final Equipment? gear;
  final HomeSupport? support;
  final BodyRegion? region;
  const MakerFix(this.kind, this.to, {this.gear, this.support, this.region});
}

enum MakerIssueKind {
  /// Bölge için uygun hareket yok.
  noMove,

  /// Seçilen bölgelerin karşılığı aynı tek hareket.
  sameMove,

  /// Her bölgeye bir hareket bu süreye sığmıyor.
  tooShort,

  /// Tüm vücut için yalnız bacak ya da yalnız üst vücut hareketi var.
  halfBody,

  /// Kondisyon ya da esneme için uygun hareket yok.
  empty,
}

/// Seansın kurulamama nedeni. Seçim sessizce değiştirilmez; kişiye sorulur.
class MakerIssue {
  final MakerIssueKind kind;
  final List<BodyRegion> regions;
  final MakerReason reason;
  final List<MakerFix> fixes;

  /// [MakerIssueKind.halfBody]: uygun bacak hareketi yok; değilse yalnız bacak var.
  final bool noLegs;
  const MakerIssue(this.kind, {this.regions = const [], this.reason = MakerReason.gear, this.fixes = const [], this.noLegs = false});

  Iterable<MakerFix> of(Iterable<MakerFixKind> kinds) => fixes.where((f) => kinds.contains(f.kind));
}

enum BodyPart { legs, push, pull }

enum MakerNoteKind {
  /// Uygun hareket azaldığı için seans seçilen süreden kısa.
  short,

  /// Bölgelere bir seansta yeterli set kondu; süre bu yüzden kısa.
  enough,

  /// Omuz için yalnız arka omuz hareketi var.
  rearDelts,

  /// Tüm vücutta eksik kalan yön ([MakerNote.missing]).
  missing,
}

class MakerNote {
  final MakerNoteKind kind;
  final BodyPart? missing;

  /// Eksiği gideren aletler (denenmiş).
  final List<MakerFix> fixes;
  const MakerNote(this.kind, {this.missing, this.fixes = const []});
}

class MadeSession {
  final MakeRequest request;

  /// Kurulan seans; seçim karşılanamıyorsa null.
  final BuiltSession? session;
  final Map<String, Role> roles;
  final List<MakerIssue> issues;
  final List<MakerNote> notes;
  const MadeSession(this.request, {this.session, this.roles = const {}, this.issues = const [], this.notes = const []});
}

/// Bir bölgede bir günde yapılan doğrulanmış set sayısı.
typedef RegionWork = ({BodyRegion region, DateTime at, int sets});

/// Kaydın gerçekten yapılmış, tekrarı bilinen çalışma setleri.
int workSetsOf(ExerciseLog l) => l.skipped ? 0 : (l.sets.isEmpty ? l.setsDone : l.sets.where((s) => s.verified).length);

/// Bugün ve önceki iki takvim gününde çalışılan bölgeler, yeniden eskiye. Yalnız bilgi verir;
/// toparlanma tahmini değildir ve seçimi engellemez.
List<RegionWork> recentRegionWork(Iterable<ExerciseLog> log, Map<String, Exercise> exercises, DateTime now, {int days = 2}) {
  final sets = <(BodyRegion, DateTime), int>{};
  for (final l in log) {
    final ago = daysBetween(l.at, now), e = exercises[l.exerciseId], n = workSetsOf(l);
    if (ago < 0 || ago > days || e == null || n == 0) continue;
    for (final r in regionsOf(e)) {
      final k = (r, DateTime(l.at.year, l.at.month, l.at.day));
      sets[k] = (sets[k] ?? 0) + n;
    }
  }
  return [for (final e in sets.entries) (region: e.key.$1, at: e.key.$2, sets: e.value)]..sort((a, b) => b.at.compareTo(a.at));
}

/// [among] içinde en uzun süredir çalışılmayan bölge ve son günü. Kaydı olmayan bölge için bir
/// şey söylenmez; son günlerde hepsi çalışıldıysa null.
({BodyRegion region, DateTime at})? longestIdleRegion(Iterable<ExerciseLog> log, Map<String, Exercise> exercises, DateTime now, Iterable<BodyRegion> among) {
  final last = <BodyRegion, DateTime>{};
  for (final l in log) {
    final e = exercises[l.exerciseId];
    if (e == null || workSetsOf(l) == 0 || l.at.isAfter(now)) continue;
    for (final r in regionsOf(e)) {
      if (last[r] == null || l.at.isAfter(last[r]!)) last[r] = l.at;
    }
  }
  final idle = [for (final r in among) if (last[r] != null && daysBetween(last[r]!, now) > 2) (region: r, at: last[r]!)]
    ..sort((a, b) => a.at.compareTo(b.at));
  return idle.firstOrNull;
}

/// Isınma ve soğuma, seçilen çalışmaya göre; ilk uygun olan alınır.
const _warmFor = <BodyRegion, List<String>>{
  BodyRegion.chest: ['arm_circles', 'wall_angel', 'shoulder_roll'],
  BodyRegion.shoulders: ['arm_circles', 'shoulder_roll', 'wall_angel'],
  BodyRegion.biceps: ['arm_circles', 'wrist_mobility', 'shoulder_roll'],
  BodyRegion.triceps: ['arm_circles', 'wrist_mobility', 'shoulder_roll'],
  BodyRegion.back: ['cat_cow', 'seated_cat_cow', 'standing_trunk_rotation', 'scapular_retraction'],
  BodyRegion.abs: ['cat_cow', 'standing_pelvic_tilt', 'standing_trunk_rotation'],
  BodyRegion.glutes: ['hip_circles', 'hip_hinge_drill', 'standing_pelvic_tilt'],
  BodyRegion.quads: ['hip_circles', 'ankle_circles', 'hip_hinge_drill'],
  BodyRegion.hamstrings: ['hip_hinge_drill', 'hip_circles'],
  BodyRegion.calves: ['ankle_circles', 'hip_circles'],
};
const _coolFor = <BodyRegion, List<String>>{
  BodyRegion.chest: ['doorway_chest_stretch'],
  BodyRegion.shoulders: ['doorway_chest_stretch', 'upper_trap_stretch'],
  BodyRegion.biceps: ['doorway_chest_stretch', 'side_bend_stretch'],
  BodyRegion.triceps: ['doorway_chest_stretch', 'side_bend_stretch'],
  BodyRegion.back: ['childs_pose', 'side_bend_stretch', 'seated_forward_fold'],
  BodyRegion.abs: ['side_bend_stretch', 'childs_pose'],
  BodyRegion.glutes: ['figure_four_stretch', 'hip_flexor_stretch', 'childs_pose'],
  BodyRegion.quads: ['standing_quad_stretch', 'hip_flexor_stretch'],
  BodyRegion.hamstrings: ['hamstring_stretch', 'seated_forward_fold', 'calf_stretch'],
  BodyRegion.calves: ['calf_stretch'],
};
const _lowerRegions = {BodyRegion.glutes, BodyRegion.quads, BodyRegion.hamstrings, BodyRegion.calves};

/// Isınmada nabzı yükselten hafif hareket.
const _pulse = ['march_in_place', 'step_jack'];

const _areasOf = <StretchArea, Set<String>>{
  StretchArea.neckShoulders: {'neck', 'shoulders'},
  StretchArea.backTrunk: {'upper_back', 'spine', 'back', 'lower_back', 'sides'},
  StretchArea.hips: {'hips', 'pelvis', 'glutes'},
  StretchArea.legs: {'hamstrings', 'quads', 'calves', 'ankles'},
};

/// Tüm vücudun yuvaları, öncelik sırasıyla: önce bacak, itiş, çekiş; süre kaldıkça menteşe,
/// gövde ve yeniden büyük hareketler.
const _legs = {MovementPattern.squat, MovementPattern.lunge},
    _push = {MovementPattern.pushH, MovementPattern.pushV},
    _pull = {MovementPattern.pullH},
    _hinge = {MovementPattern.hinge},
    _small = {MovementPattern.accessory};
const _fullSlots = [_legs, _push, _pull, _hinge, coreFamilyPatterns, _legs, _push, _pull, coreFamilyPatterns, _small, _hinge];

const _light = {MovementPattern.mobility, MovementPattern.flexibility};

class _Pick {
  final Exercise e;
  final Role role;

  /// Seanstaki sırası (küçük önce): büyük hareketler, tek eklemliler, gövde.
  final int rank;
  Dose dose;
  _Pick(this.e, this.role, this.dose, this.rank);

  int get sets => dose.sets;
  set sets(int v) => dose = dose.copyWith(sets: v);
  BuiltItem get item => BuiltItem(exercise: e, block: BlockKind.main, sets: sets, dosage: dose.dosageOf(e), restSeconds: dose.rest);
}

class SessionMaker {
  final Map<String, Exercise> exercises;
  final MakeRequest q;
  final MakerPerson who;
  final DateTime now;

  SessionMaker(this.exercises, this.q, this.who, this.now) {
    var i = 0;
    for (final e in exercises.values) {
      _order[e.id] = i++;
    }
    final last = <String, (int, Exercise)>{};
    for (final l in who.log) {
      final e = exercises[l.exerciseId], f = e?.family;
      if (e == null || l.skipped || l.discomfort || l.setsDone == 0 || l.at.isAfter(now)) continue;
      final ago = daysBetween(l.at, now);
      _ago[e.id] = math.min(_ago[e.id] ?? ago, ago);
      (_days[e.id] ??= {}).add(ago);
      for (final r in regionsOf(e)) {
        if (_led[r] == null || _led[r]!.$1 > ago) _led[r] = (ago, e.id);
      }
      if (f == null || ago >= ClinicalRules.gapLong) continue;
      if (l.fullyDone) _reached[f] = math.max(_reached[f] ?? 0, e.level);
      if (last[f] == null || last[f]!.$1 > ago) last[f] = (ago, e);
    }
    for (final MapEntry(key: f, value: (_, e)) in last.entries) {
      _rung[f] = _nextRung(e);
    }
  }

  /// İçerikteki sıra: eşitlikte temel hareket önce gelir.
  final _order = <String, int>{};

  /// Hareket kaç gün önce yapıldı ve hangi günlerde.
  final _ago = <String, int>{};
  final _days = <String, Set<int>>{};

  /// Ailede son dört haftada tam yapılmış en yüksek seviye.
  final _reached = <String, int>{};

  /// Bölgenin son çalışıldığı günde ilk yapılan hareket: ağırlığı izlenen temel hareket odur.
  final _led = <BodyRegion, (int, String)>{};

  /// Ailede bugün aranan basamak ([_nextRung]); hiç yapılmadıysa yok.
  final _rung = <String, Exercise>{};

  PersonLimits get _p => who.limits;
  Capacity get _cap => _p.dose.cap;

  late final Eligibility _el = _p.safe.within(BuildContextData(
    preferences: {..._p.safe.ctx.preferences, if (q.noJump) MovementPreference.noJumping},
    equipment: q.equipment,
    intensityStep: _p.safe.ctx.intensityStep,
  ));

  /// Hareket bu seansta kullanılabilir mi: kişinin sınırları, o günkü alet, dambıl sayısı ve
  /// söylediği destek. Değiştirme ve kolaylaştırma da bundan geçer.
  bool fits(Exercise e) => _el.safe(e) && e.level <= _levelFor(e) && _gearFits(e);

  bool _gearFits(Exercise e) => SupportRules.met(e, q.equipment, q.supports) && (!e.equipment.contains(Equipment.dumbbell) || e.dumbbells <= q.dumbbells);

  int _levelFor(Exercise e) => math.max(_p.level, _reached[e.family] ?? 0);

  /// Ailenin son yapıldığı günde ilk hareketi; kişisel planın artış kuralıyla (K-25) hazırsa
  /// sıradaki, art arda ağır geldiyse önceki basamak. Ağırlıklı harekette basamak yerine ağırlık
  /// değişir ([ExerciseGoal]); yalnız başlangıç basamağından yine ağırlıklı olana geçilir.
  Exercise _nextRung(Exercise e) {
    final st = familyState(e.family!, [for (final l in who.log) if (l.exerciseId == e.id) l], exercises, (e, style, reach) {
      final d = doseFor(e, roleOf(e, first: true), _p.dose, style: style, reach: reach);
      return (d.lo, math.max(d.lo, math.min(d.hi, ExerciseGoal.sessionTop(e))));
    });
    final up = st.ready, heavy = isWeighted(e);
    if (heavy ? !(up && e.level == 1) : !(up || st.regress)) return e;
    final seen = {e.id};
    String? link(Exercise x) => up ? x.harder : x.easier;
    for (var x = exercises[link(e) ?? '']; x != null && x.family == e.family && seen.add(x.id); x = exercises[link(x) ?? '']) {
      if (fits(x) && isWeighted(x) == heavy) return x;
    }
    return e;
  }

  /// Hareketin bugünkü hedefi ve önerilen ağırlığı.
  ExerciseGoal goalOf(Exercise e) => ExerciseGoal.forSession(e, who.log, goal: _p.dose.goal, dumbbells: who.dumbbells, now: now);

  /// Aynı aile içinde daha kolayı; bu seansa uygun olan ilk basamak.
  Exercise? easierOf(Exercise e) {
    final seen = {e.id};
    for (var x = exercises[e.easier ?? '']; x != null && seen.add(x.id); x = exercises[x.easier ?? '']) {
      if (fits(x)) return x;
    }
    return null;
  }

  // ───────────── Sıralama ─────────────

  int _depth(Exercise e) {
    var d = 0;
    final seen = {e.id};
    for (var x = exercises[e.easier ?? '']; x != null && x.family == e.family && seen.add(x.id); x = exercises[x.easier ?? '']) {
      d++;
    }
    return d;
  }

  /// Bölgeyi ne kadar hedef aldığı (küçük önce): asıl hedefi bu bölge olan çok eklemli hareket,
  /// sonra yardımcılar ve tutuşlar. [_weak]: bölgeyi yalnız ucundan çalıştırır; başka hareket
  /// kalmadıysa girer.
  static int _focus(BodyRegion r, Exercise e) {
    final first = e.primaryMuscles.first, main = compoundPatterns.contains(e.pattern) && e.dosage.type == DosageType.reps;
    if (e.pattern == MovementPattern.carry) return _weak;
    return switch (r) {
      BodyRegion.chest => 0,
      BodyRegion.shoulders => rearDeltsOnly(e) ? _weak : (first == 'chest' ? 2 : (main ? 0 : 1)),
      BodyRegion.back => e.primaryMuscles.contains('lats') ? 0 : 1,
      BodyRegion.abs => e.primaryMuscles.contains('abs') ? 0 : 1,
      BodyRegion.glutes => first == 'glutes' ? 0 : (first == 'hamstrings' ? 1 : (first == 'lower_back' ? _weak : 2)),
      BodyRegion.quads => first != 'quads' ? _weak : (main ? (e.pattern == MovementPattern.squat ? 0 : 1) : 2),
      _ => first == 'forearms' || e.pattern == MovementPattern.coreAntiExt ? 1 : 0,
    };
  }

  static const _weak = 3;

  int _liked(Exercise e) => who.prefs.preferred.values.contains(e.id) ? 0 : (who.prefs.moreOften.contains(e.id) ? 1 : 2);

  /// Ailede aranan seviye; hiç yapmadığı ailede başlangıcı.
  int _want(Exercise e) => _rung[e.family]?.level ?? _p.freshLevel;
  int _gap(Exercise e) => (e.level - _want(e)).abs();

  /// Kişiye bugün zor gelecek basamak: başka uygun hareket yoksa gelir.
  int _early(Exercise e) => e.level > _want(e) ? 1 : 0;

  /// Seviyeye ve ailedeki basamağa yakınlık; sonra o hareketin kaç gün yapıldığı (temel hareket
  /// değişmesin). Yapılmamış ailede kişisel planın başlangıç kuralı.
  List<int> _suits(Exercise e) {
    final rung = _rung[e.family], depth = _depth(e);
    final start = _cap.conservative || _cap.tier == Tier.c0 ? 0 : (_cap.tier == Tier.c1 ? 1 : 9);
    return [
      _early(e),
      _gap(e),
      _cap.tier.index >= Tier.c2.index ? -e.level : e.level,
      rung == null ? 0 : (depth - _depth(rung)).abs(),
      -(_days[e.id]?.length ?? 0),
      (depth - start).abs(),
      -depth,
      _order[e.id]!,
    ];
  }

  /// Ağırlığı izlenen temel hareket yerinde kalır; başlangıç basamağından sırası gelince çıkılır.
  int _keeps(BodyRegion r, Exercise e) => _led[r]?.$2 == e.id && isWeighted(e) && (_rung[e.family]?.id == e.id || e.level > 1) ? 0 : 1;

  static int _compare(List<int> a, List<int> b) {
    for (var i = 0; i < a.length && i < b.length; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return a.length.compareTo(b.length);
  }

  List<Exercise> _sorted(Iterable<Exercise> l, List<int> Function(Exercise) by) {
    final keys = {for (final e in l) e: by(e)};
    return keys.keys.toList()..sort((a, b) => _compare(keys[a]!, keys[b]!));
  }

  /// Diz hassasiyetine özgü hafif hareketler yalnız o kişilere gelir (K-19).
  bool get _rehab => _cap.conservative || _el.ctx.preferences.contains(MovementPreference.kneeFriendly);
  late final List<Exercise> _able = [for (final e in exercises.values) if (fits(e) && (_rehab || !rehabFamilies.contains(e.family))) e];

  /// Bölgenin uygun hareketleri, temel hareket olmaya en uygun önce. Arka omuz hareketi Omuz'da
  /// en sondadır.
  late final Map<BodyRegion, List<Exercise>> _pools = {};
  List<Exercise> poolOf(BodyRegion r) => _pools[r] ??= _sorted(
        [for (final e in _able) if (regionsOf(e).contains(r) || (r == BodyRegion.shoulders && rearDeltsOnly(e))) e],
        (e) => [_liked(e), _focus(r, e), if (r != BodyRegion.abs) isLoaded(e) ? 0 : 1, _keeps(r, e), ..._suits(e)],
      );

  /// Bu aletle seçilebilir (en az bir uygun hareketi olan) bölgeler.
  List<BodyRegion> get selectable => [for (final r in BodyRegion.values) if (poolOf(r).isNotEmpty) r];

  // ───────────── Doz ─────────────

  ExerciseLog? _lastResult(String id) =>
      who.log.where((l) => l.exerciseId == id && !l.skipped && !l.discomfort && (l.sets.isNotEmpty || l.loadKg != null)).lastOrNull;

  static Role roleOf(Exercise e, {bool first = false}) => switch (e.pattern) {
        MovementPattern.cardio => Role.conditioning,
        MovementPattern.mobility => Role.mobility,
        MovementPattern.flexibility => Role.flexibility,
        final p when coreFamilyPatterns.contains(p) => Role.core,
        final p when compoundPatterns.contains(p) => first ? Role.primary : Role.secondary,
        _ => Role.accessory,
      };

  Dose _dose(Exercise e, Role role) {
    // Esneme ve eklem hareketi kartın dozunda kalır: kuvvetin tekrar ve ağırlık artışı burada yok.
    if (_light.contains(e.pattern)) {
      final n = e.dosage.amount;
      return Dose(sets: 1, lo: n, hi: n, target: n, timed: e.dosage.type == DosageType.time, rest: ClinicalRules.restMobility);
    }
    // Kondisyonun süresi ve dinlenmesi seçilen tempodan gelir.
    if (role == Role.conditioning) {
      final d = doseFor(e, role, DoseContext(goal: Goal.conditioning, phaseIndex: q.tempo.index, cap: const Capacity(Tier.c1, 1)));
      return d.timed ? d : d.copyWith(rest: ClinicalRules.interval(q.tempo.index).$2);
    }
    final g = goalOf(e);
    final d = doseFor(e, role, _p.dose, style: g.style), t = g.targetFor(freshPlan(who.planned[e.id], _lastResult(e.id)));
    return Dose(sets: d.sets, lo: math.min(d.lo, t), hi: math.max(d.hi, t), target: t, timed: d.timed, rest: d.rest, style: g.style);
  }

  static const _leastSets = 2;

  int _mostSets(_Pick p) => switch (p.role) {
        Role.conditioning => _cap.tier.index >= Tier.c2.index ? 5 : 4,
        Role.primary || Role.secondary => _p.dose.phaseIndex > 0 ? 4 : 3,
        Role.mobility || Role.flexibility => 2,
        _ => 3,
      };

  // ───────────── Seansın kurulması ─────────────

  int get _limit => q.minutes * 60 + ClinicalRules.durationGraceSeconds;

  Exercise? _firstOf(List<String> ids, Set<String> used) => ids.map((id) => exercises[id]).nonNulls.where((e) => !used.contains(e.id) && fits(e)).firstOrNull;

  static BuiltItem _side(Exercise e, BlockKind b) => BuiltItem(exercise: e, block: b, sets: 1, dosage: e.dosage, restSeconds: 5);

  MadeSession make({LText title = const LText({})}) {
    final r = switch (q.mode) {
      MakerMode.region => _regions(),
      MakerMode.full => _full(),
      MakerMode.cardio => _cardio(),
      MakerMode.mobility => _mobility(),
    };
    final s = r.session;
    return s == null || title.isEmpty ? r : MadeSession(q, session: BuiltSession(title: title, items: s.items), roles: r.roles, notes: r.notes);
  }

  MadeSession _regions() {
    if (q.regions.isEmpty) return MadeSession(q);
    final none = [for (final r in q.regions) if (poolOf(r).isEmpty) r];
    if (none.isNotEmpty) {
      return MadeSession(q, issues: [
        for (final r in none)
          MakerIssue(MakerIssueKind.noMove, regions: [r], reason: _reasonFor(r), fixes: [
            ..._gearFixes((m) => m.poolOf(r).isNotEmpty),
            if (q.regions.length > 1) _without(r),
          ]),
      ]);
    }
    final base = _bases();
    if (base == null) {
      return MadeSession(q, issues: [
        MakerIssue(MakerIssueKind.sameMove, regions: q.regions, fixes: [
          ..._gearFixes((m) => m._bases() != null),
          for (final r in q.regions)
            if (_with(_without(r).to)._bases() != null) _without(r),
        ]),
      ]);
    }
    final plan = _fill(base, warm: _warmUp(), cool: _coolDown(), next: _nextForRegions);
    if (plan == null) {
      return MadeSession(q, issues: [
        MakerIssue(MakerIssueKind.tooShort, regions: q.regions, fixes: [
          ..._longer(),
          if (q.regions.length > 1)
            for (final r in q.regions)
              if (_with(_without(r).to).make().session != null) _without(r),
        ]),
      ]);
    }
    return _done(plan, [if (_onlyRear(plan.items)) const MakerNote(MakerNoteKind.rearDelts)]);
  }

  SessionMaker _with(MakeRequest to) => SessionMaker(exercises, to, who, now);
  MakerFix _without(BodyRegion r) => MakerFix(MakerFixKind.remove, q.copyWith(regions: [for (final x in q.regions) if (x != r) x]), region: r);

  /// Seçimin sığdığı ilk daha uzun süre; yoksa boş.
  List<MakerFix> _longer() => [
        for (final m in MakeRequest.minuteOptions)
          if (m > q.minutes && _with(q.copyWith(minutes: m)).make().session != null) MakerFix(MakerFixKind.minutes, q.copyWith(minutes: m)),
      ].take(1).toList();

  /// Tek başına eklenince [ok] olan alet ve destekler. İki dambıl gerekiyorsa öyle söylenir.
  List<MakerFix> _gearFixes(bool Function(SessionMaker m) ok) {
    final out = <MakerFix>[];
    for (final g in const [Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell]) {
      if (q.equipment.contains(g)) continue;
      final to = q.copyWith(equipment: {...q.equipment, g});
      if (ok(_with(to))) {
        out.add(MakerFix(MakerFixKind.gear, to, gear: g));
      } else if (g == Equipment.dumbbell && q.dumbbells < 2 && ok(_with(to.copyWith(dumbbells: 2)))) {
        out.add(MakerFix(MakerFixKind.pair, to.copyWith(dumbbells: 2), gear: g));
      }
    }
    if (q.equipment.contains(Equipment.dumbbell) && q.dumbbells < 2 && ok(_with(q.copyWith(dumbbells: 2)))) {
      out.add(MakerFix(MakerFixKind.pair, q.copyWith(dumbbells: 2), gear: Equipment.dumbbell));
    }
    for (final s in HomeSupport.values) {
      final to = q.copyWith(supports: {...q.supports, s});
      if (!q.supports.contains(s) && ok(_with(to))) out.add(MakerFix(MakerFixKind.support, to, support: s));
    }
    return out;
  }

  static const _allGear = {Equipment.none, Equipment.wall, Equipment.chair, Equipment.dumbbell, Equipment.band, Equipment.barbell};

  MakerReason _reasonFor(BodyRegion r) {
    final m = _with(q.copyWith(equipment: _allGear, supports: HomeSupport.values.toSet(), dumbbells: 2));
    if (m.poolOf(r).isNotEmpty) return MakerReason.gear;
    return exercises.values.any((e) => regionsOf(e).contains(r) && m._el.safe(e)) ? MakerReason.level : MakerReason.settings;
  }

  /// Her bölgeye ayrı bir temel hareket: aynı hareket iki bölgenin tek karşılığı olamaz. En az
  /// ödün veren eşleme aranır; yoksa null.
  List<_Pick>? _bases() {
    List<Exercise>? best;
    var cost = 1 << 30;
    void walk(int i, List<Exercise> got, int sum) {
      if (sum >= cost) return;
      if (i == q.regions.length) {
        best = List.of(got);
        cost = sum;
        return;
      }
      final pool = poolOf(q.regions[i]);
      for (var k = 0; k < pool.length; k++) {
        if (!_joins(pool[k], got)) continue;
        walk(i + 1, [...got, pool[k]], sum + k);
      }
    }

    walk(0, const [], 0);
    return best == null ? null : [for (final e in best!) _pick(e, first: true)];
  }

  _Pick _pick(Exercise e, {bool first = false}) {
    final role = roleOf(e, first: first);
    return _Pick(e, role, _dose(e, role), switch (role) { Role.primary => 0, Role.secondary => _onlyEdge(e) ? 2 : 1, Role.accessory => 2, Role.core => 3, _ => 0 });
  }

  /// Seçilen bölgelerin hepsini yalnız ucundan çalıştırıyor (ör. Omuz'da arka omuz).
  bool _onlyEdge(Exercise e) => q.mode == MakerMode.region && q.regions.every((r) => !_serves(e, r) || _focus(r, e) >= _weak);

  /// Aynı hareket (başka aletle de olsa) bir kez, aynı aileden en çok iki.
  static bool _joins(Exercise e, Iterable<Exercise> with_) =>
      !SameMovement.isIn(e, with_.map((x) => x.id)) && (e.family == null || with_.where((x) => x.family == e.family).length < 2);

  // Isınma ve soğuma, öncelik sırasıyla; süre yetmezse sondan kısalır.
  List<Exercise> _side2(List<List<String>> lists, Set<String> used, int most) {
    final out = <Exercise>[];
    for (final ids in lists) {
      if (out.length >= most) break;
      final e = _firstOf(ids, {...used, for (final x in out) x.id});
      if (e != null && out.every((x) => x.family != e.family)) out.add(e);
    }
    return out;
  }

  List<Exercise> _warmUp() {
    final first = q.regions.first;
    final other = q.regions.where((r) => _lowerRegions.contains(r) != _lowerRegions.contains(first)).firstOrNull;
    return _side2([
      _warmFor[first]!,
      if (q.minutes >= 15) _pulse,
      if (other != null && q.minutes >= MakeRequest.roomyMinutes) _warmFor[other]!,
    ], const {}, 3);
  }

  List<Exercise> _coolDown() => _side2([for (final r in q.regions) _coolFor[r]!], const {}, q.minutes >= MakeRequest.roomyMinutes ? 2 : 1);

  /// Sıradaki ek hareket: en az hareketi olan, sonra bu hafta en az çalışılan bölgeye.
  Exercise? _nextForRegions(List<_Pick> main, bool Function(Exercise) ok) {
    int count(BodyRegion r) => main.where((p) => _serves(p.e, r)).length;
    final week = _weekSets;
    final order = _sortedRegions((r) => [count(r), week[r] ?? 0, q.regions.indexOf(r)]);
    for (final r in order) {
      final e = _extra(poolOf(r), (e) => _focus(r, e), main, ok);
      if (e != null) return e;
    }
    return null;
  }

  static bool _serves(Exercise e, BodyRegion r) => regionsOf(e).contains(r) || (r == BodyRegion.shoulders && rearDeltsOnly(e));

  List<BodyRegion> _sortedRegions(List<int> Function(BodyRegion) by) => [...q.regions]..sort((a, b) => _compare(by(a), by(b)));

  /// Bölge başına son yedi günün doğrulanmış setleri.
  late final Map<BodyRegion, int> _weekSets = () {
    final out = <BodyRegion, int>{};
    for (final w in recentRegionWork(who.log, exercises, now, days: 6)) {
      out[w.region] = (out[w.region] ?? 0) + w.sets;
    }
    return out;
  }();

  /// [pool]'dan bir ek hareket: önce kullanılmamış aile, kişinin seviyesi ve bölgeye uygunluk;
  /// eşdeğerlerde en uzun süredir yapılmayan (ikincil hareketler çeşitlensin).
  Exercise? _extra(Iterable<Exercise> pool, int Function(Exercise) focus, List<_Pick> main, bool Function(Exercise) ok) {
    final have = [for (final p in main) p.e];
    return _sorted(
      [for (final e in pool) if (_joins(e, have)) e],
      (e) => [
        _liked(e),
        focus(e) >= _weak ? 1 : 0,
        _early(e),
        have.any((x) => x.family != null && x.family == e.family) ? 1 : 0,
        _gap(e),
        focus(e),
        -math.min(_ago[e.id] ?? 999, 999),
        isLoaded(e) ? 0 : 1,
        ..._suits(e),
      ],
    ).where(ok).firstOrNull;
  }

  /// Bir seansta tek kas grubuna düşen en çok set: kişinin kademesindeki haftalık üst sınır.
  /// Tek bölgeye 45 dakika seçen yeni başlayana 20 set yüklenmez.
  bool _overGroup(List<_Pick> main) {
    final v = volumeOf([for (final p in main) (p.e, p.sets, Role.primary.name)]);
    return v.values.any((sets) => sets > volumeTarget('chest', _cap.tier, _p.dose.phaseIndex, 1).max + 0.01);
  }

  /// Seansı süreye sığdırır: [base] kesin girer, [sets] ile başlar; önce ek hareketler
  /// ([next]), kalan süreye setler gelir. [base] en az set ve ısınmayla sığmıyorsa null.
  _Plan? _fill(List<_Pick> base, {int sets = 3, required List<Exercise> warm, required List<Exercise> cool, required Exercise? Function(List<_Pick> main, bool Function(Exercise) ok) next}) {
    final plan = _Plan([...warm], [...cool], [...base]);
    bool over() => plan.seconds > _limit;
    for (final p in base) {
      p.sets = math.min(p.sets, sets);
    }
    while (over() && plan.warm.length > 1) {
      plan.warm.removeLast();
    }
    while (over() && plan.cool.length > 1) {
      plan.cool.removeLast();
    }
    for (final p in plan.main.reversed) {
      while (over() && p.sets > _leastSets) {
        p.sets--;
      }
    }
    if (over()) plan.cool.clear();
    if (over()) return null;

    final most = ClinicalRules.maxMainExercises(q.minutes);
    while (plan.main.length < most) {
      _Pick? added;
      var full = false;
      next(plan.main, (e) {
        final p = _pick(e);
        final trial = [...plan.main, p];
        while ((plan.secondsWith(trial) > _limit || _overGroup(trial)) && p.sets > _leastSets) {
          p.sets--;
        }
        if (_overGroup(trial)) full = true;
        if (plan.secondsWith(trial) > _limit || _overGroup(trial)) return false;
        added = p;
        return true;
      });
      plan.full = plan.full || full;
      if (added == null) break;
      plan.main.add(added!);
    }
    for (var more = true; more;) {
      more = false;
      for (final p in plan.main) {
        if (p.sets >= _mostSets(p)) continue;
        p.sets++;
        final heavy = _overGroup(plan.main);
        if (heavy) plan.full = true;
        if (heavy || plan.seconds > _limit) {
          p.sets--;
        } else {
          more = true;
        }
      }
    }
    return plan;
  }

  MadeSession _done(_Plan plan, [List<MakerNote> notes = const []]) {
    final items = plan.items;
    final short = SessionBuilder.durationOf(items) < q.minutes * 60 * ClinicalRules.durationLowerShare;
    return MadeSession(
      q,
      session: BuiltSession(title: const LText({}), items: items),
      roles: {for (final p in plan.main) p.e.id: p.role},
      notes: [...notes, if (short) MakerNote(plan.full ? MakerNoteKind.enough : MakerNoteKind.short)],
    );
  }

  // ───────────── Tüm vücut ─────────────

  static int _slotFocus(Set<MovementPattern> slot, Exercise e) => switch (e.pattern) {
        MovementPattern.pushV => 1,
        MovementPattern.pullH => _focus(BodyRegion.back, e),
        MovementPattern.squat || MovementPattern.lunge => _focus(BodyRegion.quads, e),
        MovementPattern.hinge => e.family == 'back_extension' ? 1 : 0,
        MovementPattern.accessory => 0,
        _ => _focus(BodyRegion.abs, e),
      };

  List<Exercise> _slot(Set<MovementPattern> patterns) => _sorted(
        [for (final e in _able) if (patterns.contains(e.pattern) && setShare(e).isNotEmpty) e],
        (e) => [_liked(e), _slotFocus(patterns, e), if (patterns != coreFamilyPatterns) isLoaded(e) ? 0 : 1, ..._suits(e)],
      );

  static const _partOf = {BodyPart.legs: _legs, BodyPart.push: _push, BodyPart.pull: _pull};

  MadeSession _full() {
    final missing = [for (final p in BodyPart.values) if (_slot(_partOf[p]!).isEmpty) p];
    bool whole(SessionMaker m) => m._slot(_legs).isNotEmpty && (m._slot(_push).isNotEmpty || m._slot(_pull).isNotEmpty);
    if (!whole(this)) {
      return MadeSession(q, issues: [MakerIssue(MakerIssueKind.halfBody, reason: _gearFixes(whole).isEmpty ? MakerReason.settings : MakerReason.gear, fixes: _gearFixes(whole), noLegs: missing.contains(BodyPart.legs))]);
    }
    final base = <_Pick>[];
    for (final p in BodyPart.values) {
      final e = _slot(_partOf[p]!).where((e) => _joins(e, base.map((x) => x.e))).firstOrNull;
      if (e != null) base.add(_pick(e, first: true));
    }
    var slot = BodyPart.values.length;
    final plan = _fill(
      base,
      sets: _leastSets,
      warm: _side2([const ['hip_circles', 'hip_hinge_drill'], if (q.minutes >= 15) _pulse, if (q.minutes >= 20) const ['arm_circles', 'shoulder_roll']], const {}, 3),
      cool: _side2(const [['standing_quad_stretch', 'hip_flexor_stretch'], ['doorway_chest_stretch', 'childs_pose']], const {}, q.minutes >= 20 ? 2 : 1),
      next: (main, ok) {
        while (slot < _fullSlots.length) {
          final patterns = _fullSlots[slot++];
          final e = _extra(_slot(patterns), (e) => _slotFocus(patterns, e), main, ok);
          if (e != null) return e;
        }
        return null;
      },
    );
    if (plan == null) return MadeSession(q, issues: [MakerIssue(MakerIssueKind.tooShort, fixes: _longer())]);
    return _done(plan, [
      for (final p in missing) MakerNote(MakerNoteKind.missing, missing: p, fixes: _gearFixes((m) => m._slot(_partOf[p]!).isNotEmpty)),
    ]);
  }

  // ───────────── Kondisyon ─────────────

  /// Yalnız kondisyon kartları. Hafif tempoda başlangıç seviyesi ve süreyle yapılanlar.
  List<Exercise> get _cardioPool => [
        for (final e in _able)
          if (e.pattern == MovementPattern.cardio && (q.tempo != Tempo.light || (e.level == 1 && e.dosage.type == DosageType.time))) e,
      ];

  /// Hafifte sıçramasızlar, yüksekte daha zorlular önce. Sıçramadan sonra, varsa sıçramasız
  /// bir hareket gelir: eklemler arada dinlenir.
  int _pace(Exercise e, List<_Pick> main) {
    final hard = e.level + (e.highImpact ? 1 : 0), again = main.isNotEmpty && main.last.e.highImpact && e.highImpact ? _weak : 0;
    return again + switch (q.tempo) { Tempo.light => math.min(hard, _weak - 1), Tempo.medium => 0, Tempo.high => _weak - 1 - math.min(hard, _weak) };
  }

  MadeSession _cardio() {
    final warm = _side2([if (q.tempo != Tempo.light) _pulse, const ['hip_circles', 'arm_circles'], if (q.minutes >= 15) const ['arm_circles', 'shoulder_roll']], const {}, 2);
    final pool = [for (final e in _cardioPool) if (!warm.contains(e)) e];
    final first = _extra(pool, (e) => _pace(e, const []), const [], (_) => true);
    if (first == null) return MadeSession(q, issues: [MakerIssue(MakerIssueKind.empty, reason: MakerReason.settings, fixes: _gearFixes((m) => m._cardioPool.length > 1))]);
    final plan = _fill(
      [_pick(first)],
      warm: warm,
      cool: _side2(const [['calf_stretch', 'standing_quad_stretch'], ['standing_quad_stretch', 'hip_flexor_stretch']], const {}, q.minutes >= 20 ? 2 : 1),
      next: (main, ok) => _extra(pool, (e) => _pace(e, main), main, ok),
    );
    // Tek hareketin iki turu en kısa seçeneğe de sığar.
    return plan == null ? MadeSession(q, issues: const [MakerIssue(MakerIssueKind.tooShort)]) : _done(plan);
  }

  // ───────────── Esneme ve mobilite ─────────────

  List<Exercise> _stretchPool(StretchArea a) {
    int at(Exercise e) => a == StretchArea.whole ? 0 : e.areas.indexWhere(_areasOf[a]!.contains);
    return _sorted([for (final e in _able) if (_light.contains(e.pattern) && at(e) >= 0) e], (e) => [_liked(e), at(e), _order[e.id]!]);
  }

  /// Sırayla: bölgeler dönüşümlü (tüm vücutta), her bölgede bir eklem hareketi, bir esneme.
  List<Exercise> get _stretchOrder {
    final areas = q.area == StretchArea.whole ? [for (final a in StretchArea.values) if (a != StretchArea.whole) a] : [q.area];
    final left = {for (final a in areas) a: _stretchPool(a)};
    final out = <Exercise>[], turn = {for (final a in areas) a: 0};
    bool take(StretchArea a, {required bool newFamily}) {
      final kinds = turn[a]!.isEven ? const [MovementPattern.mobility, MovementPattern.flexibility] : const [MovementPattern.flexibility, MovementPattern.mobility];
      for (final k in kinds) {
        for (final e in left[a]!) {
          if (e.pattern != k || out.contains(e) || !_joins(e, out) || (newFamily && out.any((x) => x.family == e.family))) continue;
          out.add(e);
          turn[a] = turn[a]! + 1;
          return true;
        }
      }
      return false;
    }

    for (final fresh in const [true, false]) {
      for (var more = true; more;) {
        more = false;
        for (final a in areas) {
          more = take(a, newFamily: fresh) || more;
        }
      }
    }
    return out;
  }

  MadeSession _mobility() {
    final plan = _Plan([], [], []);
    for (final e in _stretchOrder) {
      final p = _pick(e);
      if (plan.main.length < 8 && plan.secondsWith([...plan.main, p]) <= _limit) plan.main.add(p);
    }
    if (plan.main.isEmpty) return MadeSession(q, issues: [MakerIssue(MakerIssueKind.empty, reason: MakerReason.settings, fixes: _gearFixes((m) => m._stretchOrder.isNotEmpty))]);
    // İkinci tur: esnetmede toplam süre önemlidir (K-09), önce onlar.
    for (final k in const [MovementPattern.flexibility, MovementPattern.mobility]) {
      for (final p in plan.main.where((p) => p.e.pattern == k)) {
        p.sets = 2;
        if (plan.seconds > _limit) p.sets = 1;
      }
    }
    // Önce eklem hareketleri, sonra tutarak esneme.
    plan.main.sort((a, b) => a.e.pattern == b.e.pattern ? 0 : (a.e.pattern == MovementPattern.mobility ? -1 : 1));
    return _done(plan);
  }

  /// Bu istekle gerçekten dolan süreler. Esnemede kartların dozuna göre hesaplanır.
  List<int> get minuteChoices {
    if (q.mode != MakerMode.mobility) return MakeRequest.minuteOptions;
    final all = [
      for (final m in MakeRequest.stretchMinutes)
        if ((_with(q.copyWith(minutes: m)).make().session?.totalSeconds ?? 0) >= m * 60 * ClinicalRules.durationLowerShare) m,
    ];
    return all.isEmpty ? [MakeRequest.stretchMinutes.first] : all;
  }

  // ───────────── Hareket değiştirme ─────────────

  /// Seçilen bölgelerin hepsinin [main] içinde ayrı bir hareketi var mı.
  bool _covers(List<Exercise> main) {
    bool walk(int i, Set<String> used) {
      if (i == q.regions.length) return true;
      final r = q.regions[i], direct = main.any((e) => regionsOf(e).contains(r));
      return main.any((e) => !used.contains(e.id) && (direct ? regionsOf(e).contains(r) : _serves(e, r)) && walk(i + 1, {...used, e.id}));
    }

    return walk(0, const {});
  }

  /// [s] seansındaki [id] yerine geçebilecekler, en uygun önce. Uygunluk, aile sınırı, seçilen
  /// bölgeler ve süre yeniden doğrulanır; "zıplamasız" burada da geçerlidir.
  /// [afterDiscomfort]: ağrı sonrası; aynı aile, aynı hareket ve daha zoru önerilmez.
  List<SwapOption> alternatives(BuiltSession s, String id, {bool afterDiscomfort = false}) {
    final it = s.items.where((x) => x.exercise.id == id && x.block == BlockKind.main).firstOrNull;
    if (it == null) return const [];
    final from = it.exercise, others = [for (final x in s.items) if (x.block == BlockKind.main && x.exercise.id != id) x.exercise];
    final sides = {for (final x in s.items) if (x.block != BlockKind.main) x.exercise.id};
    final mine = [for (final r in q.regions) if (_serves(from, r)) r];
    final slot = _fullSlots.where((p) => p.contains(from.pattern)).firstOrNull;
    final direct = others.any((e) => regionsOf(e).contains(BodyRegion.shoulders)) || regionsOf(from).contains(BodyRegion.shoulders);
    bool task(Exercise e) => switch (q.mode) {
          MakerMode.region => mine.any((r) => regionsOf(e).contains(r) || (r == BodyRegion.shoulders && !direct && rearDeltsOnly(e))) && _covers([...others, e]),
          MakerMode.full => slot != null && slot.contains(e.pattern) && setShare(e).isNotEmpty,
          MakerMode.cardio => _cardioPool.contains(e),
          MakerMode.mobility => _light.contains(e.pattern) && (q.area == StretchArea.whole ? e.areas.any(from.areas.contains) : e.areas.any(_areasOf[q.area]!.contains)),
        };
    final out = <SwapOption>[];
    for (final e in _able) {
      if (e.id == id || sides.contains(e.id) || !_joins(e, others) || !task(e)) continue;
      if (afterDiscomfort && (e.family == from.family || SameMovement.isIn(e, [id]) || e.level > from.level)) continue;
      final role = roleOf(e);
      final p = _Pick(e, role, _dose(e, role).copyWith(sets: it.sets), 0);
      int seconds() => SessionBuilder.durationOf([for (final x in s.items) x.exercise.id == id && x.block == BlockKind.main ? p.item : x]);
      while (seconds() > math.max(_limit, s.totalSeconds) && p.sets > math.min(_leastSets, it.sets)) {
        p.sets--;
      }
      if (seconds() > math.max(_limit, s.totalSeconds)) continue;
      final same = primaryGroups(e).intersection(primaryGroups(from)).length / math.max(1, primaryGroups(e).union(primaryGroups(from)).length);
      final pattern = e.pattern == from.pattern;
      out.add(SwapOption(
        e,
        3 * same + (pattern ? 2 : 0) + (isLoaded(e) == isLoaded(from) ? 0.5 : 0) - 0.6 * (e.level - from.level).abs() - (e.level > from.level ? 0.4 : 0),
        p.dose,
        role,
        [if (same > 0) 'muscles', if (pattern) 'pattern'],
      ));
    }
    return out..sort((a, b) => a.score != b.score ? b.score.compareTo(a.score) : _order[a.exercise.id]!.compareTo(_order[b.exercise.id]!));
  }

  /// [id] yerine [o]: seansın geri kalanı ve yeri değişmez.
  MadeSession swap(MadeSession m, String id, SwapOption o) {
    final s = m.session;
    if (s == null) return m;
    final items = [
      for (final it in s.items)
        it.block == BlockKind.main && it.exercise.id == id
            ? BuiltItem(exercise: o.exercise, block: BlockKind.main, sets: o.dose.sets, dosage: o.dose.dosageOf(o.exercise), restSeconds: o.dose.rest)
            : it,
    ];
    return MadeSession(
      q,
      session: BuiltSession(title: s.title, items: items),
      roles: {for (final e in m.roles.entries) if (e.key != id) e.key: e.value, o.exercise.id: o.role},
      notes: [
        if (_onlyRear(items)) const MakerNote(MakerNoteKind.rearDelts),
        for (final n in m.notes) if (n.kind != MakerNoteKind.rearDelts) n,
      ],
    );
  }

  /// Omuz seçildi ama seansta yalnız arka omuz hareketi var.
  bool _onlyRear(List<BuiltItem> items) =>
      q.regions.contains(BodyRegion.shoulders) && !items.any((i) => i.block == BlockKind.main && regionsOf(i.exercise).contains(BodyRegion.shoulders));
}

class _Plan {
  final List<Exercise> warm, cool;
  final List<_Pick> main;

  /// Set sınırına gelindiği için hareket ya da set eklenmedi.
  bool full = false;
  _Plan(this.warm, this.cool, this.main);

  List<BuiltItem> _items(List<_Pick> main) {
    final idx = {for (var i = 0; i < main.length; i++) main[i]: i};
    final order = [...main]..sort((a, b) => a.rank != b.rank ? a.rank.compareTo(b.rank) : idx[a]!.compareTo(idx[b]!));
    return [
      for (final e in warm) SessionMaker._side(e, BlockKind.warmup),
      for (final p in order) p.item,
      for (final e in cool) SessionMaker._side(e, BlockKind.cooldown),
    ];
  }

  List<BuiltItem> get items => _items(main);
  int get seconds => secondsWith(main);
  int secondsWith(List<_Pick> main) => SessionBuilder.durationOf(_items(main));
}
