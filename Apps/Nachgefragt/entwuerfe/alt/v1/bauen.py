# Baut stile.json und bildschirme.json für Nachgefragt (Entwurfssatz v1). Aufruf: python3 bauen.py
# Jedes html nutzt Farben, Schriften und Ecken nur über die CSS-Variablen aus stile.json.
# Das CSS jeder Variante ist auf ihre eigene Wurzelklasse begrenzt (".v-F2 ..."), damit auswahl.html
# alle 25 Bildschirme auf einer Seite zeigen und per Stilwahl gemeinsam umfärben kann.
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))

# ------------------------------------------------------------------ Grundstile
def fonts(q):
    return '<link href="https://fonts.googleapis.com/css2?%s&display=swap" rel="stylesheet">' % q

STILE = [
    {
        "name": "Rätselheft",
        "inspiration": "Kreuzworträtsel im Wochenend-Rätselheft: schwarzes Kästchenraster, blaue Frage-Felder, gelb markiertes Lösungswort",
        "text": "Rätselhefte liegen bei vielen Menschen ab 60 auf dem Küchentisch – sie stehen für „etwas herausfinden“, genau wie eine Frage an die App. "
                "Übernommen sind die harten schwarzen 3-px-Linien, die quadratischen Ecken und das gelbe Lösungsfeld; bewusst eigen sind das kräftige "
                "Rätselblau als Handlungsfarbe, die Slab-Titelschrift Arvo und die für schlechtes Sehen gebaute Grundschrift Inclusive Sans. "
                "Sehr hoher Kontrast (Schwarz auf Weiß, 19 px Grundschrift). Gegenprobe: siehe bewertung.md.",
        "vars": {"--bg": "#FFFFFF", "--fg": "#111111", "--mute": "#454545", "--ac": "#1F44D6", "--ac2": "#FFD23F", "--on-ac": "#FFFFFF", "--on-ac2": "#111111",
                 "--card": "#EEF1F8", "--line": "#111111", "--warn": "#C4122F", "--wait": "#A15C00", "--ok": "#18733A",
                 "--radius": "0px", "--font": "'Inclusive Sans',Verdana,sans-serif", "--font-head": "'Arvo',Rockwell,Georgia,serif"},
        "fonts": fonts("family=Arvo:wght@400;700&family=Inclusive+Sans:ital@0;1"),
        "formensprache": "0 px Ecken, 3 px schwarze Linien statt Schatten, gelbe Lösungsfelder als Hervorhebung, Zettel mit Lochrand, gedrehter Rechteck-Stempel",
        "hauptelement_start": "Riesiges blaues Sprechfeld mit Wort „Sprechen“, darunter Betrugs-Check-Leiste mit Stempel und der letzte Zettel mit Lochrand",
        "diagrammart": "Ampel-Stempel (Vorsicht/Unklar/Wohl harmlos) als dreiteilige Stempelleiste, Schritt-Nummern in Kästchen",
        "marke": "empfehlung",
    },
    {
        "name": "Videotext",
        "inspiration": "Videotext-Tafeln im Fernsehen (Seite 100): schwarzer Grund, gelbe und türkise Blockschrift, Farbbalken",
        "text": "Videotext kennt jeder, der vor 1990 ferngesehen hat – nachts ruhig, sehr kontrastreich und schnell zu überblicken. "
                "Übernommen sind schwarzer Grund, Gelb/Türkis und die Pixel-Titelschrift VT323 (nur groß, für Titel); eigen sind die sehr gut "
                "lesbare Grundschrift Ubuntu Sans und dünne weiße Rahmen statt Farbflächen. Für abends und für blendempfindliche Augen.",
        "vars": {"--bg": "#000000", "--fg": "#FFFFFF", "--mute": "#C8C8C8", "--ac": "#FFE600", "--ac2": "#19E3FF", "--on-ac": "#000000", "--on-ac2": "#000000",
                 "--card": "#141414", "--line": "#FFFFFF", "--warn": "#FF4A4A", "--wait": "#FF9F1A", "--ok": "#38E06A",
                 "--radius": "0px", "--font": "'Ubuntu Sans',Ubuntu,Verdana,sans-serif", "--font-head": "'VT323','Courier New',monospace"},
        "fonts": fonts("family=Ubuntu+Sans:wght@400;700&family=VT323"),
        "formensprache": "Schwarzer Grund, Pixelschrift nur für Titel, 2–3 px weiße Rahmen, Farbbalken als Trenner, keine Rundungen",
        "hauptelement_start": "wie Rätselheft (Bildschirme passen sich an)",
        "diagrammart": "wie Rätselheft",
        "marke": "",
    },
    {
        "name": "Fernsehzeitung",
        "inspiration": "Wöchentliche Programmzeitschrift: rote Balken, schmale fette Überschriften, Uhrzeiten in Spalten",
        "text": "Die Programmzeitschrift ist für viele Ältere das vertrauteste „Menü“ überhaupt. Übernommen sind das Signalrot als Balken, die "
                "schmale, laute Titelschrift Oswald und die Zeitspalten; eigen sind weiße Flächen mit schwarzen Linien und die ruhige Grundschrift "
                "Wix Madefor Text. Kräftig, aber nicht grell.",
        "vars": {"--bg": "#FFFFFF", "--fg": "#141414", "--mute": "#4D4D4D", "--ac": "#E3051B", "--ac2": "#141414", "--on-ac": "#FFFFFF", "--on-ac2": "#FFFFFF",
                 "--card": "#F4F1F1", "--line": "#141414", "--warn": "#E3051B", "--wait": "#B05E00", "--ok": "#1E7B3C",
                 "--radius": "2px", "--font": "'Wix Madefor Text',Verdana,sans-serif", "--font-head": "'Oswald','Arial Narrow',sans-serif"},
        "fonts": fonts("family=Oswald:wght@500;700&family=Wix+Madefor+Text:wght@400;600;800"),
        "formensprache": "Rote Balken über Abschnitten, schmale Versal-Titel, 2 px Ecken, Uhrzeit-Spalten, Linien statt Karten",
        "hauptelement_start": "wie Rätselheft",
        "diagrammart": "wie Rätselheft",
        "marke": "",
    },
    {
        "name": "Luftpostbrief",
        "inspiration": "Luftpost-Umschlag mit rot-blauem Schrägstreifen-Rand und dünnem blauem Briefpapier",
        "text": "Eine Antwort „schicken“ – an die Tochter oder den Sohn – ist ein Kern der App; der Luftpostbrief steht für Post an die Familie. "
                "Übernommen sind Rot und Marineblau und das hellblaue Papier; eigen sind die Schriften Cabin/Cabin Condensed, 6 px Ecken und "
                "der Streifenrand nur als schmale Kante. Freundlich, ruhig, nicht altmodisch.",
        "vars": {"--bg": "#E9F0FA", "--fg": "#0E1B3D", "--mute": "#3E4A66", "--ac": "#C8102E", "--ac2": "#1C3F94", "--on-ac": "#FFFFFF", "--on-ac2": "#FFFFFF",
                 "--card": "#FFFFFF", "--line": "#1C3F94", "--warn": "#C8102E", "--wait": "#9A5B00", "--ok": "#1B6E3A",
                 "--radius": "6px", "--font": "'Cabin',Verdana,sans-serif", "--font-head": "'Cabin Condensed','Arial Narrow',sans-serif"},
        "fonts": fonts("family=Cabin:wght@400;700&family=Cabin+Condensed:wght@600;700"),
        "formensprache": "Hellblaues Papier, weiße Blätter mit 2 px Marinelinie, 6 px Ecken, rot-blauer Streifen nur als Kante",
        "hauptelement_start": "wie Rätselheft",
        "diagrammart": "wie Rätselheft",
        "marke": "",
    },
    {
        "name": "Wählscheibe",
        "inspiration": "Orangefarbenes Wählscheiben-Telefon der 70er Jahre: runde Formen, große Fingerlöcher, Pfirsich-Ton",
        "text": "Das Telefon war das erste Gerät, mit dem man „jemanden fragt“. Übernommen sind das Telefon-Orange, die runden, großen Druckflächen "
                "und die weiche Rundschrift Fredoka; eigen sind das dunkle Indigo für Text, Nunito als Grundschrift und flache Flächen ohne Schatten. "
                "Verspielt-rund, für Menschen, die Ecken streng finden.",
        "vars": {"--bg": "#FDEBDD", "--fg": "#231B2E", "--mute": "#5A4E5E", "--ac": "#E8590C", "--ac2": "#3D348B", "--on-ac": "#FFFFFF", "--on-ac2": "#FFFFFF",
                 "--card": "#FFF8F2", "--line": "#231B2E", "--warn": "#C21F1F", "--wait": "#9C5A00", "--ok": "#1D6B3B",
                 "--radius": "22px", "--font": "'Nunito',Verdana,sans-serif", "--font-head": "'Fredoka','Arial Rounded MT Bold',sans-serif"},
        "fonts": fonts("family=Fredoka:wght@500;600;700&family=Nunito:wght@400;700;800"),
        "formensprache": "22 px Rundungen, große flache Druckflächen, 2 px dunkle Kontur, keine Schatten",
        "hauptelement_start": "wie Rätselheft",
        "diagrammart": "wie Rätselheft",
        "marke": "",
    },
]

