# Exercise Journey V2 — Geliştirme Planı

> Durum: **taslak, karar bekliyor.** Uygulama kodunda henüz değişiklik yapılmadı.
> Dayanak: `docs/review/evenly_exercise_journey_audit.md` (D1–D20) ve koddan yeniden doğrulanmış mevcut yapı.
> Klinik kural ve eşiklerin hepsi **Bölüm 9**'da, fizyoterapist onayına sunulmuştur. Plandaki sayılar `[K-xx]` etiketiyle o bölüme bağlanır ve onay gelmeden kodda sabitlenmez.

---

## İçindekiler

1. Amaç, ilkeler ve kapsam dışı
2. Korunacak mevcut mekanizmalar
3. Hedef mimari
4. Tasarım: 14 konu
5. Veri modeli değişiklikleri
6. Uygulama aşamaları (dosyalar, bağımlılıklar, kabul kriterleri, testler)
7. Regresyon ve V1/V2 karşılaştırma sistemi
8. Minimal UI eklemeleri
9. **Klinik kararlar — fizyoterapist onayı gerekenler**
10. Gizlilik, KVKK ve veri güvenliği
11. Riskler ve açık sorular

---

## 1. Amaç, ilkeler ve kapsam dışı

**Amaç.** Bugünkü sistem programı kişiye göre *üretmiyor*, kişinin seçimlerine göre *filtreliyor*. Denetimde 17 tek değişkenli karşılaştırmanın 7'sinde program hiç değişmedi. Geri bildirim ters etki yapıyor, ilerleme yalnızca takvime bağlı. V2'nin hedefleri:

- hedefe özgü bir haftalık yapı kurmak,
- başlangıç kapasitesini doğru tahmin etmek,
- hareket aileleri içinde güvenli basamaklarla ilerlemek,
- hareket bazlı performansa göre uyum sağlamak.

**Tasarım ilkeleri**

| # | İlke | Sonuç |
|---|---|---|
| İ1 | **Deterministik kalır.** Aynı profil, aynı plan anlık görüntüsü, aynı performans kaydı ve aynı tarih her zaman aynı seansı verir. | Test edilebilirlik, hesap birleştirme ve geri alma bozulmaz. |
| İ2 | **Çeşitlilik ≠ kişiselleştirme.** Ana hareketler bir mezosiklus boyunca (3–4 hafta `[K-12]`) sabit kalır. Yalnızca yardımcı ve bitiriş hareketleri döner. | Motor öğrenme ve progresif yüklenme için tekrar korunur. |
| İ3 | **İlerleme çoklu ölçüte bağlıdır.** "İki kez kolay" tek başına seviye atlatmaz. Tamamlanan tekrar ve set, minimum maruziyet, zor/rahatsızlık bildiriminin olmaması ve faz tavanı birlikte aranır (§4.8). | Erken ve güvensiz sıçrama önlenir. |
| İ4 | **Güvenlik filtresi en üstte.** Ekipmanı kullandırmak, seviye tavanını veya tercih filtresini hiçbir zaman gevşetmez. Eksik ihtiyaç içerikle kapatılır: düşük seviyeli yüklü varyantlar. | D3 güvenliği bozmadan çözülür. |
| İ5 | **Süre bir üst sınırdır, doldurulacak kota değildir.** Hedefle ilgili içerik bittiyse seans kısa biter ve bu kullanıcıya dürüstçe söylenir. | D6 (dolgu) kökten kapanır. |
| İ6 | **Yaş tek başına kapasite girdisi değildir.** Kapasite deneyim, mevcut aktivite ve ölçülen testten gelir. | Kullanıcının isteği. |
| İ7 | **Kamera verisi, doğruluğu kanıtlanana kadar karar vermez.** Yalnızca `CameraStatus.validated` hareketlerde ve yalnızca destekleyici kanıt olarak kullanılır. | Kullanıcının isteği. |
| İ8 | **V1 bozulmadan V2 yanında yaşar.** Motor sürümü bayrakla seçilir. V1 hem geri dönüş yolu hem karşılaştırma ölçütüdür. | Güvenli yayılım. |

**Kapsam dışı**

