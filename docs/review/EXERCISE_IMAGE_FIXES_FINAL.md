# Egzersiz görselleri: düzeltme listesi

Tarih: 23 Aralık 2026 · dal `feat/journey` · 134 hareketin bütün kareleri incelendi. Karşılaştırılanlar: hareket kimliği, varyasyon, başlangıç, bitiş ve yeni açıklama metni.

**30 Aralık 2026: kritik 6 ve orta 19 hareketin hepsi yenilendi**, görseli olmayan 3 hareketin (`close_grip_push_up`, `hamstring_walkout`, `side_plank_straight`) fotoğrafı eklendi. Hepsi aynı sabit modelle, fizyoterapist incelemesinden geçti. İstemler: `tool/media/foto_istekleri.json`, araç: `tool/media/foto.py`. Aşağısı kayıt için duruyor; açık kalan yalnız düşük önceliktir.

**27 Aralık 2026 güncellemesi.** Sayılar bugün listede olan 131 harekete göredir (kaldırılan 35, 41 ve birleşen eski 48 sayılmaz; görseli henüz olmayan üç yeni hareket ayrıdır).

- `dumbbell_row` listeden çıktı: görseli birleşen karttan geldi ve metne uyuyor.
- `seated_towel_row` orta önceliğe eklendi: metin dizleri hafif bükük istiyor, görselde bacaklar düz.
- Metni “sandalyeyi duvara daya” diyen yedi hareketin hiçbirinde duvar görünmüyor: `bulgarian_split_squat`, `box_squat`, `sit_to_stand`, `incline_push_up`, `decline_push_up`, `incline_plank`, `incline_mountain_climber`. Hareketin kendisi doğru; hepsi düşük öncelikte.
- `wall_sit` düşük önceliğe eklendi: görselde eller uyluğun üstünde.
- `upper_trap_stretch` metni değişti: el artık başa konmuyor. İstek metni buna göre düzeltildi.
- `side_plank` kareleri iki ayrı varyasyon: ilki düz bacak ve kalça yukarıda, ikincisi bükük diz ve kalça yerde. Yeni Side Plank kartına **taşınmaz**.

**Hiçbir görsele dokunulmadı.** Metin, yanlış görsele uydurulmadı. Klinik onay fizyoterapistindir.

| Öncelik | Hareket | Anlamı |
|---|---|---|
| Kritik | 6 | Yanlış hareketi ya da varyasyonu gösteriyor; yayından önce yenilenmeli |
| Orta | 19 | Hareket anlaşılıyor ama metinle ya da ekipmanla uyuşmuyor; yenilenmeli |
| Düşük | 31 | Hareket doğru; görünüş ya da kurulum ayrıntısı eksik. Yenilemek şart değil |
| Sorunsuz | 75 | – |

Yenilenecek toplam: **25 hareket, 55 kare.** Dosyalar `assets/evenly/exercises/` klasöründedir.

## Nasıl kullanılır

1. ChatGPT'ye aşağıdaki promptu ver. Aynı kişiyi ve stüdyoyu tutturmak için `squat.webp` dosyasını da referans olarak ekle.
2. Bütün kareleri tek istekte üret. Kareler arasında yalnızca hareket değişsin.
3. Gelen görselleri aynı dosya adıyla ver: ilk kare `<kimlik>.webp`, sonra `_b`, `_c`, `_d`. Maske ve ölçek araçlarını ben çalıştırırım.
4. Sol ve sağ sık karışır. Özellikle `dead_bug` ve `standing_bird_dog` için sonucu gözünle kontrol et: kol ve bacak **çapraz** olmalı.

## Sabit duruşlarda ikinci kare gerekli mi?

Tutuş hareketlerinde ikinci kare ancak **duruşa giriş** farklı görünüyorsa bilgi verir. Bu bir değerlendirmedir; görsel ve animasyon değişmedi, yukarıdaki kare sayıları da aynı bırakıldı.

