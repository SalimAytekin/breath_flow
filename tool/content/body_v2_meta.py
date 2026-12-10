"""Exercise Journey V2 içerik alanları (docs/journey/EXERCISE_JOURNEY_V2_PLAN.md §5.1,
docs/journey/V2_DECISIONS.md K-16, K-17, K-19).

build_body_content.py tarafından çağrılır:
  add_new_exercises(E, EX)  -> yeni (yalnızca V2'nin otomatik seçtiği) hareketler
  PATTERN_V2                -> yeni hareketlerin kalıpları
  annotate(EX)              -> aile, kaslar, diz/bel uygunluğu, mat → önerilen

Diz/bel uygunluğu tedavi protokolü değildir; hassasiyet seçen kullanıcı için
muhafazakâr uygunluk tercihidir:
  o = uygun · l = başlangıçta (Temel faz) verilmez · a = hiç verilmez
"""

# id: (aile, birincil kaslar, ikincil kaslar, diz, bel)
META = {
    # ── kardiyo
    "march_in_place": ("marching", "hip_flexors,quads", "calves", "o", "o"),
    "step_jack": ("jacks", "quads,side_delts", "calves", "o", "o"),
    "jumping_jack": ("jacks", "quads,calves", "side_delts", "l", "o"),
    "high_knees": ("marching", "hip_flexors,quads", "calves,abs", "l", "o"),
    "butt_kicks": ("marching", "hamstrings", "calves", "l", "o"),
    "standing_knee_drive": ("marching", "hip_flexors,abs", "quads", "o", "o"),
    "incline_mountain_climber": ("mountain_climber", "abs,hip_flexors", "front_delts", "o", "o"),
    "mountain_climber": ("mountain_climber", "abs,hip_flexors", "front_delts,chest", "o", "l"),
    "skater_step": ("skater", "glutes,quads", "glute_med,calves", "l", "o"),
    "skater_jump": ("skater", "glutes,quads", "glute_med,calves", "a", "o"),
    "jump_squat": ("squat_jump", "quads,glutes", "calves", "a", "l"),
    "step_back_burpee": ("burpee", "quads,chest", "abs,glutes", "l", "l"),
    "burpee": ("burpee", "quads,chest", "abs,glutes,calves", "a", "l"),
    "plank_jack": ("plank_jack", "abs", "glute_med,front_delts", "o", "l"),
    "shadow_boxing": ("boxing", "front_delts,obliques", "abs", "o", "o"),
    "fast_feet": ("fast_feet", "calves,quads", "", "l", "o"),
    "dumbbell_thruster": ("thruster", "quads,front_delts", "glutes,triceps", "l", "l"),
    # ── alt vücut
    "box_squat": ("squat", "quads,glutes", "adductors", "o", "o"),
    "squat": ("squat", "quads,glutes", "adductors,hamstrings", "l", "o"),
    "sumo_squat": ("squat", "quads,glutes,adductors", "", "l", "o"),
    "tempo_squat": ("squat", "quads,glutes", "adductors", "l", "o"),
    "goblet_squat": ("squat", "quads,glutes", "abs,upper_back", "l", "l"),
    "dumbbell_sumo_squat": ("squat", "quads,glutes,adductors", "", "l", "l"),
    "sit_to_stand": ("squat", "quads,glutes", "", "o", "o"),
    "wall_sit": ("squat_iso", "quads", "glutes", "l", "o"),
    "split_squat": ("split_stance", "quads,glutes", "hamstrings,adductors", "l", "o"),
    "reverse_lunge": ("split_stance", "quads,glutes", "hamstrings,adductors", "l", "o"),
    "bulgarian_split_squat": ("split_stance", "quads,glutes", "hamstrings", "l", "o"),
    "dumbbell_reverse_lunge": ("split_stance", "quads,glutes", "hamstrings,forearms", "l", "o"),
    "dumbbell_split_squat": ("split_stance", "quads,glutes", "hamstrings,forearms", "l", "o"),
    "side_lunge": ("lateral_lunge", "adductors,quads,glutes", "", "l", "o"),
    "floor_to_stand": ("get_up", "quads,glutes", "abs", "l", "o"),
    "glute_bridge": ("bridge", "glutes", "hamstrings", "o", "o"),
    "single_leg_glute_bridge": ("bridge", "glutes", "hamstrings,glute_med", "o", "o"),
    "standing_hip_extension": ("bridge", "glutes", "hamstrings", "o", "o"),
    "dumbbell_glute_bridge": ("bridge", "glutes", "hamstrings", "o", "o"),
    "barbell_glute_bridge": ("bridge", "glutes", "hamstrings", "o", "o"),
    "dumbbell_rdl": ("hip_hinge", "hamstrings,glutes", "lower_back,forearms", "o", "a"),
    "barbell_rdl": ("hip_hinge", "hamstrings,glutes", "lower_back,forearms", "o", "a"),
    "barbell_deadlift": ("hip_hinge", "hamstrings,glutes,quads", "lower_back,forearms,upper_back", "o", "a"),
    "pick_up_hinge": ("hip_hinge", "hamstrings,glutes", "lower_back", "o", "l"),
    "single_leg_rdl": ("single_leg_hinge", "hamstrings,glutes", "glute_med", "o", "l"),
    "dumbbell_single_leg_rdl": ("single_leg_hinge", "hamstrings,glutes", "glute_med,forearms", "o", "a"),
    "superman": ("back_extension", "lower_back,glutes", "upper_back", "o", "a"),
    "calf_raise": ("calf_raise", "calves", "", "o", "o"),
    "dumbbell_calf_raise": ("calf_raise", "calves", "forearms", "o", "o"),
    # ── itiş
    "wall_push_up": ("horizontal_push", "chest,triceps", "front_delts", "o", "o"),
    "incline_push_up": ("horizontal_push", "chest,triceps", "front_delts", "o", "o"),
    "knee_push_up": ("horizontal_push", "chest,triceps", "front_delts,abs", "o", "o"),
    "push_up": ("horizontal_push", "chest,triceps", "front_delts,abs", "o", "o"),
    "decline_push_up": ("horizontal_push", "chest,front_delts", "triceps,abs", "o", "o"),
    "dumbbell_floor_press": ("horizontal_push", "chest,triceps", "front_delts", "o", "o"),
    "barbell_floor_press": ("horizontal_push", "chest,triceps", "front_delts", "o", "o"),
    "pike_push_up": ("vertical_push", "front_delts,triceps", "upper_back", "o", "o"),
    "dumbbell_shoulder_press": ("vertical_push", "front_delts,triceps", "side_delts,upper_back", "o", "l"),
    "chair_dip": ("dip", "triceps", "chest,front_delts", "o", "o"),
    # ── çekiş
    "band_row": ("horizontal_pull", "upper_back,lats", "biceps,rear_delts", "o", "o"),
    "dumbbell_row": ("horizontal_pull", "lats,upper_back", "biceps,rear_delts", "o", "l"),
    "barbell_row": ("horizontal_pull", "lats,upper_back", "biceps,lower_back", "o", "a"),
    "seated_towel_row": ("horizontal_pull", "upper_back,lats", "biceps", "o", "o"),
    "band_pull_apart": ("scapular_pull", "rear_delts,upper_back", "", "o", "o"),
    "ytw_raise": ("scapular_pull", "rear_delts,upper_back", "", "o", "o"),
    "towel_pull_apart": ("scapular_pull", "rear_delts,upper_back", "", "o", "o"),
    "prone_elbow_row": ("scapular_pull", "upper_back,rear_delts", "", "o", "o"),
    "dumbbell_reverse_fly": ("scapular_pull", "rear_delts,upper_back", "", "o", "l"),
    # ── kol / omuz
    "dumbbell_lateral_raise": ("shoulder_abduction", "side_delts", "", "o", "o"),
    "dumbbell_biceps_curl": ("elbow_flexion", "biceps", "forearms", "o", "o"),
    "barbell_curl": ("elbow_flexion", "biceps", "forearms", "o", "o"),
    "dumbbell_lying_triceps_extension": ("elbow_extension", "triceps", "", "o", "o"),
    # ── core
    "wall_plank": ("plank", "abs", "front_delts", "o", "o"),
    "incline_plank": ("plank", "abs", "front_delts", "o", "o"),
    "plank": ("plank", "abs", "front_delts,glutes", "o", "o"),
    "side_plank": ("side_plank", "obliques", "glute_med,abs", "o", "o"),
    "dead_bug": ("dead_bug", "abs", "hip_flexors", "o", "o"),
    "leg_raise": ("leg_raise", "abs,hip_flexors", "", "o", "a"),
    "bird_dog": ("bird_dog", "abs,lower_back", "glutes", "o", "o"),
    "standing_bird_dog": ("bird_dog", "abs,glutes", "glute_med", "o", "o"),
    "bicycle_crunch": ("trunk_flexion", "abs,obliques", "hip_flexors", "o", "a"),
    "standing_side_crunch": ("trunk_flexion", "obliques", "abs", "o", "o"),
    "shoulder_tap": ("plank_dynamic", "abs,obliques", "front_delts", "o", "o"),
    "plank_to_push_up": ("plank_dynamic", "abs,triceps", "chest,front_delts", "o", "l"),
    "pallof_press": ("pallof", "obliques,abs", "", "o", "o"),
    "seated_march": ("seated_march", "hip_flexors", "abs", "o", "o"),
    # ── taşıma
    "farmer_carry_march": ("carry", "forearms,abs", "upper_back,glute_med", "o", "o"),
    "dumbbell_suitcase_carry": ("carry", "obliques,forearms", "glute_med", "o", "o"),
    # ── mobilite (eklem etiketleri hacme sayılmaz)
    "neck_side_bend": ("neck_mobility", "neck", "", "o", "o"),
    "neck_rotation": ("neck_mobility", "neck", "", "o", "o"),
    "chin_tuck": ("chin_tuck", "neck", "", "o", "o"),
    "shoulder_roll": ("shoulder_mobility", "shoulder_joint", "", "o", "o"),
    "arm_circles": ("shoulder_mobility", "shoulder_joint", "", "o", "o"),
    "scapular_retraction": ("scapular_control", "upper_back", "", "o", "o"),
    "wall_angel": ("scapular_control", "upper_back", "thoracic", "o", "o"),
    "seated_thoracic_rotation": ("thoracic_rotation", "thoracic", "", "o", "o"),
    "standing_trunk_rotation": ("thoracic_rotation", "thoracic", "", "o", "o"),
    "open_book": ("thoracic_rotation", "thoracic", "chest", "o", "o"),
    "cat_cow": ("spine_mobility", "spine", "", "o", "o"),
    "seated_cat_cow": ("spine_mobility", "spine", "", "o", "o"),
    "thoracic_extension_chair": ("thoracic_extension", "thoracic", "", "o", "o"),
    "hip_circles": ("hip_mobility", "hip_joint", "", "o", "o"),
    "pelvic_tilt": ("pelvic_tilt", "lumbar", "abs", "o", "o"),
    "standing_pelvic_tilt": ("pelvic_tilt", "lumbar", "abs", "o", "o"),
    "hip_hinge_drill": ("hinge_drill", "hip_joint", "hamstrings", "o", "o"),
    "ankle_circles": ("ankle_mobility", "ankle_joint", "", "o", "o"),
    "wrist_mobility": ("wrist_mobility", "wrist_joint", "", "o", "o"),
    # ── esneme
    "doorway_chest_stretch": ("chest_stretch", "chest", "front_delts", "o", "o"),
    "upper_trap_stretch": ("neck_stretch", "neck", "", "o", "o"),
    "hamstring_stretch": ("hamstring_stretch", "hamstrings", "", "o", "o"),
    "seated_forward_fold": ("hamstring_stretch", "hamstrings,lower_back", "", "o", "o"),
    "hip_flexor_stretch": ("hip_flexor_stretch", "hip_flexors", "quads", "o", "o"),
    "standing_quad_stretch": ("quad_stretch", "quads", "hip_flexors", "o", "o"),
    "figure_four_stretch": ("glute_stretch", "glutes", "", "o", "o"),
    "childs_pose": ("back_stretch", "lower_back", "glutes", "o", "o"),
    "calf_stretch": ("calf_stretch", "calves", "", "o", "o"),
    "side_bend_stretch": ("side_stretch", "obliques", "", "o", "o"),
    # ── denge
    "single_leg_stand": ("static_balance", "ankle_joint", "glute_med", "o", "o"),
    "tandem_stance": ("static_balance", "ankle_joint", "glute_med", "o", "o"),
    "heel_toe_walk": ("dynamic_balance", "ankle_joint", "glute_med", "o", "o"),
    "clock_reach": ("dynamic_balance", "ankle_joint", "glute_med,quads", "l", "o"),
    # ── nefes
    "diaphragmatic_breathing": ("breathing", "breath", "", "o", "o"),
    "box_breathing": ("breathing", "breath", "", "o", "o"),
    "extended_exhale": ("breathing", "breath", "", "o", "o"),
}

