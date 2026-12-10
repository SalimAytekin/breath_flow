# Evenly — Kişiselleştirilmiş Egzersiz Sistemi ve Yolculuk Denetimi

Tarih: 2026-12-10 · Dal: `feat/journey` (son commit `ed93cf4`) · Kapsam: Body yolculuğu, seans üretimi, adaptasyon, AI koç bağlantısı.
Görsel tasarım, renk ve estetik bu incelemenin dışındadır.

## 0. Yöntem ve kanıt düzeyi

| Kanıt türü | Ne yapıldı | Nerede |
|---|---|---|
| **Gerçek test** | Uygulamanın kendi üretim fonksiyonları (`JourneyPlanner.create`, `JourneySessionBuilder.build`, `SessionBuilder.conflicts`, `BodyProgress.applyEffort`, `CoachMessages.comebackStep`) 23 profil ve 17 tek-değişken karşılaştırmasıyla çalıştırıldı. | [test/review/journey_audit_test.dart](../../test/review/journey_audit_test.dart) → ham çıktı [evenly_exercise_journey_audit_raw.txt](evenly_exercise_journey_audit_raw.txt) |
| **Kod okuması** | Onboarding, profil, içerik modeli, seans kurucu, yolculuk, kontrol testleri, seans oynatıcı, koç geçmişi. | Dosya/fonksiyon adları her bulguda |
| **Kod çıkarımı (test edilmedi)** | Kodu okuyarak varılan, ayrıca çalıştırılmayan sonuçlar. `[ÇIKARIM]` ile işaretli. | — |
| **Simülasyon** | Kullanıcı düşünceleri **gerçek kullanıcı araştırması değildir**; profil + üretilen program üzerinden yazılmış senaryolardır. `[SİMÜLASYON]` ile işaretli. | §B, §6 |
| **Rakip bilgisi** | Web aramasıyla; çoğu şirketin kendi blog/mağaza sayfası. Bağımsız doğrulanmadı. | §7 |

**Çalıştırılamayanlar / doğrulanamayanlar**
- Emülatör ve cihaz kullanılmadı (talimat gereği). Arayüz akışı, seans oynatıcıdaki gerçek davranış ve kamera koçu cihazda gözlenmedi.
- Kamera koçunun doğruluğu ölçülmedi; 118 hareket `beta`, hiçbiri `validated` değil.
- Pliability, Nike Training Club ve Apple Fitness+ için güncel, güvenilir kaynak bulunamadı; bunlar hakkındaki ifadeler genel bilgi düzeyindedir ve öyle işaretlenmiştir.
- Klinik eşikler (set/tekrar/dinlenme, diz-bel uyarlamaları) için kesin hüküm verilmemiştir; fizyoterapist onayı gereken yerler `[FİZYO]` ile işaretlidir.

Takvim varsayımı: yolculuk Pazartesi başlar; kullanıcı planlı her günü yapar. Haftalık günler `JourneyPlanner.defaultWeekdays` (3 gün = Pzt/Çar/Cum, 4 gün = Pzt/Sal/Per/Cum).

---

## 1. Sistem nasıl çalışıyor (koddan doğrulanmış)

### 1.1 Onboarding (`lib/features/body/ui/body_onboarding_screen.dart`, 8 adım)

| Soru | Seçenekler | Plana etkisi (kodda) |
|---|---|---|
| Hedefler (en çok 3, sıra önemli) | loseWeight, buildMuscle, posture, flexibility, conditioning, balance | **Yalnızca ilk hedef** haftalık şablonu ve süreyi belirler. İkinci/üçüncü hedef: yalnızca `buildMuscle` varsa süre ≥12 hafta olur. Başka etkisi yok. |
| Deneyim | newcomer, returning, regular | Yalnızca `regular` farklıdır (Temel faz 2 hf, seviye tavanı yüksek). **newcomer ile returning birebir aynı program alır.** |
| Şu an haftada kaç gün aktif | 0 / 1–2 / 3+ | **Hiçbir yerde kullanılmıyor** (`activeDays` yalnızca kaydediliyor). |
| Seans süresi | 10, 15, 20, 30, 45 dk | Yuva sayısı, set ve bitiriş eklemeleri. |
| Günler | 2–6 gün seçimi | Haftalık gün odakları. |
| Ekipman | none, mat, chair, dumbbell, band, barbell (duvar her zaman var sayılır) | Hareket filtresi. |
| Hareket tercihleri | noJumping, noFloor, quiet, kneeFriendly, backFriendly | Hareket filtresi + uyarlama. |
| Hakkında | cinsiyet, yaş, boy, kilo, (kilo hedefinde) hedef kilo | Kilo hedefinde süre; diğerleri **yalnızca kalori tahmini**. Yaş plana girmez. |
| Güvenlik notu | 3 bilgi maddesi, "Anladım" | Plana etkisi yok; tarama sorusu yok (tasarım kararı: "Hastalık ya da ilaç sormuyoruz"). |

### 1.2 Plan (`lib/features/body/domain/journey.dart`)
- Süre: kilo → kilo farkı ÷ 0,5 kg/hf (8–26 hf); kas 16; kondisyon 12; duruş/esneklik/denge 8 hf.
- Fazlar: Temel (regular 2, diğerleri 4 hf) → Gelişim → (≥12 hf ise) Güçlenme → Sürdürme.
- Her 4. hafta toparlanma (set −1, doz ×0,8); her 4 haftada kontrol testi.
- Haftalık şablon `weekFor(primary, days)`: **kilo, kas ve kondisyon aynı şablonu kullanır.**

### 1.3 Seans (`lib/features/body/domain/journey_session_builder.dart`)
- Gün odağı → hareket kalıbı yuvaları (`mainSlots`).
- `pick()`: kalıp + bölge + kullanılmamış + `!conflicts` → **id'ye göre alfabetik sırala** → fazın seviyesi → `(rotation + salt) % havuz`. Rotasyon `week ~/ 2` (iki haftada bir).
- Dambıl/halter/bant varsa her iki seçimden biri "yüklü" hareket olur, ama fazın seviye tavanı içinde.
- Isınma: 1 mobilite (L1) + 1 düşük darbeli kardiyo (L1). Soğuma: 1 esneme (+ hafif günde nefes).
- Doz: faz set/çarpanı (Temel 2×1,0; Gelişim 3×1,1; Güçlenme 3×1,2) × `(1 + 0,1·yoğunluk adımı)`. Dinlenme 30 sn (kondisyon günlerinde 20 sn).
- Süreye sığdırma: uzunsa isteğe bağlı yuva → set → zorunlu yuva çıkar; kısaysa set artar (Temel faz hariç, en çok 4) ve **bitiriş yuvaları** eklenir.

### 1.4 Adaptasyon (`lib/features/body/application/body_state.dart`, `body_common.dart`)
- Seans sonu "Nasıl geçti?": kolay +1, zor −1, aralık −2..+2. Yalnızca **tekrar/süre** ölçeklenir.
- `easyStreak` sayılıyor ama **hiçbir yerde okunmuyor**.
- 7+ gün ara → o seans için adım −2 (%20 hafif).
- Seansta "daha kolay" düğmesi: `easier` alanı olan harekette o seans için değiştirir; kalıcı değil.
- Kaçan günler: sıradaki seans = tamamlanan seans sayısı; takvim ilerlemez.
- Kontrol testi sonuçları yalnızca gösterilir/koç mesajında kullanılır; **programı değiştirmez.**
- AI koç kayıtları (`coach_history.dart`) yalnızca İlerleme sekmesi ve yedekte; **yolculuğa girmez.**

### 1.5 Dokümantasyon ↔ kod farkları (`docs/journey/JOURNEY_PROPOSAL.md`)

