import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/device_only_store.dart';
import '../../../core/storage/local_owner.dart';

import '../domain/body_models.dart';
import '../domain/energy.dart';
import '../domain/journey_v2/performance.dart' show ExerciseLog;
import '../domain/merged_exercises.dart';
import '../domain/same_movement.dart';
import '../domain/session_builder.dart';
import '../domain/session_maker.dart' show MakeRequest;
import 'body_state.dart';
import 'session_player_controller.dart';

/// Yarım kalan antrenmana "kaldığın yerden" devam (2026-12-21 kararı).
///
/// Kurallar (fizyoterapist kararı):
/// - Aradan [directWindow] (20 dk) geçmediyse: kalınan hareketin BAŞINDAN devam
///   (yarım set sayılmaz). Kaslar hâlâ ısınmış.
/// - 20 dk – gün sonu: önce KISA ISINMA (seansın kendi ısınmasından en fazla
///   [warmupItems] hareket, tek set), sonra kalınan hareketten devam.
///   Isınmanın etkisi 15–30 dk dinlenmede büyük ölçüde kaybolur.
/// - Ertesi gün ya da sonrası: devam teklifi yok; yarım kayıt geçmişte kalır.
/// - Güvenlik nedeniyle durdurulan seans: devam yok (kayıt silinir).
/// - Ağrı/rahatsızlık işaretlenen hareket kalan listeden çıkarılır (yerine
///   alternatif seçildiyse alternatif listede zaten durur).
/// - Kullanıcı her zaman "Baştan başla" diyebilir.
/// - Bugün'de devam yalnız kişinin planında teklif edilir ([ResumePoint.onToday]): yolculuk ve
///   Body'den başlattığı haftalık program. Body'de hazırlanan seans yalnız orada sürer ve
///   planın bekleyen seansının yerini almaz. Yarım kalan kısa mola, tek seans ya da
///   kendi kurduğu seans yalnız geçmişe yazılır (2026-12-26 kararı).
///
/// Kayıt YALNIZ cihazda tutulur (sunucuya, yedeğe gitmez) ve gün bitince
/// geçersiz olur. Kamera koçu devamda açılmaz (yeni bir kamera hakkı harcamasın).
enum ResumeMode { direct, warmup, none }

class ResumePoint {
  static const directWindow = Duration(minutes: 20);
  static const warmupItems = 2;

  /// En az bu kadar adımı olan seanslar için devam tutulur (tek hareket
  /// denemeleri ve çok kısa molalar için değil).
  static const minItems = 3;

  /// Bu kadar kısa seanslar geçmişe yazılmaz (yanlışlıkla başlatıp kapatma).
  static const minRecordSeconds = 45;

  /// Seans kimliği: aynı seans tamamlanınca kayıt silinir.
  final String key;
  final String? programId;
  final int? sessionIndex;
  final LText title;

  /// Seansın tam adım listesi (seans içi değiştirmeler dahil).
  final List<BuiltItem> items;

  /// Kalınan adım: devam bu adımın BAŞINDAN.
  final int itemIndex;

  /// Bu ana kadar yapılanlar (kayıt birleştirmesi için).
  final int seconds;
  final int workSeconds;
  final int completedItems;
  final int easierSwaps;

  /// Ağrı/rahatsızlık işaretlenen hareketler: kalan listeden çıkarılır.
  final Set<String> discomfortIds;
  final bool lowEnergy;

  /// Kesintinin zamanı.
  final DateTime savedAt;

  /// İlk bölüm geçmişe yarım seans olarak yazıldıysa o kaydın zamanı:
  /// devam bitince aynı kayıt güncellenir (iki ayrı seans görünmez).
  final DateTime? recordAt;

  /// Bitmiş hareketlerin gerçek sonuçları; henüz geçmişe yazılmadı (ör. uygulama
  /// kapandı). Geçmişe yazılınca buradan silinir ([ResumeStore.attachRecord]).
  final List<ExerciseLog> logs;

  /// Seans kurucuyla hazırlandıysa seçimi: devam ederken değiştirme ve kolaylaştırma da ona uyar.
  final MakeRequest? made;

  /// Seanslarım'dan başlatıldıysa kaydın taşıdığı seçim ([CustomSession.rules]).
  final MakeRequest? rules;

