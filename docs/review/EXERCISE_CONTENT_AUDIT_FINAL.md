# Egzersiz içeriği denetimi

Tarih: 23 Aralık 2026 · dal `feat/journey` · 134 hareket, 24 hazır program

**Bu bir içerik denetimidir, klinik onay değildir.** Hiçbir hareket “onaylandı” olarak işaretlenmedi. `reviewed` alanı değişmedi: 48 onaylı, 86 onaysız. **Dikkat:** onaylı 48 hareketin de metni değişti; yeni metinleri bir kez daha okuman gerekir.

## Sonuç

| Konu | Sayı |
|---|---|
| İncelenen hareket | 134 |
| Bilimsel ya da teknik hatası olan ve düzeltilen | 12 (`quad_set` anlatım tercihi olarak yeniden sınıflandı) |
| Taraf değiştirme adımı eksik olan ve tamamlanan | 10 |
| Metninde en az bir düzeltme yapılan | 134 |
| Yeni ad önerilen | 97; 11 tanesi yalnızca büyük/küçük harf |
| Kararınla değişen ad | 87; aynı kalan 47 |
| Yenilenmesi gereken görsel | 25 hareket (`EXERCISE_IMAGE_FIXES_FINAL.md`) |

Kimlikler, süreler, tekrarlar, setler, dinlenmeler, seviyeler, ekipman, kamera eşlemesi, alternatifler ve algoritmalar değişmedi. Bunu `exercise_text_audit_test.dart` metin dışındaki alanların özetiyle denetler.

## Senden beklenen kararlar

| # | Karar | Önerim |
|---|---|---|
| E1 | 97 adın toplu onayı | **Karar verildi ve uygulandı.** 87 ad değişti; sonuç bölüm 1'de |
| E2 | Metni değişen 48 onaylı hareketin yeniden okunması | Yeni metinle onay geçerli mi, sen belirle |
| E3 | `ytw_raise` 6 tekrar, `clock_reach` 4 tekrar: bir tekrar nedir? | Y+T+W bir tekrar; öne, yana ve arkaya dokunuş bir tekrar. Kontrol testi “her harf bir tekrar” diyor; ikisi eşitlenmeli |
| E4 | `quad_set`: 10 tekrar toplam mı, her bacak için mi? | Her bacak 10. Bugün süre toplam 10 tekrara göre hesaplanıyor, metin de buna göre “yarısında değiştir” diyor |
| E5 | `barbell_rdl` seviye 2, daha zoru `barbell_deadlift`. Oysa barı kaldırmak Deadlift gerektiriyor | `barbell_rdl` seviye 3 ya da bu ilişki kaldırılsın |
| E6 | `barbell_deadlift` notu: “Bel ağrısı olanlar önce dambıllı versiyonu yapsın.” | Klinik cümle; “Yeni başlıyorsan önce dambıllı versiyonu yap.” Metne dokunmadım |
| E7 | `barbell_floor_press`: ağır barın altında yalnız kalma | Yanında biri yokken yapılmamalı notu; seviye 3 |
| E8 | `chair_dip`: omuz geniş açıya zorlanabilir | Omuz sorunu olanlar için kısıt senin kararın (S4) |
| E9 | `superman`: araştırmada bele binen yük bu tür hareketlerde yüksek (S5) | `back_scapula` ve `bodyweight_strength` içinde `bird_dog` seçeneği değerlendir |
| E10 | `dumbbell_row` ve `supported_dumbbell_row` neredeyse aynı hareket | Birleştir ya da ilkini desteksiz yap |
| E11 | Ekipman alanı eksik: `dumbbell_row`, `upper_trap_stretch`, `quad_set`, `single_leg_stand` (sandalye), `hip_circles` (duvar), havlulu hareketler (havlu) | Ekipman alanı planı etkiler; onayla eklenmeli |
| E12 | Bölüm 4'teki ilişki önerileri | Tek tek karar |
| E13 | Bölüm 5'teki program önerileri | Tek tek karar |

## 1. Adlar

**Karar (23 Aralık 2026):** kuvvet ve kondisyon hareketlerinde yaygın İngilizce ad, fizyoterapi, mobilite, esneklik, denge ve gündelik hareketlerde doğal Türkçe ad. “Son ad” sütunu uygulamadaki addır. Aramada eski adlar ve Türkçe karşılıklar da bulunur. Kimlikler ve diğer dillerdeki adlar değişmedi. `box_squat`, `goblet_box_squat`, `dumbbell_row` ve `supported_dumbbell_row` varyasyonlarıyla birlikte ayrıca değerlendirilecek.

