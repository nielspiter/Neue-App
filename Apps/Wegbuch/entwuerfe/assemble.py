import json,re,sys
A=open('satzA.html').read(); B=open('satzB.html').read()
def figs(h):
    return {m.group(2):m.group(0) for m in re.finditer(r'<figure class="mock" data-screen="([a-z]+)" data-id="([AB]\d+)">.*?</figure>',h,re.S)} , {}
def by(h):
    d={}
    for m in re.finditer(r'<figure class="mock" data-screen="([a-z]+)" data-id="([AB]\d)">.*?</figure>',h,re.S):
        d[(m.group(1),m.group(2))]=m.group(0)
    return d
F={**by(A),**by(B)}
styles=''.join(re.findall(r'<style>.*?</style>',A,re.S)+re.findall(r'<style>.*?</style>',B,re.S))
R=json.load(open('rang.json'))
names={'eingang':'Startseite: Eingang','einordnen':'Kernablauf: Fahrt einordnen','menue':'Menüleiste und Plus','fahrten':'Liste: Fahrten (Buch)','bericht':'Ergebnis: Bericht','mehr':'Profil: Mehr','gesamt':'Gesamtbild'}
sec=[]
for s,lst in R.items():
    cards=[]
    for i,(fid,why) in enumerate(lst):
        f=F[(s,fid)]
        f=f.replace('<figcaption>',f'<figcaption><span class="rank r{i+1}">Platz {i+1}</span> ',1).replace('</figcaption>',f'<span class="why">{why}</span></figcaption>',1)
        cards.append(f)
    sec.append(f'<section id="{s}"><h2>{names[s]}</h2><div class="grid">{"".join(cards)}</div></section>')
nav=' · '.join(f'<a href="#{s}">{names[s].split(":")[0]}</a>' for s in R)
html=f'''<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Wegbuch Entwürfe</title>
<style>
:root{{--bg:#f4f6f8;--fg:#1d252c;--mut:#5b6773;--card:#fff;--acc:#33414E;--warn:#F4B400}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--bg:#0e1317;--fg:#e7edf2;--mut:#9aa6b1;--card:#182027;--acc:#9FB3C4}}}}
:root[data-theme="dark"]{{--bg:#0e1317;--fg:#e7edf2;--mut:#9aa6b1;--card:#182027;--acc:#9FB3C4}}
body{{margin:0;background:var(--bg);color:var(--fg);font:15px/1.5 -apple-system,system-ui,sans-serif}}
header{{padding:24px 16px 8px;max-width:1300px;margin:auto}} header h1{{margin:0 0 6px;font-size:26px}} header p{{margin:4px 0;color:var(--mut);max-width:820px}}
nav{{position:sticky;top:0;background:var(--bg);padding:8px 16px;border-bottom:1px solid rgba(127,127,127,.2);z-index:5;overflow-x:auto;white-space:nowrap}} nav a{{color:var(--acc);text-decoration:none;font-weight:600}}
section{{max-width:1300px;margin:auto;padding:12px 16px 24px}} h2{{font-size:20px;margin:14px 0}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(300px,1fr));gap:22px}}
figure.mock{{margin:0;display:flex;flex-direction:column;align-items:center}}
figure.mock .phone{{width:300px;height:620px;border-radius:38px;overflow:hidden;background:#fff;position:relative;box-shadow:0 0 0 8px #1d252c,0 10px 30px rgba(0,0,0,.25);margin:8px 0 14px}}
figcaption{{width:300px;font-size:13px;color:var(--fg)}} figcaption .why{{display:block;color:var(--mut);margin-top:4px}}
.rank{{display:inline-block;border-radius:5px;padding:1px 7px;font-weight:700;font-size:12px;margin-right:4px;background:#dde3e9;color:#1d252c}} .rank.r1{{background:var(--warn)}}
footer{{max-width:1300px;margin:auto;padding:16px;color:var(--mut);font-size:13px}}
</style>{styles}</head><body>
<header><h1>Wegbuch: Entwürfe je Bildschirm</h1>
<p>Fahrtenbuch-App, Leitbild Driversnote (nur der Ablauf, eigenes Aussehen). Je Bildschirm vier Entwürfe: A = Claude, B = unabhängiges zweites Modell. Platz 1 ist die Empfehlung; gebaut wird mit Platz 1, bis Sie anders wählen.</p>
<p>Ihre Wahl: auf der Projektseite unter Fahrtenbuch → Fragen („Entwürfe Wegbuch“). Alle Daten in den Bildern sind Beispiele.</p></header>
<nav>{nav}</nav>{"".join(sec)}
<footer>Stand 14.12.2026 · Quelle: Apps/Wegbuch/entwuerfe/ (Zweig claude/fahrtenbuch-leitbild) · Leitbild: Apps/Wegbuch/LEITBILD.md</footer></body></html>'''
open('/home/user/Neue-App/Apps/Wegbuch/entwuerfe/index.html','w').write(html)
print(len(html))
