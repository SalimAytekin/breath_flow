/// Evenly Body içerik modeli.
///
/// Kullanıcı HEDEFLERİ ([Goal]) ile egzersiz KATEGORİLERİ ([ExerciseCategory])
/// ayrı kavramlardır: bir hareket birden fazla hedefe hizmet edebilir, ama tek
/// bir aktivite türüne aittir. İçerik `assets/content/body/*.json` dosyalarından
/// okunur; bu sınıflar yalnızca o veriyi temsil eder.
library;

enum Goal { loseWeight, buildMuscle, posture, flexibility, conditioning, balance }

enum ExerciseCategory { cardio, strength, mobility, flexibility, balance, functional, breathing }

/// Hareket kalıbı: Hedef Yolculuğu seans yuvaları bununla doldurulur.
enum MovementPattern {
  squat, lunge, hinge, pushH, pushV, pullH, coreAntiExt, coreAntiRot, coreFlex, carry,
  cardio, mobility, flexibility, balance, breathing, accessory, coreAntiLat;

  static MovementPattern? parse(String? raw) => switch (raw) {
        'squat' => squat, 'lunge' => lunge, 'hinge' => hinge, 'push_h' => pushH, 'push_v' => pushV,
        'pull_h' => pullH, 'core_anti_ext' => coreAntiExt, 'core_anti_rot' => coreAntiRot,
        'core_anti_lat' => coreAntiLat, // yana eğilmeye direnç (Side Plank)
        'core_flex' => coreFlex, 'carry' => carry, 'cardio' => cardio, 'mobility' => mobility,
        'flexibility' => flexibility, 'balance' => balance, 'breathing' => breathing, 'accessory' => accessory,
        _ => null,
      };
}

enum Equipment { none, mat, chair, wall, dumbbell, band, barbell }

/// Onboarding'de sorulan hareket tercihleri. Tıbbi bilgi değildir.
enum MovementPreference { noJumping, noFloor, quiet, kneeFriendly, backFriendly }

enum Position { standing, seated, floor, wall }

enum Experience { newcomer, returning, regular }

/// Kalori tahmininde dinlenme metabolizması için; "belirtmek istemiyorum" iki formülün ortalamasını kullanır.
enum Sex { female, male, unspecified }

/// Odak bölgesi ekranında dönen figür. Yalnız görünüştür; plana girmez.
enum FigureKind {
  woman,
  man;

  /// Bildirilen cinsiyete göre; söylenmediyse erkek (K-64).
  static FigureKind of(Sex? s) => s == Sex.female ? woman : man;
}

/// Kamera koçluğunun bir harekette ne durumda olduğu. Yalnızca [validated]
/// ürün iddiası taşıyabilir; [beta] açıkça "doğrulanmadı" diye gösterilir.
enum CameraStatus { none, inDevelopment, beta, validated }

/// Hassasiyet seçen kullanıcı için hareketin uygunluğu (V2, muhafazakâr):
/// [ok] uygun; [later] başlangıçta (Temel faz) verilmez, sonra yalnızca
/// rahatsızlık bildirilmemişse; [avoid] hiç verilmez. Tedavi protokolü değildir.
enum Suitability { ok, later, avoid }

