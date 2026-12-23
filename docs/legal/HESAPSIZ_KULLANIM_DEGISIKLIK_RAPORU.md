# Hesapsız kullanım: hukuki metin ve rıza değişiklikleri (2026-12-23)

Bu bir rapordur. **Hiçbir hukuki metin değiştirilmedi.** Kesin ifadeler bir hukukçuyla yazılmalı.

## Uygulamada ne değişti
- Koşul ve gizlilik onayı yalnız hesap açarken isteniyor. Artık tanışma, sağlık kontrolü ve ilk
  antrenman bu onaydan **önce** yapılabiliyor.
- Misafirin planı, sağlık cevapları ve antrenmanları yalnız telefonda. Firebase hesabı açılmıyor.
- Misafirde de Firebase Analytics olayları ve Crashlytics çökme kayıtları gidiyor (sağlık, hedef,
  vücut bilgisi yok). Bu, uygulama açılır açılmaz başlıyor.
- Yeni hesap açılınca misafir kaydı sorulmadan hesaba aktarılıyor; sağlık kontrolünün sonucu
  telefonda kalıyor. Kullanılmış hesaba girişte önce soruluyor.

## Karar gerektiren konular
| # | Konu | Neden | Öneri |
|---|---|---|---|
| 1 | Karşılama ekranında koşullar ve gizlilik bağlantısı yok | Misafir hiçbir metni görmeden sağlık sorularını yanıtlıyor | Ana düğmenin altına kısa bilgilendirme ve iki bağlantı |
| 2 | Sağlık kontrolünün önünde aydınlatma yok | Cevaplar cihazda kalsa da sağlık verisi | Soruların üstüne "yalnız bu telefonda kalır" bilgisi; ayrıca açık rıza gerekip gerekmediği hukukçuya sorulmalı |
| 3 | Analytics izinden önce başlıyor | AB/AEA'da önceden izin gerekebilir | `docs/analytics/REKLAM_VE_DONUSUM_INCELEMESI.md` ile birlikte ele alınmalı |
| 4 | Yaş | Yaş sınırı (13) yalnız metinde; misafire sorulmuyor | Karşılamada tek satır bilgi yeterli mi, karar verilmeli |
| 5 | Aktarım | Yeni hesapta geçmiş kendiliğinden hesaba gidiyor | Metinde ve hesap ekranında söylenmeli |

## Güncellenmesi gereken metinlerin tam listesi
Metinler yeniden okundu (2026-12-23). Uygulama içi metinlerin her biri **dört dilde** (TR, EN, DE, ES) değişecek.
"Zorunlu": bugünkü metin yanlış ya da eksik. "Karar": hukukçu ya da senin seçimin.

