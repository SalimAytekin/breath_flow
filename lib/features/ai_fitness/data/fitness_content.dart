import '../models/fitness_exercise.dart';

/// ─────────────────────────────────────────────
/// BREATHEFLOW FITNESS CONTENT (HİZMET ENVANTERİ)
/// ─────────────────────────────────────────────

class FitnessContent {
  // ─────────────────────────────────────────────
  // 1. EGZERSİZ HAVUZU (AI Destekli & Standart)
  // ─────────────────────────────────────────────

  // --- YAĞ YAKIMI (KARDİYO & HIIT) ---
  static const marchInPlace = FitnessExercise(
    id: 'e_march_in_place',
    name: 'March in Place',
    description: 'Olduğun yerde tempolu yürüyüş ile nabzı yükselt.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '🚶',
    muscleGroup: 'Kardiyo',
    isRepBased: false,
  );

  static const stepJack = FitnessExercise(
    id: 'e_step_jack',
    name: 'Step Jack',
    description: 'Zıplamadan yapılan, diz dostu jumping jack.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '🧍',
    muscleGroup: 'Kardiyo',
    isRepBased: false,
  );

  static const jumpingJack = FitnessExercise(
    id: 'e_jumping_jack',
    name: 'Jumping Jack',
    description: 'Klasik tüm vücut kardiyo hareketi.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '40 sn',
    icon: '🏃',
    muscleGroup: 'Kardiyo, Omuz',
    isRepBased: false,
  );

  static const highKnees = FitnessExercise(
    id: 'e_high_knees',
    name: 'High Knees',
    description: 'Dizleri kalça hizasına çekerek tempolu koşu.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '30 sn',
    icon: '🏃‍♂️',
    muscleGroup: 'Karın, Bacak, Kardiyo',
    isRepBased: false,
  );

  static const mountainClimber = FitnessExercise(
    id: 'e_mountain_climber',
    name: 'Mountain Climber',
    description: 'Şınav pozisyonunda dizleri göğse çekerek tırmanış.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '30 sn',
    icon: '🧗',
    muscleGroup: 'Core, Omuz, Kardiyo',
    isRepBased: false,
  );

  static const burpee = FitnessExercise(
    id: 'e_burpee',
    name: 'Burpee',
    description: 'Yere inip kalkarak maksimum kalori harcama.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.advanced,
    durationLabel: '30 sn',
    icon: '🔥',
    muscleGroup: 'Tüm Vücut',
    isRepBased: false,
  );

  static const skaterJump = FitnessExercise(
    id: 'e_skater_jump',
    name: 'Skater Jump',
    description: 'Yana doğru sıçrayarak patlayıcı güç ve kardiyo.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '30 sn',
    icon: '⛸️',
    muscleGroup: 'Bacak, Glute, Kardiyo',
    isRepBased: false,
  );

  static const plankJack = FitnessExercise(
    id: 'e_plank_jack',
    name: 'Plank Jack',
    description: 'Plank pozisyonunda bacakları açıp kapama.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '30 sn',
    icon: '✂️',
    muscleGroup: 'Core, Kardiyo',
    isRepBased: false,
  );

  static const bicycleCrunch = FitnessExercise(
    id: 'e_bicycle_crunch',
    name: 'Bicycle Crunch',
    description: 'Sırtüstü yatarak çapraz dirsek ve diz birleştirme.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '35 sn',
    icon: '🚲',
    muscleGroup: 'Karın, Obliques',
    isRepBased: false,
  );

  static const russianTwist = FitnessExercise(
    id: 'e_russian_twist',
    name: 'Russian Twist',
    description: 'Oturur pozisyonda gövdeyi sağa sola çevirme.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '35 sn',
    icon: '🔄',
    muscleGroup: 'Core, Obliques',
    isRepBased: false,
  );

  static const legRaise = FitnessExercise(
    id: 'e_leg_raise',
    name: 'Leg Raise',
    description: 'Sırtüstü yatarak düz bacak kaldırma.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '35 sn',
    icon: '🦵',
    muscleGroup: 'Alt Karın',
    isRepBased: false,
  );

  static const standingKneeDrive = FitnessExercise(
    id: 'e_standing_knee_drive',
    name: 'Standing Knee Drive',
    description: 'Ayakta dururken tek dizi hızla göğse çekme.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '⚡',
    muscleGroup: 'Karın, Kardiyo',
    isRepBased: false,
  );

  // --- KAS GELİŞİMİ (ALT & ÜST VÜCUT) ---
  static const squat = FitnessExercise(
    id: 'e_squat',
    name: 'Squat',
    description: 'Kalçayı geriye iterek çömelme hareketi.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '15 Tekrar',
    icon: '🏋️',
    muscleGroup: 'Bacak, Glute',
    isAiEnabled: false, // Kamera koçluğu doğruluk eşiğini geçince açılır
    nativeExerciseKey: 'squat',
    isRepBased: true,
  );

