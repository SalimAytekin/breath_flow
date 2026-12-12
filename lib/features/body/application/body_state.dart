import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/device_only_store.dart';

import '../domain/checkpoint.dart';
import '../domain/custom_session.dart';
import '../domain/energy.dart';
import '../domain/body_models.dart';
import '../domain/journey.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/session_builder.dart';

Map<String, int> _sorted(Map<String, int> m) => {for (final k in m.keys.toList()..sort()) k: m[k]!};

T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// Onboarding'de öğrenilen, kişiselleştirme için kullanılan bilgiler.
/// Tıbbi bilgi tutulmaz.
class BodyProfile extends ChangeNotifier {
  static const _key = 'evenly_body_profile_v1';

  List<Goal> goals = [];
  Experience experience = Experience.newcomer;
  int activeDays = 0; // şu an haftada kaç gün hareket ediyor: 0, 1 (1–2), 3 (3+)
  int minutes = 10;
  int daysPerWeek = 3;
  /// Kullanıcının seçtiği antrenman günleri (1 = Pazartesi), sıralı. Boşsa
  /// [daysPerWeek] için önerilen günler kullanılır.
  List<int> trainingDays = [];
  Set<Equipment> equipment = {Equipment.none};
  Set<MovementPreference> preferences = {};
  bool onboardingDone = false;
  bool voiceGuide = true;
  bool loaded = false;
  /// Vücut bilgilerinin hesapta saklanmasına açık rıza (varsayılan hayır).
  bool metricsConsent = false;

  /// Vücut ölçüleri: kalori tahmini ve yolculuk için. Analytics'e asla girmez.
  /// Hesap yedeğine yalnızca kullanıcı [metricsConsent] ile açık rıza verirse
  /// girer (KVKK: sağlık verisi); aksi hâlde yalnızca bu cihazda kalır.
  double? weightKg;
  int? heightCm;
  int? birthYear;
  Sex? sex;

  /// Kilo vermek hedefinde isteğe bağlı hedef kilo; yalnızca cihazda.
  double? targetWeightKg;
  static const _weightKey = 'evenly_body_weight_v1';
  static const _metricsKey = 'evenly_body_metrics_v1';

  /// Kilo geçmişi (gün başına bir kayıt, eskiden yeniye). Kilo gibi yalnızca
  /// bu cihazda; hesap yedeğine ve Analytics'e girmez.
  final List<WeightEntry> weightLog = [];
  static const _weightLogKey = 'evenly_body_weight_log_v1';
  static const weightLogCap = 400;

  int? get age => birthYear == null ? null : DateTime.now().year - birthYear!;

  EnergyBasis get energyBasis => EnergyBasis(kg: weightKg, heightCm: heightCm, age: age, sex: sex);

  /// Son değişiklik zamanı; hesap yedeğinde yeni olan kazanır.
  DateTime? updatedAt;

  late final Future<void> ready;

  BodyProfile() {
    ready = _load();
  }

