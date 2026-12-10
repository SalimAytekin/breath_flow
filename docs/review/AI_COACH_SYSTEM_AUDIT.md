# Evenly AI Coach ve Pose Detection — Teknik Denetim

Tarih: 2026-12-11 · Dal: `feat/journey` · Denetleyen: Claude (kod okuma + otomatik testler)

**Kanıt etiketleri.** Her bulgunun yanında şu etiketlerden biri var:
- **[KOD]** Koddan doğrulandı. Çağrı zinciri okundu.
- **[TEST]** Otomatik testle doğrulandı. `flutter test test/coach` 68 test geçti.
- **[CİHAZ]** Gerçek cihaz testi gerekiyor.
- **[TEORİ]** Teorik değerlendirme.

Bu denetimde hiçbir özellik gerçek cihazda ölçülmedi. Windows'ta Mac olmadığı için iOS derlemesi yapılmadı. FPS, gecikme, ısınma ve batarya için ölçüm sonucu yok. Bu değerlerin yerine ölçüm yöntemi verildi.

---

## 0. Hüküm: iPhone'da test edilmeye hazır mı?

**2 — Küçük düzeltmelerden sonra hazır.** Bu denetimde yapılan üç düzeltmeden sonra derleme denenebilir durumda, ancak hiç derlenmedi.

Gerekçe:
- iOS köprüsü yazılmış durumda. Kamera ve ML Kit poz algılama burada çalışıyor: `ios/Runner/Evenly/EvenlyPoseCamera.swift`. Tekrar, form, tutuş ve ses mantığının tamamı Android ile ortak Dart motorunda. Yani iOS'ta tekrar sayımı, form kontrolü ve sesli koçluk aynı kodla çalışır. **[KOD]**
- Bu köprü **hiç derlenmedi ve cihazda çalışmadı**. Dosyanın kendi notu: "Mac olmadan yazıldı". Derleme hatası çıkma ihtimali gerçek. **[CİHAZ]**
- Testi engelleyen üç sorun bulundu ve düzeltildi (ayrıntı §3.2):
  1. Runner hedefi iOS 13.0'dı, ML Kit podları 15.5 istiyor. Bu fark büyük ihtimalle "module has a minimum deployment target of iOS 15.5" hatası verirdi. Hedef 15.5 yapıldı.
  2. iOS koçu sabit `false` ile kapalıydı. Artık kod değiştirmeden açılabiliyor: `--dart-define=EVENLY_IOS_COACH=true`. Yayın derlemesinde kapalı kalır.
  3. Boyun yana eğme, squat ve sandalyeden kalkma içerikte yalnızca `android` olarak işaretliydi. Bayrak açılsa bile iPhone'da görünmeyeceklerdi. Artık `android+ios`.

---

## 1. Mevcut AI Coach mimarisi

### 1.1 Teknoloji

| Soru | Cevap | Kanıt |
|---|---|---|
| Poz modeli | **Google ML Kit Pose Detection** (BlazePose tabanlı, 33 nokta), akış modu, "base" model. "Accurate" model seçeneği var ama kullanılmıyor (`accurate: false`). MediaPipe yok. | Android: `android/app/build.gradle` → `com.google.mlkit:pose-detection:18.0.0-beta5` (+accurate). iOS: `ios/Podfile` → `GoogleMLKit/PoseDetection` (Podfile.lock: GoogleMLKit 9.0.0, MLKitPoseDetection 1.0.0-beta16). **[KOD]** |
| Android native | `EvenlyPoseCamera.kt` görüntüyü alır ve analiz eder: CameraX 480×640, `STRATEGY_KEEP_ONLY_LATEST`, ML Kit STREAM_MODE, CPU. `EvenlyPosePreview.kt` önizlemeyi ve iskeleti çizer. | `android/app/src/main/kotlin/com/example/breathe_flow/evenly/` **[KOD]** |
| iOS native | `EvenlyPoseCamera.swift`: AVCaptureSession `vga640x480`, portre, analiz görüntüsü aynasız. `results(in:)` arka planda (video kuyruğunda) senkron çalışır. Önizleme `EvenlyPosePreviewView` (UiKitView). | `ios/Runner/Evenly/EvenlyPoseCamera.swift` **[KOD]** |
| Flutter algoritmaları | Ortak motor `lib/features/coach/engine/`. Dosyalar: `pose_frame.dart` (veri sözleşmesi), `pose_filter.dart` (EMA), `geometry.dart` (açılar), `movement_spec.dart` (bildirimsel tanım), `rep_patterns.dart` (5 tekrar durum makinesi), `movement_analyzer.dart` (durum makinesi + form), `cue_manager.dart` (ses önceliği). Tanımlar: `specs/specs.dart` (3 özel) ve `specs/families.dart` (115 aile örneği). | **[KOD]** |
| Platform kanalı | `com.breathflow.app/evenly_pose` (Method), `…/evenly_pose_frames` (Event), `…/evenly_pose_preview` (PlatformView). Android ve iOS'ta **aynı adlar ve aynı veri sözleşmesi** kullanılıyor. | `pose_stream.dart`, `MainActivity.kt`, `AppDelegate.swift` **[KOD]** |

### 1.2 Kameradan sese veri akışı (aktif yol)

```
Kamera karesi (CameraX / AVCapture, 480×640, portre)
  → ML Kit Pose (STREAM) — kare işlenirken yeni kareler atılır (busy bayrağı / KEEP_ONLY_LATEST)
  → paketleme: Float64List [v=1, t_ms, w, h, önKamera, pozVar, 33×(x,y,z,inFrameLikelihood)]
      x,y piksel; dik ve AYNASIZ görüntüde; sol/sağ ANATOMİK (ML Kit etiketi)
  → EventChannel → MethodChannelPoseSource.parseEvent → PoseFrame.decode (yüksekliğe normalize)
  → LiveCoachController.handle
  → MovementAnalyzer.process
      1) PoseFilter (zaman sabitli EMA, τ=80 ms; v<0.3 olan nokta eski yerinde kalır; 500 ms boşlukta sıfırlanır)
      2) taraf seçimi (yandan çekimde görünürlüğü yüksek taraf; kalibrasyondan sonra kilitlenir)
      3) konum denetimi (gerekli noktaların görünürlüğü, kadraj, boy oranı, açı)
      4) durum makinesi: searching → positioning → calibrating (1,2–1,5 sn hareketsiz, medyan baseline) → active ⇄ lost
      5) metrikler (her biri kendi EMA'sı) → RepDetector.update → olaylar (rep, partial, hold…)
      6) FaultRule'lar (eşik + kesintisiz süre + faz filtresi)
      7) CueManager.offer (öncelik + bekleme süreleri) → konuşulacak Cue
  → onSpeak → EvenlyVoice.say (flutter_tts) ; ekranda guideFor() yönergesi + sayaç
```
**[KOD]** Uçtan uca çağrı zinciri okundu. **[TEST]** `live_controller_test.dart`: kare çözme, motorun beslenmesi, kayıp kare ve hata durumu.

### 1.3 Her harekete ayrı algoritma mı?

Hayır. Motor ortak ve **veri odaklı**. Her hareketin bir `MovementSpec`'i var: kamera açısı, gerekli noktalar, metrikler, tekrar deseni, form kuralları ve kalibrasyon. Beş ortak tekrar deseni var:

| Desen | Kullanan | Tekrar mantığı |
|---|---|---|
| `CyclicPattern` | 63 hareket | dinlenme → (histerezis) → hedefe ulaşma → dinlenmeye dönüş; min/maks tekrar süresi; hedefe varmadan dönüş "kısmi" sayılır |
| `AlternatingCyclicPattern` | 21 | işaretli sol/sağ fark sinyali; her taraf ayrı sayılır |
| `HoldPattern` | 18 | metrik bantta iken süre işler; 0,7–0,9 sn tolerans |
| `ActivityPattern` | 15 | yalnızca hareket hızı eşiği; tekrar yok |
| `AlternatingHoldPattern` | 1 (boyun yana eğme) | sol tut + sağ tut = 1 tekrar |

Aile oluşturucuları `families.dart` içinde: `squat`, `lunge`, `hinge`, `bridge`, `pushUp`, `curl`, `armRaise`, `row`, `plank`, `hold`, `activity`, `alternate`, `cyclic`… **[KOD]**

### 1.4 Veriler nerede tutuluyor?