# ------------------------------------------------------------------ gemeinsame Bausteine
BASE = ("&{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font:19px/1.35 var(--font);text-align:left}"
        "& *{box-sizing:border-box;margin:0;padding:0;list-style:none;font-style:normal}"
        "& .h{font-family:var(--font-head)}& .m{color:var(--mute)}"
        "& .sb{height:46px;padding:14px 28px 0;display:flex;justify-content:space-between;font-weight:700;font-size:16px}"
        "& .sb i{width:27px;height:13px;border:2px solid var(--fg);border-radius:4px;margin-top:3px;box-shadow:inset 17px 0 var(--fg)}"
        "& .btn{display:flex;align-items:center;justify-content:center;gap:10px;min-height:62px;padding:0 12px;border:3px solid var(--line);"
        "border-radius:var(--radius);font-weight:700;font-size:20px;background:var(--bg);color:var(--fg);text-align:center;line-height:1.15}"
        "& .pri{background:var(--ac);color:var(--on-ac);border-color:var(--ac)}"
        "& .hd{display:flex;justify-content:space-between;align-items:center;padding:4px 20px 0;height:54px}"
        "& .hd b{font-size:22px}& .hd span{font-size:19px;font-weight:700;border:3px solid var(--line);border-radius:var(--radius);padding:6px 12px}"
        "& .st{display:inline-block;border:4px solid var(--warn);outline:2px solid var(--warn);outline-offset:3px;color:var(--warn);padding:2px 12px;"
        "font:700 30px/1.1 var(--font-head);letter-spacing:.06em;text-transform:uppercase;transform:rotate(-8deg);background:var(--bg)}")
MENU_CSS = ("& .mn{position:absolute;left:0;right:0;bottom:0;height:90px;display:flex;border-top:3px solid var(--line);background:var(--bg);padding:0 6px 24px}"
            "& .mn b{flex:1;display:flex;align-items:center;justify-content:center;text-align:center;font-size:19px;line-height:1.1;font-weight:700;color:var(--mute);white-space:nowrap}"
            "& .mn .on{color:var(--fg);box-shadow:inset 0 7px 0 var(--ac)}")
# Marktführer-Nachzeichnung: dünne Linien, kleine Schrift, Symbole ohne Wort
CG_CSS = ("&{font-size:16px}"
          "& .tp{display:flex;align-items:center;justify-content:space-between;padding:4px 18px;height:52px}"
          "& .tp b{font-size:18px;font-weight:600}& .tp b small{color:var(--mute);font-size:15px}"
          "& .hb i{display:block;width:22px;height:2px;background:var(--fg);margin:6px 0}& .hb i+i{width:14px}"
          "& .in{position:absolute;left:12px;right:12px;bottom:30px;height:56px;border:1px solid var(--mute);border-radius:calc(var(--radius) + 28px);"
          "display:flex;align-items:center;padding:0 8px 0 16px;gap:14px;background:var(--card)}"
          "& .in .pl{font-size:30px;font-weight:300;line-height:1}& .in .ph{flex:1;color:var(--mute);font-size:17px}"
          "& .vo{width:40px;height:40px;border-radius:50%;background:var(--fg);display:flex;align-items:center;justify-content:center;gap:3px}"
          "& .vo i{width:3px;background:var(--bg);border-radius:2px}"
          "& .ic{display:flex;gap:20px;color:var(--mute);margin:12px 0 0}"
          "& .ub{margin:8px 16px 0 auto;max-width:270px;background:var(--card);border-radius:calc(var(--radius) + 20px);padding:11px 16px;width:max-content}"
          "& .an{padding:18px 20px 0;line-height:1.5}& .an p{margin-bottom:10px}& .an li{margin:0 0 6px 18px;list-style:disc}")

SB = "<div class=sb><b>9:41</b><i></i></div>"
MIC = ('<svg width="%d" height="%d" viewBox="0 0 20 26" fill="none" stroke="currentColor" stroke-width="2.6"><rect x="6" y="1.5" width="8" height="14" rx="4" fill="currentColor" stroke="none"/>'
       '<path d="M2.5 11.5a7.5 7.5 0 0 0 15 0M10 19.5V24M5.5 24.5h9"/></svg>')
CAM = ('<svg width="30" height="24" viewBox="0 0 30 24" fill="none" stroke="currentColor" stroke-width="2.6"><path d="M2 7h7l2.5-4h7L21 7h7v15H2z"/><circle cx="15" cy="14" r="4.5"/></svg>')
VOICE = "<span class=vo><i style=height:10px></i><i style=height:18px></i><i style=height:13px></i><i style=height:8px></i></span>"
CGIN = "<div class=in><span class=pl>+</span><span class=ph>Frag irgendwas</span>" + MIC % (16, 21) + VOICE + "</div>"
# kleine Symbolreihe unter Antworten (Kopieren, Vorlesen, Daumen, Neu, Teilen) – nur Linien, ohne Wort
ICROW = ('<div class=ic><svg width="150" height="20" viewBox="0 0 150 20" fill="none" stroke="currentColor" stroke-width="1.8">'
         '<rect x="1" y="4" width="11" height="13" rx="2"/><rect x="5" y="1" width="11" height="13" rx="2"/>'
         '<path d="M30 7h4l5-4v14l-5-4h-4zM42 6a5 5 0 0 1 0 8"/>'
         '<path d="M58 18V9l4-7c2 0 2 2 2 3v3h5l-2 10z"/><path d="M84 2v9l4 7c2 0 2-2 2-3v-3h5l-2-10z"/>'
         '<path d="M121 10a7 7 0 1 1-2-5M121 2v4h-4"/><path d="M140 12V2M136 6l4-4 4 4M134 11v7h12v-7"/></svg></div>')


def menu(on):
    return "<nav class=mn>" + "".join("<b%s>%s</b>" % (" class=on" if n == on else "", n) for n in ["Fragen", "Prüfen", "Meine Zettel"]) + "</nav>"


def page(cls, css, body, mn=None, cg=False):
    c = BASE + (CG_CSS if cg else "") + (MENU_CSS if mn else "") + css
    c = c.replace("&", ".v-" + cls)
    return '<div class="nq v-%s"><style>%s</style>%s%s%s</div>' % (cls, c, SB, body, menu(mn) if mn else "")


def ab(s):  # "aaaag-" -> dict a..f; a = anders, g = gleich
    return {k: ("anders" if v == "a" else "gleich") for k, v in zip("abcdef", s)}


def V(cls, name, text, marke, abst, html):
    return {"id": cls, "name": name, "marke": marke, "text": text, "html": html, "abstand": ab(abst)}


Q = "Wie stelle ich mein Handy lauter?"
STEPS = ["Drücken Sie an der linken Seite die <u>obere</u> der zwei Tasten.",
         "Drücken Sie mehrmals, bis der Balken oben voll ist.",
         "Immer noch leise? Schauen Sie, ob der kleine Schalter darüber auf „Ton aus“ steht."]
SMS_FROM = "+44 7700 912345"
SMS = "Ihr Paket konnte nicht zugestellt werden. Bitte bestätigen Sie Ihre Adresse: <u>paket-zustellung-de.info/k8z</u>"
WHY = ["Die Nummer ist fremd und kommt aus dem Ausland (+44).",
       "Der Link gehört zu keinem echten Paketdienst.",
       "Sie sollen schnell handeln und Daten eingeben."]

screens = []

# ================================================================== FRAGEN (Start)
F = []
F.append(V("F1", "So macht es der Marktführer (ChatGPT): leerer Chat mit Eingabezeile",
           "Nachzeichnung: kein Menü unten, Seitenleisten-Knopf oben links, Frage in der Mitte, Vorschläge, Eingabezeile mit +, Mikrofon und rundem Sprachknopf.",
           "marktfuehrer", "gggggg", page("F1", "& .q{position:absolute;top:350px;left:0;right:0;text-align:center;font-size:27px;font-weight:600}"
            "& .ch{position:absolute;bottom:104px;left:14px;width:520px;display:flex;flex-wrap:wrap;gap:8px}"
            "& .ch span{border:1px solid var(--mute);border-radius:calc(var(--radius) + 20px);padding:8px 14px;font-size:15px;color:var(--mute)}",
            "<div class=tp><span class=hb><i></i><i></i></span><b>Assistent <small>›</small></b>"
            '<svg width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M10 3H3v16h16v-7M8 14l1-4 9-9 3 3-9 9z"/></svg></div>'
            "<p class=q>Wobei kann ich helfen?</p>"
            "<div class=ch><span>Bild erstellen</span><span>Zusammenfassen</span><span>Etwas erklären</span><span>Plan erstellen</span><span>Ratschlag</span></div>"
            + CGIN, cg=True)))

