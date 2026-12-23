"""Hareket ve program metinlerinin Almanca ve İspanyolcası (i18n/*.txt).

Satır: sıra|alanlar… (liste alanları " / " ile ayrılır). Sıra, içerik
dosyasındaki yerdir; ilk alan addır. Eksik satır hatadır: yeni hareket
eklenince iki dilde de satırı yazılır (test/evenly/localization_test.dart).
"""
import os

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "i18n")


def _rows(kind, lang):
    out = {}
    with open(os.path.join(HERE, f"{kind}_{lang}.txt"), encoding="utf-8") as f:
        for line in f:
            if line.strip():
                n, *cells = line.rstrip("\n").split("|")
                out[int(n)] = [c.strip() for c in cells]
    return out


def add(exercises, programs):
    for lang in ("de", "es"):
        rows = _rows("exercises", lang)
        for i, x in enumerate(exercises):
            r = rows[i]
            for key, v in zip(("name", "steps", "cue", "feel", "mistakes", "physioNote"), r):
                if isinstance(x[key]["en"], list):
                    v = v.split(" / ")
                    assert len(v) == len(x[key]["en"]), (lang, x["id"], key)
                x[key][lang] = v
            assert ("physioNote" in x) == (len(r) == 6), (lang, x["id"], "physioNote")
        rows = _rows("programs", lang)
        for i, x in enumerate(programs):
            texts, sessions = rows[i][: rows[i].index("S")], rows[i][rows[i].index("S") + 1:]
            keys = ("name", "tagline", "description", "forWhom")
            assert len(texts) == len(keys) and len(sessions) == len(x["sessions"]), (lang, x["id"])
            for key, v in zip(keys, texts):
                x[key][lang] = v
            for s, v in zip(x["sessions"], sessions):
                s["name"][lang] = v
