"""Evenly dekoratif görselleri: ChatGPT istemleri + otomatik yerleştirme.

Kullanım (Windows'ta `python -X utf8 ...`):
  python tool/assets/evenly_images.py prompts            -> docs/design/CHATGPT_PROMPTS.md yazar
  python tool/assets/evenly_images.py import KLASOR      -> deneme: ne nereye gidecek, önizleme sayfası
  python tool/assets/evenly_images.py import KLASOR --order   -> adı tanınmayanları indirme sırasına göre eşle
  python tool/assets/evenly_images.py import KLASOR --apply   -> gerçekten yerleştir

Eşleme kuralı (önce dosya adı, sonra isteğe bağlı sıra):
  - Dosya adı kodla başlıyorsa ("07", "07_tempo_up.png", "E07 ...") o koda gider.
  - Dosya adı benzersiz bir görsel adını içeriyorsa ("tempo_up.png") ona gider.
  - --order verilirse kalan dosyalar indirme zamanına göre sıralanıp kalan kodlara 01'den başlayarak verilir.
Her görsel hedef ölçüye "kırparak doldur" yöntemiyle getirilir (konu tarafı korunur), WebP %80 kaydedilir.
Eski dosya silinmez: asset_backup/<zaman>/ altına kopyalanır (git'te de durur).
Gerektirir: Pillow (pip install pillow).
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import html
import os
import re
import shutil
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
ASSETS = ROOT / "assets" / "evenly"
BACKUP = ROOT / "asset_backup"
LICENSES = ROOT / "docs" / "design" / "asset_licenses.csv"
DOC = ROOT / "docs" / "design" / "CHATGPT_PROMPTS.md"
EXTS = {".png", ".jpg", ".jpeg", ".webp"}


@dataclass(frozen=True)
class Img:
    code: str  # "01".."43": istemde ve dosya adında kullanılan kısa kod
    folder: str
    name: str  # uzantısız dosya adı
    w: int
    h: int
    fx: float  # kırpmada korunacak yatay konum (0 sol, 0.5 orta, 1 sağ)
    fy: float  # dikey konum
    shape: str  # ChatGPT'ye istenecek oran: wide / square / tall
    card: str  # kartın uygulamadaki anlamı
    prompt: str  # sahne
    look: str  # fotoğraf dili (her görselde farklı)


# Program kartı 1250x550: başlık sol altta, rozet sağ üstte → konu sağ-orta, üst ve alt boş.
P = dict(folder="programs", w=1250, h=550, fx=0.62, fy=0.5, shape="wide")

_ITEMS: list[dict] = [
    # --- Kısa molalar ---
    dict(P, name="desk_break", card="Desk break (2-minute stretch at work)",
         prompt="a South Asian man in his 40s, average build, shirt sleeves rolled up, standing beside his home-office desk with a laptop, reaching both arms overhead in a big stretch",
         look="bright clean commercial photo, white walls, midday daylight, crisp and airy, a green plant"),
    dict(P, name="neck_shoulder_break", card="Neck & shoulder break",
         prompt="an East Asian woman in her 60s with short grey hair and a knit cardigan, sitting on a kitchen chair, gently tilting her head to one side, eyes closed",
         look="soft morning window light, pale blue-grey kitchen, quiet documentary style, close framing on head and shoulders"),
    dict(P, name="low_back_hips_break", card="Low back & hips break",
         prompt="a Black man in his 30s with a larger body, t-shirt and joggers, in a kneeling hip-flexor stretch on a living-room rug next to a sofa",
         look="warm late-afternoon golden side light, low camera angle, 35mm film look with fine grain"),
    dict(P, name="breath_break", card="Breathing break",
         prompt="a Middle Eastern woman in her 20s with curly hair and a loose sweater, sitting cross-legged on a balcony with one hand on her belly, breathing slowly",
         look="blue hour at dusk, blurred city lights behind, one warm lamp glow, cinematic"),
    # --- Kilo verme ve kondisyon ---
    dict(P, name="active_start", card="Active Start (easy cardio for beginners)",
         prompt="a Latina woman in her 50s with a larger body and a bright coral t-shirt, smiling while marching in place in a living room with big windows",
         look="sunny optimistic lifestyle photo, strong warm morning sun, saturated cheerful colors"),
    dict(P, name="tempo_up", card="Tempo Up (short hard intervals)",
         prompt="a slim white man in his 20s in running shorts doing fast high knees on a park path",
         look="outdoor sports photo, early morning, dew and green trees, slight motion blur on the legs, dynamic diagonal composition"),
    dict(P, name="quiet_cardio", card="Quiet Cardio (no jumping, apartment friendly)",
         prompt="a Black woman in her 30s with braids and headphones doing a quiet step-touch on a wooden floor in a small apartment",
         look="night scene, one warm table lamp, city window behind, cozy and intimate"),
    dict(P, name="conditioning_base", card="Conditioning Base",
         prompt="a Mediterranean man in his 50s with a grey beard, average build, doing step-ups on the bottom step of a staircase at home",
         look="overcast soft daylight, light Scandinavian interior, muted natural colors, editorial"),
    dict(P, name="conditioning_two", card="Conditioning 2 (next level)",
         prompt="an athletic white woman in her 40s doing a squat-to-reach on a rooftop terrace, wind in her hair",
         look="sunset, orange and pink sky filling the frame, wide shot, person fairly small, epic"),
    # --- Kas ---
    dict(P, name="strength_start", card="Strength Start (learn squat, push, pull)",
         prompt="an East Asian woman in her 30s with a ponytail doing a slow bodyweight squat with arms forward",
         look="minimal high-key studio-like room, concrete floor, white daylight, clean graphic shapes"),
    dict(P, name="bodyweight_strength", card="Bodyweight Strength (push-ups, lunges)",
         prompt="a fit Black man in his 30s with a natural, not bulky, physique doing a push-up on a balcony with a brick wall",
         look="hard side light from the left, strong shadows, grey and sage tones, low-key dramatic"),
    dict(P, name="dumbbell_strength", card="Dumbbell Strength",
         prompt="a Middle Eastern woman in her 40s wearing a sport hijab doing a one-arm dumbbell row with one knee on a bench in a garage home gym",
         look="cool fluorescent light mixed with warm daylight from an open garage door, gritty documentary"),
    dict(P, name="lower_body", card="Lower Body Strength",
         prompt="a fit white man in his 60s doing a reverse lunge on grass in a backyard, fence and plants behind",
         look="bright summer daylight, saturated greens, shot from a low angle, crisp"),
    # --- Duruş ---
    dict(P, name="upright_easy", card="Upright & Easy (gentle posture)",
         prompt="a South Asian woman in her 70s with white hair in a bun sitting tall on a chair beside a bookshelf, shoulders relaxed, gentle smile",
         look="soft cream midday light, warm whites and wood, calm portrait"),
    dict(P, name="back_scapula", card="Back & Shoulder Blades",
         prompt="a Latino man in his 30s seen from behind at an angle, squeezing his shoulder blades together while pulling a resistance band apart in a home office",
         look="neutral even light, white and pale wood, focus on the upper back, clean"),
    dict(P, name="core_pelvis", card="Core & Pelvis Control",
         prompt="a white woman in her 30s with freckles lying on a mat doing a dead-bug exercise",
         look="top-down overhead camera, light wooden floor, plant leaves at the frame edge, airy and bright"),
    dict(P, name="upper_posture", card="Upper Body & Posture",
         prompt="an East Asian man in his 40s with glasses doing a wall angel with his back flat against a pale sage-green wall",
         look="even soft light, minimal, lots of flat wall color, calm"),
    # --- Esneklik ---
    dict(P, name="flexible_mobile", card="Flexible & Mobile",
         prompt="a Black woman in her 20s with short natural hair in a deep lunge with a torso twist in a room full of plants",
         look="golden hour sunbeams streaming in, green and warm yellow, glowing"),
    dict(P, name="hip_opener", card="Hip Opener",
         prompt="a white man in his 50s with a larger body in a supported 90/90 hip stretch on a carpet, using a cushion",
         look="cozy evening living room, warm floor lamp, soft shadows"),
    dict(P, name="evening_unwind", card="Evening Unwind",
         prompt="a Latina woman in her 40s in loungewear lying on her back on a bed, knees falling to one side in a gentle twist",
         look="dim warm bedside light, very calm, deep shadows, intimate"),
    dict(P, name="morning_opener", card="Morning Opener",
         prompt="a Middle Eastern man in his 30s stretching his arms wide next to an open window, curtains moving",
         look="sunrise, pale peach and pink light, hazy, fresh"),
    # --- Denge ---
    dict(P, name="balance_daily", card="Balance & Daily Strength",
         prompt="a Black woman in her 60s standing on one leg on a garden path, one hand hovering near a wooden fence",
         look="overcast soft outdoor light, natural greens, documentary"),
    dict(P, name="steady_steps", card="Steady Steps",
         prompt="an East Asian man in his 70s walking heel-to-toe along a line of paving stones in a park",
         look="autumn, orange leaves, soft afternoon light, wide shot"),
    # --- Sabit kartlar ---
    dict(folder="cards", name="today_hero", w=1080, h=1350, fx=0.5, fy=0.3, shape="tall", card="Today tab hero (before onboarding)",
         prompt="two friends in their 30s, a man and a woman of different ethnicities, laughing together after a home workout in a kitchen, subjects in the upper half",
         look="bright morning sun, candid lifestyle photo, warm and joyful"),
    dict(folder="cards", name="daily_session", w=1600, h=900, fx=0.6, fy=0.5, shape="wide", card="Daily session card",
         prompt="close-up of hands unrolling a sage-green exercise mat on a wooden floor, a water bottle and a phone beside it, no face",
         look="morning light, shallow depth of field, detail shot"),
    dict(folder="cards", name="coach_hero", w=1080, h=1350, fx=0.5, fy=0.3, shape="tall", card="AI camera coach hero",
         prompt="a phone propped on a shelf in the foreground with an unreadable screen, a woman in her 40s doing a squat two meters behind it",
         look="calm modern room, subtle cool blue (#9DB8E0) light accents, tech but warm"),
    dict(folder="cards", name="coach_teaser", w=1600, h=900, fx=0.65, fy=0.5, shape="wide", card="AI coach teaser",
         prompt="over-the-shoulder view of a man in his 50s looking at a phone on a small tripod in a living room",
         look="cool blue evening tones, cinematic"),
    dict(folder="cards", name="mind_card", w=1600, h=900, fx=0.6, fy=0.5, shape="wide", card="Mind: breathing, sounds, sleep",
         prompt="a cup of tea and a lit candle on a windowsill, raindrops on the glass, no person",
         look="blue hour, amber and deep blue tones, moody still life"),
    dict(folder="cards", name="progress_card", w=1600, h=900, fx=0.6, fy=0.5, shape="wide", card="Progress (empty state)",
         prompt="a rolled exercise mat, a folded towel and a closed notebook with a pencil on a light wooden bench, no person",
         look="top-down flat lay, clean bright daylight, minimal"),
    dict(folder="cards", name="onboarding_hero", w=1080, h=1920, fx=0.5, fy=0.3, shape="tall", card="Onboarding background",
         prompt="a woman in her 50s stepping out onto a sunny balcony with plants and stretching, seen from inside, person in the upper half",
         look="bright fresh daylight, vertical framing, lower half calm and simple"),
    # --- Hedefler (1:1) ---
    dict(folder="goals", name="loseWeight", w=1024, h=1024, fx=0.6, fy=0.4, shape="square", card="Goal: lose weight",
         prompt="hands tying running shoes on a doorstep, only hands and shoes visible", look="morning street light, warm amber tones, detail shot"),
    dict(folder="goals", name="buildMuscle", w=1024, h=1024, fx=0.6, fy=0.4, shape="square", card="Goal: build muscle",
         prompt="close-up of a hand gripping a dumbbell resting on a concrete floor", look="hard side light, grey tones, high contrast"),
    dict(folder="goals", name="posture", w=1024, h=1024, fx=0.6, fy=0.4, shape="square", card="Goal: better posture",
         prompt="side silhouette of a person sitting tall on a chair in front of a bright window", look="clean minimal silhouette, white and soft grey"),
    dict(folder="goals", name="flexibility", w=1024, h=1024, fx=0.6, fy=0.4, shape="square", card="Goal: flexibility",
         prompt="hands and feet of a person in a forward fold on a wooden floor, a plant leaf in the foreground", look="soft green light, shallow focus"),
    dict(folder="goals", name="conditioning", w=1024, h=1024, fx=0.6, fy=0.4, shape="square", card="Goal: conditioning",
         prompt="a jump rope lying on a park path, no person", look="sunrise, long shadows, golden"),
    dict(folder="goals", name="balance", w=1024, h=1024, fx=0.6, fy=0.4, shape="square", card="Goal: balance",
         prompt="a bare foot standing on smooth river stones, the other foot lifted", look="calm water, soft overcast light, serene"),
]

# Hareket türleri: bilerek aynı grafik dil (düz renk zemin + tek sade figür).
_CAT_LOOK = "flat vector-style illustration, solid background color, one simple stylized human figure drawn with clean rounded shapes, no outlines text or patterns"
for _n, _bg, _pose in [
    ("cardio", "warm amber #D9A66C", "a figure jogging"),
    ("strength", "slate grey #5B6470", "a figure in a squat holding a dumbbell"),
    ("mobility", "sage green #8FC1A1", "a figure rotating the torso"),
    ("flexibility", "soft terracotta #C98B73", "a figure in a side-bend stretch"),
    ("balance", "pale blue #9DB8E0", "a figure standing on one leg"),
    ("functional", "warm sand #CDB892", "a figure standing up from a chair"),
    ("breathing", "deep teal #2F6B6A", "a seated figure with soft circular rings around the chest"),
]:
    _ITEMS.append(dict(folder="categories", name=_n, w=1200, h=800, fx=0.7, fy=0.5, shape="wide", card=f"Exercise type: {_n}",
                       prompt=f"{_pose} on the right side of the frame, background {_bg}", look=_CAT_LOOK))

IMAGES: list[Img] = [Img(code=f"{i:02d}", **d) for i, d in enumerate(_ITEMS, 1)]
BY_CODE = {i.code: i for i in IMAGES}

_SHAPE = {
    "wide": "wide landscape (3:2). The final crop is much wider than tall, so keep the subject in the middle horizontal band with empty space above and below.",
    "square": "square (1:1).",
    "tall": "tall portrait (2:3).",
}
_SAFE = {
    "programs": "Text is drawn over the bottom-left of the image: place the subject center-right, keep the left third simple.",
    "cards": "Text is drawn over the lower part: keep the subject in the upper or right part, the bottom-left simple.",
    "goals": "Text is drawn over the bottom third: keep the bottom third simple.",
    "categories": "Text is drawn at the top-left: keep the figure on the right.",
}

PROJECT_RULES = """Each chat in this project creates exactly ONE image for a home-fitness app.
- Photorealistic and natural unless the message asks for an illustration.
- No text, letters, numbers, logos, watermarks or brand names anywhere in the image.
- Real adults, plain activewear or everyday clothes without logos. No exaggerated muscles,
  no sweat glamour, no gym machines, no medical equipment, no sexualized poses.
