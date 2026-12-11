"""Hareket pozlarının sırasını düzeltir (2026-12-11 görsel denetimi).
Çalıştır: python tool/content/reorder_frames.py
Önce tüm ilgili dosyaları tool/content/.frames_backup/ altına kopyalar.
İkinci kez çalıştırılırsa sıra düzeltmelerini tekrar YAPMAZ (işaret dosyası);
yalnızca _c üretildikten sonra gereken _d kopyalarını tamamlar.
"""
import pathlib, shutil

D = pathlib.Path(__file__).resolve().parents[2] / "assets/evenly/exercises"
BK = pathlib.Path(__file__).resolve().parent / ".frames_backup"
MARK = BK / "reordered.done"

def f(i, s): return D / f"{i}{s}.webp"

# yeni ek -> eski ek
MOVES = {
    "step_back_burpee": {"": "_b", "_b": "_c", "_c": ""},
    "burpee": {"": "_b", "_b": "_c", "_c": ""},
    "floor_to_stand": {"": "_d", "_b": "_c", "_c": "", "_d": "_b"},
    "plank_to_push_up": {"": "_c", "_b": "", "_c": "_b"},
    "ytw_raise": {"": "_b"},
    "clock_reach": {"": "_b"},
}
# _d = kopya kaynağı (yeniden sıralamadan SONRAKİ adlarla); koşul: gereken ek var
COPIES = {
    "step_back_burpee": ("_b", None), "burpee": ("_b", None), "plank_to_push_up": ("_b", None),
    "neck_side_bend": ("_b", "_c"), "seated_thoracic_rotation": ("_b", "_c"),
    "standing_trunk_rotation": ("_b", "_c"), "neck_rotation": ("_b", "_c"), "side_lunge": ("_b", "_c"),
}

if not MARK.exists():
    BK.mkdir(exist_ok=True)
    for i in MOVES:
        for s in ["", "_b", "_c", "_d"]:
            if f(i, s).exists(): shutil.copy2(f(i, s), BK / f(i, s).name)
    for i, m in MOVES.items():
        tmp = {new: (BK / f(i, old).name).read_bytes() for new, old in m.items()}
        for s in ["", "_b", "_c", "_d"]:
            if f(i, s).exists() and (s in m or i in ("ytw_raise", "clock_reach")): f(i, s).unlink()
        for new, data in tmp.items(): f(i, new).write_bytes(data)
        print(i, "sıra düzeltildi")
    MARK.write_text("ok")
for i, (src, need) in COPIES.items():
    if need and not f(i, need).exists():
        print(i, f": {need} henüz yok, _d bekliyor"); continue
    if not f(i, "_d").exists():
        shutil.copy2(f(i, src), f(i, "_d")); print(i, f"_d = {src} kopyası")
