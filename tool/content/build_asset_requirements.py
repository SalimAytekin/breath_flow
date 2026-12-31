"""docs/design/ASSET_REQUIREMENTS.md üretir.

Yollar lib/evenly/assets/evenly_assets.dart ile birebir aynı olmalıdır
(test/evenly/assets_test.dart bunu kontrol eder). İçerik değişince yeniden çalıştır:
    python tool/content/build_asset_requirements.py
"""
import json
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "docs", "design", "ASSET_REQUIREMENTS.md")


def load(name):
    with open(os.path.join(ROOT, "assets", "content", "body", name), encoding="utf-8") as f:
        raw = json.load(f)
    return raw[name.split(".")[0]] if isinstance(raw, dict) else raw


EX = load("exercises.json")
PR = load("programs.json")

STYLE = (
    "Editorial fitness photography, warm and calm. Warm charcoal and stone tones (#171513–#2C2824) "
    "with soft sage green (#8FC1A1) and muted amber (#D9A66C) accents. Natural window light, soft shadows, "
    "subtle film grain, shallow depth of field. Real, diverse adults of varied ages and body types in "
    "plain, comfortable activewear without logos. Uncluttered home or studio interior. No text, no logos, "
    "no watermarks, no brand names, no medical equipment, no exaggerated muscles, no sweat glamour."
)
NEG = "Negative: text, letters, logos, watermark, extra limbs, distorted hands, gym machines, neon, harsh flash, sexualized pose."

GOAL_SUBJECT = {
    "loseWeight": "an adult mid-stride doing a light marching step in a sunlit living room, relaxed smile",
    "buildMuscle": "an adult lowering into a controlled bodyweight squat, focused expression",
    "posture": "an adult sitting tall on a wooden chair, shoulders relaxed, gentle chin tuck, side-lit",
    "flexibility": "an adult in a calm seated forward fold on a mat, soft light",
    "conditioning": "an adult in a steady step-jack, mid-movement, light motion blur on the arms only",
    "balance": "an older adult standing on one leg with a fingertip touching a wall, calm focus",
}
CAT_SUBJECT = {
    "cardio": "light rhythmic movement, marching or step-jack",
    "strength": "a controlled bodyweight strength move (squat or wall push-up)",
    "mobility": "a slow joint-mobility movement (thoracic rotation on a chair)",
    "flexibility": "a gentle held stretch (doorway chest stretch)",
    "balance": "a supported single-leg stance next to a wall",
    "functional": "standing up from a chair without hands",
    "breathing": "seated diaphragmatic breathing, one hand on the belly",
}
CARDS = [
    ("today_hero", "cards/today_hero.webp", "Today › üst hero kartı", "Hero", "1080×1350", "4:5",
     "A single adult finishing a morning movement session by a large window, standing tall, gentle smile",
     "sağ üst üçte bir", "göz hizası, hafif yandan", "Sol alt %45 metin için boş/sade; alttan sola koyu karartma"),
    ("daily_session", "cards/daily_session.webp", "Today › Günün seansı", "Günlük seans", "1600×900", "16:9",
     "An adult rolling out a mat in a calm living room, morning light", "sağ yarı", "göz hizası", "Sol %50 sade"),
    ("coach_hero", "cards/coach_hero.webp", "AI Koç sekmesi › hero", "AI Koç", "1080×1350", "4:5",
     "A phone propped on a low shelf facing an adult doing a squat about two meters away; subtle abstract cool-blue (#9DB8E0) dots tracing the joints, very understated",
     "üst orta", "telefonun arkasından, omuz üstü", "Alt %40 metin; alttan karartma. İskelet çizgileri gerçekçi değil, soyut ve ince"),
    ("coach_teaser", "cards/coach_teaser.webp", "Today/Body › AI Koç tanıtım kartı", "AI Koç", "1080×1240", "7:8",
     "Close-up of a phone on a stand showing a blurred camera view, an adult out of focus in the background", "sağ", "alçak açı", "Sol %50 sade"),
    ("mind_card", "cards/mind_card.webp", "Today › Mind kartı", "Mind", "1600×900", "16:9",
     "An adult sitting cross-legged with eyes closed in warm amber evening light, candle-free, minimal room", "sağ", "göz hizası", "Sol %50 sade; amber vurgulu"),
    ("progress_card", "cards/progress_card.webp", "İlerleme sekmesi › üst kart", "İlerleme", "1600×900", "16:9",
     "Still life: a folded mat, a water bottle and a notebook on a wooden floor, soft morning light", "sağ alt", "üstten 45°", "Sol %55 sade"),
    ("onboarding_hero", "cards/onboarding_hero.webp", "Body onboarding › arka plan", "Onboarding", "1080×1920", "9:16",
     "An adult in a calm standing posture, arms relaxed, framed small in a wide warm room", "orta, alt üçte bir", "göz hizası, geniş", "Üst %55 metin; üstten koyu karartma"),
]


def esc(s):
    return s.replace("|", "/")


