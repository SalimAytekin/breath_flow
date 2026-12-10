"""Eksik hareket pozları için ChatGPT promptları üretir.
Çalıştır: python -X utf8 tool/content/build_frame_prompts.py -> docs/design/EXERCISE_FRAMES_PROMPTS.md
Pozlar ilk görsellere bakılarak yazıldı (2026-12-10). Uygulama pozları sırayla
oynatır: <id> -> _b -> _c -> _d -> başa döner.
"""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EX = {e["id"]: e for e in json.loads((ROOT / "assets/content/body/exercises.json").read_text(encoding="utf8"))}
DIR = ROOT / "assets/evenly/exercises"

# (dosya eki, istenen poz). Taraf değiştiren hareketlerde "mirror" = ayna görüntüsü.
FRAMES = {
    # ── kardiyo ──
    "march_in_place": [("_b", "the mirror image of the attached pose: the OTHER knee lifted to hip height, the standing leg switched, arms swapped (the opposite arm forward)")],
    "step_jack": [("_b", "start position: standing tall, feet together, arms relaxed down by her sides")],
    "jumping_jack": [("_b", "start position: feet together, arms down by her sides, landing softly")],
    "high_knees": [("_b", "the mirror image: the OTHER knee driven up to hip height, arms swapped as in running")],
    "butt_kicks": [("_b", "the mirror image: the OTHER heel kicked up toward the glute, arms swapped as in running")],
    "standing_knee_drive": [("_b", "start position: one foot stepped back on the toes, both arms reaching straight overhead, body long and tall")],
    "incline_mountain_climber": [("_b", "same hands on the chair seat, the OTHER knee driven toward the chest while the first leg is extended straight back; hips level with shoulders")],
    "mountain_climber": [("_b", "same high plank, the OTHER knee driven toward the chest while the first leg is extended straight back; back flat")],
    "skater_step": [("_b", "the mirror image: a wide step to the OTHER side, the first leg sweeping diagonally behind, arms swinging the other way")],
    "skater_jump": [("_b", "the mirror image: landing on the OTHER foot after the sideways leap, the free leg behind, arms swapped")],
    "plank_jack": [("_b", "same high plank with straight arms, but the feet jumped WIDE apart (wider than the hips); hips stay level")],
    "shadow_boxing": [("_b", "the OTHER arm punching straight forward, the first fist pulled back to guard the chin, torso rotated slightly the other way")],
    "fast_feet": [("_b", "same athletic half-squat, the OTHER foot lifted a few centimeters off the floor, mid quick step")],
    # ── kuvvet / tutuşlar: _b = başlangıç ──
    "wall_sit": [("_b", "start position: standing upright with her back flat against the wall, feet one step forward, knees only slightly bent")],
    "incline_plank": [("_b", "start position: standing close to the chair, hands on the chair seat, feet together under her hips, about to step back")],
    "plank": [("_b", "start position: on the mat on forearms and knees, elbows under shoulders, knees on the mat, before lifting into the plank")],
    "side_plank": [("_b", "start position: lying on her side on the mat, elbow under shoulder, knees bent, hips resting on the mat")],
    "wall_plank": [("_b", "start position: standing upright facing the wall one step away, forearms just placed on the wall at shoulder height, feet under the hips, body vertical")],
    # ── mobilite ──
    "shoulder_roll": [("_b", "both shoulders shrugged up toward her ears, arms hanging loose"),
                      ("_c", "both shoulders rolled back and down, shoulder blades drawn together, chest open, arms hanging loose")],
    "ankle_circles": [("_b", "same lifted foot, but the ankle at the opposite point of the circle: toes pulled up toward the shin and turned outward")],
    "arm_circles": [("_b", "arms still straight out to the sides, now at the top of the small circle, hands slightly above shoulder height, palms down")],
    "wrist_mobility": [("_b", "both arms straight in front at shoulder height, wrists bent so the fingers point down toward the floor")],
    # ── esneme: _b = başlangıç ──
    "doorway_chest_stretch": [("_b", "start position: standing in the doorway with forearms on the door frame at shoulder height, feet side by side, torso upright, before stepping forward")],
    "upper_trap_stretch": [("_b", "start position: head upright and neutral, eyes forward, one hand resting lightly on top of the head, the other arm relaxed by her side")],
    "hamstring_stretch": [("_b", "start position: the same heel on the chair seat with the leg straight, but standing upright with a tall back, hands on hips, before hinging forward")],
    "hip_flexor_stretch": [("_b", "start position: same half-kneeling on the mat, torso vertical, hips directly above the back knee, before shifting forward")],
    "figure_four_stretch": [("_b", "start position: sitting upright on the chair with the ankle already crossed over the opposite knee, back tall, no forward lean")],
    "childs_pose": [("_b", "start position: kneeling on the mat sitting tall on her heels, hands resting on her thighs")],
    "standing_quad_stretch": [("_b", "start position: standing on both feet, one hand on the wall, the other arm by her side")],
    "calf_stretch": [("_b", "start position: hands on the wall, feet staggered with the back heel down, body upright before leaning in")],
    "side_bend_stretch": [("_b", "the mirror image: the OTHER arm reaching overhead, leaning slowly to the opposite side")],
    "seated_forward_fold": [("_b", "start position: sitting upright on the chair, feet flat, hands resting on the thighs")],
    # ── denge / fonksiyonel ──
    "single_leg_stand": [("_b", "start position: standing on both feet next to the wall, one hand lightly on the wall")],
    "tandem_stance": [("_b", "start position: standing with feet hip-width apart next to the wall, one hand on the wall")],
    "seated_march": [("_b", "the mirror image: the OTHER knee lifted, arms swapped as in walking")],
    "farmer_carry_march": [("_b", "the mirror image: the OTHER knee lifted, still holding a dumbbell in each hand, torso upright")],
    "dumbbell_suitcase_carry": [("_b", "mid march step: one knee lifted slightly, still holding the single dumbbell in the same hand, torso upright without leaning")],
    # ── çok aşamalı hareketler: 3. ve 4. poz ──
    "burpee": [("_c", "deep squat with both hands flat on the floor in front of the feet, feet together, ready to jump back (side view)")],
    "step_back_burpee": [("_c", "deep squat with both hands flat on the floor in front of the feet, ready to step back (side view)")],
    "dumbbell_thruster": [("_c", "standing tall with both arms fully extended overhead, pressing the dumbbells up")],
    "plank_to_push_up": [("_c", "forearm plank: both forearms on the floor, elbows under shoulders, body straight")],
    "floor_to_stand": [("_c", "tall kneeling on both knees on the mat, torso upright, arms relaxed"),
                       ("_d", "sitting on the mat with knees bent, feet flat, hands on the mat beside the hips")],
}

