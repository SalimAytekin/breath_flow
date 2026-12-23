# Reklam izni ve Google Ads dönüşüm ölçümü: teknik inceleme (2026-12-23)

Yalnız inceleme kaydı. **Reklam, izin ya da kimlik altyapısında hiçbir şey değiştirilmedi.**

## Bugünkü durum
| | Android | iOS |
|---|---|---|
| Reklam kimliği | `AD_ID` ve AdServices izinleri kaldırılmış, toplama kapalı | `GOOGLE_ANALYTICS_ADID_COLLECTION_ENABLED` anahtarı kapalı; takip izni (ATT) istenmiyor |
| İzin modu varsayılanları | yok | yok |
| `setConsent` çağrısı | yok | yok |
| Analytics toplama | sürüm derlemesinde açılışta açık | aynı |

- Uygulamada AdMob yok. FirebaseAnalytics iOS 11.15.0 (Podfile.lock); `GoogleAdsOnDeviceConversion`
  2.1.0 onunla birlikte geliyor, uygulama kodu kullanmıyor.
- Olaylar `AnalyticsPrivacy` filtresinden geçiyor.

## Kaynaklarda yazanlar
- AEA'daki kullanıcılar için ölçüm ve kişiselleştirme amacıyla izin toplanması ve sinyalin Google'a
  iletilmesi isteniyor ([Analytics yardım](https://support.google.com/analytics/answer/14275483)).
- İzin modu dört değer kullanıyor: `analytics_storage`, `ad_storage`, `ad_user_data`,
  `ad_personalization`. Android'de varsayılanlar manifestte, iOS'ta Info.plist'te; seçim `setConsent`
  ile veriliyor ([uygulama izin modu](https://developers.google.com/tag-platform/security/guides/app-consent)).
- iOS'ta cihaz üstü dönüşüm ölçümü ve SKAdNetwork birlikte öneriliyor. Bir Google rehberi en az
  12.12.1 sürümünü söylüyor; bizdeki sürüm daha eski
  ([iOS kampanyaları](https://support.google.com/google-ads/answer/10384955),
  [cihaz üstü ölçüm](https://support.google.com/google-ads/answer/12119136)).

Uygulama kampanyalarının AEA koşulları ve reklam kimliği kapalıyken Android ilişkilendirmesinin ne
kadar eksileceği bu taramada doğrulanmadı.

## Dönüşüm için aday olaylar
| Olay | Ne zaman | Not |
|---|---|---|
| `first_open` | ilk açılış | Firebase kendisi gönderir |
| `onboarding_plan_ready` | plan ekranı | erken sinyal |
| `first_workout_complete` | ilk gerçek tamamlama | önerilen ana etkinleşme olayı |
| `account_created` | yeni hesap | `sign_up` da gider; ikisi birden dönüşüm yapılmamalı |
| `trial_started`, `trial_converted` | Premium | ücretsiz deneme satış sayılmaz |

Hedef, sağlık cevabı ve durma nedeni hiçbir dönüşüme eklenmemeli. Bunlardan hedef kitle üretilmemeli.

## Karar bekleyenler
1. Reklam verilecek ülkeler AEA'yı kapsıyor mu? Kapsıyorsa izin ekranı reklamdan önce gelmeli.
2. "Reklam kimliğini kullanmıyoruz" sözü korunacak mı? Kimlik açılırsa politika ve mağaza formları da değişir.
3. iOS'ta takip izni istenecek mi? İlk antrenmandan önce sorulmaması önerilir.

## Önerilen sıra
1. Kimlik kapalı kalsın; Analytics ile Google Ads bağlansın, `first_workout_complete` ölçülsün.
2. İzin modu varsayılanları kapalı kurulsun, AEA için izin ekranı tasarlansın.
3. Firebase iOS sürümü ayrı bir işte yükseltilip cihaz üstü ölçüm denensin.
4. Ölçüm yetersiz kalırsa kimlik ve takip izni yeniden değerlendirilsin.
