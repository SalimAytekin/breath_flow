import '../application/session_player_controller.dart';

/// İlk karesi başlangıç duruşu değil, hareketin ortası olan hareketler (Squat'ta çömelmiş
/// hâl): tekrar ikinci kareden başlar. Kareler tek tek bakılarak ayrıldı (29 Aralık 2026);
/// dosya sırası değişmez, çünkü ilk kare hareketi listelerde de tanıtır.
const pictureStartsSecond = {
  'band_pull_apart', 'bicycle_crunch', 'bird_dog', 'box_squat', 'bulgarian_split_squat', 'calf_raise', 'chair_dip', 'close_grip_push_up', 'dead_bug', 'decline_push_up',
  'dumbbell_rdl', 'dumbbell_shoulder_press', 'glute_bridge', 'goblet_squat', 'hip_hinge_drill', 'incline_push_up', 'jump_squat', 'knee_push_up',
  'open_book', 'pallof_press', 'pick_up_hinge', 'pike_push_up', 'prone_elbow_row', 'push_up', 'reverse_lunge', 'single_leg_glute_bridge',
  'single_leg_rdl', 'split_squat', 'squat', 'standing_hip_extension', 'standing_side_crunch', 'sumo_squat', 'superman', 'tempo_squat',
  'thoracic_extension_chair', 'wall_push_up',
  // Dört kareliler: bir uç, orta, öbür uç, orta.
  'neck_rotation', 'neck_side_bend', 'seated_thoracic_rotation', 'side_lunge', 'standing_trunk_rotation',
};

/// Kareleri iki tarafı birden gösterenler: bir turda iki tekrar vardır.
const pictureTwoReps = {
  'heel_toe_walk', 'neck_rotation', 'neck_side_bend', 'seated_thoracic_rotation', 'shoulder_tap', 'side_lunge', 'standing_trunk_rotation',
};

/// Görselin sayaca bağlı hızı: çalışmanın [elapsed]. saniyesi, bir tur [seconds] saniye.
typedef PicturePace = ({int elapsed, int seconds});

/// Tekrar sayılan sette görsel sayaçla yürür: tekrar biterken hareket de başa döner.
/// Süreli sette, hazırlıkta ve dinlenmede null; görsel kendi ritminde sürer.
PicturePace? picturePace(SessionPlayerController c) {
  if (c.phase != PlayerPhase.work || !c.isReps || c.workTimePaused) return null;
  final rep = c.dosage.secondsPerRep < 1 ? 1 : c.dosage.secondsPerRep;
  return (elapsed: c.workElapsed, seconds: rep * (pictureTwoReps.contains(c.item.exercise.id) ? 2 : 1));
}
