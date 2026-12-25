# Poz algılama modelleri: karşılaştırma ve yol haritası

Tarih: 2026-12-12, MediaPipe eklendi 2026-12-25. Varsayılan model değişmedi: ML Kit Base.

## 1. Mevcut mimari: sağlayıcı ve motor ayrı

```
[native kamera + poz sağlayıcı]  →  PoseFrame (33 nokta, anatomik sol/sağ, 2B normalize)
        ML Kit Base / Accurate          ↓
        MediaPipe Full / Heavy     PoseGuard → PoseFilter → MovementAnalyzer → RepDetector
                                         (ortak Dart motoru; platformdan ve modelden bağımsız)
```

- **Sağlayıcı arayüzü.** `PoseSource` (`lib/features/coach/platform/pose_stream.dart`) ve `PoseModel` (`mlkit-base`, `mlkit-accurate`, `mediapipe-full`, `mediapipe-heavy`).
- **Ortak çıktı.** Her sağlayıcı aynı native v1 dizisini üretir (`[sürüm, t, w, h, bayrak, bulundu, 33×(x,y,z,v)]`).
  - Egzersiz tanımları (`specs/`) ve motor model değişince yeniden yazılmaz.
- **Model seçimi.** Profil → Kamera koçu · geliştirici: ML Kit Base (varsayılan), ML Kit Accurate, MediaPipe Full, MediaPipe Heavy.
  - Seçim kameralı **bütün** hareketlerde geçerlidir: tek hareket denemesi ve antrenman (25 Aralık 2026'ya kadar antrenman ekranı seçimi okumuyor, hep Base açıyordu).
  - Menü her derlemede vardır ama gizlidir: Profil → Uygulama hakkında → sürüme 7 dokunuş. Debug derlemede ve `--dart-define=EVENLY_DEV_TOOLS=true` ile doğrudan açıktır.
  - Varsayılan dışı model seçiliyken kamera görüntüsünün köşesinde çalışan model, kare hızı ve süre yazar. İstenen model açılamazsa ML Kit Base ile sürer ve köşede "açılamadı" yazar.
- **MediaPipe (deneysel, 25 Aralık 2026).** Pose Landmarker 0.10.35; Android `tasks-vision`, iOS `MediaPipeTasksVision` podu.
  - Aynı 33 nokta ve sıra; motor ve hareket tanımları değişmedi.
  - Model dosyası uygulamada ve depoda değildir: menüde dokununca Google'ın deposundan bir kez iner (Full 9 MB, Heavy 31 MB), SHA-256 ile denetlenir (`pose_model_store.dart`).
  - `v` olarak `presence` kullanılır, `visibility` değil. Hareket fotoğraflarında ölçüldü: vücudun arkasında kalan dirsek ve dizde `visibility` 0,1'in altına iniyor, `presence` 1,0 kalıyor; kadraj dışında `presence` düşüyor. Yani ML Kit `inFrameLikelihood`'un karşılığı `presence`.
  - Video kipi, tek kişi, yalnız CPU (ML Kit'in GPU seçimi Samsung A26'da çökmüştü). Yavaş kalırsa sıradaki deneme GPU.
  - Kalçadan metre cinsinden 3B noktalar (`worldLandmarks`) da gelir; motor şimdilik kullanmıyor.
  - iOS: 1.x sürümleri yalnız Swift Package Manager ile sürüyor; CocoaPods'taki son kullanımdan kalkmamış sürüm 0.10.35. ML Kit ile bağlanan tek ortak güçlü sembol `farmhash`; ML Kit tarafındaki nesneyi isteyen yok, bu yüzden bağlama çakışması beklenmiyor. `pod install` burada çalıştırıldı (74 pod, hatasız). **Mac'te derlenmedi, telefonda denenmedi.**
  - Android: paket ortak protobuf kütüphanesini 3.25'ten 4.26.1'e yükseltir. Firestore'un ona yaptığı 10.480 çağrının hepsi yeni sürümde var ve kayıtlar aynı baytları üretiyor (25 Aralık'ta denetlendi). Uygulama yaklaşık 10 MB büyür.
  - Android'de paket, ML Kit gibi Google'a kullanım ve hız istatistiği gönderir (görüntü değil). Varsayılan model olursa gizlilik metni ve mağaza beyanı gözden geçirilmeli.

## 2. Karşılaştırma

Kaynaklar resmi belgeler ve yayımlanmış makalelerdir. Kaynaklarda bulunamayan sayılar için "ölçülmeli" yazıldı; tahmin yazılmadı.