| Belgede | Kodda | Durum |
|---|---|---|
| §4 "Diğer hedefler haftalık plana blok ekler" | İkincil hedef bloğu yok | **Uygulanmamış** |
| §5 "Çift ilerleme: 2 seans üst üste rahat → sonraki seviye; 'zor' ilerlemeyi geciktirir" | Seviye yalnızca faza bağlı; `easyStreak` okunmuyor | **Uygulanmamış** |
| §5 "Faz geçişinden önce kontrol testi" | Test her 4 haftada; regular'da Temel faz 2. haftada biter | Kısmen |
| §6 "Denge hedefinde her güne denge bloğu" | Yalnızca denge ilk hedefse | Kısmen |
| §7 "Aynı hareket en fazla 2 hafta üst üste" | Havuz 1 hareketse aynı hareket her seans (ör. `wall_plank` 13/13) | **Kural ihlal ediliyor** |
| §8 "2+ hafta ara: faz bir hafta geri gider" | Yalnızca ilk seans −%20 | **Uygulanmamış** |
| Onboarding metni "Duvar ve **zemin** her evde var sayılır" | Zemin hareketlerinin 18'i `mat` ister; mat seçmeyene hiç gelmez | **Metin ile kod çelişiyor** |

---

## A. Genel değerlendirme

**Güçlü yönler (çalışan ve iyi tasarlanmış):**
1. **Güvenlik filtreleri tutarlı.** 23 profilin 6 kontrol gününde (138 seans) ekipman, zıplama, yer ve diz/bel tercihine aykırı **tek hareket çıkmadı** (ham çıktı: "TERCİH/EKİPMAN İHLALLERİ (0)"). Temel fazda yeni başlayana zıplama gelmiyor.
2. **Deterministik ve test edilebilir.** Aynı girdi aynı planı verir; saf Dart; mevcut birim testleri var. Bu denetimin kendisi de bu sayede mümkün oldu.
3. **Kalıp tabanlı mimari doğru temel.** Hazır şablon yerine squat/hinge/push/pull/core yuvaları; itme-çekme ve alt-üst dengesi yapısal olarak düşünülmüş.
4. **Süreye sığdırma çalışıyor.** 10 ve 20 dakikalık kullanıcılarda seans süresi hedefin %80–110'unda (P06: 8,7–10,7; P15: 16,2–17,9 dk).
5. **Gerçekçi hedef dili.** Kilo hızı 0,5 kg/hf ve %1 sınırı, aralık olarak gösterim, toparlanma haftası, kontrol testleri (30 sn otur-kalk vb.).
6. **Sürdürülebilirlik düşünülmüş.** Kaçan gün planı bozmuyor, suçlayıcı dil yok, uzun aradan sonra hafif dönüş var.

**Zayıf yönler (özet):**
1. **Kişiselleştirme büyük ölçüde yüzeysel.** 3 günlük planda kilo, kas ve kondisyon hedefi **birebir aynı ilk iki haftayı** veriyor (Jaccard 1,00). İkincil hedefler, "şu an aktif gün", yaş ve newcomer/returning farkı programı hiç değiştirmiyor.
2. **Ekipman vaadi ilk ay tutulmuyor.** Sadece dambılı olan yeni/ara vermiş kullanıcı ilk 4 hafta tek bir dambıl hareketi görmüyor; halterli P20 30 günde hiç halter görmüyor.
3. **Ekipmansız kullanıcı plank, glute bridge, dead bug, bird dog, cat-cow alamıyor** (mat seçmediği için). Bu yüzden aynı birkaç hareket her seans dönüyor.
4. **Geri bildirim döngüsü ters ve sığ.** "Kolay" deyince seans **kısalıyor ve hareket sayısı azalıyor**, "zor" deyince **uzuyor**. Seviye/varyasyon hiçbir zaman geri bildirimle değişmiyor.
5. **Uzun seanslarda dolgu hareketler.** 45 dk isteyen kullanıcıya Temel fazda 13 ana hareket × 2 set veriliyor; boyun rotasyonu, topuk-burun yürüyüşü, biceps curl "ana blokta" bacak gününe ekleniyor. Kas hedefli kullanıcıda haftalık squat 4 set, kardiyo 22 set.
6. **AI koç yolculuktan kopuk.** Kamera verisi programı, seviyeyi ya da hareket seçimini etkilemiyor.

Kısa hüküm: **İyi bir güvenlik iskeleti ve doğru bir mimari üzerine kurulmuş, ama bugün "kişiye göre üretilmiş" olmaktan çok "kişiye göre filtrelenmiş" bir program sistemi.** Koçluk vaadi (geri bildirimle öğrenen, hareket kalitesine bakan) henüz kodda yok.

---

## B. Kullanıcı profilleri ve test sonuçları

Tüm seansların tam listesi (gün 1, 3, 7, 14, 21, 30; ısınma/ana/soğuma, set×tekrar, süre) ham çıktıdadır. Aşağıda özet ve değerlendirme var.

### B.0 Özet tablo (gerçek çıktı)

| Profil | Yaş | Hedefler | Deneyim | dk×gün | Plan (hf) | 1. seans (dk) | 1. seans ana hareket | 30 günde farklı ana hareket |
|---|---|---|---|---|---|---|---|---|
| P01 | 19 | kilo | yeni | 20×3 | 16 | 17,6 | 6 | 16 |
| P02 | 22 | kas | düzenli | 45×4 | 16 | 33,7 | 13 | 53 |
| P03 | 23 | esneklik>duruş | ara vermiş | 15×3 | 8 | 12,2 | 7 | 33 |
| P04 | 24 | kondisyon>kilo | düzenli | 30×5 | 12 | 24,6 | 9 | 46 |
| P05 | 21 | duruş | yeni | 10×2 | 8 | 10,1 | 3 | 9 |
| P06 | 27 | duruş>esneklik | yeni | 10×5 | 8 | 10,1 | 3 | 28 |
| P07 | 29 | kas>kilo | düzenli | 30×4 | 16 | 24,9 | 9 | 42 |
| P08 | 31 | kilo | ara vermiş | 20×3 | 26 | 16,8 | 6 | 15 |
| P09 | 33 | denge | yeni | 15×3 | 8 | 15,2 | 5 | 13 |
| P10 | 34 | kondisyon | düzenli | 45×6 | 12 | 32,7 | 12 | 67 |
| P11 | 36 | kas | ara vermiş | 20×3 | 16 | 17,6 | 6 | 18 |
| P12 | 38 | kilo>duruş | yeni | 10×3 | 24 | 8,1 | 4 | 13 |
| P13 | 40 | kas>kondisyon>esneklik | düzenli | 30×4 | 16 | 25,1 | 9 | 42 |
| P14 | 42 | esneklik | ara vermiş | 15×2 | 8 | 12,2 | 7 | 27 |
| P15 | 44 | duruş | yeni | 20×4 | 8 | 16,2 | 6 | 29 |
| P16 | 46 | denge>esneklik | yeni | 10×3 | 8 | 8,7 | 5 | 16 |
| P17 | 48 | kilo>kas | ara vermiş | 30×4 | 26 | 24,4 | 9 | 30 |
| P18 | 50 | duruş>denge | yeni | 15×3 | 8 | 13,6 | 4 | 16 |
| P19 | 45 | kondisyon | düzenli | 10×6 | 12 | 10,2 | 3 | 35 |
| P20 | 49 | kas | ara vermiş | 45×2 | 16 | 35,5 | 13 | 29 |
| P21 | 26 | kilo>kondisyon>kas | yeni | 10×6 | 12 | 10,2 | 3 | 30 |
| P22 | 30 | kas (çelişkili) | düzenli | 10×2 | 16 | 8,7 | 5 | 13 |
| P23 | 35 | kondisyon (çelişkili) | yeni | 45×6 | 12 | 34,4 | 13 | 62 |

### B.1 Profil profil değerlendirme

Her profilde **"Etkili"** = programı gerçekten değiştiren seçimler; **"Etkisiz"** = yalnızca saklanan seçimler.

