"""Görsel kataloğunu açar ve notları yazıldığı anda dosyaya kaydeder.

Çalıştırma:  python tool/content/image_catalog_server.py   (--ac: tarayıcıda da açar)
Adres:       http://localhost:8765        görsel kataloğu
             http://localhost:8765/yeni        yeni üretilen hareket fotoğrafları, eskisiyle yan yana
             http://localhost:8765/gorseller   öteki yeni görseller (kapak, hedef, nefes, ses...)
Notlar:      docs/design/gorsel_notlari.json

Yalnız bu bilgisayardan erişilir. Sayfa dosyadan açılırsa notlar tarayıcı
hafızasında kalır ve panel kapanınca silinebilir; bu yüzden buradan açılır.
"""
import json
import os
import sys
import threading
import webbrowser
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import unquote, urlsplit

ROOT = Path(__file__).resolve().parents[2]
PAGE = ROOT / 'docs/design/gorsel_katalogu.html'
NOTES = ROOT / 'docs/design/gorsel_notlari.json'
DONE = ROOT / 'docs/design/gorsel_notlari_biten.json'  # incelenip uygulamaya alınanlar; sayfalarda çıkmaz
NEW = ROOT / 'tool/media/cikti/foto'
SCENES = ROOT / 'tool/media/cikti/sahne'
PORT = 8765
HOSTS = {f'localhost:{PORT}', f'127.0.0.1:{PORT}'}
TYPES = {'.webp': 'image/webp', '.png': 'image/png', '.jpg': 'image/jpeg'}
lock = threading.Lock()


def read():
    return json.loads(NOTES.read_text(encoding='utf-8')) if NOTES.exists() else {}


def pending(ids):
    done = json.loads(DONE.read_text(encoding='utf-8')) if DONE.exists() else {}
    return [i for i in ids if f'yeni:{i}' not in done]


def merge(changes):
    """Yalnız değişen notları işler: açık kalmış eski bir sekme ötekinin notunu silmez."""
    with lock:
        notes = read()
        for k, v in changes.items():
            if v is None:
                notes.pop(k, None)
            else:
                notes[k] = str(v)
        tmp = NOTES.with_suffix('.tmp')
        tmp.write_text(json.dumps(notes, ensure_ascii=False, indent=1), encoding='utf-8', newline='\n')
        os.replace(tmp, NOTES)
        return len(notes)


def review():
    """tool/media/foto.py ile üretilenler: eski kareler, yeni kareler ve hareketin tarifi."""
    jobs = json.loads((ROOT / 'tool/media/foto_istekleri.json').read_text(encoding='utf-8'))
    ex = json.loads((ROOT / 'assets/content/body/exercises.json').read_text(encoding='utf-8'))
    ex = {e['id']: e for e in (ex['exercises'] if isinstance(ex, dict) else ex)}
    items = []
    for i in pending(jobs):
        new = sorted(NEW.glob(f'{i}_[0-9].png'))
        if new:
            old = [f'/assets/evenly/exercises/{i}{s}.webp' for s in ('', '_b', '_c', '_d') if (ROOT / f'assets/evenly/exercises/{i}{s}.webp').exists()]
            items.append({'id': i, 't': ex[i]['name']['tr'], 'steps': ex[i]['steps']['tr'], 'old': old, 'new': [f'/yeni/{f.name}?{f.stat().st_mtime_ns}' for f in new]})
    return page(items, 'Yeni hareket fotoğrafları', 'hareket', 'Her hareketin adımları, uygulamadaki eski fotoğrafı ve yenisi yan yana. Poz doğruysa “Uygun”, değilse “Düzelt” de ve nedenini yaz. Uygulamaya yalnız uygun dediklerin girecek.')


def scenes():
    """tool/media/sahne.py ile üretilenler; adları ve yerleri katalogdan gelir."""
    html = PAGE.read_text(encoding='utf-8')
    known = {i['s'][0]['f']: i for s in json.JSONDecoder().raw_decode(html[html.index('const DATA=') + 11:])[0] for i in s['items'] if i['s']}
    items, notes = [], read()
    for path in pending(json.loads((ROOT / 'tool/media/sahne_istekleri.json').read_text(encoding='utf-8'))):
        new = SCENES / (path.replace('/', '__').rsplit('.', 1)[0] + '.png')
        if new.exists():
            k = known.get(path, {'t': path, 'y': []})
            items.append({'id': path, 't': k['t'], 'steps': [f'Yeri: {y}' for y in k['y']] + ([f'Notun: {notes[path]}'] if path in notes else []), 'old': [f'/{path}'] if (ROOT / path).exists() else [], 'new': [f'/gorseller/{new.name}?{new.stat().st_mtime_ns}'], 'own': True})
    return page(items, 'Yeni görseller', 'görsel', 'İşaretlediğin görsellerin eskisi ve yenisi yan yana. Beğendiysen “Uygun”, değilse “Düzelt” de ve nedenini yaz. Uygulamaya yalnız uygun dediklerin girecek.')


