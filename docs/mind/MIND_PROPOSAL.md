# Mind — envanter ve yeniden düzenleme önerisi

Tarih: 2026-12-06 · Durum: **onaylandı; Faz 1–3 yazıldı, Faz 4 telefonda onay bekliyor** · Dal: `feat/evenly-app`

## 1. Bugün ne var?

Mind sekmesi (`lib/evenly/mind/mind_tab.dart`) eski BreatheFlow ekranlarını olduğu gibi sarıyor;
üstte "Akış / Kütüphane" seçicisi var. Altındaki her şey eski tasarım dilinde (Nunito/Cinzel,
"kozmik" kartlar, `GlobalBackground`), Evenly'nin geri kalanı Manrope ve sade kartlarla.

| Bölüm | Ekran (satır) | İçerik | Premium |
|---|---|---|---|
| **Akış** | `home_screen.dart` (1436) | Saate göre selam, uyku-ruh hali kartı, "hızlı başla" kartı, "anında rahatla" ses bandı, 4 ruh hali kartı, uyku takibi çağrısı | — |
| **Kütüphane** | `explore_screen.dart` (641) | 4 tema bandı (Derin uyku, Kaygı, Zihinsel sıfırlama, Enerji), hızlı erişim (tüm egzersizler / sesler / uyku) | — |
| Ruh hali | `mood_detail_screen.dart` (1088) | 4 durum: Gerginim, Kafam dolu, Uyuyamıyorum, Tükendim → önerilen nefes + ses | — |
| Nefes | `breathing_screen.dart` (1838), `exercise_list_screen.dart` (825) | **12 egzersiz** (Kutu, Diyafram, Eşit, 4-6 vb.), kategori, koleksiyon, döngü sayısı seçimi, animasyonlu seans | 6 / 12 |
| Sesler | `sounds_screen.dart` (231), `immersive_sound_player_screen.dart` (673), `mixer_panel` | **19 ses**, 4 kategori (Doğa, Ortam, Meditasyon, Gece), karıştırıcı, tam ekran oynatıcı | 9 / 20 |
| Uyku | `sleep_hub_screen.dart` (827), `sleep_input_screen.dart` (1101), `sleep_analytics_screen.dart` (2246), `sleep_journal_screen.dart` (1827), `sleep_screen.dart` (185) | Yatış/kalkış girişi, haftalık özet, analiz, rüya günlüğü | Analiz, günlük |
| Favoriler | `favorites_screen.dart` (1345) | Favori egzersiz ve sesler (profilden) | — |

Toplam ~11.000 satır eski ekran. Arkadaki servisler sağlam ve yeniden yazılmayacak:
`BreathingProvider`, `AudioProvider`, `SleepProvider`, `JournalProvider`, `PremiumProvider`,
`MoodPresets`, `sounds_loader`, `breathing_exercises_loader`.

## 2. Sorunlar

1. **İki ayrı uygulama gibi görünüyor:** Mind'a geçince yazı tipi, renk, kart ve gezinme değişiyor.
2. **Aynı şey iki yerde:** ruh hali kartları hem Akış'ta hem Kütüphane'de; "Akış / Kütüphane" ayrımı kullanıcıya bir şey anlatmıyor.
3. **Derinlik:** Kütüphane → tema → ruh hali → döngü seçimi → seans = 4–5 dokunuş.
4. **Nefes seansı bitince Bugün sekmesine atıyor** (`breathing_screen.dart:266`, `pushAndRemoveUntil(MainNavigationScreen)`); kullanıcı Mind'a dönmeli.
5. **Mind seansları ilerlemeye sayılmıyor:** Bugün'deki seri ve İlerleme sekmesi yalnız Body/Koç kayıtlarını görüyor.
6. **Body ile çakışma:** Body'de de `diaphragmatic_breathing`, `box_breathing` ve "Nefes molası" var; aynı egzersiz iki farklı oynatıcıda iki farklı görünüyor.
7. Küçük: çevrilmemiş metin ("Uyku Takibi & Analizi", TODO), boş `assets/audio/stories/` klasörü.

## 3. Önerilen yapı: tek sayfa, üç soru

Mind ana sayfası, kullanıcının o an sorduğu üç soruya göre dizilir. "Akış / Kütüphane" seçicisi kalkar.