| Hareket | İkinci kare | Neden |
|---|---|---|
| `plank` | **Gerekmez** | İki kare aynı duruş olur. Bugünkü `plank.webp` doğru; yanlış olan yalnızca `plank_b.webp`. Yeni üretim yerine ikinci kareyi kaldırmak yeterli olabilir |
| `incline_plank` | **Gerekmez** | Bugünkü iki kare neredeyse aynı |
| `towel_pull_apart` | **Gerekmez** | Havlu uzamaz, fark gözle zor seçilir. Tek ve doğru bir çekiş karesi yeter |
| `quad_set` | İsteğe bağlı | Hareket çok küçük; bükükten düze geçiş yine de fikir verir |
| `wall_plank` | İsteğe bağlı | Tek doğru tutuş karesi yeter; ikinci kare ayakların geriye alınışını gösterir |
| `side_plank` | Gerekli | Kalça yerden kalkar; başlangıç ve tutuş farklıdır |
| `wall_sit` | Yararlı | Ayakta başlangıç ve oturuş açıkça farklı |
| `single_leg_stand`, `tandem_stance` | Yararlı | Ayağın nasıl yerleştirildiğini gösterir |
| Süreli esnetmeler | Yararlı | Esnemeye nasıl girildiğini gösterir; tutuş karesi asıl karedir |

## Kritik öncelik (6)

### `plank` · Plank

- **Hatalı dosya:** `plank_b.webp`
- **Sorun:** İkinci karede dizler yerde: iki ayrı varyasyon karışmış.
- **Doğru başlangıç:** Önkollar yerde, dizler havada, baştan topuğa düz çizgi
- **Doğru bitiş:** Önkol plankı: dizler havada, baştan topuğa düz çizgi
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Forearm plank. Equipment: exercise mat.
Frame 1: Forearm plank set-up: forearms on the mat, elbows directly under the shoulders, legs extended back, toes tucked, one straight line from head to heels, hips level with the shoulders and heels (not sagging, not raised), knees OFF the mat.
Frame 2: Final hold: forearm plank, one straight line from head to heels, knees OFF the mat, neutral neck.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `side_plank` · Diz destekli Side Plank

- **Hatalı dosya:** `side_plank.webp`
- **Sorun:** İlk karede bacaklar düz, ikincide dizler bükük ve kalça yerde. Metin bükük dizle başlar.
- **Doğru başlangıç:** Yan yatış, önkol yerde, dizler 90° bükük, kalça yerde
- **Doğru bitiş:** Aynı duruşta kalça yukarıda; dizlerden başa düz çizgi
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Side plank on bent knees. Equipment: exercise mat.
Frame 1: Lying on one side, forearm on the mat with the elbow directly under the shoulder, both knees bent about 90 degrees and stacked, hips resting on the mat.
Frame 2: Same position with the hips lifted: straight line from knees to head, lower knee and forearm support the body, top hand on the hip.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `standing_knee_drive` · Ayakta diz çekme

- **Hatalı dosya:** `standing_knee_drive.webp`, `standing_knee_drive_b.webp`
- **Sorun:** İki karede de diz yukarıda. Metindeki başlangıç (ayak geride, kollar yukarıda) hiç görünmüyor.
- **Doğru başlangıç:** Bir ayak geride, kollar başın üstünde uzun
- **Doğru bitiş:** Aynı bacağın dizi kalça hizasında, eller dizin iki yanında
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Standing knee drive. Equipment: none.
Frame 1: Standing in a short split stance: far foot flat, near foot one step back on its toes, both arms straight overhead, torso tall.
Frame 2: Same standing leg; the near knee is driven up to hip height in front, both hands pulled down beside that knee, torso tall.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `wall_plank` · Duvarda Plank

- **Hatalı dosya:** `wall_plank.webp`, `wall_plank_b.webp`
- **Sorun:** İlk karede eller duvarda, ikincide kişi yalnızca ayakta duruyor. Metin önkol ister.
- **Doğru başlangıç:** Duvara bir adım uzakta ayakta, önkollar omuz hizasında duvarda
- **Doğru bitiş:** Ayaklar biraz daha geride, vücut düz çizgi hâlinde duvara eğik
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Wall plank on forearms. Equipment: a plain wall in the same warm-grey colour.
Frame 1: Standing one step from a plain wall, both forearms flat on the wall with elbows at shoulder height, body upright.
Frame 2: Same forearm contact, feet stepped slightly further back, body leaning as one straight line from head to heels.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `dead_bug` · Dead Bug

