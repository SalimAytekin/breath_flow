# iOS kamera köprüsü (AI koç)

**Durum:** Yazıldı, **derlenmedi ve cihazda denenmedi** (geliştirme ortamında Mac yok).
Uygulamada kapalı: `CoachLauncher.iosBridgeEnabled = false`. Kapalıyken iPhone'da seanslar
kamerasız açılır, koç görünmez; uygulamanın geri kalanı etkilenmez.

## Ne yapıyor
`ios/Runner/Evenly/EvenlyPoseCamera.swift`, Android'deki `EvenlyPoseCamera.kt`'nin karşılığı:

| | Android | iOS |
|---|---|---|
| Kanal | `com.breathflow.app/evenly_pose` (+ `_frames`) | aynı |
| Önizleme görünümü | `AndroidView` `evenly_pose_preview` | `UiKitView` aynı ad |
| Kamera | CameraX, 480×640 | AVCaptureSession `vga640x480`, portre, aynasız |
| Poz | ML Kit Pose (akış) | ML Kit Pose (`results(in:)`, akış) |
| Veri | `[1, t, w, h, ön, bulundu, 33×(x,y,z,v)]` | aynı (`Float64List`) |
| Kamera yoksa | diğer kameraya geçer | aynı |

Değerlendirme (sayım, form, tutuş) tamamen Dart motorunda; iOS'a özel kural yok.
Görüntüler cihazdan çıkmaz.

## Mac'te ilk deneme
1. `flutter pub get`, sonra `cd ios && pod install` (ML Kit podları Podfile'da zaten var).
2. `open ios/Runner.xcworkspace` → Signing'de kendi ekibini seç.
3. `lib/features/coach/ui/coach_launcher.dart` içinde `iosBridgeEnabled = true`.
4. iPhone'u bağla: `flutter run -d <iphone>`.
5. Kontrol listesi:
   - Kamera izni soruluyor mu (Info.plist'te `NSCameraUsageDescription` var).
   - Önizleme dik ve ön kamerada ayna gibi mi; iskelet vücudun üstüne oturuyor mu.
   - Sağ kolu kaldırınca koç "sağ" diyor mu (veri aynasız gitmeli).
   - Squat'ta tekrar sayılıyor mu; fps (debug) 15+ mı.
6. Derleme hatası olursa büyük olasılıkla ML Kit Swift API adları (`PoseLandmarkType`,
   `results(in:)`) veya `project.pbxproj`'a elle eklenen dosya girişidir: Xcode'da dosyayı
   Runner hedefinden çıkarıp yeniden eklemek yeterli.
