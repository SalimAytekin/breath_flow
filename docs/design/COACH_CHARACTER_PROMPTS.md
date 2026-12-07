# Evenly koç karakteri — ChatGPT görsel promptları

Koç, senin fotoğrafından esinlenen **çizim** bir karakter olacak (fotoğraf değil).
Böylece gerçek kişiye birebir benzemek zorunda kalmaz, uygulamanın sakin
tasarımıyla uyumlu olur ve ileride başka pozlar eklemek kolaylaşır.

## Nasıl üretilir

1. ChatGPT'de yeni bir sohbet aç. **Kendi net bir fotoğrafını** ekle: yüz ve omuzlar
   görünsün, düz ışık olsun.
2. Önce aşağıdaki **"Karakter tanımı"** promptunu gönder. Çıkan karakteri beğenene
   kadar o sohbette düzelttir (saç, yüz, kıyafet).
3. Beğendiğin karakter görselini **aynı sohbette referans olarak tut**. Diğer
   pozları sırayla iste; her seferinde "same character as before" ifadesi promptta
   zaten var.
4. Dosyaları PNG olarak indir ve bu adlarla bir klasöre koy:
   `coach_hello.png`, `coach_avatar.png`, `coach_cheer.png`, `coach_calm.png`.
5. Klasörün yolunu bana söyle. WebP'ye çevirip `assets/evenly/brand/` içine
   yerleştiririm, ekranlarda kontrol ederim.

Görseller eklenmeden önce uygulama bugünkü simgeleri gösterir. Eksik bir poz hiçbir
ekranı bozmaz.

## Nerede görünecek

| Dosya | Ekran | Boyut |
|---|---|---|
| `coach_hello` | Onboarding ilk ekranı ("Merhaba, ben Evenly") | Kare, 1024×1024 |
| `coach_avatar` | Bugün ve Koç'taki günlük koç mesajı, seans sonu koç satırı (yuvarlak) | Kare, 1024×1024 |
| `coach_cheer` | Seans özeti kutlaması (yuvarlak, 120 px) ve kutlamalı koç satırı | Kare, 1024×1024 |
| `coach_calm` | İleride: dinlenme günü ve nefes ekranları | Kare, 1024×1024 |

## Ortak stil (her promptta var)

Koyu sıcak arka plan (#171513), adaçayı yeşili (#8FC1A1) ve kehribar (#D9A66C)
vurgular. Yuvarlak kırpmada yüz kesilmesin diye karakter ortada ve baş üst üçte
birde durur.

---

### 1. Karakter tanımı (ilk mesaj, referans fotoğrafla birlikte)

```
Create an illustrated coach character inspired by the person in the attached photo. Keep their recognisable features (face shape, hairstyle, skin tone, glasses or beard if present) but make it a clean, friendly digital illustration, not a photo and not a caricature. Style: modern flat illustration with soft shading, gentle rounded shapes, calm and warm mood, like a premium wellness app. Outfit: sage-green (#8FC1A1) athletic t-shirt or zip top, dark grey training pants, light grey sneakers, a small amber (#D9A66C) detail such as a wristband. Expression: kind, confident, approachable physiotherapist. Background: solid warm dark charcoal (#171513), no pattern. Square 1:1, 1024x1024. Full upper body, centred, head in the upper third, generous space around the figure. No text, no logos, no watermark.
```

### 2. `coach_hello` — karşılama

```
Same character, same style, outfit and background as before. Pose: standing, waving hello with one hand at shoulder height, warm open smile, slight head tilt, body facing the viewer. Show from the knees up, centred, head in the upper third. Square 1:1, 1024x1024, solid #171513 background. No text, no logos, no watermark.
```

### 3. `coach_avatar` — yuvarlak avatar

```
Same character, same style, outfit and background as before. Head and shoulders portrait, facing the viewer, friendly calm smile, eyes looking at the viewer. The face fills the centre of the image so it still reads clearly when cropped into a small circle (about 40 pixels). Square 1:1, 1024x1024, solid #171513 background. No text, no logos, no watermark.
```

### 4. `coach_cheer` — kutlama

```
Same character, same style, outfit and background as before. Pose: celebrating a finished workout, one fist raised or a confident thumbs up, big genuine smile, energetic but not exaggerated. Upper body, centred, head and raised hand inside the central circle of the image so a circular crop keeps them. A few small amber (#D9A66C) confetti dots around, subtle. Square 1:1, 1024x1024, solid #171513 background. No text, no logos, no watermark.
```

### 5. `coach_calm` — sakin / dinlenme

```
Same character, same style, outfit and background as before. Pose: relaxed, eyes softly closed, one hand resting on the chest and one on the belly as if taking a slow breath, peaceful smile. Upper body, centred, head in the upper third. Square 1:1, 1024x1024, solid #171513 background. No text, no logos, no watermark.
```

## Kontrol listesi

- [ ] Dört görselde aynı yüz, saç ve kıyafet var.
- [ ] Arka plan düz koyu; açık renk ya da desenli değil.
- [ ] Yuvarlak kırpmada (avatar, cheer) yüz ve el kesilmiyor.
- [ ] Görselde yazı, logo ya da filigran yok.