- **Hatalı dosya:** `dead_bug.webp`
- **Sorun:** Uzanan kol ve bacak aynı tarafta. Doğrusu çapraz kol ve bacaktır. `dead_bug_b.webp` doğru, referans olarak kullanılabilir.
- **Doğru başlangıç:** Sırtüstü; kollar tavana, dizler ve kalça 90°
- **Doğru bitiş:** Bir kol başın arkasına, KARŞI bacak ileriye uzanmış; diğerleri yerinde
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Dead bug. Equipment: exercise mat.
Frame 1: Lying on the back, both arms straight up towards the ceiling, both hips and knees bent 90 degrees, lower back flat on the mat.
Frame 2: The RIGHT arm reaches back overhead just above the mat while the LEFT leg extends straight just above the mat. The LEFT arm stays vertical and the RIGHT knee stays bent 90 degrees above the hip. OPPOSITE arm and leg, never the same side.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `standing_bird_dog` · Destekli Standing Bird Dog

- **Hatalı dosya:** `standing_bird_dog_b.webp`
- **Sorun:** Uzanan kol ve bacak aynı tarafta görünüyor, gövde fazla öne eğik.
- **Doğru başlangıç:** Bir el destekte, dik duruş
- **Doğru bitiş:** Karşı kol önde, karşı bacak geride; gövde yalnızca hafif öne eğik
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Standing bird dog with support. Equipment: one sturdy chair.
Frame 1: Standing tall beside a grey chair with a wooden frame, LEFT hand resting on the backrest, feet hip-width.
Frame 2: LEFT hand still on the backrest; the RIGHT arm reaches straight forward at shoulder height while the LEFT leg extends straight back about 30 degrees; the RIGHT leg is the standing leg. OPPOSITE arm and leg. Torso only slightly tilted forward.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

## Orta öncelik (19)

### `butt_kicks` · Topukları kalçaya çekme

- **Hatalı dosya:** `butt_kicks_b.webp`
- **Sorun:** İki karede de aynı bacak kalkık; sırayla yapıldığı anlaşılmıyor.
- **Doğru başlangıç:** Sağ topuk kalçaya yakın
- **Doğru bitiş:** Sol topuk kalçaya yakın
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Butt kicks. Equipment: none.
Frame 1: Light jog in place: RIGHT heel pulled up towards the buttocks, right knee pointing down, arms in running position.
Frame 2: Mirror moment of the same jog: LEFT heel pulled up, left knee pointing down, RIGHT foot on the floor, arms swapped.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `plank_jack` · Plank Jack

- **Hatalı dosya:** `plank_jack.webp`, `plank_jack_b.webp`
- **Sorun:** İki karede de ayaklar açık; bitişik kare yok.
- **Doğru başlangıç:** Yüksek plank, ayaklar bitişik
- **Doğru bitiş:** Yüksek plank, ayaklar omuzdan geniş
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Plank jack. Equipment: none.
Frame 1: High plank, hands under the shoulders, body straight, feet TOGETHER.
Frame 2: Same high plank, feet jumped WIDE apart (wider than the shoulders), hips at exactly the same height.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `skater_jump` · Patenci sıçrayışı

- **Hatalı dosya:** `skater_jump_b.webp`
- **Sorun:** İki karede de aynı yana iniş var; yan değişmiyor.
- **Doğru başlangıç:** Sağ ayak üzerinde iniş, sol bacak çaprazdan arkada
- **Doğru bitiş:** Sol ayak üzerinde iniş, sağ bacak çaprazdan arkada
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Skater jump. Equipment: none.
Frame 1: Landing on the RIGHT foot with a soft bent knee, LEFT leg crossed behind without weight, torso leaning slightly forward, on the right side of the frame.
Frame 2: Landing on the LEFT foot, RIGHT leg crossed behind without weight, mirrored arms, on the left side of the frame.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `ankle_circles` · Ayak bileği çevirme

