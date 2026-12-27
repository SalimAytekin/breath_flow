# Evenly egzersiz kütüphanesi: 134 hareketin güncel hâli

Tarih: 27 Aralık 2026 · Dal: `feat/journey`

Bu dosya yalnız başvuru içindir: tablo ve kartlar. Son değişiklikler, bekleyen kararlar ve test sonuçları `EGZERSIZ_SON_DUZELTMELER.md` dosyasında. Önceki turların ayrıntısı git geçmişinde.

- **134 hareket:** 131 açık, 3 gizli (135, 136, 137; görselleri yok). 35, 41 ve eski 48 listede değil. Yeni kartlar 135'ten başladığı için numaralar 137'ye gidiyor.
- **Onay:** 30 sürüyor, 18 yeniden gerekli, 86 ilk onayını bekliyor (3 yeni hareket dahil).
- **Kamera:** normal sürümde 97 harekette açık, 6 hareket yalnız test sürümünde.
- **Görsel:** 6 kritik, 19 orta, 31 düşük öncelikli sorun, 75 sorunsuz. Ayrıntı: `EXERCISE_IMAGE_FIXES_FINAL.md`.

## 1. Tablo

- **Örnek planda:** 23 örnek planın kaçında ana bölüme geldi.
- **Onay:** ✓ sürüyor · “yeniden” onayı düştü · “bekliyor” ilk onay.
- **AI koç:** “sayaç (test)” normal sürümde kamera kapalı demektir.

| No | Hareket | Ekipman | Seviye | Doz | AI koç | Hazır program | Örnek planda | Onay | Görsel |
|---|---|---|---|---|---|---|---|---|---|
| | **A. Bacak: squat, lunge ve benzerleri** | | | | | | | | |
| 1 | Side Lunge `side_lunge` | Ekipman yok | 2 | 8/yan | tekrar | 2 | – | bekliyor | düşük |
| 2 | Split Squat `split_squat` | Ekipman yok | 1 | 8/yan | tekrar + 1 uyarı | 3 | 12 | yeniden | ✓ |
| 3 | Reverse Lunge `reverse_lunge` | Ekipman yok | 2 | 8/yan | tekrar + 1 uyarı | 5 | 17 | bekliyor | ✓ |
| 4 | Dumbbell Reverse Lunge `dumbbell_reverse_lunge` | Dambıl | 2 | 8/yan | tekrar + 1 uyarı | 1 | 3 | ✓ | düşük |
| 5 | Dumbbell Split Squat `dumbbell_split_squat` | Dambıl | 2 | 8/yan | tekrar + 1 uyarı | 1 | – | yeniden | ✓ |
| 6 | Bulgarian Split Squat `bulgarian_split_squat` | Sandalye | 3 | 8/yan | tekrar + 1 uyarı | – | 9 | bekliyor | düşük |
| 7 | Sandalyeye dokunarak squat `box_squat` | Sandalye | 1 | 10 | tekrar + 2 uyarı | 4 | 5 | bekliyor | düşük |
| 8 | Squat `squat` | Ekipman yok | 1 | 12 | tekrar + 2 uyarı | 5 | 7 | bekliyor | ✓ |
| 9 | Sumo Squat `sumo_squat` | Ekipman yok | 1 | 12 | tekrar + 2 uyarı | 1 | 3 | yeniden | düşük |
| 10 | Sandalyeden kalkma `sit_to_stand` | Sandalye | 1 | 10 | tekrar + 1 uyarı | 1 | – | bekliyor | düşük |
| 11 | Destekli yarım squat `supported_partial_squat` | Duvar | 1 | 10 | – | – | 3 | bekliyor | ✓ |
| 12 | Dambılla sandalyeye squat `goblet_box_squat` | Dambıl + Sandalye | 1 | 10 | – | – | 4 | bekliyor | ✓ |
| 13 | Tempo Squat `tempo_squat` | Ekipman yok | 2 | 8 | tekrar + 2 uyarı | 1 | 14 | yeniden | ✓ |
| 14 | Goblet Squat `goblet_squat` | Dambıl | 2 | 10 | tekrar + 2 uyarı | 1 | 7 | bekliyor | ✓ |
| 15 | Dumbbell Sumo Squat `dumbbell_sumo_squat` | Dambıl | 2 | 10 | tekrar + 2 uyarı | 1 | 1 | ✓ | ✓ |
| 16 | Duvarda oturma `wall_sit` | Duvar | 2 | 30 sn | sayaç (test) | 1 | – | yeniden | düşük |
| | **B. Kalça ve arka bacak** | | | | | | | | |
| 17 | Kalça köprüsü `glute_bridge` | Ekipman yok | 1 | 12 | tekrar | 3 | 8 | bekliyor | düşük |
| 18 | Ayakta kalça ekstansiyonu `standing_hip_extension` | Duvar | 1 | 10/yan | tekrar | 1 | 6 | yeniden | ✓ |
| 19 | Dumbbell Glute Bridge `dumbbell_glute_bridge` | Dambıl | 1 | 12 | tekrar | 1 | 4 | ✓ | ✓ |
| 20 | Tek bacakla kalça köprüsü `single_leg_glute_bridge` | Ekipman yok | 2 | 8/yan | tekrar | 2 | 13 | bekliyor | ✓ |
| 21 | Barbell Glute Bridge `barbell_glute_bridge` | Halter | 2 | 10 | tekrar | 1 | 2 | yeniden | ✓ |
| 22 | Yerden nesne alma `pick_up_hinge` | Ekipman yok | 1 | 8 | sayaç (test) | 1 | 11 | yeniden | orta |
| 23 | Dumbbell Romanian Deadlift `dumbbell_rdl` | Dambıl | 2 | 10 | tekrar + 1 uyarı | 1 | 6 | bekliyor | ✓ |
| 24 | Barbell Romanian Deadlift `barbell_rdl` | Halter | 2 | 8 | tekrar + 1 uyarı | 1 | 2 | yeniden | ✓ |
| 25 | Barbell Deadlift `barbell_deadlift` | Halter | 3 | 6 | tekrar + 1 uyarı | 1 | – | yeniden | ✓ |
| 26 | Single-Leg Dumbbell RDL `dumbbell_single_leg_rdl` | Dambıl | 3 | 6/yan | tekrar + 1 uyarı | – | – | ✓ | ✓ |
| 136 | Hamstring Walkout `hamstring_walkout` | Ekipman yok | 2 | 4 | – | – | gizli | bekliyor | yok |
| | **C. Baldır, yan kalça ve diz çevresi** | | | | | | | | |
| 27 | Parmak ucuna yükselme `calf_raise` | Duvar | 1 | 15 | tekrar | 3 | 13 | bekliyor | düşük |
| 28 | Dambılla parmak ucuna yükselme `dumbbell_calf_raise` | Dambıl | 1 | 15 | tekrar | – | 4 | yeniden | ✓ |
| 29 | Ayakta yana bacak açma `standing_hip_abduction` | Duvar | 1 | 12/yan | – | – | 2 | bekliyor | ✓ |
| 30 | Yan yatarak bacak açma `side_lying_hip_abduction` | Ekipman yok | 1 | 12/yan | – | – | 6 | bekliyor | ✓ |
| 31 | İzometrik kuadriseps egzersizi `quad_set` | Ekipman yok | 1 | 5/yan | – | – | – | bekliyor | ✓ |
| 32 | Havlu destekli diz ekstansiyonu `short_arc_quad` | Ekipman yok | 1 | 12/yan | – | – | – | bekliyor | ✓ |
| 33 | Oturarak diz açma `seated_knee_extension` | Sandalye | 1 | 12/yan | – | – | – | bekliyor | ✓ |
| 34 | Düz bacak kaldırma `straight_leg_raise` | Ekipman yok | 1 | 10/yan | – | – | – | bekliyor | ✓ |
| | **D. İtme: göğüs, omuz, dips** | | | | | | | | |
| 36 | Duvar şınavı `wall_push_up` | Duvar | 1 | 10 | tekrar | 3 | 9 | ✓ | ✓ |
| 37 | Sandalyede şınav `incline_push_up` | Sandalye | 1 | 10 | tekrar + 2 uyarı | 2 | 5 | bekliyor | düşük |
| 38 | Dizler yerde şınav `knee_push_up` | Ekipman yok | 1 | 10 | tekrar + 2 uyarı | – | 10 | bekliyor | ✓ |
| 39 | Şınav `push_up` | Ekipman yok | 2 | 10 | tekrar + 2 uyarı | 3 | 14 | ✓ | ✓ |
| 40 | Dumbbell Floor Press `dumbbell_floor_press` | Dambıl | 2 | 10 | tekrar | 1 | 3 | ✓ | ✓ |
| 42 | Ayaklar yüksekte şınav `decline_push_up` | Sandalye | 3 | 8 | tekrar + 2 uyarı | 1 | 9 | bekliyor | düşük |
| 43 | Dumbbell Lateral Raise `dumbbell_lateral_raise` | Dambıl | 1 | 12 | tekrar + 3 uyarı | 1 | 8 | ✓ | ✓ |
| 44 | Dumbbell Shoulder Press `dumbbell_shoulder_press` | Dambıl | 2 | 10 | tekrar + 1 uyarı | 1 | 7 | bekliyor | ✓ |
| 45 | Pike şınavı `pike_push_up` | Ekipman yok | 3 | 8 | tekrar | – | 3 | bekliyor | ✓ |
| 135 | Dar Tutuş Şınav `close_grip_push_up` | Ekipman yok | 2 | 8 | – | – | gizli | bekliyor | yok |
| | **E. Çekme: sırt** | | | | | | | | |
| 46 | Superman `superman` | Ekipman yok | 2 | 10 | tekrar | 2 | 2 | bekliyor | ✓ |
| 47 | Resistance Band Row `band_row` | Direnç bandı | 1 | 12 | tekrar | 2 | – | bekliyor | ✓ |
| 49 | Destekli tek kol dambıl çekişi `dumbbell_row` | Dambıl | 1 | 10/yan | tekrar + 1 uyarı | 1 | 9 | bekliyor | ✓ |
| 50 | Oturarak izometrik havlu çekişi `seated_towel_row` | Ekipman yok | 1 | 6 | – | – | 11 | bekliyor | orta |
| 51 | Barbell Bent-Over Row `barbell_row` | Halter | 3 | 8 | tekrar + 1 uyarı | 1 | 1 | yeniden | ✓ |
| 52 | Band Pull-Apart `band_pull_apart` | Direnç bandı | 1 | 12 | tekrar | 2 | – | bekliyor | düşük |
| 53 | Havluyla izometrik yana açış `towel_pull_apart` | Ekipman yok | 1 | 8 | – | – | 5 | yeniden | orta |
| 54 | Yüzüstü dirsek çekişi `prone_elbow_row` | Ekipman yok | 1 | 10 | tekrar | 1 | 3 | bekliyor | orta |
| 55 | Y-T-W egzersizi `ytw_raise` | Ekipman yok | 2 | 4 | sayaç (test) | 2 | 13 | yeniden | ✓ |
| 56 | Dumbbell Reverse Fly `dumbbell_reverse_fly` | Dambıl | 2 | 12 | tekrar | 1 | 3 | ✓ | ✓ |
| | **F. Kollar** | | | | | | | | |
| 57 | Triceps Kickback `dumbbell_kickback` | Dambıl | 1 | 12/yan | – | – | – | bekliyor | düşük |
| 58 | Lying Dumbbell Triceps Extension `dumbbell_lying_triceps_extension` | Dambıl | 2 | 10 | tekrar | 1 | 3 | ✓ | ✓ |
| 59 | Dumbbell Biceps Curl `dumbbell_biceps_curl` | Dambıl | 1 | 12 | tekrar + 2 uyarı | 1 | 2 | ✓ | ✓ |
| 60 | Hammer Curl `hammer_curl` | Dambıl | 1 | 12 | – | – | 2 | bekliyor | ✓ |
| 61 | Concentration Curl `concentration_curl` | Dambıl + Sandalye | 1 | 10/yan | – | – | 2 | bekliyor | ✓ |
| 62 | Resistance Band Biceps Curl `band_biceps_curl` | Direnç bandı | 1 | 15 | – | – | 1 | bekliyor | ✓ |
| 63 | Barbell Biceps Curl `barbell_curl` | Halter | 2 | 10 | tekrar + 2 uyarı | 1 | 2 | ✓ | ✓ |
| | **G. Karın ve gövde** | | | | | | | | |
| 64 | Bird Dog `bird_dog` | Ekipman yok | 1 | 8/yan | tekrar | 3 | 17 | bekliyor | ✓ |
| 65 | Destekli Standing Bird Dog `standing_bird_dog` | Ekipman yok | 1 | 6/yan | sayaç (test) | – | 16 | yeniden | kritik |
| 66 | Dead Bug `dead_bug` | Ekipman yok | 1 | 8/yan | tekrar | 5 | 17 | ✓ | kritik |
| 67 | Sırtüstü bacak kaldırma `leg_raise` | Ekipman yok | 2 | 10 | tekrar | – | 7 | bekliyor | ✓ |
| 68 | Pallof Press `pallof_press` | Direnç bandı | 2 | 10/yan | tekrar + 1 uyarı | 1 | 1 | bekliyor | ✓ |
| 69 | Sandalyede Plank `incline_plank` | Sandalye | 1 | 30 sn | süre + 2 uyarı | 2 | 9 | bekliyor | düşük |
| 70 | Duvarda Plank `wall_plank` | Duvar | 1 | 20 sn | süre + 1 uyarı | – | 10 | ✓ | kritik |
| 71 | Plank `plank` | Ekipman yok | 2 | 30 sn | süre + 2 uyarı | 4 | 14 | bekliyor | kritik |
| 72 | Shoulder Tap `shoulder_tap` | Ekipman yok | 2 | 10/yan | tekrar + 2 uyarı | 2 | 7 | ✓ | ✓ |
| 73 | Plank to Push-Up `plank_to_push_up` | Ekipman yok | 3 | 8 | sayaç (test) | – | 3 | bekliyor | ✓ |
| 74 | Oturarak yürüyüş `seated_march` | Sandalye | 1 | 30 sn | tekrar | 2 | 5 | bekliyor | ✓ |
| 75 | Diz destekli Side Plank `side_plank` | Ekipman yok | 1 | 20 sn/yan | süre + 2 uyarı | 4 | 17 | bekliyor | kritik |
| 76 | Standing Side Crunch `standing_side_crunch` | Ekipman yok | 1 | 10/yan | tekrar | 2 | 1 | bekliyor | orta |
| 77 | Bicycle Crunch `bicycle_crunch` | Ekipman yok | 2 | 10/yan | tekrar | 2 | 6 | bekliyor | düşük |
| 137 | Side Plank `side_plank_straight` | Ekipman yok | 2 | 15 sn/yan | – | – | gizli | bekliyor | yok |
| | **H. Taşıma ve gündelik** | | | | | | | | |
| 78 | Farmer's March `farmer_carry_march` | Dambıl | 2 | 30 sn | tekrar + 1 uyarı | – | – | bekliyor | ✓ |
| 79 | Tek dambılla yerinde yürüyüş `dumbbell_suitcase_carry` | Dambıl | 2 | 30 sn/yan | tekrar + 1 uyarı | 1 | 1 | yeniden | ✓ |
| 80 | Yerden kalkma `floor_to_stand` | Ekipman yok | 2 | 3 | – | – | 2 | bekliyor | ✓ |
| | **I. Kardiyo** | | | | | | | | |
| 81 | Gölge boksu `shadow_boxing` | Ekipman yok | 1 | 40 sn | hareket | 2 | 10 | ✓ | ✓ |
| 82 | Step-Back Burpee `step_back_burpee` | Ekipman yok | 2 | 8 | tekrar | – | 7 | bekliyor | düşük |
| 83 | Burpee `burpee` | Ekipman yok | 3 | 8 | tekrar | – | 3 | bekliyor | düşük |
| 84 | Yerinde hızlı adımlar `fast_feet` | Ekipman yok | 2 | 20 sn | hareket | 1 | 2 | bekliyor | ✓ |
| 85 | Step Jack `step_jack` | Ekipman yok | 1 | 40 sn | tekrar | 4 | 8 | ✓ | ✓ |
| 86 | Jumping Jack `jumping_jack` | Ekipman yok | 1 | 30 sn | tekrar | 2 | 5 | bekliyor | ✓ |
| 87 | Yerinde yürüyüş `march_in_place` | Ekipman yok | 1 | 40 sn | tekrar | 6 | 9 | ✓ | ✓ |
| 88 | Topukları kalçaya çekme `butt_kicks` | Ekipman yok | 1 | 30 sn | tekrar | – | 1 | bekliyor | orta |
| 89 | Ayakta diz çekme `standing_knee_drive` | Ekipman yok | 1 | 30 sn/yan | tekrar | 3 | 9 | ✓ | kritik |
| 90 | High Knees `high_knees` | Ekipman yok | 2 | 30 sn | tekrar | 2 | 5 | bekliyor | düşük |
| 91 | Incline Mountain Climber `incline_mountain_climber` | Sandalye | 1 | 30 sn | tekrar | 1 | 3 | bekliyor | düşük |
| 92 | Mountain Climber `mountain_climber` | Ekipman yok | 2 | 30 sn | tekrar | 2 | 9 | bekliyor | ✓ |
| 93 | Plank Jack `plank_jack` | Ekipman yok | 2 | 30 sn | hareket | – | 1 | bekliyor | orta |
| 94 | Patenci adımı `skater_step` | Ekipman yok | 1 | 30 sn | tekrar | 3 | 9 | ✓ | ✓ |
| 95 | Patenci sıçrayışı `skater_jump` | Ekipman yok | 2 | 30 sn | tekrar | 1 | 8 | bekliyor | orta |
| 96 | Jump Squat `jump_squat` | Ekipman yok | 2 | 10 | tekrar | 1 | 2 | bekliyor | ✓ |
| 97 | Dumbbell Thruster `dumbbell_thruster` | Dambıl | 3 | 10 | sayaç (test) | – | – | ✓ | düşük |
| | **J. Denge** | | | | | | | | |
| 98 | Topuk-burun yürüyüşü `heel_toe_walk` | Duvar | 1 | 10 | – | 2 | 1 | bekliyor | düşük |
| 99 | Tek ayakta üç yöne uzanma `clock_reach` | Duvar | 2 | 4/yan | – | 1 | 1 | bekliyor | ✓ |
| 100 | Single-Leg Romanian Deadlift `single_leg_rdl` | Ekipman yok | 2 | 6/yan | tekrar + 1 uyarı | 2 | – | bekliyor | ✓ |
| 101 | Destekli tek ayak dengesi `single_leg_stand` | Duvar | 1 | 20 sn/yan | süre + 1 uyarı | 1 | 1 | bekliyor | ✓ |
| 102 | Tandem duruşu `tandem_stance` | Duvar | 1 | 20 sn/yan | süre + 1 uyarı | 1 | 1 | bekliyor | ✓ |
| | **K. Mobilite** | | | | | | | | |
| 103 | Ayak bileği çevirme `ankle_circles` | Ekipman yok | 1 | 30 sn/yan | – | 2 | 2 | bekliyor | orta |
| 104 | Çeneyi geriye çekme `chin_tuck` | Ekipman yok | 1 | 10 | – | 3 | 4 | ✓ | ✓ |
| 105 | Hip Hinge `hip_hinge_drill` | Ekipman yok | 1 | 10 | tekrar + 1 uyarı | 5 | 4 | ✓ | düşük |
| 106 | Kalça çevirme `hip_circles` | Ekipman yok | 1 | 8/yan | hareket | 10 | 2 | ✓ | orta |
| 107 | Boynu yana eğme `neck_side_bend` | Ekipman yok | 1 | 6/yan | tekrar + 2 uyarı | 2 | 4 | ✓ | düşük |
| 108 | Boyun döndürme `neck_rotation` | Ekipman yok | 1 | 6/yan | tekrar | – | 4 | ✓ | düşük |
| 109 | Pelvik tilt `pelvic_tilt` | Ekipman yok | 1 | 12 | – | 1 | 2 | bekliyor | orta |
| 110 | Duvarda pelvik tilt `standing_pelvic_tilt` | Duvar | 1 | 12 | – | 1 | 2 | bekliyor | orta |
| 111 | Kürek kemiklerini birbirine yaklaştırma `scapular_retraction` | Ekipman yok | 1 | 12 | – | 3 | 2 | bekliyor | orta |
| 112 | Wall Angel `wall_angel` | Duvar | 1 | 10 | tekrar | 2 | 2 | bekliyor | düşük |
| 113 | Omuz çevirme `shoulder_roll` | Ekipman yok | 1 | 30 sn | – | 8 | 2 | bekliyor | ✓ |
| 114 | Kol çevirme `arm_circles` | Ekipman yok | 1 | 30 sn | hareket | 9 | 1 | bekliyor | ✓ |
| 115 | Kedi-deve `cat_cow` | Ekipman yok | 1 | 10 | tekrar | 2 | 1 | bekliyor | ✓ |
| 116 | Oturarak kedi-deve `seated_cat_cow` | Sandalye | 1 | 10 | tekrar | 2 | – | bekliyor | ✓ |
| 117 | Sandalyede üst sırt açma `thoracic_extension_chair` | Sandalye | 1 | 8 | – | – | 1 | bekliyor | ✓ |
| 118 | Oturarak gövde döndürme `seated_thoracic_rotation` | Sandalye | 1 | 8/yan | tekrar | 2 | – | bekliyor | orta |
| 119 | Ayakta gövde döndürme `standing_trunk_rotation` | Ekipman yok | 1 | 8/yan | tekrar | 5 | 3 | bekliyor | düşük |
| 120 | Yan yatışta gövde rotasyonu `open_book` | Ekipman yok | 1 | 8/yan | hareket | 2 | 2 | bekliyor | ✓ |
| 121 | El bileği hareketleri `wrist_mobility` | Ekipman yok | 1 | 30 sn | – | 1 | 1 | bekliyor | düşük |
| | **L. Esneme** | | | | | | | | |
| 122 | Çocuk pozu `childs_pose` | Ekipman yok | 1 | 45 sn | süre | 5 | 2 | bekliyor | düşük |
| 123 | Baldır esnetme `calf_stretch` | Duvar | 1 | 30 sn/yan | süre | 5 | 1 | ✓ | ✓ |
| 124 | Kapıda göğüs esnetme `doorway_chest_stretch` | Duvar | 1 | 30 sn/yan | süre | 7 | 4 | ✓ | ✓ |
| 125 | Oturarak kalça esnetme `figure_four_stretch` | Sandalye | 1 | 30 sn/yan | süre | 6 | 2 | bekliyor | ✓ |
| 126 | Arka uyluk esnetme `hamstring_stretch` | Sandalye | 1 | 30 sn/yan | süre | 6 | – | bekliyor | orta |
| 127 | Oturarak öne eğilme `seated_forward_fold` | Sandalye | 1 | 30 sn | süre | 2 | – | bekliyor | düşük |
| 128 | Kalça önü esnetme `hip_flexor_stretch` | Ekipman yok | 1 | 30 sn/yan | süre | 3 | 3 | yeniden | düşük |
| 129 | Boyun-omuz esnetme `upper_trap_stretch` | Ekipman yok | 1 | 30 sn/yan | süre | 5 | 2 | yeniden | orta |
| 130 | Ayakta ön uyluk esnetme `standing_quad_stretch` | Duvar | 1 | 30 sn/yan | süre | 5 | 3 | ✓ | düşük |
| 131 | Ayakta yana eğilme `side_bend_stretch` | Ekipman yok | 1 | 20 sn/yan | süre | 3 | – | ✓ | ✓ |
| | **M. Nefes** | | | | | | | | |
| 132 | Diyafram nefesi `diaphragmatic_breathing` | Ekipman yok | 1 | 60 sn | – | 7 | – | bekliyor | orta |
| 133 | Kutu nefesi `box_breathing` | Ekipman yok | 1 | 64 sn | – | 5 | – | bekliyor | orta |
| 134 | Uzun nefes verme `extended_exhale` | Ekipman yok | 1 | 60 sn | – | 11 | – | bekliyor | orta |

