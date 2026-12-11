# Hatalı ve eksik hareket pozları — ChatGPT promptları

Bu dosya `tool/content/build_frame_fixes.py` ile üretilir. Kaynak: `docs/design/EXERCISE_IMAGES_AUDIT.md`.

## Nasıl yapılır

1. **Önce yeniden adlandırmalar** (aşağıdaki tablo): bunları ben `tool/content/reorder_frames.py` ile yaparım; ytw_raise ve clock_reach promptları bu adımdan SONRA verilmeli.
2. Her prompt için **Ekle** satırındaki dosyayı ChatGPT'ye yükle, promptu yapıştır.
3. Gelen görseli **Kaydet** satırındaki yola koy (PNG olabilir). "Yerine geçer" yazanlar eski dosyayı değiştirir: eski `.webp`'yi silme, ben dönüştürürken üzerine yazarım.
4. Kıyafet/kişi ekteki fotoğraftan farklı çıkarsa kabul etme: "same person and exactly the same outfit as the attached photo" diye tekrar iste.
5. Bitince bana söyle: `python tool/content/import_exercise_frames.py` ile 1440×1080 WebP'ye çeviririm.

**Kıyafet uyumu:** Bir hareketin ilk görseli korunuyorsa diğer pozlar ondan üretilir (aynı kişi, aynı yeşil üst, aynı tayt rengi). İlk görsel de yenileniyorsa hepsi aynı ekten üretilir; önce ilk görseli üret, sonra diğerlerinde ek olarak **yeni ilk görseli** kullan.

## 1. Yeniden adlandırma / kopyalama (görsel üretilmez)

| Hareket | Yeni sıra |
|---|---|
| `step_back_burpee` | a=ayakta, _b=çömelme, _c=plank, _d=çömelme (kopya) |
| `burpee` | a=zıplama, _b=çömelme, _c=plank, _d=çömelme (kopya) |
| `floor_to_stand` | a=yerde oturma, _b=dik diz, _c=yarım diz, _d=ayakta |
| `plank_to_push_up` | a=dirsek plank, _b=geçiş, _c=yüksek plank, _d=geçiş (kopya) |
| `ytw_raise` | kolaj (eski a) silinir; eski _b (başlangıç) a olur |
| `clock_reach` | kolaj (eski a) silinir; eski _b (başlangıç) a olur |
| `neck_side_bend` | _d = _b (nötr) kopyası, _c üretilince |
| `seated_thoracic_rotation` | _d = _b (orta) kopyası, _c üretilince |
| `standing_trunk_rotation` | _d = _b (orta) kopyası, _c üretilince |
| `neck_rotation` | _d = _b (önde) kopyası, _c üretilince |
| `side_lunge` | _d = _b (ayakta) kopyası, _c üretilince |

## 2. Üretilecek görseller (51)

