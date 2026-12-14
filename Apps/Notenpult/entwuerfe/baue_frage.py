"""Baut koordination/projektseite/fragen/instrument-entwuerfe.json aus entwuerfe/v1 (+ Bewertungen, Astra).
Aufruf: python3 baue_frage.py <ziel.json>"""
import json, os, sys
H = os.path.dirname(os.path.abspath(__file__)); V = os.path.join(H, 'v1')
stile = json.load(open(os.path.join(V, 'stile.json')))
man = json.load(open(os.path.join(V, 'manifest.json')))
def lade(n):
    p = os.path.join(V, n); return json.load(open(p)) if os.path.exists(p) else None
zw, wahl = lade('bewertung-zweitpruefer.json'), lade('wahl.json') or {}
astra = lade('astra.json') or {"bildschirme": []}
bs = []
for b in man['bildschirme']:
    nr = b['nr']; vs = []
    for v in b['varianten']:
        x = dict(v); x['html'] = open(os.path.join(V, 'html', f"{nr}-{v['v']}.html")).read()
        x['bild_repo'] = f"Apps/Notenpult/entwuerfe/v1/bilder/{nr}-{v['v']}.jpg"
        p1 = str(wahl.get(str(nr), ''))
        x['marke'] = 'marktfuehrer' if v['v'] == 1 else ('empfehlung' if p1 == str(v['v']) else '')
        vs.append(x)
    for a in [a for a in astra['bildschirme'] if a['nr'] == nr]:
        for v in a['varianten']:
            x = dict(v); x['marke'] = 'empfehlung' if wahl.get(str(nr)) == v['v'] else ''; x['name'] = 'Entwurf Astra: ' + v['name']; vs.append(x)
    bs.append({"titel": b['titel'], "varianten": vs})
for s in stile:
    s['marke'] = 'empfehlung' if s['name'] == wahl.get('stil', 'Stichplatte') else ''
d = {"id": "instrument-entwuerfe", "projekt": "instrument", "art": "auswahl",
 "frage": "Notenpult: Grundstil und Variante je Bildschirm (Platz 1 ist vorab freigegeben und wird gebaut). Oben den Stil wählen – alle Bildschirme färben sich um.",
 "warum": "Fünf eigene Stilwelten aus der Welt der Noten (Stichplatte, Messingpendel, Probenplan, Konzertsaal, Stimmgabel). Je Bildschirm zeigt Variante 1, wie es der Marktführer Simply Piano macht (nur zum Vergleich, wird nie gebaut); die anderen sind eigene Entwürfe von Claude und Astra. Platz 1 aus der gemeinsamen Bewertung wird ohne Rückfrage gebaut; alle anderen bleiben austauschbar.",
 "stile": stile, "bildschirme": bs,
 "optionen": [{"text": "Platz 1 so bauen (vorab freigegeben)"}, {"text": "Später anderen Stil oder andere Variante"}],
 "empfehlung": 0, "prio": 3, "status": wahl.get('status', 'erledigt'),
 "quelle": "Apps/Notenpult/entwuerfe/v1 (Zweig claude/instrument-leitbild)", "zweig": "claude/instrument-leitbild",
 "erstellt": "2026-12-14T19:30:00Z",
 "bewertung_datei": "Apps/Notenpult/entwuerfe/bewertung.md (Zweig claude/instrument-leitbild)",
 "abstimmung_datei": "Apps/Notenpult/entwuerfe/abstimmung.md (Zweig claude/instrument-leitbild)"}
if zw: d['bewertung'] = zw['bildschirme']; d['abstand'] = {"ki_look": zw.get('ki_look'), "kopie": zw.get('kopie'), "markenzeichen": ["Takt-Streifen", "Tempo-Leiter"]}
if wahl.get('einigung'): d['einigung'] = wahl['einigung']
json.dump(d, open(sys.argv[1], 'w'), ensure_ascii=False, indent=1)
print('ok', sum(len(b['varianten']) for b in bs), 'Varianten', os.path.getsize(sys.argv[1]) // 1024, 'KB')
