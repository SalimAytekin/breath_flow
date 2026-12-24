# Aile Tabanlı Koç Kuralları (otomatik)

> `dart run tool/coach/dump_rules.dart` ile `lib/features/coach/engine/specs/families.dart` dosyasından üretilir; elle düzenleme.
> Eşikler ÖN DEĞERDİR: gerçek kişilerle doğrulanana kadar tüm hareketler **beta**. Açılar derece; mesafeler boy oranı.

Toplam 115 hareket. Eski elle yazılmış tanımlar (squat, boyun yana eğme, sandalyeden kalkma) için `MOVEMENT_RULES.md`.

## Form ipuçlu sayım (35)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Barbell Biceps Curl (`barbell_curl`) | yandan | Tekrar · `elbow` 140 → 75 (hedef küçük) | `elbowsStill`: `drift` > 30<br>`noSwing`: `trunk` > 14 | |
| Barbell Deadlift (`barbell_deadlift`) | yandan | Tekrar · `hip` 155 → 115 (hedef küçük) | `hipsBack`: `knee` < 95 | |
| Barbell Romanian Deadlift (`barbell_rdl`) | yandan | Tekrar · `hip` 155 → 125 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Barbell Bent-Over Row (`barbell_row`) · yerde | yandan | Tekrar · `elbow` 142 → 118 (hedef küçük) | `stayHinged`: `trunk` < 25 | |
| Sandalyeye dokunarak squat (`box_squat`) | yandan | Tekrar · `knee` 158 → 125 (hedef küçük) | `chestUp`: `trunkVsTibia` > 25<br>`heelsDown`: `heelRise` > 0.18 | |
| Bulgarian Split Squat (`bulgarian_split_squat`) | yandan | Tekrar · `knee` 150 → 115 (hedef küçük) | `torsoUpright`: `trunk` > 32 | |
| Chair Dip (`chair_dip`) | yandan | Tekrar · `elbow` 146 → 112 (hedef küçük) | `notDeeper`: `elbow` < 72 | |
| Ayaklar yüksekte şınav (`decline_push_up`) · yerde | yandan | Tekrar · `elbow` 146 → 115 (hedef küçük) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Dumbbell Biceps Curl (`dumbbell_biceps_curl`) | yandan | Tekrar · `elbow` 140 → 75 (hedef küçük) | `elbowsStill`: `drift` > 30<br>`noSwing`: `trunk` > 14 | |
| Dumbbell Lateral Raise (`dumbbell_lateral_raise`) | önden | Tekrar · `raise` 32 → 72 | `shoulderHike`: `shrug` > 0.10<br>`noHigher`: `raise` > 108<br>`noLean`: `lean` > 10 | |
| Dumbbell Romanian Deadlift (`dumbbell_rdl`) | yandan | Tekrar · `hip` 155 → 125 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Dumbbell Reverse Lunge (`dumbbell_reverse_lunge`) | yandan | Tekrar · `knee` 150 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 32 | |
| Dambılla çekiş (`dumbbell_row`) · yerde | yandan | Tekrar · `elbow` 142 → 118 (hedef küçük) | `stayHinged`: `trunk` < 25 | |
| Dumbbell Shoulder Press (`dumbbell_shoulder_press`) | önden | Tekrar · `up` 0.32 → 0.88 | `noLean`: `lean` > 10 | |
| Single-Leg Dumbbell RDL (`dumbbell_single_leg_rdl`) | yandan | Tekrar · `hip` 155 → 125 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Dumbbell Split Squat (`dumbbell_split_squat`) | yandan | Tekrar · `knee` 150 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 32 | |
| Dumbbell Suitcase Carry (`dumbbell_suitcase_carry`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.08, hedef 0.20 | `noLean`: `lean` > 10 | |
| Dumbbell Sumo Squat (`dumbbell_sumo_squat`) | yandan | Tekrar · `knee` 158 → 122 (hedef küçük) | `chestUp`: `trunkVsTibia` > 25<br>`heelsDown`: `heelRise` > 0.18 | |
| Dumbbell Thruster (`dumbbell_thruster`) | önden | Tekrar · `up` 0.32 → 0.88 | `noLean`: `lean` > 10 | |
| Farmer's March (`farmer_carry_march`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.09, hedef 0.22 | `noLean`: `lean` > 10 | |
| Goblet Squat (`goblet_squat`) | yandan | Tekrar · `knee` 158 → 120 (hedef küçük) | `chestUp`: `trunkVsTibia` > 25<br>`heelsDown`: `heelRise` > 0.18 | |
| Hip Hinge (`hip_hinge_drill`) | yandan | Tekrar · `hip` 155 → 135 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Sandalyede şınav (`incline_push_up`) · yerde | yandan | Tekrar · `elbow` 146 → 118 (hedef küçük) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Dizler yerde şınav (`knee_push_up`) · yerde | yandan | Tekrar · `elbow` 146 → 115 (hedef küçük) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Pallof Press (`pallof_press`) | önden | Tekrar · `drop` 0.34 → 0.15 (hedef küçük) | `noLean`: `lean` > 8 | |
| Yerden nesne alma (`pick_up_hinge`) | yandan | Tekrar · `hip` 155 → 115 (hedef küçük) | `hipsBack`: `knee` < 80 | |
| Plank to Push-Up (`plank_to_push_up`) · yerde | yandan | Tekrar · `elbow` 146 → 112 (hedef küçük) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Şınav (`push_up`) · yerde | yandan | Tekrar · `elbow` 146 → 115 (hedef küçük) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Reverse Lunge (`reverse_lunge`) | yandan | Tekrar · `knee` 150 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 32 | |
| Shoulder Tap (`shoulder_tap`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 0.20, hedef 0.60 | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Side Lunge (`side_lunge`) | önden | Tekrar · `knee` 150 → 125 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Single-Leg Romanian Deadlift (`single_leg_rdl`) | yandan | Tekrar · `hip` 155 → 125 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Split Squat (`split_squat`) | yandan | Tekrar · `knee` 150 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 32 | |
| Sumo Squat (`sumo_squat`) | yandan | Tekrar · `knee` 158 → 122 (hedef küçük) | `chestUp`: `trunkVsTibia` > 25<br>`heelsDown`: `heelRise` > 0.18 | |
| Tempo Squat (`tempo_squat`) | yandan | Tekrar · `knee` 158 → 120 (hedef küçük) | `chestUp`: `trunkVsTibia` > 25<br>`heelsDown`: `heelRise` > 0.18 | |

## Yalnız sayım (47)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Band Pull-Apart (`band_pull_apart`) | önden | Tekrar · `spread` 1.85 → 3.40 | — | |
| Resistance Band Row (`band_row`) | yandan | Tekrar · `elbow` 142 → 105 (hedef küçük) | — | |
| Barbell Floor Press (`barbell_floor_press`) · yerde | yandan | Tekrar · `elbow` 146 → 110 (hedef küçük) | — | |
| Barbell Glute Bridge (`barbell_glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 162 | — | |
| Bicycle Crunch (`bicycle_crunch`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 15, hedef 40 | — | |
| Bird Dog (`bird_dog`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 20, hedef 55 | — | |
| Burpee (`burpee`) · yerde | yandan | Tekrar · `height` 0.75 → -0.10 (hedef küçük) | — | |
| Topukları kalçaya çekme (`butt_kicks`) | yandan | Sırayla sağ/sol · `alt` dinlenme 22, hedef 50 | — | |
| Parmak ucuna yükselme (`calf_raise`) | yandan | Tekrar · `rise` 0.02 → 0.06 | — | |
| Kedi-deve (`cat_cow`) · yerde | yandan | Tekrar · `v` -0.07 → -0.17 (hedef küçük) | — | |
| Çeneyi geriye çekme (`chin_tuck`) | yandan | Tekrar · `v` -0.01 → -0.04 (hedef küçük) | — | |
| Dead Bug (`dead_bug`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 15, hedef 48 | — | |
| Dambılla parmak ucuna yükselme (`dumbbell_calf_raise`) | yandan | Tekrar · `rise` 0.02 → 0.06 | — | |
| Dumbbell Floor Press (`dumbbell_floor_press`) · yerde | yandan | Tekrar · `elbow` 146 → 110 (hedef küçük) | — | |
| Dumbbell Glute Bridge (`dumbbell_glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 162 | — | |
| Lying Dumbbell Triceps Extension (`dumbbell_lying_triceps_extension`) · yerde | yandan | Tekrar · `elbow` 146 → 100 (hedef küçük) | — | |
| Dumbbell Reverse Fly (`dumbbell_reverse_fly`) | önden | Tekrar · `spread` 1.85 → 3.20 | — | |
| Yerden kalkma (`floor_to_stand`) · yerde | yandan | Tekrar · `height` 0.45 → 0.88 | — | |
| Kalça köprüsü (`glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 162 | — | |
| High Knees (`high_knees`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.15, hedef 0.42 | — | |
| Incline Mountain Climber (`incline_mountain_climber`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 18, hedef 50 | — | |
| Jump Squat (`jump_squat`) | yandan | Tekrar · `knee` 158 → 125 (hedef küçük) | — | |
| Jumping Jack (`jumping_jack`) | önden | Tekrar · `v` 0.40 → 0.90 | — | |
| Sırtüstü bacak kaldırma (`leg_raise`) · yerde | yandan | Tekrar · `v` 160 → 115 (hedef küçük) | — | |
| Yerinde yürüyüş (`march_in_place`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.12, hedef 0.32 | — | |
| Mountain Climber (`mountain_climber`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 18, hedef 50 | — | |
| Boyun döndürme (`neck_rotation`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.20, hedef 0.50 | — | |
| Pike şınavı (`pike_push_up`) · yerde | yandan | Tekrar · `elbow` 146 → 112 (hedef küçük) | — | |
| Yüzüstü dirsek çekişi (`prone_elbow_row`) · yerde | yandan | Tekrar · `lift` 0.07 → 0.18 | — | |
| Oturarak kedi-deve (`seated_cat_cow`) | yandan | Tekrar · `v` -0.06 → -0.15 (hedef küçük) | — | |
| Oturarak yürüyüş (`seated_march`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.12, hedef 0.35 | — | |
| Oturarak gövde döndürme (`seated_thoracic_rotation`) | önden | Tekrar · `turn` 0.45 → 1.25 | — | |
| Oturarak havlu çekişi (`seated_towel_row`) | yandan | Tekrar · `elbow` 142 → 110 (hedef küçük) | — | |
| Tek bacakla kalça köprüsü (`single_leg_glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 160 | — | |
| Patenci sıçrayışı (`skater_jump`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.25, hedef 0.60 | — | |
| Patenci adımı (`skater_step`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.20, hedef 0.50 | — | |
| Destekli Standing Bird Dog (`standing_bird_dog`) | yandan | Sırayla sağ/sol · `alt` dinlenme 8, hedef 22 | — | |
| Ayakta kalça ekstansiyonu (`standing_hip_extension`) | yandan | Sırayla sağ/sol · `alt` dinlenme 7, hedef 18 | — | |
| Ayakta diz çekme (`standing_knee_drive`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.18, hedef 0.45 | — | |
| Standing Side Crunch (`standing_side_crunch`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.15, hedef 0.40 | — | |
| Ayakta gövde döndürme (`standing_trunk_rotation`) | önden | Tekrar · `turn` 0.45 → 1.25 | — | |
| Step-Back Burpee (`step_back_burpee`) · yerde | yandan | Tekrar · `height` 0.75 → -0.10 (hedef küçük) | — | |
| Step Jack (`step_jack`) | önden | Tekrar · `v` 0.40 → 0.95 | — | |
| Superman (`superman`) · yerde | yandan | Tekrar · `line` -5 → -13 (hedef küçük) | — | |
| Wall Angel (`wall_angel`) | önden | Tekrar · `v` 0.42 → 0.80 | — | |
| Duvar şınavı (`wall_push_up`) | yandan | Tekrar · `elbow` 146 → 118 (hedef küçük) | — | |
| Y-T-W egzersizi (`ytw_raise`) | önden | Tekrar · `up` -0.75 → -0.15 | — | |

## Tutuş süresi (15)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Çocuk pozu (`childs_pose`) · yerde | yandan | Tutuş · `h` -Infinity–75 (tolerans 900 ms) | — | |
| Arka uyluk esnetme (`hamstring_stretch`) · yerde | yandan | Tutuş · `h` -Infinity–125 (tolerans 900 ms) | — | |
| Kalça önü esnetme (`hip_flexor_stretch`) | yandan | Tutuş · `h` -Infinity–125 (tolerans 900 ms) | — | |
| Sandalyede Plank (`incline_plank`) · yerde | yandan | Tutuş · `line` 150–Infinity (tolerans 900 ms) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Plank (`plank`) · yerde | yandan | Tutuş · `line` 150–Infinity (tolerans 900 ms) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Oturarak öne eğilme (`seated_forward_fold`) · yerde | yandan | Tutuş · `h` -Infinity–85 (tolerans 900 ms) | — | |
| Ayakta yana eğilme (`side_bend_stretch`) | önden | Tutuş · `h` 9–Infinity (tolerans 900 ms) | — | |
| Diz destekli Side Plank (`side_plank`) · yerde | önden | Tutuş · `line` 150–Infinity (tolerans 900 ms) | `hipsSag`: `hipOff` < -0.14<br>`hipsPike`: `hipOff` > 0.20 | |
| Destekli tek ayak dengesi (`single_leg_stand`) | önden | Tutuş · `h` 0.05–Infinity (tolerans 900 ms) | `noLean`: `lean` > 10 | |
| Ayakta ön uyluk esnetme (`standing_quad_stretch`) | yandan | Tutuş · `h` -Infinity–85 (tolerans 900 ms) | — | |
| Tandem duruşu (`tandem_stance`) | önden | Tutuş · `h` -Infinity–0.75 (tolerans 900 ms) | `noLean`: `lean` > 10 | |
| Havluyla izometrik çekiş (`towel_pull_apart`) | önden | Tutuş · `h` -0.45–1.30 (tolerans 900 ms) | — | |
| Boyun-omuz esnetme (`upper_trap_stretch`) | önden | Tutuş · `h` 12–Infinity (tolerans 900 ms) | — | |
| Duvarda Plank (`wall_plank`) | yandan | Tutuş · `line` 150–Infinity (tolerans 900 ms) | `bodyLine`: `line` < 158 | |
| Duvarda oturma (`wall_sit`) | yandan | Tutuş · `h` 70–125 (tolerans 900 ms) | `wallLower`: `h` > 112 | |

## Hareket/varlık izleme (18)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Ayak bileği çevirme (`ankle_circles`) | önden | Hareket izleme · `signal` genlik ≥ 0.06 gövde, 4000 ms durunca uyarı | — | |
| Kol çevirme (`arm_circles`) | önden | Hareket izleme · `signal` genlik ≥ 0.12 gövde, 2500 ms durunca uyarı | — | |
| Baldır esnetme (`calf_stretch`) | yandan | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Saat yönlerine uzanma (`clock_reach`) | önden | Hareket izleme · `signal` genlik ≥ 0.09 gövde, 4000 ms durunca uyarı | — | |
| Kapıda göğüs esnetme (`doorway_chest_stretch`) | yandan | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Yerinde hızlı adımlar (`fast_feet`) | önden | Hareket izleme · `signal` genlik ≥ 0.10 gövde, 2500 ms durunca uyarı | — | |
| Oturarak kalça esnetme (`figure_four_stretch`) | yandan | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Topuk-burun yürüyüşü (`heel_toe_walk`) | önden | Hareket izleme · `signal` genlik ≥ 0.08 gövde, 2500 ms durunca uyarı | — | |
| Kalça çevirme (`hip_circles`) | önden | Hareket izleme · `signal` genlik ≥ 0.12 gövde, 2500 ms durunca uyarı | — | |
| Yan yatışta gövde rotasyonu (`open_book`) · yerde | yandan | Hareket izleme · `signal` genlik ≥ 0.12 gövde, 4000 ms durunca uyarı | — | |
| Pelvik tilt (`pelvic_tilt`) · yerde | yandan | Hareket izleme · `signal` genlik ≥ 0.06 gövde, 5000 ms durunca uyarı | — | |
| Plank Jack (`plank_jack`) · yerde | yandan | Hareket izleme · `signal` genlik ≥ 0.09 gövde, 2500 ms durunca uyarı | — | |
| Kürek kemiklerini birbirine yaklaştırma (`scapular_retraction`) | önden | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Gölge boksu (`shadow_boxing`) | önden | Hareket izleme · `signal` genlik ≥ 0.16 gövde, 2500 ms durunca uyarı | — | |
| Omuz çevirme (`shoulder_roll`) | önden | Hareket izleme · `signal` genlik ≥ 0.06 gövde, 3500 ms durunca uyarı | — | |
| Duvarda pelvik tilt (`standing_pelvic_tilt`) | yandan | Hareket izleme · `signal` genlik ≥ 0.06 gövde, 5000 ms durunca uyarı | — | |
| Sandalyede üst sırt açma (`thoracic_extension_chair`) | yandan | Hareket izleme · `signal` genlik ≥ 0.12 gövde, 4000 ms durunca uyarı | — | |
| El bileği hareketleri (`wrist_mobility`) | önden | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |

