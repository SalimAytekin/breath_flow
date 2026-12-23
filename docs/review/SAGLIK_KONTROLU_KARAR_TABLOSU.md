# Sağlık kontrolü ve ağrı: merkezi mekanizma önerisi ve karar tabloları

23 Aralık 2026. **İnceleme ve öneri. Sekiz soru, klinik eşikler ve motor değiştirilmedi;** yalnız A1 ve A2 kararlaştırılıp uygulandı.
Klinik kararlar fizyoterapiste ait; "Kararın" sütunları boş bırakıldı. Giriş noktalarının tam listesi:
`SAGLIK_KONTROLU_GIRIS_NOKTALARI.md`.

## 1. Bugün nasıl çalışıyor?

Sekiz sorunun cevabı tek bir sonuca iner ve **yalnız bu sonuç** telefonda saklanır. Hangi soruya "evet" dendiği saklanmaz.

| Sonuç (kod) | Ne zaman | Kişisel antrenman | Diğer bütün antrenmanlar |
|---|---|---|---|
| `clear` | Hepsi hayır | Normal plan | Normal |
| `conservative` | Yalnız 5–8. sorulardan en az biri evet | Temkinli plan | **Etkisi yok** |
| `needsClearance` | 1–4. sorulardan en az biri evet | **Durur** (seans boş, "Başla" kapalı) | **Etkisi yok** |
| `cleared` | Durdurulan kişi "Bir sağlık profesyoneli onayladı"ya bir kez dokundu | Temkinli plan | **Etkisi yok** |
| sonuç yok | Yeni telefon, kontrol yapılmamış | Durur, kontrol istenir | **Etkisi yok** |

**Temkinli plan** (`Capacity.of`, `levelCap`, `v2_engine.dart`): en düşük hacim kademesi; ilk dönem 4 yerine 6 hafta; zorluk
ilk dönemde 1, sonrasında en çok 2; yüksek darbeli hareket yok; kas geliştirme hacmi ve süre doldurma eklenmez. Bu etki
soruya göre değişmez: tansiyon, diyabet, eklem sorunu ve hamilelik **aynı** planı alır.

## 2. Sekiz soru: karar tablosu

"Bugünkü sonuç" yalnız kişisel antrenman içindir. Diğer girişlerde hiçbir sorunun etkisi yok.

| # | Soru (ekrandaki metin) | Kod | Bugünkü sonuç | Bugün yapılmayan | Kararın: kişisel antrenman | Kararın: diğer antrenmanlar | Kararın: hangi hareketler |
|---|---|---|---|---|---|---|---|
| 1 | Doktorun kalp rahatsızlığın olduğunu söyledi mi? | `heartCondition` | Durur | Program, kütüphane, test açık | | | |
| 2 | Hareket ederken göğüs ağrısı oluyor mu? | `chestPain` | Durur | Aynı; ayrıca acil yönlendirme yok | | | |
| 3 | Baş dönmesiyle denge kaybı ya da bayılma yaşadın mı? | `dizziness` | Durur | Aynı; beyandan sonra denge hareketleri ayrıca elenmez | | | |
| 4 | Doktorun yalnızca gözetim altında egzersiz yapmanı söyledi mi? | `supervisedOnly` | Durur | Aynı; beyandan sonra gözetimsiz plan açılır | | | |
| 5 | Kontrolsüz yüksek tansiyonun var mı? | `bloodPressure` | Temkinli plan | İzometrik tutuş, nefes tutma, baş aşağı duruş ayrıca elenmez | | | |
| 6 | Diyabet gibi süregen bir rahatsızlığın var mı? | `chronicCondition` | Temkinli plan | Hangi rahatsızlık olduğu bilinmez | | | |
| 7 | Hareketle kötüleşen bir kemik ya da eklem sorunun var mı? | `boneJoint` | Temkinli plan | Hangi eklem olduğu sorulmaz; diz/bel tercihi kendiliğinden açılmaz | | | |
| 8 | Hamile misin ya da son 6 ayda ameliyat oldun mu? | `pregnancySurgery` | Temkinli plan | İki farklı durum tek soruda; sırtüstü ya da karın hareketleri ayrıca elenmez | | | |

"Bugün yapılmayan" sütunu yapılması gerektiği anlamına gelmez; yalnız kodda olmadığını söyler.

Her soru için seçebileceğin sonuçlar: **normal · uyarı göster · temkinli plan · belirli hareketleri çıkar · tamamen durdur**.

### Sorulardan bağımsız kararlar