**P01 · 19 · yeni başlayan, kilo, ekipmansız, 20 dk × 3, 68→60 kg**
- Etkili: kilo (16 hf, haftalık şablon), 20 dk, 3 gün. Etkisiz: aktif gün 0, yaş, boy, cinsiyet.
- Gün 1 (Alt + core): `squat 2×12, standing_hip_extension 2×10/taraf, split_squat 2×8/taraf, wall_plank 2×20sn, standing_bird_dog 2×6/taraf, skater_step 2×30sn` · 17,6 dk.
- Gün 3 (Üst vücut): 1 itme (`wall_push_up`) + 1 çekme (`towel_pull_apart`) + 4 core/kardiyo dolgu. **Dikey itme yuvası boş kaldı**; ekipmansız L1 dikey itme yok.
- Gün 30 (Gelişim): aynı seansta `wall_push_up 3×11` **ve** `push_up 3×11`. Duvar şınavından doğrudan tam şınava sıçrama var; diz/eğimli şınav mat/sandalye istediği için atlanıyor.
- 30 günde `wall_plank` 13 seansın 13'ünde. Yalnızca 16 farklı ana hareket var.
- Uygunluk: Seviye ve süre uygun. Kilo hedefi için seanslar kondisyon ağırlıklı değil, kas/kondisyon hedefiyle aynı.
- `[SİMÜLASYON]` "İlk hafta güzeldi ama her gün aynı duvar plankı. 3. haftada sıkılırım. Kilo için neden bu hareketler, uygulama anlatmıyor."

**P02 · 22 · düzenli, kas, dambıl+mat, 45 dk × 4**
- Gün 1 (Alt vücut, Temel faz): **13 ana hareket × 2 set**: `dumbbell_sumo_squat, glute_bridge, dumbbell_split_squat, dumbbell_glute_bridge, dumbbell_lateral_raise, dead_bug, march_in_place, standing_bird_dog, standing_side_crunch, step_jack, neck_rotation, heel_toe_walk, dumbbell_biceps_curl`.
  - Bacak gününe omuz, biceps ve boyun hareketi eklenmiş.
  - Aynı seansta iki köprü (`glute_bridge` + `dumbbell_glute_bridge`) var.
- 1. hafta set dağılımı: kardiyo 22, core 34 (antiExt 12 + antiRot 12 + flex 10), squat **4**, lunge **2**, itme **4+2**, çekme **6**.
- Gün 14 (Gelişim): 8 hareket × **4 set**, 30 sn dinlenme, `jump_squat` dahil, 40 dk.
- Uygunluk: Kas hedefi için hacim kas gruplarına değil dolguya gidiyor. Temel fazda düzenli spor yapana L1 dolgular (yerinde yürüme, boyun rotasyonu) veriliyor.
- `[SİMÜLASYON]` "Bacak günümde biceps curl ve boyun çevirme mi var? 2 hafta sonra Fitbod'a dönerim."

**P03 · 23 · ara vermiş, esneklik>duruş, mat, 15 dk × 3**
- Gün 1 Mobilite akışı: 7 hareket × 1 set, boyun-kalça-omuz karışık, 12,2 dk. Gün 3 Tüm vücut.
- İkincil hedef "duruş" programa hiç girmedi. Hedef sırası ters çevrilince Jaccard 0,28 (ham çıktı "hedef sırası").
- Uygunluk: Esneklik için akışlar uygun. Hareketler 30 sn statik esneme ve 10 tekrarlık mobiliteyle sınırlı; Gelişim fazında esneklik hareketleri **zorlaşmıyor**, çünkü mobilite ve esneklik havuzunun tamamı L1.
- `[SİMÜLASYON]` "Rahatlatıcı ama 8 haftanın sonunda neyin değiştiğini göremiyorum."

**P04 · 24 · düzenli, kondisyon>kilo, ekipmansız, 30 dk × 5**
- Gün 3 Kondisyon + core: 11 hareket, `jumping_jack` var (düzenli kullanıcıda izinli). Gün 14: `wall_sit 4×33sn, side_lunge 4×9` vb.
- 5. gün aktif toparlanma. 12 seanslık aralıkta seans süresi 14,8–27,8 dk; 30 dk hedefin altında kalıyor.
- Uygunluk: Kondisyon için aralıklı çalışma yapısı (iş/dinlenme oranı, tempo) yok. Kardiyo, sabit 30–40 sn "set" olarak ele alınıyor.

**P05 · 21 · yeni başlayan, duruş, sessiz, 10 dk × 2**
- Gün 1: `towel_pull_apart, standing_hip_extension, standing_bird_dog` (3 hareket), 10,1 dk. Toparlanma haftasında 6,0 dk.
- 30 günde yalnızca **9 farklı** ana hareket; `standing_bird_dog` 9 seansın 9'unda.
- Uygunluk: Güvenli ve sessiz. Ancak "duruş" için göğüs/torasik açma ve kürek kemiği çalışması sınırlı. Toparlanma haftası 10 dk kullanıcıda 6 dk'ya iniyor ve anlamsız kalıyor.

