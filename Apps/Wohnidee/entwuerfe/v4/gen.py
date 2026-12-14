# Wohnidee · Entwürfe Fassung 4 (SOLL.md Nachträge 16:30, 17:00, 17:15, 17:30, 17:45, 18:15)
# Erzeugt: auswahl.html (Vorschau mit Stil-Umschalter), frage.json (Projektseite), varianten.json (für Bilder/Bewertung)
# Aufruf: python3 gen.py   (danach: node render.js für die Bilder)
import json, pathlib, html as H
OUT = pathlib.Path(__file__).parent

# ---------------------------------------------------------------- Grundstile
STILE = [
 dict(key="grundriss", name="Grundriss", marke="empfehlung",
  inspiration="Architekten-Grundriss auf Pauspapier mit Maßketten und Fineliner",
  text=("Übernommen vom Bauplan: Tusche-Schwarz auf kühlem Pauspapier-Grau, Maßketten (bemaßte Strecken mit Endstrichen) als Fortschritt und Budget, "
        "Raumnummern wie im Plan, Haarlinien statt Karten, null Rundung. Bewusst eigen: ein einziger Fineliner-Ultramarin für Handlungen, Zahlen in Schreibmaschinen-Schrift wie Planmaße. "
        "Warum passend: Wer umgestaltet, plant – die App wirkt wie ein Plan für den eigenen Raum statt wie ein Bildgenerator; Schwarz auf Hellgrau ist sehr gut lesbar. "
        "Klar anders als das glänzende Bildraster des Marktführers und als alle Stile im Register."),
  fonts="Schibsted+Grotesk:wght@400;600;800&family=IBM+Plex+Mono:wght@400;600",
  vars={"--bg":"#ECEEEF","--fg":"#14161A","--mute":"#5C6168","--ac":"#2B3BE8","--ac2":"#14161A","--card":"#F7F8F8","--line":"#14161A",
        "--tint":"#DCE0FA","--onac":"#FFFFFF","--radius":"0px","--font":"'Schibsted Grotesk',system-ui,sans-serif","--font-head":"'Schibsted Grotesk',system-ui,sans-serif",
        "--mono":"'IBM Plex Mono',ui-monospace,monospace","--hw":"800","--tt":"none","--bw":"1px","--sh":"none",
        "--deco":"repeating-linear-gradient(90deg,#14161A 0 1px,transparent 1px 24px) left bottom/100% 7px no-repeat,linear-gradient(#14161A,#14161A) left bottom/100% 1px no-repeat"}),
 dict(key="samt", name="Nachtsamt", marke="",
  inspiration="Samtsessel mit Knopfheftung (Chesterfield) im Abendlicht",
  text=("Übernommen vom Samtmöbel: tiefes Aubergine, puderrosa Akzent, Knopfheftung als Punktreihe unter Titeln, weiche Polster-Formen. Bewusst eigen: dunkler Grund, auf dem Raumfotos leuchten, "
        "eine schmale Display-Serife nur für Raumnamen. Warum passend: Stöbern am Abend auf dem Sofa. Risiko: dunkle Fläche schluckt Farbproben (Kriterium B)."),
  fonts="Gloock&family=Instrument+Sans:wght@400;600;700",
  vars={"--bg":"#1E1530","--fg":"#F4ECF2","--mute":"#B7A8BF","--ac":"#F5B5C8","--ac2":"#C9A0FF","--card":"#2A1F40","--line":"#4A3A63","--tint":"#3A2B55",
        "--onac":"#1E1530","--radius":"22px","--font":"'Instrument Sans',system-ui,sans-serif","--font-head":"'Gloock',Georgia,serif","--mono":"'Instrument Sans',system-ui,sans-serif",
        "--hw":"400","--tt":"none","--bw":"0px","--sh":"none",
        "--deco":"radial-gradient(circle,#F5B5C8 2px,transparent 2.5px) left center/18px 8px repeat-x"}),
 dict(key="terrazzo", name="Terrazzo", marke="",
  inspiration="Terrazzo-Boden mit eingestreuten Steinsplittern",
  text=("Übernommen vom Terrazzo: heller Steingrund mit farbigen Splittern als Trennleiste, Koralle und Signalblau als Splitterfarben. Bewusst eigen: kräftige, leicht verspielte Grotesk-Titel, "
        "10-px-Ecken wie geschliffene Fliesen, keine Schatten. Warum passend: Material aus dem Wohnraum, fröhlich, aber nicht kindlich."),
  fonts="Bricolage+Grotesque:wght@500;800&family=Figtree:wght@400;600;700",
  vars={"--bg":"#F5F2EF","--fg":"#1F1A17","--mute":"#6B625C","--ac":"#E2553F","--ac2":"#2E4BFF","--card":"#FFFFFF","--line":"#1F1A17","--tint":"#FBE1DB",
        "--onac":"#FFFFFF","--radius":"10px","--font":"'Figtree',system-ui,sans-serif","--font-head":"'Bricolage Grotesque',system-ui,sans-serif","--mono":"'Figtree',system-ui,sans-serif",
        "--hw":"800","--tt":"none","--bw":"1.5px","--sh":"none",
        "--deco":"radial-gradient(circle at 8% 50%,#E2553F 3px,transparent 3.5px),radial-gradient(circle at 23% 30%,#2E4BFF 2px,transparent 2.5px),radial-gradient(circle at 41% 70%,#1F1A17 2.5px,transparent 3px),radial-gradient(circle at 63% 40%,#E2553F 2px,transparent 2.5px),radial-gradient(circle at 82% 60%,#2E4BFF 3px,transparent 3.5px)"}),
 dict(key="delft", name="Delfter Fliese", marke="",
  inspiration="Blau-weiße Delfter Wandfliesen",
  text=("Übernommen von der Fliese: Kobalt auf Reinweiß, Fliesenraster als Hintergrund-Muster, Eck-Ornamente aus Viertelkreisen. Bewusst eigen: Young-Serif-Titel, sonst nüchterne Grotesk; nur eine Farbe. "
        "Warum passend: klassisch-wohnlich, sehr kontrastreich. Risiko: nah an Kobalt-Stilen anderer Apps (Register prüfen)."),
  fonts="Young+Serif&family=Manrope:wght@400;600;800",
  vars={"--bg":"#FFFFFF","--fg":"#0F1C4D","--mute":"#5A6488","--ac":"#1F3FA8","--ac2":"#1F3FA8","--card":"#F2F5FC","--line":"#1F3FA8","--tint":"#E3E9FB",
        "--onac":"#FFFFFF","--radius":"4px","--font":"'Manrope',system-ui,sans-serif","--font-head":"'Young Serif',Georgia,serif","--mono":"'Manrope',system-ui,sans-serif",
        "--hw":"400","--tt":"none","--bw":"1.5px","--sh":"none",
        "--deco":"linear-gradient(90deg,#1F3FA8 0 8px,transparent 8px 16px) left center/16px 8px repeat-x"}),
 dict(key="kork", name="Pinnwand", marke="",
  inspiration="Moodboard aus Kork mit Fotos, Klebeband und Stoffproben",
  text=("Übernommen vom Moodboard: Kork-Grund, Fotos als Abzüge mit weißem Rand, rosa Klebeband als Markierung, schwarze Prägeband-Etiketten. Bewusst eigen: Archivo Black für Etiketten, "
        "leichte Drehung nur bei Fotos. Warum passend: so sammeln Menschen Einrichtungsideen. Risiko: unruhig bei langen Listen (Kriterium A/B)."),
  fonts="Archivo+Black&family=Archivo:wght@400;600;700",
  vars={"--bg":"#C9B08C","--fg":"#161310","--mute":"#4D4236","--ac":"#161310","--ac2":"#FF4F7B","--card":"#FFFFFF","--line":"#161310","--tint":"#E5D6BE",
        "--onac":"#FFFFFF","--radius":"2px","--font":"'Archivo',system-ui,sans-serif","--font-head":"'Archivo Black',system-ui,sans-serif","--mono":"'Archivo',system-ui,sans-serif",
        "--hw":"400","--tt":"uppercase","--bw":"0px","--sh":"0 1px 0 rgba(0,0,0,.25)",
        "--deco":"linear-gradient(#FF4F7B,#FF4F7B) left center/64px 10px no-repeat"}),
]

