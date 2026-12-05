# BreatheFlow – Başlangıç Değerlendirmesi

**Tarih:** 5 Aralık 2026
**Kapsam:** Kaynak kod (3 yerel kopya + GitHub), emülatörde çalışan uygulama, Google Play mağaza sayfası, Google Play Console, güncel teknoloji, rakip ve düzenleme araştırması (ön seviye).
**Durum:** Bu belge yalnızca analizdir. Hiçbir kaynak kod dosyası değiştirilmedi.

**Etiketler**

| Etiket | Anlamı |
|---|---|
| ✅ **Doğrulandı** | Kodda, çalışan uygulamada veya Play Console'da kendim gördüm. |
| 🟡 **Çıkarım** | Kanıta dayalı yorum; kesin değil. |
| ❓ **Doğrulanmadı** | Erişemedim ya da test edemedim. |

**Önem dereceleri:** 🔴 Kritik · 🟠 Yüksek · 🟡 Orta · ⚪ Düşük

---

## 0. Önce bilmen gereken üç şey

1. **Mağazadaki uygulamada Beden/AI kısmı yok.** ✅ Yayındaki sürüm 1.1.1, 24 Şubat 2026'da yayınlandı. Yalnızca nefes, ses ve uyku özelliklerini içeriyor. Beden bölümü, AI koçluk ve native ML Kit kodu Mart–Nisan 2026 commit'lerinde eklenmiş ve hiç yayınlanmamış. Aşağıda anlattığım sahte ekranlar kullanıcılara ulaşmadı. Bu iyi bir haber.

2. **Projenin üç farklı kopyası var ve hiçbiri tek başına "gerçek" değil.** ✅

   | Konum | Durum |
   |---|---|
   | GitHub `main` (`2533a84`, 6 Nisan 2026) | Bu analizin ana kaynağı; `C:\Users\salim\breath_flow` buradan klonlandı. |
   | `C:\breath\breath_flow` | Aynı commit, artı **35 commit edilmemiş değişiklik** (13 Nisan). Beden ekranlarının büyük bir yeniden tasarımı: +5.587 / −2.318 satır ve 13 yeni dosya. İçinde "Form Check – sınırlı beta" girişi var: Sit-to-Stand ve Wall Push-Up. Bu sürümü çalıştırmadım. |
   | `C:\breath_flow` | Aynı commit, artı sürüm `1.1.2+10` ve `targetSdk = 36` (31 Ağustos). |

   Bu değişiklikler hiçbir yerde yedeklenmemiş. İlk iş olarak bunları ayrı branch'lere alıp GitHub'a göndermeyi öneriyorum (onayınla).

   **Güncelleme (6 Aralık, yedekleme):** Yedekleme tamamlandı. Nisan çalışması ve `1.1.2+10` / `targetSdk 36` değişikliği `master` dalına commit edilip GitHub'a gönderildi; Nisan çalışmasının kopyası ayrıca `backup/2026-04-body-redesign` dalında. Diğer iki yerel kopya artık yok; tek kopya `C:\breath\breath_flow`. Ürün kararları: [`docs/decisions/2026-12-06-urun-kararlari.md`](../decisions/2026-12-06-urun-kararlari.md).

   **Güncelleme (6 Aralık):** En ileri kod `C:\breath\breath_flow`. Bu kopya derlenip emülatörde ayrıca incelendi; sonuçlar ve hangi bulguların değiştiği **16. bölümde**. Bölüm 3–5'teki Beden arayüzü bulguları GitHub sürümüne aittir.

3. **Bahsettiğin "indirme artışı" Play Console verilerinde görünmüyor.** ✅ Ayrıntılar 6. bölümde. Kullanıcıların yaklaşık %97'si, reklam yaptığın Şubat ve Mart 2026'da geldi. Sonrasında ayda 3–14 yeni kullanıcı geliyor. Artışı hangi ekranda gördüğünü söylersen oraya da bakarım.

---

## 1. Mevcut uygulamayı nasıl anladım

### Yayındaki sürüm (1.1.1)

Mağaza açıklamasına ve Şubat commit'ine göre ✅ yayındaki sürüm şunları içeriyor:

- nefes egzersizleri (kutu nefesi, 4-7-8),
- rahatlatıcı sesler ve mikser,
- elle girilen uyku günlüğü ve analizi,
- rüya/duygu günlüğü,
- mood bazlı öneriler,
- Firebase hesabı,
- AdMob reklamları,
- aylık ve yıllık abonelik.

Desteklenen diller Türkçe, İngilizce, Almanca ve İspanyolca.

### GitHub `main` (emülatördeki debug build)

Bu sürümde üst kısımda bir **Zihin / Beden** geçişi var. Beden modunda şunlar yer alıyor:

- **Programlar.** 21 Day Posture Reset, Neck Pain Relief, Office Back Rescue ve benzerleri; dört kategoride toplam 13 program.
- **"AI Posture Scan" ekranı.**
- **Ayrı bir "AI Fitness Koçu" kataloğu.** Üç aktif egzersiz (Boyun Eğme, Squat, Omuz Germe) ve üç "yakında" egzersiz.

Kamera akışı native tarafta çalışıyor: Android'de Java, CameraX ve ML Kit; iOS'ta Swift ve ML Kit pod'ları.

---

## 2. Mevcut ürün kimliği

| Alan | Gözlem |
|---|---|
| Mağaza adı | "BreathFlow - Nefes Egzersizi" ✅ |
| Console'daki ad | "BreathFlow: Breathing exercise" ✅ |
| Uygulama içi ad | "BreatheFlow" (profil ekranı), "BreathFlow" (Android etiketi) ✅ |
| Geliştirici adı | **"Dxdiag"** ✅. Güven ve profesyonellik algısını zayıflatıyor. |
| Kategori | Sağlık ve Fitness |
| Mağaza vaadi | Mental sağlık, uyku, rüya günlüğü, odak sesleri. Fitness ya da AI'dan hiç söz edilmiyor. |
| Uygulama içindeki vaat (main) | "Zihin + Beden"; Beden tarafında "AI destekli terapi programı" ve "Fizik Tedavi Poz Algılama". |

**Sonuç.** 🟡 Ürünün net bir kimliği yok:

- İsim nefesi anlatıyor.
- Mağaza uyku ve rüyayı anlatıyor.
- Uygulama içi yeni kısım fizyoterapiyi ve AI koçluğu anlatıyor.
- Aynı ürün için üç farklı yazım kullanılıyor (BreathFlow, BreatheFlow, Breathe Flow).

Bir kullanıcının "bu uygulama ne için?" sorusuna tek cümlelik bir cevap yok.

---

## 3. UI/UX değerlendirmesi

