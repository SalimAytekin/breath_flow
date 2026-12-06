# Mind — envanter ve yeniden düzenleme önerisi

Tarih: 2026-12-06 · Durum: **öneri, onay bekliyor** · Dal: `feat/evenly-app`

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
| Sesler | `sounds_screen.dart` (231), `immersive_sound_player_screen.dart` (673), `mixer_panel` | **20 ses**, 4 kategori (Doğa, Ortam, Meditasyon, Gece), karıştırıcı, tam ekran oynatıcı | 9 / 20 |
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