# ---------------------------------------------------------------- Bausteine
def frame(inner, bg="var(--bg)", fg="var(--fg)", font="var(--font)"):
    return (f'<div style="width:390px;height:844px;position:relative;overflow:hidden;background:{bg};color:{fg};font:16px/1.35 {font};box-sizing:border-box">'
            f'<div style="display:flex;justify-content:space-between;padding:14px 28px 4px;font-weight:600;font-size:15px"><span>9:41</span><span>&#9679;&#9679;&#9679; &#9646;</span></div>{inner}</div>')
def head(t, size=34, extra=""):
    return f'<div style="font-family:var(--font-head);font-weight:var(--hw);text-transform:var(--tt);font-size:{size}px;line-height:1.05;letter-spacing:-.01em;{extra}">{t}</div>'
def mono(t, size=13, extra=""):
    return f'<span style="font-family:var(--mono);font-size:{size}px;letter-spacing:.02em;{extra}">{t}</span>'
def deco(m="8px 0 14px"): return f'<div style="height:8px;margin:{m};background:var(--deco)"></div>'
def label(t): return f'<div style="font-family:var(--mono);font-size:12.5px;letter-spacing:.08em;text-transform:uppercase;color:var(--mute)">{t}</div>'
def rule(): return '<div style="height:var(--bw);min-height:1px;background:var(--line);opacity:.9"></div>'

def photo(h=210, marks=(), r="0px", extra=""):
    """Raumfoto (naturnahe Farben, nicht vom Stil abhängig) mit nummerierten Markern."""
    mk = "".join(f'<g><rect x="{x-12}" y="{y-12}" width="24" height="24" fill="var(--ac)"/><text x="{x}" y="{y+5}" text-anchor="middle" font-family="IBM Plex Mono,monospace" font-size="13" font-weight="600" fill="var(--onac)">{n}</text></g>'
                 for n,(x,y) in marks)
    return (f'<svg viewBox="0 0 390 260" preserveAspectRatio="xMidYMid slice" style="display:block;width:100%;height:{h}px;border-radius:{r};{extra}">'
     '<rect width="390" height="260" fill="#D9D3CA"/><rect y="190" width="390" height="70" fill="#A88B6A"/>'
     '<rect x="250" y="28" width="96" height="120" fill="#EEF3F5"/><rect x="250" y="28" width="96" height="120" fill="none" stroke="#B8B0A4" stroke-width="5"/><line x1="298" y1="28" x2="298" y2="148" stroke="#B8B0A4" stroke-width="4"/>'
     '<rect x="236" y="20" width="16" height="170" fill="#CFC4B3"/><rect x="344" y="20" width="16" height="170" fill="#CFC4B3"/>'
     '<rect x="40" y="130" width="170" height="52" rx="8" fill="#7D8B86"/><rect x="34" y="112" width="182" height="34" rx="10" fill="#8E9C97"/><rect x="48" y="182" width="8" height="14" fill="#4A3B2C"/><rect x="194" y="182" width="8" height="14" fill="#4A3B2C"/>'
     '<rect x="92" y="200" width="110" height="14" rx="3" fill="#C9AE85"/><rect x="100" y="214" width="6" height="18" fill="#8C6E4A"/><rect x="188" y="214" width="6" height="18" fill="#8C6E4A"/>'
     '<rect x="60" y="40" width="60" height="44" fill="#F2EDE4" stroke="#6A5D4C" stroke-width="3"/><path d="M66 78 L84 58 L96 70 L104 62 L114 78 Z" fill="#B9A58A"/>'
     '<circle cx="30" cy="95" r="16" fill="#5F7A4E"/><circle cx="20" cy="110" r="13" fill="#6E8B5A"/><rect x="18" y="150" width="22" height="40" fill="#8C6E4A"/>'
     '<line x1="226" y1="80" x2="226" y2="190" stroke="#2C2C2C" stroke-width="3"/><path d="M212 70 h28 l-6 14 h-16z" fill="#EDE3CF"/>'
     f'{mk}</svg>')

def maßkette(pct, left, right, w=358):
    """Fortschritt als bemaßte Strecke (Maßkette)."""
    x = int(w*pct/100)
    return (f'<svg width="{w}" height="38" viewBox="0 0 {w} 38" style="display:block">'
            f'<line x1="0" y1="24" x2="{w}" y2="24" stroke="var(--line)" stroke-width="1"/>'
            f'<line x1="0" y1="24" x2="{x}" y2="24" stroke="var(--ac)" stroke-width="5"/>'
            f'<line x1="0.5" y1="16" x2="0.5" y2="32" stroke="var(--line)"/><line x1="{x}" y1="16" x2="{x}" y2="32" stroke="var(--ac)" stroke-width="2"/><line x1="{w-0.5}" y1="16" x2="{w-0.5}" y2="32" stroke="var(--line)"/>'
            f'<text x="2" y="11" font-family="IBM Plex Mono,monospace" font-size="12" fill="var(--fg)">{left}</text>'
            f'<text x="{w-2}" y="10" text-anchor="end" font-family="IBM Plex Mono,monospace" font-size="12" fill="var(--mute)">{right}</text></svg>')

def btn(t, extra=""):
    return f'<div style="background:var(--ac);color:var(--onac);font-weight:700;font-size:17px;padding:16px 18px;border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center;{extra}"><span>{t}</span>{mono("→",16)}</div>'

def bar_words(active=0, words=("Start","Räume","Plan","Profil")):
    tabs = "".join(f'<div style="padding:12px 0 8px;font-weight:{"800" if i==active else "500"};color:{"var(--fg)" if i==active else "var(--mute)"};border-top:{"3px solid var(--ac)" if i==active else "3px solid transparent"}">{w}</div>' for i,w in enumerate(words))
    return (f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bg);border-top:var(--bw) solid var(--line);display:flex;align-items:flex-start;padding:0 16px;gap:16px;font-size:15px">'
            f'{tabs}<div style="margin-left:auto;margin-top:10px;background:var(--ac);color:var(--onac);padding:10px 14px;font-weight:700;font-size:14px;border-radius:var(--radius)"><svg width="15" height="12" viewBox="0 0 15 12" style="vertical-align:-1px"><rect x=".75" y="2.25" width="13.5" height="9" fill="none" stroke="currentColor" stroke-width="1.5"/><circle cx="7.5" cy="6.75" r="2.4" fill="none" stroke="currentColor" stroke-width="1.5"/><rect x="4.5" y=".5" width="6" height="2" fill="currentColor"/></svg> Foto</div></div>')

STEPS = [("Wand hinter dem Sofa streichen, Sandstein","selbst","60–90 €",1),("Leinenvorhänge bis zum Boden","selbst","40–80 €",1),
         ("Flacher Couchtisch, helle Eiche","kaufen","150–300 €",1),("Zwei Stehleuchten, warmes Licht","kaufen","80–160 €",0),
         ("Teppich 200×300, Wollmix","kaufen","120–250 €",0),("Bilderleiste über dem Sofa","selbst","30–50 €",0),("Pflanze ans Fenster umstellen","selbst","0 €",0)]