  BuildContextData buildContext({int intensityStep = 0}) =>
      BuildContextData(preferences: preferences, equipment: equipment, intensityStep: intensityStep);

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw != null) _apply(jsonDecode(raw) as Map<String, dynamic>);
      weightKg = prefs.getDouble(_weightKey);
      final log = prefs.getString(_weightLogKey);
      if (log != null) {
        weightLog
          ..clear()
          ..addAll((jsonDecode(log) as List).whereType<Map>().map((e) => WeightEntry.fromJson(Map<String, dynamic>.from(e))).whereType<WeightEntry>());
      }
      final m = prefs.getString(_metricsKey);
      if (m != null) {
        final j = jsonDecode(m) as Map<String, dynamic>;
        heightCm = (j['height'] as num?)?.toInt();
        birthYear = (j['birthYear'] as num?)?.toInt();
        sex = j['sex'] == null ? null : _byName(Sex.values, j['sex'] as String, Sex.unspecified);
        targetWeightKg = (j['target'] as num?)?.toDouble();
      }
    } catch (e) {
      if (kDebugMode) debugPrint('BodyProfile load: $e');
    }
    loaded = true;
    notifyListeners();
  }

  void _apply(Map<String, dynamic> j) {
    goals = (j['goals'] as List? ?? []).map((e) => _byName(Goal.values, e as String, Goal.posture)).toList();
    experience = _byName(Experience.values, j['experience'] as String?, Experience.newcomer);
    activeDays = (j['activeDays'] as num?)?.toInt() ?? 0;
    minutes = (j['minutes'] as num?)?.toInt() ?? 10;
    daysPerWeek = (j['daysPerWeek'] as num?)?.toInt() ?? 3;
    trainingDays = [
      for (final d in (j['trainingDays'] as List? ?? const []))
        if (d is num && d >= 1 && d <= 7) d.toInt(),
    ]..sort();
    equipment = (j['equipment'] as List? ?? ['none'])
        .map((e) => _byName(Equipment.values, e as String, Equipment.none))
        .toSet();
    preferences = (j['preferences'] as List? ?? [])
        .map((e) => _byName(MovementPreference.values, e as String, MovementPreference.noJumping))
        .toSet();
    onboardingDone = j['done'] == true;
    voiceGuide = j['voice'] != false;
    metricsConsent = j['metricsConsent'] == true;
    updatedAt = j['updatedAt'] is String ? DateTime.tryParse(j['updatedAt'] as String) : null;
  }

  /// Antrenman günleri: seçilenler (gün sayısıyla tutarlıysa) ya da önerilen.
  List<int> get weekdays =>
      trainingDays.length == daysPerWeek ? List.unmodifiable(trainingDays) : JourneyPlanner.defaultWeekdays(daysPerWeek);

  /// Hesap yedeği ve cihazdaki kayıt için biçim.
  Map<String, dynamic> toBackup() => {
        'goals': goals.map((e) => e.name).toList(),
        'experience': experience.name,
        'activeDays': activeDays,
        'minutes': minutes,
        'daysPerWeek': daysPerWeek,
        if (trainingDays.isNotEmpty) 'trainingDays': trainingDays,
        'equipment': equipment.map((e) => e.name).toList(),
        'preferences': preferences.map((e) => e.name).toList(),
        'done': onboardingDone,
        'voice': voiceGuide,
        if (metricsConsent) 'metricsConsent': true,
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  /// Hesap yedeği: [toBackup] ve rıza varsa vücut bilgileri ile kilo geçmişi.
  Map<String, dynamic> toCloud() => {
        ...toBackup(),
        if (metricsConsent)
          'metrics': {
            if (weightKg != null) 'kg': weightKg,
            if (heightCm != null) 'height': heightCm,
            if (birthYear != null) 'birthYear': birthYear,
            if (sex != null) 'sex': sex!.name,
            if (targetWeightKg != null) 'target': targetWeightKg,
            'log': weightLog.map((e) => e.toJson()).toList(),
          },
      };

  /// Hesaptan gelen profili uygular; rıza varsa vücut bilgilerini de alır.
  /// Kilo geçmişi gün gün birleşir (iki cihazın kayıtları kaybolmaz).
  Future<void> applyCloud(Map<String, dynamic> j) async {
    _apply(j);
    final m = j['metrics'];
    if (metricsConsent && m is Map) {
      weightKg = (m['kg'] as num?)?.toDouble() ?? weightKg;
      heightCm = (m['height'] as num?)?.toInt() ?? heightCm;
      birthYear = (m['birthYear'] as num?)?.toInt() ?? birthYear;
      if (m['sex'] is String) sex = _byName(Sex.values, m['sex'] as String, Sex.unspecified);
      targetWeightKg = (m['target'] as num?)?.toDouble();
      for (final e in (m['log'] as List? ?? const []).whereType<Map>()) {
        final w = WeightEntry.fromJson(Map<String, dynamic>.from(e));
        if (w != null && !weightLog.any((x) => _sameDay(x.at, w.at))) addWeightEntry(weightLog, w);
      }
      await _persistMetrics();
    }
    await _persist();
  }

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  /// Vücut bilgilerinin hesapta saklanması için rıza ver / geri al. Geri
  /// alınınca sonraki eşitlemede hesaptaki kopya silinir (yedek yeniden yazılır).
  Future<void> setMetricsConsent(bool v) async {
    if (metricsConsent == v) return;
    metricsConsent = v;
    await save();
  }

  Future<void> _persistMetrics() async {
    final prefs = await SharedPreferences.getInstance();
    if (weightKg != null) await prefs.setDouble(_weightKey, weightKg!);
    await prefs.setString(_weightLogKey, jsonEncode(weightLog.map((e) => e.toJson()).toList()));
    await prefs.setString(_metricsKey, jsonEncode({
      if (heightCm != null) 'height': heightCm,
      if (birthYear != null) 'birthYear': birthYear,
      if (sex != null) 'sex': sex!.name,
      if (targetWeightKg != null) 'target': targetWeightKg,
    }));
  }

  /// Hesaptan gelen profili uygular (zaman damgası değişmez).
  Future<void> applyBackup(Map<String, dynamic> j) async {
    _apply(j);
    await _persist();
  }

  Future<void> save() async {
    updatedAt = DateTime.now();
    await _persist();
  }

  Future<void> _persist() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(toBackup()));
  }

  /// Güncel kiloyu ayarlar ve (silme değilse) kilo geçmişine o günün kaydı
  /// olarak ekler; aynı gün ikinci giriş öncekinin yerine geçer.
  Future<void> setWeight(double? kg, {DateTime? at}) async {
    weightKg = kg == null ? null : kg.clamp(30, 250).toDouble();
    if (weightKg != null) addWeightEntry(weightLog, WeightEntry(at ?? DateTime.now(), weightKg!));
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    if (weightKg == null) {
      await prefs.remove(_weightKey);
    } else {
      await prefs.setDouble(_weightKey, weightKg!);
      await prefs.setString(_weightLogKey, jsonEncode(weightLog.map((e) => e.toJson()).toList()));
    }
    // Rıza varsa hesap yedeği güncellensin (yeni olan kazanır).
    if (metricsConsent) await save();
  }

  /// Kilo geçmişini siler (güncel kilo kalır).
  Future<void> clearWeightLog() async {
    weightLog.clear();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_weightLogKey);
  }

  /// Aynı günün kaydını değiştirir, sıralı tutar, [weightLogCap] ile keser.
  static void addWeightEntry(List<WeightEntry> log, WeightEntry e) {
    log.removeWhere((x) => x.at.year == e.at.year && x.at.month == e.at.month && x.at.day == e.at.day);
    log
      ..add(e)
      ..sort((a, b) => a.at.compareTo(b.at));
    if (log.length > weightLogCap) log.removeRange(0, log.length - weightLogCap);
  }

  /// Onboarding'deki "Seni tanıyalım" adımı.
  Future<void> setMetrics(
      {required double weightKg, required int heightCm, required int age, required Sex sex, double? targetWeightKg}) async {
    this.heightCm = heightCm.clamp(120, 230);
    birthYear = DateTime.now().year - age.clamp(16, 100);
    this.sex = sex;
    this.targetWeightKg = targetWeightKg == null || targetWeightKg >= weightKg ? null : targetWeightKg.clamp(35, 250).toDouble();
    await setWeight(weightKg);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_metricsKey, jsonEncode({
      'height': this.heightCm,
      'birthYear': birthYear,
      'sex': sex.name,
      if (this.targetWeightKg != null) 'target': this.targetWeightKg,
    }));
  }

  Future<void> setVoice(bool on) async {
    voiceGuide = on;
    await save();
  }

  Future<void> reset() async {
    goals = [];
    onboardingDone = false;
    await save();
  }
}