# Yeni hareketler: kalıpları
PATTERN_V2 = {
    "quad_set": "accessory", "short_arc_quad": "accessory", "seated_knee_extension": "accessory",
    "straight_leg_raise": "accessory", "standing_hip_abduction": "accessory", "side_lying_hip_abduction": "accessory",
    "supported_partial_squat": "squat", "goblet_box_squat": "squat", "supported_dumbbell_row": "pull_h",
    "hammer_curl": "accessory", "concentration_curl": "accessory", "band_biceps_curl": "accessory",
    "dumbbell_kickback": "accessory",
}

META_V2 = {
    "quad_set": ("knee_extension", "quads", "", "o", "o"),
    "short_arc_quad": ("knee_extension", "quads", "", "o", "o"),
    "seated_knee_extension": ("knee_extension", "quads", "hip_flexors", "o", "o"),
    "straight_leg_raise": ("straight_leg_raise", "quads,hip_flexors", "abs", "o", "o"),
    "standing_hip_abduction": ("hip_abduction", "glute_med", "", "o", "o"),
    "side_lying_hip_abduction": ("hip_abduction", "glute_med", "", "o", "o"),
    "supported_partial_squat": ("squat", "quads,glutes", "", "o", "o"),
    "goblet_box_squat": ("squat", "quads,glutes", "abs,upper_back", "l", "o"),
    "supported_dumbbell_row": ("horizontal_pull", "lats,upper_back", "biceps,rear_delts", "o", "o"),
    "hammer_curl": ("elbow_flexion", "biceps,forearms", "", "o", "o"),
    "concentration_curl": ("elbow_flexion", "biceps", "", "o", "o"),
    "band_biceps_curl": ("elbow_flexion", "biceps", "forearms", "o", "o"),
    "dumbbell_kickback": ("elbow_extension", "triceps", "", "o", "l"),
}

