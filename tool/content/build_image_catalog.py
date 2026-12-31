"""Görsel kataloğu: uygulamadaki her görsel, dosyası ve göründüğü ekranlar.

Çalıştırma:  python tool/content/build_image_catalog.py
Çıktı:       docs/design/gorsel_katalogu.html
Açma:        python tool/content/image_catalog_server.py --ac (notlar dosyaya kaydedilir)

Tarayıcıda assets/ klasöründeki asıl dosya görünür; oraya ulaşılamayan yerde
(uygulamanın önizlemesi, telefon) sayfaya gömülü küçük kopya. Görsel değişince betik
yeniden çalıştırılır. Çıktı büyük olduğu için git'e girmez. Yeni bir kullanım
eklenirse buradaki "yer" metinleri de güncellenir.
"""
import base64
import io
import json
import re
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'docs/design/gorsel_katalogu.html'
EV = 'assets/evenly'


def load(p):
    return json.loads((ROOT / p).read_text(encoding='utf-8'))


tr = load('assets/translations/tr-TR.json')['ev']
programs = load('assets/content/body/programs.json')
exercises = load('assets/content/body/exercises.json')
exercises = exercises['exercises'] if isinstance(exercises, dict) else exercises


def name_of(v):
    return v.get('tr') if isinstance(v, dict) else v


sections = []


def section(id_, title, intro, short=None):
    sections.append({'id': id_, 'title': title, 'short': short or title, 'intro': intro, 'items': []})


def mini(im):
    im = im.convert('RGBA') if im.mode in ('P', 'LA', 'RGBA') else im.convert('RGB')
    im.thumbnail((560, 560))
    b = io.BytesIO()
    im.save(b, 'WEBP', quality=68)
    return base64.b64encode(b.getvalue()).decode()


# 1 Ocak 2027'de yenilenenler artık notlu değildir.
RENEWED = {p.rsplit('.', 1)[0] for p in load('tool/media/sahne_istekleri.json')} | {f'{EV}/brand/mark'}


def item(title, files, where, note=None, hidden=(), group=None):
    files = [files] if isinstance(files, str) else files
    if files and files[0].rsplit('.', 1)[0] in RENEWED:
        note = None
    shots = []
    for f in files:
        p = ROOT / f
        if not p.exists():
            print('YOK:', f)
            continue
        im = Image.open(p)
        w, h = im.size
        shots.append({'f': f, 'm': mini(im), 'w': w, 'h': h, 'kb': round(p.stat().st_size / 1024), 'off': Path(f).stem in hidden})
    if shots:
        sections[-1]['items'].append({'t': title, 's': shots, 'y': where, 'n': note, 'g': group})


# ── 1. Karşılama ──
section('giris', 'Karşılama ve giriş', 'Uygulamayı ilk açanın gördüğü görseller.', 'Karşılama')
item('Karşılama ekranı', f'{EV}/cards/welcome_hero.webp', ['İlk açılış: "Planımı oluştur" ekranının tamamı'])
item('Giriş ekranı', f'{EV}/cards/onboarding_hero.webp',
     ['Hesap oluştur / Giriş yap ekranının üstü', 'Hesaptan geri yükleme ekranı', 'Premium ekranı (hedef seçilmemişse)'])
item('Evenly işareti', f'{EV}/brand/mark.png', ['Karşılama ekranı', 'Açılış ekranı', 'Profil', 'Koç mesajları'])
item('Google simgesi', f'{EV}/brand/google_g.png', ['"Google ile devam et" düğmesi'])

section('hedef', 'Hedefler', 'Tanışmada "Seni buraya ne getirdi?" sorusunda altısı yan yana durur. Seçilen hedefin görseli Yolculuk haritasının ve Premium ekranının üstünde de çıkar.')
GOAL_NOTE = 'Altı hedef yan yana duruyor ama ışığı ve rengi birbirinden çok farklı: '
goal_notes = {
    'loseWeight': None, 'conditioning': None, 'flexibility': None,
    'buildMuscle': GOAL_NOTE + 'bu siyah beyaza yakın, sert.',
    'posture': GOAL_NOTE + 'bu bembeyaz ve soğuk.',
    'balance': GOAL_NOTE + 'bu gri ve sisli.',
}
for g in ['loseWeight', 'buildMuscle', 'posture', 'flexibility', 'conditioning', 'balance']:
    item(tr['goal'][g], f'{EV}/goals/{g}.webp', ['Tanışma: hedef seçimi', 'Yolculuk haritasının üstü', 'Premium ekranının üstü'], goal_notes[g])

