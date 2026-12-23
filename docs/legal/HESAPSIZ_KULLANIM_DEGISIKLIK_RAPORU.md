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

## Güncellenmesi gereken metinler
**Uygulama içi gizlilik metni** (dört dil, `privacy*Desc`)
- Toplanan veriler: "oturum açmadan önce cihazda tutulan uyku verileri" eksik. Plan, sağlık kontrolü,
  antrenman geçmişi, uyku ve günlük yazılmalı.
- Aynı listede AdMob geçiyor; özet "reklam yok" diyor. Uygulamada AdMob yok, çelişki giderilmeli.
- Özet "Verilerin Firestore'da güvende" diyor; misafirde veri yalnız telefonda.
- Silme: hesabı olmayan kişi için yol yok. Bugün tek yol uygulamayı kaldırmak.

**Uygulama içi koşullar** (`termsAccountsDesc`)
- "Geçerli bir e-posta/şifreyle kayıt olmalı" artık doğru değil. İlk antrenman hesapsız, sonrası hesapla.
- Google ile giriş de belirtilmeli.

**`docs/release/privacy/index.html`** (mağazadaki politika): hesapsız kullanım, misafir verisinin yeri,
hesap açınca aktarım ve hesapsız silme eklenmeli.

**`docs/legal/privacy-policy-*.md`:** eski ad (BreathFlow) ve AdMob geçiyor. Kullanılıyorsa
yenilenmeli, kullanılmıyorsa kaldırılmalı.

**Mağaza formları:** Play "Veri güvenliği" ve App Store "Gizlilik" cevapları hesapsız kullanımla
yeniden gözden geçirilmeli. İnceleme notunda ilk antrenmanın hesapsız yapılabildiği yazılabilir.