| # | Kimlik | Eski ad | Denetim önerisi | Son ad | Önerinin gerekçesi |
|---|---|---|---|---|---|
| 1 | `march_in_place` | Yerinde yürüyüş | = | = | Doğal ve doğru Türkçe |
| 2 | `step_jack` | Adımlı jack | **Step Jack** | **Step Jack** | “Adımlı jack” yarı çeviri; hareket bu adla bilinir |
| 3 | `jumping_jack` | Jumping jack | **Jumping Jack** | **Jumping Jack** | Yalnızca yazım: özgün ad baş harfleri büyük |
| 4 | `high_knees` | Yüksek diz | **High Knees** | **High Knees** | “Yüksek diz” kelime çevirisi, hareketi anlatmıyor |
| 5 | `butt_kicks` | Topuk vuruşu | **Butt Kicks** | **Topukları kalçaya çekme** | “Topuk vuruşu” darbe çağrıştırıyor; hareket topuğu kalçaya çekmek |
| 6 | `standing_knee_drive` | Ayakta diz çekme | = | = | Doğru ve anlaşılır |
| 7 | `incline_mountain_climber` | Sandalyede dağcı | **Sandalyede Mountain Climber** | **Incline Mountain Climber** | “Dağcı” özgün adın çevirisi; varyasyon korunuyor |
| 8 | `mountain_climber` | Dağcı | **Mountain Climber** | **Mountain Climber** | Yaygın özgün ad |
| 9 | `skater_step` | Patenci adımı | = | = | Anlaşılır Türkçe, benzer adla karışmıyor |
| 10 | `skater_jump` | Patenci sıçrayışı | = | = | Anlaşılır Türkçe |
| 11 | `jump_squat` | Sıçramalı squat | **Jump Squat** | **Jump Squat** | Squat ailesiyle tutarlı özgün ad |
| 12 | `step_back_burpee` | Adımlı burpee | **Adımlı Burpee** | **Step-Back Burpee** | Yalnızca yazım |
| 13 | `burpee` | Burpee | = | = | Doğru |
| 14 | `plank_jack` | Plank jack | **Plank Jack** | **Plank Jack** | Yalnızca yazım |
| 15 | `shadow_boxing` | Gölge boks | **Gölge boksu** | **Gölge boksu** | Tamlama eki eksik |
| 16 | `fast_feet` | Hızlı ayaklar | **Yerinde hızlı adım** | **Yerinde hızlı adımlar** | “Hızlı ayaklar” kelime çevirisi |
| 17 | `box_squat` | Sandalyeye dokunarak squat | **Box Squat** | = | Kısa ve yaygın ad; sandalye açıklamada geçiyor |
| 18 | `squat` | Squat | = | = | Doğru |
| 19 | `sumo_squat` | Sumo squat | **Sumo Squat** | **Sumo Squat** | Yalnızca yazım |
| 20 | `tempo_squat` | Tempolu squat | **Tempolu Squat** | **Tempo Squat** | Yalnızca yazım |
| 21 | `goblet_squat` | Dambılla goblet squat | **Goblet Squat** | **Goblet Squat** | Ekipman adın içinde; “Dambılla” tekrar |
| 22 | `split_squat` | Sabit lunge | **Split Squat** | **Split Squat** | “Sabit lunge” kullanılmayan bir ad |
| 23 | `reverse_lunge` | Geri lunge | **Reverse Lunge** | **Reverse Lunge** | Yaygın özgün ad |
| 24 | `side_lunge` | Yan lunge | **Side Lunge** | **Side Lunge** | Reverse Lunge ile aynı dil |
| 25 | `bulgarian_split_squat` | Bulgar squat | **Bulgarian Split Squat** | **Bulgarian Split Squat** | Hareketin tam adı |
| 26 | `glute_bridge` | Kalça köprüsü | **Glute Bridge** | = | Yaygın özgün ad |
| 27 | `single_leg_glute_bridge` | Tek bacak köprü | **Tek bacak Glute Bridge** | **Tek bacakla kalça köprüsü** | Aile adıyla tutarlı |
| 28 | `standing_hip_extension` | Ayakta kalça açma | **Ayakta bacağı geriye açma** | **Ayakta kalça ekstansiyonu** | “Kalça açma” esneme sanılıyor; hareket kalça ekstansiyonu |
| 29 | `calf_raise` | Topuk kaldırma | **Parmak ucuna yükselme** | **Parmak ucuna yükselme** | Bildirimde istenen doğal ad |
| 30 | `wall_sit` | Duvarda oturma | **Wall Sit** | = | Yaygın özgün ad |
| 31 | `dumbbell_rdl` | Dambılla Rumen deadlift | **Dambılla Romanian Deadlift** | **Dumbbell Romanian Deadlift** | Özgün ad korunuyor |
| 32 | `wall_push_up` | Duvar şınavı | = | = | Doğal ve doğru |
| 33 | `incline_push_up` | Sandalyede şınav | = | = | Varyasyon ve destek açık |
| 34 | `knee_push_up` | Dizler yerde şınav | = | = | Varyasyon açık |
| 35 | `push_up` | Şınav | = | = | Doğru |
| 36 | `decline_push_up` | Ayaklar yüksekte şınav | = | = | Varyasyon açık |
| 37 | `pike_push_up` | Pike şınav | **Pike şınavı** | **Pike şınavı** | Tamlama eki eksik |
| 38 | `chair_dip` | Sandalyede dips | **Sandalyede Dips** | **Chair Dip** | Yalnızca yazım |
| 39 | `band_row` | Bantla çekiş | **Bantla Row** | **Resistance Band Row** | Row ailesiyle tutarlı |
| 40 | `dumbbell_row` | Dambılla çekiş | **Dambılla Row** | = | “Çekiş” hangi çekiş olduğunu söylemiyor |
| 41 | `dumbbell_shoulder_press` | Dambılla omuz pres | **Dambılla Shoulder Press** | **Dumbbell Shoulder Press** | Özgün ad korunuyor |
| 42 | `band_pull_apart` | Bant açma | **Band Pull-Apart** | **Band Pull-Apart** | “Bant açma” bandı çözmek gibi okunuyor |
| 43 | `superman` | Süperman | **Superman** | **Superman** | Özgün yazım |
| 44 | `ytw_raise` | Y-T-W kaldırma | **Y-T-W Raise** | **Y-T-W egzersizi** | Raise ailesiyle tutarlı |
| 45 | `incline_plank` | Sandalyede plank | **Sandalyede Plank** | **Sandalyede Plank** | Yalnızca yazım |
| 46 | `plank` | Plank | = | = | Doğru |
| 47 | `side_plank` | Yan plank | **Side Plank** | **Diz destekli Side Plank** | Yaygın özgün ad |
| 48 | `dead_bug` | Ölü böcek | **Dead Bug** | **Dead Bug** | “Ölü böcek” kelime çevirisi |
| 49 | `bird_dog` | Kuş-köpek | **Bird Dog** | **Bird Dog** | “Kuş-köpek” kelime çevirisi |
| 50 | `bicycle_crunch` | Bisiklet mekik | **Bicycle Crunch** | **Bicycle Crunch** | Yaygın özgün ad |
| 51 | `leg_raise` | Bacak kaldırma | **Sırtüstü bacak kaldırma** | **Sırtüstü bacak kaldırma** | Tek bacakla yapılan düz bacak kaldırmadan ayrışıyor |
| 52 | `shoulder_tap` | Omuz dokunuşu | **Shoulder Tap** | **Shoulder Tap** | Yaygın özgün ad |
| 53 | `plank_to_push_up` | Plank'tan şınav pozisyonu | **Plank to Push-Up** | **Plank to Push-Up** | Şimdiki ad bir pozisyon gibi okunuyor |
| 54 | `standing_side_crunch` | Ayakta yan karın | **Ayakta Side Crunch** | **Standing Side Crunch** | “Yan karın” bölge adı, hareket adı değil |
| 55 | `pallof_press` | Bantla Pallof press | **Pallof Press** | **Pallof Press** | Bant bu hareketin doğal parçası |
| 56 | `neck_side_bend` | Boyun yana eğme | **Boynu yana eğme** | **Boynu yana eğme** | Dil bilgisi |
| 57 | `chin_tuck` | Çene içe çekme | **Chin Tuck** | **Çeneyi geriye çekme** | Fizyoterapide yaygın ad |
| 58 | `neck_rotation` | Boyun döndürme | = | = | Doğru |
| 59 | `shoulder_roll` | Omuz çevirme | = | = | Doğal ve doğru |
| 60 | `scapular_retraction` | Kürek kemiği sıkıştırma | **Kürek kemiklerini yaklaştırma** | **Kürek kemiklerini birbirine yaklaştırma** | “Sıkıştırma” olumsuz ve belirsiz |
| 61 | `wall_angel` | Duvar meleği | **Wall Angel** | **Wall Angel** | “Duvar meleği” kelime çevirisi |
| 62 | `seated_thoracic_rotation` | Oturarak gövde döndürme | = | = | Doğru |
| 63 | `standing_trunk_rotation` | Ayakta gövde döndürme | = | = | Doğru |
| 64 | `open_book` | Açılan kitap | **Open Book** | **Yan yatışta gövde rotasyonu** | “Açılan kitap” kelime çevirisi |
| 65 | `cat_cow` | Kedi-deve | = | = | Türkiye'de yerleşik ad |
| 66 | `seated_cat_cow` | Oturarak kedi-deve | = | = | Yerleşik ad, varyasyon açık |
| 67 | `thoracic_extension_chair` | Sandalyede sırt açma | **Sandalyede üst sırt açma** | **Sandalyede üst sırt açma** | Bel değil üst sırt çalışıyor |
| 68 | `hip_circles` | Kalça çevirme | = | = | Doğru |
| 69 | `pelvic_tilt` | Pelvik tilt | **Pelvic Tilt** | = | “Pelvik tilt” yarı çeviri |
| 70 | `standing_pelvic_tilt` | Duvarda pelvik tilt | **Duvarda Pelvic Tilt** | = | Aile adıyla tutarlı |
| 71 | `hip_hinge_drill` | Kalça menteşesi | **Hip Hinge** | **Hip Hinge** | “Kalça menteşesi” kelime çevirisi |
| 72 | `ankle_circles` | Ayak bileği çevirme | = | = | Doğru |
| 73 | `arm_circles` | Kol çevirme | = | = | Doğru |
| 74 | `wrist_mobility` | Bilek açma | **El bileği hareketleri** | **El bileği hareketleri** | “Bilek açma” ne yapıldığını söylemiyor |
| 75 | `doorway_chest_stretch` | Kapıda göğüs esnetme | = | = | Doğru |
| 76 | `upper_trap_stretch` | Boyun-omuz esnetme | = | = | Doğru |
| 77 | `hamstring_stretch` | Arka bacak esnetme | **Arka uyluk esnetme** | **Arka uyluk esnetme** | “Bacak” dizin altını da kapsar; esneyen bölge uyluk |
| 78 | `hip_flexor_stretch` | Kalça önü esnetme | = | = | Anlaşılır |
| 79 | `figure_four_stretch` | Oturarak dört figürü | **Oturarak kalça esnetme** | **Oturarak kalça esnetme** | “Dört figürü” kelime çevirisi |
| 80 | `childs_pose` | Çocuk pozu | = | = | Yogada yerleşik ad |
| 81 | `standing_quad_stretch` | Ayakta ön bacak esnetme | **Ayakta ön uyluk esnetme** | **Ayakta ön uyluk esnetme** | “Bacak” dizin altını da kapsar; esneyen bölge uyluk |
| 82 | `calf_stretch` | Baldır esnetme | = | = | Doğru |
| 83 | `side_bend_stretch` | Yana uzanma | **Ayakta yana eğilme** | **Ayakta yana eğilme** | “Yana uzanma” yatmak gibi okunuyor |
| 84 | `seated_forward_fold` | Oturarak öne eğilme | = | = | Doğru |
| 85 | `single_leg_stand` | Tek ayak denge (destekli) | **Tek ayak üzerinde denge** | **Destekli tek ayak dengesi** | Bildirimde istenen doğal ad; parantez gereksiz |
| 86 | `tandem_stance` | Tandem duruş | **Tandem duruşu** | **Tandem duruşu** | Tamlama eki eksik |
| 87 | `heel_toe_walk` | Topuk-burun yürüyüşü | = | = | Anlaşılır |
| 88 | `single_leg_rdl` | Tek bacak menteşe | **Tek bacak Romanian Deadlift** | **Single-Leg Romanian Deadlift** | “Menteşe” kelime çevirisi; hareket tek bacak RDL |
| 89 | `clock_reach` | Saat uzanışı | **Clock Reach** | **Saat yönlerine uzanma** | “Saat uzanışı” anlamsız çeviri |
| 90 | `sit_to_stand` | Sandalyeden kalkma | = | = | Doğal ve doğru |
| 91 | `seated_march` | Oturarak yürüyüş | = | = | Anlaşılır |
| 92 | `floor_to_stand` | Yerden kalkma | = | = | Doğru |
| 93 | `pick_up_hinge` | Yerden nesne alma | = | = | Günlük hareket olarak açık |
| 94 | `farmer_carry_march` | Dambılla yerinde taşıma | **Yerinde Farmer Carry** | **Farmer's March** | Özgün ad korunuyor |
| 95 | `diaphragmatic_breathing` | Diyafram nefesi | = | = | Doğru |
| 96 | `box_breathing` | Kutu nefes | **Kutu nefesi** | **Kutu nefesi** | Tamlama eki eksik |
| 97 | `extended_exhale` | Uzun nefes verme | = | = | Anlaşılır |
| 98 | `towel_pull_apart` | Havlu açma (izometrik) | **Havluyla Pull-Apart** | **Havluyla izometrik çekiş** | Parantez gereksiz; bantlı hareketle aynı aile |
| 99 | `prone_elbow_row` | Yüzüstü dirsek kürek | **Yüzüstü dirsek çekişi** | **Yüzüstü dirsek çekişi** | “Dirsek kürek” dil bilgisi hatası |
| 100 | `seated_towel_row` | Havlulu oturarak kürek | **Havluyla oturarak Row** | **Oturarak havlu çekişi** | “Havlulu” doğal değil |
| 101 | `wall_plank` | Duvarda plank | **Duvarda Plank** | **Duvarda Plank** | Yalnızca yazım |
| 102 | `standing_bird_dog` | Ayakta kuş-köpek | **Ayakta Bird Dog** | **Destekli Standing Bird Dog** | Bird Dog ile tutarlı |
| 103 | `dumbbell_floor_press` | Dambıl yer presi | **Dambılla Floor Press** | **Dumbbell Floor Press** | Özgün ad korunuyor |
| 104 | `dumbbell_reverse_lunge` | Dambıllı geri lunge | **Dambılla Reverse Lunge** | **Dumbbell Reverse Lunge** | Ek ve ad tutarlılığı |
| 105 | `dumbbell_split_squat` | Dambıllı split squat | **Dambılla Split Squat** | **Dumbbell Split Squat** | “Dambıllı/Dambılla” tutarsızlığı |
| 106 | `dumbbell_sumo_squat` | Dambıllı sumo squat | **Dambılla Sumo Squat** | **Dumbbell Sumo Squat** | “Dambıllı/Dambılla” tutarsızlığı |
| 107 | `dumbbell_glute_bridge` | Dambıllı köprü | **Dambılla Glute Bridge** | **Dumbbell Glute Bridge** | “Köprü” tek başına belirsiz |
| 108 | `dumbbell_single_leg_rdl` | Dambıllı tek bacak Rumen deadlift | **Dambılla tek bacak Romanian Deadlift** | **Single-Leg Dumbbell RDL** | Özgün ad korunuyor |
| 109 | `dumbbell_lateral_raise` | Yana kaldırış | **Dambılla Lateral Raise** | **Dumbbell Lateral Raise** | “Yana kaldırış” neyin kaldırıldığını söylemiyor |
| 110 | `dumbbell_reverse_fly` | Dambıllı ters açış | **Dambılla Reverse Fly** | **Dumbbell Reverse Fly** | “Ters açış” kelime çevirisi |
| 111 | `dumbbell_biceps_curl` | Biceps curl | **Dambılla Biceps Curl** | **Dumbbell Biceps Curl** | Halter ve bant varyasyonlarından ayrışıyor |
| 112 | `dumbbell_lying_triceps_extension` | Yerde triceps açış | **Yerde Triceps Extension** | **Lying Dumbbell Triceps Extension** | “Triceps açış” kelime çevirisi |
| 113 | `dumbbell_suitcase_carry` | Tek elle taşıma | **Suitcase Carry** | **Dumbbell Suitcase Carry** | Yaygın özgün ad |
| 114 | `dumbbell_thruster` | Dambıllı thruster | **Dambılla Thruster** | **Dumbbell Thruster** | “Dambıllı/Dambılla” tutarsızlığı |
| 115 | `dumbbell_calf_raise` | Dambıllı parmak ucu yükselme | **Dambılla parmak ucuna yükselme** | **Dambılla parmak ucuna yükselme** | Dil bilgisi (yönelme eki eksik) |
| 116 | `barbell_deadlift` | Halter deadlift | **Halterle Deadlift** | **Barbell Deadlift** | Ek tutarlılığı |
| 117 | `barbell_rdl` | Halter Rumen deadlift | **Halterle Romanian Deadlift** | **Barbell Romanian Deadlift** | Özgün ad korunuyor |
| 118 | `barbell_row` | Halter eğilerek çekiş | **Halterle Bent-Over Row** | **Barbell Bent-Over Row** | “Eğilerek çekiş” belirsiz |
| 119 | `barbell_floor_press` | Halter yer presi | **Halterle Floor Press** | **Barbell Floor Press** | Özgün ad korunuyor |
| 120 | `barbell_glute_bridge` | Halterli köprü | **Halterle Glute Bridge** | **Barbell Glute Bridge** | “Köprü” tek başına belirsiz |
| 121 | `barbell_curl` | Halter curl | **Halterle Biceps Curl** | **Barbell Biceps Curl** | Hangi curl olduğu açık olsun |
| 122 | `quad_set` | Dizi gergin tutma (quad set) | **Quad Set** | **İzometrik kuadriseps egzersizi** | Parantez gereksiz; fizyoterapide yaygın ad |
| 123 | `short_arc_quad` | Kısa açılı diz açma | **Havlu üzerinde diz açma** | **Havlu destekli diz ekstansiyonu** | “Kısa açılı” kullanıcı için anlamsız |
| 124 | `seated_knee_extension` | Oturarak diz açma | = | = | Doğru |
| 125 | `straight_leg_raise` | Düz bacak kaldırma | **Tek bacağı düz kaldırma** | = | Çift bacakla yapılandan ayrışıyor |
| 126 | `standing_hip_abduction` | Ayakta yana bacak açma | = | = | Doğru |
| 127 | `side_lying_hip_abduction` | Yan yatarak bacak açma | = | = | Doğru |
| 128 | `supported_partial_squat` | Destekli yarım squat | **Destekli Yarım Squat** | = | Yalnızca yazım |
| 129 | `goblet_box_squat` | Dambılla sandalyeye squat | **Goblet Box Squat** | = | Box Squat ve Goblet Squat ile tutarlı |
| 130 | `supported_dumbbell_row` | Destekli tek kol dambıl row | **Sandalye destekli dambıl Row** | = | Dambılla Row'dan farkı görünüyor |
| 131 | `hammer_curl` | Hammer curl | **Hammer Curl** | **Hammer Curl** | Yalnızca yazım |
| 132 | `concentration_curl` | Konsantrasyon curl | **Concentration Curl** | **Concentration Curl** | “Konsantrasyon” dikkat anlamında okunuyor |
| 133 | `band_biceps_curl` | Bantla biceps curl | **Bantla Biceps Curl** | **Resistance Band Biceps Curl** | Yalnızca yazım |
| 134 | `dumbbell_kickback` | Dambıl kickback | **Triceps Kickback** | **Triceps Kickback** | Çalışan bölge adda görünür |

