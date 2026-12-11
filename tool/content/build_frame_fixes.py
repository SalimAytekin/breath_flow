"""Hatalı / eksik hareket pozları için ChatGPT promptları (2026-12-11 görsel denetimi).
Çalıştır: python -X utf8 tool/content/build_frame_fixes.py -> docs/design/EXERCISE_FRAMES_FIXES.md
Kaynak denetim: docs/design/EXERCISE_IMAGES_AUDIT.md
"""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parents[2]
EX = {e["id"]: e for e in json.loads((ROOT / "assets/content/body/exercises.json").read_text(encoding="utf8"))}

# Yeniden adlandırma / kopyalama (üretim gerekmez). reorder_frames.py uygular.
REORDER = {
    "step_back_burpee": "a=ayakta, _b=çömelme, _c=plank, _d=çömelme (kopya)",
    "burpee": "a=zıplama, _b=çömelme, _c=plank, _d=çömelme (kopya)",
    "floor_to_stand": "a=yerde oturma, _b=dik diz, _c=yarım diz, _d=ayakta",
    "plank_to_push_up": "a=dirsek plank, _b=geçiş, _c=yüksek plank, _d=geçiş (kopya)",
    "ytw_raise": "kolaj (eski a) silinir; eski _b (başlangıç) a olur",
    "clock_reach": "kolaj (eski a) silinir; eski _b (başlangıç) a olur",
    "neck_side_bend": "_d = _b (nötr) kopyası, _c üretilince",
    "seated_thoracic_rotation": "_d = _b (orta) kopyası, _c üretilince",
    "standing_trunk_rotation": "_d = _b (orta) kopyası, _c üretilince",
    "neck_rotation": "_d = _b (önde) kopyası, _c üretilince",
    "side_lunge": "_d = _b (ayakta) kopyası, _c üretilince",
}