STYLES = [("Japandi","#D8CBB8","#8C7B65","#3F3A34","Eiche hell · Leinen · Papierlampe"),("Skandinavisch","#F1EFEA","#C9D3DA","#5E6B73","Birke · Wolle · Weiß"),
          ("Mid-Century","#D99A4E","#3E6E73","#5B3A29","Teak · Senfgelb · Messing"),("Industrial","#9EA3A6","#4E4E4E","#B5603A","Stahl · Ziegel · Leder"),
          ("Landhaus","#EDE6D6","#9DB09A","#7A5C43","Kiefer · Karo · Keramik"),("Mediterran","#F3E3C3","#3B6FA0","#C46A3C","Putz · Terrakotta · Rattan")]
PAL = [("Sandstein","#D8CBB8"),("Leinen","#EDE6DA"),("Eiche","#B99772"),("Rauch","#7E7A74"),("Tinte","#2E2C2A")]

# Nachzeichnung Marktführer (Home AI): feste Farben, wird nie gebaut
ML = dict(bg="#FFFFFF", fg="#111111", font="-apple-system,'SF Pro Text',system-ui,sans-serif")
def ml_tabbar(on):
    labs = ["Werkzeuge","Erstellen","Entdecken","Profil"]
    return ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:#fff;border-top:1px solid #E5E5EA;display:flex;justify-content:space-around;padding-top:10px;font-size:11px;color:#8E8E93">'
            + "".join(f'<div style="text-align:center;{"color:#FF3B30;font-weight:600" if i==on else ""}"><div style="width:26px;height:26px;margin:0 auto 3px;border-radius:{"50%" if i==1 else "7px"};background:{"#FF3B30" if i in (on,1) else "#D1D1D6"}"></div>{l}</div>' for i,l in enumerate(labs)) + '</div>')
def ml_tile(t, h=150):
    return f'<div style="border-radius:16px;overflow:hidden;position:relative;height:{h}px;background:#ddd">{photo(h)}<div style="position:absolute;left:0;right:0;bottom:0;padding:10px;color:#fff;font-weight:700;background:linear-gradient(transparent,rgba(0,0,0,.6))">{t}</div></div>'

S = {}  # Bildschirm -> Liste von (kürzel, name, marke, text, html, eigene Bewertung A..F)

# ================================================================ Startseite
S["Startseite"] = [
 ("L","Werkzeug-Raster mit Bildkacheln","marktfuehrer","So macht es Home AI: Kopf mit PRO-Abzeichen, Weiche Innen/Außen/Garten, Raster aus Bildkacheln je Werkzeug, Leiste mit „Erstellen“ in der Mitte.",
  frame('<div style="padding:6px 16px"><div style="display:flex;justify-content:space-between;align-items:center"><b style="font-size:28px">Home AI</b><span style="background:#FF3B30;color:#fff;border-radius:12px;padding:3px 10px;font-size:13px;font-weight:700">PRO</span></div>'
        '<div style="display:flex;gap:8px;margin:12px 0;background:#F2F2F7;border-radius:10px;padding:3px">'+"".join(f'<div style="flex:1;text-align:center;padding:7px;border-radius:8px;{"background:#fff;font-weight:600" if i==0 else "color:#666"}">{t}</div>' for i,t in enumerate(["Innen","Außen","Garten"]))+'</div>'
        '<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">'+"".join(ml_tile(t,140) for t in ["Raum gestalten","Fassade","Wandfarbe","Möbel ersetzen","Objekt entfernen","Boden"])+'</div></div>'+ml_tabbar(0), **ML), None),
 ("P1","Raumblatt mit Maßkette","empfehlung","Statt Werkzeug-Raster das eigene Zimmer als Plan: Foto mit nummerierten Schritten, Fortschritt und Budget als Maßketten, darunter der nächste Schritt; Werkzeuge als Nummern-Verzeichnis.",
  frame('<div style="padding:4px 16px 0">'+label("Raum in Arbeit · Japandi")+head("Wohnzimmer",40,"margin-top:4px")+deco("10px 0 12px")+'</div>'
        +photo(196,[(1,(150,150)),(2,(300,90)),(3,(150,210)),(4,(226,70))])+
        '<div style="padding:12px 16px 0">'+maßkette(43,"3 / 7 SCHRITTE","43 %")+'<div style="height:6px"></div>'+maßkette(46,"410 € AUSGEGEBEN","VON 900 €")+
        '<div style="margin-top:12px;border:var(--bw) solid var(--line);padding:12px;display:flex;gap:12px;align-items:center;background:var(--card)"><div style="font-family:var(--mono);font-size:30px;font-weight:600;color:var(--ac)">04</div><div style="flex:1"><div style="font-weight:800">Zwei Stehleuchten, warmes Licht</div><div style="color:var(--mute);font-size:14px">kaufen · 80–160 €</div></div>'+mono("→",18)+'</div>'
        '<div style="margin-top:14px">'+label("Verzeichnis")+"".join(f'<div style="display:flex;gap:14px;padding:8px 0;border-bottom:1px solid var(--line)">{mono(n,13,"color:var(--mute)")}<span style="font-weight:600">{t}</span></div>' for n,t in [("01","Neuen Raum fotografieren"),("02","Fassade und Garten")])+
        '</div></div>'+bar_words(0)), dict(A=5,B=4,C=5,D=4,E=5,F=4)),
 ("V2","Werkbank: Kamera links, Räume rechts","","Zweispaltig: links ein hoher Aufnahme-Block, rechts die Räume als schmale Liste; schnell, aber auf kleinen iPhones eng.",
  frame('<div style="padding:4px 16px">'+head("Wohnidee",34)+deco()+'<div style="display:flex;gap:10px"><div style="flex:1.1;background:var(--ac);color:var(--onac);padding:16px;height:300px;display:flex;flex-direction:column;justify-content:space-between;border-radius:var(--radius)"><div style="font-weight:800;font-size:22px">Raum fotografieren</div>'+mono("Foto → Stil → Plan",12)+'</div>'
        '<div style="flex:1">'+"".join(f'<div style="border-bottom:1px solid var(--line);padding:9px 0"><b>{r}</b><div style="font-size:13px;color:var(--mute)">{s} · {p} %</div></div>' for r,s,p in [("Wohnzimmer","Japandi",43),("Schlafzimmer","Skandi",100),("Balkon","Mediterran",10),("Flur","–",0)])+'</div></div>'
        '<div style="margin-top:16px">'+maßkette(43,"WOHNZIMMER 3 / 7","43 %")+'</div></div>'+bar_words(0)), dict(A=4,B=3,C=4,D=3,E=4,F=3)),
 ("V3","Nur Verzeichnis","","Rein typografisch: alle Räume nummeriert wie ein Planverzeichnis; sehr eigen, aber ohne Bild fehlt die Lust aufs Gestalten.",
  frame('<div style="padding:4px 16px">'+head("Räume",40)+deco()+"".join(f'<div style="display:flex;gap:14px;align-items:baseline;padding:14px 0;border-bottom:var(--bw) solid var(--line)">{mono(n,14,"color:var(--ac)")}<div style="flex:1"><div style="font-size:22px;font-weight:800">{r}</div><div style="color:var(--mute);font-size:14px">{s}</div></div>{mono(p,14)}</div>' for n,r,s,p in [("01","Wohnzimmer","Japandi · nächster Schritt Stehleuchten","43 %"),("02","Schlafzimmer","Skandinavisch · fertig","100 %"),("03","Balkon","Mediterran","10 %"),("04","Fassade","noch kein Vorschlag","–")])+
        '<div style="margin-top:18px">'+btn("Neuen Raum fotografieren")+'</div></div>'+bar_words(0)), dict(A=4,B=5,C=4,D=3,E=5,F=5)),
 ("V4","Großes Foto, ein Knopf","","Das letzte Ergebnis groß als Foto, darunter nur ein breiter Knopf; ruhig, aber nah am Bild-zuerst-Prinzip des Marktführers.",
  frame(photo(520,[(1,(150,150)),(2,(300,90))])+'<div style="padding:14px 16px">'+head("Wohnzimmer",30)+'<div style="color:var(--mute);margin:4px 0 14px">Japandi · 3 von 7 Schritten</div>'+btn("Neuen Raum fotografieren")+'</div>'+bar_words(0)), dict(A=4,B=4,C=3,D=4,E=3,F=4)),
]