  /// Yarım kalan hareketin yapılmış setleri. Devam edilirse hareket baştan
  /// başladığı için kullanılmaz; edilmezse geçmişe yazılır ([ResumeStore.settle]).
  final ExerciseLog? open;

  /// Yarım kalırsa "devam et" denir mi: planın seansı ya da Body'de bugün için hazırlanan seans.
  final bool offered;

  /// Bugün'deki devam kartı yalnız planın seansı içindir; hazırlanan seans Body'de sürer (K-52).
  bool get onToday => offered && made == null;

  const ResumePoint({
    required this.key,
    this.programId,
    this.sessionIndex,
    required this.title,
    required this.items,
    required this.itemIndex,
    required this.seconds,
    required this.workSeconds,
    required this.completedItems,
    this.easierSwaps = 0,
    this.discomfortIds = const {},
    this.lowEnergy = false,
    required this.savedAt,
    this.recordAt,
    this.logs = const [],
    this.open,
    this.offered = true,
    this.made,
    this.rules,
  });

  static String keyOf(BuiltSession s) =>
      '${s.programId ?? '-'}|${s.sessionIndex ?? '-'}|${s.items.map((i) => (i.adaptedFrom ?? i.exercise).id).take(6).join(',')}';

  bool get valid => items.isNotEmpty && itemIndex >= 0 && itemIndex < items.length;

  /// Kalan adım sayısı (devam ekranındaki "4/10" için: [itemIndex] + 1 / [items]).
  int get total => items.length;

  /// Ağrı işaretleri geçmişe yazılacak biçimde.
  /// Kendileri ayrı, yedeğe girmeyen depoda durur; [logs] içinde yer almaz.
  List<ExerciseLog> discomfortLogs(int journeyFrom) {
    final journey = programId == BodyProgress.journeyId;
    return [
      for (final (i, id) in discomfortIds.indexed)
        ExerciseLog(
          exerciseId: id,
          family: items.where((x) => x.exercise.id == id).firstOrNull?.exercise.family,
          at: savedAt.add(Duration(milliseconds: 500 + i)),
          index: journey ? (sessionIndex ?? 0) - journeyFrom : 0,
          setsPlanned: 0,
          setsDone: 0,
          target: 0,
          done: 0,
          offPlan: !journey,
          discomfort: true,
        ),
    ];
  }

  BuiltSession get session => BuiltSession(programId: programId, sessionIndex: sessionIndex, title: title, items: items);

  ResumePoint copyWith({DateTime? recordAt}) => ResumePoint(
        key: key,
        programId: programId,
        sessionIndex: sessionIndex,
        title: title,
        items: items,
        itemIndex: itemIndex,
        seconds: seconds,
        workSeconds: workSeconds,
        completedItems: completedItems,
        easierSwaps: easierSwaps,
        discomfortIds: discomfortIds,
        lowEnergy: lowEnergy,
        savedAt: savedAt,
        recordAt: recordAt ?? this.recordAt,
        logs: logs,
        open: open,
        offered: offered,
        made: made,
        rules: rules,
      );

  Map<String, dynamic> toJson() => {
        'owner': LocalOwner.id,
        'key': key,
        'programId': programId,
        'sessionIndex': sessionIndex,
        'title': title.values,
        'items': [
          for (final it in items)
            {
              'ex': it.exercise.id,
              'block': it.block.name,
              'sets': it.sets,
              'rest': it.restSeconds,
              'dosage': {
                'type': it.dosage.type == DosageType.time ? 'time' : 'reps',
                'amount': it.dosage.amount,
                'perSide': it.dosage.perSide,
                'tempo': it.dosage.secondsPerRep,
                if (it.dosage.style != RepStyle.normal) 'style': it.dosage.style.name,
              },
              if (it.adaptedFrom != null) 'from': it.adaptedFrom!.id,
              if (it.fullAmount != null) 'full': it.fullAmount,
            },
        ],
        'itemIndex': itemIndex,
        'seconds': seconds,
        'work': workSeconds,
        'completed': completedItems,
        'easier': easierSwaps,
        if (discomfortIds.isNotEmpty) 'discomfort': discomfortIds.toList(),
        if (lowEnergy) 'lowEnergy': true,
        'savedAt': savedAt.toIso8601String(),
        if (recordAt != null) 'recordAt': recordAt!.toIso8601String(),
        if (logs.isNotEmpty) 'logs': [for (final l in logs) l.toJson(withSensitive: false)],
        if (open != null) 'open': open!.toJson(withSensitive: false),
        if (!offered) 'offered': false,
        if (made != null) 'make': made!.toJson(),
        if (rules != null) 'rules': rules!.toJson(),
      };