  static const jumpSquat = FitnessExercise(
    id: 'e_jump_squat',
    name: 'Jump Squat',
    description: 'Patlayıcı güç için zıplayarak squat.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '12 Tekrar',
    icon: '🚀',
    muscleGroup: 'Bacak, Patlayıcı Güç',
    isRepBased: true,
  );

  static const reverseLunge = FitnessExercise(
    id: 'e_reverse_lunge',
    name: 'Reverse Lunge',
    description: 'Geriye adım atarak çömelme.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '12 Tekrar',
    icon: '🚶‍♂️',
    muscleGroup: 'Bacak, Denge',
    isAiEnabled: false, // Kamera koçluğu doğruluk eşiğini geçince açılır
    nativeExerciseKey: 'lunge',
    isRepBased: true,
  );

  static const staticLunge = FitnessExercise(
    id: 'e_static_lunge',
    name: 'Static Lunge',
    description: 'Aynı pozisyonda lunge inip kalkma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '10 Tekrar',
    icon: '🦵',
    muscleGroup: 'Bacak',
    isRepBased: true,
  );

  static const sideLunge = FitnessExercise(
    id: 'e_side_lunge',
    name: 'Side Lunge',
    description: 'Yana adım atarak yapılan lunge.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '12 Tekrar',
    icon: '↔️',
    muscleGroup: 'Bacak, İç Bacak',
    isRepBased: true,
  );

  static const bulgarianSplitSquat = FitnessExercise(
    id: 'e_bulgarian_split_squat',
    name: 'Bulgarian Split Squat',
    description: 'Arka bacak yüksekte yapılan tek bacak squat.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.advanced,
    durationLabel: '10 Tekrar',
    icon: '🪑',
    muscleGroup: 'Bacak, Kalça, Denge',
    isRepBased: true,
  );

  static const calfRaise = FitnessExercise(
    id: 'e_calf_raise',
    name: 'Calf Raise',
    description: 'Parmak ucuna yükselerek kalf kaslarını çalıştırma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '15 Tekrar',
    icon: '🦶',
    muscleGroup: 'Kalf',
    isRepBased: true,
  );

  static const pushUp = FitnessExercise(
    id: 'e_push_up',
    name: 'Push-Up',
    description: 'Klasik şınav hareketi.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '10-15 Tekrar',
    icon: '💪',
    muscleGroup: 'Göğüs, Arka Kol, Omuz',
    isAiEnabled: false, // Kamera koçluğu doğruluk eşiğini geçince açılır
    nativeExerciseKey: 'pushup',
    isRepBased: true,
  );

  static const inclinePushUp = FitnessExercise(
    id: 'e_incline_push_up',
    name: 'Incline Push-Up',
    description: 'Eller yüksek bir zemindeyken yapılan kolay şınav.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '🛋️',
    muscleGroup: 'Göğüs, Arka Kol',
    isRepBased: true,
  );

  static const declinePushUp = FitnessExercise(
    id: 'e_decline_push_up',
    name: 'Decline Push-Up',
    description: 'Ayaklar yüksekteyken yapılan zor şınav.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.advanced,
    durationLabel: '10 Tekrar',
    icon: '📉',
    muscleGroup: 'Üst Göğüs, Omuz',
    isRepBased: true,
  );

  static const pikePushUp = FitnessExercise(
    id: 'e_pike_push_up',
    name: 'Pike Push-Up',
    description: 'Ters V pozisyonunda omuz odaklı şınav.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.advanced,
    durationLabel: '8-12 Tekrar',
    icon: '⛺',
    muscleGroup: 'Omuz, Arka Kol',
    isRepBased: true,
  );

  static const chairDip = FitnessExercise(
    id: 'e_chair_dip',
    name: 'Chair Dip',
    description: 'Sandalyede arka kol (triceps) çalışması.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '12 Tekrar',
    icon: '🪑',
    muscleGroup: 'Arka Kol',
    isRepBased: true,
  );

  static const plank = FitnessExercise(
    id: 'e_plank',
    name: 'Plank',
    description: 'Dirsekler üzerinde tüm vücudu düz ve sabit tutma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '45 sn',
    icon: '📏',
    muscleGroup: 'Core',
    isRepBased: false,
  );

  static const sidePlank = FitnessExercise(
    id: 'e_side_plank',
    name: 'Side Plank',
    description: 'Yan yatıp tek dirsek üzerinde durma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '30 sn (Her Yön)',
    icon: '📐',
    muscleGroup: 'Obliques, Core',
    isRepBased: false,
  );

  static const plankToPushUp = FitnessExercise(
    id: 'e_plank_to_push_up',
    name: 'Plank to Push-Up',
    description: 'Dirsek plank pozisyonundan şınav pozisyonuna geçiş.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.advanced,
    durationLabel: '10 Tekrar',
    icon: '⬆️',
    muscleGroup: 'Core, Omuz, Arka Kol',
    isRepBased: true,
  );