# ================================================================ Stil & Budget
def swatch(name, c1,c2,c3, mat, sel=False):
    return (f'<div style="display:flex;gap:12px;align-items:center;padding:9px 10px;border:{"2px solid var(--ac)" if sel else "var(--bw) solid var(--line)"};margin-bottom:-1px;background:{"var(--tint)" if sel else "var(--card)"}">'
            f'<div style="display:flex;height:38px;width:66px;flex:none">'+"".join(f'<i style="flex:1;background:{c}"></i>' for c in (c1,c2,c3))+'</div>'
            f'<div style="flex:1"><div style="font-weight:800">{name}</div><div style="font-size:13px;color:var(--mute)">{mat}</div></div>{mono("✓" if sel else "",16,"color:var(--ac)")}</div>')
S["Stil und Budget"] = [
 ("L","Assistent in vier Schritten","marktfuehrer","So macht es Home AI: Schritt 3 von 4, Stile als 3×3-Bildkacheln, je Schritt „Weiter“.",
  frame('<div style="padding:4px 16px"><div style="display:flex;justify-content:space-between;color:#666"><span>‹</span><b style="color:#111">Schritt 3 / 4</b><span>✕</span></div><div style="text-align:center;font-size:24px;font-weight:700;margin:14px 0">Stil wählen</div>'
        '<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px">'+"".join(f'<div><div style="border-radius:12px;overflow:hidden;{"outline:3px solid #FF3B30" if i==1 else ""}">{photo(96)}</div><div style="font-size:12px;text-align:center;margin-top:4px">{s[0]}</div></div>' for i,s in enumerate(STYLES+STYLES[:3]))+'</div>'
        '<div style="position:absolute;left:16px;right:16px;bottom:40px;background:#FF3B30;color:#fff;text-align:center;padding:16px;border-radius:14px;font-weight:700">Weiter</div></div>', **ML), None),
 ("P1","Materialtafel + Budget-Maßkette","empfehlung","Alles auf einem Bildschirm: Stile als Materialtafeln (drei Farben + Materialien statt Fantasiebild), Budget als Maßkette, ein Knopf – zwei Tipps statt vier Schritte.",
  frame('<div style="padding:4px 16px"><div style="display:flex;gap:12px;align-items:center">'+photo(64,extra="width:86px;flex:none")+'<div>'+label("Erkannt")+'<div style="font-weight:800">Wohnzimmer · 2 Fenster bleiben</div></div></div>'
        +head("Welcher Stil?",30,"margin-top:14px")+deco("8px 0 10px")+"".join(swatch(n,a,b,c,m,i==0) for i,(n,a,b,c,m) in enumerate(STYLES[:5]))+mono("+ 11 weitere Stile",13,"display:block;margin:8px 0 12px;color:var(--ac)")+
        label("Budget")+'<div style="display:flex;justify-content:space-between;margin:6px 0 2px">'+"".join(mono(t,13,"font-weight:600;"+("color:var(--ac)" if t=="1.000 €" else "")) for t in ["200 €","500 €","1.000 €","über 2.000 €"])+'</div>'+maßkette(66,"","")+
        '<div style="margin-top:14px">'+btn("Vorschlag erstellen")+'</div></div>'), dict(A=5,B=5,C=4,D=4,E=5,F=4)),
 ("V2","Stil-Wörter als Wolke","","Stilnamen als Wortwolke zum Antippen, Budget als Regler; schnell, aber ohne Farbe schwer vorstellbar.",
  frame('<div style="padding:4px 16px">'+head("Stil",34)+deco()+'<div style="display:flex;flex-wrap:wrap;gap:8px">'+"".join(f'<span style="border:var(--bw) solid var(--line);padding:8px 12px;border-radius:var(--radius);{"background:var(--ac);color:var(--onac)" if i==0 else ""};font-size:{[22,16,18,15,17,16,14,15][i%8]}px;font-weight:700">{s}</span>' for i,s in enumerate(["Japandi","Skandinavisch","Mid-Century","Industrial","Landhaus","Mediterran","Boho","Loft","Art déco","Küste","Minimal","Klassisch"]))+'</div>'
        '<div style="margin-top:28px">'+label("Budget")+'<div style="height:6px;background:var(--line);margin:16px 0;position:relative"><i style="position:absolute;left:60%;top:-9px;width:24px;height:24px;background:var(--ac);border-radius:var(--radius)"></i></div>'+mono("ca. 1.000 €",15)+'</div>'
        '<div style="position:absolute;left:16px;right:16px;bottom:40px">'+btn("Weiter zur Kamera")+'</div></div>'), dict(A=4,B=4,C=3,D=3,E=4,F=5)),
 ("V3","Eine Tafel nach der anderen","","Je Stil eine große Materialtafel zum Wischen; schön, aber Vergleichen kostet viele Wischer.",
  frame('<div style="padding:4px 16px">'+label("Stil 1 von 16")+head("Japandi",44,"margin:6px 0")+'<div style="display:flex;height:300px;margin:12px 0">'+"".join(f'<i style="flex:1;background:{c}"></i>' for c in ["#D8CBB8","#8C7B65","#3F3A34","#EDE6DA"])+'</div>'
        '<div style="color:var(--mute)">Eiche hell · Leinen · Papierlampe</div><div style="display:flex;gap:6px;margin:14px 0">'+"".join(f'<i style="width:{22 if i==0 else 8}px;height:8px;background:{"var(--ac)" if i==0 else "var(--line)"}"></i>' for i in range(8))+'</div>'+btn("Diesen Stil nehmen")+'</div>'), dict(A=3,B=4,C=4,D=3,E=4,F=4)),
 ("V4","Vorher/Nachher-Leiste","","Stile als Leiste über dem eigenen Foto, das sich je Stil einfärbt; anschaulich, braucht aber ein Vorschaubild je Stil.",
  frame(photo(470)+'<div style="padding:12px 16px"><div style="display:flex;gap:8px;overflow:hidden">'+"".join(f'<div style="flex:none;width:96px;border:{"2px solid var(--ac)" if i==0 else "var(--bw) solid var(--line)"};padding:6px;background:var(--card)"><div style="display:flex;height:22px">'+"".join(f'<i style="flex:1;background:{c}"></i>' for c in s[1:4])+f'</div><div style="font-size:13px;font-weight:700;margin-top:4px">{s[0]}</div></div>' for i,s in enumerate(STYLES[:4]))+'</div>'
        '<div style="margin:14px 0">'+maßkette(66,"BUDGET","1.000 €")+'</div>'+btn("Vorschlag erstellen")+'</div>'), dict(A=4,B=4,C=3,D=4,E=4,F=3)),
]