## 2. Kartlar

### A. Bacak: squat, lunge ve benzerleri (16)

#### 1. Side Lunge (`side_lunge`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** iç uyluk, ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde, dik dur. 2) Yana geniş bir adım at; o dizini ayak ucunla aynı yönde bükerek kalçanı geriye gönder. İki tabanın yerde, diğer bacağın düz kalsın. 3) Büktüğün bacakla yeri iterek ortaya dön; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçan geriye, dizin ayağınla aynı yöne
- **Nerede hissedilir:** Büktüğün bacağın uyluğunda ve kalçasında çalışma, diğer iç uyluğunda gerilme.
- **Dikkat, sık yapılan hatalar:** Dizin içe kapanması · Topuğun yerden kalkması · Diğer dizi bükmek · Kalça yerine gövdeyi yana eğmek
- **Kolayı → zoru:** Sumo Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Alt Vücut Gücü. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Başlangıçta ayaklar metindekinden geniş.

#### 2. Split Squat (`split_squat`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, bir ayağını geriye al; arka topuğun kalkık, ön tabanın yerde. 2) Ayaklarını oynatmadan, gövden dik, arka dizini yere doğru indir. 3) Ön ayağınla yeri iterek kalk; set bitince taraf değiştir.
- **Kısa ipucu:** Ayakların sabit, gücü ön ayağından al
- **Nerede hissedilir:** Ön bacakta uyluk ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Ön dizin içe kayması · Ön topuğun kalkması · Ayakları tek çizgiye dizmek · Arka dizi yere vurmak
- **Kolayı → zoru:** yok → **bu** → Reverse Lunge
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Halterle Temel Güç, Sağlam Adımlar. Kişisel plan: 12 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 3. Reverse Lunge (`reverse_lunge`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde, dik dur. 2) Bir ayağınla geriye uzun bir adım at, arka topuğun kalkık kalsın; ön tabanın yerdeyken iki dizini bükerek in. 3) Ön ayağınla yeri iterek başlangıca dön; set bitince taraf değiştir.
- **Kısa ipucu:** Gücü ön ayağından al, dizin içe kaçmasın
- **Nerede hissedilir:** Öndeki bacağının uyluğunda ve kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdenin öne çökmesi · Ön dizin içe kayması · Ön topuğun kalkması · Arka dizi yere vurmak · Geri adımı çapraz atmak
- **Kolayı → zoru:** Split Squat → **bu** → Bulgarian Split Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç, Alt Vücut Gücü, Kondisyon 2. Kişisel plan: 17 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 4. Dumbbell Reverse Lunge (`dumbbell_reverse_lunge`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Her elinde bir dambılla dik dur, kolların yanında. 2) Bir ayağınla geriye uzun bir adım at, iki dizini bükerek in. 3) Ön ayağınla yeri iterek başlangıca dön; set bitince taraf değiştir.
- **Kısa ipucu:** Ön dizin ayağının üstünde kalsın
- **Nerede hissedilir:** Öndeki bacağının uyluğunda ve kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Öndeki dizi içe düşürmek · Arka dizi yere vurmak
- **Kolayı → zoru:** Reverse Lunge → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 5. Dumbbell Split Squat (`dumbbell_split_squat`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Her elinde bir dambılla bir ayağını geriye al; arka topuğun kalkık, ön tabanın yerde. 2) Ayaklarını oynatmadan, gövden dik, arka dizini yere doğru indir. 3) Ön ayağınla yeri iterek kalk; set bitince taraf değiştir.
- **Kısa ipucu:** Ayakların sabit, ağırlıklar yanlarında
- **Nerede hissedilir:** Öndeki bacağının uyluğunda ve kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Öne doğru kaymak · Ön topuğu kaldırmak
- **Kolayı → zoru:** Split Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 6. Bulgarian Split Squat (`bulgarian_split_squat`)

- **Künye:** Kuvvet, lunge (öne-geriye adım) · İleri · Ayakta · Sandalye
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Sağlam, kaymayan bir sandalyeyi duvara daya; önünde dur ve arka ayağının üstünü oturma yerine koy. 2) Ön ayağının tamamıyla bas; iki dizini bükerek kontrollü in. 3) Ön ayağınla yeri iterek kalk; set bitince dengeni kurup taraf değiştir.
- **Kısa ipucu:** Ön tabanın yerde, kalçan karşıya dönük
- **Nerede hissedilir:** Ön bacakta yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Arka bacağa yüklenmek · Ön dizin içe kayması
- **Kolayı → zoru:** Split Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin öne eğilmesi.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Metin sandalyeyi duvara dayatıyor, görselde duvar yok. Aynı eksik aşağıdaki incline_push_up ve sit_to_stand için de geçerli.

#### 7. Sandalyeye dokunarak squat (`box_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya; sırtın ona dönük dur, ayakların kalça genişliğinde. 2) Kalçanı geriye göndererek in ve sandalyeye hafifçe dokun. 3) Ağırlığını bırakmadan, ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Dokun ve kalk, oturma
- **Nerede hissedilir:** Uyluk önünde ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Sandalyeye çökmek · Dizleri içe kapatmak
- **Kolayı → zoru:** yok → **bu** → Squat
- **Kime uygun:** yerine gelen: Dizlerime nazik → Destekli yarım squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Güçlenmeye Başla, Kondisyon Temeli, Denge ve Günlük Güç. Kişisel plan: 5 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Metin sandalyeyi duvara dayatıyor, görselde duvar yok. Aynı eksik aşağıdaki incline_push_up ve sit_to_stand için de geçerli.

#### 8. Squat (`squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça ile omuz genişliği arasında, ayak uçların hafif dışa dönük dur. 2) Kalçanı geriye ve aşağı gönder; göğsün açık, topukların yerde kalsın. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Dizlerin ayak uçlarını izlesin
- **Nerede hissedilir:** Uyluk önü ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Dizlerin içe kapanması · Topukların kalkması
- **Ek not:** Derinlik zamanla gelir. Dizin ayak ucunu biraz geçmesi sorun değil; önemli olan dizin içe kapanmaması.
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → Tempo Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; yerine gelen: Dizlerime nazik → Sandalyeye dokunarak squat
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç, Alt Vücut Gücü, Kondisyon 2. Kişisel plan: 7 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 9. Sumo Squat (`sumo_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça, iç uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Ayaklarını omuzlarından geniş aç, ayak uçlarını zorlamadan dışa çevir. 2) Gövden dik, dizlerini ayak uçlarının yönünde bükerek in. 3) Ayaklarınla yeri iterek kalk, üstte kalçanı sık.
- **Kısa ipucu:** Dizlerin ve ayakların aynı yöne baksın
- **Nerede hissedilir:** İç uyluğunda, uyluğunun önünde ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizlerin içe kapanması · Gövdenin öne çökmesi
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 10. Sandalyeden kalkma (`sit_to_stand`)

- **Künye:** Fonksiyonel, squat · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya ve ön kısmına otur; ayakların kalça genişliğinde, dizlerinin biraz gerisinde. 2) Gövdeni öne eğ, ayaklarınla yeri iterek tam doğrul; gerekirse ellerinden destek al. 3) Kalçanı geriye göndererek kontrollü şekilde otur.
- **Kısa ipucu:** Ayağa kalk, sonra yavaşça otur
- **Nerede hissedilir:** Uyluğunun önünde ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sandalyeye çökmek · Dizleri içe kapatmak
- **Ek not:** Günlük hayatta en çok kullandığın güç hareketlerinden biridir. Gerekirse önce ellerinden destek al.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın tam açılmaması.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Tam oturur kare yok.

#### 11. Destekli yarım squat (`supported_partial_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ellerini duvara daya ya da sağlam bir sandalyenin arkasını tut, ayakların kalça genişliğinde. 2) Kalçanı geriye iterek dizlerini biraz bük; ağrısız açıklıkta kal. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Destekten yalnız hafifçe yararlan
- **Nerede hissedilir:** Uyluklarında ve kalçanda hafif çalışma.
- **Dikkat, sık yapılan hatalar:** Kontrol edemediğin kadar derine inmek · Dizleri içe kapatmak
- **Kolayı → zoru:** yok → **bu** → Sandalyeye dokunarak squat
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 12. Dambılla sandalyeye squat (`goblet_box_squat`)

- **Künye:** Kuvvet, squat · Başlangıç · Ayakta · Dambıl + Sandalye
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtın sandalyeye dönük dur; hafif bir dambılı iki elinle göğsünde dik tut. 2) Kalçanı geriye göndererek in ve sandalyeye hafifçe dokun. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Hafifçe dokun ve kalk
- **Nerede hissedilir:** Uyluklarında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sandalyeye oturup dinlenmek · Dizleri içe kapatmak
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → Goblet Squat
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 13. Tempo Squat (`tempo_squat`)

- **Künye:** Kuvvet, squat · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: iç uyluk
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Squat duruşunda başla; ayak uçların hafif dışa dönük. 2) Dört saniyede, yavaşça in. 3) Altta bir saniye bekle, bir saniyede kalk; nefesini tutma.
- **Kısa ipucu:** Dört sayıda in, bir bekle, kalk
- **Nerede hissedilir:** Bacaklarda yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** İnişi hızlandırmak · Altta gevşemek
- **Kolayı → zoru:** Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç. Kişisel plan: 14 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 14. Goblet Squat (`goblet_squat`)

- **Künye:** Kuvvet, squat · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dambılı iki elinle göğsünün önünde dik tut; ayakların kalça ile omuz genişliği arasında. 2) Kalçanı geriye ve aşağı gönder; sırtın düz, topukların yerde kaldığı sürece in. 3) Göğsün açık, ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Göğsünü açık tut
- **Nerede hissedilir:** Bacaklarda ve karında çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtın yuvarlanması · Dambılı göğüsten uzaklaştırmak
- **Kolayı → zoru:** Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 7 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 15. Dumbbell Sumo Squat (`dumbbell_sumo_squat`)

- **Künye:** Kuvvet, squat · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, kalça, iç uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayaklarını omuzlarından geniş aç, uçlarını dışa çevir; tek dambılı iki elinle, kolların aşağıda tut. 2) Gövden dik, dizlerini ayak uçlarının yönünde bükerek in. 3) Ayaklarınla yeri iterek kalk.
- **Kısa ipucu:** Dizlerini dışa aç
- **Nerede hissedilir:** İç uyluğunda, uyluğunun önünde ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizleri içe düşürmek · Sırtı yuvarlamak
- **Kolayı → zoru:** Sumo Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin aşırı öne eğilmesi, Topuk kalkması.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 16. Duvarda oturma (`wall_sit`)