F.append(V("F2", "Sprechfeld, Betrugs-Check-Leiste und letzter Zettel",
           "Statt leerem Chat ein riesiges Sprechfeld mit Wort, darunter „Foto zeigen“ und „Schreiben“, die gelbe Betrugs-Check-Leiste mit „Prüfen ›“ und der letzte Zettel mit Lochrand; Menü unten mit drei Wörtern.",
           "empfehlung", "aaaaaa", page("F2",
            "& h1{font:700 33px/1.12 var(--font-head);padding:6px 20px 14px}"
            "& .sp{margin:0 20px;height:156px;background:var(--ac);color:var(--on-ac);display:flex;align-items:center;gap:18px;padding:0 20px;border-radius:var(--radius)}"
            "& .sp em{width:86px;height:110px;background:var(--ac2);color:var(--on-ac2);display:flex;align-items:center;justify-content:center;flex:none;border-radius:var(--radius)}"
            "& .sp b{display:block;font:700 40px/1 var(--font-head)}& .sp span{display:block;font-size:18px;margin-top:8px}"
            "& .row{display:flex;gap:12px;margin:12px 20px 0}& .row .btn{flex:1;white-space:nowrap;font-size:19px}& .row svg{width:24px}"
            "& .bc{margin:14px 20px 0;border:3px solid var(--line);background:var(--ac2);color:var(--on-ac2);display:flex;align-items:center;padding:10px 14px;gap:8px;border-radius:var(--radius)}"
            "& .bc b{font:700 23px var(--font-head);display:block}& .bc span{font-size:17px;line-height:1.25;display:block}& .bc em{flex:none;background:var(--fg);color:var(--bg);font-weight:700;font-size:19px;padding:12px 14px;border-radius:var(--radius)}"
            "& .zt{margin:16px 20px 0;border:3px solid var(--line);border-top:9px dotted var(--line);padding:9px 14px 11px;border-radius:var(--radius);background:var(--card)}"
            "& .zt small{font-size:16px;color:var(--mute);display:block}& .zt b{font:700 24px var(--font-head);display:block;margin:2px 0}& .zt span{font-size:17px}"
            "& .fr{margin:10px 20px 0;font-size:16px;color:var(--mute)}",
            "<div class=hd><b class=h>Nachgefragt</b><span>Profil</span></div>"
            "<h1>Was möchten Sie wissen?</h1>"
            "<div class=sp><em>" + MIC % (44, 58) + "</em><div><b>Sprechen</b><span>Einmal tippen und Ihre Frage einfach sagen</span></div></div>"
            "<div class=row><span class=btn>" + CAM + "Foto zeigen</span><span class=btn>Schreiben</span></div>"
            "<div class=bc><div><b>Betrugs-Check</b><span>Komische SMS oder Mail? Zeigen Sie mir ein Bildschirmfoto.</span></div><em>Prüfen ›</em></div>"
            "<div class=zt><small>Ihr letzter Zettel · heute 10:12</small><b>Handy lauter stellen</b><span>3 Schritte · obere Taste drücken</span></div>"
            "<p class=fr>Heute noch 2 von 3 Gratis-Fragen</p>", mn="Fragen")))

F.append(V("F3", "Zettel oben, Sprechleiste unten am Daumen",
           "Der letzte Zettel steht groß oben wie ein Notizblock, der Betrugs-Check als gelbes Band, Sprechen und Foto als breite Leiste unten, wo der Daumen ist.",
           "", "aaaaag", page("F3",
            "& .nb{margin:6px 20px 0;border:3px solid var(--line);border-radius:var(--radius);background:var(--card)}"
            "& .nb .k{border-bottom:3px solid var(--line);padding:8px 14px;font-size:16px;font-weight:700;display:flex;justify-content:space-between}"
            "& .nb h2{font:700 30px/1.1 var(--font-head);padding:12px 14px 6px}& .nb p{padding:0 14px 8px;font-size:19px}"
            "& .nb .a{display:flex;border-top:3px solid var(--line)}& .nb .a b{flex:1;padding:12px;text-align:center;font-size:18px}& .nb .a b+b{border-left:3px solid var(--line)}"
            "& .bd{margin:16px 0 0;background:var(--ac2);color:var(--on-ac2);padding:14px 20px;border-top:3px solid var(--line);border-bottom:3px solid var(--line)}"
            "& .bd b{font:700 24px var(--font-head)}& .bd span{display:block;font-size:17px}"
            "& .bt{position:absolute;left:20px;right:20px;bottom:106px;display:flex;gap:12px}"
            "& .bt .pri{flex:2.2;min-height:112px;font:700 30px var(--font-head)}& .bt .btn:last-child{flex:1;flex-direction:column;gap:4px;font-size:18px}"
            "& .tx{position:absolute;left:20px;right:20px;bottom:232px}",
            "<div class=hd><b class=h>Nachgefragt</b><span>Profil</span></div>"
            "<div class=nb><div class=k><span>Letzter Zettel</span><span class=m>heute 10:12</span></div>"
            "<h2>Handy lauter stellen</h2><p>1 · Drücken Sie an der linken Seite die obere Taste.</p><p class=m>2 · Mehrmals drücken, bis …</p>"
            "<div class=a><b>Vorlesen</b><b>Ganz zeigen</b></div></div>"
            "<div class=bd><b>Betrugs-Check:</b> <span>SMS oder Mail komisch? Bildschirmfoto zeigen und ich prüfe es.</span></div>"
            "<span class='btn tx'>Frage schreiben</span>"
            "<div class=bt><span class='btn pri'>" + MIC % (30, 40) + "Sprechen</span><span class=btn>" + CAM + "Foto</span></div>", mn="Fragen")))

F.append(V("F4", "Zwei Türen: Fragen oder Prüfen",
           "Der Bildschirm ist in zwei große Hälften geteilt – oben eine Frage stellen, unten eine Nachricht prüfen; die Zettel stehen als eine Zeile ganz oben, Menü unten mit drei Wörtern.",
           "", "aaaaaa", page("F4",
            "& .zl{margin:4px 20px 0;border-bottom:3px solid var(--line);padding:10px 0;font-size:19px;display:flex;justify-content:space-between}"
            "& .t1{padding:14px 20px 0}& .t1 h2,& .t2 h2{font:700 34px/1.1 var(--font-head)}"
            "& .t1 .pri{min-height:104px;margin-top:16px;font:700 30px var(--font-head);justify-content:flex-start;padding-left:22px;gap:16px}"
            "& .t1 .r{display:flex;gap:12px;margin-top:12px}& .t1 .r .btn{flex:1}"
            "& .t2{position:absolute;left:0;right:0;bottom:90px;top:446px;background:var(--fg);color:var(--bg);padding:20px}"
            "& .t2 p{font-size:19px;margin:8px 0 18px}& .t2 .btn{background:var(--ac2);color:var(--on-ac2);border-color:var(--ac2)}"
            "& .t2 small{display:block;font-size:16px;margin-top:12px}",
            "<div class=hd><b class=h>Nachgefragt</b><span>Profil</span></div>"
            "<div class=zl><b>Meine Zettel (14)</b><span class=m>zuletzt: Handy lauter ›</span></div>"
            "<div class=t1><h2>Eine Frage stellen</h2><span class='btn pri'>" + MIC % (34, 44) + "Sprechen</span>"
            "<div class=r><span class=btn>Foto zeigen</span><span class=btn>Schreiben</span></div></div>"
            "<div class=t2><h2>Ist das echt?</h2><p>SMS, Mail oder Anruf komisch vorgekommen? Ich prüfe es mit Ihnen.</p>"
            "<span class=btn>Bildschirmfoto zeigen</span><small>Heute noch 2 von 3 Gratis-Fragen</small></div>", mn="Fragen")))

F.append(V("F5", "Nummernliste wie eine Telefonansage",
           "Alles als nummerierte, große Zeilen untereinander („1 Frage sprechen … 5 Meine Zettel“), der letzte Zettel als Streifen oben; keine Symbole, Menü unten.",
           "", "aaaaaa", page("F5",
            "& h1{font:700 30px/1.15 var(--font-head);padding:8px 20px 12px}"
            "& .zs{margin:0 20px 12px;background:var(--ac2);color:var(--on-ac2);border:3px solid var(--line);padding:10px 14px;font-size:18px;border-radius:var(--radius)}"
            "& .li div{display:flex;align-items:center;gap:16px;border-top:3px solid var(--line);padding:0 20px;height:84px}"
            "& .li div:last-child{border-bottom:3px solid var(--line)}"
            "& .li i{font:700 48px/1 var(--font-head);width:40px;color:var(--ac)}& .li b{font-size:23px;flex:1;line-height:1.15}"
            "& .li small{display:block;font-size:16px;font-weight:400;color:var(--mute)}& .li .x{background:var(--ac);color:var(--on-ac)}& .li .x i{color:var(--on-ac)}& .li .x small{color:var(--on-ac)}"
            "& .fr{padding:14px 20px;font-size:16px;color:var(--mute)}",
            "<div class=hd><b class=h>Nachgefragt</b><span>Profil</span></div>"
            "<h1>Was möchten Sie tun?</h1>"
            "<div class=zs>Zuletzt: <b>Handy lauter stellen</b> · 10:12</div>"
            "<div class=li><div class=x><i>1</i><b>Frage sprechen<small>Tippen und einfach sagen</small></b></div>"
            "<div><i>2</i><b>Foto zeigen<small>Gerät, Schild, Packung</small></b></div>"
            "<div><i>3</i><b>Frage schreiben</b></div>"
            "<div><i>4</i><b>Nachricht prüfen<small>Betrugs-Check für SMS und Mail</small></b></div>"
            "<div><i>5</i><b>Meine Zettel<small>14 Antworten auf diesem iPhone</small></b></div></div>"
            "<p class=fr>Heute noch 2 von 3 Gratis-Fragen</p>", mn="Fragen")))
screens.append({"titel": "Fragen", "varianten": F})

# ================================================================== ANTWORT-ZETTEL
A = []
A.append(V("A1", "So macht es der Marktführer (ChatGPT): Antwort als Textstrom",
           "Nachzeichnung: Frage als Blase rechts, Antwort als langer Fließtext mit Aufzählung, darunter kleine Symbole ohne Wort, Eingabezeile unten.",
           "marktfuehrer", "gggggg", page("A1", "",
            "<div class=tp><span class=hb><i></i><i></i></span><b>Assistent <small>›</small></b><span>···</span></div>"
            "<div class=ub>" + Q + "</div>"
            "<div class=an><p>Gute Frage! So können Sie die Lautstärke an Ihrem iPhone erhöhen:</p>"
            "<p><b>1. Mit den Lautstärketasten</b></p><ul><li>Drücken Sie die Taste „Lauter“ an der linken Seite.</li><li>Oben erscheint ein Balken, der die Lautstärke anzeigt.</li></ul>"
            "<p><b>2. Über das Kontrollzentrum</b></p><ul><li>Wischen Sie von der oberen rechten Ecke nach unten.</li><li>Ziehen Sie den Lautstärkeregler nach oben.</li></ul>"
            "<p><b>3. In den Einstellungen</b></p><ul><li>Öffnen Sie Einstellungen › Töne &amp; Haptik und passen Sie „Klingelton und Hinweise“ an.</li></ul>"
            "<p>Wenn Sie möchten, erkläre ich Ihnen auch, wie Sie …</p>" + ICROW + "</div>" + CGIN, cg=True)))

