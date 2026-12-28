# Fizyoterapi / Biyomekanik Ön İnceleme — 97 hareket, 23 program

> **Bu bir ön incelemedir, klinik doğrulama değildir.** Yapay zekâ destekli, literatüre dayalı bir kontrol listesiyle yapılmıştır. Son karar ve imza fizyoterapist (uygulamanın sahibi) tarafındandır. İçerikte `reviewed: false` alanı, sahibinin onayına kadar bu şekilde kalır.

## Yöntem
Her hareket ve program şu başlıklarda kontrol edildi:
1. **Seviye uyumu** — program seviyesini aşan hareket olmaması (artık otomatik test: `body_content_test.dart`).
2. **Etki** — seviye 1 programlarda yüksek etkili (zıplamalı) hareket olmaması (otomatik test).
3. **Regresyon zinciri** — yüksek etkili her hareketin kolay versiyonu var; zincirde döngü yok (otomatik test).
4. **Uyarlama** — "zıplamasız", "yere inmeden", "diz dostu", "bel dostu" tercihlerinde uygun alternatif (otomatik test + manuel).
5. **Doz** — ACSM/WHO önerileriyle tutarlılık: kuvvet 8–15 tekrar, 2–3 set; esneme 20–45 sn; denge 20 sn/taraf; haftalık ilerleme ≤%10–35 toplam (program `weekFactors`).
6. **Talimat güvenliği** — eklem sınırı, destek, nefes, ağrı/uyuşma durumunda durma.
7. **İddia dili** — tedavi, ağrı giderme, kalori, kilo verme, "bilimsel olarak kanıtlanmış" ifadeleri yok (otomatik test `translations_test` + manuel tarama).
8. **Kamera** — kameranın ölçebildiği ile ölçemediği ayrımı (bkz. `docs/coach/MOVEMENT_RULES.md`).

## Kaynaklar
- Garber CE ve ark. ACSM Position Stand: Quantity and quality of exercise… *Med Sci Sports Exerc* 2011;43(7):1334-59.
- American College of Sports Medicine. *ACSM's Guidelines for Exercise Testing and Prescription*, 11. baskı, 2021.
- Bull FC ve ark. WHO 2020 guidelines on physical activity and sedentary behaviour. *Br J Sports Med* 2020;54:1451-62.
- Sherrington C ve ark. Exercise for preventing falls in older people living in the community. *Cochrane Database Syst Rev* 2019.
- Campbell AJ, Robertson MC. *Otago Exercise Programme to prevent falls in older adults*, 2003.
- Behm DG ve ark. Acute effects of muscle stretching on physical performance, range of motion, and injury incidence. *Appl Physiol Nutr Metab* 2016;41(1):1-11.
- McGill SM. *Low Back Disorders: Evidence-Based Prevention and Rehabilitation*. Human Kinetics.
- Escamilla RF. Knee biomechanics of the dynamic squat exercise. *Med Sci Sports Exerc* 2001;33(1):127-41.
- Fry AC ve ark. Effect of knee position on hip and knee torques during the barbell squat. *J Strength Cond Res* 2003;17(4):629-33.
- Myer GD ve ark. The back squat: a proposed assessment of functional deficits and technical factors that limit performance. *Strength Cond J* 2014;36(6):38-48.
- Youdas JW ve ark. Cervical range of motion — effect of age and gender. *Phys Ther* 1992;72(11):770-80.
- Jones CJ, Rikli RE, Beam WC. A 30-s chair-stand test as a measure of lower body strength in community-residing older adults. *Res Q Exerc Sport* 1999;70(2):113-9.
- Zaccaro A ve ark. How breath-control can change your life: a systematic review on psycho-physiological correlates of slow breathing. *Front Hum Neurosci* 2018;12:353.

> Kaynak künyeleri bilinen yayınlardır; bu oturumda tam metinlere erişilerek tek tek yeniden doğrulanmamıştır. Yayın öncesi künyeleri kontrol etmeni öneririm.

