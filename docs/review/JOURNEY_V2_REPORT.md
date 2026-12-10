# Exercise Journey V2 — Sonuç raporu

Tarih: 2026-12-11 (hacim dengesi ve uçtan uca test turu eklendi) · Branch: `feat/journey` (yalnızca yerel commit'ler; push, Firebase değişikliği ve yayın **yok**).
Ayrıntılı otomatik tablo: [`journey_v1_vs_v2.md`](journey_v1_vs_v2.md) (`test/review/journey_compare_test.dart` üretir).

## 1. Özet

V2 motoru yeni başlayan yolculuklarda varsayılandır; devam eden V1 yolculukları V1'de kalır (göç yok, geçmiş korunur).
Denetimdeki 23 profil (P01–P23, değiştirilmeden) ve 8 sınır durumu (E01–E08), 7 senaryo × 12 hafta simüle edildi.
Senaryolar sabit kapasiteli **sanal kullanıcı** modelidir; gerçek kullanıcı verisi değildir.

| Metrik | V1 | V2 |
|---|---|---|
| Güvenlik ihlali (diz/bel/zemin/darbe kuralları) | 530 | **0** |
| Tek değişken duyarlılığı (17 girdi) | 6/17 | **16/17** (yalnız "ekipman none→mat": bilinçli, mat yalnız konfor) |
| Hedef ayrışması (kilo/kas/kondisyon en yüksek Jaccard) | 1.00 | 0.80 (bilinçli: yalnız Jaccard için farklılaştırılmadı) |
| Geri bildirim monotonluğu ihlali | 0 | **0** |
| Süre aşımı (> seçilen dk + 30 sn) | 188/1380 | **0/1380** |
| Açıklamasız kısa seans (< %80) | 399/1380 | **0/1380** |
| Aynı aileden iki hareket içeren seans | 0 | 0 |
| Ana hareketin kesintisiz süresi (hf, ort.) | 2.4 | **7.0** |
| S2 hep kolay: 2 kolay seansla ilerleyen profil | 0 | 0 |
| S3 hep zor: toplam basamak ilerlemesi | 444 | **0** |
| S1 normal: toplam basamak ilerlemesi | 444 | 153 (hareket türüne göre eşik) |
| S4 aradan sonra ilk seans hacmi (10/20/35 gün) | 72/75/78 % | 74/75/64 % |
| Düşük kapasitede planlı toparlanma | 103 | 0 (yerine zorluğa tepki: 103) |
| S6 kalıcı dışlanan hareketin geri gelmesi | 275 | **0** |
| S7 düşük enerjide hacmi artan seans | 0/344 | 0/344 |
| 10 dk + çok hedef: açıklama notu | 0/38 | **38/38** |
| Belirsizlik (aynı girdi → farklı çıktı) | 0 | 0 |

## 2. Aşamalar ve commit'ler

| Aşama | Commit | İçerik |
|---|---|---|
| A0 | `73e2f9a` | Regresyon fikstürü, motor arayüzü, V1 adaptörü, karşılaştırma testi |
| A1 | `ff7cc60` | V1 kritik düzeltmeleri, içerikte `family/muscles/sensitive/v2` alanları |
| A2–A4 | `2b55295` | V2 motoru: kapasite (C0–C3), gün tipleri, doz, ilerleme, toparlanma |
| A5 | `388aa31` | Hareket kaydı, tercihler, tarama, değiştirme alanı, plan görünümü, Analytics engeli |
| A6–A8, A10 | `f2202ac` | Değiştirme arayüzü, Bugün satırı, ağrı akışı, tarama arayüzü, TR/EN |
| A11 | `3e2bf85` | Emülatör bulgularının düzeltmesi |
| Hacim | `dedabe1` | Kas eşlemeleri, haftalık hacim sayımı, motorda hacim dengesi |
| Kalite | `c8c9e9c` | Alternatif kalitesi, ağrı/yorgunluk ayrımı, tarama yenileme |
| E2E | `4d311d0`, `4790f4e` | Emülatör bulgularının düzeltmesi ve bu rapor |

A9 (kamera kanıtı): bilinçli olarak **kullanılmıyor**. Doğrulanmamış kamera sayımı hiçbir karara girmiyor (K-35); oynatıcı kaydı yalnızca kullanıcı bildirimi ve tempo ile yazılıyor.

## 3. Haftalık kas grubu hacmi (bu tur)

### 3.1 Sayım kuralı (`volume.dart`, rapor ve motor aynı kuralı kullanır)
- Birincil kas grubu: **1 set**.
- Anlamlı sinerjist: **0,5 set**. Hareket kalıbına göre: yatay itiş → triceps, omuz; dikey itiş → triceps, omuz, göğüs; çekiş → biceps, omuz, sırt; squat/lunge → kalça, ön bacak; menteşe → arka bacak, kalça, ön bacak, sırt.
- Sabitleyici ya da önemsiz katkı (squat'ta gövde, plank'ta omuz gibi): **0**.
- Sayılmayanlar: ısınma, soğuma, mobilite, esneme, kondisyon ve aktivasyon hareketleri (quad set, kısa yay quad, SLR, oturarak marş).
- Gruplar: göğüs, sırt (arka omuz dahil), omuz, biceps, triceps, ön bacak, arka bacak, kalça, baldır, core.

### 3.2 İçerikte düzeltilen kas eşlemeleri (23 hareket)
Eski eşlemeler bazı grupları şişiriyordu. Düzeltilenler:
- Şınav ve itişler: göğüs birincil; triceps ve ön omuz ikincil.
- Omuz press: ön omuz birincil; triceps ve yan omuz ikincil.
- Squat, split squat, reverse lunge: hamstring yanlışlıkla ikincil işaretliydi; kaldırıldı (yalnız adduktor).
- Bulgarian, dambıl lunge, goblet squat, RDL'ler ve dambıl baldır: gereksiz ikinciller kaldırıldı.
- Deadlift: sırt ikincil eklendi. Tek bacak RDL: kalça medius ikincil.

Eski raporda P02'nin "kol 28–37 set" görünmesinin asıl nedeni buydu: ikincil kas tam set sayılıyordu ve eşlemeler fazlaydı.

### 3.3 Hedefler (ACSM 2026 ve güncel direnç antrenmanı literatürü)
- Kas hedefi birincilse haftalık **alt sınır**: C0 4, C1 6, C2 8, C3 10 set. Gelişim fazından sonra +2.
- **Üst sınır**: C0 10, C1 12, C2 16, C3 20 set. Kalça her alt vücut bileşik hareketinde birincil olduğu için sınırı %25 daha geniş.
- Küçük gruplarda (biceps, triceps, baldır, core) alt sınır yarıya, üst sınır dörtte üçe iner.
- Kas ikincil hedefse alt sınır yarıya iner. Kilo ve kondisyon hedefinde alt sınır yoktur, yalnız üst sınır uygulanır.
- Kademe (C0–C3) deneyim, şu anki aktiflik ve geri bildirimden gelir, yani kapasite ve toparlanma hesaba katılır. Herkese aynı set verilmez.

### 3.4 Motor nasıl dengeler
1. Haftanın diğer günleri tahmin edilir.
2. Üst sınırı aşan grup için, açığı olan bir gruba hizmet etmeyen yardımcı hareket çıkarılır ya da seti azaltılır (en az 2). Bu adım yalnız kas birincil hedefken çalışır; kilo ve kondisyonda süre korunur.
3. Alt sınırın altındaki grup için önce o grubu birincil çalıştıran harekete set eklenir. Yetmezse günün bölgesinden (üst gün → üst vücut) uygun aileden hareket eklenir: büyük gruba çok eklemli, küçük gruba tek eklemli.
4. Zorlanan kullanıcıya ve toparlanma haftasında set eklenmez. Devre günlerinde yapı korunur.
5. Seçilen süre ve gün sayısıyla alt sınıra ulaşılamıyorsa, zorlamak yerine önizlemede dürüst bir not çıkar: "Seçtiğin süre ve gün sayısıyla bu hafta şu kas gruplarına önerilen hacmin altında kalıyorsun: göğüs, sırt… Süre ya da gün eklersen program dengelenir; eklemesen de düzenli devam etmek kazanım sağlar."

### 3.5 Önce → sonra (6. hafta, haftalık çalışma seti, S1 senaryosu)
"Önce": düzeltme öncesi V2 motoru, yeni sayım kuralı ve düzeltilmiş içerikle ölçüldü. Böylece fark yalnız motordan gelir.

| Profil | chest | back | shoulders | biceps | triceps | quads | hamstrings | glutes | calves | core |
|---|---|---|---|---|---|---|---|---|---|---|
| P02 (kas) | 7 → **10** | 9 → **12** | 15.5 → **13** | 7.5 → **8.5** | 12.5 → **13.5** | 10 → **11** | 9 → **11** | 22 → **25** | 6 → **6** | 12 → **8** |
| P07 (kas) | 5 → **8** | 8 → **8** | 10.5 → **12** | 4.5 → **4.5** | 8 → **9.5** | 8 → **8** | 5 → **12** | 18 → **25** | 3 → **6** | 4 → **4** |
| P10 | 11 → **12** | 13 → **15** | 5.5 → **6** | 3.5 → **4** | 5.5 → **6** | 25 → **17** | 5 → **4.5** | 39 → **26** | 0 → **2** | 18 → **14** |
| P11 (kas) | 8 → **6** | 8 → **6** | 4 → **3** | 0 → **0** | 4 → **3** | 9 → **6** | 3 → **3** | 17 → **14** | 0 → **0** | 6 → **6** |
| P13 (kas) | 5 → **8** | 8 → **8** | 10.5 → **12** | 4.5 → **4.5** | 8 → **9.5** | 8 → **9** | 7 → **11** | 16 → **21** | 3 → **6** | 4 → **5** |
| P17 (kas) | 13 → **13** | 9 → **10** | 6.5 → **6.5** | 0 → **0** | 6.5 → **6.5** | 13 → **12** | 4.5 → **6.5** | 22 → **21** | 0 → **0** | 10 → **10** |
| P20 (kas) | 7 → **10** | 9 → **10** | 3.5 → **5** | 1 → **0** | 3.5 → **5** | 10 → **9** | 2.5 → **12.5** | 18 → **24** | 0 → **0** | 8 → **4** |
| P21 (kas) | 7 → **7** | 2 → **3** | 3.5 → **3.5** | 0 → **0** | 3.5 → **3.5** | 10 → **8** | 3 → **3** | 16 → **14** | 0 → **0** | 2 → **2** |
| P22 (kas) | 4 → **3** | 2 → **3** | 2 → **1.5** | 0 → **0** | 2 → **1.5** | 4 → **4** | 0 → **0** | 4 → **4** | 0 → **0** | 0 → **0** |
| P23 | 10 → **12** | 12 → **14** | 5 → **6** | 3 → **4** | 5 → **6** | 20 → **15** | 4.5 → **4** | 31 → **23** | 0 → **2** | 14 → **10** |
| E01 (kas) | 9 → **9** | 9 → **9** | 4.5 → **4.5** | 0 → **0** | 4.5 → **4.5** | 9 → **6** | 9 → **4** | 20 → **10** | 0 → **3** | 11 → **0** |
| E02 (kas) | 7 → **10** | 11 → **11** | 16.5 → **17** | 8 → **8.5** | 13 → **14** | 11 → **11** | 6 → **11** | 23 → **27** | 6 → **6** | 12 → **12** |
| E03 (kas) | 4 → **4** | 2 → **2** | 2 → **2** | 0 → **0** | 2 → **2** | 4 → **4** | 1 → **1** | 6 → **6** | 0 → **0** | 0 → **0** |
| E04 (kas) | 3 → **3** | 10 → **10** | 1.5 → **1.5** | 2.5 → **2.5** | 1.5 → **1.5** | 7 → **7** | 3 → **3** | 13 → **13** | 0 → **0** | 6 → **6** |
| E06 (kas) | 9 → **9** | 9 → **9** | 7.5 → **7.5** | 3 → **3** | 6 → **6** | 12 → **12** | 9 → **9** | 23 → **23** | 0 → **0** | 8 → **8** |
| E08 (kas) | 7 → **10** | 8 → **10** | 3.5 → **5** | 2 → **2.5** | 3.5 → **5** | 9 → **10** | 5 → **8** | 21 → **21** | 5 → **2** | 0 → **4** |

Okuma:
- **P02** (kas, dambıl, 4×45 dk): göğüs 7 → 10, sırt 9 → 12, arka bacak 9 → 11; omuz 15,5 → 13. Göğüs artık omzun gerisinde değil.
- **P07, P13, E02, E08** (kas): göğüs, arka bacak ve baldır yükseldi; hiçbir grup üst sınırı aşmıyor.
- **P20** (kas, ileri yaş): arka bacak 2,5 → 12,5. Eskiden menteşe hareketi neredeyse yoktu.
- **P10, P23** (kondisyon / kilo): ön bacak 25 → 17, kalça 39 → 26 (vücut ağırlığı, 6 gün). Eski hali toparlanma açısından fazlaydı.
- **P11, P21, P22, E01, E03** (temkinli, düşük kapasite, 10 dk ya da diz hassas): düşük kalması bilinçli. Not bunu açıklıyor. Bu kullanıcılara hacim zorlanmaz.
- **Core:** kesme adımı core yuvasını artık hiç çıkarmıyor (E01'de core 0 hatası düzeltildi).

### 3.6 Gerçek program örneği: P02, 2. hafta (önce → sonra)
```
Üst A   önce: floor press 3×12, row 3×11/t, shoulder press 3×12, reverse fly 3×14, curl 2×13, triceps ext 2×12, lateral raise 2×14, bird dog
        sonra: floor press 4×12, row 4×11/t, shoulder press 3×12, reverse fly 2×14, curl 2×13, triceps ext 2×12, lateral raise 2×14, bird dog
Alt A   önce: goblet squat 3×11, RDL 3×12, reverse lunge 3×10/t, calf raise 2×18, hip abduction 2×14, plank, bird dog · 35 dk + "kısa" notu
        sonra: goblet squat 4×11, RDL 4×12, reverse lunge 3×10/t, calf raise 3×18, hip abduction 2×14, plank, bird dog · 39 dk, not yok
Alt B   önce: RDL 3×12, reverse lunge 3×10/t, tek bacak köprü 3×11/t, calf raise 2×20, quad set 2×12, shoulder tap, plank
        sonra: RDL 4×12, reverse lunge 4×10/t, tek bacak köprü 3×11/t, calf raise 3×20, shoulder tap, plank
```
Değişenler:
- Çok eklemli ana hareketler set kazandı.
- Düzenli antrenman yapan kullanıcıya diz rehabilitasyon aktivasyonu (quad set) artık gelmiyor. Bu hareketler yalnız diz hassasiyeti, C0 ya da temkinli modda var.
- Seans seçilen süreyi dolduruyor.
- Sıralama aynı: çok eklemli → yardımcı → core.

## 4. Güvenlik doğrulaması

### 4.1 V1'deki 530 ihlal neden çıktı (önceki denetimde 0'dı)
Güvenlik kuralları gevşetilmedi. Ölçüm **genişletildi**:

| | Önceki denetim | Bu karşılaştırma |
|---|---|---|
| Kapsam | 23 profil × 6 kontrol günü = 138 seans, yalnız normal senaryo | 31 profil (23 + 8 sınır) × 7 senaryo × 12 hafta |
| Kurallar | ekipman, tercih, zıplama, zemin | aynıları + **"diz başlangıç"** (diz hassasında ilk 4 haftada derin squat, sumo, skater yok) + bel yasaklı listesi + temel fazda zıplama + yeni başlayana seviye |

Yeni ölçümde V1'in 530 ihlalinin **tamamı** "diz başlangıç" kuralından geliyor. Dağılım: P08 84, P14 41, P17 111, P18 26, P22 77, E01 110, E05 81. Örnekler: `squat`, `sumo_squat`, `skater_step`.

Bu kural önceki denetimde öneri olarak duruyordu ("diz hassasında squat/skater `[FİZYO]`") ama ölçülmüyordu. Önceki dört kuralla bugün yeniden ölçüldüğünde V1 yine **0** ihlal veriyor.

V1 ve V2, `test/review/metrics.dart` içindeki aynı `safetyViolations` fonksiyonuyla, aynı profil, senaryo ve haftalarla ölçülüyor. V2: **0**.

### 4.2 Kurallar
- **Diz:** başlangıçta derin squat, sumo, lunge, skater ve yüksek darbe yok. Quad set, kısa yay quad, SLR, oturarak diz açma, köprü, kalça abdüksiyonu ve destekli hareketler var. `later` hareketleri en erken max(4 hf, temel dönem) sonra ve yakın zamanda diz rahatsızlığı yoksa açılıyor.
- **Bel:** ağır ve zorlayıcı hareketler süzülüyor; aynı kural bel için de geçerli.
- **Tarama (8 soru):**
  - Ciddi cevaplar (kalp, göğüs ağrısı, baş dönmesi, yalnız gözetimli): seanslar kullanıcı "sağlık profesyoneli onayladı" beyanını verene kadar kapalı. Sonra muhafazakâr modda açılıyor: seviye 1, darbe yok, temel dönem +2 hafta.
  - Diğer evetler: muhafazakâr mod.
  - Kullanıcı C0'a düşürülmüyor; seviye kapasiteye göre korunuyor, yalnız artış yavaşlıyor.
- **Seans içi ağrı:** hareket durur. İki yol var:
  - Ciddi belirti (göğüs ağrısı, nefes darlığı, baş dönmesi, çarpıntı, keskin ya da yayılan ağrı): seans güvenlik mesajıyla biter (112 yönlendirmesi).
  - Olağan zorlanma: başka aileden ve daha zor olmayan en fazla 3 alternatif önerilir, ya da hareket çıkarılır.
  - 14 gün içinde 2 rahatsızlık bildirilen aile duraklatılır.
- **Hiçbir yuva zorla doldurulmaz:** güvenli seçenek yoksa yuva atlanır ve `slotSkipped` notu gösterilir.

## 5. Değiştirme (swap) senaryoları

| Senaryo | Sonuç | Kanıt |
|---|---|---|
| Önizlemede değiştir, yalnız bugün | Doz yeniden hesaplanır, süre sınırı korunur, `adaptedFrom` kaydı | birim testi + emülatör |
| Bundan sonra tercih et | Gelecek seanslarda yeni hareket gelir | birim testi |
| Daha sık göster | Puan +0.75 | motor |
| Programlardan çıkar | Hareket bir daha üretilmez (S6: 0 geri gelme) | birim testi + S6 |
| Bugün atla / güvenli seçenek yok | Yuva boş kalır, dolgu yok | birim testi + emülatör ("Bugün atla" tek yol) |
| Tercihleri sıfırla | Program varsayılana döner | birim testi |
| Seans içinde değiştir | Duraklatma menüsünde "Hareketi değiştir" (yalnız ana bölüm); yeni hareketle devam | birim testi + **emülatör** |
| Ağrı sonrası alternatif | Aynı aile ve daha zor seviye hariç | birim testi + emülatör |
| Orijinale geri dönüş | "Yerine" notu kalkar | birim testi + emülatör (bu turda düzeltildi) |

Puanlama şu ölçütleri kullanır:
- birincil ve ikincil kas örtüşmesi
- hareket kalıbı ve aile
- seanstaki rol
- seviye farkı (daha zor olana ek ceza)
- yüklü ekipman uyumu
- "daha sık" tercihi
- seanstaki kas yığılması
- **haftalık hacim (bu tur):** üst sınırdaki gruba −1, kas hedefinde alt sınırın altındaki gruba +0,3. Değiştirmeden sonra seans yeniden üretildiğinde hafta yeniden dengelenir.

**Alternatiflerin ilgisi (bu tur):**
- Isınma, soğuma ve mobilitede alternatif **aynı tipten** (mobilite ↔ mobilite, kardiyo ↔ kardiyo, esneme ↔ esneme) ve **aynı bölgeden** olmak zorunda. Yoksa öneri çıkmaz ve hareket çıkarılabilir. Çene içe çekme yerine ayak bileği artık önerilmiyor (test var).
- Ana bölümde ortak birincil kas ya da aynı aile gerekiyor. Kaslar ortak değilse yalnız aynı çok eklemli kalıp ve aynı bölge kabul edilir. Emülatörde baldır kaldırma için biceps curl, lateral raise, hammer curl ve kickback öneriliyordu; artık yalnız "calf raise" geliyor.
- Güvenlik filtresi gevşetilmedi: alternatifler aynı `safe()` ve seviye sınırından geçiyor.

**Ağrı ile yorgunluk ayrımı:** ağrı sayfasında yeni bir not var: "Kaslarda yanma, yorgunluk ve nefes nefese kalmak normaldir; bu ağrı değildir. Zorlandıysan 'Daha kolay' ya da 'Atla' yeter; bu seçimler sağlık kaydı oluşturmaz." Zorluk geri bildirimi (kolay/uygun/zor) ve "Atla" rahatsızlık kaydı üretmez. Aile duraklatma yalnız ağrı sayfasından gelir.

İlk 5 seçenek gösterilir; "Tüm uygun hareketleri gör" listenin tamamını açar.

## 6. Veri ve geçmiş

- **Hesap yedeği:** `journey.engine`, hareket kaydı (`xlog`, en fazla 600) ve tercihler (`xprefs`) yazılır.
- **Yalnızca cihazda kalanlar:** rahatsızlık işareti ve tarama sonucu yedeğe yazılmaz; hesaptan geri yüklemede silinmez (test edildi).
- **Birleştirme:** `xlog` birleşir; `xprefs` için yenisi geçerli olur (test edildi).
- **V1/V2 yedek uyumu (test edildi):** V1 yedeği ile V2 cihazı birleşince ayarı yeni olan taraf yolculuğu belirler. Geçmiş, tamamlanan sayısı ve hareket kaydı kaybolmaz.
- **Tarama sonucu cihazda yoksa** (yeni cihaz, hesap değişikliği, yedekten geri yükleme): V2 seansları açılmaz. Önizleme "Kısa kontrolü yap" ile 8 soruyu yeniden sorar. Güvenlik kısıtları sessizce düşmez (birim testi + emülatör).
- **Analytics:** tarama, rahatsızlık, yük ve tercih anahtarları engellenir (test edildi). Mevcut olay parametreleri etkilenmedi.
- **Kayıtlar:** mevcut seans geçmişi, yedekler ve branch'ler değişmedi.

## 7. Metinler

TR ve EN tam. DE ve ES, projedeki kural gereği yeni özelliklerde İngilizce; dört dosyada anahtar kümeleri eşit (test edildi).

## 8. Emülatör testi (Pixel 9 Pro, API 36, debug)

### İlk tur (A11)
- V1 yolculuğu V1 açıldı; V2 kuruldu; tarama, kilit, önizleme, değiştirme ve ağrı sayfası çalıştı.
- Dört hata düzeltildi: soğuk açılışta boş seans, ısınmada değiştirme simgesi, kilitte uzunluk/kalori, onboarding özetinde tarama.

### Bu tur: uçtan uca (uygulama verisi silinerek sıfırdan)
| Senaryo | Sonuç |
|---|---|
| Sıfırdan onboarding (kas, düzenli, 4 gün × 20 dk, dambıl + mat) | ✅ V2 yolculuğu kuruldu (`engine: v2`, tarama `clear` cihazda) |
| Önizlemede hacim notu | ✅ "göğüs, sırt, ön bacak, arka bacak önerilen hacmin altında…" çevrilmiş olarak |
| Önizlemede değiştir (floor press → push-up) | ✅ alternatifler yalnız göğüs itişi |
| Seans içinde değiştir ve yeni hareketle devam | ✅ |
| Hareketi atla (dambıl row) | ✅ |
| Ağrı sayfası | ✅ yorgunluk notu görünür; "Try instead: Lateral raise" önerisi |
| Tam seans | ✅ "Session complete", geçmişe yazıldı (1/4). 45 sn altı çalışma kaydedilmiyor (mevcut kural, doğrulandı) |
| Hareket bazında kolay/uygun/zor | ✅ cihazda `e: easy/hard` olarak kayıtlı |
| Dambıl ağırlığı | ✅ `kg: 8.0` kayıtlı |
| Kalıcı tercih ("Prefer this from now on") | ✅ `xprefs.p` kaydı; plan hemen değişti |
| İkinci seans (alt vücut) tamamlandı | ✅ 2/4 |
| Sonraki seans önceki performansa göre | ✅ floor press (kolay) 2×10 → 2×11, shoulder press (zor) 10 → 9 tekrar |
| Uygulamayı tamamen kapat/aç (force-stop, yeniden kurulum) | ✅ geçmiş, yolculuk, kayıtlar ve tercihler korundu |
| Tarama sonucu silindi (geri yükleme benzetimi) | ✅ seans kilitli, "Kısa kontrolü yap" çıktı |
| Kontrolde kalp sorusu "Evet", onay yok | ✅ seans kapalı kaldı |
| "Onay aldım" | ✅ temkinli modda açıldı ("güvenli seçenek olmayan 1 hareket zorlanmadı" notu) |

Bu turda bulunan ve düzeltilen hatalar:
1. Orijinal harekete geri dönünce "Instead of Dumbbell floor press" notu kalıyordu (oynatıcı ve önizleme).
2. kg alanı boşken etiketsiz bir çizgiydi (`suffix` yalnız odakta görünüyor). Artık "kg" ipucu ve son ağırlık görünüyor.
3. Ana bölümde ilgisiz alternatifler: baldır yerine biceps, lateral raise, kickback.
4. Kesme adımı core yuvasını tamamen çıkarabiliyordu (E01 core 0).

Yapılmayanlar: satın alma, çıkış, hesap silme, hesap oluşturma ("Geliştirici: şimdilik atla" kullanıldı). Canlı Firebase'e dokunulmadı.

Gözlemlenen, bu turda değiştirilmeyenler:
- Ana ekran kartı "5 moves" diyor, önizleme "7 moves" (ısınma ve soğuma dahil). Tutarsız görünüyor.
- "1 moves adapted…" (EN çoğul eki).
- Plan şemasında "Foun…" kısalıyor.
- Dambıl row görselinde sehpa var; kullanıcının sehpası olmayabilir.
- Temkinli modda "Intensity +10%" çipi de görünüyor (genel yoğunluk ayarı; çelişkili görünebilir).

## 9. Bilinen sınırlar ve öneriler

1. **Hacim dengesi:** çözüldü (bölüm 3). Kalan: kısa sürede (10–20 dk) ya da 2–3 günde kas hedefinin alt sınırına ulaşılamıyor. Bu zorlanmıyor, notla açıklanıyor.
2. **Hedef ayrışması 0.80:** kilo ↔ kas aynı hafta şablonunu paylaşıyor; doz ve sıra farklı.
3. **Ağrıda alternatif:** çözüldü (aynı tip ve aynı bölge zorunlu).
4. **Isınma ve soğumada ağrı bildirimi** kayda geçmiyor (yalnızca ana bölüm). Bilinçli: aile duraklatma ana hareketler içindir.
5. **Yüksek frekanslı kondisyon (P10, 6 gün):** haftalık kalça üst sınırı ek setleri durdurduğu için bazı seanslar 30/45 dk kalıyor (not gösteriliyor). Kalan süre ek kondisyon ya da mobiliteyle doldurulmuyor. Fizyoterapist kararı gerekiyor: sınır mı esnesin, süre mi dolsun?
6. **Tek varyantlı yuvalar:** lying triceps extension, lateral raise ve calf raise birçok profilde 12 hafta aynı kalıyor. Ana hareketler bilinçli olarak sabit (ilerleme ölçümü için). Yardımcılarda içerikte aynı seviyede varyant yok. Çeşitlilik için ana hareketler değiştirilmedi; içerik eklenmesi önerilir.
7. **AI Coach doğrulaması:** ayrı aşamaya bırakıldı.

## 10. Onayını bekleyen konular (güvenli varsayılanlarla kapalı ya da muhafazakâr)

- **Sağlık verisi saklama:** tarama sonucu ve rahatsızlık işaretleri yalnızca cihazda. Hesapta saklama, açık rıza ve hukuki inceleme olmadan açılmamalı.
- **Klinik eşikler:**
  - 14 günde 2 bildirimle aile duraklatma
  - temel dönem süreleri
  - toparlanma aralığı
  - aradan dönüş oranları

  haftalık hacim alt ve üst sınırları (`volume.dart`)

  ACSM 2026 ile uyumlu muhafazakâr varsayılanlar; fizyoterapist gözüyle son kontrol önerilir (`clinical_rules.dart` tek dosya).
- **Yasal kapsam:** metinler "wellness, tıbbi tavsiye değil" çerçevesinde; mağaza açıklamasıyla uyumu yayından önce kontrol edilmeli.