ZT = ("& .sf{margin:2px 20px 10px;font-size:18px;color:var(--mute)}"
      "& .zt{margin:0 20px;border:3px solid var(--line);border-top:10px dotted var(--line);background:var(--card);border-radius:var(--radius);padding:0 16px 12px}"
      "& .zt h2{font:700 30px/1.1 var(--font-head);margin:12px 0 8px}"
      "& .zt li{display:flex;gap:12px;margin:0 0 10px;font-size:19px;line-height:1.3}"
      "& .zt li i{flex:none;width:34px;height:34px;border:3px solid var(--line);background:var(--ac2);color:var(--on-ac2);font:700 20px/28px var(--font-head);text-align:center;border-radius:var(--radius)}"
      "& .zt small{display:block;font-size:15px;color:var(--mute)}")
OL = "<ol>" + "".join("<li><i>%d</i><span>%s</span></li>" % (i + 1, s) for i, s in enumerate(STEPS)) + "</ol>"
A.append(V("A2", "Zettel mit Vorlese-Leiste und Wort-Knöpfen",
           "Statt Textstrom ein abgegrenzter Zettel mit eigener Überschrift, nummerierten Schritten in Kästchen und Vorlese-Leiste oben; darunter „Nochmal einfacher“, „Ausführlicher“ und „An Anna schicken“ als Knöpfe mit Wort.",
           "empfehlung", "aaaaaa", page("A2", ZT +
            "& .vl{display:flex;align-items:center;gap:10px;margin:0 -16px;padding:8px 16px;background:var(--ac);color:var(--on-ac);font-size:17px}"
            "& .vl b{border:2px solid var(--on-ac);padding:2px 10px;border-radius:var(--radius)}& .vl s{flex:1;height:6px;background:var(--on-ac);opacity:.45;text-decoration:none}"
            "& .ac{display:flex;gap:12px;margin:14px 20px 0}& .ac .btn{flex:1;font-size:19px}"
            "& .sh{margin:12px 20px 0}",
            "<div class=hd><b>‹ Fragen</b><span>Profil</span></div>"
            "<p class=sf>Sie fragten heute um 10:12:<br><b style=color:var(--fg)>„" + Q + "“</b></p>"
            "<div class=zt><div class=vl><b>Pause</b>Vorlesen läuft<s></s>normal</div><h2>Handy lauter stellen</h2>" + OL +
            "<small>Kann sich irren. Bei Gesundheit, Geld oder Recht fragen Sie bitte Ihre Ärztin, Bank oder Beratung.</small></div>"
            "<div class=ac><span class=btn>Nochmal einfacher</span><span class=btn>Ausführlicher</span></div>"
            "<span class='btn pri sh'>An Anna schicken</span>", mn="Fragen")))

A.append(V("A3", "Ein Schritt pro Seite mit „Weiter“",
           "Die Antwort wird Schritt für Schritt gezeigt, jeweils sehr groß, mit Schrittleiste oben und breiten Knöpfen „Zurück“ und „Weiter“ unten; Teilen und Einfacher als Wörter im Kopf.",
           "", "aaaaaa", page("A3",
            "& .tt{padding:4px 20px 0;font:700 28px/1.1 var(--font-head)}"
            "& .sl{display:flex;gap:6px;margin:16px 20px 0}& .sl i{flex:1;height:14px;border:3px solid var(--line)}& .sl .d{background:var(--ac)}"
            "& .nr{margin:20px 20px 0;font-size:20px;font-weight:700;color:var(--mute)}"
            "& .bg{margin:6px 20px 0;font:400 34px/1.25 var(--font);min-height:250px}"
            "& .vo{margin:0 20px}& .ft{position:absolute;left:20px;right:20px;bottom:36px;display:flex;gap:12px}& .ft .btn{flex:1;min-height:76px;font-size:24px}"
            "& .lk{display:flex;gap:10px;margin:22px 20px 0}& .lk .btn{flex:1;font-size:17px;min-height:54px}"
            "& .ir{position:absolute;left:20px;bottom:128px;font-size:15px;color:var(--mute)}",
            "<div class=hd><b>‹ Fragen</b><span>Profil</span></div>"
            "<p class=tt>Handy lauter stellen</p><div class=sl><i class=d></i><i class=d></i><i></i></div>"
            "<p class=nr>Schritt 2 von 3</p><p class=bg>Drücken Sie mehrmals, bis der Balken oben voll ist.</p>"
            "<span class=btn style='margin:0 20px'>" + MIC % (22, 28) + "Nochmal vorlesen</span>"
            "<div class=lk><span class=btn>Einfacher</span><span class=btn>An Anna schicken</span></div>"
            "<p class=ir>Kann sich irren – im Zweifel nachfragen.</p>"
            "<div class=ft><span class=btn>‹ Zurück</span><span class='btn pri'>Weiter ›</span></div>")))

A.append(V("A4", "Frage-und-Antwort-Bogen mit Wort-Reitern",
           "Frage und Antwort stehen wie ein Bogen in zwei beschrifteten Feldern; Vorlesen, Einfacher, Ausführlicher und Teilen sind Reiter mit Wort über der Antwort.",
           "", "aaaaag", page("A4",
            "& .fd{margin:0 20px;border:3px solid var(--line);border-radius:var(--radius)}"
            "& .fd>b{display:block;background:var(--fg);color:var(--bg);font-size:15px;letter-spacing:.08em;text-transform:uppercase;padding:4px 12px}"
            "& .fd p{padding:10px 12px;font-size:20px}"
            "& .rt{display:flex;margin:16px 20px 0}& .rt b{flex:1;text-align:center;border:3px solid var(--line);border-bottom:0;padding:10px 2px;font-size:16px;margin-right:-3px}& .rt b:last-child{margin:0}"
            "& .rt .o{background:var(--ac);color:var(--on-ac);border-color:var(--ac)}"
            "& .an{margin:0 20px;border:3px solid var(--line);padding:14px;min-height:330px}"
            "& .an h2{font:700 27px var(--font-head);margin-bottom:10px}& .an li{margin:0 0 12px;font-size:20px;padding-left:34px;position:relative}"
            "& .an li i{position:absolute;left:0;font:700 24px var(--font-head);color:var(--ac)}"
            "& .hw{margin:12px 20px 0;font-size:16px;color:var(--mute)}",
            "<div class=hd><b>‹ Fragen</b><span>Profil</span></div>"
            "<div class=fd><b>Ihre Frage · gesprochen 10:12</b><p>" + Q + "</p></div>"
            "<div class=rt><b class=o>Vorlesen</b><b>Einfacher</b><b>Mehr</b><b>Teilen</b></div>"
            "<div class=an><h2>Handy lauter stellen</h2><ol>" + "".join("<li><i>%d</i>%s</li>" % (i + 1, s) for i, s in enumerate(STEPS)) + "</ol></div>"
            "<p class=hw>Kann sich irren. Bei Gesundheit, Geld oder Recht fragen Sie bitte Ihre Ärztin, Bank oder Beratung.</p>", mn="Fragen")))

A.append(V("A5", "Zettel mit Abriss-Abschnitt für die Vertrauensperson",
           "Der Zettel hängt leicht schräg; unten ein gestrichelter Abriss-Abschnitt „Für Anna“ zum Weiterschicken; Einfacher und Ausführlicher stehen als Wörter direkt auf dem Zettel.",
           "", "aaaaag", page("A5", ZT +
            "& .zt{transform:rotate(-1.2deg);margin-top:8px}& .tg{display:flex;gap:8px;margin:12px 0 0}& .tg b{flex:1;border:3px solid var(--line);padding:6px;text-align:center;font-size:17px;border-radius:var(--radius)}"
            "& .vo{display:flex;gap:10px;align-items:center;margin:16px 20px 0;font-size:18px}& .vo b{flex:none}"
            "& .ab{margin:18px 20px 0;border:3px dashed var(--line);padding:12px 14px;display:flex;align-items:center;gap:12px;border-radius:var(--radius)}"
            "& .ab p{flex:1;font-size:17px}& .ab .btn{min-height:54px;font-size:18px}",
            "<div class=hd><b>‹ Fragen</b><span>Profil</span></div>"
            "<div class=zt><h2>Handy lauter stellen</h2>" + OL +
            "<small>Kann sich irren.</small><div class=tg><b>Einfacher</b><b>Ausführlicher</b></div></div>"
            "<div class=vo><span class='btn pri'>" + MIC % (16, 22) + "Vorlesen</span><span class=m>Tempo: normal</span></div>"
            "<div class=ab><p><b>Für Anna (Tochter)</b><br>Lieber nochmal nachfragen?</p><span class=btn>Schicken</span></div>", mn="Fragen")))
screens.append({"titel": "Antwort-Zettel", "varianten": A})

# ================================================================== BETRUGS-CHECK
B = []
SHOT = ("<div class=sh><small>%s</small><p>%s</p></div>" % (SMS_FROM, SMS))
SH_CSS = ("& .sh{border:3px solid var(--line);background:var(--card);padding:10px 12px;border-radius:var(--radius)}"
          "& .sh small{font-size:14px;color:var(--mute);display:block}& .sh p{font-size:17px;line-height:1.3}& .sh u{color:var(--warn)}")
