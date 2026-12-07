"""Öğretici hareket görselleri: ChatGPT istemleri + otomatik yerleştirme.

Her hareketin iki görseli olabilir:
  exercises/<id>.webp    başlangıç pozu (zorunlu; yoksa yer tutucu çizilir)
  exercises/<id>_b.webp  bitiş pozu (isteğe bağlı; varsa oynatıcı iki pozu
                         tempo ile yumuşakça değiştirir, hareket "canlanır")

Kullanım (proje kökünden, Windows'ta `python -X utf8 ...`):
  python tool/assets/exercise_images.py prompts             -> docs/design/EXERCISE_IMAGE_PROMPTS.md
  python tool/assets/exercise_images.py import KLASOR       -> deneme: ne nereye gidecek
  python tool/assets/exercise_images.py import KLASOR --apply

Dosya adı hareket kimliği olmalı: "squat.png" (başlangıç), "squat_b.png" (bitiş).
Görsel 1440x1080'e "kırparak doldur" ile getirilir, WebP %82 kaydedilir.
Eski dosya silinmez: asset_backup/exercises-<zaman>/ altına kopyalanır.
Gerektirir: Pillow.
"""

from __future__ import annotations

import datetime as dt
import json
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
EXERCISES = ROOT / "assets" / "content" / "body" / "exercises.json"
OUT = ROOT / "assets" / "evenly" / "exercises"
DOC = ROOT / "docs" / "design" / "EXERCISE_IMAGE_PROMPTS.md"
BACKUP = ROOT / "asset_backup"
SIZE = (1440, 1080)
EXTS = {".png", ".jpg", ".jpeg", ".webp"}

STYLE = (
    "Instructional fitness photo, 4:3 landscape. Same model, outfit, studio and camera as the reference image: "
    "an adult woman with her hair in a bun, sage-green fitted tank top, dark grey leggings, light grey sneakers or barefoot as in the reference; "
    "seamless light grey studio backdrop, soft even light, full body visible with space around her, camera at hip height. "
    "Anatomically correct, realistic proportions, calm neutral expression. No text, no logos, no watermark, no props other than those named."
)

# Bitiş pozu için ek açıklama gerekenler (adımlardan anlaşılmayanlar).
END_HINT = {
    "squat": "bottom of the squat, thighs near parallel, heels down, chest up, arms reaching forward",
    "dumbbell_floor_press": "dumbbells pressed straight up above her chest, arms extended",
    "barbell_floor_press": "elbows lowered to touch the floor, bar just above her chest",
    "barbell_deadlift": "standing fully upright holding the barbell at her thighs, hips and knees locked, shoulders back",
    "barbell_glute_bridge": "hips lifted so her body forms a straight line from knees to shoulders, bar still on her hip crease",
    "dumbbell_lying_triceps_extension": "elbows bent, dumbbells lowered beside her head, upper arms still vertical",
}