## 2. Her hareketin durumu

- **Hata:** bilimsel ya da teknik yanlış düzeltildi.
- **Eksik adım:** taraf değiştirme adımı eklendi.
- **Anlatım:** hareket doğruydu; başlangıç, dönüş, his ya da dil netleşti.
- **Metin alanı:** A adımlar, K kısa ipucu, H his, Y sık yapılan hata, N not.
- **Onay:** `reviewed` alanı (değişmedi).

| # | Kimlik | Durum | Değişen alan | Görsel sorunu | Onay |
|---|---|---|---|---|---|
| 1 | `march_in_place` | Anlatım | A | – | Var |
| 2 | `step_jack` | Anlatım | A K | – | Var |
| 3 | `jumping_jack` | Anlatım | A | – | Yok |
| 4 | `high_knees` | Anlatım | A K | Düşük | Yok |
| 5 | `butt_kicks` | Anlatım | A K H Y | Orta | Yok |
| 6 | `standing_knee_drive` | Anlatım | A K | Kritik | Var |
| 7 | `incline_mountain_climber` | Anlatım | A K Y | – | Yok |
| 8 | `mountain_climber` | Anlatım | A K H Y | – | Yok |
| 9 | `skater_step` | Anlatım | A K | – | Var |
| 10 | `skater_jump` | Anlatım | A K | Orta | Yok |
| 11 | `jump_squat` | Anlatım | A K Y | – | Yok |
| 12 | `step_back_burpee` | Anlatım | A K | Düşük | Yok |
| 13 | `burpee` | Anlatım | A K | Düşük | Yok |
| 14 | `plank_jack` | Anlatım | A K | Orta | Yok |
| 15 | `shadow_boxing` | Anlatım | A K Y | – | Var |
| 16 | `fast_feet` | Anlatım | A K H Y | – | Yok |
| 17 | `box_squat` | Anlatım | A K Y | – | Yok |
| 18 | `squat` | Anlatım | A K | – | Yok |
| 19 | `sumo_squat` | Anlatım | A K H Y | Düşük | Var |
| 20 | `tempo_squat` | Anlatım | A K Y | – | Var |
| 21 | `goblet_squat` | Hata | A K Y | – | Yok |
| 22 | `split_squat` | Anlatım | A K | – | Var |
| 23 | `reverse_lunge` | Eksik adım | A K Y | – | Yok |
| 24 | `side_lunge` | Hata | A K H Y | Düşük | Yok |
| 25 | `bulgarian_split_squat` | Eksik adım | A K Y | – | Yok |
| 26 | `glute_bridge` | Anlatım | A K H | Düşük | Yok |
| 27 | `single_leg_glute_bridge` | Eksik adım | A K H Y | – | Yok |
| 28 | `standing_hip_extension` | Eksik adım | A K H | – | Var |
| 29 | `calf_raise` | Anlatım | A K Y | Düşük | Yok |
| 30 | `wall_sit` | Anlatım | A K H Y | – | Var |
| 31 | `dumbbell_rdl` | Anlatım | A K H Y | – | Yok |
| 32 | `wall_push_up` | Anlatım | A K H | – | Var |
| 33 | `incline_push_up` | Anlatım | A K H Y | Düşük | Yok |
| 34 | `knee_push_up` | Anlatım | A K H Y | – | Yok |
| 35 | `push_up` | Anlatım | A K H Y N | – | Var |
| 36 | `decline_push_up` | Anlatım | A K Y | – | Yok |
| 37 | `pike_push_up` | Anlatım | A K H Y | – | Yok |
| 38 | `chair_dip` | Anlatım | A K H Y | – | Yok |
| 39 | `band_row` | Anlatım | A K H Y | – | Yok |
| 40 | `dumbbell_row` | Eksik adım | A K H Y | Orta | Yok |
| 41 | `dumbbell_shoulder_press` | Anlatım | A K H Y | – | Yok |
| 42 | `band_pull_apart` | Anlatım | A K H Y | Düşük | Yok |
| 43 | `superman` | Anlatım | A K Y | – | Yok |
| 44 | `ytw_raise` | Anlatım | A K Y | – | Var |
| 45 | `incline_plank` | Anlatım | A K H Y | – | Yok |
| 46 | `plank` | Anlatım | A K H N | Kritik | Yok |
| 47 | `side_plank` | Eksik adım | A K H Y | Kritik | Yok |
| 48 | `dead_bug` | Hata | A K H Y N | Kritik | Var |
| 49 | `bird_dog` | Anlatım | A K H Y | – | Yok |
| 50 | `bicycle_crunch` | Hata | A K H Y | Düşük | Yok |
| 51 | `leg_raise` | Hata | A K H Y N | – | Yok |
| 52 | `shoulder_tap` | Anlatım | A K H | – | Var |
| 53 | `plank_to_push_up` | Anlatım | A K H Y | – | Yok |
| 54 | `standing_side_crunch` | Anlatım | A K H | Orta | Yok |
| 55 | `pallof_press` | Hata | A K H | – | Yok |
| 56 | `neck_side_bend` | Anlatım | K N | Düşük | Var |
| 57 | `chin_tuck` | Hata | A K H Y N | – | Var |
| 58 | `neck_rotation` | Anlatım | A K H Y | Düşük | Var |
| 59 | `shoulder_roll` | Anlatım | A K | – | Yok |
| 60 | `scapular_retraction` | Anlatım | A K Y | Orta | Yok |
| 61 | `wall_angel` | Anlatım | A K H N | Düşük | Yok |
| 62 | `seated_thoracic_rotation` | Anlatım | A K H | Orta | Yok |
| 63 | `standing_trunk_rotation` | Anlatım | A K | Düşük | Yok |
| 64 | `open_book` | Eksik adım | A K H Y | – | Yok |
| 65 | `cat_cow` | Anlatım | A K H Y N | – | Yok |
| 66 | `seated_cat_cow` | Anlatım | A K H | – | Yok |
| 67 | `thoracic_extension_chair` | Anlatım | A K H Y | – | Yok |
| 68 | `hip_circles` | Anlatım | A K | Orta | Var |
| 69 | `pelvic_tilt` | Anlatım | A K H | Orta | Yok |
| 70 | `standing_pelvic_tilt` | Anlatım | A K H Y | Orta | Yok |
| 71 | `hip_hinge_drill` | Anlatım | A K H Y N | Düşük | Var |
| 72 | `ankle_circles` | Anlatım | A K | Orta | Yok |
| 73 | `arm_circles` | Anlatım | A K | – | Yok |
| 74 | `wrist_mobility` | Anlatım | A K H Y | Düşük | Yok |
| 75 | `doorway_chest_stretch` | Anlatım | A K Y | – | Var |
| 76 | `upper_trap_stretch` | Anlatım | A K H Y | Orta | Var |
| 77 | `hamstring_stretch` | Anlatım | A K H Y | Orta | Yok |
| 78 | `hip_flexor_stretch` | Anlatım | A K H | Düşük | Var |
| 79 | `figure_four_stretch` | Anlatım | A K Y | – | Yok |
| 80 | `childs_pose` | Anlatım | A K H Y | Düşük | Yok |
| 81 | `standing_quad_stretch` | Anlatım | A K Y | Düşük | Var |
| 82 | `calf_stretch` | Anlatım | A K H Y | – | Var |
| 83 | `side_bend_stretch` | Anlatım | A K | – | Var |
| 84 | `seated_forward_fold` | Hata | A K H Y | Düşük | Yok |
| 85 | `single_leg_stand` | Anlatım | A K H N | – | Yok |
| 86 | `tandem_stance` | Anlatım | A K | – | Yok |
| 87 | `heel_toe_walk` | Anlatım | A K | Düşük | Yok |
| 88 | `single_leg_rdl` | Eksik adım | A K H Y | – | Yok |
| 89 | `clock_reach` | Anlatım | A K H Y | – | Yok |
| 90 | `sit_to_stand` | Anlatım | A K H Y N | Düşük | Yok |
| 91 | `seated_march` | Anlatım | A K H Y | – | Yok |
| 92 | `floor_to_stand` | Anlatım | A K H Y | – | Yok |
| 93 | `pick_up_hinge` | Anlatım | A K H Y | Orta | Var |
| 94 | `farmer_carry_march` | Anlatım | A K H | – | Yok |
| 95 | `diaphragmatic_breathing` | Anlatım | A K H Y N | Orta | Yok |
| 96 | `box_breathing` | Anlatım | A K H N | Orta | Yok |
| 97 | `extended_exhale` | Anlatım | A K H Y | Orta | Yok |
| 98 | `towel_pull_apart` | Hata | A K N | Orta | Var |
| 99 | `prone_elbow_row` | Anlatım | K H | Orta | Yok |
| 100 | `seated_towel_row` | Hata | A K H | – | Yok |
| 101 | `wall_plank` | Anlatım | A K H Y N | Kritik | Var |
| 102 | `standing_bird_dog` | Anlatım | A K H | Kritik | Var |
| 103 | `dumbbell_floor_press` | Anlatım | A K | – | Var |
| 104 | `dumbbell_reverse_lunge` | Anlatım | A K H | Düşük | Var |
| 105 | `dumbbell_split_squat` | Anlatım | A K H | – | Var |
| 106 | `dumbbell_sumo_squat` | Anlatım | A K H | – | Var |
| 107 | `dumbbell_glute_bridge` | Anlatım | A K H | – | Var |
| 108 | `dumbbell_single_leg_rdl` | Anlatım | A K H N | – | Var |
| 109 | `dumbbell_lateral_raise` | Anlatım | A K H | – | Var |
| 110 | `dumbbell_reverse_fly` | Hata | A K N | – | Var |
| 111 | `dumbbell_biceps_curl` | Anlatım | A K | – | Var |
| 112 | `dumbbell_lying_triceps_extension` | Anlatım | A K | – | Var |
| 113 | `dumbbell_suitcase_carry` | Anlatım | A K H | – | Var |
| 114 | `dumbbell_thruster` | Anlatım | A K H | Düşük | Var |
| 115 | `dumbbell_calf_raise` | Anlatım | A K H Y | – | Var |
| 116 | `barbell_deadlift` | Anlatım | A K H | – | Var |
| 117 | `barbell_rdl` | Anlatım | A K H | – | Var |
| 118 | `barbell_row` | Anlatım | A K H | – | Var |
| 119 | `barbell_floor_press` | Anlatım | A K N | – | Yok |
| 120 | `barbell_glute_bridge` | Anlatım | A K | – | Var |
| 121 | `barbell_curl` | Anlatım | A K | – | Var |
| 122 | `quad_set` | Anlatım | A K H | – | Yok |
| 123 | `short_arc_quad` | Eksik adım | A K | – | Yok |
| 124 | `seated_knee_extension` | Anlatım | A K | – | Yok |
| 125 | `straight_leg_raise` | Eksik adım | A K H Y | – | Yok |
| 126 | `standing_hip_abduction` | Anlatım | A K | – | Yok |
| 127 | `side_lying_hip_abduction` | Anlatım | A K Y | – | Yok |
| 128 | `supported_partial_squat` | Anlatım | A K H | – | Yok |
| 129 | `goblet_box_squat` | Anlatım | A K H | – | Yok |
| 130 | `supported_dumbbell_row` | Hata | A K H | – | Yok |
| 131 | `hammer_curl` | Anlatım | A K H | – | Yok |
| 132 | `concentration_curl` | Anlatım | A K | – | Yok |
| 133 | `band_biceps_curl` | Anlatım | K | – | Yok |
| 134 | `dumbbell_kickback` | Anlatım | A K | Düşük | Yok |