# ── 2. Bugün ──
section('bugun', 'Bugün', 'Bugün sekmesinin kendi görselleri. Günün antrenman kartı ise aşağıdaki program fotoğraflarından birini kullanır.')
item('Tanışma kartı', f'{EV}/cards/today_hero.webp', ['Bugün: planı olmayan kişinin gördüğü büyük kart'])
item('Zihin önerisi', f'{EV}/cards/mind_card.webp', ['Bugün: altta duran nefes önerisi kartı', 'Mind ilk açılış tanıtımı'],
     'Koyu mavi gece; Bugün ekranının sıcak yeşil tonundan ayrılıyor.')

# ── 3. Program fotoğrafları ──
section('program', 'Program ve antrenman fotoğrafları',
        'En çok yerde görünen grup. Aynı fotoğraf hem programın kendisinde hem Body girişlerinde hem de planındaki günlerde kullanılır; birini değiştirince hepsi değişir.')
uses = {}


def use(pid, text):
    uses.setdefault(pid, []).append(text)


mode = tr['make']['mode']
for pid, m in [('dumbbell_strength', 'region'), ('strength_start', 'full'), ('quiet_cardio', 'cardio'), ('hip_opener', 'mobility')]:
    use(pid, f'Body girişi: "{mode[m]}" kutusu ve seçim ekranı')
for pid, t in [('bodyweight_strength', 'göğüs'), ('back_scapula', 'sırt'), ('upper_posture', 'omuz'), ('core_pelvis', 'karın'),
               ('lower_body', 'bacak ve kalça'), ('dumbbell_strength', 'kol')]:
    use(pid, f'Bölge seansı: {t} seçilince')
for pid, t in [('conditioning_base', 'sakin tempo'), ('quiet_cardio', 'orta tempo'), ('conditioning_two', 'yüksek tempo')]:
    use(pid, f'Kondisyon seansı: {t}')
for pid, t in [('neck_shoulder_break', 'boyun ve omuz'), ('morning_opener', 'sırt ve gövde'), ('low_back_hips_break', 'bacaklar'),
               ('hip_opener', 'kalça ve tüm vücut')]:
    use(pid, f'Esneme seansı: {t}')
for pid, t in [('lower_body', 'alt vücut günü'), ('bodyweight_strength', 'üst vücut ve tüm vücut A günü'), ('dumbbell_strength', 'tüm vücut B günü'),
               ('conditioning_base', 'tüm vücut + kondisyon günü'), ('tempo_up', 'kondisyon + karın günü'), ('morning_opener', 'hafif toparlanma günü'),
               ('back_scapula', 'duruş ve sırt günü'), ('neck_shoulder_break', 'duruş ve boyun günü'), ('core_pelvis', 'karın ve kalça günü'),
               ('flexible_mobile', 'hareketlilik günü'), ('balance_daily', 'denge ve bacak günü')]:
    use(pid, f'Kişisel plan (Bugün kartı, plan sonucu, antrenman önizlemesi): {t}')
COLD = 'Açık ve soğuk stüdyo ışığı; koyu yeşil ekranda parlak bir boşluk gibi duruyor.'
prog_notes = {
    'strength_start': COLD + ' Body\'nin dört girişinden biri olduğu için en çok göze batan bu.',
    'back_scapula': COLD, 'conditioning_base': COLD, 'desk_break': COLD, 'neck_shoulder_break': COLD, 'upper_posture': 'Düz mint duvar; öteki fotoğraflardaki gerçek ortam burada yok.',
    'conditioning_two': 'Kırmızı-mor gün batımı setin en doygun rengi; yanındaki kartları bastırıyor.',
}
for p in programs:
    kind = 'program' if p['kind'] == 'plan' else 'tek seans / kısa mola'
    item(name_of(p['name']), f"{EV}/programs/{p['id']}.webp",
         [f'Program kartı ve sayfası ({kind})'] + (['Bugün: kısa molalar'] if p['kind'] != 'plan' else []) + uses.get(p['id'], []), prog_notes.get(p['id']))

