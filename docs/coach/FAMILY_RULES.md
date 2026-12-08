# Aile Tabanlı Koç Kuralları (otomatik)

> `dart run tool/coach/dump_rules.dart` ile `lib/features/coach/engine/specs/families.dart` dosyasından üretilir; elle düzenleme.
> Eşikler ÖN DEĞERDİR: gerçek kişilerle doğrulanana kadar tüm hareketler **beta**. Açılar derece; mesafeler boy oranı.

Toplam 115 hareket. Eski elle yazılmış tanımlar (squat, boyun yana eğme, sandalyeden kalkma) için `MOVEMENT_RULES.md`.

## Form ipuçlu sayım (35)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Halter curl (`barbell_curl`) | yandan | Tekrar · `elbow` 140 → 70 (hedef küçük) | `elbowsStill`: `drift` > 30 | |
| Halter deadlift (`barbell_deadlift`) | yandan | Tekrar · `hip` 155 → 115 (hedef küçük) | `hipsBack`: `knee` < 105 | |
| Halter Rumen deadlift (`barbell_rdl`) | yandan | Tekrar · `hip` 155 → 125 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Halter eğilerek çekiş (`barbell_row`) | yandan | Tekrar · `elbow` 145 → 100 (hedef küçük) | `stayHinged`: `trunk` < 25 | |
| Sandalyeye dokunarak squat (`box_squat`) | yandan | Tekrar · `knee` 158 → 125 (hedef küçük) | `chestUp`: `trunkVsTibia` > 22<br>`heelsDown`: `heelRise` > 0.18 | |
| Bulgar squat (`bulgarian_split_squat`) | yandan | Tekrar · `knee` 152 → 105 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Ayaklar yüksekte şınav (`decline_push_up`) · yerde | yandan | Tekrar · `elbow` 148 → 105 (hedef küçük) | `bodyLine`: `line` < 158 | |
| Biceps curl (`dumbbell_biceps_curl`) | yandan | Tekrar · `elbow` 140 → 70 (hedef küçük) | `elbowsStill`: `drift` > 30 | |
| Yana kaldırış (`dumbbell_lateral_raise`) | önden | Tekrar · `raise` 30 → 75 | `shoulderHike`: `shrug` > 0.08<br>`noHigher`: `raise` > 105 | |
| Dambılla Rumen deadlift (`dumbbell_rdl`) | yandan | Tekrar · `hip` 155 → 125 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Dambıllı geri lunge (`dumbbell_reverse_lunge`) | yandan | Tekrar · `knee` 152 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Dambılla çekiş (`dumbbell_row`) | yandan | Tekrar · `elbow` 145 → 100 (hedef küçük) | `stayHinged`: `trunk` < 25 | |
| Dambılla omuz pres (`dumbbell_shoulder_press`) | önden | Tekrar · `up` 0.20 → 0.70 | `noLean`: `lean` > 10 | |
| Dambıllı tek bacak Rumen deadlift (`dumbbell_single_leg_rdl`) | yandan | Tekrar · `hip` 155 → 120 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Dambıllı split squat (`dumbbell_split_squat`) | yandan | Tekrar · `knee` 152 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Tek elle taşıma (`dumbbell_suitcase_carry`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.12, hedef 0.30 | `noLean`: `lean` > 10 | |
| Dambıllı sumo squat (`dumbbell_sumo_squat`) | yandan | Tekrar · `knee` 158 → 118 (hedef küçük) | `chestUp`: `trunkVsTibia` > 22<br>`heelsDown`: `heelRise` > 0.18 | |
| Dambıllı thruster (`dumbbell_thruster`) | önden | Tekrar · `up` 0.10 → 0.70 | `noLean`: `lean` > 10 | |
| Dambılla yerinde taşıma (`farmer_carry_march`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.12, hedef 0.30 | `noLean`: `lean` > 10 | |
| Dambılla goblet squat (`goblet_squat`) | yandan | Tekrar · `knee` 158 → 120 (hedef küçük) | `chestUp`: `trunkVsTibia` > 22<br>`heelsDown`: `heelRise` > 0.18 | |
| Kalça menteşesi (`hip_hinge_drill`) | yandan | Tekrar · `hip` 155 → 130 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Sandalyede şınav (`incline_push_up`) · yerde | yandan | Tekrar · `elbow` 148 → 110 (hedef küçük) | `bodyLine`: `line` < 158 | |
| Dizler yerde şınav (`knee_push_up`) · yerde | yandan | Tekrar · `elbow` 148 → 105 (hedef küçük) | `bodyLine`: `line` < 158 | |
| Bantla Pallof press (`pallof_press`) | önden | Tekrar · `elbow` 110 → 150 | `noLean`: `lean` > 8 | |
| Yerden nesne alma (`pick_up_hinge`) | yandan | Tekrar · `hip` 155 → 110 (hedef küçük) | `hipsBack`: `knee` < 95 | |
| Plank'tan şınav pozisyonu (`plank_to_push_up`) · yerde | yandan | Tekrar · `elbow` 148 → 110 (hedef küçük) | `bodyLine`: `line` < 158 | |
| Şınav (`push_up`) · yerde | yandan | Tekrar · `elbow` 148 → 105 (hedef küçük) | `bodyLine`: `line` < 158 | |
| Geri lunge (`reverse_lunge`) | yandan | Tekrar · `knee` 152 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Omuz dokunuşu (`shoulder_tap`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 0.06, hedef 0.15 | `bodyLine`: `line` < 158 | |
| Yan lunge (`side_lunge`) | önden | Tekrar · `knee` 152 → 120 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Tek bacak menteşe (`single_leg_rdl`) | yandan | Tekrar · `hip` 155 → 120 (hedef küçük) | `hipsBack`: `knee` < 130 | |
| Sabit lunge (`split_squat`) | yandan | Tekrar · `knee` 152 → 112 (hedef küçük) | `torsoUpright`: `trunk` > 25 | |
| Sumo squat (`sumo_squat`) | yandan | Tekrar · `knee` 158 → 118 (hedef küçük) | `chestUp`: `trunkVsTibia` > 22<br>`heelsDown`: `heelRise` > 0.18 | |
| Tempolu squat (`tempo_squat`) | yandan | Tekrar · `knee` 158 → 120 (hedef küçük) | `chestUp`: `trunkVsTibia` > 22<br>`heelsDown`: `heelRise` > 0.18 | |
| Y-T-W kaldırma (`ytw_raise`) | önden | Tekrar · `raise` 40 → 95 | `shoulderHike`: `shrug` > 0.08 | |

## Yalnız sayım (47)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Bant açma (`band_pull_apart`) | önden | Tekrar · `spread` 1.25 → 1.70 | — | |
| Bantla çekiş (`band_row`) | yandan | Tekrar · `elbow` 145 → 100 (hedef küçük) | — | |
| Halter yer presi (`barbell_floor_press`) · yerde | yandan | Tekrar · `elbow` 150 → 105 (hedef küçük) | — | |
| Halterli köprü (`barbell_glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 162 | — | |
| Bisiklet mekik (`bicycle_crunch`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 15, hedef 40 | — | |
| Kuş-köpek (`bird_dog`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 15, hedef 45 | — | |
| Burpee (`burpee`) | yandan | Tekrar · `height` 0.78 → 0.40 (hedef küçük) | — | |
| Topuk vuruşu (`butt_kicks`) | yandan | Sırayla sağ/sol · `alt` dinlenme 25, hedef 60 | — | |
| Topuk kaldırma (`calf_raise`) | yandan | Tekrar · `rise` 0.01 → 0.04 | — | |
| Kedi-deve (`cat_cow`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 0.03, hedef 0.10 | — | |
| Sandalyede dips (`chair_dip`) | yandan | Tekrar · `elbow` 150 → 105 (hedef küçük) | — | |
| Çene içe çekme (`chin_tuck`) | yandan | Tekrar · `v` -0.01 → -0.04 (hedef küçük) | — | |
| Ölü böcek (`dead_bug`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 12, hedef 35 | — | |
| Dambıllı parmak ucu yükselme (`dumbbell_calf_raise`) | yandan | Tekrar · `rise` 0.01 → 0.04 | — | |
| Dambıl yer presi (`dumbbell_floor_press`) · yerde | yandan | Tekrar · `elbow` 150 → 105 (hedef küçük) | — | |
| Dambıllı köprü (`dumbbell_glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 162 | — | |
| Yerde triceps açış (`dumbbell_lying_triceps_extension`) · yerde | yandan | Tekrar · `elbow` 150 → 100 (hedef küçük) | — | |
| Dambıllı ters açış (`dumbbell_reverse_fly`) | önden | Tekrar · `spread` 1.10 → 1.80 | — | |
| Yerden kalkma (`floor_to_stand`) | yandan | Tekrar · `height` 0.45 → 0.85 | — | |
| Kalça köprüsü (`glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 162 | — | |
| Yüksek diz (`high_knees`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.20, hedef 0.60 | — | |
| Sandalyede dağcı (`incline_mountain_climber`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 15, hedef 40 | — | |
| Sıçramalı squat (`jump_squat`) | yandan | Tekrar · `knee` 158 → 125 (hedef küçük) | — | |
| Jumping jack (`jumping_jack`) | önden | Tekrar · `v` 0.30 → 0.80 | — | |
| Bacak kaldırma (`leg_raise`) · yerde | yandan | Tekrar · `v` 165 → 115 (hedef küçük) | — | |
| Yerinde yürüyüş (`march_in_place`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.15, hedef 0.40 | — | |
| Dağcı (`mountain_climber`) · yerde | yandan | Sırayla sağ/sol · `alt` dinlenme 15, hedef 45 | — | |
| Boyun döndürme (`neck_rotation`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.08, hedef 0.22 | — | |
| Pike şınav (`pike_push_up`) · yerde | yandan | Tekrar · `elbow` 148 → 110 (hedef küçük) | — | |
| Yüzüstü dirsek kürek (`prone_elbow_row`) · yerde | yandan | Tekrar · `lift` 0.03 → 0.12 | — | |
| Oturarak kedi-deve (`seated_cat_cow`) | yandan | Sırayla sağ/sol · `alt` dinlenme 0.03, hedef 0.08 | — | |
| Oturarak yürüyüş (`seated_march`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.07, hedef 0.18 | — | |
| Oturarak gövde döndürme (`seated_thoracic_rotation`) | önden | Tekrar · `v` 0.93 → 0.80 (hedef küçük) | — | |
| Havlulu oturarak kürek (`seated_towel_row`) | yandan | Tekrar · `elbow` 145 → 100 (hedef küçük) | — | |
| Tek bacak köprü (`single_leg_glute_bridge`) · yerde | yandan | Tekrar · `hip` 148 → 158 | — | |
| Patenci sıçrayışı (`skater_jump`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.25, hedef 0.70 | — | |
| Patenci adımı (`skater_step`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.20, hedef 0.50 | — | |
| Ayakta kuş-köpek (`standing_bird_dog`) | yandan | Sırayla sağ/sol · `alt` dinlenme 8, hedef 22 | — | |
| Ayakta kalça açma (`standing_hip_extension`) | yandan | Sırayla sağ/sol · `alt` dinlenme 7, hedef 18 | — | |
| Ayakta diz çekme (`standing_knee_drive`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.18, hedef 0.50 | — | |
| Ayakta yan karın (`standing_side_crunch`) | önden | Sırayla sağ/sol · `alt` dinlenme 0.18, hedef 0.45 | — | |
| Ayakta gövde döndürme (`standing_trunk_rotation`) | önden | Tekrar · `v` 0.93 → 0.80 (hedef küçük) | — | |
| Adımlı burpee (`step_back_burpee`) | yandan | Tekrar · `height` 0.78 → 0.40 (hedef küçük) | — | |
| Adımlı jack (`step_jack`) | önden | Tekrar · `v` 0.30 → 0.75 | — | |
| Süperman (`superman`) · yerde | yandan | Tekrar · `line` 173 → 163 (hedef küçük) | — | |
| Duvar meleği (`wall_angel`) | önden | Tekrar · `v` 0.35 → 0.75 | — | |
| Duvar şınavı (`wall_push_up`) | yandan | Tekrar · `elbow` 148 → 115 (hedef küçük) | — | |

## Tutuş süresi (15)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Çocuk pozu (`childs_pose`) · yerde | yandan | Tutuş · `h` -Infinity–75 (tolerans 900 ms) | — | |
| Arka bacak esnetme (`hamstring_stretch`) · yerde | yandan | Tutuş · `h` -Infinity–125 (tolerans 900 ms) | — | |
| Kalça önü esnetme (`hip_flexor_stretch`) | yandan | Tutuş · `h` -Infinity–125 (tolerans 900 ms) | — | |
| Sandalyede plank (`incline_plank`) · yerde | yandan | Tutuş · `line` 158–Infinity (tolerans 900 ms) | `bodyLine`: `line` < 158 | |
| Plank (`plank`) · yerde | yandan | Tutuş · `line` 158–Infinity (tolerans 900 ms) | `bodyLine`: `line` < 158 | |
| Oturarak öne eğilme (`seated_forward_fold`) · yerde | yandan | Tutuş · `h` -Infinity–115 (tolerans 900 ms) | — | |
| Yana uzanma (`side_bend_stretch`) | önden | Tutuş · `h` 10–Infinity (tolerans 900 ms) | — | |
| Yan plank (`side_plank`) · yerde | önden | Tutuş · `line` 158–Infinity (tolerans 900 ms) | `bodyLine`: `line` < 158 | |
| Tek ayak denge (destekli) (`single_leg_stand`) | önden | Tutuş · `h` 0.06–Infinity (tolerans 900 ms) | `noLean`: `lean` > 10 | |
| Ayakta ön bacak esnetme (`standing_quad_stretch`) | yandan | Tutuş · `h` -Infinity–75 (tolerans 900 ms) | — | |
| Tandem duruş (`tandem_stance`) | önden | Tutuş · `h` -Infinity–0.70 (tolerans 900 ms) | `noLean`: `lean` > 10 | |
| Havlu açma (izometrik) (`towel_pull_apart`) | önden | Tutuş · `h` -0.35–0.45 (tolerans 900 ms) | — | |
| Boyun-omuz esnetme (`upper_trap_stretch`) | önden | Tutuş · `h` 12–Infinity (tolerans 900 ms) | — | |
| Duvarda plank (`wall_plank`) | yandan | Tutuş · `line` 158–Infinity (tolerans 900 ms) | `bodyLine`: `line` < 158 | |
| Duvarda oturma (`wall_sit`) | yandan | Tutuş · `h` 70–118 (tolerans 900 ms) | — | |

## Hareket/varlık izleme (18)

| Hareket | Açı | Desen | Form kuralları | Fizyo notu |
|---|---|---|---|---|
| Ayak bileği çevirme (`ankle_circles`) | önden | Hareket izleme · `signal` hız ≥ 0.03/sn, 2500 ms durunca uyarı | — | |
| Kol çevirme (`arm_circles`) | önden | Hareket izleme · `signal` hız ≥ 0.20/sn, 2500 ms durunca uyarı | — | |
| Baldır esnetme (`calf_stretch`) | yandan | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Saat uzanışı (`clock_reach`) | önden | Hareket izleme · `signal` hız ≥ 0.10/sn, 2500 ms durunca uyarı | — | |
| Kapıda göğüs esnetme (`doorway_chest_stretch`) | yandan | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Hızlı ayaklar (`fast_feet`) | önden | Hareket izleme · `signal` hız ≥ 0.20/sn, 2500 ms durunca uyarı | — | |
| Oturarak dört figürü (`figure_four_stretch`) · yerde | yandan | Tutuş · `tracked` 0.50–1.50 (tolerans 900 ms) | — | |
| Topuk-burun yürüyüşü (`heel_toe_walk`) | önden | Hareket izleme · `signal` hız ≥ 0.08/sn, 2500 ms durunca uyarı | — | |
| Kalça çevirme (`hip_circles`) | önden | Hareket izleme · `signal` hız ≥ 0.05/sn, 2500 ms durunca uyarı | — | |
| Açılan kitap (`open_book`) · yerde | yandan | Hareket izleme · `signal` hız ≥ 0.08/sn, 2500 ms durunca uyarı | — | |
| Pelvik tilt (`pelvic_tilt`) · yerde | yandan | Hareket izleme · `signal` hız ≥ 0.02/sn, 2500 ms durunca uyarı | — | |
| Plank jack (`plank_jack`) · yerde | yandan | Hareket izleme · `signal` hız ≥ 0.15/sn, 2500 ms durunca uyarı | — | |
| Kürek kemiği sıkıştırma (`scapular_retraction`) | önden | Hareket izleme · `signal` hız ≥ 0.04/sn, 2500 ms durunca uyarı | — | |
| Gölge boks (`shadow_boxing`) | önden | Hareket izleme · `signal` hız ≥ 0.25/sn, 2500 ms durunca uyarı | — | |
| Omuz çevirme (`shoulder_roll`) | önden | Hareket izleme · `signal` hız ≥ 0.04/sn, 2500 ms durunca uyarı | — | |
| Duvarda pelvik tilt (`standing_pelvic_tilt`) | yandan | Hareket izleme · `signal` hız ≥ 0.02/sn, 2500 ms durunca uyarı | — | |
| Sandalyede sırt açma (`thoracic_extension_chair`) | yandan | Hareket izleme · `signal` hız ≥ 0.04/sn, 2500 ms durunca uyarı | — | |
| Bilek açma (`wrist_mobility`) | önden | Hareket izleme · `signal` hız ≥ 0.03/sn, 2500 ms durunca uyarı | — | |