## Özet bulgular ve yapılan değişiklikler
- **Seviye uyumsuzlukları (3)**: `bodyweight_strength` (Sv2) içinde Sv3 `pike_push_up` ve `tempo_squat`; `core_pelvis` (Sv1) içinde Sv2 `side_plank`; `balance_daily` (Sv1) içinde Sv2 `heel_toe_walk`. Düzeltildi (tablolar).
- **Güvenlik talimatı eksikleri (3)**: `chair_dip`, `leg_raise`, `box_breathing`. Düzeltildi.
- **Eski native kodda sahte değerlendirme**: rastgele tekrar ve "doğruluk" üreten `defaultEvaluation` devre dışı bırakıldı (bkz. `docs/coach/ARCHITECTURE.md`).
- Yüksek etkili hareketler yalnız Sv2+ programlarda; hepsinin kolay versiyonu var.
- İddia dili temiz; "duruş" yalnız "duruş farkındalığı / dik duruşu destekler" şeklinde, düzeltme iddiası yok.

## Senin kararına bırakılanlar (belirsiz)
1. **Squat derinlik hedefi** (kamera): 60° diz fleksiyonu başlangıç için uygun mu, kişisel hedef mi olmalı?
2. **Gövde–tibia 20° kuralı**: antropometriye duyarlı; "ipucu" olarak kalsın mı, yalnız bilgi mi olsun?
3. **Boyun 15° eşiği**: ileri yaşta düşürülmeli mi (Youdas: yaşla ROM azalır)?
4. **Ağırlıklı hareketlerde yük önerisi**: şu an yok (RPE/"konuşma testi" önerilebilir).
5. **Genel kırmızı bayrak metni**: göğüs ağrısı, baş dönmesi, kollara yayılan uyuşma, ani nefes darlığında durma — tüm seans başlangıcında bir kez gösterilmesi önerilir (şu an hareket bazlı güvenlik notu var).
6. **Gebelik / kronik hastalık** için bir "doktoruna danış" onboarding sorusu eklensin mi?