# ── 4. Hareket kütüphanesi ──
section('kategori', 'Hareket kütüphanesi başlıkları', 'Body sekmesinin altındaki kategori satırlarında küçük kare olarak görünür.')
for c in ['cardio', 'strength', 'mobility', 'flexibility', 'balance', 'functional']:
    item(tr['cat'][c], f'{EV}/categories/{c}.webp', ['Body: hareket kütüphanesi satırı'],
         'Düz renkli çizim. Uygulamanın kalanı gerçek fotoğraf olduğu için başka bir uygulamadan gelmiş gibi duruyor.')

section('bolge', 'Vücut bölgesi şekilleri', 'Kütüphanedeki bölge filtresinde küçük kare, "Bölge Bölge Çalış" ve "Esne ve Hareketlen" seçimlerinde yakınlaştırılmış olarak görünür.')
maker = {
    'chest': 'Bölge seçimi: göğüs', 'shoulders': 'Bölge seçimi: omuz', 'arms': 'Bölge seçimi: ön kol ve arka kol', 'back': 'Bölge seçimi: sırt; esneme: sırt ve gövde',
    'core': 'Bölge seçimi: karın', 'glutes': 'Bölge seçimi: kalça', 'quads': 'Bölge seçimi: ön bacak', 'hamstrings': 'Bölge seçimi: arka bacak',
    'calves': 'Bölge seçimi: baldır', 'upper_back': 'Esneme seçimi: boyun ve omuz', 'hips': 'Esneme seçimi: kalça', 'legs': 'Esneme seçimi: bacaklar ve tüm vücut',
}
used_areas = {a for e in exercises for a in e['areas']}
for f in sorted((ROOT / EV / 'regions').glob('*.webp')):
    a = f.stem
    where = (['Kütüphane: bölge filtresi'] if a in used_areas else []) + ([maker[a]] if a in maker else [])
    item(tr['area'][a], f'{EV}/regions/{a}.webp', where or ['Şu an hiçbir ekranda görünmüyor'],
         'Hatalı: "Tüm vücut" yazıyor ama yalnız sol üst kol boyalı.' if a == 'full_body' else None)

# ── 5. Mind ──
section('ihtiyac', 'Mind: ihtiyaç daireleri', 'Mind\'ın en üstündeki "Şimdi ne yapmak istersin?" daireleri.')
for n in ['calm', 'focus', 'energy', 'clear', 'sleep']:
    item(tr['need'][n], f'{EV}/cards/need_{n}.webp', ['Mind: üstteki daireler'])

STAR = 'Köşesinde görseli üreten aracın ✦ işareti kalmış.'
section('nefes', 'Mind: nefes egzersizleri', 'Nefes kartlarının görselleri. Nefes çalışırken arkadaki sahne bunlar değil, alttaki ses fotoğraflarından orman, nehir, deniz ya da gecedir.')
for f, t in [('kutu_nefesi', 'Kutu Nefesi'), ('basit_sayma_nefesi', 'Basit Sayma Nefesi'), ('farkindalik_nefesi', 'Farkındalık Nefesi'),
             ('uzunca_nefes_ver', 'Uzunca Nefes Ver'), ('diyafram_nefesi', 'Diyafram Nefesi'), ('esit_nefes', 'Eşit Nefes'),
             ('yavaslatici_nefes', 'Yavaşlatıcı Nefes'), ('beden_farkindaligi', 'Beden Farkındalığı Nefesi'), ('gevseme_nefesi', 'Gevşeme Nefesi'),
             ('canlandirici_diyafram', 'Canlandırıcı Diyafram'), ('sabah_nefesi', 'Sabah Nefesi'), ('gune_baslama_nefesi', 'Güne Başlangıç Nefesi')]:
    item(t, f'assets/images/exercises/{f}.webp', ['Mind: nefes kartları', 'Mind: favoriler ve son yaptıkların'],
         STAR + ' Kahverengi-turuncu dünyası uygulamanın yeşiliyle uyuşmuyor.')

