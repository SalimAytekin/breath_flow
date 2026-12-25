/// Hareket bazlı performans kaydı (Exercise Journey V2, plan §4.8).
///
/// Saf Dart. Bir kayıt, yolculuk seansındaki tek bir hareketin ne kadar
/// yapıldığını tutar. Görüntü, kilo ya da sağlık bilgisi içermez; yalnızca
/// [discomfort] işareti hassastır ve hesap yedeğine/Analytics'e girmez.
library;

import '../body_models.dart' show RepStyle;
import '../set_tracking.dart';

/// Hareketin ne kadar zor geldiği (seans sonu ya da hareket bazlı).
enum ItemEffort { easy, right, hard }

/// Tekrarın nereden geldiği: kendi bildirimi, tempo sayımı ya da kamera.
/// Kamera yalnızca doğrulanmış (validated) harekette karar verisi olur.
enum PerfSource { self, tempo, camera }

T? _byName<T extends Enum>(List<T> values, Object? name) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return null;
}

class ExerciseLog {
  final String exerciseId;

  /// Hareket ailesi (içerikteki `family`); eski içerikte boş olabilir.
  final String? family;
  final DateTime at;

  /// Yolculuk içindeki seans sırası.
  final int index;
  final int setsPlanned;
  final int setsDone;

  /// Set başına hedef (tekrar ya da saniye).
  final int target;

  /// Set başına yapılan ortalama (tekrar ya da saniye).
  final int done;
  final bool timed;

  /// Hareketin ağırlığı (setlerde farklıysa en çok kullanılan).
  final double? loadKg;

  /// Gerçekten yapılan setler, sırasıyla. Boşsa kayıt eskidir ya da hareket
  /// tempoyla kendiliğinden akmıştır: o zaman tekrar "yapıldı" diye gösterilmez.
  final List<SetResult> sets;

  /// Kişisel yolculuğun dışında yapıldı (kendi seansı, hazır program ya da
  /// seans içinde bırakılan hareket): "geçen sefer" bilgisinde görünür,
  /// yolculuğun hesabına girmez.
  final bool offPlan;

  /// Nasıl yapıldı: normal, yavaş iniş ya da beklemeli.
  final RepStyle style;
  final ItemEffort? effort;
  final PerfSource source;

  /// Bu hareket kullanıcının değiştirmesiyle geldiyse asıl hareket.
  final String? swappedFrom;

  /// Kullanıcı hareketi atladı.
  final bool skipped;

  /// Düşük enerjili gün: ilerleme/gerileme kararına sayılmaz.
  final bool lowEnergy;

  /// Kullanıcı bu harekette ağrı/rahatsızlık bildirdi. Yalnızca cihazda kalır.
  final bool discomfort;

  const ExerciseLog({
    required this.exerciseId,
    this.family,
    required this.at,
    required this.index,
    required this.setsPlanned,
    required this.setsDone,
    required this.target,
    required this.done,
    this.timed = false,
    this.loadKg,
    this.sets = const [],
    this.offPlan = false,
    this.style = RepStyle.normal,
    this.effort,
    this.source = PerfSource.self,
    this.swappedFrom,
    this.skipped = false,
    this.lowEnergy = false,
    this.discomfort = false,
  });

  /// Planın ne kadarı yapıldı (0..1+).
  double get completion {
    if (setsPlanned <= 0 || target <= 0) return skipped ? 0 : 1;
    return (setsDone * done) / (setsPlanned * target);
  }

  /// Gerçekten yapılan tekrar biliniyor ve hedefin üstünde.
  bool get exceeded => sets.isNotEmpty && !timed && fullyDone && done > target;

  bool get fullyDone => !skipped && setsDone >= setsPlanned && done >= target;

  /// Setler elle düzeltilince ortalama ve ağırlık yeniden hesaplanır.
  ExerciseLog withSets(List<SetResult> v) => copyWith(sets: v, done: timed ? done : averageOf(v), loadKg: mainLoad(v));

  /// Set başına ortalama, aşağı yuvarlanır (eksik tekrar tamamlanmış sayılmaz).
  static int averageOf(List<SetResult> v) => v.isEmpty ? 0 : v.fold<int>(0, (s, x) => s + x.amount) ~/ v.length;

  ExerciseLog copyWith({ItemEffort? effort, double? loadKg, bool? discomfort, int? done, int? setsDone, List<SetResult>? sets, int? index}) => ExerciseLog(
        exerciseId: exerciseId,
        family: family,
        at: at,
        index: index ?? this.index,
        setsPlanned: setsPlanned,
        setsDone: setsDone ?? this.setsDone,
        target: target,
        done: done ?? this.done,
        timed: timed,
        loadKg: loadKg ?? this.loadKg,
        sets: sets ?? this.sets,
        offPlan: offPlan,
        style: style,
        effort: effort ?? this.effort,
        source: source,
        swappedFrom: swappedFrom,
        skipped: skipped,
        lowEnergy: lowEnergy,
        discomfort: discomfort ?? this.discomfort,
      );

