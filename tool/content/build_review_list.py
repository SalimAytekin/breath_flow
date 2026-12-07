"""Fizyoterapist inceleme listesi (okunaklı HTML).

Çalıştırma:  python -X utf8 tool/content/build_review_list.py TUR_NO ID[,ID...] [--freq build/freq.tsv --top N]
Çıktı:       docs/review/hareket_inceleme_<TUR>.html
Onaylanan hareketler build_body_content.py içindeki REVIEWED kümesine eklenir.
"""
import argparse, html, json, os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EX = {e["id"]: e for e in json.load(open(os.path.join(ROOT, "assets/content/body/exercises.json"), encoding="utf-8"))}
TR = json.load(open(os.path.join(ROOT, "assets/translations/tr-TR.json"), encoding="utf-8"))["ev"]


def lab(group, key):
    return TR.get(group, {}).get(str(key), str(key))


def dose(d):
    unit = "sn" if d["type"] == "time" else "tekrar"
    s = f'{d["amount"]} {unit}'
    if d.get("perSide"): s += " (her taraf)"
    if d.get("tempo"): s += f' · tempo {d["tempo"]} sn'
    return s


def name(i):
    return EX[i]["name"]["tr"] if i in EX else i


def card(n, e, tag, share):
    esc = html.escape
    meta = [
        lab("cat", e["category"]), lab("level", e["level"]), lab("pos", e["position"]),
        ", ".join(lab("eq", q) for q in e["equipment"]), dose(e["dosage"]),
    ]
    rows = [
        ("Hedefler", ", ".join(lab("goal", g) for g in e["goals"])),
        ("Bölgeler", ", ".join(lab("area", a) for a in e["areas"])),
        ("Koçun ipucu", e["cue"]["tr"]),
        ("Nerede hissetmeli", e["feel"]["tr"]),
    ]
    if e.get("easier"): rows.append(("Kolay versiyonu", name(e["easier"])))
    if e.get("harder"): rows.append(("Zor versiyonu", name(e["harder"])))
    if e.get("avoidFor"):
        rows.append(("Gelmez", ", ".join(lab("pref", p) for p in e["avoidFor"]) + " diyenlere"))
    if e.get("adaptations"):
        rows.append(("Yerine gelen", "; ".join(f'{lab("pref", k)} → {name(v)}' for k, v in e["adaptations"].items())))
    if e.get("manualOnly"): rows.append(("Otomatik seans", "Girmez; yalnız kullanıcı kendi seansına ekler"))
    if e.get("impact") == "high": rows.append(("Etki", "Yüksek (zıplamalı)"))
    if e.get("physioNote"): rows.append(("Fizyoterapist notu", e["physioNote"]["tr"]))
    steps = "".join(f"<li>{esc(s)}</li>" for s in e["steps"]["tr"])
    mistakes = "".join(f"<li>{esc(s)}</li>" for s in e["mistakes"]["tr"])
    dl = "".join(f"<dt>{esc(k)}</dt><dd>{esc(v)}</dd>" for k, v in rows)
    badge = f'<span class="tag {"new" if tag == "Yeni" else ""}">{esc(tag)}</span>'
    sh = f'<span class="share">Yolculuklarda görülme payı: %{share:.1f}</span>' if share else ""
    return f"""<article id="h{n}">
  <header><span class="no">{n}</span><div><h2>{esc(e["name"]["tr"])} {badge}</h2>
  <p class="meta">{" · ".join(esc(m) for m in meta)}</p><p class="id">{esc(e["id"])} {sh}</p></div></header>
  <div class="cols"><section><h3>Nasıl yapılır</h3><ol>{steps}</ol><h3>Sık yapılan hatalar</h3><ul>{mistakes}</ul></section>
  <section><dl>{dl}</dl></section></div>
  <p class="note">Notun: ☐ Uygun &nbsp; ☐ Düzeltilmeli: ______________________________</p>
</article>"""


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("round")
    ap.add_argument("ids", nargs="?", default="")
    ap.add_argument("--freq")
    ap.add_argument("--top", type=int, default=30)
    a = ap.parse_args()
    first = [i for i in a.ids.split(",") if i]
    share, total = {}, 0
    if a.freq:
        lines = [l.split("\t") for l in open(a.freq, encoding="utf-8").read().splitlines()]
        total = sum(int(l[1]) for l in lines)
        share = {l[0]: int(l[1]) * 100 / total for l in lines}
        top = [l[0] for l in lines if l[0] not in first][: a.top]
    else:
        top = []
    items = [(i, "Yeni") for i in first] + [(i, "Sık çıkan") for i in top]
    for i, _ in items:
        assert i in EX, i
    covered = sum(share.get(i, 0) for i in top)
    toc = "".join(f'<li><a href="#h{n}">{n}. {html.escape(EX[i]["name"]["tr"])}</a></li>' for n, (i, _) in enumerate(items, 1))
    body = "\n".join(card(n, EX[i], t, share.get(i, 0)) for n, (i, t) in enumerate(items, 1))
    doc = f"""<!DOCTYPE html><html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Evenly · Hareket incelemesi {a.round}</title><style>
:root{{--ink:#24201c;--muted:#6f675d;--line:#e4ddd2;--bg:#faf7f2;--move:#3f7a57;--amber:#a86a24}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--bg);color:var(--ink);font:16px/1.55 system-ui,-apple-system,"Segoe UI",sans-serif}}
main{{max-width:980px;margin:0 auto;padding:32px 20px 64px}}h1{{font-size:28px;margin:0 0 6px}}
.lead{{color:var(--muted);margin:0 0 18px}}.how{{background:#fff;border:1px solid var(--line);border-radius:12px;padding:14px 18px;margin-bottom:18px}}
.how li{{margin:2px 0}}nav ol{{columns:3;column-gap:24px;padding-left:0;list-style:none;font-size:14px}}nav a{{color:var(--ink)}}
article{{background:#fff;border:1px solid var(--line);border-radius:14px;padding:18px 20px;margin:16px 0;break-inside:avoid}}
article header{{display:flex;gap:14px;align-items:flex-start}}.no{{flex:none;width:34px;height:34px;border-radius:50%;background:var(--ink);color:#fff;display:grid;place-items:center;font-weight:700}}
h2{{font-size:20px;margin:2px 0}}h3{{font-size:13px;text-transform:uppercase;letter-spacing:.06em;color:var(--muted);margin:14px 0 4px}}
.meta{{margin:0;color:var(--ink);font-weight:600;font-size:14px}}.id{{margin:2px 0 0;color:var(--muted);font:12px ui-monospace,monospace}}
.share{{font-family:system-ui;margin-left:8px}}.tag{{font-size:12px;font-weight:700;padding:2px 8px;border-radius:99px;background:#eef3ef;color:var(--move);vertical-align:middle}}
.tag.new{{background:#f7ecdd;color:var(--amber)}}.cols{{display:grid;grid-template-columns:1.2fr 1fr;gap:20px}}
ol,ul{{margin:0;padding-left:20px}}dl{{margin:10px 0 0;display:grid;grid-template-columns:auto 1fr;gap:4px 12px;font-size:14px}}
dt{{color:var(--muted)}}dd{{margin:0}}.note{{margin:14px 0 0;padding-top:10px;border-top:1px dashed var(--line);color:var(--muted);font-size:14px}}
@media (max-width:720px){{.cols{{grid-template-columns:1fr}}nav ol{{columns:1}}}}@media print{{body{{background:#fff}}article{{border-color:#ccc}}}}
</style></head><body><main>
<h1>Hareket incelemesi · {a.round}. tur</h1>
<p class="lead">{len(first)} yeni hareket ve yolculuklarda en sık çıkan {len(top)} hareket. Sık çıkanlar, yolculuk seanslarındaki hareketlerin yaklaşık %{covered:.0f}'ını oluşturuyor.</p>
<div class="how"><strong>Nasıl</strong><ul>
<li>Uygun bulduklarını numarayla söylemen yeterli ("1–12 uygun").</li>
<li>Düzeltmek istediğinde numara ve ne değişmeli: adım, doz, seviye, kimlere gelmesin, kolay/zor versiyonu.</li>
<li>Onaylananlar uygulamada "fizyoterapist onaylı" olarak işaretlenir.</li>
<li>Dozlar standart seans içindir; uygulama haftalara göre kademeli artırır.</li></ul></div>
<nav><ol>{toc}</ol></nav>
{body}
</main></body></html>"""
    out = os.path.join(ROOT, "docs", "review", f"hareket_inceleme_{a.round}.html")
    open(out, "w", encoding="utf-8").write(doc)
    print(out, len(items))


main()