B.append(V("B1", "So macht es der Marktführer (ChatGPT): Bildschirmfoto im Chat",
           "Nachzeichnung: Bildschirmfoto als kleines Bild in der Frage-Blase, Antwort als langer Text mit fetten Stichwörtern und Aufzählung, kein Urteil auf einen Blick.",
           "marktfuehrer", "gggggg", page("B1",
            "& .im{margin:8px 16px 0 auto;width:120px;height:150px;border-radius:calc(var(--radius) + 14px);background:var(--card);border:1px solid var(--mute);padding:10px;font-size:8px;color:var(--mute)}"
            "& .an li{font-size:16px}",
            "<div class=tp><span class=hb><i></i><i></i></span><b>Assistent <small>›</small></b><span>···</span></div>"
            "<div class=im>" + SMS_FROM + "<br><br>Ihr Paket konnte nicht zugestellt werden …</div><div class=ub>Ist das Betrug?</div>"
            "<div class=an><p>Das sieht stark nach einer <b>Phishing-Nachricht</b> aus. Hier sind einige typische Warnzeichen:</p>"
            "<ul><li><b>Unbekannter Absender:</b> Die Nummer beginnt mit +44 (Großbritannien).</li><li><b>Verdächtiger Link:</b> Die Adresse gehört nicht zu einem bekannten Paketdienst.</li>"
            "<li><b>Dringlichkeit:</b> Sie werden aufgefordert, sofort zu handeln.</li></ul>"
            "<p><b>Was Sie tun sollten:</b></p><ul><li>Klicken Sie nicht auf den Link.</li><li>Löschen Sie die Nachricht.</li></ul>" + ICROW + "</div>" + CGIN, cg=True)))

B.append(V("B2", "Stempel auf der Nachricht, drei Gründe, was tun",
           "Statt Fließtext ein Urteil auf einen Blick: die Nachricht mit schrägem Stempel „Vorsicht“, darunter die dreiteilige Stempelleiste, 3 nummerierte Gründe und ein Kasten „Was Sie jetzt tun“. Davor steht als Einstieg die Seite aus B5 (Bildschirmfoto zeigen, mit Kamera abfotografieren, Anruf erzählen, Anleitung).",
           "empfehlung", "aaaaaa", page("B2", SH_CSS +
            "& .sh{margin:0 20px;position:relative;padding-bottom:70px}& .sh .st{position:absolute;right:14px;bottom:10px;font-size:26px}"
            "& .sk{display:flex;margin:12px 20px 0}& .sk b{flex:1;border:3px solid var(--line);margin-right:-3px;padding:5px 2px;text-align:center;font-size:15px;text-transform:uppercase;letter-spacing:.04em;color:var(--mute)}"
            "& .sk .w{background:var(--warn);border-color:var(--warn);color:var(--on-ac)}"
            "& h2{font:700 24px var(--font-head);margin:14px 20px 6px}"
            "& ol{margin:0 20px}& li{display:flex;gap:12px;font-size:18px;line-height:1.28;margin-bottom:8px}"
            "& li i{flex:none;width:30px;height:30px;background:var(--fg);color:var(--bg);font:700 18px/30px var(--font-head);text-align:center;border-radius:var(--radius)}"
            "& .td{margin:8px 20px 0;border:3px solid var(--line);border-left:12px solid var(--warn);padding:8px 12px;font-size:18px;line-height:1.3;border-radius:var(--radius)}"
            "& .td b{display:block;font:700 21px var(--font-head)}"
            "& .rw{display:flex;gap:10px;margin:10px 20px 0}& .rw .btn{flex:1;min-height:56px;font-size:18px}",
            "<div class=hd><b class=h>Betrugs-Check</b><span>Profil</span></div>"
            + SHOT.replace("</div>", "<em class=st>Vorsicht</em></div>", 1) +
            "<div class=sk><b class=w>Vorsicht</b><b>Unklar</b><b>Wohl harmlos</b></div>"
            "<h2>Darum: 3 Gründe</h2><ol>" + "".join("<li><i>%d</i>%s</li>" % (i + 1, s) for i, s in enumerate(WHY)) + "</ol>"
            "<div class=td><b>Was Sie jetzt tun</b>Nicht auf den Link tippen. Nachricht löschen. Unsicher? Rufen Sie den Paketdienst selbst an.</div>"
            "<div class=rw><span class=btn>Anna fragen</span><span class=btn>Neue Nachricht</span></div>", mn="Prüfen")))

B.append(V("B3", "Ampel-Säule links, Urteil in einem Satz",
           "Links eine senkrechte Säule mit den drei Stufen, die zutreffende gefüllt; rechts das Urteil als ganzer Satz und die Gründe; die Nachricht klein oben.",
           "", "aaaaag", page("B3", SH_CSS +
            "& .sh{margin:0 20px}& .wr{display:flex;gap:16px;margin:16px 20px 0}"
            "& .sa{flex:none;width:96px;display:flex;flex-direction:column;gap:6px}"
            "& .sa b{height:116px;border:3px solid var(--line);display:flex;align-items:center;justify-content:center;text-align:center;font-size:15px;line-height:1.1;text-transform:uppercase;border-radius:var(--radius);color:var(--mute)}"
            "& .sa .w{background:var(--warn);border-color:var(--warn);color:var(--on-ac);font-size:17px}"
            "& .ur h2{font:700 27px/1.15 var(--font-head)}& .ur li{font-size:18px;margin-top:10px;padding-left:14px;border-left:4px solid var(--warn)}"
            "& .td{margin:16px 20px 0;font-size:19px}& .td b{color:var(--warn)}",
            "<div class=hd><b class=h>Betrugs-Check</b><span>Profil</span></div>" + SHOT +
            "<div class=wr><div class=sa><b class=w>Vorsicht</b><b>Unklar</b><b>Wohl harmlos</b></div>"
            "<div class=ur><h2>Das ist sehr wahrscheinlich Betrug.</h2><ol>" + "".join("<li>%s</li>" % s for s in WHY) + "</ol></div></div>"
            "<p class=td><b>Tun Sie jetzt:</b> nicht tippen, löschen, bei Zweifel Anna fragen.</p>", mn="Prüfen")))

B.append(V("B4", "Prüfliste mit Ja/Nein und Strichzählung",
           "Fünf typische Warnzeichen als Liste mit Ja/Nein, die Treffer als Striche gezählt; das Ergebnis als breiter Balken unten statt Fließtext.",
           "", "aaaaag", page("B4", SH_CSS +
            "& .sh{margin:0 20px}& .pl{margin:14px 20px 0;border-top:3px solid var(--line)}"
            "& .pl div{display:flex;align-items:center;border-bottom:2px solid var(--line);padding:10px 0;font-size:19px;gap:10px}"
            "& .pl span{flex:1}& .pl b{width:62px;text-align:center;border:3px solid var(--line);padding:2px 0;font-size:17px;border-radius:var(--radius)}"
            "& .pl .j{background:var(--warn);border-color:var(--warn);color:var(--on-ac)}"
            "& .er{position:absolute;left:20px;right:20px;bottom:112px;background:var(--warn);color:var(--on-ac);padding:12px 16px;border-radius:var(--radius)}"
            "& .er b{font:700 28px var(--font-head);display:block}& .er span{font-size:18px}& .ti{font:700 26px var(--font-head);letter-spacing:4px}",
            "<div class=hd><b class=h>Betrugs-Check</b><span>Profil</span></div>" + SHOT +
            "<div class=pl><div><span>Fremde oder unbekannte Nummer</span><b class=j>Ja</b></div><div><span>Link zu einer fremden Seite</span><b class=j>Ja</b></div>"
            "<div><span>Zeitdruck („sofort“, „heute“)</span><b class=j>Ja</b></div><div><span>Fragt nach Daten oder Geld</span><b class=j>Ja</b></div>"
            "<div><span>Viele Schreibfehler</span><b>Nein</b></div></div>"
            "<div class=er><b>Vorsicht <span class=ti>||||</span></b><span>4 von 5 Warnzeichen. Nicht tippen, Nachricht löschen.</span></div>", mn="Prüfen")))

B.append(V("B5", "Erst zeigen, dann prüfen (Auswahl-Seite)",
           "Eigene Startseite des Betrugs-Checks: drei große Wege (Bildschirmfoto, mit Kamera abfotografieren, Anruf erzählen), eine kurze Anleitung fürs Bildschirmfoto und die letzten Prüfungen mit Mini-Stempel.",
           "", "aaaaaa", page("B5",
            "& h1{font:700 31px/1.12 var(--font-head);padding:6px 20px 14px}"
            "& .w{margin:0 20px 10px}& .w.pri{min-height:84px;font-size:23px}"
            "& .an{margin:8px 20px 0;background:var(--card);border:3px solid var(--line);padding:10px 14px;font-size:17px;border-radius:var(--radius)}"
            "& .an b{display:block;font-size:19px}"
            "& h2{font:700 22px var(--font-head);margin:18px 20px 4px}"
            "& .zl div{display:flex;align-items:center;gap:10px;margin:0 20px;border-bottom:2px solid var(--line);padding:9px 0;font-size:18px}& .zl span{flex:1}"
            "& .zl em{font-size:14px;font-weight:700;text-transform:uppercase;border:3px solid currentColor;padding:1px 6px;transform:rotate(-4deg)}",
            "<div class=hd><b class=h>Betrugs-Check</b><span>Profil</span></div>"
            "<h1>Kommt Ihnen eine Nachricht komisch vor?</h1>"
            "<span class='btn pri w'>Bildschirmfoto zeigen</span><span class='btn w'>" + CAM + "Mit Kamera abfotografieren</span><span class='btn w'>" + MIC % (18, 24) + "Anruf erzählen</span>"
            "<div class=an><b>So machen Sie ein Bildschirmfoto:</b>Seitentaste rechts und „Lauter“ links gleichzeitig kurz drücken.</div>"
            "<h2>Zuletzt geprüft</h2><div class=zl><div><span>SMS „Paket wartet“</span><em style=color:var(--warn)>Vorsicht</em></div>"
            "<div><span>Mail der Krankenkasse</span><em style=color:var(--ok)>Wohl harmlos</em></div></div>", mn="Prüfen")))
