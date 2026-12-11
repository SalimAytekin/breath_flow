# Hareket görselleri denetimi

Tarih: 2026-12-11. 134 hareketin bütün pozları tek tek açılıp incelendi.

**Uygulamanın kuralı** (`EvenlyAssets.exerciseFrames`): Bir hareketin pozları `<id>.webp`, `<id>_b.webp`, `<id>_c.webp`, `<id>_d.webp` sırasıyla döngüde oynatılır.
- Sıra bozulursa sonraki pozlar alınmaz. Örneğin `_b` yoksa `_c` hiç gösterilmez.
- Hiç poz yoksa yer tutucu çizim gösterilir.

## 1. iPhone'da görsellerin eksik görünmesinin asıl nedeni

Görseller bu Windows bilgisayarda var, ama **107 tanesi git'e hiç eklenmemiş**. Mac, kodu GitHub'dan çektiği için bu dosyalar orada yok ve iPhone'a kurulan uygulamada da yok.

- **32 hareketin git'te hiç görseli yok.** Bunlar iPhone'da yer tutucuyla görünüyor: dambıl ve halter hareketleri, rehabilitasyon hareketleri (`quad_set`, `straight_leg_raise`, `hammer_curl`…), `dumbbell_suitcase_carry`, `dumbbell_thruster`.
- **40 hareketin git'te yalnızca ilk pozu var.** iPhone'da hareketsiz tek resim görünüyor; ikinci ve üçüncü pozlar eksik.
- Ayrıca 5 kart görseli (`assets/evenly/cards/need_*.webp`) git'te yok.

**Çözüm:** Bu dosyalar git'e eklenip gönderilmeli. Daha önce "takip edilmeyen görselleri commit etme" demiştin; bu yüzden eklemedim ve senin onayını bekliyorum. Alternatif olarak dosyaları Mac'e elle kopyalayabilirsin.

## 2. Hareketi göstermek için yetersiz ya da hatalı pozlar

Aşağıdaki tabloda ❌ işaretli 37 hareket, görseller git'e eklense bile hareketi doğru göstermiyor:
- **Sıra hatası:** burpee, step-back burpee, floor-to-stand, plank-to-push-up.
- **Kolaj:** YTW, clock reach. Üç poz tek karede birleştirilmiş.
- **Tek taraf:** Yalnızca bir yön gösteriliyor (boyun yana eğme, rotasyonlar, side lunge).
- **İki poz aynı:** Örneğin chin tuck, shoulder tap, shadow boxing, tandem stance.
- **Yanlış açı:** Hareket o açıdan görünmüyor (chin tuck, kapı esnemesi, kürek kemiği).
- **Daire:** Dairesel hareket 2 pozla anlatılamıyor (ayak bileği, kalça, kol, bilek).

**Sıra hatalarının bir kısmı yeni görsel gerektirmiyor.** Floor-to-stand dosyalarının adını değiştirmek yeterli. Burpee'de var olan çömelme pozunun kopyası `_d` olarak kullanılabilir.

## 3. Hareket hareket tam liste

- ✅ Pozlar yeterli ve git'te.
- ⚠️ Pozlar bu bilgisayarda yeterli ama git'te eksik; iPhone'da eksik görünür.
- ❌ Pozlar hareketi göstermiyor; yeni ya da düzeltilmiş poz gerekiyor.

Durum sayıları: ✅ 44 · ⚠️ 53 · ❌ 37.

