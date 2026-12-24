"""Evenly Body içeriğini üretir: assets/content/body/exercises.json ve programs.json.

Metinler TASLAKTIR (reviewed: false). Fizyoterapist onayından sonra ilgili
harekette REVIEWED kümesine id eklenir.

Çalıştırma:  python -X utf8 tool/content/build_body_content.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "assets", "content", "body")

G = {"W": "loseWeight", "M": "buildMuscle", "P": "posture", "F": "flexibility", "C": "conditioning", "B": "balance"}
REVIEWED = {
    # 1. tur (2026-12-08): 19 yeni + en sık çıkan 30; halter yer presi hariç (kurulum/bırakma açıklanmalı)
    "dumbbell_floor_press", "dumbbell_reverse_lunge", "dumbbell_split_squat", "dumbbell_sumo_squat",
    "dumbbell_glute_bridge", "dumbbell_single_leg_rdl", "dumbbell_lateral_raise", "dumbbell_reverse_fly",
    "dumbbell_biceps_curl", "dumbbell_lying_triceps_extension", "dumbbell_suitcase_carry", "dumbbell_thruster",
    "dumbbell_calf_raise", "barbell_deadlift", "barbell_rdl", "barbell_row",
    "barbell_glute_bridge", "barbell_curl", "wall_plank", "push_up",
    "shadow_boxing", "ytw_raise", "doorway_chest_stretch", "march_in_place",
    "skater_step", "upper_trap_stretch", "standing_knee_drive", "towel_pull_apart",
    "shoulder_tap", "wall_push_up", "hip_circles", "calf_stretch",
    "standing_quad_stretch", "hip_hinge_drill", "chin_tuck", "step_jack",
    "split_squat", "standing_hip_extension", "wall_sit", "dead_bug",
    "standing_bird_dog", "neck_rotation", "tempo_squat", "pick_up_hinge",
    "sumo_squat", "neck_side_bend", "side_bend_stretch", "hip_flexor_stretch",
}

# Her tekrarda taraf değişen hareketler: oynatıcı iki tarafı tek sette, "taraf değiştir"
# demeden sayar (doz yine taraf başınadır).
ALTERNATING = {
    "dead_bug", "bird_dog", "standing_bird_dog", "bicycle_crunch", "shoulder_tap",
    "neck_side_bend", "neck_rotation", "seated_thoracic_rotation", "standing_trunk_rotation",
}

EX = []


def dose(code):
    t = code[0]
    side = code.endswith("s")
    num = int(code[1:-1] if side else code[1:])
    d = {"type": "time" if t == "t" else "reps", "amount": num}
    if side:
        d["perSide"] = True
    return d


# Kamera açıları motordan gelir: dart run tool/coach/dump_views.dart
COACH_VIEWS = json.load(open(os.path.join(os.path.dirname(__file__), "coach_views.json"), encoding="utf8"))

def E(id, cat, lvl, pos, eq, goals, areas, dosage, name, steps, cue, feel, mistake,
      impact="low", easier=None, harder=None, avoid=None, adapt=None, note=None, camera=None, tempo=None, manual=False):
    ex = {
        "id": id, "category": cat, "level": lvl, "position": pos,
        "equipment": eq.split(",") if eq else ["none"],
        "goals": [G[c] for c in goals], "areas": areas.split(","),
        "impact": impact, "dosage": dose(dosage),
        "name": {"tr": name[0], "en": name[1]},
        "steps": {"tr": steps[0].split(" / "), "en": steps[1].split(" / ")},
        "cue": {"tr": cue[0], "en": cue[1]},
        "feel": {"tr": feel[0], "en": feel[1]},
        "mistakes": {"tr": mistake[0].split(" / "), "en": mistake[1].split(" / ")},
        "reviewed": id in REVIEWED,
    }
    if id in ALTERNATING:
        ex["dosage"]["alternate"] = True
    if tempo:
        ex["dosage"]["tempo"] = tempo
    if easier: ex["easier"] = easier
    if harder: ex["harder"] = harder
    if avoid: ex["avoidFor"] = avoid.split(",")
    if adapt: ex["adaptations"] = adapt
    if note: ex["physioNote"] = {"tr": note[0], "en": note[1]}
    if not camera and cat != "breathing":
        # Aile tabanlı koç (lib/features/coach/engine/specs/families.dart): analizör = hareket id.
        # iOS köprüsü yazıldı; uygulamada CoachLauncher.iosBridgeEnabled ile açılır.
        camera = {"status": "beta", "view": COACH_VIEWS[id], "analyzer": id, "platforms": ["android", "ios"]}
    if camera: ex["camera"] = camera
    if manual: ex["manualOnly"] = True  # otomatik seanslara (yolculuk, program) girmez; kütüphanede kalır
    EX.append(ex)


# ───────────────────────── KARDİYO ─────────────────────────
E("march_in_place", "cardio", 1, "standing", "", "WCB", "legs,full_body", "t40",
  ("Yerinde yürüyüş", "March in place"),
  ("Dik dur, kolların yanında. / Dizlerini sırayla kalça hizasına doğru kaldır. / Kollarını adımlarla birlikte salla.",
   "Stand tall, arms by your sides. / Lift your knees in turn toward hip height. / Swing your arms with each step."),
  ("Dik dur, rahat nefes al", "Stay tall, breathe easy"),
  ("Bacaklarında ısınma, nabzında hafif artış.", "Warm legs and a gentle rise in heart rate."),
  ("Gövdeyi geriye yatırmak", "Leaning back"), harder="high_knees")
E("step_jack", "cardio", 1, "standing", "", "WC", "legs,shoulders", "t40",
  ("Step Jack", "Step jack"),
  ("Ayakların bitişik başla. / Bir ayağını yana açarken kollarını yukarı kaldır. / Başlangıca dön, diğer tarafla tekrarla.",
   "Start with feet together. / Step one foot out as you raise your arms. / Return and repeat on the other side."),
  ("Zıplamadan, ritimle", "No jumping, keep a rhythm"),
  ("Omuzlarında ve bacaklarında ısınma.", "Warmth in shoulders and legs."),
  ("Dizleri içe düşürmek", "Letting knees cave in"), harder="jumping_jack")
E("jumping_jack", "cardio", 1, "standing", "", "WC", "legs,shoulders,full_body", "t30",
  ("Jumping Jack", "Jumping jack"),
  ("Ayaklar bitişik, kollar yanda başla. / Zıplayarak ayaklarını aç, kollarını baş üstünde birleştir. / Zıplayarak başlangıca dön.",
   "Start feet together, arms down. / Jump feet apart and bring arms overhead. / Jump back to start."),
  ("Yumuşak in", "Land softly"),
  ("Nabzının yükseldiğini hissedersin.", "You will feel your heart rate rise."),
  ("Topuklarla sert inmek", "Landing hard on heels"), impact="high", easier="step_jack")
E("high_knees", "cardio", 2, "standing", "", "WC", "legs,core", "t30",
  ("High Knees", "High knees"),
  ("Yerinde koşar gibi başla. / Dizlerini kalça hizasına kadar hızla kaldır. / Ayak uçlarına yumuşakça bas.",
   "Start jogging in place. / Drive knees up to hip height quickly. / Land softly on the balls of your feet."),
  ("Gövde dik, karın sıkı", "Tall torso, tight core"),
  ("Kalça önünde ve karında çalışma.", "Work in hip flexors and core."),
  ("Gövdeyi geriye atmak", "Leaning back"), impact="high", easier="standing_knee_drive")
E("butt_kicks", "cardio", 1, "standing", "", "WC", "legs", "t30",
  ("Topukları kalçaya çekme", "Butt kicks"),
  ("Yerinde hafif koşuya başla. / Topuklarını kalçana doğru çek. / Kollarını koşar gibi kullan.",
   "Start a light jog in place. / Bring heels toward your glutes. / Use your arms as if running."),
  ("Hafif ve ritmik", "Light and rhythmic"),
  ("Arka bacakta ısınma.", "Warmth in the back of the thighs."),
  ("Öne eğilmek", "Bending forward"), impact="high", easier="march_in_place")
E("standing_knee_drive", "cardio", 1, "standing", "", "WCM", "core,legs", "t30s",
  ("Ayakta diz çekme", "Standing knee drive"),
  ("Bir ayağını geriye al, kollarını yukarı uzat. / Dizini öne çekerken kollarını aşağı indir. / Geri dön; süre bitince taraf değiştir.",
   "Step one foot back, reach arms up. / Drive the knee forward as you pull arms down. / Return; switch sides when time is up."),
  ("Karnını sık, dizini çek", "Brace and drive the knee"),
  ("Karında ve kalça önünde çalışma.", "Work in the abs and front of the hip."),
  ("Belini kamburlaştırmak", "Rounding the lower back"), harder="high_knees")
E("incline_mountain_climber", "cardio", 1, "standing", "chair", "WC", "core,shoulders", "t30",
  ("Incline Mountain Climber", "Incline mountain climber"),
  ("Ellerini sağlam bir sandalyeye koy, vücudun düz olsun. / Dizlerini sırayla göğsüne doğru çek. / Kalçan omuz hizasında kalsın.",
   "Hands on a sturdy chair, body in a straight line. / Drive knees toward your chest in turn. / Keep hips level with shoulders."),
  ("Kalçayı sabit tut", "Keep hips steady"),
  ("Karında ve omuzlarda çalışma.", "Work in abs and shoulders."),
  ("Kalçayı havaya kaldırmak", "Piking hips up"), harder="mountain_climber")
E("mountain_climber", "cardio", 2, "floor", "", "WC", "core,shoulders", "t30",
  ("Mountain Climber", "Mountain climber"),
  ("Şınav pozisyonunda başla, eller omuz altında. / Dizlerini sırayla hızla göğsüne çek. / Sırtını düz tut.",
   "Start in a push-up position, hands under shoulders. / Drive knees toward your chest quickly in turn. / Keep your back flat."),
  ("Omuzlar ellerin üstünde", "Shoulders over hands"),
  ("Karında, omuzlarda ve nabızda artış.", "Abs, shoulders and a higher heart rate."),
  ("Kalçanın aşağı düşmesi", "Letting hips sag"), easier="incline_mountain_climber", avoid="noFloor")
E("skater_step", "cardio", 1, "standing", "", "WCB", "legs,glutes", "t30",
  ("Patenci adımı", "Skater step"),
  ("Yana geniş bir adım at. / Diğer ayağını çaprazda arkaya al, kollarını salla. / Diğer tarafa geç.",
   "Take a wide step to the side. / Sweep the other leg behind diagonally, swing arms. / Switch sides."),
  ("Dizini ayakla aynı yönde tut", "Knee tracks over toes"),
  ("Kalça yanında ve bacakta çalışma.", "Work in side hips and legs."),
  ("Dizi içe kırmak", "Knee caving in"), harder="skater_jump")
E("skater_jump", "cardio", 2, "standing", "", "WCB", "legs,glutes", "t30",
  ("Patenci sıçrayışı", "Skater jump"),
  ("Tek ayak üstünde hafif bük. / Yana sıçrayıp diğer ayağa kon. / Dengede kal ve geri sıçra.",
   "Hinge slightly on one leg. / Leap sideways onto the other foot. / Stick the landing and leap back."),
  ("Yumuşak ve dengeli in", "Land soft and stable"),
  ("Kalça ve bacaklarda güçlü çalışma.", "Strong work in hips and legs."),
  ("Dizin içe düşmesi", "Knee collapsing inward"), impact="high", easier="skater_step")
E("jump_squat", "cardio", 2, "standing", "", "WCM", "legs,glutes", "r10",
  ("Jump Squat", "Jump squat"),
  ("Squat pozisyonuna in. / Patlayıcı şekilde yukarı sıçra. / Dizlerini bükerek yumuşakça in.",
   "Lower into a squat. / Jump up explosively. / Land softly with bent knees."),
  ("Sessiz iniş", "Quiet landing"),
  ("Uyluk ve kalçada güçlü çalışma.", "Strong work in thighs and glutes."),
  ("Düz dizle inmek", "Landing with straight knees"), impact="high", easier="squat")
E("step_back_burpee", "cardio", 2, "standing", "", "WC", "full_body", "r8",
  ("Step-Back Burpee", "Step-back burpee"),
  ("Çömel ve ellerini yere koy. / Ayaklarını tek tek geriye alarak plank yap. / Ayaklarını tek tek öne getirip kalk.",
   "Squat and place hands on the floor. / Step feet back one at a time into a plank. / Step back in and stand up."),
  ("Acele etme, düzgün yap", "Smooth beats fast"),
  ("Tüm vücutta çalışma.", "Full-body work."),
  ("Plankta belin çökmesi", "Sagging in the plank"), harder="burpee")
E("burpee", "cardio", 3, "floor", "", "WC", "full_body", "r8",
  ("Burpee", "Burpee"),
  ("Çömel ve ellerini yere koy. / Ayaklarını geriye sıçratıp plank yap. / Öne sıçra, kalk ve hafifçe zıpla.",
   "Squat and place hands down. / Jump feet back to a plank. / Jump in, stand and hop."),
  ("Plankta gövde düz", "Flat body in the plank"),
  ("Yoğun tüm vücut çalışması.", "Intense full-body work."),
  ("Belin çökmesi", "Sagging hips"), impact="high", easier="step_back_burpee")
E("plank_jack", "cardio", 2, "floor", "", "WC", "core,shoulders", "t30",
  ("Plank Jack", "Plank jack"),
  ("Plank pozisyonuna geç. / Ayaklarını zıplayarak açıp kapat. / Kalçan sabit kalsın.",
   "Hold a plank. / Jump feet out and in. / Keep hips steady."),
  ("Kalça sabit", "Hips steady"),
  ("Karında ve omuzlarda çalışma.", "Work in core and shoulders."),
  ("Kalçanın sallanması", "Hips bouncing"), impact="high", easier="incline_mountain_climber")
E("shadow_boxing", "cardio", 1, "standing", "", "WC", "shoulders,core", "t40",
  ("Gölge boksu", "Shadow boxing"),
  ("Bir ayak önde, dizler hafif bükük dur. / Yumruklarını sırayla öne uzat. / Gövdeni hafifçe döndür.",
   "Stand staggered, knees soft. / Punch forward in turn. / Rotate your torso slightly."),
  ("Omuzlar gevşek", "Loose shoulders"),
  ("Omuzlarda ve karında ısınma.", "Warmth in shoulders and core."),
  ("Dirseği tam kilitlemek", "Locking elbows"))
E("fast_feet", "cardio", 2, "standing", "", "WC", "legs", "t20",
  ("Yerinde hızlı adımlar", "Fast feet"),
  ("Hafif çömel, ağırlık ayak uçlarında. / Ayaklarını yerinde çok hızlı ve küçük adımlarla oynat. / Gövdeni sabit tut.",
   "Sink slightly, weight on the balls of the feet. / Pitter-patter feet quickly in place. / Keep your torso still."),
  ("Küçük ve hızlı", "Small and quick"),
  ("Baldırlarda ve nabızda artış.", "Calves and heart rate up."),
  ("Dik ve sert basmak", "Stiff, heavy steps"), impact="high", easier="march_in_place")

# ───────────────────────── KUVVET: ALT VÜCUT ─────────────────────────
E("box_squat", "strength", 1, "standing", "chair", "MBW", "legs,glutes", "r10",
  ("Sandalyeye dokunarak squat", "Box squat"),
  ("Sandalyenin önünde, ayaklar kalça genişliğinde dur. / Kalçanı geriye göndererek sandalyeye hafifçe dokun. / Oturmadan topuklarından iterek kalk.",
   "Stand in front of a chair, feet hip-width. / Send hips back and lightly touch the seat. / Without sitting, drive through heels to stand."),
  ("Dokun ve kalk", "Touch and rise"),
  ("Uyluk önünde ve kalçada çalışma.", "Work in thighs and glutes."),
  ("Sandalyeye çökmek", "Dropping onto the chair"), harder="squat")
E("squat", "strength", 1, "standing", "", "MWC", "legs,glutes", "r12",
  ("Squat", "Squat"),
  ("Ayaklar kalça genişliğinde, ayak uçları hafif dışa. / Kalçanı geriye ve aşağı gönder, göğsün açık kalsın. / Topuklarından iterek kalk.",
   "Feet hip-width, toes slightly out. / Send hips back and down, chest open. / Drive through your heels to stand."),
  ("Dizler ayak uçlarıyla aynı yöne", "Knees follow your toes"),
  ("Uyluk önü ve kalçada çalışma.", "Work in quads and glutes."),
  ("Dizlerin içe kapanması / Topukların kalkması", "Knees caving in / Heels lifting"),
  easier="box_squat", harder="tempo_squat", adapt={"kneeFriendly": "box_squat"},
  note=("Derinlik zamanla gelir. Dizin ayak ucunu biraz geçmesi sorun değil; önemli olan dizin içe kapanmaması.",
        "Depth comes with time. Knees passing the toes a little is fine; what matters is that they don't cave in."),
  camera={"status": "beta", "view": "side", "analyzer": "squat", "platforms": ["android", "ios"]})
E("sumo_squat", "strength", 1, "standing", "", "MW", "legs,glutes,inner_thigh", "r12",
  ("Sumo Squat", "Sumo squat"),
  ("Ayaklarını geniş aç, ayak uçları dışa. / Dizlerini ayak yönünde bükerek aşağı in. / Kalçanı sıkarak kalk.",
   "Take a wide stance, toes out. / Bend knees in line with toes and lower. / Squeeze glutes to stand."),
  ("Dizleri dışa it", "Push knees out"),
  ("İç bacakta ve kalçada çalışma.", "Work in inner thighs and glutes."),
  ("Öne eğilmek", "Tipping forward"), easier="box_squat")
E("tempo_squat", "strength", 2, "standing", "", "M", "legs,glutes", "r8",
  ("Tempo Squat", "Tempo squat"),
  ("Squat duruşunda başla. / Dört saniyede yavaşça in. / Altta bir saniye dur, kontrollü kalk.",
   "Start in a squat stance. / Lower slowly over four seconds. / Pause one second, rise with control."),
  ("Yavaş in, kontrollü kalk", "Slow down, controlled up"),
  ("Bacaklarda yoğun çalışma.", "Strong work in the legs."),
  ("Hızlanmak", "Rushing the descent"), easier="squat", tempo=6)
E("goblet_squat", "strength", 2, "standing", "dumbbell", "MW", "legs,glutes,core", "r10",
  ("Goblet Squat", "Goblet squat"),
  ("Dambılı göğsünün önünde iki elle tut. / Dirseklerin dizlerinin içine doğru inene kadar squat yap. / Göğsünü dik tutarak kalk.",
   "Hold a dumbbell at your chest with both hands. / Squat until elbows reach inside your knees. / Stand tall."),
  ("Göğüs yukarıda", "Chest up"),
  ("Bacaklarda ve karında çalışma.", "Work in legs and core."),
  ("Sırtın yuvarlanması", "Rounding the back"), easier="squat")
E("split_squat", "strength", 1, "standing", "", "MB", "legs,glutes", "r8s",
  ("Split Squat", "Split squat"),
  ("Bir ayak önde, bir ayak arkada geniş dur. / Arka dizini yere doğru indir. / Ön topuktan iterek kalk; set bitince taraf değiştir.",
   "Stand in a long staggered stance. / Lower the back knee toward the floor. / Drive through the front heel; switch sides after the set."),
  ("Gövde dik, ağırlık ön ayakta", "Tall torso, weight on front foot"),
  ("Ön bacakta uyluk ve kalçada çalışma.", "Work in the front thigh and glute."),
  ("Ön dizin içe kayması", "Front knee drifting in"),
  harder="reverse_lunge", avoid="kneeFriendly", adapt={"kneeFriendly": "box_squat"})
E("reverse_lunge", "strength", 2, "standing", "", "MBW", "legs,glutes", "r8s",
  ("Reverse Lunge", "Reverse lunge"),
  ("Dik dur. / Bir ayağınla geriye adım atıp iki dizini bük. / Ön topuktan iterek başlangıca dön.",
   "Stand tall. / Step back and bend both knees. / Push through the front heel to return."),
  ("Kontrollü adım", "Controlled step"),
  ("Kalçada ve uylukta çalışma.", "Work in glutes and thighs."),
  ("Gövdenin öne çökmesi", "Collapsing forward"),
  easier="split_squat", harder="bulgarian_split_squat", avoid="kneeFriendly", adapt={"kneeFriendly": "box_squat"})
E("side_lunge", "strength", 2, "standing", "", "MBF", "legs,inner_thigh", "r8s",
  ("Side Lunge", "Side lunge"),
  ("Ayakların bitişik başla. / Yana geniş adım atıp o dizini bük, diğer bacak düz kalsın. / İterek merkeze dön.",
   "Start feet together. / Step wide to the side, bend that knee, keep the other leg straight. / Push back to center."),
  ("Kalça geride", "Hips back"),
  ("İç bacakta esneme, kalçada çalışma.", "Stretch in the inner thigh, work in the glutes."),
  ("Dizi ayak ucunun önüne itmek", "Pushing the knee past the toes"), easier="sumo_squat", avoid="kneeFriendly")
E("bulgarian_split_squat", "strength", 3, "standing", "chair", "MB", "legs,glutes", "r8s",
  ("Bulgarian Split Squat", "Bulgarian split squat"),
  ("Arka ayağını sandalyeye koy. / Ön dizini bükerek aşağı in. / Ön topuktan iterek kalk.",
   "Rest your back foot on a chair. / Bend the front knee to lower. / Drive through the front heel."),
  ("Ön diz ayakla aynı yönde", "Front knee over the foot"),
  ("Ön bacakta yoğun çalışma.", "Intense work in the front leg."),
  ("Arka bacağa yüklenmek", "Loading the back leg"), easier="split_squat", avoid="kneeFriendly")
E("glute_bridge", "strength", 1, "floor", "mat", "MP", "glutes,core", "r12",
  ("Kalça köprüsü", "Glute bridge"),
  ("Sırt üstü yat, dizler bükük, ayaklar yerde. / Kalçanı sıkarak yukarı kaldır. / Bir saniye bekle, yavaşça in.",
   "Lie on your back, knees bent, feet flat. / Squeeze glutes to lift your hips. / Pause, then lower slowly."),
  ("Kalçayı sık, beli zorlama", "Squeeze glutes, don't arch"),
  ("Kalçada ve arka bacakta çalışma.", "Work in glutes and hamstrings."),
  ("Beli aşırı kavislendirmek", "Over-arching the lower back"),
  harder="single_leg_glute_bridge", adapt={"noFloor": "standing_hip_extension"},
  note=("Yukarıda kaburgalar aşağıda kalsın; hareket belden değil kalçadan gelir.",
        "Keep ribs down at the top; the movement comes from the hips, not the lower back."))
E("single_leg_glute_bridge", "strength", 2, "floor", "mat", "MB", "glutes", "r8s",
  ("Tek bacakla kalça köprüsü", "Single-leg glute bridge"),
  ("Köprü pozisyonunda bir bacağını uzat. / Yerdeki topuktan iterek kalçanı kaldır. / Kalçan düz kalsın, yavaşça in.",
   "From bridge position, extend one leg. / Drive through the planted heel to lift. / Keep hips level, lower slowly."),
  ("Kalçalar aynı hizada", "Hips level"),
  ("Tek kalçada yoğun çalışma.", "Strong work in one glute."),
  ("Kalçanın bir yana düşmesi", "Hip dropping to one side"), easier="glute_bridge")
E("standing_hip_extension", "strength", 1, "standing", "wall", "MPB", "glutes", "r10s",
  ("Ayakta kalça ekstansiyonu", "Standing hip extension"),
  ("Ellerini duvara koy, hafif öne eğil. / Bir bacağını düz şekilde geriye uzat. / Kalçanı sıkıp yavaşça indir.",
   "Hands on a wall, lean slightly forward. / Extend one straight leg back. / Squeeze the glute and lower slowly."),
  ("Belini kavislendirme", "Don't arch your back"),
  ("Kalçada çalışma.", "Work in the glutes."),
  ("Bacağı belden savurmak", "Swinging from the lower back"), harder="glute_bridge")
E("calf_raise", "strength", 1, "standing", "wall", "MB", "calves,ankles", "r15",
  ("Parmak ucuna yükselme", "Calf raise"),
  ("Duvara hafifçe tutun. / Topuklarını yerden kaldırıp ayak uçlarında yüksel. / Yavaşça in.",
   "Hold a wall lightly. / Rise onto the balls of your feet. / Lower slowly."),
  ("En üstte bir saniye bekle", "Pause at the top"),
  ("Baldırlarda çalışma.", "Work in the calves."),
  ("Hızla düşmek", "Dropping quickly"))
E("wall_sit", "strength", 2, "wall", "wall", "M", "legs", "t30",
  ("Duvarda oturma", "Wall sit"),
  ("Sırtını duvara yasla. / Dizlerin yaklaşık dik açı olana kadar kay. / Süre boyunca bekle.",
   "Lean your back on a wall. / Slide down until knees are near 90 degrees. / Hold."),
  ("Sırt duvarda, nefes rahat", "Back on the wall, breathe"),
  ("Uyluklarda yanma.", "Burn in the thighs."),
  ("Nefesi tutmak", "Holding your breath"), easier="box_squat", avoid="kneeFriendly")
E("dumbbell_rdl", "strength", 2, "standing", "dumbbell", "MP", "hamstrings,glutes,back", "r10",
  ("Dumbbell Romanian Deadlift", "Dumbbell Romanian deadlift"),
  ("Dambılları önünde tut, dizler hafif bükük. / Kalçanı geriye iterek dambılları bacağın boyunca indir. / Kalçanı öne iterek doğrul.",
   "Hold dumbbells in front, knees soft. / Push hips back and slide weights down your legs. / Drive hips forward to stand."),
  ("Sırt düz, kalça geride", "Flat back, hips back"),
  ("Arka bacakta gerilme, kalçada çalışma.", "Stretch in hamstrings, work in glutes."),
  ("Sırtı yuvarlamak", "Rounding the back"), easier="hip_hinge_drill", avoid="backFriendly", adapt={"backFriendly": "glute_bridge"})

# ───────────────────────── KUVVET: ÜST VÜCUT ─────────────────────────
E("wall_push_up", "strength", 1, "standing", "wall", "MP", "chest,arms,shoulders", "r10",
  ("Duvar şınavı", "Wall push-up"),
  ("Duvara karşı kol boyu uzakta dur, ellerini omuz hizasında koy. / Göğsünü duvara doğru yaklaştır. / Duvarı iterek geri gel.",
   "Stand arm's length from a wall, hands at shoulder height. / Bring your chest toward the wall. / Push back."),
  ("Vücut düz bir çizgi", "Body in a straight line"),
  ("Göğüste ve kollarda çalışma.", "Work in chest and arms."),
  ("Kalçayı geride bırakmak", "Hips lagging behind"), harder="incline_push_up")
E("incline_push_up", "strength", 1, "standing", "chair", "M", "chest,arms", "r10",
  ("Sandalyede şınav", "Incline push-up"),
  ("Ellerini sağlam bir sandalyeye koy. / Göğsünü sandalyeye doğru indir. / Vücudun düz kalarak it.",
   "Hands on a sturdy chair. / Lower your chest toward it. / Push up, body straight."),
  ("Dirsekler 45 derece", "Elbows at 45 degrees"),
  ("Göğüste ve arka kolda çalışma.", "Work in chest and triceps."),
  ("Dirsekleri yana açmak", "Flaring elbows"), easier="wall_push_up", harder="knee_push_up")
E("knee_push_up", "strength", 1, "floor", "mat", "M", "chest,arms", "r10",
  ("Dizler yerde şınav", "Knee push-up"),
  ("Dizlerin yerde, eller omuz altında. / Göğsünü yere doğru indir. / Gövden düz kalarak it.",
   "Knees down, hands under shoulders. / Lower your chest. / Push up with a straight torso."),
  ("Kalçadan kırılma", "Don't break at the hips"),
  ("Göğüste ve kollarda çalışma.", "Work in chest and arms."),
  ("Başı öne uzatmak", "Poking the head forward"), easier="incline_push_up", harder="push_up", adapt={"noFloor": "incline_push_up"})
E("push_up", "strength", 2, "floor", "", "MC", "chest,arms,core", "r10",
  ("Şınav", "Push-up"),
  ("Eller omuz altında, vücut düz. / Göğsün yere yaklaşana kadar in. / Tek parça halinde it.",
   "Hands under shoulders, body straight. / Lower until your chest nears the floor. / Push up as one unit."),
  ("Karın sıkı, vücut tek parça", "Brace, move as one"),
  ("Göğüste, kollarda ve karında çalışma.", "Work in chest, arms and core."),
  ("Belin çökmesi / Dirseklerin yana açılması", "Sagging hips / Flared elbows"),
  easier="knee_push_up", harder="decline_push_up", adapt={"noFloor": "incline_push_up"},
  note=("Belin çöküyorsa bir seviye kolaya geç; düz vücutla az tekrar, bozuk formla çok tekrardan iyidir.",
        "If your hips sag, step down a level; fewer clean reps beat many sloppy ones."))
E("decline_push_up", "strength", 3, "floor", "chair", "M", "chest,shoulders", "r8",
  ("Ayaklar yüksekte şınav", "Decline push-up"),
  ("Ayaklarını sandalyeye koy, ellerin yerde. / Göğsünü yere doğru indir. / Vücut düz kalarak it.",
   "Feet on a chair, hands on the floor. / Lower your chest. / Push up, body straight."),
  ("Belin çökmesin", "Don't let hips sag"),
  ("Üst göğüste ve omuzda çalışma.", "Work in upper chest and shoulders."),
  ("Başı düşürmek", "Dropping the head"), easier="push_up")
E("pike_push_up", "strength", 3, "floor", "", "M", "shoulders,arms", "r8",
  ("Pike şınavı", "Pike push-up"),
  ("Kalçanı yukarı kaldırıp ters V yap. / Başını ellerinin arasına doğru indir. / İterek geri gel.",
   "Lift hips into an inverted V. / Lower your head between your hands. / Press back up."),
  ("Kalça yukarıda", "Hips high"),
  ("Omuzlarda çalışma.", "Work in the shoulders."),
  ("Dirsekleri yana açmak", "Flaring elbows"), easier="push_up")
E("chair_dip", "strength", 2, "seated", "chair", "M", "arms,shoulders", "r10",
  ("Chair Dip", "Chair dip"),
  ("Tekerleksiz, sağlam bir sandalyeyi duvara daya; kenarına otur, ellerini kalçanın yanına koy. / Kalçanı öne kaydır, dirsekler yaklaşık 90 dereceye gelene kadar in. / İterek kalk.",
   "Brace a sturdy chair without wheels against a wall; sit on the edge, hands by your hips. / Slide forward and lower until elbows are about 90 degrees. / Press up."),
  ("Omuzlar kulaktan uzak", "Shoulders away from ears"),
  ("Arka kolda çalışma.", "Work in the triceps."),
  ("Çok derine inmek", "Going too deep"), easier="wall_push_up",
  note=("Omzun önünde batma ya da sıkışma hissedersen daha az in veya duvar şınavına geç; derin dips omuz önünü zorlayabilir.",
        "If you feel pinching at the front of the shoulder, go less deep or switch to wall push-ups; deep dips can strain the front of the shoulder."))
E("band_row", "strength", 1, "standing", "band", "MP", "upper_back,arms", "r12",
  ("Resistance Band Row", "Band row"),
  ("Bandı önünde sabit bir yere bağla. / Dirseklerini geriye çekerek kürek kemiklerini yaklaştır. / Yavaşça geri bırak.",
   "Anchor the band in front of you. / Pull elbows back, squeezing shoulder blades. / Release slowly."),
  ("Kürek kemiklerini sık", "Squeeze shoulder blades"),
  ("Sırtın ortasında çalışma.", "Work in the mid-back."),
  ("Omuzları kaldırmak", "Shrugging"), harder="dumbbell_row")
E("dumbbell_row", "strength", 2, "standing", "dumbbell", "MP", "upper_back,arms", "r10s",
  ("Dambılla çekiş", "Dumbbell row"),
  ("Bir elini sandalyeye koy, sırt düz öne eğil. / Dambılı kalçana doğru çek. / Yavaşça indir.",
   "One hand on a chair, hinge with a flat back. / Pull the dumbbell toward your hip. / Lower slowly."),
  ("Dirsek kalçaya", "Elbow to hip"),
  ("Sırtta ve arka omuzda çalışma.", "Work in back and rear shoulder."),
  ("Gövdeyi döndürmek", "Twisting the torso"), easier="band_row")
E("dumbbell_shoulder_press", "strength", 2, "standing", "dumbbell", "M", "shoulders,arms", "r10",
  ("Dumbbell Shoulder Press", "Dumbbell shoulder press"),
  ("Dambılları omuz hizasında tut. / Başının üstüne doğru it. / Kontrollü indir.",
   "Hold dumbbells at shoulder height. / Press overhead. / Lower with control."),
  ("Kaburgalar aşağıda", "Ribs down"),
  ("Omuzlarda çalışma.", "Work in the shoulders."),
  ("Beli kavislendirmek", "Arching the lower back"), easier="wall_angel")
E("band_pull_apart", "strength", 1, "standing", "band", "PM", "upper_back,shoulders", "r12",
  ("Band Pull-Apart", "Band pull-apart"),
  ("Bandı kollar önde, omuz hizasında tut. / Bandı göğsüne doğru yanlara aç. / Yavaşça kapat.",
   "Hold the band in front at shoulder height. / Pull it apart toward your chest. / Return slowly."),
  ("Omuzlar aşağıda", "Shoulders down"),
  ("Kürek kemiklerinin arasında çalışma.", "Work between the shoulder blades."),
  ("Beli öne itmek", "Pushing the ribs forward"), easier="scapular_retraction")
E("superman", "strength", 2, "floor", "mat", "PM", "back,glutes", "r10",
  ("Superman", "Superman"),
  ("Yüzüstü yat, kollar önde. / Kollarını ve bacaklarını hafifçe yerden kaldır. / Bir saniye bekle, in.",
   "Lie face down, arms forward. / Lift arms and legs slightly. / Pause and lower."),
  ("Boyun uzun, bakış yerde", "Long neck, eyes down"),
  ("Sırtta ve kalçada çalışma.", "Work in back and glutes."),
  ("Başı geriye atmak", "Cranking the neck back"), avoid="backFriendly", adapt={"backFriendly": "bird_dog", "noFloor": "ytw_raise"})
E("ytw_raise", "strength", 2, "standing", "", "PM", "upper_back,shoulders", "r6",
  ("Y-T-W egzersizi", "Y-T-W raise"),
  ("Kalçadan öne eğil, sırtın düz. / Kollarınla sırayla Y, T ve W harflerini çiz. / Her harfte kürek kemiklerini sık.",
   "Hinge forward with a flat back. / Make Y, T and W shapes with your arms in turn. / Squeeze shoulder blades on each."),
  ("Başparmaklar yukarı", "Thumbs up"),
  ("Üst sırtta ve arka omuzda çalışma.", "Work in upper back and rear shoulders."),
  ("Omuzları kulağa çekmek", "Shrugging"), easier="scapular_retraction")

# ───────────────────────── KUVVET: CORE ─────────────────────────
E("incline_plank", "strength", 1, "standing", "chair", "MP", "core", "t30",
  ("Sandalyede Plank", "Incline plank"),
  ("Önkollarını ya da ellerini sağlam bir sandalyeye koy. / Ayaklarını geriye alıp vücudunu düz tut. / Nefes alarak bekle.",
   "Forearms or hands on a sturdy chair. / Step back, body straight. / Breathe and hold."),
  ("Karın sıkı, nefes açık", "Brace and keep breathing"),
  ("Karında çalışma.", "Work in the core."),
  ("Kalçayı kaldırmak", "Piking hips"), harder="plank")
E("plank", "strength", 2, "floor", "mat", "MP", "core,shoulders", "t30",
  ("Plank", "Plank"),
  ("Önkolların yerde, dirsekler omuz altında. / Bacaklarını uzat, vücudun düz olsun. / Nefes alarak bekle.",
   "Forearms down, elbows under shoulders. / Extend legs, body straight. / Breathe and hold."),
  ("Kalçayı sık, beli düşürme", "Squeeze glutes, don't sag"),
  ("Karında ve omuzlarda çalışma.", "Work in core and shoulders."),
  ("Belin çökmesi / Nefesi tutmak", "Sagging hips / Holding breath"),
  easier="incline_plank", harder="shoulder_tap", adapt={"noFloor": "incline_plank"},
  note=("Süreden çok kalite: belin çökmeye başladığı an setin bittiği andır.",
        "Quality over time: the set ends when your hips start to sag."))
E("side_plank", "strength", 1, "floor", "mat", "MPB", "core,obliques", "t20s",
  ("Diz destekli Side Plank", "Side plank"),
  ("Yan yat, dirsek omuz altında, dizler bükülü. / Kalçanı kaldır; dizden başa düz bir çizgi olsun. / Kolay geliyorsa bacaklarını düzleştirip ayaklarından destek al.",
   "Lie on your side, elbow under shoulder, knees bent. / Lift your hips so knees to head form a straight line. / If it feels easy, straighten your legs and support on your feet."),
  ("Kalça yukarıda", "Hips up"),
  ("Yan karında çalışma.", "Work in the side abs."),
  ("Kalçanın düşmesi", "Hips dropping"), easier="incline_plank", adapt={"noFloor": "pallof_press"})
E("dead_bug", "strength", 1, "floor", "mat", "MP", "core", "r8s",
  ("Dead Bug", "Dead bug"),
  ("Sırt üstü yat, kollar yukarıda, dizler 90 derece. / Bir kolunu ve karşı bacağını yavaşça uzat. / Belini yerde tutarak geri gel, taraf değiştir.",
   "Lie on your back, arms up, knees at 90 degrees. / Slowly extend one arm and the opposite leg. / Return with your back flat, switch sides."),
  ("Bel yerde", "Lower back down"),
  ("Derin karın kaslarında çalışma.", "Work in deep core muscles."),
  ("Belin yerden kalkması", "Lower back lifting"), harder="bicycle_crunch", adapt={"noFloor": "standing_side_crunch"},
  note=("Belini yerde tutamıyorsan bacağını daha az uzat; menzil değil kontrol önemli.",
        "If your back lifts, reach the leg less far; control matters more than range."))
E("bird_dog", "strength", 1, "floor", "mat", "PBM", "core,back", "r8s",
  ("Bird Dog", "Bird dog"),
  ("Dört ayak üstünde başla, eller omuz, dizler kalça altında. / Bir kolunu ve karşı bacağını uzat. / İki saniye bekle, dön ve taraf değiştir.",
   "Start on all fours, hands under shoulders, knees under hips. / Reach one arm and the opposite leg. / Hold two seconds, return, switch."),
  ("Sırtında bir bardak su var", "Imagine a glass on your back"),
  ("Sırtta ve karında denge çalışması.", "Stability work in back and core."),
  ("Kalçanın yana açılması", "Hip rotating open"), adapt={"noFloor": "standing_hip_extension", "kneeFriendly": "dead_bug"},
  note=("Hareket küçük olabilir; amaç gövdenin sabit kalması.",
        "The movement can be small; the goal is a still torso."))
E("bicycle_crunch", "strength", 2, "floor", "mat", "MW", "core,obliques", "r10s",
  ("Bicycle Crunch", "Bicycle crunch"),
  ("Sırt üstü yat, eller başın yanında. / Dirseğini karşı dizine doğru döndür, diğer bacağı uzat. / Taraf değiştirerek devam et.",
   "Lie on your back, hands by your head. / Rotate elbow toward the opposite knee as the other leg extends. / Alternate."),
  ("Boynu çekme", "Don't pull your neck"),
  ("Yan karında çalışma.", "Work in the obliques."),
  ("Hızla sallanmak", "Rushing and swinging"), easier="dead_bug", avoid="backFriendly", adapt={"backFriendly": "dead_bug"})
E("leg_raise", "strength", 2, "floor", "mat", "M", "core", "r10",
  ("Sırtüstü bacak kaldırma", "Leg raise"),
  ("Sırt üstü yat, ellerin yanında. / Bacaklarını yukarı kaldır; zor geliyorsa dizlerini bük. / Belin yerden kalkmadan inebildiğin yere kadar yavaşça indir.",
   "Lie on your back, hands by your sides. / Raise your legs; bend your knees if it's hard. / Lower slowly only as far as your back stays down."),
  ("Bel yerde kalsın", "Keep your back down"),
  ("Alt karında çalışma.", "Work in the lower abs."),
  ("Belin kavis yapması", "Arching the lower back"), easier="dead_bug", avoid="backFriendly", adapt={"backFriendly": "dead_bug"},
  note=("Bacaklar düzken kaldıraç uzar ve bel daha çok zorlanır. Bükülü dizle başlamak tamamen geçerli bir seçenek.",
        "Straight legs make a long lever that loads the lower back more. Starting with bent knees is a perfectly valid option."))
E("shoulder_tap", "strength", 2, "floor", "", "MC", "core,shoulders", "r10s",
  ("Shoulder Tap", "Shoulder tap"),
  ("Yüksek plank pozisyonuna geç. / Bir elinle karşı omzuna dokun. / Kalçanı sallamadan taraf değiştir.",
   "Hold a high plank. / Tap the opposite shoulder with one hand. / Alternate without rocking."),
  ("Kalça sabit", "Hips still"),
  ("Karında ve omuzda denge çalışması.", "Core and shoulder stability."),
  ("Kalçanın sallanması", "Hips swaying"), easier="incline_plank", harder="plank_to_push_up")
E("plank_to_push_up", "strength", 3, "floor", "", "MC", "core,arms,shoulders", "r8",
  ("Plank to Push-Up", "Plank to push-up"),
  ("Önkol plankında başla. / Elleri sırayla yere koyarak yüksek plank'a çık. / Sırayla önkollara geri in.",
   "Start in a forearm plank. / Press up to a high plank one hand at a time. / Lower back down in turn."),
  ("Kalça sabit", "Hips steady"),
  ("Kollarda ve karında yoğun çalışma.", "Intense work in arms and core."),
  ("Kalçanın sallanması", "Hips swaying"), easier="shoulder_tap")
E("standing_side_crunch", "strength", 1, "standing", "", "WM", "core,obliques", "r10s",
  ("Standing Side Crunch", "Standing side crunch"),
  ("Ellerini başının yanına koy. / Dizini yana kaldırırken aynı taraftaki dirseğini ona yaklaştır. / Set bitince taraf değiştir.",
   "Hands by your head. / Lift your knee to the side and bring the same elbow toward it. / Switch sides after the set."),
  ("Yan karnı sık", "Crunch the side"),
  ("Yan karında çalışma.", "Work in the side abs."),
  ("Öne eğilmek", "Bending forward"), harder="bicycle_crunch")
E("pallof_press", "strength", 2, "standing", "band", "MP", "core", "r10s",
  ("Pallof Press", "Band Pallof press"),
  ("Bandı yanında bir yere bağla, göğsünde tut. / Bandı öne doğru it, gövdenin dönmesine izin verme. / Geri çek; taraf değiştir.",
   "Anchor the band to your side, hold at your chest. / Press it straight out, resisting rotation. / Bring it back; switch sides."),
  ("Dönmeye direnç göster", "Resist the twist"),
  ("Karında derin çalışma.", "Deep core work."),
  ("Kalçayı döndürmek", "Rotating the hips"), easier="dead_bug")

# ───────────────────────── MOBİLİTE ─────────────────────────
E("neck_side_bend", "mobility", 1, "seated", "", "PF", "neck", "r6s",
  ("Boynu yana eğme", "Neck side bend"),
  ("Dik otur ya da dur, omuzların gevşek. / Kulağını yavaşça aynı taraftaki omzuna doğru indir. / İki saniye bekle, ortaya dön ve diğer tarafa geç.",
   "Sit or stand tall, shoulders relaxed. / Slowly lower your ear toward the same shoulder. / Hold two seconds, return, switch sides."),
  ("Omuzlar aşağıda, yavaş", "Shoulders down, go slow"),
  ("Boynun yan tarafında hafif gerilme.", "A gentle stretch along the side of the neck."),
  ("Omzu kulağa doğru kaldırmak", "Lifting the shoulder to the ear"),
  note=("Hareketi rahat açıklıkta tut; zorlamak değil, düzenli yapmak önemli.",
        "Stay within a comfortable range; regular practice matters more than pushing."),
  camera={"status": "beta", "view": "front", "analyzer": "neckmovement", "platforms": ["android", "ios"]})
E("chin_tuck", "mobility", 1, "seated", "", "P", "neck", "r10",
  ("Çeneyi geriye çekme", "Chin tuck"),
  ("Dik otur, gözlerin karşıya baksın. / Başını düz bir çizgide geriye kaydır, çift çene yap. / İki saniye bekle, bırak.",
   "Sit tall, eyes forward. / Glide your head straight back, making a double chin. / Hold two seconds, release."),
  ("Başı eğme, geriye kaydır", "Glide back, don't nod"),
  ("Ensede ve boynun arkasında hafif çalışma.", "Gentle work at the back of the neck."),
  ("Başı aşağı eğmek", "Tilting the head down"), harder="wall_angel",
  note=("Hareket birkaç santimetredir; küçük olması yanlış yaptığın anlamına gelmez.",
        "The movement is only a few centimeters; small does not mean wrong."))
E("neck_rotation", "mobility", 1, "seated", "", "PF", "neck", "r6s",
  ("Boyun döndürme", "Neck rotation"),
  ("Dik otur. / Başını yavaşça bir yana çevir, omzunun üstünden bak. / Ortaya dön, diğer tarafa geç.",
   "Sit tall. / Slowly turn your head to look over one shoulder. / Return and switch."),
  ("Çene yatay", "Chin level"),
  ("Boyunda rahat hareket.", "Easy movement in the neck."),
  ("Omuzları da döndürmek", "Turning the shoulders too"))
E("shoulder_roll", "mobility", 1, "standing", "", "PF", "shoulders,neck", "t30",
  ("Omuz çevirme", "Shoulder roll"),
  ("Kollarını yanda gevşek bırak. / Omuzlarını yukarı, geriye ve aşağı doğru daire çizerek çevir. / Yarı sürede yön değiştir.",
   "Let your arms hang loose. / Roll shoulders up, back and down in circles. / Reverse halfway."),
  ("Yavaş ve geniş daireler", "Slow, big circles"),
  ("Omuz ve boyunda gevşeme.", "Release in shoulders and neck."),
  ("Hızlı ve küçük çevirmek", "Small fast circles"))
E("scapular_retraction", "mobility", 1, "standing", "", "PM", "upper_back", "r12",
  ("Kürek kemiklerini birbirine yaklaştırma", "Scapular squeeze"),
  ("Dik dur, kollar yanda. / Kürek kemiklerini birbirine ve aşağı doğru yaklaştır. / İki saniye bekle, bırak.",
   "Stand tall, arms down. / Draw shoulder blades together and down. / Hold two seconds, release."),
  ("Sık, ama omuzları kaldırma", "Squeeze without shrugging"),
  ("Kürek kemiklerinin arasında çalışma.", "Work between the shoulder blades."),
  ("Göğsü öne itip beli kavislendirmek", "Arching the lower back"), harder="band_pull_apart")
E("wall_angel", "mobility", 1, "wall", "wall", "PF", "upper_back,shoulders", "r10",
  ("Wall Angel", "Wall angel"),
  ("Sırtını duvara ver, ayaklar bir adım önde, dizler hafif bükük. / Belini ve başının arkasını duvara yaklaştır, kollarını W şeklinde duvara koy. / Kollarını rahat gidebildiğin kadar yukarı kaydır, yavaşça dön.",
   "Back against a wall, feet a step forward, knees soft. / Bring your lower back and head toward the wall, arms in a W. / Slide arms up as far as comfortable, return slowly."),
  ("Bel ve baş duvarda", "Back and head on the wall"),
  ("Kürek kemiklerinin arasında ve göğsün önünde açılma.", "Opening between the shoulder blades and across the chest."),
  ("Belin duvardan ayrılması / Omuzların kulağa kalkması", "Lower back leaving the wall / Shoulders creeping up"),
  easier="scapular_retraction",
  note=("Kollarının duvara tam değmesi şart değil. Belin duvarda kalıyorsa doğru yerdesin.",
        "Your arms don't have to touch the wall. If your back stays on it, you're in the right place."))
E("seated_thoracic_rotation", "mobility", 1, "seated", "chair", "PF", "upper_back", "r8s",
  ("Oturarak gövde döndürme", "Seated thoracic rotation"),
  ("Sandalyede dik otur, kollarını göğsünde çaprazla. / Gövdeni yavaşça bir yana döndür, kalçan sabit. / Ortaya dön, diğer tarafa geç.",
   "Sit tall, arms crossed over your chest. / Slowly rotate your torso to one side, hips still. / Return and switch."),
  ("Dik otur, döndür", "Sit tall, rotate"),
  ("Sırtın ortasında açılma.", "Opening in the mid-back."),
  ("Kalçayı da döndürmek", "Turning the hips too"))
E("standing_trunk_rotation", "mobility", 1, "standing", "", "PF", "upper_back", "r8s",
  ("Ayakta gövde döndürme", "Standing trunk rotation"),
  ("Ayaklar kalça genişliğinde, kollar göğüs hizasında. / Gövdeni yavaşça bir yana döndür. / Ortaya dön, diğer tarafa geç.",
   "Feet hip-width, arms at chest height. / Slowly rotate your torso to one side. / Return and switch."),
  ("Kalça önde kalsın", "Hips stay forward"),
  ("Sırtta rahat dönüş.", "Easy rotation through the back."),
  ("Hızla savurmak", "Swinging fast"))
E("open_book", "mobility", 1, "floor", "mat", "PF", "upper_back,chest", "r8s",
  ("Yan yatışta gövde rotasyonu", "Open book"),
  ("Yan yat, dizler bükük, kollar önde birleşik. / Üstteki kolunu tavana doğru açıp arkaya döndür. / Gözünle eli takip et, yavaşça kapat.",
   "Lie on your side, knees bent, arms together in front. / Open the top arm toward the ceiling and behind you. / Follow with your eyes, close slowly."),
  ("Dizler birlikte kalsın", "Keep knees together"),
  ("Göğüste ve sırtın ortasında açılma.", "Opening in the chest and mid-back."),
  ("Dizlerin ayrılması", "Knees separating"), adapt={"noFloor": "seated_thoracic_rotation"})
E("cat_cow", "mobility", 1, "floor", "mat", "PF", "spine", "r10",
  ("Kedi-deve", "Cat-cow"),
  ("Dört ayak üstünde başla. / Nefes verirken sırtını yuvarla, başını içe al. / Nefes alırken göğsünü açıp hafifçe çukurlaştır.",
   "Start on all fours. / Exhale and round your back, tuck your head. / Inhale and open your chest, gently arching."),
  ("Hareketi nefesle eşle", "Move with your breath"),
  ("Omurga boyunca rahatlama.", "Ease along the spine."),
  ("Hızlı yapmak", "Rushing"), adapt={"noFloor": "seated_cat_cow", "kneeFriendly": "seated_cat_cow"},
  note=("Ağrısız açıklıkta, nefesin ritminde yap; amaç hareketin akması.",
        "Stay in a comfortable range, paced by your breath; the goal is flow."))
E("seated_cat_cow", "mobility", 1, "seated", "chair", "PF", "spine", "r10",
  ("Oturarak kedi-deve", "Seated cat-cow"),
  ("Sandalyede ellerin dizlerinde otur. / Nefes verirken sırtını yuvarla. / Nefes alırken göğsünü öne aç.",
   "Sit with hands on knees. / Exhale and round your back. / Inhale and open your chest forward."),
  ("Nefesle hareket et", "Move with the breath"),
  ("Sırtta rahatlama.", "Ease through the back."),
  ("Boynu zorlamak", "Straining the neck"))
E("thoracic_extension_chair", "mobility", 1, "seated", "chair", "P", "upper_back", "r8",
  ("Sandalyede üst sırt açma", "Chair thoracic extension"),
  ("Sırtı yüksek bir sandalyede otur, ellerin ensende. / Üst sırtını sandalyenin üstünden geriye doğru aç. / Yavaşça dön.",
   "Sit in a high-backed chair, hands behind your head. / Extend your upper back over the chair. / Return slowly."),
  ("Bel değil, üst sırt açılsın", "Open the upper back, not the low back"),
  ("Üst sırtta açılma.", "Opening in the upper back."),
  ("Beli kavislendirmek", "Arching the lower back"))
E("hip_circles", "mobility", 1, "standing", "", "FB", "hips", "r8s",
  ("Kalça çevirme", "Hip circles"),
  ("Bir ele duvardan destek al. / Dizini kaldırıp kalçandan geniş daireler çiz. / Yön değiştir, sonra diğer bacağa geç.",
   "Hold a wall for support. / Lift your knee and draw wide circles from the hip. / Reverse, then switch legs."),
  ("Gövde sabit", "Torso still"),
  ("Kalça ekleminde rahat hareket.", "Easy movement in the hip."),
  ("Gövdeyi sallamak", "Swaying the torso"))
E("pelvic_tilt", "mobility", 1, "floor", "mat", "P", "pelvis,lower_back", "r12",
  ("Pelvik tilt", "Pelvic tilt"),
  ("Sırt üstü yat, dizler bükük. / Belini hafifçe yere bastırarak kalçanı içe döndür. / Bırak ve tekrarla.",
   "Lie on your back, knees bent. / Gently press your lower back down, tilting the pelvis. / Release and repeat."),
  ("Küçük ve yavaş", "Small and slow"),
  ("Bel ve karında farkındalık.", "Awareness in low back and abs."),
  ("Kalçayı kaldırmak", "Lifting the hips"), adapt={"noFloor": "standing_pelvic_tilt"})
E("standing_pelvic_tilt", "mobility", 1, "wall", "wall", "P", "pelvis,lower_back", "r12",
  ("Duvarda pelvik tilt", "Wall pelvic tilt"),
  ("Sırtını duvara yasla, dizler hafif bükük. / Belini duvara doğru yaklaştır. / Bırak ve tekrarla.",
   "Lean your back on a wall, knees soft. / Flatten your lower back toward the wall. / Release and repeat."),
  ("Hareket pelvisten", "Move from the pelvis"),
  ("Bel ve karında farkındalık.", "Awareness in low back and abs."),
  ("Dizleri itmek", "Pushing with the knees"))
E("hip_hinge_drill", "mobility", 1, "standing", "", "PMB", "hips,hamstrings", "r10",
  ("Hip Hinge", "Hip hinge drill"),
  ("Ayaklar kalça genişliğinde, eller kalçada. / Sırtın düz, kalçanı geriye iterek öne eğil. / Kalçanı öne iterek doğrul.",
   "Feet hip-width, hands on hips. / Push hips back and tip forward with a flat back. / Drive hips forward to stand."),
  ("Kalça geriye, sırt düz", "Hips back, back flat"),
  ("Arka bacakta gerilme.", "Stretch in the hamstrings."),
  ("Belden eğilmek", "Bending from the lower back"), harder="dumbbell_rdl",
  note=("Bu, yerden bir şey alırken kullanacağın hareket kalıbıdır; yavaş öğren.",
        "This is the pattern you use to pick things up; learn it slowly."))
E("ankle_circles", "mobility", 1, "seated", "", "BF", "ankles", "t30s",
  ("Ayak bileği çevirme", "Ankle circles"),
  ("Otur ve bir ayağını yerden kaldır. / Ayak bileğinle geniş daireler çiz. / Yön değiştir, sonra diğer ayağa geç.",
   "Sit and lift one foot. / Draw wide circles with your ankle. / Reverse, then switch feet."),
  ("Geniş ve yavaş", "Wide and slow"),
  ("Ayak bileğinde rahat hareket.", "Easy movement in the ankle."),
  ("Bacağı sallamak", "Moving the whole leg"))
E("arm_circles", "mobility", 1, "standing", "", "PF", "shoulders", "t30",
  ("Kol çevirme", "Arm circles"),
  ("Kollarını yanlara aç. / Küçük dairelerle başla, giderek büyüt. / Yarı sürede yön değiştir.",
   "Raise arms out to the sides. / Start with small circles, then grow them. / Reverse halfway."),
  ("Omuzlar aşağıda", "Shoulders down"),
  ("Omuzlarda ısınma.", "Warmth in the shoulders."),
  ("Omuzları kaldırmak", "Shrugging"))
E("wrist_mobility", "mobility", 1, "seated", "", "F", "wrists,forearms", "t30",
  ("El bileği hareketleri", "Wrist mobility"),
  ("Kollarını önde uzat. / Bileklerini daireler çizerek çevir. / Ellerini açıp kapatarak bitir.",
   "Extend your arms in front. / Circle your wrists. / Finish by opening and closing your hands."),
  ("Yavaş ve rahat", "Slow and easy"),
  ("Bilek ve önkolda gevşeme.", "Release in wrists and forearms."),
  ("Zorlamak", "Forcing the range"))

# ───────────────────────── ESNEKLİK ─────────────────────────
E("doorway_chest_stretch", "flexibility", 1, "standing", "wall", "PF", "chest,shoulders", "t30s",
  ("Kapıda göğüs esnetme", "Doorway chest stretch"),
  ("Önkolunu kapı kasasına omuz hizasında yasla. / Bir adım öne gelerek göğsünü aç. / Süre bitince taraf değiştir.",
   "Rest your forearm on a door frame at shoulder height. / Step forward to open the chest. / Switch sides."),
  ("Omuz aşağıda, nefes derin", "Shoulder down, breathe deep"),
  ("Göğsün önünde gerilme.", "Stretch across the chest."),
  ("Beli öne itmek", "Pushing the lower back forward"))
E("upper_trap_stretch", "flexibility", 1, "seated", "", "PF", "neck,shoulders", "t30s",
  ("Boyun-omuz esnetme", "Upper trap stretch"),
  ("Dik otur, bir elinle sandalyenin kenarını tut. / Başını karşı tarafa eğ, diğer elinle hafifçe destekle. / Süre bitince taraf değiştir.",
   "Sit tall, hold the chair edge with one hand. / Tilt your head away, supporting gently with the other hand. / Switch sides."),
  ("Hafif, zorlamadan", "Gentle, no forcing"),
  ("Boyun ile omuz arasında gerilme.", "Stretch between neck and shoulder."),
  ("Başı çekmek", "Pulling on the head"))
E("hamstring_stretch", "flexibility", 1, "seated", "chair", "F", "hamstrings", "t30s",
  ("Arka uyluk esnetme", "Hamstring stretch"),
  ("Sandalyenin kenarına otur, bir bacağını öne uzat. / Sırtın düz, kalçadan öne eğil. / Süre bitince taraf değiştir.",
   "Sit on the chair edge, extend one leg. / Hinge forward from the hips, back flat. / Switch sides."),
  ("Sırt düz, kalçadan eğil", "Flat back, hinge at the hips"),
  ("Arka bacakta gerilme.", "Stretch in the back of the thigh."),
  ("Sırtı yuvarlamak", "Rounding the back"))
E("hip_flexor_stretch", "flexibility", 1, "floor", "mat", "FP", "hips", "t30s",
  ("Kalça önü esnetme", "Hip flexor stretch"),
  ("Bir dizini yere koy, diğer ayak önde. / Kalçanı sıkıp hafifçe öne kaydır. / Süre bitince taraf değiştir.",
   "Kneel on one knee, other foot forward. / Squeeze the glute and shift gently forward. / Switch sides."),
  ("Kalçayı sık, beli kavislendirme", "Squeeze glute, don't arch"),
  ("Arka bacağın kalça önünde gerilme.", "Stretch at the front of the back hip."),
  ("Belden öne düşmek", "Sinking into the lower back"),
  adapt={"noFloor": "standing_quad_stretch", "kneeFriendly": "standing_quad_stretch"})
E("figure_four_stretch", "flexibility", 1, "seated", "chair", "F", "hips,glutes", "t30s",
  ("Oturarak kalça esnetme", "Seated figure-four"),
  ("Sandalyede otur, bir ayak bileğini karşı dizinin üstüne koy. / Sırtın düz, hafifçe öne eğil. / Süre bitince taraf değiştir.",
   "Sit and cross one ankle over the opposite knee. / Lean forward slightly with a flat back. / Switch sides."),
  ("Sırt düz", "Flat back"),
  ("Kalçanın dış tarafında gerilme.", "Stretch on the outside of the hip."),
  ("Dizi aşağı bastırmak", "Pushing the knee down"))
E("childs_pose", "flexibility", 1, "floor", "mat", "F", "back,hips", "t45",
  ("Çocuk pozu", "Child's pose"),
  ("Dizlerinin üstüne otur. / Kollarını öne uzatıp alnını yere yaklaştır. / Sırtına doğru nefes al.",
   "Sit back on your heels. / Reach your arms forward, forehead toward the floor. / Breathe into your back."),
  ("Bırak ve nefes al", "Let go and breathe"),
  ("Sırt ve kalçada gevşeme.", "Release in back and hips."),
  ("Zorla aşağı itmek", "Forcing down"), adapt={"noFloor": "seated_forward_fold", "kneeFriendly": "seated_forward_fold"})
E("standing_quad_stretch", "flexibility", 1, "standing", "wall", "F", "quads,hips", "t30s",
  ("Ayakta ön uyluk esnetme", "Standing quad stretch"),
  ("Duvara tutun. / Bir ayak bileğini tutup topuğunu kalçana yaklaştır. / Dizler yan yana, süre bitince taraf değiştir.",
   "Hold a wall. / Hold one ankle and bring the heel toward your glute. / Knees together; switch sides."),
  ("Kalçayı hafif öne it", "Nudge hips forward"),
  ("Uyluğun önünde gerilme.", "Stretch at the front of the thigh."),
  ("Beli kavislendirmek", "Arching the lower back"))
E("calf_stretch", "flexibility", 1, "standing", "wall", "FB", "calves", "t30s",
  ("Baldır esnetme", "Calf stretch"),
  ("Ellerini duvara koy, bir ayak arkada. / Arka topuğu yerde tutarak öne yaslan. / Süre bitince taraf değiştir.",
   "Hands on a wall, one foot back. / Keep the back heel down and lean in. / Switch sides."),
  ("Topuk yerde", "Heel down"),
  ("Baldırda gerilme.", "Stretch in the calf."),
  ("Topuğu kaldırmak", "Lifting the heel"))
E("side_bend_stretch", "flexibility", 1, "standing", "", "F", "sides,back", "t20s",
  ("Ayakta yana eğilme", "Standing side bend"),
  ("Dik dur, bir kolunu başının üstüne uzat. / Karşı tarafa doğru yavaşça eğil. / Süre bitince taraf değiştir.",
   "Stand tall, reach one arm overhead. / Lean slowly to the opposite side. / Switch sides."),
  ("Uzun kal, nefes al", "Stay long, breathe"),
  ("Gövdenin yanında gerilme.", "Stretch along your side."),
  ("Öne çökmek", "Collapsing forward"))
E("seated_forward_fold", "flexibility", 1, "seated", "chair", "F", "back,hamstrings", "t30",
  ("Oturarak öne eğilme", "Seated forward fold"),
  ("Sandalyede ayaklar yerde otur. / Kalçadan öne eğil, kollarını bırak. / Rahat nefes al, yavaşça doğrul.",
   "Sit with feet flat. / Fold forward from the hips, let arms hang. / Breathe, then roll up slowly."),
  ("Bırak ve nefes al", "Let go and breathe"),
  ("Sırtta ve arka bacakta gevşeme.", "Release in back and hamstrings."),
  ("Hızla doğrulmak", "Standing up quickly"))

# ───────────────────────── DENGE ─────────────────────────
E("single_leg_stand", "balance", 1, "standing", "wall", "B", "ankles,hips", "t20s",
  ("Destekli tek ayak dengesi", "Supported single-leg stand"),
  ("Duvarın ya da sandalyenin yanında dur. / Bir ayağını hafifçe kaldır, gerekirse parmak ucuyla tutun. / Süre bitince taraf değiştir.",
   "Stand next to a wall or chair. / Lift one foot slightly, touching support if needed. / Switch sides."),
  ("Bakış sabit bir noktada", "Eyes on a fixed point"),
  ("Ayak bileğinde ve kalçada denge çalışması.", "Balance work in ankle and hip."),
  ("Desteğe tamamen yüklenmek", "Leaning fully on the support"), harder="single_leg_rdl",
  note=("Destek kullanmak hile değil, güvenli ilerlemenin parçası.",
        "Using support isn't cheating; it's part of progressing safely."))
E("tandem_stance", "balance", 1, "standing", "wall", "B", "ankles", "t20s",
  ("Tandem duruşu", "Tandem stance"),
  ("Duvarın yanında dur. / Bir ayağının topuğunu diğerinin parmak ucunun önüne koy. / Bekle, sonra ayakların yerini değiştir.",
   "Stand by a wall. / Place one heel directly in front of the other toes. / Hold, then switch feet."),
  ("Dik dur, yavaş nefes", "Stand tall, breathe slowly"),
  ("Ayak bileklerinde denge çalışması.", "Balance work at the ankles."),
  ("Aşağı bakmak", "Looking down"), harder="heel_toe_walk")
E("heel_toe_walk", "balance", 1, "standing", "wall", "B", "ankles,hips", "r10",
  ("Topuk-burun yürüyüşü", "Heel-to-toe walk"),
  ("Bir duvar boyunca yürü. / Her adımda topuğu diğer ayağın burnunun önüne koy. / On adım at, dön ve tekrarla.",
   "Walk along a wall. / Place each heel right in front of the other toes. / Take ten steps, turn and repeat."),
  ("Bakış ileride", "Eyes ahead"),
  ("Dengede ve ayak bileğinde çalışma.", "Balance and ankle work."),
  ("Aceleyle yürümek", "Rushing the steps"), easier="tandem_stance")
E("single_leg_rdl", "balance", 2, "standing", "", "BM", "hamstrings,glutes", "r6s",
  ("Single-Leg Romanian Deadlift", "Single-leg hinge"),
  ("Tek ayak üstünde dur, gerekirse duvara dokun. / Kalçandan öne eğilirken diğer bacağını geriye uzat. / Kalçanı sıkarak doğrul.",
   "Stand on one leg, touch a wall if needed. / Hinge forward as the other leg reaches back. / Squeeze the glute to stand."),
  ("Kalçalar yere paralel", "Hips square to the floor"),
  ("Arka bacakta ve kalçada denge çalışması.", "Balance work in hamstring and glute."),
  ("Sırtı yuvarlamak", "Rounding the back"), easier="single_leg_stand")
E("clock_reach", "balance", 2, "standing", "wall", "B", "hips,ankles", "r4s",
  ("Saat yönlerine uzanma", "Clock reach"),
  ("Tek ayak üstünde, gerekirse destekle dur. / Diğer ayağınla öne, yana ve arkaya dokun. / Set bitince taraf değiştir.",
   "Stand on one leg, with support if needed. / Tap the other foot forward, to the side and back. / Switch sides."),
  ("Duran bacak hafif bükük", "Standing knee soft"),
  ("Kalça ve ayak bileğinde denge çalışması.", "Balance work in hip and ankle."),
  ("Gövdeyi eğmek", "Leaning the torso"), easier="single_leg_stand")

# ───────────────────────── FONKSİYONEL ─────────────────────────
E("sit_to_stand", "functional", 1, "standing", "chair", "BM", "legs,glutes", "r10",
  ("Sandalyeden kalkma", "Sit to stand"),
  ("Sandalyenin önüne otur, ayaklar kalça genişliğinde. / Hafif öne eğil ve ellerini kullanmadan kalk. / Kontrollü şekilde geri otur.",
   "Sit near the front of a chair, feet hip-width. / Lean slightly forward and stand without using your hands. / Sit back down with control."),
  ("Burun dizlerin üstüne, sonra kalk", "Nose over toes, then rise"),
  ("Bacaklarda ve kalçada çalışma.", "Work in legs and glutes."),
  ("Sandalyeye çökmek", "Dropping into the chair"), harder="box_squat",
  note=("Günlük hayatta en çok kullandığın güç hareketlerinden biri. Gerekirse önce ellerinle destekle.",
        "One of the strength moves you use most in daily life. Use your hands at first if you need to."),
  camera={"status": "beta", "view": "side", "analyzer": "sit_to_stand", "platforms": ["android", "ios"]})
E("seated_march", "functional", 1, "seated", "chair", "CB", "hips,core", "t30",
  ("Oturarak yürüyüş", "Seated march"),
  ("Sandalyede dik otur. / Dizlerini sırayla yukarı kaldır. / Kollarını da yürür gibi salla.",
   "Sit tall. / Lift your knees in turn. / Swing your arms as if walking."),
  ("Dik otur", "Sit tall"),
  ("Kalça önünde ve karında çalışma.", "Work in hip flexors and core."),
  ("Arkaya yaslanmak", "Leaning back"), harder="march_in_place")
E("floor_to_stand", "functional", 2, "floor", "mat", "BM", "full_body", "r3",
  ("Yerden kalkma", "Floor to stand"),
  ("Yerde otur. / Dizlerinin üstüne, sonra tek dize gel. / Bir ayağını öne koyup kalk; kontrollü şekilde geri in.",
   "Sit on the floor. / Come onto your knees, then one knee. / Step a foot forward and stand; return with control."),
  ("Acele etme", "Take your time"),
  ("Tüm vücutta koordinasyon.", "Whole-body coordination."),
  ("Elleri kullanmaktan çekinmek", "Refusing to use your hands"), easier="sit_to_stand", avoid="kneeFriendly")
E("pick_up_hinge", "functional", 1, "standing", "", "PB", "hips,back", "r8",
  ("Yerden nesne alma", "Pick-up hinge"),
  ("Önüne hafif bir nesne koy. / Kalçanı geriye iterek ve dizlerini bükerek eğil. / Nesneyi al, sırtın düz kalarak doğrul.",
   "Place a light object in front of you. / Push hips back and bend knees to lower. / Pick it up and stand with a flat back."),
  ("Kalçadan eğil, sırt düz", "Hinge from the hips, flat back"),
  ("Kalçada ve arka bacakta çalışma.", "Work in hips and hamstrings."),
  ("Belden yuvarlanmak", "Rounding from the lower back"), easier="hip_hinge_drill")
E("farmer_carry_march", "functional", 2, "standing", "dumbbell", "MB", "grip,core,shoulders", "t30",
  ("Farmer's March", "Farmer carry march"),
  ("İki elinde birer dambılla dik dur. / Omuzların aşağıda, yerinde yavaşça yürü. / Gövdeni sabit tut.",
   "Stand tall with a dumbbell in each hand. / Shoulders down, march slowly in place. / Keep your torso steady."),
  ("Uzun dur", "Stand tall"),
  ("Kavrama, omuz ve karında çalışma.", "Work in grip, shoulders and core."),
  ("Yana yatmak", "Leaning to one side"))

# ───────────────────────── NEFES ─────────────────────────
E("diaphragmatic_breathing", "breathing", 1, "seated", "", "PF", "breath", "t60",
  ("Diyafram nefesi", "Diaphragmatic breathing"),
  ("Rahat otur, bir elin göğsünde, bir elin karnında. / Burnundan nefes alırken karnının yükseldiğini hisset. / Ağzından yavaşça ver.",
   "Sit comfortably, one hand on chest, one on belly. / Breathe in through the nose, feel the belly rise. / Breathe out slowly through the mouth."),
  ("Karına nefes", "Breathe into the belly"),
  ("Karnında yükselme, omuzlarda gevşeme.", "Belly rising, shoulders softening."),
  ("Omuzları kaldırmak", "Lifting the shoulders"),
  note=("Göğüsteki el az, karındaki el çok hareket etsin.",
        "Let the belly hand move more than the chest hand."))
E("box_breathing", "breathing", 1, "seated", "", "F", "breath", "t60",
  ("Kutu nefesi", "Box breathing"),
  ("Dört saniye nefes al. / Dört saniye tut. / Dört saniye ver, dört saniye bekle.",
   "Breathe in for four. / Hold for four. / Breathe out for four, hold for four."),
  ("Dört, dört, dört, dört", "Four, four, four, four"),
  ("Odak ve sakinlik.", "Focus and calm."),
  ("Nefesi zorlamak", "Straining the breath"),
  note=("Nefes tutmak rahatsız ederse tutmaları kısalt ya da atla; yalnızca eşit sürede al ve ver.",
        "If holding your breath feels uncomfortable, shorten or skip the holds; simply breathe in and out evenly."))
E("extended_exhale", "breathing", 1, "seated", "", "F", "breath", "t60",
  ("Uzun nefes verme", "Extended exhale"),
  ("Dört saniye nefes al. / Altı saniyede yavaşça ver. / Ritmi koruyarak devam et.",
   "Breathe in for four. / Breathe out slowly for six. / Keep the rhythm."),
  ("Verişi uzat", "Lengthen the exhale"),
  ("Bedende yavaşlama ve gevşeme.", "Slowing down and softening."),
  ("Nefesi tutmak", "Holding the breath"))


# ═════════════════════════ PROGRAMLAR ═════════════════════════
PR = []


def S(id, tr, en, main, warm=None, cool=None):
    s = {"id": id, "name": {"tr": tr, "en": en}, "main": main}
    if warm: s["warmup"] = warm
    if cool: s["cooldown"] = cool
    return s


def P(id, goals, lvl, weeks, per, minutes, name, tagline, desc, forwhom, sessions,
      sets=2, rest=20, factors=None, premium=False, free=0, single=False, featured=False):
    PR.append({
        "id": id, "kind": "single" if single else "plan", "goals": [G[c] for c in goals], "level": lvl,
        "weeks": weeks, "perWeek": per, "minutes": minutes, "sets": sets, "rest": rest,
        "weekFactors": factors or ([1.0, 1.1, 1.2, 1.25, 1.3, 1.35][:weeks] if weeks else [1.0]),
        "premium": premium, "freeWeeks": free, "featured": featured,
        "name": {"tr": name[0], "en": name[1]}, "tagline": {"tr": tagline[0], "en": tagline[1]},
        "description": {"tr": desc[0], "en": desc[1]}, "forWhom": {"tr": forwhom[0], "en": forwhom[1]},
        "sessions": sessions,
    })


WARM_LIGHT = ["march_in_place", "arm_circles"]
WARM_MOB = ["shoulder_roll", "standing_trunk_rotation"]
COOL_BREATH = ["side_bend_stretch", "extended_exhale"]

# Kilo verme
P("active_start", "WC", 1, 4, 3, 15, ("Aktif Başlangıç", "Active Start"),
  ("Kilo verme hedefini destekleyen, zıplamasız ilk 4 hafta", "A no-jump first 4 weeks that supports weight-loss goals"),
  ("Düşük etkili kardiyo ve temel kuvvet hareketleriyle düzenli hareket alışkanlığı kurar. Her hafta biraz daha uzun çalışırsın.",
   "Builds a regular movement habit with low-impact cardio and basic strength. Each week you work a little longer."),
  ("Yeni başlayanlar, uzun ara verenler", "Beginners and people returning after a break"),
  [S("a", "Isın ve yürü", "Warm up and move", ["step_jack", "box_squat", "standing_knee_drive", "wall_push_up", "skater_step", "standing_side_crunch"], WARM_LIGHT, ["calf_stretch", "diaphragmatic_breathing"]),
   S("b", "Bacak ve nabız", "Legs and pulse", ["march_in_place", "sumo_squat", "incline_mountain_climber", "standing_hip_extension", "shadow_boxing", "incline_plank"], WARM_LIGHT, ["standing_quad_stretch", "extended_exhale"])],
  sets=2, rest=25, premium=True, free=2, featured=True)
P("tempo_up", "WC", 2, 4, 3, 20, ("Tempo Yükselt", "Turn Up the Tempo"),
  ("Aralıklı tempoyla kondisyonunu ve enerji harcamanı artır", "Raise conditioning and energy use with intervals"),
  ("Kısa yoğun bölümler ve aktif dinlenmelerle ilerleyen bir aralıklı antrenman planı.",
   "An interval plan built on short hard efforts and active recovery."),
  ("Düzenli hareket edenler", "People who already move regularly"),
  [S("a", "Aralık A", "Interval A", ["jumping_jack", "squat", "mountain_climber", "reverse_lunge", "high_knees", "shoulder_tap"], ["march_in_place", "hip_circles"], COOL_BREATH),
   S("b", "Aralık B", "Interval B", ["skater_jump", "push_up", "jump_squat", "bicycle_crunch", "fast_feet", "plank"], ["step_jack", "arm_circles"], COOL_BREATH)],
  sets=3, rest=20, premium=True)
P("quiet_cardio", "WC", 1, 3, 4, 12, ("Sessiz Kardiyo", "Quiet Cardio"),
  ("Apartman dostu: zıplama yok, ses yok", "Apartment-friendly: no jumps, no noise"),
  ("Komşunu rahatsız etmeden nabzını yükselten, tamamen zıplamasız seanslar.",
   "Sessions that raise your heart rate without a single jump."),
  ("Evde sessiz çalışmak isteyenler", "Anyone training quietly at home"),
  [S("a", "Sessiz akış", "Quiet flow", ["march_in_place", "step_jack", "standing_knee_drive", "skater_step", "shadow_boxing", "standing_side_crunch"], ["arm_circles"], ["extended_exhale"])],
  sets=2, rest=15, premium=True)
# Kas geliştirme
P("strength_start", "M", 1, 4, 3, 15, ("Güçlenmeye Başla", "Start Getting Stronger"),
  ("Vücut ağırlığıyla temel güç", "Foundational bodyweight strength"),
  ("İtme, çekme, squat ve hip hinge gibi temel hareket kalıplarını öğretir. 3. haftadan itibaren tekrarlar artar.",
   "Teaches the basic patterns: push, pull, squat and hip hinge. Reps increase from week 3."),
  ("Kuvvet çalışmasına yeni başlayanlar", "People new to strength training"),
  [S("a", "Tüm vücut A", "Full body A", ["box_squat", "incline_push_up", "glute_bridge", "scapular_retraction", "incline_plank"], WARM_MOB, ["doorway_chest_stretch"]),
   S("b", "Tüm vücut B", "Full body B", ["split_squat", "wall_push_up", "hip_hinge_drill", "dead_bug", "calf_raise"], WARM_MOB, ["hamstring_stretch"])],
  sets=2, rest=40, premium=True, free=2, featured=True)
P("bodyweight_strength", "M", 2, 6, 3, 25, ("Vücut Ağırlığıyla Güç", "Bodyweight Strength"),
  ("Ekipmansız, 6 haftalık güç planı", "A 6-week strength plan, no equipment"),
  ("Şınav, lunge ve core varyasyonlarından oluşan, haftadan haftaya zorlaşan bir plan.",
   "Push-up, lunge and core variations with weekly progression."),
  ("Temel hareketleri bilenler", "People who know the basics"),
  [S("a", "İtme ve bacak", "Push and legs", ["squat", "push_up", "reverse_lunge", "chair_dip", "side_plank"], ["arm_circles", "hip_circles"], ["doorway_chest_stretch", "standing_quad_stretch"]),
   S("b", "Kalça ve core", "Hips and core", ["single_leg_glute_bridge", "push_up", "side_lunge", "shoulder_tap", "superman"], ["arm_circles", "hip_circles"], ["figure_four_stretch", "childs_pose"]),
   S("c", "Güç ve denge", "Power and balance", ["tempo_squat", "push_up", "single_leg_rdl", "plank", "bicycle_crunch"], ["arm_circles", "hip_circles"], ["hamstring_stretch", "box_breathing"])],
  sets=3, rest=45, premium=True)
P("dumbbell_strength", "M", 2, 6, 3, 25, ("Dambılla Güç", "Dumbbell Strength"),
  ("Bir çift dambılla tüm vücut", "Full body with one pair of dumbbells"),
  ("Goblet squat, Romanian deadlift, çekiş ve pres hareketleriyle dengeli bir kuvvet planı.",
   "A balanced strength plan with goblet squats, Romanian deadlifts, rows and presses."),
  ("Evinde dambılı olanlar", "People with dumbbells at home"),
  [S("a", "Alt ve itme", "Lower and push", ["goblet_squat", "dumbbell_floor_press", "dumbbell_reverse_lunge", "dumbbell_shoulder_press", "pallof_press"], WARM_MOB, ["standing_quad_stretch"]),
   S("b", "Hip hinge ve çekme", "Hip hinge and pull", ["dumbbell_rdl", "dumbbell_row", "dumbbell_split_squat", "dumbbell_reverse_fly", "dumbbell_suitcase_carry"], WARM_MOB, ["hamstring_stretch"]),
   S("c", "Kollar, omuz ve gövde", "Arms, shoulders and core", ["dumbbell_sumo_squat", "dumbbell_lateral_raise", "dumbbell_biceps_curl", "dumbbell_lying_triceps_extension", "dumbbell_glute_bridge", "dead_bug"], WARM_MOB, ["doorway_chest_stretch"])],
  sets=3, rest=50, premium=True)
P("barbell_basics", "M", 3, 6, 3, 30, ("Halterle Temel Güç", "Barbell Basics"),
  ("Sehpasız, evde halterle tüm vücut", "Full body with a barbell at home, no rack"),
  ("Deadlift, çekiş, köprü ve şınavla; yükü kademeli artıran bir kuvvet planı. Bar hep yerden alınır.",
   "Deadlifts, rows, bridges and push-ups in a plan that builds load gradually. The bar always starts on the floor."),
  ("Evinde halteri olan ve temel hareketleri bilenler", "People with a barbell at home who know the basic lifts"),
  [S("a", "Deadlift ve pres", "Deadlift and press", ["barbell_deadlift", "push_up", "split_squat", "barbell_curl", "plank"], WARM_MOB + ["hip_hinge_drill"], ["hamstring_stretch"]),
   S("b", "Hip hinge ve çekiş", "Hip hinge and row", ["barbell_rdl", "barbell_row", "reverse_lunge", "push_up", "side_plank"], WARM_MOB + ["hip_hinge_drill"], ["childs_pose"]),
   S("c", "Kalça ve üst vücut", "Glutes and upper body", ["barbell_glute_bridge", "decline_push_up", "barbell_row", "squat", "dead_bug"], WARM_MOB, ["figure_four_stretch"])],
  sets=3, rest=60, premium=True)
P("lower_body", "MB", 2, 4, 2, 20, ("Alt Vücut Gücü", "Lower Body Strength"),
  ("Bacaklar ve kalça için odaklı plan", "A focused plan for legs and glutes"),
  ("Squat, lunge ve köprü varyasyonlarıyla alt vücut kuvveti ve dengesi.",
   "Lower-body strength and balance with squat, lunge and bridge variations."),
  ("Bacak gücünü artırmak isteyenler", "Anyone building leg strength"),
  [S("a", "Bacak günü", "Leg day", ["squat", "reverse_lunge", "single_leg_glute_bridge", "side_lunge", "calf_raise", "wall_sit"], ["march_in_place", "hip_circles"], ["standing_quad_stretch", "figure_four_stretch"])],
  sets=3, rest=40, premium=True)
P("upper_posture", "MP", 2, 4, 3, 18, ("Üst Vücut ve Duruş", "Upper Body and Posture"),
  ("Güçlü sırt, açık omuzlar", "Strong back, open shoulders"),
  ("İtme ve çekme dengesini kurarak üst vücut gücü ve duruş farkındalığı kazandırır.",
   "Builds upper-body strength and posture awareness with balanced pushing and pulling."),
  ("Masa başında çalışan ve güçlenmek isteyenler", "Desk workers who want to get stronger"),
  [S("a", "Çek ve it", "Pull and push", ["band_row", "incline_push_up", "band_pull_apart", "ytw_raise", "dead_bug"], ["shoulder_roll", "arm_circles"], ["doorway_chest_stretch", "upper_trap_stretch"])],
  sets=3, rest=35, premium=True)
# Duruş
P("upright_easy", "P", 1, 4, 3, 10, ("Dik ve Rahat", "Upright and Easy"),
  ("Masa başı günler için boyun, omuz ve sırt", "Neck, shoulders and back for desk days"),
  ("Boyun, omuz ve üst sırt hareketliliği ile duruş farkındalığı. İsteyenler için nefesle açılış ve kapanış.",
   "Neck, shoulder and upper-back mobility with posture awareness, plus optional breath to open and close."),
  ("Günün çoğunu oturarak geçirenler", "People who sit most of the day"),
  [S("a", "Omuz ve üst sırt açılımı", "Shoulder and upper-back opener", ["wall_angel", "scapular_retraction", "doorway_chest_stretch", "standing_trunk_rotation"], ["diaphragmatic_breathing", "shoulder_roll"], ["neck_side_bend", "box_breathing"]),
   S("b", "Boyun ve sırt hareketliliği", "Neck and back mobility", ["chin_tuck", "seated_thoracic_rotation", "cat_cow", "band_pull_apart"], ["shoulder_roll"], ["upper_trap_stretch", "extended_exhale"]),
   S("c", "Kalça ve sırt dengesi", "Hips and back balance", ["hip_hinge_drill", "bird_dog", "glute_bridge", "open_book"], ["hip_circles"], ["hip_flexor_stretch"])],
  sets=2, rest=15, featured=True)
P("back_scapula", "PM", 2, 4, 3, 15, ("Sırt ve Kürek Kemiği", "Back and Shoulder Blades"),
  ("Üst sırt gücü ve kontrolü", "Upper-back strength and control"),
  ("Kürek kemiği kontrolü ve üst sırt kuvvetiyle dik duruşu destekler.",
   "Supports upright posture with shoulder-blade control and upper-back strength."),
  ("Duruşuna güç katmak isteyenler", "Anyone adding strength to their posture"),
  [S("a", "Sırt kuvveti", "Back strength", ["ytw_raise", "band_row", "superman", "wall_angel", "bird_dog"], ["shoulder_roll", "arm_circles"], ["childs_pose", "doorway_chest_stretch"])],
  sets=3, rest=25, premium=True)
P("core_pelvis", "PM", 1, 4, 3, 15, ("Core ve Pelvis Kontrolü", "Core and Pelvis Control"),
  ("Merkezini fark et ve güçlendir", "Find and strengthen your center"),
  ("Pelvis kontrolü, core ve kalça kuvveti için temel bir plan.",
   "A foundational plan for pelvic control, core and hip strength."),
  ("Core'unu sağlamlaştırmak isteyenler", "Anyone building a solid core"),
  [S("a", "Merkez", "Center", ["pelvic_tilt", "dead_bug", "bird_dog", "glute_bridge", "side_plank", "hip_hinge_drill"], ["cat_cow"], ["childs_pose", "diaphragmatic_breathing"])],
  sets=2, rest=20, premium=True)
# Esneklik
P("flexible_mobile", "F", 1, 3, 5, 8, ("Esnek ve Hareketli", "Flexible and Mobile"),
  ("Her gün 8 dakika tüm vücut", "Eight minutes a day, whole body"),
  ("Kalça, arka bacak, göğüs ve omurga için kısa günlük esneme ve mobilite seansları.",
   "Short daily stretching and mobility for hips, hamstrings, chest and spine."),
  ("Herkes", "Everyone"),
  [S("a", "Alt vücut", "Lower body", ["hip_circles", "hamstring_stretch", "hip_flexor_stretch", "figure_four_stretch", "calf_stretch"], None, ["extended_exhale"]),
   S("b", "Üst vücut", "Upper body", ["arm_circles", "doorway_chest_stretch", "open_book", "upper_trap_stretch", "side_bend_stretch"], None, ["box_breathing"])],
  sets=1, rest=5, premium=True)
P("hip_opener", "F", 1, 0, 1, 10, ("Kalça Açılımı", "Hip Opener"),
  ("Uzun oturmanın ardından", "After long hours of sitting"),
  ("Kalça önü, dış kalça ve arka bacak için tek seanslık açılım.",
   "A single session for hip flexors, outer hips and hamstrings."),
  ("Herkes", "Everyone"),
  [S("a", "Kalça açılımı", "Hip opener", ["hip_circles", "hip_flexor_stretch", "figure_four_stretch", "hamstring_stretch", "childs_pose"], None, ["extended_exhale"])],
  sets=1, rest=5, single=True, premium=True)
P("evening_unwind", "F", 1, 0, 1, 8, ("Akşam Gevşemesi", "Evening Unwind"),
  ("Yumuşak esneme ve nefes", "Gentle stretching and breath"),
  ("Günü bitirmek için yavaş esneme ve uzun nefes verme.",
   "Slow stretching and long exhales to close the day."),
  ("Herkes", "Everyone"),
  [S("a", "Gevşeme", "Unwind", ["seated_cat_cow", "upper_trap_stretch", "seated_forward_fold", "figure_four_stretch"], ["diaphragmatic_breathing"], ["extended_exhale"])],
  sets=1, rest=5, single=True)
# Kondisyon
P("conditioning_base", "CW", 1, 4, 3, 15, ("Kondisyon Temeli", "Conditioning Base"),
  ("Düşük etkiyle dayanıklılık", "Endurance with low impact"),
  ("Nefesini zorlamadan dayanıklılığını artıran, kademeli uzayan seanslar.",
   "Gradually longer sessions that build endurance without overwhelming you."),
  ("Yeni başlayanlar ve 50+", "Beginners and 50+"),
  [S("a", "Dayanıklılık", "Endurance", ["march_in_place", "step_jack", "box_squat", "skater_step", "seated_march", "standing_knee_drive"], ["arm_circles"], ["calf_stretch", "extended_exhale"])],
  sets=2, rest=20, premium=True)
P("conditioning_two", "C", 2, 4, 3, 20, ("Kondisyon 2", "Conditioning 2"),
  ("Daha uzun, daha tempolu", "Longer and faster"),
  ("Kondisyon temelinin üstüne kurulan, tempolu ve tüm vücudu çalıştıran plan.",
   "A faster, full-body plan built on the conditioning base."),
  ("Düzenli hareket edenler", "People who move regularly"),
  [S("a", "Tempo", "Tempo", ["high_knees", "squat", "mountain_climber", "reverse_lunge", "jumping_jack", "plank"], ["march_in_place", "hip_circles"], COOL_BREATH)],
  sets=3, rest=20, premium=True)
# Denge
P("balance_daily", "BM", 1, 4, 3, 10, ("Denge ve Günlük Güç", "Balance and Everyday Strength"),
  ("Sandalye destekli, güvenli başlangıç", "Chair-supported, safe start"),
  ("Sandalyeden kalkma, destekli denge ve günlük hareket kalıplarıyla kendine güvenle hareket et.",
   "Move with confidence through sit-to-stand, supported balance and everyday movement patterns."),
  ("Güvenli başlamak isteyenler, 50+", "People who want a safe start, 50+"),
  [S("a", "Kalk ve dengede kal", "Rise and balance", ["sit_to_stand", "single_leg_stand", "calf_raise", "seated_march", "tandem_stance"], ["ankle_circles"], ["seated_forward_fold", "diaphragmatic_breathing"]),
   S("b", "Uzan ve taşı", "Reach and carry", ["box_squat", "pick_up_hinge", "wall_push_up", "single_leg_stand", "heel_toe_walk"], ["ankle_circles"], ["calf_stretch", "extended_exhale"])],
  sets=2, rest=30, premium=True, free=2, featured=True)
P("steady_steps", "B", 2, 4, 3, 12, ("Sağlam Adımlar", "Steady Steps"),
  ("Dengeyi bir adım öteye taşı", "Take balance a step further"),
  ("Tek bacak çalışmaları ve dinamik denge hareketleriyle ilerleyen plan.",
   "A progressive plan with single-leg work and dynamic balance."),
  ("Temel dengesi iyi olanlar", "People with good basic balance"),
  [S("a", "Dinamik denge", "Dynamic balance", ["single_leg_rdl", "clock_reach", "heel_toe_walk", "split_squat", "side_plank"], ["hip_circles", "ankle_circles"], ["calf_stretch", "box_breathing"])],
  sets=2, rest=30, premium=True)
# Kısa seanslar
P("morning_opener", "PF", 1, 0, 1, 5, ("Sabah Açılışı", "Morning Opener"),
  ("Güne hareket ve nefesle başla", "Start the day with movement and breath"),
  ("Omurgayı uyandıran, nefesle başlayan beş dakikalık seans.",
   "Five minutes that wake up the spine, starting with the breath."),
  ("Herkes", "Everyone"),
  [S("a", "Sabah", "Morning", ["seated_cat_cow", "standing_trunk_rotation", "arm_circles", "hip_circles"], ["diaphragmatic_breathing"])],
  sets=1, rest=5, single=True)
P("desk_break", "P", 1, 0, 1, 4, ("Masa Başı Molası", "Desk Break"),
  ("Sandalyeden kalkmadan 4 dakika", "Four minutes without leaving your chair"),
  ("Boyun, omuz ve sırt için oturarak yapılan hareketler.",
   "Seated exercises for neck, shoulders and back."),
  ("Masa başında çalışanlar", "Desk workers"),
  [S("a", "Mola", "Break", ["chin_tuck", "shoulder_roll", "seated_thoracic_rotation", "upper_trap_stretch", "wrist_mobility"])],
  sets=1, rest=5, single=True)
P("neck_shoulder_break", "P", 1, 0, 1, 3, ("Boyun ve Omuz Molası", "Neck and Shoulder Break"),
  ("Üç dakikalık hızlı rahatlama", "A quick three-minute reset"),
  ("Boyun ve omuzlar için kısa hareketlilik molası.",
   "A short mobility break for the neck and shoulders."),
  ("Herkes", "Everyone"),
  [S("a", "Boyun ve omuz", "Neck and shoulders", ["neck_side_bend", "chin_tuck", "shoulder_roll", "scapular_retraction"])],
  sets=1, rest=5, single=True)
P("low_back_hips_break", "PF", 1, 0, 1, 4, ("Bel ve Kalça Molası", "Low Back and Hips Break"),
  ("Ayakta, dört dakika", "Standing, four minutes"),
  ("Uzun oturmanın ardından kalça ve bel çevresini hareketlendir.",
   "Get your hips and lower back moving after a long sit."),
  ("Herkes", "Everyone"),
  [S("a", "Bel ve kalça", "Low back and hips", ["hip_circles", "standing_pelvic_tilt", "hip_hinge_drill", "standing_quad_stretch"])],
  sets=1, rest=5, single=True)
P("breath_break", "F", 1, 0, 1, 3, ("Nefes Molası", "Breath Break"),
  ("Üç dakika, sadece nefes", "Three minutes, just breath"),
  ("Diyafram nefesi ve uzun nefes verme ile kısa bir sakinleşme molası.",
   "A short calming break with belly breathing and long exhales."),
  ("Herkes", "Everyone"),
  [S("a", "Nefes", "Breath", ["diaphragmatic_breathing", "box_breathing", "extended_exhale"])],
  sets=1, rest=5, single=True)


# ─────────── EKİPMANSIZ ÇEKME (Hedef Yolculuğu, 2026-12-07) ───────────
E("towel_pull_apart", "strength", 1, "standing", "", "PM", "upper_back,shoulders", "r8",
  ("Havluyla izometrik çekiş", "Towel pull-apart (isometric)"),
  ("Bir havluyu iki ucundan, kollar önde ve göğüs hizasında gergin tut. / Havluyu yırtmak ister gibi yanlara doğru çek, kürek kemiklerini birbirine yaklaştır. / 5 saniye tut, gevşe.",
   "Hold a towel taut by both ends, arms in front at chest height. / Pull outward as if to tear it, drawing your shoulder blades together. / Hold 5 seconds, relax."),
  ("Omuzlar kulaklardan uzak", "Shoulders away from ears"),
  ("Kürek kemiklerinin arasında ve omuzların arkasında çalışma.", "Work between the shoulder blades and at the back of the shoulders."),
  ("Omuzları kulaklara çekmek / Nefesi tutmak", "Shrugging the shoulders / Holding the breath"),
  tempo=6, harder="seated_towel_row",
  note=("Çekme kalıbı için ekipmansız başlangıç; izometrik kasılma eklemi yormadan kürek kemiği kaslarını çalıştırır.",
        "An equipment-free starting point for pulling; the isometric hold works the shoulder-blade muscles without loading the joints."))
E("prone_elbow_row", "strength", 1, "floor", "mat", "PM", "upper_back,shoulders", "r10",
  ("Yüzüstü dirsek çekişi", "Prone elbow row"),
  ("Yüzüstü yat, alnını bir havlunun üstüne koy; dirsekler bükük, eller omuz hizasında yerde. / Dirseklerini yerden kaldırıp geriye, kaburgalarına doğru çek. / Bir saniye tut, yavaşça indir.",
   "Lie face down, forehead on a folded towel; elbows bent, hands on the floor by your shoulders. / Lift your elbows and draw them back toward your ribs. / Hold a second, lower slowly."),
  ("Boyun uzun, bakış yerde", "Long neck, eyes down"),
  ("Sırtın üst kısmında ve kürek kemiklerinde çalışma.", "Work in the upper back and shoulder blades."),
  ("Başı kaldırmak / Beli kavislendirmek", "Lifting the head / Arching the lower back"),
  easier="towel_pull_apart", harder="ytw_raise", adapt={"noFloor": "towel_pull_apart"})
E("seated_towel_row", "strength", 2, "floor", "mat", "PM", "upper_back,arms", "r6",
  ("Oturarak havlu çekişi", "Seated towel row"),
  ("Yerde bacaklar önde otur, havluyu ayak tabanlarının etrafından geçir. / Havlunun uçlarını tut, dirseklerini geriye çekerken ayaklarınla havluya karşı it. / 5 saniye kuvvetle tut, gevşe.",
   "Sit on the floor, legs forward, loop a towel around the soles of your feet. / Hold the ends and pull your elbows back while your feet push against the towel. / Hold hard for 5 seconds, relax."),
  ("Göğüs açık, sırt dik", "Chest open, back tall"),
  ("Sırtında, kürek kemiklerinde ve kollarının arkasında çalışma.", "Work in your back, shoulder blades and the back of your arms."),
  ("Sırtı yuvarlamak / Omuzları kaldırmak", "Rounding the back / Shrugging"),
  tempo=6, easier="towel_pull_apart", adapt={"noFloor": "towel_pull_apart"})


E("wall_plank", "strength", 1, "wall", "wall", "PMB", "core,shoulders", "t20",
  ("Duvarda Plank", "Wall plank"),
  ("Duvara bir adım uzakta dur, önkollarını omuz hizasında duvara yasla. / Ayaklarını biraz geri al; vücudun başından topuğuna düz bir çizgi olsun. / Karnını hafifçe içe çek, bu pozisyonda nefes alarak bekle.",
   "Stand a step from a wall and rest your forearms on it at shoulder height. / Walk your feet back a little so your body forms a straight line from head to heels. / Draw your belly in gently and hold, breathing steadily."),
  ("Kalça düz çizgide", "Hips in line"),
  ("Karın kaslarında ve omuzlarda hafif çalışma.", "Gentle work in your abs and shoulders."),
  ("Kalçayı geriye çıkarmak / Beli çökertmek", "Sticking the hips back / Letting the lower back sag"),
  harder="incline_plank",
  note=("Yere inmeden core dayanıklılığına başlangıç; plank serisinin ilk basamağı.",
        "A floor-free start to core endurance; the first step of the plank series."))
E("standing_bird_dog", "strength", 1, "standing", "", "PB", "core,glutes,shoulders", "r6s",
  ("Destekli Standing Bird Dog", "Standing bird dog"),
  ("Dik dur, gerekirse bir elinle duvara ya da sandalyeye tutun. / Bir kolunu öne, karşı bacağını geriye uzat; gövden kıpırdamasın. / İki saniye tut, başlangıca dön, tarafları değiştir.",
   "Stand tall, holding a wall or chair with one hand if needed. / Reach one arm forward and the opposite leg back without moving your trunk. / Hold two seconds, return, switch sides."),
  ("Gövde sabit, kalça düz", "Trunk still, hips level"),
  ("Karında, sırtında ve kalçanda çalışma; dengede kalma.", "Work in your core, back and glutes while you stay balanced."),
  ("Beli kavislendirmek / Kalçayı yana döndürmek", "Arching the lower back / Rotating the hips"),
  harder="bird_dog", tempo=4)


# ───────────────────────── DAMBIL (ek) ─────────────────────────
# Ağırlık seçimi: son 2 tekrar zorlasın ama form bozulmasın. Kg yazmıyoruz; herkes kendi dambılını seçer.
E("dumbbell_floor_press", "strength", 2, "floor", "dumbbell,mat", "M", "chest,arms,shoulders", "r10",
  ("Dumbbell Floor Press", "Dumbbell floor press"),
  ("Sırtüstü uzan, dizlerin bükülü; dambıllar göğüs hizasında, dirsekler yerde. / Dambılları göğsünün üzerine doğru yukarı it. / Dirsekler yere hafifçe değene kadar yavaşça indir.",
   "Lie on your back, knees bent, dumbbells at chest level with elbows on the floor. / Press the dumbbells up over your chest. / Lower slowly until your elbows lightly touch the floor."),
  ("Dirsekler gövdeye 45 derece", "Elbows at 45° to your body"),
  ("Göğsünde, omzunun önünde ve kolunun arkasında çalışma.", "Work in your chest, front of the shoulders and back of the arms."),
  ("Dirsekleri yere çarpmak / Dirsekleri tam yana açmak", "Dropping the elbows onto the floor / Flaring the elbows straight out"),
  easier="knee_push_up")
E("dumbbell_reverse_lunge", "strength", 2, "standing", "dumbbell", "MB", "legs,glutes,quads", "r8s",
  ("Dumbbell Reverse Lunge", "Dumbbell reverse lunge"),
  ("Her elinde bir dambılla dik dur, kollar yanda. / Bir bacağınla geriye adım at, iki dizini de bük. / Öndeki topuğundan iterek başlangıca dön; taraf değiştir.",
   "Stand tall with a dumbbell in each hand, arms by your sides. / Step one leg back and bend both knees. / Push through the front heel to return; switch sides."),
  ("Gövde dik, öndeki diz ayak üstünde", "Torso tall, front knee over the foot"),
  ("Ön bacağının kalça ve uyluğunda çalışma.", "Work in the glute and thigh of your front leg."),
  ("Öndeki dizi içe düşürmek / Arka dizi yere vurmak", "Letting the front knee cave in / Banging the back knee on the floor"),
  easier="reverse_lunge", avoid="kneeFriendly", adapt={"kneeFriendly": "box_squat"})
E("dumbbell_split_squat", "strength", 2, "standing", "dumbbell", "MB", "legs,glutes,quads", "r8s",
  ("Dumbbell Split Squat", "Dumbbell split squat"),
  ("Her elinde bir dambıl, bir ayağın önde bir ayağın geride dur. / Arka dizini yere doğru indir. / Ön ayaktan iterek yüksel; set bitince taraf değiştir.",
   "Hold a dumbbell in each hand, one foot forward and one back. / Lower your back knee toward the floor. / Drive up through the front foot; switch sides after the set."),
  ("Dikey in, dikey çık", "Straight down, straight up"),
  ("Ön bacağının uyluğunda ve kalçasında çalışma.", "Work in your front thigh and glute."),
  ("Öne doğru kaymak / Ön topuğu kaldırmak", "Drifting forward / Lifting the front heel"),
  easier="split_squat", harder="bulgarian_split_squat", avoid="kneeFriendly", adapt={"kneeFriendly": "box_squat"})
E("dumbbell_sumo_squat", "strength", 2, "standing", "dumbbell", "MB", "legs,glutes,inner_thigh", "r10",
  ("Dumbbell Sumo Squat", "Dumbbell sumo squat"),
  ("Ayaklar geniş, parmak uçları hafif dışa; tek dambılı iki elinle aşağıda tut. / Kalçanı aşağı indir, dizlerin ayak yönünde açılsın. / Topuklarından iterek kalk.",
   "Wide stance, toes slightly out; hold one dumbbell with both hands, arms long. / Lower your hips, knees opening in line with your toes. / Push through your heels to stand."),
  ("Göğüs yukarıda, dizler dışa", "Chest up, knees out"),
  ("İç bacakta, kalçada ve uyluklarda çalışma.", "Work in your inner thighs, glutes and quads."),
  ("Dizleri içe düşürmek / Sırtı yuvarlamak", "Letting the knees cave in / Rounding the back"),
  easier="sumo_squat")
E("dumbbell_glute_bridge", "strength", 1, "floor", "dumbbell,mat", "MP", "glutes,hamstrings", "r12",
  ("Dumbbell Glute Bridge", "Dumbbell glute bridge"),
  ("Sırtüstü uzan, dizler bükülü; dambılı iki elinle kalça kemiklerinin üstünde tut. / Topuklarından iterek kalçanı kaldır. / Üstte bir saniye sık, yavaşça indir.",
   "Lie on your back, knees bent; hold a dumbbell on your hip bones with both hands. / Push through your heels to lift your hips. / Squeeze for a second at the top, lower slowly."),
  ("Kalçayı sık, beli kavislendirme", "Squeeze the glutes, don't arch your back"),
  ("Kalçanda ve bacağının arkasında çalışma.", "Work in your glutes and the back of your legs."),
  ("Beli aşırı kavislendirmek / Ayak uçlarından itmek", "Over-arching the lower back / Pushing through the toes"),
  easier="glute_bridge")
E("dumbbell_single_leg_rdl", "strength", 3, "standing", "dumbbell", "MB", "hamstrings,glutes,core", "r6s",
  ("Single-Leg Dumbbell RDL", "Dumbbell single-leg RDL"),
  ("Dambılı duran bacağının karşı elinde tut, diz hafif bükülü. / Kalçadan menteşelen; serbest bacak geriye uzansın, dambıl aşağı insin. / Kalçanı öne iterek dikleş; set bitince taraf değiştir.",
   "Hold the dumbbell in the hand opposite your standing leg, knee soft. / Hinge at the hips; the free leg reaches back as the dumbbell lowers. / Drive your hips forward to stand; switch sides after the set."),
  ("Kalçalar düz, sırt uzun", "Hips level, back long"),
  ("Bacağının arkasında gerilme, kalçanda çalışma; dengede kalma.", "A stretch in the back of your leg, work in your glute and balance."),
  ("Kalçayı yana açmak / Sırtı yuvarlamak", "Rotating the hip open / Rounding the back"),
  easier="single_leg_rdl",
  note=("Denge zorlarsa serbest elinle duvara ya da sandalyeye hafifçe tutun.", "If balance is hard, lightly hold a wall or chair with the free hand."), avoid="backFriendly", adapt={"backFriendly": "glute_bridge"})
E("dumbbell_lateral_raise", "strength", 1, "standing", "dumbbell", "MP", "shoulders", "r12",
  ("Dumbbell Lateral Raise", "Lateral raise"),
  ("Hafif dambıllarla dik dur, dirsekler hafif bükülü. / Kollarını yana, omuz hizasına kadar kaldır. / Yavaşça indir.",
   "Stand tall with light dumbbells, elbows slightly bent. / Raise your arms out to the side up to shoulder height. / Lower slowly."),
  ("Omuzlar kulaktan uzak", "Shoulders away from your ears"),
  ("Omzunun yan tarafında yanma.", "A burn in the side of your shoulders."),
  ("Omuzları kulağa çekmek / Gövdeyle savurmak", "Shrugging toward the ears / Swinging with the body"),
  )
E("dumbbell_reverse_fly", "strength", 2, "standing", "dumbbell", "PM", "upper_back,shoulders", "r12",
  ("Dumbbell Reverse Fly", "Dumbbell reverse fly"),
  ("Hafif dambıllarla kalçadan öne eğil, sırt düz, kollar aşağıda. / Kollarını yana açarak kürek kemiklerini birbirine yaklaştır. / Yavaşça indir.",
   "Hinge forward with light dumbbells, back flat, arms hanging. / Open your arms out to the side, drawing your shoulder blades together. / Lower slowly."),
  ("Kürekleri sık, boynu uzat", "Squeeze the shoulder blades, keep the neck long"),
  ("Sırtının üst kısmında ve omzunun arkasında çalışma.", "Work in your upper back and the back of your shoulders."),
  ("Başı kaldırmak / Ağırlığı savurmak", "Lifting the head / Swinging the weights"),
  easier="band_pull_apart",
  note=("Duruş bozukluğu olanlar için öne kapanan omuzlara karşı iyi bir denge hareketi.", "A good counter to rounded shoulders in people with posture complaints."))
E("dumbbell_biceps_curl", "strength", 1, "standing", "dumbbell", "M", "arms,forearms", "r12",
  ("Dumbbell Biceps Curl", "Biceps curl"),
  ("Her elinde bir dambıl, avuçlar öne bakar, dirsekler gövdenin yanında. / Dirsekleri kıpırdatmadan dambılları omzuna doğru kaldır. / Yavaşça indir.",
   "Hold a dumbbell in each hand, palms forward, elbows by your sides. / Curl the dumbbells toward your shoulders without moving your elbows. / Lower slowly."),
  ("Dirsekler sabit", "Elbows still"),
  ("Kolunun önünde çalışma.", "Work in the front of your arms."),
  ("Gövdeyle savurmak / Dirsekleri öne kaçırmak", "Swinging with the body / Letting the elbows drift forward"))
E("dumbbell_lying_triceps_extension", "strength", 2, "floor", "dumbbell,mat", "M", "arms", "r10",
  ("Lying Dumbbell Triceps Extension", "Lying triceps extension"),
  ("Sırtüstü uzan, dambılları kolların düz olarak göğsünün üstünde tut. / Dirsekleri kıpırdatmadan dambılları başının yanlarına doğru indir. / Kollarını yeniden düzle.",
   "Lie on your back, dumbbells above your chest with straight arms. / Keeping your upper arms still, lower the dumbbells toward the sides of your head. / Straighten your arms again."),
  ("Üst kollar sabit", "Upper arms still"),
  ("Kolunun arkasında çalışma.", "Work in the back of your arms."),
  ("Dirsekleri yana açmak / Hızlı indirmek", "Flaring the elbows / Lowering too fast"),
  )
E("dumbbell_suitcase_carry", "functional", 2, "standing", "dumbbell", "MPB", "core,obliques,grip", "t30s",
  ("Dumbbell Suitcase Carry", "Suitcase carry"),
  ("Tek elinde bir dambılla dik dur. / Gövdeni eğmeden yavaşça yürü ya da yerinde adımla. / Süre dolunca dambılı diğer eline al.",
   "Stand tall holding one dumbbell in one hand. / Walk slowly or march in place without leaning. / When time is up, switch hands."),
  ("Yana eğilme, dik kal", "Don't lean, stay tall"),
  ("Gövdenin yanlarında, kavrayışında ve omzunda çalışma.", "Work in the sides of your trunk, your grip and shoulder."),
  ("Ağırlığa doğru eğilmek / Omzu düşürmek", "Leaning toward the weight / Dropping the shoulder"),
  easier="farmer_carry_march")
E("dumbbell_thruster", "functional", 3, "standing", "dumbbell", "WCM", "full_body,legs,shoulders", "r10",
  ("Dumbbell Thruster", "Dumbbell thruster"),
  ("Dambıllar omuz hizasında, ayaklar kalça genişliğinde. / Squat'a in. / Kalkarken tek akışta dambılları baş üstüne it; indirip tekrarla.",
   "Dumbbells at shoulder height, feet hip-width. / Squat down. / As you stand, press the dumbbells overhead in one flow; lower and repeat."),
  ("Bacaktan güç al, kollar takip etsin", "Drive from the legs, arms follow"),
  ("Tüm vücutta çalışma, nabızda belirgin artış.", "Whole-body work and a clear rise in heart rate."),
  ("Beli kavislendirerek itmek / Dizleri içe düşürmek", "Arching the back on the press / Letting the knees cave in"),
  easier="goblet_squat", avoid="kneeFriendly", adapt={"kneeFriendly": "dumbbell_shoulder_press"})
E("dumbbell_calf_raise", "strength", 1, "standing", "dumbbell", "MB", "calves,ankles", "r15",
  ("Dambılla parmak ucuna yükselme", "Dumbbell calf raise"),
  ("Bir elinde dambıl tut, diğer elinle dengen için duvara hafifçe tutun. / Parmak uçlarına yüksel. / Topuklarını yavaşça indir; set ortasında dambılı diğer eline al.",
   "Hold a dumbbell in one hand and rest the other lightly on a wall for balance. / Rise onto your toes. / Lower your heels slowly; switch the dumbbell to the other hand halfway through the set."),
  ("Yavaş in", "Lower slowly"),
  ("Baldırlarında yanma.", "A burn in your calves."),
  ("Ayak bileğini dışa yatırmak", "Rolling the ankles out"),
  easier="calf_raise")

# ───────────────────────── HALTER (ev; sehpasız) ─────────────────────────
# Sehpa yok varsayımı: bar yerden alınır. Ağır yük, yüksekten kaldırma ve sırta yükleme yok.
E("barbell_deadlift", "strength", 3, "standing", "barbell", "M", "hamstrings,glutes,back,grip", "r6",
  ("Barbell Deadlift", "Barbell deadlift"),
  ("Bar ayak ortasının üstünde, ayaklar kalça genişliğinde; eğil ve barı omuz genişliğinde kavra. / Göğsü kaldır, sırtı düzle, sonra bacaklarınla iterek barı bacaklarına yakın kaldır. / Kalçadan menteşelenerek barı aynı yoldan yere indir.",
   "Bar over mid-foot, feet hip-width; hinge and grip the bar shoulder-width. / Lift your chest, flatten your back, then push the floor away, keeping the bar close. / Hinge at the hips and lower the bar the same way."),
  ("Bar bacağa yakın, sırt düz", "Bar close, back flat"),
  ("Kalçanda, bacağının arkasında ve sırtında çalışma.", "Work in your glutes, hamstrings and back."),
  ("Sırtı yuvarlamak / Barı vücuttan uzaklaştırmak / Üstte geriye yaslanmak", "Rounding the back / Letting the bar drift away / Leaning back at the top"),
  easier="dumbbell_rdl",
  note=("Hafif yükle başla; sırt düz kalmıyorsa yükü azalt. Bel ağrısı olanlar önce dambıllı versiyonu yapsın.",
        "Start light; if your back won't stay flat, reduce the load. People with back pain should start with the dumbbell version."), avoid="backFriendly", adapt={"backFriendly": "glute_bridge"})
E("barbell_rdl", "strength", 2, "standing", "barbell", "M", "hamstrings,glutes,back", "r8",
  ("Barbell Romanian Deadlift", "Barbell Romanian deadlift"),
  ("Barı yerden deadlift ile al ve dik dur, dizler hafif bükülü. / Kalçanı geriye iterek barı bacaklarından aşağı kaydır; bacağın arkası gerilince dur. / Kalçanı öne iterek dikleş.",
   "Pick the bar up with a deadlift and stand tall, knees soft. / Push your hips back and slide the bar down your legs until the hamstrings stretch. / Drive your hips forward to stand."),
  ("Kalça geriye, sırt düz", "Hips back, back flat"),
  ("Bacağının arkasında gerilme ve kalçanda çalışma.", "A stretch in your hamstrings and work in your glutes."),
  ("Dizleri fazla bükmek / Sırtı yuvarlamak", "Bending the knees too much / Rounding the back"),
  easier="dumbbell_rdl", harder="barbell_deadlift", avoid="backFriendly", adapt={"backFriendly": "glute_bridge"})
E("barbell_row", "strength", 3, "standing", "barbell", "MP", "upper_back,back,arms", "r8",
  ("Barbell Bent-Over Row", "Barbell bent-over row"),
  ("Barı yerden al, dizleri bük, kalçadan yaklaşık 45 derece öne eğil. / Barı göbeğine doğru çek, kürek kemiklerini sık. / Kontrollü indir; gövde açısı değişmesin.",
   "Pick the bar up, bend your knees and hinge forward about 45°. / Pull the bar toward your belly, squeezing your shoulder blades. / Lower under control without changing your torso angle."),
  ("Gövde sabit, dirsekler geriye", "Torso still, elbows back"),
  ("Sırtında ve üst kolunun önünde çalışma.", "Work in your back and the front of your upper arms."),
  ("Gövdeyle savurmak / Sırtı yuvarlamak", "Swinging with the torso / Rounding the back"),
  easier="dumbbell_row", avoid="backFriendly", adapt={"backFriendly": "band_row"})
E("barbell_floor_press", "strength", 2, "floor", "barbell,mat", "M", "chest,arms,shoulders", "r8",
  ("Barbell Floor Press", "Barbell floor press"),
  ("Barı kalçanın üstüne yuvarla, sırtüstü uzan ve barı göğsünün üstüne taşı; dizler bükülü. / Barı göğsünün üstünde düz kollarla tut, sonra dirsekler yere değene kadar indir. / Yukarı it.",
   "Roll the bar over your hips, lie back and bring it over your chest; knees bent. / From straight arms, lower until your elbows touch the floor. / Press back up."),
  ("Bilekler düz, dirsekler 45 derece", "Wrists straight, elbows at 45°"),
  ("Göğsünde ve kolunun arkasında çalışma.", "Work in your chest and the back of your arms."),
  ("Dirsekleri yere çarpmak / Barı boyna doğru indirmek", "Dropping the elbows on the floor / Lowering the bar toward the neck"),
  easier="dumbbell_floor_press", manual=True,
  note=("Yüklü barı tek başına başlangıç pozisyonuna almak ve set sonunda bırakmak deneyim ister; bu yüzden otomatik seanslara girmez. Bilenler kendi seansına ekleyebilir.",
        "Getting a loaded bar into position alone and setting it down after the set takes experience, so this move is never added to sessions automatically. Experienced users can add it to their own session."))
E("barbell_glute_bridge", "strength", 2, "floor", "barbell,mat", "M", "glutes,hamstrings", "r10",
  ("Barbell Glute Bridge", "Barbell glute bridge"),
  ("Oturup barı bacaklarının üstünden kalça kıvrımına yuvarla; bara havlu sar. / Sırtüstü uzan, barı iki elinle tut, topuklarından iterek kalçanı kaldır. / Üstte sık, yavaşça indir.",
   "Sit and roll the bar over your legs to the hip crease; wrap it in a towel. / Lie back, hold the bar with both hands and drive through your heels to lift your hips. / Squeeze at the top, lower slowly."),
  ("Çene içe, kaburgalar aşağı", "Chin tucked, ribs down"),
  ("Kalçanda belirgin çalışma.", "Strong work in your glutes."),
  ("Beli kavislendirmek / Dizleri içe düşürmek", "Arching the lower back / Letting the knees cave in"),
  easier="dumbbell_glute_bridge")
E("barbell_curl", "strength", 2, "standing", "barbell", "M", "arms,forearms", "r10",
  ("Barbell Biceps Curl", "Barbell curl"),
  ("Barı omuz genişliğinde, avuçlar öne bakacak şekilde tut. / Dirsekleri kıpırdatmadan barı omuzlarına doğru kaldır. / Yavaşça indir.",
   "Hold the bar shoulder-width, palms forward. / Curl it toward your shoulders without moving your elbows. / Lower slowly."),
  ("Dirsekler sabit, gövde dik", "Elbows still, torso tall"),
  ("Kolunun önünde çalışma.", "Work in the front of your arms."),
  ("Gövdeyle savurmak / Beli kavislendirmek", "Swinging the torso / Arching the back"),
  easier="dumbbell_biceps_curl")


# ─────────── EXERCISE JOURNEY V2 (2026-12-10) ───────────
# Yeni hareketler yalnızca V2 motoru tarafından otomatik seçilir ("v2": true).
import sys  # noqa: E402
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from body_v2_meta import PATTERN_V2, add_new_exercises, annotate  # noqa: E402

add_new_exercises(E, EX)


# Hareket kalıbı: Hedef Yolculuğu'nda seans yuvalarını doldurmak için.
# squat, lunge, hinge, push_h, push_v, pull_h, core_anti_ext, core_anti_rot,
# core_flex, carry, cardio, mobility, flexibility, balance, breathing, accessory
PATTERN = {
    "box_squat": "squat", "squat": "squat", "sumo_squat": "squat", "tempo_squat": "squat",
    "goblet_squat": "squat", "wall_sit": "squat", "sit_to_stand": "squat",
    "split_squat": "lunge", "reverse_lunge": "lunge", "side_lunge": "lunge", "bulgarian_split_squat": "lunge",
    "glute_bridge": "hinge", "single_leg_glute_bridge": "hinge", "standing_hip_extension": "hinge",
    "dumbbell_rdl": "hinge", "pick_up_hinge": "hinge", "superman": "hinge",
    "wall_push_up": "push_h", "incline_push_up": "push_h", "knee_push_up": "push_h", "push_up": "push_h",
    "decline_push_up": "push_h",
    "pike_push_up": "push_v", "dumbbell_shoulder_press": "push_v", "chair_dip": "push_v",
    "band_row": "pull_h", "dumbbell_row": "pull_h", "band_pull_apart": "pull_h", "ytw_raise": "pull_h",
    "towel_pull_apart": "pull_h", "prone_elbow_row": "pull_h", "seated_towel_row": "pull_h",
    "incline_plank": "core_anti_ext", "plank": "core_anti_ext", "dead_bug": "core_anti_ext",
    "leg_raise": "core_anti_ext", "plank_to_push_up": "core_anti_ext",
    "side_plank": "core_anti_rot", "pallof_press": "core_anti_rot", "shoulder_tap": "core_anti_rot",
    "bird_dog": "core_anti_rot", "standing_bird_dog": "core_anti_rot", "wall_plank": "core_anti_ext",
    "bicycle_crunch": "core_flex", "standing_side_crunch": "core_flex", "seated_march": "core_flex",
    "farmer_carry_march": "carry", "floor_to_stand": "carry",
    "calf_raise": "accessory",
    "dumbbell_floor_press": "push_h", "barbell_floor_press": "push_h",
    "dumbbell_reverse_lunge": "lunge", "dumbbell_split_squat": "lunge",
    "dumbbell_sumo_squat": "squat",
    "dumbbell_glute_bridge": "hinge", "dumbbell_single_leg_rdl": "hinge", "barbell_glute_bridge": "hinge",
    "barbell_deadlift": "hinge", "barbell_rdl": "hinge",
    "dumbbell_reverse_fly": "pull_h", "barbell_row": "pull_h",
    "dumbbell_suitcase_carry": "carry", "dumbbell_thruster": "cardio",
    "dumbbell_lateral_raise": "accessory", "dumbbell_biceps_curl": "accessory",
    "dumbbell_lying_triceps_extension": "accessory", "dumbbell_calf_raise": "accessory", "barbell_curl": "accessory",
}
PATTERN.update(PATTERN_V2)
for e in EX:
    e["pattern"] = PATTERN.get(e["id"], e["category"] if e["category"] in
                               ("cardio", "mobility", "flexibility", "balance", "breathing") else None)

annotate(EX)


def check():
    ids = {e["id"] for e in EX}
    manual = {e["id"] for e in EX if e.get("manualOnly")}
    for e in EX:
        for k in ("easier", "harder"):
            assert e.get(k) not in manual, (e["id"], k, "yalnız elle eklenen harekete bağlanamaz")
        for v in e.get("adaptations", {}).values():
            assert v not in manual, (e["id"], v)
    for p in PR:
        for s in p["sessions"]:
            for blk in ("warmup", "main", "cooldown"):
                for item in s.get(blk, []):
                    assert (item if isinstance(item, str) else item["id"]) not in manual, (p["id"], item)
    assert len(ids) == len(EX), "duplicate exercise id"
    for e in EX:
        assert e.get("pattern"), ("pattern yok", e["id"])
    for e in EX:
        for k in ("easier", "harder"):
            if k in e:
                assert e[k] in ids, (e["id"], k, e[k])
        for v in e.get("adaptations", {}).values():
            assert v in ids, (e["id"], v)
    for p in PR:
        for s in p["sessions"]:
            for blk in ("warmup", "main", "cooldown"):
                for item in s.get(blk, []):
                    iid = item if isinstance(item, str) else item["id"]
                    assert iid in ids, (p["id"], s["id"], iid)


check()
os.makedirs(OUT, exist_ok=True)
# Almanca ve İspanyolca metinler (i18n/*.txt)
import body_i18n  # noqa: E402
body_i18n.add(EX, PR)

with open(os.path.join(OUT, "exercises.json"), "w", encoding="utf-8") as f:
    json.dump(EX, f, ensure_ascii=False, separators=(",", ":"))
with open(os.path.join(OUT, "programs.json"), "w", encoding="utf-8") as f:
    json.dump(PR, f, ensure_ascii=False, separators=(",", ":"))
print(f"{len(EX)} exercises, {len(PR)} programs")
