# Sammelseite der Entwürfe: python3 assemble.py [vorschau] → index.html (mit rang.json) oder vorschau.html (alle, ohne Rang)
import json, re, sys
A = open('satzA.html').read(); B = open('satzB.html').read()
def by(h):
    return {(m.group(1), m.group(2)): m.group(0) for m in re.finditer(r'<figure class="mock" data-screen="([a-z]+)" data-id="([AB]\d)">.*?</figure>', h, re.S)}
F = {**by(A), **by(B)}
styles = ''.join(re.findall(r'<style>.*?</style>', A, re.S) + re.findall(r'<style>.*?</style>', B, re.S))
names = {'start': 'Startseite (Prüfen)', 'ergebnis': 'Ergebnis', 'menue': 'Menüleiste und Kamera', 'verlauf': 'Verlauf', 'profil': 'Profil mit Sprache', 'gesamt': 'Gesamtbild'}
preview = len(sys.argv) > 1
R = {s: [[k, ''] for k in ('A1', 'A2', 'B1', 'B2')] for s in names} if preview else json.load(open('rang.json'))
sec = []
for s, lst in R.items():
    cards = []
    for i, (fid, why) in enumerate(lst):
        f = F[(s, fid)]
        if not preview:
            f = f.replace('<figcaption>', f'<figcaption><span class="rank r{i+1}">Platz {i+1}</span> ', 1).replace('</figcaption>', f'<span class="why">{why}</span></figcaption>', 1)
        cards.append(f)
    sec.append(f'<section id="{s}"><h2>{names[s]}</h2><div class="grid">{"".join(cards)}</div></section>')
nav = ' · '.join(f'<a href="#{s}">{names[s].split(" ")[0]}</a>' for s in R)
html = f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Zutatenklar Entwürfe</title><meta name="claude:search" content="Entwurfsseite der Zutaten-App Zutatenklar: je Bildschirm vier Handy-Entwürfe mit Platz 1 bis 4 und Begründung. Bildschirme Start mit Kamera, Ergebnis, Menüleiste, Verlauf, Profil mit Sprachauswahl und Gesamtbild. Mockups, Rangliste, Design-Vergleich."><meta name="claude:viewport-fit-sides" content="cover">
<style>
:root{{--bg:#f3f1ec;--fg:#1c2633;--mut:#5f6b78;--acc:#243B5A;--warn:#D99A2B}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--bg:#0f141a;--fg:#e8edf3;--mut:#9aa7b4;--acc:#9db8dc}}}}
:root[data-theme="dark"]{{--bg:#0f141a;--fg:#e8edf3;--mut:#9aa7b4;--acc:#9db8dc}}
body{{margin:0;background:var(--bg);color:var(--fg);font:15px/1.5 -apple-system,system-ui,sans-serif}}
header{{padding:24px max(5vw,16px,env(safe-area-inset-right,0px)) 8px max(5vw,16px,env(safe-area-inset-left,0px));max-width:1300px;margin:auto}} header h1{{margin:0 0 6px;font:600 26px Georgia,serif}} header p{{margin:4px 0;color:var(--mut);max-width:820px}}
nav{{position:sticky;top:0;background:var(--bg);padding:8px 16px;border-bottom:1px solid rgba(127,127,127,.2);z-index:5;overflow-x:auto;white-space:nowrap}} nav a{{color:var(--acc);text-decoration:none;font-weight:600}}
section{{max-width:1300px;margin:auto;padding:12px max(5vw,16px,env(safe-area-inset-right,0px)) 24px max(5vw,16px,env(safe-area-inset-left,0px))}} h2{{font-size:20px;margin:14px 0}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:22px}}
figure.mock{{margin:0;display:flex;flex-direction:column;align-items:center}}
figure.mock .phone{{width:300px;height:620px;border-radius:38px;overflow:hidden;background:#fff;position:relative;box-shadow:0 0 0 8px #1c2633,0 10px 30px rgba(0,0,0,.25);margin:8px 0 14px}}
figcaption{{width:300px;font-size:13px;color:var(--fg)}} figcaption .why{{display:block;color:var(--mut);margin-top:4px}}
.rank{{display:inline-block;border-radius:5px;padding:1px 7px;font-weight:700;font-size:12px;margin-right:4px;background:#dde3e9;color:#1c2633}} .rank.r1{{background:var(--warn)}}
footer{{max-width:1300px;margin:auto;padding:16px;color:var(--mut);font-size:13px}}
@media (max-width:360px){{figure.mock .phone{{transform:scale(.9);transform-origin:top center;margin-bottom:-48px}}}}
</style>{styles}</head><body>
<header><h1>Zutatenklar: Entwürfe je Bildschirm</h1>
<p>Zutaten-App (Zutatenliste fotografieren, Prüfung je Ernährungsweise). Leitbild Yuka nur für den Aufbau, eigenes Aussehen, keine Punktzahl. Je Bildschirm vier Entwürfe: A = Claude, B = unabhängiges zweites Modell. Platz 1 ist die Empfehlung; gebaut wird mit Platz 1, bis Sie anders wählen.</p>
<p>Ihre Wahl: auf der Projektseite unter Zutatenklar → Fragen („Entwürfe Zutatenklar“). Alle Produkte in den Bildern sind erfunden.</p></header>
<nav>{nav}</nav>{"".join(sec)}
<footer>Stand 14.12.2026 · Quelle: Apps/Zutatenklar/entwuerfe/ (Zweig claude/zutatenklar-leitbild) · Leitbild: Apps/Zutatenklar/LEITBILD.md</footer></body></html>'''
out = 'vorschau.html' if preview else 'index.html'
open(out, 'w').write(html)
print(out, len(html))