- Görsel yeniden tasarım. Yalnızca §8'deki minimal eklemeler yapılır.
- Yeni hareket video ve görselleri (ChatGPT görsel akışı ayrı yürür).
- Beslenme ve kalori hedefi.
- Çok haftalık özel program kurucu (backlog'da).
- Mağaza yayını, deployment, canlı Firebase kural değişikliği. Bunlar ayrı onay gerektirir (§10).

---

## 2. Korunacak mevcut mekanizmalar

V2 bunları **yeniden yazmaz**: ya olduğu gibi kullanır ya da genişletir.

| Mekanizma | Yer | V2'de kullanımı |
|---|---|---|
| `MovementPattern` (16 kalıp) ve yuva kavramı (`Slot`) | `body_models.dart`, `journey_session_builder.dart` | Yuvalar korunur; yuvaya **aile** ve **rol** bilgisi eklenir. |
| Faz iskeleti (Temel → Gelişim → Güçlenme → Sürdürme), `PhaseSpan` | `journey.dart` | Korunur. Faz geçişine kontrol testi ve performans kapısı eklenir. |
| `SessionBuilder.conflicts` / `resolve` güvenlik filtresi (ekipman, `avoidFor`, zıplama, zemin) ve `adaptations` uyarlamaları | `session_builder.dart` | Aynen korunur; V2 seçiminden **önce ve sonra** çağrılır. `hasEquipment` yalnızca "zorunlu ekipman" anlamını taşıyacak şekilde içerikle düzeltilir (§4.4). |
| `noImpact` (Temel fazda yeni başlayana zıplama yok) | `journey_session_builder.dart` | Korunur; klinik bölüme bağlanır `[K-21]`. |
| `BuiltSession` / `BuiltItem` / `durationOf` süre hesabı | `session_builder.dart` | Oynatıcı, önizleme, enerji ve özet ekranları değişmeden çalışır. V2 aynı tipi üretir. |
| `SessionPlayerController` (`makeEasier`, `skipItem`, kamera tekrar sayımı) | `session_player_controller.dart` | Korunur. Hareket değiştirme ve hareket bazlı kayıt buraya olay olarak eklenir. |
| Kontrol testleri (`CheckTest`, `CheckpointResult`, `Checkpoints.compare`, şınav varyasyonu karşılaştırma kuralı) | `checkpoint.dart` | Korunur; sonuçlar ilk kez **programa girdi** olur (§4.10). |
| `Effort` (kolay/uygun/zor) seans sonu sorusu | `body_state.dart` | Korunur. Anlamı düzeltilir (D1) ve hareket bazlı kayıtla birleştirilir. |
| `comebackStep` ara verme kuralı | `coach_messages.dart` | Koç mesajı aynı kalır. Program etkisi §4.10'daki kademeli kurala taşınır. |
| Enerji tahmini (`EnergyEstimate`) | `energy.dart` | Değişmez. |
| Hesap yedeği ve birleştirme (sayaç "en büyüğü alır", `journeyFrom`) | `evenly_backup_merge.dart`, `evenly_cloud_backup.dart` | Yeni alanlar aynı belgeye, aynı birleştirme diliyle eklenir (§5.6). |
| `CameraStatus` ve `RepSource` ayrımı | `body_models.dart`, `coach_history.dart` | V2'nin kamera kanıt katmanının temeli (§4.13). |
| Denetim düzeneği: 23 profil, 17 karşılaştırma | `test/review/journey_audit_test.dart` | Değerleri değişmeden ortak fikstüre taşınır ve regresyon testi olur (§7). |

---

## 3. Hedef mimari

```
Onboarding profili ─┐
Kontrol testi (0. hf)┼─► [1] Kapasite tahmini ──► [2] Hedef karışımı ──► [3] Haftalık yapı (plan anlık görüntüsü)
Tarama sonucu ──────┘                                                            │
                                                                                 ▼
Performans kaydı ──► [8] Aile durumu / progresyon ──► [4] Seans kompozitörü ◄── [12] Günün uyarlaması
Kamera kanıtı (yalnız validated) ─┘                     │  (yuva → aile → basamak → doz → sıra → ısınma)
Kalıcı/geçici hareket tercihleri ───────────────────────┘
                                                        ▼
                                          [7] Süreye sığdırma (dolgusuz)
                                                        ▼
                              Güvenlik filtresi (mevcut conflicts/resolve) ──► BuiltSession (mevcut tip)
```

**Yeni modüller.** Hepsi saf Dart'tır; arayüz ve kayıt bilmez. Dizin: `lib/features/body/domain/journey_v2/`.

| Dosya | Sorumluluk |
|---|---|
| `capacity.dart` | Deneyim, aktif gün ve test sonucundan başlangıç kapasite kademesi (C0–C3) ve çelişki çözümü. |
| `goal_mix.dart` | Birincil, ikincil ve üçüncül hedefin haftalık bütçesi ve blok yerleşimi. |
| `week_structure.dart` | Hedef × gün sayısı → gün tipleri; her gün tipinin yuva listesi ve rolleri. |
| `families.dart` | Hareket aileleri, merdiven basamakları, ekipman izleri; doğrulama. |
| `dose.dart` | Hedef ve faza göre tekrar aralığı, set, dinlenme, tempo ve iş:dinlenme oranı. |
| `composer.dart` | Yuvayı aileyle, aileyi basamakla doldurma; sıralama, ısınma ve soğuma. |
| `time_fit.dart` | Dolgusuz süreye sığdırma. |
| `performance.dart` | Hareket bazlı kayıt tipleri ve aile durumu türetme. |
| `progression.dart` | İlerleme ve gerileme kararları (çoklu ölçüt). |
| `readiness.dart` | Günlük enerji, süre ve ekipman uyarlaması. |
| `recovery.dart` | Ara verme, uyarlanabilir toparlanma, kontrol testi kapıları. |
| `coach_evidence.dart` | Kamera verisini doğrulanmış/kanıt değeri taşıyan girdiye çevirme. |
| `screening.dart` | Uygunluk taraması sonucu → muhafazakâr mod kısıtları. |
| `engine.dart` | `JourneyEngine` arayüzü; V1 adaptörü ve V2 uygulaması. |

`body_common.dart` içindeki `buildJourneySession`, motor sürümüne göre V1 veya V2'yi çağıran ince bir dağıtıcı olur. Arayüz ekranları aynı `BuiltSession`'ı almaya devam eder.

---

## 4. Tasarım: 14 konu

### 4.1 Altı hedefin haftalık yapısı, dozu ve progresyonu

Bugün kilo, kas ve kondisyon aynı şablonu kullanıyor (D5). V2'de her hedefin kendi **gün tipleri**, **doz profili** ve **ilerleme ekseni** var. Aşağıdaki sayılar önerilen varsayılandır; hepsi `[K]` onayına bağlıdır.

| Hedef | Haftalık yapı (3 gün örneği) | Doz profili | Dinlenme | Yoğunluk ölçüsü | İlerleme sırası |
|---|---|---|---|---|---|
| **Kas (buildMuscle)** | Tüm vücut A / B / A (2 gün: A/B; 4 gün: üst/alt × 2). Her kas grubu haftada ≥2 kez. | 6–15 tekrar (vücut ağırlığında 8–20 `[K-03]`), 2–4 set, kas grubu başına haftalık set hedefi `[K-02]` | Büyük çok eklemli 60–120 sn, yardımcı 45–60 sn `[K-04]` | Tükenmeye kalan tekrar (RIR) 1–3 `[K-05]` | Tekrar aralığının tepesi → set (haftalık hacim) → ağırlık veya zor basamak |
| **Kilo verme (loseWeight)** | 2 kuvvet (tüm vücut) + 1 düşük darbeli interval/devre. 4+ günde ek bir hafif kondisyon günü. | Kuvvet 10–15 tekrar, 2–3 set. Kondisyon: toplam iş süresi. | Kuvvet 45–60 sn; devre 15–30 sn | RPE 5–7 (konuşabilir/zorlanır) `[K-06]` | Seans yoğunluğu (aynı sürede daha çok iş) → toplam iş süresi → basamak. Kas kaybını önlemek için kuvvet hacmi korunur. |
| **Kondisyon (conditioning)** | Interval günü + karışık devre günü + 1 kuvvet destek günü. | İş:dinlenme 1:2 → 1:1 → 2:1 `[K-07]`; toplam iş 6 → 15 dk | Oranla belirlenir | RPE 6–8 | Oran → toplam iş süresi → hareket karmaşıklığı/darbe (yalnızca tercih izin verirse) |
| **Duruş (posture)** | Sırt/kürek (çekiş + kürek kontrolü) + core/kalça + torakal mobilite. Haftada 3+ kısa maruziyet uygundur. | 12–20 tekrar veya 20–45 sn tutma, 2–3 set | 30–45 sn | RPE 4–6, kontrol öncelikli | Tutma süresi/tekrar → basamak (ör. bant/ağırlık eklenmesi). Çekiş hacmi itişin ≥1 katı `[K-08]`. |
| **Esneklik (flexibility)** | Mobilite akışı + statik esneme + aktif son açıklık kontrolü. En az 3, ideali 5+ gün. | Kas başına seansta toplam ~60 sn statik `[K-09]`; mobilite 6–10 kontrollü tekrar | Minimal | Gerim hissi, ağrı yok | Tutma süresi → açıklık → aktif kontrol basamağı |
| **Denge (balance)** | Denge bloğu her güne (ısınmada veya ana blokta başta) + alt ekstremite kuvveti. | Görev başına 20–45 sn × 2–4 `[K-10]` | 15–30 sn | Görev zorluğu | Destek yüzeyi daralır → göz/baş hareketi eklenir → dinamik görev → tek bacak + dış yük |

**Uygulama.**

- `DayFocus` enum'ı korunur ve hedefe özgü yeni gün tipleriyle genişletilir: `strengthA`, `strengthB`, `intervals`, `circuit`, `postureStrength`, `mobilityLong`, `balanceDynamic` vb.
- Eski değerler V1 için kalır.
- Her gün tipinin yuvaları `week_structure.dart`'ta **rol** taşır: `primary`, `secondary`, `accessory`, `skill`, `conditioning`, `mobility`.
- Doz rolden ve hedeften gelir (`dose.dart`); bugünkü gibi tek bir faz çarpanından gelmez.
- Faz yükü tablosu (`_load`) hedef bazına taşınır. Temel faz yine düşük hacimli ve teknik öncelikli kalır.

### 4.2 Birincil, ikincil ve üçüncül hedeflerin dağıtımı

Bugün ikincil hedefin neredeyse hiç etkisi yok (D4). V2'de hedefler **haftalık bütçe** olarak dağıtılır; her seansa rastgele eklenmez.

- **Bütçe.** Birincil ~%60–70, ikincil ~%20–30, üçüncül ~%10 `[K-11]`. Bütçe dakika ve ilgili kalıp set sayısı olarak hesaplanır.
- **Yerleşim stratejisi** (öncelik sırasıyla):
  1. **Uyumlu yerleştirme:** ikincil hedef, birincilin gün tiplerinde doğal bir yuvayı güçlendirir. Kas + duruş → çekiş yuvası öncelikli ve itiş:çekiş dengesi.
  2. **Isınma/soğuma entegrasyonu:** esneklik ikincilse soğuma uzar; denge ikincilse alt vücut günlerinin ısınmasına denge görevi eklenir.
  3. **Blok:** 5–8 dk'lık hedef bloğu, haftada 1–2 uyumlu güne konur (kondisyon ikincilse kuvvet gününün sonuna kısa interval).
  4. **Ayrı gün:** gün sayısı ≥4 ise ikincil hedefe bir gün ayrılabilir.
- **Uyum matrisi** (`goal_mix.dart`), hangi hedef çiftinin hangi stratejiyle birleşeceğini tanımlar. Örnekler:
  - **Kas + kondisyon:** interferans riski var. Kondisyon düşük darbeli olur, ya kuvvetten sonra ya ayrı güne konur `[K-13]`.
  - **Kilo + kas:** kuvvet hacmi korunur, kondisyon yoğunluğu artar.
  - **Duruş + esneklik:** torakal mobilite ortak bloğu kullanılır.
- **Doğrulama kuralı.** Haftalık planın, her seçili hedef için en az bir "anlamlı maruziyet"i olmalıdır; asgari değerler `[K-11]`'dedir. Yoksa plan üretimi test ortamında başarısız sayılır.
- **Sıra önemli kalır.** Onboarding'deki sıra öncelik sırasıdır. UI değişmez; yalnızca bu bilginin kullanıldığı ekranda bir satırla açıklanır.

### 4.3 Deneyim, mevcut aktivite ve başlangıç kapasitesi

Bugün `activeDays` hiç kullanılmıyor; newcomer ile returning de birebir aynı programı alıyor (D4). V2'de üç girdi tek bir **kapasite kademesine** dönüşür:

| Kademe | Tanım (öneri `[K-14]`) | Etki |
|---|---|---|
| **C0** | newcomer + 0 aktif gün | Temel faz 4 hf; başlangıç basamağı 1; haftalık hacim alt sınırda; Temel fazda zıplama yok. |
| **C1** | newcomer + 1–2 gün, **veya** returning + 0 gün | Temel faz 3–4 hf; basamak 1; hacim alt-orta. |
| **C2** | returning + 1–2+ gün, **veya** regular + 0–1 gün (çelişki: aşağıya çekilir) | Temel faz 2–3 hf; basamak 1–2 (aileye göre); hacim orta. |
| **C3** | regular + 3+ gün | Temel faz 2 hf; basamak 2; hacim orta-üst. |

- **Çelişkiler.**
  - "regular ama hareketsiz" (P22) bir kademe aşağı çekilir: "eskiden düzenliydi" yorumu yapılır.
  - "newcomer ama 3+ gün aktif" (P23) hacimde bir kademe yukarı alınır. **Beceri basamağı ise yükseltilmez**; teknik öğrenilmeden zor varyant verilmez.
- **0. hafta kontrol testi kapasiteyi aile bazında ince ayarlar.**
  - Şınav testi → itiş ailesinin başlangıç basamağı
  - 30 sn otur-kalk → çömelme ailesi
  - Plank → anti-ekstansiyon ailesi
  - Tek bacak duruş → denge ailesi

  Eşikler `[K-15]`'te. Test atlanırsa kademe varsayılanı kullanılır.
- **Yaş** kapasiteye girmez (İ6). Yalnızca enerji tahmininde ve, onaylanırsa, tarama sorularında kullanılır.
- Kademe, plan anlık görüntüsüne yazılır (§4.10, D17). Kontrol testleri ve performans onu sonradan günceller.

### 4.4 Zorunlu ekipman, önerilen ekipman ve gerekli ortam

Bugün `mat`, `chair` ve `wall` tek listede, hepsi "zorunlu" anlamında (D2). V2'de hareket verisi üç alana ayrılır:

| Alan | Anlam | Filtre davranışı |
|---|---|---|
| `equipment` (mevcut alan, anlamı daralır) | **Zorunlu:** olmadan hareket yapılamaz ya da güvenli değildir (dambıl, halter, bant, sağlam sandalye). | Kullanıcıda yoksa hareket elenir (mevcut `hasEquipment`). |
| `recommended` (yeni) | **Önerilen:** konfor veya koruma sağlar (mat). | Elemez. Önizlemede "Mat önerilir; yoksa katlanmış havlu" notu çıkar. |
| `environment` (yeni, isteğe bağlı) | **Ortam:** zemin alanı, duvar, baş üstü boşluk, kapı/bar. | Varsayılan olarak var sayılır. Yalnızca günün uyarlamasında ("dar alan") filtreler. |

- **Zemin.** Zemin ortamdır, ekipman değildir. Hangi zemin hareketinin gerçekten mat istediği (diz üstü, sakrum/omurga temaslı hareketler) `[K-16]` ile belirlenir; onaylananlar `recommended: [mat]` olur.
- **Zemin tercihi.** `noFloor` tercihi aynen korunur; yere inmek istemeyen kullanıcıya zemin hareketi gelmez.
- **Yüklü ekipman.** Dambıl veya halteri olan kullanıcıya bu ekipmanı **güvenlik sınırını gevşetmeden** göstermek için içerikte eksik olan **düşük seviyeli yüklü varyantlar** eklenir:
  - Bugün L1 dambıl hareketleri yalnızca köprü, lateral raise, biceps curl ve calf raise. L1 goblet squat, destekli dambıl row ve dambıl floor press yok.
  - Halter hareketlerinin hepsi L2+.

  İçerik listesi `[K-17]`'de.
- **Ekipman izi.** Aile merdiveninde ekipman bir "iz" olarak tanımlanır (§4.5). Böylece dambıllı kullanıcı aynı ailede vücut ağırlığı izine paralel bir yüklü iz izler. Ekipman kullanımı ailenin kendi basamak kuralına tabidir.

### 4.5 Hareket aileleri ve güvenli zorluk basamakları

Bugün aynı seansta aynı hareketin iki varyantı çıkabiliyor (D7). `easier`/`harder` bağlantıları da eksik: 121 hareketin 60'ında `easier`, 35'inde `harder` var.

- **Aile.** Aynı hareket görevini paylaşan varyantlar: `squat`, `split_squat_lunge`, `hip_hinge`, `bridge`, `horizontal_push`, `vertical_push`, `horizontal_pull`, `anti_extension`, `anti_rotation`, `single_leg_balance`, `thoracic_mobility`, ...
  - Kalıp (`pattern`) kalır. Aile, kalıbın bir alt kümesidir: bir kalıpta birden çok aile olabilir; hinge kalıbında "köprü" ve "kalça menteşesi" ayrı ailelerdir.
- **Merdiven.** Her ailede sıralı basamaklar ve ekipman izleri bulunur. Örnek, onaya tabi `[K-18]`:

  ```
  horizontal_push
    bodyweight: wall_push_up → incline_push_up (masa/sandalye) → knee_push_up → push_up → (L3) decline/tempo push_up
    dumbbell:   dumbbell_floor_press (L1, eklenecek) → dumbbell_floor_press tempo → …
    barbell:    barbell_floor_press (L2)
  ```

- **Basamak geçiş kriterleri** ailenin özelliğidir. Bazı aileler tekrar aralığıyla, bazıları tutma süresiyle, bazıları görev başarısıyla ilerler (§4.8).
- **Tercih uyarlamaları.** `adaptations` ve `avoidFor` aile düzeyinde de geçerlidir. Diz hassasiyeti olan kullanıcı için çömelme ailesinin izin verilen basamakları kısıtlanır `[K-19]`; P08/P17'de tam squat sorusu da buraya bağlıdır.
- **Tek seans kuralı.** Bir seansta bir aile en fazla bir kez yer alır. Bilinçli istisnalar (ör. kas gününde iki farklı rol: ana squat + tek bacak yardımcı) aileler farklı olduğu için zaten serbesttir. D7'deki `glute_bridge` + `dumbbell_glute_bridge`, `wall_push_up` + `push_up` ve iki RDL durumları artık oluşamaz.
- **İçerik doğrulama testi.** Her hareketin bir ailesi vardır (nefes ve `manualOnly` hariç). Merdivenler döngüsüzdür ve seviyeleri artan sıradadır. Her aile her ekipman profili için en az bir L1 basamağına sahiptir; değilse bu bilinçli bir boşluk olarak listelenir.

### 4.6 Sıralama, hacim, dinlenme ve ısınma

**Sıralama kuralı** (`composer.dart`), onaya tabi `[K-20]`:

1. Isınma
2. Beceri/denge/koordinasyon isteyen görevler (yorgunluktan önce)
3. Birincil çok eklemli hareketler (alt vücut → üst vücut; ya da süper set gruplamasıyla itiş/çekiş dönüşümlü)
4. İkincil ve tek taraflı hareketler
5. Yardımcı hareketler
6. Core: anti-ekstansiyon ve anti-rotasyon, ağır çömelme/menteşeden **sonra**
7. Kondisyon bitirişi (varsa)
8. Soğuma

Kondisyon günlerinde sıra, devre mantığıyla kurulur.

**Hacim.** Kas hedefinde kas grubu başına **haftalık set sayımı** yapılır.

- Birincil kas grubu 1, ikincil 0,5 sayılır.
- Bunun için harekete `muscles` alanı eklenir; mevcut `areas` alanı eşleme için temel alınır.
- Seans, haftalık hedef aralığın `[K-02]` dışına taşmaz. Denetimdeki P02 ilk haftası (squat 4 set, kardiyo 22 set) bu kuralla imkânsız olur.

**Dinlenme** rol ve hedefe bağlıdır; tek tip 30 sn olmaz (D14) `[K-04]`:

| Rol | Önerilen |
|---|---|
| Yüklü çok eklemli (kas/güç fazı) | 60–120 sn |
| Vücut ağırlığı ana hareket | 45–75 sn |
| Yardımcı / duruş | 30–45 sn |
| Kondisyon | iş:dinlenme oranından |
| Mobilite / esneklik | 5–10 sn geçiş |

Süper set (itiş↔çekiş, alt↔core) kullanılabilir. Böylece dinlenme süresi kısaltılmadan toplam süre korunur.

**Isınma.** Bugünkü bir mobilite ve bir hafif kardiyo hareketinin (D15) yerine üç katman gelir `[K-22]`:

1. Genel ısınma: 1–3 dk düşük yoğunluk.
2. Günün kalıplarına özgü mobilite ve aktivasyon: 1–2 hareket.
3. İlk ana hareketin hafif yaklaşma seti; yüklü harekette zorunlu.

Isınma süresi seansa göre ölçeklenir: 10 dk seansta ~2 dk, 45 dk seansta ~6–8 dk.

### 4.7 Süreyi doldurmak için ilgisiz hareket eklenmesinin engellenmesi

Bugün `_finisher` listesi, günün odağıyla ilgisi olmayan kalıpları ekleyebiliyor (D6): bacak gününe biceps ve boyun hareketi geliyor. V2'nin süreye sığdırma sırası (`time_fit.dart`):

**Uzunsa** (mevcut mantığa yakın):

1. İsteğe bağlı yuvalar çıkar.
2. Yardımcı setler azalır.
3. Ana setler azalır; Temel fazda en az 2 `[K-23]`.
4. İkincil hedef bloğu kısalır.
5. Birincil yuva **en son** çıkar.

**Kısaysa:**

1. Kısaltılmış ısınma/soğuma eski hâline döner.
2. Birincil yuvalara set eklenir; haftalık hacim tavanı ve faz izni içinde kalır.
3. Günün **uzatma listesindeki** yuvalar eklenir. Her gün tipinin uzatma listesi yalnızca o günün bölgesi ve hedefiyle ilgili kalıpları içerir: alt vücut günü için tek bacak/kalça/core, üst vücut için yalnızca çekiş/itiş yardımcıları.
4. İkincil hedef bloğu uzar: esneklik, denge veya kondisyon bütçesinden.
5. **Hâlâ kısaysa seans kısa biter.** Önizlemede şu mesaj çıkar: "Bugünkü planlı iş 32 dk. Daha uzun istersen 10 dk mobilite ekleyebilirsin." Ek, isteğe bağlı bir düğmedir; otomatik değildir.

**Sert sınırlar**

- Ana bloktaki hareket sayısı dakikaya göre bir tavanla sınırlanır `[K-24]`. Örnek: 45 dk → en çok 8 ana hareket. Bugün 13.
- `accessory` kalıbı yalnızca kas hedefi aktifse ve bölge günün odağıyla eşleşiyorsa seçilebilir.

### 4.8 Hareket bazlı performans ve geri bildirim

Bugünkü sistemde seans sonu tek bir "Nasıl geçti?" sorusu var; yanıt bütün programın tekrarlarını ±%10 kaydırıyor ve süre sığdırma yüzünden ters etki yapıyor (D1, D8). V2'de iki katman var:

**1) Hareket kaydı (`ExerciseLog`).** Her ana hareket için tutulur:

