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


def _texts():
    """Denetlenmiş açıklama metinleri: {kimlik: {dil: [adımlar, ipucu, his, hatalar, not]}}."""
    out, cur = {}, None
    with open(os.path.join(HERE, "exercise_texts.txt"), encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            if line.startswith("@"):
                assert line[1:] not in out, line
                cur = out[line[1:]] = {}
            else:
                lang, *cells = line.split("|")
                cur[lang] = [c.strip() for c in cells]
    return out


def revise(exercises):
    """exercise_texts.txt metinlerini uygular; ad, doz, seviye ve ilişkilere dokunmaz."""
    by_id = {x["id"]: x for x in exercises}
    for id_, langs in _texts().items():
        x = by_id[id_]
        assert set(langs) == {"tr", "en", "de", "es"}, (id_, list(langs))
        for lang, cells in langs.items():
            assert len(cells) <= 5, (id_, lang)
            for key, v in zip(("steps", "cue", "feel", "mistakes", "physioNote"), cells):
                if v in ("", "="):
                    continue
                assert key in x, (id_, key)
                x[key][lang] = v.split(" / ") if key in ("steps", "mistakes") else v
        for key in ("steps", "mistakes"):
            assert len({len(x[key][l]) for l in langs}) == 1, (id_, key, {l: len(x[key][l]) for l in langs})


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

    revise(exercises)
