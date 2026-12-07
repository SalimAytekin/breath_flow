# ChatGPT'ye yapıştırılacak hazır mesajlar

Her bölüm **ayrı bir ChatGPT sohbeti**. Yapman gereken:
1. Yeni sohbet aç, bölümde yazan ekran görüntülerini (`docs/design/screens/`) ekle.
2. Bölümdeki kutunun içini olduğu gibi kopyalayıp yapıştır.
3. ChatGPT her görseli tek tek yapar, kırpar, WebP yapıp indirme bağlantısı verir. Beğenmezsen
   "redo #2: ..." diye düzeltme iste; beğenince "next" yaz.
4. İnen dosyayı aynı adla klasörüne koy (eskisinin üstüne yaz). Kod değişmez.

Neden bu gruplar: aynı ekranda yan yana duran görseller aynı sohbette üretilir, böylece ChatGPT
birbirine benzetmemesi gerektiğini bilir. Her görselde kişi, yaş, mekân, ışık ve kadraj ayrı yazıldı.
Öğretici hareket görsellerine (`exercises/`, 102 adet) dokunulmuyor: hareketi doğru göstermeleri için
tutarlı kalmaları gerekiyor. Bölge kartları (`regions/`) zaten sade çizim; şimdilik kalabilir.

Önerilen sıra: 1 → 2 → 3 → 4 → 5 (programlar, en çok görünen) → 6 → 7 → 8.


## 1. Kısa molalar (Bugün ekranındaki yan yana kartlar)

**Sohbete eklenecek ekran görüntüleri:** `01_bugun.jpg`, `02_body.jpg`  
**Klasör:** `assets/evenly/programs/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- These are wide banner cards (1250x550). The title is drawn at the bottom-left, a badge at the top-right: put the person in the center-right, keep the left 40% and the bottom calm and simple.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. desk_break.webp (1250x550) — card: Desk break
   Man in his 40s, South Asian, average build, shirt sleeves rolled up, standing next to his home-office desk with laptop, reaching both arms overhead in a stretch. Bright midday daylight, white walls, a plant. Waist-up framing.
2. neck_shoulder_break.webp (1250x550) — card: Neck & shoulder break
   Woman in her 60s, East Asian, short grey hair, cardigan, sitting on a kitchen chair, gently tilting her head to the side, eyes closed. Soft morning light from a kitchen window, pale blue-grey tones. Close framing, head and shoulders.
3. low_back_hips_break.webp (1250x550) — card: Low back & hips break
   Man in his 30s, Black, larger body, t-shirt and joggers, on a living-room rug in a kneeling hip-flexor stretch next to a sofa. Late afternoon golden side light. Full body, low camera angle.
4. breath_break.webp (1250x550) — card: Breath break
   Woman in her 20s, Middle Eastern, curly hair, loose sweater, sitting cross-legged on a balcony at dusk with one hand on her belly, city lights blurred behind. Cool blue hour with a warm lamp glow.
```

## 2. Kilo verme ve kondisyon programları

**Sohbete eklenecek ekran görüntüleri:** `02_body.jpg`, `09_program_detay.jpg`  
**Klasör:** `assets/evenly/programs/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- These are wide banner cards (1250x550). The title is drawn at the bottom-left, a badge at the top-right: put the person in the center-right, keep the left 40% and the bottom calm and simple.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. active_start.webp (1250x550) — card: Active Start (low-impact cardio + basic strength, beginners)
   Woman in her 50s, Latina, larger body, bright t-shirt, smiling while marching in place in a sunny living room with big windows. Warm morning sun, fresh and optimistic. Full body.
2. tempo_up.webp (1250x550) — card: Tempo Up (intervals: short hard efforts)
   Man in his 20s, white, slim, running shorts, doing a fast high-knee step on a park path, slight motion blur on legs. Early morning outdoor light, green trees, dew. Dynamic diagonal composition.
3. quiet_cardio.webp (1250x550) — card: Quiet Cardio (no jumping, apartment friendly)
   Woman in her 30s, Black, braids, headphones, doing a quiet step-touch on a wooden floor in a small apartment at night, warm table lamp, city window behind.
4. conditioning_base.webp (1250x550) — card: Conditioning Base
   Man in his 50s, Turkish/Mediterranean look, grey beard, average build, doing a step-up on the bottom stair of a staircase at home. Overcast soft daylight, light-colored interior.
5. conditioning_two.webp (1250x550) — card: Conditioning 2 (next level)
   Woman in her 40s, white, athletic, doing a squat-to-reach in a rooftop terrace at sunset, sky orange and pink, wind in hair. Full body, wide sky.
```