| Veri | Yer | Not |
|---|---|---|
| Kamera görüntüsü | **Hiçbir yerde.** Kare işlenir ve atılır; kayıt ve sunucu yok. | Native'de yalnızca bellek **[KOD]** |
| Landmark akışı | Yalnızca bellek (analizörün 0,5 sn'lik penceresi). | **[KOD]** |
| Tekil koç seansı özeti | `CoachHistory`, SharedPreferences'ta en fazla 100 kayıt. İçerik: tekrar, kısmi deneme, süre, ROM listesi, hata sayıları, sol/sağ zirve. | `coach_history.dart` **[KOD]** |
| Hesap yedeği | `CoachHistory` **hesap yedeğine giriyor**: `users/{uid}/evenly/coach` (`evenly_cloud_backup.dart`). ROM ve form hata sayıları da dahil. | **Karar gerekiyor (§14)** **[KOD]** |
| Seans oynatıcıda kamera tekrarları | Yalnızca seti bitirmek için kullanılıyor (`setCameraReps`). Yolculuk kaydı (`journey_logs.dart`) **hedef dozu** yazıyor, kamera sayısını yazmıyor. `PerfSource.camera` tanımlı ama hiçbir yerde üretilmiyor. | Kamera verisi V2'ye girmiyor. **[KOD]** |
| Analytics | Koç kodunda Analytics çağrısı yok. | **[KOD]** |

---

## 2. Android ve iOS özellik karşılaştırması

| Özellik | Android | iOS |
|---|---|---|
| Kamera + ML Kit poz | Var; kullanıcı cihazda denedi | Var; **hiç derlenmedi** |
| Veri sözleşmesi v1 | Var | Aynı (`pack`) **[KOD]** |
| Tekrar / form / tutuş / ses | Dart motoru | **Aynı Dart motoru** (platforma özel kural yok) **[KOD]** |
| Önizleme | `AndroidView`, `PreviewView` | `UiKitView`, `AVCaptureVideoPreviewLayer`, `.resizeAspect` **[KOD]** |
| Ön kamera aynası | Önizleme aynalı, analiz verisi aynasız | Aynı: `isVideoMirrored=false` (analiz), `true` (önizleme) **[KOD]** |
| Rotasyon | `rotationDegrees` ile dik w/h | Bağlantı `.portrait`, `VisionImage.orientation = .up` **[KOD]** |
| `preview` / `transform` olayları | Gönderiliyor | **Gönderilmiyor**. Dart varsayılanı 480×640; native görünüm kendisi sığdırdığı için sorun beklenmiyor **[KOD]**/**[CİHAZ]** |
| FPS / inference istatistiği | 2 sn'de bir | Aynı **[KOD]** |
| Kamera kesintisi (telefon araması, Control Center) | Yaşam döngüsü ile durdur/başlat | Dart yalnızca `paused`/`resumed` dinliyor; `AVCaptureSessionWasInterrupted` gözlenmiyor **[KOD]** → **[CİHAZ]** |
| Kullanıcıya açık mı? | Evet (beta) | Bu denetimden önce kapalıydı; şimdi `--dart-define=EVENLY_IOS_COACH=true` ile açılıyor |

---

## 3. iPhone testi

### 3.1 Koddan doğrulanabilen ve cihazda doğrulanacak olanlar

- Kanal adları, olay biçimi ve landmark sırası Android ile aynı. **[KOD]**
- `PoseFrame.decode` iki platformda da aynı diziyi çözüyor. **[TEST]** (`encode → native dizi → decode aynı noktaları verir`)
- ML Kit Swift API adları (`PoseDetector.poseDetector(options:)`, `results(in:)`, `inFrameLikelihood`) resmi iOS API'siyle uyumlu görünüyor, ancak derleyici çalıştırılmadı. **[TEORİ]**
- **Sol/sağ eşleşmesi**: Dart motoru anatomik sol/sağ varsayıyor. Bunun iOS'ta Android ile aynı çıkması, aynasız ve dik görüntü verilmesine bağlı. Kod bunu sağlıyor, ancak ML Kit'in iOS'taki etiketlemesi cihazda kontrol edilmeli: sağ kol kaldırılınca `rightWrist` yükselmeli. **[CİHAZ]**

### 3.2 Bu denetimde yapılan düzeltmeler

| # | Sorun | Etki | Düzeltme | Risk |
|---|---|---|---|---|
| 1 | `project.pbxproj` → `IPHONEOS_DEPLOYMENT_TARGET = 13.0`, Podfile ve podlar 15.5 | Swift'in ML Kit modülünü içe aktarırken derleme hatası vermesi çok olası | 3 yapılandırma 15.5 yapıldı | iOS 15.5 altı cihazlar desteklenmez (ML Kit zaten bunu şart koşuyor) |
| 2 | `CoachLauncher.iosBridgeEnabled = false` sabit | iPhone'da koç düğmesi hiç görünmez | `bool.fromEnvironment('EVENLY_IOS_COACH')` | Yok; varsayılan yine kapalı |
| 3 | `squat`, `neck_side_bend`, `sit_to_stand` → `platforms: ["android"]` | En çok denenen üç hareket iPhone'da açılmaz | `build_body_content.py` → `["android","ios"]`, JSON yeniden üretildi | Yok; bayrak kapalıyken etkisiz |
| 4 | `EvenlyPosePreview` görünüm sonradan bağlanınca aynayı sabit `front: true` alıyordu | Arka kamerada önizleme ters görünebilirdi | `camera.usingFront` kullanılıyor | Swift, derlenmedi |

### 3.3 Kalan riskler (derlemeyi engelleyebilir)

1. **Eski Swift dosyaları derlemeye dahil.** `ExerciseCoaching/*.swift` (10 dosya) ve `PoseDetection/*.swift` (3 dosya) Runner hedefinde. Uygulama bunları kullanmıyor, ama derlenmeleri gerekiyor. Mart'tan beri iOS derlemesi yapıldığına dair iz yok. Hata verirlerse çözüm: Xcode'da bu iki klasörü Runner hedefinden çıkarmak (Target Membership) ve `AppDelegate.swift` içindeki `pose_detector` kanal bloğunu yorum satırına almak. Bu kodu kullanan Dart ekranı (`lib/features/ai_fitness`) zaten erişilemez (§4).
2. **`Podfile.lock` eski** (Mart 2026). `wakelock_plus` lock dosyasında yok. `pod install --repo-update` gerekecek.
3. **İmza**: bundle `com.ios.breatheFlow`, ekip `LH5Q4HMUKQ`. Kendi Apple ID'nle "Personal Team" seçebilirsin (ücretsiz hesapta 7 günlük profil).
4. **Simülatör kamera desteklemiyor**; ML Kit arm64 simülatör dilimi de sorun çıkarabilir. Test **gerçek iPhone'da** yapılmalı.
5. `Info.plist` kamera açıklaması "kalp atış hızı ölçümü" diyor. Cihaz testini engellemez, ama App Store incelemesinde gerçeği yansıtmayan bir açıklama sorun olur.

### 3.4 Gereksinimler

| | |
|---|---|
| iPhone | iOS **15.5+**. A12 ve sonrası önerilir **[TEORİ]** |
| Flutter | Projede kullanılan 3.29.2 (`flutter --version` aynı olmalı) |
| Xcode | Flutter 3.29 için Xcode 15+; cihazın iOS sürümünü destekleyen Xcode gerekir **[TEORİ]** |
| CocoaPods | 1.16+ önerilir (`pod --version`) |
| macOS | Kurulu Xcode sürümünü çalıştırabilen sürüm |

### 3.5 Mac'te build ve cihaz testi adımları

```bash
git checkout feat/journey && git pull            # (yerel dal; push edilmediyse bu makineden kopyala)
flutter --version                                 # 3.29.2
flutter clean && flutter pub get
cd ios && pod install --repo-update && cd ..
open ios/Runner.xcworkspace                       # Runner > Signing & Capabilities > Team: kendi ekibin
# iPhone'u kabloyla bağla, "Bu bilgisayara güven", iOS'ta Geliştirici Modu: Ayarlar > Gizlilik ve Güvenlik > Developer Mode
flutter devices
flutter run -d <iphone-id> --dart-define=EVENLY_IOS_COACH=true
# Profil ölçümü için:
flutter run --profile -d <iphone-id> --dart-define=EVENLY_IOS_COACH=true
```

Derleme hatası olursa sırasıyla:
1. Hata `ExerciseCoaching/` veya `PoseDetection/` içindeyse yukarıdaki §3.3-1'i uygula.
2. Hata `EvenlyPoseCamera.swift` içindeyse tam hata metnini ve satırını bana gönder.
3. Hata bir pod modülündeyse `pod deintegrate && pod install` dene.

Hiçbiri tutmazsa Xcode'un tam derleme kaydını gönder: Report navigator → son derleme → Export.

**iPhone'da test edebileceklerin (derleme başarılı olursa):** kamera izni, önizleme ve iskelet, 118 beta hareketin tamamında koç, tekrar sayımı, form uyarıları, tutuş süresi ve sesli koçluk. Seans oynatıcıda kamera modu da açılır. İstatistikler (FPS, inference) toplanıyor ama ekranda gösterilmiyor (§11).

---

## 4. Aktif ve kullanılmayan kodlar

| Kod | Durum | Kanıt |
|---|---|---|
| `kotlin/.../evenly/EvenlyPoseCamera.kt`, `EvenlyPosePreview.kt` | **Aktif.** Tek canlı Android yolu. | `MainActivity.configureFlutterEngine` kaydediyor; Dart `MethodChannelPoseSource` kullanıyor **[KOD]** |
| `kotlin/.../evenly/OneEuroFilter.kt` | **Kullanılmıyor.** Hiçbir yerden çağrılmıyor. | grep **[KOD]** |
| `java/.../exercise_coaching/*` (senin yazdığın: `ExerciseCoachingActivity`, `ExerciseCoachProcessor`, `NeckSideBendAnalyzer`, `GenericExerciseAnalyzer`, `PoseStabilizer`, `CoachingFeedbackManager`…) | **Ölü ama kayıtlı.** `MainActivity` `pose_detector` / `pose_data` kanallarını hâlâ kuruyor. Bu kanalları çağıran tek Dart kodu `lib/features/ai_fitness/services/native_pose_bridge.dart`. O dosyayı kullanan ekranlar (`fitness_exercise_screen.dart` vb.) `lib/features/ai_fitness` dışından içe aktarılmıyor, yani uygulamadan erişilemez. | grep **[KOD]** |
| `java/.../` ML Kit demo sınıfları (`CameraSource`, `CameraSourcePreview`, `GraphicOverlay`, `VisionProcessorBase`, `CameraXLivePreviewActivity`, `posedetector/classification/*` – `PoseClassifier`, `RepetitionCounter`, `EMASmoothing`…) | **Ölü.** Yalnızca eski Activity'ler üzerinden erişilebilir; o Activity'lere de yalnızca ölü Dart yolu gidiyor. | **[KOD]** |
| `ios/Runner/ExerciseCoaching/*`, `ios/Runner/PoseDetection/*` | **Ölü ama derleniyor.** AppDelegate'teki eski kanal üzerinden erişilebilir; o kanalı çağıran Dart kodu ölü. | **[KOD]** |
| `lib/features/ai_fitness/**` | **Ölü ekranlar.** Yalnızca iki provider'ı `main.dart` içinde hâlâ kayıtlı (`user_goal_provider`, `fitness_progress_provider`). | **[KOD]** |

**Senin eski kodundan yeni motora taşınanlar:** Boyun yana eğme mantığı (sol tut + sağ tut, nötr bant, omuz kaldırma, baş çevirme kompansasyonu) Dart'ta `neckSideBend` + `AlternatingHoldDetector` olarak yeniden yazıldı. `PoseStabilizer`'ın görevini `PoseFilter` ve kalibrasyon üstlendi. Eski Java analizörleri artık çağrılmıyor. **[KOD]**

**Öneri:** Ölü kodu şimdi silme. Önce iPhone derlemesi geçsin. Sonra ayrı bir "temizlik" commit'inde eski Android Activity'leri, demo sınıfları, iOS klasörlerini ve `ai_fitness` ekranlarını kaldırmak derleme süresini ve iOS derleme riskini azaltır. Bu karar senin (§14).

---

## 5. Vücut algılama: teknik sorunlar

| Konu | Mevcut durum | Yeterli mi? |
|---|---|---|
| Landmark güveni | ML Kit `inFrameLikelihood` kullanılıyor. Kodun kendi notu doğru: bu bir doğruluk ölçüsü değil, yalnızca "noktanın kadrajda olma ihtimali" (`pose_frame.dart`). | Kısmen. Gerçek güven için başka sinyal yok **[KOD]** |
| Görünmeyen nokta | Gerekli noktaların en düşüğü `minVisibility×0.6` altındaysa `notVisible`, `minVisibility` (0,6) altındaysa `lowVisibility` → **metrik hesaplanmaz, tekrar ve form değerlendirmesi durur**. Filtrede v<0,3 olan nokta eski yerinde kalır. | İyi **[KOD][TEST]** |
| Metrik bazlı görünürlük | `MetricDef.needs` yalnızca birkaç metrikte tanımlı. Topuk metriği `minVisibility: 0.0` ile görünürlük şartı olmadan hesaplanıyor; bu yüzden `heelsDown` kuralı "düşük güven" (sesli değil). | Kısmen **[KOD]** |
| Düşük ışık | Ayrı bir denetim yok; yalnızca dolaylı olarak düşük görünürlükle yakalanıyor. | Eksik **[CİHAZ]** |
| Kamera açısı | `viewCheck` yalnızca bazı tanımlarda var (`facingFront`: kulak/omuz oranı; `facingSide`: omuz genişliği/gövde). Örneğin curl, bridge ve plank'ta yok. | Kısmen **[KOD]** |
| Uzaklık | Gerekli noktaların dikey yayılımı `minBodyHeight`/`maxBodyHeight` ile karşılaştırılıyor: "yaklaş" / "uzaklaş". | İyi **[KOD][TEST]** |
| Vücut oranları | Kalibrasyon medyanı (baseline) bazı metriklerde var: boyun eğimi, topuk, ayak boyu, gövde. Eşikler çoğunlukla mutlak açı. Uzun femur notu kodda var. | Kısmen **[KOD]** |
| Bol kıyafet | Önlem yok; ML Kit noktaları kıyafete göre kayabilir. | **[CİHAZ]** |
| Sol/sağ karışması | Yandan çekimde taraf, görünürlük toplamıyla seçilip kalibrasyonda kilitleniyor. Kilitlendikten sonra ML Kit'in sol/sağ etiketi aniden takas ederse **algılanmaz**: anatomik tutarlılık kontrolü yok. | Eksik **[KOD]** |
| Ön kamera aynası | Veri aynasız, yönergeler `mirrored` bayrağıyla ekrana çevriliyor (`coach_guide.dart`). | İyi, cihazda iOS doğrulaması gerek **[KOD]** |
| Yatay telefon | Uygulama `portraitUp` kilitli (`main.dart`); kamera da portre. Telefon yatay konursa kişi görüntüde 90° döner ve ML Kit kötüleşir. | Bilinçli sınırlama: kullanıcıya "dik koy" denmeli **[KOD]** |
| Kısmi görünürlük | Yalnızca o hareketin `required` noktaları denetleniyor; tam vücut zorunlu değil (boyun: burun, kulak, omuz). | İyi (§6'da genişletme önerisi) **[KOD]** |
| Yerde hareketler | `lying: true` ile boy, yatay yayılıma göre ölçülüyor. Uzak taraf noktaları örtüşüyor. | Kısmen **[CİHAZ]** |
| Titreme | Zaman sabitli EMA (τ 80 ms) + metrik EMA (60–150 ms) + histerezis + durgunluk penceresinde net yer değiştirme. | İyi **[TEST]** (`gürültülü veride tekrar sayısı kararlı`) |
| Ani sıçrama | Aykırı değer reddi **yok**. Tek karede yanlış bir sıçrama EMA'yla yumuşar ama yok sayılmaz. Tekrar için `minRepMs`, form için `minDurationMs` dolaylı koruma sağlıyor. | Eksik **[KOD]** |
| Kare kaybı / düşük FPS | Tüm süreler kare zaman damgasıyla hesaplanıyor; `dt` 300 ms ile sınırlı; 500 ms boşlukta filtre sıfırlanıyor; 2 sn olay gelmezse `stalled` uyarısı. | İyi **[KOD][TEST]** |
| Geçici kayıp | 700 ms'den uzun kayıpta `lost`; geri gelince devam ediliyor. Tekrar durum makinesi **sıfırlanmıyor**, bu yüzden yarım tekrar dönüşte tamamlanabilir. | Kabul edilebilir **[TEST]** |
| Birden fazla kişi | ML Kit tek kişi (en belirgin) döndürüyor. Koçun kimi izlediğini sabitleyen bir mekanizma yok; ikinci kişi girince takip ona atlayabilir. | Eksik **[TEORİ]/[CİHAZ]** |
| Egzersiz dışı hareket | `startPosition` yalnızca kalibrasyonda. `ActivityPattern` herhangi bir hareketi "devam ediyor" sayar. | Eksik **[KOD]** |

**Güven düşükken ne oluyor?** Gerekli noktalar eşiğin altındaysa `_positionIssue` sorun döndürüyor. `process()` bu durumda metrik, tekrar ve form değerlendirmesi yapmadan `_missing` ile çıkıyor; ekranda ve sesli olarak konumlandırma mesajı veriliyor. **Yani yanlış tekrar saymak yerine değerlendirmeyi durduruyor.** **[KOD][TEST]** Eksik olan taraf: kuralın kullandığı belirli noktaların güvenine bakılmaması (yalnız `required` listesi denetleniyor) ve kamera açısı uygunsuzken yalnızca o açıya bağlı kuralların kapatılamaması. Bu durumda tüm değerlendirme duruyor.

---

## 6. Tekrar sayımı ve form değerlendirme

### 6.1 Tekrar sayımı tek eşik mi?

Hayır. `CyclicRepDetector` 4 fazlı bir durum makinesi kullanıyor (`rest → toTarget → atTarget → returning → rest`). Ek korumalar:
- histerezis (dinlenme ve hedef çevresinde)
- **hedefe ulaşma şartı**: minimum açıklık; ulaşmadan dönüş "kısmi"
- **başlangıca dönüş şartı**: dönmeden ikinci tekrar sayılmaz
- `minRepMs`: çok hızlı hareket ya da titreşim "kısmi" sayılır
- `maxRepMs` (15 sn): çok yavaş tekrar **sessizce sayılmaz**; kullanıcıya bilgi verilmez (bkz. tablo)

**[KOD][TEST]**

| Senaryo | Davranış | Kanıt |
|---|---|---|
| Yarım tekrar | Sayılmaz, `partial` + "biraz daha" ipucu | **[TEST]** `yetersiz derinlik tekrar sayılmaz` |
| Çok hızlı | `minRepMs` altı sayılmaz (kısmi) | **[TEST]** |
| Çok yavaş (>15 sn) | Sayılmaz ve **uyarı da verilmez** → kullanıcı nedenini anlamaz | **[KOD]** — iyileştirme |
| Başlangıca dönmüyor | Sayılmaz; hedefte beklerken titreşim çift sayım yapmaz | **[TEST]** |
| Ortada durma | Faz korunur; devam edince tamamlanır | **[KOD]** |
| Yanlış hareket | Ana metrik eşikleri geçerse **sayılabilir**. Hareketin kimliğini doğrulayan bir sınıflandırıcı yok (eski demo `PoseClassifier` kullanılmıyor). | **[KOD]** |
| Sol yerine sağ | Önden ve iki taraflı tanımlarda iki taraf birden izlenir. Yandan tek taraflıda kameraya yakın taraf izlenir; "hangi bacak" denetimi yok. Boyun: aynı tarafa iki kez gidilirse "diğer taraf" uyarısı. | **[TEST]** |
| Kameradan uzaklaşma | "yaklaş" ipucu; değerlendirme durur | **[TEST]** |
| Görüntü kaybı | `lost`, sonra devam; kapsam oranı düşer | **[TEST]** |
| Egzersiz bittikten sonra hareket | Oynatıcı seti hedefte bitirir (`setCameraReps` → `_completeWork`); dinlenmede kamera tekrarları kullanılmaz; `_repBase` her sette sıfırlanır | **[KOD]** |
| Tek taraflı hareketlerde taraf değişimi | Aynı hareket kimliğinde analizör yeniden kurulmuyor; **izlenen taraf ilk tarafta kilitli kalıyor** | **[KOD]** → **[CİHAZ]** |

### 6.2 Form kurallarının biyomekanik değerlendirmesi

| Kural | Anlamlı mı? | Perspektif riski |
|---|---|---|
| Squat `chestUp` (gövde − tibia > 20°) | Evet, yaygın teknik ölçütü. Uzun femurda doğal olarak büyür; mutlak eşik herkese uymaz. | Kamera tam yandan değilse açılar küçülür. 2B izdüşümde 20–30° dönüş açıları belirgin bozar **[TEORİ]** |
| Squat `heelsDown` | Mantıklı, ancak topuk noktaları ML Kit'in en zayıf noktaları; doğru olarak yalnızca görsel. | Yüksek |
| Diz valgusu | **Yok.** Yandan ölçülemez; kodda bu açıkça yazıyor. | – |
| Boyun `shoulderHike` / `noTurn` | Klinik olarak anlamlı kompansasyonlar, kalibrasyona göre göreli. | Düşük-orta: önden, kulak/omuz noktaları sağlam |
| Lateral raise `shoulderHike` (oran 0,08), `noHigher` | Anlamlı | Shrug ölçüsü küçük, orta güven |
| Curl `elbowsStill` (dirsek kayması > 30°) | Anlamlı | Yalnızca yakın kol |
| Plank / şınav `bodyLine` (< 158°) | Anlamlı (kalça düşmesi/kalkması) | Yerde kamera yüksekliği çizgiyi büker |
| Hinge `hipsBack` (diz açısı alt sınırı) | Anlamlı (menteşe yerine squat'a dönme) | Orta |
| `noLean` (gövde yana > 8–10°) | Anlamlı | Önden, iyi |

**Kişisel kapasite:** Eşikler sabit "ön değerler" (`MOVEMENT_RULES.md`). Kalibrasyon yalnızca başlangıç duruşunu sıfırlıyor; kişinin açıklık kapasitesini öğrenmiyor. Öneri (§13): ilk 1–2 seansta kişinin rahat açıklığını kaydet. Hedefi kişinin kendi değerinin bir oranı yap (örneğin %80) ve ağrısız açıklığın üstünü zorlama. Klinik sınır (`maxSafe`) mutlak kalsın.

---

## 7. Tüm egzersizlerin kamera uygunluk tablosu

**Güncel sayılar** (`assets/content/body/exercises.json`): **134 hareket**.
- **118 beta, 0 doğrulanmış, 16 kamera desteği yok.**
- Önceki rapordaki 118 beta / 0 doğrulanmış doğru.
- Yeni eklenen 13 güç/rehabilitasyon hareketi ve 3 nefes hareketinde kamera yok. Örnekler: `quad_set`, `straight_leg_raise`, `hammer_curl`, `band_biceps_curl`, `dumbbell_kickback`.

Motor kademeleri (`tierOf`): form 38 · sayım 47 · tutuş 15 · yalnızca varlık 18. **[KOD]**

**Önerilen mod** (bu denetimin önerisi): Full (aday) 28 · Rep 39 · Hold 14 · Guided 53. "Full (aday)" demek, doğrulanırsa bu düzeye çıkabilir demek; bugün hiçbiri doğrulanmış değil.

Sütun açıklamaları:
- **Tam vücut**: "Evet" = baştan ayağa ya da dört uzuv gerekir.
- **Sağ/sol**: yandan tek taraflı tanımlarda yalnızca kameraya yakın taraf ölçülür.
- **Cihaz doğrulaması**: hiçbir hareket ölçüm protokolüyle doğrulanmadı.

| Hareket | ID | Kategori | Kamera | Algoritma (metrik, eşik) | Gerekli noktalar | Açı | Tam vücut | Tekrar | Açıklık | Form kuralı | Sağ/sol | Gerçekçi sınırlama | Önerilen mod | Cihaz doğrulaması |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Yerinde yürüyüş | `march_in_place` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 0.15→0.4 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Adımlı jack | `step_jack` | Kondisyon | Beta (android+ios) | Döngüsel `v` 0.3→0.75 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Jumping jack | `jumping_jack` | Kondisyon | Beta (android+ios) | Döngüsel `v` 0.3→0.8 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Yüksek diz | `high_knees` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 0.2→0.6 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Topuk vuruşu | `butt_kicks` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 25.0→60.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Ayakta diz çekme | `standing_knee_drive` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 0.18→0.5 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Sandalyede dağcı | `incline_mountain_climber` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 15.0→40.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Dağcı | `mountain_climber` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 15.0→45.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Patenci adımı | `skater_step` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 0.2→0.5 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Patenci sıçrayışı | `skater_jump` | Kondisyon | Beta (android+ios) | Sırayla döngüsel `alt` 0.25→0.7 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Guided | Doğrulanmadı |
| Sıçramalı squat | `jump_squat` | Kondisyon | Beta (android+ios) | Döngüsel `knee` 158.0→125.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Adımlı burpee | `step_back_burpee` | Kondisyon | Beta (android+ios) | Döngüsel `height` 0.78→0.4 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Burpee | `burpee` | Kondisyon | Beta (android+ios) | Döngüsel `height` 0.78→0.4 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Plank jack | `plank_jack` | Kondisyon | Beta (android+ios) | Hareket var/yok `signal` v≥0.15 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Gölge boks | `shadow_boxing` | Kondisyon | Beta (android+ios) | Hareket var/yok `signal` v≥0.25 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Hızlı ayaklar | `fast_feet` | Kondisyon | Beta (android+ios) | Hareket var/yok `signal` v≥0.2 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Sandalyeye dokunarak squat | `box_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 158.0→125.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | chestUp, heelsDown(low) | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Squat | `squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 160.0→120.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | chestUp, heelsDown(low) | Yalnız kameraya yakın taraf | Yandan diz/kalça açısı güvenilir; diz valgusu yandan ölçülemez. | Full (aday) | Doğrulanmadı |
| Sumo squat | `sumo_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 158.0→118.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | chestUp, heelsDown(low) | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Tempolu squat | `tempo_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 158.0→120.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | chestUp, heelsDown(low) | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dambılla goblet squat | `goblet_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 158.0→120.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | chestUp, heelsDown(low) | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Sabit lunge | `split_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 152.0→112.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | torsoUpright | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Geri lunge | `reverse_lunge` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 152.0→112.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | torsoUpright | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Yan lunge | `side_lunge` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 152.0→120.0 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Evet | torsoUpright | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Bulgar squat | `bulgarian_split_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 152.0→105.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | torsoUpright | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Kalça köprüsü | `glute_bridge` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 148.0→162.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Yerde, kamera yere yakın olmalı; ayak/diz örtüşmesi; form kuralı yok. | Full (aday) | Doğrulanmadı |
| Tek bacak köprü | `single_leg_glute_bridge` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 148.0→158.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Ayakta kalça açma | `standing_hip_extension` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 7.0→18.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Topuk kaldırma | `calf_raise` | Kuvvet | Beta (android+ios) | Döngüsel `rise` 0.012→0.035 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Topuk yükselmesi boyun ~%1–3’ü; topuk/ayak ucu noktaları en zayıf noktalar. Sayım düşük güvenli. | Rep | Doğrulanmadı |
| Duvarda oturma | `wall_sit` | Kuvvet | Beta (android+ios) | Tutuş `h` 70.0..118.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Dambılla Rumen deadlift | `dumbbell_rdl` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 155.0→125.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Duvar şınavı | `wall_push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→115.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Yandan dirsek açısı; duvar/kol örtüşmesi; vücut çizgisi kuralı kapalı. | Full (aday) | Doğrulanmadı |
| Sandalyede şınav | `incline_push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→110.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | bodyLine | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dizler yerde şınav | `knee_push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→105.0 | omuz, dirsek, el bil., kalça, diz | Yandan · yerde | Evet | Evet | Evet | bodyLine | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Şınav | `push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→105.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | bodyLine | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Ayaklar yüksekte şınav | `decline_push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→105.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | bodyLine | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Pike şınav | `pike_push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→110.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Sandalyede dips | `chair_dip` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 150.0→105.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Bantla çekiş | `band_row` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 145.0→100.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Dambılla çekiş | `dumbbell_row` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 145.0→100.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | stayHinged | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Dambılla omuz pres | `dumbbell_shoulder_press` | Kuvvet | Beta (android+ios) | Döngüsel `up` 0.2→0.7 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Evet | noLean | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Bant açma | `band_pull_apart` | Kuvvet | Beta (android+ios) | Döngüsel `spread` 1.25→1.7 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Evet | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Süperman | `superman` | Kuvvet | Beta (android+ios) | Döngüsel `line` 173.0→163.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Y-T-W kaldırma | `ytw_raise` | Kuvvet | Beta (android+ios) | Döngüsel `raise` 40.0→95.0 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Evet | shoulderHike | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Sandalyede plank | `incline_plank` | Kuvvet | Beta (android+ios) | Tutuş `line` 158.0..Infinity | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | bodyLine | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Plank | `plank` | Kuvvet | Beta (android+ios) | Tutuş `line` 158.0..Infinity | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | bodyLine | Yalnız kameraya yakın taraf | Omuz-kalça-ayak bileği çizgisi yandan güvenilir; yerde vücut altı noktalar kayabilir. | Hold | Doğrulanmadı |
| Yan plank | `side_plank` | Kuvvet | Beta (android+ios) | Tutuş `line` 158.0..Infinity | omuz, kalça, diz, ayak bil. | Önden · yerde | Evet | Hayır | Hayır | bodyLine | İki taraf birlikte | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Ölü böcek | `dead_bug` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 12.0→35.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Guided | Doğrulanmadı |
| Kuş-köpek | `bird_dog` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 15.0→45.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Yerde dört ayak; uzak taraf kol/bacak kendi tarafıyla örtüşür, sol/sağ karışması olası. | Rep | Doğrulanmadı |
| Bisiklet mekik | `bicycle_crunch` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 15.0→40.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Guided | Doğrulanmadı |
| Bacak kaldırma | `leg_raise` | Kuvvet | Beta (android+ios) | Döngüsel `v` 165.0→115.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Omuz dokunuşu | `shoulder_tap` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 0.06→0.15 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Hayır | bodyLine | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Plank'tan şınav pozisyonu | `plank_to_push_up` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 148.0→110.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | bodyLine | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Ayakta yan karın | `standing_side_crunch` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 0.18→0.45 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Bantla Pallof press | `pallof_press` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 110.0→150.0 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Hayır | noLean | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Boyun yana eğme | `neck_side_bend` | Mobilite | Beta (android+ios) | Sırayla tutuş `tilt`  | burun, kulak, omuz | Önden | Kısmi | Evet | Evet | shoulderHike, noTurn | Ayrı (sağ/sol) | Android’de kullanıcı denedi, birkaç ayardan sonra iyi; ölçüm protokolüyle doğrulanmadı. | Full (aday) | Doğrulanmadı (Android’de kullanıcı denemesi) |
| Çene içe çekme | `chin_tuck` | Mobilite | Beta (android+ios) | Döngüsel `v` -0.01→-0.04 | burun, kulak, omuz | Yandan | Kısmi | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Kulak-omuz yatay farkı 1–3 cm; titreşim mertebesinde. Sayım güvenilmez. | Guided | Doğrulanmadı |
| Boyun döndürme | `neck_rotation` | Mobilite | Beta (android+ios) | Sırayla döngüsel `alt` 0.08→0.22 | burun, kulak, omuz | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Guided | Doğrulanmadı |
| Omuz çevirme | `shoulder_roll` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.04 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Kürek kemiği sıkıştırma | `scapular_retraction` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.04 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Duvar meleği | `wall_angel` | Mobilite | Beta (android+ios) | Döngüsel `v` 0.35→0.75 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Hayır | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Oturarak gövde döndürme | `seated_thoracic_rotation` | Mobilite | Beta (android+ios) | Döngüsel `v` 0.93→0.8 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Hayır | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Ayakta gövde döndürme | `standing_trunk_rotation` | Mobilite | Beta (android+ios) | Döngüsel `v` 0.93→0.8 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Hayır | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Açılan kitap | `open_book` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.08 | omuz, dirsek, el bil., kalça | Yandan · yerde | Kısmi | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Kedi-deve | `cat_cow` | Mobilite | Beta (android+ios) | Sırayla döngüsel `alt` 0.03→0.1 | omuz, dirsek, el bil., kalça | Yandan · yerde | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Guided | Doğrulanmadı |
| Oturarak kedi-deve | `seated_cat_cow` | Mobilite | Beta (android+ios) | Sırayla döngüsel `alt` 0.03→0.08 | omuz, dirsek, el bil., kalça | Yandan | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Guided | Doğrulanmadı |
| Sandalyede sırt açma | `thoracic_extension_chair` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.04 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Kalça çevirme | `hip_circles` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.05 | omuz, kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Pelvik tilt | `pelvic_tilt` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.02 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Duvarda pelvik tilt | `standing_pelvic_tilt` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.02 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Kalça menteşesi | `hip_hinge_drill` | Mobilite | Beta (android+ios) | Döngüsel `hip` 155.0→130.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Ayak bileği çevirme | `ankle_circles` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.03 | omuz, kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | Hayır | İki taraf birlikte | Ayak bileği/topuk/ayak ucu 3 nokta; dairesel hareket küçük ve 3B, 2B görüntüde yön/açıklık ölçülemez. Yalnız "ayak hareket ediyor" görülür. | Guided | Doğrulanmadı |
| Kol çevirme | `arm_circles` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.2 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Bilek açma | `wrist_mobility` | Mobilite | Beta (android+ios) | Hareket var/yok `signal` v≥0.03 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | El bileği noktası tek; bilek fleksiyon/rotasyon açısı ML Kit 33 noktadan hesaplanamaz. | Guided | Doğrulanmadı |
| Kapıda göğüs esnetme | `doorway_chest_stretch` | Esneme | Beta (android+ios) | Tutuş `tracked` 0.5..1.5 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Guided | Doğrulanmadı |
| Boyun-omuz esnetme | `upper_trap_stretch` | Esneme | Beta (android+ios) | Tutuş `h` 12.0..Infinity | burun, kulak, omuz | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Arka bacak esnetme | `hamstring_stretch` | Esneme | Beta (android+ios) | Tutuş `h` -Infinity..125.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Kalça önü esnetme | `hip_flexor_stretch` | Esneme | Beta (android+ios) | Tutuş `h` -Infinity..125.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Oturarak dört figürü | `figure_four_stretch` | Esneme | Beta (android+ios) | Tutuş `tracked` 0.5..1.5 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Guided | Doğrulanmadı |
| Çocuk pozu | `childs_pose` | Esneme | Beta (android+ios) | Tutuş `h` -Infinity..75.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Ayakta ön bacak esnetme | `standing_quad_stretch` | Esneme | Beta (android+ios) | Tutuş `h` -Infinity..75.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Baldır esnetme | `calf_stretch` | Esneme | Beta (android+ios) | Tutuş `tracked` 0.5..1.5 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Guided | Doğrulanmadı |
| Yana uzanma | `side_bend_stretch` | Esneme | Beta (android+ios) | Tutuş `h` 10.0..Infinity | omuz, dirsek, el bil., kalça | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Oturarak öne eğilme | `seated_forward_fold` | Esneme | Beta (android+ios) | Tutuş `h` -Infinity..115.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Hayır | Hayır | Hayır | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Tek ayak denge (destekli) | `single_leg_stand` | Denge | Beta (android+ios) | Tutuş `h` 0.06..Infinity | omuz, kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | noLean | İki taraf birlikte | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Tandem duruş | `tandem_stance` | Denge | Beta (android+ios) | Tutuş `h` -Infinity..0.7 | omuz, kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | noLean | İki taraf birlikte | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Topuk-burun yürüyüşü | `heel_toe_walk` | Denge | Beta (android+ios) | Hareket var/yok `signal` v≥0.08 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Tek bacak menteşe | `single_leg_rdl` | Denge | Beta (android+ios) | Döngüsel `hip` 155.0→120.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Saat uzanışı | `clock_reach` | Denge | Beta (android+ios) | Hareket var/yok `signal` v≥0.1 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Önden | Evet | Hayır | Hayır | Hayır | İki taraf birlikte | Tekrar/açıklık/form yok; yalnız nokta hızı eşiği. Başka bir hareket de "devam ediyor" sayılır. | Guided | Doğrulanmadı |
| Sandalyeden kalkma | `sit_to_stand` | Fonksiyonel | Beta (android+ios) | Döngüsel `knee` 120.0→160.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | standTallHips | Yalnız kameraya yakın taraf | Sandalye bacak noktalarını örtebilir; sayım kalkışta. | Full (aday) | Doğrulanmadı |
| Oturarak yürüyüş | `seated_march` | Fonksiyonel | Beta (android+ios) | Sırayla döngüsel `alt` 0.07→0.18 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Yerden kalkma | `floor_to_stand` | Fonksiyonel | Beta (android+ios) | Döngüsel `height` 0.45→0.85 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Yerden nesne alma | `pick_up_hinge` | Fonksiyonel | Beta (android+ios) | Döngüsel `hip` 155.0→110.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dambılla yerinde taşıma | `farmer_carry_march` | Fonksiyonel | Beta (android+ios) | Sırayla döngüsel `alt` 0.12→0.3 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | noLean | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Diyafram nefesi | `diaphragmatic_breathing` | Nefes | Yok | – | – | – | – | – | – | – | – | Nefes: Mind tarafında | Guided | Yok |
| Kutu nefes | `box_breathing` | Nefes | Yok | – | – | – | – | – | – | – | – | Nefes: Mind tarafında | Guided | Yok |
| Uzun nefes verme | `extended_exhale` | Nefes | Yok | – | – | – | – | – | – | – | – | Nefes: Mind tarafında | Guided | Yok |
| Havlu açma (izometrik) | `towel_pull_apart` | Kuvvet | Beta (android+ios) | Tutuş `h` -0.35..0.45 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Hayır | Hayır | Hayır | İki taraf birlikte | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Guided | Doğrulanmadı |
| Yüzüstü dirsek kürek | `prone_elbow_row` | Kuvvet | Beta (android+ios) | Döngüsel `lift` 0.03→0.12 | omuz, dirsek, el bil., kalça | Yandan · yerde | Kısmi | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Havlulu oturarak kürek | `seated_towel_row` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 145.0→100.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Duvarda plank | `wall_plank` | Kuvvet | Beta (android+ios) | Tutuş `line` 158.0..Infinity | omuz, kalça, diz, ayak bil. | Yandan | Evet | Hayır | Hayır | bodyLine | Yalnız kameraya yakın taraf | Süre + pozisyon bandı; kasın kasıldığı/esnediği görülemez, yalnız pozisyon. | Hold | Doğrulanmadı |
| Ayakta kuş-köpek | `standing_bird_dog` | Kuvvet | Beta (android+ios) | Sırayla döngüsel `alt` 8.0→22.0 | omuz, dirsek, el bil., kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Dambıl yer presi | `dumbbell_floor_press` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 150.0→105.0 | omuz, dirsek, el bil., kalça | Yandan · yerde | Kısmi | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Dambıllı geri lunge | `dumbbell_reverse_lunge` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 152.0→112.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | torsoUpright | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dambıllı split squat | `dumbbell_split_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 152.0→112.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | torsoUpright | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dambıllı sumo squat | `dumbbell_sumo_squat` | Kuvvet | Beta (android+ios) | Döngüsel `knee` 158.0→118.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | chestUp, heelsDown(low) | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dambıllı köprü | `dumbbell_glute_bridge` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 148.0→162.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dambıllı tek bacak Rumen deadlift | `dumbbell_single_leg_rdl` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 155.0→120.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Yana kaldırış | `dumbbell_lateral_raise` | Kuvvet | Beta (android+ios) | Döngüsel `raise` 30.0→75.0 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Evet | shoulderHike, noHigher | İki taraf birlikte | Önden kol kaldırma açısı iyi ölçülür; omuz silkme (shrug) oranı küçük, düşük-orta güven. | Full (aday) | Doğrulanmadı |
| Dambıllı ters açış | `dumbbell_reverse_fly` | Kuvvet | Beta (android+ios) | Döngüsel `spread` 1.1→1.8 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Evet | Hayır | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Biceps curl | `dumbbell_biceps_curl` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 140.0→70.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | elbowsStill | Yalnız kameraya yakın taraf | Yandan dirsek açısı güvenilir; uzak kol gövdeyle örtüşür, yalnız yakın kol izlenir. | Full (aday) | Doğrulanmadı |
| Yerde triceps açış | `dumbbell_lying_triceps_extension` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 150.0→100.0 | omuz, dirsek, el bil., kalça | Yandan · yerde | Kısmi | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Tek elle taşıma | `dumbbell_suitcase_carry` | Fonksiyonel | Beta (android+ios) | Sırayla döngüsel `alt` 0.12→0.3 | omuz, kalça, diz, ayak bil. | Önden | Evet | Evet | Hayır | noLean | Ayrı (sağ/sol) | Sağ/sol fark sinyali; hız ve örtüşmeye duyarlı. | Rep | Doğrulanmadı |
| Dambıllı thruster | `dumbbell_thruster` | Fonksiyonel | Beta (android+ios) | Döngüsel `up` 0.1→0.7 | omuz, dirsek, el bil., kalça | Önden | Kısmi | Evet | Evet | noLean | İki taraf birlikte | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Dambıllı parmak ucu yükselme | `dumbbell_calf_raise` | Kuvvet | Beta (android+ios) | Döngüsel `rise` 0.012→0.035 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Hayır | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Halter deadlift | `barbell_deadlift` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 155.0→115.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Guided | Doğrulanmadı |
| Halter Rumen deadlift | `barbell_rdl` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 155.0→125.0 | omuz, kalça, diz, ayak bil. | Yandan | Evet | Evet | Evet | hipsBack | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Halter eğilerek çekiş | `barbell_row` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 145.0→100.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | stayHinged | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Halter yer presi | `barbell_floor_press` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 150.0→105.0 | omuz, dirsek, el bil., kalça | Yandan · yerde | Kısmi | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Rep | Doğrulanmadı |
| Halterli köprü | `barbell_glute_bridge` | Kuvvet | Beta (android+ios) | Döngüsel `hip` 148.0→162.0 | omuz, kalça, diz, ayak bil. | Yandan · yerde | Evet | Evet | Evet | Hayır | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Halter curl | `barbell_curl` | Kuvvet | Beta (android+ios) | Döngüsel `elbow` 140.0→70.0 | omuz, dirsek, el bil., kalça | Yandan | Kısmi | Evet | Evet | elbowsStill | Yalnız kameraya yakın taraf | Tek ana metrik + histerezis + süre; tek kamera 2B açısı perspektife duyarlı. | Full (aday) | Doğrulanmadı |
| Dizi gergin tutma (quad set) | `quad_set` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Kısa açılı diz açma | `short_arc_quad` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Oturarak diz açma | `seated_knee_extension` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Düz bacak kaldırma | `straight_leg_raise` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Ayakta yana bacak açma | `standing_hip_abduction` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Yan yatarak bacak açma | `side_lying_hip_abduction` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Destekli yarım squat | `supported_partial_squat` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Dambılla sandalyeye squat | `goblet_box_squat` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Destekli tek kol dambıl row | `supported_dumbbell_row` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Hammer curl | `hammer_curl` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Konsantrasyon curl | `concentration_curl` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Bantla biceps curl | `band_biceps_curl` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |
| Dambıl kickback | `dumbbell_kickback` | Kuvvet | Yok | – | – | – | – | – | – | – | – | Tanım yok | Guided | Yok |

### 7.1 Hareket türlerine göre değerlendirme **[TEORİ]** (kod + ML Kit 33 nokta sınırları)

- **Boyun:**
  - Yana eğme: önden, kulak ve omuz noktaları sağlam → en güvenilir aday.
  - Rotasyon: burun-kulak oranı; yaklaşık 45°'den sonra uzak kulak kaybolur.
  - Chin tuck: 1–3 cm'lik ileri-geri hareket, titreşim düzeyinde → Guided.
- **Omuz:** Önden kol kaldırma (lateral raise, wall angel, YTW) iyi ölçülür. Rotasyonlar (iç/dış) 2B'de ölçülemez.
- **Dirsek ve el bileği:**
  - Yandan dirsek açısı güvenilir.
  - El bileği fleksiyonu ve rotasyonu ölçülemez (bilekte tek nokta; parmak noktaları kaba).
- **Squat ve lunge:**
  - Yandan diz ve kalça açısı en sağlam ölçümler.
  - Valgus önden ayrı mod ister.
  - Split squat'ta arka bacak kendi tarafıyla örtüşür.
- **Kalça:**
  - Bridge ve hinge yandan iyi.
  - Abdüksiyon (ayakta) önden ölçülebilir, ama bugün tanım yok.
  - Yan yatarak abdüksiyon kameraya göre derinlik hareketidir, zayıf.
- **Diz:**
  - Oturarak diz ekstansiyonu ve short arc yandan ölçülebilir (bugün tanım yok).
  - **İzometrik quadriceps (quad set):** kamera kasın kasıldığını **göremez**. Yalnızca dizin düz durduğunu ve belki patellanın küçük kaymasını görebilir; bu kaymayı ML Kit çözemez → **Guided**.
- **Ayak bileği:**
  - **Ankle circles:** Ayak bileği, topuk ve ayak ucu noktaları var. Ancak dairesel hareket küçük (birkaç cm) ve büyük kısmı kameraya göre derinlik ekseninde.
  - ML Kit'in z değeri göreli ve gürültülü; ayak noktaları modelin en zayıf noktaları.
  - Sonuç: **yön, açıklık ve tur sayısı güvenilir ölçülemez**. Bugünkü `ActivityPattern` yalnızca "ayak hareket ediyor mu" bakıyor (hız ≥ 0,03), ki bu ayağı sallamakla da sağlanır → **Guided**.
  - Calf raise topuk yükselmesi boyun yaklaşık %1–3'ü; düşük güvenli Rep.
- **Yerde hareketler:**
  - Plank, bridge, bird dog ve dead bug yandan, telefon yere yakın olmalı.
  - Uzak uzuvlar örtüşür; sol/sağ karışması en çok burada beklenir.
- **İzometrik:** Plank ve wall sit pozisyonu iyi ölçülür (Hold). Kas aktivasyonu ölçülemez.
- **Esneme ve mobilite:**
  - Pozisyon bandı olanlar (hamstring, quad stretch, child's pose) Hold.
  - Diğerlerinde yalnızca kişinin görünürlüğü ölçülüyor (doorway, figure-4, calf stretch) → Guided.
- **Kondisyon ve hızlı hareketler:**
  - Jumping jack ve high knees sayılabilir.
  - Burpee ve jump squat'ta hareket bulanıklığı ve kadrajdan çıkma var; shadow boxing ve fast feet için "tekrar" kavramı yok → Guided.
- **Dambıl, halter, bant:**
  - Ağırlık el bileği noktasını örtebilir. Halter iki eli birleştirir, bu yüzden bir tarafın kaybı olası.
  - Bant görünmez; direnç ölçülemez.
  - Dirsek ve omuz açısı yine ölçülebilir.

---

## 8. Güvenilir analiz edilemeyen hareketler (Guided önerisi)

Bugün kamerayla "beta" görünen ama tekrar, açıklık veya form **iddia edilmemesi gereken** gruplar:
- Yalnızca hareket hızına bakanlar (15 `ActivityPattern`): `ankle_circles`, `wrist_mobility`, `shoulder_roll`, `scapular_retraction`, `pelvic_tilt`, `standing_pelvic_tilt`, `hip_circles`, `thoracic_extension_chair`, `open_book`, `arm_circles`, `heel_toe_walk`, `clock_reach`, `shadow_boxing`, `fast_feet`, `plank_jack`.
- Metriği olmayan tutuşlar: `doorway_chest_stretch`, `figure_four_stretch`, `calf_stretch`.
- Küçük veya 3B hareket: `chin_tuck`, `neck_rotation`, `cat_cow`, `seated_cat_cow`, `pallof_press`, `towel_pull_apart`.
- Hızlı ve patlayıcı ya da kadraj dışına çıkan: `burpee`, `step_back_burpee`, `jump_squat`, `skater_jump`.
- Yerde ve örtüşmeli, düşük güvenli: `dead_bug`, `bicycle_crunch`, `superman`, `leg_raise`.
- Kamerası olmayan 16 hareket, özellikle `quad_set`, `short_arc_quad`, `straight_leg_raise`.

Arayüz zaten dürüst bir dil kullanıyor: `CoachTier.presence` "yalnızca kadrajda ve hareket halinde". Ancak kullanıcı "AI Coach" etiketini görünce koçluk bekler. Öneri: bu hareketlerde kamera rozetini kaldır, "Sesli rehber" modunu kullan (§13).

---

## 9. Sesli koçluk değerlendirmesi

| Soru | Cevap | Kanıt |
|---|---|---|
| Tekrar zamanında mı? | Seans oynatıcıda tekrar sayısını **oynatıcı** söylüyor (`PlayerEvent.rep` → `_voice.say('${c.reps}')`), kamera tekrarı onayladığı karede. Gecikme ≈ filtre (60–80 ms) + kare + TTS başlama süresi. Gerçek değer **[CİHAZ]**. | `session_player_screen.dart` **[KOD]** |
| Aynı uyarı tekrarı | Aynı anahtar 6 sn içinde tekrar edilmez; iki sesli mesaj arasında en az 1,8 sn. | `CueManager` **[TEST]** |
| Düzeltme algılanıyor mu? | Kural bandın dışına çıkınca `_faultSince` sıfırlanıyor ve ekrandaki uyarı 2,5 sn içinde kayboluyor. **"Güzel, düzeldi" gibi olumlu bir geri bildirim yok.** | **[KOD]** |
| Birden fazla hata | Önem sırası: konumlandırma 5 > güvenlik 4 > form (severity+1) > tekrar 1. | **[TEST]** |
| Güven düşükken form uyarısı | Gerekli noktalar düşükse form değerlendirilmez. `lowConfidence` kurallar yalnızca görsel. | **[KOD][TEST]** |
| Oynatıcı senkronu | Koç yalnızca çalışma fazında ve izlenen harekette konuşuyor; tekrar sesi oynatıcıda. Hareket değişince spec değişiyor ve kamera açısı söyleniyor. | **[KOD]** |
| Sorun: tekrar sayısı form uyarısını kesiyor | `_voice.say('${c.reps}')` varsayılan `interrupt: true` ile çalışıyor. Hızlı tekrarlarda form cümlesi yarıda kesilebilir. | **[KOD]** → **[CİHAZ]** |
| Sağ/sol değişimi | Boyunda "diğer taraf" yönergesi aynaya göre ok ile veriliyor. Tek taraflı setlerde oynatıcı "taraf değiştir" diyor, ama analizörün izlediği taraf değişmiyor (§6.1). | **[KOD]** |
| Hareket bitmeden geçiş | Tekrarlı sette set, kamera hedef sayıya ulaşınca bitiyor. Süreli sette süre yalnızca pozisyondayken işliyor. Kullanıcı "atla" ile her zaman geçebiliyor; koç onu kilitlemiyor. | **[KOD]** |
| Algılama kaybında sonsuz bekleme | `canStartWork` koç "active" olana kadar seti başlatmıyor. Algılama hiç oturmazsa kullanıcı "atla" ya da "kamerasız" düğmesine basmalı. Otomatik vazgeçme süresi yok. | **[KOD]** |

Genel değerlendirme: Mimari, "sürekli konuşan koç" riskine karşı iyi korunmuş. Eksikler: olumlu pekiştirme, yavaş tekrar açıklaması ve tekrar sesinin form cümlesini kesmesi.

---

## 10. Performans ve güvenilirlik

**Ölçüm yok.** Aşağıdakilerin hiçbiri bu denetimde ölçülmedi.

| Konu | Kodda ne var | Nasıl ölçülür |
|---|---|---|
| Kamera FPS / işlenen kare | Native 2 sn'de bir `fps` ve `inferenceMs` gönderiyor; `LiveCoachController.fps` alanına yazılıyor ama **ekranda gösterilmiyor** | Debug paneli (§11) |
| Pose inference | ML Kit base, CPU (Android'de açıkça `CPU`) | Aynı |
| Uçtan uca gecikme | Ölçülmüyor | Ekrandaki zamanlayıcıyla birlikte 240 fps video çek, hareket ile ses/ekran arasındaki kare farkını say |
| Bellek, batarya, ısınma | `TemperatureMonitor.java` var ama ölü yolda | Xcode Instruments (Energy Log, Thermal State), Android Studio Profiler; 20 dk seans |
| Uzun seans | `_recent` penceresi sınırlı; `_reps` seansla büyüyor (küçük) | 30 dk test |
| Lifecycle | Arka plan → `source.stop()`, dönüş → yeniden `start`; Android'de `cleanUpFlutterEngine` → `dispose` | **[KOD]** |
| İzin reddi | `ensureCameraPermission` → açıklama + ayarlara git | **[KOD]** |
| Kaynak kapatma | `finish()` → abonelik iptali + `source.stop()`; ekran kapanınca `voice.stop()`, wakelock kapatılıyor | **[KOD]** |
| iOS'a özel | `stop()` önizleme katmanını oturumdan ayırmıyor (oturum duruyor, yeterli). Kesinti bildirimleri dinlenmiyor. Kamera başka bir uygulamaya geçerse siyah görüntü + `stalled` uyarısı beklenir. | **[CİHAZ]** |

**Teknoloji değişimi önerilmiyor.** ML Kit Pose (BlazePose) iki platformda aynı 33 noktayı veriyor ve tek Dart motoru buna dayanıyor. MediaPipe Pose Landmarker (Tasks) aynı nokta düzenini, `visibility`/`presence` güvenini ve çok kişi seçeneğini sunuyor, ama native entegrasyonu ve model dosyası yönetimi yeniden yazım gerektirir. Apple Vision (`VNDetectHumanBodyPoseRequest`) 19 nokta veriyor: topuk ve ayak ucu yok, Android'le de aynı olmaz. Bu üçünün karşılaştırması güncel resmi kaynaklardan bu denetimde yeniden doğrulanmadı **[TEORİ]**. Değişimi, ancak iPhone ölçümleri ML Kit'in yetmediğini gösterirse ayrı bir çalışmada ele alalım.

---

## 11. Test altyapısının durumu

| İhtiyaç | Var mı? | Kanıt |
|---|---|---|
| Kamera olmadan algoritma testi | **Var.** 68 test, hepsi geçiyor. | `test/coach/*.dart` **[TEST]** |
| Sentetik landmark üretici | **Var** (`synthetic_pose.dart`: yandan gövde, önden boyun, titreşim) | **[KOD]** |
| Doğru ve hatalı senaryolar, beklenen tekrar ve form | Squat, boyun, sandalyeden kalkma ve dedektörler için var. 115 aile tanımı için yalnızca "çökmeden çalışır" testi var, **beklenen tekrar sayısı testi yok**. | `families_test.dart` **[KOD]** |
| Kayıtlı landmark tekrar oynatma | **Kısmen.** `PoseFrame.encode/decode` sözleşmesi hazır, ancak kayıt yapan bir araç ve kayıt dosyası yok. | **[KOD]** |
| Kayıtlı videoyla analiz | Yok | – |
| Android–iOS çıktı karşılaştırması | Yok (motor ortak olduğu için yalnızca native landmark çıktısı karşılaştırılmalı) | – |
| Debug ekranı (açı, güven, faz, tekrar) | **Yok.** FPS ve inference toplanıyor ama gösterilmiyor. | **[KOD]** |
| Yerel log dışa aktarma | Yok | – |

### 11.1 Önerilen doğrulama sistemi (sunucuya veri gönderilmez)

1. **Yerel landmark kaydı (yalnızca debug derlemesinde).** Canlı ekrana gizli bir "kaydet" düğmesi. `Float64List` kareleri ve olayları cihazda bir JSONL dosyasına yazılır, **görüntü yazılmaz**. Dosya yalnızca kullanıcının kendi paylaşımıyla dışarı çıkar (iOS paylaşım sayfası).
2. **Tekrar oynatma testi.** `test/coach/replay/<hareket>/<senaryo>.jsonl` dosyaları ve yanında beklenen sonuçlar (`.expect.json`: tekrar, kısmi, hata anahtarları, ±tolerans). `flutter test` bunları motordan geçirip karşılaştırır. Kamera, telefon veya Mac gerekmez.
3. **Sentetik hatalı hareketler.** Hatalı formları (valgus, bel çukuru, omuz silkme) **kendin yapma**. Doğru hareket kaydına matematiksel bozulma eklenir: gövde açısı +25°, topuk kalkması, yarım açıklık, sol/sağ takası, kare düşürme, sıçrama, ikinci kişi.
4. **Debug paneli.** Metrikler, gerekli noktaların görünürlüğü, faz, tekrar ve kısmi sayısı, FPS ve inference. Yalnızca `kDebugMode` ya da gizli geliştirici anahtarıyla açılır.
5. **Platform karşılaştırması.** Aynı kayıt videosu Android'de ve iPhone'da ekrana oynatılıp kamerayla izlenir; iki landmark kaydının motor çıktısı karşılaştırılır.

### 11.2 Beta'dan doğrulanmış duruma geçiş ölçütleri (öneri)

Her hareket için ayrı ayrı:

| Metrik | Tanım | Eşik (öneri) |
|---|---|---|
| Örneklem | Farklı kişi / ortam | ≥ 8 kişi (boy, BMI, yaş, cinsiyet çeşitliliği) × 2 ortam (ışık, kıyafet) × 2 cihaz sınıfı; her biri ≥ 3 set |
| Tekrar sayım doğruluğu | \|sayılan − gerçek\| / gerçek (video referanslı elle sayım) | Set başına ≥ %95; hiçbir sette 2'den fazla hata yok |
| Yanlış pozitif | Gerçek olmayan tekrar (titreşim, ayarlama, yürüme) | ≤ 1 / 50 gerçek tekrar |
| Yanlış negatif | Kaçırılan tam tekrar | ≤ 1 / 30 |
| Kısmi tekrar ayrımı | Yarım tekrarın sayılmaması | ≥ %90 |
| Form uyarısı doğruluğu | Uzman (fizyoterapist) video etiketine göre | Kesinlik ≥ %80 (yanlış uyarı az), duyarlılık ≥ %60 |
| Takip kapsamı | `trackingCoverage` | ≥ %90 |
| Tamamlanma | Seti koçla tamamlayabilen oran | ≥ %90 |
| Gecikme | Tekrar sonu → ses | p90 ≤ 600 ms |
| Platform | Android ve iOS ayrı ayrı | İkisi de geçmeli |

Bir kişinin birkaç doğru tekrarı doğrulama sayılmaz. Senin cihaz denemen "ilk sinyal" olarak kaydedilir.

---

## 12. İlk iPhone test planı (13 hareket)

**Genel düzen:**
- Telefonu **dik** koy, sabit dur (tripod ya da raf).
- Yükseklik: ayakta hareketlerde bel hizası, yerde hareketlerde yerden 20–40 cm.
- İyi ışık: kaynak senin önünde, arkanda pencere olmasın.
- Düz renk arka plan, vücudu belli eden kıyafet.
- Kadrajda yalnızca sen ol.
- Önce `--dart-define=EVENLY_IOS_COACH=true` ile debug derlemesi kur.

**Her hata için bana gönder:**
1. Hareket kimliği ve cihaz modeli, iOS sürümü.
2. Ekran kaydı (iOS kontrol merkezi → kayıt). Görüntü sende kalır; paylaşmak istemezsen yalnızca ekrandaki yazıları not et.
3. Ekrandaki durum ve uyarı metni (`searching`, `positioning`, `calibrating`, `lost`…).
4. Beklenen ve sayılan tekrar sayısı.
5. Xcode konsolunda `[EvenlyPoseCamera]` satırları.
6. Debug paneli eklendiyse metrik değerleri.

| # | Hareket (ID) | Telefon / uzaklık / açı | Yapılacak doğru hareket | Kontrollü test senaryoları (güvenli) | Beklenen tepki | Başarısızlık |
|---|---|---|---|---|---|---|
| 1 | Boyun yana eğme `neck_side_bend` | Göz hizası, 0,8–1,2 m, **önden**; omuzlar ve baş kadrajda | 5 tekrar: sağa eğ, 2 sn tut, ortaya dön, sola eğ, 2 sn tut | (a) Önce baş eğik başla (b) Aynı tarafa iki kez git (c) Eğmek yerine başı çevir (hafif) (d) Kadrajdan çık-gir | (a) "başını düz tut" (b) "diğer taraf" (c) `noTurn` uyarısı (d) "görünmüyorsun" → devam | Sağa eğince sol diyor; tutuşta sayaç sıfırlanıyor; 5 tekrarda ±1'den büyük fark |
| 2 | Biceps curl `dumbbell_biceps_curl` | Bel hizası, 1,5–2 m, **yandan** (izlenecek kol kameraya yakın) | 8 tekrar tam açıklık, yavaş | (a) 3 yarım tekrar (b) Dirseği hafif öne kaydır (c) Çok hızlı 3 tekrar | (a) sayılmaz, "biraz daha" (b) `elbowsStill` (c) sayılmayabilir | Yarım tekrar sayılıyor; tam tekrar kaçıyor |
| 3 | Lateral raise `dumbbell_lateral_raise` | Göğüs hizası, 2 m, **önden** | 8 tekrar omuz hizasına kadar | (a) Yarım kaldırma (b) Hafif omuz silkme (c) Ağırlıksız dene | (a) kısmi (b) `shoulderHike` görsel/sesli | Silkme olmadan sürekli uyarı |
| 4 | Squat `squat` | Bel hizası, 2–2,5 m, **yandan**, baştan ayağa | 8 tekrar, rahat derinlik | (a) 3 çeyrek squat (b) Kamerayı 30–45° çapraz koy (c) Yanlamasına değil önden dur | (a) sayılmaz (b) açılar değişir: kayıt al (c) "yan dön" uyarısı | Önden dururken sayıyor; derinlik tutarsız |
| 5 | Sandalyeden kalkma `sit_to_stand` | Bel hizası, 2 m, **yandan**, sandalye dahil | 8 kalkış | (a) Yarım kalkış (b) Hızlı 5 kalkış | (a) sayılmaz (b) hepsi sayılmalı | Oturuşta kalibre olmuyor |
| 6 | Duvar şınavı `wall_push_up` | Göğüs hizası, 1,5–2 m, **yandan** | 10 tekrar | Yarım tekrar | kısmi | Duvar kolu örtünce sayım kaybı |
| 7 | Glute bridge `glute_bridge` | **Yerde**, telefon 20–30 cm yükseklikte, 1,5–2 m, **yandan** | 10 tekrar | Yarım kaldırma | kısmi | Yatarken "görünmüyorsun" döngüsü |
| 8 | Bird dog `bird_dog` | Yerde, 30–40 cm, 2 m, **yandan** | 6 / taraf | Hızlı taraf değişimi | sol/sağ ayrı sayım | Uzak taraf sayılmıyor ya da karışıyor |
| 9 | Plank `plank` (veya `incline_plank`) | Yerde, 20–30 cm, 2 m, **yandan** | 20 sn tutuş | Kalçayı **hafifçe** yükselt (zorlamadan) | süre durur, `bodyLine` uyarısı | Doğru pozisyonda süre işlemiyor |
| 10 | Calf raise `calf_raise` | Yerde, 1,5 m, **yandan**, ayaklar net görünür | 10 tekrar | Yarım yükselme | Düşük güven: kayıt amaçlı | Ayakta dururken tekrar sayıyor (yanlış pozitif) |
| 11 | Ankle circles `ankle_circles` | Yerde, 1 m, önden | 20 sn | Ayağı salla (çevirmeden) | **Aynı tepki**: koç ayırt edemez; Guided kanıtı | – (beklenen sınırlama) |
| 12 | Wall sit `wall_sit` | Bel hizası, 2 m, **yandan** | 20 sn | Biraz yüksel | süre durur | Doğru pozisyonda süre işlemiyor |
| 13 | Jumping jack `jumping_jack` | Göğüs hizası, 2,5–3 m, önden, baştan ayağa | 15 tekrar | Kolları yarım kaldır | kısmi | Hızda tekrar kaçırma > %10 |

Tehlikeli ya da ağrı yaratabilecek hatalı hareketleri **yapma**. Bunlar (diz içe kapanması, bel çukuru, hızlı ağır kaldırma) §11.1-3'teki sentetik bozulmayla test edilecek.

---

## 13. Önceliklendirilmiş geliştirme önerileri

**P0: iPhone'a ilk derleme (yeniden yazım değil)**
1. Mac'te §3.5. Derleme hatası olursa §3.3-1 (eski Swift klasörlerini hedeften çıkar).
2. Gizli debug paneli: metrikler, görünürlük, faz, tekrar, FPS, inference. Veri zaten `AnalyzerOutput` ve `LiveCoachController` içinde var; yalnızca bir katman eklemek gerekiyor.
3. iOS'ta `AVCaptureSessionWasInterrupted` ve `InterruptionEnded` dinlenmeli; Dart'ta `inactive` durumu ele alınmalı.

**P1: Doğrulanabilirlik**
4. Yerel landmark kaydı + tekrar oynatma testleri (§11.1). Bunlar olmadan hiçbir hareket doğrulanamaz.
5. Her aile için en az bir "beklenen tekrar sayısı" testi.
6. `CoachingMode` alanı: içerikte `camera.mode: full | rep | position | hold | guided`. Guided hareketlerde kamera rozeti ve koç düğmesi gösterilmez. Mimari buna hazır: `CoachTier` zaten benzer bir ayrım yapıyor; bunu içerikten zorlamak gerekiyor.

**P2: Doğruluk**
7. Kural bazlı nokta görünürlüğü: her `FaultRule` kendi noktalarını bildirsin. Nokta zayıfsa yalnızca o kural kapansın, tekrar sayımı sürsün. Kamera açısı uygunsuzsa da yalnızca açıya bağlı kurallar kapansın.
8. Aykırı değer reddi: noktanın bir karede gövde boyunun %X'inden fazla sıçraması → o kare yok sayılır. Bir de anatomik tutarlılık kontrolü: uzuv boyu kalibrasyondan %25'ten fazla saparsa sol/sağ takası ya da yanlış nokta şüphesi.
9. Kişi kilidi: kalibrasyondaki gövde boyutu ve merkezinden çok sapan kişide izleme durdurulsun.
10. Tek taraflı hareketlerde taraf değişiminde analizör yeniden kurulsun ve yeniden kalibre edilsin.
11. Yavaş tekrar (`maxRepMs` aşımı) ve olumlu "düzeldi" geri bildirimi; tekrar sesi form cümlesini kesmesin.
12. Kişisel açıklık: ilk seanslarda kişinin rahat açıklığı kaydedilsin ve hedef ona göre ölçeklensin.

**P3: Temizlik (iPhone derlemesi geçtikten sonra, onayınla)**
13. Ölü kodun kaldırılması: eski Java Activity'ler, ML Kit demo sınıfları, `OneEuroFilter.kt`, iOS `ExerciseCoaching/` ve `PoseDetection/`, `lib/features/ai_fitness` ekranları.
14. `Info.plist` kamera açıklamasının düzeltilmesi.

**Exercise Journey V2 bağlantısı (ileride, yalnızca doğrulanmış hareketlerde):**
- Bugün kamera verisi V2'ye girmiyor (§1.4). `PerfSource.camera` ve "kamera yalnızca doğrulanmış harekette karar verisi olur" kuralı modelde hazır.
- İleride doğrulanmış hareketlerde gerçek tamamlanan tekrar `done` alanına girebilir. ROM eğilimi ve kısmi tekrar oranı ilerleme göstergesi olabilir.
- Bu veriler **yalnızca önerici** olmalı: zorluk artışı yine kullanıcının efor bildirimi ve ağrı kurallarıyla birlikte karar verir. Tek başına kamera verisi seviye atlatmaz. Klinik karar için kullanılmaz.

---

## 14. Senden bilgi veya karar beklediğim konular

1. **Koç seans özetinin hesap yedeğine gitmesi.** `CoachHistory` (tekrar, ROM, form hata sayıları) `users/{uid}/evenly/coach` altında yedekleniyor. Daha önce "sağlık verisi hesapta tutulmasın" demiştin. ROM ve form hataları hareket ölçümü; bunların da yedekten çıkarılmasını ister misin? Henüz değiştirmedim.
2. **Ölü kodun silinmesi** (§4, §13-P3): iPhone derlemesi geçtikten sonra mı, yoksa derleme riski için önce mi?
3. **Guided'a alınacak hareketler** (§8): listeyi klinik açıdan onaylıyor musun? Özellikle `chin_tuck`, `calf_raise` ve `neck_rotation`.
4. **Doğrulama ölçütleri** (§11.2): eşikler ve kişi sayısı senin için uygun mu?
5. **Mac ve iPhone bilgisi**: macOS, Xcode ve iPhone modeli ile iOS sürümü. Gereksinim tablosunu buna göre kesinleştiririm.
6. **Kayıtlı landmark ile test**: debug derlemesinde, görüntü olmadan, yalnızca sayısal landmark kaydını cihazda tutup senin paylaşmana bırakan bir kayıt özelliği eklememi onaylıyor musun?