- **Künye:** Kuvvet, squat · Orta · Duvarda · Duvar
- **Çalışan bölge:** ön uyluk; yardımcı: kalça
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sırtını duvara yasla, ayaklarını bir iki adım öne al. 2) Tabanların yerde, tutabileceğin bir derinliğe kadar aşağı kay; daha yukarıda kalmak kolaylaştırır. 3) Rahat nefes alarak bekle, sonra duvardan destekle kalk.
- **Kısa ipucu:** Rahat nefes al, konumunu koru
- **Nerede hissedilir:** Uyluğunun önünde yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Nefesi tutmak · Elleri uyluklara bastırmak
- **Kolayı → zoru:** Sandalyeye dokunarak squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Normal sürümde kapalı, yalnız test sürümünde denenir; hareket sayaçla ve anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Alt Vücut Gücü. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel düşük öncelikli sorun: Eller uyluğun üstünde duruyor; metin elleri uyluğa bastırmamayı söylüyor.

### B. Kalça ve arka bacak (11)

#### 17. Kalça köprüsü (`glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan; dizlerin bükük, ayakların kalça genişliğinde yerde. 2) Ayaklarınla yeri iterek kalçanı omuzlarınla dizlerin arasında düz bir çizgiye kadar kaldır. 3) Üstte bir saniye kalçanı sık, yavaşça in.
- **Kısa ipucu:** Kalçanı sık, belini zorlama
- **Nerede hissedilir:** Kalçanda ve uyluğunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Beli aşırı kavislendirmek
- **Ek not:** Yukarıda kaburgalar aşağıda kalsın; hareket belden değil kalçadan gelir.
- **Kolayı → zoru:** yok → **bu** → Tek bacakla kalça köprüsü
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta kalça ekstansiyonu
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dik ve Rahat, Core ve Pelvis Kontrolü. Kişisel plan: 8 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 18. Ayakta kalça ekstansiyonu (`standing_hip_extension`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Duvara dönük dur, ellerini duvara koy ve hafifçe öne yaslan. 2) Kalçanı sıkarak bir bacağını düz şekilde geriye uzat; küçük bir açıklık yeter, gövden kıpırdamasın. 3) Ayağını yavaşça indir; set bitince taraf değiştir.
- **Kısa ipucu:** Belini oynatmadan bacağını geriye götür
- **Nerede hissedilir:** Geriye uzattığın bacağın kalçasında çalışma.
- **Dikkat, sık yapılan hatalar:** Bacağı belden savurmak
- **Kolayı → zoru:** yok → **bu** → Kalça köprüsü
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç. Kişisel plan: 6 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 19. Dumbbell Glute Bridge (`dumbbell_glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Başlangıç · Yerde · Dambıl (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; dambılı iki elinle kalçanın önünde, leğen kemiğinin üzerinde tut. 2) Ayaklarınla yeri iterek kalçanı kaldır. 3) Üstte bir saniye kalçanı sık, yavaşça in.
- **Kısa ipucu:** Kalçanı sık, belini kavislendirme
- **Nerede hissedilir:** Kalçanda ve uyluğunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Beli aşırı kavislendirmek · Ayak uçlarından itmek
- **Kolayı → zoru:** Kalça köprüsü → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 20. Tek bacakla kalça köprüsü (`single_leg_glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kalça; yardımcı: arka uyluk, yan kalça
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; bir bacağını düz uzat. 2) Yerdeki ayağınla iterek kalçanı kaldır, iki yanı aynı hizada tut. 3) Yavaşça in; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçanın iki yanını eşit tut
- **Nerede hissedilir:** Yerdeki bacağının kalçasında yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın bir yana düşmesi · Beli kavislendirmek
- **Kolayı → zoru:** Kalça köprüsü → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Alt Vücut Gücü. Kişisel plan: 13 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 21. Barbell Glute Bridge (`barbell_glute_bridge`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Halter (mat önerilir)
- **Gerekenler:** bar için yumuşak bir ped, barın bacaklarının üzerinden geçeceği büyüklükte plakalar
- **Çalışan bölge:** kalça; yardımcı: arka uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yerde otur, bara havlu ya da ped sar ve kalça kıvrımına yuvarla. 2) Sırtüstü uzan, dizlerin bükük; barı iki elinle tutup ayaklarınla yeri iterek kalçanı kaldır. 3) Üstte kalçanı sık, yavaşça in; set bitince barı bacaklarına doğru yuvarla.
- **Kısa ipucu:** Kaburgalarını aşağıda tut
- **Nerede hissedilir:** Kalçanda belirgin çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dizleri içe düşürmek
- **Ek not:** Bar bacaklarının üzerinden ancak plakalar yeterince büyükse geçer. Boşluk yetmiyorsa zorlama, dambıllı sürümü yap. Düz bir zeminde çalış ve başlamadan önce plakaları kilitle.
- **Kolayı → zoru:** Dumbbell Glute Bridge → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 22. Yerden nesne alma (`pick_up_hinge`)

- **Künye:** Fonksiyonel, kalçadan eğilme / köprü · Başlangıç · Ayakta · Ekipman yok
- **Gerekenler:** hafif bir nesne
- **Çalışan bölge:** arka uyluk, kalça; yardımcı: bel
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Ayaklarının hemen önüne hafif bir nesne koy, ayakların kalça genişliğinde dur. 2) Kalçanı geriye it, dizlerini bük ve sırtın düz kalırken nesneyi tut. 3) Nesneyi gövdene yakın tutarak ayaklarınla yeri it ve doğrul. 4) Aynı şekilde eğilip nesneyi yerine bırak ve doğrul; bu bir tekrardır.
- **Kısa ipucu:** Nesneyi gövdene yakın tut
- **Nerede hissedilir:** Kalçanda ve uyluklarında çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlayarak uzanmak · Nesneyi uzaktan kaldırmak
- **Kolayı → zoru:** Hip Hinge → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Normal sürümde kapalı, yalnız test sürümünde denenir; hareket sayaçla ve anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: 11 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel orta öncelikli sorun: Yerde alınacak nesne yok.

#### 23. Dumbbell Romanian Deadlift (`dumbbell_rdl`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Ayakta · Dambıl
- **Çalışan bölge:** arka uyluk, kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dik dur; dambıllar uyluklarının önünde, dizlerin hafif bükük. 2) Kalçanı geriye iterek dambılları bacaklarına yakın indir; uyluğunun arkası gerilince dur. 3) Kalçanı öne getirerek doğrul.
- **Kısa ipucu:** Kalçanı geriye it
- **Nerede hissedilir:** Uyluğunun arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Dambılları bacaktan uzaklaştırmak
- **Kolayı → zoru:** Hip Hinge → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 6 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 24. Barbell Romanian Deadlift (`barbell_rdl`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Ayakta · Halter
- **Çalışan bölge:** arka uyluk, kalça
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Barı yerden Deadlift ile ya da sehpadan alıp dik dur; dizlerin hafif bükük. 2) Kalçanı geriye iterek barı bacaklarına yakın indir; uyluğunun arkası gerilince dur. 3) Kalçanı öne getirerek doğrul; set bitince barı kontrollü bırak.
- **Kısa ipucu:** Barı bacaklarına yakın tut
- **Nerede hissedilir:** Uyluğunun arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Dizleri fazla bükmek · Sırtı yuvarlamak
- **Kolayı → zoru:** Dumbbell Romanian Deadlift → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 25. Barbell Deadlift (`barbell_deadlift`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · İleri · Ayakta · Halter
- **Çalışan bölge:** arka uyluk, kalça, ön uyluk; yardımcı: üst sırt
- **Temel doz:** 6 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde, bar ayaklarının orta hizasında; kalçandan eğil, dizlerini bük ve barı bacaklarının hemen dışından tut. 2) Göğsünü aç, sırtını düzle, karnını sık; ayaklarınla yeri iterek barı bacaklarına yakın kaldır. 3) Dik dur; kalçanı geriye gönderip dizlerini bükerek barı aynı yoldan yere bırak ve yeniden hazırlan.
- **Kısa ipucu:** Her tekrara yerde yeniden hazırlan
- **Nerede hissedilir:** Kalçanda, uyluğunun arkasında ve sırtında çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Barı vücuttan uzaklaştırmak · Üstte geriye yaslanmak
- **Ek not:** Hafif yükle başla; sırt düz kalmıyorsa yükü azalt.
- **Kolayı → zoru:** Dumbbell Romanian Deadlift → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 26. Single-Leg Dumbbell RDL (`dumbbell_single_leg_rdl`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · İleri · Ayakta · Dambıl
- **Çalışan bölge:** arka uyluk, kalça; yardımcı: yan kalça
- **Temel doz:** 6 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir ayağının üzerinde dur, dizin hafif bükük; dambılı karşı elinde tut. 2) Kalçandan öne eğil; serbest bacağın geriye uzanırken dambılı duran bacağına yakın indir. 3) Kalçanı öne getirerek doğrul; set bitince taraf değiştir.
- **Kısa ipucu:** Kalçanı yere paralel tut
- **Nerede hissedilir:** Duran bacağının uyluk arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı yana açmak · Sırtı yuvarlamak
- **Ek not:** Dengen zorlanırsa serbest elinle duvara ya da sandalyeye tutun.
- **Kolayı → zoru:** Single-Leg Romanian Deadlift → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Kalça köprüsü
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 136. Hamstring Walkout (`hamstring_walkout`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** arka uyluk; yardımcı: kalça
- **Temel doz:** 4 tekrar, bir tekrar yaklaşık 8 sn; çalışma aralığı 4–8
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük, topukların kalçana yakın; kalçanı kaldırıp köprü kur. 2) Kalçan yukarıdayken topuklarınla sırayla küçük adımlar at, her ayakla yaklaşık iki adım ilerle; belin çukurlaşmaya başlarsa daha erken dur. 3) Aynı küçük adımlarla geri dön; gidiş dönüş bir tekrardır. Set bitince kalçanı yavaşça indir.
- **Kısa ipucu:** Kalçan yukarıda, adımların küçük
- **Nerede hissedilir:** Uyluğunun arkasında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı düşürmek · Büyük adım atmak · Beli çukurlaştırmak
- **Ek not:** Uyluğunun arkasına kramp girerse kalçanı indirip bacağını uzat; sonraki sette daha az adım at.
- **Kolayı → zoru:** Kalça köprüsü → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Yere inmeyeyim → Hip Hinge
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: gizli; hiçbir planda yok.
- **Durum:** metin onayı bekliyor · **görseli yok, bu yüzden gizli**

### C. Baldır, yan kalça ve diz çevresi (8)

#### 27. Parmak ucuna yükselme (`calf_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** baldır
- **Temel doz:** 15 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, dengen için duvara hafifçe tutun. 2) Topuklarını kaldırıp ayak tabanlarının ön kısmında yüksel. 3) Üstte bir saniye bekle, topuklarını yavaşça indir.
- **Kısa ipucu:** Üstte bir saniye bekle
- **Nerede hissedilir:** Baldırlarda çalışma.
- **Dikkat, sık yapılan hatalar:** Topukları hızla düşürmek · Ayak bileğini dışa yatırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Alt Vücut Gücü, Denge ve Günlük Güç. Kişisel plan: 13 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kişi çıplak ayaklı; diğer hareketlerde ayakkabılı.