T _enumByName<T extends Enum>(List<T> values, String name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

List<T> _enumList<T extends Enum>(List<T> values, dynamic raw) {
  if (raw is! List) return <T>[];
  return raw.map((e) => _enumByName(values, e.toString(), values.first)).toList();
}

/// Dile göre metin. Eksik dilde İngilizceye, o da yoksa Türkçeye düşer.
class LText {
  final Map<String, String> values;
  const LText(this.values);

  factory LText.fromJson(dynamic raw) {
    if (raw is String) return LText({'tr': raw, 'en': raw});
    if (raw is Map) return LText(raw.map((k, v) => MapEntry(k.toString(), v.toString())));
    return const LText({});
  }

  String of(String lang) => values[lang] ?? values['en'] ?? values['tr'] ?? '';
  bool get isEmpty => values.isEmpty;
}

class LTextList {
  final Map<String, List<String>> values;
  const LTextList(this.values);

  factory LTextList.fromJson(dynamic raw) {
    if (raw is Map) {
      return LTextList(raw.map((k, v) => MapEntry(k.toString(), (v as List).map((e) => e.toString()).toList())));
    }
    return const LTextList({});
  }

  List<String> of(String lang) => values[lang] ?? values['en'] ?? values['tr'] ?? const [];
}

enum DosageType { reps, time }

/// Ağırlık eklenemeyen hareket nasıl zorlaşır: yavaş iniş, sonra beklemeli.
enum RepStyle { normal, slow, pause }

class Dosage {
  final DosageType type;
  final int amount; // tekrar sayısı ya da saniye
  final bool perSide;
  final int secondsPerRep; // tempo: bir tekrarın yaklaşık süresi
  final RepStyle style;

  const Dosage({required this.type, required this.amount, this.perSide = false, this.secondsPerRep = 3, this.style = RepStyle.normal});

  factory Dosage.fromJson(dynamic raw) {
    final m = raw as Map;
    return Dosage(
      type: m['type'] == 'time' ? DosageType.time : DosageType.reps,
      amount: (m['amount'] as num).toInt(),
      perSide: m['perSide'] == true,
      secondsPerRep: (m['tempo'] as num?)?.toInt() ?? 3,
      style: RepStyle.values.firstWhere((s) => s.name == m['style'], orElse: () => RepStyle.normal),
    );
  }

  Dosage scaled(double factor) => withAmount((amount * factor).round());

  Dosage withAmount(int v) => Dosage(type: type, amount: v < 1 ? 1 : v, perSide: perSide, secondsPerRep: secondsPerRep, style: style);

  /// Tek setin yaklaşık çalışma süresi (saniye).
  int get workSeconds {
    final one = type == DosageType.time ? amount : amount * secondsPerRep;
    return perSide ? one * 2 : one;
  }
}

class CameraSupport {
  final CameraStatus status;
  final String? view; // 'front' | 'side'
  final String? analyzerKey; // native analizör anahtarı
  final List<String> platforms;

  const CameraSupport({this.status = CameraStatus.none, this.view, this.analyzerKey, this.platforms = const []});

  factory CameraSupport.fromJson(dynamic raw) {
    if (raw is! Map) return const CameraSupport();
    return CameraSupport(
      status: _enumByName(CameraStatus.values, raw['status']?.toString() ?? 'none', CameraStatus.none),
      view: raw['view']?.toString(),
      analyzerKey: raw['analyzer']?.toString(),
      platforms: (raw['platforms'] as List?)?.map((e) => e.toString()).toList() ?? const [],
    );
  }
}

class Exercise {
  final String id;
  final LText name;
  final ExerciseCategory category;
  final MovementPattern? pattern;
  final List<Goal> goals;
  final List<String> areas;
  final Position position;
  final List<Equipment> equipment;
  final bool highImpact;
  final int level; // 1 başlangıç, 2 orta, 3 ileri
  final Dosage dosage;

  /// Her tekrarda taraf değişir (ör. ölü böcek): iki taraf tek sette, sırayla yapılır.
  final bool alternates;

  /// Dambıllı hareket kaç dambılla yapılır (1 ya da 2).
  final int dumbbells;
  final LTextList steps;
  final LText cue;
  final LText feel;
  final LTextList mistakes;
  final LText physioNote;

  /// Alet listesine girmeyen ama yapmak için gereken şey (havlu, oturacak yer).
  /// Yalnız bilgi: seçimi ve filtreleri etkilemez.
  final LText requires;
  final String? easier;
  final String? harder;
  final List<MovementPreference> avoidFor;
  final Map<MovementPreference, String> adaptations;
  final String? media; // asset yolu; yoksa geçici görsel çizilir
  final CameraSupport camera;
  final bool reviewed; // fizyoterapist onayı

  /// Yalnız kullanıcı kendisi ekler; yolculuk ve programlar otomatik seçmez.
  final bool manualOnly;

  /// Kütüphaneden kaldırıldı: listede, aramada, programlarda ve otomatik planda
  /// yoktur. Kaydı durur; geçmiş, favoriler ve kişisel seanslar açılmaya devam eder.
  final bool retired;

  /// Kütüphaneye yazıldı ama görseli olmadığı için henüz kimseye gösterilmiyor:
  /// listede, aramada, programlarda ve otomatik planda yoktur.
  final bool hidden;

  // ── Exercise Journey V2 alanları (docs/journey/EXERCISE_JOURNEY_V2_PLAN.md §5.1) ──

  /// Hareket ailesi: aynı görevin varyantları (ör. elbow_flexion, horizontal_push).
  final String? family;

  /// Birincil ve ikincil kas grupları (haftalık hacim ve değiştirme için).
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;

  /// Önerilen ama zorunlu olmayan ekipman (ör. mat).
  final List<Equipment> recommended;

  /// Diz ve bel hassasiyetinde uygunluk.
  final Suitability knee;
  final Suitability back;

  /// Yalnızca V2 motoru otomatik seçer (V1 yolculuğu bu hareketleri görmez).
  final bool v2Only;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    this.pattern,
    required this.goals,
    required this.areas,
    required this.position,
    required this.equipment,
    required this.highImpact,
    required this.level,
    required this.dosage,
    this.alternates = false,
    this.dumbbells = 2,
    required this.steps,
    required this.cue,
    required this.feel,
    required this.mistakes,
    required this.physioNote,
    this.requires = const LText({}),
    this.easier,
    this.harder,
    this.avoidFor = const [],
    this.adaptations = const {},
    this.media,
    this.camera = const CameraSupport(),
    this.reviewed = false,
    this.manualOnly = false,
    this.retired = false,
    this.hidden = false,
    this.family,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.recommended = const [],
    this.knee = Suitability.ok,
    this.back = Suitability.ok,
    this.v2Only = false,
  });

  factory Exercise.fromJson(Map<String, dynamic> j) {
    final adapt = <MovementPreference, String>{};
    final rawAdapt = j['adaptations'];
    if (rawAdapt is Map) {
      rawAdapt.forEach((k, v) {
        adapt[_enumByName(MovementPreference.values, k.toString(), MovementPreference.noJumping)] = v.toString();
      });
    }
    return Exercise(
      id: j['id'] as String,
      name: LText.fromJson(j['name']),
      category: _enumByName(ExerciseCategory.values, j['category'] as String, ExerciseCategory.strength),
      pattern: MovementPattern.parse(j['pattern'] as String?),
      goals: _enumList(Goal.values, j['goals']),
      areas: (j['areas'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      position: _enumByName(Position.values, j['position']?.toString() ?? 'standing', Position.standing),
      equipment: _enumList(Equipment.values, j['equipment'] ?? ['none']),
      highImpact: j['impact'] == 'high',
      level: (j['level'] as num?)?.toInt() ?? 1,
      dosage: Dosage.fromJson(j['dosage']),
      alternates: (j['dosage'] as Map)['alternate'] == true,
      dumbbells: j['dumbbells'] == 1 ? 1 : 2,
      steps: LTextList.fromJson(j['steps']),
      cue: LText.fromJson(j['cue']),
      feel: LText.fromJson(j['feel']),
      mistakes: LTextList.fromJson(j['mistakes']),
      physioNote: LText.fromJson(j['physioNote']),
      requires: LText.fromJson(j['needs']),
      easier: j['easier'] as String?,
      harder: j['harder'] as String?,
      avoidFor: _enumList(MovementPreference.values, j['avoidFor']),
      adaptations: adapt,
      media: j['media'] as String?,
      camera: CameraSupport.fromJson(j['camera']),
      reviewed: j['reviewed'] == true,
      manualOnly: j['manualOnly'] == true || j['retired'] == true || j['hidden'] == true,
      retired: j['retired'] == true,
      hidden: j['hidden'] == true,
      family: j['family'] as String?,
      primaryMuscles: (j['muscles'] is Map ? (j['muscles']['p'] as List?) : null)?.map((e) => e.toString()).toList() ?? const [],
      secondaryMuscles: (j['muscles'] is Map ? (j['muscles']['s'] as List?) : null)?.map((e) => e.toString()).toList() ?? const [],
      recommended: _enumList(Equipment.values, j['recommended']),
      knee: _enumByName(Suitability.values, (j['sensitive'] is Map ? j['sensitive']['knee'] : null)?.toString() ?? 'ok', Suitability.ok),
      back: _enumByName(Suitability.values, (j['sensitive'] is Map ? j['sensitive']['back'] : null)?.toString() ?? 'ok', Suitability.ok),
      v2Only: j['v2'] == true,
    );
  }

  bool needs(Equipment e) => equipment.contains(e);
  bool get isBreathing => category == ExerciseCategory.breathing;
}

class SessionItem {
  final String exerciseId;
  final int? sets;
  final Dosage? dosage;

  /// Bu harekette setler arası dinlenme (sn); yoksa programın dinlenmesi.
  final int? rest;
  const SessionItem({required this.exerciseId, this.sets, this.dosage, this.rest});

  factory SessionItem.fromJson(dynamic raw) {
    if (raw is String) return SessionItem(exerciseId: raw);
    final m = raw as Map;
    return SessionItem(
      exerciseId: m['id'] as String,
      sets: (m['sets'] as num?)?.toInt(),
      dosage: m['dosage'] == null ? null : Dosage.fromJson(m['dosage']),
      rest: (m['rest'] as num?)?.toInt(),
    );
  }
}

class SessionTemplate {
  final String id;
  final LText name;
  final List<SessionItem> warmup;
  final List<SessionItem> main;
  final List<SessionItem> cooldown;

  const SessionTemplate({required this.id, required this.name, this.warmup = const [], required this.main, this.cooldown = const []});

  factory SessionTemplate.fromJson(Map<String, dynamic> j) => SessionTemplate(
        id: j['id'] as String,
        name: LText.fromJson(j['name']),
        warmup: (j['warmup'] as List? ?? const []).map(SessionItem.fromJson).toList(),
        main: (j['main'] as List).map(SessionItem.fromJson).toList(),
        cooldown: (j['cooldown'] as List? ?? const []).map(SessionItem.fromJson).toList(),
      );
}

enum ProgramKind { plan, single }

class Program {
  final String id;
  final ProgramKind kind;
  final LText name;
  final LText tagline;
  final LText description;
  final LText forWhom;
  final List<Goal> goals;
  final int level;
  final int weeks; // tek seanslarda 0
  final int sessionsPerWeek;
  final int targetMinutes;
  final int sets;
  final int restSeconds;
  final List<double> weekFactors;
  final bool premium;
  final int freeWeeks;
  final List<SessionTemplate> sessions;
  final bool featured;

  const Program({
    required this.id,
    required this.kind,
    required this.name,
    required this.tagline,
    required this.description,
    required this.forWhom,
    required this.goals,
    required this.level,
    required this.weeks,
    required this.sessionsPerWeek,
    required this.targetMinutes,
    required this.sets,
    required this.restSeconds,
    required this.weekFactors,
    required this.premium,
    required this.freeWeeks,
    required this.sessions,
    this.featured = false,
  });

  factory Program.fromJson(Map<String, dynamic> j) => Program(
        id: j['id'] as String,
        kind: j['kind'] == 'single' ? ProgramKind.single : ProgramKind.plan,
        name: LText.fromJson(j['name']),
        tagline: LText.fromJson(j['tagline']),
        description: LText.fromJson(j['description']),
        forWhom: LText.fromJson(j['forWhom']),
        goals: _enumList(Goal.values, j['goals']),
        level: (j['level'] as num?)?.toInt() ?? 1,
        weeks: (j['weeks'] as num?)?.toInt() ?? 0,
        sessionsPerWeek: (j['perWeek'] as num?)?.toInt() ?? 1,
        targetMinutes: (j['minutes'] as num?)?.toInt() ?? 10,
        sets: (j['sets'] as num?)?.toInt() ?? 1,
        restSeconds: (j['rest'] as num?)?.toInt() ?? 20,
        weekFactors: (j['weekFactors'] as List?)?.map((e) => (e as num).toDouble()).toList() ?? const [1.0],
        premium: j['premium'] == true,
        freeWeeks: (j['freeWeeks'] as num?)?.toInt() ?? 0,
        sessions: (j['sessions'] as List).map((e) => SessionTemplate.fromJson(e as Map<String, dynamic>)).toList(),
        featured: j['featured'] == true,
      );

  bool get isPlan => kind == ProgramKind.plan;
  int get totalSessions => isPlan ? weeks * sessionsPerWeek : 1;

  /// Haftanın yoğunluk katsayısı (hafta 0'dan başlar).
  double factorForWeek(int week) {
    if (weekFactors.isEmpty) return 1.0;
    return weekFactors[week.clamp(0, weekFactors.length - 1)];
  }

  /// Plan içinde n'inci seansın (0'dan) şablonu.
  SessionTemplate templateFor(int sessionIndex) => sessions[sessionIndex % sessions.length];

  /// Ücretsiz kullanıcı bu seansı açabilir mi? Premium programda yalnız ilk
  /// seans ([doneSessions] 0 iken) ücretsizdir (2026-12 kararı: uzun ücretsiz
  /// dönem yerine tek seansla tanıtım). [freeWeeks] artık kullanılmıyor.
  bool isSessionFree({required int doneSessions}) => !premium || doneSessions == 0;
}