- **Hatalı dosya:** `ankle_circles.webp`, `_b`, `_c`, `_d`
- **Sorun:** Kişi ayakta; metin oturarak anlatıyor.
- **Doğru başlangıç:** Sandalyede oturur, bir ayak yerden kalkık
- **Doğru bitiş:** Ayak ucu daire boyunca dört yönde
- **Gereken kare:** 4

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 4 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated ankle circles. Equipment: one sturdy chair.
Frame 1: Sitting tall on a chair, one foot lifted a little off the floor, toes pointing UP.
Frame 2: Same pose, the lifted foot turned OUTWARD.
Frame 3: Same pose, toes pointing DOWN.
Frame 4: Same pose, the lifted foot turned INWARD.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `hip_circles` · Kalça çevirme

- **Hatalı dosya:** `hip_circles.webp`, `_b`, `_c`, `_d`
- **Sorun:** Duvar desteği görünmüyor; metin bir elle duvara tutunmayı söylüyor.
- **Doğru başlangıç:** Bir el duvarda, diz önde kalkık
- **Doğru bitiş:** Diz öne, yana ve arkaya giden daire boyunca
- **Gereken kare:** 4

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 4 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Standing hip circles. Equipment: a plain wall in the same warm-grey colour.
Frame 1: Standing tall, one hand on a wall, the outside knee lifted in FRONT at hip height.
Frame 2: Same support, the lifted knee opened to the SIDE.
Frame 3: Same support, the bent leg moved BEHIND the body, knee pointing down and out.
Frame 4: Same support, the leg passing close to the standing leg on its way forward.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `hamstring_stretch` · Arka uyluk esnetme

- **Hatalı dosya:** `hamstring_stretch.webp`, `hamstring_stretch_b.webp`
- **Sorun:** Kişi ayakta ve topuk sandalyede; metin sandalyede oturarak anlatıyor.
- **Doğru başlangıç:** Sandalye kenarında oturur, bir bacak önde, topuk yerde
- **Doğru bitiş:** Sırt düz, kalçadan öne eğik
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated hamstring stretch. Equipment: one sturdy chair.
Frame 1: Sitting on the front edge of a chair, one leg straight in front with the heel on the floor, the other knee bent, torso upright.
Frame 2: Same legs, torso hinged forward from the hips with a flat back, hands resting on the bent thigh.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `upper_trap_stretch` · Boyun-omuz esnetme

- **Hatalı dosya:** `upper_trap_stretch.webp`, `upper_trap_stretch_b.webp`
- **Sorun:** Kişi ayakta ve eli başında; metin oturup oturduğu yerin kenarını tutmayı söylüyor, el başa konmuyor.
- **Doğru başlangıç:** Dik oturur, bir el sandalyenin kenarında
- **Doğru bitiş:** Baş kendi gücüyle karşı yana eğik, diğer kol serbest; başa dokunan el yok
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated upper trapezius stretch. Equipment: one sturdy chair.
Frame 1: Sitting tall on a chair, RIGHT hand holding the side edge of the seat, head upright.
Frame 2: Head gently tilted to the LEFT on its own, LEFT hand resting relaxed on the left thigh, no hand touching the head, RIGHT shoulder low, RIGHT hand still holding the seat.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `seated_towel_row` · Oturarak izometrik havlu çekişi

- **Hatalı dosya:** `seated_towel_row.webp`, `seated_towel_row_b.webp`
- **Sorun:** Bacaklar düz; metin dizleri hafif bükük istiyor.
- **Doğru başlangıç:** Yerde dik oturur, dizler hafif bükük, havlu ayak tabanlarının ortasında, kollar önde
- **Doğru bitiş:** Dirsekler geride, sırt dik, ayaklar havluyu itiyor; dizler hâlâ hafif bükük
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated isometric towel row. Equipment: exercise mat and one strong towel.
Frame 1: Sitting tall on the mat, knees slightly bent, towel looped around the middle of both soles, one end in each hand, arms reaching forward.
Frame 2: Same seat and same slight knee bend, elbows pulled back beside the ribs, towel tight, feet pressing into it, back tall.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `seated_thoracic_rotation` · Oturarak gövde döndürme