# ================================================================ Ergebnis
def steps_table(n=5, check=False):
    rows = "".join(f'<div style="display:flex;gap:10px;padding:9px 0;border-bottom:1px solid var(--line);align-items:baseline">{mono(f"{i+1:02d}",13,"color:var(--ac);font-weight:600")}<div style="flex:1"><div style="font-weight:700;font-size:15px">{a}</div><div style="font-size:12px;color:var(--mute)">{b}</div></div>{mono(c,13)}</div>' for i,(a,b,c,d) in enumerate(STEPS[:n]))
    return rows
S["Ergebnis"] = [
 ("L","Großes neues Bild","marktfuehrer","So macht es Home AI: das erzeugte Bild bildschirmfüllend, Vorher/Nachher-Schieber, Chips „Neu erstellen“, „Stil ändern“, Speichern/Teilen; keine Liste, keine Preise.",
  frame(f'<div style="position:relative">{photo(600)}<div style="position:absolute;left:50%;top:0;bottom:0;width:3px;background:#fff"></div><div style="position:absolute;left:calc(50% - 18px);top:280px;width:36px;height:36px;border-radius:50%;background:#fff"></div></div>'
        '<div style="padding:12px 16px;display:flex;gap:8px">'+"".join(f'<span style="background:#F2F2F7;border-radius:16px;padding:8px 12px;font-size:14px">{t}</span>' for t in ["Neu erstellen","Stil ändern","Teilen"])+'</div><div style="margin:8px 16px;background:#FF3B30;color:#fff;text-align:center;padding:16px;border-radius:14px;font-weight:700">Speichern</div>', **ML), None),
 ("P1","Kostenaufstellung mit Farbkarte","empfehlung","Der echte Raum mit nummerierten Stellen, die Farbkarte als fünf benannte Streifen, darunter jeder Schritt mit Preis und eine ehrliche Summe als Spanne – das fehlt beim Marktführer.",
  frame('<div style="padding:4px 16px">'+label("Vorschlag · Japandi")+head("Ruhig, helles Holz",30,"margin:4px 0 10px")+'</div>'+photo(170,[(1,(140,90)),(2,(300,60)),(3,(150,180)),(4,(226,70)),(5,(330,180))])+
        '<div style="padding:10px 16px"><div style="display:flex;height:54px">'+"".join(f'<div style="flex:1;background:{c};position:relative"><span style="position:absolute;left:4px;bottom:-18px;font-size:10px;font-family:var(--mono);color:var(--fg)">{n}</span></div>' for n,c in PAL)+'</div>'
        '<div style="height:22px"></div>'+steps_table(5)+'<div style="display:flex;justify-content:space-between;padding:10px 0 0;border-top:3px double var(--line);margin-top:2px"><b>Summe (Schätzung)</b>'+mono("ca. 450–880 €",15,"font-weight:600")+'</div>'
        '<div style="font-size:12.5px;color:var(--mute);margin-top:4px">Geschätzte Spannen, keine Angebote.</div><div style="margin-top:10px">'+btn("In den Fahrplan übernehmen")+'</div></div>'), dict(A=5,B=4,C=5,D=3,E=5,F=4)),
 ("V2","Titelbild mit Stilname","","Foto wie ein Magazin-Titel mit großem Stilnamen, darunter Farben und Liste; schön, aber die Liste rutscht nach unten.",
  frame(f'<div style="position:relative">{photo(380)}<div style="position:absolute;left:16px;bottom:14px;color:#fff">{head("Japandi",54)}</div></div><div style="padding:12px 16px"><div style="display:flex;height:22px;margin-bottom:10px">'+"".join(f'<i style="flex:1;background:{c}"></i>' for n,c in PAL)+'</div>'+steps_table(3)+'</div>'), dict(A=3,B=4,C=4,D=4,E=3,F=4)),
 ("V3","Nur Schrittliste","","Keine Bilder, nur die nummerierte Liste mit Preisen; am schnellsten zu lesen, aber ohne Raumbezug wenig anschaulich.",
  frame('<div style="padding:4px 16px">'+head("Ihr Plan",36)+deco()+steps_table(7)+'<div style="display:flex;justify-content:space-between;padding-top:10px"><b>Summe</b>'+mono("ca. 480–930 €",15)+'</div></div>'), dict(A=4,B=5,C=5,D=2,E=4,F=5)),
 ("V4","Vorher | Nachher als Text","","Links das Foto, rechts was bleibt und was neu kommt; ehrlich, aber auf schmalen iPhones gedrängt.",
  frame('<div style="padding:4px 16px">'+head("Was bleibt, was kommt",28)+deco()+'<div style="display:flex;gap:10px">'+photo(240,extra="width:50%")+'<div style="flex:1;font-size:14px">'+label("Bleibt")+'<div>2 Fenster, Sofa, Boden</div><div style="height:10px"></div>'+label("Neu")+'<div>Wandfarbe, Vorhänge, Tisch, Licht, Teppich</div></div></div><div style="height:12px"></div>'+steps_table(4)+'</div>'), dict(A=4,B=3,C=5,D=3,E=4,F=3)),
]

# ================================================================ Menüleiste
def mini_body():
    return '<div style="padding:4px 16px">'+head("Räume",34)+deco()+"".join(f'<div style="padding:12px 0;border-bottom:1px solid var(--line)"><b>{r}</b></div>' for r in ["Wohnzimmer","Schlafzimmer","Balkon"])+'</div>'
S["Menüleiste"] = [
 ("L","Vier Reiter, Erstellen in der Mitte","marktfuehrer","So macht es Home AI: Leiste mit Symbol + Wort, „Erstellen“ als runder Knopf in der Mitte.",
  frame('<div style="padding:4px 16px"><b style="font-size:28px">Entdecken</b></div>'+ml_tabbar(1), **ML), None),
 ("P1","Wörter mit Strich + Aufnahme-Block","empfehlung","Nur drei Wörter, der aktive Reiter fett mit Strich oben; die Kamera ist ein eigener eckiger Block rechts, nicht der Kreis in der Mitte.",
  frame(mini_body()+bar_words(1)), dict(A=5,B=5,C=4,D=4,E=5,F=4)),
 ("V2","Schwebende Pille","","Schwebende Pille mit Symbolen; modern, aber ein häufiges Standardmuster.",
  frame(mini_body()+'<div style="position:absolute;left:40px;right:40px;bottom:30px;height:58px;border-radius:29px;background:var(--fg);display:flex;justify-content:space-around;align-items:center;color:var(--bg);font-weight:700">'+"".join(f'<span style="{"color:var(--ac)" if i==0 else ""}">{w}</span>' for i,w in enumerate(["Räume","+","Plan","Profil"]))+'</div>'), dict(A=4,B=4,C=4,D=4,E=2,F=4)),
 ("V3","Nur Symbole","","Vier eigene Plan-Symbole ohne Wörter; spart Platz, ist für Ältere schwerer.",
  frame(mini_body()+'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;border-top:var(--bw) solid var(--line);display:flex;justify-content:space-around;padding-top:14px">'+"".join(f'<div style="width:28px;height:28px;border:2px solid {"var(--ac)" if i==0 else "var(--mute)"}"></div>' for i in range(4))+'</div>'), dict(A=3,B=3,C=4,D=3,E=4,F=4)),
 ("V4","Reiter oben","","Reiter als Wortleiste oben unter dem Titel; ungewohnt auf dem iPhone.",
  frame('<div style="padding:4px 16px;display:flex;gap:18px;font-weight:700">'+"".join(f'<span style="{"border-bottom:3px solid var(--ac)" if i==0 else "color:var(--mute)"};padding-bottom:6px">{w}</span>' for i,w in enumerate(["Räume","Plan","Profil"]))+'</div>'+mini_body()), dict(A=3,B=4,C=4,D=2,E=4,F=4)),
]