#### 28. Dambılla parmak ucuna yükselme (`dumbbell_calf_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Gerekenler:** tutunmak için duvar ya da sabit bir destek
- **Çalışan bölge:** baldır
- **Temel doz:** 15 tekrar
- **Nasıl yapılır:** 1) Bir elinde dambıl tut, diğer elinle dengen için duvara hafifçe tutun. 2) İki topuğunu birlikte kaldırıp ayak tabanlarının ön kısmında yüksel. 3) Yavaşça indir; sonraki sette dambılı diğer eline al.
- **Kısa ipucu:** İki topuğunu birlikte, yavaşça indir
- **Nerede hissedilir:** Baldırlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Topukları hızla düşürmek · Ayak bileğini dışa yatırmak
- **Kolayı → zoru:** Parmak ucuna yükselme → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 29. Ayakta yana bacak açma (`standing_hip_abduction`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** yan kalça
- **Temel doz:** 12 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dik dur, bir elinle duvara hafifçe tutun. 2) Bir bacağını düz şekilde yana kaldır; ayak ucun öne baksın. 3) Yavaşça indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Gövdeni dik tut
- **Nerede hissedilir:** Kalçanın yan tarafında çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi yana yatırmak · Ayağı dışa çevirmek
- **Kolayı → zoru:** yok → **bu** → Yan yatarak bacak açma
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 30. Yan yatarak bacak açma (`side_lying_hip_abduction`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** yan kalça
- **Temel doz:** 12 tekrar (her yan için)
- **Nasıl yapılır:** 1) Yan uzan; başını koluna yasla, alttaki dizini bük, kalçaların üst üste olsun. 2) Üstteki bacağını düz ve gövdenden biraz geride tutarak kaldır. 3) Yavaşça indir; set bitince taraf değiştir.
- **Kısa ipucu:** Topuğunu hafif geride tut
- **Nerede hissedilir:** Kalçanın yan tarafında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geriye devirmek · Bacağı öne kaydırmak
- **Kolayı → zoru:** Ayakta yana bacak açma → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta yana bacak açma
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 6 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 31. İzometrik kuadriseps egzersizi (`quad_set`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Oturarak · Ekipman yok
- **Gerekenler:** oturacak sağlam bir yer
- **Çalışan bölge:** ön uyluk
- **Temel doz:** 5 tekrar (her yan için), bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Sandalye ya da koltuk gibi sağlam bir yere otur; bir bacağını öne uzat, topuğun yerde. 2) Uyluğunun önünü sıkıp dizini düzleştir ve 5 saniye tut. 3) Gevşe ve tekrarla; set bitince diğer bacağa geç.
- **Kısa ipucu:** Uyluğunu sık, nefesini tutma
- **Nerede hissedilir:** Uyluğunun önünde kasılma.
- **Dikkat, sık yapılan hatalar:** Nefesi tutmak · Kalçayı kaldırmak
- **Kolayı → zoru:** yok → **bu** → Oturarak diz açma
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 32. Havlu destekli diz ekstansiyonu (`short_arc_quad`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Gerekenler:** rulo yapılmış bir havlu
- **Çalışan bölge:** ön uyluk
- **Temel doz:** 12 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Sırtüstü uzan; bir dizinin altına rulo havlu koy, diğer dizin bükük olsun. 2) Dizinin arkası havluda kalırken topuğunu kaldırıp dizini düzleştir, 2 saniye tut. 3) Yavaşça indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Dizini havluda tut
- **Nerede hissedilir:** Uyluğunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Dizi havludan kaldırmak · Hızlı indirmek
- **Kolayı → zoru:** yok → **bu** → Oturarak diz açma
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak diz açma
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 33. Oturarak diz açma (`seated_knee_extension`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** ön uyluk; yardımcı: kalça önü
- **Temel doz:** 12 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Sağlam bir sandalyede dik otur, ayakların yerde. 2) Uyluğunu kaldırmadan bir dizini yavaşça düzleştir, 2 saniye tut. 3) Kontrollü şekilde indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Uyluğun oturma yerinde kalsın
- **Nerede hissedilir:** Uyluğunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Bacağı savurmak · Geriye yaslanmak
- **Kolayı → zoru:** İzometrik kuadriseps egzersizi → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 34. Düz bacak kaldırma (`straight_leg_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön uyluk, kalça önü; yardımcı: karın
- **Temel doz:** 10 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Sırtüstü uzan; bir dizin bükük ve ayağın yerde, diğer bacağın düz. 2) Düz bacağının uyluğunu sık, bacağını diğer dizinin hizasına kadar kaldır. 3) Yavaşça indir; set bitince diğer bacağa geç.
- **Kısa ipucu:** Önce dizini düz tut, sonra kaldır
- **Nerede hissedilir:** Uyluğunun ve kalçanın önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dizi bükmek
- **Kolayı → zoru:** İzometrik kuadriseps egzersizi → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak diz açma
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### D. İtme: göğüs, omuz, dips (10)

#### 36. Duvar şınavı (`wall_push_up`)

- **Künye:** Kuvvet, yatay itme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Duvara kol boyu uzaklıkta dur, ellerini omuz hizasında ve omuz genişliğinde duvara koy. 2) Dirseklerini bükerek göğsünü duvara yaklaştır. 3) Duvarı iterek başlangıca dön.
- **Kısa ipucu:** Vücudunu düz tut
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geride bırakmak
- **Kolayı → zoru:** yok → **bu** → Sandalyede şınav
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Güçlenmeye Başla, Denge ve Günlük Güç. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 37. Sandalyede şınav (`incline_push_up`)

- **Künye:** Kuvvet, yatay itme · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya, ellerini oturma yerinin kenarına omuz genişliğinde koy. 2) Ayaklarını geriye al; vücudun düz kalırken göğsünü sandalyeye doğru indir. 3) Sandalyeyi iterek başlangıca dön.
- **Kısa ipucu:** Vücudunu düz tut
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri tam yana açmak · Kalçanın çökmesi
- **Kolayı → zoru:** Duvar şınavı → **bu** → Dizler yerde şınav
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Üst Vücut ve Duruş. Kişisel plan: 5 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Sandalye kahverengi; öteki hareketlerde siyah ya da gri.

#### 38. Dizler yerde şınav (`knee_push_up`)

- **Künye:** Kuvvet, yatay itme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dizlerini yumuşak bir zemine koy, ellerin omuzlarından biraz geniş; dizden başa düz bir çizgi oluştur. 2) Dirseklerini bükerek göğsünü yere doğru indir. 3) Yeri iterek kollarını düzle, gövden düz kalsın.
- **Kısa ipucu:** Kalçanı geride bırakma
- **Nerede hissedilir:** Göğsünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geride bırakmak · Başı öne uzatmak
- **Kolayı → zoru:** Sandalyede şınav → **bu** → Şınav
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede şınav
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 10 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 39. Şınav (`push_up`)

- **Künye:** Kuvvet, yatay itme · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuzlarından biraz geniş, vücudun düz. 2) Dirseklerini bükerek göğsün yere yaklaşana kadar in. 3) Yeri iterek vücudunu tek parça hâlinde kaldır.
- **Kısa ipucu:** Karnını sık, vücudunu düz tut
- **Nerede hissedilir:** Göğsünde, kolunun arkasında ve karnında çalışma.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi · Dirsekleri tam yana açmak
- **Ek not:** Belin çöküyorsa bir kolay seviyeye geç; düz vücutla yapılan az tekrar daha değerlidir.
- **Kolayı → zoru:** Dizler yerde şınav → **bu** → Ayaklar yüksekte şınav
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede şınav
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç. Kişisel plan: 14 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 40. Dumbbell Floor Press (`dumbbell_floor_press`)

- **Künye:** Kuvvet, yatay itme · Orta · Yerde · Dambıl (mat önerilir)
- **Çalışan bölge:** göğüs; yardımcı: kolun arkası (triceps), ön omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; dambıllar göğüs hizasında, dirseklerin yerde ve gövdenden yaklaşık 45 derece açık. 2) Dambılları göğsünün üzerine doğru it. 3) Dirseklerin yere hafifçe değene kadar yavaşça indir.
- **Kısa ipucu:** Bileklerini düz tut
- **Nerede hissedilir:** Göğsünde, omzunun önünde ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri yere çarpmak · Dirsekleri tam yana açmak
- **Kolayı → zoru:** Dizler yerde şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 42. Ayaklar yüksekte şınav (`decline_push_up`)

- **Künye:** Kuvvet, yatay itme · İleri · Yerde · Sandalye (mat önerilir)
- **Çalışan bölge:** göğüs, ön omuz; yardımcı: kolun arkası (triceps)
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya; ellerini yere, ayaklarını oturma yerine koy. 2) Vücudun düz, dirseklerini bükerek göğsünü yere doğru indir. 3) Yeri iterek başlangıca dön.
- **Kısa ipucu:** Belini düşürme
- **Nerede hissedilir:** Üst göğüste ve omuzda çalışma.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi · Başı aşağı düşürmek
- **Kolayı → zoru:** Şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Metin sandalyeyi duvara dayatıyor, görselde duvar yok. Aynı eksik aşağıdaki incline_push_up ve sit_to_stand için de geçerli.

#### 43. Dumbbell Lateral Raise (`dumbbell_lateral_raise`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** yan omuz
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Her elinde hafif bir dambılla dik dur, dirseklerin hafif bükük. 2) Kollarını yanlara, omuz hizasına kadar kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Omuzlarını kulaklarından uzak tut
- **Nerede hissedilir:** Omuzlarının yan tarafında çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kulağa çekmek · Gövdeyle savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Omuz yükselmesi, Kolun omuz hizasını aşması, Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 8 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 44. Dumbbell Shoulder Press (`dumbbell_shoulder_press`)

- **Künye:** Kuvvet, baş üstü itme / dips · Orta · Ayakta · Dambıl
- **Çalışan bölge:** ön omuz; yardımcı: kolun arkası (triceps), yan omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakta dik dur; dambılları omuz hizasında tut, bileklerin dirseklerinin üzerinde. 2) Karnını sık, dambılları başının üstüne it. 3) Kontrollü şekilde omuz hizasına indir.
- **Kısa ipucu:** Belini geriye atmadan yukarı it
- **Nerede hissedilir:** Omuzlarında ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dambılları öne kaçırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 7 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 45. Pike şınavı (`pike_push_up`)

- **Künye:** Kuvvet, baş üstü itme / dips · İleri · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön omuz; yardımcı: kolun arkası (triceps)
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Yüksek plank pozisyonundan ayaklarını ellerine yaklaştır, kalçanı kaldırıp ters V oluştur. 2) Dirseklerini bükerek başını ellerinin biraz önüne, yere doğru indir; başına yük bindirme. 3) Yeri iterek kollarını düzle.
- **Kısa ipucu:** Kalçan yukarıda, yük ellerinde kalsın
- **Nerede hissedilir:** Omuzlarında ve kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı düşürmek · Dirsekleri tam yana açmak
- **Kolayı → zoru:** Şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 135. Dar Tutuş Şınav (`close_grip_push_up`)

- **Künye:** Kuvvet, yatay itme · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kolun arkası (triceps); yardımcı: göğüs, ön omuz
- **Temel doz:** 8 tekrar; çalışma aralığı 6–12
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuz genişliğinde ya da biraz daha dar, parmakların öne baksın. 2) Dirseklerini gövdene yakın tutarak göğsünü ellerine doğru indir; vücudun başından topuğuna düz kalsın. 3) Ellerinle yeri iterek kollarını düzle.
- **Kısa ipucu:** Dirseklerin gövdene yakın kalsın
- **Nerede hissedilir:** Kolunun arkasında ve göğsünde çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri yana açmak · Kalçayı düşürmek · Elleri birbirine değdirip bileği zorlamak
- **Ek not:** Bileğin rahatsız olursa ellerini biraz aç ya da hareketi sandalyede yap. Ellerin omuz genişliğinden çok dar olması gerekmez.
- **Kolayı → zoru:** Dizler yerde şınav → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede şınav
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: gizli; hiçbir planda yok.
- **Durum:** metin onayı bekliyor · **görseli yok, bu yüzden gizli**

### E. Çekme: sırt (10)

#### 46. Superman (`superman`)

- **Künye:** Kuvvet, kalçadan eğilme / köprü · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** bel, kalça; yardımcı: üst sırt
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yüzüstü uzan, bakışın yerde; kollarını önünde, bacaklarını arkanda düz uzat. 2) Kollarını ve bacaklarını birkaç santimetre yerden kaldır. 3) Bir saniye bekle, kontrollü şekilde indir.
- **Kısa ipucu:** Boynunu kaldırmadan küçük hareket et
- **Nerede hissedilir:** Sırtta ve kalçada çalışma.
- **Dikkat, sık yapılan hatalar:** Başı geriye atmak · Çok yükseğe kalkmaya çalışmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Bird Dog, Yere inmeyeyim → Y-T-W egzersizi
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Sırt ve Kürek Kemiği. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 47. Resistance Band Row (`band_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Direnç bandı
- **Gerekenler:** bandı bağlamak için sağlam bir nokta
- **Çalışan bölge:** üst sırt, geniş sırt; yardımcı: kolun önü (biceps), arka omuz
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Hasarsız bir bandı göğüs hizasında sağlam bir yere sabitle ve hafifçe çekip dene; geri çekil, uçlarını kolların önde tut. 2) Dirseklerini gövdenin yanından geriye çek, kürek kemiklerini yaklaştır. 3) Kollarını yavaşça öne uzat.
- **Kısa ipucu:** Gövdeni geriye atmadan çek
- **Nerede hissedilir:** Sırtının ortasında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak · Geriye yaslanmak
- **Kolayı → zoru:** Oturarak izometrik havlu çekişi → **bu** → Destekli tek kol dambıl çekişi
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Sırt ve Kürek Kemiği. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 49. Destekli tek kol dambıl çekişi (`dumbbell_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Dambıl
- **Gerekenler:** kaymayan, ağırlığını taşıyan bir destek
- **Çalışan bölge:** geniş sırt, üst sırt; yardımcı: kolun önü (biceps), arka omuz
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir elini sağlam, kaymayan ve ağırlığını taşıyan bir yere daya (sandalye, koltuk ya da yatak). Sırtın düz kalırken kalçandan öne eğil; dambıl diğer elinde. 2) Dirseğini geriye götürerek dambılı kalçana doğru çek; gövden dönmesin. 3) Yavaşça indir; set bitince diğer kola geç.
- **Kısa ipucu:** Gövden dönmeden dirseğini geriye çek
- **Nerede hissedilir:** Sırtında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi döndürmek · Omzu kulağa çekmek
- **Kolayı → zoru:** Resistance Band Row → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin dikleşmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 50. Oturarak izometrik havlu çekişi (`seated_towel_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Gerekenler:** sağlam bir havlu
- **Çalışan bölge:** üst sırt, geniş sırt; yardımcı: kolun önü (biceps)
- **Temel doz:** 6 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Dizlerin hafif bükük, yerde otur; sağlam bir havluyu ayak tabanlarının ortasından geçirip uçlarını tut. 2) Sırtın dik, dirseklerini geriye çekerken ayaklarınla havluyu it. 3) Çekişi 5 saniye sürdür, normal nefes alıp vermeye devam et. Ardından gevşe.
- **Kısa ipucu:** Ayaklarınla karşı koy, gövdeni sallama
- **Nerede hissedilir:** Sırtında, kürek kemiklerinin arasında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Omuzları kaldırmak
- **Ek not:** Yerde sırtını dik tutarak rahat oturabiliyorsan yap. Sırtın yuvarlanıyorsa sert bir minderin üzerine otur ya da ayakta yapılan havlu hareketini seç.
- **Kolayı → zoru:** Havluyla izometrik yana açış → **bu** → Destekli tek kol dambıl çekişi
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; yerine gelen: Yere inmeyeyim → Havluyla izometrik yana açış
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 11 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Bacaklar düz; metin dizleri hafif bükük istiyor.

#### 51. Barbell Bent-Over Row (`barbell_row`)

- **Künye:** Kuvvet, yatay çekme · İleri · Ayakta · Halter
- **Çalışan bölge:** geniş sırt, üst sırt; yardımcı: kolun önü (biceps), bel
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Barı yerden Deadlift ile kaldır; dizlerini hafifçe bük, kalçandan yaklaşık 45 derece öne eğil. 2) Gövdeni sabit tutarak barı göbeğine doğru çek, kürek kemiklerini yaklaştır. 3) Yavaşça indir; set bitince dizlerini büküp barı yere bırak.
- **Kısa ipucu:** Gövdeni kaldırarak hız alma
- **Nerede hissedilir:** Sırtında ve kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak · Sırtı yuvarlamak
- **Kolayı → zoru:** Destekli tek kol dambıl çekişi → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Resistance Band Row
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Gövdenin dikleşmesi.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 52. Band Pull-Apart (`band_pull_apart`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Direnç bandı
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur; bandı omuz hizasında, kolların önde ve omuz genişliğinde tut. 2) Kollarını düz tutarak bandı yanlara aç, kürek kemiklerini yaklaştır. 3) Kollarını yavaşça öne getir.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Kürek kemiklerinin arasında ve omuzlarının arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak · Beli öne itmek
- **Kolayı → zoru:** Kürek kemiklerini birbirine yaklaştırma → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Dik ve Rahat. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 53. Havluyla izometrik yana açış (`towel_pull_apart`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Ayakta · Ekipman yok
- **Gerekenler:** sağlam bir havlu
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Dik dur; bir havluyu göğüs hizasında, kolların önde ve omuz genişliğinde gergin tut. 2) Havluyu yanlara doğru çek, kürek kemiklerini yaklaştır; havlu gergin kalsın. 3) Çekişi 5 saniye sürdür, normal nefes alıp vermeye devam et. Ardından gevşe.
- **Kısa ipucu:** Havluyu yanlara çek
- **Nerede hissedilir:** Kürek kemiklerinin arasında ve omuzların arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kulaklara çekmek · Nefesi tutmak
- **Ek not:** Başlangıç için uygun bir hareket: havlu uzamaz, kasların sabit bir çekişe karşı çalışır.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 5 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel orta öncelikli sorun: Havlu direnç bandı gibi uzamış; havlu uzamaz.

#### 54. Yüzüstü dirsek çekişi (`prone_elbow_row`)

- **Künye:** Kuvvet, yatay çekme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Gerekenler:** ince bir havlu
- **Çalışan bölge:** üst sırt, arka omuz
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Yüzüstü yat, alnını ince katlanmış bir havluya koy; dirsekler bükük, eller omuz hizasında yerde. 2) Dirseklerini yerden kaldırıp geriye, kaburgalarına doğru çek. 3) Bir saniye tut, yavaşça indir.
- **Kısa ipucu:** Boynun uzun, dirseklerin kaburgalarına
- **Nerede hissedilir:** Sırtının üst kısmında, kürek kemiklerinin çevresinde çalışma.
- **Dikkat, sık yapılan hatalar:** Başı kaldırmak · Beli kavislendirmek
- **Kolayı → zoru:** Havluyla izometrik yana açış → **bu** → Y-T-W egzersizi
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Havluyla izometrik yana açış
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İkinci karede kollar başın üstünde uzanıyor; dirseklerin geriye çekildiği kare yok.

#### 55. Y-T-W egzersizi (`ytw_raise`)

- **Künye:** Kuvvet, yatay çekme · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 4 tekrar, bir tekrar yaklaşık 9 sn
- **Nasıl yapılır:** 1) Dizlerini hafifçe bük, sırtın düz kalırken kalçandan öne eğil; kolların aşağıda. 2) Başparmakların yukarı bakarken kollarını Y şeklinde kaldır ve indir; ardından yanlara açarak T yap ve indir. 3) Dirseklerini büküp geriye çekerek W yap ve indir. Üç harf bir tekrardır; her harfte kürek kemiklerini yaklaştır.
- **Kısa ipucu:** Y, T, W ve başa dön
- **Nerede hissedilir:** Üst sırtta ve arka omuzda çalışma.
- **Dikkat, sık yapılan hatalar:** Omuzları kulağa çekmek · Kolları savurmak
- **Kolayı → zoru:** Kürek kemiklerini birbirine yaklaştırma → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Normal sürümde kapalı, yalnız test sürümünde denenir; hareket sayaçla ve anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Sırt ve Kürek Kemiği. Kişisel plan: 13 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 56. Dumbbell Reverse Fly (`dumbbell_reverse_fly`)

- **Künye:** Kuvvet, yatay çekme · Orta · Ayakta · Dambıl
- **Çalışan bölge:** arka omuz, üst sırt
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Hafif dambıllarla dizlerini biraz bük, sırtın düz kalırken kalçandan öne eğil; kolların aşağıda. 2) Dirseklerin hafif bükük, kollarını yanlara aç ve kürek kemiklerini yaklaştır. 3) Yavaşça indir.
- **Kısa ipucu:** Boynunu sırtınla aynı çizgide tut
- **Nerede hissedilir:** Sırtının üst kısmında ve omzunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Başı kaldırmak · Ağırlığı savurmak
- **Ek not:** Sırtının üst kısmını ve omuzlarının arkasını çalıştırır; hafif ağırlık yeterlidir.
- **Kolayı → zoru:** Band Pull-Apart → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

### F. Kollar (7)

#### 57. Triceps Kickback (`dumbbell_kickback`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** kolun arkası (triceps)
- **Temel doz:** 12 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dizlerini hafifçe bük, sırtın düz kalırken kalçandan öne eğil; dambıl bir elinde, dirseğin gövdenin yanında bükük. 2) Üst kolunu sabit tutarak dirseğini geriye doğru düzleştir. 3) Yavaşça geri bük; set bitince diğer kola geç.
- **Kısa ipucu:** Üst kolunu sabit tut
- **Nerede hissedilir:** Kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Kolu savurmak · Sırtı yuvarlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Üst kol tam yatay değil; hareket yine anlaşılıyor.

#### 58. Lying Dumbbell Triceps Extension (`dumbbell_lying_triceps_extension`)

