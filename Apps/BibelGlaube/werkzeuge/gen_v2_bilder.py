"""Entwürfe v2 nach Projektstandard Design (koordination/DESIGN_STANDARD.md): alle eigenen Varianten (ohne Marktführer) und Astras
Varianten (docs/qualitaet/gegenlesen/frage-design-bibel-entwurf-1.md, cznay1) mit denselben Stil-Werten (Weiß, Inter als SF-Pro-Ersatz,
Radius 16, Indigo), je Bildschirm ein Bild, Reihenfolge gemischt, Buchstaben A–F. Schlüssel in schluessel-v2.json.
Aufruf: python3 werkzeuge/gen_v2_bilder.py <astra-md> <ausgabeordner>"""
import json, re, sys, random, subprocess, pathlib, os
HIER = pathlib.Path(__file__).resolve().parent.parent
d = json.load(open(HIER / 'entwuerfe/frage-entwuerfe.json'))
astra_md = open(sys.argv[1]).read()
aus = pathlib.Path(sys.argv[2]).resolve(); aus.mkdir(parents=True, exist_ok=True)
V = {'--bg': '#FFFFFF', '--fg': '#111318', '--mute': '#5B6170', '--ac': '#2D3A9E', '--ac2': '#E2A23B', '--card': '#F6F7F9',
     '--line': '#ECEDF0', '--radius': '16px', '--font': "'Inter', -apple-system, sans-serif",
     '--font-head': "'Inter', -apple-system, sans-serif", '--onac': '#FFFFFF', '--lw': '1px'}
vars_ = ';'.join(f'{k}:{v}' for k, v in V.items())
fonts = HIER / 'Resources/Fonts'
over = ("*{text-transform:none!important;letter-spacing:normal!important}"
        f"@font-face{{font-family:'Literata';src:url('file://{fonts}/Literata-Variable.ttf');font-weight:100 900}}")
# Astra: je Bildschirm die HTML-Blöcke, Variablen auf den Standard umschreiben
astra = {}
for m in re.finditer(r'### Bildschirm (\d) Variante ([XY]): ([^\n]+)\n(.*?)```html\n(.*?)```', astra_md, re.S):
    n, x, name, _, html = m.groups()
    html = re.sub(r'--(bg|fg|mute|ac2|ac|card|line|radius|font-head|font|onac|lw):[^;]+;', lambda mm: f'--{mm.group(1)}:{V["--"+mm.group(1)]};', html)
    astra.setdefault(int(n), []).append((f'Astra {x}: {name.strip()}', html))
rnd = random.Random(20261215)
schluessel, jobs = {}, []
for i, b in enumerate(d['bildschirme'], 1):
    teile = [(v['name'] + (' [Platz 1 Abstimmung]' if v.get('marke') == 'empfehlung' else ''), v['html'])
             for v in b['varianten'] if v.get('marke') != 'marktfuehrer'] + astra.get(i, [])
    rnd.shuffle(teile)
    schluessel[b['titel']] = {chr(65 + k): n for k, (n, _) in enumerate(teile)}
    zellen = ''.join(f'<div style="display:flex;flex-direction:column;gap:10px;align-items:center"><div style="font:700 34px Inter,sans-serif;color:#000">{chr(65+k)}</div>'
                     f'<div style="outline:2px solid #bbb;width:390px;height:844px;overflow:hidden;position:relative">{h}</div></div>' for k, (_, h) in enumerate(teile))
    f = aus / f'bibel-v2-{i}.html'
    f.write_text(f'<!doctype html><html><head><meta charset="utf-8"><style>:root{{{vars_}}}{over}body{{margin:0;background:#fff}}</style></head>'
                 f'<body><div style="display:flex;gap:24px;padding:20px">{zellen}</div></body></html>')
    jobs.append((str(f), len(teile)))
json.dump(schluessel, open(aus / 'schluessel-v2.json', 'w'), ensure_ascii=False, indent=1)
js = """const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();
for(const [f,n] of JSON.parse(process.argv[1])){const p=await b.newPage({viewport:{width:20+n*414,height:950},deviceScaleFactor:1});
await p.goto('file://'+f);await p.waitForTimeout(600);await p.screenshot({path:f.replace('.html','.png'),fullPage:true});await p.close();}
await b.close();})();"""
subprocess.run(['node', '-e', js, json.dumps(jobs)], check=True)
for f, _ in jobs:
    png = f.replace('.html', '.png')
    subprocess.run(['python3', '-c', f"from PIL import Image;Image.open('{png}').convert('RGB').save('{png[:-4]}.jpg',quality=80)"], check=True)
    os.remove(png); os.remove(f)
print('fertig', {k: len(v) for k, v in astra.items()})
