# Hesap akışı (2026-12-23)

Karar: İlk tam antrenman hesapsız yapılır. 2026-12-07 tarihli "zorunlu hesap" kararının yerini alır.
Firebase'de anonim hesap açılmaz; misafirin kayıtları yalnız cihazdadır.

## Akış

1. `AppInitializer` (lib/main.dart): Firebase Auth ilk durumu bildirene kadar açılış ekranı.
2. Oturum açık ama telefon hesaba bağlı değil → `AccountRestoreScreen`.
3. Son hesaptan çıkılmış → `AccountGateScreen(login: true)`; geri ok baştan başlatır.
4. `onboardingDone == false` → `BodyOnboardingScreen(root: true)`: hedef, deneyim, süre ve günler,
   ekipman, sağlık kontrolü, plan. Boy, kilo, yaş, cinsiyet sorulmaz (Profil'de isteğe bağlı).
5. Ana ekran (hesap olsun olmasın).

## Misafir (`lib/evenly/account/guest_mode.dart`)

- Bir tam antrenman hesapsız. Yarım bırakılan antrenman hakkı harcamaz, devam edilebilir.
- Antrenman: yolculuk, çok haftalı program ya da özel seans, en az 3 adım.
- Hesap istenmez: Mind, kütüphane, tek hareket, kısa molalar, önizleme, başlangıç testi.
- İlk sonuçtan sonra hesap **önerilir** ("Şimdi değil"); sonraki antrenmanı başlatırken **istenir**.
- Sayaç (`evenly_guest_workouts_v1`) cihazdadır, çıkışta silinmez.
- Premium tanıtımı misafire açılmaz; hesap adımının görüldüğü çalışmada açılışta da çıkmaz.
  `FreeTier` miktarları değişmedi.

## Kaydın hesaba bağlanması (`AccountSync`)

| Durum | Ne olur |
|---|---|
| Yeni hesap | misafir kaydı aktarılır; sağlık kontrolü sonucu cihazda kalır |
| Kullanılmış hesap, telefonda misafir kaydı var | "sana mı ait?" sorulur; hesabın planı korunur |
| Kullanılmış hesap, yalnız tanışma cevapları var | hesabın planı geçerlidir |
| Bağlantı koptu | cihazdaki kayıt durur; sonra tek kez yazılır |

## Veri

| Veri | Nerede | Not |
|---|---|---|
| Kilo, boy, doğum yılı, cinsiyet | Yalnızca cihaz (SharedPreferences) | Hesap yedeğine ve Analytics'e girmez |
| Seans başına kcal | Seans geçmişiyle birlikte hesap yedeğine gider | Kilodan türetilmiş bir sayı; gizlilik politikasında belirtilmeli |

## Bekleyenler (onay ya da konsol erişimi gerekiyor)

- **Google ile giriş.** Kod hazır (2026-12-07): `google_sign_in` paketi, `AuthService.signInWithGoogle`,
  hesap ekranında "Google ile devam et" (kayıt modunda koşul onayı ister). Çalışması için **konsolda**
  (ürün sahibinin onayıyla, `breathe-flow-app`): Authentication › Sign-in method › Google açık; Android
  uygulamasına debug ve release SHA-1/SHA-256 parmak izleri; sonra yeni `google-services.json`. Emülatörde
  gerçek girişle denenmedi.
- **Apple ile giriş.** iOS'ta Google girişi varsa App Store kuralı gereği zorunlu. Apple Developer'da
  "Sign in with Apple" yeteneği, Firebase'de Apple sağlayıcısı, `sign_in_with_apple` paketi.
- ~~Firestore kuralları~~ **Yüklendi (2026-12-07)**: `firebase deploy --only firestore:rules --project breathe-flow-app`.
  Tek değişiklik `users/{uid}/evenly` kuralı (commit 7870607). Bilinen eski sorunlar, dokunulmadı:
  istemci `users/{uid}.isPremium` ve `premium/` alt koleksiyonunu yazabiliyor (premium kendine açılabilir);
  `connection_test/ping` okuması reddedildiği için premium tarafındaki internet kontrolü hep "bağlantı yok" diyor.
- **Gizlilik politikası ve uygulama içi metinler**: vücut bilgilerinin yalnızca cihazda tutulduğu,
  kcal değerinin hesap yedeğine gittiği, zorunlu hesap. `docs/legal/` ve `legal_dialogs.dart`
  metinleri güncellenmeli. Play Console veri güvenliği formu da.
- **Hesap silme**: eski profil ekranında şifreyle silme var (`AuthProvider.deleteAccount`). Yeni
  tasarımlı profil ekranına taşınmalı. Apple ve Google, hesap açtıran uygulamada uygulama içinden
  silmeyi şart koşuyor.
- **Vücut bilgilerinin hesapla eşitlenmesi** (isteğe bağlı): istenirse KVKK açık rızası ile.
  Şimdilik yapılmadı.
