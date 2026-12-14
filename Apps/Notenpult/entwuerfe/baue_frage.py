"""Baut koordination/projektseite/fragen/instrument-entwuerfe-v2.json aus entwuerfe/v2 (Claude + Astra, Abstimmung).
Aufruf: python3 baue_frage.py <ziel.json>
Quellen: v2/stile.json (+ stile-astra.json), v2/teil-<nr>.json (Claude-Varianten 2–4), Marktführer-Text aus alt/v1/manifest.json,
v2/astra.json (Astra-Varianten, html in v2/html/<nr>-a|b.html), v2/wahl.json (Platz 1), v2/bewertung.json (Punkte)."""
import json, os, sys
H = os.path.dirname(os.path.abspath(__file__)); V = os.path.join(H, 'v2')
def lade(n, d=None):
    p = os.path.join(V, n); return json.load(open(p)) if os.path.exists(p) else d
stile = lade('stile.json') + lade('stile-astra.json', [])
alt = {b['nr']: b for b in json.load(open(os.path.join(H, 'alt', 'v1', 'manifest.json')))['bildschirme']}
wahl, astra, bew = lade('wahl.json', {}), lade('astra.json', {"bildschirme": []}), lade('bewertung.json')
TITEL = {1: 'Pult (Startseite)', 2: 'Notenblatt-Auswertung', 3: 'Üben', 4: 'Stücke mit Menüleiste', 5: 'Tagebuch', 6: 'Fortschritt bis zum Auftritt', 7: 'Profil'}
def html(n): return open(os.path.join(V, 'html', n + '.html')).read()
bs = []
for nr in range(1, 8):
    p1 = str(wahl.get(str(nr), ''))
    m = alt[nr]['varianten'][0]
    vs = [{"v": "1", "name": m['name'], "text": m['text'], "marke": "marktfuehrer", "html": html(f'{nr}-1'), "bild_repo": f"Apps/Notenpult/entwuerfe/v2/bilder/{nr}-1.jpg"}]
    for v in lade(f'teil-{nr}.json', {"varianten": []})['varianten']:
        k = str(v['v'])
        vs.append({"v": k, "name": 'Claude: ' + v['name'], "text": v['text'], "abstand": v.get('abstand'), "marke": 'empfehlung' if p1 == k else '',
                   "html": html(f'{nr}-{k}'), "bild_repo": f"Apps/Notenpult/entwuerfe/v2/bilder/{nr}-{k}.jpg"})
    for a in [a for a in astra['bildschirme'] if a['nr'] == nr]:
        for v in a['varianten']:
            k = str(v['v'])
            vs.append({"v": k, "name": 'Astra: ' + v['name'], "text": v.get('text', ''), "marke": 'empfehlung' if p1 == k else '',
                       "html": html(f'{nr}-{k}'), "bild_repo": f"Apps/Notenpult/entwuerfe/v2/bilder/{nr}-{k}.jpg"})
    bs.append({"titel": TITEL[nr], "varianten": vs})
for s in stile:
    s['marke'] = 'empfehlung' if s['name'] == wahl.get('stil', 'Volta') else ''
d = {"id": "instrument-entwuerfe-v2", "projekt": "instrument", "art": "auswahl",
 "frage": "NotaVolta: neue leichte Grundstile und Varianten je Bildschirm (Platz 1 ist vorab freigegeben und wird gebaut). Oben den Stil wählen – alle Bildschirme färben sich um.",
 "warum": "Neu nach Ihrer Vorgabe „leicht und modern wie Cal AI, kein Beige“: drei Grundstile von Claude (Volta, Kammerton, Pianissimo) und drei von Astra. Je Bildschirm zeigt Variante 1, wie es der Marktführer Simply Piano macht (nur zum Vergleich, wird nie gebaut); die anderen sind eigene Entwürfe von Claude und Astra. Platz 1 aus der gemeinsamen Bewertung wird ohne Rückfrage gebaut; alle anderen bleiben austauschbar. Die alten, schweren Entwürfe liegen in entwuerfe/alt/.",
 "stile": stile, "bildschirme": bs,
 "optionen": [{"text": "Platz 1 so bauen (vorab freigegeben)"}, {"text": "Später anderen Stil oder andere Variante"}],
 "empfehlung": 0, "prio": 3, "status": wahl.get('status', 'offen'),
 "quelle": "Apps/Notenpult/entwuerfe/v2 (Zweig claude/instrument-leitbild)", "zweig": "claude/instrument-leitbild",
 "erstellt": "2026-12-14T23:00:00Z", "ersetzt": "instrument-entwuerfe",
 "abstimmung_datei": "Apps/Notenpult/entwuerfe/abstimmung.md (Zweig claude/instrument-leitbild)"}
if bew: d['bewertung'] = bew.get('bildschirme'); d['abstand'] = bew.get('abstand')
if wahl.get('einigung'): d['einigung'] = wahl['einigung']
json.dump(d, open(sys.argv[1], 'w'), ensure_ascii=False, indent=1)
print('ok', sum(len(b['varianten']) for b in bs), 'Varianten', len(stile), 'Stile', os.path.getsize(sys.argv[1]) // 1024, 'KB')