# Başlangıç pozu eksik hareketler için açık tarif.
START_DESC = {
    "towel_pull_apart": "standing tall, holding a rolled bath towel taut by both ends, arms straight in front at chest height",
    "prone_elbow_row": "lying face down on a mat, forehead resting on a folded towel, elbows bent with hands on the floor beside the shoulders",
    "seated_towel_row": "sitting on a mat with legs straight forward, a towel looped around the soles of her feet, holding both ends with arms extended",
    "wall_plank": "side view, standing one step from a wall with forearms resting on the wall at shoulder height, body in a straight line from head to heels",
    "standing_bird_dog": "side view, standing tall beside a chair, one hand lightly on the chair back, feet hip-width",
    "dumbbell_floor_press": "lying on her back on a mat, knees bent, holding a pair of matte black hexagonal dumbbells at chest level with upper arms on the floor and elbows at 45 degrees",
    "dumbbell_reverse_lunge": "front three-quarter view, standing tall holding a pair of matte black hexagonal dumbbells at her sides, feet hip-width",
    "dumbbell_split_squat": "side view, staggered stance with one foot forward and one back, standing tall holding a pair of matte black hexagonal dumbbells at her sides",
    "dumbbell_sumo_squat": "front view, wide stance with toes slightly turned out, holding one matte black hexagonal dumbbell vertically with both hands between her legs, arms long",
    "dumbbell_glute_bridge": "side view, lying on her back on a mat, knees bent, feet flat, holding one matte black hexagonal dumbbell across her hip bones with both hands",
    "dumbbell_single_leg_rdl": "side view, standing on her left leg with the knee soft, holding one matte black hexagonal dumbbell in her right hand at her thigh",
    "dumbbell_lateral_raise": "front view, standing tall holding a pair of matte black hexagonal dumbbells (light) at her sides, elbows slightly bent",
    "dumbbell_reverse_fly": "side view, hinged forward at the hips about 45 degrees with a flat back, knees soft, holding a pair of matte black hexagonal dumbbells (light) hanging below her shoulders",
    "dumbbell_biceps_curl": "front view, standing tall holding a pair of matte black hexagonal dumbbells at her sides with palms facing forward",
    "dumbbell_lying_triceps_extension": "side view, lying on her back on a mat, knees bent, holding a pair of matte black hexagonal dumbbells straight above her chest with arms extended",
    "dumbbell_suitcase_carry": "front view, standing tall holding one matte black hexagonal dumbbell in her right hand at her side, shoulders level",
    "dumbbell_thruster": "front three-quarter view, standing with feet hip-width holding a pair of matte black hexagonal dumbbells at shoulder height, elbows forward",
    "dumbbell_calf_raise": "side view, standing tall beside a wall, one matte black hexagonal dumbbell in her outer hand at her side, the other hand resting lightly on the wall, heels on the floor",
    "barbell_deadlift": "side view, a standard steel barbell loaded with two medium black bumper plates on the floor over her mid-foot, she is hinged down gripping the bar shoulder-width with a flat back, chest up, shins near the bar",
    "barbell_rdl": "side view, standing tall holding a standard steel barbell loaded with two medium black bumper plates at hip level with straight arms, knees soft",
    "barbell_row": "side view, hinged forward about 45 degrees with a flat back and bent knees, holding a standard steel barbell loaded with two medium black bumper plates hanging below her shoulders with straight arms",
    "barbell_floor_press": "side view, lying on her back on a mat, knees bent, holding a standard steel barbell loaded with two medium black bumper plates above her chest with straight arms",
    "barbell_glute_bridge": "side view, lying on her back on a mat, knees bent, a standard steel barbell loaded with two medium black bumper plates resting across her hip crease with a folded towel under the bar, hands holding the bar",
    "barbell_curl": "front view, standing tall holding a standard steel barbell loaded with two medium black bumper plates (light plates) at her thighs with an underhand shoulder-width grip",
}


def load() -> list[dict]:
    return json.loads(EXERCISES.read_text(encoding="utf-8"))


def wants_end(e: dict) -> bool:
    """Bitiş pozu yalnızca tekrarlı (reps) ve gidip gelen hareketlerde anlamlı;
    tutuşlar, esnemeler ve nefes tek pozla kalır."""
    return e["dosage"].get("type") == "reps" and e["category"] not in ("flexibility", "breathing")


def has(name: str) -> bool:
    return (OUT / f"{name}.webp").exists()