screens.append({"titel": "Betrugs-Check", "varianten": B})

# ================================================================== MEINE ZETTEL (Verlauf)
M = []
M.append(V("M1", "So macht es der Marktführer (ChatGPT): Seitenleiste mit Chatliste",
           "Nachzeichnung: Seitenleiste von links über dem Chat, Suchfeld, Einträge mit kleinen Symbolen (neuer Chat, Bibliothek, Projekte), Chats nach Datum, unten Kontoname.",
           "marktfuehrer", "gggggg", page("M1",
            "& .dm{position:absolute;right:0;top:0;bottom:0;width:62px;background:var(--card);opacity:.6;border-left:1px solid var(--mute)}"
            "& .sd{position:absolute;left:0;top:46px;bottom:0;width:328px;padding:6px 14px}"
            "& .se{display:flex;gap:10px;align-items:center}& .se span{flex:1;background:var(--card);border-radius:calc(var(--radius) + 12px);padding:9px 14px;color:var(--mute)}"
            "& .it{margin-top:14px}& .it p{padding:9px 4px;display:flex;gap:12px;align-items:center}& .it i{width:18px;height:18px;border:1.8px solid var(--fg);border-radius:5px}"
            "& .gr{font-size:13px;color:var(--mute);margin:14px 4px 4px}& .ch p{padding:8px 4px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}"
            "& .ac{position:absolute;left:14px;right:14px;bottom:30px;display:flex;align-items:center;gap:10px;font-weight:600}"
            "& .ac i{width:32px;height:32px;border-radius:50%;background:var(--ac);color:var(--on-ac);font-size:13px;display:flex;align-items:center;justify-content:center}",
            "<div class=dm></div><div class=sd><div class=se><span>Suchen</span>"
            '<svg width="22" height="22" viewBox="0 0 22 22" fill="none" stroke="currentColor" stroke-width="1.8"><path d="M10 3H3v16h16v-7M8 14l1-4 9-9 3 3-9 9z"/></svg></div>'
            "<div class=it><p><i></i>Neuer Chat</p><p><i></i>Bibliothek</p><p><i></i>Assistenten</p><p><i></i>Projekte</p></div>"
            "<p class=gr>Heute</p><div class=ch><p>Handy Lautstärke erhöhen iPhone</p><p>Bedeutung Update verfügbar</p></div>"
            "<p class=gr>Gestern</p><div class=ch><p>Phishing SMS Paketzustellung prüfen</p><p>Busfahrplan Linie 23 Foto</p></div>"
            "<p class=gr>Vorherige 7 Tage</p><div class=ch><p>Tablette teilen erlaubt?</p><p>Anruf angeblich vom Enkel</p><p>WLAN Passwort finden</p></div>"
            "<div class=ac><i>MB</i>Monika Berger</div></div>", cg=True)))

ROW_CSS = ("& .r{display:flex;align-items:center;gap:10px;border-bottom:2px solid var(--line);padding:11px 0;margin:0 20px}"
           "& .r div{flex:1}& .r b{display:block;font-size:20px;line-height:1.2}& .r span{font-size:16px;color:var(--mute)}"
           "& .r em{font-size:13px;font-weight:700;text-transform:uppercase;border:3px solid currentColor;padding:1px 5px;transform:rotate(-5deg);flex:none}")


def row(t, s, stamp=None, col="warn"):
    st = "<em style=color:var(--%s)>%s</em>" % (col, stamp) if stamp else ""
    return "<div class=r><div><b>%s</b><span>%s</span></div>%s</div>" % (t, s, st)


M.append(V("M2", "Zettelkasten nach Tagen mit Mini-Stempeln",
           "Statt Seitenleiste ein eigener Bildschirm im Menü: Suchfeld mit Sprechen, Filter mit Wörtern und Anzahl, Zettel nach Tagen mit Titel in eigenen Worten und Mini-Stempel bei Betrugs-Checks.",
           "empfehlung", "aaaaaa", page("M2", ROW_CSS +
            "& .se{margin:4px 20px 0;display:flex;border:3px solid var(--line);border-radius:var(--radius)}& .se span{flex:1;padding:12px;font-size:18px;color:var(--mute)}"
            "& .se b{background:var(--ac);color:var(--on-ac);padding:12px 14px;font-size:18px}"
            "& .fi{display:flex;margin:12px 20px 4px}& .fi b{flex:1;text-align:center;border:3px solid var(--line);margin-right:-3px;padding:7px 2px;font-size:16px}"
            "& .fi .o{background:var(--ac2);color:var(--on-ac2)}"
            "& .dy{margin:14px 20px 0;font:700 21px var(--font-head);border-bottom:5px solid var(--line);padding-bottom:4px}"
            "& .lo{position:absolute;left:20px;right:20px;bottom:100px;font-size:16px;color:var(--mute)}",
            "<div class=hd><b class=h>Meine Zettel</b><span>Profil</span></div>"
            "<div class=se><span>Suchen …</span><b>Sprechen</b></div>"
            "<div class=fi><b class=o>Alle (14)</b><b>Nur Prüfungen (4)</b></div>"
            "<p class=dy>Heute, 14. Dezember</p>" + row("Handy lauter stellen", "Frage · 10:12") + row("Was heißt „Update verfügbar“?", "Frage · 9:30") +
            "<p class=dy>Gestern</p>" + row("SMS „Paket wartet“", "Betrugs-Check · 18:04", "Vorsicht") + row("Bus 23: Fahrplan lesen", "Foto-Frage · 11:40") +
            "<p class=dy>Dienstag, 8. Dezember</p>" + row("Tablette teilen?", "Frage · Apotheke fragen") +
            "", mn="Meine Zettel")))

M.append(V("M3", "Zettelstapel",
           "Die letzten drei Zettel liegen groß und leicht versetzt übereinander, mit erstem Schritt oder Stempel sichtbar; ältere Zettel als eine Zeile darunter.",
           "", "aaaaag", page("M3",
            "& .z{margin:14px 20px 0;border:3px solid var(--line);border-top:9px dotted var(--line);background:var(--card);padding:10px 14px;border-radius:var(--radius);position:relative}"
            "& .z:nth-child(odd){transform:rotate(-1.4deg)}& .z:nth-child(even){transform:rotate(1deg);margin-left:28px}"
            "& .z small{font-size:15px;color:var(--mute)}& .z b{display:block;font:700 25px/1.15 var(--font-head);margin:2px 0 4px}& .z p{font-size:18px}"
            "& .z .st{font-size:17px;margin:8px 0 2px}"
            "& .al{margin:22px 20px 0;border:3px solid var(--line);padding:14px;font-size:20px;font-weight:700;display:flex;justify-content:space-between;border-radius:var(--radius)}",
            "<div class=hd><b class=h>Meine Zettel</b><span>Profil</span></div><div>"
            "<div class=z><small>heute 10:12 · Frage</small><b>Handy lauter stellen</b><p>1 · Obere Taste links drücken …</p></div>"
            "<div class=z><small>gestern 18:04 · Betrugs-Check</small><b>SMS „Paket wartet“</b><p>Nicht tippen, löschen.</p><em class=st>Vorsicht</em></div>"
            "<div class=z><small>gestern 11:40 · Foto</small><b>Bus 23: Fahrplan lesen</b><p>Nächster Bus 14:52 ab Rathaus.</p></div></div>"
            "<div class=al><span>Ältere Zettel</span><span>11 ›</span></div>", mn="Meine Zettel")))

M.append(V("M4", "Tagebuch mit Datumsspalte",
           "Links eine Spalte mit großen Tageszahlen wie im Kalender, rechts die Zettel des Tages; eine senkrechte Linie verbindet die Tage.",
           "", "aaaaag", page("M4",
            "& .tg{display:flex;margin:0 20px;border-top:3px solid var(--line)}"
            "& .tg>b{flex:none;width:72px;border-right:3px solid var(--line);padding:8px 0;text-align:left;font:700 40px/1 var(--font-head)}"
            "& .tg>b small{display:block;font:700 15px var(--font);color:var(--mute);margin-top:4px}"
            "& .tg>div{flex:1;padding:6px 0 6px 14px}& .tg p{font-size:19px;font-weight:700;margin:4px 0}& .tg p span{display:block;font-size:15px;font-weight:400;color:var(--mute)}"
            "& .tg em{color:var(--warn);font-weight:700;font-size:15px;text-transform:uppercase}",
            "<div class=hd><b class=h>Meine Zettel</b><span>Suchen</span></div>"
            "<div class=tg><b>14<small>Mo · heute</small></b><div><p>Handy lauter stellen<span>10:12 · Frage</span></p><p>Was heißt „Update verfügbar“?<span>9:30 · Frage</span></p></div></div>"
            "<div class=tg><b>13<small>So</small></b><div><p>SMS „Paket wartet“<span><em>Vorsicht</em> · 18:04</span></p><p>Bus 23: Fahrplan lesen<span>11:40 · Foto</span></p></div></div>"
            "<div class=tg><b>8<small>Di</small></b><div><p>Tablette teilen?<span>Apotheke fragen</span></p><p>Anruf „Enkel in Not“<span><em>Vorsicht</em> · 16:20</span></p></div></div>"
            "<div class=tg style='border-bottom:3px solid var(--line)'><b>5<small>Sa</small></b><div><p>WLAN-Kennwort finden<span>Foto · 9:05</span></p></div></div>", mn="Meine Zettel")))