/// Kilo geçmişinin bir kaydı (yalnızca cihazda).
class WeightEntry {
  final DateTime at;
  final double kg;
  const WeightEntry(this.at, this.kg);

  Map<String, dynamic> toJson() => {'at': at.toIso8601String(), 'kg': kg};

  static WeightEntry? fromJson(Map<String, dynamic> j) {
    final at = j['at'] is String ? DateTime.tryParse(j['at'] as String) : null;
    final kg = (j['kg'] as num?)?.toDouble();
    return at == null || kg == null ? null : WeightEntry(at, kg);
  }
}

enum Effort { easy, right, hard }

class SessionRecord {
  final DateTime at;
  final String title;
  final String? programId;
  final int? sessionIndex;
  final int seconds;
  final int exercises;
  final Effort? effort;
  final bool camera;

  /// Seans bittiğinde hesaplanan yaklaşık enerji (kcal); eski kayıtlarda yok.
  final int? kcal;

  /// 'body' (hareket seansı) ya da 'mind' (nefes). Mind seansları geçmişte ve
  /// toplamlarda görünür ama Body'nin haftalık hedefine sayılmaz.
  final String kind;
  static const kindBody = 'body';
  static const kindMind = 'mind';
  bool get isMind => kind == kindMind;

  const SessionRecord({
    required this.at,
    required this.title,
    this.programId,
    this.sessionIndex,
    required this.seconds,
    required this.exercises,
    this.effort,
    this.camera = false,
    this.kcal,
    this.kind = kindBody,
  });