## 3. Kas geliştirme programları

**Sohbete eklenecek ekran görüntüleri:** `02_body.jpg`, `09_program_detay.jpg`  
**Klasör:** `assets/evenly/programs/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- These are wide banner cards (1250x550). The title is drawn at the bottom-left, a badge at the top-right: put the person in the center-right, keep the left 40% and the bottom calm and simple.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. strength_start.webp (1250x550) — card: Strength Start (learn push, pull, squat, hinge)
   Woman in her 30s, East Asian, ponytail, doing a slow bodyweight squat with arms forward in a bright minimalist room with concrete floor. Clean white daylight, high-key.
2. bodyweight_strength.webp (1250x550) — card: Bodyweight Strength (push-ups, lunges)
   Man in his 30s, Black, muscular but natural, doing a push-up on a balcony with brick wall. Hard side light from the left, strong shadows, grey and sage tones.
3. dumbbell_strength.webp (1250x550) — card: Dumbbell Strength
   Woman in her 40s, Middle Eastern, headscarf (sport hijab), doing a dumbbell row with one knee on a bench in a garage home gym. Cool fluorescent + warm door light mix.
4. lower_body.webp (1250x550) — card: Lower Body Strength
   Man in his 60s, white, fit, doing a reverse lunge in a backyard on grass, fence and plants behind. Bright summer daylight, saturated greens.
```

## 4. Duruş programları

**Sohbete eklenecek ekran görüntüleri:** `02_body.jpg`, `09_program_detay.jpg`  
**Klasör:** `assets/evenly/programs/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- These are wide banner cards (1250x550). The title is drawn at the bottom-left, a badge at the top-right: put the person in the center-right, keep the left 40% and the bottom calm and simple.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. upright_easy.webp (1250x550) — card: Upright & Easy (gentle posture)
   Woman in her 70s, South Asian, white hair in a bun, sitting tall on a chair by a bookshelf, shoulders relaxed, gentle smile. Soft cream midday light.
2. back_scapula.webp (1250x550) — card: Back & Shoulder Blades
   Man in his 30s, Latino, viewed from behind/side, squeezing shoulder blades with a resistance band in a home office. Neutral light, white and wood tones, focus on the upper back.
3. core_pelvis.webp (1250x550) — card: Core & Pelvis Control
   Woman in her 30s, white, freckles, lying on a mat doing a dead-bug, shot from above, light wooden floor, plants at the edge. Top-down camera, airy and bright.
4. upper_posture.webp (1250x550) — card: Upper Body & Posture
   Man in his 40s, East Asian, glasses, doing a wall angel with back against a pale green wall. Even soft light, calm and clean.
```

## 5. Esneklik ve denge programları

**Sohbete eklenecek ekran görüntüleri:** `02_body.jpg`, `09_program_detay.jpg`  
**Klasör:** `assets/evenly/programs/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- These are wide banner cards (1250x550). The title is drawn at the bottom-left, a badge at the top-right: put the person in the center-right, keep the left 40% and the bottom calm and simple.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. flexible_mobile.webp (1250x550) — card: Flexible & Mobile
   Woman in her 20s, Black, short natural hair, in a deep lunge with a twist in a room full of plants, golden hour light streaming in, green and warm yellow.
2. hip_opener.webp (1250x550) — card: Hip Opener
   Man in his 50s, white, larger body, in a supported 90/90 hip stretch on a carpet in a cozy living room, warm floor lamp, evening.
3. evening_unwind.webp (1250x550) — card: Evening Unwind
   Woman in her 40s, Latina, pajamas-style loungewear, lying on her back with knees falling to one side on a bed, dim warm bedside light, very calm.
4. morning_opener.webp (1250x550) — card: Morning Opener
   Man in his 30s, Middle Eastern, stretching arms wide next to an open window at sunrise, curtains moving, pale peach light.
5. balance_daily.webp (1250x550) — card: Balance & Daily Strength
   Woman in her 60s, Black, standing on one leg in a garden path with one hand near a fence, overcast soft light, natural greens.
6. steady_steps.webp (1250x550) — card: Steady Steps
   Man in his 70s, East Asian, walking heel-to-toe along a line of paving stones in a park, autumn leaves, soft afternoon light.
```

## 6. Sabit kartlar (Bugün, Koç, Mind, İlerleme, Onboarding)

