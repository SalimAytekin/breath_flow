import 'body_models.dart';
import 'journey_v2/performance.dart' show ExerciseLog;
import 'journey_v2/volume.dart' show setShare;

/// Bölge seçiminin kararlı kimliği. Bugün liste, ileride 3D model aynı seçimi okur; kas
/// haritasının çizim kimliklerine ([Exercise.areas]) bağlı değildir. Adlar kayıtlıdır, değişmez.
enum BodyRegion {
  chest,
  shoulders,
  biceps,
  triceps,
  back,
  abs,
  glutes,
  quads,
  hamstrings,
  calves;

  static BodyRegion? parse(Object? raw) => values.where((r) => r.name == raw).firstOrNull;

  /// Haftalık kas hesabındaki karşılığı (bkz. volume.dart).
  String get group => this == abs ? 'core' : name;
}

const _direct = <BodyRegion, Set<String>>{
  BodyRegion.chest: {'chest'},
  BodyRegion.shoulders: {'front_delts', 'side_delts'},
  BodyRegion.biceps: {'biceps'},
  BodyRegion.triceps: {'triceps'},
  BodyRegion.back: {'lats', 'upper_back', 'rear_delts'},
  BodyRegion.abs: {'abs', 'obliques'},
  BodyRegion.glutes: {'glutes', 'glute_med'},
  BodyRegion.quads: {'quads'},
  BodyRegion.hamstrings: {'hamstrings'},
  BodyRegion.calves: {'calves'},
};

/// Hareketin doğrudan çalıştırdığı bölgeler: kartın birincil kasları. Yardımcı kas, ısınma,
/// esneme, kondisyon ve hafif aktivasyon bölgeyi karşılamaz; tek başına bel de Sırt ya da
/// Karın sayılmaz.
Set<BodyRegion> regionsOf(Exercise e) => setShare(e).isEmpty
    ? const {}
    : {for (final r in _direct.entries) if (e.primaryMuscles.any(r.value.contains)) r.key};

/// Yapılan setlerin çalıştırdığı bölgeler: [direct] en çok set yapılandan aza, [helped] yalnız
/// yardım edenler (şınavda triceps). İlerleme'deki haftalık setle aynı hesaptır.
({List<BodyRegion> direct, List<BodyRegion> helped}) workedRegions(Iterable<ExerciseLog> logs, Map<String, Exercise> library) {
  final sets = <String, int>{}, help = <String, double>{};
  for (final l in logs) {
    final e = library[l.exerciseId];
    if (e == null || l.skipped || l.setsDone <= 0) continue;
    setShare(e).forEach((g, w) => w >= 1 ? sets[g] = (sets[g] ?? 0) + l.setsDone : help[g] = (help[g] ?? 0) + w * l.setsDone);
  }
  List<BodyRegion> by(num Function(BodyRegion) n) => BodyRegion.values.where((r) => n(r) > 0).toList()..sort((a, b) => n(b) == n(a) ? a.index - b.index : n(b).compareTo(n(a)));
  return (direct: by((r) => sets[r.group] ?? 0), helped: by((r) => sets.containsKey(r.group) ? 0 : help[r.group] ?? 0));
}

/// Omuzda yalnız arka omzu çalıştıran hareket. Omuz seçimini ancak ön ya da yan omuz hareketi
/// yoksa karşılar ve bu, seansta açıkça yazılır.
bool rearDeltsOnly(Exercise e) => setShare(e).isNotEmpty && e.primaryMuscles.contains('rear_delts') && !regionsOf(e).contains(BodyRegion.shoulders);

/// Bölgeyi çalıştırsa da o bölgenin seansını tek başına kurmayan, yalnız başka hareketlerin
/// yanına gelen teknik çalışma (K-55).
const _sideOnly = <BodyRegion, Set<String>>{
  BodyRegion.glutes: {'pick_up_hinge'},
};

/// Bölge için seçilmeyenler: asıl işi başka bölge, gövde kontrolü ya da günlük harekettir. Kendi
/// işlerinde (karın, tüm vücut, kütüphane) dururlar.
const _notFor = <BodyRegion, Set<String>>{
  BodyRegion.shoulders: {'decline_push_up'},
  BodyRegion.glutes: {'superman', 'standing_bird_dog', 'floor_to_stand'},
  BodyRegion.quads: {'barbell_deadlift', 'floor_to_stand'},
  BodyRegion.hamstrings: {'pick_up_hinge'},
};

/// Doğrudan hareket kalmadığında, kişi kabul ederse bölgenin yerine geçen katkı (K-55). Yardımcı
/// kas etiketinden türetilmez; yalnız bu liste geçerlidir ve doğrudan set sayılmaz.
const _helps = <BodyRegion, Set<String>>{
  BodyRegion.triceps: {'wall_push_up', 'incline_push_up', 'knee_push_up', 'push_up', 'decline_push_up', 'dumbbell_floor_press', 'dumbbell_shoulder_press'},
  BodyRegion.biceps: {'dumbbell_row', 'band_row', 'barbell_row'},
  BodyRegion.hamstrings: {'pick_up_hinge'},
};

/// [e], [r] için seçilebilir mi (arka omuz Omuz'da da seçilir).
bool servesRegion(Exercise e, BodyRegion r) =>
    !(_notFor[r]?.contains(e.id) ?? false) && (regionsOf(e).contains(r) || (r == BodyRegion.shoulders && rearDeltsOnly(e)));