def page(items, title, unit, intro):
    data = json.dumps(items, ensure_ascii=False).replace('</', '<\\/')
    notes = json.dumps({k: v for k, v in read().items() if k.startswith('yeni:')}, ensure_ascii=False).replace('</', '<\\/')
    return REVIEW.replace('__TITLE__', title).replace('__UNIT__', unit).replace('__INTRO__', intro).replace('__DATA__', data).replace('__NOTES__', notes)


REVIEW = r'''<!doctype html><html lang="tr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>__TITLE__</title>
<style>
:root{--bg:#101a15;--panel:#18251e;--line:#2b3c33;--text:#f3efe4;--soft:#b4c0b5;--mint:#9ad8b0;--red:#ef9d8b}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text);font:16px/1.5 "Segoe UI",system-ui,sans-serif}
header,main{max-width:1200px;margin:auto;padding:24px 24px 0}h1{margin:0 0 6px;font-size:28px;line-height:1.2}header p{margin:0;color:var(--soft);max-width:70ch}
#bar{position:sticky;top:0;z-index:2;background:var(--bg);border-bottom:1px solid var(--line);padding:10px 24px;color:var(--soft)}#bar.err{color:var(--red)}
article{border-bottom:1px solid var(--line);padding:28px 0}h2{margin:0 0 4px;font-size:21px}ol{margin:0 0 14px;padding-left:20px;color:var(--soft);max-width:80ch}
.row{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,300px),1fr));gap:18px}
h3{margin:0 0 6px;font-size:15px;font-weight:600;color:var(--soft)}.new h3{color:var(--mint)}
.pics{display:grid;grid-template-columns:repeat(2,1fr);gap:6px}.pics img{width:100%;display:block;aspect-ratio:4/3;object-fit:cover;border-radius:8px;background:#0b120e;cursor:zoom-in}
.pics.own{grid-template-columns:1fr}.pics.own img{aspect-ratio:auto;width:auto;max-width:100%;max-height:440px}.new{grid-column:span 1}.do{display:flex;gap:10px;margin-top:14px;flex-wrap:wrap}button,input{font:inherit;color:inherit}
button{border:1px solid var(--line);background:none;border-radius:10px;padding:8px 16px;cursor:pointer}button[aria-pressed=true].ok{background:var(--mint);border-color:var(--mint);color:#0d1b13}
button[aria-pressed=true].no{background:var(--red);border-color:var(--red);color:#2a0f09}input{flex:1;min-width:220px;background:var(--panel);border:1px solid var(--line);border-radius:10px;padding:8px 12px}input::placeholder{color:var(--soft)}
dialog{border:0;padding:0;background:#0b120e;max-width:96vw;max-height:96vh}dialog img{display:block;max-width:96vw;max-height:94vh}dialog::backdrop{background:#000c}:focus-visible{outline:2px solid var(--mint);outline-offset:2px}
</style></head><body><header><h1>__TITLE__</h1><p>__INTRO__</p></header>
<div id="bar"></div><main></main><dialog><img alt=""></dialog><script>
const DATA=__DATA__,N=__NOTES__,main=document.querySelector('main'),bar=document.getElementById('bar'),dlg=document.querySelector('dialog');dlg.onclick=()=>dlg.close();
const $=(t,p={},...c)=>{const e=Object.assign(document.createElement(t),p);e.append(...c);return e};
let q={},busy=false,msg='';
const show=bad=>{const v=DATA.map(d=>N['yeni:'+d.id]).filter(x=>x!=null);bar.className=bad?'err':'';bar.textContent=`${DATA.length} __UNIT__ · ${v.filter(x=>x=='uygun').length} uygun · ${v.filter(x=>x!='uygun').length} düzeltilecek${msg?' · '+msg:''}`};
const flush=async()=>{if(busy||!Object.keys(q).length)return;busy=true;const s=q;q={};let ok=false;try{ok=(await fetch('/notlar',{method:'POST',body:JSON.stringify(s)})).ok}catch{}busy=false;
 if(ok){msg='Dosyaya kaydedildi';show();flush()}else{q={...s,...q};msg='Kaydedilemedi, yeniden deneniyor. Sayfayı kapatma.';show(true);setTimeout(flush,3000)}};
onbeforeunload=e=>{if(busy||Object.keys(q).length)e.preventDefault()};
for(const d of DATA){const k='yeni:'+d.id,pics=(l)=>$('div',{className:d.own?'pics own':'pics'},...l.map(s=>{const i=$('img',{src:s,alt:d.t,loading:'lazy'});i.onclick=()=>{dlg.firstChild.src=s;dlg.showModal()};return i}));
 const ok=$('button',{className:'ok',textContent:'Uygun'}),no=$('button',{className:'no',textContent:'Düzelt'}),w=$('input',{placeholder:'Neyi düzeltelim?',ariaLabel:'Neyi düzeltelim?'});
 const draw=()=>{const v=N[k];ok.ariaPressed=v=='uygun';no.ariaPressed=v!=null&&v!='uygun';w.hidden=v==null||v=='uygun'};
 const set=v=>{if(v==null)delete N[k];else N[k]=v;q[k]=v;draw();show();flush()};
 if(N[k]!=null&&N[k]!='uygun')w.value=N[k];ok.onclick=()=>set(N[k]=='uygun'?null:'uygun');no.onclick=()=>{const on=N[k]==null||N[k]=='uygun';set(on?w.value:null);on&&w.focus()};w.oninput=()=>set(w.value);draw();
 main.append($('article',{id:d.id},$('h2',{textContent:d.t}),$('ol',{},...d.steps.map(x=>$('li',{textContent:x}))),
  $('div',{className:'row'},$('div',{},$('h3',{textContent:d.old.length?'Eski':'Eski fotoğrafı yok'}),pics(d.old)),$('div',{className:'new'},$('h3',{textContent:'Yeni'}),pics(d.new))),$('div',{className:'do'},ok,no,w)))}
show();</script></body></html>'''