# (kaydedilecek ek, ekte verilecek dosya, poz, açıklama). ek '' = ilk görsel (yerine geçer).
# 'NEW' bayrağı: aynı kişi/kıyafet ama kamera açısı değişiyor -> tüm pozlar yeniden.
FIX = {
    "shadow_boxing": [("_b", "shadow_boxing.webp", "the OTHER arm punching straight forward and the first fist pulled back to guard the chin, torso turned slightly the other way", "İki pozda aynı kol yumruk atıyordu")],
    "sumo_squat": [("_b", "sumo_squat.webp", "standing tall in the same wide sumo stance, toes turned out, hands clasped at the chest; SAME front camera angle as the attached photo; same green leggings", "_b yandan çekilmiş ve tayt rengi farklı")],
    "side_lunge": [("_c", "side_lunge.webp", "the mirror image: a wide step to the OTHER side, that knee bent, the first leg straight, hands clasped at the chest", "Diğer taraf yok")],
    "incline_push_up": [("_b", "incline_push_up.webp", "top position: arms straight, hands on the SAME chair seat, body in one straight line from head to heels", "_b'de farklı sandalye ve açı")],
    "band_row": [("", "band_row.webp", "standing tall facing a sturdy post, a resistance band anchored to the post at chest height in front of her, arms straight forward holding the band handles (start of a row). Same green top and leggings", "Bant talimattaki gibi önde sabitlenmemiş, ayak altında"),
                 ("_b", "band_row.webp", "same set-up with the band anchored in front at chest height: elbows pulled back past the ribs, shoulder blades squeezed together, torso upright", "")],
    "plank": [("", "plank_b.webp", "forearm plank: both forearms on the mat, elbows under the shoulders, legs extended, body in one straight line from head to heels", "Talimat dirsek plankı, ilk poz düz kollu")],
    "shoulder_tap": [("_b", "shoulder_tap.webp", "same high plank, the OTHER hand lifted to tap the opposite shoulder, hips level", "İki pozda aynı el dokunuyordu")],
    "neck_side_bend": [("_c", "neck_side_bend.webp", "the mirror image: head tilted to the OTHER side, ear toward that shoulder, shoulders relaxed and level, face forward", "Diğer taraf yok")],
    "chin_tuck": [("", "chin_tuck.webp", "SIDE VIEW (camera turned 90 degrees): sitting tall on a simple black chair, eyes forward, head relaxed and slightly forward", "Önden çekilmiş; hareket görünmüyor; talimat oturarak"),
                  ("_b", "chin_tuck.webp", "SIDE VIEW, same chair: head glided straight back making a double chin, eyes still forward, neck long", "")],
    "neck_rotation": [("", "neck_rotation_b.webp", "head turned to her RIGHT about 70 degrees, chin level, shoulders facing the camera", "Dönme görünmüyordu"),
                      ("_c", "neck_rotation_b.webp", "head turned to her LEFT about 70 degrees, chin level, shoulders facing the camera", "")],
    "shoulder_roll": [("", "shoulder_roll.webp", "THREE-QUARTER VIEW (camera 45 degrees to her side): standing tall, arms hanging loose, shoulders neutral", "Önden farklar seçilmiyordu"),
                      ("_b", "shoulder_roll.webp", "THREE-QUARTER VIEW: both shoulders shrugged high up toward the ears, arms hanging", ""),
                      ("_c", "shoulder_roll.webp", "THREE-QUARTER VIEW: both shoulders rolled back and down, shoulder blades squeezed, chest open", "")],
    "scapular_retraction": [("", "scapular_retraction.webp", "VIEW FROM BEHIND: standing tall, arms relaxed by her sides, shoulder blades relaxed apart", "Önden kürek kemiği hareketi görünmüyor"),
                            ("_b", "scapular_retraction.webp", "VIEW FROM BEHIND: shoulder blades squeezed together and down, elbows slightly back, chest open", "")],
    "seated_thoracic_rotation": [("_c", "seated_thoracic_rotation.webp", "the mirror image: rotating the upper body to the OTHER side, hips square on the chair", "Diğer taraf yok")],
    "standing_trunk_rotation": [("_c", "standing_trunk_rotation.webp", "the mirror image: upper body rotated to the OTHER side, arms in front, hips facing forward", "Diğer taraf yok")],
    "hip_circles": [("_c", "hip_circles.webp", "same standing leg and hands on hips, the lifted knee now swept out to the side and back behind the hip (circle continues)", "Daire 2 pozla anlaşılmıyor"),
                    ("_d", "hip_circles.webp", "same, the knee coming down and in, foot just above the floor, returning to the start of the circle", "")],
    "ankle_circles": [("_c", "ankle_circles.webp", "same lifted foot, toes pointed down toward the floor", "Daire 2 pozla anlaşılmıyor"),
                      ("_d", "ankle_circles.webp", "same lifted foot, sole turned inward, toes pointing across her body", "")],
    "arm_circles": [("", "arm_circles_b.webp", "arms straight out to the sides at shoulder height, palms down, NO motion lines", "İlk pozda hareket çizgileri var, diğerinde yok"),
                    ("_c", "arm_circles_b.webp", "arms straight out to the sides at the bottom of the small circle, hands slightly below shoulder height", "")],
    "wrist_mobility": [("", "wrist_mobility.webp", "CLOSE-UP of forearms and hands (from chest to hands): both arms forward, wrists straight, fingers pointing forward", "Bilek boydan çekimde seçilmiyor"),
                       ("_b", "wrist_mobility.webp", "same CLOSE-UP: wrists bent up, fingers pointing to the ceiling", ""),
                       ("_c", "wrist_mobility.webp", "same CLOSE-UP: wrists bent down, fingers pointing to the floor", "")],
    "doorway_chest_stretch": [("", "doorway_chest_stretch.webp", "SIDE VIEW of the door frame: one step forward through the doorway, forearms on the frame at shoulder height, chest open, upright", "Önden öne adım görünmüyor"),
                              ("_b", "doorway_chest_stretch.webp", "SIDE VIEW: standing in line with the door frame, forearms on the frame, feet together, before stepping forward", "")],
    "hip_flexor_stretch": [("_b", "hip_flexor_stretch.webp", "start position: same half-kneel, hips pushed BACK and sitting over the back knee, torso upright, clearly different from the attached stretch", "İki poz aynı")],
    "figure_four_stretch": [("_b", "figure_four_stretch.webp", "start position: sitting completely upright, back against the chair, the ankle crossed over the opposite knee, hands resting on the shin", "Fark çok küçük")],
    "calf_stretch": [("_b", "calf_stretch.webp", "start position: standing upright facing the wall, feet side by side, hands on the wall at shoulder height", "İki poz aynı")],
    "single_leg_stand": [("_b", "single_leg_stand.webp", "start position: standing on BOTH feet, one hand lightly on the wall", "İki pozda da ayak havada")],
    "tandem_stance": [("", "tandem_stance.webp", "feet clearly in one line: one heel touching the toes of the other foot, one hand on the wall; feet fully visible", "İki poz aynı"),
                      ("_b", "tandem_stance.webp", "start position: feet side by side hip-width apart, one hand on the wall", "")],
    "heel_toe_walk": [("", "heel_toe_walk.webp", "SIDE VIEW along the wall: front heel placed directly against the toes of the back foot, one hand on the wall", "Topuk-parmak görünmüyor"),
                      ("_b", "heel_toe_walk.webp", "SIDE VIEW: mid-step, the back foot lifted and swinging forward to place its heel in front of the other toes", "")],
    "clock_reach": [("_b", "clock_reach.webp", "balancing on one leg at the wall, the free foot tapping the floor FORWARD", "İlk görsel kolaj (bu prompttan önce yeniden adlandırma yapılır)"),
                    ("_c", "clock_reach.webp", "balancing on one leg, the free foot tapping the floor out to the SIDE", ""),
                    ("_d", "clock_reach.webp", "balancing on one leg, the free foot tapping the floor BEHIND her", "")],
    "ytw_raise": [("_b", "ytw_raise.webp", "same hinged torso, both arms raised overhead in a Y shape, thumbs up", "İlk görsel kolaj (bu prompttan önce yeniden adlandırma yapılır)"),
                  ("_c", "ytw_raise.webp", "same hinged torso, both arms straight out to the sides in a T shape", ""),
                  ("_d", "ytw_raise.webp", "same hinged torso, elbows bent and pulled back into a W shape, shoulder blades squeezed", "")],
    "pelvic_tilt": [("_b", "pelvic_tilt.webp", "same lying position, lower back pressed flat into the mat and pelvis tilted (tailbone curls slightly up), clearly different from the arched start", "İki poz aynı")],
    "standing_pelvic_tilt": [("_b", "standing_pelvic_tilt.webp", "SAME position with her back against the wall: pelvis tucked under, lower back pressed flat against the wall", "_b'de duvar yok")],
    "wall_plank": [("_b", "wall_plank.webp", "start position: standing upright close to the wall, arms down by her sides, before placing the forearms", "İki poz aynı")],
    "towel_pull_apart": [("_b", "towel_pull_apart.webp", "hands pulled wide apart, towel stretched taut, arms open at chest height, shoulder blades squeezed", "Fark küçük")],
    "dumbbell_calf_raise": [("_b", "dumbbell_calf_raise.webp", "risen high onto the balls of the feet, heels clearly lifted off the floor", "Topuk kalkışı seçilmiyor")],
    "quad_set": [("_b", "quad_set.webp", "same seated position, front thigh muscle visibly tightened, kneecap pulled up, the back of the knee pressing down, toes pulled toward the shin", "İzometrik kasılma görünmüyor")],
}