  static const shoulderTap = FitnessExercise(
    id: 'e_shoulder_tap',
    name: 'Shoulder Tap',
    description: 'Şınav pozisyonunda çapraz omuza dokunma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '16 Tekrar',
    icon: '✋',
    muscleGroup: 'Core, Omuz',
    isRepBased: true,
  );

  static const wallSit = FitnessExercise(
    id: 'e_wall_sit',
    name: 'Wall Sit Hold',
    description: 'Sırtı duvara dayayarak görünmez sandalyede oturma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '45 sn',
    icon: '🧱',
    muscleGroup: 'Bacak (Quad)',
    isRepBased: false,
  );

  static const tempoSquat = FitnessExercise(
    id: 'e_tempo_squat',
    name: 'Tempo Squat',
    description: 'Yavaşça inip (3 sn), 1 sn bekleyip hızlıca kalkma.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.advanced,
    durationLabel: '10 Tekrar',
    icon: '⏱️',
    muscleGroup: 'Bacak',
    isRepBased: true,
  );

  // --- POSTÜR & TERAPİ (MOBİLİTE) ---
  static const chinTuck = FitnessExercise(
    id: 'e_chin_tuck',
    name: 'Chin Tuck',
    description: 'Başı düz bir çizgide geriye çekerek boynun arka kaslarını çalıştırma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '👤',
    muscleGroup: 'Boyun',
    isRepBased: true,
  );

  static const neckMobility = FitnessExercise(
    id: 'e_neck_mobility',
    name: 'Neck Stretch / Mobility',
    description: 'Boynu sağa, sola ve öne nazikçe esnetme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '💆',
    muscleGroup: 'Boyun',
    isRepBased: false,
  );

  static const scapularRetraction = FitnessExercise(
    id: 'e_scapular_retraction',
    name: 'Scapular Retraction',
    description: 'Kürek kemiklerini arkada sıkıştırıp bırakma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '🔙',
    muscleGroup: 'Sırt',
    isRepBased: true,
  );

  static const wallAngel = FitnessExercise(
    id: 'e_wall_angel',
    name: 'Wall Angel',
    description: 'Sırtı duvara dayayıp kollarla melek kanadı çizme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '10 Tekrar',
    icon: '👼',
    muscleGroup: 'Sırt, Omuz Mobilite',
    isAiEnabled: false, // Kamera koçluğu doğruluk eşiğini geçince açılır
    nativeExerciseKey: 'wall_angel',
    isRepBased: true,
  );

  static const shoulderRoll = FitnessExercise(
    id: 'e_shoulder_roll',
    name: 'Shoulder Roll',
    description: 'Omuzları geriye doğru geniş dairelerle çevirme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '🔄',
    muscleGroup: 'Omuz',
    isRepBased: false,
  );

  static const chestStretch = FitnessExercise(
    id: 'e_chest_stretch',
    name: 'Chest Stretch',
    description: 'Kolları geride kenetleyerek göğüs kafesini açma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '🫁',
    muscleGroup: 'Göğüs',
    isRepBased: false,
  );

  static const superman = FitnessExercise(
    id: 'e_superman',
    name: 'Superman',
    description: 'Yüzüstü yatarak kol ve bacakları aynı anda kaldırma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '12 Tekrar',
    icon: '🦸‍♂️',
    muscleGroup: 'Alt Sırt, Glute',
    isRepBased: true,
  );

  static const ytwRaise = FitnessExercise(
    id: 'e_ytw_raise',
    name: 'Y-T-W Raise',
    description: 'Yüzüstü veya eğilerek kollarla Y, T, W harfleri çizme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '10 Tekrar',
    icon: '🔠',
    muscleGroup: 'Üst Sırt, Omuz',
    isRepBased: true,
  );

  static const thoracicExtension = FitnessExercise(
    id: 'e_thoracic_extension',
    name: 'Thoracic Extension',
    description: 'Sırtın üst kısmını geriye doğru esnetme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '30 sn',
    icon: '🧘',
    muscleGroup: 'Sırt',
    isRepBased: false,
  );

  static const thoracicRotation = FitnessExercise(
    id: 'e_thoracic_rotation',
    name: 'Thoracic Rotation',
    description: 'Dört ayak üzerinde gövdeyi sağa ve sola çevirme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '10 Tekrar',
    icon: '🔄',
    muscleGroup: 'Omurga Mobilite',
    isRepBased: true,
  );

  static const catCow = FitnessExercise(
    id: 'e_cat_cow',
    name: 'Cat-Cow',
    description: 'Dört ayak üzerinde sırtı kamburlaştırıp çukurlaştırma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '🐈',
    muscleGroup: 'Omurga',
    isRepBased: true,
  );

