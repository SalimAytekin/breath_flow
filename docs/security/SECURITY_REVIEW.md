# Güvenlik ve Backend İncelemesi

> **2026-12-10:** S1/S2 kapatıldı. Premium'un tek kaynağı Google Play (istemci Firestore premium kaydını okumaz/yazmaz) ve Firestore kuralları `breathe-flow-app`'e deploy edildi (emülatör testi 10/10). Sunucu doğrulaması (`functions/`) ve Storage kuralı (S6) hâlâ deploy edilmedi.
>
> **Önceki not:** Hiçbir şey deploy edilmedi. Canlı Firestore/Storage kuralları, üretim veritabanı, Play Console ve ödeme yapılandırması DEĞİŞTİRİLMEDİ. Aşağıdaki "önerilen" dosyalar yalnızca depoda durur; canlıya alma kararı ve sırası sende.

## 1. Bulgular (önem sırasıyla)

| # | Önem | Bulgu | Kanıt | Durum |
|---|---|---|---|---|
| S1 | **Kritik** | Giriş yapmış her kullanıcı `users/{uid}/premium/status` belgesine yazabiliyor; istemci bu belgeyi Google Play'den **öncelikli** sayıyor ("Firestore'da premium aktif → Google Play sorgusu atlanıyor"). Firestore REST API ile `isPremium: true` yazan herkes tüm cihazlarında kalıcı premium olur. | `firestore.rules` (premium alt koleksiyonu `allow read, write`), `lib/providers/premium_provider.dart` ~852-860 | Önerilen kural + sunucu doğrulaması yazıldı; **deploy bekliyor**. |
| S2 | **Kritik** | `users/{uid}` güncellemesinde `isPremium` / `premiumExpiryDate` korunmuyor; `premium_content` okuma kuralı bu alanlara bakıyor → kullanıcı kendini premium içeriğe yetkilendirebilir. | `firestore.rules` `allow update` ve `isActivePremiumUser()` | Önerilen kuralda bu alanlar istemciye kapalı; premium kontrolü sunucunun yazdığı belgeden. |
| S3 | Yüksek | Satın alma istemcide "purchased" durumuna göre etkinleştiriliyor; makbuz/token sunucuda doğrulanmıyor. | `lib/services/payment_service.dart` ~300-345 | `functions/` altında `verifyPlayPurchase` + RTDN yazıldı; istemci entegrasyonu bekliyor. |
| S4 | Yüksek | Premium durumu `SharedPreferences` (`is_premium_user`) içinde düz bool; root'lu cihazda değiştirilebilir. | `premium_provider.dart` | Sunucu belgesi tek doğruluk kaynağı olunca önbellek yalnız çevrimdışı kolaylık olmalı (süre sınırlı). |
| S5 | Orta | `setTestMode(true)` sürüm derlemesinde de çağrılabilir bir genel yöntemdi (çağıran yok ama yüzey). | `premium_provider.dart:137` | **Düzeltildi**: `kReleaseMode`'da açılamaz. |
| S6 | Orta | Storage `profile_photos`: ayrı bir `allow read, write, delete` kuralı boyut/tür kontrolünü atlıyor (allow'lar VEYA'lanır). Sınırsız boyutta/her türde dosya yüklenebilir. | `storage.rules` | Önerilen kural yazıldı; deploy bekliyor. |
| S7 | Orta | Analytics'e **ruh hali** (`mood`), **uyku süresi**, **yatma/kalkma saatleri** gönderiliyordu (sağlıkla ilgili veri). | `journal_provider.dart:87`, `sleep_provider.dart:112` | **Düzeltildi**: `AnalyticsPrivacy.sanitize` tüm olaylarda hassas anahtarları ve e-posta/uzun metin değerlerini atar (test: `analytics_privacy_test.dart`). |
| S8 | Düşük | `setUserId` uid'yi `debugPrint` ile yazıyor (sürümde de logcat'e düşer). | `analytics_service.dart` | Açık; düşük risk. |
| S9 | Bilgi | `lib/firebase_options.dart` içinde Firebase API anahtarları var. Bunlar **gizli anahtar değildir** (istemci kimliği), ancak Google Cloud'da Android paket+SHA ve API kısıtlaması yapılmalı, **App Check** açılmalı. | | Öneri (konsol ayarı, sende). |
| S10 | Bilgi | Eski native koç `Math.random()` ile tekrar/doğruluk üretiyordu (dürüstlük/güven sorunu). | `ExerciseCoachProcessor.defaultEvaluation` | **Düzeltildi** (devre dışı). |

## 2. Kamera ve gizlilik
- Kamera kareleri yalnızca cihazda işlenir; yeni akış görüntüyü Dart'a bile taşımaz (yalnız 33 landmark).
- Kamera seansı özetleri (`CoachHistory`) yalnızca cihazda (`SharedPreferences`), Firestore'a ve Analytics'e gönderilmez. Testle doğrulanır: özet JSON'unda görüntü/kare/landmark alanı yok.
- Analytics filtresi `camera`, `pose`, `landmark`, `rom`, `angle`, `fault` anahtarlarını da engeller.