## Hareketler
| # | Hareket | Kategori | Sv | Doz | Etki | Kamera | Ön inceleme sonucu |
|---|---|---|---|---|---|---|---|
| 1 | `march_in_place` Yerinde yürüyüş | cardio | 1 | 40 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 2 | `step_jack` Adımlı jack | cardio | 1 | 40 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 3 | `jumping_jack` Jumping jack | cardio | 1 | 30 sn | yüksek | — | Yüksek etkili; seviye 1 ama seviye 1 programlarda kullanılmıyor (test ile korunuyor). Kolay versiyon: step_jack. |
| 4 | `high_knees` Yüksek diz | cardio | 2 | 30 sn | yüksek | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 5 | `butt_kicks` Topuk vuruşu | cardio | 1 | 30 sn | yüksek | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 6 | `standing_knee_drive` Ayakta diz çekme | cardio | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 7 | `incline_mountain_climber` Sandalyede dağcı | cardio | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 8 | `mountain_climber` Dağcı | cardio | 2 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 9 | `skater_step` Patenci adımı | cardio | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 10 | `skater_jump` Patenci sıçrayışı | cardio | 2 | 30 sn | yüksek | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 11 | `jump_squat` Sıçramalı squat | cardio | 2 | 10 tk | yüksek | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 12 | `step_back_burpee` Adımlı burpee | cardio | 2 | 8 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 13 | `burpee` Burpee | cardio | 3 | 8 tk | yüksek | — | Seviye 3, yüksek etkili; yalnız L2+ programlarda kolay versiyonla. |
| 14 | `plank_jack` Plank jack | cardio | 2 | 30 sn | yüksek | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 15 | `shadow_boxing` Gölge boks | cardio | 1 | 40 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 16 | `fast_feet` Hızlı ayaklar | cardio | 2 | 20 sn | yüksek | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 17 | `box_squat` Sandalyeye dokunarak squat | strength | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 18 | `squat` Squat | strength | 1 | 12 tk | düşük | beta | Diz ayak ucunu geçebilir (Escamilla 2001; Fry 2003). Kamera: beta, yandan; valgus ölçülmez. |
| 19 | `sumo_squat` Sumo squat | strength | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 20 | `tempo_squat` Tempolu squat | strength | 2 | 8 tk | düşük | — | DEĞİŞTİ: seviye 3→2 (vücut ağırlığı, yavaş eksantrik; atlamalı varyasyonlardan kolay). "Yanma" ifadesi "yoğun çalışma" yapıldı. |
| 21 | `goblet_squat` Dambılla goblet squat | strength | 2 | 10 tk | düşük | — | Ağırlık seçimi kullanıcıda; ağırlık önerisi verilmiyor. |
| 22 | `split_squat` Sabit lunge | strength | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 23 | `reverse_lunge` Geri lunge | strength | 2 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 24 | `side_lunge` Yan lunge | strength | 2 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 25 | `bulgarian_split_squat` Bulgar squat | strength | 3 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 26 | `glute_bridge` Kalça köprüsü | strength | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 27 | `single_leg_glute_bridge` Tek bacak köprü | strength | 2 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 28 | `standing_hip_extension` Ayakta kalça açma | strength | 1 | 10 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 29 | `calf_raise` Topuk kaldırma | strength | 1 | 15 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 30 | `wall_sit` Duvarda oturma | strength | 2 | 30 sn | düşük | — | Diz hassasiyetinde kaçınılır; derin diz fleksiyonunda patellofemoral yük artar. |
| 31 | `dumbbell_rdl` Dambılla Rumen deadlift | strength | 2 | 10 tk | düşük | — | Bel hassasiyetinde glute_bridge; önce hip_hinge_drill. |
| 32 | `wall_push_up` Duvar şınavı | strength | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 33 | `incline_push_up` Sandalyede şınav | strength | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 34 | `knee_push_up` Dizler yerde şınav | strength | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 35 | `push_up` Şınav | strength | 2 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 36 | `decline_push_up` Ayaklar yüksekte şınav | strength | 3 | 8 tk | düşük | — | Seviye 3. |
| 37 | `pike_push_up` Pike şınav | strength | 3 | 8 tk | düşük | — | Seviye 3; L2 programdan çıkarıldı (bodyweight_strength b → push_up). |
| 38 | `chair_dip` Sandalyede dips | strength | 2 | 10 tk | düşük | — | DEĞİŞTİ: sağlam/tekerleksiz sandalye + duvar, ~90° dirsek sınırı, omuz önü uyarısı (fizyo notu). |
| 39 | `band_row` Bantla çekiş | strength | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 40 | `dumbbell_row` Dambılla çekiş | strength | 2 | 10 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 41 | `dumbbell_shoulder_press` Dambılla omuz pres | strength | 2 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 42 | `band_pull_apart` Bant açma | strength | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 43 | `superman` Süperman | strength | 2 | 10 tk | düşük | — | Bel hassasiyetinde bird_dog'a uyarlanıyor (avoid/adapt mevcut). |
| 44 | `ytw_raise` Y-T-W kaldırma | strength | 2 | 6 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 45 | `incline_plank` Sandalyede plank | strength | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 46 | `plank` Plank | strength | 2 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 47 | `side_plank` Yan plank | strength | 1 | 20 sn /taraf | düşük | — | DEĞİŞTİ: seviye 2→1; başlangıç dizler bükülü (McGill yan köprü regresyonu), düz bacak ilerleme olarak tarif edildi. |
| 48 | `dead_bug` Ölü böcek | strength | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 49 | `bird_dog` Kuş-köpek | strength | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 50 | `bicycle_crunch` Bisiklet mekik | strength | 2 | 10 tk /taraf | düşük | — | Bel hassasiyetinde dead_bug. |
| 51 | `leg_raise` Bacak kaldırma | strength | 2 | 10 tk | düşük | — | DEĞİŞTİ: bükülü diz seçeneği ve "belin kalkmadığı kadar in" sınırı; uzun kaldıraç notu. |
| 52 | `shoulder_tap` Omuz dokunuşu | strength | 2 | 10 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 53 | `plank_to_push_up` Plank'tan şınav pozisyonu | strength | 3 | 8 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 54 | `standing_side_crunch` Ayakta yan karın | strength | 1 | 10 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 55 | `pallof_press` Bantla Pallof press | strength | 2 | 10 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 56 | `neck_side_bend` Boyun yana eğme | mobility | 1 | 6 tk /taraf | düşük | beta | Kamera: beta, önden. Ağrısız açıklık; baş dönmesi/uyuşmada dur. |
| 57 | `chin_tuck` Çene içe çekme | mobility | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 58 | `neck_rotation` Boyun döndürme | mobility | 1 | 6 tk /taraf | düşük | — | Baş dönmesi/kollara yayılan uyuşma olursa dur (genel güvenlik notu). |
| 59 | `shoulder_roll` Omuz çevirme | mobility | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 60 | `scapular_retraction` Kürek kemiği sıkıştırma | mobility | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 61 | `wall_angel` Duvar meleği | mobility | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 62 | `seated_thoracic_rotation` Oturarak gövde döndürme | mobility | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 63 | `standing_trunk_rotation` Ayakta gövde döndürme | mobility | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 64 | `open_book` Açılan kitap | mobility | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 65 | `cat_cow` Kedi-deve | mobility | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 66 | `seated_cat_cow` Oturarak kedi-deve | mobility | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 67 | `thoracic_extension_chair` Sandalyede sırt açma | mobility | 1 | 8 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 68 | `hip_circles` Kalça çevirme | mobility | 1 | 8 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 69 | `pelvic_tilt` Pelvik tilt | mobility | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 70 | `standing_pelvic_tilt` Duvarda pelvik tilt | mobility | 1 | 12 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 71 | `hip_hinge_drill` Kalça menteşesi | mobility | 1 | 10 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 72 | `ankle_circles` Ayak bileği çevirme | mobility | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 73 | `arm_circles` Kol çevirme | mobility | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 74 | `wrist_mobility` Bilek açma | mobility | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 75 | `doorway_chest_stretch` Kapıda göğüs esnetme | flexibility | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 76 | `upper_trap_stretch` Boyun-omuz esnetme | flexibility | 1 | 30 sn /taraf | düşük | — | Elle çekme yok; yalnız hafif destek. |
| 77 | `hamstring_stretch` Arka bacak esnetme | flexibility | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 78 | `hip_flexor_stretch` Kalça önü esnetme | flexibility | 1 | 30 sn /taraf | düşük | — | Diz hassasiyetinde ayakta versiyon. |
| 79 | `figure_four_stretch` Oturarak dört figürü | flexibility | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 80 | `childs_pose` Çocuk pozu | flexibility | 1 | 45 sn | düşük | — | Diz hassasiyeti/yer yoksa seated_forward_fold. |
| 81 | `standing_quad_stretch` Ayakta ön bacak esnetme | flexibility | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 82 | `calf_stretch` Baldır esnetme | flexibility | 1 | 30 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 83 | `side_bend_stretch` Yana uzanma | flexibility | 1 | 20 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 84 | `seated_forward_fold` Oturarak öne eğilme | flexibility | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 85 | `single_leg_stand` Tek ayak denge (destekli) | balance | 1 | 20 sn /taraf | düşük | — | Destekli; Otago/Sherrington 2019 ile uyumlu denge çalışması. |
| 86 | `tandem_stance` Tandem duruş | balance | 1 | 20 sn /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 87 | `heel_toe_walk` Topuk-burun yürüyüşü | balance | 1 | 10 tk | düşük | — | DEĞİŞTİ: seviye 2→1, ekipman "duvar". Otago A seviyesinde destekli tandem yürüyüş yer alır. |
| 88 | `single_leg_rdl` Tek bacak menteşe | balance | 2 | 6 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 89 | `clock_reach` Saat uzanışı | balance | 2 | 4 tk /taraf | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 90 | `sit_to_stand` Sandalyeden kalkma | functional | 1 | 10 tk | düşük | beta | Kamera: beta, yandan. 30 sn sandalye testi UYGULANMAZ, norm verilmez. |
| 91 | `seated_march` Oturarak yürüyüş | functional | 1 | 30 sn | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 92 | `floor_to_stand` Yerden kalkma | functional | 2 | 3 tk | düşük | — | Yerden kalkma fonksiyonel olarak değerli; diz hassasiyetinde sit_to_stand. |
| 93 | `pick_up_hinge` Yerden nesne alma | functional | 1 | 8 tk | düşük | — | Uygun (doz, seviye, talimat, uyarlama tutarlı) |
| 94 | `farmer_carry_march` Dambılla yerinde taşıma | functional | 2 | 30 sn | düşük | — | Ağırlık önerisi yok; "konuşabileceğin kadar" ilkesi önerilir (açık konu). |
| 95 | `diaphragmatic_breathing` Diyafram nefesi | breathing | 1 | 60 sn | düşük | — | Nefes egzersizleri; tıbbi iddia yok. |
| 96 | `box_breathing` Kutu nefes | breathing | 1 | 60 sn | düşük | — | DEĞİŞTİ: nefes tutma rahatsız ederse kısalt/atla notu. |
| 97 | `extended_exhale` Uzun nefes verme | breathing | 1 | 60 sn | düşük | — | Uzun verme; tıbbi iddia yok. |