  Map<String, dynamic> toJson() => {
        'at': at.toIso8601String(),
        'title': title,
        'programId': programId,
        'sessionIndex': sessionIndex,
        'seconds': seconds,
        'exercises': exercises,
        'effort': effort?.name,
        'camera': camera,
        if (kcal != null) 'kcal': kcal,
        if (kind != kindBody) 'kind': kind,
      };

  factory SessionRecord.fromJson(Map<String, dynamic> j) => SessionRecord(
        at: DateTime.parse(j['at'] as String),
        title: j['title'] as String? ?? '',
        programId: j['programId'] as String?,
        sessionIndex: (j['sessionIndex'] as num?)?.toInt(),
        seconds: (j['seconds'] as num?)?.toInt() ?? 0,
        exercises: (j['exercises'] as num?)?.toInt() ?? 0,
        effort: j['effort'] == null ? null : _byName(Effort.values, j['effort'] as String, Effort.right),
        camera: j['camera'] == true,
        kcal: (j['kcal'] as num?)?.toInt(),
        kind: j['kind'] as String? ?? kindBody,
      );
}

/// Seans geçmişi, aktif plan, plan ilerlemesi ve yoğunluk ayarı.
class BodyProgress extends ChangeNotifier {
  static const _key = 'evenly_body_progress_v1';

  final List<SessionRecord> history = [];
  final Map<String, int> completed = {}; // programId -> tamamlanan seans
  final Map<String, int> intensity = {}; // programId -> -2..+2
  final Map<String, int> easyStreak = {};
  String? activeProgramId;
  bool loaded = false;

  /// Hedef Yolculuğu: başlangıç zamanı ve başladığı andaki tamamlanan seans
  /// sayısı. Sıradaki seans = completed['journey'] - journeyFrom. Sayaç hiç
  /// geri gitmediği için hesap birleştirmesi (en büyüğü alır) yolculuğu bozmaz.
  static const journeyId = 'journey';
  DateTime? journeyAt;
  int journeyFrom = 0;

  /// Yolculuğu kuran motor: 'v2' yeni yolculuklarda; eski (değeri olmayan) yolculuk V1'de kalır.
  String? journeyEngine;
  static const engineV2 = 'v2';
  bool get journeyIsV2 => journeyEngine == engineV2;

  /// Hareket bazında performans kaydı (eskiden yeniye, en çok [exerciseLogCap]).
  /// Hesap yedeğine rahatsızlık işareti olmadan girer; işaret yalnızca cihazda kalır.
  final List<ExerciseLog> exerciseLog = [];
  static const exerciseLogCap = 600;

  /// Hareket tercihleri (değiştirme sistemi). Hesapta son değiştiren kazanır.
  ExercisePrefs exercisePrefs = const ExercisePrefs();

  /// Uygunluk taraması SONUCU (cevaplar saklanmaz). Yalnızca cihazda; hesap yedeğine girmez.
  String? screening;
  /// Yolculuk, kütüphaneden ayrı bir program başlatılsa da sürer.
  bool get onJourney => journeyAt != null;
  int get journeyIndex => (completedFor(journeyId) - journeyFrom).clamp(0, 1 << 20);

  /// Kontrol noktası sonuçları (en yeni önce). Kilo içermez; hesap yedeğine girer.
  final List<CheckpointResult> checkpoints = [];
  static const checkpointCap = 60;

  /// Bu yolculuktaki sonuçlar (yeniden başlatılmış yolculuğun eskileri hariç).
  List<CheckpointResult> get journeyCheckpoints =>
      journeyAt == null ? const [] : checkpoints.where((r) => !r.at.isBefore(journeyAt!)).toList();

  /// [week] kontrol noktası bu yolculukta yapıldı mı?
  CheckpointResult? checkpointFor(int week) => journeyAt == null ? null : Checkpoints.forWeek(checkpoints, week, since: journeyAt);

  /// Aktif plan ve yoğunluk ayarının son değişme zamanı (hesapta yeni olan kazanır).
  DateTime? settingsAt;

  /// Favori hareketler (egzersiz id'leri), eklenme sırasıyla. Hesap yedeğinde
  /// son değiştiren cihaz kazanır.
  final List<String> favorites = [];
  DateTime? favoritesAt;

  bool isFavorite(String exerciseId) => favorites.contains(exerciseId);

  /// Kullanıcının kurduğu seanslar (en yeni önce). Hesap yedeğinde son
  /// değiştiren cihaz kazanır (silme de korunur).
  final List<CustomSession> customSessions = [];
  DateTime? customAt;