def prompts() -> None:
    ex = load()
    missing = [e for e in ex if not has(e["id"])]
    lines = [
        "# Öğretici hareket görselleri — ChatGPT istemleri",
        "",
        "Bu dosya `python -X utf8 tool/assets/exercise_images.py prompts` ile üretilir; elle düzenleme.",
        "",
        "## Nasıl",
        "1. ChatGPT'de yeni bir sohbet aç ve **referans görseli** ekle: `assets/evenly/exercises/squat.webp`",
        "   (aynı kişi, aynı kıyafet, aynı stüdyo kalsın diye her istekte bu görseli kullan).",
        "2. Aşağıdaki istemi yapıştır. Görseli **hareket kimliğiyle** kaydet: `wall_plank.png`, bitiş pozu `squat_b.png`.",
        "3. Hepsini bir klasöre indir, evde:",
        "   ```",
        "   python -X utf8 tool/assets/exercise_images.py import KLASOR          # deneme",
        "   python -X utf8 tool/assets/exercise_images.py import KLASOR --apply  # yerleştir",
        "   ```",
        "4. Bitiş pozu (`_b`) eklenen hareket, oynatıcıda ve hareket detayında iki poz arasında yumuşakça gidip gelir.",
        "   Bitiş pozunda **kamera, kişi ve ışık birebir aynı** olmalı; yalnızca vücut pozisyonu değişir.",
        "",
        f"## 1. Eksik başlangıç görselleri ({len(missing)})",
        "",
    ]
    for e in missing:
        desc = START_DESC.get(e["id"]) or e["steps"]["en"][0]
        lines += [f"### `{e['id']}.png` — {e['name']['tr']}", "", "```", f"{STYLE} Pose: {desc}.", "```", ""]
    lines += [
        "## 2. Bitiş pozları (hareketi canlandırır)",
        "",
        "Önce en çok kullanılanlardan başla; her eklenen hareket hemen canlanır. Referans olarak o hareketin **kendi**",
        "başlangıç görselini ekle (`assets/evenly/exercises/<id>.webp`), sonra istemi yapıştır.",
        "",
    ]
    movers = [e for e in ex if wants_end(e)]
    done = sum(1 for e in movers if has(e["id"] + "_b"))
    lines += [
        f"Durum: {done}/{len(movers)} tekrarlı hareketin bitiş pozu var "
        "(tutuş, esneme ve nefes hareketleri tek pozla kalır).",
        "",
    ]
    for e in movers:
        if has(e["id"] + "_b"):
            continue
        steps = e["steps"]["en"]
        end = END_HINT.get(e["id"]) or (steps[1] if len(steps) > 1 else steps[0])
        lines += [
            f"### `{e['id']}_b.png` — {e['name']['tr']}",
            "",
            "```",
            "Edit the attached reference photo: keep exactly the same person, outfit, studio, lighting and camera framing. "
            f"Change only the body position to the END of this movement: {end}. "
            "Anatomically correct, no text, no logos.",
            "```",
            "",
        ]
    DOC.write_text("\n".join(lines), encoding="utf-8")
    print(f"{DOC.relative_to(ROOT)}: {len(missing)} eksik başlangıç, {len(movers) - done} bitiş pozu istemi")


def fit(img):
    from PIL import Image

    img = img.convert("RGB")
    tw, th = SIZE
    s = max(tw / img.width, th / img.height)
    img = img.resize((round(img.width * s), round(img.height * s)), Image.LANCZOS)
    left = (img.width - tw) // 2
    top = (img.height - th) // 2
    return img.crop((left, top, left + tw, top + th))


def do_import(folder: Path, apply: bool) -> None:
    from PIL import Image

    ids = {e["id"] for e in load()}
    plan, skipped = [], []
    for f in sorted(folder.iterdir()):
        if f.suffix.lower() not in EXTS:
            continue
        name = f.stem.strip().lower().replace(" ", "_").replace("-", "_")
        base = name[:-2] if name.endswith("_b") else name
        if base not in ids:
            skipped.append(f.name)
            continue
        plan.append((f, OUT / f"{name}.webp"))
    for src, dst in plan:
        print(f"{src.name:40} -> {dst.relative_to(ROOT)}{'  (üzerine)' if dst.exists() else ''}")
    for s in skipped:
        print(f"{s:40} -> ATLANDI (hareket kimliği tanınmadı)")
    if not apply:
        print("\nDeneme. Yerleştirmek için --apply ekle.")
        return
    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    for src, dst in plan:
        if dst.exists():
            b = BACKUP / f"exercises-{stamp}"
            b.mkdir(parents=True, exist_ok=True)
            shutil.copy2(dst, b / dst.name)
        fit(Image.open(src)).save(dst, "WEBP", quality=82, method=6)
    print(f"\n{len(plan)} görsel yerleştirildi. Sonra: python -X utf8 tool/assets/exercise_images.py prompts")


if __name__ == "__main__":
    args = sys.argv[1:]
    if args[:1] == ["prompts"]:
        prompts()
    elif args[:1] == ["import"] and len(args) >= 2:
        do_import(Path(args[1]), "--apply" in args)
    else:
        print(__doc__)