| # | Metin | Yer | Bugün | Gereken | Tür |
|---|---|---|---|---|---|
| **Gizlilik politikası, uygulama içi** | | | | | |
| 1 | Topladığımız veriler | `privacyDataCollectionDesc` | Hesapsız kullanım için yalnız "uyku verileri" yazıyor; AdMob geçiyor | Plan, sağlık kontrolünün sonucu, ağrı bildirimi, antrenman ve vücut bilgisi; hangisi telefonda hangisi hesapta. AdMob çıkar | Zorunlu |
| 2 | Saklama | `privacyStorageDesc` | Eşitleme yalnız oturum açıkken (doğru) | Hesap açılınca telefondaki kayıtların hesaba aktarıldığı | Zorunlu |
| 3 | Üçüncü taraflar | `privacyThirdPartyDesc`, `…Ios` | Analytics ve Crashlytics yazıyor | Bunların hesapsız kullanımda da çalıştığı | Zorunlu |
| 4 | Silme | `privacyDeletionDesc` | Uygulamayı kaldırmak ya da hesabı silmek | Hesapsız kullanıcının yolu açık yazılmalı; uygulama içi silme düğmesi gerekip gerekmediği | Zorunlu + karar |
| 5 | Haklar | `privacyRightsDesc` | E-posta ile başvuru | Hesapsız kişinin verisi bizde olmadığından başvurunun nasıl işleyeceği | Karar |
| 6 | Özet | `privacySummaryDesc` | "Verilerin Firestore'da güvende" | Misafirde veri telefonda | Zorunlu |
| 7 | Tarih | `privacyLastUpdated` | 17 Şubat 2026 | Yeni tarih; önemli değişikliğin duyurulması | Zorunlu |
| **Gizlilik politikası, web (mağazadaki)** `docs/release/privacy/index.html` | | | | | |
| 8 | 1. Topladığımız veriler | dört dil | Sağlık kontrolü ve ağrı bildirimi hiç yazmıyor | İkisi de sağlık verisi olarak ve yalnız telefonda tutulduğu belirtilerek | Zorunlu |
| 9 | 3. Kullanım | dört dil | Hesaba yedekleme var | Misafir kaydının hesaba aktarılması | Zorunlu |
| 10 | 5. Saklama | dört dil | Hesapsız verinin telefonda durduğu yazıyor | İçerik doğru; Türkçe cümle bozuk ("Hesabını giriş yapmadan") | Düzeltme |
| 11 | 6. Silme | dört dil | Yalnız hesap silme | Hesapsız kullanıcı için yol | Zorunlu |
| 12 | 4. ve 6. Mağaza | dört dil | Yalnız Google Play faturalandırması | iOS yayınından önce App Store. Hesapsız kullanımla ilgisiz | Zorunlu (iOS) |
| **Eski politika dosyaları** | | | | | |
| 13 | `privacy-policy-tr.md`, `-en.md`, `terms-of-use-en.md` | `docs/legal` | Eski ad (BreathFlow) ve AdMob | Kullanılmıyorsa kaldır, kullanılıyorsa yenile | Karar |
| **Kullanım koşulları** | | | | | |
| 14 | Hesap ve yaş | `termsAccountsDesc` | "E-posta/şifreyle kayıt olmalı" | İlk antrenman hesapsız, sonrası hesapla; Google ile giriş; yaş sınırı misafir için de | Zorunlu |
| 15 | Kabul | `termsAcceptance` | Uygulamayı kullanan kabul etmiş sayılıyor | Misafir bu metni görmüyor; ne zaman gösterileceği | Karar |
| 16 | Sorumluluk ve sağlık | `termsHealthDesc` | Hesap ayrımı yok | Misafir antrenmandan önce görmediği için geçerliliği | Karar |
| 17 | Hesap sonlandırma, tarih | `termsTerminationDesc`, `termsLastUpdated` | Yalnız hesap | Hesapsız kullanımın sona ermesi; yeni tarih | Zorunlu |
| **Rıza ve bilgilendirme metinleri** | | | | | |
| 18 | Karşılama | yok | Bağlantı ya da bilgi yok | Koşullar ve gizlilik bağlantısı | Karar |
| 19 | Sağlık kontrolü | `ev.screen.sub` | "Cevapların cihazından çıkmaz; yalnızca sonuç saklanır" (doğru) | Açık rıza gerekip gerekmediği | Karar |
| 20 | Hesap açma onayı | `ev.account.consent1–3` | Koşul ve gizlilik kabulü | Telefondaki kayıtların hesaba geçeceği | Zorunlu |
| 21 | Hesap ekranı açıklaması | `ev.account.sub` ve kaydetme metinleri | Verinin hesapta saklandığı | Önceki kayıtların da eklendiği | Zorunlu |
| 22 | Vücut bilgisi rızası | `ev.account.metricsConsent` | İsteğe bağlı, açık rıza | Hesaptan önce girilen ölçüleri de kapsadığı | Karar |
| 23 | Analytics izni | yok | Uygulama açılınca başlıyor | AB/AEA için izin metni | Karar |
| **Mağaza formları** | | | | | |
| 24 | Play "Veri güvenliği" ve sağlık beyanı | Play Console | Hesaplı kullanıma göre | Hesapsız kullanım, sağlık kontrolü, silme yolu | Zorunlu |
| 25 | App Store "Gizlilik" ve inceleme notu | App Store Connect | Hesaplı kullanıma göre | Aynı; ilk antrenmanın hesapsız yapıldığı notu | Zorunlu |
