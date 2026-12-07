# ChatGPT görsel istemleri (telefondan) + evde otomatik yerleştirme

Bu dosya `tool/assets/evenly_images.py prompts` ile üretilir; elle düzenleme, betiği düzenle.

## Önceki görseller neden birbirine benzedi?
1. **Aynı sohbette art arda üretim:** ChatGPT sohbetteki önceki görseli referans alıyor; ikinciden sonra hepsi ilkine benziyor.
2. **Eklenen ekran görüntüleri:** ekranlarda eski (loş, kahverengi) görseller var; model o tarzı kopyalıyor.
3. **Ortak uzun stil metni:** her istemde aynı ışık/palet cümlesi vardı.

Yeni yöntem üçünü de kaldırıyor: **her görsel ayrı sohbette**, ekran görüntüsü **yok**, her görselin ışığı ve fotoğraf dili ayrı.

## Telefonda bir kez: ChatGPT Projesi
1. ChatGPT > Projeler > Yeni proje: adı `Evenly görseller`.
2. Projenin **Talimatlar** kısmına aşağıdaki kutuyu yapıştır.
3. Proje **belleğini** mümkünse "yalnızca proje" yap (diğer sohbetlerden etkilenmesin).

```
Each chat in this project creates exactly ONE image for a home-fitness app.
- Photorealistic and natural unless the message asks for an illustration.
- No text, letters, numbers, logos, watermarks or brand names anywhere in the image.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.
- Do NOT use any earlier image as a reference. Follow the person, place, light and
  style written in the message exactly; never default to a dim brown room.
- Just create the image; do not ask questions first.
```

## Her görsel için (telefonda)
1. Projede **yeni sohbet** aç.
2. Aşağıdan **tek bir satırı** kopyalayıp gönder. Satır `Evenly NN` ile başlar; sohbet başlığı da bu olur, evde bulmak kolaylaşır.
3. Beğenmezsen aynı sohbette düzeltme iste. Bir sonraki görsel için **yine yeni sohbet**.
4. Telefonda indirmen gerekmez; görseller ChatGPT'de kalır.