- **Hatalı dosya:** `seated_thoracic_rotation.webp`, `_b`, `_c`, `_d`
- **Sorun:** El dizde ve sandalye arkasında; metin kolları göğüste çapraz ister.
- **Doğru başlangıç:** Kollar çapraz, gövde önde
- **Doğru bitiş:** Gövde sağa, ortaya, sola dönük; kalça sabit
- **Gereken kare:** 4

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 4 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated thoracic rotation. Equipment: one sturdy chair.
Frame 1: Sitting tall on a chair, feet flat, arms crossed on the chest, chest facing forward.
Frame 2: Chest rotated to the RIGHT, hips and knees still facing forward.
Frame 3: Back to the centre, identical to frame 1.
Frame 4: Chest rotated to the LEFT, hips and knees still facing forward.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `standing_side_crunch` · Standing Side Crunch

- **Hatalı dosya:** `standing_side_crunch.webp`, `standing_side_crunch_b.webp`
- **Sorun:** Bir el belde, diz öne kalkıyor; metin iki eli başın yanında, dizi yanda ister.
- **Doğru başlangıç:** Dik duruş, iki elin parmak uçları başın yanında
- **Doğru bitiş:** Aynı tarafın dizi yanda, dirseğe yakın
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Standing side crunch. Equipment: none.
Frame 1: Standing tall, fingertips of BOTH hands beside the head, elbows wide.
Frame 2: One knee lifted out to the SIDE while the elbow of the SAME side moves down towards it; the other elbow stays wide.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `standing_pelvic_tilt` · Duvarda pelvik tilt

- **Hatalı dosya:** `standing_pelvic_tilt.webp`, `standing_pelvic_tilt_b.webp`
- **Sorun:** Kareler arasında bel hareketi görünmüyor.
- **Doğru başlangıç:** Sırt duvarda, bel ile duvar arasında küçük boşluk
- **Doğru bitiş:** Bel duvara yakın, boşluk kapanmış
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Standing pelvic tilt. Equipment: a plain wall in the same warm-grey colour.
Frame 1: Back and buttocks against a wall, feet one step forward, knees slightly bent, a clearly visible small gap between lower back and wall, arms relaxed.
Frame 2: Same pose, pelvis tilted backward: the gap between lower back and wall is closed. Knees unchanged.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `pelvic_tilt` · Pelvik tilt

- **Hatalı dosya:** `pelvic_tilt.webp`, `pelvic_tilt_b.webp`
- **Sorun:** İki kare neredeyse aynı.
- **Doğru başlangıç:** Sırtüstü, dizler bükük, belin altında doğal boşluk
- **Doğru bitiş:** Bel yere yakın, kalça yerde
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: side, camera close to floor level view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Lying pelvic tilt. Equipment: exercise mat.
Frame 1: Lying on the back, knees bent, feet flat, a clearly visible natural gap under the lower back.
Frame 2: Same pose, pelvis tilted backward: the lower back touches the mat. The buttocks stay ON the mat.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `scapular_retraction` · Kürek kemiklerini birbirine yaklaştırma

- **Hatalı dosya:** `scapular_retraction.webp`, `scapular_retraction_b.webp`
- **Sorun:** İki kare neredeyse aynı; önden kürek kemiği hareketi seçilmiyor.
- **Doğru başlangıç:** Arkadan görünüm, omuzlar rahat
- **Doğru bitiş:** Kürek kemikleri belirgin biçimde yakın
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: back view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Scapular retraction. Equipment: none.
Frame 1: Standing seen from behind, arms relaxed at the sides, shoulder blades in a neutral, wide position. Racerback top so the shoulder blades are visible.
Frame 2: Same view, shoulder blades clearly drawn together, shoulders not raised.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `towel_pull_apart` · Havluyla izometrik çekiş

- **Hatalı dosya:** `towel_pull_apart_b.webp`
- **Sorun:** Havlu direnç bandı gibi uzamış; havlu uzamaz.
- **Doğru başlangıç:** Havlu göğüs hizasında gergin
- **Doğru bitiş:** Aynı el aralığı, havlu gergin, kürek kemikleri yakın
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Isometric towel pull-apart. Equipment: one small rolled towel.
Frame 1: Standing, holding a rolled towel at chest height, arms almost straight, hands shoulder-width apart, towel lightly tensioned.
Frame 2: Same hand distance (the towel does NOT stretch or get longer), visible effort in the arms and upper back, shoulder blades drawn together, chest open.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `prone_elbow_row` · Yüzüstü dirsek çekişi

