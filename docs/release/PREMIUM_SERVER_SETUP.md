# Premium — sunucu doğrulaması kurulumu (Play + Firebase)

> **Durum (2026-12-13):** Kod hazır ve yerelde test edildi. Hiçbir şey **deploy
> edilmedi**, Play Console ya da Firebase üretim ortamında hiçbir ayar
> değiştirilmedi. Bu belgedeki adımları **siz** yaparsınız; sıra önemlidir.
>
> Uygulamadaki sunucu doğrulaması **varsayılan olarak KAPALI**
> (`EVENLY_SERVER_VERIFY`). Kapalıyken uygulama bugünkü gibi çalışır: Play'in
> cihazdaki satın alma listesine ve en fazla 7 günlük çevrimdışı toleransa güvenir.

## Ne var?

| Parça | Yer | Görev |
|---|---|---|
| `verifyPlayPurchase` | `functions/src/index.ts` | Satın alma token'ını `purchases.subscriptionsv2.get` ile doğrular, Firebase uid'ine bağlar, gerekirse onaylar (acknowledge). |
| `premiumStatus` | aynı | Hesabın sunucudaki güncel hakkı (açılışta/geri yüklemede). |
| `claimCoachSession` | aynı | Kamera koçu ücretsiz hakkını **sunucu saatiyle** ve oturum kimliğiyle kaydeder (aynı oturum bir kez). |
| `playRtdn` | aynı | Play Gerçek Zamanlı Geliştirici Bildirimleri: yenileme, iptal, iade, askı, ödemesiz dönem, bitiş. Aynı mesaj iki kez gelirse bir kez işlenir. |
| Karar mantığı | `functions/src/entitlement.ts` | Saf fonksiyonlar, `npm run test:logic` ile test edilir. |
| Önerilen kurallar | `firebase/proposed/firestore.rules` | İstemci kendi premium durumunu, hak defterini ve olaylarını **yazamaz**. |

### Firestore belgeleri (yalnız sunucu yazar)

- `users/{uid}/premium/status` — `isPremium, expiresAt, productId, state, inTrial, tokenHash, verifiedAt`
- `users/{uid}/billing_events/{messageId}` — `type, productId, at` (Analytics için; kimlik/tutar yok)
- `users/{uid}/entitlements/coach` — `credits: [{sid, at, clock:'server'}]`
- `purchase_tokens/{sha256(token)}` — `uid` (aynı token iki hesapta kullanılamaz; ham token saklanmaz)
- `rtdn_events/{messageId}` — tekrar teslim koruması

### Güvenlik özellikleri

- Gizli anahtar yok: Play API'ye fonksiyonun **çalışma zamanı servis hesabı** ile erişilir.
- Satın alma, `obfuscatedAccountId = sha256("evenly:" + uid)` ile hesaba bağlanır; başka hesaptan doğrulama reddedilir (hesap karışmaz).
- Yükseltme/yeniden abonelikte eski token (`linkedPurchaseToken`) yalnızca aynı hesaba aitse devralınır.
- Test satın almaları üretimde **reddedilir** (`ALLOW_TEST_PURCHASES=false`); lisans test cihazlarında denemek için geçici olarak `true` yapılır.
- Bütün callable'lar App Check ister (`enforceAppCheck: true`).

## Yerel testler (deploy gerektirmez)

```powershell
cd functions; npm run test:logic
```

```powershell
cd functions; $env:JAVA_HOME="C:\Program Files\Android\Android Studio\jbr"; firebase emulators:exec --project demo-evenly-rules --only firestore "node --experimental-strip-types --test test/rules.test.ts"
```

```powershell
cd functions; $env:JAVA_HOME="C:\Program Files\Android\Android Studio\jbr"; npm run test:integration
```

`demo-` önekli projeler yalnız yereldir; gerçek projeye bağlanmaz. Emülatörler Java 11+ ister (sistemdeki Java 8 yetmez, Android Studio'nun JBR'si yeter). Entegrasyon testi `firebase.premium.json` ile Auth + Firestore + Functions + Pub/Sub emülatörlerini açar; parametreler `functions/.env.demo-evenly-premium` dosyasından okunur (gizli bilgi yok). App Check zorunluluğu yalnız emülatörde (`FUNCTIONS_EMULATOR=true`) kapalıdır.

## Yapılandırma dosyaları