  /// Kütüphanede artık olmayan bir hareket varsa null (eski içerik): devam
  /// teklif edilmez, kullanıcı baştan başlar.
  static ResumePoint? fromJson(Map<String, dynamic> j, Map<String, Exercise> library) {
    try {
      final items = <BuiltItem>[];
      for (final raw in (j['items'] as List)) {
        final m = Map<String, dynamic>.from(raw as Map);
        final ex = library[m['ex']];
        if (ex == null) return null;
        items.add(BuiltItem(
          exercise: ex,
          block: BlockKind.values.firstWhere((b) => b.name == m['block'], orElse: () => BlockKind.main),
          sets: (m['sets'] as num).toInt(),
          restSeconds: (m['rest'] as num).toInt(),
          dosage: Dosage.fromJson(m['dosage']),
          adaptedFrom: m['from'] == null ? null : library[m['from']],
          fullAmount: (m['full'] as num?)?.toInt(),
        ));
      }
      final p = ResumePoint(
        key: j['key'] as String,
        programId: j['programId'] as String?,
        sessionIndex: (j['sessionIndex'] as num?)?.toInt(),
        title: LText.fromJson(j['title']),
        items: items,
        itemIndex: (j['itemIndex'] as num).toInt(),
        seconds: (j['seconds'] as num?)?.toInt() ?? 0,
        workSeconds: (j['work'] as num?)?.toInt() ?? 0,
        completedItems: (j['completed'] as num?)?.toInt() ?? 0,
        easierSwaps: (j['easier'] as num?)?.toInt() ?? 0,
        discomfortIds: {for (final d in (j['discomfort'] as List? ?? const [])) d.toString()},
        lowEnergy: j['lowEnergy'] == true,
        savedAt: DateTime.parse(j['savedAt'] as String),
        recordAt: j['recordAt'] == null ? null : DateTime.tryParse(j['recordAt'] as String),
        logs: [for (final l in (j['logs'] as List? ?? const [])) ExerciseLog.fromJson(Map<String, dynamic>.from(l as Map))].whereType<ExerciseLog>().toList(),
        open: j['open'] == null ? null : ExerciseLog.fromJson(Map<String, dynamic>.from(j['open'] as Map)),
        offered: j['offered'] != false,
        made: MakeRequest.fromJson(j['make']),
        rules: MakeRequest.fromJson(j['rules']),
      );
      return p.valid ? p : null;
    } catch (_) {
      return null;
    }
  }
}

/// Yolculukta sıradaki seansa geçmek için seansın en az yarısı yapılmış olmalı;
/// azı yapıldıysa kayıt tutulur ama sıra ilerlemez (null): aynı seans yeniden gelir.
int? stepIndex(BuiltSession s, int completedItems) =>
    s.programId == BodyProgress.journeyId && completedItems * 2 < s.items.length ? null : s.sessionIndex;

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Aradan geçen süreye göre devam biçimi.
ResumeMode resumeModeFor(ResumePoint p, DateTime now) {
  if (!p.valid || !p.offered || p.items.length < ResumePoint.minItems || !_sameDay(p.savedAt, now)) return ResumeMode.none;
  final gap = now.difference(p.savedAt);
  if (gap.isNegative) return ResumeMode.none; // saat geri alınmış
  return gap <= ResumePoint.directWindow ? ResumeMode.direct : ResumeMode.warmup;
}

/// Devam oturumu: oynatılacak adımlar ve başa eklenen ısınma sayısı.
class ResumeRun {
  final ResumePoint point;
  final List<BuiltItem> items;

  /// Başa eklenen kısa ısınma adımı sayısı (asıl seansa sayılmaz).
  final int prefix;

  /// [items] içindeki her adımın asıl seanstaki yeri (ısınma için -1).
  final List<int> sourceIndex;
  const ResumeRun._(this.point, this.items, this.prefix, this.sourceIndex);

