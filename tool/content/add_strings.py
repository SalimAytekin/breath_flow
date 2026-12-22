"""Dört dilde metin ekler ya da değiştirir (ev.* ve kök anahtarlar).

    python3 tool/content/add_strings.py < metinler.json
    {"ev.live.retry": ["Yeniden dene", "Try again", "Erneut versuchen", "Reintentar"]}

Sıra: tr, en, de, es. `null` verilen dil değişmez; tek başına `null` anahtarı siler.
"""
import json
import os
import sys

DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "translations")
FILES = ["tr-TR.json", "en-US.json", "de-DE.json", "es-ES.json"]


def apply(items):
    for i, name in enumerate(FILES):
        path = os.path.join(DIR, name)
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        for key, values in items.items():
            *head, last = key.split(".")
            node = data
            for part in head:
                node = node.setdefault(part, {})
            if values is None:
                node.pop(last, None)
            elif values[i] is not None:
                node[last] = values[i]
        with open(path, "w", encoding="utf-8") as f:
            json.dump(data, f, ensure_ascii=False, indent=2)
            f.write("\n")


if __name__ == "__main__":
    items = json.load(sys.stdin)
    apply(items)
    print(len(items), "anahtar")