- **Hatalı dosya:** `prone_elbow_row_b.webp`
- **Sorun:** İkinci karede kollar başın üstünde uzanıyor; dirseklerin geriye çekildiği kare yok.
- **Doğru başlangıç:** Yüzüstü, dirsekler bükük, eller göğsün yanında
- **Doğru bitiş:** Dirsekler tavana doğru geride, kürek kemikleri yakın
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Prone elbow row. Equipment: exercise mat and one small folded towel.
Frame 1: Lying face down, forehead on a small folded towel, elbows bent, hands on the mat beside the shoulders.
Frame 2: Same position, both elbows lifted off the mat and drawn back towards the ribs, hands just off the mat, shoulder blades drawn together, forehead still on the towel.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `pick_up_hinge` · Yerden nesne alma

- **Hatalı dosya:** `pick_up_hinge.webp`, `pick_up_hinge_b.webp`
- **Sorun:** Yerde alınacak nesne yok.
- **Doğru başlangıç:** Kalça geride, dizler bükük, eller yerdeki kutuda
- **Doğru bitiş:** Kutu gövdeye yakın, dik duruş
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: exact side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Picking up an object from the floor. Equipment: one small light cardboard box.
Frame 1: Hips pushed back, knees bent, flat back, both hands gripping a small light box on the floor just in front of the feet.
Frame 2: Standing tall, holding the same small box close to the body at waist height.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `diaphragmatic_breathing` · Diyafram nefesi

- **Hatalı dosya:** `diaphragmatic_breathing.webp`
- **Sorun:** Kişi ayakta, tek kare; metin oturarak, bir el göğüste bir el karında anlatıyor.
- **Doğru başlangıç:** Oturur, bir el göğüste, bir el karında; karın düz
- **Doğru bitiş:** Aynı duruş, karın öne yükselmiş
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter side view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated belly breathing. Equipment: one sturdy chair.
Frame 1: Sitting comfortably upright on a chair, one hand on the chest, one hand on the belly, belly relaxed and flat (end of exhale).
Frame 2: Same pose, belly gently expanded under the hand (end of inhale), shoulders low.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `extended_exhale` · Uzun nefes verme

- **Hatalı dosya:** `extended_exhale.webp`
- **Sorun:** Kişi ayakta; metin rahatça oturmayı söylüyor.
- **Doğru başlangıç:** Oturur, burundan nefes alır
- **Doğru bitiş:** Aynı duruş, dudaklar hafif aralık, nefes verir
- **Gereken kare:** 2

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photos, 4:3, 2 separate frames of the same shoot.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Identical camera, framing, body size, clothing and light in every frame. Do not zoom, crop or re-frame.
Keep the parts of the body that stay in contact with the floor in the same place in every frame unless the frame text says otherwise.
Exercise: Seated extended exhale. Equipment: one sturdy chair.
Frame 1: Sitting comfortably upright on a chair, hands resting on the thighs, mouth closed, calm face, eyes closed (inhale).
Frame 2: Same pose, lips slightly parted in a gentle exhale, shoulders relaxed.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

### `box_breathing` · Kutu nefesi

- **Hatalı dosya:** `box_breathing.webp`
- **Sorun:** Kişi ayakta; metin rahatça oturmayı söylüyor.
- **Doğru başlangıç:** Oturur, eller uyluklarda
- **Doğru bitiş:** Tek kare yeterli
- **Gereken kare:** 1

```
Use the attached photo as the reference for the model, clothing, studio and light.
Photorealistic fitness instruction photo, 4:3, 1 separate frame.
Same woman: athletic, dark hair in a ponytail, sage-green fitted sports top, long dark olive leggings, light grey-white sneakers.
Seamless warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow.
Camera: three-quarter front view, hip height, 50 mm look, full body visible with space above the head and below the feet.
Do not crop the body.
Exercise: Seated box breathing. Equipment: one sturdy chair.
Frame 1: Sitting comfortably upright on a chair, hands resting on the thighs, shoulders relaxed, eyes closed, calm face.
Anatomically correct hands, feet and joints. No text, logos, arrows or extra objects.
```

