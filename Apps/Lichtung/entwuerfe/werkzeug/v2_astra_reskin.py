# Astras Aufbauten (frage-design-lichtung-entwurf-1) im Projektstil (DESIGN_STANDARD): nur CSS-Variablen getauscht.
import json, os, sys, re
sys.path.insert(0, os.path.dirname(__file__))
from v2_claude import tab, BASE as CBASE
A = json.load(open(sys.argv[1]))
OUT = os.path.join(os.path.dirname(__file__), '..', 'v2', 'astra')
os.makedirs(OUT, exist_ok=True)
CSS = ('--bg:#F6F7F9;--card:#FFFFFF;--ink:#0B0B0F;--sub:#6B7280;--line:#D5D9DF;--hair:#ECEDF0;--ac:#1D7CF2;--onac:#FFFFFF;'
       '--ac2:#0B0B0F;--warn:#1D7CF2;--ok:#0B0B0F;--tint:#EAF3FE;--radius:16px;--rule:1px;'
       '--font:-apple-system,"SF Pro Text",Inter,sans-serif;--font-head:-apple-system,"SF Pro Text",Inter,sans-serif;--font-num:-apple-system,"SF Pro Text",Inter,sans-serif')
BASE = CBASE + ' .ph>div:first-child{zoom:.9} .ph{-webkit-font-smoothing:antialiased;font-feature-settings:"tnum" 1} .ph span[style*="border"]{border-radius:8px} .ph [style*="background:var(--ac)"]{border-radius:var(--radius)}'
slug = {'1': 'start', '2': 'abgelaufen', '3': 'serie', '4': 'durchgang', '5': 'bilanz', '6': 'videos', '7': 'ich'}
R = []
ON = {'1': 'saldo', '2': 'ablauf', '3': 'serie', '4': 'durch', '5': 'saldo', '6': 'saldo', '7': 'ich'}
for s in A['screens']:
    s['html'] = re.sub(r'<nav.*?</nav>', tab(ON[s['nr']]), s['html'], flags=re.S).replace('>Lichtung<', '>FotoSaldo<').replace('Zurück zur Lichtung', 'Zurück zum Saldo').replace('Lichtung Voll', 'FotoSaldo Plus').replace('Lichtung', 'FotoSaldo')
    f = os.path.join(OUT, f"{s['nr']}{s['v']}-{slug[s['nr']]}")
    open(f + '.html', 'w').write(f'<!doctype html><html><head><meta charset="utf-8"><style>:root{{{CSS}}}body{{margin:0}}{BASE}</style></head><body>{s["html"]}</body></html>')
    R.append(dict(file=f + '.jpg', css=CSS, base=BASE, html=s['html']))
json.dump(R, open(os.path.join(OUT, '..', 'renders_astra.json'), 'w'), ensure_ascii=False)
