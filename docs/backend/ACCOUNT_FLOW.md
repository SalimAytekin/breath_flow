# Hesap akışı (2026-12-07)

Karar: Uygulamaya ilk girişte önce "Koçunla tanış" formu, ardından **zorunlu hesap**.
Hesap açılmadan ana ekrana geçilmez. Bu, ürün kararları belgesindeki "sağlık anketi
yok, hesapsız kullanım" ilkesinin yerini alır (hastalık ve ilaç hâlâ sorulmuyor).

## Akış

1. `AppInitializer` (lib/main.dart): Firebase Auth ilk durumu bildirene kadar açılış ekranı.
2. `BodyProfile.onboardingDone == false` → `BodyOnboardingScreen(root: true)`, 9 adım.
   7. adım "Seni tanıyalım": cinsiyet (belirtmek istemiyorum dahil), yaş, boy, kilo.
3. Firebase'de oturum yok → `AccountGateScreen`: e-posta ile kayıt ve giriş, şifremi unuttum.
   Kayıt için Kullanım Koşulları ve Gizlilik Politikası onayı zorunlu.
4. Ana ekran.

Debug derlemede hesap ekranında "Geliştirici: şimdilik atla" düğmesi var. Release derlemede yok.

Eski `OnboardingScreen` artık açılmıyor (dosyası duruyor).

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
