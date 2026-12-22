# Hareket görselleri denetimi

Tarih: 2026-12-22 · Kapsam: `assets/evenly/exercises` içindeki 135 hareketin tüm kareleri (oynatıcıda sırayla dönen pozlar).
Yöntem: Bütün karelerin kontakt sayfası incelendi. Ölçek için MediaPipe Pose segment oranları ölçüldü (`tool/exercise_frame_scale.py`).

Bu aşamada **yeni görsel üretilmedi**. Listedeki sorunlar ayrı bir görsel üretim turunda çözülecek.

## Bu aşamada kodla düzeltilen

**Kareler arası ölçek ("zoom" hissi).** 48 harekette kişi kareden kareye farklı büyüklükteydi. Örnekler:

| Hareket | Fark |
|---|---|
| squat | %28 |
| goblet squat | %31 |
| reverse lunge | %27 |
| wall sit | %24 |
| burpee | %35 |

Fotoğraflara dokunulmadı. Oynatıcı her kareyi hareketin ortak ölçeğine küçültüyor; zemin çizgisi ve temas noktası (ayaklar, eller) yerinde kalıyor. Oranlar korunuyor, esnetme ve kırpma yok, 170 ms poz geçişi aynı.

Ölçümün güvenilmediği hareketlere dokunulmadı. Aşağıdaki "Ölçeği kodla düzeltilemeyenler" bölümüne bakın.

## 1. Varyasyon karışması (öncelik: yüksek)

Aynı hareketin kareleri farklı varyasyonlardan geliyor. Geçişte kullanıcı bir varyasyondan ötekine dönüşen bir beden görüyor; hangisini yapacağı belirsizleşiyor.

| Hareket | Kare A | Kare B | Sorun |
|---|---|---|---|
| `plank` | Önkol plank, bacaklar düz | Önkol plank, **dizler yerde** | İki ayrı varyasyon. Uygulamada "dizler yerde" ayrı bir kolaylaştırma seçeneği olmalı, aynı animasyonda değil. |
| `side_plank` | Yan plank, bacaklar düz | Yan plank, **dizler bükülü/yerde** | Emülatörde doğrulandı. Aynı sorun. |
| `wall_plank` | Ellerle duvara yaslanmış eğik plank | Duvardan uzakta **dik duruş, kollar aşağıda** | B karesi plank değil; hareket "duvara yaslan – bırak" gibi görünüyor. |
| `standing_knee_drive` | Diz yukarı, eller belde | Diz yukarı, **kollar başın üstünde** | Kol pozisyonu varyasyonu karışmış. |

## 2. Kamera açısı değişimi (öncelik: orta)

Kareler arasında kamera döndüğü için beden ve ekipman yer değiştiriyor gibi görünüyor.

| Hareket | Not |
|---|---|
| `childs_pose` | A: yandan, alçak açı. B: önden-çapraz, minder döndü. |
| `hip_flexor_stretch` | B karesinde kamera çapraza dönmüş, minder açısı farklı. |
| `seated_forward_fold` | A önden, B çapraz; sandalye dönüyor. |
| `split_squat` | A yandan, B çapraz. |
| `dumbbell_reverse_lunge` | A önden, B çapraz. |
| `bicycle_crunch` | A yakın plan, B uzak; minder boyu farklı. |
| `sumo_squat` | Ayak yönü ve kamera hafif farklı. |

## 3. Yatay sıçrama (öncelik: orta)

| Hareket | Not |
|---|---|
| `burpee`, `step_back_burpee` | Ayakta karesi çerçevenin solunda, çömelme ve plank kareleri sağda. Kişi ekranda yer değiştiriyor. Ölçek düzeltildi; konum farkı görselin kendisinde. |

## 4. Çerçeveleme (öncelik: düşük)

| Hareket | Not |
|---|---|
| `wrist_mobility` | Diğer bütün hareketler boydan; bu yakın plan ve beden kesik. Oynatıcıda farklı bir ölçekte görünüyor. |
| `incline_push_up` | Kahverengi ahşap sandalye; diğer sandalyeli hareketler siyah. Stil tutarlılığı. |
| `dumbbell_suitcase_carry` | Dambılın hangi elde olduğu karelerde farklı görünüyor. Yeniden bakılmalı. |

## 5. Ölçeği kodla düzeltilemeyenler

Bu hareketlerde ölçek otomatik ölçülemedi. Ölçüm ya zayıftı (dönen beden, önden görünüm, segment yayılımı yüksek) ya da minder ölçüsü ile beden ölçüsü çelişti. Kareler olduğu gibi çiziliyor. Görsel yenilenirken ölçek de birlikte eşitlenmeli.

- **Minderle çelişen:** barbell_glute_bridge, cat_cow, dumbbell_glute_bridge, floor_to_stand, glute_bridge, hip_flexor_stretch, prone_elbow_row, side_plank, superman
- **Ölçümü zayıf:** barbell_deadlift, barbell_rdl, bicycle_crunch, bird_dog, childs_pose, dumbbell_reverse_lunge, dumbbell_thruster, high_knees, hip_circles, jumping_jack, leg_raise, open_book, plank_jack, seated_forward_fold, seated_thoracic_rotation, shadow_boxing, side_lunge, skater_jump, skater_step, standing_trunk_rotation, step_jack, sumo_squat, towel_pull_apart, ytw_raise

## Yeniden üretim için prompt şablonu

Görseller yeniden üretilirken bütün kareler **tek bir istekte, aynı sahnede** istenmeli.

```
Photorealistic fitness instruction photo set, 4:3, {N} frames of the SAME shot.
Same woman (athletic, dark hair in a ponytail, sage-green tank top and dark olive leggings,
white sneakers), same seamless warm-grey studio backdrop, same dark-grey exercise mat.
LOCKED CAMERA: identical position, height, lens (50 mm equivalent) and framing in every frame;
camera at hip height, exact side view; full body visible with margin above head and below feet.
The model's feet/hands that touch the floor stay at the same pixel position in every frame.
Identical body size in every frame: do not zoom, crop or re-frame between frames.
Soft even studio light from the front-left, soft contact shadow on the floor.
Frame 1: {start position, exact joint angles}
Frame 2: {end position, exact joint angles}
Exercise: {exercise name}. Variation: {e.g. "full plank on forearms, legs straight,
knees OFF the floor in every frame"}. Do not mix variations between frames.
No text, no logos, no props other than {equipment}.
```

Örnek (`side_plank`): *Variation: forearm side plank, legs straight and stacked, knees and lower leg OFF the floor in both frames. Frame 1: hips lowered toward the mat, body still straight. Frame 2: hips lifted, straight line from head to heels.*

Örnek (`plank`): *Frame 1: forearm plank, straight line from head to heels. Frame 2: same plank with a slight posterior pelvic tilt (core braced). Both frames: knees off the floor.* Dizler yerde sürüm, ayrı bir hareket görseli olarak (`plank_knees`) üretilmeli.

Teslim edildiğinde sırasıyla şunlar çalıştırılır: `python tool/exercise_masks.py <model>` ve `python tool/exercise_frame_scale.py <model>`.
