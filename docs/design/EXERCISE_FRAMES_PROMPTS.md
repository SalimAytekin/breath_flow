# Hareket pozları — ChatGPT promptları

Bu dosya `tool/content/build_frame_prompts.py` ile üretilir.

## Nasıl yapılır

1. Her satırda **ekte verilecek** ilk görsel yazıyor. O dosyayı ChatGPT'ye yükle ve promptu yapıştır.
2. Kişi ve kıyafet ilk görselle aynı olmalı. Farklı çıkarsa "same person and same outfit as the attached photo" diye tekrar iste.
3. Gelen görseli **tablodaki adla** `assets/evenly/exercises/` klasörüne kaydet (PNG olabilir, ör. `plank_b.png`).
4. Hepsi bitince bana söyle: `python tool/content/import_exercise_frames.py` ile 1440×1080 WebP'ye çeviririm.
5. Uygulama pozları sırayla oynatır: `ad.webp` → `_b` → `_c` → `_d` → başa döner. Bir ek eksikse sonrakiler gösterilmez.

Hepsinde ilk görseldeki kadın ve aynı yeşil atlet / tayt kombini var; arka plan gri stüdyo.

## Liste (44 görsel)

| # | Kaydedilecek dosya | Hareket | ChatGPT'ye eklenecek görsel |
|---|---|---|---|
| 1 | `assets/evenly/exercises/march_in_place_b.png` | Yerinde yürüyüş | `march_in_place.webp` |
| 2 | `assets/evenly/exercises/step_jack_b.png` | Adımlı jack | `step_jack.webp` |
| 3 | `assets/evenly/exercises/jumping_jack_b.png` | Jumping jack | `jumping_jack.webp` |
| 4 | `assets/evenly/exercises/high_knees_b.png` | Yüksek diz | `high_knees.webp` |
| 5 | `assets/evenly/exercises/butt_kicks_b.png` | Topuk vuruşu | `butt_kicks.webp` |
| 6 | `assets/evenly/exercises/standing_knee_drive_b.png` | Ayakta diz çekme | `standing_knee_drive.webp` |
| 7 | `assets/evenly/exercises/incline_mountain_climber_b.png` | Sandalyede dağcı | `incline_mountain_climber.webp` |
| 8 | `assets/evenly/exercises/mountain_climber_b.png` | Dağcı | `mountain_climber.webp` |
| 9 | `assets/evenly/exercises/skater_step_b.png` | Patenci adımı | `skater_step.webp` |
| 10 | `assets/evenly/exercises/skater_jump_b.png` | Patenci sıçrayışı | `skater_jump.webp` |
| 11 | `assets/evenly/exercises/plank_jack_b.png` | Plank jack | `plank_jack.webp` |
| 12 | `assets/evenly/exercises/shadow_boxing_b.png` | Gölge boks | `shadow_boxing.webp` |
| 13 | `assets/evenly/exercises/fast_feet_b.png` | Hızlı ayaklar | `fast_feet.webp` |
| 14 | `assets/evenly/exercises/wall_sit_b.png` | Duvarda oturma | `wall_sit.webp` |
| 15 | `assets/evenly/exercises/incline_plank_b.png` | Sandalyede plank | `incline_plank.webp` |
| 16 | `assets/evenly/exercises/plank_b.png` | Plank | `plank.webp` |
| 17 | `assets/evenly/exercises/side_plank_b.png` | Yan plank | `side_plank.webp` |
| 18 | `assets/evenly/exercises/wall_plank_b.png` | Duvarda plank | `wall_plank.webp` |
| 19 | `assets/evenly/exercises/shoulder_roll_b.png` | Omuz çevirme | `shoulder_roll.webp` |
| 20 | `assets/evenly/exercises/shoulder_roll_c.png` | Omuz çevirme | `shoulder_roll.webp` |
| 21 | `assets/evenly/exercises/ankle_circles_b.png` | Ayak bileği çevirme | `ankle_circles.webp` |
| 22 | `assets/evenly/exercises/arm_circles_b.png` | Kol çevirme | `arm_circles.webp` |
| 23 | `assets/evenly/exercises/wrist_mobility_b.png` | Bilek açma | `wrist_mobility.webp` |
| 24 | `assets/evenly/exercises/doorway_chest_stretch_b.png` | Kapıda göğüs esnetme | `doorway_chest_stretch.webp` |
| 25 | `assets/evenly/exercises/upper_trap_stretch_b.png` | Boyun-omuz esnetme | `upper_trap_stretch.webp` |
| 26 | `assets/evenly/exercises/hamstring_stretch_b.png` | Arka bacak esnetme | `hamstring_stretch.webp` |
| 27 | `assets/evenly/exercises/hip_flexor_stretch_b.png` | Kalça önü esnetme | `hip_flexor_stretch.webp` |
| 28 | `assets/evenly/exercises/figure_four_stretch_b.png` | Oturarak dört figürü | `figure_four_stretch.webp` |
| 29 | `assets/evenly/exercises/childs_pose_b.png` | Çocuk pozu | `childs_pose.webp` |
| 30 | `assets/evenly/exercises/standing_quad_stretch_b.png` | Ayakta ön bacak esnetme | `standing_quad_stretch.webp` |
| 31 | `assets/evenly/exercises/calf_stretch_b.png` | Baldır esnetme | `calf_stretch.webp` |
| 32 | `assets/evenly/exercises/side_bend_stretch_b.png` | Yana uzanma | `side_bend_stretch.webp` |
| 33 | `assets/evenly/exercises/seated_forward_fold_b.png` | Oturarak öne eğilme | `seated_forward_fold.webp` |
| 34 | `assets/evenly/exercises/single_leg_stand_b.png` | Tek ayak denge (destekli) | `single_leg_stand.webp` |
| 35 | `assets/evenly/exercises/tandem_stance_b.png` | Tandem duruş | `tandem_stance.webp` |
| 36 | `assets/evenly/exercises/seated_march_b.png` | Oturarak yürüyüş | `seated_march.webp` |
| 37 | `assets/evenly/exercises/farmer_carry_march_b.png` | Dambılla yerinde taşıma | `farmer_carry_march.webp` |
| 38 | `assets/evenly/exercises/dumbbell_suitcase_carry_b.png` | Tek elle taşıma | `dumbbell_suitcase_carry.webp` |
| 39 | `assets/evenly/exercises/burpee_c.png` | Burpee | `burpee.webp` |
| 40 | `assets/evenly/exercises/step_back_burpee_c.png` | Adımlı burpee | `step_back_burpee.webp` |
| 41 | `assets/evenly/exercises/dumbbell_thruster_c.png` | Dambıllı thruster | `dumbbell_thruster.webp` |
| 42 | `assets/evenly/exercises/plank_to_push_up_c.png` | Plank'tan şınav pozisyonu | `plank_to_push_up.webp` |
| 43 | `assets/evenly/exercises/floor_to_stand_c.png` | Yerden kalkma | `floor_to_stand.webp` |
| 44 | `assets/evenly/exercises/floor_to_stand_d.png` | Yerden kalkma | `floor_to_stand.webp` |

