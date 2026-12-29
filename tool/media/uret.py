"""Koç sesi ve hareket videosu üretimi (Gemini API).

  python tool/media/uret.py ses              12 cümle x 5 ses, dinleme sayfası
  python tool/media/uret.py video            3 hareketin hazırlığı ve tahmini ücreti (istek göndermez)
  python tool/media/uret.py video --uret     3 hareketin videosunu üretir (ÜCRETLİ)
  python tool/media/uret.py video --uret squat push_up   seçilen hareketler

Anahtar GEMINI_API_KEY ortam değişkeninden ya da depo dışındaki
%USERPROFILE%\\.evenly\\gemini.txt dosyasından okunur; ekrana yazılmaz, depoya girmez.
Dışarı yalnız koç cümleleri ve bizim ürettiğimiz hareket kareleri gider.
Çıktılar tool/media/cikti/ altındadır (git'e girmez). Üretilmiş dosya yeniden
istenmez: yarıda kalan iş aynı komutla sürer.
"""
import base64
import html
import io
import json
import os
import re
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'tool/media/cikti'
URL = 'https://generativelanguage.googleapis.com/v1beta/interactions'
TTS = 'gemini-3.8-flash-tts'
VIDEO = 'gemini-omni-1.2-flash'
USD_PER_SECOND = 0.07  # 720p, 29 Aralık 2026

# ── Ses ──

VOICES = {
    'Sulafat': 'sıcak', 'Achird': 'arkadaşça', 'Sadachbia': 'canlı', 'Puck': 'neşeli', 'Kore': 'kararlı',
}
COACH = 'a friendly Turkish personal trainer standing next to the client, natural native Turkish, '
LINES = [
    ('hazirlan', 'Hazırlan. Squat.', 'inviting, energy building up'),
    ('basla', 'Başla!', 'short, energetic, punchy'),
    ('dik', 'Göğsünü biraz daha yukarıda tut.', 'calm and clear correction, never scolding'),
    ('sag', 'Şimdi başını yavaşça sağa eğ.', 'slow, soft, soothing'),
    ('devam', 'Güzel, böyle devam!', 'pleased, warm, smiling'),
    ('nefes', 'Böyle kal, nefes almayı unutma.', 'steady and reassuring'),
    ('son_uc', 'Son üç!', 'rising excitement, urging on'),
    ('son_bir', 'Son bir! Hadi!', 'peak excitement, almost cheering'),
    ('dinlen', 'Dinlen. Sıradaki: Plank.', 'relaxed exhale, tension released'),
    ('taraf', 'Taraf değiştir.', 'brisk and friendly'),
    ('kilo', 'Kilonu bulduk. Sekiz kilo.', 'satisfied, a small discovery'),
    ('bitti', 'Güzel iş çıkardın. Bugün rekor kırdın!', 'proud, genuinely happy celebration'),
]


def key():
    k = os.environ.get('GEMINI_API_KEY', '').strip()
    f = Path.home() / '.evenly/gemini.txt'
    if not k and f.exists():
        k = f.read_text(encoding='utf-8-sig').strip()
    if not k:
        sys.exit(f'Anahtar yok. {f} dosyasına yalnız anahtarı yapıştırıp kaydet, sonra yeniden çalıştır.')
    return k


def ask(body, kind):
    """İsteği gönderir, yanıttaki son [kind] parçasının baytlarını döndürür."""
    data = json.dumps(body).encode()
    for wait in (5, 20, 45, None):
        req = urllib.request.Request(URL, data, {'x-goog-api-key': key(), 'Content-Type': 'application/json'})
        try:
            with urllib.request.urlopen(req, timeout=300) as r:
                return pick(json.load(r), kind)
        except urllib.error.HTTPError as e:
            text = e.read().decode(errors='replace')
            if e.code not in (429, 500, 503) or wait is None:
                try:
                    text = json.loads(text)['error']['message']
                except (ValueError, KeyError, TypeError):
                    pass
                sys.exit(f'Servis reddetti ({e.code}): {text[:400]}')
            print(f'  servis meşgul ya da sınır doldu ({e.code}), {wait} sn sonra yeniden')
            time.sleep(wait)


