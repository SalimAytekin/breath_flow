# Evenly Cam — tasarım sistemi

Kod: `lib/evenly/glass/` (tek giriş: `evenly_glass.dart`). Bugün ekranı ve alt
menü bunu kullanır; diğer ekranlar sırayla geçecek. Karşılaştırmalar:
`docs/review/liquid_glass/`.

## İlkeler

1. **Işık sol üstten gelir.** Zemin, kenar yansıması ve dolgu aynı yönü izler.
2. **Tek ana eylem mint.** Kehribar yalnız Premium ve testler içindir.
3. **Cam sessizdir.** Neon, dış parlama, hareketli yansıma yok.
4. **Hareket bir şey anlatır ve biter.** Bugün'de sürekli çalışan animasyon yok.

## Yapı taşları

| Bileşen | Ne için |
|---|---|
| `GlassAtmosphere` | Ekran zemini: koyu yeşil geçiş ve iki yumuşak ışık |
| `GlassPanel` | Cam yüzey; ton: `clear`, `mint`, `amber`, `dark` |
| `GlassPhotoCard` | Fotoğraflı ana kart; fotoğraf cama erir, metin fotoğrafa binmez |
| `GlassButton` | `primary` (mint), `amber`, `quiet` (cam) |
| `GlassIconButton`, `GlassPlayBadge`, `GlassFavoriteIcon` | Yuvarlak düğme, oynat rozeti, favori |
| `GlassTrack`, `GlassMeta` | İlerleme çizgisi, "17 dk · …" satırı |
| `GlassReveal`, `GlassCheckPainter` | Bir kez oynayan değer animasyonu, çizilen onay işareti |
| `EvenlyNavBar` | Yüzen alt menü |

Renk, boşluk ve yazı stilleri `glass_tokens.dart` içindedir; ekranlarda elle
renk yazılmaz. Kaydırılan her sekme alt boşluğuna `glassBottomInset(context)` ekler.

## Hareket ve titreşim

| An | Hareket | Titreşim |
|---|---|---|
| Cam yüzeye / düğmeye basma | 110 ms hafif küçülme, 260 ms dönüş | Yalnız ana düğmelerde hafif |
| Sekme değişimi | Seçim uzayarak akar, 420 ms | Seçim (aynı sekmede yok) |
| Gün tamamlanması | Daire dolar, onay işareti çizilir, 620 ms | Orta, bir kez |
| Yolculuk ilerlemesi | Çizgi dolar, 900 ms | Yok |
| Favori | Ekleyince küçük büyüme; çıkarınca hareket yok | Seçim |

Ekran örtülüyken (seans açıkken) değişen değer bekler, ekran görününce oynar.
Sistemde "hareketi azalt" açıksa son hâl doğrudan gösterilir. Ekran geçişleri
mevcut `EvPageRoute` ile aynıdır.

## Performans

- Gerçek bulanıklık (`BackdropFilter`) **yalnız alt menüde**, tek tane: altından
  içerik geçen tek yüzey odur. Diğer yüzeylerin altındaki zemin zaten yumuşak
  bir geçiş olduğundan bulanıklık görünür fark yaratmaz.
- `ShaderMask` yok; fotoğraf geçişi ek katman açmayan çarpma karışımıyla yapılır.
- Görünmeyen sekmelerin animasyonları durur (`EvenlyTabStack`).

| Kademe | Ne zaman | Fark |
|---|---|---|
| `full` | Varsayılan | Menüde bulanıklık |
| `lite` | 4 veya daha az çekirdek ya da ölçülen yavaş kareler | Bulanıklık yok, daha dolu yüzey |
| `solid` | Sistemde yüksek kontrast açık | Opak yüzey, belirgin kenar |

Yavaşlık kararı `FrameJudge`: ilk 90 kare sayılmaz; 120 karelik iki ardışık
pencerede karelerin %20'den fazlası 16,7 ms'yi aşarsa `lite` seçilir ve cihazda
saklanır. Eşikler **gerçek cihazda ayarlanmadı**; ilk cihaz ölçümünde gözden
geçirilmeli.

## Erişilebilirlik

- Metin kontrastı en açık zeminde de en az 4,5:1 (`glass_today_test.dart` hesaplar).
- Dokunma hedefleri menüde en az 48 dp.
- 320 dp genişlik ve 1,4 yazı ölçeğinde dört dilde metin kesilmez, kelime bölünmez.