- **Künye:** Kuvvet, tek eklem · Orta · Yerde · Dambıl (mat önerilir)
- **Çalışan bölge:** kolun arkası (triceps)
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, dizlerin bükük; dambılları kolların düz, göğsünün üzerinde tut. 2) Üst kollarını sabit tutarak dirseklerini bük, dambılları başının iki yanına doğru indir. 3) Kollarını yeniden düzle.
- **Kısa ipucu:** Üst kollarını sabit tut
- **Nerede hissedilir:** Kolunun arkasında çalışma.
- **Dikkat, sık yapılan hatalar:** Dirsekleri yana açmak · Hızlı indirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Triceps Kickback, Belime nazik → Duvar şınavı
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 59. Dumbbell Biceps Curl (`dumbbell_biceps_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** kolun önü (biceps); yardımcı: önkol
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur; her elinde bir dambıl, avuçların öne, dirseklerin gövdenin yanında. 2) Dirseklerini sabit tutarak dambılları omuzlarına doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak · Dirsekleri öne kaçırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Dirseğin öne kayması, Gövdenin savrulması.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 60. Hammer Curl (`hammer_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Dambıl
- **Çalışan bölge:** kolun önü (biceps), önkol
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur; dambılları avuçların birbirine bakacak şekilde, kolların yanında tut. 2) Dirseklerini sabit tutarak dambılları omuzlarına doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde ve önkolunda çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 61. Concentration Curl (`concentration_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Oturarak · Dambıl + Sandalye
- **Çalışan bölge:** kolun önü (biceps)
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Sağlam bir sandalyede bacakların açık otur; dambılı bir elinle tut, üst kolunun dirseğe yakın kısmını aynı taraftaki uyluğunun iç yüzüne daya. 2) Üst kolunu sabit tutarak dambılı omzuna doğru kaldır. 3) Yavaşça indir; set bitince diğer kola geç.
- **Kısa ipucu:** Üst kolunu uyluğunda sabitle
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Üst kolu uyluktan ayırmak · Hızlı indirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 62. Resistance Band Biceps Curl (`band_biceps_curl`)

- **Künye:** Kuvvet, tek eklem · Başlangıç · Ayakta · Direnç bandı
- **Çalışan bölge:** kolun önü (biceps); yardımcı: önkol
- **Temel doz:** 15 tekrar
- **Nasıl yapılır:** 1) Bandın ortasına bas, uçlarını avuçlar öne bakacak şekilde tut. 2) Dirsekleri sabit tutarak ellerini omzuna doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 63. Barbell Biceps Curl (`barbell_curl`)

- **Künye:** Kuvvet, tek eklem · Orta · Ayakta · Halter
- **Çalışan bölge:** kolun önü (biceps); yardımcı: önkol
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dik dur; barı omuz genişliğinde, avuçların öne bakacak şekilde tut. 2) Dirseklerini sabit tutarak barı omuzlarına doğru kaldır. 3) Yavaşça indir.
- **Kısa ipucu:** Dirseklerini sabit tut
- **Nerede hissedilir:** Kolunun önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyle savurmak · Beli kavislendirmek
- **Kolayı → zoru:** Dumbbell Biceps Curl → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Dirseğin öne kayması, Gövdenin savrulması.
- **Nerede geçiyor:** Hazır program: Halterle Temel Güç. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

### G. Karın ve gövde (15)

#### 64. Bird Dog (`bird_dog`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, bel; yardımcı: kalça
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Ellerin omuzlarının, dizlerin kalçanın altında olacak şekilde dört ayak pozisyonu al. 2) Bir kolunu öne, karşı bacağını geriye uzat; gövden kıpırdamasın. 3) İki saniye bekle, yavaşça dön ve taraf değiştir.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Sırtında, karnında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın yana açılması · Beli çukurlaştırmak
- **Ek not:** Hareket küçük olabilir; amaç gövdenin sabit kalması.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta kalça ekstansiyonu, Dizlerime nazik → Dead Bug
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Sırt ve Kürek Kemiği, Core ve Pelvis Kontrolü. Kişisel plan: 17 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 65. Destekli Standing Bird Dog (`standing_bird_dog`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Başlangıç · Ayakta · Ekipman yok
- **Gerekenler:** tutunmak için sağlam bir sandalye ya da duvar
- **Çalışan bölge:** karın, kalça; yardımcı: yan kalça
- **Temel doz:** 6 tekrar (her yan için), bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Dik dur; bir elini sağlam bir sandalyenin arkasına ya da yanındaki duvara koy. 2) Boştaki kolunu öne, karşı bacağını geriye uzat; gövden kıpırdamasın. 3) İki saniye bekle ve dön; bu tarafı bitirince iki ayağın yerdeyken destek elini değiştir.
- **Kısa ipucu:** Taraf değiştirirken iki ayağın yerde
- **Nerede hissedilir:** Karnında, sırtında ve kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Kalçayı yana döndürmek
- **Kolayı → zoru:** yok → **bu** → Bird Dog
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Normal sürümde kapalı, yalnız test sürümünde denenir; hareket sayaçla ve anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 16 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel kritik öncelikli sorun: Uzanan kol ve bacak aynı tarafta görünüyor, gövde fazla öne eğik.

#### 66. Dead Bug (`dead_bug`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın; yardımcı: kalça önü
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Sırtüstü uzan; kolların tavana doğru, dizlerin kalçanın üstünde 90 derece bükük. 2) Belini yerde tutarak bir kolunu başının arkasına, karşı bacağını ileriye doğru yavaşça uzat. 3) Başlangıca dön, diğer kol ve bacakla tekrarla.
- **Kısa ipucu:** Belini yerde tut
- **Nerede hissedilir:** Karnında kontrollü çalışma.
- **Dikkat, sık yapılan hatalar:** Belin yerden kalkması · Nefesi tutmak
- **Ek not:** Belin kalkıyorsa bacağını daha az uzat; burada önemli olan kontroldür.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Standing Side Crunch
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dambılla Güç, Halterle Temel Güç, Üst Vücut ve Duruş, Core ve Pelvis Kontrolü. Kişisel plan: 17 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: Uzanan kol ve bacak aynı tarafta. Doğrusu çapraz kol ve bacaktır. dead_bug_b.webp doğru, referans olarak kullanılabilir.

#### 67. Sırtüstü bacak kaldırma (`leg_raise`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, kalça önü
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan, ellerin iki yanında; belini hafifçe yere yaklaştır. 2) Bacaklarını birlikte yukarı kaldır; zor geliyorsa dizlerini bük. 3) Belin yerde kaldığı sürece yavaşça indir.
- **Kısa ipucu:** Belini yerde tut
- **Nerede hissedilir:** Karnında ve kalçanın önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Bacakları hızla bırakmak
- **Ek not:** Bacaklar düzken hareket belirgin biçimde zorlaşır. Dizlerini bükerek başlamak doğru bir seçenektir.
- **Kolayı → zoru:** Dead Bug → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Dead Bug
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 7 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 68. Pallof Press (`pallof_press`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Orta · Ayakta · Direnç bandı
- **Gerekenler:** bandı bağlamak için sağlam bir nokta
- **Çalışan bölge:** yan karın, karın
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bandı göğüs hizasında, yan tarafında sağlam bir yere sabitle ve hafifçe çekip dene; bant gergin olacak kadar uzaklaş ve iki elinle göğsünde tut. 2) Bandı düz öne it; gövdenin ve kalçanın banda doğru dönmesine izin verme. 3) Ellerini göğsüne geri çek; set bitince taraf değiştir.
- **Kısa ipucu:** Göğsün ve kalçan karşıya baksın
- **Nerede hissedilir:** Karnında, özellikle yanlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı döndürmek
- **Kolayı → zoru:** Dead Bug → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 69. Sandalyede Plank (`incline_plank`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** karın; yardımcı: ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya; ellerini omuz genişliğinde oturma yerine koy. 2) Ayaklarını geriye al; vücudun başından topuğuna düz bir çizgi olsun. 3) Karnını sık, normal nefes alarak bekle; bitince sandalyeye doğru adım at.
- **Kısa ipucu:** Karnını sık, nefesini tutma
- **Nerede hissedilir:** Karnında ve omuzlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı yukarı kaldırmak · Belin çökmesi
- **Kolayı → zoru:** yok → **bu** → Plank
- **Kime uygun:** yerine gelen: Yere inmeyeyim → Duvarda Plank
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Güçlenmeye Başla. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Metin sandalyeyi duvara dayatıyor, görselde duvar yok. Aynı eksik aşağıdaki incline_push_up ve sit_to_stand için de geçerli.

#### 70. Duvarda Plank (`wall_plank`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Başlangıç · Duvarda · Duvar
- **Çalışan bölge:** karın; yardımcı: ön omuz
- **Temel doz:** 20 sn
- **Nasıl yapılır:** 1) Duvara bir adım uzakta dur; önkollarını duvara yasla, dirseklerin omuz hizasında. 2) Ayaklarını biraz geriye al; vücudun başından topuğuna düz bir çizgi olsun. 3) Karnını hafifçe sık, normal nefes alarak bekle; bitince duvara doğru adım at.
- **Kısa ipucu:** Kalçanı düz çizgide tut
- **Nerede hissedilir:** Karnında ve omuzlarında hafif çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı geriye çıkarmak · Belin çökmesi
- **Ek not:** Yere inmeden plank çalışmanın en kolay yoludur; plank basamaklarının ilkidir.
- **Kolayı → zoru:** yok → **bu** → Sandalyede Plank
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Vücut hattının bozulması.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 10 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: İlk karede eller duvarda, ikincide kişi yalnızca ayakta duruyor. Metin önkol ister.

#### 71. Plank (`plank`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın; yardımcı: ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Önkollarını yere koy, dirseklerin omuzlarının altında olsun. 2) Bacaklarını geriye uzat, dizlerini yerden kaldır; vücudun başından topuğuna düz bir çizgi olsun. 3) Karnını ve kalçanı sık, normal nefes alarak bekle; bitince dizlerini yere indir.
- **Kısa ipucu:** Kalçanı sık, belini düşürme
- **Nerede hissedilir:** Karnında, kalçanda ve omuzlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi · Nefesi tutmak
- **Ek not:** Süreden önce duruş gelir: belin çökmeye başladığında seti bitir.
- **Kolayı → zoru:** Sandalyede Plank → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Sandalyede Plank
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Halterle Temel Güç, Kondisyon 2. Kişisel plan: 14 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel kritik öncelikli sorun: İkinci karede dizler yerde: iki ayrı varyasyon karışmış.

#### 72. Shoulder Tap (`shoulder_tap`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, yan karın; yardımcı: ön omuz
- **Temel doz:** 10 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ayaklarını biraz aç. 2) Bir elini kaldırıp karşı omzuna dokun. 3) Elini yere koy, diğer elinle tekrarla.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Karnında ve omuzlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın sallanması
- **Kolayı → zoru:** Sandalyede Plank → **bu** → Plank to Push-Up
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç. Kişisel plan: 7 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 73. Plank to Push-Up (`plank_to_push_up`)

- **Künye:** Kuvvet, gövde (bel çukuruna direnç) · İleri · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, kolun arkası (triceps); yardımcı: göğüs, ön omuz
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 4 sn
- **Nasıl yapılır:** 1) Önkol plankında başla; dirseklerin omuzlarının altında. 2) Önce bir elini, sonra diğerini omzunun altına koyup kollarını düzle. 3) Aynı sırayla önkollarına in; her tekrarda başlayan kolu değiştir.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Kolunun arkasında, omuzlarında ve karnında yoğun çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın sallanması · Belin çökmesi
- **Kolayı → zoru:** Shoulder Tap → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Normal sürümde kapalı, yalnız test sürümünde denenir; hareket sayaçla ve anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 74. Oturarak yürüyüş (`seated_march`)

- **Künye:** Fonksiyonel, gövde (karın bükme) · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** kalça önü; yardımcı: karın
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sandalyede dik otur, sırtını dayama; ayakların yerde. 2) Bir dizini kaldır, ayağını kontrollü şekilde indir. 3) Bacaklarını sırayla değiştir, kollarını yürür gibi salla.
- **Kısa ipucu:** Sırtını dik tut
- **Nerede hissedilir:** Kalçanın önünde ve karnında çalışma.
- **Dikkat, sık yapılan hatalar:** Arkaya yaslanmak · Ayağı yere vurmak
- **Kolayı → zoru:** yok → **bu** → Yerinde yürüyüş
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Kondisyon Temeli, Denge ve Günlük Güç. Kişisel plan: 5 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 75. Diz destekli Side Plank (`side_plank`)

- **Künye:** Kuvvet, gövde (dönmeye direnç) · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** yan karın; yardımcı: yan kalça, karın
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Yan uzan; dirseğin omzunun altında, dizlerin bükük ve üst üste. 2) Alt dizin ve önkolunla yeri iterek kalçanı kaldır; dizlerinden başına düz bir çizgi oluştur ve nefes alarak bekle. 3) Süre bitince yavaşça in ve taraf değiştir.
- **Kısa ipucu:** Alt dizinle it, kalçanı düşürme
- **Nerede hissedilir:** Yere yakın taraftaki yan karnında ve omzunda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın düşmesi · Gövdenin öne dönmesi
- **Kolayı → zoru:** Sandalyede Plank → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Pallof Press
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Kalçanın düşmesi, Kalçanın yukarıda kalması.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Halterle Temel Güç, Core ve Pelvis Kontrolü, Sağlam Adımlar. Kişisel plan: 17 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel kritik öncelikli sorun: İlk karede bacaklar düz, ikincide dizler bükük ve kalça yerde. Metin bükük dizle başlar.

#### 76. Standing Side Crunch (`standing_side_crunch`)

- **Künye:** Kuvvet, gövde (karın bükme) · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** yan karın; yardımcı: karın
- **Temel doz:** 10 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dik dur, ağırlığını bir ayağına ver; parmak uçların başının yanında. 2) Diğer dizini yana kaldırırken aynı taraftaki dirseğini ona yaklaştır. 3) Ayağını indir, yeniden dikleş; set bitince taraf değiştir.
- **Kısa ipucu:** Aynı taraftaki diz ve dirseği yaklaştır
- **Nerede hissedilir:** Yan karnında çalışma.
- **Dikkat, sık yapılan hatalar:** Öne eğilmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Bir el belde, diz öne kalkıyor; metin iki eli başın yanında, dizi yanda ister.

#### 77. Bicycle Crunch (`bicycle_crunch`)

- **Künye:** Kuvvet, gövde (karın bükme) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, yan karın; yardımcı: kalça önü
- **Temel doz:** 10 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Sırtüstü uzan; parmak uçların kulaklarının yanında, dizlerin kalçanın üstünde. 2) Kürek kemiklerini kaldır; gövdeni bir dizine doğru döndürürken diğer bacağını uzat. 3) Kontrollü şekilde diğer tarafa geç.
- **Kısa ipucu:** Başını ellerinle çekme
- **Nerede hissedilir:** Karnının önünde ve yanlarında çalışma.
- **Dikkat, sık yapılan hatalar:** Boynu çekmek · Hızla sallanmak
- **Kolayı → zoru:** Dead Bug → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene kişisel planda hiç gelmez; yerine gelen: Belime nazik → Dead Bug
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç. Kişisel plan: 6 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında ölçek ya da açı farkı.

#### 137. Side Plank (`side_plank_straight`)

- **Künye:** Kuvvet, gövde (yana eğilmeye direnç) · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** yan karın; yardımcı: yan kalça, karın
- **Temel doz:** 15 sn (her yan için); çalışma aralığı 15–40 sn
- **Nasıl yapılır:** 1) Yan uzan; dirseğin omzunun altında, bacakların düz, ayakların üst üste. Dengen zorlanırsa üstteki ayağını öne koy. 2) Önkolun ve ayağınla yeri iterek kalçanı kaldır; ayaklarından başına düz bir çizgi oluştur ve nefes alarak bekle. 3) Süre bitince yavaşça in ve taraf değiştir.
- **Kısa ipucu:** Ayaklarından başına tek çizgide kal
- **Nerede hissedilir:** Yere yakın taraftaki yan karnında, kalçanda ve omzunda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın düşmesi · Gövdenin öne dönmesi · Omzun kulağa yaklaşması
- **Ek not:** Çizgin bozulmaya başlayınca seti bitir; kalan süreyi dizlerinden destek alarak tamamlayabilirsin.
- **Kolayı → zoru:** Diz destekli Side Plank → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Pallof Press
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: gizli; hiçbir planda yok.
- **Durum:** metin onayı bekliyor · **görseli yok, bu yüzden gizli**

### H. Taşıma ve gündelik (3)

#### 78. Farmer's March (`farmer_carry_march`)

- **Künye:** Fonksiyonel, taşıma / gündelik · Orta · Ayakta · Dambıl
- **Çalışan bölge:** önkol, karın; yardımcı: üst sırt, yan kalça
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Her elinde bir dambılla dik dur, kolların yanında. 2) Omuzların aşağıda, dizlerini sırayla kaldırarak yerinde yavaşça yürü. 3) Gövdeni sabit tut; süre bitince dambılları kontrollü şekilde bırak.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Ellerinde, omuzlarında ve gövdende çalışma.
- **Dikkat, sık yapılan hatalar:** Yana yatmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 79. Tek dambılla yerinde yürüyüş (`dumbbell_suitcase_carry`)

- **Künye:** Fonksiyonel, taşıma / gündelik · Orta · Ayakta · Dambıl
- **Çalışan bölge:** yan karın, önkol; yardımcı: yan kalça
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir elinde dambılla dik dur, omuzların aynı hizada. 2) Gövdeni eğmeden yerinde adımla. 3) Süre bitince dur, dambılı diğer eline al ve tekrarla.
- **Kısa ipucu:** Yana eğilme, dik kal
- **Nerede hissedilir:** Gövdenin yanlarında, elinde ve omzunda çalışma.
- **Dikkat, sık yapılan hatalar:** Ağırlığa doğru eğilmek · Omzu düşürmek
- **Kolayı → zoru:** Farmer's March → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Dambılla Güç. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel sorunsuz

#### 80. Yerden kalkma (`floor_to_stand`)

- **Künye:** Fonksiyonel, taşıma / gündelik · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: karın
- **Temel doz:** 3 tekrar, bir tekrar yaklaşık 12 sn
- **Nasıl yapılır:** 1) Yerde otur; ellerinden destek alıp yan dön ve dizlerinin üzerine geç. 2) Bir ayağını öne koy, ellerini öndeki uyluğuna yerleştir. 3) Ön ayağınla yeri iterek kalk; aynı yoldan kontrollü şekilde yere oturmaya dön. Bu bir tekrardır.
- **Kısa ipucu:** Her adımda dengeni bul
- **Nerede hissedilir:** Bacaklarında ve gövdende çalışma.
- **Dikkat, sık yapılan hatalar:** Acele etmek · Destek almaktan kaçınmak
- **Kolayı → zoru:** Sandalyeden kalkma → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### I. Kardiyo (17)

#### 81. Gölge boksu (`shadow_boxing`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön omuz, yan karın; yardımcı: karın
- **Temel doz:** 40 sn
- **Nasıl yapılır:** 1) Bir ayağın önde dur; dizlerin hafif bükük, ellerin çene hizasında. 2) Yumruğunu öne uzatırken gövdeni hafifçe o yöne döndür. 3) Elini çenene geri çek, diğer kolunla devam et.
- **Kısa ipucu:** Omuzlarını gevşek tut
- **Nerede hissedilir:** Omuzlarda ve karında ısınma.
- **Dikkat, sık yapılan hatalar:** Dirseği sertçe kilitlemek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo. Kişisel plan: 10 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 82. Step-Back Burpee (`step_back_burpee`)

- **Künye:** Kardiyo, kardiyo · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** ön uyluk, göğüs; yardımcı: karın, kalça
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 6 sn
- **Nasıl yapılır:** 1) Ayakta başla, çömelip ellerini omuz genişliğinde yere koy. 2) Ayaklarını tek tek geriye alıp yüksek plank pozisyonuna geç. 3) Ayaklarını tek tek öne getir ve ayağa kalk; sonraki tekrara diğer ayakla başla.
- **Kısa ipucu:** Plankta vücudunu düz tut
- **Nerede hissedilir:** Tüm vücutta çalışma.
- **Dikkat, sık yapılan hatalar:** Plankta belin çökmesi
- **Kolayı → zoru:** yok → **bu** → Burpee
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; yerine gelen: Yere inmeyeyim → Step Jack
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 7 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Ayakta karesi solda, diğer kareler sağda; kişi yatayda yer değiştiriyor. Bir karede kıyafet farklı.

#### 83. Burpee (`burpee`)

- **Künye:** Kardiyo, kardiyo · İleri · Yerde · Ekipman yok (mat önerilir) · zıplamalı
- **Çalışan bölge:** ön uyluk, göğüs; yardımcı: karın, kalça, baldır
- **Temel doz:** 8 tekrar, bir tekrar yaklaşık 5 sn
- **Nasıl yapılır:** 1) Ayakta başla, çömelip ellerini omuz genişliğinde yere koy. 2) Ayaklarını birlikte geriye sıçratıp yüksek plank pozisyonuna geç. 3) Ayaklarını öne sıçrat, doğrul ve hafifçe zıpla; yumuşakça in, dengeni kurup tekrarla.
- **Kısa ipucu:** Plankta vücudunu düz tut
- **Nerede hissedilir:** Yoğun tüm vücut çalışması.
- **Dikkat, sık yapılan hatalar:** Belin çökmesi
- **Kolayı → zoru:** Step-Back Burpee → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; yerde: “Yere inmeyeyim” diyene gelmez; “Dizlerime nazik” diyene kişisel planda hiç gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Ayakta karesi solda, diğer kareler sağda; kişi yatayda yer değiştiriyor. Bir karede kıyafet farklı.

#### 84. Yerinde hızlı adımlar (`fast_feet`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** baldır, ön uyluk
- **Temel doz:** 20 sn
- **Nasıl yapılır:** 1) Dizlerini hafifçe bük, ağırlığını ayak tabanlarının ön kısmına ver. 2) Yerinde küçük ve çok hızlı adımlar at. 3) Gövdeni sabit tut, nefes almaya devam et.
- **Kısa ipucu:** Küçük ve hızlı bas
- **Nerede hissedilir:** Baldırlarında çalışma, nabzında artış.
- **Dikkat, sık yapılan hatalar:** Sert ve ağır basmak · Nefesi tutmak
- **Kolayı → zoru:** Yerinde yürüyüş → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 85. Step Jack (`step_jack`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** ön uyluk, yan omuz; yardımcı: baldır
- **Temel doz:** 40 sn
- **Nasıl yapılır:** 1) Ayakların bitişik, kolların yanında başla. 2) Bir ayağını yana açarken kollarını başının üstüne kaldır. 3) Ayağını ve kollarını geri topla, diğer tarafla tekrarla.
- **Kısa ipucu:** Ritmini koru
- **Nerede hissedilir:** Omuzlarında ve bacaklarında ısınma.
- **Dikkat, sık yapılan hatalar:** Dizleri içe düşürmek
- **Kolayı → zoru:** yok → **bu** → Jumping Jack
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Kondisyon Temeli. Kişisel plan: 8 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 86. Jumping Jack (`jumping_jack`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** ön uyluk, baldır; yardımcı: yan omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Ayakların bitişik, kolların yanında başla. 2) Zıplayarak ayaklarını yana aç, kollarını başının üstüne kaldır. 3) Tekrar zıplayarak ayaklarını ve kollarını topla.
- **Kısa ipucu:** Yumuşak in
- **Nerede hissedilir:** Nabzının yükseldiğini hissedersin.
- **Dikkat, sık yapılan hatalar:** Topuklarla sert inmek
- **Kolayı → zoru:** Step Jack → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Kondisyon 2. Kişisel plan: 5 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 87. Yerinde yürüyüş (`march_in_place`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça önü, ön uyluk; yardımcı: baldır
- **Temel doz:** 40 sn
- **Nasıl yapılır:** 1) Dik dur, kollarını yanında serbest bırak. 2) Dizlerini sırayla kalça hizasına doğru kaldır. 3) Karşı kolunu öne salla, ayağını yumuşakça yere bas.
- **Kısa ipucu:** Dik dur, rahat nefes al
- **Nerede hissedilir:** Bacaklarında ısınma, nabzında hafif artış.
- **Dikkat, sık yapılan hatalar:** Gövdeyi geriye yatırmak
- **Kolayı → zoru:** yok → **bu** → High Knees
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Alt Vücut Gücü, Kondisyon Temeli, Kondisyon 2. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 88. Topukları kalçaya çekme (`butt_kicks`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** arka uyluk; yardımcı: baldır
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur ve yerinde hafifçe koşmaya başla. 2) Topuklarını sırayla kalçana doğru çek; dizlerin aşağıyı göstersin. 3) Ayağını yumuşakça yere bas, kollarını koşar gibi kullan.
- **Kısa ipucu:** Topuğunu kalçana çek
- **Nerede hissedilir:** Uyluğunun arkasında çalışma, nabzında artış.
- **Dikkat, sık yapılan hatalar:** Öne eğilmek · Dizleri öne savurmak
- **Kolayı → zoru:** Yerinde yürüyüş → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki karede de aynı bacak kalkık; sırayla yapıldığı anlaşılmıyor.

#### 89. Ayakta diz çekme (`standing_knee_drive`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça önü, karın; yardımcı: ön uyluk
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir ayağını geriye al, kollarını başının üstüne uzat. 2) Arkadaki dizini öne ve yukarı çekerken ellerini dizine doğru indir. 3) Ayağını geriye bırak, kollarını yeniden uzat; süre bitince taraf değiştir.
- **Kısa ipucu:** Karnını sık, dizini çek
- **Nerede hissedilir:** Karında ve kalça önünde çalışma.
- **Dikkat, sık yapılan hatalar:** Belini kamburlaştırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo, Kondisyon Temeli. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel kritik öncelikli sorun: İki karede de diz yukarıda. Metindeki başlangıç (ayak geride, kollar yukarıda) hiç görünmüyor.

#### 90. High Knees (`high_knees`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** kalça önü, ön uyluk; yardımcı: baldır, karın
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur ve yerinde koşmaya başla. 2) Dizlerini sırayla, hızlı bir tempoyla kalça hizasına doğru kaldır. 3) Ayak tabanının ön kısmına yumuşakça bas, kollarını koşar gibi kullan.
- **Kısa ipucu:** Gövdeni dik tut
- **Nerede hissedilir:** Kalça önünde ve karında çalışma.
- **Dikkat, sık yapılan hatalar:** Gövdeyi geriye atmak
- **Kolayı → zoru:** Yerinde yürüyüş → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Kondisyon 2. Kişisel plan: 5 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kıyafet diğer görsellerden farklı.

#### 91. Incline Mountain Climber (`incline_mountain_climber`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Sandalye
- **Çalışan bölge:** karın, kalça önü; yardımcı: ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sağlam bir sandalyeyi duvara daya, ellerini oturma yerine koy. 2) Ayaklarını geriye al; vücudun başından topuğuna düz bir çizgi olsun. 3) Dizlerini sırayla göğsüne doğru çek, ayağını geri koy.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Karında ve omuzlarda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçayı yukarı kaldırmak · Hızlanıp düz çizgiyi bozmak
- **Kolayı → zoru:** Yerinde yürüyüş → **bu** → Mountain Climber
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Metin sandalyeyi duvara dayatıyor, görselde duvar yok. Aynı eksik aşağıdaki incline_push_up ve sit_to_stand için de geçerli.

#### 92. Mountain Climber (`mountain_climber`)

- **Künye:** Kardiyo, kardiyo · Orta · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** karın, kalça önü; yardımcı: ön omuz, göğüs
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuzlarının altında, vücudun düz. 2) Bir dizini göğsüne doğru çek. 3) Bacaklarını hızlı bir tempoyla sırayla değiştir, kalçanı omuz hizasında tut.
- **Kısa ipucu:** Omuzların ellerinin üstünde kalsın
- **Nerede hissedilir:** Karnında ve omuzlarında çalışma, nabzında artış.
- **Dikkat, sık yapılan hatalar:** Kalçanın aşağı düşmesi · Kalçayı yukarı kaldırmak
- **Kolayı → zoru:** Incline Mountain Climber → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Kondisyon 2. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 93. Plank Jack (`plank_jack`)

- **Künye:** Kardiyo, kardiyo · Orta · Yerde · Ekipman yok (mat önerilir) · zıplamalı
- **Çalışan bölge:** karın; yardımcı: yan kalça, ön omuz
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Yüksek plank pozisyonuna geç; ellerin omuzlarının altında, ayakların bitişik. 2) Zıplayarak ayaklarını yana aç. 3) Zıplayarak ayaklarını birleştir; kalçan aynı yükseklikte kalsın. Zor gelirse zıplamadan, ayaklarını sırayla açıp kapat.
- **Kısa ipucu:** Kalçanı sabit tut
- **Nerede hissedilir:** Karında ve omuzlarda çalışma.
- **Dikkat, sık yapılan hatalar:** Kalçanın sallanması
- **Kolayı → zoru:** Incline Mountain Climber → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; yerde: “Yere inmeyeyim” diyene gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki karede de ayaklar açık; bitişik kare yok.

#### 94. Patenci adımı (`skater_step`)

- **Künye:** Kardiyo, kardiyo · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça, ön uyluk; yardımcı: yan kalça, baldır
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur, dizlerin hafif bükük. 2) Yana geniş bir adım at, diğer ayağını çaprazdan arkana al. 3) Aynı akışta diğer yana geç; kollarını adımla birlikte salla.
- **Kısa ipucu:** Dizini ayağınla aynı yönde tut
- **Nerede hissedilir:** Kalça yanında ve bacakta çalışma.
- **Dikkat, sık yapılan hatalar:** Dizi içe kırmak
- **Kolayı → zoru:** yok → **bu** → Patenci sıçrayışı
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Sessiz Kardiyo, Kondisyon Temeli. Kişisel plan: 9 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 95. Patenci sıçrayışı (`skater_jump`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** kalça, ön uyluk; yardımcı: yan kalça, baldır
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Bir ayağının üzerinde dur; dizini hafifçe bük, kalçandan biraz öne eğil. 2) Yana sıçra ve diğer ayağının üzerine yumuşakça kon. 3) Dengeni kurunca karşı yöne sıçra.
- **Kısa ipucu:** Yumuşak in, dengeni bul
- **Nerede hissedilir:** Kalça ve bacaklarda güçlü çalışma.
- **Dikkat, sık yapılan hatalar:** Dizin içe düşmesi
- **Kolayı → zoru:** Patenci adımı → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene kişisel planda hiç gelmez
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt. Kişisel plan: 8 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki karede de aynı yana iniş var; yan değişmiyor.

#### 96. Jump Squat (`jump_squat`)

- **Künye:** Kardiyo, kardiyo · Orta · Ayakta · Ekipman yok · zıplamalı
- **Çalışan bölge:** ön uyluk, kalça; yardımcı: baldır
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, kalçanı geriye göndererek squat yap. 2) Ayaklarınla yeri iterek yukarı sıçra. 3) Dizlerini bükerek yumuşakça in, dengeni kurup tekrarla.
- **Kısa ipucu:** Sessiz in
- **Nerede hissedilir:** Uyluk ve kalçada güçlü çalışma.
- **Dikkat, sık yapılan hatalar:** Düz dizle inmek · İnişte dizlerin içe düşmesi
- **Kolayı → zoru:** Squat → **bu** → yok
- **Kime uygun:** zıplamalı: “Zıplama olmasın” ve “Sessiz olsun” diyene gelmez; “Dizlerime nazik” diyene kişisel planda hiç gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 97. Dumbbell Thruster (`dumbbell_thruster`)

- **Künye:** Fonksiyonel, kardiyo · İleri · Ayakta · Dambıl
- **Çalışan bölge:** ön uyluk, ön omuz; yardımcı: kalça, kolun arkası (triceps)
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dambılları omuz hizasında tut, ayakların kalça ile omuz genişliği arasında. 2) Sırtın düz, topukların yerdeyken squat yap. 3) Kalkarken aynı akışta dambılları başının üstüne it; omuzlarına indirip tekrarla.
- **Kısa ipucu:** Gücü bacaklarından al
- **Nerede hissedilir:** Tüm vücudunda çalışma, nabzında belirgin artış.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirerek itmek · Dizleri içe düşürmek
- **Kolayı → zoru:** Goblet Squat → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; “Dizlerime nazik” diyene hazır programda gelmez; “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir; yerine gelen: Dizlerime nazik → Dumbbell Shoulder Press
- **AI koç:** Normal sürümde kapalı, yalnız test sürümünde denenir; hareket sayaçla ve anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: _c karesinde dambıllar üst kenara değiyor.

### J. Denge (5)

#### 98. Topuk-burun yürüyüşü (`heel_toe_walk`)

- **Künye:** Denge, denge · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Bir duvarın yanında dur; gerektiğinde parmak uçlarınla dokun. 2) Topuğunu diğer ayağının parmak uçlarına değdirerek düz bir çizgide yürü. 3) On adım sonunda dur; yeni sette yavaşça dönüp geri yürü.
- **Kısa ipucu:** Karşıya bak
- **Nerede hissedilir:** Dengede ve ayak bileğinde çalışma.
- **Dikkat, sık yapılan hatalar:** Aceleyle yürümek
- **Kolayı → zoru:** Tandem duruşu → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç, Sağlam Adımlar. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Topuk ile parmak ucu arasında boşluk var.

#### 99. Tek ayakta üç yöne uzanma (`clock_reach`)

- **Künye:** Denge, denge · Orta · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça, ön uyluk
- **Temel doz:** 4 tekrar (her yan için), bir tekrar yaklaşık 9 sn
- **Nasıl yapılır:** 1) Duvarın yanında bir ayağının üzerinde dur, dizini hafifçe bük. 2) Diğer ayağınla öne uzanıp yere hafifçe dokun ve ortaya dön; sonra yana, en son arkaya aynı şekilde uzan. 3) Üç yön bir tekrardır. Set bitince üzerinde durduğun bacağı değiştir.
- **Kısa ipucu:** Her dokunuşta ortaya dön
- **Nerede hissedilir:** Duran bacağının kalçasında ve ayak bileğinde denge çalışması.
- **Dikkat, sık yapılan hatalar:** Gövdeyi eğmek · Uzanan ayağa yük vermek
- **Kolayı → zoru:** Destekli tek ayak dengesi → **bu** → yok
- **Kime uygun:** “Dizlerime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Sağlam Adımlar. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 100. Single-Leg Romanian Deadlift (`single_leg_rdl`)

- **Künye:** Denge, denge · Orta · Ayakta · Ekipman yok
- **Çalışan bölge:** arka uyluk, kalça; yardımcı: yan kalça
- **Temel doz:** 6 tekrar (her yan için)
- **Nasıl yapılır:** 1) Bir ayağının üzerinde dur, dizin hafif bükük; gerekirse duvara dokun. 2) Kalçandan öne eğilirken serbest bacağını düz şekilde geriye uzat; dengeni koruyabildiğin yerde dur. 3) Kalçanı sıkarak doğrul; set bitince taraf değiştir.
- **Kısa ipucu:** Destek dizin yumuşak, kalçan karşıya
- **Nerede hissedilir:** Duran bacağının uyluk arkasında gerilme, kalçanda çalışma.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Kalçayı yana açmak
- **Kolayı → zoru:** Hip Hinge → **bu** → yok
- **Kime uygun:** “Belime nazik” diyene ilk haftalarda gelmez, sonra gelebilir
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Sağlam Adımlar. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 101. Destekli tek ayak dengesi (`single_leg_stand`)

- **Künye:** Denge, denge · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Duvarın ya da sağlam bir sandalyenin yanında dik dur. 2) Bir ayağını birkaç santimetre kaldır; gerektiğinde parmak uçlarınla destek al. 3) Dengeni koruyarak bekle; süre bitince ayağını indirip taraf değiştir.
- **Kısa ipucu:** Sabit bir noktaya bak
- **Nerede hissedilir:** Ayak bileğinde ve kalçanda denge çalışması.
- **Dikkat, sık yapılan hatalar:** Desteğe uzanamayacak kadar uzakta durmak
- **Ek not:** Destek almak hareketi yanlış yapmak değildir; güvenli çalışmanın parçasıdır.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 102. Tandem duruşu (`tandem_stance`)

- **Künye:** Denge, denge · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ayak bileği; yardımcı: yan kalça
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Duvarın yanında dik dur. 2) Bir ayağının topuğunu diğer ayağının parmak uçlarına değecek şekilde öne koy. 3) Dengeni koruyarak bekle; süre bitince ayaklarının yerini değiştir.
- **Kısa ipucu:** Karşıya bak
- **Nerede hissedilir:** Ayak bileklerinde denge çalışması.
- **Dikkat, sık yapılan hatalar:** Aşağı bakmak
- **Kolayı → zoru:** yok → **bu** → Topuk-burun yürüyüşü
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Uyardığı hatalar: Gövdenin yana eğilmesi.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

### K. Mobilite (19)

#### 103. Ayak bileği çevirme (`ankle_circles`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Gerekenler:** oturacak sağlam bir yer
- **Çalışan bölge:** ayak bileği
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Sağlam bir yere dik otur, bir ayağını yerden kaldır. 2) Bacağını sabit tutarak ayak bileğinle geniş daireler çiz. 3) Sürenin yarısında yönü, süre bitince ayağını değiştir.
- **Kısa ipucu:** Daireyi ayağınla çiz, dizin sabit kalsın
- **Nerede hissedilir:** Ayak bileğinde rahat hareket.
- **Dikkat, sık yapılan hatalar:** Bacağı sallamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Denge ve Günlük Güç, Sağlam Adımlar. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta; metin oturarak anlatıyor.

#### 104. Çeneyi geriye çekme (`chin_tuck`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Gerekenler:** oturacak sağlam bir yer
- **Çalışan bölge:** boyun
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Dik otur, karşıya bak. 2) Başını eğmeden düz bir çizgide geriye kaydır; hafif bir çift çene oluşur. 3) İki saniye bekle, yavaşça bırak.
- **Kısa ipucu:** Başını geriye kaydır
- **Nerede hissedilir:** Boynunun arkasında hafif gerilme, önünde hafif çalışma.
- **Dikkat, sık yapılan hatalar:** Başı aşağı eğmek · Çeneyi yukarı kaldırmak
- **Ek not:** Hareket yalnızca birkaç santimetredir; küçük olması normaldir.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Masa Başı Molası, Boyun ve Omuz Molası. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 105. Hip Hinge (`hip_hinge_drill`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** kalça eklemi; yardımcı: arka uyluk
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur; ellerin kalçanda, dizlerin hafif bükük. 2) Sırtın düz kalırken kalçanı geriye iterek öne eğil. 3) Uyluğunun arkası gerilince dur, kalçanı öne getirerek doğrul.
- **Kısa ipucu:** Kalçanı geriye it
- **Nerede hissedilir:** Uyluğunun arkasında gerilme.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Dizleri fazla büküp çömelmek
- **Ek not:** Yerden bir şey alırken de kullandığın hareket budur; yavaş ve kontrollü çalış.
- **Kolayı → zoru:** yok → **bu** → Dumbbell Romanian Deadlift
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar, hareket açıklığını yaklaşık ölçer. Uyardığı hatalar: Kalçadan eğilmek yerine çömelme.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Halterle Temel Güç, Dik ve Rahat, Core ve Pelvis Kontrolü, Bel ve Kalça Molası. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Ellerin yeri metinle tam örtüşmüyor (metin: eller kalçada).

#### 106. Kalça çevirme (`hip_circles`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Gerekenler:** tutunmak için duvar ya da sabit bir destek
- **Çalışan bölge:** kalça eklemi
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Dik dur, dengen için bir elinle duvara tutun. 2) Bir dizini kaldır; öne, yana ve arkaya giden geniş daireler çiz. 3) Tekrarların yarısında yönü, set bitince bacağı değiştir.
- **Kısa ipucu:** Gövdeni sabit tut
- **Nerede hissedilir:** Kalça ekleminde rahat hareket.
- **Dikkat, sık yapılan hatalar:** Gövdeyi sallamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Vücut Ağırlığıyla Güç, Alt Vücut Gücü, Dik ve Rahat, Esnek ve Hareketli, Kalça Açılımı, Kondisyon 2, Sağlam Adımlar, Sabah Açılışı, Bel ve Kalça Molası. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel orta öncelikli sorun: Duvar desteği görünmüyor; metin bir elle duvara tutunmayı söylüyor.

#### 107. Boynu yana eğme (`neck_side_bend`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** boyun
- **Temel doz:** 6 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Dik otur ya da dur, omuzların gevşek. 2) Kulağını yavaşça aynı taraftaki omzuna doğru indir. 3) İki saniye bekle, ortaya dön ve diğer tarafa geç.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Boynun yan tarafında hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Omzu kulağa doğru kaldırmak
- **Ek not:** Rahat açıklıkta kal. Zorlamak yerine düzenli yapmak daha iyidir.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar, hareket açıklığını yaklaşık ölçer, tutuş süresini sayar. Uyardığı hatalar: Omuz yükselmesi, Başın yana dönmesi.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Boyun ve Omuz Molası. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kişi ayakta. Metin oturarak ya da ayakta yapmaya izin veriyor, yanlış değil.

#### 108. Boyun döndürme (`neck_rotation`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** boyun
- **Temel doz:** 6 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Dik otur ya da dur, omuzlarını gevşet. 2) Başını yavaşça bir yana çevirip omzunun üzerinden bak. 3) Kısa bir an bekle, ortaya dön ve diğer tarafa geç.
- **Kısa ipucu:** Çeneni yere paralel tut
- **Nerede hissedilir:** Boynunda rahat hareket, hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Omuzları da döndürmek · Hızlı çevirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kişi ayakta. Metin oturarak ya da ayakta yapmaya izin veriyor, yanlış değil.

#### 109. Pelvik tilt (`pelvic_tilt`)

- **Künye:** Mobilite, mobilite · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** bel omurgası; yardımcı: karın
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtüstü uzan; dizlerin bükük, ayakların yerde. 2) Nefes verirken karnını hafifçe sıkıp belini yere yaklaştır; kalçan yerden kalkmasın. 3) Kısa bir an bekle, yavaşça bırak.
- **Kısa ipucu:** Küçük ve yavaş hareket et
- **Nerede hissedilir:** Karnında hafif çalışma, belinde yumuşak hareket.
- **Dikkat, sık yapılan hatalar:** Kalçayı kaldırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Duvarda pelvik tilt
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Core ve Pelvis Kontrolü. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki kare neredeyse aynı.

#### 110. Duvarda pelvik tilt (`standing_pelvic_tilt`)

- **Künye:** Mobilite, mobilite · Başlangıç · Duvarda · Duvar
- **Çalışan bölge:** bel omurgası; yardımcı: karın
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Sırtını duvara yasla; ayakların bir adım önde, dizlerin hafif bükük. 2) Nefes verirken karnını hafifçe sıkıp belini duvara yaklaştır. 3) Kısa bir an bekle, yavaşça bırak.
- **Kısa ipucu:** Duvarda aşağı kayma
- **Nerede hissedilir:** Karnında hafif çalışma, belinde yumuşak hareket.
- **Dikkat, sık yapılan hatalar:** Dizleri büküp düzleyerek itmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Bel ve Kalça Molası. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kareler arasında bel hareketi görünmüyor.

#### 111. Kürek kemiklerini birbirine yaklaştırma (`scapular_retraction`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** üst sırt
- **Temel doz:** 12 tekrar
- **Nasıl yapılır:** 1) Dik dur, kolların yanında rahat. 2) Kürek kemiklerini birbirine doğru yaklaştır. 3) İki saniye bekle, yavaşça bırak.
- **Kısa ipucu:** Omuzlarını kaldırma
- **Nerede hissedilir:** Kürek kemiklerinin arasında çalışma.
- **Dikkat, sık yapılan hatalar:** Göğsü öne itip beli kavislendirmek
- **Kolayı → zoru:** yok → **bu** → Band Pull-Apart
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dik ve Rahat, Boyun ve Omuz Molası. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: İki kare neredeyse aynı; önden kürek kemiği hareketi seçilmiyor.

#### 112. Wall Angel (`wall_angel`)

- **Künye:** Mobilite, mobilite · Başlangıç · Duvarda · Duvar
- **Çalışan bölge:** üst sırt; yardımcı: üst sırt omurgası
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sırtını duvara ver; ayakların duvardan bir adım önde, dizlerin hafif bükük. 2) Belini ve başının arkasını duvara yaklaştır, kollarını W şeklinde duvara koy. 3) Kollarını rahatça gidebildiğin kadar yukarı kaydır, yavaşça W'ye dön.
- **Kısa ipucu:** Rahat aralıkta kaydır, teması zorlama
- **Nerede hissedilir:** Kürek kemiklerinin arasında çalışma, göğsünün önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Kolları duvara bastırmak için beli kavislendirmek · Omuzların kulağa kalkması
- **Ek not:** Kollarının duvara tam değmesi gerekmez; belinin duvarda kalması yeterlidir.
- **Kolayı → zoru:** Kürek kemiklerini birbirine yaklaştırma → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Sırt ve Kürek Kemiği. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Ayaklar duvara çok yakın; metin bir adım önde diyor.

#### 113. Omuz çevirme (`shoulder_roll`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** omuz eklemi
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur ya da otur, kollarını yanında gevşek bırak. 2) Omuzlarını yukarı, geriye ve aşağı doğru daire çizerek çevir. 3) Sürenin yarısında yön değiştir.
- **Kısa ipucu:** Yavaş, geniş daireler çiz
- **Nerede hissedilir:** Omuz ve boyunda gevşeme.
- **Dikkat, sık yapılan hatalar:** Hızlı ve küçük çevirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dambılla Güç, Halterle Temel Güç, Üst Vücut ve Duruş, Dik ve Rahat, Sırt ve Kürek Kemiği, Masa Başı Molası, Boyun ve Omuz Molası. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 114. Kol çevirme (`arm_circles`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** omuz eklemi
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Dik dur, kollarını yanlara omuz hizasında aç. 2) Küçük dairelerle başla, giderek büyüt. 3) Sürenin yarısında yön değiştir.
- **Kısa ipucu:** Omuzlarını aşağıda tut
- **Nerede hissedilir:** Omuzlarda ısınma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Vücut Ağırlığıyla Güç, Üst Vücut ve Duruş, Sırt ve Kürek Kemiği, Esnek ve Hareketli, Kondisyon Temeli, Sabah Açılışı. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 115. Kedi-deve (`cat_cow`)

- **Künye:** Mobilite, mobilite · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** omurga
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Ellerin omuzlarının, dizlerin kalçanın altında olacak şekilde dört ayak pozisyonu al. 2) Nefes verirken sırtını yukarı doğru yuvarla, başını rahatça bırak. 3) Nefes alırken göğsünü öne aç, belini hafifçe çukurlaştır.
- **Kısa ipucu:** Hareketi nefesinle eşle
- **Nerede hissedilir:** Sırtında hareket ve hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Acele etmek · Boynu geriye zorlamak
- **Ek not:** Rahat açıklıkta kal, tempoyu nefesin belirlesin.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak kedi-deve, Dizlerime nazik → Oturarak kedi-deve
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Core ve Pelvis Kontrolü. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 116. Oturarak kedi-deve (`seated_cat_cow`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** omurga
- **Temel doz:** 10 tekrar
- **Nasıl yapılır:** 1) Sandalyenin önüne doğru otur; ayakların yerde, ellerin dizlerinde. 2) Nefes verirken sırtını yuvarla, çeneni göğsüne yaklaştır. 3) Nefes alırken göğsünü öne aç, omuzlarını geriye al.
- **Kısa ipucu:** Hareketi nefesinle eşle
- **Nerede hissedilir:** Sırtında hareket ve hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Boynu zorlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Akşam Gevşemesi, Sabah Açılışı. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 117. Sandalyede üst sırt açma (`thoracic_extension_chair`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Sandalye
- **Gerekenler:** alçak sırtlıklı, sağlam bir sandalye
- **Çalışan bölge:** üst sırt omurgası
- **Temel doz:** 8 tekrar
- **Nasıl yapılır:** 1) Sırt dayanağı kürek kemiği hizasında biten sağlam bir sandalyeye otur; ellerin başının arkasında. 2) Üst sırtını dayanağın üzerinden hafifçe geriye aç. 3) Kısa bir an nefes al, yavaşça dön.
- **Kısa ipucu:** Belini değil, üst sırtını aç
- **Nerede hissedilir:** Üst sırtında hareket, göğsünün önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Boynu geriye bırakmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: hiçbirinde yok. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 118. Oturarak gövde döndürme (`seated_thoracic_rotation`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** üst sırt omurgası
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Sağlam bir sandalyede dik otur; ayakların yerde, kolların göğsünde çapraz. 2) Kalçan sabit, göğsünü yavaşça bir yana döndür. 3) Kısa bir an bekle, ortaya dön ve diğer tarafa geç.
- **Kısa ipucu:** Göğsünü döndür, kalçanı sabit tut
- **Nerede hissedilir:** Sırtının ortasında gerilme ve hareket.
- **Dikkat, sık yapılan hatalar:** Kalçayı da döndürmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Masa Başı Molası. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: El dizde ve sandalye arkasında; metin kolları göğüste çapraz ister.

#### 119. Ayakta gövde döndürme (`standing_trunk_rotation`)

- **Künye:** Mobilite, mobilite · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** üst sırt omurgası
- **Temel doz:** 8 tekrar (her yan için), sağ-sol sırayla
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dur, kollarını göğüs hizasında öne uzat. 2) Kalçan öne bakarken gövdeni yavaşça bir yana döndür. 3) Ortaya dön, diğer tarafa geç.
- **Kısa ipucu:** Kalçan öne baksın
- **Nerede hissedilir:** Sırtta rahat dönüş.
- **Dikkat, sık yapılan hatalar:** Hızla savurmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, tekrar sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Dambılla Güç, Halterle Temel Güç, Dik ve Rahat, Sabah Açılışı. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kıyafet diğer görsellerden farklı.

#### 120. Yan yatışta gövde rotasyonu (`open_book`)

- **Künye:** Mobilite, mobilite · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** üst sırt omurgası; yardımcı: göğüs
- **Temel doz:** 8 tekrar (her yan için)
- **Nasıl yapılır:** 1) Yan uzan; başın destekli, dizlerin bükük, kolların önünde avuç avuca. 2) Üstteki kolunu tavana doğru açıp arkaya indir, bakışınla elini izle. 3) Rahat bir nefes al, kolunu yavaşça kapat; set bitince taraf değiştir.
- **Kısa ipucu:** Dizlerini üst üste tut
- **Nerede hissedilir:** Göğsünün önünde ve sırtının ortasında gerilme.
- **Dikkat, sık yapılan hatalar:** Dizlerin ayrılması · Kolu yere zorla bastırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak gövde döndürme
- **AI koç:** Var (deneme). Kamera yandan görür, yalnızca hareket ettiğin süreyi izler, tekrar saymaz. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Esnek ve Hareketli. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 121. El bileği hareketleri (`wrist_mobility`)

- **Künye:** Mobilite, mobilite · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** el bileği
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Kollarını önünde uzat, avuçların yere baksın. 2) On saniye bileklerini yavaşça yukarı ve aşağı bük, sonra beşer saniye iki yöne daireler çiz. 3) Son on saniye ellerini açıp kapat.
- **Kısa ipucu:** Yavaş ve rahat hareket et
- **Nerede hissedilir:** Bileklerinde ve önkollarında hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Açıklığı zorlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Masa Başı Molası. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Yakın plan; diğerleri boydan. İçerik doğru.

### L. Esneme (10)

#### 122. Çocuk pozu (`childs_pose`)

- **Künye:** Esneklik, esneme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** bel; yardımcı: kalça
- **Temel doz:** 45 sn
- **Nasıl yapılır:** 1) Dizlerinin üzerinde, kalçan topuklarına yakın otur. 2) Kollarını öne uzatıp gövdeni uyluklarına bırak, alnını yere yaklaştır. 3) Sırtına doğru yavaşça nefes al; bitince ellerinle iterek doğrul.
- **Kısa ipucu:** Omuzlarını gevşet, nefes al
- **Nerede hissedilir:** Sırtında ve kalçanda hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Kalçayı topuklara zorla bastırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Oturarak öne eğilme, Dizlerime nazik → Oturarak öne eğilme
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Halterle Temel Güç, Sırt ve Kürek Kemiği, Core ve Pelvis Kontrolü, Kalça Açılımı. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 123. Baldır esnetme (`calf_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** baldır
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Ellerini duvara koy; bir ayağını geriye al, iki ayak ucun da duvara baksın. 2) Arka dizin düz ve topuğun yerdeyken ön dizini bükerek duvara doğru yaslan. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Arka topuğunu yerde tut
- **Nerede hissedilir:** Arkadaki baldırında gerilme.
- **Dikkat, sık yapılan hatalar:** Topuğu kaldırmak · Arka ayağı dışa çevirmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Esnek ve Hareketli, Kondisyon Temeli, Denge ve Günlük Güç, Sağlam Adımlar. Kişisel plan: 1 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 124. Kapıda göğüs esnetme (`doorway_chest_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Duvar
- **Gerekenler:** kapı kasası
- **Çalışan bölge:** göğüs; yardımcı: ön omuz
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Kapı eşiğinde dur; dirseğin omuz hizasında, önkolunu kasaya yasla. 2) Aynı taraftaki ayağınla küçük bir adım öne çık, göğsünde gerilme hissedince dur. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Omzunu aşağıda tut
- **Nerede hissedilir:** Göğsün önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Beli öne itmek · Omuzda ağrıya rağmen ilerlemek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Vücut Ağırlığıyla Güç, Dambılla Güç, Üst Vücut ve Duruş, Dik ve Rahat, Sırt ve Kürek Kemiği, Esnek ve Hareketli. Kişisel plan: 4 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel sorunsuz

#### 125. Oturarak kalça esnetme (`figure_four_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** kalça
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Sandalyede dik otur, bir ayak bileğini karşı dizinin hemen üstüne koy. 2) Sırtın düz kalırken kalçandan hafifçe öne eğil. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Sırtını düz tut
- **Nerede hissedilir:** Kalçanın dış tarafında gerilme.
- **Dikkat, sık yapılan hatalar:** Dizi aşağı bastırmak · Sırtı yuvarlamak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Halterle Temel Güç, Alt Vücut Gücü, Esnek ve Hareketli, Kalça Açılımı, Akşam Gevşemesi. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı bekliyor · görsel sorunsuz

