import re, json, os, sys, datetime
W = os.path.dirname(os.path.abspath(__file__))
OUT = W + "/project"
os.makedirs(OUT, exist_ok=True)
SAGE = "#0E8A7D"; INK = "#14201F"; SUB = "#55605F"; LINE = "#E2EAEA"

def frags(fn):
    s = open(fn).read()
    res = {}
    for m in re.finditer(r'<div class="mock" data-screen="(\d)" data-idx="(\d)" data-name="([^"]*)" data-h="(\d+)">', s):
        start = m.end(); depth = 1; i = start
        while depth:
            a = s.find("<div", i); b = s.find("</div>", i)
            if a != -1 and a < b: depth += 1; i = a + 4
            else: depth -= 1; i = b + 6
        res[(int(m[1]), int(m[2]))] = (m[3], int(m[4]), s[start:i - 6].strip())
    return res

A = frags(W + "/setA.html"); B = frags(W + "/setB.html")
assert len(A) == 21 and len(B) == 21, (len(A), len(B))

SCREENS = [(1, "Startseite", "Start.dc.html", "Großer Kamera-Einstieg mit den zwei Wegen Bestimmen und Zustand schätzen, wie beim Leitbild; dazu Karte oder Münze."),
           (2, "Kernablauf", "Ablauf.dc.html", "Vorderseite, Rückseite, Prüfung mit Scan-Strahl, und bei Unsicherheit die Frage: Welche Ausgabe ist es?"),
           (3, "Menüleiste", "Leiste.dc.html", "Schwebende Pille: Start · Sammlung · Kamera in der Mitte · Wert · Profil."),
           (4, "Sammlung", "Sammlung.dc.html", "Ordner und Serien mit Anzahl und Gesamtwert, wie die Sammlung des Leitbilds."),
           (5, "Ergebnis und Wert", "Ergebnis.dc.html", "Ergebnis mit Laien-Urteil, Seltenheit, Wert je Zustand als Spanne und Beleg; dazu der Wert-Bereich."),
           (6, "Profil", "Profil.dc.html", "Abo, Gratis-Bestimmungen, Sprache der Karten, Herkunft der Preise, Datenschutz."),
           (7, "Gesamtbild", "Gesamt.dc.html", "Die ganze Startseite in drei Stimmungen, alle in den festen Kartenwert-Farben.")]

HEAD = lambda title, lang="de": f'''<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<title>{title}</title>
<script src="./support.js"></script>
</head>
<body>
<x-dc>
<helmet>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Nunito:wght@400;600;700;800;900&amp;display=swap">
<style>
body{{margin:0;background:#FFFFFF}}
a{{color:{SAGE}}}a:hover{{color:#0A5F56}}
</style>
</helmet>
'''
def TAIL(w, h, script=None):
    body = script or "class Component extends DCLogic {\nrenderVals() { return {}; }\n}"
    return f'''
</x-dc>
<script type="text/x-dc" data-dc-script data-props='{{"$preview":{{"width":{w},"height":{h}}}}}'>
{body}
</script>
</body>
</html>
'''

def phone(frag, zoom=False):
    name, h, html = frag
    r = 20 if h < 300 else 34
    return (f'<div style="width: 272px; height: {h + 12}px; border-radius: {r}px; border: 6px solid #1B1F1C; overflow: hidden; box-sizing: border-box; flex-shrink: 0">{html}</div>')

def tag(setname):
    if setname == "A": return f'<div style="align-self: flex-start; padding: 3px 8px; border-radius: 4px; background: #DDF0EE; color: #0A5F56; font-size: 11px; font-weight: 700">Satz A · meine Entwürfe</div>'
    return f'<div style="align-self: flex-start; padding: 3px 8px; border-radius: 4px; background: #FBEFD3; color: #8A5A00; font-size: 11px; font-weight: 700">Satz B · zweites Modell</div>'

def cell(setname, idx, frag, badge=None):
    b = (f'<div style="flex-shrink: 0; padding: 3px 9px; border-radius: 4px; background: {SAGE if badge == 1 else "#FFFFFF"}; border: 1px solid {SAGE}; color: {"#FFFFFF" if badge == 1 else INK}; font-size: 12px; font-weight: 800; white-space: nowrap">Platz {badge}</div>'
         if badge else f'<div style="flex-shrink: 0; padding: 3px 9px; border-radius: 4px; border: 1px solid {LINE}; font-size: 12px; font-weight: 800">{setname}{idx}</div>')
    return (f'<div style="width: 272px; display: flex; flex-direction: column; gap: 8px">'
            f'<div style="display: flex; align-items: center; gap: 8px; min-height: 30px">{b}<div style="font-size: 14px; font-weight: 700; color: {INK}">{frag[0]}</div></div>'
            f'{tag(setname)}{phone(frag)}</div>')