## 3. Düzeltilen hatalar

| Hareket | Sorun ve düzeltme |
|---|---|
| `side_lunge` | “Dizi ayak ucunun önüne itmek” genel hata sayılıyordu; asıl hata dizin içe kapanması ve topuğun kalkması (S3) |
| `goblet_squat` | Herkes için “dirsekler dizlerin içine inene kadar” derinliği istiyordu; derinlik sırt düz ve topuk yerde kaldığı kadar |
| `leg_raise` | “Alt karın” tek başına çalışmaz; karın kasları ve kalça bükücüler birlikte çalışır (S6) |
| `dead_bug` | “Derin karın kasları” hissedilebilir bir geri bildirim değil; kesinlik kaldırıldı |
| `pallof_press` | “Karında derin çalışma” aynı nedenle düzeltildi; yan karın belirtildi |
| `bicycle_crunch` | Yalnızca yan karın yazıyordu; karnın önü de çalışır |
| `supported_dumbbell_row` | “Kolun arkası” yanlış; çekişte kolun önü (biceps) çalışır |
| `seated_towel_row` | “Kollarının arkası” yanlış; kolun önü çalışır |
| `towel_pull_apart` | “Eklemi yormadan” kanıtsızdı, kaldırıldı |
| `dumbbell_reverse_fly` | “Duruş bozukluğu olanlar için” iddiası kaldırıldı (S7) |
| `quad_set` | Bu bir hata değil, anlatım tercihidir. Quad Set başlangıç pozisyonuna göre farklı biçimlerde doğru yapılabilir: sırtüstü ya da dizin altında destekle “dizini aşağı bastır” da geçerli bir komuttur. Uygulamadaki sandalyede, topuk yerde başlangıç için “uyluğunu sık, dizini düzleştir” daha kolay anlaşılır |
| `chin_tuck` | Çalışma ensede yazıyordu; ensede gerilme, boynun önünde çalışma olur |
| `seated_forward_fold` | Dizler bükükken uyluk arkası belirgin gerilmez; sırt ve kalça yazıldı |