#### 126. Arka uyluk esnetme (`hamstring_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** arka uyluk
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Sağlam bir sandalyenin ön kısmına otur; bir bacağını dizini kilitlemeden öne uzat, topuğun yerde, diğer dizin bükük. 2) Sırtın düz kalırken kalçandan öne eğil, uyluğunun arkasında gerilme hissedince dur. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Kalçandan eğil, sırtını düz tut
- **Nerede hissedilir:** Uzattığın bacağın uyluk arkasında gerilme.
- **Dikkat, sık yapılan hatalar:** Sırtı yuvarlamak · Yaylanmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Güçlenmeye Başla, Vücut Ağırlığıyla Güç, Dambılla Güç, Halterle Temel Güç, Esnek ve Hareketli, Kalça Açılımı. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta ve topuk sandalyede; metin sandalyede oturarak anlatıyor.

#### 127. Oturarak öne eğilme (`seated_forward_fold`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Sandalye
- **Çalışan bölge:** arka uyluk, bel
- **Temel doz:** 30 sn
- **Nasıl yapılır:** 1) Sağlam bir sandalyede otur; ayakların yerde, dizlerin kalça genişliğinde açık. 2) Kalçandan öne eğil, sırtını ve kollarını serbest bırak. 3) Rahat nefes al; bitince ellerinden destek alarak yavaşça doğrul.
- **Kısa ipucu:** Sırtını ve boynunu serbest bırak
- **Nerede hissedilir:** Sırtında ve kalçanda hafif gerilme.
- **Dikkat, sık yapılan hatalar:** Hızla doğrulmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Akşam Gevşemesi, Denge ve Günlük Güç. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 128. Kalça önü esnetme (`hip_flexor_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Yerde · Ekipman yok (mat önerilir)
- **Çalışan bölge:** kalça önü; yardımcı: ön uyluk
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Bir dizini yumuşak bir zemine koy, diğer ayağın önde; gövden dik. 2) Yerdeki bacağın kalçasını sık ve vücudunu hafifçe öne kaydır. 3) Kalçanın önünde gerilmeyi hissedince bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Kalçanı sık, belini kavislendirme
- **Nerede hissedilir:** Dizi yerde olan bacağın kalça önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Belden öne düşmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** yerde: “Yere inmeyeyim” diyene gelmez; yerine gelen: Yere inmeyeyim → Ayakta ön uyluk esnetme, Dizlerime nazik → Ayakta ön uyluk esnetme
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Dik ve Rahat, Esnek ve Hareketli, Kalça Açılımı. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel düşük öncelikli sorun: Kareler arasında kamera açısı ve kadraj değişiyor.

#### 129. Boyun-omuz esnetme (`upper_trap_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Oturarak · Ekipman yok
- **Gerekenler:** oturacak sağlam bir yer
- **Çalışan bölge:** boyun
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Dik otur, bir elinle oturduğun yerin kenarını tut. 2) Başını yavaşça karşı tarafa eğ; rahat bir gerilme hissettiğin yerde dur, diğer kolun serbest kalsın. 3) Rahat nefes alarak bekle; süre bitince başını ortaya getirip taraf değiştir.
- **Kısa ipucu:** Başını zorlamadan yana eğ
- **Nerede hissedilir:** Boynunun yanından omzuna doğru gerilme.
- **Dikkat, sık yapılan hatalar:** Başı zorlayarak eğmek · Omzu kulağa kaldırmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Üst Vücut ve Duruş, Dik ve Rahat, Esnek ve Hareketli, Akşam Gevşemesi, Masa Başı Molası. Kişisel plan: 2 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı düştü, yeniden gerekli · görsel orta öncelikli sorun: Kişi ayakta ve eli başında; metin oturup oturduğu yerin kenarını tutmayı söylüyor, el başa konmuyor.