  static const pelvicTilt = FitnessExercise(
    id: 'e_pelvic_tilt',
    name: 'Pelvic Tilt',
    description: 'Sırtüstü yatarken beli yere bastırıp gevşetme.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '⚖️',
    muscleGroup: 'Core, Pelvis',
    isRepBased: true,
  );

  static const deadBug = FitnessExercise(
    id: 'e_dead_bug',
    name: 'Dead Bug',
    description: 'Sırtüstü çapraz kol ve bacağı uzatarak core stabilizasyonu.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '12 Tekrar',
    icon: '🪲',
    muscleGroup: 'Core Stabilizasyon',
    isRepBased: true,
  );

  static const birdDog = FitnessExercise(
    id: 'e_bird_dog',
    name: 'Bird Dog',
    description: 'Dört ayak üzerinde çapraz kol ve bacak uzatma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '🐕',
    muscleGroup: 'Core, Sırt Stabilizasyon',
    isRepBased: true,
  );

  static const gluteBridge = FitnessExercise(
    id: 'e_glute_bridge',
    name: 'Glute Bridge',
    description: 'Sırtüstü yatıp kalçayı yukarı kaldırma.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '15 Tekrar',
    icon: '🌉',
    muscleGroup: 'Glute, Bel',
    isRepBased: true,
  );

  static const singleLegGluteBridge = FitnessExercise(
    id: 'e_single_leg_glute_bridge',
    name: 'Single Leg Glute Bridge',
    description: 'Tek bacak havada glute bridge.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    durationLabel: '10 Tekrar',
    icon: '🦿',
    muscleGroup: 'Glute, Hamstring',
    isRepBased: true,
  );

  static const hipHingeDrill = FitnessExercise(
    id: 'e_hip_hinge_drill',
    name: 'Hip Hinge Drill',
    description: 'Kalçadan geriye doğru bükülme mekaniği çalışması.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    durationLabel: '12 Tekrar',
    icon: '📐',
    muscleGroup: 'Kalça, Hamstring, Bel',
    isRepBased: true,
  );


  // ─────────────────────────────────────────────
  // 2. HİZMET PAKETLERİ (PROGRAMLAR)
  // ─────────────────────────────────────────────

  // --- 1. YAĞ YAKIMI (FAT BURN) ---
  static const beginnerFatBurn = FitnessProgram(
    id: 'p_fatburn_beginner',
    name: 'Başlangıç Yağ Yakımı',
    subtitle: 'Kondisyon Oluştur',
    description: 'Egzersize yeni başlayanlar için sisteme giriş ve temel ter atma rutini.',
    whyItWorks: 'Düşük etkili hareketler ile eklemleri korurken nabzı yavaşça artırır.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.beginner,
    totalDuration: '15 dk',
    weekCount: 2,
    icon: '🔥',
    isNew: true,
    exercises: [marchInPlace, squat, stepJack, standingKneeDrive, mountainClimber, gluteBridge],
  );

  static const fullBodyFatBurn = FitnessProgram(
    id: 'p_fatburn_fullbody',
    name: 'Full Body Fat Burn',
    subtitle: 'Klasik Kalori Yakıcı',
    description: 'Tüm vücutta yüksek enerji harcaması sağlayan klasik yağ yakımı programı.',
    whyItWorks: 'Büyük kas gruplarını devreye sokarak maksimum kalori harcatır.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '20 dk',
    weekCount: 4,
    icon: '🏃',
    imageUrl: 'assets/images/fitness/fat_burn_general.png',
    isFeatured: true,
    exercises: [jumpingJack, squat, reverseLunge, pushUp, highKnees, shoulderTap],
  );

  static const hiitFatBurn = FitnessProgram(
    id: 'p_fatburn_hiit',
    name: 'HIIT Yağ Yakımı',
    subtitle: 'Maksimum Yoğunluk',
    description: 'Kısa sürede yüksek yoğunluklu patlayıcı yağ yakımı.',
    whyItWorks: 'Antrenman sonrasında da saatlerce yağ yakımını (EPOC) devam ettirir.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.advanced,
    totalDuration: '18 dk',
    weekCount: 4,
    icon: '⚡',
    isPremium: true,
    exercises: [burpee, jumpSquat, mountainClimber, skaterJump, highKnees, plankJack],
  );

  static const coreCardioBurn = FitnessProgram(
    id: 'p_fatburn_core',
    name: 'Karın + Kardiyo Yakımı',
    subtitle: 'Core Odaklı',
    description: 'Core bölgesi odaklı yoğun kalori harcaması.',
    whyItWorks: 'Kardiyo ile yağ yakarken eş zamanlı karın kaslarını şekillendirir.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '18 dk',
    weekCount: 3,
    icon: '🍫',
    exercises: [bicycleCrunch, mountainClimber, plank, russianTwist, legRaise, highKnees],
  );