- planlanan ve yapılan set,
- set başına planlanan ve yapılan tekrar/süre (oynatıcı zaten sayıyor),
- yük (kg, varsa),
- kaynak (`RepSource`: self / tempo / camera),
- isteğe bağlı hareket bazlı zorluk: üç düğme, kolay / uygun / zor,
- isteğe bağlı "bu harekette rahatsızlık hissettim" işareti: `[K-27]` ve §10 onayına bağlı,
- değiştirildiyse asıl hareketin kimliği.

**2) Aile durumu (`FamilyState`).** Kayıtlardan türetilir, saklanmaz: mevcut basamak, hedef tekrar/süre, yük, maruziyet sayısı, son ilerleme tarihi ve durum (`building` / `ready` / `hold` / `regress`).

**İlerleme kararı** (`progression.dart`): çift progresyon ve onay ilkesi (İ3). Bir aile ilerler, ancak **hepsi** sağlanırsa `[K-25]`:

- (a) Son 3 maruziyetin en az 2'sinde planlanan bütün setler, tekrar aralığının **üst sınırında** tamamlanmış.
- (b) Bu maruziyetlerde hareket veya seans zorluğu "zor" değil.
- (c) Rahatsızlık işareti yok.
- (d) Mevcut basamakta en az *N* maruziyet ve en az *M* hafta geçmiş (motor öğrenme).
- (e) Faz tavanı ve kapasite kademesi bir sonraki basamağa izin veriyor.
- (f) Varsa, kontrol testi bu ailede gerilemiyor.

**İlerlemenin biçimi** sırasıyla:

1. Tekrar aralığı içinde artış
2. Set (haftalık hacim tavanı içinde)
3. Yük (§4.11) **veya** merdivende bir sonraki basamak

**Merdivende basamak geçişinde** yeni basamağa aralığın **alt** sınırından başlanır ve set sayısı bir azaltılabilir `[K-26]`. Bu, D16'daki seviye sıçramalarını yumuşatır.

**Gerileme kararı**

- 2 ardışık maruziyette planın %80'inden azı tamamlanmışsa veya zor bildirilmişse: tekrar hedefi alt sınıra iner.
- Sürerse: bir basamak geri.
- Rahatsızlık işaretinde: o seans için hemen kolay basamak veya değiştirme önerilir; bir sonraki maruziyette de aynı aile bir basamak aşağıdan başlar `[K-27]`.

**Seans düzeyindeki "Nasıl geçti?"** korunur ama anlamı değişir. Artık tek başına program dozunu kaydırmaz:

