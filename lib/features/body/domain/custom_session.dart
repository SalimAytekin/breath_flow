import 'body_models.dart';
import 'session_builder.dart';
import 'session_maker.dart' show MakeRequest;

/// Kullanıcının kendi kurduğu seanstaki bir hareket.
class CustomItem {
  final String exerciseId;
  final int sets;

  /// Tekrar sayısı ya da saniye (hareketin kendi dozaj türüne göre).
  final int amount;

  /// Isınma, ana bölüm ya da soğuma. Elle kurulan seansta hepsi ana bölümdür.
  final BlockKind block;

  /// Bu hareketin kendi dinlenmesi; null: seansın ortak dinlenmesi.
  final int? rest;

  /// Yavaş ya da duraklamalı tekrar ve bir tekrarın süresi; null: karttaki tempo.
  final RepStyle style;
  final int? tempo;
  const CustomItem({
    required this.exerciseId,
    required this.sets,
    required this.amount,
    this.block = BlockKind.main,
    this.rest,
    this.style = RepStyle.normal,
    this.tempo,
  });

  static const minSets = 1, maxSets = 5;

  CustomItem copyWith({int? sets, int? amount, BlockKind? block, bool sharedRest = false}) => CustomItem(
    exerciseId: exerciseId,
    sets: sets ?? this.sets,
    amount: amount ?? this.amount,
    block: block ?? this.block,
    rest: sharedRest ? null : rest,
    style: style,
    tempo: tempo,
  );

  /// Hareketin önerilen dozuyla yeni öğe.
  factory CustomItem.of(Exercise e) => CustomItem(exerciseId: e.id, sets: e.isBreathing ? 1 : 2, amount: e.dosage.amount);

  /// Hazırlanan seanstaki hareket; set, süre, dinlenme ve tempo olduğu gibi kalır.
  factory CustomItem.built(BuiltItem i) => CustomItem(
    exerciseId: i.exercise.id,
    sets: i.sets,
    amount: i.plannedAmount,
    block: i.block,
    rest: i.restSeconds,
    style: i.dosage.style,
    tempo: i.dosage.secondsPerRep == i.exercise.dosage.secondsPerRep ? null : i.dosage.secondsPerRep,
  );

  Map<String, dynamic> toJson() => {
    'id': exerciseId,
    'sets': sets,
    'amount': amount,
    if (block != BlockKind.main) 'block': block.name,
    if (rest != null) 'rest': rest,
    if (style != RepStyle.normal) 'style': style.name,
    if (tempo != null) 'tempo': tempo,
  };

  static CustomItem? fromJson(dynamic raw) {
    if (raw is! Map || raw['id'] is! String) return null;
    return CustomItem(
      exerciseId: raw['id'] as String,
      sets: ((raw['sets'] as num?)?.toInt() ?? 1).clamp(minSets, maxSets),
      amount: ((raw['amount'] as num?)?.toInt() ?? 10).clamp(1, 600),
      block: BlockKind.values.firstWhere((b) => b.name == raw['block'], orElse: () => BlockKind.main),
      rest: (raw['rest'] as num?)?.toInt().clamp(0, 300),
      style: RepStyle.values.firstWhere((s) => s.name == raw['style'], orElse: () => RepStyle.normal),
      tempo: (raw['tempo'] as num?)?.toInt().clamp(1, 20),
    );
  }

  /// Tekrar ya da saniye için seçilebilir aralık ve adım.
  static ({int min, int max, int step}) range(Dosage d) =>
      d.type == DosageType.time ? (min: 10, max: 180, step: 5) : (min: 1, max: 40, step: 1);
}

/// Kendi seansın: adı, hareketleri ve hareketler arası dinlenme.
class CustomSession {
  final String id;
  final String name;
  final List<CustomItem> items;
  final int restSeconds;
  final DateTime updatedAt;

  /// Seans kurucudan kaydedildiyse seçimi: antrenmanda hareket değiştirirken ve kolaylaştırırken
  /// araç tercihi ve bölgeler korunur (K-55). Kişinin elle eklediği harekete karışmaz.
  final MakeRequest? rules;

  const CustomSession({required this.id, required this.name, required this.items, this.restSeconds = 30, required this.updatedAt, this.rules});

  static const maxItems = 15;
  static const maxSessions = 20;
  static const restOptions = [15, 30, 45, 60, 90];
  static const maxName = 40;

  /// Hazırlanan seans kayıtlı seansa dönüşür: ısınma, sıra, doz ve dinlenmeler korunur.
  factory CustomSession.built(BuiltSession s, {required String id, required String name, required DateTime at, MakeRequest? rules}) => CustomSession(
    id: id,
    name: name.length <= maxName ? name : '${name.substring(0, maxName - 1).trimRight()}…',
    items: [for (final i in s.items.take(maxItems)) CustomItem.built(i)],
    updatedAt: at,
    rules: rules,
  );

  /// Yeni hareket ana bölümün sonuna, soğumanın önüne gelir.
  static List<CustomItem> added(List<CustomItem> items, CustomItem v) {
    final end = items.lastIndexWhere((i) => i.block != BlockKind.cooldown) + 1;
    return [...items.take(end), v, ...items.skip(end)];
  }

  /// Sürüklenen hareket geldiği bölümün parçası olur (ısınma, ana, soğuma sırası bozulmaz).
  static List<CustomItem> moved(List<CustomItem> items, int from, int to) {
    final out = List.of(items), v = out.removeAt(from);
    final before = to > 0 ? out[to - 1].block : null, after = to < out.length ? out[to].block : null;
    final low = before?.index ?? 0, high = after?.index ?? BlockKind.values.length - 1;
    out.insert(to, v.copyWith(block: BlockKind.values[v.block.index.clamp(low, high < low ? low : high)]));
    return out;
  }

  /// Oynatıcı için seans. Kütüphanede artık olmayan hareketler atlanır.
  BuiltSession build(Exercise? Function(String id) lookup) {
    final out = <BuiltItem>[];
    for (final it in items) {
      final e = lookup(it.exerciseId);
      if (e == null) continue;
      final d = e.dosage;
      out.add(BuiltItem(
        exercise: e,
        block: it.block,
        sets: it.sets,
        dosage: Dosage(type: d.type, amount: it.amount, perSide: d.perSide, secondsPerRep: it.tempo ?? d.secondsPerRep, style: it.style),
        restSeconds: it.rest ?? restSeconds,
      ));
    }
    return BuiltSession(title: LText({'tr': name, 'en': name}), items: out);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'items': [for (final i in items) i.toJson()],
        'rest': restSeconds,
        'at': updatedAt.toIso8601String(),
        if (rules != null) 'rules': rules!.toJson(),
      };

  static CustomSession? fromJson(dynamic raw) {
    if (raw is! Map || raw['id'] is! String) return null;
    final items = [for (final i in (raw['items'] as List? ?? const [])) CustomItem.fromJson(i)].whereType<CustomItem>().take(maxItems).toList();
    if (items.isEmpty) return null;
    final rest = (raw['rest'] as num?)?.toInt() ?? 30;
    return CustomSession(
      id: raw['id'] as String,
      name: (raw['name'] as String?)?.trim().isNotEmpty == true ? (raw['name'] as String).trim() : 'Seans',
      items: items,
      restSeconds: restOptions.contains(rest) ? rest : 30,
      updatedAt: DateTime.tryParse(raw['at'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      rules: MakeRequest.fromJson(raw['rules']),
    );
  }
}