| | ML Kit Base | ML Kit Accurate | MediaPipe Lite / Full / Heavy | Apple Vision 3D Body Pose | RTMPose / RTMW | Özel Core ML / LiteRT |
|---|---|---|---|---|---|---|
| Nokta sayısı | 33 (BlazePose) | 33 | 33 + segmentasyon maskesi (isteğe bağlı) | 17 eklem (3B, metre) | RTMPose: 17 (COCO) · RTMW: 133 (tüm vücut: el, yüz, ayak) | Tasarıma bağlı |
| 3B | z göreli (derinlik tahmini, zayıf) | aynı | "world landmarks" (metre, kalça merkezli) | Evet: metre, kök eklem; uygunsa derinlik verisi kullanır | 2B (RTMW 2B; 3B ayrı modeller) | Tasarıma bağlı |
| Model girişi | belirtilmemiş | belirtilmemiş | 224×224 dedektör + 256×256 landmark; MobileNetV2 benzeri | belirtilmemiş | 256×192 vb. | — |
| Hız | Base daha küçük ve hızlı (resmi). ms değeri yayımlanmamış → ölçülmeli | Daha yavaş (resmi) → ölçülmeli | Lite > Full > Heavy. Resmi ms tablosu bulunamadı → ölçülmeli | Yayımlanmamış → ölçülmeli | RTMPose-s: Snapdragon 865'te 70+ FPS (makale). Yeni Qualcomm NPU'larda ~1 ms (AI Hub) | — |
| Uygulama boyutu | iOS en fazla 29,6 MB (resmi) | iOS en fazla 33,2 MB (resmi) | .task dosyası + Tasks kütüphanesi | Sistemde (0 MB) | ONNX/TFLite birkaç MB–onlarca MB | — |
| Küçük eklem hareketi (bilek, ayak bileği, çene) | zayıf | biraz daha iyi olabilir | Heavy daha iyi olabilir | 17 eklemde el ve ayak ucu yok | RTMW: el ve ayak noktaları var; en umut verici | — |
| Yerde egzersiz, örtüşme | orta; yan yatışta sol/sağ karışması görülür | orta | Heavy daha dayanıklı olabilir | belirsiz | COCO verisinde iyi | — |
| Çok kişi | tek kişi (stream modu en belirgin kişiyi izler) | tek | `numPoses` ile çok kişi | çok kişi | çok kişi (dedektörle) | — |
| Platform | Android + iOS | Android + iOS | Android + iOS + Web | Yalnız Apple (iOS 17+) | Kendi dönüşümümüz (ONNX → Core ML / LiteRT) | Kendi |
| Lisans | ML Kit Şartları (ücretsiz, ticari kullanım serbest) | aynı | Apache 2.0 | Apple SDK | Kaynak Apache 2.0. Qualcomm'un derlenmiş dosyaları ayrı lisanslı | Bizim |
| Dart motoruyla uyum | doğrudan | doğrudan | doğrudan (aynı 33 nokta) | eşleme gerekir (17→33; eksik noktalar NaN) | eşleme gerekir (COCO 17 / 133 → 33) | tasarımla |

**Not: ML Kit'in yüz şartı.** ML Kit pozu, kişinin yüzü görünür olduğunda en iyi algılar. Arkası dönük ya da yüzüstü yatan kişi kaybolabilir. Bu yüzden yerde yapılan bazı hareketlerde (yüzüstü) kamera açısı yönergesi önemlidir.

## 3. Öneri ve sıra

1. **Şimdi: ML Kit Base varsayılan kalır.** Geliştirici modunda aynı hareket Base ve Accurate ile kaydedilir. Karar, aşağıdaki ölçütlerle verilir; yalnızca "daha yeni model" olması karar için yeterli değildir.
2. **Eklendi, telefonda karşılaştırılacak: MediaPipe Full / Heavy.** Uyum maliyeti en düşük seçenektir (aynı 33 nokta). Yerde yapılan ve örtüşmeli hareketlerde kayıtla karşılaştırılır.
3. **Küçük eklem hareketleri: RTMW değerlendirilir.** Bilek, ayak bileği ve parmak hareketlerine en uygun aday budur. Gerekenler: 133 → anatomik eşleme ve Core ML / LiteRT dönüşümü. Bu hareketler bu yüzden şimdilik Guided'da.
4. **Apple Vision 3D:** Yalnızca iOS'ta çalışır ve el ile ayak ucu noktası yoktur. Ortak motorla platform farkı yaratır. Ancak derinlik açıları (diz valgusu gibi) için ikinci bir sinyal olarak değerlendirilebilir.

## 4. Benchmark planı (aynı görüntü, farklı model)

Kamera görüntüsü kullanıcıdan alınmaz ve kaydedilmez. Benchmark yalnızca geliştiricinin kendi rızasıyla çektiği test videolarıyla yapılır.

