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

## 1. Eksik başlangıç görselleri (5)

### `towel_pull_apart.png` — Havlu açma (izometrik)

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: standing tall, holding a rolled bath towel taut by both ends, arms straight in front at chest height.
```

### `prone_elbow_row.png` — Yüzüstü dirsek kürek

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: lying face down on a mat, forehead resting on a folded towel, elbows bent with hands on the floor beside the shoulders.
```

### `seated_towel_row.png` — Havlulu oturarak kürek

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: sitting on a mat with legs straight forward, a towel looped around the soles of her feet, holding both ends with arms extended.
```

### `wall_plank.png` — Duvarda plank

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, standing one step from a wall with forearms resting on the wall at shoulder height, body in a straight line from head to heels.
```

### `standing_bird_dog.png` — Ayakta kuş-köpek

```
Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named. Pose: side view, standing tall beside a chair, one hand lightly on the chair back, feet hip-width.
```

## 2. Bitiş pozları (hareketi canlandırır)

Önce en çok kullanılanlardan başla; her eklenen hareket hemen canlanır. Referans olarak o hareketin **kendi**
başlangıç görselini ekle (`assets/evenly/exercises/<id>.webp`), sonra istemi yapıştır.

Durum: 0/63 tekrarlı hareketin bitiş pozu var (tutuş, esneme ve nefes hareketleri tek pozla kalır).

### `jump_squat_b.png` — Sıçramalı squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Jump up explosively.. Anatomically correct, no text, no logos.
```

### `step_back_burpee_b.png` — Adımlı burpee

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Step feet back one at a time into a plank.. Anatomically correct, no text, no logos.
```

### `burpee_b.png` — Burpee

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Jump feet back to a plank.. Anatomically correct, no text, no logos.
```

### `box_squat_b.png` — Sandalyeye dokunarak squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Send hips back and lightly touch the seat.. Anatomically correct, no text, no logos.
```

### `squat_b.png` — Squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: bottom of the squat, thighs near parallel, heels down, chest up, arms reaching forward. Anatomically correct, no text, no logos.
```

### `sumo_squat_b.png` — Sumo squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Bend knees in line with toes and lower.. Anatomically correct, no text, no logos.
```

### `tempo_squat_b.png` — Tempolu squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower slowly over four seconds.. Anatomically correct, no text, no logos.
```

### `goblet_squat_b.png` — Dambılla goblet squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Squat until elbows reach inside your knees.. Anatomically correct, no text, no logos.
```

### `split_squat_b.png` — Sabit lunge

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower the back knee toward the floor.. Anatomically correct, no text, no logos.
```

### `reverse_lunge_b.png` — Geri lunge

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Step back and bend both knees.. Anatomically correct, no text, no logos.
```

### `side_lunge_b.png` — Yan lunge

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Step wide to the side, bend that knee, keep the other leg straight.. Anatomically correct, no text, no logos.
```

### `bulgarian_split_squat_b.png` — Bulgar squat

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Bend the front knee to lower.. Anatomically correct, no text, no logos.
```

### `glute_bridge_b.png` — Kalça köprüsü

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Squeeze glutes to lift your hips.. Anatomically correct, no text, no logos.
```

### `single_leg_glute_bridge_b.png` — Tek bacak köprü

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Drive through the planted heel to lift.. Anatomically correct, no text, no logos.
```

### `standing_hip_extension_b.png` — Ayakta kalça açma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Extend one straight leg back.. Anatomically correct, no text, no logos.
```

### `calf_raise_b.png` — Topuk kaldırma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Rise onto the balls of your feet.. Anatomically correct, no text, no logos.
```

### `dumbbell_rdl_b.png` — Dambılla Rumen deadlift

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Push hips back and slide weights down your legs.. Anatomically correct, no text, no logos.
```

### `wall_push_up_b.png` — Duvar şınavı

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Bring your chest toward the wall.. Anatomically correct, no text, no logos.
```

### `incline_push_up_b.png` — Sandalyede şınav

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower your chest toward it.. Anatomically correct, no text, no logos.
```

### `knee_push_up_b.png` — Dizler yerde şınav

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower your chest.. Anatomically correct, no text, no logos.
```

### `push_up_b.png` — Şınav

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower until your chest nears the floor.. Anatomically correct, no text, no logos.
```

### `decline_push_up_b.png` — Ayaklar yüksekte şınav

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower your chest.. Anatomically correct, no text, no logos.
```

### `pike_push_up_b.png` — Pike şınav

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lower your head between your hands.. Anatomically correct, no text, no logos.
```

### `chair_dip_b.png` — Sandalyede dips

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Slide forward and lower until elbows are about 90 degrees.. Anatomically correct, no text, no logos.
```

### `band_row_b.png` — Bantla çekiş

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Pull elbows back, squeezing shoulder blades.. Anatomically correct, no text, no logos.
```

### `dumbbell_row_b.png` — Dambılla çekiş

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Pull the dumbbell toward your hip.. Anatomically correct, no text, no logos.
```

### `dumbbell_shoulder_press_b.png` — Dambılla omuz pres

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Press overhead.. Anatomically correct, no text, no logos.
```

### `band_pull_apart_b.png` — Bant açma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Pull it apart toward your chest.. Anatomically correct, no text, no logos.
```

