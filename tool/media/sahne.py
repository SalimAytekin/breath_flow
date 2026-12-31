"""Hareket dışındaki görseller: program kapakları, hedefler, kategoriler, kartlar, nefes ve sesler.

  python tool/media/sahne.py uret [ad ...]   adı geçenler (adsız: hepsi). Ad, yolun bir parçasıdır: programs/hip_opener
  python tool/media/sahne.py al [ad ...]     uygulamaya alır; nefes görselleri .png yerine .webp olur

foto.py gibi ChatGPT aboneliğiyle çalışır, API anahtarı kullanmaz. Çıktı tool/media/cikti/sahne/
altındadır (git'e girmez); http://localhost:8765/gorseller sayfasında incelenir, onaylananlar
"al" ile uygulamaya girer. Üretilmiş görsel yeniden istenmez: yenisi gerekiyorsa dosyası silinir.
"""
import json
import subprocess
import sys
import tempfile
import time
from pathlib import Path

from PIL import Image, ImageOps

import foto

ROOT = foto.ROOT
OUT = ROOT / 'tool/media/cikti/sahne'
JOBS = json.loads((ROOT / 'tool/media/sahne_istekleri.json').read_text(encoding='utf-8'))
REFS = {**{w: foto.OUT / f'model_{w}.png' for w in foto.PEOPLE}, 'odadaki': ROOT / 'assets/evenly/cards/camera_setup_front.webp'}

STYLE = ('Photorealistic editorial photograph of a real place, natural materials, natural light, believable depth of field. '
         'Colour world: deep forest green and sage, wood, warm cream, touches of amber light. Mid-dark, rich exposure. '
         'Never: white studio, blown-out windows, neon, purple, pink or red sky, cold blue cast, illustration, 3D render look. '
         'No text, letters, numbers, logos, brand marks, watermark, sparkle icon, user interface or frame anywhere.')
PEOPLE = ('Exactly one person, fictional, adult, visibly fit with a natural athletic build, focused and motivated; not posing for the camera unless stated. '
          'Sportswear is modest and well fitting. Correct anatomy: two arms, two legs, five fingers on each hand, natural joints. '
          'The movement must be correct enough for a physiotherapist to teach from the picture.')
# Yapay durmasın istenen insanlı görseller için ('real': true).
REAL = ('REALISM IS THE MOST IMPORTANT POINT. It must pass as an unretouched frame from a real documentary fitness shoot, full-frame camera, 50 mm, f/4: '
        'visible skin pores and tiny blemishes, slightly flushed cheeks, a few loose hair strands, ordinary human proportions with a normal waist, small '
        'asymmetries in the face, real creases and seams in the clothes, slightly worn shoes, scuffs on the floor, plain natural daylight with soft real '
        'shadows, fine grain. Not glossy, no beauty retouching, no perfect model face, no hourglass figure, no dramatic orange glow, no HDR, no rim light. '
        'Every object in the background must be simple and physically correct.')
# tür: (genişlik, yükseklik, kadraj)
KINDS = {
    'program': (1250, 550, 'Very wide panoramic image, aspect ratio 25:11. The person is on the RIGHT, centred at about 68% of the width, the whole head inside the frame with space above; '
                           'the left 40% is a calm, darker, uncluttered part of the same place, because a title goes there.'),
    'category': (800, 800, 'Square image, shown very small in the app: the person is large and clear, whole body visible, centred, simple dark background with good contrast.'),
    'goal': (1024, 1024, 'Square image. The main subject is in the upper two thirds; the lower third is calm and simple.'),
    'wide': (1600, 900, 'Landscape image, aspect ratio 16:9.'),
    'intro': (1080, 1240, 'Upright image, aspect ratio 7:8. The lower quarter fades into darker floor.'),
    'tall': (1080, 1920, 'Tall portrait image, aspect ratio 9:16.'),
    'breath': (512, 512, 'Square image, shown small in the app: one simple subject, centred, large, on a calm dark green background with plenty of quiet space. Calm and quiet mood.'),
    'sound': (1024, 1024, 'Square image, also used as a full-screen background cropped to a narrow vertical strip: the main subject is in the middle, the lower part is calm. Atmospheric, quiet, no people.'),
}


def ask(exe, prompt, refs):
    with tempfile.TemporaryDirectory() as d:
        args = []
        for n, r in enumerate(refs):
            Image.open(r).convert('RGB').save(f'{d}/ref{n}.png')
            args += ['-i', str(Path(d) / f'ref{n}.png')]
        if refs:
            prompt = f'Reference image file: {Path(d) / "ref0.png"}. You must pass it as input image in the image tool call.\n{prompt}'
        run = subprocess.run([exe, 'exec', '--ignore-user-config', '--skip-git-repo-check', '--ephemeral', '--no-subagents', '--no-read-memories', '-m', foto.MODEL,
                              '--effort', 'low', '-s', 'read-only', '--json', *args, '-'], input=prompt, cwd=d, capture_output=True, text=True, encoding='utf-8', timeout=600)
    lines = [json.loads(x) for x in run.stdout.splitlines() if x.startswith('{')]
    thread = next((x['thread_id'] for x in lines if x.get('thread_id')), None)
    made = sorted((Path.home() / '.codex/generated_images' / thread).glob('*.png'), key=lambda p: p.stat().st_mtime_ns) if thread else []
    if not made:
        raise RuntimeError(' '.join(str(x.get('message') or x.get('error') or x.get('item', {}).get('text', '')) for x in lines)[-300:])
    return made[-1]


def out(path):
    return OUT / (path.replace('/', '__').rsplit('.', 1)[0] + '.png')


def take(path):
    dst, im = ROOT / path, Image.open(out(path)).convert('RGB')
    if dst.suffix == '.jpg':
        im.save(dst, 'JPEG', quality=84, optimize=True, progressive=True)
    else:
        im.save(dst.with_suffix('.webp'), 'WEBP', quality=82, method=6)
        if dst.suffix == '.png':
            dst.unlink(missing_ok=True)


def scene(exe, path):
    dst, j, t = out(path), JOBS[path], time.time()
    if dst.exists():
        return
    w, h, frame = KINDS[j['kind']]
    ref, who = j.get('ref'), ''
    if ref in foto.PEOPLE:
        who = f'The attached sheet shows the model to use, a fictional person: same face, hair, body and clothes. Take only the person from it, not the grey studio and not the layout.\n{foto.PEOPLE[ref]}\n'
    elif ref:
        who = 'The attached photo shows the fictional person, the clothes and the room to use.\n'
    human = f'{PEOPLE}\n' if ref or j['kind'] == 'program' else ''
    src = ask(exe, f'Use the built-in image generation tool exactly once, then stop. No shell commands.\n{who}{j["prompt"]}\n{human}Format: {frame}\nStyle: {STYLE}\n{REAL if j.get("real") else ""}', [REFS.get(ref, ROOT / ref)] if ref else [])
    im = Image.open(src).convert('RGB')
    ImageOps.fit(im, (w, h), Image.LANCZOS, centering=(0.5, 0.4)).save(dst)
    return f'{path}: {im.width}x{im.height}, {time.time() - t:.0f} sn'


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    picked = [p for p in JOBS if not sys.argv[2:] or any(a in p for a in sys.argv[2:])]
    if sys.argv[1:2] == ['al']:
        sys.exit(foto.each(take, picked))
    if sys.argv[1:2] != ['uret']:
        sys.exit(__doc__)
    exe, foto.PARALLEL = foto.codex(), 6
    sys.exit(foto.each(lambda p: scene(exe, p), picked))