  static const lowerBodyBurn = FitnessProgram(
    id: 'p_fatburn_lower',
    name: 'Alt Vücut Yağ Yakımı',
    subtitle: 'Bacak ve Kalça',
    description: 'Bacak-kalça odaklı yüksek tempo yağ yakımı.',
    whyItWorks: 'Vücudun en büyük kaslarını çalıştırarak hormonal tepkiyi artırır.',
    category: FitnessCategory.fatBurn,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '20 dk',
    weekCount: 3,
    icon: '🦵',
    exercises: [squat, jumpSquat, reverseLunge, sideLunge, gluteBridge, wallSit],
  );

  // --- 2. KAS GELİŞİMİ (MUSCLE) ---
  static const beginnerMuscle = FitnessProgram(
    id: 'p_muscle_beginner',
    name: 'Başlangıç Kas Gelişimi',
    subtitle: 'Temel Kuvvet',
    description: 'Temel kuvvet ve kas aktivasyonu oluşturmak için ideal başlangıç.',
    whyItWorks: 'Vücut ağırlığıyla kaslara doğru sinyalleri göndererek adaptasyon başlatır.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.beginner,
    totalDuration: '20 dk',
    weekCount: 2,
    icon: '💪',
    isNew: true,
    exercises: [squat, inclinePushUp, staticLunge, gluteBridge, superman, plank],
  );

  static const upperBodyMuscle = FitnessProgram(
    id: 'p_muscle_upper',
    name: 'Üst Vücut Gelişimi',
    subtitle: 'Göğüs, Omuz, Sırt',
    description: 'Göğüs, omuz, kol ve sırt gelişimine odaklanan bölgesel güç antrenmanı.',
    whyItWorks: 'İtme ve çekme hareketlerini dengeleyerek üst gövdeyi şekillendirir.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '24 dk',
    weekCount: 4,
    icon: '🦍',
    exercises: [pushUp, pikePushUp, chairDip, superman, shoulderTap, ytwRaise],
  );

  static const lowerBodyMuscle = FitnessProgram(
    id: 'p_muscle_lower',
    name: 'Alt Vücut Gelişimi',
    subtitle: 'Güçlü Bacaklar',
    description: 'Bacak ve kalça kaslarını geliştiren ve hacim kazandıran program.',
    whyItWorks: 'Denge ve tek bacak (unilateral) çalışmalarıyla simetrik güç sağlar.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '26 dk',
    weekCount: 4,
    icon: '🦵',
    exercises: [squat, bulgarianSplitSquat, reverseLunge, gluteBridge, singleLegGluteBridge, calfRaise],
  );

  static const fullBodyMuscle = FitnessProgram(
    id: 'p_muscle_fullbody',
    name: 'Full Body Muscle',
    subtitle: 'Tüm Vücut Gücü',
    description: 'Tüm vücutta kas gelişimi ve kuvvet artışı sağlayan kapsamlı rutin.',
    whyItWorks: 'Haftada 3 gün yapılarak tüm kas gruplarını optimum frekansta uyarır.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '28 dk',
    weekCount: 6,
    icon: '🏋️',
    imageUrl: 'assets/images/fitness/muscle_general.png',
    isFeatured: true,
    exercises: [squat, pushUp, reverseLunge, pikePushUp, gluteBridge, plank, superman],
  );

  static const powerAndVolume = FitnessProgram(
    id: 'p_muscle_power',
    name: 'Güç ve Hacim',
    subtitle: 'Zorlu Setler',
    description: 'Daha sert, daha zorlayıcı, hipertrofi (kas büyümesi) odaklı çalışma.',
    whyItWorks: 'Kaslara uygulanan süreyi (Time Under Tension) artırarak mikro yırtıklar oluşturur.',
    category: FitnessCategory.muscle,
    difficulty: DifficultyLevel.advanced,
    totalDuration: '32 dk',
    weekCount: 8,
    icon: '🔥',
    isPremium: true,
    exercises: [tempoSquat, declinePushUp, bulgarianSplitSquat, pikePushUp, wallSit, plankToPushUp],
  );

  // --- 3. POSTÜR DÜZELTME (POSTURE) ---
  static const neckAndShoulder = FitnessProgram(
    id: 'p_posture_neck',
    name: 'Boyun ve Omuz Postürü',
    subtitle: 'Duruş Farkındalığı',
    description: 'Öne eğik baş ve yuvarlak omuz duruşuna karşı boyun ve omuz hareketliliği serisi.',
    whyItWorks: 'Göğüs kaslarını esnetir, boynun ve üst sırtın arka kaslarını çalıştırır.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    totalDuration: '12 dk',
    weekCount: 2,
    icon: '💆',
    exercises: [chinTuck, scapularRetraction, wallAngel, shoulderRoll, chestStretch, neckMobility],
  );