- **A) Cihazda A/B: hazır.**
  - Geliştirici modunda model seçilir ve landmark kaydı açılır.
  - Aynı hareket aynı kişiyle iki kez kaydedilir.
  - Seans sonunda gerçek tekrar sayısı girilir; dosyanın `footer.truth` alanına yazılır.
  - `dart run tool/coach/replay.dart <klasör>` dosya başına şunları verir: gerçek / kayıttaki motor / şimdiki motor tekrar sayısı, ret nedenleri, toplam yanlış pozitif ve negatif.
- **B) Aynı video, farklı model: planlandı.**
  - Geliştirici test videolarını (`.mov`) cihaza kopyalar.
  - Geliştirici modunda "videodan kayıt" seçeneği, kareleri sırayla Base, Accurate ve (eklenince) MediaPipe'a verir.
  - Her model için aynı JSONL biçiminde ayrı kayıt üretilir. Görüntü dosyası uygulamaya gönderilmez.
  - Masaüstü alternatifi: MediaPipe Python ile aynı videodan JSONL üretilir. ML Kit masaüstünde çalışmaz.
- **Ölçütler (her model için):**
  - Tekrar sayım doğruluğu: yanlış pozitif ve yanlış negatif.
  - Takip kapsamı: `coverage`.
  - Sıçrama sayısı: `jumpHeld` olayı.
  - Anatomik tutarsızlık sayısı: `inconsistent` olayı.
  - Sol/sağ düzeltme sayısı: `lrSwapFixed` olayı.
  - Kişi değişimi şüphesi: `personSuspect` olayı.
  - FPS ve çıkarım süresi: `stats` satırları.
  - Isınma ve batarya: 10 dakikalık seansın başında ve sonunda iOS pil yüzdesi ve termal durum; elle not edilir.
- **Karar kuralı:** Yeni model, aynı cihazda ve aynı hareket setinde tekrar doğruluğunu artırmalı. Bunu yaparken FPS ≥ 15 ve çıkarım süresi ≤ 60 ms kalmalı. Varsayılan model, her iki platformda ölçülmeden değişmez.

## 5. Kendi hareket sınıflandırma modelimiz (araştırma)

- **Girdi.** Yalnızca landmark zaman serileri: kayıt dosyaları zaten bu biçimde. Gövde boyuyla normalize, kalça merkezli, sol/sağ anatomik.
- **Görevler.**
  1. Hangi egzersiz yapılıyor.
  2. Tekrar aşaması (rest / toTarget / atTarget / returning).
  3. Kompansasyon sınıfları: gövde öne eğilmesi, diz içe çöküşü, omuz kaldırma.
- **Mimari adayları.** Küçük 1B evrişim ya da TCN, ya da GRU. Pencere 2–4 sn; parametre sayısı 50 bin–500 bin. Telefonda Core ML / LiteRT ile < 2 ms.
- **Veri.**
  - Geliştirici kayıtları, uzman etiketleri (fizyoterapist) ve gerçek sayım.
  - Kişi başına bölünmüş eğitim ve test (aynı kişi iki tarafta olmamalı).
  - En az onlarca kişi ve farklı cihazlar gerekir.
- **İlk hedef: kural motorunu değiştirmemek.** Model yalnızca ikinci görüş verir. Kural ile model ayrıştığında olay kaydedilir ve uzman inceler.
- **Sunucu.** Yalnızca cihazda makul çalışamayan işler için düşünülür. Landmark bile sunucuya gönderilmez; açık rıza ve ayrı bir karar gerekir.

## Kaynaklar

- [ML Kit Pose Detection (iOS)](https://developers.google.com/ml-kit/vision/pose-detection/ios), [AccuratePoseDetectorOptions](https://developers.google.com/ml-kit/reference/swift/mlkitposedetectionaccurate/api/reference/Classes/AccuratePoseDetectorOptions), [PoseDetectorOptions](https://developers.google.com/ml-kit/reference/swift/mlkitposedetection/api/reference/Classes/PoseDetectorOptions), [Android](https://developers.google.com/ml-kit/vision/pose-detection/android)
- [MediaPipe Pose Landmarker](https://developers.google.com/edge/mediapipe/solutions/vision/pose_landmarker)
- [Apple VNDetectHumanBodyPose3DRequest](https://developer.apple.com/documentation/vision/vndetecthumanbodypose3drequest), [WWDC23: Explore 3D body pose and person segmentation](https://developer.apple.com/videos/play/wwdc2023/111241/)
- [RTMPose (arXiv 2303.07399)](https://arxiv.org/abs/2303.07399), [Qualcomm AI Hub: RTMPose-Body2d](https://aihub.qualcomm.com/mobile/models/rtmpose_body2d), [Hugging Face model kartı](https://huggingface.co/qualcomm/RTMPose_Body2d)