section('ses', 'Mind: sesler ve sahneler', 'Ses kartları, hazır karışımların kapağı ve oynatıcının tam ekran arka planı.')
scenes = {
    'forest': ['Mind\'ın üst sahnesi ve bazı nefeslerin arka planı', 'Karışım kapağı: Orman deresi', 'Antrenman oynatıcısında bir arka plan'],
    'ocean': ['Uzun ve yavaş nefeslerin arka planı', 'Rüya günlüğünün üstü', 'Karışım kapağı: Deniz ve piyano'],
    'river': ['Canlandıran nefeslerin arka planı'],
    'night_crickets': ['Uyku bölümünün sahnesi', 'Uyku merkezinin üstü', 'Uyku nefeslerinin arka planı'],
    'light_rain': ['Karışım kapağı: Yağmurlu kafe'], 'campfire': ['Karışım kapağı: Kamp gecesi'], 'rain_on_tent': ['Karışım kapağı: Çadırda fırtına'],
    'train': ['Karışım kapağı: Yağmurda gece treni'], 'tibetan_bowls': ['Karışım kapağı: Derin huzur'],
}
sound_notes = {
    'binaural_focus': ' Neon beyin, öteki doğa ve mekân sahnelerinden kopuk.',
    'river': ' Suluboya gibi duruyor; ötekiler fotoğrafa daha yakın.',
}
for f, t in [('forest', 'Orman'), ('ocean', 'Okyanus'), ('river', 'Nehir'), ('night_crickets', 'Gece ve cırcır böcekleri'), ('light_rain', 'Hafif yağmur'),
             ('heavy_rain', 'Şiddetli yağmur'), ('rain_on_tent', 'Çadırda yağmur'), ('thunder', 'Gök gürültüsü'), ('campfire', 'Kamp ateşi'),
             ('rainy_car_ride', 'Yağmurda araba'), ('bus_ride', 'Otobüs'), ('train', 'Tren'), ('cafe', 'Kafe'), ('library', 'Kütüphane'),
             ('white_noise', 'Beyaz gürültü'), ('piano', 'Piyano'), ('meditation_bell', 'Meditasyon zili'), ('tibetan_bowls', 'Tibet çanakları'),
             ('binaural_focus', 'Binaural odak')]:
    item(t, f'assets/images/sounds/{f}.jpg', ['Mind: ses kartı ve oynatıcı arka planı'] + scenes.get(f, []), STAR + sound_notes.get(f, ''))

# ── 6. Kamera, ilerleme, koç ──
section('kamera', 'Kamera koçu ve ilerleme', '')
for f, t, w in [('camera_setup_front', 'Kurulum: yüzün kameraya dönük', 'Kamera kurulumu: önden izlenen hareketler'),
                ('camera_setup_side', 'Kurulum: yan dur', 'Kamera kurulumu: yandan izlenen hareketler'),
                ('camera_setup_floor', 'Kurulum: yer hareketi', 'Kamera kurulumu: yerde yapılan hareketler')]:
    item(t, f'{EV}/cards/{f}.webp', [w])
item('Kamera koçu tanıtımı', f'{EV}/cards/coach_teaser.webp', ['Kamera koçunun ilk açılış tanıtımı, 2. sayfa'],
     'Koyu mavi gece sahnesi ve başka bir kişi; hemen ardından gelen kurulum görselleri yeşil ve gündüz.')
item('Kontrol noktası', f'{EV}/cards/progress_card.webp', ['4 haftada bir gelen kontrol noktasının üstü'])
item('Koç yüzü', f'{EV}/brand/coach_avatar.webp', ['Koç mesajlarındaki yuvarlak resim'], 'Çizgi karakter; ekranların kalanı fotoğraf.')

# ── 7. Egzersizler ──
dart = (ROOT / 'lib/evenly/assets/evenly_assets.dart').read_text(encoding='utf-8')
wrong = set(re.findall(r"'([a-z0-9_]+)'", re.search(r'wrongFrames = (?:<String>)?\{(.*?)\};', dart, re.S).group(1)))
audit = (ROOT / 'docs/review/EXERCISE_IMAGE_FIXES_FINAL.md').read_text(encoding='utf-8')
fix = {}
level = None
for line in audit.splitlines():
    if line.startswith('## '):
        level = 'kritik' if 'Kritik öncelik' in line else 'orta' if 'Orta öncelik' in line else 'düşük' if 'Düşük öncelik' in line else None
    if m := re.match(r'### `(\w+)`', line):
        current = m.group(1)
    if level in ('kritik', 'orta') and (m := re.match(r'- \*\*Sorun:\*\* (.*)', line)):
        fix[current] = (level, m.group(1))
    if level == 'düşük' and line.startswith('| `'):
        ids, note = [c.strip() for c in line.strip('|').split('|')][:2]
        for i in re.findall(r'`(\w+)`', ids):
            fix.setdefault(i, (level, note))
