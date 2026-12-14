# Entwurfsseite: je Bildschirm Platz 1–4 aus Satz A (eigenes Modell) und Satz B (zweites Modell) -> seite.html
import re, json, os
W = os.path.dirname(os.path.abspath(__file__))
def frags(fn):
    s = open(fn).read(); res = {}
    for m in re.finditer(r'<div class="mock" data-screen="(\d)" data-idx="(\d)" data-name="([^"]*)" data-h="(\d+)"([^>]*)>', s):
        st = m.end(); d = 1; i = st
        while d:
            a = s.find("<div", i); b = s.find("</div>", i)
            if a != -1 and a < b: d += 1; i = a + 4
            else: d -= 1; i = b + 6
        w = re.search(r'width:(\d+)px', m[5] or "")
        inner = s[st:i - 6]
        if w is None: w = re.search(r'width:(\d+)px', inner[:400])
        res[(int(m[1]), int(m[2]))] = (m[3], int(m[4]), inner, int(w[1]) if w else 390)
    return res
S = {"A": frags(W + "/setA.html"), "B": frags(W + "/setB.html")}
rank = json.load(open(W + "/rank.json"))
NAMES = {1: ("Startseite", "Wie beim Leitbild: große Karte zum Bestimmen, Werkzeugkasten, Wissen."),
         2: ("Kernablauf", "Kamera mit Ecken-Rahmen, dann die Auswertung mit Scan-Strahl."),
         3: ("Menüleiste", "Start · Fragen · runder Kamera-Knopf · Sammlung · Profil."),
         4: ("Sammlung", "Vitrine mit Gesamtspanne, Filter, Sortieren, Suche."),
         5: ("Ergebnis", "Reihenfolge des Leitbilds mit unseren ehrlichen Spannen und dem Nachbau-Hinweis."),
         6: ("Fragen", "Neuer Reiter: alle Fragen zu den eigenen Stücken an einem Ort."),
         7: ("Profil", "Abo, Sprache (8 Sprachen), Sicherung, Datenschutz.")}
sec = []
for n in range(1, 8):
    cards = []
    for p, (setn, idx, why) in enumerate(rank[str(n)], 1):
        name, h, html, w = S[setn][(n, idx)]
        cards.append(f'<figure class="c{" p1" if p == 1 else ""}" id="s{n}-{p}"><div class="badge">Platz {p}</div>'
                     f'<div class="shot" style="width:calc({w}px*var(--z));height:calc({h}px*var(--z))"><div class="mock" style="width:{w}px;height:{h}px">{html}</div></div>'
                     f'<figcaption><b>{name}</b> <span class="src">Satz {setn}{idx}</span><br>{why}</figcaption></figure>')
    t, d = NAMES[n]
    sec.append(f'<section class="band" id="b{n}"><h2>{n}. {t}</h2><p class="lead">{d}</p><div class="row">{"".join(cards)}</div></section>')
page = f'''<title>Fundwert Entwürfe</title>
<meta name="claude:search" content="Entwurfsseite der iPhone-App Fundwert zum Bestimmen von Antiquitäten. Je Bildschirm vier Entwürfe in Ochsenblut und Messing mit Rangliste Platz 1 bis 4 und Begründung. Ähnlich einer Design-Auswahl oder Moodboard.">
<meta name="claude:viewport-fit-sides" content="cover">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@800;900&family=Source+Serif+4:wght@400;600;700&display=swap">
<style>
/* VOICE work: Auswahl für den Inhaber
   IDEA Auktionskatalog: je Los ein Bild, Nummer, kurze Beschreibung
   PICTURE die Entwürfe selbst, groß, Platz 1 hervorgehoben
   COLOUR warmes Papier, Tinte, Ochsenblut, Messing
   TYPE Playfair Display + Source Serif 4
   LAYOUT je Bildschirm eine waagrechte Reihe der vier Plätze; Telefon: wischen */
:root{{color-scheme:light dark;--bg:light-dark(#F6F1EA,#1d1615);--ink:light-dark(#241A1A,#F2EAE2);--sub:light-dark(#6B5E5A,#bfb1aa);--ox:light-dark(#7A2836,#d97586);--br:light-dark(#8A6420,#d4a54d);--line:light-dark(#E7DDD0,#3a2e2b);--z:.62}}
:root[data-theme=light]{{color-scheme:light}}:root[data-theme=dark]{{color-scheme:dark}}
*{{box-sizing:border-box;min-width:0}}
body{{background:var(--bg);color:var(--ink);font:16px/1.55 "Source Serif 4",Georgia,serif;overflow-x:clip;margin:0}}
.band{{padding-block:24px;padding-left:max(5vw,16px,env(safe-area-inset-left,0px));padding-right:max(5vw,16px,env(safe-area-inset-right,0px));border-bottom:1px solid var(--line)}}
header.band{{padding-block:36px 20px}}
h1{{font:900 clamp(32px,5vw,48px)/1.05 "Playfair Display",Georgia,serif;letter-spacing:-.02em;margin:0 0 10px}}
h2{{font:900 28px/1.1 "Playfair Display",Georgia,serif;margin:0 0 4px}}
.lead{{color:var(--sub);margin:0 0 14px;max-width:70ch}}
.row{{display:flex;gap:22px;overflow-x:auto;scroll-snap-type:x mandatory;padding-bottom:12px}}
.c{{margin:0;flex:none;scroll-snap-align:start;max-width:calc(800px*var(--z))}}
.shot{{position:relative;overflow:hidden;border-radius:18px;outline:1px solid var(--line)}}
.p1 .shot{{outline:3px solid var(--ox)}}
.mock{{transform:scale(var(--z));transform-origin:0 0;position:absolute;left:0;top:0;color-scheme:light}}
.badge{{font:700 14px/1 system-ui,sans-serif;display:inline-block;padding:6px 10px;border-radius:999px;margin-bottom:8px;background:var(--line)}}
.p1 .badge{{background:var(--ox);color:#fff}}
figcaption{{font-size:14px;margin-top:8px;max-width:calc(390px*var(--z) + 40px)}}
.src{{color:var(--br);font-weight:600}}
.note{{max-width:70ch}}
@media(max-width:600px){{:root{{--z:.5}}}}
</style>
<header class="band"><h1>Fundwert: Entwürfe nach dem Leitbild</h1>
<p class="note">Leitbild ist AntiqSnap, die meistbewertete Foto-App für Antiquitäten. Je Bildschirm vier Entwürfe: Satz A vom eigenen Modell, Satz B von einem zweiten Modell, eigene Farben und Formen, keine fremden Bilder. Platz 1 ist rot umrandet; damit wird gebaut, bis Sie anders wählen. Alle Stücke und Zahlen sind erfundene Beispiele.</p></header>
{"".join(sec)}
<footer class="band"><p class="lead">Stand 14.12.2026 · Quelle: Apps/Fundwert/entwuerfe (Zweig claude/fundwert-leitbild)</p></footer>
'''
open(W + "/seite.html", "w").write(page)
print("ok", len(page))
