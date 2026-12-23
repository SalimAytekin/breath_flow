import 'body_models.dart';

/// Kütüphanede ayrı kimlikle duran ama yapılışı aynı olan hareketler: yalnız
/// ağırlık, alet ya da tempo farklıdır.
///
/// Ağrı bildirilen hareket aynı seansta başka adla geri gelmesin diye kullanılır.
/// Hareket ailesi değildir: ailede açı, duruş ya da destek değişen hareketler
/// (ör. şınav ve duvar şınavı) burada ayrı sayılır.
abstract final class SameMovement {
  static const groups = <List<String>>[
    ['squat', 'tempo_squat', 'goblet_squat'],
    ['box_squat', 'sit_to_stand', 'goblet_box_squat'],
    ['sumo_squat', 'dumbbell_sumo_squat'],
    ['split_squat', 'dumbbell_split_squat'],
    ['reverse_lunge', 'dumbbell_reverse_lunge'],
    ['glute_bridge', 'dumbbell_glute_bridge', 'barbell_glute_bridge'],
    ['calf_raise', 'dumbbell_calf_raise'],
    ['hip_hinge_drill', 'dumbbell_rdl', 'barbell_rdl'],
    ['single_leg_rdl', 'dumbbell_single_leg_rdl'],
    ['dumbbell_row', 'supported_dumbbell_row'],
    ['dumbbell_floor_press', 'barbell_floor_press'],
    ['dumbbell_biceps_curl', 'barbell_curl', 'band_biceps_curl'],
  ];

  static final Map<String, String> _key = {
    for (final g in groups)
      for (final id in g) id: g.first,
  };

  static String keyOf(String id) => _key[id] ?? id;

  /// [e], [ids] içindeki hareketlerden biri mi (başka kimlikle de olsa)?
  static bool isIn(Exercise e, Iterable<String> ids) => ids.any((id) => keyOf(id) == keyOf(e.id));
}