NONE_CAM = {"status": "none"}


def add_new_exercises(E, EX):
    def v2(*args, **kw):
        kw.setdefault("camera", NONE_CAM)
        E(*args, **kw)
        EX[-1]["v2"] = True

    v2("quad_set", "strength", 1, "seated", "", "MB", "quads,legs", "r10",
       ("Dizi gergin tutma (quad set)", "Quad set"),
       ("Sandalyede otur, bir bacağını öne uzat, topuk yerde. / Uyluğunun önünü sık, dizini aşağı doğru it ve 5 saniye tut. / Gevşe ve tekrarla; sonra diğer bacak.",
        "Sit on a chair with one leg straight out, heel on the floor. / Tighten the front of your thigh, press the knee down and hold for 5 seconds. / Relax and repeat; then switch legs."),
       ("Uyluğu sık, nefesini tutma", "Squeeze the thigh, keep breathing"),
       ("Uyluğunun önünde sıkışma.", "A squeeze in the front of your thigh."),
       ("Nefesi tutmak / Kalçayı kaldırmak", "Holding your breath / Lifting the hips"),
       tempo=6, harder="seated_knee_extension")
    v2("short_arc_quad", "strength", 1, "floor", "", "MB", "quads,legs", "r12s",
       ("Kısa açılı diz açma", "Short arc quad"),
       ("Sırt üstü uzan, dizinin altına rulo yapılmış havlu koy. / Topuğunu kaldırarak dizini düzleştir, 2 saniye tut. / Yavaşça indir.",
        "Lie on your back with a rolled towel under one knee. / Lift your heel to straighten the knee and hold 2 seconds. / Lower slowly."),
       ("Dizin havluda kalsın", "Keep the knee on the towel"),
       ("Uyluğunun önünde çalışma.", "Work in the front of your thigh."),
       ("Dizi havludan kaldırmak / Hızlı indirmek", "Lifting the knee off the towel / Dropping fast"),
       tempo=4, harder="seated_knee_extension", adapt={"noFloor": "seated_knee_extension"})
    v2("seated_knee_extension", "strength", 1, "seated", "chair", "MB", "quads,legs", "r12s",
       ("Oturarak diz açma", "Seated knee extension"),
       ("Sandalyede dik otur. / Bir dizini yavaşça düzleştir, 2 saniye tut. / Kontrollü indir; sonra diğer bacak.",
        "Sit tall on a chair. / Slowly straighten one knee and hold 2 seconds. / Lower with control; then switch legs."),
       ("Yavaş ve kontrollü", "Slow and controlled"),
       ("Uyluğunun önünde çalışma.", "Work in the front of your thigh."),
       ("Bacağı savurmak / Geriye yaslanmak", "Swinging the leg / Leaning back"),
       tempo=4, easier="quad_set")
    v2("straight_leg_raise", "strength", 1, "floor", "", "MB", "quads,core,legs", "r10s",
       ("Düz bacak kaldırma", "Straight leg raise"),
       ("Sırt üstü uzan, bir dizini bük, ayağın yerde. / Diğer bacağı düz tut, uyluğunu sık ve diğer diz hizasına kaldır. / Yavaşça indir.",
        "Lie on your back, one knee bent, foot on the floor. / Keep the other leg straight, tighten the thigh and lift it to the height of the bent knee. / Lower slowly."),
       ("Diz düz, bel yerde", "Knee straight, back down"),
       ("Uyluğunun önünde ve kalça önünde çalışma.", "Work in the front of your thigh and hip."),
       ("Belini kavislendirmek / Dizi bükmek", "Arching the back / Bending the knee"),
       tempo=4, easier="quad_set", adapt={"noFloor": "seated_knee_extension"})
    v2("standing_hip_abduction", "strength", 1, "standing", "wall", "BMP", "glutes,hips", "r12s",
       ("Ayakta yana bacak açma", "Standing hip abduction"),
       ("Duvara elinle hafifçe tutun, dik dur. / Bir bacağını düz şekilde yana kaldır, gövdeni yana yatırma. / Yavaşça indir; sonra diğer bacak.",
        "Hold a wall lightly and stand tall. / Lift one straight leg out to the side without leaning. / Lower slowly; then switch legs."),
       ("Gövde dik, ayak ucu öne", "Torso tall, toes forward"),
       ("Kalçanın yan tarafında çalışma.", "Work on the side of your hip."),
       ("Gövdeyi yana yatırmak / Ayağı dışa çevirmek", "Leaning sideways / Turning the foot out"),
       harder="side_lying_hip_abduction")
    v2("side_lying_hip_abduction", "strength", 1, "floor", "", "BMP", "glutes,hips", "r12s",
       ("Yan yatarak bacak açma", "Side-lying hip abduction"),
       ("Yan yat, alttaki dizini bük. / Üstteki bacağı düz ve hafifçe geride tutarak yukarı kaldır. / Yavaşça indir; sonra diğer taraf.",
        "Lie on your side with the bottom knee bent. / Lift the top leg, straight and slightly behind you. / Lower slowly; then switch sides."),
       ("Topuk önde değil, hafif geride", "Heel slightly back, not forward"),
       ("Kalçanın yan tarafında çalışma.", "Work on the side of your hip."),
       ("Kalçayı geriye devirmek / Bacağı öne getirmek", "Rolling the hips back / Bringing the leg forward"),
       easier="standing_hip_abduction", adapt={"noFloor": "standing_hip_abduction"})
    v2("supported_partial_squat", "strength", 1, "standing", "wall", "MWB", "quads,glutes,legs", "r10",
       ("Destekli yarım squat", "Supported partial squat"),
       ("Duvara ya da sağlam bir sandalye arkasına tutun. / Kalçanı geriye iterek dizlerini hafifçe bük; ağrısız açıklıkta kal. / Topuklarından iterek kalk.",
        "Hold a wall or the back of a sturdy chair. / Push your hips back and bend your knees a little, staying in a pain-free range. / Push through your heels to stand."),
       ("Kısa açıklık, dizler ayak hizasında", "Short range, knees over toes"),
       ("Uyluk ve kalçada hafif çalışma.", "Light work in your thighs and hips."),
       ("Derine inmek / Dizleri içe kapatmak", "Going too deep / Knees caving in"),
       harder="box_squat")
    v2("goblet_box_squat", "strength", 1, "standing", "dumbbell,chair", "MW", "quads,glutes,legs", "r10",
       ("Dambılla sandalyeye squat", "Goblet box squat"),
       ("Hafif bir dambılı göğsünde dikey tut, sandalyenin önünde dur. / Kalçanı geriye iterek sandalyeye hafifçe dokun. / Topuklarından iterek kalk.",
        "Hold a light dumbbell upright at your chest, standing in front of a chair. / Push your hips back and lightly touch the seat. / Push through your heels to stand."),
       ("Göğüs açık, sandalyeye çökmeden dokun", "Chest up, touch the seat without sitting down"),
       ("Uyluk ve kalçada çalışma.", "Work in your thighs and hips."),
       ("Sandalyeye oturup dinlenmek / Dizleri içe kapatmak", "Resting on the chair / Knees caving in"),
       easier="box_squat", harder="goblet_squat")
    v2("supported_dumbbell_row", "strength", 1, "standing", "dumbbell,chair", "MP", "upper_back,arms", "r10s",
       ("Destekli tek kol dambıl row", "Supported one-arm dumbbell row"),
       ("Bir elini sandalyeye koy, sırtın düz. / Diğer elindeki dambılı dirseği geriye götürerek kalçana doğru çek. / Yavaşça indir; sonra diğer kol.",
        "Place one hand on a chair, back flat. / Pull the dumbbell toward your hip, driving the elbow back. / Lower slowly; then switch arms."),
       ("Sırt düz, kürek kemiği geriye", "Flat back, shoulder blade back"),
       ("Sırtında ve kolunun arkasında çalışma.", "Work in your back and the back of your arm."),
       ("Gövdeyi döndürmek / Omzu kulağa çekmek", "Twisting the torso / Shrugging"),
       harder="dumbbell_row")
    v2("hammer_curl", "strength", 1, "standing", "dumbbell", "M", "arms,forearms", "r12",
       ("Hammer curl", "Hammer curl"),
       ("Dambılları avuçlar birbirine bakacak şekilde tut. / Dirsekleri sabit tutarak dambılları omzuna doğru kaldır. / Yavaşça indir.",
        "Hold the dumbbells with palms facing each other. / Keep your elbows still and curl toward your shoulders. / Lower slowly."),
       ("Dirsekler sabit", "Elbows still"),
       ("Kolunun önünde ve ön kolda çalışma.", "Work in the front of your arm and forearm."),
       ("Gövdeyle savurmak", "Swinging the torso"))
    v2("concentration_curl", "strength", 1, "seated", "dumbbell,chair", "M", "arms", "r10s",
       ("Konsantrasyon curl", "Concentration curl"),
       ("Sandalyeye otur, dirseğini uyluğunun iç tarafına daya. / Dambılı omzuna doğru kaldır. / Yavaşça indir; sonra diğer kol.",
        "Sit on a chair and rest your elbow on the inside of your thigh. / Curl the dumbbell toward your shoulder. / Lower slowly; then switch arms."),
       ("Dirsek uyluğa dayalı", "Elbow braced on your thigh"),
       ("Kolunun önünde çalışma.", "Work in the front of your arm."),
       ("Omzu kaldırmak / Hızlı indirmek", "Lifting the shoulder / Dropping fast"))
    v2("band_biceps_curl", "strength", 1, "standing", "band", "M", "arms,forearms", "r15",
       ("Bantla biceps curl", "Band biceps curl"),
       ("Bandın ortasına bas, uçlarını avuçlar öne bakacak şekilde tut. / Dirsekleri sabit tutarak ellerini omzuna doğru kaldır. / Yavaşça indir.",
        "Stand on the middle of the band, holding the ends palms forward. / Keep your elbows still and curl toward your shoulders. / Lower slowly."),
       ("Dirsekler sabit", "Elbows still"),
       ("Kolunun önünde çalışma.", "Work in the front of your arm."),
       ("Gövdeyle savurmak", "Swinging the torso"))
    v2("dumbbell_kickback", "strength", 1, "standing", "dumbbell", "M", "arms", "r12s",
       ("Dambıl kickback", "Dumbbell kickback"),
       ("Kalçadan hafifçe öne eğil, sırtın düz; dirseğin gövdenin yanında. / Dirseği sabit tutarak kolunu geriye düzleştir. / Yavaşça geri getir; sonra diğer kol.",
        "Hinge forward a little with a flat back, elbow by your side. / Keep the elbow still and straighten your arm back. / Return slowly; then switch arms."),
       ("Dirsek sabit, sırt düz", "Elbow still, flat back"),
       ("Kolunun arkasında çalışma.", "Work in the back of your arm."),
       ("Kolu savurmak / Sırtı yuvarlamak", "Swinging the arm / Rounding the back"))