# ================================================================ Meine Räume
ROOMS=[("01","Wohnzimmer","Japandi · 3 / 7 erledigt",43,"410 / 900 €"),("02","Schlafzimmer","Skandinavisch · 7 / 7 erledigt · 20 € über Budget",100,"620 / 600 €"),("03","Balkon","Mediterran",10,"20 / 300 €"),("04","Fassade","–",0,"–")]
S["Meine Räume"] = [
 ("L","Galerie der Bilder","marktfuehrer","So macht es Home AI: Galerie aller erzeugten Bilder im Raster, ohne Fortschritt oder Plan.",
  frame('<div style="padding:4px 16px"><b style="font-size:28px">Meine Designs</b><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:12px">'+"".join(ml_tile("",170) for _ in range(6))+'</div></div>'+ml_tabbar(3), **ML), None),
 ("P1","Raumbuch-Tabelle","empfehlung","Wie das Raumbuch eines Architekten: je Raum Nummer, Stil, Maßkette und Budget in einer Zeile – vier Räume auf einen Blick statt Bildergalerie.",
  frame('<div style="padding:4px 16px">'+head("Raumbuch",40)+deco()+"".join(f'<div style="padding:12px 0;border-bottom:var(--bw) solid var(--line)"><div style="display:flex;gap:12px;align-items:baseline">{mono(n,13,"color:var(--ac);font-weight:600")}<b style="font-size:19px;flex:1">{r}</b>{mono(b,12,"color:var(--mute)")}</div><div style="font-size:13px;color:var(--mute);margin:2px 0 6px 34px">{s}</div><div style="margin-left:34px">{maßkette(p,"",f"{p} %",320)}</div></div>' for n,r,s,p,b in ROOMS)+
        '</div>'+bar_words(1)), dict(A=5,B=5,C=5,D=3,E=5,F=5)),
 ("V2","Fotokarten","","Je Raum ein Foto mit Fortschritt darunter; vertraut, aber nur zwei Räume pro Bildschirm.",
  frame('<div style="padding:4px 16px">'+head("Räume",34)+deco()+"".join(f'<div style="margin-bottom:12px">{photo(150)}<div style="display:flex;justify-content:space-between;padding:6px 0"><b>{r}</b>{mono(str(p)+" %",13)}</div></div>' for n,r,s,p,b in ROOMS[:3])+'</div>'+bar_words(1)), dict(A=3,B=4,C=4,D=4,E=3,F=4)),
 ("V3","Wohnungsplan","","Die Wohnung als Grundriss-Skizze, Räume nach Fortschritt eingefärbt; sehr eigen, braucht aber einen Grundriss vom Nutzer.",
  frame('<div style="padding:4px 16px">'+head("Wohnung",34)+deco()+'<svg viewBox="0 0 358 300" style="width:100%"><rect x="2" y="2" width="200" height="160" fill="var(--tint)" stroke="var(--line)" stroke-width="2"/><rect x="202" y="2" width="154" height="160" fill="var(--ac)" stroke="var(--line)" stroke-width="2"/><rect x="2" y="162" width="120" height="136" fill="var(--card)" stroke="var(--line)" stroke-width="2"/><rect x="122" y="162" width="234" height="136" fill="var(--card)" stroke="var(--line)" stroke-width="2"/>'
        '<text x="14" y="30" font-size="15" font-weight="700" fill="var(--fg)">Wohnzimmer 43 %</text><text x="214" y="30" font-size="15" font-weight="700" fill="var(--onac)">Schlafen 100 %</text><text x="14" y="190" font-size="15" font-weight="700" fill="var(--fg)">Bad</text><text x="134" y="190" font-size="15" font-weight="700" fill="var(--fg)">Küche</text></svg></div>'+bar_words(1)), dict(A=3,B=4,C=3,D=2,E=5,F=2)),
 ("V4","Zeitachse","","Räume nach letzter Änderung auf einer Zeitachse; gut für Verlauf, schlecht zum Weitermachen.",
  frame('<div style="padding:4px 16px">'+head("Verlauf",34)+deco()+"".join(f'<div style="display:flex;gap:14px;padding:10px 0"><div style="width:2px;background:var(--line)"></div><div>{mono(d,12,"color:var(--mute)")}<div style="font-weight:800;font-size:18px">{r}</div><div style="font-size:13px;color:var(--mute)">{s}</div></div></div>' for d,r,s in [("12. DEZ.","Wohnzimmer","Japandi · 3 / 7"),("8. DEZ.","Schlafzimmer","fertig"),("2. DEZ.","Balkon","Mediterran"),("28. NOV.","Fassade","nur Foto")])+'</div>'+bar_words(1)), dict(A=3,B=4,C=4,D=3,E=4,F=5)),
]

# ================================================================ Fahrplan
def gantt():
    rows = [("Wand streichen",0,1,1),("Vorhänge",0,1,1),("Couchtisch",1,2,1),("Stehleuchten",1,3,0),("Teppich",2,3,0),("Bilderleiste",3,4,0)]
    W=60
    g = '<div style="display:flex;margin-left:110px">'+"".join(f'<div style="width:{W}px;font-family:var(--mono);font-size:12px;color:var(--mute)">WO {i+1}</div>' for i in range(4))+'</div>'
    for t,a,b,done in rows:
        g += f'<div style="display:flex;align-items:center;height:30px;border-bottom:1px solid var(--line)"><div style="width:110px;font-size:13px;{"text-decoration:line-through;color:var(--mute)" if done else "font-weight:600"}">{t}</div><div style="position:relative;width:{4*W}px;height:30px;background:repeating-linear-gradient(90deg,transparent 0 {W-1}px,var(--line) {W-1}px {W}px)"><i style="position:absolute;top:9px;height:12px;left:{a*W+2}px;width:{(b-a)*W-4}px;background:{"var(--mute)" if done else "var(--ac)"}"></i></div></div>'
    return g