  /// Kurallara göre devam listesini kurar; devam yoksa null.
  static ResumeRun? build(ResumePoint p, DateTime now) {
    final mode = resumeModeFor(p, now);
    if (mode == ResumeMode.none) return null;
    final rest = <BuiltItem>[];
    final src = <int>[];
    for (var i = p.itemIndex; i < p.items.length; i++) {
      final it = p.items[i];
      if (SameMovement.isIn(it.exercise, p.discomfortIds)) continue; // ağrı işaretlenen hareket tekrar gelmez
      rest.add(it);
      src.add(i);
    }
    if (rest.isEmpty) return null;
    final warm = <BuiltItem>[];
    // Kalınan yer zaten ısınmanın içindeyse ısınma oradan sürer; ayrıca eklenmez.
    if (mode == ResumeMode.warmup && p.items[p.itemIndex].block != BlockKind.warmup) {
      for (final it in p.items) {
        if (warm.length >= ResumePoint.warmupItems) break;
        if (it.block != BlockKind.warmup || SameMovement.isIn(it.exercise, p.discomfortIds)) continue;
        warm.add(BuiltItem(exercise: it.exercise, block: BlockKind.warmup, sets: 1, dosage: it.dosage, restSeconds: it.restSeconds, adaptedFrom: it.adaptedFrom));
      }
    }
    return ResumeRun._(p, [...warm, ...rest], warm.length, [for (var i = 0; i < warm.length; i++) -1, ...src]);
  }

  bool get hasWarmup => prefix > 0;

  /// Isınmadan sonra asıl seansta tamamlanan adım sayısı.
  int completedOfSession(SessionPlayerController c) {
    var n = 0;
    for (var i = prefix; i < c.items.length; i++) {
      if ((c.setsDoneAt[i] ?? 0) >= c.items[i].sets && !c.removedAt.contains(i)) n++;
    }
    return n;
  }

  /// Oynatıcının şu anki adımının asıl seanstaki yeri (ısınmadaysa kalınan yer).
  int sourceItem(int playerIndex) {
    if (playerIndex < 0 || playerIndex >= sourceIndex.length) return point.itemIndex;
    final s = sourceIndex[playerIndex];
    return s < 0 ? point.itemIndex : s;
  }
}

/// Cihazdaki tek devam kaydı (en son kesilen seans).
///
/// Kayıt sahibinindir ([LocalOwner]): sahibi belli olmayan ya da başkasına ait
/// kayıt gösterilmez. Ağrı işaretlenen hareketler yedeğe girmeyen depoda durur.
class ResumeStore extends ChangeNotifier {
  static const prefKey = 'evenly_resume_v1';
  static const sensitiveFile = 'resume_sensitive_v1';
  static const _split = 'sensitive';
  static final ResumeStore instance = ResumeStore();