  static const backAndScapula = FitnessProgram(
    id: 'p_posture_back',
    name: 'Sırt ve Kürek Kemiği',
    subtitle: 'Sırt Kontrolü',
    description: 'Üst sırtı güçlendirmek ve kürek kemiği kontrolünü artırmak için ideal.',
    whyItWorks: 'Kürek kemiklerini toplayan üst sırt kaslarını (rhomboidler) çalıştırarak dik duruşu destekler.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '15 dk',
    weekCount: 3,
    icon: '🔙',
    imageUrl: 'assets/images/fitness/posture_back.png',
    exercises: [superman, ytwRaise, wallAngel, scapularRetraction, thoracicExtension, catCow],
  );

  static const coreAndPelvis = FitnessProgram(
    id: 'p_posture_core',
    name: 'Core ve Pelvis Hizalama',
    subtitle: 'Core Kontrolü',
    description: 'Bel, core ve pelvis hattında kontrol ve hareketlilik için bir seri.',
    whyItWorks: 'Pelvisin öne ve arkaya hareketini (pelvic tilt) fark etmeyi ve core kaslarıyla kontrol etmeyi çalıştırır.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.intermediate,
    totalDuration: '16 dk',
    weekCount: 4,
    icon: '⚖️',
    imageUrl: 'assets/images/fitness/posture_core.png',
    exercises: [pelvicTilt, deadBug, birdDog, gluteBridge, sidePlank, hipHingeDrill],
  );

  static const deskWorkerReset = FitnessProgram(
    id: 'p_posture_desk',
    name: 'Masa Başı Duruş Molası',
    subtitle: 'Ofis Çalışanlarına Özel',
    description: 'Uzun süre oturanlar için gün içi veya gün sonu hareket molası.',
    whyItWorks: 'Sürekli oturmanın getirdiği kısalmaları ve katılıkları hızlıca açar.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    totalDuration: '10 dk',
    weekCount: 0,
    icon: '💻',
    isNew: true,
    exercises: [chinTuck, wallSit, chestStretch, thoracicRotation, scapularRetraction, neckMobility],
  );

  static const fullBodyPostureReset = FitnessProgram(
    id: 'p_posture_fullbody',
    name: 'Full Body Posture Reset',
    subtitle: 'Tüm Vücut Duruş Serisi',
    description: 'Boyun, omuz, sırt, core ve kalça hattını bir arada çalıştıran ana program.',
    whyItWorks: 'Tüm kinetik zinciri aynı seansta çalıştırarak duruş farkındalığını ve hareketliliği destekler.',
    category: FitnessCategory.posture,
    difficulty: DifficultyLevel.beginner,
    totalDuration: '20 dk',
    weekCount: 4,
    icon: '🧍',
    imageUrl: 'assets/images/fitness/posture_full_body.png',
    isFeatured: true,
    exercises: [chinTuck, wallAngel, thoracicRotation, catCow, birdDog, gluteBridge, pelvicTilt, chestStretch],
  );


  // ─────────────────────────────────────────────
  // 3. TOPLU LİSTELER VE FİLTRELEME
  // ─────────────────────────────────────────────

  static const List<FitnessProgram> allPrograms = [
    // Fat Burn
    beginnerFatBurn,
    fullBodyFatBurn,
    hiitFatBurn,
    coreCardioBurn,
    lowerBodyBurn,
    // Muscle
    beginnerMuscle,
    upperBodyMuscle,
    lowerBodyMuscle,
    fullBodyMuscle,
    powerAndVolume,
    // Posture
    neckAndShoulder,
    backAndScapula,
    coreAndPelvis,
    deskWorkerReset,
    fullBodyPostureReset,
  ];

  static const List<FitnessExercise> allExercises = [
    marchInPlace, stepJack, jumpingJack, highKnees, mountainClimber, burpee,
    skaterJump, plankJack, bicycleCrunch, russianTwist, legRaise, standingKneeDrive,
    squat, jumpSquat, reverseLunge, staticLunge, sideLunge, bulgarianSplitSquat,
    calfRaise, pushUp, inclinePushUp, declinePushUp, pikePushUp, chairDip,
    plank, sidePlank, plankToPushUp, shoulderTap, wallSit, tempoSquat,
    chinTuck, neckMobility, scapularRetraction, wallAngel, shoulderRoll,
    chestStretch, superman, ytwRaise, thoracicExtension, thoracicRotation,
    catCow, pelvicTilt, deadBug, birdDog, gluteBridge, singleLegGluteBridge,
    hipHingeDrill
  ];

