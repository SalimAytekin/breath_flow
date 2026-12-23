# Evenly · genel kalite denetimi (Aşama 12)

Bütün görüntüler ve ölçümler Flutter test motorundandır; **gerçek cihaz ölçümü değildir**.

## Ekran ölçüsü, yazı ölçeği ve dil taraması

103 ekran durumu, her biri tek ekran ve sonuna kadar kaydırılmış uzun hâliyle. Taşma, istisna ya da
ekranda kalan çeviri anahtarı testi düşürür.

| Ölçü | 1.0 | 1.3 | 1.5 | 2.0 |
|---|---|---|---|---|
| 320×640 | TR temiz | TR, EN, DE, ES temiz | DE temiz | DE: 1 taşma, 3 durum çizilemedi |
| 360×800 | EN temiz | DE, ES temiz | TR temiz | TR temiz |
| 390×844 | DE temiz | ES temiz | – | – |
| 412×915 | TR temiz | DE temiz | – | – |
| 430×932 | ES temiz | EN temiz | – | – |

"–" ve tabloda adı geçmeyen dil: o bileşim koşulmadı. 320×640'ta DE ve ES 1.3 yalnız tek ekran hâliyle koşuldu.
2.0 / DE / 320×640: Bugün ekranında 4 piksellik taşma var. Seans ayrıntısı ve tanışmanın 6–7. adımlarını
çizim aracı bu ölçekte açamadı; bu üç durumun 2.0 sonucu bilinmiyor.

### Yazı ölçeği sınırı

`main.dart` telefonun yazı boyutunu **0.8–1.3** arasında tutar; 1.5 ve 2.0 isteyen kullanıcı bugün 1.3 görür.
Tarama 1.5'te taşma bulmadı. **Öneri:** sınırı 1.5'e çıkarmak görme güçlüğü olanlara yarar sağlar.
Onaylı ana ekranların görünümünü de etkilediği için uygulanmadı, karar senin.

## Kontrol listesi

| Konu | Sonuç |
|---|---|
| Klavye | 14 ekran durumu 280 dp klavyeyle, DE 320×640 ×1.3 ve TR 360×800: taşma yok. Uzun pencerede alan ve düğmeler klavyenin üstünde kalıyor (yeni test) |
| Üst başlık | **Düzeltildi:** kaydırınca metin başlığın altından okunur geçiyordu |
| Uzun hareket adları | **Düzeltildi:** dar satırda kelime ortasından bölünüyordu |
| Tarih ve sayı | **Düzeltildi:** her dilde Türkçe sırayla yazılıyordu ("23 Dezember 2026 Mittwoch"); kilo "81.2" yerine Türkçede "81,2" |
| Hareketi azalt | **Düzeltildi:** sekme tanıtımındaki metin girişi ve sayfa kayması ayarı dinlemiyordu |
| Çift dokunma | **Düzeltildi:** program başlatma düğmesi seansı iki kez açabilirdi |
| Dokunma alanı | Ortak düğmeler en az 44–48 dp |
| Ekran okuyucu | Yeni ekranlardaki simge düğmelerinin adı var; grafikler ve çayır değerlerini okur |
| Kontrast | Metin renkleri orman zemininde 6.8:1 – 8.9:1 (hesap; AA sınırı 4.5:1) |
| Blur | Güncel ekranlarda yalnız alt gezinme çubuğunda. Kamera ekranında yok |
| Görsel belleği | Büyük fotoğraf ve hareket görselleri kutu boyutunda çözülür |
| Boş, yüklenme, hata | Geçmiş, rüya, favori, içerik, kamera ve fiyat durumları çizildi |
| Geri tuşu | Tanışma, oynatıcı, özel seans, nefes ve pencereler testli |

## Testler

Tam takım (commit `af44a00`): 1786 test geçti, hata yok. `flutter analyze`: 431 eski uyarı; tek hata uygulama dışındaki
`tool/screenshots/capture_screens_test.dart` dosyasında (eski `CoachTab` adı).

## Platformlar

- **iOS:** Bulutta derlenemez (macOS gerekir). İzin açıklamaları yalnız Türkçe, "Google Play" metinleri iOS'a
  uygun değil (`LOCALIZATION_AUDIT.md`).
- **Android:** Hata ayıklama APK'sı (arm64) bulutta derlendi. İmza anahtarı burada olmadığı için yayın derlemesi (küçültme
  ve ProGuard dahil) denenmedi. Maven Central buluta hız sınırı uyguladığından yalnız bu makinede Google'ın aynası kullanıldı.

## Yayından önce kalanlar

1. Geçici `[PAUSE-DBG]` günlükleri (commit `6de414d`) cihaz doğrulamasından sonra geri alınacak.
2. iOS izin metinleri ve App Store ifadeleri.
3. DE ve ES sağlık metinlerinin uzman kontrolü.
4. `pubspec.yaml` olmayan üç klasörü listeliyor (`characters`, `onboarding`, `sleep_tracking`); derlemeye etkisi yok, uyarı veriyor.
5. Eski `ai_fitness` ekranları kodda duruyor ama kullanılmıyor; ayrı bir temizlikte silinebilir.