### `superman_b.png` — Süperman

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lift arms and legs slightly.. Anatomically correct, no text, no logos.
```

### `ytw_raise_b.png` — Y-T-W kaldırma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Make Y, T and W shapes with your arms in turn.. Anatomically correct, no text, no logos.
```

### `dead_bug_b.png` — Ölü böcek

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Slowly extend one arm and the opposite leg.. Anatomically correct, no text, no logos.
```

### `bird_dog_b.png` — Kuş-köpek

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Reach one arm and the opposite leg.. Anatomically correct, no text, no logos.
```

### `bicycle_crunch_b.png` — Bisiklet mekik

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Rotate elbow toward the opposite knee as the other leg extends.. Anatomically correct, no text, no logos.
```

### `leg_raise_b.png` — Bacak kaldırma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Raise your legs; bend your knees if it's hard.. Anatomically correct, no text, no logos.
```

### `shoulder_tap_b.png` — Omuz dokunuşu

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Tap the opposite shoulder with one hand.. Anatomically correct, no text, no logos.
```

### `plank_to_push_up_b.png` — Plank'tan şınav pozisyonu

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Press up to a high plank one hand at a time.. Anatomically correct, no text, no logos.
```

### `standing_side_crunch_b.png` — Ayakta yan karın

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lift your knee to the side and bring the same elbow toward it.. Anatomically correct, no text, no logos.
```

### `pallof_press_b.png` — Bantla Pallof press

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Press it straight out, resisting rotation.. Anatomically correct, no text, no logos.
```

### `neck_side_bend_b.png` — Boyun yana eğme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Slowly lower your ear toward the same shoulder.. Anatomically correct, no text, no logos.
```

### `chin_tuck_b.png` — Çene içe çekme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Glide your head straight back, making a double chin.. Anatomically correct, no text, no logos.
```

### `neck_rotation_b.png` — Boyun döndürme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Slowly turn your head to look over one shoulder.. Anatomically correct, no text, no logos.
```

### `scapular_retraction_b.png` — Kürek kemiği sıkıştırma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Draw shoulder blades together and down.. Anatomically correct, no text, no logos.
```

### `wall_angel_b.png` — Duvar meleği

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Bring your lower back and head toward the wall, arms in a W.. Anatomically correct, no text, no logos.
```

### `seated_thoracic_rotation_b.png` — Oturarak gövde döndürme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Slowly rotate your torso to one side, hips still.. Anatomically correct, no text, no logos.
```

### `standing_trunk_rotation_b.png` — Ayakta gövde döndürme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Slowly rotate your torso to one side.. Anatomically correct, no text, no logos.
```

### `open_book_b.png` — Açılan kitap

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Open the top arm toward the ceiling and behind you.. Anatomically correct, no text, no logos.
```

### `cat_cow_b.png` — Kedi-deve

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Exhale and round your back, tuck your head.. Anatomically correct, no text, no logos.
```

### `seated_cat_cow_b.png` — Oturarak kedi-deve

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Exhale and round your back.. Anatomically correct, no text, no logos.
```

### `thoracic_extension_chair_b.png` — Sandalyede sırt açma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Extend your upper back over the chair.. Anatomically correct, no text, no logos.
```

### `hip_circles_b.png` — Kalça çevirme

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lift your knee and draw wide circles from the hip.. Anatomically correct, no text, no logos.
```

### `pelvic_tilt_b.png` — Pelvik tilt

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Gently press your lower back down, tilting the pelvis.. Anatomically correct, no text, no logos.
```

### `standing_pelvic_tilt_b.png` — Duvarda pelvik tilt

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Flatten your lower back toward the wall.. Anatomically correct, no text, no logos.
```

### `hip_hinge_drill_b.png` — Kalça menteşesi

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Push hips back and tip forward with a flat back.. Anatomically correct, no text, no logos.
```

### `heel_toe_walk_b.png` — Topuk-burun yürüyüşü

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Place each heel right in front of the other toes.. Anatomically correct, no text, no logos.
```

### `single_leg_rdl_b.png` — Tek bacak menteşe

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Hinge forward as the other leg reaches back.. Anatomically correct, no text, no logos.
```

### `clock_reach_b.png` — Saat uzanışı

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Tap the other foot forward, to the side and back.. Anatomically correct, no text, no logos.
```

### `sit_to_stand_b.png` — Sandalyeden kalkma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lean slightly forward and stand without using your hands.. Anatomically correct, no text, no logos.
```

### `floor_to_stand_b.png` — Yerden kalkma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Come onto your knees, then one knee.. Anatomically correct, no text, no logos.
```

### `pick_up_hinge_b.png` — Yerden nesne alma

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Push hips back and bend knees to lower.. Anatomically correct, no text, no logos.
```

### `towel_pull_apart_b.png` — Havlu açma (izometrik)

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Pull outward as if to tear it, drawing your shoulder blades together.. Anatomically correct, no text, no logos.
```

### `prone_elbow_row_b.png` — Yüzüstü dirsek kürek

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Lift your elbows and draw them back toward your ribs.. Anatomically correct, no text, no logos.
```

### `seated_towel_row_b.png` — Havlulu oturarak kürek

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Hold the ends and pull your elbows back while your feet push against the towel.. Anatomically correct, no text, no logos.
```

### `standing_bird_dog_b.png` — Ayakta kuş-köpek

```
Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. Change only the body position to the END of this movement: Reach one arm forward and the opposite leg back without moving your trunk.. Anatomically correct, no text, no logos.
```
