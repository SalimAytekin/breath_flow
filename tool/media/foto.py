"""Hareket fotoğrafları: ChatGPT aboneliğiyle, sabit iki modelle üretir.

  python tool/media/foto.py kart               iki modelin kartı (kadin, erkek)
  python tool/media/foto.py uret dead_bug ...  seçilen hareketler (adsız: listedekilerin hepsi)

ChatGPT masaüstü programının içindeki codex komutu, oradaki girişle çalışır; API anahtarı
kullanılmaz. Dışarı yalnız istem ve kendi ürettiğimiz fotoğraflar gider. Çıktı
tool/media/cikti/foto/ altındadır (git'e girmez); onaylananlar uygulamaya ayrıca alınır.
Üretilmiş kare yeniden istenmez: yenisi gerekiyorsa dosyası silinir.
"""
import json
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'tool/media/cikti/foto'
JOBS = json.loads((ROOT / 'tool/media/foto_istekleri.json').read_text(encoding='utf-8'))
PARALLEL = 4
STUDIO_GREY = (132, 128, 128)
MODEL = 'gpt-6-luna'  # yalnız isteği iletir; az hak harcasın. Görseli her durumda görsel modeli üretir.

STUDIO = ('Seamless plain warm-grey studio backdrop and floor, soft even light from the front-left, soft contact shadow. '
          'Photorealistic fitness instruction photo, landscape 4:3, 50 mm look')
WHOLE = 'hip-height camera, whole body visible with space on every side'
PEOPLE = {
    'kadin': 'Fictional woman, about 30, fit and athletic natural build, light olive skin, brown eyes, dark brown hair pulled back into a mid-height ponytail. '
             'Sage green racerback tank top that covers the waist, dark charcoal full-length leggings, white trainers.',
    'erkek': 'Fictional man, about 32, fit and athletic natural build, light olive skin, brown eyes, short dark brown wavy hair, short trimmed beard. '
             'Sage green fitted crew-neck t-shirt, dark charcoal training shorts to just above the knee, white trainers.',
}
RULES = ('Anatomically correct joints, hands with five fingers, exactly two arms and two legs. No text, logos, arrows, watermark, other people or extra objects. '
         'Left and right always mean the person\'s own left and right.')
CARD_REFS = {'kadin': ['dumbbell_lateral_raise', 'dumbbell_calf_raise'], 'erkek': ['shoulder_tap']}


def codex():
    out = subprocess.run(['powershell', '-NoProfile', '-Command', '(Get-AppxPackage OpenAI.Codex).InstallLocation'], capture_output=True, text=True, check=True).stdout.strip()
    exe = Path(out) / 'app/resources/codex.exe'
    if not out or not exe.exists():
        sys.exit('ChatGPT masaüstü programı bulunamadı.')
    return exe


def ask(exe, prompt, refs, count):
    """Boş bir klasörde çalıştırır; üretilen kareleri sırasıyla döndürür."""
    with tempfile.TemporaryDirectory() as d:
        args = []
        paths = ', '.join(str(Path(d) / f'ref{n}.png') for n in range(len(refs)))
        prompt = (f'Reference image file(s): {paths}. In EVERY image tool call you must pass the reference file(s) as input images. '
                  f'A call without them is wrong, because the face and the studio would change.\n{prompt}')
        for n, r in enumerate(refs):
            Image.open(r).convert('RGB').save(f'{d}/ref{n}.png')
            args += ['-i', str(Path(d) / f'ref{n}.png')]
        run = subprocess.run([exe, 'exec', '--ignore-user-config', '--skip-git-repo-check', '--ephemeral', '--no-subagents', '--no-read-memories', '-m', MODEL,
                              '--effort', 'low', '-s', 'read-only', '--json', *args, '-'], input=prompt, cwd=d, capture_output=True, text=True, encoding='utf-8', timeout=900)
    lines = [json.loads(x) for x in run.stdout.splitlines() if x.startswith('{')]
    thread = next((x['thread_id'] for x in lines if x.get('thread_id')), None)
    made = sorted((Path.home() / '.codex/generated_images' / thread).glob('*.png'), key=lambda p: p.stat().st_mtime_ns) if thread else []
    if len(made) != count:
        errors = [str(x.get('message') or x.get('error')) for x in lines if 'error' in x.get('type', '') or x.get('type') == 'turn.failed']
        said = [x['item']['text'] for x in lines if x.get('item', {}).get('type') == 'agent_message']
        raise RuntimeError(f'{len(made)}/{count} kare. {" ".join(errors)[:300]} {" ".join(said)[-300:]}')
    return made