M.append(V("M5", "Zwei Fächer mit Reitern",
           "Oben zwei Karteireiter „Fragen“ und „Betrugs-Checks“ wie in einem Ordner; die Liste darunter nummeriert, mit Datum rechts.",
           "", "aaaaag", page("M5", ROW_CSS +
            "& .rt{display:flex;gap:8px;margin:8px 20px 0;align-items:flex-end}& .rt b{flex:1;border:3px solid var(--line);border-bottom:0;padding:12px 6px;text-align:center;font-size:19px;border-radius:var(--radius) var(--radius) 0 0}"
            "& .rt .o{background:var(--ac);color:var(--on-ac);border-color:var(--ac);padding:16px 6px}"
            "& .bx{margin:0 20px;border:3px solid var(--line);border-top:6px solid var(--ac);padding:0 14px}& .bx .r{margin:0}& .bx .r:last-child{border:0}"
            "& .r i{font:700 26px var(--font-head);color:var(--ac);width:28px}",
            "<div class=hd><b class=h>Meine Zettel</b><span>Profil</span></div>"
            "<div class=rt><b class=o>Fragen (10)</b><b>Betrugs-Checks (4)</b></div><div class=bx>"
            + "".join("<div class=r><i>%d</i><div><b>%s</b><span>%s</span></div></div>" % (i + 1, t, s) for i, (t, s) in enumerate([
                ("Handy lauter stellen", "heute 10:12"), ("Was heißt „Update verfügbar“?", "heute 9:30"), ("Bus 23: Fahrplan lesen", "gestern 11:40"),
                ("Tablette teilen?", "Di 8.12."), ("WLAN-Kennwort finden", "Sa 5.12."), ("Fotos an Enkel schicken", "Fr 4.12.")])) +
            "</div>", mn="Meine Zettel")))
screens.append({"titel": "Meine Zettel", "varianten": M})

# ================================================================== PROFIL
P = []
P.append(V("P1", "So macht es der Marktführer (ChatGPT): Einstellungsliste mit Konto",
           "Nachzeichnung: Kopf „Einstellungen“ mit Schließen, gruppierte Listen mit kleinen Symbolen und Pfeilen (Konto, Abo, App-Sprache, Stimme, Datenkontrollen), Abmelden unten.",
           "marktfuehrer", "gggggg", page("P1",
            "& .tt{text-align:center;font-weight:600;font-size:17px;padding:10px 0 8px;position:relative}& .tt i{position:absolute;right:18px;top:6px;font-size:22px;color:var(--mute)}"
            "& .gh{font-size:13px;color:var(--mute);margin:14px 30px 6px;text-transform:uppercase}"
            "& .gp{margin:0 16px;background:var(--card);border-radius:calc(var(--radius) + 12px)}"
            "& .gp p{display:flex;align-items:center;gap:12px;padding:11px 14px;border-bottom:1px solid var(--bg);font-size:16px}"
            "& .gp p:before{content:'';width:18px;height:18px;border:1.8px solid var(--fg);border-radius:5px;flex:none}& .gp span{margin-left:auto;color:var(--mute)}"
            "& .lo{color:var(--warn)}",
            "<p class=tt>Einstellungen<i>×</i></p>"
            "<p class=gh>Konto</p><div class=gp><p>E-Mail<span>monika.b@mail.de</span></p><p>Abo<span>Kostenlos</span></p><p>Auf Plus upgraden<span>›</span></p></div>"
            "<p class=gh>App</p><div class=gp><p>App-Sprache<span>Deutsch ›</span></p><p>Farbschema<span>System ›</span></p><p>Personalisierung<span>›</span></p><p>Datenkontrollen<span>›</span></p></div>"
            "<p class=gh>Sprache</p><div class=gp><p>Stimme<span>Ruhig ›</span></p><p>Eingabesprache<span>Automatisch ›</span></p></div>"
            "<p class=gh>Über</p><div class=gp><p>Hilfe<span>›</span></p><p>Nutzungsbedingungen<span>›</span></p><p class=lo>Abmelden</p></div>", cg=True)))

SEG = ("& .sg{display:flex;margin:6px 20px 0}& .sg b{flex:1;text-align:center;border:3px solid var(--line);margin-right:-3px;padding:10px 2px;font-size:18px}"
       "& .sg .o{background:var(--ac);color:var(--on-ac);border-color:var(--ac);position:relative;z-index:1}"
       "& .lb{margin:14px 20px 0;font-size:17px;font-weight:700;text-transform:uppercase;letter-spacing:.05em;color:var(--mute)}")
P.append(V("P2", "Große Wort-Schalter statt Liste, Löschen deutlich unten",
           "Statt Konto-Liste mit Symbolen: oben eine Live-Vorschau der Antwort, darunter je Einstellung zwei große Wort-Knöpfe (Kleiner/Größer, Langsamer/Schneller, An/Aus) mit dem aktuellen Wert in der Überschrift, Sprache und Vertrauensperson als Zeilen mit „Ändern“, kein Konto, „Alles löschen“ als roter Rahmen-Knopf.",
           "empfehlung", "aaaaaa", page("P2", SEG +
            "& h1{font:700 34px var(--font-head);padding:2px 20px 0}"
            "& .pv{margin:8px 20px 0;border:3px solid var(--line);border-top:9px dotted var(--line);background:var(--card);padding:6px 12px 8px}"
            "& .pv small{font-size:15px;color:var(--mute)}& .pv p{font-size:24px;line-height:1.2}& .lb b{color:var(--fg)}& .sg{margin-top:4px}"
            "& .zr{display:flex;align-items:center;margin:0 20px;border-bottom:3px solid var(--line);padding:12px 0;gap:10px}& .zr:first-of-type{border-top:3px solid var(--line)}"
            "& .zr div{flex:1;font-size:16px;color:var(--mute)}& .zr div b{display:block;font-size:21px;color:var(--fg)}& .zr>b{font-size:18px;border:3px solid var(--line);padding:6px 12px;border-radius:var(--radius)}"
            "& .nt{margin:14px 20px 0;background:var(--card);padding:10px 12px;font-size:17px;border-left:8px solid var(--ac2)}"
            "& .del{margin:14px 20px 0;color:var(--warn);border-color:var(--warn)}",
            "<div class=hd><b>‹ Zurück</b><b class=h>Profil</b></div>"
            "<div class=pv><small>So sehen Ihre Antworten aus</small><p>Drücken Sie die obere Taste links.</p></div>"
            "<p class=lb>Schrift: <b>sehr groß</b></p><div class=sg><b>Kleiner</b><b class=o>Größer</b></div>"
            "<p class=lb>Vorlesen: <b>langsam</b></p><div class=sg><b>Langsamer</b><b>Schneller</b></div>"
            "<p class=lb>Von selbst vorlesen</p><div class=sg><b class=o>An</b><b>Aus</b></div>"
            "<div style=height:12px></div>"
            "<div class=zr><div><b>Sprache: Deutsch</b>auch Antworten auf Deutsch</div><b>Ändern</b></div>"
            "<div class=zr><div><b>Vertrauensperson</b>Anna Berger (Tochter)</div><b>Ändern</b></div>"
            "<p class=nt>Kein Konto nötig. Ihre Zettel bleiben nur auf diesem iPhone.</p>"
            "<span class='btn del'>Alles löschen</span>")))

P.append(V("P3", "Probetext oben, Regler darunter",
           "Ganz oben ein Probe-Zettel, der sofort zeigt, wie groß und wie schnell die Antwort kommt; darunter Plus/Minus-Knöpfe mit Wort und die übrigen Einstellungen als Zeilen.",
           "", "aaaaag", page("P3",
            "& .pr{margin:4px 20px 0;border:3px solid var(--line);border-top:9px dotted var(--line);background:var(--card);padding:10px 14px;border-radius:var(--radius)}"
            "& .pr small{font-size:15px;color:var(--mute)}& .pr p{font-size:27px;line-height:1.25}"
            "& .pm{display:flex;align-items:center;gap:12px;margin:12px 20px 0}& .pm .btn{flex:1;font-size:19px}& .pm b{font-size:18px;width:110px;text-align:center}"
            "& .z{display:flex;justify-content:space-between;margin:0 20px;border-bottom:2px solid var(--line);padding:14px 0;font-size:20px}& .z span{color:var(--ac);font-weight:700}"
            "& .zz{margin-top:16px;border-top:3px solid var(--line)}& .del{margin:18px 20px 0;color:var(--warn);border-color:var(--warn)}",
            "<div class=hd><b>‹ Zurück</b><span>Fertig</span></div>"
            "<div class=pr><small>So sehen Ihre Antworten aus</small><p>Drücken Sie die obere Taste an der linken Seite.</p></div>"
            "<div class=pm><span class=btn>Kleiner</span><b>Sehr groß</b><span class='btn pri'>Größer</span></div>"
            "<div class=pm><span class=btn>Langsamer</span><b>Tempo normal</b><span class=btn>Schneller</span></div>"
            "<div class=zz><div class=z>Von selbst vorlesen<span>An</span></div><div class=z>Sprache<span>Deutsch</span></div>"
            "<div class=z>Vertrauensperson<span>Anna</span></div><div class=z>Gratis-Fragen heute<span>2 von 3</span></div></div>"
            "<span class='btn del'>Alles löschen</span>")))

