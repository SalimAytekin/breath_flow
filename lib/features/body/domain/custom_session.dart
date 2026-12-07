import 'body_models.dart';
import 'session_builder.dart';

/// Kullanıcının kendi kurduğu seanstaki bir hareket.
class CustomItem {
  final String exerciseId;
  final int sets;

  /// Tekrar sayısı ya da saniye (hareketin kendi dozaj türüne göre).
  final int amount;
  const CustomItem({required this.exerciseId, required this.sets, required this.amount});

  static const minSets = 1, maxSets = 5;

  CustomItem copyWith({int? sets, int? amount}) => CustomItem(exerciseId: exerciseId, sets: sets ?? this.sets, amount: amount ?? this.amount);

  /// Hareketin önerilen dozuyla yeni öğe.
  factory CustomItem.of(Exercise e) => CustomItem(exerciseId: e.id, sets: e.isBreathing ? 1 : 2, amount: e.dosage.amount);

  Map<String, dynamic> toJson() => {'id': exerciseId, 'sets': sets, 'amount': amount};

  static CustomItem? fromJson(dynamic raw) {
    if (raw is! Map || raw['id'] is! String) return null;
    return CustomItem(
      exerciseId: raw['id'] as String,
      sets: ((raw['sets'] as num?)?.toInt() ?? 1).clamp(minSets, maxSets),
      amount: ((raw['amount'] as num?)?.toInt() ?? 10).clamp(1, 600),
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

  const CustomSession({required this.id, required this.name, required this.items, this.restSeconds = 30, required this.updatedAt});

  static const maxItems = 15;
  static const maxSessions = 20;
  static const restOptions = [15, 30, 45, 60, 90];

  /// Oynatıcı için seans. Kütüphanede artık olmayan hareketler atlanır.
  BuiltSession build(Exercise? Function(String id) lookup) {
    final out = <BuiltItem>[];
    for (final it in items) {
      final e = lookup(it.exerciseId);
      if (e == null) continue;
      final d = e.dosage;
      out.add(BuiltItem(
        exercise: e,
        block: BlockKind.main,
        sets: it.sets,
        dosage: Dosage(type: d.type, amount: it.amount, perSide: d.perSide, secondsPerRep: d.secondsPerRep),
        restSeconds: restSeconds,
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
    );
  }
}