  /// Kullanıcının hedefine, fitness seviyesine, fiziksel kısıtlamalarına
  /// ve ayırabileceği süreye göre en optimal programı bulur (Best Match).
  static FitnessProgram getPersonalizedRecommendation({
    required UserGoal goal,
    required DifficultyLevel level,
    required PhysicalLimitation limitation,
    required int durationMinutes,
  }) {
    FitnessCategory targetCategory;
    switch (goal) {
      case UserGoal.fatBurn:
        targetCategory = FitnessCategory.fatBurn;
        break;
      case UserGoal.muscle:
        targetCategory = FitnessCategory.muscle;
        break;
      case UserGoal.posture:
        targetCategory = FitnessCategory.posture;
        break;
    }

    // 1. Kategori filtrelemesi
    var matches = allPrograms.where((p) => p.category == targetCategory).toList();

    // 2. Güvenlik Filtresi (Limitation)
    matches = _applySafetyFilter(matches, limitation);

    if (matches.isEmpty) return beginnerFatBurn;

    // 3. Akıllı Çok Kriterli Sıralama
    matches = _sortByMultipleCriteria(
      matches,
      preferredLevel: level,
      preferredDuration: durationMinutes,
      limitation: limitation,
    );

    return matches.first;
  }

  /// Kullanıcının ana hedefine göre o kategorideki featured/en iyi programları önerir.
  /// Artık level, limitation ve duration bilgilerini de kullanarak daha akıllı sıralama yapar.
  static List<FitnessProgram> getRecommendedList(
    UserGoal goal, {
    int limit = 3,
    DifficultyLevel? preferredLevel,
    PhysicalLimitation? limitation,
    int? preferredDuration,
  }) {
    final FitnessCategory targetCategory;
    switch (goal) {
      case UserGoal.fatBurn:
        targetCategory = FitnessCategory.fatBurn;
        break;
      case UserGoal.muscle:
        targetCategory = FitnessCategory.muscle;
        break;
      case UserGoal.posture:
        targetCategory = FitnessCategory.posture;
        break;
    }

    var filtered = allPrograms.where((p) => p.category == targetCategory).toList();
    
    // Güvenlik filtresi uygula
    if (limitation != null) {
      filtered = _applySafetyFilter(filtered, limitation);
    }

    // Akıllı sıralama
    if (preferredLevel != null || preferredDuration != null) {
      filtered = _sortByMultipleCriteria(
        filtered,
        preferredLevel: preferredLevel,
        preferredDuration: preferredDuration,
        limitation: limitation,
      );
    } else {
      // Sadece featured/new sıralaması
      filtered.sort((a, b) {
        if (a.isFeatured && !b.isFeatured) return -1;
        if (!a.isFeatured && b.isFeatured) return 1;
        if (a.isNew && !b.isNew) return -1;
        if (!a.isNew && b.isNew) return 1;
        return 0;
      });
    }

    return filtered.take(limit).toList();
  }

  /// Kategoriye göre listeleme
  static List<FitnessProgram> getProgramsByCategory(
    FitnessCategory cat, {
    DifficultyLevel? preferredLevel,
    PhysicalLimitation? limitation,
    int? preferredDuration,
  }) {
    var filtered = allPrograms.where((p) => p.category == cat).toList();
    
    // Güvenlik filtresi uygula
    if (limitation != null) {
      filtered = _applySafetyFilter(filtered, limitation);
    }

    // Akıllı sıralama
    if (preferredLevel != null || preferredDuration != null) {
      filtered = _sortByMultipleCriteria(
        filtered,
        preferredLevel: preferredLevel,
        preferredDuration: preferredDuration,
        limitation: limitation,
      );
    } else {
      // Sadece featured sıralaması
      filtered.sort((a, b) {
        if (a.isFeatured == b.isFeatured) return 0;
        return a.isFeatured ? -1 : 1;
      });
    }
    
    return filtered;
  }

  // ─────────────────────────────────────────────
  // YARDIMCI FONKSİYONLAR (Private)
  // ─────────────────────────────────────────────