def corners(im):
    """Üst iki köşedeki fon rengi."""
    w, h = im.size
    return [im.crop(c).resize((1, 1), Image.BOX).getpixel((0, 0)) for c in ((w // 40, h // 40, w // 8, h // 6), (w * 7 // 8, h // 40, w * 39 // 40, h // 6))]


def grey(src, dst):
    """Fonu uygulamadaki stüdyo grisine getirir; aynı hareketin kareleri aynı ışıkta olur.
    İkinci kez uygulanınca bir şey değişmez. Duvarlı karede koyu köşe fondur."""
    im = Image.open(src).convert('RGB')
    bg = min(corners(im), key=sum)
    lut = [min(255, round(v * STUDIO_GREY[c] / bg[c])) for c in range(3) for v in range(256)]
    im.point(lut).save(dst)


def warmth(path):
    """Üst köşelerdeki fonun sıcaklığı. Model kartı verilmeden üretilen karede fon kahverengiye
    kayar (18 ve üstü), yüz de değişir; kartla üretilende 10-15'tir."""
    r, _, b = zip(*corners(Image.open(path).convert('RGB')))
    return (sum(r) - sum(b)) / 2


def card(exe, who):
    out = OUT / f'model_{who}.png'
    if out.exists():
        return
    prompt = (f'Use the built-in image generation tool exactly once, then stop. No shell commands.\nThe attached photos show the model (a fictional person) and the studio.\n'
              f'Create one model reference sheet, landscape 4:3, of this same person: four full-body standing views side by side at the same height: front, three-quarter, exact side, back. '
              f'Arms relaxed, neutral posture, calm friendly face. In the top right corner one larger head-and-shoulders portrait, front view.\n{PEOPLE[who]}\n{STUDIO}, {WHOLE}.\n{RULES}')
    shutil.copy(ask(exe, prompt, [ROOT / f'assets/evenly/exercises/{r}.webp' for r in CARD_REFS[who]], 1)[0], out)


def move(exe, id_):
    j = JOBS[id_]
    files = [OUT / f'{id_}_{n + 1}.png' for n in range(len(j['frames']))]
    if all(f.exists() for f in files):
        return f'{id_}: hazır'
    who, t = j.get('who', 'kadin'), time.time()
    frames = '\n'.join(f'Frame {n + 1}: {x}' for n, x in enumerate(j['frames']))
    count = len(j['frames'])
    how = ('Use the built-in image generation tool exactly once, then stop.' if count == 1 else
           f'Use the built-in image generation tool exactly {count} times, one call per frame, in order, then stop. Make each later frame by editing frame 1, so that person, face, clothes, '
           'camera, framing, body size, equipment position and light stay identical and only the described body parts move. Never put two frames in one image.')
    prompt = (f'{how} No shell commands.\nThe attached sheet shows the model to use (a fictional person) and the studio. Keep the same face, hair, body and clothes. Do not copy the sheet layout.\n'
              f'{PEOPLE[who]}\n{STUDIO}, {j.get("shot", WHOLE)}.\nCamera: {j["camera"]}.\n{RULES}\nParts of the body that stay in contact with the floor, wall or chair stay in the same place in every frame.\n'
              f'Exercise: {j["name"]}. Equipment: {j["gear"]}.\n{frames}')
    for attempt in range(3):
        try:
            made = ask(exe, prompt, [OUT / f'model_{who}.png'], count)
        except RuntimeError:  # eksik ya da fazla kare
            if attempt == 2:
                raise
            continue
        if max(map(warmth, made)) < 17:
            break
    else:
        id_ += ' (KONTROL ET: model kartı kullanılmamış olabilir)'
    for src, dst in zip(made, files):
        grey(src, dst)
    return f'{id_}: {count} kare, {attempt + 1}. deneme, {time.time() - t:.0f} sn'


def each(fn, items):
    bad = 0
    with ThreadPoolExecutor(PARALLEL) as pool:
        for item, job in [(i, pool.submit(fn, i)) for i in items]:
            try:
                print(job.result() or f'{item}: hazır', flush=True)
            except Exception as e:  # biri olmazsa ötekiler sürer
                bad += 1
                print(f'{item}: OLMADI. {e}', flush=True)
    return bad


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    exe, args = codex(), sys.argv[1:]
    if args[:1] == ['kart']:
        sys.exit(each(lambda w: card(exe, w), args[1:] or list(PEOPLE)))
    if args[:1] == ['uret']:
        sys.exit(each(lambda i: move(exe, i), args[1:] or list(JOBS)))
    sys.exit(__doc__)