def card_block(slot, path, screen, card, res, ar, subject, pos, angle, safe):
    return f"""### `{slot}`
| Alan | Değer |
|---|---|
| Dosya | `assets/evenly/{path}` |
| Ekran / kart | {screen} / {card} |
| Çözünürlük / oran | {res} / {ar} (WebP, kalite 80, ≤250 KB) |
| Tür | Dekoratif |
| Konu | {subject} |
| Figür konumu | {pos} |
| Kamera açısı | {angle} |
| Arka plan | Sade, sıcak tonlu ev/stüdyo iç mekânı |
| Metin güvenli alan / karartma | {safe} |
| Tutarlılık | Aynı ışık sıcaklığı (~4000K), aynı renk paleti, aynı grenli editoryal stil |

**Prompt:** {subject}. Composition: subject placed {pos_en(pos)}, generous negative space for overlaid text. Aspect ratio {ar}. {STYLE} {NEG}
"""


def pos_en(p):
    return {"sağ üst üçte bir": "in the upper right third", "sağ yarı": "in the right half", "üst orta": "top center",
            "sağ": "on the right", "sağ alt": "bottom right", "orta, alt üçte bir": "center, lower third"}.get(p, "on the right")


def main():
    L = []
    L.append("""# Evenly — Görsel Varlık Gereksinimleri

> Bu dosya `tool/content/build_asset_requirements.py` ile üretilir; elle düzenleme yerine betiği güncelle.
> Yollar `lib/evenly/assets/evenly_assets.dart` ile birebir aynıdır. Dosya eklenmediği sürece uygulama sakin bir degrade yer tutucu gösterir; görsel eklemek için dosyayı doğru yola koymak yeterlidir (kod değişmez).

## Genel kurallar
- **Görsellere yazı gömülmez.** Başlık, buton, ilerleme ve etiketler Flutter tarafından çizilir (çeviri + erişilebilirlik).
- **Dekoratif** (kart atmosferi) ve **öğretici** (hareketi doğru gösteren) görseller ayrıdır. Öğretici görseller fizyoterapist onayı olmadan yayına girmez.
- Biçim: WebP (kalite 80). 3x yoğunluk için verilen çözünürlük yeterlidir; ayrı 1x/2x gerekmez.
- Palet: sıcak kömür tonları, adaçayı yeşili #8FC1A1, amber #D9A66C, AI koç için soğuk mavi #9DB8E0 (yalnız koç görsellerinde, çok az).
- Kişiler: farklı yaş, beden ve ten rengi; logosuz sade spor giyim; gerçekçi, abartısız.
- Lisans: üretilen/satın alınan her görselin ticari kullanım hakkı kayıt altına alınmalı (`docs/design/asset_licenses.csv` önerilir).
- Yapay zekâ ile üretilen öğretici görsellerde eklem açıları, ayak/el konumu mutlaka kontrol edilmeli; hatalı anatomi yayına girmez.

## 1. Dekoratif — sabit kartlar
""")
    for c in CARDS:
        L.append(card_block(*c))

    L.append("\n## 2. Dekoratif — program kartları (23)\n")
    L.append("Kart: `ProgramCard` üst bandı (yükseklik 92 dp, genişlik ~250–360 dp). Oran **25:11**, çözünürlük **1250×550**. Sol alt köşede etiket, sağ üstte rozet çizilir → figür **sağ orta**, sol %40 sade. Alttan sola karartma uygulanır.\n")
    L.append("| Dosya | Program | Konu (prompt özü) |\n|---|---|---|")
    prompts = []
    for p in PR:
        subj = esc(p["description"]["en"])
        L.append(f"| `assets/evenly/programs/{p['id']}.webp` | {p['name']['tr']} | {subj} |")
        prompts.append(f"- **{p['id']}** — Wide banner, aspect 25:11. One adult performing a representative movement from this program: {p['tagline']['en']} Subject on the right-middle, left 40% calm negative space. {STYLE} {NEG}")
    L.append("\n<details><summary>Program promptları</summary>\n\n" + "\n".join(prompts) + "\n</details>\n")

    L.append("\n## 3. Dekoratif — hedef kartları (6)\n")
    L.append("Oran **1:1**, **1024×1024**. Figür ortada-sağda, alt %35 metin için sade.\n")
    L.append("| Dosya | Hedef | Prompt |\n|---|---|---|")
    for g, s in GOAL_SUBJECT.items():
        L.append(f"| `assets/evenly/goals/{g}.webp` | {g} | Square image, {s}. Subject center-right, lower 35% calm. {STYLE} {NEG} |")

    L.append("\n## 4. Dekoratif — kategori kartları (7)\n")
    L.append("Oran **1:1**, **800×800**. Küçük kare olarak görünür; kişi ortada ve büyük. Güncel istemler: `tool/media/sahne_istekleri.json`.\n")
    L.append("| Dosya | Kategori | Prompt |\n|---|---|---|")
    for c, s in CAT_SUBJECT.items():
        L.append(f"| `assets/evenly/categories/{c}.webp` | {c} | 3:2 image of an adult doing {s}. Subject on the right, top-left calm. {STYLE} {NEG} |")

    areas = sorted({a for e in EX for a in e["areas"]})
    L.append(f"\n## 5. Anatomik bölge kartları ({len(areas)})\n")
    L.append("Oran **1:1**, **800×800**. Stil fotoğraf DEĞİL: sade, tek renkli insan silueti illüstrasyonu (kömür zemin, açık taş rengi siluet), ilgili bölge adaçayı yeşili ile yumuşak vurgulu. Kas anatomisi çizilmez (kas aktivasyonu iddiası yok).\n")
    L.append("| Dosya | Bölge | Prompt |\n|---|---|---|")
    for a in areas:
        L.append(f"| `assets/evenly/regions/{a}.webp` | {a} | Minimal flat illustration of a neutral standing human silhouette, front view, light stone color on warm charcoal background, the {a.replace('_', ' ')} region softly highlighted in sage green (#8FC1A1). No muscle fibers, no text, no labels. |")

    L.append(f"\n## 6. Öğretici — hareket görselleri ({len(EX)})\n")
    L.append("Ekran: hareket detayı (`ExerciseMedia`, yükseklik 200–240 dp), seans önizleme, oynatıcı. Oran **4:3**, **1440×1080**. Figür ortada, tüm vücut kadrajda (gerekli eklemler kesilmez). Düz, sade, açık-kömür zemin; gölge yumuşak. **Fizyoterapist onayı zorunlu.** Gösterilen an: hareketin en öğretici fazı (genelde orta/son nokta). Kamera açısı: hareketin ana düzlemini gösteren açı (sagital hareketlerde yandan, frontal hareketlerde önden).\n")
    L.append("| # | Dosya | Hareket | Açı | Gösterilecek an |\n|---|---|---|---|---|")
    ex_prompts = []
    for i, e in enumerate(EX, 1):
        view = (e.get("camera") or {}).get("view")
        side_words = ("squat", "lunge", "hinge", "rdl", "bridge", "push", "plank", "dip", "raise", "stand", "sit", "cat", "superman", "climber", "burpee", "row", "deadlift")
        angle = "yandan" if view == "side" or any(w in e["id"] for w in side_words) else "önden 3/4"
        steps = e["steps"]["en"]
        moment = esc(steps[min(1, len(steps) - 1)])
        L.append(f"| {i} | `assets/evenly/exercises/{e['id']}.webp` | {e['name']['tr']} | {angle} | {moment} |")
        eq = ", ".join(x for x in e.get("equipment", []) if x != "none") or "no equipment"
        ex_prompts.append(
            f"- **{e['id']}** — Instructional photo, aspect 4:3, full body in frame, {'side view' if angle == 'yandan' else 'front three-quarter view'}. "
            f"An adult demonstrating \"{e['name']['en']}\" ({eq}). Exact moment: {moment} "
            f"Correct technique: {esc(e['cue']['en'])}. Plain light-charcoal seamless background, soft even light, no props except the listed equipment. "
            f"Anatomically correct joints, both feet and hands visible. No text, no logos, no arrows."
        )
    L.append("\n<details><summary>Hareket promptları</summary>\n\n" + "\n".join(ex_prompts) + "\n</details>\n")

    L.append("""
## 7. Video / animasyon ihtiyaçları (ayrı liste)

| Öncelik | Varlık | Kullanım | Süre / biçim | Not |
|---|---|---|---|---|
| 1 | Kamera koçlu 3 hareket için **kurulum videosu** (telefon nereye, kaç metre, hangi açı): `neck_side_bend` (önden), `squat` (yandan), `sit_to_stand` (yandan) | `CoachSetupScreen` | 8–12 sn, döngü, sessiz, MP4 H.264 720p, ≤1,5 MB | Telefonun konumu ve kişinin açısı net görünmeli. |
| 1 | 3 koçlu hareketin **doğru teknik** döngüsü | Hareket detayı + koç kurulum | 4–6 sn döngü, 720p | Fizyoterapist onaylı. |
| 2 | Tüm 97 hareket için kısa teknik döngüsü | Hareket detayı, oynatıcı | 3–6 sn döngü, 720p, sessiz | Öğretici görsellerle aynı kişi/ortam tutarlılığı. Lottie/vektör animasyon da olabilir. |
| 2 | "Yüksek etkili → kolay versiyon" karşılaştırma döngüleri (8 hareket) | Oynatıcı "Kolaylaştır" | 3–4 sn | |
| 3 | AI koç tanıtım animasyonu (soyut iskelet çizgisi, ürün dili) | AI Koç hero | 6–8 sn, Lottie | Gerçek ölçüm iddiası taşımamalı. |
| 3 | Nefes egzersizi ritim animasyonları (kutu, uzun verme, diyafram) | Nefes hareketleri | Lottie döngü | Mind tarafındaki mevcut animasyonlarla stil uyumu. |
""")
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        f.write("\n".join(L))
    print("written", OUT)


if __name__ == "__main__":
    main()