Taraf değiştirme adımı eklenenler: `reverse_lunge`, `bulgarian_split_squat`, `single_leg_glute_bridge`, `standing_hip_extension`, `side_plank`, `dumbbell_row`, `single_leg_rdl`, `open_book`, `short_arc_quad`, `straight_leg_raise`.

### Önce ve sonra

- **`supported_dumbbell_row`**
  - Önce: Sırtında ve kolunun arkasında çalışma.
  - Sonra: Sırtında ve kolunun önünde çalışma.
- **`leg_raise`**
  - Önce: Alt karında çalışma.
  - Sonra: Karnında ve kalçanın önünde çalışma.
- **`side_lunge`**
  - Önce: Dizi ayak ucunun önüne itmek
  - Sonra: Dizin içe kapanması / Topuğun yerden kalkması
- **`quad_set`**
  - Önce: Sandalyede otur, bir bacağını öne uzat, topuk yerde. / Uyluğunun önünü sık, dizini aşağı doğru it ve 5 saniye tut. / Gevşe ve tekrarla; sonra diğer bacak.
  - Sonra: Sandalyede otur; bir bacağını öne uzat, topuğun yerde. / Uyluğunun önünü sıkıp dizini düzleştir ve 5 saniye tut. / Gevşe ve tekrarla; tekrarların yarısında diğer bacağa geç.