  /// Ücretsiz kullanıcının harcadığı kamera koçu hakkı. Hesap yedeğine girer;
  /// uygulama silinip yüklenince ya da başka cihazda haklar sıfırlanmaz
  /// (birleştirmede büyük olan kalır).
  int coachTrialsUsed = 0;

  Future<void> noteCoachTrials(int used) async {
    if (used <= coachTrialsUsed) return;
    coachTrialsUsed = used;
    await _save();
  }

  CustomSession? customSession(String id) {
    for (final c in customSessions) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Ekler ya da aynı id'liyi günceller; güncellenen başa geçer.
  Future<void> saveCustomSession(CustomSession c) async {
    customSessions
      ..removeWhere((x) => x.id == c.id)
      ..insert(0, c);
    if (customSessions.length > CustomSession.maxSessions) customSessions.removeRange(CustomSession.maxSessions, customSessions.length);
    customAt = DateTime.now();
    await _save();
  }

  Future<void> deleteCustomSession(String id) async {
    customSessions.removeWhere((x) => x.id == id);
    customAt = DateTime.now();
    await _save();
  }

  Future<void> toggleFavorite(String exerciseId) async {
    favorites.contains(exerciseId) ? favorites.remove(exerciseId) : favorites.add(exerciseId);
    favoritesAt = DateTime.now();
    await _save();
  }

  /// Testlerde kalıcı kayıt olmadan kullanmak için.
  final bool persist;

  late final Future<void> ready;

  BodyProgress({this.persist = true}) {
    if (persist) {
      ready = _load();
    } else {
      loaded = true;
      ready = Future.value();
    }
  }

  /// Hassas alanların (rahatsızlık işaretleri, tarama sonucu) cihaz-içi
  /// deposu. Yedeğe giren SharedPreferences'ta tutulmaz (bkz. DeviceOnlyStore).
  static const sensitiveFile = 'body_sensitive_v1';

  Future<void> _load() async {
    var legacySensitive = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      var prefsHasScreening = false;
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        _apply(j);
        // Eski sürümde (ya da depo yazılamadığında) hassas alanlar prefs'teydi.
        prefsHasScreening = j.containsKey('screening');
        legacySensitive = prefsHasScreening || exerciseLog.any((l) => l.discomfort);
      }
      final dev = await DeviceOnlyStore.readJson(sensitiveFile);
      if (dev is Map) {
        // prefs'teki değer (varsa) daha yenidir: depo yazılamadığında oraya düşülür.
        if (!prefsHasScreening) screening = dev['screening'] as String?;
        final keys = {...(dev['discomfort'] as List? ?? const []).whereType<String>()};
        for (var i = 0; i < exerciseLog.length; i++) {
          if (keys.contains(exerciseLog[i].key)) exerciseLog[i] = exerciseLog[i].copyWith(discomfort: true);
        }
      }
    } catch (e) {
      if (kDebugMode) debugPrint('BodyProgress load: $e');
    }
    loaded = true;
    notifyListeners();
    // Taşıma: hassas alanlar cihaz-içi depoya yazılır, sonra prefs'ten çıkar.
    if (legacySensitive && persist) await _save();
  }

  void _apply(Map<String, dynamic> j) {
    history
      ..clear()
      ..addAll((j['history'] as List? ?? []).map((e) => SessionRecord.fromJson(e as Map<String, dynamic>)));
    completed
      ..clear()
      ..addAll((j['completed'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toInt())));
    intensity
      ..clear()
      ..addAll((j['intensity'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toInt())));
    activeProgramId = j['active'] as String?;
    checkpoints
      ..clear()
      ..addAll((j['checkpoints'] as List? ?? [])
          .whereType<Map>()
          .map((e) => CheckpointResult.fromJson(Map<String, dynamic>.from(e)))
          .whereType<CheckpointResult>());
    final jr = j['journey'];
    journeyAt = jr is Map && jr['at'] is String ? DateTime.tryParse(jr['at'] as String) : null;
    journeyFrom = jr is Map ? (jr['from'] as num?)?.toInt() ?? 0 : 0;
    journeyEngine = jr is Map ? jr['engine'] as String? : null;
    exerciseLog
      ..clear()
      ..addAll([for (final e in (j['xlog'] as List? ?? const [])) if (e is Map) ExerciseLog.fromJson(Map<String, dynamic>.from(e))].whereType<ExerciseLog>());
    exerciseLog.sort((a, b) => a.at.compareTo(b.at));
    exercisePrefs = ExercisePrefs.fromJson(j['xprefs']);
    if (j.containsKey('screening')) screening = j['screening'] as String?;
    settingsAt = j['settingsAt'] is String ? DateTime.tryParse(j['settingsAt'] as String) : null;
    favorites
      ..clear()
      ..addAll((j['favorites'] as List? ?? []).whereType<String>().toSet());
    favoritesAt = j['favoritesAt'] is String ? DateTime.tryParse(j['favoritesAt'] as String) : null;
    customSessions
      ..clear()
      ..addAll([for (final c in (j['custom'] as List? ?? const [])) CustomSession.fromJson(c)].whereType<CustomSession>().take(CustomSession.maxSessions));
    customAt = j['customAt'] is String ? DateTime.tryParse(j['customAt'] as String) : null;
    coachTrialsUsed = (j['coachTrials'] as num?)?.toInt() ?? 0;
  }

  /// Hesap yedeği ve cihazdaki kayıt için biçim.
  Map<String, dynamic> toBackup() => {
        'history': history.map((e) => e.toJson()).toList(),
        'completed': _sorted(completed),
        'intensity': _sorted(intensity),
        'active': activeProgramId,
        if (journeyAt != null) 'journey': {'at': journeyAt!.toIso8601String(), 'from': journeyFrom, if (journeyEngine != null) 'engine': journeyEngine},
        if (exerciseLog.isNotEmpty) 'xlog': [for (final l in exerciseLog) l.toJson(withSensitive: false)],
        if (!exercisePrefs.isEmpty || exercisePrefs.at != null) 'xprefs': exercisePrefs.toJson(),
        if (checkpoints.isNotEmpty) 'checkpoints': checkpoints.map((e) => e.toJson()).toList(),
        if (settingsAt != null) 'settingsAt': settingsAt!.toIso8601String(),
        if (favorites.isNotEmpty) 'favorites': List.of(favorites),
        if (favoritesAt != null) 'favoritesAt': favoritesAt!.toIso8601String(),
        if (customSessions.isNotEmpty) 'custom': [for (final c in customSessions) c.toJson()],
        if (customAt != null) 'customAt': customAt!.toIso8601String(),
        if (coachTrialsUsed > 0) 'coachTrials': coachTrialsUsed,
      };

  /// Hesapla birleşmiş ilerlemeyi uygular.
  Future<void> applyBackup(Map<String, dynamic> j) async {
    // Yalnızca cihazda tutulanlar (rahatsızlık işaretleri, tarama sonucu) yedekle silinmez.
    final sensitive = {for (final l in exerciseLog) if (l.discomfort) l.key};
    final keepScreening = screening;
    _apply(j);
    screening = keepScreening;
    for (var i = 0; i < exerciseLog.length; i++) {
      if (sensitive.contains(exerciseLog[i].key)) exerciseLog[i] = exerciseLog[i].copyWith(discomfort: true);
    }
    await _save();
  }

  /// Cihazdaki kayıt: hesap yedeği + yalnızca cihazda kalan alanlar.
  Map<String, dynamic> toLocal() => {
        ...toBackup(),
        if (exerciseLog.isNotEmpty) 'xlog': [for (final l in exerciseLog) l.toJson()],
        if (screening != null) 'screening': screening,
      };

  Future<void> _save() async {
    notifyListeners();
    if (!persist) return;
    // Önce hassas kısım cihaz-içi depoya; başarılıysa prefs'e yalnız yedeklenebilir kısım.
    // Depo yazılamazsa veri kaybolmasın diye eskisi gibi prefs'e tam yazılır.
    final ok = await DeviceOnlyStore.writeJson(sensitiveFile, {
      'screening': screening,
      'discomfort': [for (final l in exerciseLog) if (l.discomfort) l.key],
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(ok ? toBackup() : toLocal()));
  }

  // ── Exercise Journey V2 ──

  /// Seansın hareket kayıtlarını ekler (aynı anahtar varsa yenisi geçerli).
  Future<void> recordExerciseLogs(List<ExerciseLog> logs) async {
    if (logs.isEmpty) return;
    final keys = {for (final l in logs) l.key};
    exerciseLog
      ..removeWhere((l) => keys.contains(l.key))
      ..addAll(logs)
      ..sort((a, b) => a.at.compareTo(b.at));
    if (exerciseLog.length > exerciseLogCap) exerciseLog.removeRange(0, exerciseLog.length - exerciseLogCap);
    await _save();
  }

  /// Son seansın hareket kayıtlarını günceller (özet ekranında zorluk/kg değişince).
  Future<void> updateExerciseLogs(List<ExerciseLog> logs) => recordExerciseLogs(logs);

  Future<void> setExercisePrefs(ExercisePrefs p) async {
    exercisePrefs = p;
    await _save();
  }

  /// Tarama sonucunu kaydeder (yalnızca cihazda).
  Future<void> setScreening(String? result) async {
    screening = result;
    await _save();
  }

  /// Motorun gördüğü yolculuk geçmişi (yalnızca bu yolculuk).
  JourneyHistory journeyHistory() {
    final from = journeyAt;
    bool inJourney(DateTime at) => from == null || !at.isBefore(from);
    final recs = [
      for (final r in history.reversed)
        if (r.programId == journeyId && r.sessionIndex != null && inJourney(r.at)) r
    ];
    return JourneyHistory(
      sessions: [
        for (final r in recs)
          SessionOutcome(
            at: r.at,
            index: (r.sessionIndex! - journeyFrom).clamp(0, 1 << 20),
            effort: switch (r.effort) { Effort.easy => ItemEffort.easy, Effort.hard => ItemEffort.hard, Effort.right => ItemEffort.right, null => null },
          ),
      ],
      log: [for (final l in exerciseLog) if (inJourney(l.at)) l],
      prefs: exercisePrefs,
      checkpoints: journeyCheckpoints,
      startedAt: journeyAt,
      screening: screening,
      v1IntensityStep: intensityFor(journeyId),
    );
  }

  int completedFor(String programId) => completed[programId] ?? 0;
  int intensityFor(String programId) => intensity[programId] ?? 0;

  /// Başka bir program aktifken çağrılırsa ona geçer; eski programın
  /// tamamlanan seans sayısı korunur (geri dönülebilir).
  Future<void> startProgram(String programId) async {
    activeProgramId = programId;
    settingsAt = DateTime.now();
    await _save();
  }

  /// Yeni bir yolculuk başlatır (ya da baştan başlatır). Geçmiş silinmez.
  /// [engine]: yeni yolculuklar V2 ile kurulur (V2_DECISIONS: journeyEngine bayrağı).
  Future<void> startJourney({DateTime? at, String? engine = engineV2}) async {
    activeProgramId = journeyId;
    journeyAt = at ?? DateTime.now();
    journeyFrom = completedFor(journeyId);
    journeyEngine = engine;
    intensity.remove(journeyId);
    easyStreak.remove(journeyId);
    settingsAt = DateTime.now();
    await _save();
  }

  /// Kontrol noktası sonucunu kaydeder; aynı haftanın önceki sonucu (bu
  /// yolculukta) yenisiyle değişir.
  Future<void> recordCheckpoint(CheckpointResult r) async {
    checkpoints.removeWhere((x) => x.week == r.week && (journeyAt == null || !x.at.isBefore(journeyAt!)));
    checkpoints.insert(0, r);
    checkpoints.sort((a, b) => b.at.compareTo(a.at));
    if (checkpoints.length > checkpointCap) checkpoints.removeRange(checkpointCap, checkpoints.length);
    await _save();
  }

  /// Aktif programı bırakır; geçmiş ve ilerleme silinmez.
  Future<void> leaveProgram() async {
    activeProgramId = null;
    settingsAt = DateTime.now();
    await _save();
  }

  /// Seans bitince kaydeder ve "Nasıl geçti?" cevabına göre sonraki seansın
  /// yoğunluğunu ayarlar. Ağrı ya da sağlık bilgisi kullanılmaz.
  Future<void> recordSession(SessionRecord r) async {
    history.insert(0, r);
    if (history.length > 500) history.removeRange(500, history.length);
    final pid = r.programId;
    if (pid != null && r.sessionIndex != null && r.sessionIndex! >= completedFor(pid)) {
      completed[pid] = r.sessionIndex! + 1;
    }
    if (pid != null && r.effort != null) applyEffort(pid, r.effort!);
    await _save();
  }

  void applyEffort(String programId, Effort effort) {
    var step = intensityFor(programId);
    switch (effort) {
      case Effort.easy:
        step += 1;
        easyStreak[programId] = (easyStreak[programId] ?? 0) + 1;
      case Effort.hard:
        step -= 1;
        easyStreak[programId] = 0;
      case Effort.right:
        easyStreak[programId] = 0;
    }
    intensity[programId] = step.clamp(-2, 2);
    settingsAt = DateTime.now();
  }

  Future<void> updateLastEffort(Effort effort) async {
    if (history.isEmpty) return;
    final r = history.first;
    history[0] = SessionRecord(
      at: r.at,
      title: r.title,
      programId: r.programId,
      sessionIndex: r.sessionIndex,
      seconds: r.seconds,
      exercises: r.exercises,
      effort: effort,
      camera: r.camera,
      kcal: r.kcal,
      kind: r.kind,
    );
    if (r.programId != null) applyEffort(r.programId!, effort);
    await _save();
  }

  // ── Hesaplanan değerler ──

  static DateTime weekStart(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.subtract(Duration(days: day.weekday - 1));
  }

  /// Haftanın Body seansları (haftalık hedef, gün noktaları ve seri bunlardan hesaplanır).
  List<SessionRecord> inWeek(DateTime anyDay) {
    final start = weekStart(anyDay);
    final end = start.add(const Duration(days: 7));
    return history.where((r) => !r.isMind && !r.at.isBefore(start) && r.at.isBefore(end)).toList();
  }

  /// Haftanın her günü (Pzt=0) için seans yapıldı mı?
  List<bool> weekDays(DateTime anyDay) {
    final start = weekStart(anyDay);
    final days = List<bool>.filled(7, false);
    for (final r in inWeek(anyDay)) {
      days[r.at.difference(start).inDays.clamp(0, 6)] = true;
    }
    return days;
  }

  int get totalSessions => history.length;

  /// Haftanın yaklaşık enerjisi (Mind dahil, kcal'ı olan kayıtlar).
  int kcalInWeek(DateTime anyDay) {
    final start = DateTime(anyDay.year, anyDay.month, anyDay.day).subtract(Duration(days: anyDay.weekday - 1));
    final end = start.add(const Duration(days: 7));
    return history.where((r) => !r.at.isBefore(start) && r.at.isBefore(end)).fold<int>(0, (s, r) => s + (r.kcal ?? 0));
  }
  int get totalMinutes => (history.fold<int>(0, (s, r) => s + r.seconds) / 60).round();

  /// Haftalık hedefin tutturulduğu ardışık haftalar (bu hafta dahil, bitmemişse atlanır).
  int weeksStreak(int weeklyGoal, DateTime now) {
    var streak = 0;
    var cursor = weekStart(now);
    if (inWeek(cursor).length < weeklyGoal) cursor = cursor.subtract(const Duration(days: 7));
    while (inWeek(cursor).length >= weeklyGoal && weeklyGoal > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 7));
      if (streak > 520) break;
    }
    return streak;
  }

  /// Cihazdaki ilerlemeyi siler (çıkışta ya da hesap değişince). Hesaptaki
  /// yedeğe dokunmaz.
  Future<void> clearAll() async {
    history.clear();
    completed.clear();
    intensity.clear();
    easyStreak.clear();
    checkpoints.clear();
    activeProgramId = null;
    journeyAt = null;
    journeyFrom = 0;
    journeyEngine = null;
    exerciseLog.clear();
    exercisePrefs = const ExercisePrefs();
    screening = null;
    settingsAt = null;
    await _save();
  }
}

/// AI koçu premium almadan denemek için ücretsiz seans hakkı.
class CoachAccess extends ChangeNotifier {
  static const _key = 'evenly_coach_trials_used';
  static const freeTrials = 5;
  int _used = 0;
  BodyProgress? _progress;

  CoachAccess() {
    SharedPreferences.getInstance().then((p) {
      _used = p.getInt(_key) ?? 0;
      notifyListeners();
    });
  }

  /// Hesap yedeğindeki sayaçla bağlanır: cihazdaki ve hesaptaki sayının
  /// büyüğü geçerlidir (yeniden kurulumda haklar geri gelmez).
  void bind(BodyProgress progress) {
    final before = used;
    _progress = progress;
    if (used != before) scheduleMicrotask(notifyListeners);
  }

  int get used => math.max(_used, _progress?.coachTrialsUsed ?? 0);

  int get remaining => (freeTrials - used).clamp(0, freeTrials);

  bool canStart(bool isPremium) => isPremium || remaining > 0;

  Future<void> consume(bool isPremium) async {
    if (isPremium) return;
    _used = used + 1;
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setInt(_key, _used);
    await _progress?.noteCoachTrials(_used);
  }
}