P.append(V("P4", "Vertrauensperson zuerst",
           "Oben groß die Vertrauensperson als Visitenkarte (Name, Beziehung, „Zettel schicken an“), darunter die Einstellungen kompakt und Datenschutz in einem Satz.",
           "", "aaaaag", page("P4", SEG +
            "& .vk{margin:6px 20px 0;border:3px solid var(--line);border-radius:var(--radius);overflow:hidden}"
            "& .vk>b{display:block;background:var(--ac2);color:var(--on-ac2);padding:6px 14px;font-size:16px;text-transform:uppercase;letter-spacing:.06em;border-bottom:3px solid var(--line)}"
            "& .vk h2{font:700 30px var(--font-head);padding:10px 14px 0}& .vk p{padding:0 14px 10px;font-size:18px}& .vk .btn{margin:0 14px 14px;min-height:54px}"
            "& .z{display:flex;justify-content:space-between;margin:0 20px;border-bottom:2px solid var(--line);padding:12px 0;font-size:19px}& .z span{font-weight:700}"
            "& .del{margin:14px 20px 0;color:var(--warn);border-color:var(--warn)}",
            "<div class=hd><b>‹ Zurück</b><b>Profil</b></div>"
            "<div class=vk><b>Ihre Vertrauensperson</b><h2>Anna Berger</h2><p>Tochter · bekommt Zettel, wenn Sie „Schicken“ tippen</p><span class=btn>Andere Person wählen</span></div>"
            "<p class=lb>Schriftgröße</p><div class=sg><b>Groß</b><b class=o>Sehr groß</b><b>Riesig</b></div>"
            "<p class=lb>Vorlese-Tempo</p><div class=sg><b>Langsam</b><b class=o>Normal</b><b>Schnell</b></div>"
            "<div style=height:10px></div><div class=z>Sprache<span>Deutsch ›</span></div><div class=z>Von selbst vorlesen<span>An</span></div>"
            "<span class='btn del'>Alles löschen</span>")))

P.append(V("P5", "Einstellungen als Fragen",
           "Jede Einstellung ist eine höfliche Frage mit großen Antwort-Knöpfen („Wie schnell soll ich vorlesen?“), untereinander wie ein kurzer Fragebogen.",
           "", "aaaaag", page("P5", SEG +
            "& .fq{margin:16px 20px 0;font:700 23px/1.2 var(--font-head)}& .sg{margin-top:8px}"
            "& .z{margin:18px 20px 0;font-size:18px;border-top:3px solid var(--line);padding-top:10px}"
            "& .del{margin:16px 20px 0;color:var(--warn);border-color:var(--warn)}",
            "<div class=hd><b>‹ Zurück</b><b>Profil</b></div>"
            "<p class=fq>Wie groß soll die Schrift sein?</p><div class=sg><b>Groß</b><b class=o>Sehr groß</b><b>Riesig</b></div>"
            "<p class=fq>Wie schnell soll ich vorlesen?</p><div class=sg><b>Langsam</b><b class=o>Normal</b><b>Schnell</b></div>"
            "<p class=fq>Soll ich Antworten von selbst vorlesen?</p><div class=sg><b class=o>Ja</b><b>Nein</b></div>"
            "<p class=fq>In welcher Sprache?</p><div class=sg><b class=o>Deutsch</b><b>Andere …</b></div>"
            "<p class=z>Vertrauensperson: <b>Anna Berger</b> · Ändern<br><span class=m>Kein Konto. Alles bleibt auf diesem iPhone.</span></p>"
            "<span class='btn del'>Alles löschen</span>")))
screens.append({"titel": "Profil", "varianten": P})

# ------------------------------------------------------------------ Bildpfade, Prüfung, Ausgabe
for s in screens:
    for n, v in enumerate(s["varianten"], 1):
        v["bild_repo"] = "Apps/Nachgefragt/entwuerfe/v1/bilder/%s-%d.jpg" % (s["titel"].replace(" ", "-"), n)
        v["zweig"] = "claude/kichat-leitbild"
        size = len(v["html"].encode())
        assert size < 8600, (v["id"], size)
        assert "<script" not in v["html"]
    assert sum(v["marke"] == "marktfuehrer" for v in s["varianten"]) == 1
    assert sum(v["marke"] == "empfehlung" for v in s["varianten"]) == 1

json.dump(STILE, open(os.path.join(HERE, "stile.json"), "w"), ensure_ascii=False, indent=1)
json.dump(screens, open(os.path.join(HERE, "bildschirme.json"), "w"), ensure_ascii=False, indent=1)
for s in screens:
    print(s["titel"], [len(v["html"].encode()) for v in s["varianten"]])

# ------------------------------------------------------------------ auswahl.html (ohne Script: Stilwahl über Radioknöpfe + :has())
MARKE = {"marktfuehrer": "Marktführer ChatGPT · Vergleich", "empfehlung": "Empfehlung (Platz 1)", "": "Eigene Variante"}


def varblock(st):
    return ";".join("%s:%s" % kv for kv in st["vars"].items())


css = ["*{box-sizing:border-box}body{margin:0;background:#F3F3F1;color:#151515;font:16px/1.5 system-ui,-apple-system,'Segoe UI',sans-serif}",
       "main{max-width:1500px;margin:0 auto;padding:24px 16px 60px}h1{font-size:34px;line-height:1.1;margin:0 0 8px}h2{font-size:24px;margin:40px 0 12px}",
       ".x-lead{max-width:78ch;color:#444;margin:0 0 6px}.x-ms{display:inline-block;padding:1px 8px;font-weight:700;font-size:14px}",
       ".x-mf{background:#151515;color:#fff}.x-em{background:#FFD23F;color:#111}",
       ".x-sw{display:flex;flex-wrap:wrap;gap:10px;margin:16px 0 4px}.x-sw input{position:absolute;opacity:0}",
       ".x-sw label{cursor:pointer;border:2px solid #151515;background:#fff;padding:10px 14px;max-width:280px;font-size:14px;line-height:1.35}",
       ".x-sw label b{display:block;font-size:17px}.x-sw i{display:inline-block;width:14px;height:14px;margin-right:3px;border:1px solid #151515;vertical-align:-2px}",
       ".x-row{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:16px}@media(max-width:1100px){.x-row{grid-template-columns:repeat(2,minmax(0,1fr))}}",
       "figure{margin:0}figcaption{font-size:14px;margin:8px 0 0;color:#333}figcaption b{display:block;font-size:15px;color:#151515}",
       ".x-ph{width:242px;height:523px;overflow:hidden;border:1px solid #999;background:#fff;max-width:100%}.x-ph>div{zoom:.62}",
       ".x-tag{margin-bottom:6px}"]
for k, st in enumerate(STILE, 1):
    sel = "body" if k == 1 else "body:has(#s%d:checked)" % k
    css.append("%s .x-stage{%s}" % (sel, varblock(st)))
    css.append("body:has(#s%d:checked) label[for=s%d]{background:#151515;color:#fff}" % (k, k))
css.append("body:not(:has(.x-sw input:checked)) label[for=s1]{background:#151515;color:#fff}")
html = ['<!doctype html><html lang=de><head><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1">',
        "<title>Nachgefragt Entwürfe</title>"] + [st["fonts"] for st in STILE] + ["<style>" + "".join(css) + "</style></head><body><main>",
        "<h1>Nachgefragt: Grundstil und Bildschirme (Entwürfe v1)</h1>",
        "<p class=x-lead>KI-Helfer für Menschen ab 60: Frage sprechen oder Foto zeigen, kurze große Antwort als Zettel, Betrugs-Check für verdächtige Nachrichten. "
        "Je Bildschirm 5 Varianten. <span class='x-ms x-mf'>So macht es der Marktführer</span> zeichnet den Aufbau von ChatGPT nach (nur zum Vergleich, wird nie gebaut). "
        "<span class='x-ms x-em'>Empfehlung</span> ist die eigene Variante mit Platz 1 nach Bewertung (bewertung.md). "
        "Oben einen Grundstil wählen – alle Bildschirme färben sich sofort um.</p>",
        "<div class=x-sw>"]
for k, st in enumerate(STILE, 1):
    sw = "".join("<i style=background:%s></i>" % st["vars"][x] for x in ("--bg", "--fg", "--ac", "--ac2"))
    html.append('<input type=radio name=stil id=s%d%s><label for=s%d><b>%s%s</b>%s %s</label>' % (
        k, " checked" if k == 1 else "", k, st["name"], " · Empfehlung" if st["marke"] == "empfehlung" else "", sw, st["inspiration"]))
html.append("</div><div class=x-stage>")
for s in screens:
    html.append("<h2>%s</h2><div class=x-row>" % s["titel"])
    for v in s["varianten"]:
        m = v["marke"]
        tag = "<span class='x-ms %s'>%s</span>" % ("x-mf" if m == "marktfuehrer" else "x-em" if m == "empfehlung" else "", MARKE[m])
        html.append("<figure><div class=x-tag>%s</div><div class=x-ph>%s</div><figcaption><b>%s</b>%s</figcaption></figure>" % (tag, v["html"], v["name"], v["text"]))
    html.append("</div>")
html.append("</div></main></body></html>")
open(os.path.join(HERE, "auswahl.html"), "w").write("".join(html))
print("auswahl.html", os.path.getsize(os.path.join(HERE, "auswahl.html")))