| # | Kaydedilecek dosya | Durum | Hareket | ChatGPT'ye eklenecek görsel | Neden |
|---|---|---|---|---|---|
| 1 | `assets/evenly/exercises/shadow_boxing_b.png` | Yerine geçer | Gölge boks | `shadow_boxing.webp` | İki pozda aynı kol yumruk atıyordu |
| 2 | `assets/evenly/exercises/sumo_squat_b.png` | Yerine geçer | Sumo squat | `sumo_squat.webp` | _b yandan çekilmiş ve tayt rengi farklı |
| 3 | `assets/evenly/exercises/side_lunge_c.png` | Yeni | Yan lunge | `side_lunge.webp` | Diğer taraf yok |
| 4 | `assets/evenly/exercises/incline_push_up_b.png` | Yerine geçer | Sandalyede şınav | `incline_push_up.webp` | _b'de farklı sandalye ve açı |
| 5 | `assets/evenly/exercises/band_row.png` | Yerine geçer | Bantla çekiş | `band_row.webp` | Bant talimattaki gibi önde sabitlenmemiş, ayak altında |
| 6 | `assets/evenly/exercises/band_row_b.png` | Yerine geçer | Bantla çekiş | `band_row.webp (yeni üretilen ilk görsel)` |  |
| 7 | `assets/evenly/exercises/plank.png` | Yerine geçer | Plank | `plank_b.webp` | Talimat dirsek plankı, ilk poz düz kollu |
| 8 | `assets/evenly/exercises/shoulder_tap_b.png` | Yerine geçer | Omuz dokunuşu | `shoulder_tap.webp` | İki pozda aynı el dokunuyordu |
| 9 | `assets/evenly/exercises/neck_side_bend_c.png` | Yeni | Boyun yana eğme | `neck_side_bend.webp` | Diğer taraf yok |
| 10 | `assets/evenly/exercises/chin_tuck.png` | Yerine geçer | Çene içe çekme | `chin_tuck.webp` | Önden çekilmiş; hareket görünmüyor; talimat oturarak |
| 11 | `assets/evenly/exercises/chin_tuck_b.png` | Yerine geçer | Çene içe çekme | `chin_tuck.webp (yeni üretilen ilk görsel)` |  |
| 12 | `assets/evenly/exercises/neck_rotation.png` | Yerine geçer | Boyun döndürme | `neck_rotation_b.webp` | Dönme görünmüyordu |
| 13 | `assets/evenly/exercises/neck_rotation_c.png` | Yeni | Boyun döndürme | `neck_rotation.webp (yeni üretilen ilk görsel)` |  |
| 14 | `assets/evenly/exercises/shoulder_roll.png` | Yerine geçer | Omuz çevirme | `shoulder_roll.webp` | Önden farklar seçilmiyordu |
| 15 | `assets/evenly/exercises/shoulder_roll_b.png` | Yerine geçer | Omuz çevirme | `shoulder_roll.webp (yeni üretilen ilk görsel)` |  |
| 16 | `assets/evenly/exercises/shoulder_roll_c.png` | Yerine geçer | Omuz çevirme | `shoulder_roll.webp (yeni üretilen ilk görsel)` |  |
| 17 | `assets/evenly/exercises/scapular_retraction.png` | Yerine geçer | Kürek kemiği sıkıştırma | `scapular_retraction.webp` | Önden kürek kemiği hareketi görünmüyor |
| 18 | `assets/evenly/exercises/scapular_retraction_b.png` | Yerine geçer | Kürek kemiği sıkıştırma | `scapular_retraction.webp (yeni üretilen ilk görsel)` |  |
| 19 | `assets/evenly/exercises/seated_thoracic_rotation_c.png` | Yeni | Oturarak gövde döndürme | `seated_thoracic_rotation.webp` | Diğer taraf yok |
| 20 | `assets/evenly/exercises/standing_trunk_rotation_c.png` | Yeni | Ayakta gövde döndürme | `standing_trunk_rotation.webp` | Diğer taraf yok |
| 21 | `assets/evenly/exercises/hip_circles_c.png` | Yeni | Kalça çevirme | `hip_circles.webp` | Daire 2 pozla anlaşılmıyor |
| 22 | `assets/evenly/exercises/hip_circles_d.png` | Yeni | Kalça çevirme | `hip_circles.webp` |  |
| 23 | `assets/evenly/exercises/ankle_circles_c.png` | Yeni | Ayak bileği çevirme | `ankle_circles.webp` | Daire 2 pozla anlaşılmıyor |
| 24 | `assets/evenly/exercises/ankle_circles_d.png` | Yeni | Ayak bileği çevirme | `ankle_circles.webp` |  |
| 25 | `assets/evenly/exercises/arm_circles.png` | Yerine geçer | Kol çevirme | `arm_circles_b.webp` | İlk pozda hareket çizgileri var, diğerinde yok |
| 26 | `assets/evenly/exercises/arm_circles_c.png` | Yeni | Kol çevirme | `arm_circles.webp (yeni üretilen ilk görsel)` |  |
| 27 | `assets/evenly/exercises/wrist_mobility.png` | Yerine geçer | Bilek açma | `wrist_mobility.webp` | Bilek boydan çekimde seçilmiyor |
| 28 | `assets/evenly/exercises/wrist_mobility_b.png` | Yerine geçer | Bilek açma | `wrist_mobility.webp (yeni üretilen ilk görsel)` |  |
| 29 | `assets/evenly/exercises/wrist_mobility_c.png` | Yeni | Bilek açma | `wrist_mobility.webp (yeni üretilen ilk görsel)` |  |
| 30 | `assets/evenly/exercises/doorway_chest_stretch.png` | Yerine geçer | Kapıda göğüs esnetme | `doorway_chest_stretch.webp` | Önden öne adım görünmüyor |
| 31 | `assets/evenly/exercises/doorway_chest_stretch_b.png` | Yerine geçer | Kapıda göğüs esnetme | `doorway_chest_stretch.webp (yeni üretilen ilk görsel)` |  |
| 32 | `assets/evenly/exercises/hip_flexor_stretch_b.png` | Yerine geçer | Kalça önü esnetme | `hip_flexor_stretch.webp` | İki poz aynı |
| 33 | `assets/evenly/exercises/figure_four_stretch_b.png` | Yerine geçer | Oturarak dört figürü | `figure_four_stretch.webp` | Fark çok küçük |
| 34 | `assets/evenly/exercises/calf_stretch_b.png` | Yerine geçer | Baldır esnetme | `calf_stretch.webp` | İki poz aynı |
| 35 | `assets/evenly/exercises/single_leg_stand_b.png` | Yerine geçer | Tek ayak denge (destekli) | `single_leg_stand.webp` | İki pozda da ayak havada |
| 36 | `assets/evenly/exercises/tandem_stance.png` | Yerine geçer | Tandem duruş | `tandem_stance.webp` | İki poz aynı |
| 37 | `assets/evenly/exercises/tandem_stance_b.png` | Yerine geçer | Tandem duruş | `tandem_stance.webp (yeni üretilen ilk görsel)` |  |
| 38 | `assets/evenly/exercises/heel_toe_walk.png` | Yerine geçer | Topuk-burun yürüyüşü | `heel_toe_walk.webp` | Topuk-parmak görünmüyor |
| 39 | `assets/evenly/exercises/heel_toe_walk_b.png` | Yerine geçer | Topuk-burun yürüyüşü | `heel_toe_walk.webp (yeni üretilen ilk görsel)` |  |
| 40 | `assets/evenly/exercises/clock_reach_b.png` | Yerine geçer | Saat uzanışı | `clock_reach.webp` | İlk görsel kolaj (bu prompttan önce yeniden adlandırma yapılır) |
| 41 | `assets/evenly/exercises/clock_reach_c.png` | Yeni | Saat uzanışı | `clock_reach.webp` |  |
| 42 | `assets/evenly/exercises/clock_reach_d.png` | Yeni | Saat uzanışı | `clock_reach.webp` |  |
| 43 | `assets/evenly/exercises/ytw_raise_b.png` | Yerine geçer | Y-T-W kaldırma | `ytw_raise.webp` | İlk görsel kolaj (bu prompttan önce yeniden adlandırma yapılır) |
| 44 | `assets/evenly/exercises/ytw_raise_c.png` | Yeni | Y-T-W kaldırma | `ytw_raise.webp` |  |
| 45 | `assets/evenly/exercises/ytw_raise_d.png` | Yeni | Y-T-W kaldırma | `ytw_raise.webp` |  |
| 46 | `assets/evenly/exercises/pelvic_tilt_b.png` | Yerine geçer | Pelvik tilt | `pelvic_tilt.webp` | İki poz aynı |
| 47 | `assets/evenly/exercises/standing_pelvic_tilt_b.png` | Yerine geçer | Duvarda pelvik tilt | `standing_pelvic_tilt.webp` | _b'de duvar yok |
| 48 | `assets/evenly/exercises/wall_plank_b.png` | Yerine geçer | Duvarda plank | `wall_plank.webp` | İki poz aynı |
| 49 | `assets/evenly/exercises/towel_pull_apart_b.png` | Yerine geçer | Havlu açma (izometrik) | `towel_pull_apart.webp` | Fark küçük |
| 50 | `assets/evenly/exercises/dumbbell_calf_raise_b.png` | Yerine geçer | Dambıllı parmak ucu yükselme | `dumbbell_calf_raise.webp` | Topuk kalkışı seçilmiyor |
| 51 | `assets/evenly/exercises/quad_set_b.png` | Yerine geçer | Dizi gergin tutma (quad set) | `quad_set.webp` | İzometrik kasılma görünmüyor |