- **`goblet_squat`**
  - Önce: Dambılı göğsünün önünde iki elle tut. / Dirseklerin dizlerinin içine doğru inene kadar squat yap. / Göğsünü dik tutarak kalk.
  - Sonra: Dambılı iki elinle göğsünün önünde dik tut; ayakların kalça ile omuz genişliği arasında. / Kalçanı geriye ve aşağı gönder; sırtın düz, topukların yerde kaldığı sürece in. / Göğsün açık, ayaklarınla yeri iterek kalk.
- **`chin_tuck`**
  - Önce: Ensede ve boynun arkasında hafif çalışma.
  - Sonra: Boynunun arkasında hafif gerilme, önünde hafif çalışma.
- **`dumbbell_reverse_fly`**
  - Önce: Duruş bozukluğu olanlar için öne kapanan omuzlara karşı iyi bir denge hareketi.
  - Sonra: Sırtının üst kısmını ve omuzlarının arkasını çalıştırır; hafif ağırlık yeterlidir.
- **`towel_pull_apart`**
  - Önce: Çekme kalıbı için ekipmansız başlangıç; izometrik kasılma eklemi yormadan kürek kemiği kaslarını çalıştırır.
  - Sonra: Ekipmansız bir başlangıç hareketi: havlu uzamaz, kasların sabit bir çekişe karşı çalışır.
