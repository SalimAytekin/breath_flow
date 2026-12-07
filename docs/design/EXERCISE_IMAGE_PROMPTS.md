# Öğretici hareket görselleri — ChatGPT istemleri

Bu dosya `python -X utf8 tool/assets/exercise_images.py prompts` ile üretilir; elle düzenleme.

## Nasıl
1. ChatGPT'de yeni bir sohbet aç ve **referans görseli** ekle: `assets/evenly/exercises/squat.webp`
   (aynı kişi, aynı kıyafet, aynı stüdyo kalsın diye her istekte bu görseli kullan).
2. Aşağıdaki istemi yapıştır. Görseli **hareket kimliğiyle** kaydet: `wall_plank.png`, bitiş pozu `squat_b.png`.
3. Hepsini bir klasöre indir, evde:
   ```
   python -X utf8 tool/assets/exercise_images.py import KLASOR          # deneme
   python -X utf8 tool/assets/exercise_images.py import KLASOR --apply  # yerleştir
   ```
4. Bitiş pozu (`_b`) eklenen hareket, oynatıcıda ve hareket detayında iki poz arasında yumuşakça gidip gelir.
   Bitiş pozunda **kamera, kişi ve ışık birebir aynı** olmalı; yalnızca vücut pozisyonu değişir.

## 1. Eksik başlangıç görselleri (19)

### `dumbbell_floor_press.png` — Dambıl yer presi

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: lying on her back on a mat, knees bent, holding a pair of matte black hexagonal dumbbells at chest level with upper arms on the floor and elbows at 45 degrees.
```

### `dumbbell_reverse_lunge.png` — Dambıllı geri lunge

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front three-quarter view, standing tall holding a pair of matte black hexagonal dumbbells at her sides, feet hip-width.
```

### `dumbbell_split_squat.png` — Dambıllı split squat

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, staggered stance with one foot forward and one back, standing tall holding a pair of matte black hexagonal dumbbells at her sides.
```

### `dumbbell_sumo_squat.png` — Dambıllı sumo squat

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front view, wide stance with toes slightly turned out, holding one matte black hexagonal dumbbell vertically with both hands between her legs, arms long.
```

### `dumbbell_glute_bridge.png` — Dambıllı köprü

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, lying on her back on a mat, knees bent, feet flat, holding one matte black hexagonal dumbbell across her hip bones with both hands.
```

### `dumbbell_single_leg_rdl.png` — Dambıllı tek bacak Rumen deadlift

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, standing on her left leg with the knee soft, holding one matte black hexagonal dumbbell in her right hand at her thigh.
```

### `dumbbell_lateral_raise.png` — Yana kaldırış

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front view, standing tall holding a pair of matte black hexagonal dumbbells (light) at her sides, elbows slightly bent.
```

### `dumbbell_reverse_fly.png` — Dambıllı ters açış

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, hinged forward at the hips about 45 degrees with a flat back, knees soft, holding a pair of matte black hexagonal dumbbells (light) hanging below her shoulders.
```

### `dumbbell_biceps_curl.png` — Biceps curl

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front view, standing tall holding a pair of matte black hexagonal dumbbells at her sides with palms facing forward.
```

### `dumbbell_lying_triceps_extension.png` — Yerde triceps açış

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, lying on her back on a mat, knees bent, holding a pair of matte black hexagonal dumbbells straight above her chest with arms extended.
```

### `dumbbell_suitcase_carry.png` — Tek elle taşıma

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front view, standing tall holding one matte black hexagonal dumbbell in her right hand at her side, shoulders level.
```

### `dumbbell_thruster.png` — Dambıllı thruster

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front three-quarter view, standing with feet hip-width holding a pair of matte black hexagonal dumbbells at shoulder height, elbows forward.
```

### `dumbbell_calf_raise.png` — Dambıllı parmak ucu yükselme

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, standing tall holding a pair of matte black hexagonal dumbbells at her sides, heels on the floor.
```

### `barbell_deadlift.png` — Halter deadlift

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, a standard steel barbell loaded with two medium black bumper plates on the floor over her mid-foot, she is hinged down gripping the bar shoulder-width with a flat back, chest up, shins near the bar.
```

### `barbell_rdl.png` — Halter Rumen deadlift

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, standing tall holding a standard steel barbell loaded with two medium black bumper plates at hip level with straight arms, knees soft.
```

### `barbell_row.png` — Halter eğilerek çekiş

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, hinged forward about 45 degrees with a flat back and bent knees, holding a standard steel barbell loaded with two medium black bumper plates hanging below her shoulders with straight arms.
```