## Düşük öncelik (31)

Hareket doğru anlaşılıyor. Yenilenirse bir sonraki görsel turunda birlikte yapılabilir.

| Hareket | Not |
|---|---|
| `bulgarian_split_squat`, `box_squat`, `decline_push_up`, `incline_plank`, `incline_mountain_climber` | Metin sandalyeyi duvara dayatıyor, görselde duvar yok. Aynı eksik aşağıdaki `incline_push_up` ve `sit_to_stand` için de geçerli. |
| `wall_sit` | Eller uyluğun üstünde duruyor; metin elleri uyluğa bastırmamayı söylüyor. |
| `burpee`, `step_back_burpee` | Ayakta karesi solda, diğer kareler sağda; kişi yatayda yer değiştiriyor. Bir karede kıyafet farklı. |
| `incline_push_up` | Sandalye kahverengi; öteki hareketlerde siyah ya da gri. |
| `side_lunge` | Başlangıçta ayaklar metindekinden geniş. |
| `bicycle_crunch`, `glute_bridge`, `sumo_squat`, `band_pull_apart` | Kareler arasında ölçek ya da açı farkı. |
| `calf_raise` | Kişi çıplak ayaklı; diğer hareketlerde ayakkabılı. |
| `wall_angel` | Ayaklar duvara çok yakın; metin bir adım önde diyor. |
| `neck_rotation`, `neck_side_bend` | Kişi ayakta. Metin oturarak ya da ayakta yapmaya izin veriyor, yanlış değil. |
| `childs_pose`, `hip_flexor_stretch`, `seated_forward_fold`, `dumbbell_reverse_lunge` | Kareler arasında kamera açısı ve kadraj değişiyor. |
| `standing_quad_stretch`, `high_knees`, `standing_trunk_rotation` | Kıyafet diğer görsellerden farklı. |
| `dumbbell_thruster` | `_c` karesinde dambıllar üst kenara değiyor. |
| `heel_toe_walk` | Topuk ile parmak ucu arasında boşluk var. |
| `sit_to_stand` | Tam oturur kare yok. |
| `wrist_mobility` | Yakın plan; diğerleri boydan. İçerik doğru. |
| `dumbbell_kickback` | Üst kol tam yatay değil; hareket yine anlaşılıyor. |
| `hip_hinge_drill` | Ellerin yeri metinle tam örtüşmüyor (metin: eller kalçada). |

## Ölçeği kodla düzeltilemeyen 33 hareket

Kareler arası büyüklük bu hareketlerde ölçülemediği için otomatik düzeltilmedi. Tek tek bakıldığında:

- **7 hareket** zaten yenilenecek; ölçek de o sırada eşitlenir: `prone_elbow_row`, `side_plank`, `hip_circles`, `plank_jack`, `seated_thoracic_rotation`, `skater_jump`, `towel_pull_apart`.
- **11 harekette** fark görülüyor ama hareket anlaşılıyor (düşük öncelik): `glute_bridge`, `hip_flexor_stretch`, `bicycle_crunch`, `childs_pose`, `dumbbell_reverse_lunge`, `dumbbell_thruster`, `high_knees`, `seated_forward_fold`, `side_lunge`, `standing_trunk_rotation`, `sumo_squat`.
- **15 harekette** gözü rahatsız eden bir fark görülmedi: `barbell_glute_bridge`, `cat_cow`, `dumbbell_glute_bridge`, `floor_to_stand`, `superman`, `barbell_deadlift`, `barbell_rdl`, `bird_dog`, `jumping_jack`, `leg_raise`, `open_book`, `shadow_boxing`, `skater_step`, `step_jack`, `ytw_raise`.

Bu değerlendirme gözledir, ölçüm değildir. Yeni fotoğraf olmadan kodla zorlanması önerilmez.

## Doğru olduğu özellikle kontrol edilenler

Karşı kol ve bacak ya da sıra değişimi hatası beklenen şu hareketler doğru: `march_in_place`, `high_knees`, `mountain_climber`, `incline_mountain_climber`, `bird_dog`, `bicycle_crunch`, `single_leg_rdl`, `dumbbell_single_leg_rdl`.