| | Hareket | ID | Bu bilgisayarda | Git'te (Mac/iPhone) | Gereken poz | Sorun | Yapılacak |
|---|---|---|---|---|---|---|---|
| ⚠️ | Yerinde yürüyüş | `march_in_place` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Adımlı jack | `step_jack` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Jumping jack | `jumping_jack` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Yüksek diz | `high_knees` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Topuk vuruşu | `butt_kicks` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Ayakta diz çekme | `standing_knee_drive` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Sandalyede dağcı | `incline_mountain_climber` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Dağcı | `mountain_climber` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Patenci adımı | `skater_step` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Patenci sıçrayışı | `skater_jump` | a, _b | a | 2 | Yeterli |  |
| ✅ | Sıçramalı squat | `jump_squat` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Adımlı burpee | `step_back_burpee` | a, _b, _c | a, _b | 4 | Sıra yanlış: plank → ayakta → çömelme. Döngüde plank'tan doğrudan ayağa geçiyor. | Sırayı ayakta → çömelme (eller yerde) → geri adım plank → çömelme yap; _d = ikinci çömelme (öne adım). |
| ❌ | Burpee | `burpee` | a, _b, _c | a, _b | 4 | Sıra yanlış: plank → zıplama → çömelme. Plank'tan doğrudan zıplamaya geçiyor. | Sırayı zıplama → çömelme → plank → çömelme (_d) yap. |
| ⚠️ | Plank jack | `plank_jack` | a, _b | a | 2 | Yeterli |  |
| ❌ | Gölge boks | `shadow_boxing` | a, _b | a | 2 | İki pozda da aynı kol yumruk atıyor; fark görünmüyor. | _b: DİĞER kol yumrukta, ilk kol gardda. |
| ⚠️ | Hızlı ayaklar | `fast_feet` | a, _b | a | 2 | Yeterli |  |
| ✅ | Sandalyeye dokunarak squat | `box_squat` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Squat | `squat` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Sumo squat | `sumo_squat` | a, _b | a, _b | 2 | _b farklı açıdan (yan/çapraz) çekilmiş, ilk poz önden; geçişte kamera zıplıyor. | _b: aynı önden açı, geniş duruşta ayakta. |
| ✅ | Tempolu squat | `tempo_squat` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Dambılla goblet squat | `goblet_squat` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Sabit lunge | `split_squat` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Geri lunge | `reverse_lunge` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Yan lunge | `side_lunge` | a, _b | a, _b | 3 | Yalnızca bir tarafa hamle. | _c: DİĞER tarafa hamle (taraf değiştirerek yapılıyorsa). |
| ✅ | Bulgar squat | `bulgarian_split_squat` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Kalça köprüsü | `glute_bridge` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Tek bacak köprü | `single_leg_glute_bridge` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Ayakta kalça açma | `standing_hip_extension` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Topuk kaldırma | `calf_raise` | a, _b | a, _b | 2 | Yeterli |  |
| ⚠️ | Duvarda oturma | `wall_sit` | a, _b | a | 2 | Yeterli |  |
| ✅ | Dambılla Rumen deadlift | `dumbbell_rdl` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Duvar şınavı | `wall_push_up` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Sandalyede şınav | `incline_push_up` | a, _b | a, _b | 2 | İki pozda farklı sandalye ve farklı kamera yüksekliği. | _b: aynı sandalye ve açıyla kollar düz başlangıç. |
| ✅ | Dizler yerde şınav | `knee_push_up` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Şınav | `push_up` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Ayaklar yüksekte şınav | `decline_push_up` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Pike şınav | `pike_push_up` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Sandalyede dips | `chair_dip` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Bantla çekiş | `band_row` | a, _b | a, _b | 2 | İki poz farklı gövde açısında: biri dik çekiş, biri öne eğik bırakma. Hangi teknik olduğu belirsiz. | İki poz aynı gövde açısında olmalı (dik ya da eğik, içerikteki talimata göre). |
| ✅ | Dambılla çekiş | `dumbbell_row` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Dambılla omuz pres | `dumbbell_shoulder_press` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Bant açma | `band_pull_apart` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Süperman | `superman` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Y-T-W kaldırma | `ytw_raise` | a, _b | a, _b | 4 | İlk görsel üç pozun kolajı (Y, T, W tek karede). Animasyonda kolaj ile tek poz arasında geçiş yapıyor. | 4 ayrı poz: a = kollar aşağı (başlangıç), _b = Y, _c = T, _d = W. |
| ⚠️ | Sandalyede plank | `incline_plank` | a, _b | a | 2 | Yeterli |  |
| ❌ | Plank | `plank` | a, _b | a | 2 | İlk poz yüksek (düz kol) plank, _b dizler yerde dirsek planka hazırlık. Talimat dirsek plank ise ilk poz yanlış. | İlk poz içerikteki plank tipine (dirsek/düz kol) uymalı. |
| ⚠️ | Yan plank | `side_plank` | a, _b | a | 2 | Yeterli |  |
| ✅ | Ölü böcek | `dead_bug` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Kuş-köpek | `bird_dog` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Bisiklet mekik | `bicycle_crunch` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Bacak kaldırma | `leg_raise` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Omuz dokunuşu | `shoulder_tap` | a, _b | a, _b | 2 | İki poz neredeyse aynı: aynı el aynı omza dokunuyor. | _b: DİĞER el karşı omza dokunuyor. |
| ❌ | Plank'tan şınav pozisyonu | `plank_to_push_up` | a, _b, _c | a, _b | 4 | Sıra: tek dirsek geçiş → yüksek plank → dirsek plank; dönüşte geçiş pozu yok. | a = dirsek plank, _b = bir el yukarıda geçiş, _c = yüksek plank, _d = bir dirsek aşağı geçiş. |
| ✅ | Ayakta yan karın | `standing_side_crunch` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Bantla Pallof press | `pallof_press` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Boyun yana eğme | `neck_side_bend` | a, _b | a, _b | 3 | Yalnızca bir tarafa eğilme + nötr var; diğer taraf yok. | _c: DİĞER tarafa yana eğilme (kulak omza). |
| ❌ | Çene içe çekme | `chin_tuck` | a, _b | a, _b | 2 | Önden çekilmiş; çene içeri hareketi önden görünmüyor, iki poz aynı gibi. | Yandan çekilmiş 2 poz: baş öne / çene içeri (çift çene). |
| ❌ | Boyun döndürme | `neck_rotation` | a, _b | a, _b | 3 | İki poz neredeyse aynı (baş önde); dönme görünmüyor. | a = sağa dönük baş, _b = önde, _c = sola dönük. |
| ❌ | Omuz çevirme | `shoulder_roll` | a, _b, _c | a | 3 | Önden, farklar çok küçük; omuzların yukarı/geri hareketi seçilmiyor. | Yandan (ya da 3/4 açı) 3 poz: yukarı, geri-aşağı, nötr. |
| ❌ | Kürek kemiği sıkıştırma | `scapular_retraction` | a, _b | a, _b | 2 | Önden çekilmiş; kürek kemiği hareketi görünmüyor. | Arkadan ya da yandan: nötr / kürek kemikleri sıkışık. |
| ✅ | Duvar meleği | `wall_angel` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Oturarak gövde döndürme | `seated_thoracic_rotation` | a, _b | a, _b | 3 | Yalnızca bir tarafa dönüş. | _c: DİĞER tarafa dönüş. |
| ❌ | Ayakta gövde döndürme | `standing_trunk_rotation` | a, _b | a, _b | 3 | Yalnızca bir tarafa dönüş. | _c: DİĞER tarafa dönüş. |
| ✅ | Açılan kitap | `open_book` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Kedi-deve | `cat_cow` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Oturarak kedi-deve | `seated_cat_cow` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Sandalyede sırt açma | `thoracic_extension_chair` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Kalça çevirme | `hip_circles` | a, _b | a, _b | 4 | Daire iki pozla anlaşılmıyor (öne ve yana diz). | Daire için 4 poz: öne, yana, arkaya açılma, dönüş. |
| ❌ | Pelvik tilt | `pelvic_tilt` | a, _b | a, _b | 2 | İki poz neredeyse aynı; bel düzleşmesi görünmüyor. | Yakın plan, bel altındaki boşluk belirgin: çukur / düz. |
| ❌ | Duvarda pelvik tilt | `standing_pelvic_tilt` | a, _b | a, _b | 2 | Bir poz duvara dayalı, diğeri duvarsız; düzen tutarsız. | İki poz aynı düzende (duvara sırt) ve yandan. |
| ✅ | Kalça menteşesi | `hip_hinge_drill` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Ayak bileği çevirme | `ankle_circles` | a, _b | a | 4 | Daire iki pozla anlaşılmıyor; ayak küçük. | Ayak yakın plan, 4 poz: yukarı, dışa, aşağı, içe. |
| ❌ | Kol çevirme | `arm_circles` | a, _b | a | 3 | Hareket çizgileri bir pozda var, diğerinde yok; daire yönü belirsiz. | Aynı stilde 3 poz: daire üstü, önü, altı (ya da hareket okları). |
| ❌ | Bilek açma | `wrist_mobility` | a, _b | a | 3 | Bilek boydan çekimde çok küçük; hareket seçilmiyor. | Yakın plan el-bilek: nötr, yukarı, aşağı. |
| ❌ | Kapıda göğüs esnetme | `doorway_chest_stretch` | a, _b | a | 2 | Önden çekilmiş; öne adım ve göğüs açılması görünmüyor, iki poz aynı. | Yandan: kapı hizasında / bir adım önde göğüs açık. |
| ⚠️ | Boyun-omuz esnetme | `upper_trap_stretch` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Arka bacak esnetme | `hamstring_stretch` | a, _b | a | 2 | Yeterli |  |
| ❌ | Kalça önü esnetme | `hip_flexor_stretch` | a, _b | a | 2 | İki poz neredeyse aynı; kalçanın öne itilmesi görünmüyor. | Yandan, belirgin fark: dik / kalça öne itilmiş. |
| ❌ | Oturarak dört figürü | `figure_four_stretch` | a, _b | a | 2 | Öne eğilme farkı küçük. | Yandan çekim daha anlaşılır olur (öneri). |
| ⚠️ | Çocuk pozu | `childs_pose` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Ayakta ön bacak esnetme | `standing_quad_stretch` | a, _b | a | 2 | Yeterli |  |
| ❌ | Baldır esnetme | `calf_stretch` | a, _b | a | 2 | İki poz neredeyse aynı. | Belirgin fark: dik / duvara doğru eğilmiş, arka topuk yerde. |
| ⚠️ | Yana uzanma | `side_bend_stretch` | a, _b | a | 2 | Yeterli |  |
| ⚠️ | Oturarak öne eğilme | `seated_forward_fold` | a, _b | a | 2 | Yeterli |  |
| ❌ | Tek ayak denge (destekli) | `single_leg_stand` | a, _b | a | 2 | İki pozda da tek ayak havada; başlangıç pozu yok. | _b: iki ayak yerde, el duvarda. |
| ❌ | Tandem duruş | `tandem_stance` | a, _b | a | 2 | İki poz aynı. | _b: ayaklar yan yana başlangıç; ilk poz ayaklar tek çizgide, yakın planda görünür. |
| ❌ | Topuk-burun yürüyüşü | `heel_toe_walk` | a, _b | a, _b | 2 | İki poz neredeyse aynı; topuk-parmak yürüyüşü seçilmiyor. | Yandan ya da ayak yakın planı: adım atılırken topuk öndeki ayağın parmağına değiyor. |
| ✅ | Tek bacak menteşe | `single_leg_rdl` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Saat uzanışı | `clock_reach` | a, _b | a, _b | 4 | İlk görsel üç pozun kolajı. | 4 ayrı poz: başlangıç, öne uzanma, yana uzanma, arkaya uzanma. |
| ✅ | Sandalyeden kalkma | `sit_to_stand` | a, _b | a, _b | 2 | Yeterli |  |
| ⚠️ | Oturarak yürüyüş | `seated_march` | a, _b | a | 2 | Yeterli |  |
| ❌ | Yerden kalkma | `floor_to_stand` | a, _b, _c, _d | a, _b | 4 | Sıra yanlış: yarım diz → ayakta → dik diz → oturma; döngü ters sırada. | Dosya adlarını sırala: a = yerde oturma, _b = dik diz, _c = yarım diz, _d = ayakta. |
| ✅ | Yerden nesne alma | `pick_up_hinge` | a, _b | a, _b | 2 | Yeterli |  |
| ⚠️ | Dambılla yerinde taşıma | `farmer_carry_march` | a, _b | a | 2 | Yeterli |  |
| ✅ | Diyafram nefesi | `diaphragmatic_breathing` | a | a | 1 | Yeterli |  |
| ✅ | Kutu nefes | `box_breathing` | a | a | 1 | Yeterli |  |
| ✅ | Uzun nefes verme | `extended_exhale` | a | a | 1 | Yeterli |  |
| ❌ | Havlu açma (izometrik) | `towel_pull_apart` | a, _b | a, _b | 2 | Fark küçük. | Önden: havlu gergin, kollar açık. |
| ✅ | Yüzüstü dirsek kürek | `prone_elbow_row` | a, _b | a, _b | 2 | Yeterli |  |
| ✅ | Havlulu oturarak kürek | `seated_towel_row` | a, _b | a, _b | 2 | Yeterli |  |
| ❌ | Duvarda plank | `wall_plank` | a, _b | a | 2 | İki poz neredeyse aynı. | _b: belirgin fark (duvardan bir adım geride, gövde öne eğik plank). |
| ✅ | Ayakta kuş-köpek | `standing_bird_dog` | a, _b | a, _b | 2 | Yeterli |  |
| ⚠️ | Dambıl yer presi | `dumbbell_floor_press` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı geri lunge | `dumbbell_reverse_lunge` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı split squat | `dumbbell_split_squat` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı sumo squat | `dumbbell_sumo_squat` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı köprü | `dumbbell_glute_bridge` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı tek bacak Rumen deadlift | `dumbbell_single_leg_rdl` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Yana kaldırış | `dumbbell_lateral_raise` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı ters açış | `dumbbell_reverse_fly` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Biceps curl | `dumbbell_biceps_curl` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Yerde triceps açış | `dumbbell_lying_triceps_extension` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Tek elle taşıma | `dumbbell_suitcase_carry` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıllı thruster | `dumbbell_thruster` | a, _b, _c | **yok** | 3 | Yeterli |  |
| ❌ | Dambıllı parmak ucu yükselme | `dumbbell_calf_raise` | a, _b | **yok** | 2 | Topuk kalkışı çok küçük, iki poz zor ayrılıyor. | _b: topuklar belirgin yukarıda. |
| ⚠️ | Halter deadlift | `barbell_deadlift` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Halter Rumen deadlift | `barbell_rdl` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Halter eğilerek çekiş | `barbell_row` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Halter yer presi | `barbell_floor_press` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Halterli köprü | `barbell_glute_bridge` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Halter curl | `barbell_curl` | a, _b | **yok** | 2 | Yeterli |  |
| ❌ | Dizi gergin tutma (quad set) | `quad_set` | a, _b | **yok** | 2 | İki poz aynı; izometrik kasılma görselde görünmüyor. | Diz yakın planı + kasılmayı gösteren işaret (ok/vurgu) ya da diz arkasında havlu ezilmesi. |
| ⚠️ | Kısa açılı diz açma | `short_arc_quad` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Oturarak diz açma | `seated_knee_extension` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Düz bacak kaldırma | `straight_leg_raise` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Ayakta yana bacak açma | `standing_hip_abduction` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Yan yatarak bacak açma | `side_lying_hip_abduction` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Destekli yarım squat | `supported_partial_squat` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambılla sandalyeye squat | `goblet_box_squat` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Destekli tek kol dambıl row | `supported_dumbbell_row` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Hammer curl | `hammer_curl` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Konsantrasyon curl | `concentration_curl` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Bantla biceps curl | `band_biceps_curl` | a, _b | **yok** | 2 | Yeterli |  |
| ⚠️ | Dambıl kickback | `dumbbell_kickback` | a, _b | **yok** | 2 | Yeterli |  |
