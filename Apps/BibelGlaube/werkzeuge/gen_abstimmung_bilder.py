"""Erzeugt die Vergleichsbilder für die Design-Abstimmung (SOLL.md 17:00–18:15).
Je Bildschirm ein Bild mit allen 5 Varianten im Laudes-Stil, gemischte Reihenfolge, Buchstaben A–E (blind, ohne Markierung
der Empfehlung); M = Marktführer wird offen benannt (für den Abstand). Dazu ein Graustufen-Bild Platz 1 gegen Marktführer.
Aufruf: python3 werkzeuge/gen_abstimmung_bilder.py <ausgabeordner>  (braucht node + playwright)."""
import json, os, sys, random, subprocess, pathlib
HIER = pathlib.Path(__file__).resolve().parent.parent
d = json.load(open(HIER / 'entwuerfe/frage-entwuerfe.json'))
aus = pathlib.Path(sys.argv[1]); aus.mkdir(parents=True, exist_ok=True)
st = d['stile'][0]
fonts = HIER / 'Resources/Fonts'
ff = (f"@font-face{{font-family:'Literata';src:url('file://{fonts}/Literata-Variable.ttf');font-weight:100 900}}"
      f"@font-face{{font-family:'Familjen Grotesk';src:url('file://{fonts}/FamiljenGrotesk-Variable.ttf');font-weight:100 900}}")
vars_ = ';'.join(f'{k}:{v}' for k, v in st['vars'].items())
schluessel = {}
def seite(teile, grau=False):
    zellen = ''.join(f'<div style="display:flex;flex-direction:column;gap:10px;align-items:center">'
                     f'<div style="font:700 34px sans-serif;color:#000">{l}</div>'
                     f'<div style="outline:2px solid #888">{h}</div></div>' for l, h in teile)
    return (f'<!doctype html><html><head><meta charset="utf-8"><style>{ff}:root{{{vars_}}}body{{margin:0;background:#fff;'
            f'{"filter:grayscale(1);" if grau else ""}}}</style></head><body><div style="display:flex;gap:24px;padding:20px">{zellen}</div></body></html>')
rnd = random.Random(20261214)
jobs = []
for i, b in enumerate(d['bildschirme'], 1):
    m = [v for v in b['varianten'] if v.get('marke') == 'marktfuehrer'][0]
    eigene = [v for v in b['varianten'] if v.get('marke') != 'marktfuehrer']
    rnd.shuffle(eigene)
    teile = [('M (Marktführer)', m['html'])] + [(chr(65 + k), v['html']) for k, v in enumerate(eigene)]
    schluessel[b['titel']] = {chr(65 + k): v['name'] + (' [Empfehlung Konto 1]' if v.get('marke') == 'empfehlung' else '') for k, v in enumerate(eigene)}
    f = aus / f'bibel-{i}.html'; f.write_text(seite(teile)); jobs.append((f, 5))
    if i == 1:
        pass
# Graustufen: Platz 1 (Empfehlung) neben Marktführer, alle Bildschirme in zwei Bildern
paare = []
for b in d['bildschirme']:
    m = [v for v in b['varianten'] if v.get('marke') == 'marktfuehrer'][0]['html']
    e = [v for v in b['varianten'] if v.get('marke') == 'empfehlung'][0]['html']
    paare.append((m, e))
for n, grp in enumerate([paare[:4], paare[4:]], 1):
    teile = []
    for k, (m, e) in enumerate(grp):
        teile += [(f'X{k + 1}', m), (f'Y{k + 1}', e)] if (k % 2 == 0) else [(f'X{k + 1}', e), (f'Y{k + 1}', m)]
    f = aus / f'bibel-grau-{n}.html'; f.write_text(seite(teile, grau=True)); jobs.append((f, len(teile)))
json.dump(schluessel, open(aus / 'schluessel.json', 'w'), ensure_ascii=False, indent=1)
js = """const {chromium}=require('playwright');(async()=>{const b=await chromium.launch();
for(const [f,n] of JSON.parse(process.argv[1])){const p=await b.newPage({viewport:{width:20+n*414,height:950},deviceScaleFactor:1});
await p.goto('file://'+f);await p.waitForTimeout(600);await p.screenshot({path:f.replace('.html','.png'),fullPage:true});await p.close();}
await b.close();})();"""
subprocess.run(['node', '-e', js, json.dumps([[str(f), n] for f, n in jobs])], check=True)
for f, _ in jobs:
    png = str(f).replace('.html', '.png')
    subprocess.run(['python3', '-c', f"from PIL import Image;Image.open('{png}').convert('RGB').save('{png[:-4]}.jpg',quality=80)"], check=True)
    os.remove(png); os.remove(f)
print('fertig', aus)