# ---- Board je Bildschirm ----
boards = {}; order = ["Main.dc.html"]
y = 760; xcol = 0
for n, (sid, title, fn, sub) in enumerate(SCREENS):
    ph = max(A[(sid, 1)][1], B[(sid, 1)][1]) + 12
    h = 140 + 2 * (ph + 90) + 40
    w = 3 * 272 + 2 * 40 + 96
    rows = ""
    for S, D in (("A", A), ("B", B)):
        rows += f'<div style="display: flex; gap: 40px; align-items: flex-start">' + "".join(cell(S, i, D[(sid, i)]) for i in (1, 2, 3)) + "</div>"
    html = (HEAD(f"Kartenwert {sid}: {title}") +
            f'<div style="width: {w}px; height: {h}px; box-sizing: border-box; padding: 40px 48px; background: #FFFFFF; font-family: Nunito, system-ui, sans-serif; color: {INK}; display: flex; flex-direction: column; gap: 28px">'
            f'<div style="display: flex; flex-direction: column; gap: 6px"><h1 style="margin: 0; font-family: Nunito, system-ui, sans-serif; font-weight: 900; font-size: 34px">{sid} · {title}</h1>'
            f'<p style="margin: 0; font-size: 16px; color: {SUB}">{sub}</p></div>{rows}</div>' + TAIL(w, h))
    open(f"{OUT}/{fn}", "w").write(html)
    boards[fn] = {"x": (n % 2) * (w + 80), "y": y + (n // 2) * 0, "w": w, "h": h, "title": f"{sid} · {title}"}
    order.append(fn)
# Zeilen setzen: je zwei nebeneinander
ycur = 760
for k in range(0, len(SCREENS), 2):
    fns = [SCREENS[j][2] for j in range(k, min(k + 2, len(SCREENS)))]
    for f in fns: boards[f]["y"] = ycur
    ycur += max(boards[f]["h"] for f in fns) + 120

# ---- Auswahl ----
RANK = json.load(open(W + "/rank.json"))  # {"1": [["A",1,"Begründung"], ...], ...}
secs = ""; nav = ""
for sid, title, fn, sub in SCREENS:
    nav += f'<a href="#s{sid}" style="text-decoration: none; padding: 12px 16px; border-radius: 4px; border: 1px solid #C5D6D4; background: #FFFFFF; font-size: 16px; font-weight: 700; color: #0A5F56">{sid} · {title}</a>'
    cells = ""
    for p, (S, i, why) in enumerate(RANK[str(sid)], 1):
        D = A if S == "A" else B
        cells += (f'<div style="zoom: {{{{z}}}}"><div style="width: 272px; display: flex; flex-direction: column; gap: 8px">'
                  + cell(S, i, D[(sid, i)], p)[len('<div style="width: 272px; display: flex; flex-direction: column; gap: 8px">'):-6]
                  + f'<div style="font-size: 13px; line-height: 1.45; color: {INK}">{why}</div></div></div>')
    secs += (f'<section id="s{sid}" style="display: flex; flex-direction: column; gap: 14px; padding-top: 12px">'
             f'<h2 style="margin: 0; font-family: Nunito, system-ui, sans-serif; font-weight: 900; font-size: 28px">{sid} · {title}</h2>'
             f'<p style="margin: 0; font-size: 16px; color: {SUB}; line-height: 1.5">{sub}</p>'
             f'<div style="display: flex; flex-wrap: wrap; gap: 36px 28px; justify-content: center">{cells}</div>'
             f'<a href="#oben" style="align-self: center; font-size: 15px; font-weight: 700; padding: 12px 16px">Nach oben</a></section>')
fitjs = """class Component extends DCLogic {
fit() {
var w = (typeof window !== 'undefined' && window.innerWidth) ? window.innerWidth : 1280;
var z = w < 700 ? Math.min(1.3, Math.max(1, (w - 28) / 272)) : 1;
if (!this.state || this.state.z !== z) this.setState({ z: z });
}
componentDidMount() {
this.onResize = () => this.fit();
window.addEventListener('resize', this.onResize);
this.fit();
}
componentWillUnmount() {
window.removeEventListener('resize', this.onResize);
}
renderVals() {
return { z: (this.state && this.state.z) || 1 };
}
}"""
ah = 260 + 7 * 980
auswahl = (HEAD("Kartenwert: Auswahl aus beiden Sätzen") +
           f'<div id="oben" style="box-sizing: border-box; max-width: 1400px; margin: 0 auto; padding: 20px 12px 60px; background: #FFFFFF; font-family: Nunito, system-ui, sans-serif; color: {INK}; display: flex; flex-direction: column; gap: 28px">'
           f'<div style="display: flex; flex-direction: column; gap: 10px"><h1 style="margin: 0; font-family: Nunito, system-ui, sans-serif; font-weight: 900; font-size: 32px">Kartenwert: Auswahl aus beiden Entwurfs-Sätzen</h1>'
           f'<p style="margin: 0; font-size: 16px; color: {SUB}; line-height: 1.5">Zwei Sätze mit je 21 Entwürfen: Satz A von mir, Satz B unabhängig von einem zweiten Modell gezeichnet. Hier stehen je Bildschirm die vier besten in gemeinsamer Rangfolge, mit je einem Satz Begründung. Abläufe und Menü folgen der größten Foto-Bestimm-App für Münzen (Abgleich: größte Sammelkarten-App); Aussehen, Name und Texte sind eigen. Alle Zahlen sind Beispiele. Bitte je Bildschirm einen Entwurf wählen.</p>'
           f'<div style="display: flex; flex-wrap: wrap; gap: 8px">{nav}</div></div>{secs}</div>' + TAIL(1280, ah, fitjs))
open(f"{OUT}/Auswahl.dc.html", "w").write(auswahl)

# ---- Übersicht ----
links = "".join(f'<a href="{fn}" style="text-decoration: none; padding: 14px 16px; border-radius: 4px; border: 1px solid #C5D6D4; font-size: 16px; font-weight: 700; color: #0A5F56">{sid} · {t}</a>' for sid, t, fn, _ in SCREENS)
main = (HEAD("Kartenwert: Übersicht") +
        f'<div style="width: 1520px; height: 640px; box-sizing: border-box; padding: 56px 64px; background: #FFFFFF; font-family: Nunito, system-ui, sans-serif; color: {INK}; display: flex; flex-direction: column; gap: 22px">'
        f'<h1 style="margin: 0; font-family: Nunito, system-ui, sans-serif; font-weight: 900; font-size: 52px">Kartenwert · Entwürfe je Bildschirm</h1>'
        f'<p style="margin: 0; max-width: 1100px; font-size: 19px; line-height: 1.5; color: {SUB}">Vorbild für Abläufe und Menü ist die größte Foto-Bestimm-App für Münzen (rund 300.000 Bewertungen), Abgleich die größte Sammelkarten-App: Start mit Kamera und zwei Wegen, Vorderseite und Rückseite, Ergebnis mit Seltenheit und Wert je Zustand, Sammlung mit Gesamtwert. Aussehen, Name und Texte sind eigen; dazu unser eigener Nutzen: Laien-Urteil in einem Satz, Sprache der Karte, Beleg mit echten Verkäufen, Rat zum Verkaufen.</p>'
        f'<p style="margin: 0; font-size: 17px; font-weight: 700">Zur Wahl: <a href="Auswahl.dc.html">Auswahl mit Platz 1 bis 4</a>. Alle 42 Entwürfe:</p>'
        f'<div style="display: flex; flex-wrap: wrap; gap: 10px">{links}</div>'
        f'<p style="margin: 0; font-size: 14px; color: {SUB}">Farben: Petrol #0E8A7D, Blau #2D6BE0, Gold #E3A82B · runde, kräftige Schrift (Nunito) · Kapsel-Knöpfe · schwebende Menü-Pille mit Kamera. Alle Werte sind Schätzungen ohne Gewähr; Beispielkarten und Münzen sind erfunden.</p></div>'
        + TAIL(1520, 640))
open(f"{OUT}/Main.dc.html", "w").write(main)

boards["Main.dc.html"] = {"x": 0, "y": 0, "w": 1520, "h": 640, "title": "Übersicht", "is_interactive": True}
xr = max(b["x"] + b["w"] for b in boards.values()) + 120
boards["Auswahl.dc.html"] = {"x": xr, "y": 0, "w": 1280, "h": ah, "title": "Auswahl: Platz 1 bis 4", "expand": "fill", "is_interactive": True}
order.append("Auswahl.dc.html")
canvas = {"v": 3, "createdOnFiles": {"v": 1, "at": datetime.datetime.utcnow().strftime("%Y-%m-%dT%H:%M:%SZ")},
          "title": "Kartenwert – Entwürfe je Bildschirm", "launch": {"view": "focused", "file": "Auswahl.dc.html"},
          "pages": [], "boards": {k: boards[k] for k in order}, "order": order, "notes": {}, "designSystems": []}
json.dump(canvas, open(f"{OUT}/canvas.json", "w"), ensure_ascii=False, indent=1)
for f in os.listdir(OUT): print(f, os.path.getsize(f"{OUT}/{f}"))