PROMPT = (
    "I am attaching a photo ({ref}). Create a new frame of the SAME photo shoot.\n"
    "Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes "
    "(same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey "
    "studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).\n"
    "{camera}"
    "New pose: {pose}.\n"
    "Exercise: {name}. Full body in frame unless a close-up is requested, hands and feet visible, "
    "anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3."
)

def main():
    out = ["# Hatalı ve eksik hareket pozları — ChatGPT promptları\n",
           "Bu dosya `tool/content/build_frame_fixes.py` ile üretilir. Kaynak: `docs/design/EXERCISE_IMAGES_AUDIT.md`.\n",
           "## Nasıl yapılır\n",
           "1. **Önce yeniden adlandırmalar** (aşağıdaki tablo): bunları ben `tool/content/reorder_frames.py` ile yaparım; ytw_raise ve clock_reach promptları bu adımdan SONRA verilmeli.",
           "2. Her prompt için **Ekle** satırındaki dosyayı ChatGPT'ye yükle, promptu yapıştır.",
           "3. Gelen görseli **Kaydet** satırındaki yola koy (PNG olabilir). \"Yerine geçer\" yazanlar eski dosyayı değiştirir: eski `.webp`'yi silme, ben dönüştürürken üzerine yazarım.",
           "4. Kıyafet/kişi ekteki fotoğraftan farklı çıkarsa kabul etme: \"same person and exactly the same outfit as the attached photo\" diye tekrar iste.",
           "5. Bitince bana söyle: `python tool/content/import_exercise_frames.py` ile 1440×1080 WebP'ye çeviririm.\n",
           "**Kıyafet uyumu:** Bir hareketin ilk görseli korunuyorsa diğer pozlar ondan üretilir (aynı kişi, aynı yeşil üst, aynı tayt rengi). "
           "İlk görsel de yenileniyorsa hepsi aynı ekten üretilir; önce ilk görseli üret, sonra diğerlerinde ek olarak **yeni ilk görseli** kullan.\n",
           "## 1. Yeniden adlandırma / kopyalama (görsel üretilmez)\n",
           "| Hareket | Yeni sıra |\n|---|---|"]
    out += [f"| `{k}` | {v} |" for k, v in REORDER.items()]
    rows, prompts, n = [], [], 0
    for ex_id, frames in FIX.items():
        e = EX[ex_id]
        first_new = any(s == "" for s, *_ in frames)
        for suffix, ref, pose, why in frames:
            n += 1
            target = f"assets/evenly/exercises/{ex_id}{suffix}.png"
            replaces = (ROOT / f"assets/evenly/exercises/{ex_id}{suffix}.webp").exists()
            use_ref = ref if (suffix == "" or not first_new) else f"{ex_id}.webp (yeni üretilen ilk görsel)"
            cam = "" if any(k in pose for k in ("VIEW", "CLOSE-UP")) else "Keep the same camera position, angle and distance.\n"
            rows.append(f"| {n} | `{target}` | {'Yerine geçer' if replaces else 'Yeni'} | {e['name']['tr']} | `{use_ref}` | {why} |")
            prompts.append(f"### {n}. {ex_id}{suffix or ' (ilk görsel)'} — {e['name']['tr']}\n\nEkle: `assets/evenly/exercises/{use_ref}`  \nKaydet: `{target}`\n\n```\n"
                           + PROMPT.format(ref=use_ref.split(' ')[0], pose=pose, name=e["name"]["en"], camera=cam) + "\n```\n")
    out.append(f"\n## 2. Üretilecek görseller ({n})\n")
    out.append("| # | Kaydedilecek dosya | Durum | Hareket | ChatGPT'ye eklenecek görsel | Neden |\n|---|---|---|---|---|---|")
    out += rows
    out.append("\n## 3. Promptlar\n")
    out += prompts
    (ROOT / "docs/design/EXERCISE_FRAMES_FIXES.md").write_text("\n".join(out), encoding="utf8")
    print(n)

main()