def pick(reply, kind):
    parts = [c for s in reply.get('steps', []) if s.get('type') == 'model_output' for c in s.get('content', []) if c.get('type') == kind]
    if not parts or not parts[-1].get('data'):
        sys.exit(f"Yanıtta {kind} yok (durum: {reply.get('status')}).")
    return base64.b64decode(parts[-1]['data'])


def ffmpeg(*args):
    subprocess.run(['ffmpeg', '-y', '-v', 'error', *map(str, args)], check=True)


def ses():
    d = OUT / 'ses'
    d.mkdir(parents=True, exist_ok=True)
    rows = []
    for id_, text, mood in LINES:
        cells = []
        for v in VOICES:
            f = d / f'{id_}_{v}.mp3'
            if not f.exists():
                print(f'{v}: {text}')
                wav = d / 'gecici.wav'
                wav.write_bytes(ask({
                    'model': TTS,
                    'input': [{'type': 'user_input', 'content': [{'type': 'text', 'text': text, 'annotations': [{'type': 'speech_metadata', 'style': COACH + mood}]}]}],
                    'response_format': {'type': 'audio'},
                    'generation_config': {'speech_config': [{'voice': v}]},
                }, 'audio'))
                ffmpeg('-i', wav, '-ac', 1, '-b:a', '96k', f)
                wav.unlink()
            cells.append(f'<td><audio controls preload="none" src="data:audio/mpeg;base64,{base64.b64encode(f.read_bytes()).decode()}"></audio></td>')
        rows.append(f'<tr><th scope="row">{html.escape(text)}</th>{"".join(cells)}</tr>')
    page = OUT / 'ses_denemesi.html'
    head = ''.join(f'<th>{v}<small>{t}</small></th>' for v, t in VOICES.items())
    page.write_text(f'''<!doctype html><html lang="tr"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Koç sesi denemesi</title>
<style>body{{background:#101a15;color:#f3efe4;font:16px/1.5 "Segoe UI",system-ui,sans-serif;margin:28px}}h1{{font-size:26px;margin:0 0 6px}}p{{color:#b4c0b5;max-width:70ch}}
div{{overflow-x:auto}}table{{border-collapse:collapse;margin-top:18px}}th,td{{padding:10px 12px;border-bottom:1px solid #2b3c33;text-align:left}}th[scope]{{min-width:220px;font-weight:600}}small{{display:block;color:#b4c0b5;font-weight:400}}audio{{width:200px;height:36px}}</style>
<h1>Koç sesi denemesi</h1><p>Aynı cümleler beş ayrı sesle. Hangisi sana antrenör gibi geliyorsa adını yaz; telaffuzu bozuk olan cümle varsa onu da söyle.</p>
<div><table><tr><th></th>{head}</tr>{"".join(rows)}</table></div></html>''', encoding='utf-8')
    print('Dinleme sayfası:', page)


# ── Video ──

TRIAL = ['dumbbell_lateral_raise', 'squat', 'bird_dog']
SECONDS = 3


def second_first():
    s = (ROOT / 'lib/features/body/ui/player_picture_reps.dart').read_text(encoding='utf-8')
    return set(re.findall(r"'(\w+)'", re.search(r'pictureStartsSecond = \{(.*?)\};', s, re.S).group(1)))


def scales():
    """Karelerin uygulamadaki ölçek düzeltmesi: kişi her karede aynı boyda görünür."""
    s = (ROOT / 'lib/features/body/ui/player_picture_frames.dart').read_text(encoding='utf-8')
    return {i: [tuple(map(int, t)) for t in re.findall(r'\((\d+), (-?\d+), (-?\d+)\)', v)] for i, v in re.findall(r"'(\w+)': \[(.*?)\]", s, re.S)}