S["Fahrplan"] = [
 ("L","Kein Plan: Speichern oder Teilen","marktfuehrer","So macht es Home AI: nach dem Bild nur Speichern, Teilen oder Neu erstellen; die Umsetzung bleibt dem Nutzer überlassen.",
  frame('<div style="padding:4px 16px"><b style="font-size:28px">Fertig!</b><div style="margin-top:12px;border-radius:16px;overflow:hidden">'+photo(420)+'</div>'+"".join(f'<div style="margin-top:10px;background:{"#FF3B30;color:#fff" if i==0 else "#F2F2F7"};text-align:center;padding:14px;border-radius:14px;font-weight:600">{t}</div>' for i,t in enumerate(["In Fotos sichern","Teilen","Neu erstellen"]))+'</div>', **ML), None),
 ("P1","Bauzeitenplan","empfehlung","Oben groß der nächste Schritt mit einem Knopf „Erledigt“, darunter ein Bauzeitenplan nach Wochen (Balken je Schritt) und das Budget als Maßkette – wie auf der Baustelle, nicht wie eine Abhakliste.",
  frame('<div style="padding:4px 16px">'+label("Wohnzimmer · Fahrplan")+head("Als Nächstes",34,"margin:4px 0")+deco("6px 0 10px")+
        '<div style="border:2px solid var(--ac);padding:12px;background:var(--card)"><div style="display:flex;gap:10px;align-items:baseline">'+mono("04",28,"color:var(--ac);font-weight:600")+'<div style="flex:1"><b style="font-size:19px">Zwei Stehleuchten, warmes Licht</b><div style="font-size:13px;color:var(--mute)">kaufen · 80–160 € · ca. 1 Stunde</div></div></div><div style="margin-top:10px">'+btn("Erledigt")+'</div></div>'
        '<div style="margin:16px 0 6px">'+label("Wochenplan")+'</div>'+gantt()+'<div style="margin-top:14px">'+maßkette(46,"BUDGET 410 €","VON 900 €")+'</div></div>'+bar_words(2)), dict(A=5,B=4,C=5,D=4,E=5,F=4)),
 ("V2","Abhakliste","","Eine Liste zum Abhaken mit Kästchen; bewährt, aber das häufigste Standardmuster.",
  frame('<div style="padding:4px 16px">'+head("Fahrplan",34)+deco()+"".join(f'<div style="display:flex;gap:12px;padding:11px 0;border-bottom:1px solid var(--line)"><span style="width:20px;height:20px;border:2px solid var(--fg);background:{"var(--fg)" if d else "transparent"}"></span><span style="flex:1;{"text-decoration:line-through;color:var(--mute)" if d else ""}">{a}</span>{mono(c,12)}</div>' for a,b,c,d in STEPS)+'</div>'+bar_words(2)), dict(A=4,B=5,C=4,D=4,E=2,F=5)),
 ("V3","Drei Spalten","","Offen · Läuft · Fertig als drei Spalten; übersichtlich am Tablet, zu eng am iPhone.",
  frame('<div style="padding:4px 16px">'+head("Fahrplan",34)+deco()+'<div style="display:flex;gap:6px">'+"".join(f'<div style="flex:1">{label(t)}'+"".join(f'<div style="border:var(--bw) solid var(--line);padding:6px;margin-top:6px;font-size:12px;background:var(--card)">{x}</div>' for x in xs)+'</div>' for t,xs in [("Offen",["Teppich","Bilderleiste","Pflanze"]),("Läuft",["Stehleuchten"]),("Fertig",["Wand","Vorhänge","Tisch"])])+'</div></div>'+bar_words(2)), dict(A=3,B=3,C=4,D=3,E=4,F=2)),
 ("V4","Senkrechte Zeitleiste","","Schritte als senkrechte Linie mit Nachher-Foto als Ziel; ruhig, der nächste Schritt hebt sich wenig ab.",
  frame('<div style="padding:4px 16px">'+head("Fahrplan",34)+deco()+"".join(f'<div style="display:flex;gap:12px"><div style="display:flex;flex-direction:column;align-items:center"><i style="width:12px;height:12px;background:{"var(--ac)" if d else "var(--bg)"};border:2px solid var(--ac)"></i><i style="flex:1;width:2px;background:var(--line)"></i></div><div style="padding-bottom:12px"><b>{a}</b><div style="font-size:12px;color:var(--mute)">{c}</div></div></div>' for a,b,c,d in STEPS[:6])+'</div>'+bar_words(2)), dict(A=4,B=4,C=4,D=4,E=3,F=4)),
]

# ================================================================ Profil
S["Profil"] = [
 ("L","PRO-Banner + Einstellungsliste","marktfuehrer","So macht es Home AI: großes PRO-Werbebanner oben, darunter die übliche Einstellungsliste.",
  frame('<div style="padding:4px 16px"><b style="font-size:28px">Einstellungen</b><div style="margin:12px 0;border-radius:16px;padding:18px;background:#FF3B30;color:#fff"><b style="font-size:20px">Home AI PRO</b><div>Unbegrenzt erstellen – jetzt testen</div></div>'+"".join(f'<div style="padding:13px 0;border-bottom:1px solid #E5E5EA;display:flex;justify-content:space-between"><span>{t}</span><span style="color:#C7C7CC">›</span></div>' for t in ["Sprache","Käufe wiederherstellen","Bewerten","Datenschutz","Nutzungsbedingungen"])+'</div>'+ml_tabbar(3), **ML), None),
 ("P1","Datenblatt","empfehlung","Oben ehrlich, was das Foto verlässt und was auf dem iPhone bleibt; Gratis-Vorschläge als drei Kästchen; Sprache sichtbar; Abo ohne Werbebanner.",
  frame('<div style="padding:4px 16px">'+head("Profil",40)+deco()+label("Was wird übertragen?")+
        "".join(f'<div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:1px solid var(--line);font-size:15px"><span>{a}</span>{mono(b,12,"color:var(--mute)")}</div>' for a,b in [("Raumfoto","→ KI-Auswertung, danach gelöscht"),("Stil und Budget","→ Auswertung"),("Ihre Räume und Pläne","bleiben auf dem iPhone")])+
        '<div style="margin-top:16px">'+label("Gratis-Vorschläge")+'<div style="display:flex;gap:8px;align-items:center;margin-top:8px">'+"".join(f'<i style="width:30px;height:30px;border:2px solid var(--fg);background:{"var(--fg)" if i<1 else "transparent"}"></i>' for i in range(3))+mono("2 von 3 übrig",14,"margin-left:8px")+'</div></div>'
        '<div style="margin-top:16px">'+"".join(f'<div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:1px solid var(--line)"><span>{a}</span>{mono(b,13,"color:var(--mute)")}</div>' for a,b in [("Sprache","Deutsch →"),("Abo","Jahr 29,99 € →"),("Käufe wiederherstellen","→"),("Hilfe und Datenschutz","→")])+'</div></div>'+bar_words(3)), dict(A=4,B=5,C=5,D=4,E=5,F=5)),
 ("V2","Abo-Karte zuerst","","Ehrliche Abo-Karte mit Restzahl oben, dann Einstellungen; klar, aber das Abo steht vor dem Datenschutz.",
  frame('<div style="padding:4px 16px">'+head("Profil",34)+deco()+'<div style="border:2px solid var(--ac);padding:14px"><b style="font-size:19px">2 von 3 Gratis-Vorschlägen übrig</b><div style="color:var(--mute);font-size:14px">Danach Jahr 29,99 € oder Monat 5,99 €, jederzeit kündbar.</div></div>'+"".join(f'<div style="padding:12px 0;border-bottom:1px solid var(--line)">{t}</div>' for t in ["Sprache · Deutsch","Datenschutz","Käufe wiederherstellen","Hilfe"])+'</div>'+bar_words(3)), dict(A=4,B=4,C=4,D=4,E=4,F=5)),
 ("V3","Sprache groß","","Sprachauswahl als große Liste ausgeklappt; gut als Unterseite, nicht als Profil.",
  frame('<div style="padding:4px 16px">'+head("Sprache",34)+deco()+"".join(f'<div style="padding:12px 0;border-bottom:1px solid var(--line);display:flex;justify-content:space-between"><span style="{"font-weight:800" if i==0 else ""}">{t}</span>{mono("✓" if i==0 else "",14,"color:var(--ac)")}</div>' for i,t in enumerate(["Deutsch","English","Français","Español","Italiano","Português","Nederlands","Polski"]))+'</div>'+bar_words(3)), dict(A=3,B=5,C=3,D=3,E=3,F=5)),
 ("V4","Ausweis-Karte","","Profil als Karte mit Wohnungs-Steckbrief (Räume, Stil, Budget); persönlich, aber ohne Nutzen für Einstellungen.",
  frame('<div style="padding:4px 16px">'+head("Ihre Wohnung",34)+deco()+'<div style="border:var(--bw) solid var(--line);padding:14px;background:var(--card)">'+"".join(f'<div style="display:flex;justify-content:space-between;padding:6px 0">{label(a)}<b>{b}</b></div>' for a,b in [("Räume","4"),("Lieblingsstil","Japandi"),("Budget gesamt","1.800 €"),("Erledigt","9 Schritte")])+'</div>'+"".join(f'<div style="padding:12px 0;border-bottom:1px solid var(--line)">{t}</div>' for t in ["Sprache · Deutsch","Abo","Datenschutz"])+'</div>'+bar_words(3)), dict(A=3,B=4,C=4,D=3,E=4,F=4)),
]