#### 130. Ayakta ön uyluk esnetme (`standing_quad_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Duvar
- **Çalışan bölge:** ön uyluk; yardımcı: kalça önü
- **Temel doz:** 30 sn (her yan için)
- **Nasıl yapılır:** 1) Dik dur, bir elinle duvara tutun. 2) Diğer elinle ayak bileğini tut, topuğunu kalçana yaklaştır; dizlerin yan yana olsun. 3) Kalçanı hafifçe öne getirip bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Dizlerini yan yana tut
- **Nerede hissedilir:** Uyluğun önünde gerilme.
- **Dikkat, sık yapılan hatalar:** Beli kavislendirmek · Dizi yana açmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera yandan görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Vücut Ağırlığıyla Güç, Dambılla Güç, Alt Vücut Gücü, Bel ve Kalça Molası. Kişisel plan: 3 / 23 örnek planda ana bölümde.
- **Durum:** metin onayı verildi · görsel düşük öncelikli sorun: Kıyafet diğer görsellerden farklı.

#### 131. Ayakta yana eğilme (`side_bend_stretch`)

- **Künye:** Esneklik, esneme · Başlangıç · Ayakta · Ekipman yok
- **Çalışan bölge:** yan karın
- **Temel doz:** 20 sn (her yan için)
- **Nasıl yapılır:** 1) Ayakların kalça genişliğinde dik dur, bir kolunu başının üstüne uzat. 2) Karşı tarafa doğru yavaşça eğil; gövden öne ya da arkaya kaymasın. 3) Rahat nefes alarak bekle; süre bitince taraf değiştir.
- **Kısa ipucu:** Yana uzan, nefes al
- **Nerede hissedilir:** Gövdenin yanında gerilme.
- **Dikkat, sık yapılan hatalar:** Öne çökmek
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Var (deneme). Kamera önden görür, duruşta kaldığın süreyi sayar. Form hatası uyarmaz.
- **Nerede geçiyor:** Hazır program: Tempo Yükselt, Esnek ve Hareketli, Kondisyon 2. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı verildi · görsel sorunsuz