  Map<String, dynamic>? _raw;
  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(prefKey);
    try {
      var r = s == null ? null : Map<String, dynamic>.from(jsonDecode(s) as Map);
      if (r != null && r.remove(_split) == true) {
        // Ağrı işaretleri okunamıyorsa (ör. yedekten dönen telefon) devam teklif edilmez.
        final d = await DeviceOnlyStore.readJson(sensitiveFile);
        r = d is Map && d['savedAt'] == r['savedAt'] ? {...r, 'discomfort': d['ids']} : null;
      }
      _raw = withCurrentIds(r);
    } catch (_) {
      _raw = null;
    }
    _loaded = true;
    notifyListeners();
  }

  /// Kayıtlı nokta (kütüphaneye göre çözülür); yoksa ya da bozuksa null.
  ResumePoint? point(Map<String, Exercise> library) => _mine ? ResumePoint.fromJson(_raw!, library) : null;

  bool get _mine => _raw != null && _raw!['owner'] == LocalOwner.id;

  /// Kaydın kendisi (hesap değişiminde kasaya koymak için; bkz. PersonalPrefs).
  Map<String, dynamic>? get raw => _raw;

  Future<void> replace(Map<String, dynamic>? raw) async {
    _raw = withCurrentIds(raw);
    _loaded = true;
    notifyListeners();
    await _write();
  }

  /// Bugün devam edilebilir bir nokta.
  ResumeRun? runFor(Map<String, Exercise> library, DateTime now) {
    final p = point(library);
    return p == null ? null : ResumeRun.build(p, now);
  }

  Future<void> save(ResumePoint p) async {
    // Aynı seansın önceki bölümü geçmişe yazıldıysa o kaydın zamanı korunur.
    final prev = _raw;
    final keepRecord = p.recordAt == null && prev != null && _mine && prev['key'] == p.key && prev['recordAt'] != null;
    _raw = (keepRecord ? p.copyWith(recordAt: DateTime.tryParse(prev['recordAt'] as String)) : p).toJson();
    notifyListeners();
    await _write();
  }

  /// Yarım seans geçmişe yazıldı: devam bitince bu kayıt güncellenir.
  Future<void> attachRecord(String key, DateTime at) async {
    if (!_mine || _raw!['key'] != key) return;
    _raw = {..._raw!, 'recordAt': at.toIso8601String()}
      ..remove('logs')
      ..remove('open');
    await _write();
  }

  /// Uygulama seans ortasında kapandıysa (pil, çökme, arka planda kapanma)
  /// yapılan kısım geçmişe hiç yazılmamıştır. Aynı gün devam edilmezse ya da
  /// yerine başka seans başlarsa yarım seans olarak yazılır ve kayıt kapanır.
  /// [force]: devam teklifi sürse de yaz (yeni seans başlıyor).
  Future<void> settle(BodyProgress progress, Map<String, Exercise> library, {EnergyBasis basis = const EnergyBasis(), String lang = 'tr', DateTime? now, bool force = false}) async {
    if (!_loaded) await load();
    final p = point(library);
    if (p == null || (!force && resumeModeFor(p, now ?? DateTime.now()) != ResumeMode.none)) return;
    // Buraya kadar bekleme yok: ikinci çağrı aynı kaydı bulmaz, başlayan seans kendi kaydını hemen koyabilir.
    _raw = null;
    notifyListeners();
    await writeUnfinished(p, progress, basis: basis, lang: lang);
    await _write();
  }

  /// [p]'nin yapılan kısmını geçmişe yarım seans olarak yazar; bekleyen kayda dokunmaz.
  static Future<void> writeUnfinished(ResumePoint p, BodyProgress progress, {EnergyBasis basis = const EnergyBasis(), String lang = 'tr'}) async {
    await progress.ready;
    if (p.recordAt == null && !progress.history.any((r) => r.at == p.savedAt)) {
      final counts = p.workSeconds >= ResumePoint.minRecordSeconds;
      // Rahatsızlık, seans kısa olsa da bir sonraki seansın güvenliği için kalır.
      await progress.recordExerciseLogs([if (counts) ...p.logs, if (counts && p.open != null) p.open!, ...p.discomfortLogs(progress.journeyFrom)]);
      if (counts) {
        await progress.recordSession(SessionRecord(
          at: p.savedAt,
          title: p.title.of(lang),
          programId: p.programId,
          sessionIndex: stepIndex(p.session, p.completedItems),
          seconds: p.seconds,
          exercises: p.completedItems,
          kcal: EnergyEstimate.display(EnergyEstimate.forPerformed(p.items, seconds: p.seconds, workSeconds: p.workSeconds, basis: basis)),
          full: false,
          kcalOpen: progress.kcalFreeForNext,
          make: p.made?.mode,
        ));
      }
    }
  }

  /// [key] verilirse yalnız o seansın kaydı silinir.
  Future<void> clear({String? key}) async {
    if (_raw == null || (key != null && _raw!['key'] != key)) return;
    _raw = null;
    notifyListeners();
    await _write();
  }

  Future<void> _write() async {
    final p = await SharedPreferences.getInstance();
    final r = _raw;
    final had = (p.getString(prefKey) ?? '').contains('"$_split"');
    final ids = r?['discomfort'] as List?;
    var separate = false;
    if (ids != null && ids.isNotEmpty) {
      separate = await DeviceOnlyStore.writeJson(sensitiveFile, {'savedAt': r!['savedAt'], 'ids': ids});
    } else if (had) {
      await DeviceOnlyStore.writeJson(sensitiveFile, null);
    }
    if (r == null) {
      await p.remove(prefKey);
    } else {
      await p.setString(prefKey, jsonEncode(separate ? ({...r, _split: true}..remove('discomfort')) : r));
    }
  }

  @visibleForTesting
  void debugReset() {
    _raw = null;
    _loaded = false;
  }
}