## 3. Önerilen sunucu mimarisi (yazıldı, deploy edilmedi)

```
Uygulama (satın alma tamamlandı)
  └─ callable verifyPlayPurchase {productId, purchaseToken}   [App Check zorunlu]
        ├─ Google Play Developer API purchases.subscriptionsv2.get (ADC, anahtarsız)
        ├─ decideEntitlement(): ürün eşleşmesi, durum, bitiş, hesap eşleşmesi, test satın alma
        ├─ purchase_tokens/{sha256(token)} → uid  (token başka hesaba bağlıysa red)
        ├─ users/{uid}/premium/status ← {isPremium, verified, expiresAt, productId, state, tokenHash}
        └─ acknowledge (gerekirse)
Play RTDN (Pub/Sub "play-rtdn") → playRtdn → aynı karar → belge güncellenir (yenileme/iptal/iade)
İstemci: premium = users/{uid}/premium/status (salt okunur) ; yerel önbellek yalnız çevrimdışı
```

Dosyalar:
- `functions/src/entitlement.ts` — saf karar mantığı. **Test edildi**: `node --experimental-strip-types --test test/entitlement.test.ts` → 8/8 geçti (bağımlılıksız).
- `functions/src/index.ts` — `verifyPlayPurchase`, `playRtdn`. **Derlenmedi/çalıştırılmadı** (npm bağımlılıkları kurulmadı).
- `functions/test/rules.test.ts` — önerilen kuralların emülatör testleri. **Çalıştırılmadı** (emülatör + bağımlılık gerekir).
- `firebase/proposed/firestore.rules`, `firebase/proposed/storage.rules` — önerilen kurallar. Kökteki `firestore.rules`/`storage.rules` **değiştirilmedi**.
- `package.json` içindeki `deploy` betiği bilinçli olarak hata verir.

## 4. Canlıya alma sırası (senin onayınla)
1. Play Console: RTDN için Pub/Sub konusu `play-rtdn`; fonksiyon servis hesabına Play API erişimi.
2. Google Cloud: API anahtarı kısıtlamaları; Firebase App Check (Play Integrity) zorunlu.
3. `cd functions && npm install && npm run test:logic && npm run test:rules` → geçmeli.
4. Fonksiyonları deploy et (`firebase deploy --only functions`) — **önce staging projesinde**.
5. İstemci değişikliği (henüz yapılmadı, aşağıda): satın almada `obfuscatedAccountId = sha256("evenly:"+uid)` gönder; `purchased` olayında `verifyPlayPurchase` çağır; `_syncPremiumToFirestore` yazmasını kaldır; premium'u yalnız `users/{uid}/premium/status`'tan oku. Bu sürüm mağazada yaygınlaştıktan sonra:
6. Önerilen kuralları deploy et. (Önce kurallar deploy edilirse eski istemcilerin premium yazması başarısız olur ama kullanıcı premium'u kaybetmez — okuma serbest; yine de sıra önemlidir.)
7. Mevcut premium kullanıcılar için tek seferlik geçiş: Admin betiği ile her `purchaseToken`'ı doğrulayıp belgeyi yeniden yaz.

## 5. İstemci tarafı yapılacaklar (bilerek yapılmadı)
`PremiumProvider`/`PaymentService` çalışan ödeme akışıdır ve canlı ödeme sistemine bağlıdır. Sunucu fonksiyonu deploy edilmeden istemciyi ona bağlamak satın alanları premium'suz bırakır. Bu yüzden istemci değişikliği **sunucu canlıya alınınca** yapılmalı. Hazırlık: yeni Evenly ekranları premium'u yalnız `EvenlyAccess` üzerinden okur (tek okuma noktası); sunucu belgesine geçişte yalnız `EvenlyAccess`'in kaynağı değişir.

## 6. Diğer incelemeler
| Konu | Sonuç |
|---|---|
| Kullanılmayan bağımlılıklar | `flutter_svg`, `glassmorphism`, `font_awesome_flutter` kaldırıldı (kodda import yok). `firebase_remote_config` da kullanılmıyor — Remote Config'e ihtiyaç yoksa kaldırılabilir (karar sende). |
| SDK uyumu | compileSdk/targetSdk 36, minSdk 24; CameraX 1.4.2, ML Kit pose 18.0.0-beta5 (beta SDK — üretim riski düşük ama not edilmeli). |
| Kaynak temizliği | Yeni koç: kamera/dedektör/executor/texture `stop()`'ta serbest; `ImageProxy` her yolda kapanır; wakelock çıkışta kapanır; seans oynatıcı zamanlayıcıları dispose'ta iptal. Cihazda bellek ölçümü yapılmadı. |
| Yazı tipleri | `google_fonts/` içindeki Nunito/Cinzel statik dosyaları aslında aynı değişken fontun kopyaları (uygulama boyutu israfı); temizlenebilir. |
| Gizli bilgi | Kaynakta özel anahtar/servis hesabı bulunmadı. Fonksiyonlar anahtarsız (ADC). |
| Çevrimdışı | Evenly içerik ve ilerleme tamamen yerel (JSON + SharedPreferences); bulut eşitlemesi yok (bilinçli — sağlık verisi). |