| # | Konu | Bugün | Kararın |
|---|---|---|---|
| S1 | "Onaylandı" beyanı | Tek dokunuş, süresiz, geri alınamaz | |
| S2 | Kontrolün geçerlilik süresi | Süresiz; yalnız yeni telefonda yeniden sorulur | |
| S3 | Sonucu değiştirmek (ör. hamilelik bitti, yeni tanı) | Ayarlarda yolu yok | |
| S4 | Sonuç yokken diğer antrenmanlar | Açık | |
| S5 | Eski (V1) planı olanlar | Kontrol hiç sorulmaz | |
| S6 | Başlangıç ve kontrol testi | Durdurulan kişiye de açık | |
| S7 | Nefes egzersizleri (nefes tutma içerenler) | Herkese açık | |
| S8 | Kısa molalar | Herkese açık | |
| S9 | Yarım kalan seansa devam, kontrol sonradan durdurduysa | Devam edilir | |

## 3. Öneri: tek kontrol noktası

Bugün başlatma dört ayrı yoldan yapılıyor. Önerilen, hepsinin aynı soruyu sorduğu tek işlev:

```
WorkoutGate.check(başlatılacak iş) → izin ver | uyar | hafiflet | hareket çıkar | durdur
```

| Giriş | Bugünkü yol | Bağlanacağı yer |
|---|---|---|
| Kişisel antrenman, hazır program, kısa mola, özel seans, kütüphane "Dene" | `SessionPlayerScreen.beforeStart` | `beforeStart` içinde tek çağrı |
| Yarım seansa devam ve baştan başlatma | `beforeStart` | Aynı çağrı |
| Kamera koçuyla tek hareket | `CoachLauncher.start` | Ayrı çağrı eklenir |
| Başlangıç ve kontrol testi | `openCheckpoint` | Ayrı çağrı eklenir |
| Nefes | `BreathSetupScreen` | S7 kararına göre |

- **Kural tablosu koddan ayrı durur:** soru × giriş türü × sonuç. Senin doldurduğun tablo olduğu gibi oraya yazılır;
  sonraki değişiklikte ekran koduna dokunulmaz.
- **Güvence testi:** oynatıcı, kamera koçu ve test ekranı bu kapıdan geçmeden açılırsa test kırılır. Yeni bir giriş
  eklendiğinde kontrol unutulamaz.
- **Önizleme:** aynı kapı, "Başla"nın neden kapalı olduğunu önizlemede de söyler; kullanıcı son adımda sürprizle karşılaşmaz.
- **İlk sürüm davranışı değiştirmez:** kapı önce bugünkü kurallarla kurulur, kararların ayrı bir adımda girer.

**Soruya göre farklı kural istersen bir veri kararı gerekir.** Bugün yalnız genel sonuç saklanıyor ve ekranda
"Cevapların cihazından çıkmaz; yalnızca sonuç saklanır" yazıyor. Soru bazında kural için hangi sorulara "evet" dendiği de
telefonda saklanmalı (hesaba gitmeden). O zaman bu cümle ve gizlilik metni hukukçuyla güncellenmeli; mevcut
kullanıcılara kontrol yeniden sorulmalı. Tek genel sonuçla yetinirsen bunların hiçbiri gerekmez.

## 4. Ağrı bildirimi

### Bugün ne oluyor?

| Durum | Ne kaydediliyor? | Sonra ne oluyor? |
|---|---|---|
| Kişisel antrenman, **ana bölüm** | Hareket, set, "rahatsızlık var"; yalnız telefonda | Aile bir basamak geriler; 14 günde aynı ailede 2 bildirim aileyi durdurur |
| Kişisel antrenman, **ısınma ya da soğuma** | **Hiçbir şey** | Sonraki seansta aynı hareket gelebilir |
| Hazır program, özel seans, kütüphane, kısa mola | **Hiçbir şey** | Kişisel plan bu ağrıyı bilmez; alternatif de önerilmez |
| Kamera koçuyla tek hareket | Ağrı düğmesi yok; yalnız "Ağrı olursa dur" yazısı | — |
| "Bu belirtilerden biri var: seansı bitir" | Olağan ağrıyla aynı kayıt; **ciddi olduğu saklanmaz** | Aynı gün yeni antrenman açılabilir |
| Ağrı bildirildi, seans sonucu görülmeden uygulama kapandı | Yalnız yarım seans kaydında, o gün için | Ertesi gün kaybolur |

Kaynak: `journey_logs.dart` `logsFromPlayer`, `session_player_screen.dart` `_pain`, `progression.dart` `familyState`,
`v2_engine.dart` `pausedFamilies`.

### Aynı seansta ağrı bildirilen harekete geri dönme

Düzeltmeden önceki durum:

Sabit lunge'da ağrı → Squat seçilir → Squat'ta da ağrı → ilk öneri yeniden **Sabit lunge**.