  /// [withSensitive] false iken rahatsızlık işareti yazılmaz (hesap yedeği).
  Map<String, dynamic> toJson({bool withSensitive = true}) => {
        'ex': exerciseId,
        if (family != null) 'fam': family,
        'at': at.toIso8601String(),
        'i': index,
        'sp': setsPlanned,
        'sd': setsDone,
        't': target,
        'd': done,
        if (timed) 'tm': true,
        if (loadKg != null) 'kg': loadKg,
        if (sets.isNotEmpty) 'r': [for (final s in sets) s.amount],
        // Ağırlık bütün setlerde aynıysa yalnız 'kg' yazılır.
        if (sets.any((s) => s.kg != loadKg)) 'ks': [for (final s in sets) s.kg],
        if (offPlan) 'op': true,
        if (style != RepStyle.normal) 'st': style.name,
        if (effort != null) 'e': effort!.name,
        if (source != PerfSource.self) 'src': source.name,
        if (swappedFrom != null) 'sw': swappedFrom,
        if (skipped) 'sk': true,
        if (lowEnergy) 'lo': true,
        if (withSensitive && discomfort) 'dc': true,
      };

  static ExerciseLog? fromJson(Map<String, dynamic> j) {
    final at = j['at'] is String ? DateTime.tryParse(j['at'] as String) : null;
    final id = j['ex'];
    if (at == null || id is! String) return null;
    int n(Object? v) => v is num ? v.toInt() : 0;
    final kg = (j['kg'] as num?)?.toDouble();
    final r = j['r'] is List ? j['r'] as List : const [], ks = j['ks'];
    return ExerciseLog(
      exerciseId: id,
      family: j['fam'] as String?,
      at: at,
      index: n(j['i']),
      setsPlanned: n(j['sp']),
      setsDone: n(j['sd']),
      target: n(j['t']),
      done: n(j['d']),
      timed: j['tm'] == true,
      loadKg: kg,
      sets: [
        for (var i = 0; i < r.length; i++)
          SetResult(n(r[i]), kg: ks is List ? (i < ks.length && ks[i] is num ? (ks[i] as num).toDouble() : null) : kg),
      ],
      offPlan: j['op'] == true,
      style: _byName(RepStyle.values, j['st']) ?? RepStyle.normal,
      effort: _byName(ItemEffort.values, j['e']),
      source: _byName(PerfSource.values, j['src']) ?? PerfSource.self,
      swappedFrom: j['sw'] as String?,
      skipped: j['sk'] == true,
      lowEnergy: j['lo'] == true,
      discomfort: j['dc'] == true,
    );
  }

  /// Birleştirme anahtarı (iki cihazdan gelen kayıtlar için).
  String get key => '$exerciseId@${at.toIso8601String()}';
}

/// Kullanıcının hareket tercihleri (plan §4.9). Kalıcı; hesap yedeğine girer.
class ExercisePrefs {
  /// Gelecekteki programlardan kaldırılan hareketler.
  final Set<String> excluded;

  /// Aile → tercih edilen hareket ("bundan sonra bunu kullan").
  final Map<String, String> preferred;

  /// Daha sık görmek istenen hareketler.
  final Set<String> moreOften;
  final DateTime? at;

  const ExercisePrefs({this.excluded = const {}, this.preferred = const {}, this.moreOften = const {}, this.at});

  bool get isEmpty => excluded.isEmpty && preferred.isEmpty && moreOften.isEmpty;

  ExercisePrefs copyWith({Set<String>? excluded, Map<String, String>? preferred, Set<String>? moreOften, DateTime? at}) => ExercisePrefs(
        excluded: excluded ?? this.excluded,
        preferred: preferred ?? this.preferred,
        moreOften: moreOften ?? this.moreOften,
        at: at ?? this.at,
      );

  Map<String, dynamic> toJson() => {
        'x': excluded.toList()..sort(),
        'p': preferred,
        'm': moreOften.toList()..sort(),
        if (at != null) 'at': at!.toIso8601String(),
      };

  static ExercisePrefs fromJson(Object? raw) {
    if (raw is! Map) return const ExercisePrefs();
    Set<String> s(Object? v) => v is List ? v.map((e) => '$e').toSet() : <String>{};
    final p = raw['p'];
    return ExercisePrefs(
      excluded: s(raw['x']),
      preferred: p is Map ? p.map((k, v) => MapEntry('$k', '$v')) : const {},
      moreOften: s(raw['m']),
      at: raw['at'] is String ? DateTime.tryParse(raw['at'] as String) : null,
    );
  }
}
