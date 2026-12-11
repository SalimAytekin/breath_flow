# Evenly uygulama ikonu: ChatGPT promptları

Şu anki "e" ikonu geçiciydi. Aşağıda üç farklı fikir var. Her birini ChatGPT'de dene, en beğendiğini seç. Sonra 2. adımdaki promptla aynı işaretin şeffaf arka planlı sürümünü de ürettir.

**Marka renkleri** (uygulamanın içindekilerle aynı):
- Arka plan, sıcak koyu kahve-siyah: `#171513`
- Adaçayı yeşili: `#8FC1A1`
- Amber: `#D9A66C`

**Kaydedilecek yerler**

| Dosya | Ne |
|---|---|
| `assets/icons/new/icon.png` | Seçtiğin ikon: kare, köşeler düz, koyu arka planlı, 1024×1024 |
| `assets/icons/new/icon_fg.png` | Aynı işaretin şeffaf arka planlı sürümü (Android'in uyarlanabilir ikonu ve açılış ekranı için) |

Görselleri koyunca bana söyle. Ben şunları yaparım:
- 1024×1024'e getirir, eski ikonu yedeklerim.
- Android, iOS ve web ikonlarını ve açılış ekranını yeniden üretirim (`flutter_launcher_icons`, `flutter_native_splash`).
- Küçük boyutlarda ve yuvarlak maskede nasıl göründüğünü kontrol ederim.

---

## 1A. Fikir: nefes dalgası ve denge

```
Design a premium mobile app icon for "Evenly", a wellness app for breathing exercises, calm and gentle body exercise.
Square 1024x1024, flat full-bleed background in warm near-black #171513, square corners (the phone will round them; do not draw rounded corners or a border).
Centered symbol: a single smooth sage green (#8FC1A1) line that rises and falls like one slow breath wave, and settles into a perfectly level horizontal line on the right, suggesting calm and balance. One small warm amber (#D9A66C) dot rests on the level part like a point of focus.
Minimal, geometric, thick even stroke with rounded ends, lots of empty space around it (symbol fills about 55% of the width). Flat vector style, no gradients, no shadows, no text, no letters, no 3D, no glossy effects, no mockup. Must stay clear and recognizable at 48x48 pixels.
```

## 1B. Fikir: dengedeki iki taş

```
Design a premium mobile app icon for "Evenly", a wellness app for breathing and gentle body exercise.
Square 1024x1024, flat full-bleed background in warm near-black #171513, square corners (no rounded corners, no border).
Centered symbol: two smooth rounded pebble shapes stacked in calm balance. The lower one is wider, in sage green #8FC1A1; the upper smaller one is warm amber #D9A66C. A thin sage green horizontal line under them like a calm horizon.
Minimal, geometric, flat vector style, soft rounded forms, symbol fills about 50% of the width with generous empty space. No gradients, no shadows, no text, no letters, no 3D, no glossy effects, no mockup. Must stay clear at 48x48 pixels.
```

## 1C. Fikir: "e" harfinin rafine sürümü

```
Design a premium mobile app icon for "Evenly", a wellness app for breathing and gentle body exercise.
Square 1024x1024, flat full-bleed background in warm near-black #171513, square corners (no rounded corners, no border).
Centered symbol: an elegant lowercase "e" drawn as one continuous thick sage green (#8FC1A1) stroke with rounded ends. Its horizontal bar is perfectly level and extends slightly beyond the bowl like a calm horizon line. The open end of the "e" curls gently like an exhaled breath. A small warm amber (#D9A66C) dot sits just after the open end.
Custom lettering, not a font; balanced, calm, modern. Symbol fills about 55% of the width. Flat vector style, no gradients, no shadows, no other text, no 3D, no glossy effects, no mockup. Must stay clear at 48x48 pixels.
```

---

## 2. Şeffaf arka planlı sürüm (seçtiğin ikonla)

ChatGPT'ye seçtiğin ikonu ekle; çıkan görseli `assets/icons/new/icon_fg.png` olarak kaydet.

```
I am attaching an app icon. Recreate EXACTLY the same symbol (same shape, same colors, same proportions) on a fully TRANSPARENT background, PNG with alpha, 1024x1024.
Remove the dark background completely. The symbol stays centered and fills only about 45% of the canvas width, with even empty transparent space on all sides (Android crops the outer area of adaptive icons).
No background color, no shadow, no border, no text.
```

**Kontrol:** ChatGPT bazen şeffaf yerine dama tahtası desenini resmin içine çiziyor. Öyle olursa "real transparency, alpha channel, not a checkerboard pattern" diye tekrar iste.
