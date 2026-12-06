# Evenly AI Hareket Koçu — Mimari

> Durum: **kod yazıldı, otomatik testlerden geçti, APK derlendi. Gerçek cihazda TEST EDİLMEDİ.**
> "Yazıldı" ile "çalıştığı doğrulandı" farklıdır; bu belgede ikisi ayrı işaretlenmiştir.

## 1. Özet karar

| Katman | Nerede | Neden |
|---|---|---|
| Kamera (CameraX) + önizleme | Native Android (Kotlin) | Flutter kamera eklentileriyle yaşanan performans sorunlarını tekrarlamamak; kareler Dart'a kopyalanmaz. |
| Poz algılama (ML Kit Pose, akış modu) | Native | Model native SDK; görüntü cihazdan çıkmaz. |
| Landmark aktarımı | EventChannel, kare başına tek `Float64List` (138 sayı ≈ 1,1 KB) | Görüntü değil yalnızca 33 nokta taşınır. |
| Değerlendirme (filtre, açı, faz, tekrar, hata, ipucu, özet) | **Ortak Dart motoru** `lib/features/coach/engine/` | Android ve iOS aynı kuralları kullanır; mantık bir kez yazılır, deterministik testlenir. |
| UI (iskelet, sayaç, ipuçları, sonuç) | Flutter | |

Native→Dart mesaj boyutu küçük olduğu için kanal maliyeti, kare işleme (ML Kit çıkarımı ~ onlarca ms) yanında ihmal edilebilir **olmalı** — bu bir tahmindir, cihazda ölçülmeli (bkz. §6).

## 2. Akış

```
CameraX Preview ──► SurfaceTexture ──► Flutter Texture (GPU, kopya yok)
CameraX ImageAnalysis (KEEP_ONLY_LATEST, ~480×640, YUV)
   └─► ML Kit PoseDetector (STREAM_MODE, base model)
         └─► pack(): [v=1, tMs, w, h, flags, found, x,y,z,v ×33]
               └─► EventChannel "com.breathflow.app/evenly_pose_frames"
                     └─► MethodChannelPoseSource.parseEvent → PoseFrame.decode
                           └─► LiveCoachController → MovementAnalyzer.process
                                 └─► AnalyzerOutput (durum, tekrar, ipucu, iskelet)
                                       └─► LiveCoachScreen / CoachResultScreen / CoachHistory
```

Kontrol: MethodChannel `com.breathflow.app/evenly_pose` → `start {lens, accurate}` → `{textureId, front}`, `stop`.

### Dosyalar
- Native: `android/app/src/main/kotlin/com/example/breathe_flow/evenly/EvenlyPoseCamera.kt` (paket `com.breathflow.app.evenly`), `MainActivity.kt` (kayıt + `cleanUpFlutterEngine` ile serbest bırakma).
- Dart köprü: `lib/features/coach/platform/pose_stream.dart`
- Denetleyici: `lib/features/coach/application/live_coach_controller.dart`
- Geçmiş: `lib/features/coach/application/coach_history.dart` (yalnız cihazda, SharedPreferences, en çok 100 kayıt)
- Motor: `lib/features/coach/engine/*` — bkz. `MOVEMENT_RULES.md`
- UI: `lib/features/coach/ui/live_coach_screen.dart`, `coach_result_screen.dart`, `coach_launcher.dart`

## 3. Veri sözleşmesi (v1)

| İndeks | Anlam |
|---|---|
| 0 | protokol sürümü (=1). Farklıysa kare reddedilir. |
| 1 | zaman damgası (ms) — **kameranın** `imageInfo.timestamp` değeri; duvar saati değil |
| 2, 3 | dik (rotasyonu düzeltilmiş) analiz görüntüsünün genişlik/yüksekliği (px) |
| 4 | bayraklar; bit0 = ön kamera |
| 5 | 1 = poz bulundu, 0 = bulunamadı (dizi 6 elemanla biter) |
| 6.. | 33 × (x px, y px, z, inFrameLikelihood); ML Kit/BlazePose sırası, sol/sağ **anatomik** |