- Correct anatomy: check hands, feet and joints.
- Do NOT use any earlier image as a reference. Follow the person, place, light and
  style written in the message exactly; never default to a dim brown room.
- Just create the image; do not ask questions first."""


def prompt_line(i: Img) -> str:
    return (f"Evenly {i.code} - {i.card}. Image: {i.prompt}. Style: {i.look}. "
            f"Format: {_SHAPE[i.shape]} {_SAFE[i.folder]}")


def write_prompts() -> None:
    groups = [
        ("Kısa molalar", "desk_break"), ("Kilo verme ve kondisyon", "active_start"), ("Kas geliştirme", "strength_start"),
        ("Duruş", "upright_easy"), ("Esneklik", "flexible_mobile"), ("Denge", "balance_daily"),
        ("Sabit kartlar", "today_hero"), ("Hedef kartları", "loseWeight"), ("Hareket türleri (çizim, bilerek aynı dil)", "cardio"),
    ]
    starts = {name: title for title, name in groups}
    out = [f"""# ChatGPT görsel istemleri (telefondan) + evde otomatik yerleştirme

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
{PROJECT_RULES}
```

## Her görsel için (telefonda)
1. Projede **yeni sohbet** aç.
2. Aşağıdan **tek bir satırı** kopyalayıp gönder. Satır `Evenly NN` ile başlar; sohbet başlığı da bu olur, evde bulmak kolaylaşır.
3. Beğenmezsen aynı sohbette düzeltme iste. Bir sonraki görsel için **yine yeni sohbet**.
4. Telefonda indirmen gerekmez; görseller ChatGPT'de kalır.

## Evde: indir ve otomatik yerleştir
1. Bilgisayarda ChatGPT'yi aç, yeni bir klasör oluştur (ör. `C:\\evenly_yeni`).
2. Her sohbetten beğendiğin görseli indir. İki yoldan biri:
   - **Önerilen:** dosyayı koda göre adlandır: `07.png`, `07_tempo_up.png` ya da yalnızca `tempo_up.png`
     (yerel ChatGPT/ajanın dosyalara erişebiliyorsa ona "her sohbetteki son görseli `Evenly NN` başlığındaki NN ile adlandırıp
     bu klasöre kaydet" de).
   - **Ad vermeden:** görselleri **01'den başlayarak sırayla** indir; betik `--order` ile indirme sırasına göre eşler.
     Atladığın kod olursa sıra kayar: o zaman adlandırma yolunu kullan.
3. Önce deneme (hiçbir şeyi değiştirmez, `asset_backup/onizleme.html` ile eşlemeyi gösterir):

```
python -X utf8 tool/assets/evenly_images.py import C:\\evenly_yeni
```

4. Eşleme doğruysa uygula (ölçüye kırpar, WebP yapar, doğru klasöre doğru adla koyar, eskisini `asset_backup/`a kopyalar):

```
python -X utf8 tool/assets/evenly_images.py import C:\\evenly_yeni --apply
```

5. Uygulamayı yeniden başlat (hot reload görseli yenilemez). Olmayan kod atlanır, eski görsel kalır; istediğin kadarını yapman yeterli.
   Pillow yoksa: `pip install pillow`.

Öncelik önerisi: 01–23 program kartları (en çok görünen), sonra 24–30 sabit kartlar, 31–36 hedefler, 37–43 hareket türleri.
Öğretici hareket görsellerine (`exercises/`) ve bölge çizimlerine (`regions/`) bilerek dokunulmuyor.

## İstemler ({len(IMAGES)} görsel)
"""]
    for i in IMAGES:
        if i.name in starts:
            out.append(f"\n### {starts[i.name]}\n")
        out.append(f"**{i.code}** → `assets/evenly/{i.folder}/{i.name}.webp` ({i.w}×{i.h})\n```\n{prompt_line(i)}\n```")
    DOC.write_text("\n".join(out) + "\n", encoding="utf-8")
    print(f"yazıldı: {DOC.relative_to(ROOT)} ({len(IMAGES)} görsel)")


# ---------------------------------------------------------------- yerleştirme

def _match(path: Path) -> tuple[Img | None, str | None]:
    """(görsel, uyarı). Kod ve ad çelişirse ya da ad belirsizse görsel None, uyarı dolu."""
    stem = path.stem.lower()
    by_code = None
    m = re.match(r"^(?:evenly[\s_-]*)?e?(\d{1,2})(?:\D|$)", stem)
    if m and f"{int(m.group(1)):02d}" in BY_CODE:
        by_code = BY_CODE[f"{int(m.group(1)):02d}"]
    full = [i for i in IMAGES if f"{i.folder}_{i.name}".lower() in stem]
    hits = full or [i for i in IMAGES if re.search(rf"(^|[^a-z]){re.escape(i.name.lower())}([^a-z]|$)", stem)]
    if by_code:
        if hits and by_code not in hits:
            return None, f"{path.name}: kod {by_code.code} ({by_code.name}) ama adda {hits[0].name} geçiyor; düzeltip yeniden dene"
        return by_code, None
    if len(hits) == 1:
        return hits[0], None
    if len(hits) > 1:
        names = " / ".join(f"{h.code} {h.folder}_{h.name}" for h in hits)
        return None, f"{path.name}: belirsiz ({names}); başına kodu ekle"
    return None, None


def plan(folder: Path, by_order: bool) -> tuple[list[tuple[Path, Img]], list[Path], list[str]]:
    files = sorted((p for p in folder.rglob("*") if p.suffix.lower() in EXTS), key=lambda p: (p.stat().st_mtime, p.name))
    pairs: list[tuple[Path, Img]] = []
    used: set[str] = set()
    rest: list[Path] = []
    warn: list[str] = []
    for f in files:
        img, problem = _match(f)
        if problem:
            warn.append(problem)  # sıraya da katılmaz: yanlış yere gitmesin
        elif img is None:
            rest.append(f)
        elif img.code in used:
            warn.append(f"aynı koda ikinci dosya atlandı: {f.name} ({img.code})")
        else:
            used.add(img.code)
            pairs.append((f, img))
    if by_order:
        free = [i for i in IMAGES if i.code not in used]
        for f, img in zip(rest, free):
            pairs.append((f, img))
        rest = rest[len(free):]
    pairs.sort(key=lambda p: p[1].code)
    return pairs, rest, warn


def fit(src: Path, img: Img):
    from PIL import Image, ImageOps

    im = ImageOps.exif_transpose(Image.open(src)).convert("RGB")
    scale = max(img.w / im.width, img.h / im.height)
    im = im.resize((max(img.w, round(im.width * scale)), max(img.h, round(im.height * scale))), Image.LANCZOS)
    x = round((im.width - img.w) * img.fx)
    y = round((im.height - img.h) * img.fy)
    return im.crop((x, y, x + img.w, y + img.h))


def run_import(folder: Path, apply: bool, by_order: bool) -> int:
    try:
        import PIL  # noqa: F401
    except ImportError:
        print("Pillow gerekli: pip install pillow")
        return 1
    if not folder.is_dir():
        print(f"klasör yok: {folder}")
        return 1
    pairs, rest, warn = plan(folder, by_order)
    for f, i in pairs:
        print(f"  {i.code}  {f.name:<45} -> {i.folder}/{i.name}.webp ({i.w}x{i.h})")
    for w in warn:
        print("  ! " + w)
    if rest:
        print(f"  ? eşlenemedi ({len(rest)}): " + ", ".join(p.name for p in rest) + ("" if by_order else "  (sıraya göre eşlemek için --order)"))
    missing = [i.code for i in IMAGES if i.code not in {p[1].code for p in pairs}]
    print(f"{len(pairs)} eşlendi, {len(missing)} kod bu sefer yok (eski görsel kalır).")

    stamp = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    if not apply:
        _preview(pairs)
        print(f"önizleme: {(BACKUP / 'onizleme.html').relative_to(ROOT)}  —  uygulamak için --apply ekle")
        return 0

    rows = []
    for f, i in pairs:
        dest = ASSETS / i.folder / f"{i.name}.webp"
        if dest.exists():
            b = BACKUP / stamp / i.folder
            b.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dest, b / dest.name)
        fit(f, i).save(dest, "WEBP", quality=80, method=6)
        rows.append([f"assets/evenly/{i.folder}/{i.name}.webp", "ChatGPT görsel üretimi (OpenAI)", "AI üretimi, uygulama içi kullanım", dt.date.today().isoformat(), f.name])
        print(f"  yazıldı {dest.relative_to(ROOT)}")
    new = not LICENSES.exists()
    with LICENSES.open("a", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh)
        if new:
            w.writerow(["dosya", "kaynak", "lisans", "tarih", "orijinal_ad"])
        w.writerows(rows)
    print(f"tamam: {len(rows)} görsel. Eski dosyalar: asset_backup/{stamp}/  Lisans kaydı: docs/design/asset_licenses.csv")
    return 0


def _preview(pairs: list[tuple[Path, Img]]) -> None:
    BACKUP.mkdir(exist_ok=True)
    thumbs = BACKUP / "onizleme"
    thumbs.mkdir(exist_ok=True)
    cells = []
    for f, i in pairs:
        t = thumbs / f"{i.code}.jpg"
        im = fit(f, i)
        im.thumbnail((420, 420))
        im.save(t, "JPEG", quality=80)
        old = ASSETS / i.folder / f"{i.name}.webp"
        cells.append(
            f"<div><b>{i.code}</b> {html.escape(i.folder)}/{html.escape(i.name)}<br><small>{html.escape(f.name)}</small><br>"
            f"<img src='{html.escape(old.as_uri())}' title='eski'> → <img src='onizleme/{i.code}.jpg' title='yeni'></div>")
    (BACKUP / "onizleme.html").write_text(
        "<meta charset=utf-8><style>body{background:#171513;color:#eee;font:14px sans-serif}"
        "div{margin:12px 0}img{height:120px;vertical-align:middle;border-radius:8px}</style>"
        "<h3>Eski → yeni (kırpılmış hâli)</h3>" + "".join(cells), encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("prompts")
    im = sub.add_parser("import")
    im.add_argument("folder", type=Path)
    im.add_argument("--apply", action="store_true", help="gerçekten yerleştir (yoksa yalnızca deneme)")
    im.add_argument("--order", action="store_true", help="adı tanınmayanları indirme sırasına göre eşle")
    a = ap.parse_args()
    if a.cmd == "prompts":
        write_prompts()
        return 0
    return run_import(a.folder, a.apply, a.order)


if __name__ == "__main__":
    os.chdir(ROOT)
    sys.exit(main())