/// [e], [r] seansını tek başına taşıyabilir mi.
bool carriesRegion(Exercise e, BodyRegion r) => servesRegion(e, r) && !(_sideOnly[r]?.contains(e.id) ?? false);

/// [e], doğrudan hareket yokken [r] için izinli katkı mı. Omuzda: sırtla ortak arka omuz çalışması.
bool helpsRegion(Exercise e, BodyRegion r) => r == BodyRegion.shoulders ? rearDeltsOnly(e) : (_helps[r]?.contains(e.id) ?? false);

/// Direnci havludan gelen hareketler: vücut ağırlığı seçimine girmez, havluya izin ister.
/// (Yüzüstü dirsek çekişte havlu yalnız alın desteğidir.)
const towelMoves = {'seated_towel_row', 'towel_pull_apart', 'towel_biceps_curl'};

/// Ağırlığı evdeki eşyadan gelen hareketler (sırt çantası, su şişesi): alet sayılmaz ama
/// "vücut ağırlığı" seçimine de girmez.
const homeLoadMoves = {'backpack_curl', 'bottle_lateral_raise', 'backpack_press'};

/// Aleti olmayan için yazılan hareketler (havlu, sırt çantası, şişe, sandalye) ve yerini tuttukları aletler.
const _standInFor = <String, Set<Equipment>>{
  'towel_biceps_curl': {Equipment.dumbbell, Equipment.barbell, Equipment.band},
  'backpack_curl': {Equipment.dumbbell, Equipment.barbell, Equipment.band},
  'bottle_lateral_raise': {Equipment.dumbbell},
  'backpack_press': {Equipment.dumbbell},
  'chair_pike_push_up': {Equipment.dumbbell},
};

/// Asıl aleti evinde olan kişiye bunlar kendiliğinden verilmez; isterse kendisi ekler.
bool hasRealTool(Exercise e, Set<Equipment> gear) => _standInFor[e.id]?.any(gear.contains) ?? false;

/// Aramada bölgesi: arka omuz Omuz'da, bel Sırt'ta ve gövdede de bulunur. Yalnız arama içindir;
/// haftalık kas hesabına ve kurulan seansa girmez.
Set<BodyRegion> searchRegionsOf(Exercise e) => {
      ...regionsOf(e),
      if (e.primaryMuscles.contains('rear_delts')) BodyRegion.shoulders,
      if (e.primaryMuscles.contains('lower_back')) ...{BodyRegion.back, BodyRegion.abs},
    };

/// Alet listesinde olmayan ama hareketin istediği destek ([Exercise.requires]). Evde olduğu
/// varsayılmaz; kişi "var" derse kullanılır.
enum HomeSupport {
  /// Sağlam ya da ince havlu.
  towel,

  /// Ağırlığı taşıyan, kaymayan destek (masa, tezgâh, bank). Sağlam sandalye de olur.
  lean,

  /// Bandı bağlayacak sağlam nokta.
  anchor;

  static HomeSupport? parse(Object? raw) => values.where((s) => s.name == raw).firstOrNull;
}

abstract final class SupportRules {
  static const _needs = <String, HomeSupport>{
    'towel_pull_apart': HomeSupport.towel,
    'seated_towel_row': HomeSupport.towel,
    'prone_elbow_row': HomeSupport.towel,
    'short_arc_quad': HomeSupport.towel,
    'towel_biceps_curl': HomeSupport.towel,
    'dumbbell_row': HomeSupport.lean,
    'band_row': HomeSupport.anchor,
    'pallof_press': HomeSupport.anchor,
  };

  /// Oturacak sağlam bir yer ister ama alet listesinde sandalye yazmaz.
  static const _seat = {'chin_tuck', 'ankle_circles', 'upper_trap_stretch', 'quad_set'};

  /// Evde bulunması beklenmeyen parça ister (bar pedi, büyük plaka): kendiliğinden seçilmez.
  static const _rare = {'barbell_glute_bridge'};

  /// Her evde olan (duvar, kapı kasası, hafif bir nesne, sırt çantası, su şişesi) ya da alet listesindeki sandalyenin
  /// ayrıntısı: seçimi kısıtlamaz, hareketin yanında yazılır.
  static const common = {'hip_circles', 'dumbbell_calf_raise', 'standing_bird_dog', 'doorway_chest_stretch', 'pick_up_hinge', 'thoracic_extension_chair', ...homeLoadMoves};

  static HomeSupport? supportOf(Exercise e) => _needs[e.id];
  static bool needsSeat(Exercise e) => _seat.contains(e.id);

  static bool met(Exercise e, Set<Equipment> gear, Set<HomeSupport> have) {
    if (_rare.contains(e.id)) return false;
    if (_seat.contains(e.id)) return gear.contains(Equipment.chair);
    final need = _needs[e.id];
    return need == null || have.contains(need) || (need == HomeSupport.lean && gear.contains(Equipment.chair));
  }

  /// İhtiyacı yazılı her kart yukarıdaki listelerden birindedir (testte denetlenir).
  static bool known(Exercise e) => e.requires.isEmpty || _needs.containsKey(e.id) || _seat.contains(e.id) || _rare.contains(e.id) || common.contains(e.id);
}
