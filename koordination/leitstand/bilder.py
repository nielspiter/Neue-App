#!/usr/bin/env python3
"""Leitstand bauen: holt je App den neuesten Fotosatz aus allen Zweigen und legt die fertige Seite in einen Zielordner.
Aufruf im Klon von nielspiter/Neue-App (vorher: git fetch origin '+refs/heads/claude/*:refs/remotes/origin/claude/*'):
  python3 koordination/leitstand/bilder.py /tmp/leitstand            nur Apps mit neuen Fotos
  python3 koordination/leitstand/bilder.py /tmp/leitstand --alles    alle Apps (erstes Mal in einem Zugang)
Braucht Pillow. Zeigt am Ende, welche Dateien hochzuladen sind."""
import base64, io, json, os, re, shutil, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
HIER = os.path.dirname(os.path.abspath(__file__)); ZIEL = sys.argv[1]; ALLES = '--alles' in sys.argv
os.makedirs(ZIEL + '/bilder', exist_ok=True)
RAUS = re.compile(r'^k\d|gross|groesst|(^|-)(en|fr|pl|nl|es|it|pt|tr)(-|$)|franzoes|polnisch|englisch|niederl|spanisch|italien|portug|tuerk|tastatur|gerollt|klein')
KEIN_TITEL = re.compile('dunkel|begr|willkomm|bezahl|leer|sprache|zustimm|fragebogen|aufkl')
def git(*a): return subprocess.run(['git', '-C', HIER, *a], capture_output=True).stdout
def nr(s): return [t.zfill(6) if t.isdigit() else t for t in re.split(r'(\d+)', s)]
def webp(im, q):
    o = io.BytesIO(); im.save(o, 'WEBP', quality=q, method=4); return base64.b64encode(o.getvalue()).decode()
ANS = json.load(open(HIER + '/ansichten.json'))
def app(a):
    n, o = str(a['n']), a['ordner']
    c = git('log', '--remotes=origin/claude', '-1', '--format=%H', '--diff-filter=AM', '--', f':(top,icase)docs/screenshots/{o}-*').decode().strip()
    if not c or (not ALLES and n in ANS and ANS[n][4] == c[:9]): return None
    f = []
    for l in git('ls-tree', '-r', '--full-tree', c, '--', 'docs/screenshots').decode().splitlines():
        m = re.match(r'\S+ blob (\S+)\t(.*)', l)
        if m and m[2].split('/')[-1].lower().startswith(o.lower() + '-'):
            f.append((m[2].split('/')[-1][len(o) + 1:].rsplit('.', 1)[0], m[1]))
    b, roh = [], []
    for t, sha in sorted(f, key=lambda x: nr(x[0].lower())):
        if RAUS.search(t.lower()): continue
        try: im = Image.open(io.BytesIO(git('cat-file', 'blob', sha))).convert('RGB')
        except Exception: continue
        im.thumbnail((360, 1100)); s = re.sub(r'^\d+[a-z]?\d*-', '', t).replace('-', ' ')
        b.append([s[:1].upper() + s[1:], im.width, im.height, webp(im, 62)]); roh.append((im, sha))
    if not b: return None
    gut = [i for i, x in enumerate(b) if not KEIN_TITEL.search(x[0].lower())] or [0]
    i = next((i for w in ('ergebnis', 'heute', 'start', 'plan', 'fluege') for i in gut if w in b[i][0].lower()), gut[0])
    # Echtes Alter: wann dieses Bild zum ersten Mal hochgeladen wurde (Sammel-Übernahmen täuschen sonst ein neues Datum vor)
    d = git('log', '--remotes=origin/claude', '--reverse', '--format=%cs', '--find-object=' + roh[i][1], '--', ':(top)docs/screenshots').decode().split()
    d = d[0] if d else git('log', '-1', '--format=%cs', c).decode().strip()
    # Nie neuere Fotos durch ältere ersetzen (im flachen Klon liefert git log sonst alte Stände)
    if n in ANS and d < ANS[n][0]: print('übersprungen (älter):', a['name'], d, '<', ANS[n][0]); return None
    im = roh[i][0].crop((0, 0, roh[i][0].width, min(roh[i][0].height, int(roh[i][0].width * 2.17)))); im.thumbnail((200, 440))
    json.dump(dict(d=d, b=b), open(f'{ZIEL}/bilder/{n}.json', 'w'), ensure_ascii=False)
    return n, a['name'], [d, len(b), i, webp(im, 60), c[:9]]
apps = [x for x in json.load(open(HIER + '/daten.json')) if x['k'] == 'app']
with ThreadPoolExecutor(8) as ex: neu = [x for x in ex.map(app, apps) if x]
for n, name, w in neu: ANS[n] = w; print('neu:', name, w[1], 'Bilder,', w[0])
json.dump(ANS, open(HIER + '/ansichten.json', 'w'))
for q, z in (('vorlage.html', 'index.html'), ('daten.json', 'daten.json'), ('ansichten.json', 'ansichten.json'), ('vorteile.json', 'vorteile.json'), ('vergleich.json', 'vergleich.json')): shutil.copy(f'{HIER}/{q}', f'{ZIEL}/{z}')
if not os.path.exists(ZIEL + '/weitere.json'): print('FEHLT: weitere.json (Inhalt aus Drive „05 Weitere Softwareprojekte“, siehe README)')
print('Hochladen:', *sorted(os.path.relpath(os.path.join(p, f), ZIEL) for p, _, fs in os.walk(ZIEL) for f in fs))