- `firebase.json` — **değişmedi**. `firebase deploy` bugünkü gibi yalnız Firestore kurallarını/indekslerini yayınlar.
- `firebase.premium.json` — premium sunucusu için ayrı yapılandırma: `functions` (codebase `premium`, predeploy: `npm run build` + `npm run test:logic`), önerilen kurallar ve emülatör portları. Yalnız `--config firebase.premium.json` ile kullanılır.

## App Check (uygulama)

- `lib/services/app_check_setup.dart`: release'te Android **Play Integrity**, iOS **App Attest** (DeviceCheck yedeği); debug derlemede debug sağlayıcısı (`kDebugMode` derleme sabiti; release'te bu dal derlenmez).
- Varsayılan KAPALI. `EVENLY_SERVER_VERIFY=true` ile otomatik açılır; yalnız ölçüm için `--dart-define=EVENLY_APP_CHECK=true`.
- Debug token repoya yazılmaz: debug derlemenin logcat çıktısındaki token'ı Console → App Check → *Manage debug tokens*'a siz eklersiniz.
- Not: Android eklentisi debug sağlayıcı kütüphanesini her derlemeye paketler; release'te çağrılmaz.

## Sizin yapacağınız adımlar

### A. Play Console

1. **Fiyatlar** (Monetize → Products → Subscriptions; ürün kimliklerini değiştirmeyin):
   - `premium_monthly`: TR 149,99 TL · ABD 9,99 USD · Euro bölgesi 9,99 EUR
   - `premium_yearly`: TR 999,99 TL · ABD 59,99 USD · Euro bölgesi 59,99 EUR
   - Uygulama fiyatı Play'den okur; kodda fiyat yok.
2. **Yıllık plana 7 günlük deneme teklifi** — Teklif ekle → Uygunluk: *Yeni müşteri / hiç abone olmamış* → Aşama: *Ücretsiz deneme, 7 gün (P7D)*. Aylık plana deneme **eklemeyin**.
3. **Lisans test kullanıcıları** (Setup → License testing): test Gmail hesaplarınız.
4. **Dahili test** kanalına yeni AAB yükleyin (yayınlamak değil; yalnız test kullanıcıları).
5. Gerçek test satın alımlarıyla (lisans test kartları) şunları deneyin: yıllık deneme, aylık doğrudan alım, iptal, reddedilen kart, ertelenmiş (pending) ödeme, geri yükleme, iade.

### B. Sunucu doğrulamasını açmak (isteğe bağlı, ayrı karar)

1. Google Cloud (`breathe-flow-app`) → **Google Play Android Developer API**'yi etkinleştirin.
2. Fonksiyonların çalışma zamanı servis hesabını (varsayılan: `PROJECT_NUMBER-compute@developer.gserviceaccount.com`) Play Console → *Users and permissions* → davet edin; izinler: **Finansal verileri görüntüleme** ve **Siparişleri ve abonelikleri yönetme**.
3. Pub/Sub'da `play-rtdn` konusunu oluşturun; `google-play-developer-notifications@system.gserviceaccount.com` hesabına bu konuda **Pub/Sub Publisher** rolü verin.
4. Play Console → Monetization setup → Real-time developer notifications → konu: `projects/breathe-flow-app/topics/play-rtdn` → *Send test notification*.
5. Firebase **App Check**: Android uygulamasını Play Integrity ile kaydedin (Play Console → App integrity'de Cloud projesini bağlayın; uygulama imzalama SHA-256 parmak izi). Önce **yalnız izleme**; enforcement'ı ölçümler temiz görünene kadar açmayın. Firestore/Storage için enforcement ayrı karardır.
6. Kuralları gözden geçirip **siz** yayınlayın: `firebase/proposed/firestore.rules` → `firestore.rules`.
7. Deploy (**siz**): `firebase deploy --config firebase.premium.json --only functions --project breathe-flow-app`
8. Uygulamayı bayrakla derleyin: `flutter build appbundle --release --dart-define=EVENLY_SERVER_VERIFY=true`

## Henüz yapılmayanlar / doğrulanamayanlar

- Sunucu fonksiyonları gerçek Play API ve Firestore ile **hiç çalıştırılmadı**.
- App Check istemcisi eklendi ama gerçek cihazda Play Integrity jetonu alınması denenmedi.
- Ödeme entegrasyonu gerçek Google Play test işlemleri yapılmadan **doğrulanmış sayılmaz**.