PROMPT = (
    "I am attaching a photo ({first}). Create the NEXT FRAME of the same photo shoot.\n"
    "Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), "
    "EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), "
    "the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, "
    "and the same props (chair, mat, wall, door frame, dumbbells) in the same place.\n"
    "Change ONLY her pose: {pose}.\n"
    "Exercise: {name}. Full body in frame, feet and hands visible, anatomically correct joints, realistic, "
    "no motion blur, no text, no logos, no arrows. Landscape 4:3."
)

def main():
    out = ["# Hareket pozları — ChatGPT promptları\n",
           "Bu dosya `tool/content/build_frame_prompts.py` ile üretilir.\n",
           "## Nasıl yapılır\n",
           "1. Her satırda **ekte verilecek** ilk görsel yazıyor. O dosyayı ChatGPT'ye yükle ve promptu yapıştır.",
           "2. Kişi ve kıyafet ilk görselle aynı olmalı. Farklı çıkarsa \"same person and same outfit as the attached photo\" diye tekrar iste.",
           "3. Gelen görseli **tablodaki adla** `assets/evenly/exercises/` klasörüne kaydet (PNG olabilir, ör. `plank_b.png`).",
           "4. Hepsi bitince bana söyle: `python tool/content/import_exercise_frames.py` ile 1440×1080 WebP'ye çeviririm.",
           "5. Uygulama pozları sırayla oynatır: `ad.webp` → `_b` → `_c` → `_d` → başa döner. Bir ek eksikse sonrakiler gösterilmez.\n",
           "Hepsinde ilk görseldeki kadın ve aynı yeşil atlet / tayt kombini var; arka plan gri stüdyo.\n"]
    rows, prompts = [], []
    n = 0
    for ex_id, frames in FRAMES.items():
        e = EX[ex_id]
        for suffix, pose in frames:
            n += 1
            target = f"{ex_id}{suffix}.webp"
            exists = (DIR / target).exists()
            assert not exists, f"{target} zaten var"
            rows.append(f"| {n} | `assets/evenly/exercises/{ex_id}{suffix}.png` | {e['name']['tr']} | `{ex_id}.webp` |")
            prompts.append(f"### {n}. {ex_id}{suffix} — {e['name']['tr']}\n\nEkle: `assets/evenly/exercises/{ex_id}.webp`  \nKaydet: `assets/evenly/exercises/{ex_id}{suffix}.png`\n\n```\n"
                           + PROMPT.format(first=f"{ex_id}.webp", pose=pose, name=e["name"]["en"]) + "\n```\n")
    out.append(f"## Liste ({n} görsel)\n")
    out.append("| # | Kaydedilecek dosya | Hareket | ChatGPT'ye eklenecek görsel |\n|---|---|---|---|")
    out += rows
    out.append("\nNefes egzersizleri (diyafram, kutu, uzun nefes veriş) listede yok: iki fotoğraf arasında fark görünmez; uygulamada onlar için nefes animasyonu var.\n")
    out.append("## Promptlar\n")
    out += prompts
    (ROOT / "docs/design/EXERCISE_FRAMES_PROMPTS.md").write_text("\n".join(out), encoding="utf8")
    print(n)

main()
