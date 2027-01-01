import 'dart:async';
import 'dart:math' as math;
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/calendar.dart';
import '../../../core/storage/device_only_store.dart';
import '../../../evenly/access/body_v2_access.dart';
import '../../../evenly/access/free_tier.dart';
import '../../../evenly/today/quick_breaks.dart';

import '../domain/checkpoint.dart';
import '../domain/custom_session.dart';
import '../domain/energy.dart';
import '../domain/body_models.dart';
import '../domain/home_weights.dart';
import '../domain/journey.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/focus.dart';
import '../domain/journey_v2/performance.dart';
import '../domain/merged_exercises.dart';
import '../domain/session_builder.dart';
import '../domain/session_maker.dart' show HomeSupport, MakerMode;
import '../domain/start_load.dart';
import '../domain/set_tracking.dart' show maxLoadKg, minLoadKg, tracksLoad;
import '../domain/strength.dart' show trimLogs;

Map<String, int> _sorted(Map<String, int> m) => {for (final k in m.keys.toList()..sort()) k: m[k]!};

T _byName<T extends Enum>(List<T> values, String? name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

/// Okunamayan kaydın üzerine yazılmadan önce bir kopyası kenara konur: veri
/// silinmez, sonraki bir sürüm kurtarabilir.
Future<void> _keepBroken(String key, String? raw) async {
  if (raw == null) return;
  try {
    await (await SharedPreferences.getInstance()).setString('${key}_broken', raw);
  } catch (_) {}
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

  /// Evdeki dambılların kilosu (tek dambıl), küçükten büyüğe. null: daha sorulmadı;
  /// boş: soruldu, söylemedi.
  List<double>? dumbbells;

  /// Dambılı tek mi (1) çift mi (2); null: söylemedi.
  int? dumbbellCount;

  /// Ayarlanabilir dambılın aralığı; [dumbbells] listesi buradan kurulur.
  DumbbellRange? dumbbellRange;

  /// Evde var dediği destekler (havlu, kaymayan masa, bant bağlantısı); söylenmeyen varsayılmaz.
  Set<HomeSupport> supports = const {};

  /// Sorulup "yok" denen destekler. İki listede de olmayan destek henüz bilinmiyor.
  Set<HomeSupport> noSupports = const {};

  /// Önizlemede seçilen, henüz yapılmamış ağırlıklar (hareket kimliği → seçim).
  Map<String, PlannedLoad> plannedLoads = const {};

  /// Set sonundaki cevaplarla bulunan ağırlıklar (hareket kimliği → kayıt).
  Map<String, StartLoad> startLoads = const {};

  /// Boş barın kilosu. null: daha sorulmadı; 0: bilmiyor.
  double? barKg;

  /// Boş barın bilinen kilosu.
  double? get bar => (barKg ?? 0) > 0 ? barKg : null;
  Set<MovementPreference> preferences = {};

  /// Özellikle geliştirmek istediği bölgeler, seçim sırasıyla (en çok [maxFocusRegions]).
  List<FocusRegion> focus = const [];
  bool onboardingDone = false;
  bool voiceGuide = true;

  /// Nefes seansında "Al / Ver" sesi. Ortam sesini böldüğü için kapalı başlar;
  /// antrenman sesinden ayrıdır.
  bool breathVoice = false;
  /// Kişi ısınma ve soğumayı kapattı: seanslar ana hareketlerle başlar ve biter.
  bool skipEnds = false;

  /// Son seçim: antrenman kamerayla mı yapılsın. Hiç seçilmediyse null (kamerasız başlar).
  bool? camera;
  Future<void> setCamera(bool v) async {
    if (camera == v) return;
    camera = v;
    await save();
  }
  bool loaded = false;
  /// Vücut bilgilerinin hesapta saklanmasına açık rıza (varsayılan hayır).
  bool metricsConsent = false;

  /// Rızanın kullanıcı tarafından son açıkça verildiği/geri alındığı an. null:
  /// bu cihazda hiç sorulmadı; hesaptaki rıza ve ölçüler o zaman korunur.
  DateTime? metricsConsentAt;

  /// Giriş ekranında işaretlenen rıza: hesap belli olunca uygulanır (bkz. AccountSync).
  bool pendingMetricsConsent = false;

  /// Vücut ölçüleri: kalori tahmini ve yolculuk için. Analytics'e asla girmez.
  /// Hesap yedeğine yalnızca kullanıcı [metricsConsent] ile açık rıza verirse
  /// girer (KVKK: sağlık verisi); aksi hâlde yalnızca bu cihazda kalır.
  double? weightKg;
  int? heightCm;
  int? birthYear;
  Sex? sex;

  /// Kilo vermek hedefinde isteğe bağlı hedef kilo; yalnızca cihazda.
  double? targetWeightKg;

  /// Ölçülerin yeri: telefonun kendi yedeğine girmeyen depo ([DeviceOnlyStore]).
  /// Aşağıdaki üç ayar anahtarı önceki sürümün yeridir; ilk açılışta buraya
  /// taşınır. Depo yazılamazsa kayıt kaybolmasın diye yine onlara yazılır.
  static const metricsFile = 'body_metrics_v1';
  static const _weightKey = 'evenly_body_weight_v1';
  static const _metricsKey = 'evenly_body_metrics_v1';

  /// Kilo geçmişi (gün başına bir kayıt, eskiden yeniye). Kilo gibi yalnızca
  /// bu cihazda; hesap yedeğine ve Analytics'e girmez.
  final List<WeightEntry> weightLog = [];
  static const _weightLogKey = 'evenly_body_weight_log_v1';
  static const weightLogCap = 400;

  /// Geçmişin silindiği an: birleştirmede daha eski kayıtlar geri gelmez.
  DateTime? weightLogClearedAt;

  int? get age => birthYear == null ? null : DateTime.now().year - birthYear!;

  EnergyBasis get energyBasis => EnergyBasis(kg: weightKg, heightCm: heightCm, age: age, sex: sex);

  /// Son değişiklik zamanı; hesap yedeğinde yeni olan kazanır.
  DateTime? updatedAt;

  late final Future<void> ready;

  BodyProfile() {
    ready = _load();
  }

  BuildContextData buildContext({int intensityStep = 0}) =>
      BuildContextData(preferences: preferences, equipment: equipment, intensityStep: intensityStep, noTowel: noSupports.contains(HomeSupport.towel));

  Future<void> _load() async {
    String? raw;
    try {
      final prefs = await SharedPreferences.getInstance();
      final dev = await DeviceOnlyStore.readJson(metricsFile);
      raw = prefs.getString(_key);
      if (raw != null) _apply(jsonDecode(raw) as Map<String, dynamic>);
      // Ayarlarda ölçü varsa son yazılan odur (eski sürüm ya da yazılamayan depo).
      final old = _oldMetricKeys.any(prefs.containsKey);
      if (dev is Map && !old) _applyMetrics(dev);
      if (old) weightKg = prefs.getDouble(_weightKey);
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
        weightLogClearedAt = j['logClearedAt'] is String ? DateTime.tryParse(j['logClearedAt'] as String) : null;
      }
      if (old) await _persistMetrics();
    } catch (e) {
      if (kDebugMode) debugPrint('BodyProfile load: $e');
      await _keepBroken(_key, raw);
    }
    loaded = true;
    if (!_disposed) notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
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
    final db = j['dumbbells'];
    dumbbells = db is List ? _cleanLoads(db.whereType<num>().map((e) => e.toDouble())) : null;
    dumbbellCount = j['dumbbellCount'] == 1 || j['dumbbellCount'] == 2 ? j['dumbbellCount'] as int : null;
    dumbbellRange = DumbbellRange.fromJson(j['dumbbellRange']);
    supports = {if (j['supports'] case final List l) ...l.map(HomeSupport.parse).nonNulls};
    noSupports = {if (j['noSupports'] case final List l) ...l.map(HomeSupport.parse).nonNulls};
    final loads = j['loads'];
    plannedLoads = {
      if (loads is Map)
        for (final e in loads.entries)
          if (PlannedLoad.fromJson(e.value) case final p?) '${e.key}': p,
    };
    final starts = j['trials'];
    startLoads = {
      if (starts is Map)
        for (final e in starts.entries)
          if (StartLoad.fromJson(e.value) case final t?) '${e.key}': t,
    };
    final bar = j['bar'];
    barKg = bar is num && bar >= 0 && bar <= maxLoadKg ? bar.toDouble() : null;
    preferences = (j['preferences'] as List? ?? [])
        .map((e) => _byName(MovementPreference.values, e as String, MovementPreference.noJumping))
        .toSet();
    focus = [if (j['focus'] case final List l) ...{...l.map(FocusRegion.parse).nonNulls}.take(maxFocusRegions)];
    onboardingDone = j['done'] == true;
    voiceGuide = j['voice'] != false;
    breathVoice = j['breathVoice'] == true;
    skipEnds = j['skipEnds'] == true;
    camera = j['camera'] is bool ? j['camera'] as bool : null;
    metricsConsent = j['metricsConsent'] == true;
    metricsConsentAt = j['metricsConsentAt'] is String ? DateTime.tryParse(j['metricsConsentAt'] as String) : null;
    updatedAt = j['updatedAt'] is String ? DateTime.tryParse(j['updatedAt'] as String) : null;
  }

  static List<double> _cleanLoads(Iterable<double> v) =>
      ({for (final x in v) if (x >= minLoadKg && x <= maxLoadKg) (x * 100).round() / 100}.toList()..sort());

  /// Evdeki dambıllar; hiç seçilmeden kapatılan soru da boş listeyle "soruldu" sayılır.
  Future<void> setDumbbells(Iterable<double> v) async {
    dumbbells = _cleanLoads(v);
    if (dumbbells!.isNotEmpty) equipment = {...equipment.where((e) => e != Equipment.none), Equipment.dumbbell};
    await save();
  }

  /// Dambılın türü: tek ya da çift, ayarlanabiliyorsa aralığı. Kiloları [setDumbbells] yazar.
  Future<void> setDumbbellKind({int? count, DumbbellRange? range}) async {
    dumbbellCount = count;
    dumbbellRange = range;
    await save();
  }

  /// [asked]: bu cevapta sorulanlar; işaretlenmeyen "yok" sayılır, sorulmayanın bilgisi değişmez.
  Future<void> setSupports(Set<HomeSupport> v, {Set<HomeSupport> asked = const {}}) async {
    supports = {...v};
    noSupports = {...noSupports, ...asked}.difference(v);
    await save();
  }

  /// Önizlemede bir hareket için seçilen ağırlık; bütün akışlarda geçerlidir.
  Future<void> planLoad(String exerciseId, double kg, {int? dumbbells}) async {
    plannedLoads = PlannedLoad.trimmed({
      ...plannedLoads,
      exerciseId: PlannedLoad(kg.clamp(minLoadKg, maxLoadKg).toDouble(), dumbbells: dumbbells, at: DateTime.now()),
    });
    await save();
  }

  /// Set sonundaki cevap: sıradaki setin ve bir dahaki seferin ağırlığı. null: cevap geri alındı.
  Future<void> saveStart(String exerciseId, StartLoad? v) async {
    startLoads = {...startLoads, if (v != null) exerciseId: v};
    if (v == null) startLoads.remove(exerciseId);
    await save();
  }

  Future<void> setSkipEnds(bool v) async {
    skipEnds = v;
    await save();
  }

  /// Boş barın kilosu; bilmiyorsa null.
  Future<void> setBar(double? kg) async {
    barKg = kg ?? 0;
    await save();
  }

  /// Yeni bir hareketin ilk setindeki ihtiyatlı ağırlık (bkz. [StartRules.startKg]).
  double? startKg(Exercise e, {bool planned = false}) =>
      StartRules.startKg(e, dumbbells ?? const [], bar: bar, trained: experience == Experience.regular, planned: planned);

  /// Hareketin bugünkü ağırlığı (bkz. [workingLoad]). [suggested]: kişisel planın önerisi;
  /// [planned]: seansı motor kurdu.
  WorkingLoad loadFor(Exercise e, {ExerciseLog? last, double? suggested, bool planned = false}) => workingLoad(
    e,
    planned: plannedLoads[e.id],
    last: last,
    suggested: suggested,
    owned: dumbbellCount,
    start: startLoads[e.id],
    startKg: startKg(e, planned: planned),
  );

  /// Listesi olan kişi antrenmanda yeni bir ağırlık kullandıysa listeye eklenir.
  Future<void> learnDumbbells(Iterable<double> used) async {
    final have = dumbbells;
    if (have == null || have.isEmpty) return;
    final all = _cleanLoads([...have, ...used]);
    if (all.length == have.length) return;
    dumbbells = all;
    await save();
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
        if (dumbbells != null) 'dumbbells': dumbbells,
        if (dumbbellCount != null) 'dumbbellCount': dumbbellCount,
        if (dumbbellRange != null) 'dumbbellRange': dumbbellRange!.toJson(),
        if (supports.isNotEmpty) 'supports': [for (final s in supports) s.name],
        if (noSupports.isNotEmpty) 'noSupports': [for (final s in noSupports) s.name],
        if (plannedLoads.isNotEmpty) 'loads': {for (final e in plannedLoads.entries) e.key: e.value.toJson()},
        if (startLoads.isNotEmpty) 'trials': {for (final e in startLoads.entries) e.key: e.value.toJson()},
        if (barKg != null) 'bar': barKg,
        'preferences': preferences.map((e) => e.name).toList(),
        if (focus.isNotEmpty) 'focus': [for (final f in focus) f.name],
        'done': onboardingDone,
        'voice': voiceGuide,
        if (breathVoice) 'breathVoice': true,
        if (skipEnds) 'skipEnds': true,
        if (camera != null) 'camera': camera,
        if (metricsConsent) 'metricsConsent': true,
        if (metricsConsentAt != null) 'metricsConsentAt': metricsConsentAt!.toIso8601String(),
        if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      };

  /// Hesap yedeği: [toBackup] ve rıza varsa vücut bilgileri ile kilo geçmişi.
  Map<String, dynamic> toCloud() => {
        ...toBackup(),
        if (metricsConsent) 'metrics': _metrics(),
      };

  Map<String, dynamic> _metrics() => {
        if (weightKg != null) 'kg': weightKg,
        if (heightCm != null) 'height': heightCm,
        if (birthYear != null) 'birthYear': birthYear,
        if (sex != null) 'sex': sex!.name,
        if (targetWeightKg != null) 'target': targetWeightKg,
        'log': weightLog.map((e) => e.toJson()).toList(),
        if (weightLogClearedAt != null) 'logClearedAt': weightLogClearedAt!.toIso8601String(),
      };

  /// Vücut bilgisi ya da kilo kaydı var mı.
  bool get hasMetrics => weightKg != null || heightCm != null || birthYear != null || sex != null || weightLog.isNotEmpty;

  /// Cihazdaki her şey (rızadan bağımsız). Yalnız cihaz içi kasaya yazılır
  /// (bkz. EvenlyCloudBackup); hesaba gitmez.
  Map<String, dynamic> toVault() => {...toBackup(), 'metrics': _metrics()};

  Future<void> applyVault(Map<String, dynamic> j) async {
    _apply(j);
    final m = j['metrics'];
    if (m is Map) _applyMetrics(m);
    await _persistMetrics();
    await _persist();
  }

  /// Ölçüleri yalnız bu cihazdan siler; hesaptaki kayıt için silme sayılmaz.
  Future<void> dropMetrics() async {
    weightKg = null;
    heightCm = null;
    birthYear = null;
    sex = null;
    targetWeightKg = null;
    weightLog.clear();
    weightLogClearedAt = null;
    notifyListeners();
    await _persistMetrics();
  }

  /// Aynı hesabın kasadaki ölçülerini ekler (plan ayarlarına dokunmadan).
  Future<void> addMetrics(dynamic m) async {
    if (m is! Map) return;
    _applyMetrics(m);
    await _persistMetrics();
    notifyListeners();
  }

  /// Hesap değişince ya da çıkışta: plan ayarları ve vücut bilgileri cihazdan silinir.
  Future<void> clearAll() async {
    _apply(const {});
    pendingMetricsConsent = false;
    weightKg = null;
    heightCm = null;
    birthYear = null;
    sex = null;
    targetWeightKg = null;
    weightLog.clear();
    weightLogClearedAt = null;
    notifyListeners();
    await (await SharedPreferences.getInstance()).remove(_key);
    await _persistMetrics();
  }

  void _applyMetrics(Map m) {
    weightKg = (m['kg'] as num?)?.toDouble() ?? weightKg;
    heightCm = (m['height'] as num?)?.toInt() ?? heightCm;
    birthYear = (m['birthYear'] as num?)?.toInt() ?? birthYear;
    if (m['sex'] is String) sex = _byName(Sex.values, m['sex'] as String, Sex.unspecified);
    targetWeightKg = (m['target'] as num?)?.toDouble();
    final cleared = m['logClearedAt'] is String ? DateTime.tryParse(m['logClearedAt'] as String) : null;
    if (cleared != null && (weightLogClearedAt == null || cleared.isAfter(weightLogClearedAt!))) weightLogClearedAt = cleared;
    if (weightLogClearedAt != null) weightLog.removeWhere((e) => !e.at.isAfter(weightLogClearedAt!));
    for (final e in (m['log'] as List? ?? const []).whereType<Map>()) {
      final w = WeightEntry.fromJson(Map<String, dynamic>.from(e));
      if (w == null || (weightLogClearedAt != null && !w.at.isAfter(weightLogClearedAt!))) continue;
      // Aynı günün iki kaydından sonra girilen kalır.
      if (!weightLog.any((x) => _sameDay(x.at, w.at) && !x.at.isBefore(w.at))) addWeightEntry(weightLog, w);
    }
  }

  /// Hesaptan gelen profili uygular; rıza varsa vücut bilgilerini de alır.
  /// Kilo geçmişi gün gün birleşir (iki cihazın kayıtları kaybolmaz).
  Future<void> applyCloud(Map<String, dynamic> j) async {
    _apply(j);
    final m = j['metrics'];
    if (metricsConsent && m is Map) {
      _applyMetrics(m);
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
    metricsConsentAt = DateTime.now();
    await save();
  }

  static const _oldMetricKeys = [_weightKey, _weightLogKey, _metricsKey];
  Future<void> _metricsWrite = Future.value();

  /// Yazmalar sıraya girer; her biri o anki değerleri yazar.
  Future<void> _persistMetrics() => _metricsWrite = _metricsWrite.then((_) => _writeMetrics()).catchError((Object e) {
    if (kDebugMode) debugPrint('BodyProfile ölçüler: $e');
  });

  Future<void> _writeMetrics() async {
    final prefs = await SharedPreferences.getInstance();
    final any = hasMetrics || targetWeightKg != null || weightLogClearedAt != null;
    if (await DeviceOnlyStore.writeJson(metricsFile, any ? _metrics() : null)) {
      for (final k in _oldMetricKeys) {
        await prefs.remove(k);
      }
      return;
    }
    weightKg == null ? await prefs.remove(_weightKey) : await prefs.setDouble(_weightKey, weightKg!);
    await prefs.setString(_weightLogKey, jsonEncode(weightLog.map((e) => e.toJson()).toList()));
    await prefs.setString(_metricsKey, jsonEncode({
      if (heightCm != null) 'height': heightCm,
      if (birthYear != null) 'birthYear': birthYear,
      if (sex != null) 'sex': sex!.name,
      if (targetWeightKg != null) 'target': targetWeightKg,
      if (weightLogClearedAt != null) 'logClearedAt': weightLogClearedAt!.toIso8601String(),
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
    await _persistMetrics();
    // Rıza varsa hesap yedeği güncellensin (yeni olan kazanır).
    if (metricsConsent) await save();
  }

  /// Kilo geçmişini siler (güncel kilo kalır).
  Future<void> clearWeightLog() async {
    weightLog.clear();
    weightLogClearedAt = DateTime.now();
    notifyListeners();
    await _persistMetrics();
    if (metricsConsent) await save();
  }

  /// Aynı günün kaydını değiştirir, sıralı tutar, [weightLogCap] ile keser.
  static void addWeightEntry(List<WeightEntry> log, WeightEntry e) {
    log.removeWhere((x) => x.at.year == e.at.year && x.at.month == e.at.month && x.at.day == e.at.day);
    log
      ..add(e)
      ..sort((a, b) => a.at.compareTo(b.at));
    if (log.length > weightLogCap) log.removeRange(0, log.length - weightLogCap);
  }

  /// Vücut bilgileri. Yalnız kullanıcının gerçekten girdiği alanlar verilir;
  /// verilmeyen alan olduğu gibi kalır, varsayım kaydedilmez.
  Future<void> setMetrics({double? weightKg, int? heightCm, int? age, Sex? sex, double? targetWeightKg}) async {
    if (heightCm != null) this.heightCm = heightCm.clamp(120, 230);
    if (age != null) birthYear = DateTime.now().year - age.clamp(16, 100);
    if (sex != null) this.sex = sex;
    final kg = weightKg ?? this.weightKg;
    if (weightKg != null || targetWeightKg != null) {
      this.targetWeightKg =
          targetWeightKg == null || (kg != null && targetWeightKg >= kg) ? null : targetWeightKg.clamp(35, 250).toDouble();
    }
    if (weightKg != null) {
      await setWeight(weightKg);
    } else {
      notifyListeners();
      if (metricsConsent) await save();
    }
    await _persistMetrics();
  }

  Future<void> setBreathVoice(bool on) async {
    breathVoice = on;
    await save();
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

  /// Seans sonuna kadar yapıldı mı (tüm hareketler; güvenlik nedeniyle ya da
  /// erken bitirilen seans değil). Eski kayıtlarda alan yok: tamamlanmış sayılır.
  final bool full;

  /// Kalori tahmini kayıt anında ücretsiz gösterildi: sonradan kilitlenmez.
  final bool kcalOpen;

  /// 'body' (hareket seansı) ya da 'mind' (nefes). Mind seansları geçmişte ve
  /// toplamlarda görünür ama Body'nin haftalık hedefine sayılmaz.
  final String kind;
  static const kindBody = 'body';
  static const kindMind = 'mind';
  bool get isMind => kind == kindMind;

  /// Kısa mola: geçmişte ve toplam dakikada görünür, haftalık antrenman
  /// hedefine, seriye ve hatırlatmaya antrenman olarak girmez.
  bool get isBreak => QuickBreaks.all.contains(programId);

  /// Nefes seansında egzersizin kimliği: ad, seçili dilde buradan yazılır.
  final String? ref;

  /// Seans kurucuyla hazırlandıysa modu (K-52).
  final MakerMode? make;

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
    this.full = true,
    this.kcalOpen = false,
    this.kind = kindBody,
    this.ref,
    this.make,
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
        if (!full) 'partial': true,
        if (kcalOpen) 'kcalOpen': true,
        if (kind != kindBody) 'kind': kind,
        if (ref != null) 'ref': ref,
        if (make != null) 'make': make!.name,
      };

  /// Okunamayan tek kayıt atlanır (null); kalan geçmişi düşürmez.
  static SessionRecord? tryJson(Object? raw) {
    try {
      return SessionRecord.fromJson(Map<String, dynamic>.from(raw as Map));
    } catch (_) {
      return null;
    }
  }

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
        full: j['partial'] != true,
        kcalOpen: j['kcalOpen'] == true,
        kind: j['kind'] as String? ?? kindBody,
        ref: j['ref'] as String?,
        make: MakerMode.parse(j['make']),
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

  /// Hareket bazında performans kaydı (eskiden yeniye, en çok [exerciseLogCap]; dolunca
  /// en eskiler gider ama her hareketin ilk kaydı kalır, bkz. [trimLogs]).
  /// Hesap yedeğine rahatsızlık işareti olmadan girer; işaret yalnızca cihazda kalır.
  final List<ExerciseLog> exerciseLog = [];
  static const exerciseLogCap = 2000;

  /// Geçmişte tutulan en çok seans (yaklaşık iki yıl). Hesap yedeği tek belgedir
  /// (900 KB sınırı): iki sınır birlikte bunun altında kalır.
  static const historyCap = 1200;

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

  // ── Ücretsiz katman (bkz. FreeTier) ──

  /// Kamera koçunda harcanan ücretsiz seans hakları (oturum kimliğiyle).
  /// Hesap yedeğine girer; cihazlar arası kimliğe göre birleşir.
  final List<CoachCredit> coachCredits = [];

  /// Bu oturum kimliği daha önce hak harcadıysa true döner; değilse kaydeder.
  Future<void> addCoachCredit(CoachCredit c) async {
    if (coachCredits.any((x) => x.sessionId == c.sessionId)) return;
    final merged = mergeCoachCredits(coachCredits, [c]);
    coachCredits
      ..clear()
      ..addAll(merged);
    await _save();
  }

  /// Koç sekmesindeki tek hareket denemeleri (oturum kimliğiyle, hesaba yedeklenir).
  final List<CoachCredit> coachTries = [];

  Future<void> addCoachTry(CoachCredit c) async {
    if (coachTries.any((x) => x.sessionId == c.sessionId)) return;
    final merged = mergeCoachCredits(coachTries, [c]);
    coachTries
      ..clear()
      ..addAll(merged);
    await _save();
  }

  /// Sunucunun döndürdüğü defteri uygular (sunucu saatli kayıtlar kazanır).
  Future<void> applyServerCoachCredits(Iterable<CoachCredit> server) async {
    final merged = mergeCoachCredits(coachCredits, server);
    coachCredits
      ..clear()
      ..addAll(merged);
    await _save();
  }

  /// Ücretsiz kullanıcının oynatıp düzenleyebildiği özel seans (seçilmemişse
  /// en son düzenlenen). Değiştirme [FreeTier.customSwitchCooldown]'da bir.
  String? freeCustomId;
  DateTime? freeCustomAt;

  /// Ücretsiz katman kurallarının bu hesapta ilk geçerli olduğu an. Bu andan
  /// önceki seansların daha önce gösterilen kalori bilgisi kilitlenmez.
  DateTime? tierSince;

  /// Tamamlanmış (yarım bırakılmamış) kişisel yolculuk seansı sayısı; tüm
  /// yolculuklar birlikte sayılır (baştan başlatmak hakkı yenilemez).
  int get journeyFullSessions => history.where((r) => r.programId == journeyId && r.full && !r.isMind).length;

  /// Ücretsiz kullanıcının etkin özel seansı.
  CustomSession? get activeFreeCustom {
    if (customSessions.isEmpty) return null;
    return customSession(freeCustomId ?? '') ?? customSessions.first;
  }

  /// Aktif özel seans şimdi değiştirilebilir mi (yalnız ücretsiz kullanıcı için anlamlı).
  bool canSwitchFreeCustom(DateTime now) =>
      freeCustomAt == null || customSession(freeCustomId ?? '') == null || !now.isBefore(freeCustomAt!.add(FreeTier.customSwitchCooldown));

  /// Premium sürerken çağrılır: premium bittiğinde kullanıcı ilk etkin seans
  /// seçimini beklemeden yapabilsin (sonraki değişiklikler yine haftada bir).
  void notePremiumActive() {
    if (freeCustomAt == null) return;
    freeCustomAt = null;
    // Sağlayıcı güncellemesi sırasında çağrılabilir: bildirim bir sonraki turda.
    scheduleMicrotask(_save);
  }

  Future<void> chooseFreeCustom(String id, {DateTime? now}) async {
    if (customSession(id) == null || id == activeFreeCustom?.id) return;
    freeCustomId = id;
    freeCustomAt = now ?? DateTime.now();
    await _save();
  }

  /// Tahmini kalori bu kayıtta ücretsiz gösterilir mi: kayıt anında açık
  /// gösterilmiş seanslar, kural öncesi kayıtlar ve nefes seansları.
  bool kcalFreeFor(SessionRecord r) =>
      FreeTier.kcalBasicFree || r.kcalOpen || r.isMind || (tierSince != null && r.at.isBefore(tierSince!));

  /// Sıradaki seansın kalori tahmini ücretsiz mi: ilk [FreeTier.kcalFreeSessions]
  /// tamamlanmış hareket seansı.
  bool get kcalFreeForNext =>
      FreeTier.kcalBasicFree ||
      history.where((x) => x.full && x.kcalOpen && !x.isMind && BodyV2Access.spends(made: x.make != null)).length < FreeTier.kcalFreeSessions;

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
    String? raw;
    try {
      final prefs = await SharedPreferences.getInstance();
      raw = prefs.getString(_key);
      var prefsHasScreening = false;
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        _apply(j);
        // Eski sürümde (ya da depo yazılamadığında) hassas alanlar prefs'teydi.
        prefsHasScreening = j.containsKey('screening');
        legacySensitive = prefsHasScreening || exerciseLog.any((l) => l.discomfort);
      }
      final dev = withCurrentIds(await DeviceOnlyStore.readJson(sensitiveFile));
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
      await _keepBroken(_key, raw);
    }
    loaded = true;
    // Ücretsiz katman bu cihazda ilk kez: önceki kayıtların kalorisi açık kalır.
    final firstTier = tierSince == null && persist;
    if (firstTier) tierSince = DateTime.now();
    notifyListeners();
    // Taşıma: hassas alanlar cihaz-içi depoya yazılır, sonra prefs'ten çıkar.
    if ((legacySensitive || firstTier) && persist) await _save();
  }

  void _apply(Map<String, dynamic> saved) {
    final j = withCurrentIds(saved);
    history
      ..clear()
      ..addAll((j['history'] as List? ?? []).map(SessionRecord.tryJson).whereType<SessionRecord>());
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
    coachCredits
      ..clear()
      ..addAll(mergeCoachCredits([for (final c in (j['coachCredits'] as List? ?? const [])) CoachCredit.fromJson(c)].whereType<CoachCredit>(), const []));
    coachTries
      ..clear()
      ..addAll(mergeCoachCredits([for (final c in (j['coachTries'] as List? ?? const [])) CoachCredit.fromJson(c)].whereType<CoachCredit>(), const []));
    final fc = j['freeCustom'];
    freeCustomId = fc is Map ? fc['id'] as String? : null;
    freeCustomAt = fc is Map && fc['at'] is String ? DateTime.tryParse(fc['at'] as String) : null;
    tierSince = j['tierSince'] is String ? DateTime.tryParse(j['tierSince'] as String) : null;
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
        if (coachCredits.isNotEmpty) 'coachCredits': [for (final c in coachCredits) c.toJson()],
        if (coachTries.isNotEmpty) 'coachTries': [for (final c in coachTries) c.toJson()],
        if (freeCustomId != null) 'freeCustom': {'id': freeCustomId, if (freeCustomAt != null) 'at': freeCustomAt!.toIso8601String()},
        if (tierSince != null) 'tierSince': tierSince!.toIso8601String(),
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
    _trimLogs();
    await _save();
  }

  void _trimLogs() {
    if (exerciseLog.length <= exerciseLogCap) return;
    final kept = trimLogs(exerciseLog, exerciseLogCap, exercise: (l) => l.exerciseId, hasSets: (l) => l.sets.isNotEmpty);
    exerciseLog
      ..clear()
      ..addAll(kept);
  }

  /// Bu hareketin gerçek sonucu yazılmış son kaydı ("geçen sefer"): hangi
  /// antrenmanda yapıldığı fark etmez. Eski kayıtlarda yalnız ağırlık olabilir.
  ExerciseLog? lastResult(String exerciseId) {
    for (final l in exerciseLog.reversed) {
      if (l.exerciseId == exerciseId && !l.skipped && !l.discomfort && (l.sets.isNotEmpty || l.loadKg != null)) return l;
    }
    return null;
  }

  /// Bu hareket kaç antrenmanda ağırlığı yazılarak yapıldı.
  int loadWorkouts(String exerciseId) => exerciseLog.where(
    (l) => l.exerciseId == exerciseId && !l.skipped && !l.discomfort && (l.sets.isEmpty ? l.loadKg != null && l.setsDone > 0 : l.sets.any((s) => s.kg != null)),
  ).length;

  /// Hareketin çalışma ağırlığı daha bulunmadı: set sonunda "nasıl geldi?" diye sorulur.
  bool seeksLoad(Exercise e, StartLoad? start) {
    if (!tracksLoad(e) || (start?.found ?? false)) return false;
    final n = loadWorkouts(e.id);
    return start == null ? n == 0 : n < StartRules.maxWorkouts;
  }

  /// Daha önce kullanılan ağırlıklar, en son kullanılan önce (hızlı seçim için).
  List<double> recentLoads({int limit = 6, required bool Function(String exerciseId) where}) {
    final out = <double>{};
    for (final l in exerciseLog.reversed) {
      if (!where(l.exerciseId)) continue;
      out.addAll([...l.sets.reversed.map((s) => s.kg), l.loadKg].whereType<double>());
      if (out.length >= limit) break;
    }
    return out.take(limit).toList();
  }

  /// Yalnız cihazda duran sağlık kısmı: hesaba özel cihaz içi kasa için
  /// (bkz. PersonalPrefs). Hesaba gitmez.
  Map<String, dynamic> sensitiveForVault() => {
        if (screening != null) 'screening': screening,
        if (hasDiscomfort) 'discomfort': [for (final l in exerciseLog) if (l.discomfort) l.toJson()],
      };

  bool get hasDiscomfort => exerciseLog.any((l) => l.discomfort);

  /// Aynı hesabın kasadaki ağrı işaretlerini ve sağlık sonucunu geri koyar.
  Future<void> addSensitive(Map<String, dynamic> saved) async {
    final j = withCurrentIds(saved);
    screening ??= j['screening'] as String?;
    for (final e in (j['discomfort'] as List? ?? const []).whereType<Map>()) {
      final l = ExerciseLog.fromJson(Map<String, dynamic>.from(e));
      if (l == null) continue;
      final i = exerciseLog.indexWhere((x) => x.key == l.key);
      i < 0 ? exerciseLog.add(l) : exerciseLog[i] = exerciseLog[i].copyWith(discomfort: true);
    }
    exerciseLog.sort((a, b) => a.at.compareTo(b.at));
    _trimLogs();
    await _save();
  }

  /// Ağrı bildirilen hareket kayıtlarını cihazdan siler (geçmiş durur).
  Future<void> dropDiscomfort() async {
    exerciseLog.removeWhere((l) => l.discomfort);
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

  /// Motorun gördüğü yolculuk geçmişi (yalnızca bu yolculuk). [shift]: plan
  /// düzenlenirken yeni sıranın önizlemesi (bkz. [continueJourney]).
  JourneyHistory journeyHistory({int shift = 0}) {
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
            index: (r.sessionIndex! - journeyFrom + shift).clamp(0, 1 << 20),
            effort: switch (r.effort) { Effort.easy => ItemEffort.easy, Effort.hard => ItemEffort.hard, Effort.right => ItemEffort.right, null => null },
          ),
      ],
      // Kendi seansları ve hazır programlar yalnız hareketin hedefini etkiler ([JourneyHistory.elsewhere]).
      log: [for (final l in exerciseLog) if (!l.offPlan && inJourney(l.at)) shift == 0 ? l : l.copyWith(index: (l.index + shift).clamp(0, 1 << 20))],
      prefs: exercisePrefs,
      elsewhere: _elsewhere(),
      sharedLoad: SharedLoad.on,
      checkpoints: journeyCheckpoints,
      startedAt: journeyAt,
      screening: screening,
      v1IntensityStep: intensityFor(journeyId),
    );
  }

  Map<String, List<ExerciseLog>> _elsewhere() {
    final out = <String, List<ExerciseLog>>{};
    for (final l in exerciseLog) {
      if (l.offPlan) (out[l.exerciseId] ??= []).add(l);
    }
    return out;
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

  /// Haftadaki gün sayısı [oldDays]'ten [newDays]'e geçince yolculuktaki sıra:
  /// hafta aynı kalır, o hafta yapılan seanslar sayılır.
  static int indexAfterEdit(int index, {required int oldDays, required int newDays}) =>
      index ~/ oldDays * newDays + math.min(index % oldDays, newDays);

  /// Plan düzenlendi ama ana hedef aynı: yolculuk kaldığı haftadan sürer,
  /// yapılan tekrarlar ve ağırlıklar motorun hafızasında kalır.
  Future<void> continueJourney({required int oldDays, required int newDays}) async {
    final to = indexAfterEdit(journeyIndex, oldDays: oldDays, newDays: newDays), shift = to - journeyIndex;
    if (shift != 0) {
      final from = journeyAt;
      for (var i = 0; i < exerciseLog.length; i++) {
        final l = exerciseLog[i];
        if (l.offPlan || (from != null && l.at.isBefore(from))) continue;
        exerciseLog[i] = l.copyWith(index: (l.index + shift).clamp(0, 1 << 20));
      }
    }
    activeProgramId = journeyId;
    journeyFrom = completedFor(journeyId) - to;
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
    await _afterRecord(r);
  }

  /// Yarım kalıp devam edilen seans: ilk bölümün kaydı ([partialAt]) yerinde
  /// güncellenir, iki ayrı seans görünmez. Kayıt aynı zaman ve başlıkla kalır;
  /// yedek birleştirmesinde cihazdaki (güncel) kayıt kazanır. İlk bölüm hiç
  /// yazılmadıysa (ör. uygulama kapandı) yeni kayıt eklenir.
  Future<void> mergeSession(SessionRecord r, {DateTime? partialAt}) async {
    final i = partialAt == null ? -1 : history.indexWhere((h) => !h.isMind && h.at == partialAt);
    if (i < 0) return recordSession(r);
    final old = history.removeAt(i);
    final merged = SessionRecord(
      at: old.at,
      title: old.title,
      programId: r.programId,
      sessionIndex: r.sessionIndex,
      seconds: r.seconds,
      exercises: r.exercises,
      effort: r.effort ?? old.effort,
      camera: r.camera || old.camera,
      kcal: r.kcal,
      full: r.full,
      kcalOpen: r.kcalOpen || old.kcalOpen,
      ref: r.ref,
      make: r.make ?? old.make,
    );
    history.insert(0, merged);
    await _afterRecord(merged);
  }

  Future<void> _afterRecord(SessionRecord r) async {
    if (history.length > historyCap) history.removeRange(historyCap, history.length);
    final pid = r.programId;
    // Hazır programlarda yalnız TAMAMLANMIŞ seans ilerletir: yarım bırakılan,
    // teknik hatayla kesilen ya da güvenlik nedeniyle durdurulan seans ne
    // programı ilerletir ne de premium programın ücretsiz ilk seansını tüketir
    // (aynı seans yeniden açılır). Yolculuk akışı değişmedi: ücretsiz sayımı
    // journeyFullSessions ile ayrıca yapılır.
    final advances = r.full || pid == journeyId;
    if (pid != null && advances && r.sessionIndex != null && r.sessionIndex! >= completedFor(pid)) {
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
      full: r.full,
      kcalOpen: r.kcalOpen,
      kind: r.kind,
      ref: r.ref,
      make: r.make,
    );
    if (r.programId != null) applyEffort(r.programId!, effort);
    await _save();
  }

  // ── Hesaplanan değerler ──

  static DateTime weekStart(DateTime d) {
    return mondayOf(d);
  }

  /// Haftanın antrenmanları (haftalık hedef, gün noktaları ve seri bunlardan hesaplanır);
  /// nefes ve kısa mola girmez.
  List<SessionRecord> inWeek(DateTime anyDay) {
    final start = weekStart(anyDay);
    final end = addDays(start, 7);
    return history.where((r) => !r.isMind && !r.isBreak && !r.at.isBefore(start) && r.at.isBefore(end)).toList();
  }

  /// Haftanın her günü (Pzt=0) için seans yapıldı mı?
  List<bool> weekDays(DateTime anyDay) {
    final days = List<bool>.filled(7, false);
    for (final r in inWeek(anyDay)) {
      days[r.at.weekday - 1] = true;
    }
    return days;
  }

  /// Haftanın her günü (Pzt=0) için: antrenman yalnız yarım mı kaldı (sonuna kadar yapılan yok).
  List<bool> halfDays(DateTime anyDay) {
    final half = weekDays(anyDay);
    for (final r in inWeek(anyDay)) {
      if (r.full) half[r.at.weekday - 1] = false;
    }
    return half;
  }

  /// Tüm kayıtlar (antrenman + nefes). Ekranlar türe göre ayrı toplamları kullanır.
  int get totalSessions => history.length;

  // ── Türe göre ayrı toplamlar (UX V2 · D6). Kayıtlar değiştirilmez; eski
  // kayıtlarda tür yoksa `body` sayılır (SessionRecord.fromJson). ──
  Iterable<SessionRecord> get bodyHistory => history.where((r) => !r.isMind);
  Iterable<SessionRecord> get mindHistory => history.where((r) => r.isMind);
  int get bodySessions => bodyHistory.length;
  int get mindSessions => mindHistory.length;

  /// Aktif egzersiz dakikası: yalnız antrenman (nefes dakikası eklenmez).
  int get bodyMinutes => (bodyHistory.fold<int>(0, (s, r) => s + r.seconds) / 60).round();
  int get mindMinutes => (mindHistory.fold<int>(0, (s, r) => s + r.seconds) / 60).round();

  /// Geçmişte kamera kullanılan antrenman sayısı.
  int get cameraSessions => bodyHistory.where((r) => r.camera).length;

  /// Haftanın yaklaşık enerjisi: yalnız antrenman kayıtları (nefes kcal saymaz).
  int kcalInWeek(DateTime anyDay) {
    final start = weekStart(anyDay);
    final end = addDays(start, 7);
    return history.where((r) => !r.isMind && !r.at.isBefore(start) && r.at.isBefore(end)).fold<int>(0, (s, r) => s + (r.kcal ?? 0));
  }

  /// Bu haftanın nefes kayıtları (haftalık antrenman hedefine sayılmaz).
  List<SessionRecord> mindInWeek(DateTime anyDay) {
    final start = weekStart(anyDay);
    final end = addDays(start, 7);
    return history.where((r) => r.isMind && !r.at.isBefore(start) && r.at.isBefore(end)).toList();
  }

  /// Bir gündeki kayıt türleri (takvim): (antrenman var mı, nefes var mı).
  (bool body, bool mind) dayKinds(DateTime day) {
    var b = false, m = false;
    for (final r in history) {
      if (r.at.year == day.year && r.at.month == day.month && r.at.day == day.day) {
        if (r.isMind) {
          m = true;
        } else {
          b = true;
        }
      }
    }
    return (b, m);
  }

  /// Tüm kayıtların dakikası (geriye dönük uyumluluk; ekranlarda kullanılmaz).
  int get totalMinutes => (history.fold<int>(0, (s, r) => s + r.seconds) / 60).round();

  /// Haftalık hedefin tutturulduğu ardışık haftalar (bu hafta dahil, bitmemişse atlanır).
  int weeksStreak(int weeklyGoal, DateTime now) {
    var streak = 0;
    var cursor = weekStart(now);
    if (inWeek(cursor).length < weeklyGoal) cursor = addDays(cursor, -7);
    while (inWeek(cursor).length >= weeklyGoal && weeklyGoal > 0) {
      streak++;
      cursor = addDays(cursor, -7);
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
    // Hesap değişiminde önceki hesabın ücretsiz hakları, özel seansları ve
    // favorileri yeni hesaba geçmez (yeni hesabınkiler hesaptan gelir).
    coachCredits.clear();
    coachTries.clear();
    freeCustomId = null;
    freeCustomAt = null;
    customSessions.clear();
    customAt = null;
    favorites.clear();
    favoritesAt = null;
    tierSince = DateTime.now();
    await _save();
  }
}

/// Sunucudaki hak defteri (Cloud Functions `claimCoachSession`): oturumu
/// sunucu saatiyle kaydeder ve hesabın güncel defterini döner. Sunucu yoksa
/// ya da ulaşılamazsa null; hak cihaz defteriyle yürür, sonra birleşir.
typedef CoachCreditRemote = Future<List<CoachCredit>?> Function(String sessionId);

/// Kamera koçu erişimi (2026-12-13 kararı, bkz. [FreeTier]):
/// - Ücretsiz: ilk 2 kamera destekli seans, sonra son ücretsiz seanstan 7 gün
///   sonra 1 seans. Premium sınırsız ve ücretsiz hak harcamaz.
/// - Hak SEANS başına harcanır (hareket başına değil) ve yalnız kamera kişiyi
///   gerçekten takip etmeye başladığında ([claim]). İzin reddi, kalibrasyon ya
///   da algılama hatası, kamerayı açıp kapatmak, duraklatmak hak harcamaz;
///   aynı oturum kimliği ikinci kez harcamaz.
/// - Hak seans başlarken kontrol edilir; seans ortasında kamera hak yüzünden
///   kapanmaz.
/// - Eski "5 hareket" sayacı (`evenly_coach_trials_used`) okunmaz: herkes yeni
///   sistemin 2 ücretsiz seansıyla başlar (kimse hak kaybetmez).
class CoachAccess extends ChangeNotifier {
  CoachAccess({this.remote, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  CoachCreditRemote? remote;
  final DateTime Function() _clock;
  BodyProgress? _progress;

  /// Hak defterinin tutulduğu (hesaba yedeklenen) ilerleme modeline bağlanır.
  void bind(BodyProgress progress) {
    if (identical(progress, _progress)) return;
    _progress?.removeListener(notifyListeners);
    _progress = progress;
    progress.addListener(notifyListeners);
    scheduleMicrotask(notifyListeners);
  }

  List<CoachCredit> get _ledger => _progress?.coachCredits ?? const [];

  CoachAllowance get allowance => CoachAllowance.of(_ledger, _clock());

  /// Ekranda gösterilen kalan ücretsiz seans.
  int get remaining => allowance.remaining;

  /// Hak yoksa sıradaki ücretsiz seansın zamanı.
  DateTime? get nextFreeAt => allowance.nextAt;

  bool claimed(String sessionId) => _ledger.any((c) => c.sessionId == sessionId);

  /// Bu oturumda kamera açılabilir mi.
  bool canStart(bool isPremium, {String? sessionId}) =>
      isPremium || (sessionId != null && claimed(sessionId)) || allowance.available;

  // ── Koç sekmesi: tek hareket denemeleri (tam seans hakkından bağımsız) ──

  List<CoachCredit> get _tries => _progress?.coachTries ?? const [];

  /// Kalan tek hareket denemesi.
  int get movesLeft {
    final used = _tries.map((c) => c.sessionId).toSet().length;
    return (FreeTier.coachMoveTries - used).clamp(0, FreeTier.coachMoveTries);
  }

  bool canTryMove(bool isPremium, {String? sessionId}) =>
      isPremium || (sessionId != null && _tries.any((c) => c.sessionId == sessionId)) || movesLeft > 0;

  /// Tek hareket denemesi gerçekten yapıldı (bkz. FreeTier.coachUseQualifies): bir kez düşer.
  Future<void> claimMove(String sessionId, {required bool isPremium}) async {
    if (isPremium) return;
    await _progress?.addCoachTry(CoachCredit(sessionId, _clock()));
  }

  /// Kamera bu oturumda gerçekten kullanıldı (ilk geçerli tekrar ya da yeterli
  /// tutuş, bkz. FreeTier.coachUseQualifies): hak (bir kez) harcanır.
  Future<void> claim(String sessionId, {required bool isPremium}) async {
    if (isPremium || claimed(sessionId)) return;
    final p = _progress;
    if (p == null) return;
    await p.addCoachCredit(CoachCredit(sessionId, _clock()));
    final r = remote;
    if (r == null) return;
    try {
      final server = await r(sessionId);
      if (server != null) await p.applyServerCoachCredits(server);
    } catch (_) {
      // Çevrimdışı ya da sunucu yok: cihaz defteri geçerli, sonra birleşir.
    }
  }

  @override
  void dispose() {
    _progress?.removeListener(notifyListeners);
    super.dispose();
  }
}

/// Yeni bir kamera oturum kimliği (seans başına bir tane).
String newCoachSessionId() {
  final r = math.Random.secure();
  return List.generate(16, (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
}