# ---------------- Runde 2 (Astra-Abstimmung): Zusammenführungen
S["Startseite"].append(("M","Raumverzeichnis mit aktivem Raum","","Runde 2: Verzeichnis aller Räume (Astra-Wahl V3), der aktive Raum oben hervorgehoben mit kleinem Foto, Maßkette und nächstem Schritt (aus P1); Erststart mit Beispielplan.",
  frame('<div style="padding:4px 16px">'+head("Weiterarbeiten",40)+deco()+'<div style="border:2px solid var(--ac);background:var(--card);padding:12px"><div style="display:flex;gap:12px">'+photo(84,extra="width:112px;flex:none")+'<div style="flex:1">'+label("In Arbeit · Japandi")+'<div style="font-size:22px;font-weight:800">Wohnzimmer</div><div style="font-size:14px;color:var(--mute)">3 / 7 erledigt · ca. 410 € von 900 €</div></div></div><div style="margin-top:10px;display:flex;gap:10px;align-items:baseline">'+label("Als Nächstes")+mono("04",22,"color:var(--ac);font-weight:600")+'<b style="flex:1">Zwei Stehleuchten, warmes Licht</b>'+mono("80–160 €",13)+'</div></div>'
  +"".join(f'<div style="display:flex;gap:14px;align-items:baseline;padding:14px 0;border-bottom:var(--bw) solid var(--line)">{mono(n,14,"color:var(--ac)")}<div style="flex:1"><div style="font-size:20px;font-weight:800">{r}</div><div style="color:var(--mute);font-size:14px">{t}</div></div></div>' for n,r,t in [("02","Schlafzimmer","Skandinavisch · fertig"),("03","Balkon","Mediterran · 1 / 5 erledigt"),("04","Fassade","noch kein Vorschlag")])+
  '<div style="margin-top:16px">'+btn("Neuen Raum fotografieren")+'</div></div>'+bar_words(0)), dict(A=5,B=5,C=5,D=4,E=4,F=5)))
S["Fahrplan"].append(("M","Als Nächstes + Abhakliste","","Runde 2: oben groß der nächste Schritt mit „Erledigt“ (aus P1), darunter die Abhakliste (Astra-Wahl V2), Erledigtes eingeklappt; tatsächliche Ausgabe beim Abhaken optional.",
  frame('<div style="padding:4px 16px">'+label("Wohnzimmer · Fahrplan")+head("Als Nächstes",34,"margin:4px 0")+deco("6px 0 10px")+
  '<div style="border:2px solid var(--ac);padding:12px;background:var(--card)"><div style="display:flex;gap:10px;align-items:baseline">'+mono("04",28,"color:var(--ac);font-weight:600")+'<div style="flex:1"><b style="font-size:19px">Zwei Stehleuchten, warmes Licht</b><div style="font-size:14px;color:var(--mute)">kaufen · geschätzt 80–160 €</div></div></div><div style="margin-top:10px">'+btn("Erledigt")+'</div><div style="font-size:13px;color:var(--mute);margin-top:6px">Danach optional: tatsächlich ausgegeben</div></div>'
  '<div style="margin:16px 0 4px">'+label("Danach")+'</div>'+"".join(f'<div style="display:flex;gap:12px;padding:11px 0;border-bottom:1px solid var(--line)"><span style="width:20px;height:20px;border:2px solid var(--fg);flex:none"></span><span style="flex:1">{a}</span>{mono(c,13)}</div>' for a,b,c,d in STEPS[4:])+
  '<div style="display:flex;justify-content:space-between;padding:12px 0;color:var(--mute)"><span>3 erledigt</span>'+mono("anzeigen ↓",13)+'</div>'+maßkette(46,"GESCHÄTZT FÜR ERLEDIGTES 410 €","VON 900 €")+'</div>'+bar_words(2)), dict(A=5,B=5,C=5,D=5,E=4,F=5)))

GEW = dict(A=25,B=20,C=15,D=10,E=20,F=10)
def summe(b): return round(sum(b[k]*GEW[k] for k in GEW)/100, 2)

# ---------------------------------------------------------------- Ausgabe
fonts_link = '<link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=' + "&family=".join(s["fonts"] for s in STILE) + '&display=swap" rel="stylesheet">'
var_list = []
for scr, vs in S.items():
    for k, name, marke, text, h, bew in vs:
        var_list.append(dict(bildschirm=scr, kuerzel=k, name=name, marke=marke, text=text, html=h, bewertung_claude=bew))
(OUT/"varianten.json").write_text(json.dumps(dict(stile=STILE, varianten=var_list), ensure_ascii=False, indent=1))

def css_vars(st): return ";".join(f"{k}:{v}" for k,v in st["vars"].items())
page = ['<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">',
        '<title>Wohnidee Entwürfe 4</title>', fonts_link,
        '<style>body{margin:0;background:#E9E9E6;font-family:system-ui,sans-serif;color:#111}.wrap{padding:16px}.row{display:flex;gap:18px;overflow-x:auto;padding-bottom:12px}'
        '.cell{flex:none;width:390px}.cell p{font-size:14px;margin:6px 0 0}.tag{display:inline-block;font-size:12px;font-weight:700;padding:2px 8px;margin-right:6px;background:#111;color:#fff}'
        '.styles button{margin:0 8px 8px 0;padding:8px 12px;border:1px solid #111;background:#fff;cursor:pointer}.styles button.on{background:#111;color:#fff}'
        '@media(prefers-color-scheme:dark){body{background:#1b1b1b;color:#eee}}</style></head><body><div class="wrap">',
        '<h1>Wohnidee · Entwürfe Fassung 4</h1><p>Grundstil wählen färbt alle eigenen Varianten um. Die erste Variante je Bildschirm zeigt, wie es der Marktführer (Home AI) macht – sie wird nie gebaut.</p><div class="styles">']
for s in STILE:
    page.append(f'<button data-k="{s["key"]}" class="{"on" if s["marke"] else ""}" onclick="setS(\'{s["key"]}\')">{s["name"]}{" · Empfehlung" if s["marke"] else ""}</button>')
page.append('</div><p id="stiltext"></p>')
for scr, vs in S.items():
    page.append(f'<h2>{scr}</h2><div class="row">')
    for k, name, marke, text, h, bew in vs:
        tag = '<span class="tag">So macht es der Marktführer</span>' if marke=="marktfuehrer" else ('<span class="tag" style="background:#2B3BE8">Empfehlung</span>' if marke=="empfehlung" else "")
        sc = f' · Punkte {summe(bew)}' if bew else ''
        page.append(f'<div class="cell"><div class="v" style="transform-origin:0 0">{h}</div><p>{tag}<b>{H.escape(name)}</b>{sc}</p><p>{H.escape(text)}</p></div>')
    page.append('</div>')
js = "const ST=" + json.dumps({s["key"]:dict(v=s["vars"],t=s["text"],n=s["name"]) for s in STILE}, ensure_ascii=False) + ";"
js += "function setS(k){const s=ST[k];document.querySelectorAll('.v').forEach(e=>{for(const[a,b] of Object.entries(s.v))e.style.setProperty(a,b)});document.querySelectorAll('.styles button').forEach(b=>b.classList.toggle('on',b.dataset.k==k));document.getElementById('stiltext').textContent=s.n+': '+s.t;}"
js += "let k0='grundriss';try{const u=new URLSearchParams(location.search).get('stil');if(u&&ST[u])k0=u}catch(e){}setS(k0);"
page.append(f'</div><script>{js}</script></body></html>')
(OUT/"auswahl.html").write_text("\n".join(page))
print("Varianten:", len(var_list))