Nefes egzersizleri (diyafram, kutu, uzun nefes veriş) listede yok: iki fotoğraf arasında fark görünmez; uygulamada onlar için nefes animasyonu var.

## Promptlar

### 1. march_in_place_b — Yerinde yürüyüş

Ekle: `assets/evenly/exercises/march_in_place.webp`  
Kaydet: `assets/evenly/exercises/march_in_place_b.png`

```
I am attaching a photo (march_in_place.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image of the attached pose: the OTHER knee lifted to hip height, the standing leg switched, arms swapped (the opposite arm forward).
Exercise: March in place. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 2. step_jack_b — Adımlı jack

Ekle: `assets/evenly/exercises/step_jack.webp`  
Kaydet: `assets/evenly/exercises/step_jack_b.png`

```
I am attaching a photo (step_jack.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing tall, feet together, arms relaxed down by her sides.
Exercise: Step jack. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 3. jumping_jack_b — Jumping jack

Ekle: `assets/evenly/exercises/jumping_jack.webp`  
Kaydet: `assets/evenly/exercises/jumping_jack_b.png`

```
I am attaching a photo (jumping_jack.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: feet together, arms down by her sides, landing softly.
Exercise: Jumping jack. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 4. high_knees_b — Yüksek diz

Ekle: `assets/evenly/exercises/high_knees.webp`  
Kaydet: `assets/evenly/exercises/high_knees_b.png`

```
I am attaching a photo (high_knees.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: the OTHER knee driven up to hip height, arms swapped as in running.
Exercise: High knees. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 5. butt_kicks_b — Topuk vuruşu

Ekle: `assets/evenly/exercises/butt_kicks.webp`  
Kaydet: `assets/evenly/exercises/butt_kicks_b.png`

```
I am attaching a photo (butt_kicks.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: the OTHER heel kicked up toward the glute, arms swapped as in running.
Exercise: Butt kicks. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 6. standing_knee_drive_b — Ayakta diz çekme

Ekle: `assets/evenly/exercises/standing_knee_drive.webp`  
Kaydet: `assets/evenly/exercises/standing_knee_drive_b.png`

```
I am attaching a photo (standing_knee_drive.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: one foot stepped back on the toes, both arms reaching straight overhead, body long and tall.
Exercise: Standing knee drive. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 7. incline_mountain_climber_b — Sandalyede dağcı

Ekle: `assets/evenly/exercises/incline_mountain_climber.webp`  
Kaydet: `assets/evenly/exercises/incline_mountain_climber_b.png`

```
I am attaching a photo (incline_mountain_climber.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: same hands on the chair seat, the OTHER knee driven toward the chest while the first leg is extended straight back; hips level with shoulders.
Exercise: Incline mountain climber. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 8. mountain_climber_b — Dağcı

Ekle: `assets/evenly/exercises/mountain_climber.webp`  
Kaydet: `assets/evenly/exercises/mountain_climber_b.png`

```
I am attaching a photo (mountain_climber.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: same high plank, the OTHER knee driven toward the chest while the first leg is extended straight back; back flat.
Exercise: Mountain climber. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 9. skater_step_b — Patenci adımı

Ekle: `assets/evenly/exercises/skater_step.webp`  
Kaydet: `assets/evenly/exercises/skater_step_b.png`

```
I am attaching a photo (skater_step.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: a wide step to the OTHER side, the first leg sweeping diagonally behind, arms swinging the other way.
Exercise: Skater step. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 10. skater_jump_b — Patenci sıçrayışı

Ekle: `assets/evenly/exercises/skater_jump.webp`  
Kaydet: `assets/evenly/exercises/skater_jump_b.png`

```
I am attaching a photo (skater_jump.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: landing on the OTHER foot after the sideways leap, the free leg behind, arms swapped.
Exercise: Skater jump. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 11. plank_jack_b — Plank jack

Ekle: `assets/evenly/exercises/plank_jack.webp`  
Kaydet: `assets/evenly/exercises/plank_jack_b.png`

```
I am attaching a photo (plank_jack.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: same high plank with straight arms, but the feet jumped WIDE apart (wider than the hips); hips stay level.
Exercise: Plank jack. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 12. shadow_boxing_b — Gölge boks

Ekle: `assets/evenly/exercises/shadow_boxing.webp`  
Kaydet: `assets/evenly/exercises/shadow_boxing_b.png`

```
I am attaching a photo (shadow_boxing.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the OTHER arm punching straight forward, the first fist pulled back to guard the chin, torso rotated slightly the other way.
Exercise: Shadow boxing. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 13. fast_feet_b — Hızlı ayaklar

Ekle: `assets/evenly/exercises/fast_feet.webp`  
Kaydet: `assets/evenly/exercises/fast_feet_b.png`

```
I am attaching a photo (fast_feet.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: same athletic half-squat, the OTHER foot lifted a few centimeters off the floor, mid quick step.
Exercise: Fast feet. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 14. wall_sit_b — Duvarda oturma

Ekle: `assets/evenly/exercises/wall_sit.webp`  
Kaydet: `assets/evenly/exercises/wall_sit_b.png`

```
I am attaching a photo (wall_sit.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing upright with her back flat against the wall, feet one step forward, knees only slightly bent.
Exercise: Wall sit. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 15. incline_plank_b — Sandalyede plank

Ekle: `assets/evenly/exercises/incline_plank.webp`  
Kaydet: `assets/evenly/exercises/incline_plank_b.png`

```
I am attaching a photo (incline_plank.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing close to the chair, hands on the chair seat, feet together under her hips, about to step back.
Exercise: Incline plank. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 16. plank_b — Plank

Ekle: `assets/evenly/exercises/plank.webp`  
Kaydet: `assets/evenly/exercises/plank_b.png`

```
I am attaching a photo (plank.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: on the mat on forearms and knees, elbows under shoulders, knees on the mat, before lifting into the plank.
Exercise: Plank. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 17. side_plank_b — Yan plank

Ekle: `assets/evenly/exercises/side_plank.webp`  
Kaydet: `assets/evenly/exercises/side_plank_b.png`

```
I am attaching a photo (side_plank.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: lying on her side on the mat, elbow under shoulder, knees bent, hips resting on the mat.
Exercise: Side plank. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 18. wall_plank_b — Duvarda plank

Ekle: `assets/evenly/exercises/wall_plank.webp`  
Kaydet: `assets/evenly/exercises/wall_plank_b.png`

```
I am attaching a photo (wall_plank.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing upright facing the wall one step away, forearms just placed on the wall at shoulder height, feet under the hips, body vertical.
Exercise: Wall plank. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 19. shoulder_roll_b — Omuz çevirme

Ekle: `assets/evenly/exercises/shoulder_roll.webp`  
Kaydet: `assets/evenly/exercises/shoulder_roll_b.png`

```
I am attaching a photo (shoulder_roll.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: both shoulders shrugged up toward her ears, arms hanging loose.
Exercise: Shoulder roll. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 20. shoulder_roll_c — Omuz çevirme

Ekle: `assets/evenly/exercises/shoulder_roll.webp`  
Kaydet: `assets/evenly/exercises/shoulder_roll_c.png`

```
I am attaching a photo (shoulder_roll.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: both shoulders rolled back and down, shoulder blades drawn together, chest open, arms hanging loose.
Exercise: Shoulder roll. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 21. ankle_circles_b — Ayak bileği çevirme

Ekle: `assets/evenly/exercises/ankle_circles.webp`  
Kaydet: `assets/evenly/exercises/ankle_circles_b.png`

```
I am attaching a photo (ankle_circles.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: same lifted foot, but the ankle at the opposite point of the circle: toes pulled up toward the shin and turned outward.
Exercise: Ankle circles. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 22. arm_circles_b — Kol çevirme

Ekle: `assets/evenly/exercises/arm_circles.webp`  
Kaydet: `assets/evenly/exercises/arm_circles_b.png`

```
I am attaching a photo (arm_circles.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: arms still straight out to the sides, now at the top of the small circle, hands slightly above shoulder height, palms down.
Exercise: Arm circles. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 23. wrist_mobility_b — Bilek açma

Ekle: `assets/evenly/exercises/wrist_mobility.webp`  
Kaydet: `assets/evenly/exercises/wrist_mobility_b.png`

```
I am attaching a photo (wrist_mobility.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: both arms straight in front at shoulder height, wrists bent so the fingers point down toward the floor.
Exercise: Wrist mobility. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 24. doorway_chest_stretch_b — Kapıda göğüs esnetme

Ekle: `assets/evenly/exercises/doorway_chest_stretch.webp`  
Kaydet: `assets/evenly/exercises/doorway_chest_stretch_b.png`

```
I am attaching a photo (doorway_chest_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing in the doorway with forearms on the door frame at shoulder height, feet side by side, torso upright, before stepping forward.
Exercise: Doorway chest stretch. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 25. upper_trap_stretch_b — Boyun-omuz esnetme

Ekle: `assets/evenly/exercises/upper_trap_stretch.webp`  
Kaydet: `assets/evenly/exercises/upper_trap_stretch_b.png`

```
I am attaching a photo (upper_trap_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: head upright and neutral, eyes forward, one hand resting lightly on top of the head, the other arm relaxed by her side.
Exercise: Upper trap stretch. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 26. hamstring_stretch_b — Arka bacak esnetme

Ekle: `assets/evenly/exercises/hamstring_stretch.webp`  
Kaydet: `assets/evenly/exercises/hamstring_stretch_b.png`

```
I am attaching a photo (hamstring_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: the same heel on the chair seat with the leg straight, but standing upright with a tall back, hands on hips, before hinging forward.
Exercise: Hamstring stretch. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 27. hip_flexor_stretch_b — Kalça önü esnetme

Ekle: `assets/evenly/exercises/hip_flexor_stretch.webp`  
Kaydet: `assets/evenly/exercises/hip_flexor_stretch_b.png`

```
I am attaching a photo (hip_flexor_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: same half-kneeling on the mat, torso vertical, hips directly above the back knee, before shifting forward.
Exercise: Hip flexor stretch. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 28. figure_four_stretch_b — Oturarak dört figürü

Ekle: `assets/evenly/exercises/figure_four_stretch.webp`  
Kaydet: `assets/evenly/exercises/figure_four_stretch_b.png`

```
I am attaching a photo (figure_four_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: sitting upright on the chair with the ankle already crossed over the opposite knee, back tall, no forward lean.
Exercise: Seated figure-four. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 29. childs_pose_b — Çocuk pozu

Ekle: `assets/evenly/exercises/childs_pose.webp`  
Kaydet: `assets/evenly/exercises/childs_pose_b.png`

```
I am attaching a photo (childs_pose.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: kneeling on the mat sitting tall on her heels, hands resting on her thighs.
Exercise: Child's pose. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 30. standing_quad_stretch_b — Ayakta ön bacak esnetme

Ekle: `assets/evenly/exercises/standing_quad_stretch.webp`  
Kaydet: `assets/evenly/exercises/standing_quad_stretch_b.png`

```
I am attaching a photo (standing_quad_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing on both feet, one hand on the wall, the other arm by her side.
Exercise: Standing quad stretch. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 31. calf_stretch_b — Baldır esnetme

Ekle: `assets/evenly/exercises/calf_stretch.webp`  
Kaydet: `assets/evenly/exercises/calf_stretch_b.png`

```
I am attaching a photo (calf_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: hands on the wall, feet staggered with the back heel down, body upright before leaning in.
Exercise: Calf stretch. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 32. side_bend_stretch_b — Yana uzanma

Ekle: `assets/evenly/exercises/side_bend_stretch.webp`  
Kaydet: `assets/evenly/exercises/side_bend_stretch_b.png`

```
I am attaching a photo (side_bend_stretch.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: the OTHER arm reaching overhead, leaning slowly to the opposite side.
Exercise: Standing side bend. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 33. seated_forward_fold_b — Oturarak öne eğilme

Ekle: `assets/evenly/exercises/seated_forward_fold.webp`  
Kaydet: `assets/evenly/exercises/seated_forward_fold_b.png`

```
I am attaching a photo (seated_forward_fold.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: sitting upright on the chair, feet flat, hands resting on the thighs.
Exercise: Seated forward fold. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 34. single_leg_stand_b — Tek ayak denge (destekli)

Ekle: `assets/evenly/exercises/single_leg_stand.webp`  
Kaydet: `assets/evenly/exercises/single_leg_stand_b.png`

```
I am attaching a photo (single_leg_stand.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing on both feet next to the wall, one hand lightly on the wall.
Exercise: Supported single-leg stand. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 35. tandem_stance_b — Tandem duruş

Ekle: `assets/evenly/exercises/tandem_stance.webp`  
Kaydet: `assets/evenly/exercises/tandem_stance_b.png`

```
I am attaching a photo (tandem_stance.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: start position: standing with feet hip-width apart next to the wall, one hand on the wall.
Exercise: Tandem stance. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 36. seated_march_b — Oturarak yürüyüş

Ekle: `assets/evenly/exercises/seated_march.webp`  
Kaydet: `assets/evenly/exercises/seated_march_b.png`

```
I am attaching a photo (seated_march.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: the OTHER knee lifted, arms swapped as in walking.
Exercise: Seated march. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 37. farmer_carry_march_b — Dambılla yerinde taşıma

Ekle: `assets/evenly/exercises/farmer_carry_march.webp`  
Kaydet: `assets/evenly/exercises/farmer_carry_march_b.png`

```
I am attaching a photo (farmer_carry_march.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: the mirror image: the OTHER knee lifted, still holding a dumbbell in each hand, torso upright.
Exercise: Farmer carry march. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 38. dumbbell_suitcase_carry_b — Tek elle taşıma

Ekle: `assets/evenly/exercises/dumbbell_suitcase_carry.webp`  
Kaydet: `assets/evenly/exercises/dumbbell_suitcase_carry_b.png`

```
I am attaching a photo (dumbbell_suitcase_carry.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: mid march step: one knee lifted slightly, still holding the single dumbbell in the same hand, torso upright without leaning.
Exercise: Suitcase carry. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 39. burpee_c — Burpee

Ekle: `assets/evenly/exercises/burpee.webp`  
Kaydet: `assets/evenly/exercises/burpee_c.png`

```
I am attaching a photo (burpee.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: deep squat with both hands flat on the floor in front of the feet, feet together, ready to jump back (side view).
Exercise: Burpee. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 40. step_back_burpee_c — Adımlı burpee

Ekle: `assets/evenly/exercises/step_back_burpee.webp`  
Kaydet: `assets/evenly/exercises/step_back_burpee_c.png`

```
I am attaching a photo (step_back_burpee.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: deep squat with both hands flat on the floor in front of the feet, ready to step back (side view).
Exercise: Step-back burpee. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 41. dumbbell_thruster_c — Dambıllı thruster

Ekle: `assets/evenly/exercises/dumbbell_thruster.webp`  
Kaydet: `assets/evenly/exercises/dumbbell_thruster_c.png`

```
I am attaching a photo (dumbbell_thruster.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: standing tall with both arms fully extended overhead, pressing the dumbbells up.
Exercise: Dumbbell thruster. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 42. plank_to_push_up_c — Plank'tan şınav pozisyonu

Ekle: `assets/evenly/exercises/plank_to_push_up.webp`  
Kaydet: `assets/evenly/exercises/plank_to_push_up_c.png`

```
I am attaching a photo (plank_to_push_up.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: forearm plank: both forearms on the floor, elbows under shoulders, body straight.
Exercise: Plank to push-up. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 43. floor_to_stand_c — Yerden kalkma

Ekle: `assets/evenly/exercises/floor_to_stand.webp`  
Kaydet: `assets/evenly/exercises/floor_to_stand_c.png`

```
I am attaching a photo (floor_to_stand.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: tall kneeling on both knees on the mat, torso upright, arms relaxed.
Exercise: Floor to stand. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 44. floor_to_stand_d — Yerden kalkma

Ekle: `assets/evenly/exercises/floor_to_stand.webp`  
Kaydet: `assets/evenly/exercises/floor_to_stand_d.png`

```
I am attaching a photo (floor_to_stand.webp). Create the NEXT FRAME of the same photo shoot.
Keep EVERYTHING identical: the same woman (same face, hair style, skin tone, body), EXACTLY the same clothes and shoes (same colors, same top, same leggings or shorts, same sneakers or barefoot), the same plain grey studio background, the same lighting, the same camera position, angle, distance and lens, and the same props (chair, mat, wall, door frame, dumbbells) in the same place.
Change ONLY her pose: sitting on the mat with knees bent, feet flat, hands on the mat beside the hips.
Exercise: Floor to stand. Full body in frame, feet and hands visible, anatomically correct joints, realistic, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```