class Handler(BaseHTTPRequestHandler):
    def send(self, code, body=b'', kind='text/plain; charset=utf-8'):
        self.send_response(code)
        self.send_header('Content-Type', kind)
        self.send_header('Content-Length', str(len(body)))
        self.send_header('Cache-Control', 'no-store' if kind.startswith(('text', 'application')) else 'max-age=60')
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.headers.get('Host') not in HOSTS:
            return self.send(403)
        path = unquote(urlsplit(self.path).path)
        if path == '/':
            notes = json.dumps({k: v for k, v in read().items() if not k.startswith('yeni:')}, ensure_ascii=False).replace('</', '<\\/')
            return self.send(200, PAGE.read_text(encoding='utf-8').replace('/*NOTLAR*/null', notes, 1).encode(), 'text/html; charset=utf-8')
        if path == '/yeni':
            return self.send(200, review().encode(), 'text/html; charset=utf-8')
        if path == '/gorseller':
            return self.send(200, scenes().encode(), 'text/html; charset=utf-8')
        f = (NEW / path[6:] if path.startswith('/yeni/') else SCENES / path[11:] if path.startswith('/gorseller/') else ROOT / path.lstrip('/')).resolve()
        if any(f.is_relative_to(d) for d in (ROOT / 'assets', NEW, SCENES)) and f.suffix in TYPES and f.is_file():
            return self.send(200, f.read_bytes(), TYPES[f.suffix])
        self.send(404)

    def do_POST(self):
        # Başka bir site bu adrese yazamasın.
        if self.headers.get('Host') not in HOSTS or self.headers.get('Origin') not in {f'http://{h}' for h in HOSTS} or self.path != '/notlar':
            return self.send(403)
        try:
            changes = json.loads(self.rfile.read(int(self.headers['Content-Length'])))
            n = merge(dict(changes))
        except (ValueError, TypeError, OSError) as e:
            return self.send(500, str(e).encode())
        self.send(200, str(n).encode())

    def log_message(self, *a):
        pass


if __name__ == '__main__':
    server = ThreadingHTTPServer(('127.0.0.1', PORT), Handler)
    print(f'Katalog: http://localhost:{PORT}  |  {len(read())} not: {NOTES}', flush=True)
    if '--ac' in sys.argv:
        webbrowser.open(f'http://localhost:{PORT}')
    server.serve_forever()
