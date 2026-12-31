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
    ['dumbbell_floor_press', 'barbell_floor_press'],
    ['dumbbell_biceps_curl', 'barbell_curl', 'band_biceps_curl', 'towel_biceps_curl'],
    ['hammer_curl', 'backpack_curl'],
    ['dumbbell_lateral_raise', 'bottle_lateral_raise'],
    ['dumbbell_shoulder_press', 'backpack_press'],
  ];

  static final Map<String, String> _key = {
    for (final g in groups)
      for (final id in g) id: g.first,
  };

  static String keyOf(String id) => _key[id] ?? id;

  /// [e], [ids] içindeki hareketlerden biri mi (başka kimlikle de olsa)?
  static bool isIn(Exercise e, Iterable<String> ids) => ids.any((id) => keyOf(id) == keyOf(e.id));
}

/// Aynı işin kolay ve zor basamakları: bir seansın ana bölümünde yalnız biri bulunur (K-55).
/// Isınmadaki prova ve antrenman sırasında kolayına geçmek bunun dışındadır.
abstract final class MoveSteps {
  static const _groups = <Set<String>>[
    {'wall_push_up', 'incline_push_up', 'knee_push_up', 'push_up', 'close_grip_push_up', 'decline_push_up'},
    {'wall_plank', 'incline_plank', 'plank', 'shoulder_tap', 'plank_to_push_up'},
    {'side_plank', 'side_plank_straight'},
    {'standing_hip_extension', 'glute_bridge', 'dumbbell_glute_bridge', 'barbell_glute_bridge', 'single_leg_glute_bridge'},
    {'supported_partial_squat', 'box_squat', 'sit_to_stand', 'goblet_box_squat', 'squat', 'tempo_squat', 'goblet_squat', 'sumo_squat', 'dumbbell_sumo_squat'},
    {'split_squat', 'dumbbell_split_squat', 'reverse_lunge', 'dumbbell_reverse_lunge', 'bulgarian_split_squat', 'side_lunge'},
    {'pick_up_hinge', 'dumbbell_rdl', 'barbell_rdl', 'dumbbell_single_leg_rdl', 'barbell_deadlift'},
    {'calf_raise', 'dumbbell_calf_raise', 'single_leg_calf_raise'},
    {'standing_hip_abduction', 'side_lying_hip_abduction'},
    {'bird_dog', 'standing_bird_dog'},
    {'seated_towel_row', 'band_row', 'dumbbell_row', 'barbell_row'},
    // Aynı açışın havlu, bant ve dambılla yapılışı; sonra dirsek çekişten Y-T-W'ye.
    {'towel_pull_apart', 'band_pull_apart', 'dumbbell_reverse_fly'},
    {'prone_elbow_row', 'ytw_raise'},
    // Avuç yukarı bükme; çekiç tutuş ayrı bir harekettir. Halterle dambıl bükme bir arada olmaz.
    {'dumbbell_biceps_curl', 'concentration_curl', 'band_biceps_curl', 'barbell_curl', 'towel_biceps_curl', 'backpack_curl'},
    {'barbell_curl', 'hammer_curl', 'backpack_curl'},
    {'chair_pike_push_up', 'pike_push_up'},
    {'dumbbell_lateral_raise', 'bottle_lateral_raise'},
    {'dumbbell_shoulder_press', 'backpack_press'},
  ];

  static bool clash(Exercise a, Exercise b) => _groups.any((g) => g.contains(a.id) && g.contains(b.id));
}