def annotate(EX):
    meta = {**META, **META_V2}
    lvl = {"o": "ok", "l": "later", "a": "avoid"}
    for e in EX:
        m = meta.get(e["id"])
        assert m, ("V2 meta yok", e["id"])
        fam, prim, sec, knee, back = m
        e["family"] = fam
        e["muscles"] = {"p": [x for x in prim.split(",") if x], "s": [x for x in sec.split(",") if x]}
        if knee != "o" or back != "o":
            e["sensitive"] = {"knee": lvl[knee], "back": lvl[back]}
        # K-16: mat hiçbir harekette zorunlu değil; zemin hareketlerinde önerilir.
        if "mat" in e["equipment"]:
            e["equipment"] = [q for q in e["equipment"] if q != "mat"] or ["none"]
            e["recommended"] = ["mat"]
        elif e["position"] == "floor":
            e["recommended"] = ["mat"]
    # Tutarlılık: avoidFor kneeFriendly olan hareket dizde "avoid"/"later" olmalı.
    for e in EX:
        if "kneeFriendly" in e.get("avoidFor", []):
            assert e.get("sensitive", {}).get("knee") in ("later", "avoid"), ("diz etiketi", e["id"])
        if "backFriendly" in e.get("avoidFor", []):
            assert e.get("sensitive", {}).get("back") == "avoid", ("bel etiketi", e["id"])
