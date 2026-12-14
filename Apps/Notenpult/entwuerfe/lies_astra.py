"""Liest Astras Antwort (docs/qualitaet/gegenlesen/frage-prio-design-instrument-entwurf-2.md auf cznay1) in v2 ein:
stile-astra.json (Grundstile), html/<nr>-a.html, html/<nr>-b.html, astra.json (Namen, Texte, Astra-Empfehlung).
Aufruf: python3 lies_astra.py <antwort.md>"""
import json, os, re, sys, urllib.parse
H = os.path.dirname(os.path.abspath(__file__)); V = os.path.join(H, 'v2')
t = open(sys.argv[1]).read()
blocks = [(m.start(), m.group(1), m.group(2)) for m in re.finditer(r"```(json|html)\s*\n(.*?)```", t, re.S)]
stile = []
for pos, art, body in blocks:
    if art == 'json':
        try:
            x = json.loads(body)
        except Exception:
            continue
        if isinstance(x, list) and x and 'vars' in x[0]:
            for s in x:
                fam = s.get('fonts') or s['vars'].get('--font', '').split(',')[0].strip("'\" ")
                fams = [f.strip().strip("'\"") for f in re.split(r'[,/+]| und ', fam) if f.strip()][:2]
                link = '<link href="https://fonts.googleapis.com/css2?' + '&'.join('family=' + urllib.parse.quote_plus(f) + ':wght@300..700' for f in fams) + '&display=swap" rel="stylesheet">'
                v = dict(s['vars']); v.setdefault('--onac', v.get('--on-ac', '#FFFFFF')); v.setdefault('--lw', v.get('--stroke', '1px'))
                v.setdefault('--shadow', 'none')
                stile.append({"name": s['name'], "von": "Astra", "inspiration": s.get('inspiration', ''), "text": s.get('text', s.get('inspiration', '')),
                              "form": s.get('form', ''), "fonts": link, "vars": v, "marke": ""})
astra = {}
for pos, art, body in blocks:
    if art != 'html': continue
    kopf = t[:pos].rstrip().split('\n')
    k = next((l for l in reversed(kopf[-6:]) if l.startswith('###')), None)
    m = re.match(r"###\s*(\d)\s*-\s*([ab])\s+(.*?)(?::\s*(.*))?$", k or '')
    if not m: print('ohne Kopf:', (k or '')[:80]); continue
    nr, ab, name, text = int(m.group(1)), m.group(2), m.group(3).strip(), (m.group(4) or '').strip()
    body = body.strip()
    if '<div' not in body: continue
    open(os.path.join(V, 'html', f'{nr}-{ab}.html'), 'w').write(body)
    astra.setdefault(nr, []).append({"v": ab, "name": name, "text": text})
json.dump(stile, open(os.path.join(V, 'stile-astra.json'), 'w'), ensure_ascii=False, indent=1)
json.dump({"bildschirme": [{"nr": n, "varianten": v} for n, v in sorted(astra.items())]}, open(os.path.join(V, 'astra.json'), 'w'), ensure_ascii=False, indent=1)
print('Stile', [s['name'] for s in stile], 'Varianten', sum(len(v) for v in astra.values()))