def widen(path, scale):
    """4:3 stüdyo karesini 16:9'a genişletir: kenardaki boş duvar ve zemin sürer."""
    k, x, y = scale[0] / 1000, scale[1] / 1000, scale[2] / 1000
    w, h = round(960 * k), round(720 * k)
    im = Image.open(path).convert('RGB').resize((w, h), Image.LANCZOS)
    left, top = 160 + round(x * (960 - w)), round(y * (720 - h))
    # Kenar pikselleri dışarı doğru uzatılır, çizgi kalmasın diye yumuşatılır.
    edge = Image.new('RGB', (1280, 720))
    edge.paste(im.crop((0, 0, w, 1)).resize((w, max(top, 1))), (left, 0))
    edge.paste(im.crop((0, h - 1, w, h)).resize((w, max(720 - top - h, 1))), (left, top + h))
    edge.paste(im, (left, top))
    edge.paste(edge.crop((left, 0, left + 6, 720)).resize((left, 720)), (0, 0))
    edge.paste(edge.crop((left + w - 6, 0, left + w, 720)).resize((1280 - left - w, 720)), (left + w, 0))
    wide = edge.filter(ImageFilter.GaussianBlur(3))
    wide.paste(im, (left, top))
    b = io.BytesIO()
    wide.save(b, 'JPEG', quality=94)
    return b.getvalue()


def prompt(e):
    steps = ' '.join(e['steps']['en'])
    return (f"Exercise instruction clip: {e['name']['en']}. The first image is the start position, the second image is the end position of the same repetition. "
            f'Show one smooth, controlled movement from the first to the second, at even speed, with anatomically correct joints. How it is done: {steps} '
            'Locked-off camera, no zoom, no cuts. Same person, clothes, equipment, studio backdrop and light in every frame. '
            'Hands and feet that touch the floor stay in place. Nothing else moves. No text, no logos. Silent, no music, no voice.')


def loop(raw, out):
    """Gidişin tersi dönüştür: ileri + geri, tek tekrar. Baş ve son aynı karedir, ses yoktur."""
    ffmpeg('-i', raw, '-an', '-filter_complex',
           '[0:v]crop=ih*4/3:ih,scale=720:540,fps=24,split[a][b];[b]reverse,trim=start_frame=1,setpts=PTS-STARTPTS[r];[a][r]concat=n=2:v=1[v]',
           '-map', '[v]', '-c:v', 'libx264', '-crf', 26, '-preset', 'slow', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', out)


def video(ids, go):
    ex = json.loads((ROOT / 'assets/content/body/exercises.json').read_text(encoding='utf-8'))
    ex = {e['id']: e for e in (ex['exercises'] if isinstance(ex, dict) else ex)}
    flip, scale = second_first(), scales()
    d = OUT / 'video'
    d.mkdir(parents=True, exist_ok=True)
    todo = [i for i in ids if not (d / f'{i}_ham.mp4').exists()]
    print(f'{len(todo)} hareket, tahmini ücret {len(todo) * SECONDS * USD_PER_SECOND:.2f} dolar')
    for i in ids:
        t = [*scale.get(i, []), *[(1000, 0, 0)] * 4]
        first, last = (widen(ROOT / f'assets/evenly/exercises/{i}{["", "_b"][n]}.webp', t[n]) for n in ((1, 0) if i in flip else (0, 1)))
        (d / f'{i}_1.jpg').write_bytes(first)
        (d / f'{i}_2.jpg').write_bytes(last)
        raw = d / f'{i}_ham.mp4'
        if not raw.exists():
            if not go:
                continue
            print(i)
            raw.write_bytes(ask({
                'model': VIDEO,
                'input': [*({'type': 'image', 'data': base64.b64encode(x).decode(), 'mime_type': 'image/jpeg'} for x in (first, last)), {'type': 'text', 'text': prompt(ex[i])}],
                'response_format': {'type': 'video', 'resolution': '720p', 'aspect_ratio': '16:9', 'duration': f'{SECONDS}s'},
            }, 'video'))
        loop(raw, d / f'{i}.mp4')
        print(f'  {i}.mp4 {round((d / f"{i}.mp4").stat().st_size / 1024)} KB')
    if not go and todo:
        print('Kareler hazır. Üretmek için --uret ekle.')


if __name__ == '__main__':
    args = sys.argv[1:]
    if args[:1] == ['ses']:
        ses()
    elif args[:1] == ['video']:
        video([a for a in args[1:] if a != '--uret'] or TRIAL, '--uret' in args)
    else:
        sys.exit(__doc__)
