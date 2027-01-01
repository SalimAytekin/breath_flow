# Ölçüm planı

Neyi ölçtüğümüz ve hangi soruya cevap verdiği. Kod: `lib/evenly/analytics/screen_tracker.dart` (ekranlar), `lib/core/analytics/` (gönderim ve gizlilik filtresi).

## Sorular ve cevabı veren olaylar

| Soru | Olaylar | GA4'te nerede |
|---|---|---|
| Kurulumda nerede vazgeçiyorlar? | `onboarding_step` → `onboarding_plan_ready` → `onboarding_complete` | Keşfet › Dönüşüm hunisi |
| Planı görüp ilk antrenmana başlıyorlar mı, bitiriyorlar mı? | `first_workout_start` → `first_workout_complete` / `first_workout_early_finish` | Dönüşüm hunisi |
| Antrenmanı nerede bırakıyorlar? | `workout_start`, `workout_exit` (`at_item`), `workout_complete` (`full` 1/0, `completed`, `items`) | Serbest biçim, `full` kırılımı |
| Kamera koçu işe yarıyor mu? | `coach_toggle`, `coach_tempo_fallback` (`exercise`), `coach_limit_reached`, koç özeti olayları | Serbest biçim |
| Geri geliyorlar mı? | Kullanıcı özelliği `workouts_done` (0, 1, 2-4, 5-9, 10+) | Elde tutma, bu özelliğe göre |
| Premium'u nerede görüp alıyorlar? | `paywall_viewed` (`source`) → `purchase_started` → `trial_started` / `subscription_started` | Dönüşüm hunisi, `source` kırılımı |
| Misafirler hesap açıyor mu? | `account_prompt_shown` → `account_created` / `account_prompt_postponed` | Dönüşüm hunisi |
| Mind kullanılıyor mu? | `exercise_started`, `exercise_completed` (`full`), `sound_played`, `mix_saved` | Serbest biçim |
| Hangi ekranda çok/az kalıyorlar? | `screen_view` (bütün ekranlar) | Etkileşim › Sayfalar ve ekranlar; Yol keşfi |
| İlk ekran ipuçları okunuyor mu, geçiliyor mu? | `today_tour` (`finished`: 1 sonuna kadar, 0 atladı) | Olaylar |
| Alışkanlık araçları kullanılıyor mu? | `reminder_set`, `checkpoint_done`, `program_started`, `custom_session_saved` | Olaylar |

## Firebase konsolunda bir kez yapılacaklar

Yönetici › Özel tanımlar bölümüne eklenmeden raporlarda görünmezler:

- **Özel boyut (etkinlik):** `source`, `kind`, `full`, `step_id`, `action`, `coach_on`, `exercise`
- **Özel boyut (kullanıcı):** `workouts_done`
- **Özel metrik:** `duration_s` (saniye), `work_s` (saniye), `completed`, `items`
- **Önemli etkinlik (dönüşüm):** `first_workout_complete`, `trial_started`, `subscription_started`

Sayılar bu sürümden itibaren sayı olarak gider; eski sürümlerin metin değerleri ortalamaya girmez.

## Gönderilmeyenler

Hedef, düzey, "zordu" cevabı, ağrı, sağlık taraması, kilo, boy, yaş, uyku ve rüya içeriği, kaldırılan ağırlık, kamera görüntüsü, ad ve e-posta gönderilmez. Filtre: `AnalyticsPrivacy` (testi: `test/evenly/analytics_privacy_test.dart`).

`workout_complete` erken bitirilen antrenmanda da gelir (`full` = 0). Bitirme oranı hesaplarken yalnız `full` = 1 olanları say.