Neden: öneri listesi hazırlanırken motora üç bilgi verilir: planın geçmişi, seanstaki hareketler ve o anki hareket. Bu
seansta bildirilen ağrılar (`stoppedForDiscomfort`) verilmez; geçmişe de ancak seans sonunda yazılır. Lunge listeden
değiştirildiği için "seansta var" elemesine de takılmaz. Dönüşün iki yolu daha var:
- **Normal "Hareketi değiştir"** ağrı bildirilen hareketi de önerebilir; orada ağrı elemesi hiç çalışmaz.
- **Yarım seansa devam** edilince ağrı bildirilen hareketler listeden çıkar (bu doğru çalışıyor), ama devam sırasında
  açılan öneri listesi onları bilmez.

**Düzeltildi (23 Aralık 2026).** Karar: bu seansta ağrı bildirilen hareket yeniden gelmez; ailesi yasaklanmaz.
- Uygulandığı yerler: ağrı önerileri, normal "Hareketi değiştir", "Hareket zor geldi", seansın ilerideki tekrarları (ısınma ve
  soğuma dahil), yarım seansa devam ve "Baştan başla". Kişisel plan, hazır program, özel seans ve kütüphanede aynı kod çalışır.
- **Aynı hareketin başka kimliği** de sayılır (`same_movement.dart`). Kütüphanede 12 grup bulundu; yalnız ağırlık, alet ya da
  tempo farklı. İkisi neredeyse birebir: `dumbbell_row` ile `supported_dumbbell_row`, `box_squat` ile `sit_to_stand`.
- Yeni kalıcı sağlık kaydı yok: engel bellekte, seans boyunca durur. Yarım seans kaydı önceden olduğu gibi o gün için saklar.
- Değişmeyen: kişisel antrenmanda ağrı sonrası **öneri listesi** aynı aileyi eskiden beri dışarıda bırakır (motor kuralı).
  Bu bir yasak değildir, hareket seansta varsa oynanır; klinik uygunluk değerlendirmesinde ele alınacak.

| Grup | Kimlikler |
|---|---|
| Squat | `squat`, `tempo_squat`, `goblet_squat` |
| Sandalyeye squat | `box_squat`, `sit_to_stand`, `goblet_box_squat` |
| Sumo squat | `sumo_squat`, `dumbbell_sumo_squat` |
| Sabit lunge | `split_squat`, `dumbbell_split_squat` |
| Geri lunge | `reverse_lunge`, `dumbbell_reverse_lunge` |
| Köprü | `glute_bridge`, `dumbbell_glute_bridge`, `barbell_glute_bridge` |
| Topuk kaldırma | `calf_raise`, `dumbbell_calf_raise` |
| Kalça menteşesi | `hip_hinge_drill`, `dumbbell_rdl`, `barbell_rdl` |
| Tek bacak menteşe | `single_leg_rdl`, `dumbbell_single_leg_rdl` |
| Tek kol çekiş | `dumbbell_row`, `supported_dumbbell_row` |
| Yer presi | `dumbbell_floor_press`, `barbell_floor_press` |
| Biceps curl | `dumbbell_biceps_curl`, `barbell_curl`, `band_biceps_curl` |

| # | Karar | Seçenekler | Kararın |
|---|---|---|---|
| A1 | Bu seansta ne önerilmesin? | yalnız o hareket · bütün ailesi · aynı bölgeyi yükleyenler (bölge bilgisi gerekir) | **Yalnız o hareket** (başka kimlikleri dahil) |
| A2 | Bu kural normal "Hareketi değiştir"de de geçerli olsun mu? | evet · hayır | **Evet** |
| A3 | Aynı seansta ikinci ağrı bildirimi | öneri sürsün · yalnız "çıkar" · seansı bitirmeyi öner | |
| A4 | Bölge sorulsun mu? | hayır · kısa liste (hangileri?) | |
| A5 | Bölge bilinmiyorken aynı kasları yükleyen hareket önerilsin mi? | evet (bugün) · hayır, yalnız "çıkar" | |
| A6 | Isınma ve soğumadaki ağrı kaydedilsin mi? | evet · hayır (bugün) | |
| A7 | Program, özel seans ve kütüphanedeki ağrı kişisel planı etkilesin mi? | evet · hayır (bugün) | |
| A8 | Ciddi belirtiden sonra | aynı gün uyarı · belirli süre durdurma · sağlık kontrolünü yeniden sorma · değişiklik yok (bugün) | |
| A9 | Kamera koçu tek harekette ağrı düğmesi | eklensin · eklenmesin (bugün) | |

## 5. Senden beklenen

1. Bölüm 2'deki sekiz satır ve S1–S9.
2. Bölüm 4'teki A3–A9 (A1 ve A2 kararlaştı ve uygulandı) ve 12 grubun onayı.
3. Soru bazında mı, tek genel sonuçla mı ilerleyeceğimiz (veri ve hukuki metin etkisi var).

Sıra önerisi: önce davranışı değiştirmeyen ortak kapı ve güvence testi, sonra bölüm 2 kararları.
