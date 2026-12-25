# Mağazaya çıkış kontrol listesi (2026-12-10)

Durum: kod `feat/journey` dalında. Sürüm `1.1.2+10` (pubspec). Android önce.

## A. Yayını engelleyenler (bunlar olmadan çıkılmaz)
1. ~~**Firestore kuralları (güvenlik açığı)**~~ **Kapatıldı 2026-12-10** (premium yalnız Google Play; kurallar deploy edildi). Eski not: kullanıcı kendini premium yapabiliyor. Önerilen kurallar
   `firebase/proposed/`, sunucu doğrulaması `functions/` hazır; canlıya alınmadı. Sıra:
   `docs/security/SECURITY_REVIEW.md` §4. **Onayın gerekiyor.**
2. **Gerçek cihaz testi:** kamera koçu (seans içi dahil), ödeme ekranı, sesli rehber, bildirimler
   (`docs/PROGRESS.md` §10). Emülatörün kamerası algılama için yetersiz.
3. **Satın alma:** Play Console'da abonelik ürünleri, test hesabıyla satın alma/geri yükleme denemesi.
4. **Gizlilik politikası:** reklamsız sürüm metni `breathflow-privacy` reposunda `no-ads` dalında
   bekliyor; yayınla birlikte canlıya alınmalı. Kamera: görüntüler cihazdan çıkmıyor, bu yazmalı;
   gelişim fotoğrafları da yalnız telefonda durur (YAPILACAKLAR 7b).
5. **Ön plan hizmeti beyanı (yeni, 2026-12-25):** Uygulama içeriği → Ön plan hizmeti izinleri → *Medya oynatma*.
   Kullanım: uyku ve ortam sesleri ekran kapalıyken de çalar. Kısa bir ekran videosu istenir (ses aç → ekranı kilitle → bildirim).
6. **Play Console formları:** Veri güvenliği (hesap, sağlık/fitness verisi, kilo yalnız cihazda,
   Analytics, Crashlytics), içerik derecelendirme, hedef kitle, sağlık uygulaması beyanı, hesap silme
   bağlantısı (uygulama içinde var; web adresi de istenir).
7. **Mağaza sayfası:** "Evenly: Move & Breathe" başlığı, kısa/uzun açıklama (TR+EN, iddia politikasına
   uygun: tedavi/ağrı iddiası yok, koç "beta"), ekran görüntüleri, özellik görseli, ikon. Marka araştırması
   yapılmadı.
8. **İçerik:** 42 görsel commit edilmedi; `dumbbell_calf_raise` yeni görseli bekleniyor. 73 hareket
   fizyo onayı bekliyor (48 onaylı).

## B. Güçlü öneri (çıkmadan yapılmalı)
- Seans başı genel "kırmızı bayrak" güvenlik metni (fizyo kararı).
- Kullanım koşullarının İngilizcesi yok (`assets/legal/terms_of_use_tr.md` var, `_en` yok).
- ~~Açık kaynak lisansları ekranı~~ eklendi (Profil → Hakkında, 2026-12-25). ML Kit örnek kodunun Apache 2.0 notu ayrıca eklenebilir.
- Koç eşikleri fizyo incelemesi (`docs/coach/FAMILY_RULES.md`).

## C. iOS (ayrı tur, Mac gerekir)
- Derleme ve yükleme yalnız Mac/Xcode ile; koç köprüsü derlenmedi (`docs/coach/IOS_BRIDGE.md`).
- **Apple ile giriş** zorunlu (Google ile giriş sunulduğu için, App Store kuralı 4.8) — yok.
- Bundle kimliği uyuşmuyor: Xcode `com.ios.breatheFlow`, Firebase `com.example.breatheFlow`.
- App Store Connect: abonelikler, gizlilik etiketleri, inceleme notu (kamera kullanımı).

## D. Hazır olanlar
- Release imzası: `android/key.properties` + `upload-keystore.jks` yerelde (repoda değil).
- `applicationId com.breatheflow.app`, Firebase Android eşleşiyor; targetSdk 36, minSdk 24.
- Geliştirici düğmeleri yalnız debug'da görünüyor; reklam ve Advertising ID kaldırıldı.
- Hesap silme uygulama içinde var; hassas veriler Analytics'e gitmiyor.
