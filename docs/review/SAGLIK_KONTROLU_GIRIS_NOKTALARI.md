# Sağlık kontrolü ve antrenman giriş noktaları (2026-12-23)

Karar tabloları ve ortak kontrol önerisi: `SAGLIK_KONTROLU_KARAR_TABLOSU.md`.

Soru: Sağlık kontrolü kişisel antrenmanı durdurduğunda kullanıcı başka yerden antrenman başlatabiliyor mu?
**Cevap: Evet.** Kontrol yalnız kişisel yolculuk seansında var. Bu bir incelemedir; hiçbir kural değiştirilmedi.

Kişisel antrenman şu dört sorudan birine "evet" denince durur (`needsClearance`): kalp rahatsızlığı, hareketle göğüs
ağrısı, denge kaybı ya da bayılma, yalnız gözetim altında egzersiz.

## Bütün giriş noktaları

| # | Giriş noktası | Nereden | Durdurulan kullanıcı başlatabilir mi? | Kod |
|---|---|---|---|---|
| 1 | Kişisel antrenman (yolculuk) | Bugün, Body, İlerleme, tanışma sonu | **Hayır.** Seans boş gelir, "Başla" kapalı | `v2_engine.dart` `_build`, `session_preview_screen.dart` `blocked` |
| 2 | Aynı ekrandaki "Bir sağlık profesyoneli onayladı" | Kişisel antrenmanın önizlemesi | **Evet.** Tek dokunuşla, ek onay sormadan açılır; temkinli plan gelir | `session_preview_screen.dart` `ev.screen.cleared` |
| 3 | Eski (V1) yolculuk | Güncellemeden önce başlamış planlar | **Evet.** Bu planlarda sağlık kontrolü hiç yok | `body_common.dart` `buildJourneySession` |
| 4 | Hazır program | Body, Programlar, önerilen kartlar, Bugün | **Evet** | `openSession`; `blocked` yalnız yolculukta hesaplanıyor |
| 5 | Kısa mola | Bugün, dinlenme günü kartı | **Evet** | `today_tab.dart` → `openSession` |
| 6 | Özel seans | Body "Seanslarım", seans düzenleyici | **Evet** | `playCustomSession`, `custom_session_screen.dart` `_save` |
| 7 | Hareket kütüphanesinden tek hareket | Hareket sayfası "Dene" | **Evet** | `exercise_detail_screen.dart` `_try` |
| 8 | Kamera koçu, tek hareket | Hareket sayfası | **Evet** | `coach_launcher.dart` `start` |
| 9 | Kamera koçu, seans içinde | Hazır program ve özel seans | **Evet** (4 ve 6 ile birlikte) | `SessionPlayerScreen.wantsCoach` |
| 10 | Yarım seansa devam ya da baştan | Bugün, İlerleme, sonuç | **Evet.** Kontrolden önce başlamış seans sürdürülür | `openResume`, `ResumeTodayCard.restart` |
| 11 | Başlangıç ve kontrol testi | Bugün (ilk antrenman kartının altındaki düğme; sonraki kontrol haftalarında ana kart), İlerleme, yolculuk haritası | **Evet.** Şınav, tutuş gibi zorlayıcı testler | `checkpoint_screen.dart` `openCheckpoint` |
| 12 | Nefes egzersizi | Mind | Evet; antrenman değil, ama nefes tutma içeren teknikler var | `BreathSetupScreen` |
| 13 | Antrenman hatırlatması | Bildirim | Yalnız uygulamayı açar, seans başlatmaz | `NotificationService` |

Ortak nokta: 1 ve 11–13 dışındaki yollar `SessionPlayerScreen.beforeStart` içinden geçer (8 hariç, kendi başlatıcısı var).
Orada yalnız hesapsız kullanım hakkı ve bir kerelik ağrı bilgisi var; sağlık sonucu okunmuyor. Hesapsız kullanım bu durumu
değiştirmedi: misafirde de aynı.

## Dikkat çeken üç nokta
1. **Başlangıç testi (11):** Durdurulan yeni kullanıcı kişisel antrenmanı açamaz, ama hemen altındaki düğmeyle teste girebilir.
2. **Temkinli sonuç (`conservative`):** Tansiyon, süregen rahatsızlık, eklem sorunu, hamilelik/ameliyat cevaplarında yalnız
   kişisel plan hafifliyor. Hazır program, özel seans ve kütüphane normal dozda açılıyor.
3. **Kendi beyanı (2):** Onay tek dokunuş; geri alma ya da ikinci soru yok.

## Senin karar vermen gerekenler (fizyoterapist)
- Durdurma hangi yollarda geçerli olsun: yalnız yolculuk mu, bütün antrenmanlar mı, yoksa yalnız uyarı mı?
- Başlangıç testi durdurulan kullanıcıya gösterilsin mi?
- Kısa molalar ve nefes açık kalabilir mi?
- Temkinli kullanıcıya hazır programlarda uyarı ya da kısıt gerekli mi?
- "Onaylandı" beyanı ikinci bir soru istesin mi?

Karar "bütün antrenmanlar" olursa tek ortak yer `beforeStart`tır; ayrıca 8 ve 11'e eklenmesi gerekir.
