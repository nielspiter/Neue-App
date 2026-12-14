# python3 gen_v2.py  -> auswahl-v2.html   (danach: node render-v2.js)
import json, os
from gen_v2_basis import STILE, EMPF_STIL, CSS
from gen_v2_a import S1, S2, S3, S4
from gen_v2_b import S5, S6, S7

W = os.path.dirname(os.path.abspath(__file__))
SCREENS = [("Fristen (Start)", S1), ("Prüfen", S2), ("Verfahren", S3), ("Fall", S4), ("Akten", S5), ("Bezahlseite (ohne Menü)", S6), ("Ich", S7)]
PUNKTE = "Aufbau-Punkte: 1 Startelement oben · 2 Listen-/Kartenform · 3 Betragsangabe · 4 Hauptknopf/Handlung · 5 Menü · 6 Diagramm/Markenzeichen"

def stilkarte(i, s):
    return f'''<div class="stil{' on' if i == EMPF_STIL else ''}" data-stil="{i}" onclick="setStil({i})">
<div class="sw"><i style="background:{s['ac']}"></i><i style="background:{s['tint']}"></i><i style="background:#F6F7F9"></i></div>
<b>{i+1} · {s['name']}</b>{' <span class="pill">Empfehlung</span>' if i == EMPF_STIL else ''}
<p>Akzent {s['ac']} ({s['fam']}) · Tönung {s['tint']}<br>Grund {s['bgname']}<br>Schrift {s['font']} · Radius {s['r']} · Schatten {s['sh']}</p></div>'''

teile = []
for n, (titel, varianten) in enumerate(SCREENS, 1):
    karten = []
    for v, (name, diff, anders, html, empf) in enumerate(varianten, 1):
        pill = ' <span class="pill">Empfehlung</span>' if empf else (' <span class="pill mfp">Vergleich</span>' if v == 1 else '')
        und = f'<div class="anders">Anders als der Marktführer in Punkt {anders}</div>' if v > 1 else ''
        karten.append(f'<div class="var"><div id="p{n}-{v}" style="width:390px">{html}</div><h3>V{v} · {name}{pill}</h3><p>{diff}</p>{und}</div>')
    teile.append(f'<h2>{n} · {titel}</h2><div class="pts">{PUNKTE}</div><div class="grid">{"".join(karten)}</div>')

js_stile = json.dumps([s["css"] for s in STILE])
page = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Restitu Design v2</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&family=Manrope:wght@300;400;500;600;700;800&family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
<style>{CSS}</style></head><body><main id="th" style="{STILE[EMPF_STIL]['css']}"><div class="wrap">
<h1>Restitu · Design v2 nach Projektstandard</h1>
<p class="lead">Markenidee: „Restitu gibt Verbrauchern die Kontrolle darüber zurück, was ihnen zusteht – ruhig, präzise und nachvollziehbar, mit der Bildwelt eines Belegs,
der seinen Weg zurück zum Besitzer findet.“ Grundlage: koordination/DESIGN_STANDARD.md (weiß/kühles Grau, eine Akzentfarbe, feine Karten, Systemschrift).
Markenzeichen in allen Grundstilen: <b>Fristfaden</b> (geschickt → Frist 1 → Frist 2 → Schlichtung, mit „heute“) und <b>Rückhol-Bogen</b> (Anspruch geht hinaus und kommt im Bogen zurück:
voll = zurückgeholt, gepunktet = offen, rot = abgelehnt). Grün/Gelb/Rot nur als Status. Grundstil anklicken: alle Bildschirme färben um (V1 bleibt als Nachzeichnung unverändert).</p>
<div class="stile">{"".join(stilkarte(i, s) for i, s in enumerate(STILE))}</div>
<div class="empf"><b>Empfehlung: Grundstil 1 „Rückweg“ (Schwarz/Monochrom, Tönung #ECEEF2).</b> Passt am genauesten zu „Kontrolle zurück, ruhig, präzise“: Schwarz auf kühlem Weiß wirkt wie ein
sauber geführtes Konto, nicht wie Werbung; weil die Marke keine bunte Farbe beansprucht, bleiben Grün (zurückgeholt), Gelb (Frist naht) und Rot (abgelehnt) als Status eindeutig –
bei Geld und Fristen wichtiger als jede Markenfarbe. Das Eigene tragen Fristfaden und Rückhol-Bogen, nicht die Farbe. Am nächsten am Cal-AI-Bezug des Inhabers, und keine
andere App führt Schwarz/Monochrom als Hauptakzent (Stilregister v2/Standard: Limette, Violett, Koralle, Minze/Petrol-Mint, Himbeere, Kobalt, Lagune, Himmelblau, Petrol-Türkis, Signalrot belegt).
Zweite Wahl: 2 „Rücklicht“ (Orange), falls mehr Wiedererkennung im App-Store gewünscht ist.</div>
{"".join(teile)}
</div></main>
<script>
const STILE={js_stile};
function setStil(i){{document.getElementById('th').style.cssText=STILE[i];document.querySelectorAll('.stil').forEach(e=>e.classList.toggle('on',+e.dataset.stil===i));}}
</script></body></html>'''
open(os.path.join(W, "auswahl-v2.html"), "w").write(page)
print("ok", sum(len(v) for _, v in SCREENS), "Varianten")