- Yalnızca hareket bazlı veri yoksa varsayılan zorluk olarak bütün hareketlere yazılır.
- "Zor" seans ayrıca toparlanma sinyaline katkı verir (§4.10).

**D1 kök düzeltmesi.** Süreye sığdırma, yoğunluk adımı uygulanmamış taban dozla yapılır; doz ölçeklemesi **seçimden sonra** uygulanır. Böylece geri bildirim hareket sayısını asla azaltmaz. Bu düzeltme V1'e de Aşama 1'de uygulanır.

### 4.9 Hareket değiştirme; geçici ve kalıcı tercih

Bugün kullanıcı istemediği bir hareketi değiştiremiyor (D9).

- **Nereden:** seans önizlemesi (her satırda "Değiştir") ve oynatıcı ("Bu hareketi değiştir").
- **Seçenekler** `composer.dart` tarafından üretilir. Aynı aile ve rol önce gelir; sonra aynı kalıptaki diğer aileler. Hepsi güvenlik filtresinden geçer; seviye mevcut basamakla aynı veya daha düşüktür. En çok 4 seçenek gösterilir.
- **Neden sorusu** (tek dokunuş, isteğe bağlı), kararı yönlendirir:

| Neden | Sonuç |
|---|---|
| "Çok zor / yapamıyorum" | Aynı ailede kolay basamak; aile durumu `hold`. |
| "Rahatsız ediyor" | Aynı kalıpta başka aile veya kolay basamak; `[K-27]` kuralı. |
| "Ekipman/alan yok" | Yalnızca o gün geçerli; vücut ağırlığı izi. |
| "Sevmiyorum" | Aynı seviye kardeş hareket. |

- **Kapsam seçimi:**
  - **"Sadece bugün":** seans anahtarına bağlı geçici değişiklik. Performans kaydı yeni hareketin ailesine yazılır.
  - **"Bundan sonra hep":** kalıcı tercih.
    - "Sevmiyorum" için `preferredInFamily[aile] = yeniId`.
    - "Rahatsız ediyor" veya "yapamıyorum" için `excluded += eskiId`.
  - Kalıcı tercihler Profil → "Hareket tercihlerim" listesinde görünür ve geri alınabilir.
- **Kısıt.** Kalıcı dışlama bir ailenin bütün güvenli basamaklarını tüketirse kullanıcı uyarılır, sistem de kalıp düzeyinde yedek aileye geçer. Yuva boş kalmaz; mevcut `_fallback` mantığı genişletilir.
- Mevcut `makeEasier` korunur. Kolay basamak artık merdivenden gelir; `easier` alanı merdivenden türetilerek tamamlanır.

### 4.10 Kontrol testleri, ara verme, toparlanma ve adaptasyon

**Kontrol testleri programa girdi olur** (D11):

- **0. hafta:** aile başlangıç basamaklarını belirler (§4.3).
- **Faz geçişinden önce:** kapı görevi görür. Test anlamlı gerileme gösterirse ve performans kayıtları da `hold` ise, bulunulan faz bir blok (2 hf) uzar `[K-28]`.
- **Belirgin iyileşme ve performans `ready`:** ilgili ailelerde (e) koşulu bir adım erken açılabilir; tavan yine fazındır.
- **Test atlanırsa** yalnızca performans kayıtları kullanılır; program durmaz.
- **Kaynak ayrımı.** Mevcut kural korunur: şınav varyasyonu değiştiyse sonuçlar karşılaştırılmaz. Kendi bildirimi (`sitReach`, `march`) yalnızca destekleyici sinyal olarak kullanılır.

**Ara verme** (D11, belgedeki §8 kuralı uygulanır). Eşikler `[K-29]`:

| Ara | Etki |
|---|---|
| 7–13 gün | İlk 1–2 seans hacim −%20 (mevcut −2 adımın genellemesi); basamak değişmez. |
| 14–27 gün | Faz içinde 1 hafta geri; ilk seansta yüklü harekette yük −%10–20; isteğe bağlı kısa kontrol testi. |
| ≥28 gün | 1–2 haftalık "yeniden giriş" bloğu: aile basamakları 1 aşağıdan; ardından kontrol testi önerilir. |

Mevcut `comebackStep` koç mesajı için korunur. Takvim değil seans sayacı ilerlemeye devam eder: kaçırılan seans "telafi" olarak yığılmaz.

**Toparlanma haftası artık herkese zorunlu değil.**

- **Planlı:** yalnızca yüksek yük profillerinde (C2–C3 kademe, Güçlenme fazı veya haftada 4+ gün) 4–6 haftada bir `[K-30]`.
- **Uyarlanabilir:** herkes için tetikleyiciler:
  - son 2 haftada "zor" oranı ≥%50,
  - en az 2 ailede gerileme,
  - planın %70'inden azının tamamlanması.

  Tetiklenince bir sonraki hafta toparlanma haftası olur `[K-30]`.
- **Düşük hacimli C0–C1** kullanıcıda planlı toparlanma yoktur. Kalan soru `[K-31]`.
- **Toparlanma haftasında:**
  - set −1 ve yük/zorluk bir kademe azalır,
  - **süre tabanı** korunur: 10 dk kullanıcı 6 dk'ya düşmez (D13),
  - boşalan süre mobilite ve teknik pratikle dolar, yeni ve ilgisiz hareketle dolmaz.

**Plan anlık görüntüsü** (D17). Yolculuk başlarken hedefler, kapasite kademesi, gün sayısı, faz takvimi ve motor sürümü kaydedilir.

- Profil değişirse plan sessizce yeniden hesaplanmaz.
- Önizlemede "Profilin değişti, planını güncelleyelim mi?" sorusu çıkar.
- Onaylanırsa yeni plan, faz ilerlemesi korunarak eşlenir: mevcut fazın göreli konumu.

### 4.11 Dambıl ve halterde ağırlık takibi

- **Envanter.** Onboarding değişmez. Dambıl/halter seçen kullanıcıya ilk yüklü harekette tek seferlik bir soru sorulur: "Elindeki ağırlıklar". Seçenekler: sabit çiftler listesi veya ayarlanabilir aralık ve artış. Soru atlanabilir.
- **Başlangıç ağırlığı.** İlk maruziyette bir "ağırlığını bul" seti yapılır: hedef tekrar, 2–3 tekrar daha yapabilecek hissiyle (RIR 2–3) `[K-32]`. Kullanıcı kullandığı ağırlığı girer.
- **Artış.** Tekrar aralığının üstü RIR ≥2 ile 2 maruziyette tamamlandıysa bir sonraki küçük artış önerilir: envanterdeki bir sonraki ağırlık; halterde +2,5 kg `[K-33]`. Bundan sonra aralığın altından başlanır.
- **Daha ağır ağırlık yoksa** ilerleme şu sırayla yapılır: tekrar → tempo → duraklama → tek taraflı varyant (merdivenin yüklü izi). Ağırlık sınırını aşan basamağa geçilmez.
- **Güvenlik.**
  - Önerilen artış, bir seansta %10'u ve ailenin üst tavanını geçemez `[K-33]`.
  - Bel hassasiyetinde yüklü menteşede ek sınır vardır `[K-19]`.
  - Kullanıcı daha ağır girerse kaydedilir ama öneri oradan büyümez. Bir sonraki maruziyette kontrol uyarısı gösterilir.
- **Veri.** Ağırlık (kg) cihazda ve hesap yedeğinde tutulur. Analytics'e girmez. Vücut ağırlığı değildir, sağlık verisi sayılmaz; değerlendirme §10'da.

### 4.12 Günlük enerji, süre ve ekipmana göre seansın yeniden düzenlenmesi

Önizleme ekranına isteğe bağlı tek satırlık bir "Bugün" ayarı eklenir. Varsayılanı "Normal"dir; dokunulmazsa hiçbir şey değişmez.

| Girdi | Seçenekler | Kural (`readiness.dart`) |
|---|---|---|
| Enerji | Düşük / Normal / Yüksek | **Düşük:** hareketler aynı kalır (motor öğrenme), ana setler −1, kondisyon bitirişi çıkar, interval oranı bir kademe kolaylaşır. Performans kaydı bu seansta **ilerleme/gerileme kararına sayılmaz** (`[K-34]`). **Yüksek:** yalnızca planlı tavana kadar set; basamak atlanmaz. |
| Süre | Profil dakikası ± (10/15/20/30/45) | §4.7'nin aynı sırası. Kısa sürede önce isteğe bağlı ve ikincil bloklar çıkar, birincil yuva korunur. |
| Ekipman | Bugün eksik olan(lar) | Aynı ailenin vücut ağırlığı izine geçilir. Yüklü ailenin durumu korunur, kaydı ayrı tutulur. |
| (Opsiyonel) Dar alan / sessiz | Aç/kapa | `environment` ve `quiet` filtreleri yalnızca bu seans için uygulanır. |

- Bugünkü `SessionLength.short/long` bu sistemin özel hâli olur. Mevcut önizleme seçenekleri korunur.
- Seans, yolculuk sayacında normal seans olarak sayılır.

### 4.13 AI Coach verisinin program kararlarına dahil edilmesi

- **Kapı.** Yalnızca `camera.status == validated` olan hareketlerde ve `RepSource.camera` olan kayıtlar kullanılır. Bugün 118 hareket `beta`, 0 hareket `validated`. Bu yüzden V2 ilk sürümünde kamera **hiçbir karara girmez**; altyapı hazır bekler.
- **Kullanım biçimi** (validated olunca):
  - Kamera tekrar sayısı, "yapılan tekrar"ın kaynağı olabilir; kendi bildirimin yerine geçer.
  - Hareket açıklığı (`romMean`) ve form uyarıları **tek başına ilerleme veya gerileme tetiklemez**. Yalnızca §4.8(a)'yı destekleyen ya da "ilerlemeyi bekletmeyi öneren" ikincil sinyaldir `[K-35]`.
  - Kamera ile kendi bildirimi çelişirse muhafazakâr olan seçilir: ilerleme bekler, gerileme önerilmez, kullanıcıya sorulur.
- **Ayrım.** `beta` kayıtlar İlerleme ekranında "doğrulanmadı" etiketiyle görünmeye devam eder; `coach_evidence.dart` onları filtreler.
- **Gizlilik.** Görüntü hiçbir zaman sunucuya gitmez; bugünkü kural korunur. Yalnızca sayısal özet kullanılır.
- **Doğrulama ölçütü** (bir hareketi `validated` yapmak için) `[K-36]`'da tanımlanır; kamera doğruluk çalışması ayrı bir iştir.