  /// Güvenlik filtresi: Fiziksel kısıtlamalara göre riskli egzersizleri içeren programları filtreler
  static List<FitnessProgram> _applySafetyFilter(
    List<FitnessProgram> programs,
    PhysicalLimitation limitation,
  ) {
    if (limitation == PhysicalLimitation.none) return programs;

    List<String> riskyExercises = [];
    DifficultyLevel? maxAllowedLevel;

    switch (limitation) {
      case PhysicalLimitation.kneePain:
        // Dize yük bindiren plyometrik (sıçrama) hareketleri
        riskyExercises = [
          'e_jump_squat',
          'e_burpee',
          'e_high_knees',
          'e_skater_jump',
          'e_jumping_jack',
          'e_plank_jack',
        ];
        break;

      case PhysicalLimitation.backPain:
        // Bele ani yük bindiren patlayıcı veya ağır rotasyon hareketleri
        riskyExercises = [
          'e_burpee',
          'e_russian_twist',
          'e_mountain_climber',
          'e_decline_push_up',
          'e_pike_push_up',
        ];
        break;

      case PhysicalLimitation.lowMobility:
        // Düşük hareket kabiliyeti: Yerden kalkmayı gerektiren, karmaşık koordinasyon isteyen hareketler
        riskyExercises = [
          'e_burpee',
          'e_jump_squat',
          'e_mountain_climber',
          'e_bulgarian_split_squat',
          'e_plank_to_push_up',
          'e_skater_jump',
          'e_high_knees',
          'e_dead_bug',
        ];
        // Sadece beginner seviyesini öner
        maxAllowedLevel = DifficultyLevel.beginner;
        break;

      case PhysicalLimitation.none:
        return programs;
    }

    // Riskli egzersizleri içermeyen programları filtrele
    var safePrograms = programs.where((p) {
      final hasRiskyExercise = p.exercises.any((e) => riskyExercises.contains(e.id));
      final levelOk = maxAllowedLevel == null || 
                      p.difficulty == DifficultyLevel.beginner ||
                      (maxAllowedLevel == DifficultyLevel.intermediate && 
                       p.difficulty != DifficultyLevel.advanced);
      return !hasRiskyExercise && levelOk;
    }).toList();

    // Eğer hiç güvenli program kalmadıysa, orijinal listeyi döndür (fallback)
    return safePrograms.isNotEmpty ? safePrograms : programs;
  }

  /// Çok kriterli akıllı sıralama algoritması
  /// Öncelik sırası: 1) Level uyumu, 2) Duration uyumu, 3) Featured/New, 4) Difficulty
  static List<FitnessProgram> _sortByMultipleCriteria(
    List<FitnessProgram> programs, {
    DifficultyLevel? preferredLevel,
    int? preferredDuration,
    PhysicalLimitation? limitation,
  }) {
    programs.sort((a, b) {
      // 1. Level Uyumu (En Yüksek Öncelik)
      if (preferredLevel != null) {
        final aLevelMatch = a.difficulty == preferredLevel;
        final bLevelMatch = b.difficulty == preferredLevel;
        if (aLevelMatch && !bLevelMatch) return -1;
        if (!aLevelMatch && bLevelMatch) return 1;
      }

      // 2. Duration Uyumu
      if (preferredDuration != null) {
        final aDurationScore = _calculateDurationScore(a, preferredDuration);
        final bDurationScore = _calculateDurationScore(b, preferredDuration);
        if (aDurationScore != bDurationScore) {
          return bDurationScore.compareTo(aDurationScore); // Yüksek skor önce
        }
      }

      // 3. LowMobility için ekstra öncelik: Beginner programları yukarı çıkar
      if (limitation == PhysicalLimitation.lowMobility) {
        if (a.difficulty == DifficultyLevel.beginner && b.difficulty != DifficultyLevel.beginner) return -1;
        if (a.difficulty != DifficultyLevel.beginner && b.difficulty == DifficultyLevel.beginner) return 1;
      }

      // 4. Featured/New Önceliği
      if (a.isFeatured && !b.isFeatured) return -1;
      if (!a.isFeatured && b.isFeatured) return 1;
      if (a.isNew && !b.isNew) return -1;
      if (!a.isNew && b.isNew) return 1;

      // 5. Zorluk seviyesi (kolay olanlar önce - güvenlik)
      final aDifficultyIndex = a.difficulty.index;
      final bDifficultyIndex = b.difficulty.index;
      return aDifficultyIndex.compareTo(bDifficultyIndex);
    });

    return programs;
  }

  /// Duration uyum skoru hesaplama
  /// 5dk seçtiyse kısa programlar yüksek skor alır
  /// 20dk seçtiyse uzun programlar yüksek skor alır
  static int _calculateDurationScore(FitnessProgram program, int preferredDuration) {
    // Program süresini parse et (örn: "15 dk", "20 dk", "10 dk")
    final durationStr = program.totalDuration.toLowerCase();
    int programDuration = 10; // varsayılan

    if (durationStr.contains('10')) {
      programDuration = 10;
    } else if (durationStr.contains('12')) {
      programDuration = 12;
    } else if (durationStr.contains('15')) {
      programDuration = 15;
    } else if (durationStr.contains('16')) {
      programDuration = 16;
    } else if (durationStr.contains('18')) {
      programDuration = 18;
    } else if (durationStr.contains('20')) {
      programDuration = 20;
    } else if (durationStr.contains('24')) {
      programDuration = 24;
    } else if (durationStr.contains('26')) {
      programDuration = 26;
    } else if (durationStr.contains('28')) {
      programDuration = 28;
    } else if (durationStr.contains('32')) {
      programDuration = 32;
    }

    // Fark hesapla (mutlak değer)
    final difference = (programDuration - preferredDuration).abs();

    // Skor: Fark ne kadar azsa skor o kadar yüksek
    // 0 fark = 100 puan, her 5 dk fark = -10 puan
    final score = 100 - (difference * 2);
    return score.clamp(0, 100);
  }
}