### M. Nefes (3)

#### 132. Diyafram nefesi (`diaphragmatic_breathing`)

- **Künye:** Nefes, nefes · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** nefes kasları
- **Temel doz:** 60 sn
- **Nasıl yapılır:** 1) Rahat bir pozisyonda otur; bir elin göğsünde, bir elin karnında olsun. 2) Burnundan rahatça nefes al, karnındaki elin hafifçe yükselsin. 3) Ağzından yavaşça ver, karnındaki elin insin.
- **Kısa ipucu:** Rahat nefes al, büyütmeye çalışma
- **Nerede hissedilir:** Nefesle birlikte karnında yükselip alçalma.
- **Dikkat, sık yapılan hatalar:** Omuzları kaldırmak · Nefesi zorlamak
- **Ek not:** Karnındaki el çoğu zaman daha belirgin hareket eder; göğsünün de hafifçe hareket etmesi normaldir, zorlama.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Dik ve Rahat, Core ve Pelvis Kontrolü, Akşam Gevşemesi, Denge ve Günlük Güç, Sabah Açılışı, Nefes Molası. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta, tek kare; metin oturarak, bir el göğüste bir el karında anlatıyor.

#### 133. Kutu nefesi (`box_breathing`)

- **Künye:** Nefes, nefes · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** nefes kasları
- **Temel doz:** 64 sn
- **Nasıl yapılır:** 1) Rahatça otur, omuzlarını gevşet. Dört saniyede nefes al. 2) Nefesini dört saniye tut. 3) Dört saniyede ver, dört saniye bekle ve tekrarla.
- **Kısa ipucu:** Her aşamada dörde kadar say
- **Nerede hissedilir:** Nefesinde düzenli, sakin bir ritim.
- **Dikkat, sık yapılan hatalar:** Nefesi zorlamak
- **Ek not:** Nefes tutmak rahatsız ederse tutma sürelerini kısalt ya da atla; eşit sürede nefes alıp ver.
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Vücut Ağırlığıyla Güç, Dik ve Rahat, Esnek ve Hareketli, Sağlam Adımlar, Nefes Molası. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta; metin rahatça oturmayı söylüyor.

#### 134. Uzun nefes verme (`extended_exhale`)

- **Künye:** Nefes, nefes · Başlangıç · Oturarak · Ekipman yok
- **Çalışan bölge:** nefes kasları
- **Temel doz:** 60 sn
- **Nasıl yapılır:** 1) Rahatça otur, omuzlarını gevşet. Burnundan dört saniyede nefes al. 2) Altı saniyede yavaşça ver. 3) Zorlanmadan aynı ritimle devam et.
- **Kısa ipucu:** Nefesini yavaşça ver
- **Nerede hissedilir:** Omuzlarında gevşeme, nefesinde yavaşlama.
- **Dikkat, sık yapılan hatalar:** Nefesi tutmak · Son havayı zorla boşaltmak
- **Kolayı → zoru:** yok → **bu** → yok
- **Kime uygun:** özel bir kısıt yok
- **AI koç:** Yok; sesli ve görsel anlatımla yapılır.
- **Nerede geçiyor:** Hazır program: Aktif Başlangıç, Tempo Yükselt, Sessiz Kardiyo, Dik ve Rahat, Esnek ve Hareketli, Kalça Açılımı, Akşam Gevşemesi, Kondisyon Temeli, Kondisyon 2, Denge ve Günlük Güç, Nefes Molası. Kişisel plan: örnek planların ana bölümünde yok.
- **Durum:** metin onayı bekliyor · görsel orta öncelikli sorun: Kişi ayakta; metin rahatça oturmayı söylüyor.

## 3. Yeni üç hareketin diğer dillerdeki metinleri

**135. Dar Tutuş Şınav**

| Dil | Ad | Adımlar | İpucu | Nerede hissedilir | Hatalar | Ek not |
|---|---|---|---|---|---|---|
| İngilizce | Close-grip push-up | 1) Get into a high plank with your hands shoulder-width apart or slightly closer, fingers pointing forward. 2) Keep your elbows close to your body and lower your chest toward your hands; stay straight from head to heels. 3) Push the floor away to straighten your arms. | Keep your elbows close to your body | Work in the backs of your arms and your chest. | Flaring the elbows out · Letting the hips drop · Touching the hands together and straining the wrists | If your wrists feel uncomfortable, move your hands a little wider or do the movement on a chair. Your hands don't need to be much closer than shoulder-width. |
| Almanca | Enge Liegestütze | 1) Geh in die hohe Plank, Hände schulterbreit oder etwas enger, die Finger zeigen nach vorn. 2) Halte die Ellbogen nah am Körper und senk die Brust zu den Händen; der Körper bleibt von Kopf bis Fersen gerade. 3) Drück dich vom Boden hoch, bis die Arme gestreckt sind. | Ellbogen nah am Körper halten | Arbeit an der Rückseite der Oberarme und in der Brust. | Die Ellbogen nach außen drehen · Die Hüfte durchhängen lassen · Die Hände aneinanderlegen und die Handgelenke überlasten | Wenn sich die Handgelenke unangenehm anfühlen, stell die Hände etwas weiter oder mach die Übung am Stuhl. Viel enger als schulterbreit muss es nicht sein. |
| İspanyolca | Flexión con agarre cerrado | 1) Colócate en plancha alta, manos al ancho de los hombros o un poco más juntas, dedos hacia delante. 2) Con los codos cerca del cuerpo, baja el pecho hacia las manos; cuerpo recto de la cabeza a los talones. 3) Empuja el suelo hasta estirar los brazos. | Codos cerca del cuerpo | Trabajo en la parte de atrás de los brazos y en el pecho. | Abrir los codos hacia fuera · Dejar caer la cadera · Juntar las manos del todo y forzar las muñecas | Si te molestan las muñecas, separa un poco las manos o haz el ejercicio en una silla. No hace falta que estén mucho más juntas que los hombros. |

**136. Hamstring Walkout**

| Dil | Ad | Adımlar | İpucu | Nerede hissedilir | Hatalar | Ek not |
|---|---|---|---|---|---|---|
| İngilizce | Hamstring walkout | 1) Lie on your back, knees bent, heels close to your hips; lift your hips into a bridge. 2) With your hips up, walk your heels forward in small alternating steps, about two with each foot; stop sooner if your back starts to arch. 3) Walk back with the same small steps; out and back is one rep. After the set, lower your hips slowly. | Hips up, small steps | Work in the backs of your thighs and your glutes. | Letting the hips drop · Taking big steps · Arching the back | If the back of your thigh cramps, lower your hips and stretch the leg out; take fewer steps on the next set. |
| Almanca | Hamstring Walkout | 1) Leg dich auf den Rücken, Knie gebeugt, Fersen nah am Gesäß; heb die Hüfte in die Brücke. 2) Halte die Hüfte oben und geh mit den Fersen abwechselnd in kleinen Schritten nach vorn, etwa zwei pro Fuß; stopp früher, wenn du ins Hohlkreuz gehst. 3) Geh mit denselben kleinen Schritten zurück; hin und zurück ist eine Wiederholung. Senk die Hüfte nach dem Satz langsam. | Hüfte oben, kleine Schritte | Arbeit an der Rückseite der Oberschenkel und im Gesäß. | Die Hüfte sinken lassen · Große Schritte machen · Ins Hohlkreuz gehen | Wenn die Oberschenkelrückseite krampft, senk die Hüfte und streck das Bein aus; mach im nächsten Satz weniger Schritte. |
| İspanyolca | Caminata de isquiotibiales en puente | 1) Túmbate boca arriba, rodillas dobladas y talones cerca de los glúteos; sube la cadera en puente. 2) Con la cadera arriba, avanza con los talones en pasos pequeños y alternos, unos dos con cada pie; para antes si la espalda empieza a arquearse. 3) Vuelve con los mismos pasos pequeños; ida y vuelta es una repetición. Tras la serie, baja la cadera despacio. | Cadera arriba, pasos pequeños | Trabajo en la parte de atrás de los muslos y en los glúteos. | Dejar caer la cadera · Dar pasos grandes · Arquear la espalda | Si te da un calambre detrás del muslo, baja la cadera y estira la pierna; en la serie siguiente, da menos pasos. |

**137. Side Plank**

| Dil | Ad | Adımlar | İpucu | Nerede hissedilir | Hatalar | Ek not |
|---|---|---|---|---|---|---|
| İngilizce | Side plank | 1) Lie on your side, elbow under your shoulder, legs straight, feet stacked. If balance is hard, place the top foot in front. 2) Push through your forearm and foot to lift your hips; form a straight line from feet to head and hold, breathing. 3) Lower slowly when time is up and switch sides. | One straight line, feet to head | Work in the side of your waist, hip and shoulder closest to the floor. | Letting the hips drop · Letting the torso roll forward · Letting the shoulder creep up to the ear | End the set when your line starts to break; you can finish the remaining time supported on your knees. |
| Almanca | Seitliche Plank | 1) Leg dich auf die Seite, Ellbogen unter der Schulter, Beine gestreckt, Füße übereinander. Fällt das Gleichgewicht schwer, stell den oberen Fuß nach vorn. 2) Drück dich über Unterarm und Fuß hoch, bis der Körper von den Füßen bis zum Kopf eine Linie bildet; halte und atme weiter. 3) Senk dich langsam, wenn die Zeit um ist, und wechsle die Seite. | Eine Linie von den Füßen bis zum Kopf | Arbeit in Taille, Hüfte und Schulter der unteren Seite. | Die Hüfte sinkt ab · Der Oberkörper kippt nach vorn · Die Schulter zieht zum Ohr | Beende den Satz, wenn die Linie bricht; die restliche Zeit kannst du auf den Knien halten. |
| İspanyolca | Plancha lateral | 1) Túmbate de lado, codo bajo el hombro, piernas estiradas y pies uno sobre otro. Si te cuesta el equilibrio, pon delante el pie de arriba. 2) Empuja con el antebrazo y el pie para subir la cadera; forma una línea recta de pies a cabeza y mantén respirando. 3) Baja despacio al acabar el tiempo y cambia de lado. | Una línea recta de pies a cabeza | Trabajo en el costado, la cadera y el hombro del lado más cercano al suelo. | Dejar caer la cadera · Girar el tronco hacia delante · Subir el hombro hacia la oreja | Termina la serie cuando pierdas la línea; puedes acabar el tiempo apoyándote en las rodillas. |