- **`dead_bug`**
  - Önce: Derin karın kaslarında çalışma.
  - Sonra: Karnında kontrollü çalışma.
- **`single_leg_glute_bridge`**
  - Önce: Köprü pozisyonunda bir bacağını uzat. / Yerdeki topuktan iterek kalçanı kaldır. / Kalçan düz kalsın, yavaşça in.
  - Sonra: Sırtüstü uzan, dizlerin bükük; bir bacağını düz uzat. / Yerdeki ayağınla iterek kalçanı kaldır, iki yanı aynı hizada tut. / Yavaşça in; set bitince taraf değiştir.
- **`plank`**
  - Önce: Önkolların yerde, dirsekler omuz altında. / Bacaklarını uzat, vücudun düz olsun. / Nefes alarak bekle.
  - Sonra: Önkollarını yere koy, dirseklerin omuzlarının altında olsun. / Bacaklarını geriye uzat, dizlerini yerden kaldır; vücudun başından topuğuna düz bir çizgi olsun. / Karnını ve kalçanı sık, normal nefes alarak bekle.
- **`dumbbell_single_leg_rdl`**
  - Önce: Dambılı duran bacağının karşı elinde tut, diz hafif bükülü. / Kalçadan menteşelen; serbest bacak geriye uzansın, dambıl aşağı insin. / Kalçanı öne iterek dikleş; set bitince taraf değiştir.
  - Sonra: Bir ayağının üzerinde dur, dizin hafif bükük; dambılı karşı elinde tut. / Kalçandan öne eğil; serbest bacağın geriye uzanırken dambılı duran bacağına yakın indir. / Kalçanı öne getirerek doğrul; set bitince taraf değiştir.

Genel düzeltmeler: “arka bacak” ve “iç bacak” yerine “uyluğunun arkası” ve “iç uyluğun”; “topuklarından it” yerine “ayaklarınla yeri it”; sandalyeye yük binen hareketlerde “sağlam bir sandalyeyi duvara daya”; “yanma” yerine “çalışma”; “menteşelen” yerine “kalçandan öne eğil”.

## 4. Hareket ilişkileri

### Aynı hareket grupları (12)

Bu gruplar ağrı bildiriminden sonra aynı hareketin başka adla geri gelmesini önler. Değiştirilmedi.

| Grup | Değerlendirme | Karar |
|---|---|---|
| squat, tempo_squat, goblet_squat | Aynı kalıp; tempo ve ağırlık farklı | Uygun |
| box_squat, sit_to_stand, goblet_box_squat | Aynı kalıp. `sit_to_stand` tam oturarak yapılır; bazı kişilere daha zor gelir | Uygun; “daha zor” sırası E12 |
| sumo_squat, dumbbell_sumo_squat | Yalnızca ağırlık farklı | Uygun |
| split_squat, dumbbell_split_squat | Yalnızca ağırlık farklı. `bulgarian_split_squat` çok yakın ama grupta yok | Eklenmesi değerlendirilmeli |
| reverse_lunge, dumbbell_reverse_lunge | Yalnızca ağırlık farklı. Diz yükü `split_squat` ile benzer | Uygun |
| glute_bridge, dumbbell_, barbell_glute_bridge | Yalnızca ağırlık farklı. `single_leg_glute_bridge` dışarıda | Tek bacaklı sürümün eklenmesi değerlendirilmeli |
| calf_raise, dumbbell_calf_raise | Yalnızca ağırlık farklı | Uygun |
| hip_hinge_drill, dumbbell_rdl, barbell_rdl | Aynı kalıp, yük çok farklı. `barbell_deadlift` ve `pick_up_hinge` dışarıda | Bel ağrısında ikisi de eklenmeli mi, klinik karar |
| single_leg_rdl, dumbbell_single_leg_rdl | Yalnızca ağırlık farklı | Uygun |
| dumbbell_row, supported_dumbbell_row | Neredeyse aynı hareket | Uygun; E10 |
| dumbbell_floor_press, barbell_floor_press | Alet farklı | Uygun |
| dumbbell_biceps_curl, barbell_curl, band_biceps_curl | Alet farklı. `hammer_curl` ve `concentration_curl` dışarıda | Dirsek ağrısı için eklenmesi değerlendirilmeli |

### Kolay ve zor sıralaması

| İlişki bugün | Sorun | Öneri |
|---|---|---|
| dumbbell_shoulder_press → kolayı wall_angel | Biri kuvvet, biri hareketlilik | pike_push_up değil; hafif dambıl ya da ilişki yok |
| chair_dip → kolayı wall_push_up | Farklı hareket | dumbbell_kickback ya da ilişki yok |
| side_plank → kolayı incline_plank | Yan gövde yerine ön gövde | standing_side_crunch ya da ilişki yok |
| pallof_press → kolayı dead_bug | Dönmeye direnç yerine bel kontrolü | İlişki yok |
| single_leg_stand → zoru single_leg_rdl | Büyük sıçrama | Arada clock_reach |
| standing_hip_extension → zoru glute_bridge | Biri tek, biri çift bacak; ayakta olandan yere iner | Kabul edilebilir; “yere inmeden” seçenler için gözden geçir |
| leg_raise → kolayı dead_bug | Makul | Kalsın |
| sit_to_stand → zoru box_squat | Çoğu kişide box_squat daha kolay | Sıra ters çevrilsin |
| chin_tuck → zoru wall_angel | Farklı bölge | İlişki yok |
| barbell_rdl → zoru barbell_deadlift | E5 | E5 |