**P06 · 27 · masa başı, duruş>esneklik, sandalye, 10 dk × 5**
- 5 günlük şablon mobilite gününü zaten içeriyor. İkincil esneklik hedefinin ayrı bir katkısı yok.
- `towel_pull_apart` 30 günde 13 kez geliyor. Süre uyumu iyi: 8,7–10,7 dk.
- Uygunluk: Masa başı için içerik yönü doğru (çene içe, kürek kemiği, göğüs esnetme). İş gününe yayılmış mikro molalar (Evenly'de "kısa molalar" var) yolculukla bağlanmıyor.

**P07 · 29 · düzenli, kas>kilo, dambıl+halter+mat, 30 dk × 4**
- Gün 14: `goblet_squat 4×11, barbell_rdl 4×9, side_lunge 4×9, dumbbell_rdl 4×11, triceps_extension 4×11`. **İki RDL aynı seansta** var, triceps bacak gününde.
- 30 günde halterli tek hareket `barbell_rdl`.
- Uygunluk: Yükleme (kg) hiç takip edilmiyor. Dambıl/halter hareketlerinde "11 tekrar" söyleniyor ama ağırlık önerisi/kaydı yok. Kas hedefi için kritik eksik.

**P08 · 31 · ara vermiş, kilo, 98→85 kg, diz hassas, zıplamasız, 20 dk × 3**
- Plan 26 hafta (üst sınır). Lunge'lar doğru şekilde çıkarıldı. `squat 2×12`, `skater_step` (yanal adım) geliyor. `[FİZYO]` Diz hassasiyetinde tam squat ve yanal skater adımı kabul edilebilir mi?
- Gün 30: `push_up (L2)` yerde, 98 kg için duvar şınavından sonra büyük sıçrama.
- `[SİMÜLASYON]` "26 hafta çok uzun ve ilk ay hep aynı. Kilo verdiğimi uygulamada görmüyorum. Kontrol testinde otur-kalk sayısı artsa da program değişmiyor."

**P09 · 33 · yeni, denge, ekipmansız, 15 dk × 3**
- Denge günlerinde `heel_toe_walk, single_leg_stand, tandem_stance` dönüyor. Denge havuzu L1'de 3, L2'de 2 hareket.
- Uygunluk: Başlangıç için uygun. Gözler kapalı, yumuşak zemin, dinamik uzanma gibi bir denge **progresyon basamağı** içerikte yok.

**P10 · 34 · düzenli koşucu, kondisyon, mat+bant, 45 dk × 6**
- Gün 1: 12 ana hareket, aralarında `neck_rotation 2×6` ve `heel_toe_walk 2×10`. 6 günün 2'si aktif toparlanma ve yaklaşık 14 dk (45 dk istenmişti).
- 30 günde 67 farklı hareket var, ama çeşitlilik **anlamsız dolgu** kaynaklı. `pallof_press` 13 kez geliyor.
- Uygunluk: Koşucu için tek bacak gücü, baldır ve plyometrik ilerleme gerekir; şablon genel.

**P11 · 36 · ara vermiş, kas, sadece dambıl, bel hassas, 20 dk × 3**
- **İlk 4 hafta (12 seans) tek bir dambıl hareketi yok.** Ekipman "none" seçilmiş gibi aynı program geliyor (ham çıktı: "ekipman none → dumbbell: Jaccard 1,00 · BİREBİR AYNI").
- Neden: Temel fazda yeni ve ara vermiş kullanıcının seviye tavanı 1; dambıl hareketlerinin çoğu L2.
- Bel hassasiyeti: `dumbbell_rdl` ve halter hareketleri doğru şekilde dışlanıyor.
- `[SİMÜLASYON]` "Dambıl aldım, uygulamaya söyledim, bir ay duvar şınavı yaptım."

**P12 · 38 · yeni, kilo>duruş, yere inmiyor, 10 dk × 3, 82→70**
- 10 dk'da Gün 1 yalnızca 4 hareket × **1 set** (8,1 dk), Gün 3 ise 3 hareket × 2 set. Set sayısı günden güne tutarsız.
- İkincil duruş hedefi etkisiz. Yer tercihi doğru uygulanıyor.
- Uygunluk: Güvenli. 24 haftalık plan, 10 dakikalık 3 seansla "kilo" vaadine göre zayıf; uygulama bunu kullanıcıya açıklamalı.

**P13 · 40 · düzenli, 3 hedef, dambıl+mat+bant, 30 dk × 4**
- Program P07 ile neredeyse aynı. Kondisyon ve esneklik hedefleri görünmüyor.
- `[SİMÜLASYON]` "Üç hedef seçtirdi ama program ilk hedeften ibaret."

**P14 · 42 · ara vermiş, esneklik, diz hassas, mat, 15 dk × 2**
- Uygun ve güvenli bir başlangıç. Diz hassasiyetiyle lunge çıktı. 9 seansta 27 farklı hareket.
- Esneklik ilerlemesi (süre artışı, PNF, aktif mobilite) yok.

**P15 · 44 · masa başı, duruş, bel hassas, sandalye+mat, 20 dk × 4**
- Gün 1: `prone_elbow_row, pick_up_hinge, towel_pull_apart, bird_dog, thoracic_extension_chair, dead_bug`. Duruş için yerinde bir seçim.
- `superman` ve `leg_raise` bel tercihiyle doğru şekilde dışlandı.
- 1. hafta anti-ekstansiyon 14 set. `[FİZYO]` Bel hassasiyetinde plank/dead bug hacmi uygun mu?

**P16 · 46 · yeni, denge>esneklik, sandalye, yer yok, zıplama yok, 10 dk × 3**
- 10 dk'da her şey 1 set, 8,7 dk. `sit_to_stand`, `incline_push_up` ve `incline_plank` (sandalye) devreye giriyor. Tercihlere uyum iyi.

**P17 · 48 · ara vermiş, kilo>kas, 105→90, diz+bel hassas, dambıl, 30 dk × 4**
- Ekipman etkisi yalnızca `dumbbell_lateral_raise/biceps_curl/calf_raise` (L1 aksesuar) üzerinden geliyor; bunlar da alt vücut ve kondisyon gününe ekleniyor.
- Plan 26 hafta. `standing_bird_dog`, `wall_plank` ve `standing_side_crunch` 18 seansın 16–17'sinde var.
- `[SİMÜLASYON]` "Program her gün aynı core hareketleriyle bitiyor, kas yapacağımı sanmıyorum."

**P18 · 50 · yeni, duruş>denge, yer/diz/zıplama yok, 15 dk × 3**
- Güvenli. İkincil denge hedefi etkisiz: denge hareketi yalnızca dolgu olarak geliyor.

**P19 · 45 · düzenli, kondisyon, 10 dk × 6, sessiz**
- Gün 1 alt vücut: 3 hareket. Gün 30 üst vücut: 5 hareket × **1 set**. Kondisyon hedefinde 10 dk'da kondisyon günü 4 hareket.
- 6 günün 2'si aktif toparlanma. Düzenli bir kullanıcı için zorluk düşük.

**P20 · 49 · ara vermiş, kas, halter+mat, 45 dk × 2**
- **30 günde hiç halter hareketi yok.** 45 dk için 13 dolgu hareket. Toparlanma haftasında 13 hareket × 1 set.
- Kas hedefi + haftada 2 gün için tüm vücut A/B doğru seçim, ama seans içeriği hedefle uyumsuz.

**P21 · 26 · yeni, 3 hedef, 10 dk × 6, ekipmansız**
- Haftada 6 × 10 dk: 2 gün aktif toparlanma. Seanslar 3–5 hareket. Kas ve kondisyon hedefleri etkisiz.
- `[SİMÜLASYON]` "Her gün 10 dakika iyi, ama hangi hedefime çalıştığımı bilmiyorum."

**P22 · ÇELİŞKİ: "düzenli" ama hiç aktif değil; tüm tercihler; kas; 10 dk × 2**
- Sistem çelişkiyi fark etmiyor (`activeDays` kullanılmıyor). Temel faz 2 hafta. 3. haftada `tempo_squat (L2)`, `step_back_burpee (L2)`.
- Tüm tercihler açıkken güvenli kalıyor, ama 30 günde 13 farklı hareket ve çok dar bir havuz var.
- Kas hedefi için 10 dk × 2 gerçekçi değil. Onboarding bunu kullanıcıya söylemiyor.

**P23 · ÇELİŞKİ: "yeni" ama haftada 3+ aktif; tüm ekipman; 45 dk × 6**
- 4 hafta boyunca yalnızca L1 hareketler, 13 hareket × 2 set. `seated_march`, `neck_side_bend` ana blokta.
- Aktif biri için zorluk çok düşük. 45 dk istenmiş, aktif toparlanma günü 14 dk.

### B.2 Tek değişken karşılaştırmaları (gerçek test)

Taban profil: 30 yaş, yeni başlayan, kilo, 20 dk × 3, ekipmansız. İlk 2 haftanın ana hareketleri Jaccard ile karşılaştırıldı (1,00 = birebir aynı).

| Değişen tek cevap | Jaccard | Seans 1 | Yorum |
|---|---|---|---|
| deneyim newcomer → returning | **1,00** | birebir aynı | "Ara vermiş" seçeneği işlevsiz |
| deneyim newcomer → regular | 0,47 | farklı | Yalnızca 1 hareket farklı (kardiyo dolgu) |
| şu an aktif gün 0 → 3 | **1,00** | birebir aynı | Soru işlevsiz |
| hedef kilo → kondisyon | **1,00** | birebir aynı | Yalnızca plan süresi 16→12 hf |
| hedef kilo → kas | **1,00** | birebir aynı | Plan süresi bile aynı |
| ikinci hedef +esneklik | **1,00** | birebir aynı | İkincil hedef işlevsiz |
| ikinci hedef +duruş | **1,00** | birebir aynı | İkincil hedef işlevsiz |
| hedef sırası duruş↔esneklik | 0,28 | farklı | İlk hedef belirleyici |
| ekipman none → mat | 0,44 | farklı | Mat, en etkili ekipman |
| ekipman none → dambıl | **1,00** | birebir aynı | Dambıl ilk ay işlevsiz |
| ekipman mat → mat+dambıl | 0,87 | farklı | Fark küçük |
| süre 20 → 10 dk | 0,75 | farklı | Set 2→1, hareket 6→4 |
| süre 20 → 45 dk | 0,60 | farklı | +5 dolgu hareket |
| gün 3 → 4 | 0,69 | farklı | Haftalık şablon değişiyor |
| tercih yok → diz | 0,79 | farklı | Lunge çıkıyor |
| mat: tercih yok → yer yok | 0,44 | farklı | Doğru filtreleniyor |
| yaş 19 ↔ 50 | — | birebir aynı | Yaş plana girmiyor (yalnızca kalori) |

**Sonuç:** 17 değişkenden 7'si programı hiç değiştirmiyor. Programı gerçekten değiştiren değişkenler: ilk hedef (yalnızca şablon ailesi değişirse), düzenli/değil, mat, süre, gün sayısı ve tercihler.

---

## C. Puanlama (10 üzerinden)

| Alan | Puan | Gerekçe |
|---|---|---|
| Kişiselleştirme | **4** | Filtreleme güçlü; üretim zayıf. 17 değişkenden 7'si etkisiz. Kilo, kas ve kondisyon aynı şablonu alıyor. İkincil hedefler, yaş ve aktiflik düzeyi kullanılmıyor. |
| Egzersiz seçimi | **5** | Kalıp yuvaları doğru. Ancak alfabetik sıra + küçük havuz aynı hareketi tekrarlatıyor. Uzun seanslarda hedefe aykırı dolgu var, aynı seansta aynı hareketin iki varyasyonu geliyor. |
| Egzersiz sıralaması | **6** | Isınma → büyük kalıplar → core/kardiyo → soğuma mantıklı. Bitiriş yuvaları rastgele kalıp ekliyor (bacak gününe triceps, boyun). |
| Egzersiz bilimi uygunluğu | **5** | Fazlar, toparlanma ve kontrol testleri doğru kavramlar. Kas hedefinde kas grubu başına haftalık hacim çok düşük, dolgu hacmi yüksek. 4 setlik yüklü harekette 30 sn dinlenme var; yük (kg) takibi yok. `[FİZYO]` |
| Güvenlik | **7** | 138 seansta sıfır tercih/ekipman ihlali. Temel fazda zıplama yok, uzun aradan sonra hafif başlangıç var. Eksikler: sağlık taraması yok (bilinçli karar), duvar→tam şınav sıçraması, diz hassasında squat/skater `[FİZYO]`. |
| Haftalık program kalitesi | **6** | Gün odakları ve itme-çekme dengesi düşünülmüş. Aktif toparlanma günleri seçilen sürenin üçte biri. Kondisyon hedefinde aralıklı yapı yok. |
| Progresyon | **4** | Yalnızca faz takvimine bağlı. Tekrar ×1,1/×1,2 artıyor, Gelişim'de L2'ye geçiliyor. `harder` alanı ve `easyStreak` kullanılmıyor. Mobilite, esneklik ve denge hiç zorlaşmıyor (tamamı L1). |
| Adaptasyon | **3** | ±%20 tekrar ölçeği var. Etkisi ters yönde: "kolay" seansı kısaltıyor. Test sonuçları, atlanan hareketler, "daha kolay" kullanımı ve kamera verisi plana dönmüyor. |
| Egzersiz çeşitliliği | **4** | Ekipmansız/kısa seanslı kullanıcıda 9–16 farklı hareket/ay, bazı hareketler her seans. Uzun seanslı kullanıcıda çok çeşit var ama çoğu dolgu. |
| Kullanıcı deneyimi (işlevsel) | **6** | Akış net, seans süresi tutarlı, güvenlik dili iyi. "Neden bu hareket?" açıklaması yok, hareket değiştirme yok. Cihazda gözlenmedi. |
| Uzun vadeli kullanım potansiyeli | **4** | Tekrar eden seanslar, hissedilmeyen ilerleme ve test sonucunun programa yansımaması nedeniyle 3–4. haftada bırakma riski yüksek `[SİMÜLASYON]`. |
| AI Coach entegrasyonu | **2** | Seans içinde kamera modu var. Kayıtlar yolculuğa, seviyeye ve hareket seçimine girmiyor. 118 hareketin hiçbiri doğrulanmış değil. |
| Rakiplerden farklılaşma | **4** | Fizyoterapist dili, güvenlik filtreleri ve Türkçe içerik değerli. Ama koçluk vaadi kodda henüz yok; bugünkü haliyle orta sınıf bir evde egzersiz uygulaması. |

---

## D. Tespit edilen sorunlar

Öncelik: **P0** kritik/algoritma hatası · **P1** yayından önce · **P2** kaliteyi belirgin artırır · **P3** gelecek.

### D1 — "Kolay" geri bildirimi seansı kısaltıyor, "zor" uzatıyor · **P0**
- **Kanıt (gerçek test):**

  | Adım | Ana blok | Süre |
  |---|---|---|
  | −2 | 7 hareket | 18,6 dk |
  | 0 | 6 hareket | 17,6 dk |
  | +1 | 5 hareket | 16,3 dk |

  Kaynak: ham çıktı "ADAPTASYON".
- **Neden:** `JourneySessionBuilder.build` önce dozu ölçekliyor, sonra süreye sığdırıyor. Tekrar artınca `tooLong()` isteğe bağlı yuvayı siliyor. Tekrar azalınca `short()` bitiriş hareketi ekliyor.
- **Etkilenen:** Tüm profiller.
- **Kullanıcıya etkisi:** "Daha zor istiyorum" diyen daha az iş yapıyor; "zorlandım" diyen daha uzun seans alıyor.
- **Öneri:** Yoğunluk adımını süre hedefinden ayır. Zorluğu seviye/varyasyon/tempo ile ver, süreye sığdırmayı adımdan önce sabitle. Bitiriş eklemesini yalnızca adım ≥ 0 iken yap.

### D2 — Onboarding "zemin her evde var" diyor, ama zemin hareketleri mat istiyor · **P0**
- **Kanıt:** Çeviri `ev.onb.eqSub` "Duvar ve zemin her evde var sayılır". `SessionBuilder.hasEquipment` yalnızca `none` ve `wall`'u atlıyor.
- **Sonuç:** Mat seçmeyene 18 hareket hiç gelmiyor: plank, glute_bridge, dead_bug, bird_dog, side_plank, knee_push_up, cat_cow, child's pose, hip_flexor_stretch, prone_elbow_row vd. (ham çıktı: "EKİPMAN none İLE ERİŞİLEMEYEN").
- **Etkilenen:** P01, P05, P08, P09, P12, P18, P19, P21, P22 (ekipmansız 9 profil).
- **Kullanıcıya etkisi:** Core çalışması duvar plankı ve ayakta bird dog'a sıkışıyor (`wall_plank` 13/13). Diz şınavı ara basamağı yok.
- **Öneri:** Ya `mat`'ı zemin hareketleri için "önerilir" yap (havlu/halı yeterli), ya da metni düzelt ve onboarding'de mat'ı varsayılan seçili getir. İçerik ekibi `mat` zorunluluğunu hareket bazında gözden geçirsin `[FİZYO]`.

### D3 — Ekipman ilk ay kullanılmıyor (dambıl/halter) · **P1**
- **Kanıt:** "ekipman none → dumbbell: Jaccard 1,00, seans 1 birebir aynı". P11 ilk 12 seansta 0 dambıl hareketi, P20 30 günde 0 halter.
- **Neden:** `_levels` Temel fazda yeni/ara vermiş kullanıcıya en çok L1 veriyor; yüklü hareketlerin çoğu L2.
- **Öneri:** Yüklü hareketin "seviyesi" ağırlık seçimiyle ayarlanabilir; L1 dambıl varyasyonları (goblet squat hafif, dambıl köprü, oturarak row) ekle ya da Temel fazda yüklü harekete +1 seviye izni ver.

### D4 — İkincil hedefler, "şu an aktif gün", newcomer/returning farkı etkisiz · **P1**
- **Kanıt:** §B.2 tablo; `JourneyPlanner.create` `activeDays` almıyor; `_levels` yalnızca `regular`'ı ayırıyor; belge §4 "diğer hedefler blok ekler" uygulanmamış.
- **Kullanıcıya etkisi:** Onboarding "seni tanıyalım" diyor, ama 3 sorunun cevabı kullanılmıyor. Bu durum güveni azaltır.
- **Öneri:**
  - İkincil hedefe her seansta 1 blok ekle: esneklik → soğuma uzar, duruş → 1 kürek kemiği hareketi, denge → 1 denge hareketi, kondisyon → bitiriş aralığı.
  - `activeDays` ve deneyimi birlikte kullanıp Temel faz uzunluğunu (2/3/4 hf) ve başlangıç dozunu ayarla.
  - Çelişkiyi (regular + 0 gün) yakala ve kullanıcıya sor.

### D5 — Kilo, kas ve kondisyon hedefleri aynı haftalık şablonu alıyor · **P1**
- **Kanıt:** `JourneyPlanner.weekFor` üç hedefi aynı `case`'te topluyor. Jaccard 1,00.
- **Öneri:** Aynı yuva iskeletini koru, hedefe göre parametre ver:
  - Kas: büyük kalıplara set önceliği, 60–90 sn dinlenme, aksesuar yalnız ilgili güne.
  - Kilo: devre biçimi, daha yüksek kardiyo payı.
  - Kondisyon: zamanlı aralıklar (EMOM/iş-dinlenme).

### D6 — Uzun seanslarda hedefle ilgisiz dolgu ve kas başına düşük hacim · **P1**
- **Kanıt:** P02, P10, P20 ve P23'te Gün 1'de 12–13 ana hareket × 2 set; bacak gününde `dumbbell_biceps_curl`, `dumbbell_lateral_raise`, `neck_rotation`, `heel_toe_walk`. P02 1. hafta: squat 4 set, kardiyo 22 set.
- **Neden:** Temel fazda set artırma kapalı (`canAddSets`), bu yüzden süre `_finisher` listesiyle dolduruluyor. Bitiriş yuvalarında bölge/gün filtresi yok.
- **Öneri:**
  - Temel fazda uzun seans isteyene set sayısını 3'e açmak veya ısınma/soğumayı uzatmak.
  - Bitiriş yuvalarını gün odağına bağlamak (bacak gününe üst vücut aksesuarı yok).
  - Ana bloğa mobilite/boyun hareketi koymamak.
  - `[FİZYO]` Kas hedefinde kas grubu başına haftalık set hedefi (ör. yeni başlayan 4–8, deneyimli 8–12) bir sınır olarak tanımlansın.

### D7 — Aynı seansta aynı hareketin iki varyasyonu · **P1**
- **Kanıt:**
  - P02/P13/P23: `glute_bridge` + `dumbbell_glute_bridge`
  - P07: `barbell_rdl` + `dumbbell_rdl`
  - P01/P04/P08/P21: `wall_push_up` + `push_up`
  - P10/P04: `wall_push_up` + `push_up` (aynı itme yuvası ailesinden)
- **Neden:** `used` yalnızca id'yi engelliyor; `easier/harder` zinciri ve ana hareket ailesi kontrol edilmiyor.
- **Öneri:** Hareketlere "aile" anahtarı (ör. `bridge`, `rdl`, `push_up`) ekle; bir seansta bir aileden bir hareket.

### D8 — Progresyon geri bildirime bağlı değil; `harder` ve `easyStreak` ölü alan · **P1**
- **Kanıt:** `easyStreak` yalnızca yazılıyor (`body_state.dart`). `harder` yalnızca `exercise_detail_screen.dart`'ta gösteriliyor. Belge §5 "çift ilerleme" uygulanmamış.
- **Etkisi:** Kolay bulan kullanıcı en fazla +%20 tekrar alıyor, hareket değişmiyor. Zorlanan kullanıcı L2'ye faz takvimiyle geçmeye devam ediyor.
- **Öneri:** Hareket bazında basit bir durum tut: son 2 seans "kolay" → `harder`; "zor" veya "daha kolay" düğmesine basıldı → bir sonraki seansta `easier` ve faz seviyesinin ilerlemesi bir hafta gecikir.

### D9 — Kullanıcı istemediği hareketi değiştiremiyor · **P1**
- **Kanıt:** Seans oynatıcıda yalnızca `makeEasier` (`easier` alanı varsa) ve `skipItem` var. Seçilen 102 farklı ana hareketin **57'sinde `easier` yok** (ham çıktı "ALTERNATİFLER"). "Bunu yapmak istemiyorum / alternatif" akışı yok.
- **Öneri:** "Değiştir" düğmesi: aynı yuva için `pick` sıradaki uygun hareketi versin. Değişiklik bu kullanıcı için kalıcı tercih olarak saklansın (kara liste).

### D10 — Aynı hareket her seans; çeşitlilik ekipmansız kullanıcıda çok düşük · **P2**
- **Kanıt:**
  - `wall_plank` P01'de 13/13, P08'de 13/13, P11'de 13/13.
  - `standing_bird_dog` P05'te 9/9.
  - 30 günde 9–16 farklı hareket (P05, P09, P12, P22).
- **Neden:** Havuz `id`'ye göre alfabetik ve tek elemanlı; rotasyon `week ~/ 2`; ekipmansız L1 havuzları 1–2 hareket (ham çıktı "KALIP × SEVİYE HAVUZU").
- **Öneri:**
  - D2 çözümü.
  - Ekipmansız L1 core/itme/çekme/dikey itme içeriği ekle.
  - Aynı hareketin üst üste seans sayısına sınır koy.
  - Seçimde son 2 seansta kullanılmışa ceza ver.

### D11 — Kontrol testi ve uzun ara kuralları programı değiştirmiyor · **P2**
- **Kanıt:** `Checkpoints` sonuçları yalnızca `coach_messages.dart` ve arayüzde okunuyor. Belge §8 "2+ hafta ara → faz bir hafta geri" uygulanmamış. `comebackStep` yalnızca −%20.
- **Öneri:** Test sonucu iyileşmediyse fazı uzat; belirgin iyileştiyse bir sonraki fazın seviyesine erken izin ver. 14+ gün arada bir haftalık "yeniden giriş" seansı oluştur.

### D12 — Uzun seans/çok gün seçenlerde aktif toparlanma günleri çok kısa; süre hedefin altında · **P2**
- **Kanıt:** 45 dk isteyenlerde gerçekleşen süre P10 13,9–34,9, P20 16,2–40,0, P23 14,4–34,4 dk. Temel fazda üst sınır ~35 dk.
- **Öneri:** Aktif toparlanma günü süresini açıkça "hafif gün, ~15 dk" diye göster ya da yürüyüş/mobilite akışıyla doldur. Temel fazda uzun seans seçimini onboarding'de uyar.

### D13 — Toparlanma haftası 10 dk kullanıcıda 6 dk'ya iniyor; uzun seansta tersine daha çok hareket ekleniyor · **P2**
- **Kanıt:** P05 6,0 dk. P20 toparlanma: 13 hareket × 1 set. P17: 13 hareket × 1 set.
- **Öneri:** Toparlanma haftasında hareket sayısını sabit tut, yalnızca set/dozu düşür. 10 dk kullanıcıda toparlanmayı mobiliteyle doldur. `[FİZYO]` Çok düşük hacimli yeni başlayanda 4. hafta toparlanması gerekli mi?

### D14 — Dinlenme süreleri tek tip; yüklü hareketlerde kısa · **P2**
- **Kanıt:** Tüm güç hareketlerinde 30 sn, kondisyon günlerinde 20 sn. P02 Gelişim: `goblet_squat 4×11`, `dumbbell_rdl 4×11`, 30 sn.
- **Öneri:** Hareket/hedef bazlı dinlenme (yüklü büyük kalıp 60–90 sn, izolasyon 30–45 sn, kardiyo aralığı hedefe göre) `[FİZYO]`.

### D15 — Isınma kısa ve hedefe özgü değil · **P2**
- **Kanıt:** 45 dk yüklü alt vücut seansında ısınma tek hareket: `ankle_circles 1×30sn/taraf` (P02, P07, P13).
- **Öneri:** Seans süresiyle orantılı ısınma (≥%10), ilk büyük hareketin hafif setini ısınmaya ekle.

### D16 — Seviye sıçramaları · **P2** `[FİZYO]`
- **Kanıt:** Ekipmansız kullanıcıda itme ailesi `wall_push_up (L1) → push_up (L2)` (diz ve eğimli şınav mat/sandalye istediği için atlanıyor). Dikey itmede ekipmansız tek seçenek `pike_push_up (L3)`.
- **Öneri:** Ara basamakları ekipmansız sun (D2) ve L2 ekipmansız dikey itme ekle.

### D17 — Plan profil değişince ortasında yeniden hesaplanıyor · **P2** `[ÇIKARIM]`
- **Kanıt:** `journeyPlan()` her çağrıda profilden kuruluyor; `journeyPosition` `index ~/ plan.week.length`.
- **Etkisi:** Gün sayısı 3→4 değişirse hafta numarası geriye kayar. Hedef değişirse toplam süre ve faz anında değişir (16 haftalıktan 8 haftalığa geçen kullanıcı 10. haftada Sürdürme'ye düşer). Bu davranış test edilmedi.
- **Öneri:** Profil değişince "yolculuğu yeniden başlat / mevcut haftadan devam et" seçimi sun; faz başlangıcını kayda yaz.

### D18 — AI koç verisi yolculuğa girmiyor · **P2**
- **Kanıt:** `CoachSessionRecord` yalnızca `progress_tab.dart`, `live_coach_screen.dart` ve yedekte. `SessionRecord.camera` yalnızca bool.
- **Öneri:** Önce yalnızca **doğrulanmış** harekette: tekrar sayımı ve form uyarısı sayısı. Tekrarlayan form uyarısında bir sonraki seans `easier` ya da tempo varyasyonu, temiz formda `harder` önerisi. Beta harekette veri yalnızca bilgi amaçlı kalsın.

### D19 — "Neden bu hareket?" açıklaması yok · **P2**
- **Kanıt:** `BuiltItem` seçim gerekçesi taşımıyor (yuva kalıbı, uyarlama nedeni dışında). Gün adı ve faz gösteriliyor.
- **Öneri:** Yuvadan tek satırlık gerekçe üret ("Kalça menteşesi: bel sağlığı ve kilo hedefin için", "Diz tercihin nedeniyle lunge yerine…").

### D20 — Sağlık taraması yok · **P3** (bilinçli karar; yeniden değerlendirilmeli) `[FİZYO]`
- Onboarding yalnızca bilgi notu gösteriyor. 45–50 yaş, yüksek kilo ve hiç aktif değil gibi bir kombinasyonda program aynı.
- Öneri: Tıbbi veri toplamadan, PAR-Q+ benzeri 2–3 "evet/hayır" sorusu sorulabilir. "Evet" cevabında doz düşük başlar ve "önce sağlık profesyoneline danış" ekranı gösterilir; cevap kaydedilmeyebilir. KVKK açısından ayrıca değerlendirilmeli.

---

## E. Eksik özellikler ve geliştirme önerileri

Maliyet: **D** düşük (≤1 gün) · **O** orta (2–5 gün) · **Y** yüksek (>1 hafta).

### P0 — Güvenlik ve kritik algoritma
| # | Öneri | Fayda | Maliyet |
|---|---|---|---|
| 1 | D1: yoğunluk adımını süre sığdırmadan ayır (kolay ≠ daha kısa seans) | Geri bildirim güvenilir hâle gelir | D |
| 2 | D2: zemin/mat çelişkisini gider (metin + varsayılan) | Ekipmansız 9/23 profilde core ve şınav basamakları açılır | D |

### P1 — Yayından önce
| # | Öneri | Fayda | Maliyet |
|---|---|---|---|
| 3 | D9: "Bu hareketi değiştir" + kalıcı kara liste | Kullanıcı kontrolü, bırakma riski azalır | O |
| 4 | D7: hareket ailesi ile aynı seansta çift varyasyonu önle | Program profesyonel görünür | D |
| 5 | D6: bitiriş yuvalarını gün odağına bağla, ana bloğa mobilite koyma | Kas/kondisyon hedefinde inanılırlık | D–O |
| 6 | D3: yüklü ekipmanı Temel fazda kullan | Ekipman seçimi anlam kazanır | D |
| 7 | D8: hareket bazında çift ilerleme (`easyStreak` + `harder`/`easier`) | İlerleme hissi | O |
| 8 | D4/D5: ikincil hedef bloğu + hedefe göre parametre (dinlenme, biçim) | Kişiselleştirme algısı | O |

### P2 — Kaliteyi belirgin artırır
| # | Öneri | Maliyet |
|---|---|---|
| 9 | D10: ekipmansız L1/L2 içerik (core, dikey itme, çekme) + tekrar cezası | O (içerik + fizyo onayı) |
| 10 | D11: kontrol testi → faz uzat/erken geç; 14+ gün arada yeniden giriş | O |
| 11 | D14/D15: hareket bazlı dinlenme, orantılı ısınma | D–O |
| 12 | D19: "neden bu hareket" satırı | D |
| 13 | D17: profil değişince yolculuk kararı | D |
| 14 | D18: doğrulanmış hareketlerde kamera verisini seviyeye bağla | Y (önce doğrulama) |
| 15 | Yüklü hareketlerde ağırlık kaydı (kg) ve öneri | O |
| 16 | `activeDays` ile çelişki yakalama ve Temel faz uzunluğu | D |

### P3 — Gelecek
| # | Öneri | Not |
|---|---|---|
| 17 | Günlük hazır olma sorusu (uyku/enerji 1 tık) → seans kısa/standart | Zing ve Freeletics'te benzeri var (şirket beyanı) |
| 18 | Kas grubu bazlı toparlanma modeli | Fitbod tarzı; Evenly'nin tam vücut/az günlü yapısında öncelik düşük |
| 19 | Sağlık uygulamalarından aktivite içe aktarma | Toparlanma ve kalori için |
| 20 | Hareket videoları / çok kareli görseller | Görsel üretim süreci başladı |
| 21 | Basit tarama soruları (D20) | Hukuk + fizyo kararı |

---

## F. İdeal egzersiz yolculuğu (mevcut mimariyi koruyarak)

Mimari değişikliği varsayılan çözüm değil: **kalıp yuvası + faz + süreye sığdırma** iskeleti korunur, ona eksik olan **durum (state)** ve **gerekçe** katmanları eklenir.

1. **Onboarding (2 dk, mevcut 8 adım):**
   - Mevcut sorular korunur, ama her cevap bir şeyi değiştirir:
     - Aktiflik → Temel faz uzunluğu.
     - İkincil hedef → seans bloğu.
     - Ekipman → ilk seansta görünür.
   - Çelişkili cevaplar (düzenli + 0 gün; kas + 10 dk × 2) tek cümleyle sorulur.
   - Son ekranda "Bu plan neden böyle" 3 madde gösterilir.
2. **Başlangıç testi = kalibrasyon:**
   - 30 sn otur-kalk, şınav varyasyonu ve plank sonuçları ilk seviyeyi seçer, sabit L1 değil.
   - Kamera doğrulanmış testte tekrarı sayar.
3. **İlk seans:**
   - Kısa ve başarılı geçmesi hedeflenir.
   - Her hareketin altında tek satır gerekçe gösterilir.
   - "Değiştir" ve "daha kolay" düğmeleri her zaman var.
4. **Haftalık plan:**
   - Gün odakları mevcut şablonla aynı kalır.
   - Hedef parametreleri (dinlenme, biçim, hacim sınırı) devreye girer.
   - Aktif toparlanma günleri dürüstçe "hafif gün" olarak sunulur.
5. **Geri bildirim:**
   - Seans sonu "Nasıl geçti?" sorusuna hareket bazlı tek dokunuş eklenir ("Bu hareket: kolay / tam / zor").
   - Atlanan ve kolaylaştırılan hareketler otomatik geri bildirimdir.
6. **Adaptasyon:**
   - Hareket bazında çift ilerleme: 2 kez kolay → `harder`; zor/atla → `easier`.
   - Seans bazında süre sabit kalır, zorluk varyasyonla gelir.
   - Kontrol testi faz hızını ayarlar; 14+ gün ara yeniden giriş haftası başlatır.
7. **AI koç:**
   - Önce 3–5 hareketi **doğrulanmış** seviyeye taşı.
   - Bu hareketlerde form ve tekrar verisi 6. adımdaki kurallara girer ("Squat'ta dizlerin içeri kaçtı → bir sonraki seans box squat, tempo").
   - Beta hareketlerde veri yalnızca bilgilendirir.
8. **Uzun vadeli ilerleme:**
   - Kullanıcı her 4 haftada test grafiği görür.
   - Hareket "seviye atladı" anları görünür kılınır ("Duvar şınavından diz şınavına geçtin").
   - Sürdürme fazında yeni hedef seçimi sunulur.

---

## G. Nihai ürün değerlendirmesi

**Evenly mevcut haliyle yayınlanmaya hazır mı?**
Teknik olarak çalışıyor ve **güvenlik açısından ciddi bir engel görmedim** (138 seansta sıfır ihlal). Ama D1 (geri bildirim ters etki) ve D2 (zemin/mat çelişkisi) küçük maliyetli ve kullanıcının hemen fark edeceği hatalar; yayından önce düzeltilmeli. D3, D6, D7 ve D9 düzeltilmeden "kişisel koç" iddiasıyla yayınlamak, ilk incelemelerde "her gün aynı", "bacak gününde biceps" ve "dambılımı kullanmıyor" yorumlarına yol açar `[SİMÜLASYON]`. **Hüküm:** P0 + P1'in 3–7. maddeleri tamamlanmadan yayın önerilmez. Bu iş tahminen 1–2 haftalık geliştirme + fizyoterapist içerik onayı.

**Gerçekten kişiselleştirilmiş bir deneyim sunuyor mu?**
Kısmen. Güvenlik ve kısıt açısından (ekipman, tercih, süre) evet. Hedef, deneyim ve ilerleme açısından hayır: 17 tek değişkenden 7'si programı değiştirmiyor; kilo, kas ve kondisyon hedefleri aynı programı alıyor.

**Uzun süre kullanım için yeterli mi?**
Bugün hayır. Ekipmansız ve kısa seanslı kullanıcılar (hedef kitlenin büyük kısmı) ayda 9–16 farklı hareket görüyor, bazı hareketler her seans tekrarlanıyor. Test sonuçları ve geri bildirim programa yansımıyor. İlerleme hissi faz takvimine bağlı.

**Rakiplerine karşı rekabet edebilir mi?**
- Fitbod, Freeletics ve Zing şirket beyanlarına göre kayıtlı performans, kullanıcı geri bildirimi ve (Fitbod'da) kas toparlanmasıyla seansları her gün yeniden ayarlıyor; Freeletics teknik geri bildirimi de kullandığını söylüyor.
- Evenly bu katmanda geride.
- Evenly'nin farklılaşabileceği gerçek alanlar:
  - Fizyoterapist kaynaklı güvenlik filtreleri ve diz/bel uyarlamaları.
  - Duruş/masa başı odaklı içerik.
  - Türkçe ve sakin, suçlamayan koç dili.
  - Kamera verisinin (doğrulandığında) **ilerleme kuralına** bağlanması. Bu sonuncusu rakiplerde de olgun değil: Zing'in kamera geri bildirimi bağımsız incelemelerde tutarsız bulunmuş.
- Bugünkü haliyle orta sınıf; P1'ler sonrası kendi nişinde (masa başı, 25–50 yaş, evde, az ekipman) rekabetçi olabilir.

**Öncelikle odaklanılacak beş konu:**
1. **Geri bildirimin doğru yönde çalışması** (D1) ve hareket bazında çift ilerleme (D8).
2. **Zemin/mat ve ekipmansız içerik boşluğu** (D2, D10, D16): hedef kitlenin büyük kısmı ekipmansız.
3. **Seans kalitesi:** gün odağına bağlı bitiriş, hareket ailesi tekilliği, hedefe göre dinlenme/hacim (D5, D6, D7, D14).
4. **Kullanıcı kontrolü ve açıklama:** "Değiştir", kalıcı tercih ve "neden bu hareket" (D9, D19).
5. **Ölçümün programa dönmesi:** kontrol testleri ve (doğrulanmış hareketlerde) kamera verisi (D11, D18).

---

## 7. Rakip karşılaştırması (kaynaklı)

| Konu | Evenly (kod) | Rakiplerde (kaynak) |
|---|---|---|
| Onboarding | 8 adım; hedef, deneyim, süre, gün, ekipman, tercih, vücut | Freeletics: profil + başlangıç değerlendirmeleri (ör. tekrar maksimumu tahmini) [1] · Zing: 3 hareketli fitness testi, kamera ile vücut taraması [3] · GOWOD: ücretsiz mobilite testi ile başlangıç [4] |
| Program üretimi | Kalıp yuvaları, faz, süreye sığdırma | Fitbod: geçmiş, hedef, kas toparlanması, ekipman [2] · FitnessAI: set/tekrar/ağırlığı her antrenmanda otomatik ayarlama iddiası [6] · Caliber: deneyim ve ekipmana göre, insan koç desteği [5] |
| Adaptasyon | ±%20 tekrar; seviye faza bağlı | Freeletics: seans sonu yoğunluk puanı ve teknik yıldızı ile bir sonraki antrenman [1] · Zing: "çok kolay" sette sonraki seansta tekrar/direnç artışı (inceleme) [3] · Fitbod: elle değiştirilen hareketler geri bildirim sayılır [2] |
| Toparlanma | Her 4. hafta toparlanma, aktif toparlanma günleri | Fitbod: kas grubu başına %0–100 toparlanma, 7 güne kadar; harici aktivite içe aktarma [2] |
| Alternatif hareket | Yalnızca "daha kolay" (57/102'de yok) | Fitbod: hareket değiştirme/ekleme/çıkarma [2] · Freeletics: kas grubu kaçınma, gün bazlı süre/zorluk [1] |
| Koçluk / kamera | Beta kamera, yolculuktan bağımsız | Zing Vision: gerçek zamanlı form; doğruluğu "tutarsız" bulunmuş [3] · Caliber: insan koç [5] |
| Açıklama | Gün adı ve faz | Kaynaklarda doğrulanmadı |
| Mobilite | Mobilite/esneklik havuzu tamamen L1 | GOWOD: test → zayıflığa göre rutin; ACTIVATE/RECOVER/DAILY FLOW türleri [4] |

Doğrulanamadı: Nike Training Club, Pliability, Apple Fitness+ ve BetterMe'nin kişiselleştirme ayrıntıları güvenilir bir kaynakta bulunamadı; tabloya alınmadı. Freeletics'in "%90 doğruluk" iddiası şirket beyanıdır [1].

**Evenly'ye gerçekten değer katacak olanlar (fayda / maliyet):**
- Hareket bazlı geri bildirim + değiştirme (Freeletics/Fitbod): yüksek fayda, orta maliyet.
- Mobilite testi → kişisel mobilite rutini (GOWOD): duruş/esneklik hedefinde yüksek fayda, orta maliyet. Mevcut kontrol testi yapısına oturur.
- Günlük hazır olma sorusu (Zing): orta fayda, düşük maliyet.
- Kas grubu toparlanma modeli (Fitbod): Evenly'nin 2–4 günlük tam vücut yapısında **düşük fayda, yüksek maliyet**. Önerilmez.
- İnsan koç (Caliber): iş modeli kararı, bu inceleme kapsamı dışında.

Kaynaklar:
1. [Freeletics – Coach feedback](https://www.freeletics.com/en/blog/posts/coach-feedback/), [How the Coach gets you](https://www.freeletics.com/en/blog/posts/how-freeletics-coach-gets-you/), [Today View update](https://www.freeletics.com/en/blog/posts/update-today-view/), [AI and your Coach](https://www.freeletics.com/en/blog/posts/AI-and-your-Coach/)
2. [Fitbod – How Fitbod Creates Your Workout](https://help.fitbod.me/hc/en-us/articles/360004429814-How-Fitbod-Creates-Your-Workout), [Fitbod – Muscle recovery](https://fitbod.me/blog/muscle-recovery/), [Fitbod – Algorithm](https://fitbod.me/blog/fitbod-algorithm)
3. [Zing AI – App Store](https://apps.apple.com/app/id1552207792), [TechRadar – Zing Coach](https://www.techradar.com/health-fitness/zing-coach-is-an-app-that-reveals-the-true-power-of-ai-training), [Dr. Muscle – Zing review](https://dr-muscle.com/zing-coach-ai-workout-app-honest-review-by-expert-2), [Techpoint – Zing review](https://techpoint.africa/guide/zing-coach-ai-review/)
4. [GOWOD – App Store](https://apps.apple.com/app/id1227834875)
5. [Caliber – App Store](https://apps.apple.com/us/app/caliber/id1482405410), [Tom's Guide – Caliber](https://www.tomsguide.com/news/forget-chatgpt-this-workout-app-lets-you-text-your-personal-trainer-247)
6. [Fitness AI – App Store](https://apps.apple.com/us/app/fitness-ai-gym-workout-planner/id1446224156)
7. [BetterMe – Medical News Today](https://www.medicalnewstoday.com/articles/betterme-review), [Fortune – best workout apps](https://www.fortune.com/article/best-workout-apps/)

---

## Ek: Fizyoterapist onayı gereken noktalar

1. Diz hassasiyetinde tam `squat`, `sumo_squat` ve `skater_step` kabul edilebilir mi (P08, P17)?
2. Bel hassasiyetinde haftalık anti-ekstansiyon hacmi (P15: 14 set) uygun mu?
3. Kas hedefinde yeni başlayan ve deneyimli için kas grubu başına haftalık set aralığı.
4. Yüklü büyük kalıplarda dinlenme süresi (bugün 30 sn).
5. Düşük hacimli yeni başlayanda 4. hafta toparlanması gerekli mi?
6. Ekipmansız ara basamaklar: duvar → (havlu üstünde) diz şınavı → tam şınav; L2 ekipmansız dikey itme.
7. Hangi zemin hareketleri gerçekten mat ister, hangileri halı/havluyla yapılabilir?
8. Sağlık taraması (PAR-Q+ benzeri) eklenmeli mi?