- x,y **aynalanmamış** görüntüdedir. Ön kamerada ayna görüntüsü yalnızca ekranda (önizleme + iskelet aynı dönüşümle) uygulanır; motor anatomik sol/sağ ile çalışır.
- Dart tarafı koordinatları **yüksekliğe** böler (x: 0..en/boy, y: 0..1), böylece açılar bozulmaz.
- `inFrameLikelihood` bir **doğruluk ölçüsü değildir**; motor bunu yalnızca "nokta güvenilir mi" eşiği için kullanır ve kullanıcıya yüzde olarak göstermez.
- Sözleşme testleri: `test/coach/live_controller_test.dart` (Kotlin `pack()` düzeni Dart'ta birebir üretilip çözülür).

## 4. Eski koddan neler kaldı / değişti

### 4.1 Google ML Kit örnek kodu (Apache 2.0) — korunuyor
`android/app/src/main/java/com/breathflow/app/` altındaki `BitmapUtils`, `CameraSource*`, `GraphicOverlay`, `VisionProcessorBase`, `CameraXLivePreviewActivity`, `posedetector/*`, `preference/PreferenceUtils`, `ScopedExecutor`, `VisionImageProcessor`, `FrameMetadata`, `CameraImageGraphic`, `InferenceInfoGraphic` dosyaları Google'ın ML Kit vision-quickstart örneğinden uyarlanmıştır. **Lisans başlıkları dosyalarda duruyor ve silinmedi.** Mağaza sürümünden önce uygulama içi "Açık kaynak lisansları" ekranına Apache 2.0 bildirimi eklenmeli (bkz. §7).

Yeni `EvenlyPoseCamera.kt` bu örnek koddan kopyalanmadı; CameraX ve ML Kit genel API'leriyle yazıldı.

### 4.2 Kullanıcının kendi `exercise_coaching` kodu — referans olarak korunuyor, yeni akıştan açılmıyor

Bulunan sorunlar:

| # | Sorun | Etki | Durum |
|---|---|---|---|
| 1 | `MainActivity` bir `ExerciseCoachProcessor` (EventChannel'a bağlı) oluşturuyor; `ExerciseCoachingActivity` **ikinci bir** `ExerciseCoachProcessor(this, null)` oluşturup statik adaptöre bağlıyor. | Asıl analiz sonuçları Flutter'a hiç ulaşmıyor; Flutter'daki işlemci kare almıyor. | Yeni akışta tek kaynak var (`EvenlyPoseCamera`). Eski kod değiştirilmedi. |
| 2 | `defaultEvaluation()` `Math.random()` ile tekrar sayıyor ve rastgele "doğruluk" (0,5–1,0) gönderiyordu. | Ölçülmemiş veri ölçülmüş gibi gösteriliyordu. | **Devre dışı bırakıldı** (gövde boş; açıklama yorumda). |
| 3 | `NeckSideBendAnalyzer` sabit "accuracy" değerleri (0,3–0,9) üretiyor. | Sahte skor. | Yeni motorda doğruluk yüzdesi yok; yalnız ölçülen açı/tekrar/hata. |
| 4 | Zamanlama `System.currentTimeMillis()`; EMA kare sayısına bağlı (zamandan bağımsız). | FPS değişince davranış değişir. | Yeni motor kamera zaman damgası + zaman sabitli EMA (`α = 1 − e^(−dt/τ)`). |
| 5 | 150 ms kısma (≈7 FPS). | Hızlı hareketlerde faz kaçırma. | Yeni yol kısma yapmaz; KEEP_ONLY_LATEST + "meşgulken kareyi bırak". |
| 6 | Sağ/sol işareti aynalamaya bağlı. | Ön/arka kamerada taraf karışır. | Yeni sözleşme anatomik ve aynalanmamış. |
| 7 | z = 0 eşlemesi, kompansasyon kontrolü yok. | — | Yeni spec'lerde omuz kaldırma / baş çevirme kontrolleri var. |

Eski Flutter ekranları (`lib/features/ai_fitness/...` — `PositioningGuideScreen`, `fitness_exercise_screen`, `native_pose_bridge`) kodda duruyor; Evenly kabuğundan artık açılmıyor. Yeni analizörler cihazda doğrulanınca kaldırılabilirler (karar kullanıcıda).

## 5. Yaşam döngüsü ve kaynaklar
- Kamera `MainActivity`'nin `Lifecycle`'ına bağlanır; ayrıca ekran kapanınca `stop()` → `unbindAll`, dedektör `close()`, executor `shutdown`, Surface/Texture `release`.
- Uygulama arka plana geçince `LiveCoachScreen` kamerayı durdurur, dönünce yeniden başlatır.
- `ImageProxy` her durumda (başarı/hata/atlanan kare) kapatılır.
- Ekran açık kalır (`wakelock_plus`) ve çıkışta kapatılır.
- Motor kare kaybını `lostAfterMs` (700 ms) ile ele alır; 2 sn hiç olay gelmezse UI "kamera durdu" uyarısı gösterir.

## 6. Cihazda ölçülmesi / doğrulanması gerekenler (yapılmadı)
1. **Önizleme yönü ve aynası**: `TransformationInfo.rotationDegrees` ile `RotatedBox` + ön kamerada yatay ayna. Farklı üreticilerde (Samsung, Xiaomi, Pixel) iskeletin vücutla örtüştüğü kontrol edilmeli.
2. **Önizleme ve analiz en/boy oranı**: ikisi de 480×640 hedefli; cihaz farklı çözünürlük seçerse iskelet kayabilir. Gerekirse önizleme, analiz görüntüsünün kırpmasına göre hizalanmalı.
3. **FPS ve gecikme**: `stats` olayı ile ölçülen fps/inferenceMs kaydedilmeli (en az 3 cihaz, düşük/orta/üst segment). Hedef (doğrulanmamış): ≥15 FPS, çıkarım <60 ms.
4. **Isınma ve pil**: 10 dk seans sonrası sıcaklık ve FPS düşüşü.
5. **Taban vs. doğru (accurate) model**: şu an taban model; yandan squat için accurate model gerekebilir.
6. **Bellek**: 10 dk seans boyunca sabit kalmalı (sızıntı yok).
7. **Kamera izni reddi / kalıcı ret** akışları.
8. **iOS**: native kaynak henüz yok. Aynı sözleşmeyle (AVFoundation + ML Kit iOS veya Vision) yazılmalı; motor ve UI değişmeden çalışır. İçerikte iOS platformu işaretlenmediği için hareketler iOS'ta görünmez.

## 7. Açık konular
- Uygulama içi açık kaynak lisans ekranı (Apache 2.0 — Google ML Kit örnekleri; OFL — Manrope).
- `MainActivity.kt` dosyası `kotlin/com/example/breathe_flow/` klasöründe ama paketi `com.breathflow.app` (Kotlin bunu derler; düzen için ileride taşınabilir).
- Ön/yan görünüm otomatik algılama eşikleri (`facingFront` 0,22; `facingSide` 0,45) sentetik veriye göre seçildi; gerçek kayıtlarla ayarlanmalı.