## 3. Promptlar

### 1. shadow_boxing_b — Gölge boks

Ekle: `assets/evenly/exercises/shadow_boxing.webp`  
Kaydet: `assets/evenly/exercises/shadow_boxing_b.png`

```
I am attaching a photo (shadow_boxing.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: the OTHER arm punching straight forward and the first fist pulled back to guard the chin, torso turned slightly the other way.
Exercise: Shadow boxing. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 2. sumo_squat_b — Sumo squat

Ekle: `assets/evenly/exercises/sumo_squat.webp`  
Kaydet: `assets/evenly/exercises/sumo_squat_b.png`

```
I am attaching a photo (sumo_squat.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: standing tall in the same wide sumo stance, toes turned out, hands clasped at the chest; SAME front camera angle as the attached photo; same green leggings.
Exercise: Sumo squat. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 3. side_lunge_c — Yan lunge

Ekle: `assets/evenly/exercises/side_lunge.webp`  
Kaydet: `assets/evenly/exercises/side_lunge_c.png`

```
I am attaching a photo (side_lunge.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: the mirror image: a wide step to the OTHER side, that knee bent, the first leg straight, hands clasped at the chest.
Exercise: Side lunge. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 4. incline_push_up_b — Sandalyede şınav

Ekle: `assets/evenly/exercises/incline_push_up.webp`  
Kaydet: `assets/evenly/exercises/incline_push_up_b.png`

```
I am attaching a photo (incline_push_up.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: top position: arms straight, hands on the SAME chair seat, body in one straight line from head to heels.
Exercise: Incline push-up. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 5. band_row (ilk görsel) — Bantla çekiş

Ekle: `assets/evenly/exercises/band_row.webp`  
Kaydet: `assets/evenly/exercises/band_row.png`

```
I am attaching a photo (band_row.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: standing tall facing a sturdy post, a resistance band anchored to the post at chest height in front of her, arms straight forward holding the band handles (start of a row). Same green top and leggings.
Exercise: Band row. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 6. band_row_b — Bantla çekiş

Ekle: `assets/evenly/exercises/band_row.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/band_row_b.png`

```
I am attaching a photo (band_row.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same set-up with the band anchored in front at chest height: elbows pulled back past the ribs, shoulder blades squeezed together, torso upright.
Exercise: Band row. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 7. plank (ilk görsel) — Plank

Ekle: `assets/evenly/exercises/plank_b.webp`  
Kaydet: `assets/evenly/exercises/plank.png`

```
I am attaching a photo (plank_b.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: forearm plank: both forearms on the mat, elbows under the shoulders, legs extended, body in one straight line from head to heels.
Exercise: Plank. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 8. shoulder_tap_b — Omuz dokunuşu

Ekle: `assets/evenly/exercises/shoulder_tap.webp`  
Kaydet: `assets/evenly/exercises/shoulder_tap_b.png`

```
I am attaching a photo (shoulder_tap.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same high plank, the OTHER hand lifted to tap the opposite shoulder, hips level.
Exercise: Shoulder tap. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 9. neck_side_bend_c — Boyun yana eğme

Ekle: `assets/evenly/exercises/neck_side_bend.webp`  
Kaydet: `assets/evenly/exercises/neck_side_bend_c.png`

```
I am attaching a photo (neck_side_bend.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: the mirror image: head tilted to the OTHER side, ear toward that shoulder, shoulders relaxed and level, face forward.
Exercise: Neck side bend. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 10. chin_tuck (ilk görsel) — Çene içe çekme

Ekle: `assets/evenly/exercises/chin_tuck.webp`  
Kaydet: `assets/evenly/exercises/chin_tuck.png`

```
I am attaching a photo (chin_tuck.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: SIDE VIEW (camera turned 90 degrees): sitting tall on a simple black chair, eyes forward, head relaxed and slightly forward.
Exercise: Chin tuck. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 11. chin_tuck_b — Çene içe çekme

Ekle: `assets/evenly/exercises/chin_tuck.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/chin_tuck_b.png`

```
I am attaching a photo (chin_tuck.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: SIDE VIEW, same chair: head glided straight back making a double chin, eyes still forward, neck long.
Exercise: Chin tuck. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 12. neck_rotation (ilk görsel) — Boyun döndürme

Ekle: `assets/evenly/exercises/neck_rotation_b.webp`  
Kaydet: `assets/evenly/exercises/neck_rotation.png`

```
I am attaching a photo (neck_rotation_b.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: head turned to her RIGHT about 70 degrees, chin level, shoulders facing the camera.
Exercise: Neck rotation. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 13. neck_rotation_c — Boyun döndürme

Ekle: `assets/evenly/exercises/neck_rotation.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/neck_rotation_c.png`

```
I am attaching a photo (neck_rotation.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: head turned to her LEFT about 70 degrees, chin level, shoulders facing the camera.
Exercise: Neck rotation. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 14. shoulder_roll (ilk görsel) — Omuz çevirme

Ekle: `assets/evenly/exercises/shoulder_roll.webp`  
Kaydet: `assets/evenly/exercises/shoulder_roll.png`

```
I am attaching a photo (shoulder_roll.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: THREE-QUARTER VIEW (camera 45 degrees to her side): standing tall, arms hanging loose, shoulders neutral.
Exercise: Shoulder roll. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 15. shoulder_roll_b — Omuz çevirme

Ekle: `assets/evenly/exercises/shoulder_roll.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/shoulder_roll_b.png`

```
I am attaching a photo (shoulder_roll.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: THREE-QUARTER VIEW: both shoulders shrugged high up toward the ears, arms hanging.
Exercise: Shoulder roll. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 16. shoulder_roll_c — Omuz çevirme

Ekle: `assets/evenly/exercises/shoulder_roll.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/shoulder_roll_c.png`

```
I am attaching a photo (shoulder_roll.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: THREE-QUARTER VIEW: both shoulders rolled back and down, shoulder blades squeezed, chest open.
Exercise: Shoulder roll. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 17. scapular_retraction (ilk görsel) — Kürek kemiği sıkıştırma

Ekle: `assets/evenly/exercises/scapular_retraction.webp`  
Kaydet: `assets/evenly/exercises/scapular_retraction.png`

```
I am attaching a photo (scapular_retraction.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: VIEW FROM BEHIND: standing tall, arms relaxed by her sides, shoulder blades relaxed apart.
Exercise: Scapular squeeze. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 18. scapular_retraction_b — Kürek kemiği sıkıştırma

Ekle: `assets/evenly/exercises/scapular_retraction.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/scapular_retraction_b.png`

```
I am attaching a photo (scapular_retraction.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: VIEW FROM BEHIND: shoulder blades squeezed together and down, elbows slightly back, chest open.
Exercise: Scapular squeeze. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 19. seated_thoracic_rotation_c — Oturarak gövde döndürme

Ekle: `assets/evenly/exercises/seated_thoracic_rotation.webp`  
Kaydet: `assets/evenly/exercises/seated_thoracic_rotation_c.png`

```
I am attaching a photo (seated_thoracic_rotation.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: the mirror image: rotating the upper body to the OTHER side, hips square on the chair.
Exercise: Seated thoracic rotation. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 20. standing_trunk_rotation_c — Ayakta gövde döndürme

Ekle: `assets/evenly/exercises/standing_trunk_rotation.webp`  
Kaydet: `assets/evenly/exercises/standing_trunk_rotation_c.png`

```
I am attaching a photo (standing_trunk_rotation.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: the mirror image: upper body rotated to the OTHER side, arms in front, hips facing forward.
Exercise: Standing trunk rotation. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 21. hip_circles_c — Kalça çevirme

Ekle: `assets/evenly/exercises/hip_circles.webp`  
Kaydet: `assets/evenly/exercises/hip_circles_c.png`

```
I am attaching a photo (hip_circles.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same standing leg and hands on hips, the lifted knee now swept out to the side and back behind the hip (circle continues).
Exercise: Hip circles. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 22. hip_circles_d — Kalça çevirme

Ekle: `assets/evenly/exercises/hip_circles.webp`  
Kaydet: `assets/evenly/exercises/hip_circles_d.png`

```
I am attaching a photo (hip_circles.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same, the knee coming down and in, foot just above the floor, returning to the start of the circle.
Exercise: Hip circles. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 23. ankle_circles_c — Ayak bileği çevirme

Ekle: `assets/evenly/exercises/ankle_circles.webp`  
Kaydet: `assets/evenly/exercises/ankle_circles_c.png`

```
I am attaching a photo (ankle_circles.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same lifted foot, toes pointed down toward the floor.
Exercise: Ankle circles. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 24. ankle_circles_d — Ayak bileği çevirme

Ekle: `assets/evenly/exercises/ankle_circles.webp`  
Kaydet: `assets/evenly/exercises/ankle_circles_d.png`

```
I am attaching a photo (ankle_circles.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same lifted foot, sole turned inward, toes pointing across her body.
Exercise: Ankle circles. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 25. arm_circles (ilk görsel) — Kol çevirme

Ekle: `assets/evenly/exercises/arm_circles_b.webp`  
Kaydet: `assets/evenly/exercises/arm_circles.png`

```
I am attaching a photo (arm_circles_b.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: arms straight out to the sides at shoulder height, palms down, NO motion lines.
Exercise: Arm circles. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 26. arm_circles_c — Kol çevirme

Ekle: `assets/evenly/exercises/arm_circles.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/arm_circles_c.png`

```
I am attaching a photo (arm_circles.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: arms straight out to the sides at the bottom of the small circle, hands slightly below shoulder height.
Exercise: Arm circles. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 27. wrist_mobility (ilk görsel) — Bilek açma

Ekle: `assets/evenly/exercises/wrist_mobility.webp`  
Kaydet: `assets/evenly/exercises/wrist_mobility.png`

```
I am attaching a photo (wrist_mobility.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: CLOSE-UP of forearms and hands (from chest to hands): both arms forward, wrists straight, fingers pointing forward.
Exercise: Wrist mobility. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 28. wrist_mobility_b — Bilek açma

Ekle: `assets/evenly/exercises/wrist_mobility.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/wrist_mobility_b.png`

```
I am attaching a photo (wrist_mobility.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: same CLOSE-UP: wrists bent up, fingers pointing to the ceiling.
Exercise: Wrist mobility. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 29. wrist_mobility_c — Bilek açma

Ekle: `assets/evenly/exercises/wrist_mobility.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/wrist_mobility_c.png`

```
I am attaching a photo (wrist_mobility.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: same CLOSE-UP: wrists bent down, fingers pointing to the floor.
Exercise: Wrist mobility. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 30. doorway_chest_stretch (ilk görsel) — Kapıda göğüs esnetme

Ekle: `assets/evenly/exercises/doorway_chest_stretch.webp`  
Kaydet: `assets/evenly/exercises/doorway_chest_stretch.png`

```
I am attaching a photo (doorway_chest_stretch.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: SIDE VIEW of the door frame: one step forward through the doorway, forearms on the frame at shoulder height, chest open, upright.
Exercise: Doorway chest stretch. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 31. doorway_chest_stretch_b — Kapıda göğüs esnetme

Ekle: `assets/evenly/exercises/doorway_chest_stretch.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/doorway_chest_stretch_b.png`

```
I am attaching a photo (doorway_chest_stretch.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: SIDE VIEW: standing in line with the door frame, forearms on the frame, feet together, before stepping forward.
Exercise: Doorway chest stretch. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 32. hip_flexor_stretch_b — Kalça önü esnetme

Ekle: `assets/evenly/exercises/hip_flexor_stretch.webp`  
Kaydet: `assets/evenly/exercises/hip_flexor_stretch_b.png`

```
I am attaching a photo (hip_flexor_stretch.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: start position: same half-kneel, hips pushed BACK and sitting over the back knee, torso upright, clearly different from the attached stretch.
Exercise: Hip flexor stretch. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 33. figure_four_stretch_b — Oturarak dört figürü

Ekle: `assets/evenly/exercises/figure_four_stretch.webp`  
Kaydet: `assets/evenly/exercises/figure_four_stretch_b.png`

```
I am attaching a photo (figure_four_stretch.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: start position: sitting completely upright, back against the chair, the ankle crossed over the opposite knee, hands resting on the shin.
Exercise: Seated figure-four. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 34. calf_stretch_b — Baldır esnetme

Ekle: `assets/evenly/exercises/calf_stretch.webp`  
Kaydet: `assets/evenly/exercises/calf_stretch_b.png`

```
I am attaching a photo (calf_stretch.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: start position: standing upright facing the wall, feet side by side, hands on the wall at shoulder height.
Exercise: Calf stretch. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 35. single_leg_stand_b — Tek ayak denge (destekli)

Ekle: `assets/evenly/exercises/single_leg_stand.webp`  
Kaydet: `assets/evenly/exercises/single_leg_stand_b.png`

```
I am attaching a photo (single_leg_stand.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: start position: standing on BOTH feet, one hand lightly on the wall.
Exercise: Supported single-leg stand. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 36. tandem_stance (ilk görsel) — Tandem duruş

Ekle: `assets/evenly/exercises/tandem_stance.webp`  
Kaydet: `assets/evenly/exercises/tandem_stance.png`

```
I am attaching a photo (tandem_stance.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: feet clearly in one line: one heel touching the toes of the other foot, one hand on the wall; feet fully visible.
Exercise: Tandem stance. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 37. tandem_stance_b — Tandem duruş

Ekle: `assets/evenly/exercises/tandem_stance.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/tandem_stance_b.png`

```
I am attaching a photo (tandem_stance.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: start position: feet side by side hip-width apart, one hand on the wall.
Exercise: Tandem stance. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 38. heel_toe_walk (ilk görsel) — Topuk-burun yürüyüşü

Ekle: `assets/evenly/exercises/heel_toe_walk.webp`  
Kaydet: `assets/evenly/exercises/heel_toe_walk.png`

```
I am attaching a photo (heel_toe_walk.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: SIDE VIEW along the wall: front heel placed directly against the toes of the back foot, one hand on the wall.
Exercise: Heel-to-toe walk. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 39. heel_toe_walk_b — Topuk-burun yürüyüşü

Ekle: `assets/evenly/exercises/heel_toe_walk.webp (yeni üretilen ilk görsel)`  
Kaydet: `assets/evenly/exercises/heel_toe_walk_b.png`

```
I am attaching a photo (heel_toe_walk.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
New pose: SIDE VIEW: mid-step, the back foot lifted and swinging forward to place its heel in front of the other toes.
Exercise: Heel-to-toe walk. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 40. clock_reach_b — Saat uzanışı

Ekle: `assets/evenly/exercises/clock_reach.webp`  
Kaydet: `assets/evenly/exercises/clock_reach_b.png`

```
I am attaching a photo (clock_reach.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: balancing on one leg at the wall, the free foot tapping the floor FORWARD.
Exercise: Clock reach. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 41. clock_reach_c — Saat uzanışı

Ekle: `assets/evenly/exercises/clock_reach.webp`  
Kaydet: `assets/evenly/exercises/clock_reach_c.png`

```
I am attaching a photo (clock_reach.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: balancing on one leg, the free foot tapping the floor out to the SIDE.
Exercise: Clock reach. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 42. clock_reach_d — Saat uzanışı

Ekle: `assets/evenly/exercises/clock_reach.webp`  
Kaydet: `assets/evenly/exercises/clock_reach_d.png`

```
I am attaching a photo (clock_reach.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: balancing on one leg, the free foot tapping the floor BEHIND her.
Exercise: Clock reach. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 43. ytw_raise_b — Y-T-W kaldırma

Ekle: `assets/evenly/exercises/ytw_raise.webp`  
Kaydet: `assets/evenly/exercises/ytw_raise_b.png`

```
I am attaching a photo (ytw_raise.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same hinged torso, both arms raised overhead in a Y shape, thumbs up.
Exercise: Y-T-W raise. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 44. ytw_raise_c — Y-T-W kaldırma

Ekle: `assets/evenly/exercises/ytw_raise.webp`  
Kaydet: `assets/evenly/exercises/ytw_raise_c.png`

```
I am attaching a photo (ytw_raise.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same hinged torso, both arms straight out to the sides in a T shape.
Exercise: Y-T-W raise. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 45. ytw_raise_d — Y-T-W kaldırma

Ekle: `assets/evenly/exercises/ytw_raise.webp`  
Kaydet: `assets/evenly/exercises/ytw_raise_d.png`

```
I am attaching a photo (ytw_raise.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same hinged torso, elbows bent and pulled back into a W shape, shoulder blades squeezed.
Exercise: Y-T-W raise. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 46. pelvic_tilt_b — Pelvik tilt

Ekle: `assets/evenly/exercises/pelvic_tilt.webp`  
Kaydet: `assets/evenly/exercises/pelvic_tilt_b.png`

```
I am attaching a photo (pelvic_tilt.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same lying position, lower back pressed flat into the mat and pelvis tilted (tailbone curls slightly up), clearly different from the arched start.
Exercise: Pelvic tilt. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 47. standing_pelvic_tilt_b — Duvarda pelvik tilt

Ekle: `assets/evenly/exercises/standing_pelvic_tilt.webp`  
Kaydet: `assets/evenly/exercises/standing_pelvic_tilt_b.png`

```
I am attaching a photo (standing_pelvic_tilt.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: SAME position with her back against the wall: pelvis tucked under, lower back pressed flat against the wall.
Exercise: Wall pelvic tilt. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 48. wall_plank_b — Duvarda plank

Ekle: `assets/evenly/exercises/wall_plank.webp`  
Kaydet: `assets/evenly/exercises/wall_plank_b.png`

```
I am attaching a photo (wall_plank.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: start position: standing upright close to the wall, arms down by her sides, before placing the forearms.
Exercise: Wall plank. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 49. towel_pull_apart_b — Havlu açma (izometrik)

Ekle: `assets/evenly/exercises/towel_pull_apart.webp`  
Kaydet: `assets/evenly/exercises/towel_pull_apart_b.png`

```
I am attaching a photo (towel_pull_apart.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: hands pulled wide apart, towel stretched taut, arms open at chest height, shoulder blades squeezed.
Exercise: Towel pull-apart (isometric). Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 50. dumbbell_calf_raise_b — Dambıllı parmak ucu yükselme

Ekle: `assets/evenly/exercises/dumbbell_calf_raise.webp`  
Kaydet: `assets/evenly/exercises/dumbbell_calf_raise_b.png`

```
I am attaching a photo (dumbbell_calf_raise.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: risen high onto the balls of the feet, heels clearly lifted off the floor.
Exercise: Dumbbell calf raise. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```

### 51. quad_set_b — Dizi gergin tutma (quad set)

Ekle: `assets/evenly/exercises/quad_set.webp`  
Kaydet: `assets/evenly/exercises/quad_set_b.png`

```
I am attaching a photo (quad_set.webp). Create a new frame of the SAME photo shoot.
Keep identical: the same person (same face, hair, skin tone, body), EXACTLY the same clothes and shoes (same colors: same green top, same leggings or shorts color, same sneakers or barefoot), the same plain grey studio background, the same lighting, and the same props (chair, mat, wall, post, band, dumbbells).
Keep the same camera position, angle and distance.
New pose: same seated position, front thigh muscle visibly tightened, kneecap pulled up, the back of the knee pressing down, toes pulled toward the shin.
Exercise: Quad set. Full body in frame unless a close-up is requested, hands and feet visible, anatomically correct joints, realistic photo, no motion blur, no text, no logos, no arrows. Landscape 4:3.
```