## Evde: indir ve otomatik yerleştir
1. Bilgisayarda ChatGPT'yi aç, yeni bir klasör oluştur (ör. `C:\evenly_yeni`).
2. Her sohbetten beğendiğin görseli indir. İki yoldan biri:
   - **Önerilen:** dosyayı koda göre adlandır: `07.png`, `07_tempo_up.png` ya da yalnızca `tempo_up.png`
     (yerel ChatGPT/ajanın dosyalara erişebiliyorsa ona "her sohbetteki son görseli `Evenly NN` başlığındaki NN ile adlandırıp
     bu klasöre kaydet" de).
   - **Ad vermeden:** görselleri **01'den başlayarak sırayla** indir; betik `--order` ile indirme sırasına göre eşler.
     Atladığın kod olursa sıra kayar: o zaman adlandırma yolunu kullan.
3. Önce deneme (hiçbir şeyi değiştirmez, `asset_backup/onizleme.html` ile eşlemeyi gösterir):

```
python -X utf8 tool/assets/evenly_images.py import C:\evenly_yeni
```

4. Eşleme doğruysa uygula (ölçüye kırpar, WebP yapar, doğru klasöre doğru adla koyar, eskisini `asset_backup/`a kopyalar):

```
python -X utf8 tool/assets/evenly_images.py import C:\evenly_yeni --apply
```

5. Uygulamayı yeniden başlat (hot reload görseli yenilemez). Olmayan kod atlanır, eski görsel kalır; istediğin kadarını yapman yeterli.
   Pillow yoksa: `pip install pillow`.

Öncelik önerisi: 01–23 program kartları (en çok görünen), sonra 24–30 sabit kartlar, 31–36 hedefler, 37–43 hareket türleri.
Öğretici hareket görsellerine (`exercises/`) ve bölge çizimlerine (`regions/`) bilerek dokunulmuyor.

## İstemler (43 görsel)


### Kısa molalar

**01** → `assets/evenly/programs/desk_break.webp` (1250×550)
```
Evenly 01 - Desk break (2-minute stretch at work). Image: a South Asian man in his 40s, average build, shirt sleeves rolled up, standing beside his home-office desk with a laptop, reaching both arms overhead in a big stretch. Style: bright clean commercial photo, white walls, midday daylight, crisp and airy, a green plant. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**02** → `assets/evenly/programs/neck_shoulder_break.webp` (1250×550)
```
Evenly 02 - Neck & shoulder break. Image: an East Asian woman in her 60s with short grey hair and a knit cardigan, sitting on a kitchen chair, gently tilting her head to one side, eyes closed. Style: soft morning window light, pale blue-grey kitchen, quiet documentary style, close framing on head and shoulders. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**03** → `assets/evenly/programs/low_back_hips_break.webp` (1250×550)
```
Evenly 03 - Low back & hips break. Image: a Black man in his 30s with a larger body, t-shirt and joggers, in a kneeling hip-flexor stretch on a living-room rug next to a sofa. Style: warm late-afternoon golden side light, low camera angle, 35mm film look with fine grain. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**04** → `assets/evenly/programs/breath_break.webp` (1250×550)
```
Evenly 04 - Breathing break. Image: a Middle Eastern woman in her 20s with curly hair and a loose sweater, sitting cross-legged on a balcony with one hand on her belly, breathing slowly. Style: blue hour at dusk, blurred city lights behind, one warm lamp glow, cinematic. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```

### Kilo verme ve kondisyon

**05** → `assets/evenly/programs/active_start.webp` (1250×550)
```
Evenly 05 - Active Start (easy cardio for beginners). Image: a Latina woman in her 50s with a larger body and a bright coral t-shirt, smiling while marching in place in a living room with big windows. Style: sunny optimistic lifestyle photo, strong warm morning sun, saturated cheerful colors. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**06** → `assets/evenly/programs/tempo_up.webp` (1250×550)
```
Evenly 06 - Tempo Up (short hard intervals). Image: a slim white man in his 20s in running shorts doing fast high knees on a park path. Style: outdoor sports photo, early morning, dew and green trees, slight motion blur on the legs, dynamic diagonal composition. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**07** → `assets/evenly/programs/quiet_cardio.webp` (1250×550)
```
Evenly 07 - Quiet Cardio (no jumping, apartment friendly). Image: a Black woman in her 30s with braids and headphones doing a quiet step-touch on a wooden floor in a small apartment. Style: night scene, one warm table lamp, city window behind, cozy and intimate. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**08** → `assets/evenly/programs/conditioning_base.webp` (1250×550)
```
Evenly 08 - Conditioning Base. Image: a Mediterranean man in his 50s with a grey beard, average build, doing step-ups on the bottom step of a staircase at home. Style: overcast soft daylight, light Scandinavian interior, muted natural colors, editorial. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**09** → `assets/evenly/programs/conditioning_two.webp` (1250×550)
```
Evenly 09 - Conditioning 2 (next level). Image: an athletic white woman in her 40s doing a squat-to-reach on a rooftop terrace, wind in her hair. Style: sunset, orange and pink sky filling the frame, wide shot, person fairly small, epic. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```

### Kas geliştirme

**10** → `assets/evenly/programs/strength_start.webp` (1250×550)
```
Evenly 10 - Strength Start (learn squat, push, pull). Image: an East Asian woman in her 30s with a ponytail doing a slow bodyweight squat with arms forward. Style: minimal high-key studio-like room, concrete floor, white daylight, clean graphic shapes. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**11** → `assets/evenly/programs/bodyweight_strength.webp` (1250×550)
```
Evenly 11 - Bodyweight Strength (push-ups, lunges). Image: a fit Black man in his 30s with a natural, not bulky, physique doing a push-up on a balcony with a brick wall. Style: hard side light from the left, strong shadows, grey and sage tones, low-key dramatic. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**12** → `assets/evenly/programs/dumbbell_strength.webp` (1250×550)
```
Evenly 12 - Dumbbell Strength. Image: a Middle Eastern woman in her 40s wearing a sport hijab doing a one-arm dumbbell row with one knee on a bench in a garage home gym. Style: cool fluorescent light mixed with warm daylight from an open garage door, gritty documentary. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**13** → `assets/evenly/programs/lower_body.webp` (1250×550)
```
Evenly 13 - Lower Body Strength. Image: a fit white man in his 60s doing a reverse lunge on grass in a backyard, fence and plants behind. Style: bright summer daylight, saturated greens, shot from a low angle, crisp. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```

### Duruş

**14** → `assets/evenly/programs/upright_easy.webp` (1250×550)
```
Evenly 14 - Upright & Easy (gentle posture). Image: a South Asian woman in her 70s with white hair in a bun sitting tall on a chair beside a bookshelf, shoulders relaxed, gentle smile. Style: soft cream midday light, warm whites and wood, calm portrait. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**15** → `assets/evenly/programs/back_scapula.webp` (1250×550)
```
Evenly 15 - Back & Shoulder Blades. Image: a Latino man in his 30s seen from behind at an angle, squeezing his shoulder blades together while pulling a resistance band apart in a home office. Style: neutral even light, white and pale wood, focus on the upper back, clean. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**16** → `assets/evenly/programs/core_pelvis.webp` (1250×550)
```
Evenly 16 - Core & Pelvis Control. Image: a white woman in her 30s with freckles lying on a mat doing a dead-bug exercise. Style: top-down overhead camera, light wooden floor, plant leaves at the frame edge, airy and bright. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**17** → `assets/evenly/programs/upper_posture.webp` (1250×550)
```
Evenly 17 - Upper Body & Posture. Image: an East Asian man in his 40s with glasses doing a wall angel with his back flat against a pale sage-green wall. Style: even soft light, minimal, lots of flat wall color, calm. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```

### Esneklik

**18** → `assets/evenly/programs/flexible_mobile.webp` (1250×550)
```
Evenly 18 - Flexible & Mobile. Image: a Black woman in her 20s with short natural hair in a deep lunge with a torso twist in a room full of plants. Style: golden hour sunbeams streaming in, green and warm yellow, glowing. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**19** → `assets/evenly/programs/hip_opener.webp` (1250×550)
```
Evenly 19 - Hip Opener. Image: a white man in his 50s with a larger body in a supported 90/90 hip stretch on a carpet, using a cushion. Style: cozy evening living room, warm floor lamp, soft shadows. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**20** → `assets/evenly/programs/evening_unwind.webp` (1250×550)
```
Evenly 20 - Evening Unwind. Image: a Latina woman in her 40s in loungewear lying on her back on a bed, knees falling to one side in a gentle twist. Style: dim warm bedside light, very calm, deep shadows, intimate. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**21** → `assets/evenly/programs/morning_opener.webp` (1250×550)
```
Evenly 21 - Morning Opener. Image: a Middle Eastern man in his 30s stretching his arms wide next to an open window, curtains moving. Style: sunrise, pale peach and pink light, hazy, fresh. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```

### Denge

**22** → `assets/evenly/programs/balance_daily.webp` (1250×550)
```
Evenly 22 - Balance & Daily Strength. Image: a Black woman in her 60s standing on one leg on a garden path, one hand hovering near a wooden fence. Style: overcast soft outdoor light, natural greens, documentary. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```
**23** → `assets/evenly/programs/steady_steps.webp` (1250×550)
```
Evenly 23 - Steady Steps. Image: an East Asian man in his 70s walking heel-to-toe along a line of paving stones in a park. Style: autumn, orange leaves, soft afternoon light, wide shot. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.
```

### Sabit kartlar

**24** → `assets/evenly/cards/today_hero.webp` (1080×1350)
```
Evenly 24 - Today tab hero (before onboarding). Image: two friends in their 30s, a man and a woman of different ethnicities, laughing together after a home workout in a kitchen, subjects in the upper half. Style: bright morning sun, candid lifestyle photo, warm and joyful. Format: tall portrait (2:3). Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```
**25** → `assets/evenly/cards/daily_session.webp` (1600×900)
```
Evenly 25 - Daily session card. Image: close-up of hands unrolling a sage-green exercise mat on a wooden floor, a water bottle and a phone beside it, no face. Style: morning light, shallow depth of field, detail shot. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```
**26** → `assets/evenly/cards/coach_hero.webp` (1080×1350)
```
Evenly 26 - AI camera coach hero. Image: a phone propped on a shelf in the foreground with an unreadable screen, a woman in her 40s doing a squat two meters behind it. Style: calm modern room, subtle cool blue (#9DB8E0) light accents, tech but warm. Format: tall portrait (2:3). Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```
**27** → `assets/evenly/cards/coach_teaser.webp` (1600×900)
```
Evenly 27 - AI coach teaser. Image: over-the-shoulder view of a man in his 50s looking at a phone on a small tripod in a living room. Style: cool blue evening tones, cinematic. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```
**28** → `assets/evenly/cards/mind_card.webp` (1600×900)
```
Evenly 28 - Mind: breathing, sounds, sleep. Image: a cup of tea and a lit candle on a windowsill, raindrops on the glass, no person. Style: blue hour, amber and deep blue tones, moody still life. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```
**29** → `assets/evenly/cards/progress_card.webp` (1600×900)
```
Evenly 29 - Progress (empty state). Image: a rolled exercise mat, a folded towel and a closed notebook with a pencil on a light wooden bench, no person. Style: top-down flat lay, clean bright daylight, minimal. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```
**30** → `assets/evenly/cards/onboarding_hero.webp` (1080×1920)
```
Evenly 30 - Onboarding background. Image: a woman in her 50s stepping out onto a sunny balcony with plants and stretching, seen from inside, person in the upper half. Style: bright fresh daylight, vertical framing, lower half calm and simple. Format: tall portrait (2:3). Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.
```

### Hedef kartları

**31** → `assets/evenly/goals/loseWeight.webp` (1024×1024)
```
Evenly 31 - Goal: lose weight. Image: hands tying running shoes on a doorstep, only hands and shoes visible. Style: morning street light, warm amber tones, detail shot. Format: square (1:1). Text is drawn over the bottom third: keep the bottom third simple.
```
**32** → `assets/evenly/goals/buildMuscle.webp` (1024×1024)
```
Evenly 32 - Goal: build muscle. Image: close-up of a hand gripping a dumbbell resting on a concrete floor. Style: hard side light, grey tones, high contrast. Format: square (1:1). Text is drawn over the bottom third: keep the bottom third simple.
```
**33** → `assets/evenly/goals/posture.webp` (1024×1024)
```
Evenly 33 - Goal: better posture. Image: side silhouette of a person sitting tall on a chair in front of a bright window. Style: clean minimal silhouette, white and soft grey. Format: square (1:1). Text is drawn over the bottom third: keep the bottom third simple.
```
**34** → `assets/evenly/goals/flexibility.webp` (1024×1024)
```
Evenly 34 - Goal: flexibility. Image: hands and feet of a person in a forward fold on a wooden floor, a plant leaf in the foreground. Style: soft green light, shallow focus. Format: square (1:1). Text is drawn over the bottom third: keep the bottom third simple.
```
**35** → `assets/evenly/goals/conditioning.webp` (1024×1024)
```
Evenly 35 - Goal: conditioning. Image: a jump rope lying on a park path, no person. Style: sunrise, long shadows, golden. Format: square (1:1). Text is drawn over the bottom third: keep the bottom third simple.
```
**36** → `assets/evenly/goals/balance.webp` (1024×1024)
```
Evenly 36 - Goal: balance. Image: a bare foot standing on smooth river stones, the other foot lifted. Style: calm water, soft overcast light, serene. Format: square (1:1). Text is drawn over the bottom third: keep the bottom third simple.
```

### Hareket türleri (çizim, bilerek aynı dil)

**37** → `assets/evenly/categories/cardio.webp` (1200×800)
```
Evenly 37 - Exercise type: cardio. Image: a figure jogging on the right side of the frame, background warm amber #D9A66C. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
**38** → `assets/evenly/categories/strength.webp` (1200×800)
```
Evenly 38 - Exercise type: strength. Image: a figure in a squat holding a dumbbell on the right side of the frame, background slate grey #5B6470. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
**39** → `assets/evenly/categories/mobility.webp` (1200×800)
```
Evenly 39 - Exercise type: mobility. Image: a figure rotating the torso on the right side of the frame, background sage green #8FC1A1. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
**40** → `assets/evenly/categories/flexibility.webp` (1200×800)
```
Evenly 40 - Exercise type: flexibility. Image: a figure in a side-bend stretch on the right side of the frame, background soft terracotta #C98B73. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
**41** → `assets/evenly/categories/balance.webp` (1200×800)
```
Evenly 41 - Exercise type: balance. Image: a figure standing on one leg on the right side of the frame, background pale blue #9DB8E0. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
**42** → `assets/evenly/categories/functional.webp` (1200×800)
```
Evenly 42 - Exercise type: functional. Image: a figure standing up from a chair on the right side of the frame, background warm sand #CDB892. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
**43** → `assets/evenly/categories/breathing.webp` (1200×800)
```
Evenly 43 - Exercise type: breathing. Image: a seated figure with soft circular rings around the chest on the right side of the frame, background deep teal #2F6B6A. Style: flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns. Format: wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below. Text is drawn at the top-left: keep the figure on the right.
```