```
┌ Mind ─────────────────────────────┐
│ Şu an nasılsın?                   │  ← 4 durum çipi: Gerginim · Kafam dolu ·
│ [Gergin] [Kafam dolu] [Uykusuz]   │    Uyuyamıyorum · Tükendim
│ [Tükenmiş]                        │    Dokun → önerilen nefes (+ isteğe bağlı ses)
│                                   │    tek ekranda, "Başla" ile hemen başlar.
│ Nefes                         Tümü│
│ ‹ Kutu · 4-6 · Diyafram · Eşit ›  │  ← yatay kartlar: süre, amaç, kilit etiketi
│                                   │
│ Sesler                        Tümü│
│ ‹ Yağmur · Orman · Kafe · Gece ›  │  ← dokun → çal (mini oynatıcı altta kalır),
│                                   │    karıştırıcı "Tümü" içinde
│ Uyku                              │
│ Dün gece 7 sa 10 dk · Kaydet  ›   │  ← tek kart → uyku merkezi
└───────────────────────────────────┘
```

- **Nefes oynatıcısı Evenly tarzında yeniden yapılır** (Body seans oynatıcısıyla aynı dil: büyük sayaç, sade daire animasyonu, sesli rehber aynı "Koç sesi" ile). Nefes zamanlaması `BreathingProvider`'dan gelir, değişmez.
- **Bitince özet ekranı** (Body'deki gibi) → Mind'a döner, kayıt İlerleme'ye düşer, Bugün'deki seri sayılır.
- **Body ↔ Mind nefes tek kaynak:** Body'deki nefes egzersizleri Mind kataloğundaki aynı egzersizi açar (iki ayrı tanım yerine).
- Premium ayrımı aynen korunur (6 nefes, 9 ses, uyku analizi, rüya günlüğü).

## 4. Aşamalar

| Faz | Kapsam | Sonuç |
|---|---|---|
| **1** | Mind ana sayfası + ruh hali akışı + nefes oynatıcısı + özet + ilerleme kaydı | Kullanıcının en çok kullandığı yol tamamen Evenly tarzında |
| **2** | Sesler listesi, mini oynatıcı, tam ekran oynatıcı, karıştırıcı | Ses tarafı tamam |
| **3** | Uyku merkezi, giriş, analiz, günlük | Uyku tarafı tamam |
| **4** | Eski ekranlar, `GlobalBackground` mind modu, Nunito/Cinzel fontları silinir | ~11.000 satır eski kod gider |

Her faz ayrı commit'ler, testler ve telefonda kontrol ile biter. Ödeme/premium mantığına, Firebase'e
ve kullanıcı verisinin saklanma biçimine dokunulmaz.

## 5. Senden beklenen kararlar

1. **Yapı:** Tek sayfa "Şu an nasılsın? / Nefes / Sesler / Uyku" düzeni uygun mu?
2. **Uyku:** Uyku takibi, analiz ve **rüya günlüğü** kalsın mı? Rüya günlüğü uygulamanın sağlık/hareket odağından en uzak özellik; sadeleştirmek için çıkarılabilir ya da sona bırakılabilir.
3. **Ruh hali durumları:** Gerginim · Kafam dolu · Uyuyamıyorum · Tükendim — aynen mi, değişiklik mi?
4. **Nefes tek kaynak:** Body'deki nefes egzersizlerinin Mind'daki aynı egzersizi açması uygun mu?
5. **Başlangıç:** Faz 1 ile başlayalım mı?

## 6. Faz 2–3 — yapılanlar (2026-12-06)

Bulut oturumunda yazıldı; **telefonda denenmedi**. Yalnız testler ve analizle doğrulandı
(`flutter test` 574 geçti, `flutter analyze` yeni uyarı yok). Eski ekran dosyaları duruyor;
yalnız Mind'dan açılan yollar yenilere bağlandı.

### Faz 2 — Sesler (`lib/evenly/mind/sounds/`)
| Ekran | Yerine geçtiği | Ne yapar |
|---|---|---|
| `sound_library_screen.dart` | `sounds_screen.dart` | 4 kategori, kapak resimli kartlar; karta dokun → oynatıcı, "+" → karışıma ekle/çıkar. Premium seste kilit ve satın alma penceresi. Karışım varsa üstte karıştırıcı düğmesi (sayılı). |
| `sound_player_screen.dart` | `immersive_sound_player_screen.dart` | Tam ekran kapak, çal/duraklat, ses seviyesi, uyku zamanlayıcısı (Kapalı/15/30/45/60 dk), "Durdur". **Aşağı ok ile çıkınca ses sürer.** |
| `mixer_sheet.dart` | `widgets/mixer_panel.dart` | Alttan açılan sayfa: karışımdaki her ses için seviye, çıkar, zamanlayıcı, "Hepsini durdur". |
| `now_playing_bar.dart` | — | Mind sayfasının ve ses listesinin altında; ses yoksa görünmez. Dokun → oynatıcı (tek ses) ya da karıştırıcı (karışım); duraklat ve durdur düğmeleri; zamanlayıcı kuruluysa kalan süre. |

Davranış farkları (bilinçli):
- Eski oynatıcı çıkışta sesi kapatıyordu; yenisi kapatmıyor, çubuk yönetiyor. Eski ses listesi de çıkışta karışımı durduruyordu; yenisi durdurmuyor.
- Eski oynatıcı çıkışta dinleme süresini ayrıca `recordSoundSession` ile yazıyordu (AudioProvider da yazdığı için çift sayım). Yenisi yalnız AudioProvider'ın kendi kaydına güveniyor.
- Ücretsiz karışım sınırı (`PremiumProvider.freeMixLimit = 2`) eski ekranda da uygulanmıyordu; aynen bırakıldı (karar senin).

### Faz 3 — Uyku (`lib/evenly/mind/sleep/`)
| Ekran | Yerine geçtiği | Ne yapar |
|---|---|---|
| `sleep_center_screen.dart` | `sleep_hub_screen.dart` | Son gece (süre, saatler, hedefe göre fark, kısa yorum), bu haftanın özeti (ortalama, kayıtlı gece, fark, puan), analiz ve günlük bağlantıları, son 5 kayıt (dokun → düzenle). Altta "Uykumu kaydet". |
| `sleep_log_screen.dart` | `sleep_input_screen.dart` | Tarih (son 30 gün), yatış/kalkış saati (24 saat), canlı süre ve yorum. 1 sa altı / 16 sa üstü reddedilir; aynı güne kayıt varsa üzerine yazma onayı; düzenlemede silme. Kaydedince merkeze döner (eskisi analize gidiyordu). |
| `sleep_insights_screen.dart` | `sleep_analytics_screen.dart` | Haftalık özet ve son 7 kayıt herkese açık; **haftalık grafik ve son 30 gün özeti premium** (eskideki ayrımın aynısı, `featureSleepAnalytics`). |
| `dream_journal_screen.dart` | `sleep_journal_screen.dart` | Nasıl uyandın (5 seçenek, eski kimlikler), rüya, not; önceki kayıtlar (dokun → düzenle, sil). **Ücretsizde ayda 5 yeni kayıt** (eski kural, `featureSleepJournal`). |

Veri: `SleepProvider.addSleepEntry/deleteSleepEntry` ve `JournalProvider.addOrUpdateEntry/deleteEntry/performFullSync`
aynen kullanılıyor. Eski günlük kayıtları ayrıca cihazda `sleep_journal_entries` anahtarında tutuyordu; yeni ekran
bu anahtarı **aynı JSON biçimiyle** okuyup yazmaya devam ediyor (`dream_journal_store.dart`), açılışta hesaptaki kayıtları
birleştiriyor. Uyku puanı ve hafta/ay tanımları `SleepProvider` ile aynı (`sleep_logic.dart`, birim testli).
Analytics'e yeni bir olay eklenmedi; mevcut olaylardaki uyku/ruh hali/rüya parametreleri merkezi filtreyle atılıyor.

Ayrıca: eski ana sayfadaki çevrilmemiş "Uyku Takibi & Analizi" metni `ev.sleep.hubTitle` / `ev.sleep.hubSub` ile çevrildi.

### Telefonda bakılacaklar
1. **Ses çal → geri dön:** Mind'ın altında "şu an çalıyor" çubuğu çıkıyor mu; duraklat/durdur çalışıyor mu; çubuğa dokununca oynatıcı açılıyor mu?
2. **Uyku zamanlayıcısı:** 15 dk seç; çubukta ve oynatıcıda geri sayım görünüyor mu, süre dolunca ses kapanıyor mu? Ekran kilitliyken de çalmaya devam ediyor mu?
3. **Karıştırıcı:** Tüm sesler → iki kartta "+" → üstteki karıştırıcı düğmesi → seviyeler ayrı ayrı değişiyor mu, "Hepsini durdur" kapatıyor mu? Karışım çalarken bir karta dokunup tek ses başlatınca karışımın durması bekleniyor.
4. **Nefes + ses:** Ruh hali akışında arka plan sesli nefes, öncesinde başka bir ses çalıyorsa onu durdurup kendi sesini çalıyor; seans bitince ses kapanıyor. Sesiz nefes başlatınca çalan ses sürüyor — bu sana uygun mu?
5. **Kapak resimleri:** 19 sesin hepsinde görsel var mı, kartlarda isimler okunuyor mu (açık renkli kapaklarda)?
6. **Uyku kaydı:** Saat seçicileri (24 saat, Türkçe), tarih seçici (son 30 gün), kaydet → merkezde son gece ve haftalık özet güncelleniyor mu? Eski kayıtlar görünüyor mu?
7. **Uyku analizi:** Ücretsiz hesapta kilit kartı + "Premium'u gör"; premium hesapta grafik (8 sa hedef çizgisi) ve aylık özet.
8. **Rüya günlüğü:** Eski kayıtların listede görünmesi (cihazdaki + hesaptaki), düzenleme, silme; ücretsiz hesapta 6. kayıtta premium penceresi. Klavye açılınca alanlar kayıyor mu?
9. Büyük yazı boyutunda (Ayarlar > Yazı tipi boyutu) ses ve uyku ekranları.

### Faz 4 — eski Mind ekranları silindi (2026-12-06)
Ürün sahibi telefonda görmeden Faz 4'e geçilmesini onayladı. Yalnız **Mind'a ait** ve yeni ekranlar
bağlandıktan sonra hiçbir yerden açılmayan dosyalar silindi (import grafiğiyle kontrol edildi, ~19.400 satır):
- Ekranlar: `home_screen`, `explore_screen`, `mood_detail_screen`, `breathing_screen`, `exercise_list_screen`,
  `favorites_screen`, `sounds_screen`, `immersive_sound_player_screen`, `sleep_screen`, `sleep_hub_screen`,
  `sleep_input_screen`, `sleep_analytics_screen`, `sleep_journal_screen`.
- Widget'lar: `mixer_panel`, `sound_card`, `sound_player_card`, `breathing_animation`, `breathing_exercise_card`,
  `session_completion_dialog`, `fullscreen_confetti_widget`, `empty_state`, `professional_app_bar`, `professional_button`,
  `sleep_stats_widget`, `sleep/sleep_analytics_body`, `weekly_summary_card`, `shared/mode_section_label`, ve eski ana
  sayfayı açan kullanılmayan `widgets/auth_wrapper`.

Favoriler: eski Favoriler ekranı eski ses/nefes ekranlarını açıyordu. Yerine `lib/evenly/mind/mind_favorites.dart`
(Profil > Favorilerim'den açılır) yazıldı; favori nefes → nefes hazırlık, favori ses → yeni oynatıcı. Eski ekranlarla
birlikte favori ekleme yolu da gideceği için **ses oynatıcıya ve nefes hazırlık ekranına kalp düğmesi** eklendi.
Favoriler aynı yerde saklanıyor (`UserPreferencesProvider`, `favorite_exercises` / `favorite_sounds`).

Bilerek bırakılanlar:
- **Nunito/Cinzel fontları ve `GlobalBackground`**: hâlâ eski Profil, giriş/kayıt, onboarding ve premium pencerelerinde
  kullanılıyor. Bunları kaldırmak o ekranların Evenly'ye taşınmasını gerektirir (ayrı iş).
- Mind dışındaki zaten kullanılmayan eski dosyalar (`ai_fitness` ekranları, `splash_screen`, `screens/auth_wrapper` vb.)
  bu fazın kapsamı dışında; dokunulmadı.

Telefonda ek olarak bak: Profil > Favorilerim (eski favoriler görünüyor mu), ses oynatıcı ve nefes hazırlık
ekranındaki kalp düğmesi.