**Sohbete eklenecek ekran görüntüleri:** `01_bugun.jpg`, `03_koc.jpg`, `05_ilerleme.jpg`, `13_onboarding.jpg`  
**Klasör:** `assets/evenly/cards/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- Text is drawn on the lower part of the card: keep the person/subject in the upper or right part and the bottom-left calm.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. today_hero.webp (1080x1350) — card: Today hero card (shown before onboarding)
   Two friends in their 30s (one man, one woman, different ethnicities) laughing after a home workout in a bright kitchen, morning sun. Subjects in the upper right.
2. daily_session.webp (1600x900) — card: Daily session card
   Close-up of hands unrolling a sage-green mat on a wooden floor, a water bottle and a phone beside it, morning light. No face.
3. coach_hero.webp (1080x1350) — card: AI Coach tab hero
   A phone propped on a shelf in the foreground (screen not readable), a woman in her 40s doing a squat 2 m away, subtle cool-blue (#9DB8E0) light accents. Calm, tech but warm.
4. coach_teaser.webp (1600x900) — card: AI Coach teaser card
   Over-the-shoulder view of a man in his 50s looking at a phone on a tripod in a living room, cool blue evening tones.
5. mind_card.webp (1600x900) — card: Mind (breathing, sounds, sleep) card
   A cup of tea and a candle on a windowsill at blue hour, rain drops on the glass, no person. Amber and deep blue tones.
6. progress_card.webp (1600x900) — card: Progress empty-state card
   Still life: a rolled mat, a towel and a notebook with a pencil on a light wooden bench, top-down, clean bright daylight. No person, no readable text.
7. onboarding_hero.webp (1080x1920) — card: Onboarding background (tall)
   A woman in her 50s stepping out onto a sunny balcony and stretching, plants around, shot from inside, tall vertical framing, the lower half calm.
```

## 7. Hedef kartları (onboarding'deki hedef seçimi)

**Sohbete eklenecek ekran görüntüleri:** `13_onboarding.jpg`, `02_body.jpg`  
**Klasör:** `assets/evenly/goals/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- Text is drawn on the lower third: keep the subject center-right and the bottom 35% calm.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. loseWeight.webp (1024x1024) — card: Lose weight
   Running shoes being tied on a doorstep, morning street light, only hands and shoes visible. Warm amber tones.
2. buildMuscle.webp (1024x1024) — card: Build muscle
   Close-up of a hand gripping a dumbbell on a concrete floor, hard side light, grey tones.
3. posture.webp (1024x1024) — card: Better posture
   Side silhouette of a person sitting tall on a chair against a bright window, clean and minimal.
4. flexibility.webp (1024x1024) — card: Flexibility
   Feet and hands of a person in a forward fold on a wooden floor with a plant leaf in the foreground, soft green light.
5. conditioning.webp (1024x1024) — card: Conditioning
   A jump rope lying on a park path at sunrise, long shadows, no person.
6. balance.webp (1024x1024) — card: Balance
   Bare foot standing on one leg on smooth river stones, the other foot lifted, calm water, soft overcast light.
```

## 8. Hareket türü kartları (Body > Hareket türleri)

**Sohbete eklenecek ekran görüntüleri:** `02_body.jpg`  
**Klasör:** `assets/evenly/categories/`

```
You are creating images for a home-fitness app called Evenly. I attached screenshots of the real
app screens so you can see where each image appears and where text is drawn on top of it.
The app UI is dark (warm charcoal #171513) with sage green #8FC1A1 and amber #D9A66C accents.

The current images all look the same (dim brown room, one woman, same light). In this batch every
image must look clearly different from the others: different person, place, time of day and framing.

Rules for every image:
- Photorealistic, natural, believable. No text, letters, logos, watermarks or brand names.
- Text is drawn at the top-left: keep the subject on the right. For this batch use a GRAPHIC style, not a photo: flat solid background color, one simple stylized human figure in motion drawn with clean shapes, consistent across all 7.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.

Make the images one by one, in this order. After each image, crop it to the exact pixel size
given, convert to WebP (quality 80), name it with the given file name and give me the download link.
Then wait for my "next" before making the following one.

1. cardio.webp (1200x800) — card: Cardio
   Figure jogging, amber (#D9A66C) background.
2. strength.webp (1200x800) — card: Strength
   Figure in a squat holding a dumbbell, slate grey background.
3. mobility.webp (1200x800) — card: Mobility
   Figure doing a torso rotation, sage green (#8FC1A1) background.
4. flexibility.webp (1200x800) — card: Flexibility
   Figure in a side bend stretch, soft terracotta background.
5. balance.webp (1200x800) — card: Balance
   Figure standing on one leg, pale blue background.
6. functional.webp (1200x800) — card: Functional
   Figure standing up from a chair, warm sand background.
7. breathing.webp (1200x800) — card: Breathing
   Seated figure with soft circular rings around the chest, deep teal background.
```