section('egzersiz', 'Egzersizler', 'Hareketi öğreten kareler: kütüphanede, antrenman önizlemesinde ve antrenman sırasında sırayla döner. Videoya geçeceğimiz grup bu. Soluk kareler yanlış pozu gösterdiği için uygulamada gizli.')
order = {'kritik': 0, 'orta': 1, 'düşük': 2}
label = {'kritik': 'Kritik: ', 'orta': 'Yenilenmeli: ', 'düşük': 'Küçük kusur: '}
# Kareleri 30 Aralık 2026'da yenilenenler artık notlu değildir.
for i, j in json.loads((ROOT / 'tool/media/foto_istekleri.json').read_text(encoding='utf-8')).items():
    if 'pose' not in j:
        fix.pop(i, None)
for e in sorted(exercises, key=lambda e: (order.get(fix.get(e['id'], ('',))[0], 3), name_of(e['name']))):
    frames = [f'{EV}/exercises/{e["id"]}{s}.webp' for s in ['', '_b', '_c', '_d']]
    frames = [f for f in frames if (ROOT / f).exists()]
    lv = fix.get(e['id'])
    item(name_of(e['name']), frames, [tr['cat'][e['category']]], label[lv[0]] + lv[1] if lv else None, hidden=wrong)

# ── 8. Kullanılmayan ──
section('bos', 'Hiçbir ekranda görünmeyenler', 'Dosyası duruyor ama uygulamada çıkmıyor. Bunları değiştirmek bir şeyi değiştirmez.')
for f in ['cards/coach_hero.webp', 'cards/daily_session.webp', 'brand/coach_hello.webp', 'brand/coach_calm.webp', 'brand/coach_cheer.webp', 'categories/breathing.webp']:
    item(Path(f).stem, f'{EV}/{f}', ['Kullanılmıyor'])

short = {'program': 'Programlar', 'kategori': 'Kütüphane', 'bolge': 'Bölgeler', 'ihtiyac': 'Mind', 'nefes': 'Nefes', 'ses': 'Sesler', 'kamera': 'Kamera', 'bos': 'Kullanılmayan'}
for s in sections:
    s['short'] = short.get(s['id'], s['short'])