### 4.14 Egzersiz öncesi uygunluk ve güvenlik taraması

Bugün tarama yok; bilinçli kararla "hastalık ya da ilaç sormuyoruz" deniyor (D20). V2 önerisi `[K-37]`; hem fizyoterapist hem hukuk/KVKK onayı gerektirir:

- **Biçim.** Onboarding'deki güvenlik adımı genişler: PAR-Q+ birinci sayfasına benzer 6–7 evet/hayır sorusu. Sorular fizyoterapist tarafından son hâline getirilir.
- **Sonuç işleme:**
  - Hepsi "hayır": normal akış.
  - Herhangi bir "evet":
    - "Başlamadan önce bir sağlık profesyoneline danışmanı öneririz" mesajı gösterilir,
    - kullanıcı devam etmeyi seçebilir,
    - seçerse **muhafazakâr mod** açılır: kademe C0, yüksek darbe yok, seviye tavanı 1, Temel faz +2 hafta.

    Engelleme yapılıp yapılmayacağı `[K-37]` kararıdır.
- **Veri.**
  - **Cevaplar saklanmaz.** Yalnızca `screening: {version, at, conservative: bool}` cihazda tutulur.
  - Hesap yedeğine yalnızca `metricsConsent` varsa girer.
  - Analytics'e hiçbir biçimde girmez.
- **Seans içi uyarı.** Mevcut güvenlik metni korunur (göğüs ağrısı, baş dönmesi, nefes darlığında dur). Oynatıcıdaki "Dur" bilgisi sabit erişilebilir kalır.
- **Gebelik/doğum sonrası, akut ağrı ve yakın cerrahi** gibi özel durumlar `[K-38]`.

---

## 5. Veri modeli değişiklikleri

Tüm değişiklikler **geriye uyumludur**. Eski kayıtlar yeni alanlar olmadan okunur. JSON anahtarları kısa tutulur.

### 5.1 İçerik: `assets/content/body/exercises.json`

| Alan | Tip | Not |
|---|---|---|
| `family` | string | Zorunlu (nefes ve `manualOnly` hariç). |
| `step` | int | Aile ve iz içindeki sıra. |
| `track` | `bodyweight`\|`dumbbell`\|`barbell`\|`band`\|`chair` | Ekipman izi. |
| `role` | `primary`\|`secondary`\|`accessory`\|`skill`\|`conditioning`\|`mobility` | Varsayılan rol. |
| `muscles` | `{primary: [], secondary: []}` | Hacim sayımı. |
| `repRange` / `holdRange` | `[min, max]` | Doz aralığı. `dosage.amount` başlangıç değeri olarak kalır. |
| `recommended` | `[Equipment]` | Önerilen ekipman (mat). |
| `environment` | `[floorArea, wall, overhead, …]` | İsteğe bağlı ortam. |
| `loadable` | bool | Ağırlık takibi yapılır mı. |
| `equipment` | (mevcut) | Anlamı "zorunlu" olarak daralır. `mat` yalnızca `[K-16]` onaylı hareketlerde kalır. |

Yeni dosya `assets/content/body/families.json`: aile kimliği, kalıp, izler, geçiş ölçütü tipi (tekrar/süre/görev) ve tavanlar. `body_content.dart` bu dosyayı da okur.

### 5.2 Yerel kayıt: `BodyProgress`

Mevcut `evenly_body_progress_v1` belgesi genişletilir.

```text
planSnapshot: { v: 2, engine: 'v2', goals:[…], tier:'C1', days:3, minutes:20, phases:[…], at }
exerciseLog:  [ { ex, fam, step, at, sk (seans anahtarı), sp/sd (set plan/yapılan),
                  r: [plan, yapılan]×set | h: saniye, kg?, e? (easy|right|hard), src, sw? (asıl id),
                  rd? (readiness: low|normal|high), dc? (rahatsızlık — yalnız onaylanırsa) } ]   // sınır: son 600 kayıt
exercisePrefs: { excluded: {id: at}, preferred: {fam: id}, at }
gearInventory: { dumbbell: [kg…] | {min,max,step}, barbellIncrement, at }
journeyEngine: 'v1' | 'v2'
```

- `FamilyState` saklanmaz; `exerciseLog` ve plan anlık görüntüsünden türetilir (İ1).
- `SessionRecord`'a `engine` ve `readiness` alanları eklenir (isteğe bağlı).
- `easyStreak` V2'de kullanılmaz, V1 uyumu için kalır.
- `intensity` V1 içindir. V2 yoğunluğu aile durumundan türetir.

### 5.3 Profil: `BodyProfile`

`screening: {version, at, conservative}`, yalnızca cihazda (bkz. §10). Mevcut `activeDays` ilk kez kullanılmaya başlar; alan değişmez.

### 5.4 Göç (V1 → V2)

- Devam eden yolculuk V1'de kalır; tamamlanana ya da kullanıcı "planımı güncelle" diyene kadar.
- Yeni yolculuklar bayrakla V2'de başlar.
- Göç anında `journeyIndex` korunur. Plan anlık görüntüsü mevcut fazın göreli konumuyla oluşturulur. Aile başlangıç basamakları kademe ve (varsa) son kontrol testinden çıkar.
- V1 geçmişinde hareket bazlı kayıt yoktur. İlk 2 maruziyet "keşif" sayılır ve ilerleme kararı vermez.

### 5.5 Kapasite sınırları

`exerciseLog` en çok 600 kayıt tutar; eskiler aile başına son 6 maruziyet korunarak budanır. Firestore belge boyutu tahmini, 600 kayıt × ~120 bayt ≈ 72 KB, 1 MiB sınırının çok altında. Yine de Aşama 0'da ölçülür.

### 5.6 Hesap yedeği ve birleştirme

- Yeni alanlar mevcut `users/{uid}/evenly/progress` belgesine eklenir. **Yeni belge açılmaz**, bu yüzden Firestore kuralı değişikliği gerekmemesi beklenir. Bu, Aşama 0'da yalnızca okuma ile doğrulanır; canlı kurala dokunulmaz.
- Birleştirme (`evenly_backup_merge.dart`):

| Alan | Birleştirme kuralı |
|---|---|
| `exerciseLog` | `(ex, at)` anahtarıyla birleşim |
| `exercisePrefs`, `gearInventory` | Son değiştiren kazanır (mevcut `favoritesAt` deseni) |
| `planSnapshot` | Yeni `at` kazanır |

- Rahatsızlık işareti ve tarama sonucu yedeğe yalnızca `metricsConsent` ile girer.

---

## 6. Uygulama aşamaları

Her aşama ayrı, anlamlı yerel commit(ler) olarak ilerler. Push ve yayın yalnızca onayla yapılır. Aşamalar sırayla gösterilmiştir; paralel yürüyebilenler "Bağımlılık" satırında belirtilmiştir.

```
A0 ─► A1 ─► A2 ─► A3 ─► A4 ─► A5 ─► A8
                    │      └──► A6
                    │      └──► A7
                    └──► A10 (klinik onaya bağlı, paralel)
A5 ─► A9 (kamera validated olunca etkin)
A11 (yayılım) en son
```

### A0 — Regresyon ve karşılaştırma altyapısı (önce bu)

- **Amaç.** V1'in bugünkü davranışını dondurmak ve V2'yi aynı kullanıcılarla ölçecek düzeneği kurmak (ayrıntı §7).
- **Dosyalar.**
  - Yeni: `test/review/fixtures/audit_profiles.dart` — 23 profil ve 17 karşılaştırma, değerleri değişmeden taşınır.
  - Yeni: `test/review/sim/virtual_user.dart`, `test/review/sim/scenarios.dart`, `test/review/metrics.dart`, `test/review/journey_compare_test.dart`, `test/review/golden/v1/*.txt`.
  - Değişen: `test/review/journey_audit_test.dart` — yalnızca fikstürü import eder, çıktısı birebir aynı kalır.
  - Yeni: `lib/features/body/domain/journey_v2/engine.dart` — yalnızca `JourneyEngine` arayüzü ve `V1JourneyEngine` adaptörü; V1 kodunu çağırır, değiştirmez.