### `barbell_floor_press.png` — Halter yer presi

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, lying on her back on a mat, knees bent, holding a standard steel barbell loaded with two medium black bumper plates above her chest with straight arms.
```

### `barbell_glute_bridge.png` — Halterli köprü

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, lying on her back on a mat, knees bent, a standard steel barbell loaded with two medium black bumper plates resting across her hip crease with a folded towel under the bar, hands holding the bar.
```

### `barbell_curl.png` — Halter curl

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: front view, standing tall holding a standard steel barbell loaded with two medium black bumper plates (light plates) at her thighs with an underhand shoulder-width grip.
```

## 2. Bitiş pozları (hareketi canlandırır)

Önce en çok kullanılanlardan başla; her eklenen hareket hemen canlanır. Referans olarak o hareketin **kendi**
başlangıç görselini ekle (`assets/evenly/exercises/<id>.webp`), sonra istemi yapıştır.

Durum: 63/81 tekrarlı hareketin bitiş pozu var (tutuş, esneme ve nefes hareketleri tek pozla kalır).

### `dumbbell_floor_press_b.png` — Dambıl yer presi

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: dumbbells pressed straight up above her chest, arms extended. Anatomically correct, no text, no logos.
```

### `dumbbell_reverse_lunge_b.png` — Dambıllı geri lunge

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Step one leg back and bend both knees.. Anatomically correct, no text, no logos.
```

### `dumbbell_split_squat_b.png` — Dambıllı split squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower your back knee toward the floor.. Anatomically correct, no text, no logos.
```

### `dumbbell_sumo_squat_b.png` — Dambıllı sumo squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower your hips, knees opening in line with your toes.. Anatomically correct, no text, no logos.
```

### `dumbbell_glute_bridge_b.png` — Dambıllı köprü

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Push through your heels to lift your hips.. Anatomically correct, no text, no logos.
```

### `dumbbell_single_leg_rdl_b.png` — Dambıllı tek bacak Rumen deadlift

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Hinge at the hips; the free leg reaches back as the dumbbell lowers.. Anatomically correct, no text, no logos.
```

### `dumbbell_lateral_raise_b.png` — Yana kaldırış

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Raise your arms out to the side up to shoulder height.. Anatomically correct, no text, no logos.
```

### `dumbbell_reverse_fly_b.png` — Dambıllı ters açış

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Open your arms out to the side, drawing your shoulder blades together.. Anatomically correct, no text, no logos.
```

### `dumbbell_biceps_curl_b.png` — Biceps curl

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Curl the dumbbells toward your shoulders without moving your elbows.. Anatomically correct, no text, no logos.
```

### `dumbbell_lying_triceps_extension_b.png` — Yerde triceps açış

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: elbows bent, dumbbells lowered beside her head, upper arms still vertical. Anatomically correct, no text, no logos.
```

### `dumbbell_thruster_b.png` — Dambıllı thruster

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Squat down.. Anatomically correct, no text, no logos.
```

### `dumbbell_calf_raise_b.png` — Dambıllı parmak ucu yükselme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Rise onto your toes.. Anatomically correct, no text, no logos.
```

### `barbell_deadlift_b.png` — Halter deadlift

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: standing fully upright holding the barbell at her thighs, hips and knees locked, shoulders back. Anatomically correct, no text, no logos.
```

### `barbell_rdl_b.png` — Halter Rumen deadlift

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Push your hips back and slide the bar down your legs until the hamstrings stretch.. Anatomically correct, no text, no logos.
```

### `barbell_row_b.png` — Halter eğilerek çekiş

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Pull the bar toward your belly, squeezing your shoulder blades.. Anatomically correct, no text, no logos.
```

### `barbell_floor_press_b.png` — Halter yer presi

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: elbows lowered to touch the floor, bar just above her chest. Anatomically correct, no text, no logos.
```

### `barbell_glute_bridge_b.png` — Halterli köprü

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: hips lifted so her body forms a straight line from knees to shoulders, bar still on her hip crease. Anatomically correct, no text, no logos.
```

### `barbell_curl_b.png` — Halter curl

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Curl it toward your shoulders without moving your elbows.. Anatomically correct, no text, no logos.
```