PAGE = r'''<!doctype html>
<html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Evenly görsel kataloğu</title>
<style>
:root{--bg:#101a15;--panel:#18251e;--line:#2b3c33;--text:#f3efe4;--soft:#b4c0b5;--mint:#9ad8b0;--amber:#e3b778;--red:#ef9d8b}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--text);font:16px/1.5 "Segoe UI",system-ui,sans-serif}
header{padding:32px 28px 12px;max-width:1500px;margin:auto}
h1{margin:0 0 8px;font-size:30px;line-height:1.2}
header p{margin:0;color:var(--soft);max-width:72ch}
nav{position:sticky;top:0;z-index:5;background:var(--bg);border-bottom:1px solid var(--line)}
nav>div{max-width:1500px;margin:auto;padding:10px 28px 12px;display:flex;flex-wrap:wrap;gap:8px;align-items:center}
#links{flex-basis:100%;display:flex;overflow-x:auto;scrollbar-width:thin}
nav a{white-space:nowrap;color:var(--soft);text-decoration:none;padding:4px 2px;margin-right:10px;font-size:15px}
nav a:hover{color:var(--text)}
button,input{font:inherit;color:inherit}
.f{background:none;border:1px solid var(--line);border-radius:20px;padding:5px 14px;cursor:pointer;color:var(--soft)}
.f[aria-pressed=true]{background:var(--mint);border-color:var(--mint);color:#0d1b13}
#q{background:var(--panel);border:1px solid var(--line);border-radius:20px;padding:6px 16px;width:220px}
#q::placeholder{color:var(--soft)}
main{max-width:1500px;margin:auto;padding:0 28px 120px}
section{padding-top:36px;scroll-margin-top:88px}
h2{margin:0;font-size:22px}
section>p{margin:4px 0 0;color:var(--soft);max-width:80ch}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:18px;margin-top:18px}
.card{background:var(--panel);border:1px solid var(--line);border-radius:14px;overflow:hidden;display:flex;flex-direction:column}
.card.bad{border-color:var(--red)}
.pics{display:flex;height:200px;background:#0b120e;cursor:zoom-in}
.pics img{flex:1;min-width:0;height:100%;object-fit:contain}
.pics img.off{opacity:.28}
.in{padding:12px 14px 14px;display:flex;flex-direction:column;gap:8px;flex:1}
h3{margin:0;font-size:17px}
ul{margin:0;padding-left:18px;color:var(--soft);font-size:15px}
.note{color:var(--amber);font-size:15px;margin:0}
.file{color:var(--soft);font:13px/1.4 Consolas,monospace;word-break:break-all;margin-top:auto}
.mark{border:1px solid var(--line);background:none;border-radius:10px;padding:8px;cursor:pointer}
.mark:hover{border-color:var(--red)}
.bad .mark{background:var(--red);border-color:var(--red);color:#2a0f09}
.why{display:none;background:var(--bg);border:1px solid var(--line);border-radius:10px;padding:8px 10px;width:100%}
.bad .why{display:block}
#bar{position:fixed;left:0;right:0;bottom:0;background:#0b120e;border-top:1px solid var(--line);padding:12px 28px;display:none;gap:16px;align-items:center;justify-content:center}
#bar.on{display:flex}
#state{color:var(--soft)}#state.err{color:var(--red)}
#copy{background:var(--mint);color:#0d1b13;border:0;border-radius:10px;padding:9px 18px;cursor:pointer}
dialog{border:0;padding:0;background:#0b120e;color:var(--text);max-width:96vw;max-height:96vh;border-radius:12px}
dialog::backdrop{background:#000c}
dialog div{display:flex;gap:6px;justify-content:center}
dialog img{max-height:84vh;max-width:94vw;min-width:0;flex:0 1 auto;object-fit:contain}
dialog p{margin:0;padding:10px 16px}
:focus-visible{outline:2px solid var(--mint);outline-offset:2px}
</style></head><body>
<header><h1>Evenly görsel kataloğu</h1>
<p>Her kartta görsel, göründüğü ekranlar ve dosyası var. Hoşuna gitmeyeni işaretle, istersen nedenini yaz; altta çıkan düğmeyle listeyi kopyalayıp sohbete yapıştır. Sarı yazılar Claude'un notu, son karar senin.</p></header>
<nav><div id="nav"><div id="links"></div></div></nav><main id="m"></main>
<div id="bar"><span id="count"></span><span id="state"></span><button id="copy">Listeyi kopyala</button></div>
<dialog id="d"><div></div><p></p></dialog>
<script>
const DATA=__DATA__,KEY='evenly-gorsel';
// Sunucudan açılınca kayıtlı notlar buraya yazılır (image_catalog_server.py).
const SAVED=/*NOTLAR*/null;
let marks=SAVED||{};if(!SAVED)try{marks=JSON.parse(localStorage.getItem(KEY))||{}}catch{}
let filter='all';
const $=(t,p={},...c)=>{const e=Object.assign(document.createElement(t),p);e.append(...c);return e};
const nav=document.getElementById('nav'),m=document.getElementById('m'),d=document.getElementById('d');
const state=(t,bad)=>{const e=document.getElementById('state');e.textContent=t;e.className=bad?'err':''};
let queue={},busy=false;
const flush=async()=>{if(busy||!Object.keys(queue).length)return;busy=true;const q=queue;queue={};let ok=false;
 try{ok=(await fetch('/notlar',{method:'POST',body:JSON.stringify(q)})).ok}catch{}
 busy=false;if(ok){state('Dosyaya kaydedildi');flush()}else{queue={...q,...queue};state('Kaydedilemedi, yeniden deneniyor. Sayfayı kapatma.',true);setTimeout(flush,3000)}};
onbeforeunload=e=>{if(busy||Object.keys(queue).length)e.preventDefault()};
const save=id=>{if(SAVED){if(id){queue[id]=id in marks?marks[id]:null;flush()}}else{try{localStorage.setItem(KEY,JSON.stringify(marks))}catch{}state('Notlar yalnız bu sekmede duruyor',true)}
 const n=Object.keys(marks).length;document.getElementById('bar').className=n?'on':'';document.getElementById('count').textContent=n+' görsel işaretli'};
const img=(x,p)=>{const e=$('img',p);e.onerror=()=>{e.onerror=null;e.src='data:image/webp;base64,'+x.m};e.src='../../'+x.f;return e};
for(const s of DATA){
 document.getElementById('links').append($('a',{href:'#'+s.id,textContent:s.short}));
 const g=$('div',{className:'grid'});
 for(const i of s.items){
  const id=i.s[0].f,c=$('article',{className:'card'+(id in marks?' bad':'')});
  c.dataset.q=(i.t+' '+i.y.join(' ')+' '+i.s.map(x=>x.f).join(' ')).toLocaleLowerCase('tr');c.dataset.note=i.n?1:'';
  const pics=$('div',{className:'pics'},...i.s.map(x=>img(x,{loading:'lazy',alt:i.t,className:x.off?'off':''})));
  pics.onclick=()=>{d.firstChild.replaceChildren(...i.s.map(x=>img(x,{alt:''})));d.lastChild.textContent=i.t;d.showModal()};
  const why=$('input',{className:'why',placeholder:'Neyi beğenmedin? (isteğe bağlı)',value:marks[id]||''});
  why.oninput=()=>{marks[id]=why.value;save(id)};
  const b=$('button',{className:'mark',textContent:id in marks?'İşareti kaldır':'Beğenmedim'});
  b.onclick=()=>{const on=!(id in marks);on?marks[id]=why.value:delete marks[id];c.classList.toggle('bad',on);b.textContent=on?'İşareti kaldır':'Beğenmedim';save(id);on&&why.focus()};
  c.append(pics,$('div',{className:'in'},$('h3',{textContent:i.t}),$('ul',{},...i.y.map(y=>$('li',{textContent:y}))),...(i.n?[$('p',{className:'note',textContent:i.n})]:[]),
   $('div',{className:'file',textContent:i.s.map(x=>x.f+'  '+x.w+'×'+x.h).join('\n'),style:'white-space:pre-wrap'}),b,why));
  g.append(c)}
 m.append($('section',{id:s.id},$('h2',{textContent:s.title+' ('+s.items.length+')'}),$('p',{textContent:s.intro}),g))}
const apply=()=>{const q=document.getElementById('q').value.toLocaleLowerCase('tr');
 for(const s of m.children){let n=0;for(const c of s.querySelectorAll('.card')){const ok=(filter=='all'||(filter=='note'?c.dataset.note:c.classList.contains('bad')))&&c.dataset.q.includes(q);c.hidden=!ok;c.style.display=ok?'':'none';n+=ok}s.style.display=n?'':'none'}};
for(const[k,t]of[['all','Hepsi'],['note','Claude\'un not düştükleri'],['bad','İşaretlediklerim']]){const b=$('button',{className:'f',textContent:t,ariaPressed:k=='all'});
 b.onclick=()=>{filter=k;nav.querySelectorAll('.f').forEach(x=>x.ariaPressed=x==b);apply()};nav.append(b)}
nav.append($('input',{id:'q',type:'search',placeholder:'Ara: squat, orman…',oninput:apply}));
d.onclick=()=>d.close();
document.getElementById('copy').onclick=async e=>{const t='Beğenmediğim görseller:\n'+DATA.flatMap(s=>s.items.filter(i=>i.s[0].f in marks).map(i=>'- '+i.t+' ('+i.s[0].f+')'+(marks[i.s[0].f]?': '+marks[i.s[0].f]:''))).join('\n');
 try{await navigator.clipboard.writeText(t)}catch{const a=$('textarea',{value:t});document.body.append(a);a.select();document.execCommand('copy');a.remove()}
 e.target.textContent='Kopyalandı, sohbete yapıştır';setTimeout(()=>e.target.textContent='Listeyi kopyala',2500)};
save();
</script></body></html>
'''
OUT.write_text(PAGE.replace('__DATA__', json.dumps(sections, ensure_ascii=False).replace('</', '<\\/')), encoding='utf-8', newline='\n')

seen = {s['f'] for sec in sections for i in sec['items'] for s in i['s']}
all_files = {p.relative_to(ROOT).as_posix() for d in [EV, 'assets/images'] for p in (ROOT / d).rglob('*') if p.suffix in ('.webp', '.png', '.jpg') and 'exercise_masks' not in p.parts}
print('kart:', sum(len(s['items']) for s in sections), 'görsel:', len(seen))
print('katalogda olmayan:', sorted(all_files - seen))
for s in sections:
    print(f"  {s['title']}: {len(s['items'])} kart, {sum(1 for i in s['items'] if i['n'])} notlu")