## Programlar

| Program | Tür | Sv | Hafta × sıklık | Dk | Set / dinlenme | İlerleme | Ön inceleme |
|---|---|---|---|---|---|---|---|
| `active_start` Aktif Başlangıç | plan | 1 | 4×3 | 15 | 2 / 25 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `tempo_up` Tempo Yükselt | plan | 2 | 4×3 | 20 | 3 / 20 sn | 1.0→1.1→1.2→1.25 | Yüksek etkili hareketler var; Sv2 ve "zıplamasız" tercihte kolay versiyonlara iniyor (test). |
| `quiet_cardio` Sessiz Kardiyo | plan | 1 | 3×4 | 12 | 2 / 15 sn | 1.0→1.1→1.2 | Uygun |
| `strength_start` Güçlenmeye Başla | plan | 1 | 4×3 | 15 | 2 / 40 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `bodyweight_strength` Vücut Ağırlığıyla Güç | plan | 2 | 6×3 | 25 | 3 / 45 sn | 1.0→1.1→1.2→1.25→1.3→1.35 | DEĞİŞTİ: seans b'de pike_push_up (Sv3) → push_up (Sv2). |
| `dumbbell_strength` Dambılla Güç | plan | 2 | 6×3 | 30 | 2–3 / 45–90 sn | 1.0→1.1→1.2→1.25→1.3→1.35 | DEĞİŞTİ (28 Aralık 2026): hareketler, setler ve dinlenme yenilendi (K-51). |
| `lower_body` Alt Vücut Gücü | plan | 2 | 4×2 | 20 | 3 / 40 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `upper_posture` Üst Vücut ve Duruş | plan | 2 | 4×3 | 18 | 3 / 35 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `upright_easy` Dik ve Rahat | plan | 1 | 4×3 | 10 | 2 / 15 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `back_scapula` Sırt ve Kürek Kemiği | plan | 2 | 4×3 | 15 | 3 / 25 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `core_pelvis` Core ve Pelvis Kontrolü | plan | 1 | 4×3 | 15 | 2 / 20 sn | 1.0→1.1→1.2→1.25 | side_plank artık Sv1 (diz bükülü başlangıç); program seviyesiyle uyumlu. |
| `flexible_mobile` Esnek ve Hareketli | plan | 1 | 3×5 | 8 | 1 / 5 sn | 1.0→1.1→1.2 | Uygun |
| `hip_opener` Kalça Açılımı | single | 1 | 0×1 | 10 | 1 / 5 sn | 1.0 | Uygun |
| `evening_unwind` Akşam Gevşemesi | single | 1 | 0×1 | 8 | 1 / 5 sn | 1.0 | Uygun |
| `conditioning_base` Kondisyon Temeli | plan | 1 | 4×3 | 15 | 2 / 20 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `conditioning_two` Kondisyon 2 | plan | 2 | 4×3 | 20 | 3 / 20 sn | 1.0→1.1→1.2→1.25 | Yüksek etkili 2 hareket; Sv2. |
| `balance_daily` Denge ve Günlük Güç | plan | 1 | 4×3 | 10 | 2 / 30 sn | 1.0→1.1→1.2→1.25 | heel_toe_walk artık Sv1 (destekli); program seviyesiyle uyumlu. |
| `steady_steps` Sağlam Adımlar | plan | 2 | 4×3 | 12 | 2 / 30 sn | 1.0→1.1→1.2→1.25 | Uygun |
| `morning_opener` Sabah Açılışı | single | 1 | 0×1 | 5 | 1 / 5 sn | 1.0 | Uygun |
| `desk_break` Masa Başı Molası | single | 1 | 0×1 | 4 | 1 / 5 sn | 1.0 | Uygun |
| `neck_shoulder_break` Boyun ve Omuz Molası | single | 1 | 0×1 | 3 | 1 / 5 sn | 1.0 | Uygun |
| `low_back_hips_break` Bel ve Kalça Molası | single | 1 | 0×1 | 4 | 1 / 5 sn | 1.0 | Uygun |
| `breath_break` Nefes Molası | single | 1 | 0×1 | 3 | 1 / 5 sn | 1.0 | Uygun |