- **Korunan.** V1 kodu; denetim çıktısı (`evenly_exercise_journey_audit_raw.txt` aynı kalmalı).
- **Bağımlılık.** Yok.
- **Kabul.**
  - Denetim testi aynı çıktıyı üretir (dosya diff'i boş).
  - V1 altın çıktıları üretilir.
  - Karşılaştırma testi V1'e karşı V1 çalıştırıldığında bütün metrikleri "eşit" raporlar.
  - Firestore `progress` belgesinin bugünkü boyutu ve kurallarının belge adlarını kısıtlayıp kısıtlamadığı **yalnızca okunarak** not edilir; okunamıyorsa ertelenir.
- **Testler.** Altın test (V1 snapshot), metrik birim testleri, sanal kullanıcı determinizm testi.

### A1 — Kritik düzeltmeler (V1 üzerinde, canlıdaki kullanıcıya hemen fayda)

- **Amaç.** D1 ve D2'yi V2'yi beklemeden kapatmak; ayrıca D7'nin en basit hâli.
- **Dosyalar.**
  - `journey_session_builder.dart`: süreye sığdırma taban dozla yapılır; yoğunluk adımı seçimden sonra uygulanır. Aynı ailenin/kalıbın iki varyantı için ad tabanlı geçici bir kural (`easier`/`harder` zinciri kontrolü) eklenir.
  - `exercises.json`: `[K-16]` onaylı zemin hareketlerinden `mat` kaldırılır.
  - `body_onboarding_screen.dart` metni gerekirse netleştirilir; yalnızca metin.
- **Korunan.** Bütün güvenlik filtresi, faz ve rotasyon.
- **Bağımlılık.** A0; `[K-16]` onayı (yalnızca D2 kısmı için).
- **Kabul.**
  - Yoğunluk adımı −2..+2 için ana blok hareket kimlikleri **aynı**, doz monoton.
  - P01, P08 ve P11'de `wall_plank` tekrar oranı ≤%50.
  - Seansta `easier`/`harder` zinciriyle bağlı iki hareket yok.
  - Güvenlik ihlali 0.
  - Denetim düzeneğinde yalnızca beklenen satırlar değişir; altın diff incelenip onaylanır.
- **Testler.** `journey_test.dart`'a monotonluk testi; `journey_compare_test` V1-önce/V1-sonra raporu.

### A2 — İçerik modeli: aileler, merdivenler, ekipman ayrımı

- **Amaç.** §4.4 ve §4.5'in veri tabanı.
- **Dosyalar.**
  - `body_models.dart`: yeni alanlar, isteğe bağlı ve geriye uyumlu.
  - `body_content.dart`: `families.json` okuma.
  - `exercises.json`: aile, basamak, iz, rol, kaslar, aralık, önerilen.
  - Yeni `assets/content/body/families.json`.
  - Yeni `lib/features/body/domain/journey_v2/families.dart`.
  - Eksik L1 yüklü varyantlar `[K-17]` eklenir: içerik ve görsel yer tutucu. Görseller ChatGPT akışıyla sonra.
- **Korunan.** `easier`/`harder` alanları. Merdivenden türetilen değerle tutarlılık testi yazılır; çelişki varsa fizyoterapist karar verir.
- **Bağımlılık.** A0; `[K-16]`, `[K-17]`, `[K-18]`, `[K-19]` onayları.
- **Kabul.**
  - Her uygun hareketin ailesi var.
  - Merdivenler döngüsüz ve seviyeleri artan sırada.
  - Her aile × ekipman profili için L1 basamak var, ya da bilinçli boşluk listesi onaylanmış.
  - V1 çıktısı değişmez: yeni alanları V1 okumaz.
- **Testler.** `body_content_test.dart` genişletilir; yeni `families_content_test.dart`.

### A3 — Kapasite, hedef karışımı, haftalık yapı ve plan anlık görüntüsü

- **Amaç.** §4.1–4.3 ve §4.10'daki anlık görüntü.
- **Dosyalar.**
  - Yeni: `capacity.dart`, `goal_mix.dart`, `week_structure.dart`, `dose.dart`.
  - `journey.dart`: `DayFocus` genişler; `JourneyPlan`'a isteğe bağlı `tier` ve `goalBudget` eklenir. V1 yolu aynı kalır.
  - `body_state.dart`: `planSnapshot` alanı.
- **Korunan.** Faz iskeleti, `weightTimeline`, `defaultWeekdays`.
- **Bağımlılık.** A2; `[K-01]`…`[K-14]`, `[K-30]`, `[K-31]`.
- **Kabul.**
  - 23 profilde kilo, kas ve kondisyon (3 gün) haftalık yapı Jaccard ≤0,6.
  - İkincil hedef bütçesi her profilde ≥1 anlamlı maruziyet.
  - P22 ve P23 çelişkileri beklenen kademede.
  - Aynı girdi her zaman aynı plan.
- **Testler.** `journey_v2/capacity_test.dart`, `goal_mix_test.dart`, `week_structure_test.dart`.

### A4 — Seans kompozitörü V2 (seçim, sıra, doz, ısınma, dolgusuz süre)

- **Amaç.** §4.5–4.7.
- **Dosyalar.**
  - Yeni: `composer.dart`, `time_fit.dart`, `engine.dart` (V2 uygulaması).
  - `body_common.dart`: motor dağıtıcısı. Bayrak varsayılan olarak **V1**.
  - `BuiltItem`'a isteğe bağlı `reason` (neden bu hareket: rol + hedef anahtarı) eklenir.
- **Korunan.** `SessionBuilder.conflicts`/`resolve` her seçimde; `BuiltSession` tipi; mezosiklus rotasyonu (ana hareketler 3–4 hf sabit, yardımcılar 2 hf döner).
- **Bağımlılık.** A3; `[K-02]`, `[K-04]`, `[K-20]`, `[K-22]`, `[K-23]`, `[K-24]`.
- **Kabul (V2 karşılaştırma metrikleri, §7.4).**
  - Odak dışı hareket oranı ≤%10.
  - Bacak gününde üst vücut yardımcısı 0.
  - Aynı aile aynı seansta 0.
  - Kas grubu başına haftalık set hedef aralıkta.
  - Süre hedefin %80–110'u **veya** açıklamalı kısa seans.
  - Dambıllı profilde (P11) 1. haftadan itibaren kuvvet seanslarında ≥1 yüklü hareket, seviye tavanı içinde.
  - Güvenlik ihlali 0.
- **Testler.** `composer_test.dart`, `time_fit_test.dart`, V2 altın çıktıları, `journey_compare_test`.

### A5 — Hareket bazlı performans, progresyon motoru ve ağırlık takibi

- **Amaç.** §4.8 ve §4.11.
- **Dosyalar.**
  - Yeni: `performance.dart`, `progression.dart`.
  - `body_state.dart`: `exerciseLog`, `gearInventory`.
  - `session_player_controller.dart`: set sonu olayına yapılan tekrar ve yük. Mevcut sayım korunur; olay eklenir.
  - `session_player_screen.dart` ve `session_summary_screen.dart`: minimal girişler (§8).
  - `evenly_backup_merge.dart`: yeni alanların birleştirmesi.
- **Korunan.** Seans sonu `Effort` sorusu; `recordSession` akışı; `journeyIndex` sayacı.
- **Bağımlılık.** A4; `[K-25]`, `[K-26]`, `[K-27]`, `[K-32]`, `[K-33]`.
- **Kabul.**
  - "Hep kolay" senaryosunda ilk basamak ilerlemesi en erken *N* maruziyetten sonra; iki kolay seansla **asla**.
  - "Hep zor" senaryosunda hiç ilerleme olmaz; 2 maruziyette gerileme başlar.
  - Yük artışı tek adımda ≤%10 ve envanter dışına çıkmaz.
  - Birleştirme iki cihazdan gelen kayıtları kaybetmez.
- **Testler.** `progression_test.dart` (senaryo tablosu), `performance_merge_test.dart`, `player_and_progress_test.dart` genişletilir.

### A6 — Hareket değiştirme ve tercihler

- **Amaç.** §4.9.
- **Dosyalar.**
  - `composer.dart`: alternatif üretici.
  - `body_state.dart`: `exercisePrefs`.
  - `session_preview_screen.dart` ve `session_player_screen.dart`: "Değiştir" girişi.
  - Profil altında "Hareket tercihlerim" listesi: mevcut profil ekranına bir satır.
- **Korunan.** `makeEasier`, `skipItem`.
- **Bağımlılık.** A4. A5 ile paralel yürüyebilir; aynı dosyalara dokundukları için sırayla commit edilir.
- **Kabul.**
  - Önerilen her alternatif güvenlik filtresinden geçer, seviyesi ≤ mevcut basamak.
  - Kalıcı dışlama sonraki seanslarda uygulanır; geçici değişiklik yalnızca o seansta.
  - Bütün aile dışlanırsa yuva boş kalmaz.
- **Testler.** `swap_test.dart`.

### A7 — Günlük uyarlama

- **Amaç.** §4.12.
- **Dosyalar.** Yeni `readiness.dart`; `session_preview_screen.dart` ("Bugün" satırı); `SessionRecord.readiness`.
- **Korunan.** `SessionLength` seçenekleri (readiness'a eşlenir).
- **Bağımlılık.** A4; A5 (düşük enerji kaydının progresyona sayılmaması için).
- **Kabul.**
  - Düşük enerjide hareket kimlikleri değişmez, setler azalır.
  - Kısa sürede birincil yuva korunur.
  - Eksik ekipmanda aynı ailenin vücut ağırlığı izi gelir.
  - Varsayılan "Normal" seansı değiştirmez.
- **Testler.** `readiness_test.dart`.

### A8 — Kontrol testi kapıları, ara verme ve uyarlanabilir toparlanma

- **Amaç.** §4.10.
- **Dosyalar.** Yeni `recovery.dart`; `checkpoint.dart` (test → aile eşlemesi; yalnızca ekleme); `coach_messages.dart` (yeni durumlar için mesaj anahtarları, mevcutlar korunur); çeviri dosyaları.
- **Korunan.** `comebackStep` (koç mesajı), `Checkpoints.compare` ve varyasyon kuralı.
- **Bağımlılık.** A5; `[K-15]`, `[K-28]`–`[K-31]`.
- **Kabul.**
  - C0–C1 profillerinde planlı toparlanma yok.
  - Tetikleyici senaryolarda bir sonraki hafta toparlanma.
  - Toparlanma haftasında süre tabanı korunur (10 dk → ≥8 dk).
  - 14 ve 28 günlük ara senaryoları tabloya uyar.
- **Testler.** `recovery_test.dart`; senaryolar `scenarios.dart`'ta.

### A9 — AI Coach kanıt katmanı

- **Amaç.** §4.13.
- **Dosyalar.** Yeni `coach_evidence.dart`; `progression.dart`'a isteğe bağlı kanıt girdisi.
- **Korunan.** `CoachHistory`, `RepSource`, beta etiketleri.
- **Bağımlılık.** A5. Gerçek etki için `[K-36]` ve doğrulama çalışması.
- **Kabul.**
  - `beta` kayıtlar hiçbir kararı değiştirmez (0 etki).
  - Test için sahte `validated` kayıtla tekrar kaynağı değişir.
  - ROM tek başına karar tetiklemez.
- **Testler.** `coach_evidence_test.dart`.

### A10 — Uygunluk taraması

- **Amaç.** §4.14.
- **Dosyalar.** Yeni `screening.dart`; `body_onboarding_screen.dart` (mevcut güvenlik adımına sorular); `BodyProfile.screening`; çeviriler; `analytics_privacy_test.dart` genişletilir.
- **Bağımlılık.** A3 (muhafazakâr modun kademe etkisi); `[K-37]`, `[K-38]`; hukuk/KVKK görüşü.
- **Kabul.**
  - Herhangi bir "evet" sonrası muhafazakâr mod kısıtları seanslara uygulanır.
  - Cevaplar hiçbir yerde saklanmaz.
  - Analytics'e tarama ile ilgili parametre gitmez.
- **Testler.** `screening_test.dart`; gizlilik testi.

### A11 — Yayılım ve geçiş

- **Amaç.** V2'yi güvenle açmak.
- **Dosyalar.**
  - `body_common.dart`: bayrak varsayılanı.
  - Göç kodu: `body_state.dart`.
  - `docs/journey/JOURNEY_PROPOSAL.md` güncellenir: belge ↔ kod farkları kapanır.
- **Bağımlılık.** A4–A8 tamam; §7 skor kartı hedefleri karşılanmış; klinik onaylar.
- **Kabul.**
  - Devam eden V1 yolculuğu bozulmaz.
  - Yeni yolculuk V2'de başlar.
  - Bayrakla V1'e dönüş çalışır.
  - Mağaza yayını ayrıca onaylanır; bu plan yayın yapmaz.

---

## 7. Regresyon ve V1/V2 karşılaştırma sistemi

### 7.1 Ortak fikstür

Denetimdeki 23 profil (P01–P23) ve 17 tek değişkenli karşılaştırma `test/review/fixtures/audit_profiles.dart`'a **değerleri değişmeden** taşınır. Yeni profil eklenebilir (P24+), ama mevcutların değeri değişmez. Bu kural dosya başında yazılı olur ve bir test, profil sayısı ile özet hash'ini kontrol eder.

### 7.2 Motor arayüzü

```dart
abstract class JourneyEngine {
  String get id;                                   // 'v1' | 'v2'
  PlanView plan(UserInput u);                      // haftalık yapı, fazlar, kademe
  BuiltSession session(UserInput u, EngineState s, int index, {Readiness? today});
  EngineState afterSession(EngineState s, SessionOutcome o); // geri bildirim, log
}
```

- **V1 adaptörü** mevcut `JourneyPlanner` ve `JourneySessionBuilder`'ı çağırır. `afterSession`, `applyEffort` ve `comebackStep` mantığını taklit eder.
- **V2** kendi modüllerini çağırır.
- Testler motorlardan bağımsızdır.

### 7.3 Sanal kullanıcı ve senaryolar (deterministik)

**`VirtualUser`.** Her profile gizli bir "gerçek kapasite" atanır: aile başına tekrar/süre kapasitesi ve haftalık uyum artışı.

- Seansı simüle eder: kapasiteyi aşan hedefte eksik tekrar.
- Geri bildirimi kapasite/doz oranından üretir: <0,7 kolay, >1,0 zor.
- Kapasite maruziyetle yavaşça artar; sabit, tohumlu bir formülle.

Bu bir **simülasyondur**, gerçek kullanıcı davranışı değildir. Raporlarda öyle etiketlenir.

**Senaryolar**

| Kod | Senaryo |
|---|---|
| S1 | Sadık kullanıcı, kapasite modeline göre geri bildirim (12 hafta) |
| S2 | Hep "kolay" |
| S3 | Hep "zor" |
| S4 | 3. haftada 10 gün ara; 6. haftada 20 gün ara; 9. haftada 35 gün ara |
| S5 | Haftada planlanan günün yarısını kaçırır |
| S6 | Kullanıcı en sık gelen hareketi kalıcı olarak dışlar |
| S7 | Haftada bir "düşük enerji", bir "kısa süre" |
| S8 | Dambıl envanteri sınırlı (yalnızca 2 ve 4 kg) |
| S9 | Kontrol testinde gerileme |
| S10 | Profil ortada değişir (hedef ve gün sayısı) |

### 7.4 Metrikler ve V2 hedefleri

| Metrik | Ölçüm | V1 (denetim) | V2 hedefi |
|---|---|---|---|
| Güvenlik ihlali (ekipman, tercih, darbe, seviye tavanı) | Tüm profil × senaryo × seans | 0 | **0 (sert)** |
| Tek değişken duyarlılığı | 17 karşılaştırmada anlamlı fark (Jaccard ≤0,8 **veya** doz/yapı farkı) | 10/17 | ≥15/17; değişmeyenler "bilinçli etkisiz" listesinde gerekçeli (ör. yaş) |
| Hedef ayrışması | Kilo/kas/kondisyon 3 gün haftalık hareket Jaccard | 1,00 | ≤0,6 |
| Geri bildirim monotonluğu | Kolay → doz ≥, zor → doz ≤; hareket sayısı değişmez | ihlal (D1) | %100 |
| Dolgu oranı | Odak/hedef dışı hareket payı | yüksek (D6) | ≤%10; bacak gününde üst yardımcı 0 |
| Aynı aile tekrarı (aynı seans) | Sayım | >0 (D7) | 0 |
| Yüklü ekipman kullanımı | Dambıl/halter profillerinde ilk 2 haftada yüklü hareket içeren kuvvet seansı oranı | 0 (P11, P20) | ≥%50; seviye tavanı içinde |
| Hacim dağılımı | Kas grubu başına haftalık set, hedef aralıkta mı | denetlenmedi | Kas hedefli profillerde tüm büyük gruplar aralıkta `[K-02]` |
| Süre doğruluğu | Hedefin %80–110'u veya açıklamalı kısa | çoğunlukla | %100 |
| Motor öğrenme sürekliliği | Ana hareketin kesintisiz kalma süresi | 2 hf | ≥3 hf `[K-12]` |
| Aşırı tekrar | Aynı yardımcı hareketin üst üste hafta sayısı | 13/13 (wall_plank) | ≤4 hf, havuz izin verdiği ölçüde |
| İlerleme tepkisi | S2'de ilk basamak ilerlemesine kadar maruziyet | — (takvime bağlı) | ≥N `[K-25]` ve 2 kolayla asla |
| Gerileme tepkisi | S3'te ilerleme sayısı / gerileme başlangıcı | — | 0 / ≤2 maruziyet |
| Ara verme | S4'te ara sonrası ilk seans hacmi ve basamağı | yalnızca −%20 | Tabloya uyum `[K-29]` |
| Toparlanma | C0–C1'de planlı toparlanma; toparlanmada süre tabanı | her 4. hf; 10→6 dk | 0; ≥%80 süre |
| Determinizm | Aynı girdi iki kez | — | Birebir aynı |

### 7.5 Çıktılar

- **Altın çıktılar:** `test/review/golden/{v1,v2}/P01.txt` …
  - Profil başına ilk 4 hafta seansları ve 12 hafta özeti.
  - Normal test çalışmasında fark başarısızlıktır.
  - `UPDATE_GOLDENS=1` ortam değişkeniyle yeniden üretilir ve diff commit'te incelenir.
- **Skor kartı:** `docs/review/journey_v1_vs_v2.md`.
  - Metrik tablosu (V1, V2, hedef, durum).
  - Profil bazında kısa fark özeti.
  - Senaryo sonuçları.
  - Karşılaştırma testi her çalıştığında yeniden yazılır; denetim raporundaki raw çıktı deseni.
- **CI benzeri kural:** "sert" metriklerden (güvenlik, determinizm, monotonluk, aynı aile) biri bozulursa test kırılır. "Hedef" metrikleri raporlanır; A11 öncesi hepsi karşılanmalıdır.

---

## 8. Minimal UI eklemeleri

Görsel dil değişmez. Mevcut bileşenler kullanılır; yeni metinler `assets/translations/tr-TR.json` ve `en-US.json` (gerekirse `de-DE`, `es-ES`)'a eklenir.

| Yer | Ekleme | Aşama |
|---|---|---|
| Seans önizleme | Her satırda "Değiştir" (alt sayfa: seçenekler + "sadece bugün / hep") | A6 |
| Seans önizleme | Tek satır "Bugün": enerji, süre, eksik ekipman (açılır alt sayfa) | A7 |
| Seans önizleme | Kısa seans açıklaması ve isteğe bağlı "10 dk mobilite ekle" | A4 |
| Seans önizleme / hareket detayı | "Neden bu hareket?" tek satır (rol + hedef) | A4 |
| Seans önizleme | "Mat önerilir" notu | A1/A2 |
| Oynatıcı | Set sonunda yapılan tekrar düzeltme (±) ve yüklü harekette kg girişi | A5 |
| Oynatıcı | "Bu hareketi değiştir" | A6 |
| Seans özeti | İsteğe bağlı hareket bazlı kolay/uygun/zor (ana hareketler, tek dokunuş) | A5 |
| İlk yüklü hareket | Tek seferlik "Elindeki ağırlıklar" | A5 |
| Profil | "Hareket tercihlerim" listesi (geri al) | A6 |
| Önizleme | "Profilin değişti, planı güncelleyelim mi?" | A3/A11 |
| Onboarding güvenlik adımı | Tarama soruları (onaylanırsa) | A10 |

---

## 9. Klinik kararlar — fizyoterapist onayı gerekenler

Her madde için önerilen varsayılan ve gerekçe verilmiştir. **Onay gelmeden kodda sabitlenmez**; kodda `ClinicalRules` sınıfında tek yerde, kaynak yorumuyla tutulur. Kaynaklar öneridir ve tam metinden doğrulanmalıdır.

**Kaynak kısaltmaları**

| Kısaltma | Kaynak |
|---|---|
| ACSM-2009 | ACSM Position Stand, *Progression Models in Resistance Training for Healthy Adults* |
| ACSM-GL | ACSM Guidelines for Exercise Testing and Prescription (güncel baskı) |
| Garber-2011 | Garber ve ark., ACSM Position Stand, *Quantity and Quality of Exercise* |
| Schoenfeld-2017 | Schoenfeld, Ogborn, Krieger, haftalık set doz-yanıt meta-analizi |
| Lesinski-2015 | Lesinski ve ark., sağlıklı genç yetişkinlerde denge antrenmanı doz-yanıt meta-analizi |
| PAR-Q+ | Warburton ve ark., PAR-Q+ |

**Karar alanı (her madde için):** ☐ Kabul · ☐ Değiştir: ____ · ☐ Ret

| Kod | Konu | Önerilen varsayılan | Gerekçe / kaynak |
|---|---|---|---|
| K-01 | Hedef başına haftalık yapı ve gün tipleri (§4.1 tablosu) | Tablodaki gibi | Hedef özgüllüğü; D5 |
| K-02 | Kas hedefinde kas grubu başına haftalık set | C0–C1: 6–10; C2: 8–12; C3: 10–16 | Schoenfeld-2017 (≥10 set üstünlüğü), yeni başlayanda düşük başlama |
| K-03 | Vücut ağırlığı ile hipertrofi tekrar aralığı ve üst sınır | 8–20; üst sınır aşılınca basamak | Tükenmeye yakınlık yükten daha belirleyici; doğrulanmalı |
| K-04 | Dinlenme süreleri (rol bazlı, §4.6) | Yüklü çok eklemli 60–120 sn; vücut ağırlığı 45–75 sn; yardımcı 30–45 sn | ACSM-2009; D14 |
| K-05 | Kas hedefinde RIR aralığı ve yeni başlayana uygulanabilirliği | RIR 1–3; C0–C1'de 2–3 | Yeni başlayanın RIR tahmini güvenilmez |
| K-06 | Kilo hedefinde kuvvet/kondisyon yoğunluğu | RPE 5–7 | Garber-2011 orta yoğunluk |
| K-07 | Kondisyon iş:dinlenme progresyonu ve toplam iş | 1:2 → 1:1 → 2:1; 6 → 15 dk | Düşük darbeli; doğrulanmalı |
| K-08 | Duruş hedefinde itiş:çekiş oranı | Çekiş ≥ itiş (1:1–1:2) | Klinik pratik |
| K-09 | Esneklik dozu | Kas başına seansta ~60 sn statik; haftada ≥2–3, ideal 5+ gün | ACSM-GL / Garber-2011 |
| K-10 | Denge görevi dozu ve progresyon basamakları | 20–45 sn × 2–4; haftada ≥3 | Lesinski-2015 (doğrulanmalı) |
| K-11 | Hedef bütçe oranları ve "anlamlı maruziyet" asgarisi | %60–70 / 20–30 / 10; ikincil ≥ haftada 2 blok veya 1 gün | Ürün + klinik |
| K-12 | Ana hareketin sabit kalma süresi (mezosiklus) | 3–4 hafta; yardımcılar 2 hafta | Motor öğrenme; İ2 |
| K-13 | Kas + kondisyon birlikte: interferans önlemi | Kondisyon düşük darbeli, kuvvetten sonra ya da ayrı gün | Eşzamanlı antrenman literatürü |
| K-14 | Kapasite kademeleri ve çelişki kuralları (§4.3) | Tablodaki gibi | D4, P22/P23 |
| K-15 | Kontrol testi → aile başlangıç basamağı eşikleri | Örnek: duvar şınavı ≥15 → eğimli şınav; 30 sn otur-kalk ≥15 → vücut ağırlığı squat L2 adayı; plank ≥45 sn → L2 anti-ekstansiyon | Eşikler önerilecek, onaylanmalı |
| K-16 | Hangi zemin hareketi gerçekten mat ister | Diz üstü ve omurga/sakrum basınçlı hareketler "önerilir"; hiçbiri "zorunlu" değil (havlu alternatifi) | D2 |
| K-17 | Eklenecek L1 yüklü varyantlar | Hafif goblet squat (kutuya), destekli tek kol dambıl row, dambıl floor press, dambıl RDL (kısa açıklık); halterde L1 yok | D3; güvenlik sınırı gevşemeden |
| K-18 | Aile merdivenleri ve iz sıraları | Ek listeyle sunulacak (A2) | D7, D16 |
| K-19 | Diz ve bel hassasiyetinde aile kısıtları | Diz: derin/tam squat yerine kutuya squat ve sınırlı açıklık; bel: yüklü menteşede yük tavanı ve önce köprü ailesi; anti-ekstansiyon haftalık set tavanı (P15'te 14 set) | Denetim ek 1–2 |
| K-20 | Seans içi sıralama kuralı (§4.6) | Tablodaki gibi | ACSM-2009 |
| K-21 | Yeni başlayanda zıplama yasağının süresi | Temel faz boyunca; sonra tercih izin verirse düşük darbeli → zıplamalı | Mevcut kural |
| K-22 | Isınma yapısı ve süresi | Genel + kalıba özgü + yaklaşma seti; seansın ~%15'i | D15 |
| K-23 | Temel fazda en az set | 2 | Mevcut |
| K-24 | Dakikaya göre ana hareket tavanı | 10 dk: 3–4; 20 dk: 5; 30 dk: 6; 45 dk: 8 | D6 |
| K-25 | İlerleme ölçütleri (a)–(f), *N* ve *M* | N = 4 maruziyet, M = 2 hafta; son 3'ün 2'sinde üst sınır | İ3; "2 kolay yetmez" |
| K-26 | Basamak geçişinde başlangıç dozu | Aralığın alt sınırı, set −1 (isteğe bağlı) | D16 |
| K-27 | Rahatsızlık işareti: alınsın mı, alınırsa kuralı | Alınsın; o seans kolay basamak/değiştir; sonraki maruziyet 1 basamak aşağı; 2 ardışık işarette "sağlık profesyoneline danış" | Sağlık verisi → §10 |
| K-28 | Kontrol testinde "anlamlı gerileme" tanımı ve faz uzatma | Ana testte ≥%10 düşüş ve performans `hold` → +2 hafta | Ölçüm hatası payı |
| K-29 | Ara verme eşikleri (7/14/28 gün) ve etkileri | §4.10 tablosu | Belge §8; detraining |
| K-30 | Planlı ve uyarlanabilir toparlanma kuralları | Yüksek yük profilinde 4–6 haftada bir; tetikleyiciler §4.10 | Kullanıcı kuralı |
| K-31 | Düşük hacimli C0–C1'de toparlanma | Planlı yok; yalnızca tetikleyiciyle | Denetim ek 5 |
| K-32 | Başlangıç ağırlığı bulma yöntemi | Hedef tekrar, RIR 2–3 hissi | Pratik |
| K-33 | Yük artışı sınırları | Envanterde bir sonraki ağırlık; halter +2,5 kg; seans başına ≤%10 | ACSM-2009 (%2–10) |
| K-34 | Düşük enerjili seansın progresyona sayılmaması | Sayılmaz | Gürültüyü azaltır |
| K-35 | Kamera ROM/form verisinin rolü | Yalnızca ikincil sinyal; tek başına karar yok | İ7 |
| K-36 | Kamera hareketini "validated" yapma ölçütü | Tekrar sayımı doğruluğu ve yanlış pozitif oranı (değer önerilecek) | Ayrı çalışma |
| K-37 | Uygunluk taraması: soru seti, engelleme mi yönlendirme mi, muhafazakâr mod | PAR-Q+ benzeri 6–7 soru; yönlendir + muhafazakâr mod; engelleme yok | PAR-Q+; D20 |
| K-38 | Özel durumlar (gebelik/doğum sonrası, akut ağrı, yakın cerrahi, kronik hastalık) | Tarama içinde tek soru + muhafazakâr mod + uzman önerisi | Kapsam kararı |
| K-39 | Denetimde kalan açık nokta: diz hassasiyetinde `squat`, `sumo_squat`, `skater_step` | K-19 kapsamında karar | P08, P17 |

---

## 10. Gizlilik, KVKK ve veri güvenliği

- **Analytics.**
  - Yeni olaylar yalnızca işlev kullanımını sayar: `journey_swap`, `journey_readiness_set`, `journey_progression`. Parametreler: aile kimliği değil yalnızca kalıp; sayısal performans yok.
  - Tarama, rahatsızlık işareti, yük (kg), tekrar sayısı ve kapasite kademesi **asla** gönderilmez.
  - `analytics_privacy_test.dart` bu alanların hiçbir olayda bulunmadığını doğrular.
- **Sağlık verisi.**
  - Rahatsızlık işareti ve tarama sonucu sağlık verisi kabul edilir.
  - Cihazda tutulur. Hesap yedeğine yalnızca `metricsConsent` açık rızasıyla girer.
  - Tarama cevapları hiç saklanmaz.
  - Hukuk/KVKK görüşü A10 öncesi alınmalıdır.
- **Kamera.** Görüntü cihazdan çıkmaz (mevcut kural). Yalnızca sayısal özet kullanılır.
- **Firebase.** Yalnızca `breathe-flow-app` projesi geçerlidir. Bu plan canlı kurallara, üretim veritabanına veya ödeme sistemine dokunmaz. Yeni alanlar mevcut `progress` belgesine eklenir. Bir kural değişikliği gerekirse ayrı onayla yapılır.
- **Gizli bilgi.** Kaynak koda anahtar eklenmez.

---

## 11. Riskler ve açık sorular

| Risk | Etki | Önlem |
|---|---|---|
| İçerik boşlukları: L1 yüklü varyant, eksik merdiven basamakları | V2 hedef metrikleri tutmaz | A2'de boşluk listesi; görsel ve içerik üretimi paralel |
| Klinik onayın gecikmesi | A1–A4 bekler | A0 hemen başlayabilir; varsayılanlar bayrak arkasında, yayına kapalı |
| Kullanıcı girişi yükü (hareket bazlı zorluk, kg) | Uyum düşer | Hepsi isteğe bağlı; varsayılan tahmin; tek dokunuş |
| Sanal kullanıcı modelinin gerçeği yansıtmaması | Yanlış güven | "Simülasyon" etiketi; gerçek cihaz/beta kullanıcı testi ayrı adım |
| Göç sırasında devam eden yolculukların bozulması | Kullanıcı kaybı | V1 yolculuğu bitene kadar V1; açık "güncelle" onayı |
| Hesap birleştirmede log çakışması | Veri kaybı | `(ex, at)` anahtarlı birleşim; birleştirme testleri |
| Kapsamın büyümesi | Gecikme | A0–A4 ilk teslim (sabit ve kişisel program); A5–A8 ikinci; A9–A10 klinik/hukuk onayına bağlı üçüncü |

**Karar bekleyen sorular**

1. Bölüm 9'daki K-01…K-39: kabul, değişiklik veya ret.
2. A1 (V1 üzerinde hızlı P0 düzeltmeleri) V2'den önce ayrıca yayınlanacak mı? (Yayın kararı ayrıca senin onayınla verilir.)
3. Rahatsızlık işareti (K-27) ve uygunluk taraması (K-37) için KVKK görüşü kimden alınacak?
4. Hareket bazlı zorluk sorusu seans özetinde mi, set aralarında mı sorulsun? Öneri: özet; bölmesi az.
5. İlk teslimin kapsamı: A0–A4 mü, yoksa A5 (progresyon) de ilk teslimde mi?