Emülatörde (Pixel benzeri, Android 16, 1280×2856) debug build ile denedim. Ekran görüntüleri: `C:\Users\salim\AppData\Local\Temp\claude\s\572038625167\scratchpad\shots\`

### Güçlü yönler

- **Görsel kalite ortalamanın üstünde.** ✅ Zihin modundaki görseller (ateş, doğa, gece) atmosferik ve tutarlı.
- **Hazırlık ekranı doğru fikirleri içeriyor.** ✅ Telefonu yerleştirme, kadraj, ışık bilgisi ve *"Kamera görüntülerin sadece cihazında işlenir"* güvencesi var.
- **Egzersiz detay ekranları düzgün yapılandırılmış.** ✅ Süre, zorluk, tekrar, "Nasıl yapılır" ve telefon pozisyonu bilgileri var.

### Sorunlar

| # | Sorun | Önem | Davranışa ve dönüşüme etkisi |
|---|---|---|---|
| U1 | **AI Posture Scan sahte.** Kamera açılmıyor; 2–3 saniyelik animasyondan sonra herkese **72/100** puanı ve aynı iki "Tespit Edilen Sorun" gösteriliyor (Forward Head Posture, Rounded Shoulders). ✅ `mock_posture_scan_screen.dart:27-31` | 🔴 | Yayınlansaydı en hızlı güven kaybına yol açacak özellik buydu. Kullanıcı bunu bir kez fark ederse uygulamadaki her "AI" iddiasından şüphelenir; yorumlarda da bu konuşulur. Mağaza politikası açısından "yanıltıcı işlev" riski taşıyor. |
| U2 | **"Antrenmanı Başlat" egzersiz yaptırmıyor.** Butona basılınca anında "Harika İş Çıkardın! 21 Day Posture Reset tamamlandı · 10 dk" ekranı açılıyor. ✅ `ai_program_detail_screen.dart:254` | 🔴 | Programların hepsi şu an sadece vitrin. Elde tutmanın temel döngüsü (yap → ilerle → geri dön) yok. |
| U3 | **"AI" etiketli egzersizlerin çoğunda analiz yok.** Chin Tuck, Wall Angels, Squat, Push Up ve Plank "AI" rozeti taşıyor. Android'de gerçek analizör yalnızca boyun yana eğme için var. ✅ | 🔴 | Vaat ile işlev uyuşmuyor. |
| U4 | **Gerçek kamera akışı saklı.** Beden modundan açılmıyor; Zihin modunda Library sayfasının en altındaki "🏋️ AI Fitness Asistanı" test kartından açılıyor. ✅ `explore_screen.dart:124` | 🟠 | Ürünün ana değeri olacak özellik keşfedilemiyor. |
| U5 | **Dil karışık.** Zihin ana ekranı İngilizce ("Good Evening"), geçiş Türkçe ("Zihin/Beden"), Beden ekranı Türkçe başlık ve İngilizce program adları ("Posture & Therapy"). Native ekran metinleri koda gömülü Türkçe. ✅ | 🟠 | Profesyonellik algısı düşüyor. Dört dil destekleniyor gibi görünüyor ama AI kısmı yalnızca Türkçe. |
| U6 | **Premium teklifinin fiyatı görülmeden giriş isteniyor.** "Relax Deeper" kartı fiyatı ve planları göstermeden "Log in first" diyalogunu açıyor. ✅ | 🟠 | Ödeme hunisinin en başına bir engel konmuş. Genelde ilk önce değer ve fiyat gösterilir, hesap satın alma anında ya da sonrasında istenir. |
| U7 | **Banner reklam içeriğin üstünde.** Alt menünün hemen üstünde sabit duruyor ve kartları kesiyor. ✅ | 🟡 | Rahatlama uygulamasında reklam, ürünün vaadiyle çelişiyor. Kamera koçunda dikkat dağıtıcı olur. |
| U8 | **Bildirim izni yanlış zamanda soruluyor.** Kamera seansının ortasında sistem diyalogu çıkıyor. ✅ | 🟡 | Hem izin oranını hem seans deneyimini düşürür. |
| U9 | **Kamera ekranı yoğun ve teknik.** "Genel Doğruluk %36", "Akıcılık", "Stabilite", "Fizik Tedavi Poz Algılama" ifadeleri var. Ekranda kimse yokken bile doğruluk yüzdesi gösteriliyor. ✅ (Debug panelleri release'te gizleniyor ama doğruluk yüzdesi ve başlık kalıyor; release build'i çalıştırmadım ❓) | 🟠 | Anlamı olmayan bir sayı güven vermez, kafa karıştırır. "Fizik tedavi" ifadesi düzenleyici risk taşıyor (bkz. 10. bölüm). |
| U10 | **Hazırlık talimatı belirsiz.** "Telefonu yere, ~2 m uzağa koy ve arkana yasla" deniyor; telefonun neye yaslanacağı anlaşılmıyor. Squat yan görünüm gerektirir; bu ayrım yapılmıyor. ✅ | 🟡 | Yanlış kurulum kötü algılamaya, kötü algılama da "AI çalışmıyor" algısına yol açar. |
| U11 | **Kalori değerleri gerekçesiz.** Boyun eğme için "10 cal", squat için "45 cal" deniyor; kişiden bağımsız sabit sayılar. ✅ | ⚪ | Küçük ama güveni aşındıran bir detay. |

Onboarding ekranını görmedim; emülatörde onboarding önceden geçilmişti. ❓ Responsive davranışı yalnızca tek ekran boyutunda gördüm. ❓

---

## 4. Teknik mimarinin mevcut durumu

### Genel tablo ✅

- **Flutter (Dart 3.7):** 135 Dart dosyası, yaklaşık 55.500 satır. State yönetimi için Provider kullanılıyor (12 provider).
- **Firebase:** Auth, Firestore, Storage, Analytics, Crashlytics ve Remote Config.
- **Gelir:** AdMob reklamları ve `in_app_purchase` ile abonelik.
- **Çok büyük ekran dosyaları:** `sleep_analytics_screen.dart` 2.246 satır, `breathing_screen.dart` 1.975, `sleep_journal_screen.dart` 1.837, `profile_screen.dart` 1.804. İş mantığı ve arayüz iç içe.
- **`flutter analyze` sonucu: 1.125 sorun.**
  - 11 hata: `lib` içindeki 2 hata ölü kodda (`bicepsCurlRight` tanımsız), 6'sı `mlkit_reference` klasöründe, 3'ü testlerde.
  - 54 uyarı.
  - 966 deprecation (çoğu `withOpacity`).
- **Testler: 47 testin 28'i başarısız.** AI, poz ve egzersiz mantığı için hiç test yok.
- **Impeller kapalı** (manifest). Android'de bu tercih bilinçli olabilir; yeniden ölçülmesi gerekiyor.

### Sorunlar

| # | Bulgu | Önem |
|---|---|---|
| T1 | **Kullanılmayan bir paket yüzünden `minSdk` 31.** `flutter_pose_detection` (MediaPipe) paketi yalnızca `pose_detector_service.dart` içinde kullanılıyor, o servis de hiçbir yerde başlatılmıyor. Yine de `minSdk 31` (Android 12) gerektiriyor ve `build.gradle.kts` buna göre ayarlanmış. Yayındaki sürüm `minSdk 23`. Bu kod yayınlanırsa Android 11 ve öncesindeki tüm cihazlar (özellikle Türkiye'deki düşük ve orta segment) güncellemeyi alamaz. ✅ | 🔴 |
| T2 | **Yayındaki sürüm gelecekteki güncellemeleri engelleyebilir.** Şubat build'i Flutter varsayılan `targetSdk` (35) ile derlenmiş. `C:\breath_flow` içindeki not, 31 Ağustos 2026'dan sonra güncellemeler için API 36'nın zorunlu olduğunu söylüyor. Bu notu resmi kaynaktan doğrulamadım ❓. Doğruysa bir sonraki güncelleme API 36 hedeflemeli. | 🟠 |
| T3 | **Ölü kod ve kopya kod.** Kullanılmayanlar: `ExerciseController`, Dart validator'ları, `PoseDetectorService`, `camera` ve `heart_bpm` paketleri, `app_strings_backup.dart`. `mlkit_reference/` klasörü 9 MB, 111 dosya; Google örnek uygulamasının tamamı (tflite modelleri dahil) repoda duruyor. Android'de örnekten kopyalanmış `PoseClassifierProcessor` ve `RepetitionCounter` sınıfları var; koçluk akışında kullanılmıyorlar. ✅ | 🟡 |
| T4 | **Premium kendine verilebiliyor.** Firestore kuralları `users/{uid}/premium/*` yolunu istemcinin yazmasına açık bırakıyor. Satın alma doğrulaması sunucuda yapılmıyor; durum `SharedPreferences` ve istemcinin yazdığı Firestore belgesiyle tutuluyor. Teknik bilgisi olan bir kullanıcı premium'u kendine verebilir. ✅ (kural ve kod okuması; istismarı denemedim) | 🟠 (gelir küçük olduğu için şimdilik yüksek, kritik değil) |
| T5 | **Ödeme profilinde acil bir uyarı var.** Console'da "Ödeme hesabınızda ilgilenmeniz gereken acil bir sorun" mesajı görünüyor. Uyarının içeriğini açmadım ❓ | 🟠 |
| T6 | **Paket ve namespace adlandırması karışık.** `applicationId` `com.breatheflow.app`, namespace `com.breathflow.app`. `MainActivity.kt` dosyası `com/example/breathe_flow/` klasöründe duruyor ama `com.breathflow.app` paketini bildiriyor. ✅ Çalışıyor ama kafa karıştırıyor. | ⚪ |
| T7 | **Yerelleştirme altyapısı var ama AI modülü kullanmıyor.** `easy_localization` kurulu, fakat AI ekranları ve native taraftaki tüm metinler koda gömülü Türkçe. ✅ | 🟡 |
| T8 | **Kişisel veriler yaygın toplanıyor.** Uyku, günlük ve rüya verileri Firestore'da; kurallar yalnızca sahibine erişim veriyor (iyi). Mağazadaki veri güvenliği formunda "Kişisel bilgiler, Finansal bilgiler ve 4 veri türü daha" yazıyor. Kamera tamamen cihazda kalıyor (iyi). ✅ | ⚪ |

---

## 5. Kamera ve yapay zekâ altyapısının gerçek durumu

Bu bölüm senin hatırladıklarını büyük ölçüde doğruluyor, ama birkaç kritik farkla.

### Gerçekte ne var ✅

```
Flutter (FitnessExerciseScreen)
   │  MethodChannel "startExerciseCoaching"
   ▼
MainActivity.kt ──startActivity──► ExerciseCoachingActivity (native, Java)
                                     ├─ CameraXLivePreviewActivity (Google örneğinden uyarlama)
                                     ├─ ML Kit Pose Detection 18.0.0-beta5 (base + accurate SDK ikisi birden)
                                     ├─ PoseDetectorToExerciseAdapter (statik singleton)
                                     ├─ ExerciseCoachProcessor (her ~150 ms'de bir poz → ~7 analiz/sn)
                                     ├─ PoseStabilizer, CoachingFeedbackManager (2 sn mesaj kısıtlaması)
                                     └─ ExerciseAnalyzerFactory
                                          ├─ NeckSideBendAnalyzer  ← tek gerçek analizör (Android)
                                          └─ GenericExerciseAnalyzer ← geri kalan her şey
```

- **iOS:** Aynı mimari Swift ile yeniden yazılmış. iOS'ta üç analizör var: NeckSideBend, **Squat** ve **ShoulderStretch**. Android'de ise yalnızca NeckSideBend var. **İki platform farklı davranıyor.**
- **Emülatör ölçümü:** 640×480 görüntüde dedektör gecikmesi yaklaşık 29 ms ✅. Emülatör gerçek cihazı temsil etmez; düşük segment telefonlarda ölçüm yapılmadı ❓

### Kritik bulgular

| # | Bulgu | Önem |
|---|---|---|
| A1 | **Generic analizör form değerlendirmiyor ama "mükemmel form" diyor.** Analizör yalnızca landmark görünürlük ortalamasına ve gövde noktalarının hareket hızına bakıyor. Görünürlük 0,8'in üstündeyse ve kişi hareket ediyorsa **"🎯 Mükemmel! Formunuz harika."** mesajını veriyor. Flutter'dan gelen `rules` ve `feedbackRules` saklanıyor ama hiç kullanılmıyor. Emülatörde Squat seçince bu analizörün çalıştığını logcat ile doğruladım. ✅ `GenericExerciseAnalyzer.java:168-176` | 🔴 |
| A2 | **Seans sonuçları Flutter'a ulaşmıyor.** Flutter'ın dinlediği EventChannel, `MainActivity` içindeki processor'a bağlı. Kameradan gelen pozlar ise `ExerciseCoachingActivity`'nin kendi oluşturduğu **ikinci** processor'a gidiyor. Bu yüzden Flutter tekrar sayısını ve doğruluğu hiç almıyor. Özet ekranındaki "mükemmel tekrar" sayısı şu formülle *uyduruluyor*: `accuracy > 0.8 ? repCount : repCount * 0.7`. Seans geçmişi hiçbir yere kaydedilmiyor. ✅ `fitness_exercise_screen.dart:140-145` (kod okuması; native ekrandan Flutter özetine dönüşü emülatörde sonuna kadar izleyemedim ❓) | 🔴 |
| A3 | **"Doğruluk %" ölçüsünün tanımı yok.** Analizörlerin döndürdüğü elle seçilmiş sabitler (0,25 / 0,35 / 0,85 gibi) bir de üstel ortalamadan geçiyor. Fizyolojik ya da biyomekanik bir karşılığı yok. ✅ | 🟠 |
| A4 | **Değerlendirme mantığı iki dilde, iki kez yazılıyor.** Her egzersiz Java ve Swift'te ayrı ayrı yazılmak zorunda. Eşikler de sabit kodlu ve iki platform zaten farklılaşmış. Ölçeklenmez. ✅ | 🟠 |
| A5 | **Belirsizlik yönetimi zayıf.** Neck analizöründe kulak ve omuz güveni 0,5'in altına düşerse "kalite düşük" mesajı veriliyor; bu iyi. Ama kamera açısı, yanlış görünüm (önden/yandan) ve vücut oranı için kalibrasyon yok. Generic analizörde ise hiçbiri yok. ✅ | 🟠 |
| A6 | **NeckSideBendAnalyzer iyi bir prototip.** Durum makinesi, EMA yumuşatma, tutma süresi, iki taraf, güvenli açı üst sınırı ve aşamalı geri bildirim var. Eşikler 30° → 22° gibi elle düşürülmüş; neden düşürüldüğü belgelenmemiş. Kompansasyon kontrolü yok: omuz elevasyonu ve gövde lateral fleksiyonu algılanmıyor. ✅ | — (korunacak temel) |
| A7 | **Kullanılmayan MediaPipe yolu.** `flutter_pose_detection` paketi denenmiş, sonra native ML Kit'e geçilmiş, ama paket ve servis projede kalmış (bkz. T1). ✅ | 🟡 |

### Teknoloji seçenekleri

Kısa özet ve kendi yorumum:

| Seçenek | Not |
|---|---|
| **ML Kit Pose (mevcut)** | Cihaz üzerinde çalışıyor, ücretsiz, 33 nokta, Android ve iOS'ta var. Ama **hâlâ beta** (`18.0.0-beta5`) ve son güncellemesi Ağustos 2024; Temmuz 2026 sürüm notlarında da güncellenmemiş görünüyor ([kaynak](https://developers.google.com/ml-kit/release-notes)). Bakımsız kalma riski orta. |
| **MediaPipe Pose Landmarker** | Aynı BlazePose ailesinden. Lite, full ve heavy model seçenekleri, "world landmarks" (metrik 3B tahmin), GPU delegesi ve segmentasyon maskesi var. Aktif olarak geliştiriliyor ([kaynak](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker)). Düşük segment cihazlar için resmi benchmark bulamadım. |
| **MoveNet (TFLite / LiteRT)** | 17 nokta; ayak, el ve yüz ayrıntısı yok. Hızlı ama bu ürün için nokta sayısı yetersiz kalabilir. |
| **Apple Vision** | Yalnızca iOS. 2B'de 19 eklem, iOS 17 ve üstünde 3B vücut pozu. Android ile ortak kod yazılamaz. |
| **Özel eğitilmiş model** | Şimdilik gereksiz. Önce kural tabanlı motor ve etiketli veri gerekiyor; ML ancak kuralların yetmediği yerde (faz sınıflandırma, kompansasyon) mantıklı olur. |

**Önerim.** 🟡 Şu aşamada **dedektörü değiştirmek ana sorunu çözmez.** ML Kit ile MediaPipe aynı model ailesinden geliyor; doğruluk farkları sınırlı olacaktır (ölçülmedi ❓).

Asıl eksik **değerlendirme motoru** ve **mimari**:

- Native taraf yalnızca kamerayı ve poz tespitini yapsın; normalize edilmiş landmark akışını (33 nokta × 4 değer, 15–30 fps; saniyede birkaç KB) Flutter'a göndersin.
- Değerlendirme **tek bir Dart motorunda**, bildirimsel egzersiz tanımlarıyla çalışsın.
- Böylece dedektör ileride değiştirilebilir hale gelir; o kararı da düşük ve orta segment cihazlarda yapılmış bir ölçüme göre veririz.

Bu öneri bir prototip ve ölçüm gerektiriyor. Özellikle iskelet çiziminin kamera görüntüsüyle senkronu ve kanal gecikmesi ölçülmeli. Ölçmeden "kesin çalışır" demiyorum.

---

## 6. Mağaza ve kullanıcı istatistikleri

Kaynak: Play Console, 5 Aralık 2026. ✅

### Yeni kullanıcı edinme (aylık)

| Ay | Yeni kullanıcı | Not |
|---|---:|---|
| Oca 2026 | 4 | |
| **Şub 2026** | **675** | Bangladeş 172, Hindistan 95, Türkiye 64, Küba 14 |
| **Mar 2026** | **813** | **Türkiye 764 (%94)** |
| Nis 2026 | 6 | |
| May 2026 | 7 | |
| Haz 2026 | 14 | |
| Tem 2026 | 10 | |
| Ağu 2026 | 5 | |
| Eki 2026 | 3 | |
| Kas 2026 | 3 | |

Eylül satırı tabloda yer almadı; 0 olabilir ❓.

**Son 28 gün**

| Metrik | Değer | Değişim |
|---|---:|---:|
| Mağaza gösterimi | 258 | +%35 |
| Edinme | 4 | −%60 |
| İlk açılış | 1 | −%67 |
| Aylık aktif cihaz | 29 | −%22 |
| 7 günlük tutma | veri yok | |

**Diğer göstergeler**

- **Uygulamanın yüklü olduğu kullanıcı:** yaklaşık 180. Türkiye %46, Bangladeş %8, Küba %5, Hindistan %5.
- **Son 90 gün:** Keşfet'ten 6 kullanıcı; mağaza girişi dönüşüm oranı %27,78 (çok küçük örneklem).
- **Gelir (son 28 gün):** ₺70. Muhtemelen tek bir abone 🟡.
- **Kalite:** Crash ve ANR oranı yok, puan yok (yeterli veri olmadığı için).
- **Mağaza sayfası:** "1 B+ indirme"; son güncelleme 24 Şubat 2026. Yorumları ayrıca incelemedim; puan verisi oluşmamış ❓

### Yorumum 🟡

- **Organik büyüme yok.** Toplam yaklaşık 1.540 yeni kullanıcının ~1.490'ı iki kampanya ayında geldi. Kampanyalar bitince edinme ayda tek haneli sayılara indi.
- **Şubat'taki dağılım düşük kaliteli trafiğe işaret ediyor.** Bangladeş, Hindistan ve Küba ağırlığı, genellikle optimize edilmemiş, global hedefli reklamlardan gelir. Bu kullanıcıların premium'a dönüşme ihtimali çok düşük.
- **Tutma çok düşük.** Yaklaşık 1.500 kişiden bugün ~180'i uygulamayı hâlâ yüklü tutuyor, 29'u ayda en az bir kez açıyor. Kabaca %2 aylık aktif oran. Bu, reklamın değil **ürün ve değer önerisinin** sorunu.
- **Mevcut kullanıcı tabanının stratejik değeri neredeyse sıfır.** Yeniden markalaşma veya yeni bir uygulama kararında "kullanıcıları kaybederiz" endişesi gerçek bir maliyet değil.
- **"Artış" yorumu.** Senin gördüğün artış muhtemelen kümülatif "1 B+" sayacı veya mağaza gösterimlerindeki +%35 (258 gösterim). Bunlar bir fırsat sinyali değil.

---

## 7. Güçlü ve zayıf yönler

### Güçlü

1. **Senin alan uzmanlığın.** Fizyoterapist olarak hareket fazlarını, kompansasyonları ve güvenli aralıkları tanımlayabilirsin. Rakiplerin çoğunda bu yok. Ürünün en savunulabilir varlığı bu.
2. **Çalışan bir native kamera ve poz hattı (Android ve iOS).** Performans sorununu çözmek için doğru bir yöne gidilmiş.
3. **NeckSideBendAnalyzer.** Durum makinesi tabanlı, iyi kurgulanmış bir prototip; genelleştirilebilir.
4. **Hazır altyapı.** Firebase, Crashlytics, Analytics, abonelik altyapısı ve dört dilli yerelleştirme var.
5. **Zihin modundaki görsel ve ses içeriği.** Üretim maliyeti yüksek bir varlık.
6. **Doğru yönde bir sinyal.** Nisan'daki yerel kopyada "sınırlı beta, az egzersiz" yaklaşımına (Sit-to-Stand, Wall Push-Up) zaten yönelmişsin.

### Zayıf

1. **AI vaadi ile işlev arasında büyük boşluk var** (sahte tarama, sahte tamamlama, generic "mükemmel form").
2. **Platformlar arası tutarsızlık** var ve değerlendirme mantığı iki kez yazılıyor.
3. **Ürün kimliği yok;** isim, mağaza ve içerik farklı şeyler söylüyor.
4. **Sağlık iddiaları kontrolsüz** ("terapi", "Neck Pain Relief", "anksiyeteyi hafifletin", "bilimsel olarak kanıtlanmış").
5. **Test, versiyonlama ve yedekleme disiplini yok** (3 kopya, commit edilmemiş büyük işler, 28 başarısız test).
6. **Tutma ve gelir neredeyse sıfır.**

---

## 8. Kritik sorunlar ve teknik borçlar (öncelik sırasıyla)

| Önem | Sorun | Bölüm |
|---|---|---|
| 🔴 | Commit edilmemiş, yedeksiz kod; üç ayrı kopya | 0 |
| 🔴 | Sahte AI Posture Scan; "Antrenmanı Başlat" egzersiz yaptırmıyor; AI rozetleri analizörü olmayan egzersizlerde | U1–U3 |
| 🔴 | Generic analizör form değerlendirmeden "mükemmel form" diyor | A1 |
| 🔴 | Native → Flutter veri akışı kopuk; özet metrikleri uyduruluyor | A2 |
| 🔴 | Kullanılmayan paket yüzünden `minSdk 31` | T1 |
| 🔴 | Uygulama içi ve mağaza metinlerinde tıbbi ve terapötik iddialar | 10 |
| 🟠 | Değerlendirme mantığı iki platformda ayrı yazılıyor ve tutarsız | A4 |
| 🟠 | Premium istemci tarafında; Firestore kuralı kendine premium vermeye açık | T4 |
| 🟠 | Ödeme profilinde acil uyarı | T5 |
| 🟠 | Gerçek kamera akışı saklı; dil karışık; premium için önce giriş zorunlu | U4–U6 |
| 🟠 | `targetSdk` 36 gerekliliği (doğrulanmalı) | T2 |
| 🟡 | 1.125 analiz sorunu, 28 başarısız test, 2.000 satırlık ekranlar, ölü kod, `mlkit_reference` | 4 |
| ⚪ | Paket ve namespace karmaşası, kalori sayıları | T6, U11 |

---

## 9. Korunabilecek mevcut parçalar

| Parça | Karar | Gerekçe |
|---|---|---|
| Native CameraX ve ML Kit hattı (Android), AVFoundation ve ML Kit (iOS) | **Koru, sadeleştir** | Çalışıyor. Ama yalnızca kamera ve poz üretmeli; değerlendirme buradan çıkmalı. |
| NeckSideBendAnalyzer ve iOS Squat/ShoulderStretch analizörlerinin mantığı | **Taşı** | Ortak Dart motoruna egzersiz tanımı olarak aktarılabilir. Ayrıca referans test senaryosu olarak kullanılabilir. |
| PoseStabilizer, EMA yumuşatma, mesaj kısıtlaması fikirleri | **Taşı** | Doğru kavramlar; motorun parçası olmalı. |
| GenericExerciseAnalyzer, MockPostureScan, sahte özet hesapları | **Kaldır** | Yanıltıcı. |
| `flutter_pose_detection`, `PoseDetectorService`, `ExerciseController`, Dart validator'ları, `camera`, `heart_bpm`, `mlkit_reference/` | **Kaldır** | Ölü kod; `minSdk` sorununun kaynağı. Fikirler `docs/` altında belge olarak kalabilir. |
| Firebase Auth, Analytics, Crashlytics, Remote Config | **Koru** | Standart, sorunsuz. |
| Abonelik altyapısı | **Koru, güçlendir** | Sunucu tarafı doğrulama ekle (Cloud Function ve Play Developer API) veya RevenueCat gibi bir hizmete geç. Firestore kuralını kapat. |
| Zihin içeriği (sesler, nefes, görseller) | **Koru, rolünü yeniden belirle** | Bkz. 11. bölüm. |
| Uyku analizi, rüya günlüğü, mood ekranları | **Dondur** | Bakım maliyeti yüksek, yeni vizyona katkısı düşük. |
| Nisan'daki yerel Beden yeniden tasarımı (`C:\breath\breath_flow`) | **Önce yedekle, sonra değerlendir** | Henüz çalıştırıp incelemedim. |

---

## 10. AI egzersiz koçuna dönüşümün uygulanabilirliği

### Kısa cevap

Uygulanabilir. Ama ancak **dar kapsamla**, **dürüst iddialarla** ve **her egzersiz için ölçülmüş doğrulukla**. Teknik olarak en zor kısım poz tespiti değil; **değerlendirme motoru** ve **doğrulama verisi**.

### Tek RGB kamera için gerçekçilik tablosu

Bu tablo ilk tahmindir; her egzersiz için gerçek cihazda ölçülmeli. 🟡

| Hareket türü | Güvenilirlik | Not |
|---|---|---|
| Frontal düzlemde büyük açılı hareketler (boyun lateral fleksiyonu, kol abdüksiyonu, squat'ta diz valgusu, oturup kalkma) | İyi | Önden kamera yeterli. |
| Sagittal düzlem (squat derinliği, kalça menteşesi, şınavda vücut hattı, plank) | İyi–orta | **Yandan kamera** gerekir; kurulum ekranı bunu zorunlu kılmalı. |
| Rotasyonlar (boyun rotasyonu, torakal rotasyon) | Zayıf | Derinlik tahmini güvenilmez. |
| Küçük genlikli hareketler (chin tuck, skapular retraksiyon, wall angels'ta skapula) | Çok zayıf | Birkaç santimetrelik hareketler landmark gürültüsünün içinde kaybolur. **Chin Tuck şu an "AI" etiketli; bu iddia sürdürülemez.** |
| Yerde ve dört ayak üstü yapılan hareketler (bird dog, cat-cow, superman) | Zayıf–orta | Kendi kendini kapatma (oklüzyon) var; modeller ağırlıkla ayakta poz görmüş. |

Bu tabloda önemli bir **gerilim** var. Senin önerdiğin hedef kitle için ("masa başı çalışanlar, postür farkındalığı") en değerli egzersizler kameranın en zayıf ölçtüğü egzersizler. MVP egzersizleri seçilirken bu dürüstçe tartışılmalı.

### Önerilen motor yapısı (taslak, onayına bağlı)

- **Egzersiz tanımı (veri):**
  - gerekli görünüm (önden veya yandan),
  - gerekli landmark'lar ve minimum güven eşiği,
  - fazlar ve fazlar arası geçiş koşulları,
  - açı ve mesafe ölçüleri, tolerans aralıkları,
  - hata kuralları ve öncelikleri,
  - geri bildirim metin anahtarları (yerelleştirilmiş).
- **Motor (kod, tek sefer yazılır):**
  1. landmark normalizasyonu (gövde uzunluğuna göre),
  2. filtreleme (One-Euro veya EMA),
  3. güven kapıları,
  4. kalibrasyon (başlangıç pozunda kişisel nötr açı),
  5. durum makinesiyle faz ve tekrar sayımı,
  6. hata tespiti,
  7. geri bildirim önceliklendirme ve kısıtlama,
  8. seans özeti.
- **"Bilmiyorum" bir sonuç olmalı.** Güven düşükse veya görünüm yanlışsa sistem "göremiyorum, telefonu şöyle konumla" demeli. Algılayamadığı bir hareketi hatalı saymamalı.
- **Doğrulama:**
  - gerçek kişilerden kayıtlı landmark dizileri toplanır,
  - senin etiketlerin (doğru, hatalı ve hata tipi) eklenir,
  - otomatik regresyon testleri yazılır,
  - her egzersiz için tekrar sayım doğruluğu ve hata yakalama oranı (duyarlılık ve özgüllük) ölçülür.
  "Çalışıyor" dediğimiz an bu sayılar hedefi geçtiği an olmalı.

---

## 11. Zihin ve Beden yapısı

### Gözlemler

- Zihin ve Beden şu an iki ayrı uygulama gibi duruyor: ayrı ana ekranlar, ayrı kataloglar, ayrı tasarım dili. Aralarında akış yok.
- Mevcut marka ("BreatheFlow", nefes ikonu, mağaza metni) tamamen Zihin'e ait. Bu markanın edinilmiş bir değeri de yok (bkz. 6. bölüm).
- Rakiplerde ana değerden kopuk "ikinci uygulama" bölümleri genelde mesajı bulandırıyor. "Egzersiz sonrası 2 dakikalık nefes ve soğuma" gibi **ana değere hizmet eden** destek özellikleri ise işe yarıyor. 🟡

### Düşüncem 🟡

Zihin'i silmeye gerek yok, ama **eşit ağırlıkta ikinci bir bölüm** olarak tutmak da doğru görünmüyor. Üç seçenek görüyorum:

| Seçenek | Ne demek | Artı | Eksi |
|---|---|---|---|
| **A. Yeni marka, yeni uygulama (Beden odaklı)**; BreatheFlow olduğu gibi kalır | Temiz başlangıç; ASO baştan doğru anahtar kelimelerle kurulur | Net konumlandırma; sağlık iddiası geçmişi taşımaz; mevcut kullanıcı tabanı zaten küçük | İki uygulamanın bakımı (BreatheFlow dondurulursa düşük); yeni geliştirici hesabı ya da paket adı |
| **B. Aynı uygulamayı yeniden konumlandırma** (isim, ikon, mağaza değişir; Zihin destek modülü olur) | Mevcut listing ve paket korunur | Tek kod tabanı | Listing'in geçmişi değersiz; "nefes" çağrışımı ve eski içerik ürünü bulandırmaya devam eder |
| **C. Mevcut haliyle Zihin + Beden** | Ek iş yok | — | Kimlik problemi çözülmez |

Benim eğilimim **A ile B arası**: kod tabanını paylaşan, ama mağazada **yeni isim ve yeni konumlandırmayla** çıkan, Beden odaklı bir ürün. Zihin bu üründe yalnızca "seans öncesi ve sonrası nefes ve gevşeme" olarak yaşar. Bu karar senin.

---

## 12. Ürün vizyonuna eleştirilerim

1. **"AI egzersiz koçu" tek başına bir farklılaşma değil.** Zing Coach, Kemtai, Strive ve SHRED gibi ürünler telefon kamerasıyla form geri bildirimi pazarlıyor ([karşılaştırma örneği](https://www.sensai.fit/blog/best-ai-workout-form-check-apps-2026), [Tom's Guide – Kemtai](https://www.tomsguide.com/reviews/kemtai-app)). İncelemelerdeki ortak tema şu: büyük hataları iyi koşullarda yakalıyorlar, ince kompansasyonları kaçırıyorlar, ışık ve konumlandırmaya çok bağımlılar. Zing'in Trustpilot şikâyetlerinin başında ödeme ve yenileme sorunları geliyor ([Trustpilot](https://uk.trustpilot.com/review/zing.coach?page=2)). Kemtai'nin klinik ve dijital sağlık platformlarına yöneldiği belirtiliyor ([kaynak](https://www.itechguides.com/products/kemtai/)). Bu, kameralı fitness'ın doğrudan tüketiciye para kazandırmasının zor olduğuna dair bir sinyal olabilir 🟡. Bu kaynakların çoğu blog ve affiliate sitesi; bulgular ön niteliktedir, ayrıntılı pazar araştırması gerekiyor.

2. **Farklılaşma "fizyoterapist tasarımlı, ölçülmüş doğruluk" üzerine kurulabilir.** Bunun için doğruluğu yayınlamak gerekir. Örnek: "Squat tekrar sayımında %X doğruluk; 40 kişiyle test edildi." Şu an kodun yaptığı şey bunun tam tersi: ölçmeden "mükemmel" demek.

3. **Hedef kitle ile ölçülebilirlik çelişiyor** (bkz. 10. bölüm). Masa başı çalışanların ihtiyaç duyduğu boyun ve skapula hareketlerini kamera en zayıf ölçüyor. Belki doğru başlangıç kitlesi "evde ekipmansız temel kuvvet ve fonksiyonel hareket yapan yeni başlayanlar"dır (squat, sit-to-stand, lunge, wall push-up, hip hinge). Bunlar hem ölçülebilir hem de "doğru mu yapıyorum?" sorusunun en çok sorulduğu hareketler. Bunu birlikte tartışalım.

4. **Reklam modeli bu ürünle uyumlu değil.** Kamera karşısında egzersiz yaparken reklam görmek deneyimi bozar. Abonelik ve sınırlı ücretsiz deneme daha tutarlı. 🟡

5. **Önce elde tutma, sonra büyüme.** Önceki kampanyalar ~1.500 kullanıcı getirdi ama aylık aktif kullanıcı 29'a indi. Yeni üründe beta aşamasında haftalık tekrar kullanım ölçülmeden reklama para harcanmamalı.

6. **Fizyoterapi avantajını B2B2C de taşıyabilir.** Fizyoterapistlerin danışanlarına ev programı verip uyumu takip ettiği bir model düşünülebilir (Physitrack benzeri, artı kamera). Ancak bu model, tıbbi cihaz sınırına tüketici modelinden çok daha yakın. Bilinçli bir karar gerektirir.

### Düzenleyici çerçeve (ön araştırma; hukuki görüş değildir)

- **ABD (FDA):** Ocak 2026'da güncellenen General Wellness rehberi, egzersizi kaydedip farkındalık sağlayan yazılımları cihaz düzenlemesinin dışında tutuyor. Hastalık teşhisi, tedavisi veya yönetimi iddiası ise bu korumayı kaldırıyor ([Covington](https://www.cov.com/en/news-and-insights/insights/2026/01/fda-issues-revised-guidance-on-general-wellness-products), [Ropes & Gray](https://www.ropesgray.com/en/insights/alerts/2026/01/fda-adapts-with-the-times-on-digital-health-updated-guidances-on-general-wellness-products)).
- **AB (MDR):** Yalnızca fitness ve wellness amaçlı yazılım tıbbi cihaz sayılmıyor ([AB MDSW rehberi](https://health.ec.europa.eu/document/download/b45335c5-1679-4c71-a91c-fc7a4d37f12b_en)). Ağrıya göre program ayarlayan fizyoterapi yazılımları ise Kural 11 kapsamına, tipik olarak Sınıf IIa'ya girebiliyor ([Johner Institute](https://blog.johner-institute.com/regulatory-affairs/mdr-rule-11/)). Türkiye'nin Tıbbi Cihaz Yönetmeliği MDR ile uyumlu; TİTCK'nin yazılımlarla ilgili özel yorumunu araştırmadım ❓
- **Google Play:** Health apps beyanı zorunlu. Tıbbi cihaz olmayan sağlık uygulamalarının açıklamasında "tıbbi cihaz değildir, teşhis veya tedavi etmez" uyarısı gerekiyor. AB'de tıbbi cihaz olan uygulamaların sertifikasını beyan etmesi 28 Ocak 2026 itibarıyla zorunlu ([Play yardım](https://support.google.com/googleplay/android-developer/answer/13996367), [Play Ocak 2026 bülteni](https://developer.android.com/newsletter/play-monthly/2026/content/january)).
- **Sonuç 🟡:** Hastalığa yönelik egzersiz kategorik olarak yasak değil. Ama "Neck Pain Relief", "terapi programı", "Fizik Tedavi", "anksiyete ve kaygıyı hafifletin", "bilimsel olarak kanıtlanmış ... saniyeler içinde uyku" gibi ifadeler ürünü **amaçlanan kullanım** açısından tıbbi tarafa çekiyor. Wellness konumunda kalmak için ilk sürümde bu dili temizlemek gerekiyor. Hastalık odaklı paketler ise ayrı, bilinçli ve hukuki destekli bir gelecek kararı olmalı.

---

## 13. Doğrulanması gereken belirsizlikler

1. Senin gördüğün "indirme artışı" hangi metrikti?
2. Play Console'daki ödeme profili uyarısının içeriği.
3. Mağaza yorumları, kurulum kaynakları (arama, keşfet, reklam) ve 12 aylık kaldırma ile kayıp verileri. Bunları ayrıntılı çekmedim.
4. `C:\breath\breath_flow` içindeki Nisan çalışmasının durumu: çalışıyor mu, Form Check gerçekten analiz yapıyor mu?
5. Hedef cihazlarda (düşük ve orta segment Android, eski iPhone'lar) ML Kit ve MediaPipe gecikmesi, FPS ve pil tüketimi.
6. API 36 hedefleme zorunluluğunun resmi tarihi ve kapsamı.
7. iOS sürümü App Store'da var mı? Bunu kontrol etmedim.
8. Release build'de kamera ekranında neler görünüyor (yalnızca debug build'i çalıştırdım).
9. Türkiye ve hedef pazarlar için TİTCK yorumu ve KVKK kapsamında kamera ve sağlık verisi yükümlülükleri.
10. Rakiplerin gerçek doğruluk ve tutma verileri. Kamuya açık güvenilir kaynak az; uygulamaları bizzat denemek gerekebilir.

---

## 14. Önceliklendirilmiş ilk önerilerim

Hiçbirini onayın olmadan yapmayacağım.

**Hemen (risk azaltma, yaklaşık 1 gün)**

1. Üç kopyadaki commit edilmemiş çalışmayı ayrı branch'lere alıp GitHub'a gönder. Tek "doğru" kopyayı belirle.
2. Play Console'daki ödeme uyarısını çöz.
3. Mevcut 1.1.1 sürümünü yerinde bırak. Beden kodunu bu haliyle yayınlama.

**Karar aşaması (1–2 hafta, kod yok)**

4. Hedef kitle, değer önerisi ve marka kararı (15. bölüm).
5. İlk 2–3 egzersizin seçimi. Kriterler: kamera ile ölçülebilirlik × kullanıcı değeri × güvenlik × hata sıklığı. Senin biyomekanik tanımların bu adımda devreye girer.
6. Tek sayfalık bir **"iddialar politikası"**: uygulamada ve mağazada hangi kelimeleri kullanmayacağız.

**Teknik temel (karar sonrası)**

7. Ölü kodu temizle, `minSdk`'yı düşür, `targetSdk`'yı güncelle, testleri yeşile çek.
8. Native katmanı "yalnızca kamera ve landmark akışı" olarak sadeleştir. Ortak Dart değerlendirme motorunun prototipini **tek bir egzersizle** kur. Gecikmeyi gerçek cihazlarda ölç.
9. Kayıt aracı kur: seansın landmark dizisi cihaza kaydedilsin, kullanıcı onayıyla ve görüntü olmadan. Bu kayıtlar etiketli test verisi olur.
10. İlk egzersiz için doğruluk hedefini birlikte belirle ve ölç. Hedef geçilmeden ikinci egzersize başlama.

**Sonra**

11. Beta (20–50 kişi): haftalık tekrar kullanım, seans tamamlama oranı, "bu geri bildirim doğru muydu?" anketi.
12. Gelir modeli ve mağaza yeniden lansmanı.

---

## 15. Birlikte karar vermemiz gerekenler

1. **İlk hedef kitle.** Masa başı çalışanlar mı (değerli ama ölçmesi zor), evde temel kuvvete yeni başlayanlar mı (ölçülebilir, kalabalık pazar), yoksa 50+ yaş fonksiyonel hareket mi (sit-to-stand ve denge; düşük rekabet ama teknolojiye uyum düşük)?
2. **Marka.** Yeni isim ve listing mi, mevcut listing'in yeniden konumlandırılması mı?
3. **Zihin'in rolü.** Destek modülü mü, ayrı ürün mü, dondurma mı?
4. **Gelir modeli.** Yalnızca abonelik mi, reklam olacak mı, ücretsiz katman neyi içerecek?
5. **B2C mi, B2B2C mi?** Fizyoterapist kanalı ilk aşamada düşünülecek mi?
6. **iOS'un zamanlaması.** İlk sürüm Android'de mi başlasın? Tek platformla başlamak doğrulama hızını ikiye katlar. 🟡
7. **Doğruluk eşiği.** Bir egzersizi "yayına hazır" saymak için hangi ölçüm sonuçlarını şart koşacağız?
8. **Sağlık kapsamı.** Hastalığa yönelik içerik ne zaman, hangi hukuki danışmanlıkla gündeme gelecek?

---

### Kullanılan kaynaklar

- [ML Kit sürüm notları](https://developers.google.com/ml-kit/release-notes) · [ML Kit Pose Android](https://developers.google.com/ml-kit/vision/pose-detection/android)
- [MediaPipe Pose Landmarker](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker) · [Android rehberi](https://ai.google.dev/edge/mediapipe/solutions/vision/pose_landmarker/android) · [flutter_pose_detection](https://pub.dev/documentation/flutter_pose_detection/latest/)
- [Sensai – AI form check 2026](https://www.sensai.fit/blog/best-ai-workout-form-check-apps-2026) · [Tom's Guide – Kemtai](https://www.tomsguide.com/reviews/kemtai-app) · [TechRadar – Zing](https://www.techradar.com/health-fitness/zing-coach-is-an-app-that-reveals-the-true-power-of-ai-training) · [Trustpilot – Zing](https://uk.trustpilot.com/review/zing.coach?page=2) · [itechguides – Kemtai](https://www.itechguides.com/products/kemtai/)
- [Covington – FDA wellness 2026](https://www.cov.com/en/news-and-insights/insights/2026/01/fda-issues-revised-guidance-on-general-wellness-products) · [Ropes & Gray](https://www.ropesgray.com/en/insights/alerts/2026/01/fda-adapts-with-the-times-on-digital-health-updated-guidances-on-general-wellness-products) · [AB MDSW rehberi](https://health.ec.europa.eu/document/download/b45335c5-1679-4c71-a91c-fc7a4d37f12b_en) · [Johner – MDR Kural 11](https://blog.johner-institute.com/regulatory-affairs/mdr-rule-11/)
- [Google Play Health apps](https://support.google.com/googleplay/android-developer/answer/13996367) · [Play Ocak 2026 bülteni](https://developer.android.com/newsletter/play-monthly/2026/content/january)

---

## 16. Ek: Nisan kopyasının (`C:\breath\breath_flow`) yeniden incelemesi

**Tarih:** 6 Aralık 2026. Bu kopya `flutter build apk --debug` ile derlendi ve emülatöre kuruldu. Kaynak kodda değişiklik yapılmadı.

### Hangi kopya en güncel? ✅

| Kopya | Son kod değişikliği | İçerik |
|---|---|---|
| GitHub `master` / `C:\Users\salim\breath_flow` | 6 Nisan | Bölüm 1–15'in dayandığı kod |
| **`C:\breath\breath_flow`** | **13 Nisan** | GitHub + Beden yeniden tasarımı (commit edilmemiş; 21 dosya değişmiş, 13 yeni dosya). **Kod olarak en ileri kopya.** |
| `C:\breath_flow` | 4 Eylül | GitHub + yalnızca sürüm `1.1.2+10` ve `targetSdk 36`. Nisan tasarımını içermiyor. |

Önceki emülatör kurulumunun (5 Aralık 23:12) benim GitHub klonumdan derlendiğini doğruladım: kurulum zamanı ile derleme zamanı örtüşüyor. **Native Android/iOS kodu, `build.gradle.kts` ve kamera hattı üç kopyada aynı.** Nisan değişiklikleri yalnızca Flutter tarafında.

### Nisan sürümünde düzelen veya iyileşenler ✅

- **Sahte AI Posture Scan artık açılmıyor** (U1). Dosya duruyor ama hiçbir yerden çağrılmıyor; afiş "Form Check" ekranına gidiyor.
- **Programlar gerçekten oynatılıyor** (U2). "Start Program" bir seans başlatıyor: geri sayım, egzersiz (elle tekrar sayma ya da zamanlayıcı), dinlenme sayacı ve sıradaki egzersiz bilgisi. İlerleme `SharedPreferences` ile cihazda tutuluyor (haftalık antrenman, dakika, seri).
- **Beden onboarding'i eklenmiş:** hedef, seviye, **fiziksel kısıtlama** (hassas diz, hassas bel/sırt, düşük hareket kabiliyeti) ve günlük süre soruluyor. Kodda kısıtlamaya göre riskli programları eleyen bir güvenlik filtresi var (`fitness_content.dart:984`). Fizyoterapi bakışının ürüne girdiği ilk somut yer bu; korunmalı.
- **İçerik genişlemiş:** 47 egzersiz, 15 program (yağ yakımı, kas, postür). Ana sayfada hedefe göre öneri ve "Bu hafta" sayaçları var.
- **Form Check dili daha dürüst:** "Supported exercises", "Selected exercises only" ve "beta" ifadeleri kullanılıyor.

### Nisan sürümünde hâlâ duran veya yeni çıkan sorunlar

| # | Bulgu | Önem |
|---|---|---|
| N1 | **Kamera koçluğu artık hiçbir yerden açılmıyor.** "Start Form Check" aktif görünüyor ama basınca bir şey olmuyor (`form_check_entry_screen.dart:505-507`, kodda "camera flow not in scope" yorumu). Zihin modundaki "AI Fitness Koçu – Kameranla Egzersiz Yap, AI koçun formunu analiz etsin" kataloğu ise kamerasız, elle tekrar sayılan ekrana gidiyor. Native kamera ekranına giden `PositioningGuideScreen` hiçbir yerden çağrılmıyor. Emülatörde doğrulandı ✅ | 🔴 |
| N2 | **"AI" vaadi sürüyor, AI işlevi yok.** Ana sayfa "AI duruş analizi ve sana özel programlarla" diyor; onboarding başlığı "Yapay Zeka Antrenörün Seni Bekliyor". Form Check'te Squat, Incline Push-Up ve Wall Angel için "Form Check available" yazıyor, ama Android'de bu üçünden hiçbirinin analizörü yok. iOS'ta yalnızca Squat'ın var. ✅ | 🔴 |
| N3 | **Tek gerçek Android analizörü olan Boyun Yana Eğme katalogdan çıkmış.** ✅ | 🟠 |
| N4 | **Sağlık iddiaları devam ediyor:** "Ağrılara Son", "alt sırt ağrılarını azaltır", "Ağrılardan kurtul ve dik dur", "Reduced lower back and neck pain", "Spinal health", "Postür & Ağrı" filtresi. ✅ | 🔴 |
| N5 | **Egzersizlerin talimatı yok.** 47 egzersizin hiçbirinde adım adım talimat alanı veya hareket görseli yok. Detay ekranı "Follow the guided instructions on the next screen" diyor; sonraki ekranda yalnızca genel bir cümle var ("Follow the movement at your own pace"). Yeni başlayan bir kullanıcı Chin Tuck'ı nasıl yapacağını bilemez. Bu hem kullanılabilirlik hem güvenlik sorunu. ✅ | 🟠 |
| N6 | **Dil karışıklığı arttı.** Beden ekranlarının büyük kısmı İngilizce ("Start Program", "Why it works", "Get ready", "beginner"), program adları ve açıklamalar Türkçe. ✅ | 🟠 |
| N7 | **Yerleşim hatası:** Beden ana sayfası kaydırılınca Zihin/Beden düğmesi ve durum çubuğu filtre çiplerinin üstüne biniyor. ✅ | 🟡 |
| N8 | **Commit edilmemiş, yedeksiz durumda.** ✅ | 🔴 |

### Değişmeyen bulgular

Nisan kopyası yalnızca Flutter arayüzünü değiştirdiği için bölüm 4–6 ve 8'deki şu tespitler aynen geçerli:

- `minSdk 31` (T1),
- Generic analizör (A1),
- native → Flutter bağlantısı (A2; `fitness_exercise_screen.dart` değişmemiş),
- iki platformda ayrı mantık (A4),
- premium ve Firestore kuralı (T4),
- mağaza ve Play Console verileri,
- Zihin bölümü.

### Bu ek, öneriyi nasıl değiştiriyor? 🟡

- **Temel olarak Nisan kopyası alınmalı.** Program seansı, ilerleme takibi, onboarding ve kısıtlama filtresi korunmaya değer. GitHub sürümündeki Beden arayüzü artık referans değil.
- **Nisan sürümü bugünkü haliyle "AI koç" değil, "rehberli egzersiz programı" uygulaması.** Bu kötü bir şey değil. Kamera değerlendirmesi gerçekten doğrulanana kadar bu haliyle (AI iddiaları çıkarılarak) dürüst bir ara ürün olabilir. Bunu ayrı bir stratejik seçenek olarak tartışmayı öneririm.
- **Yedekleme önerisi:**
  1. `C:\breath\breath_flow` değişiklikleri ayrı bir branch'e alınır.
  2. `C:\breath_flow`'daki sürüm ve `targetSdk` değişikliği bunun üstüne eklenir.
  3. Sonuç GitHub'a gönderilir.

  Bu adımlar senin onayınla yapılacak.

Ekran görüntüleri: `C:\Users\salim\AppData\Local\Temp\claude\s\572038625167\scratchpad\shots\n01.jpg` – `n22.jpg`