## 5. Programlar

### Hazır programlar (24)

İçerik, sıra, süre ve kurallar değişmedi. 7 programda yalnızca dil düzeltildi (`UX_WRITING_AUDIT_FINAL.md`). “Not” içerik önerisidir, uygulanmadı.

| Program | Değerlendirme | Not |
|---|---|---|
| active_start | Uygun, düşük etkili | – |
| tempo_up | Uygun | Seviye 2 için zıplaması çok (jumping_jack, high_knees, skater_jump, jump_squat); ilk hafta zıplamasız seçenek |
| quiet_cardio | Uygun, zıplamasız | Haftada 4 kez aynı seans; ikinci seans çeşitlilik katar |
| strength_start | Çekme zayıf | Çekme yalnızca scapular_retraction; açıklama “çekme öğretir” diyor. prone_elbow_row ya da towel_pull_apart eklenebilir |
| bodyweight_strength | Çekme yok | Üç seansın hepsinde push_up var, çekme yok. prone_elbow_row önerilir |
| dumbbell_strength | Dengeli | – |
| barbell_basics | Baş üstü itme yok | Seviye 3 için kabul edilebilir; dambıl varsa omuz pres seçeneği |
| lower_body | Kalça eğilme hareketi yok | hip_hinge_drill ya da single_leg_rdl |
| upper_posture | Uygun | Bant gerekiyor; açıklamada yazmıyor |
| upright_easy | Uygun | İkinci seansta bant var; açıklamada yazmıyor |
| back_scapula | Uygun | Bant gerekiyor, yazmıyor; superman için E9 |
| core_pelvis | Uygun | – |
| flexible_mobile | Isınma yok | 1 dakika march_in_place eklenebilir; esneme için zorunlu değil |
| hip_opener | Uygun | – |
| evening_unwind | Uygun | – |
| conditioning_base | Uygun | – |
| conditioning_two | Uygun | Başlangıçta zıplamalı high_knees; ısınma ardından geldiği için kabul edilebilir |
| balance_daily | Uygun; denge hareketleri duvar yanında | – |
| steady_steps | Uygun | side_plank denge programında yabancı duruyor |
| morning_opener | Uygun | – |
| desk_break | Uygun | – |
| neck_shoulder_break | Uygun | – |
| low_back_hips_break | Uygun | – |
| breath_break | Uygun | – |

İçerik notu olan program: **11** (tempo_up, quiet_cardio, strength_start, bodyweight_strength, barbell_basics, lower_body, upper_posture, upright_easy, back_scapula, flexible_mobile, steady_steps). Bunların en önemli ikisi `strength_start` ve `bodyweight_strength`: çekme hareketi eksik.

**Haftalık artış.** Programlar 4 haftada %25'e, 6 haftada %35'e kadar uzuyor. Kademeli artış ilkesiyle uyumlu; kişinin zorlanma bildirimiyle birlikte kullanılmalı.

### Kişisel plan örnekleri

Motorun kayıtlı çıktıları okundu (`test/review/golden/v2`). Motor değişmedi.

| Örnek | Kişi | Değerlendirme |
|---|---|---|
| P01 | Yeni başlayan, ekipmansız, 20 dk × 3 | Her seansta bacak, itme, kalça, çekme ve gövde var; 2 set, 1. seviye. Uygun. Çekme yalnızca `towel_pull_apart`: kuvvet için sınırlı ama ekipmansız seçenek az |
| P11 | Ara vermiş, dambıl, bel hassas, 20 dk × 3 | Bel tercihi nedeniyle Romanian Deadlift ve eğilerek Row yok; köprü ve yüzüstü çekiş var. Uygun. Dambıl olduğu hâlde ağırlıklı çekiş gelmiyor |
| P20 | Ara vermiş, halter, 45 dk × 2 | 4 haftada halter yalnızca `barbell_rdl` ile geliyor. Temkinli ve güvenli; kas hedefi için yavaş |
| P02 | Deneyimli, dambıl, 45 dk × 4 | Üst ve alt vücut ayrımı, kas başına haftada iki gün, 75 sn dinlenme. Genel önerilerle uyumlu (S1, S2) |

## 6. Doz, tempo ve dinlenme

Sayılar değişmedi. Genel aralık: kuvvet hareketlerinde 8–15 tekrar, 2–5 set, 30–75 sn dinlenme; esnemede 20–45 sn. Yetişkin sağlığı ve kas gelişimi için genel önerilerle çelişen bir değer görülmedi. Belirsiz olanlar E3 ve E4. Ağır halterde 60–75 sn dinlenme güç hedefi için kısadır; genel kas hedefi için kabul edilebilir.

## 7. Kaynaklar

**Önemli sınır:** Kaynakların özetleri ve arama kayıtları okundu, tam metinleri okunmadı. Ders kitapları (ACSM, NSCA) doğrudan incelenmedi. ACE sayfaları yalnızca arama sonucu özetinden görüldü.

| # | Konu | Kaynak |
|---|---|---|
| S1 | Direnç antrenmanı önerileri, sıklık | ACSM derlemesi, PMID 41843416 |
| S2 | Haftalık hacim ve sıklık | Pelland ve ark., PMID 41343037 |
| S3 | Squat'ta dizin öne gitmesi: kısıtlamak diz yükünü azaltır, kalça ve bel yükünü artırır | Fry 2003 (PMID 14636100); Hartmann 2013 (23821469); Escamilla 2001 (11404665) |
| S4 | Dips'te omuz açısı | McKenzie 2022, PMC9603242 |
| S5 | Bele binen yük: yüzüstü uzatma yüksek, bird dog düşük | Callaghan 1998 (PMID 9442191); Kavcic 2005 (15480148); McGill 2009 (19528856) |
| S6 | Alt ve üst karın ayrımı | EMG çalışmaları: PMID 27317910, 12930172; PMC1317695 |
| S7 | Esneme ve duruş: esnemenin tek başına duruşu düzelttiği gösterilmiyor | Warneke 2025 (PMID 40513717); PMID 30107937; PMC10832142 |
| S8 | Kalça kası etkinliği | Distefano 2009, PMID 19574661 |
| S9 | Yavaş nefes: rahatlamaya yardımcı olabilir, uzun verişin ek üstünlüğü kesin değil | Laborde 2022 (PMID 35623448); Meehan ve Shaffer 2024 (38507210); Fincham 2023 (36624160) |
| S10 | Tutuşlu hareketlerde ve ağırlıkta nefes | Edwards 2023 (PMID 37491419); Hackett (23222073) |
| S11 | Sandalyeden kalkma ve denge | PMID 37639862; Sherrington 2019 (30703272) |
