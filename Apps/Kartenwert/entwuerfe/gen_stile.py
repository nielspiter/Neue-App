#!/usr/bin/env python3
"""Erzeugt kartenwert-entwuerfe.json (5 Grundstile x 7 Bildschirme x 5 Varianten) nach koordination/SOLL.md 15:40-18:15.
Alle Farben/Schriften/Radien nur ueber CSS-Variablen. Aufruf: python3 gen_stile.py"""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))
G = "https://fonts.googleapis.com/css2?family="

def link(fam):
    return f'<link href="{G}{fam}&display=swap" rel="stylesheet">'

# ---------------------------------------------------------------- Grundstile
STILE = [
 {"name": "Grading-Etikett",
  "inspiration": "Etikett im Grading-Slab (versiegelte Kunststoffhülle bewerteter Karten und Münzen) mit Strichcode und Prüfnummer",
  "text": "Übernommen vom Slab-Etikett: Schwarz auf Weiß in einem gerahmten Etikett, Strichcode-Leiste unter Titeln, Prüfnummer-Gefühl durch schmale Großbuchstaben, ein einziges Signalrot für Handlungen. Bewusst eigen: kein Notenfeld (wir geben nie eine Note), stattdessen Wertband mit Spanne und Urteil-Stempel; acrylgrauer Grund statt Weiß. Warum passend: Sammler kennen das Etikett als Zeichen für geprüft und ehrlich, schwarze Schrift auf Weiß ist auf Flohmarkt und Börse bei jedem Licht lesbar, gilt für Karten und Münzen gleich. Klar anders als die dunklen Oberflächen der Marktführer und als alle Register-Stile (Rot nur bei Streckenbuch mit Schreibmaschine).",
  "fonts": link("Sofia+Sans:wght@400;500;700&family=Sofia+Sans+Extra+Condensed:wght@700;800"),
  "vars": {"--bg": "#E6E9ED", "--fg": "#111317", "--mute": "#50565F", "--ac": "#C8102E", "--ac2": "#1E3A8A",
           "--card": "#FFFFFF", "--line": "#111317", "--radius": "3px",
           "--font": "'Sofia Sans', 'Arial Narrow', sans-serif", "--font-head": "'Sofia Sans Extra Condensed', 'Arial Narrow', sans-serif",
           "--onac": "#FFFFFF", "--hw": "800", "--hs": "normal", "--tt": "uppercase", "--ls": ".03em", "--bw": "1.5px", "--sh": "none",
           "--round": "3px", "--deco": "repeating-linear-gradient(90deg,#111317 0 2px,transparent 2px 4px,#111317 4px 5px,transparent 5px 8px,#111317 8px 11px,transparent 11px 13px)",
           "--bar": "#FFFFFF", "--barfg": "#50565F", "--baron": "#C8102E", "--chip": "#F1F3F5",
           "--v1": "#E3A600", "--onv1": "#111317", "--v2": "#1E3A8A", "--onv2": "#FFFFFF", "--v3": "#7D848E", "--onv3": "#FFFFFF", "--nf": "1", "--warn": "#8A5A00"},
  "marke": "empfehlung"},
 {"name": "Münzkapsel",
  "inspiration": "Münzkapsel und Samt-Tableau im Münzkoffer, Rändelung am Münzrand",
  "text": "Übernommen von der Kapsel: runde Formen, dünne Ringe, dunkler Samt als Grund, Kupfer und Silber als Metallfarben, Rändel-Leiste (feine senkrechte Striche) unter Titeln. Bewusst eigen: keine Goldprunk-Optik, Kupfer nur für Handlungen, Zahlen groß in einer breiten Display-Schrift. Warum passend: ruhig für Abends am Sammeltisch, Metalltöne erklären Münzen ohne Worte. Gegen Kanaldeckel (Messing + Chivo) abgegrenzt: Kupfer, andere Schrift, runde statt gegossene Formen.",
  "fonts": link("Red+Hat+Display:wght@500;700;900&family=Red+Hat+Text:wght@400;500;700"),
  "vars": {"--bg": "#0E1116", "--fg": "#EEF1F5", "--mute": "#9AA3AF", "--ac": "#E8875A", "--ac2": "#C9D1DB",
           "--card": "#171B22", "--line": "#2E3541", "--radius": "18px",
           "--font": "'Red Hat Text', sans-serif", "--font-head": "'Red Hat Display', sans-serif",
           "--onac": "#14100E", "--hw": "900", "--hs": "normal", "--tt": "none", "--ls": "-.01em", "--bw": "1px", "--sh": "none",
           "--round": "999px", "--deco": "repeating-linear-gradient(90deg,#C9D1DB 0 1px,transparent 1px 5px)",
           "--bar": "#171B22", "--barfg": "#9AA3AF", "--baron": "#E8875A", "--chip": "#222833",
           "--v1": "#F2C14E", "--onv1": "#14100E", "--v2": "#8FB3FF", "--onv2": "#0E1116", "--v3": "#4A525E", "--onv3": "#EEF1F5", "--nf": "1", "--warn": "#F2C14E"},
  "marke": ""},
 {"name": "Kursblatt",
  "inspiration": "Börsen-Kursblatt und Laufband: Tabellen, Haarlinien, feste Zeichenbreite",
  "text": "Übernommen vom Kursblatt: dichte Tabellen, Haarlinien, Zahlen in Festbreitenschrift, schwarze Leiste unten wie ein Laufband. Bewusst eigen: kein Grün/Rot-Kursfeuerwerk, ein kräftiges Ultramarin für Handlungen, Orange nur für Hinweise. Warum passend: für Sammler, die Preise vergleichen und viele Stücke haben; sachlich statt verspielt. Kein Register-Stil nutzt Martian Mono.",
  "fonts": link("Martian+Mono:wght@400;600;700&family=Schibsted+Grotesk:wght@400;500;700"),
  "vars": {"--bg": "#FFFFFF", "--fg": "#0A0A0B", "--mute": "#5B5B63", "--ac": "#2335F5", "--ac2": "#FF5B1F",
           "--card": "#FFFFFF", "--line": "#0A0A0B", "--radius": "0px",
           "--font": "'Schibsted Grotesk', sans-serif", "--font-head": "'Martian Mono', monospace",
           "--onac": "#FFFFFF", "--hw": "600", "--hs": "normal", "--tt": "uppercase", "--ls": "-.02em", "--bw": "1px", "--sh": "none",
           "--round": "0px", "--deco": "repeating-linear-gradient(90deg,#0A0A0B 0 1px,transparent 1px 3px)",
           "--bar": "#0A0A0B", "--barfg": "#9A9AA3", "--baron": "#FFFFFF", "--chip": "#F2F2F4",
           "--v1": "#FFC400", "--onv1": "#0A0A0B", "--v2": "#2335F5", "--onv2": "#FFFFFF", "--v3": "#D9D9DE", "--onv3": "#0A0A0B", "--nf": ".74", "--warn": "#B33A00"},
  "marke": ""},
 {"name": "Auktionslos",
  "inspiration": "Katalog eines Auktionshauses: große Losnummern, Bieterschild, Bordeaux-Samt des Saals",
  "text": "Übernommen vom Auktionskatalog: große kursive Losnummern und Preise, Haarlinien, viel Weißraum, Bordeaux als Saalfarbe, Altgold für Wertvolles. Bewusst eigen: reinweißer Grund (kein Creme), Serife nur für Zahlen und Titel, Text in klarer Grotesk. Warum passend: macht aus jedem Fund ein Los mit Schätzpreis, wie es Sammler aus Auktionen kennen. Abgrenzung: kein Creme, kein Grün/Rost/Petrol; Bodoni nutzt kein Register-Stil.",
  "fonts": link("Bodoni+Moda:ital,wght@0,500;0,700;1,600&family=Libre+Franklin:wght@400;500;700"),
  "vars": {"--bg": "#FFFFFF", "--fg": "#1A1A1A", "--mute": "#5E5A5C", "--ac": "#7B1E3A", "--ac2": "#9C7A3F",
           "--card": "#F4F2F4", "--line": "#1A1A1A", "--radius": "0px",
           "--font": "'Libre Franklin', sans-serif", "--font-head": "'Bodoni Moda', serif",
           "--onac": "#FFFFFF", "--hw": "600", "--hs": "italic", "--tt": "none", "--ls": "0", "--bw": ".75px", "--sh": "none",
           "--round": "0px", "--deco": "linear-gradient(#1A1A1A,#1A1A1A) top/100% 1px no-repeat,linear-gradient(#1A1A1A,#1A1A1A) bottom/100% 3px no-repeat",
           "--bar": "#FFFFFF", "--barfg": "#5E5A5C", "--baron": "#7B1E3A", "--chip": "#F4F2F4",
           "--v1": "#B8913F", "--onv1": "#1A1A1A", "--v2": "#7B1E3A", "--onv2": "#FFFFFF", "--v3": "#8C8789", "--onv3": "#FFFFFF", "--nf": "1", "--warn": "#7A4B00"},
  "marke": ""},
 {"name": "Sticker-Album",
  "inspiration": "Panini-Stickeralbum und bunte Toploader-Hüllen: dicke Konturen, Aufkleber-Ecken, Farbflächen",
  "text": "Übernommen vom Stickeralbum: schwarze Konturen, harte versetzte Schatten wie ein aufgeklebter Sticker, kräftiges Pink und Ultramarin auf himmelblauem Grund, runde Stempel-Schrift. Bewusst eigen: Farben nur als Flächen, Text bleibt schwarz auf Weiß. Warum passend: für junge Sammler und Familien, die Sport- und Pokémon-Karten tauschen; macht Lust aufs Weitersammeln. Nicht der Standard-Look: keine weichen Schatten, keine Verläufe.",
  "fonts": link("Lilita+One&family=Figtree:wght@400;500;700"),
  "vars": {"--bg": "#C9EEFF", "--fg": "#111111", "--mute": "#3E4A55", "--ac": "#FF3D7F", "--ac2": "#1B1BD6",
           "--card": "#FFFFFF", "--line": "#111111", "--radius": "14px",
           "--font": "'Figtree', sans-serif", "--font-head": "'Lilita One', sans-serif",
           "--onac": "#111111", "--hw": "400", "--hs": "normal", "--tt": "none", "--ls": ".01em", "--bw": "2.5px", "--sh": "3px 3px 0 #111111",
           "--round": "999px", "--deco": "repeating-linear-gradient(90deg,#FF3D7F 0 18px,#1B1BD6 18px 36px,#FFD23F 36px 54px)",
           "--bar": "#FFFFFF", "--barfg": "#3E4A55", "--baron": "#1B1BD6", "--chip": "#EAF7FF",
           "--v1": "#FFD23F", "--onv1": "#111111", "--v2": "#1B1BD6", "--onv2": "#FFFFFF", "--v3": "#B7C3CC", "--onv3": "#111111", "--nf": "1", "--warn": "#8A3B00"},
  "marke": ""},
]

# ---------------------------------------------------------------- Bausteine
SW = 'fill:none;stroke:currentColor;stroke-width:1.8;stroke-linecap:round'
IC = {  # eigene, einfache Strichzeichen (keine Emoji)
 "start": "M4 6h16v12H4z M7 9h6 M7 12h10 M7 15h4",                      # Etikett
 "binder": "M5 4h11v16H5z M16 6h3v14H8 M8 8h5 M8 11h5",                  # Ordner-Stapel
 "cam": "M4 8V5h3 M17 5h3v3 M20 16v3h-3 M7 19H4v-3 M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z",  # Sucher
 "value": "M3 18h18 M6 18V11 M10 18V7 M14 18V13 M18 18V9",              # Wertsäulen
 "prof": "M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8z M5 20c1-4 4-5 7-5s6 1 7 5",
 "cond": "M5 5h5 M5 5v5 M19 19h-5 M19 19v-5 M9 15l6-6",                   # Ecken prüfen
 "ext": "M14 4h6v6 M20 4l-9 9 M18 14v6H4V6h6",
 "chev": "M9 6l6 6-6 6", "back": "M15 6l-6 6 6 6", "check": "M5 12l5 5 9-10",
 "plus": "M12 5v14 M5 12h14", "search": "M11 18a7 7 0 1 0 0-14 7 7 0 0 0 0 14z M20 20l-4-4",
 "crown": "M4 17l2-9 4 4 2-6 2 6 4-4 2 9z", "grid": "M4 4h6v6H4z M14 4h6v6h-6z M4 14h6v6H4z M14 14h6v6h-6z",
 "list": "M4 6h16 M4 12h16 M4 18h16", "coin": "M12 20a8 8 0 1 0 0-16 8 8 0 0 0 0 16z M12 8v8",
 "card": "M7 3h10v18H7z M9 6h6v6H9z", "globe": "M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z M3 12h18 M12 3c3 3 3 15 0 18 M12 3c-3 3-3 15 0 18",
 "lock": "M6 11h12v9H6z M8 11V8a4 4 0 0 1 8 0v3", "spark": "M12 3v18 M3 12h18",
}
def ic(k, s=22, extra=""):
    return f'<svg width="{s}" height="{s}" viewBox="0 0 24 24" style="{SW};flex:none;{extra}"><path d="{IC[k]}"/></svg>'

def frame(inner, extra=""):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);'
            f'font:16px/1.35 var(--font);box-sizing:border-box;{extra}">{inner}</div>')

def sbar(color="inherit"):
    return (f'<div style="display:flex;justify-content:space-between;padding:14px 28px 4px;font:600 15px var(--font);color:{color}">'
            '<span>9:41</span><span style="letter-spacing:2px">▮▮▮ ▭</span></div>')

def H(t, s=30, extra=""):
    return (f'<div style="font-family:var(--font-head);font-weight:var(--hw);font-style:var(--hs);text-transform:var(--tt);'
            f'letter-spacing:var(--ls);font-size:calc({s}px*var(--nf,1));line-height:1.02;{extra}">{t}</div>')

def num(t, s=34, extra=""):
    return f'<span style="font-family:var(--font-head);font-weight:var(--hw);font-style:var(--hs);font-size:calc({s}px*var(--nf,1));line-height:1;white-space:nowrap;{extra}">{t}</span>'

def small(t, extra=""):
    return f'<div style="font-size:12px;font-weight:700;text-transform:uppercase;letter-spacing:.08em;color:var(--mute);{extra}">{t}</div>'

def mute(t, s=13, extra=""):
    return f'<div style="font-size:{s}px;color:var(--mute);{extra}">{t}</div>'

def deco(h=8, m="8px 0 12px"):
    return f'<div style="height:{h}px;margin:{m};background:var(--deco)"></div>'

BOX = "background:var(--card);border:var(--bw) solid var(--line);border-radius:var(--radius);box-shadow:var(--sh);"
def box(inner, extra=""):
    return f'<div style="{BOX}{extra}">{inner}</div>'

def btn(t, k=None, extra="", sec=False):
    st = ("background:transparent;color:var(--fg);border:var(--bw) solid var(--line);" if sec else
          "background:var(--ac);color:var(--onac);border:var(--bw) solid var(--line);box-shadow:var(--sh);")
    i = ic(k, 20) if k else ""
    return (f'<div style="{st}border-radius:var(--round);display:flex;align-items:center;justify-content:center;gap:8px;'
            f'padding:13px 14px;font:700 16px var(--font);{extra}">{i}{t}</div>')

V = {"w": ("Wertvoll", "--v1", "--onv1"), "e": ("Ein paar Euro", "--v2", "--onv2"), "k": ("Kleinkram", "--v3", "--onv3")}
def stamp(v, s=12, extra=""):
    t, c, o = V[v]
    return (f'<span style="display:inline-block;background:var({c});color:var({o});border:var(--bw) solid var(--line);'
            f'border-radius:var(--radius);padding:2px 7px;font:700 {s}px/1.3 var(--font);text-transform:uppercase;letter-spacing:.05em;white-space:nowrap;{extra}">{t}</span>')

def wertband(lo, hi, a, b, scale=("0 €", "1.000 €"), h=14):
    """Eigenes Diagramm: Spanne als Band auf einer Skala mit Teilstrichen (statt einzelner Zahl oder Kurve)."""
    return (f'<div style="position:relative;height:{h}px;margin:8px 0 4px;border-bottom:var(--bw) solid var(--line);background:repeating-linear-gradient(90deg,var(--mute) 0 1px,transparent 1px 10%)">'
            f'<b style="position:absolute;left:{a}%;width:{b-a}%;top:2px;bottom:2px;background:var(--ac);border:var(--bw) solid var(--line)"></b></div>'
            f'<div style="display:flex;justify-content:space-between;font-size:11px;color:var(--mute)"><span>{scale[0]}</span><span>{lo} bis {hi}</span><span>{scale[1]}</span></div>')

def stampS(v):
    t, c, o = V[v]
    return f'<span style="background:var({c});color:var({o});padding:1px 5px;font-size:10px;text-transform:uppercase">{t}</span>'

def cardart(w=64, h=88):
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 64 88" style="flex:none"><rect x="1" y="1" width="62" height="86" rx="4" style="fill:var(--v1);stroke:var(--line);stroke-width:2"/>'
            '<rect x="6" y="14" width="52" height="34" style="fill:var(--card);stroke:var(--line);stroke-width:1.5"/>'
            '<circle cx="24" cy="30" r="8" style="fill:var(--ac)"/><path d="M6 48l18-12 10 7 10-9 14 14z" style="fill:var(--mute)"/>'
            '<rect x="6" y="5" width="34" height="5" style="fill:var(--line)"/><rect x="6" y="54" width="52" height="3" style="fill:var(--line)"/>'
            '<rect x="6" y="61" width="40" height="3" style="fill:var(--line);opacity:.5"/></svg>')

def cardmini(w=46, h=64):
    return f'<div style="width:{w}px;height:{h}px;background:var(--v1);border:1.5px solid var(--line);box-sizing:border-box;padding:8px 6px"><i style="display:block;height:45%;background:var(--card);border:1px solid"></i></div>'

def coinmini(d=56, t="5"):
    return f'<div style="width:{d}px;height:{d}px;border-radius:50%;background:var(--v1);border:5px solid var(--ac2);outline:1.5px solid var(--line);display:grid;place-items:center;font:700 20px var(--font-head);color:var(--onv1)">{t}</div>'

def coinart(d=80, t="2"):
    return (f'<svg width="{d}" height="{d}" viewBox="0 0 80 80" style="flex:none"><circle cx="40" cy="40" r="38" style="fill:var(--ac2);stroke:var(--line);stroke-width:2"/>'
            '<circle cx="40" cy="40" r="27" style="fill:var(--v1);stroke:var(--line);stroke-width:1.5"/>'
            f'<text x="40" y="49" text-anchor="middle" style="fill:var(--onv1);font:700 26px var(--font-head)">{t}</text>'
            '<path d="M40 6l2 4-2 0z M74 40l-4 2 0-2z M40 74l-2-4 2 0z M6 40l4-2 0 2z" style="fill:var(--line)"/></svg>')

TABS = [("start", "Start"), ("binder", "Sammlung"), ("cam", "Bestimmen"), ("value", "Wert"), ("prof", "Profil")]
def dock(on=0):
    """Empfehlung: flache Leiste mit Linie oben, eckiger Sucher-Knopf in der Mitte, aktiver Platz mit Strich darüber."""
    out = []
    for i, (k, t) in enumerate(TABS):
        if k == "cam":
            out.append(f'<div style="flex:1.2;font-weight:700"><div style="width:60px;height:52px;margin:-26px auto 3px;background:var(--ac);color:var(--onac);border:var(--bw) solid var(--line);border-radius:var(--radius);box-shadow:var(--sh);display:grid;place-items:center">{ic("cam",30)}</div>{t}</div>')
        elif i == on:
            out.append(f'<div style="flex:1;padding-top:7px;border-top:3px solid;color:var(--baron);font-weight:700">{ic(k,23)}<br>{t}</div>')
        else:
            out.append(f'<div style="flex:1;padding-top:10px">{ic(k,23)}<br>{t}</div>')
    return f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bar);color:var(--barfg);border-top:var(--bw) solid var(--line);display:flex;padding:0 6px;text-align:center;font:500 11px/1.2 var(--font);text-transform:uppercase;letter-spacing:.04em">{"".join(out)}</div>'

def mfbar(on=0, tabs=(("start", "Start"), ("binder", "Sammlung"), ("cam", ""), ("search", "Entdecken"), ("prof", "Ich"))):
    """Nachzeichnung Marktführer: Standard-Reiterleiste, runder großer Kamera-Kreis in der Mitte."""
    out = []
    for i, (k, t) in enumerate(tabs):
        if k == "cam":
            out.append(f'<div style="flex:1;display:grid;place-items:center"><div style="width:62px;height:62px;margin-top:-30px;border-radius:50%;background:var(--ac);color:var(--onac);display:grid;place-items:center">{ic("cam",30)}</div></div>')
        else:
            c = "var(--baron)" if i == on else "var(--barfg)"
            out.append(f'<div style="flex:1;text-align:center;padding-top:8px;font:500 10.5px var(--font);color:{c}">{ic(k,24)}<div>{t}</div></div>')
    return f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bar);display:flex;box-sizing:border-box;border-top:1px solid var(--line)">{"".join(out)}</div>'

def row(left, right="", extra=""):
    return f'<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;padding:10px 12px;{extra}">{left}{right}</div>'

def mftag(t="Nachzeichnung Marktführer · nur zum Vergleich"):
    return f'<div style="position:absolute;bottom:92px;right:10px;font:600 9.5px var(--font);color:var(--mute);border:1px dashed var(--mute);padding:1px 5px">{t}</div>'

def tog(a, b, on=0, extra=""):
    s = lambda i, t: f'<span style="flex:1;text-align:center;padding:8px 2px;{"background:var(--fg);color:var(--bg);" if i==on else ""}">{t}</span>'
    return f'<div style="display:flex;border:var(--bw) solid var(--line);border-radius:var(--round);overflow:hidden;font:700 14px var(--font);{extra}">{s(0,a)}{s(1,b)}</div>'

def notches(n, of=5):
    return f'<span style="font-size:18px;letter-spacing:2px;line-height:1"><span style="color:var(--ac)">{"■"*n}</span>{"□"*(of-n)}</span>'

def fach(n, of=9, s=11):
    return f'<span style="font-size:{s+3}px;letter-spacing:1px;line-height:1">{"▮"*n}<span style="opacity:.35">{"▮"*(of-n)}</span></span>'

P = '<div style="padding:4px 16px 0">'

# ================================================================ 1 Startseite
def s1_mf():
    tile = lambda k, t, d: box(f'<div style="width:46px;height:46px;border-radius:50%;background:var(--ac);color:var(--onac);display:grid;place-items:center;margin-bottom:10px">{ic(k,26)}</div><div style="font:700 16px var(--font)">{t}</div>{mute(d,12)}', "flex:1;padding:14px")
    art = lambda t: box(f'<div style="height:70px;background:var(--chip)"></div><div style="padding:8px;font:600 13px var(--font)">{t}</div>', "width:150px;flex:none;overflow:hidden")
    inner = (sbar() + mftag() + P +
      f'<div style="display:flex;justify-content:space-between;align-items:center;margin:6px 0 14px">{H("Kartenwert",28)}<span style="background:var(--v1);color:var(--onv1);border-radius:999px;padding:5px 10px;font:700 13px var(--font);display:flex;gap:4px;align-items:center">{ic("crown",16)}PRO</span></div>'
      f'<div style="display:flex;gap:12px;margin-bottom:14px">{tile("cam","Bestimmen","Münze oder Karte fotografieren")}{tile("cond","Zustand schätzen","Erhaltung bewerten")}</div>'
      + box(f'<div style="height:120px;background:var(--chip);display:grid;place-items:center;color:var(--mute)">{ic("cam",44)}</div><div style="padding:10px 12px;font:600 14px var(--font)">Tippen zum Scannen</div>', "overflow:hidden;margin-bottom:16px")
      + f'<div style="display:flex;justify-content:space-between;font:700 18px var(--font);margin-bottom:8px">Meine Sammlung<span style="font-size:14px;color:var(--ac)">Alle</span></div>'
      + box(row(f'<div><div style="font:600 14px var(--font)">Gesamtwert</div>{mute("214 Stücke")}</div>', num("1.410 €", 24)))
      + f'<div style="font:700 18px var(--font);margin:16px 0 8px">Entdecken</div><div style="display:flex;gap:10px">{art("Seltene 2-Euro-Münzen")}{art("Fehlprägungen erkennen")}{art("Top 10")}</div>'
      + '</div>' + mfbar(0))
    return frame(inner)

def last_rows():
    r = lambda nm, d, v, val: f'<div style="display:flex;align-items:center;gap:10px;padding:9px 0;border-top:1px solid var(--line)"><div style="flex:1;min-width:0"><div style="font:700 14px var(--font);white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{nm}</div>{mute(d,12)}</div><div style="text-align:right">{num(val,17)}<div style="margin-top:3px">{stamp(v,10)}</div></div></div>'
    return (r("Glurak", "Basis-Set 4/102 · 1. Auflage · Deutsch", "w", "300–550 €") +
            r("5 Mark 1951 J", "Deutschland · Silber · Heiermann", "e", "18–35 €"))

def s1_emp():
    lab = box(f'<div style="display:flex;justify-content:space-between;align-items:flex-start;padding:10px 12px 0">{small("Sammlung · 214 Stück · 5 Ordner")}<span style="font:700 10px var(--font);color:var(--mute)">NR 0214</span></div>'
              f'<div style="padding:2px 12px 8px">{num("1.180–1.640 €", 40)}{wertband("1.180 €", "1.640 €", 39, 55, ("0 €", "3.000 €"))}</div>'
              f'<div style="height:10px;background:var(--deco);border-top:var(--bw) solid var(--line)"></div>', "overflow:hidden")
    sucher = (f'<div style="position:relative;height:186px;margin-top:12px;background:var(--fg);color:var(--bg);border-radius:var(--radius);display:flex;align-items:center;gap:16px;padding:0 20px;box-shadow:var(--sh)">'
              '<i style="position:absolute;left:10px;top:10px;width:22px;height:22px;border-left:3px solid var(--ac);border-top:3px solid var(--ac)"></i>'
              '<i style="position:absolute;right:10px;top:10px;width:22px;height:22px;border-right:3px solid var(--ac);border-top:3px solid var(--ac)"></i>'
              '<i style="position:absolute;left:10px;bottom:10px;width:22px;height:22px;border-left:3px solid var(--ac);border-bottom:3px solid var(--ac)"></i>'
              '<i style="position:absolute;right:10px;bottom:10px;width:22px;height:22px;border-right:3px solid var(--ac);border-bottom:3px solid var(--ac)"></i>'
              f'<div style="width:78px;height:106px;border:2px dashed var(--bg);border-radius:4px;flex:none"></div><div>{H("Bestimmen",38)}<div style="font-size:14px;opacity:.8;margin-top:6px">Karte vorn fotografieren.<br>Name, Ausgabe und Wert in Sekunden.</div></div></div>')
    inner = (sbar() + P + f'<div style="display:flex;justify-content:space-between;align-items:center;margin:4px 0 10px">{H("Kartenwert",30)}{tog("Karte","Münze",0,"width:150px;font-size:13px")}</div>'
      + lab + sucher +
      f'<div style="display:flex;gap:10px;margin-top:10px">{btn("Zustand schätzen","cond","flex:1;padding:11px",True)}<div style="flex:1;font-size:12px;color:var(--mute);line-height:1.3">{notches(4)}<br>Noch 4 von 5 gratis</div></div>'
      + f'<div style="margin-top:14px">{small("Zuletzt bestimmt")}</div>' + last_rows() + '</div>' + dock(0))
    return frame(inner)

def s1_v2():
    inner = (f'<div style="height:430px;background:var(--fg);color:var(--bg);position:relative">' + sbar("var(--bg)") +
      f'<div style="position:absolute;left:50%;top:90px;margin-left:-90px;width:180px;height:250px;border:3px solid var(--ac);border-radius:8px"></div>'
      f'<div style="position:absolute;left:16px;right:16px;top:356px">{tog("Karte","Münze",0,"border-color:var(--bg)")}</div></div>'
      + P + f'<div style="display:flex;gap:10px;margin:14px 0">{btn("Bestimmen","cam","flex:1.4")}{btn("Zustand","cond","flex:1",True)}</div>'
      + box(row(f'<div>{small("Deine Sammlung")}{num("1.180–1.640 €",24)}</div>', f'<div style="text-align:right;font-size:13px;color:var(--mute)">214 Stück<br>5 Ordner</div>'))
      + mute("Noch 4 von 5 gratis", 13, "text-align:center;margin-top:12px") + '</div>' + dock(0))
    return frame(inner)

def s1_v3():
    tick = "".join(f'<span style="padding:0 10px;border-right:1px solid var(--bar);white-space:nowrap">{t}</span>' for t in ["GLURAK 4/102 300–550 €", "5 MARK 1951 J 18–35 €", "SHIVAN-DRACHE 60–90 €"])
    inner = (sbar() + f'<div style="background:var(--fg);color:var(--bg);font:600 11px var(--font-head);padding:6px 0;overflow:hidden;white-space:nowrap">{tick}</div>' + P +
      H("Was liegt vor dir?", 32, "margin:16px 0 12px") +
      f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:0;border:var(--bw) solid var(--line);border-radius:var(--radius);overflow:hidden">'
      f'<div style="padding:16px;border-right:var(--bw) solid var(--line)">{cardart(48,66)}<div style="font:700 17px var(--font);margin-top:8px">Karte</div>{mute("Pokémon, Magic, Yu-Gi-Oh!, Sport",12)}</div>'
      f'<div style="padding:16px">{coinart(66)}<div style="font:700 17px var(--font);margin-top:8px">Münze</div>{mute("Euro, Mark, Schilling, Welt",12)}</div></div>'
      + btn("Foto machen", "cam", "margin-top:14px") + btn("Nur Zustand schätzen", "cond", "margin-top:8px", True)
      + f'<div style="display:flex;justify-content:space-between;margin-top:16px;border-top:var(--bw) solid var(--line);padding-top:10px"><span>{small("Sammlung")}</span>{num("1.180–1.640 €",18)}</div>'
      + '</div>' + dock(0))
    return frame(inner)

def s1_v4():
    t = lambda nm, v, val, c=True: box(f'<div style="height:92px;display:grid;place-items:center">{cardmini(50,70) if c else coinmini()}</div><div style="padding:6px 8px;font:700 13px var(--font)">{nm}<br><b style="font:var(--hw) 16px var(--font-head)">{val}</b><br>{stampS(v)}</div>')
    inner = (sbar() + P + f'<div style="display:flex;justify-content:space-between;align-items:baseline;margin:6px 0 4px">{H("Meine Funde",30)}{num("1.180–1.640 €",16)}</div>'
      + mute("214 Stück · Noch 4 von 5 gratis", 13, "margin-bottom:12px") +
      f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px">{t("Glurak","w","300–550 €")}{t("5 Mark 1951 J","e","18–35 €",False)}{t("Shivan-Drache","w","60–90 €")}{t("2 Euro 2002 F","k","2–3 €",False)}{t("Wirtz #112","e","4–8 €")}{t("Turtok","e","25–40 €")}</div>'
      + f'<div style="position:absolute;left:16px;right:16px;bottom:100px;display:flex;gap:10px">{btn("Bestimmen","cam","flex:1.5")}{btn("Zustand","cond","flex:1;background:var(--card)",True)}</div>' + '</div>' + dock(0))
    return frame(inner)

# ================================================================ 2 Kernablauf
def s2_mf():
    r = lambda nm, d, p: f'<div style="display:flex;align-items:center;gap:10px;padding:10px 0;border-bottom:1px solid var(--line)"><div style="width:44px;height:60px;background:var(--chip);border-radius:4px;flex:none"></div><div style="flex:1;min-width:0"><div style="font:600 15px var(--font)">{nm}</div>{mute(d,12)}</div><div style="font:700 15px var(--font)">{p}</div><div style="width:30px;height:30px;border-radius:50%;background:var(--ac);color:var(--onac);display:grid;place-items:center">{ic("plus",18)}</div></div>'
    inner = (sbar() + mftag() + P + f'<div style="display:flex;align-items:center;gap:8px;margin:8px 0">{ic("back")}<span style="font:600 17px var(--font)">Ergebnisse</span></div>'
      + f'<div style="display:flex;gap:10px;align-items:center;margin-bottom:12px"><div style="width:70px;height:96px;background:var(--chip);border-radius:6px"></div>{mute("Dein Foto · 6 Treffer",14)}</div>'
      + f'<div style="display:flex;gap:8px;margin-bottom:8px;font:600 13px var(--font)"><span style="background:var(--fg);color:var(--bg);padding:5px 12px;border-radius:999px">Alle</span><span style="padding:5px 12px;border:1px solid var(--line);border-radius:999px">Pokémon</span></div>'
      + r("Charizard", "Base Set · 4/102 · Holo", "412,00 €") + r("Charizard", "Base Set 1st Ed. · 4/102", "5.900 €") + r("Charizard", "Base Set 2 · 4/130", "260,00 €") + r("Charizard", "Celebrations · 4/102", "28,50 €") + r("Charmeleon", "Base Set · 24/102", "3,20 €")
      + '</div>' + mfbar(0))
    return frame(inner)

def s2_emp():
    def ed(code, t, d, hint, sel=False):
        bd = "border:3px solid var(--ac);" if sel else ""
        rd = f'<i style="width:22px;height:22px;border-radius:50%;border:var(--bw) solid var(--line);flex:none;display:grid;place-items:center;background:{"var(--ac)" if sel else "transparent"};color:var(--onac)">{ic("check",14) if sel else ""}</i>'
        return box(f'<div style="display:flex;gap:10px;align-items:flex-start;padding:11px 12px">{rd}<div style="flex:1"><div style="display:flex;gap:8px;align-items:center"><span style="font:800 12px var(--font);border:var(--bw) solid var(--line);padding:1px 5px">{code}</span><span style="font:700 16px var(--font)">{t}</span></div>{mute(d,13,"margin-top:3px")}<div style="font-size:12.5px;margin-top:6px;padding-top:6px;border-top:1px dashed var(--mute)"><b>Erkennst du an:</b> {hint}</div></div></div>', "margin-bottom:9px;" + bd)
    steps = "".join(f'<span style="flex:1;padding:6px 0;text-align:center;{"background:var(--fg);color:var(--bg);" if i==1 else ""}{"" if i==2 else "border-right:var(--bw) solid var(--line);"}">{t}</span>' for i, t in enumerate(["1 Foto ✓", "2 Ausgabe", "3 Wert"]))
    inner = (sbar() + P + f'<div style="display:flex;border:var(--bw) solid var(--line);border-radius:var(--radius);font:700 12px var(--font);overflow:hidden;margin:4px 0 12px">{steps}</div>'
      + f'<div style="display:flex;gap:12px;align-items:center">{cardart(52,72)}<div>{small("Erkannt")}<div style="font:700 19px var(--font)">Glurak · Basis-Set 4/102</div>{mute("Pokémon · 3 Ausgaben sehen gleich aus")}</div></div>'
      + H("Welche Ausgabe liegt vor dir?", 30, "margin:14px 0 4px") + deco(8, "4px 0 12px")
      + ed("DE", "1. Auflage · Holo", "Basis-Set · 4/102 · 1999", "Stempel „Edition 1“ links unter dem Bild", True)
      + ed("DE", "Unlimitiert · Holo", "Basis-Set · 4/102 · 1999–2000", "kein Stempel, Schatten rechts am Bildrahmen")
      + ed("EN", "Unlimited · Holo", "Base Set · 4/102", "englischer Text; Preis dann nicht für Deutsch")
      + f'<div style="display:flex;justify-content:space-between;align-items:center;margin-top:4px"><span style="font:700 14px var(--font);text-decoration:underline">Keine passt? Selbst eintragen</span>{mute("Preis kommt danach",12)}</div>'
      + btn("Diese Ausgabe nehmen", None, "position:absolute;left:16px;right:16px;bottom:100px") + '</div>' + dock(2))
    return frame(inner)

def s2_v2():
    slot = lambda t, done, d: f'<div style="flex:1;text-align:center"><div style="width:110px;height:110px;margin:0 auto 8px;border-radius:50%;border:3px {"solid" if done else "dashed"} {"var(--ac)" if not done else "var(--bg)"};display:grid;place-items:center;color:var(--bg)">{ic("check",34) if done else coinart(80,"2")}</div><div style="font:700 15px var(--font)">{t}</div><div style="font-size:12px;opacity:.75">{d}</div></div>'
    inner = (f'<div style="position:absolute;inset:0;background:var(--fg);color:var(--bg)">' + sbar("var(--bg)") +
      '<div style="padding:10px 16px">' + H("Münze: zwei Seiten", 30, "margin:8px 0 6px") + '<div style="font-size:14px;opacity:.8">Die Rückseite verrät Jahr und Prägezeichen – ohne sie bleibt der Wert offen.</div>'
      + f'<div style="display:flex;margin:34px 0">{slot("Vorderseite","1","2 Euro · Adler")}{slot("Rückseite",0,"jetzt fotografieren")}</div>'
      + '<div style="margin:0 auto;width:230px;height:230px;border-radius:50%;border:3px solid var(--ac);display:grid;place-items:center;font-size:13px;opacity:.9">Münze in den Kreis legen</div>'
      + '</div><div style="position:absolute;left:0;right:0;bottom:40px;display:flex;justify-content:center"><div style="width:76px;height:76px;border-radius:50%;border:4px solid var(--bg);display:grid;place-items:center"><div style="width:60px;height:60px;border-radius:50%;background:var(--ac)"></div></div></div></div>')
    return frame(inner)

def s2_v3():
    k = lambda t, d, sel=False: box(f'<div style="height:118px;background:var(--chip);display:grid;place-items:center">{cardmini(56,78)}</div><div style="padding:8px"><div style="font:700 13px var(--font)">{t}</div>{mute(d,11)}</div>', "overflow:hidden;" + ("outline:3px solid var(--ac);outline-offset:2px;" if sel else ""))
    inner = (sbar() + P + H("Welche Ausgabe ist es?", 28, "margin:10px 0 6px") + mute("Glurak · Basis-Set 4/102 – tippe die passende an.", 14, "margin-bottom:14px")
      + f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px">{k("1. Auflage","Deutsch · Holo",True)}{k("Unlimitiert","Deutsch · Holo")}{k("Unlimited","Englisch · Holo")}</div>'
      + box(row(f'<span style="display:flex;gap:8px;align-items:center">{ic("globe",20)}Sprache: Deutsch</span>', '<b style="color:var(--ac)">ändern</b>'), "margin-top:14px")
      + btn("Weiß ich nicht – alle drei zeigen", None, "margin-top:10px", True) + '</div>' + dock(2))
    return frame(inner)

def s2_v4():
    inner = (sbar() + P + f'<div style="display:flex;align-items:center;gap:10px;margin:8px 0 20px">{cardart(40,56)}<div>{mute("Frage 1 von 2 · Glurak 4/102",13)}</div></div>'
      + H("Siehst du links unter dem Bild den Stempel „Edition 1“?", 30, "margin-bottom:18px")
      + f'<div style="display:grid;place-items:center;margin-bottom:20px"><div style="width:120px;height:120px;border:var(--bw) solid var(--line);border-radius:var(--radius);display:grid;place-items:center"><div style="width:64px;height:64px;border-radius:50%;border:3px solid var(--fg);display:grid;place-items:center;font:800 15px var(--font-head)">ED 1</div></div>{mute("So sieht der Stempel aus",12,"margin-top:6px")}</div>'
      + btn("Ja, Stempel da", "check", "margin-bottom:10px") + btn("Nein, kein Stempel", None, "margin-bottom:10px", True) + btn("Weiß nicht – zeig mir alle", None, "", True)
      + '</div>' + dock(2))
    return frame(inner)

# ================================================================ 3 Menüleiste
def ghost():
    r = "".join(f'<div style="display:flex;gap:10px;align-items:center;padding:10px 0;border-bottom:1px solid var(--line);opacity:.55"><div style="width:36px;height:48px;background:var(--chip);border:1px solid var(--line)"></div><div style="flex:1"><div style="font:700 15px var(--font)">{a}</div>{mute(b,12)}</div>{num(c,16)}</div>' for a, b, c in
                [("Glurak", "Basis-Set 4/102 · 1. Auflage", "300–550 €"), ("Shivan-Drache", "Hauptset · 4. Edition", "60–90 €"), ("5 Mark 1951 J", "Deutschland · Silber", "18–35 €"), ("Blauäugiger w. Drache", "LOB-G001 · 1. Auflage", "120–200 €"), ("2 Euro 2002 F", "Deutschland", "2–3 €"), ("Moosling", "112/198", "0,10 €")])
    return sbar() + P + H("Sammlung", 30, "margin:6px 0 10px") + r + '</div>'

def s3_mf():
    return frame(ghost() + mftag() + mfbar(1))

def s3_emp():
    note = f'<div style="position:absolute;left:16px;right:16px;bottom:128px;font-size:12px;color:var(--mute);border-top:1px dashed var(--mute);padding-top:6px">Leiste flach mit Linie oben · Sucher-Knopf eckig, mit Wort · aktiver Platz: Strich oben + Großbuchstaben</div>'
    return frame(ghost() + note + dock(1))

def s3_v2():
    out = "".join(f'<div style="flex:1;text-align:center;font:600 10.5px var(--font);color:{"var(--baron)" if i==1 else "var(--barfg)"}">{ic(k,22)}<div>{t}</div></div>' if k != "cam" else f'<div style="flex:1;display:grid;place-items:center"><div style="width:54px;height:54px;border-radius:var(--round);background:var(--ac);color:var(--onac);display:grid;place-items:center;border:var(--bw) solid var(--line)">{ic("cam",28)}</div></div>' for i, (k, t) in enumerate(TABS))
    pill = f'<div style="position:absolute;left:14px;right:14px;bottom:24px;height:68px;background:var(--bar);border:var(--bw) solid var(--line);border-radius:var(--round);box-shadow:var(--sh);display:flex;align-items:center;padding:0 6px">{out}</div>'
    return frame(ghost() + pill)

def s3_v3():
    tabs = [t for t in TABS if t[0] != "cam"]
    out = "".join(f'<div style="flex:1;text-align:center;padding-top:8px;font:600 11px var(--font);color:{"var(--baron)" if i==1 else "var(--barfg)"}">{ic(k,22)}<div>{t}</div></div>' for i, (k, t) in enumerate(tabs))
    return frame(ghost() + f'<div style="position:absolute;left:0;right:0;bottom:0;background:var(--bar);border-top:var(--bw) solid var(--line);padding:10px 14px 0">{btn("Karte oder Münze bestimmen","cam")}<div style="display:flex;height:64px">{out}</div></div>')

def s3_v4():
    tabs = [t for t in TABS if t[0] != "cam"]
    out = "".join(f'<div style="flex:1;text-align:center;padding-top:10px;font:600 10.5px var(--font);color:{"var(--baron)" if i==1 else "var(--barfg)"}">{ic(k,22)}<div>{t}</div></div>' for i, (k, t) in enumerate(tabs))
    return frame(ghost() + f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--bar);border-top:var(--bw) solid var(--line);display:flex;padding-right:96px">{out}</div>'
                 f'<div style="position:absolute;right:14px;bottom:22px;width:84px;height:84px;background:var(--ac);color:var(--onac);border:var(--bw) solid var(--line);border-radius:var(--radius);box-shadow:var(--sh);display:grid;place-items:center;text-align:center;font:700 11px var(--font)"><div>{ic("cam",34)}<div>Bestimmen</div></div></div>')

# ================================================================ 4 Sammlung
def s4_mf():
    pts = "0,70 30,62 60,66 90,50 120,54 150,40 180,44 210,30 240,34 270,22 300,26 358,12"
    r = lambda nm, d, p, ch: f'<div style="display:flex;align-items:center;gap:10px;padding:9px 0;border-bottom:1px solid var(--line)"><div style="width:40px;height:54px;background:var(--chip);border-radius:4px"></div><div style="flex:1"><div style="font:600 15px var(--font)">{nm}</div>{mute(d,12)}</div><div style="text-align:right;font:700 15px var(--font)">{p}<div style="font-size:12px;color:var(--ac)">{ch}</div></div></div>'
    inner = (sbar() + mftag() + P + H("Portfolio", 28, "margin:8px 0 10px") + mute("Gesamtwert", 14) + num("1.412,80 €", 40) + '<div style="font:600 14px var(--font);color:var(--ac);margin:4px 0 8px">▲ 38,20 € (2,8 %) · 1 M</div>'
      + f'<svg width="358" height="80" viewBox="0 0 358 80"><polyline points="{pts}" style="fill:none;stroke:var(--ac);stroke-width:2.5"/></svg>'
      + '<div style="display:flex;gap:6px;margin:8px 0 10px;font:600 12px var(--font)">' + "".join(f'<span style="flex:1;text-align:center;padding:5px;border-radius:999px;{"background:var(--fg);color:var(--bg)" if t=="1M" else ""}">{t}</span>' for t in ["1W", "1M", "3M", "6M", "1J", "Alle"]) + '</div>'
      + r("Charizard", "Base Set · 4/102", "412,00 €", "▲ 3,1 %") + r("Blue-Eyes White Dragon", "LOB-001", "160,00 €", "▲ 0,8 %") + r("Shivan Dragon", "4th Edition", "74,00 €", "▼ 1,2 %") + r("Florian Wirtz", "Topps 2024 #112", "6,10 €", "▲ 0,4 %")
      + '</div>' + mfbar(1))
    return frame(inner)

def s4_emp():
    def fold(nm, cnt, val, n, top, k="card"):
        return (f'<div style="display:flex;gap:12px;align-items:center;padding:10px 0;border-top:var(--bw) solid var(--line)">{ic(k,26)}'
                f'<div style="flex:1;font-size:12px;color:var(--mute)"><b style="font:700 16px var(--font);color:var(--fg)">{nm}</b><br>{cnt} · Top: {top}</div>'
                f'<div style="text-align:right">{num(val,18)}<br>{fach(n)}</div></div>')
    inner = (sbar() + P + f'<div style="display:flex;justify-content:space-between;align-items:center;margin:4px 0 10px">{H("Sammlung",30)}{tog("Liste","Seiten",0,"width:140px;font-size:13px")}</div>'
      + box(f'<div style="padding:10px 12px 8px">{small("Gesamt · 214 Stück · Schätzung ohne Gewähr")}{num("1.180–1.640 €",36)}{wertband("1.180 €","1.640 €",39,55,("0 €","3.000 €"),12)}</div><div style="height:10px;background:var(--deco);border-top:var(--bw) solid var(--line)"></div>', "overflow:hidden;margin-bottom:10px")
      + f'<div style="display:flex;justify-content:space-between;margin-bottom:2px">{small("5 Ordner")}{small("Füllstand letzte Seite")}</div>'
      + fold("Pokémon", "86 Karten", "640–910 €", 5, "Glurak") + fold("Yu-Gi-Oh!", "41 Karten", "260–380 €", 5, "Blauäugiger w. Drache")
      + fold("Magic", "38 Karten", "120–170 €", 2, "Shivan-Drache") + fold("Fußball 2024/25", "27 Karten", "40–60 €", 0, "Wirtz #112")
      + fold("Münzen Deutschland", "22 Münzen", "120–180 €", 4, "5 Mark 1951 J", "coin")
      + '</div>' + dock(1))
    return frame(inner)

def s4_v2():
    slot = lambda f, v=None: f'<div style="aspect-ratio:63/88;border:var(--bw) {"solid" if f else "dashed"} var(--line);border-radius:var(--radius);background:{"var(--card)" if f else "transparent"};display:grid;place-items:center;position:relative">{cardmini() if f else ""}{"<span style=position:absolute;bottom:4px>"+stamp(v,9)+"</span>" if v else ""}</div>'
    inner = (sbar() + P + f'<div style="display:flex;justify-content:space-between;align-items:center;margin:4px 0 6px">{H("Pokémon",30)}{tog("Liste","Seiten",1,"width:140px;font-size:13px")}</div>'
      + mute("Seite 10 von 10 · 86 Karten · 640–910 €", 13, "margin-bottom:12px")
      + f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;padding:12px;border:var(--bw) solid var(--line);border-radius:var(--radius);background:var(--chip)">{slot(1,"w")}{slot(1)}{slot(1,"e")}{slot(1)}{slot(1)}{slot(0)}{slot(0)}{slot(0)}{slot(0)}</div>'
      + f'<div style="display:flex;justify-content:center;gap:8px;margin-top:12px">{"".join("<i style=\"width:8px;height:8px;border-radius:50%;background:var(--"+("fg" if i==9 else "line")+");opacity:"+("1" if i==9 else ".3")+"\"></i>" for i in range(10))}</div>'
      + '</div>' + dock(1))
    return frame(inner)

def s4_v3():
    r = lambda nm, d, v, val: f'<div style="display:flex;align-items:center;gap:10px;padding:10px 0;border-bottom:1px solid var(--line)">{stamp(v,10,"width:92px;text-align:center")}<div style="flex:1;min-width:0"><div style="font:700 14px var(--font);white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{nm}</div>{mute(d,12)}</div>{num(val,16)}</div>'
    inner = (sbar() + P + H("Sammlung", 30, "margin:4px 0 10px") + tog("Karten · 192", "Münzen · 22", 0, "margin-bottom:12px")
      + mute("Wertvollste zuerst · 1.060–1.460 €", 13, "margin-bottom:4px")
      + r("Glurak", "Basis-Set 4/102 · 1. Auflage", "w", "300–550 €") + r("Blauäugiger w. Drache", "LOB-G001 · 1. Auflage", "w", "120–200 €") + r("Shivan-Drache", "Hauptset · 4. Edition", "w", "60–90 €")
      + r("Turtok", "Basis-Set 2/102 · Unlimitiert", "e", "25–40 €") + r("Florian Wirtz", "Topps Bundesliga 24/25 #112", "e", "4–8 €") + r("Pikachu", "Basis-Set 58/102", "k", "1–2 €")
      + '</div>' + dock(1))
    return frame(inner)

def s4_v4():
    sp = lambda nm, c, h, col: f'<div style="width:58px;height:{h}px;background:var({col});border:var(--bw) solid var(--line);border-radius:var(--radius) var(--radius) 0 0;display:flex;flex-direction:column;justify-content:space-between;align-items:center;padding:8px 0;box-sizing:border-box"><span style="writing-mode:vertical-rl;transform:rotate(180deg);font:700 14px var(--font-head)">{nm}</span><span style="font:700 11px var(--font)">{c}</span></div>'
    inner = (sbar() + P + H("Mein Regal", 30, "margin:6px 0 4px") + mute("5 Ordner · 214 Stück", 13) + num("1.180–1.640 €", 30, "display:block;margin:6px 0 18px")
      + f'<div style="display:flex;gap:8px;align-items:flex-end;border-bottom:6px solid var(--fg);padding:0 4px">{sp("Pokémon","86",300,"--ac")}{sp("Yu-Gi-Oh!","41",250,"--v1")}{sp("Magic","38",230,"--ac2")}{sp("Fußball","27",190,"--chip")}{sp("Münzen","22",170,"--v3")}</div>'
      + mute("Höhe = Anzahl. Antippen öffnet den Ordner.", 12, "margin-top:8px") + '</div>' + dock(1))
    return frame(inner)

# ================================================================ 5 Ergebnis
def s5_mf():
    r = lambda g, p: f'<div style="display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--line)"><span>{g}</span><b>{p}</b></div>'
    inner = (sbar() + mftag() + f'<div style="height:240px;background:var(--chip);display:grid;place-items:center;margin-top:6px">{coinart(170,"2")}</div>' + P
      + H("2 Euro 2002 F", 28, "margin:12px 0 2px") + mute("Deutschland · 2002 · Stuttgart", 14)
      + f'<div style="margin:14px 0 6px;font:600 14px var(--font)">Seltenheit</div><div style="height:8px;border-radius:4px;background:var(--chip);position:relative"><i style="position:absolute;left:12%;top:-5px;width:18px;height:18px;border-radius:50%;background:var(--ac)"></i></div><div style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute);margin-top:4px"><span>Häufig</span><span>Selten</span></div>'
      + '<div style="font:700 17px var(--font);margin:14px 0 4px">Preis je Erhaltung</div>' + r("Gut (G)", "2,00 €") + r("Sehr schön (VF)", "2,10 €") + r("Vorzüglich (XF)", "2,40 €") + r("Stempelglanz (UNC)", "3,50 €")
      + '</div>' + f'<div style="position:absolute;left:16px;right:16px;bottom:24px;background:var(--ac);color:var(--onac);border-radius:999px;text-align:center;padding:15px;font:700 16px var(--font)">Zur Sammlung hinzufügen</div>')
    return frame(inner)

def s5_emp():
    stampbig = (f'<div style="display:flex;align-items:center;gap:12px;background:var(--v1);color:var(--onv1);border:var(--bw) solid var(--line);border-radius:var(--radius);padding:10px 12px;box-shadow:var(--sh)">'
                f'<div style="border:3px double var(--onv1);padding:4px 8px;transform:rotate(-4deg);font-family:var(--font-head);font-weight:var(--hw);font-style:var(--hs);font-size:26px;text-transform:uppercase">Wertvoll</div>'
                '<div style="font-size:13.5px;line-height:1.3">Lohnt sich: einzeln verkaufen oder gut aufbewahren.</div></div>')
    lab = (f'<div style="display:flex;gap:12px;margin-top:12px">{cardart(74,102)}<div style="flex:1;min-width:0">{H("Glurak",30)}'
           '<div style="font-size:13.5px;margin-top:4px">Basis-Set · 4/102 · 1999</div><div style="font-size:13.5px">1. Auflage · Holo</div>'
           '<div style="display:flex;justify-content:space-between;margin-top:6px;padding:4px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line);font-size:13.5px"><span>Deutsch</span><b style="color:var(--ac)">ändern</b></div>'
           f'<div style="margin-top:6px;font-size:11px;color:var(--mute)">SELTENHEIT</div><div style="display:flex;gap:3px;margin-top:2px">{"".join("<i style=\"flex:1;height:8px;border:1px solid var(--line);background:"+("var(--fg)" if i<4 else "transparent")+"\"></i>" for i in range(5))}</div><div style="display:flex;justify-content:space-between;font-size:10.5px;color:var(--mute)"><span>häufig</span><span>sehr selten</span></div></div></div>')
    val = box(f'<div style="padding:10px 12px 6px">{small("Wert · nach Foto · Schätzung ohne Gewähr")}{num("300–550 €",42)}{wertband("300 €","550 €",30,55,("0 €","1.000 €"),12)}'
              '<div style="font-size:12px;color:var(--mute);margin-top:6px">Quelle: verkaufte Angebote Cardmarket · abgerufen heute 10:12</div></div>'
              '<div style="display:flex;border-top:var(--bw) solid var(--line);font-size:12.5px"><span style="flex:1;padding:7px 10px;border-right:1px solid var(--line)">Ecken: leicht weiß</span><span style="flex:1;padding:7px 10px;border-right:1px solid var(--line)">Kanten: gut</span><span style="flex:1;padding:7px 10px">Fläche: 1 Kratzer</span></div>', "margin-top:12px;overflow:hidden")
    inner = (sbar() + P + f'<div style="display:flex;justify-content:space-between;margin:2px 0 8px">{ic("back")}<span style="font-size:12px;color:var(--mute)">Karte · Pokémon</span></div>' + stampbig + lab + val
      + f'<div style="display:flex;gap:10px;margin-top:12px">{btn("In die Sammlung","plus","flex:1.2")}{btn("Echte Verkäufe","ext","flex:1",True)}</div>'
      + '</div>' + dock(2))
    return frame(inner)

def s5_v2():
    inner = (sbar() + P + f'<div style="margin:6px 0 10px">{stamp("k",13)} <span style="font-size:14px">Nennwert – fast nie mehr wert.</span></div>'
      + f'<div style="display:flex;gap:12px;justify-content:center;margin-bottom:10px"><div style="text-align:center">{coinart(140,"2")}{mute("Wertseite",12)}</div><div style="text-align:center">{coinart(140,"F")}{mute("Bildseite · Zeichen F",12)}</div></div>'
      + H("2 Euro 2002 F", 30) + mute("Deutschland · Bundesadler · Prägestätte Stuttgart", 14, "margin-bottom:10px")
      + box("".join(row(f'<span style="color:var(--mute)">{a}</span>', f'<b>{b}</b>', "border-bottom:1px solid var(--line)" if i < 3 else "") for i, (a, b) in enumerate([("Metall", "Kupfernickel / Messing-Nickel"), ("Gewicht", "8,5 g"), ("Zustand (nach Foto)", "leicht abgenutzt, kein Belag"), ("Wert", "2–3 €")])))
      + f'<div style="display:flex;gap:8px;margin-top:12px">{btn("Einzeln","",  "flex:1;padding:10px",True)}{btn("Als Paket","","flex:1;padding:10px",True)}{btn("Behalten","","flex:1;padding:10px")}</div>'
      + '</div>' + dock(2))
    return frame(inner)

def s5_v3():
    rung = lambda g, d, p, w, me=False: f'<div style="display:flex;align-items:center;gap:10px;padding:9px 10px;border-bottom:1px solid var(--line);{"background:var(--chip);font-weight:700;" if me else ""}"><div style="width:110px"><div style="font:700 14px var(--font)">{g}</div>{mute(d,11)}</div><div style="flex:1;height:12px;border:1px solid var(--line)"><i style="display:block;height:100%;width:{w}%;background:{"var(--ac)" if me else "var(--mute)"}"></i></div><div style="width:84px;text-align:right">{num(p,15)}</div></div>'
    inner = (sbar() + P + f'<div style="display:flex;gap:12px;align-items:center;margin:6px 0 12px">{coinart(70,"5")}<div>{H("5 Mark 1951 J",26)}{mute("Deutschland · Silber 11,2 g · Heiermann",13)}<div style="margin-top:4px">{stamp("e",11)}</div></div></div>'
      + small("Wert je Zustand · deine Münze markiert") + box(rung("Stark abgenutzt", "Adler flach", "12–15 €", 30) + rung("Abgenutzt", "Federn sichtbar", "15–22 €", 45) + rung("Leicht abgenutzt", "Deine Münze", "18–35 €", 62, True) + rung("Fast neu", "voller Glanz", "45–70 €", 85) + rung("Prägefrisch", "nie im Umlauf", "90–140 €", 100), "margin-top:6px;overflow:hidden")
      + mute("Nach Foto geschätzt · Quelle: eBay verkauft, 30 Tage · heute 10:12", 12, "margin-top:8px")
      + btn("In die Sammlung", "plus", "margin-top:12px") + '</div>' + dock(2))
    return frame(inner)

def s5_v4():
    opt = lambda t, s, d, best=False: box(f'<div style="padding:12px"><div style="display:flex;justify-content:space-between;align-items:baseline"><span style="font:700 17px var(--font)">{t}</span>{num(s,20)}</div>{mute(d,13)}{"<div style=margin-top:6px>"+stamp("w",10)+" <span style=font-size:12px>unser Rat</span></div>" if best else ""}</div>', "margin-bottom:10px;" + ("border-width:3px;" if best else ""))
    inner = (sbar() + P + f'<div style="display:flex;gap:12px;align-items:center;margin:6px 0 12px">{cardart(56,78)}<div>{H("Glurak",28)}{mute("Basis-Set 4/102 · 1. Auflage · Deutsch",13)}{num("300–550 €",22)}</div></div>'
      + H("Was tun mit der Karte?", 24, "margin-bottom:10px")
      + opt("Einzeln verkaufen", "≈ 300–550 €", "Lohnt ab ca. 20 €. In Hülle und Toploader verschicken.", True) + opt("Als Paket", "≈ 250 €", "Schneller weg, aber unter Wert.") + opt("Behalten", "–", "Wert schwankt; trocken und dunkel lagern.")
      + f'<div style="font:700 14px var(--font);text-decoration:underline;margin-top:4px;display:flex;gap:6px;align-items:center">{ic("ext",18)}Echte Verkäufe ansehen</div>'
      + '</div>' + dock(2))
    return frame(inner)

# ================================================================ 6 Profil
def setrows(items):
    return "".join(row(f'<span>{a}</span>', f'<span style="color:var(--mute);display:flex;align-items:center;gap:4px">{b}{ic("chev",16)}</span>', "border-top:1px solid var(--line)" if i else "") for i, (a, b) in enumerate(items))

def s6_mf():
    inner = (sbar() + mftag() + P + H("Ich", 30, "margin:8px 0 12px")
      + f'<div style="background:var(--v1);color:var(--onv1);border-radius:16px;padding:16px;display:flex;gap:12px;align-items:center">{ic("crown",36)}<div style="flex:1"><div style="font:800 18px var(--font)">Premium holen</div><div style="font-size:13px">Unbegrenzt scannen und bewerten</div></div><span style="background:var(--fg);color:var(--bg);border-radius:999px;padding:7px 12px;font:700 13px var(--font)">Testen</span></div>'
      + box(setrows([("Einstellungen", ""), ("Sprache", "Deutsch"), ("Bewerte uns", ""), ("Mit Freunden teilen", ""), ("Feedback", "")]), "margin-top:14px")
      + box(setrows([("Datenschutz", ""), ("Nutzungsbedingungen", ""), ("Käufe wiederherstellen", "")]), "margin-top:14px")
      + '</div>' + mfbar(4))
    return frame(inner)

def s6_emp():
    perf = '<div style="height:8px;background:radial-gradient(circle at 6px -2px,var(--bg) 5px,transparent 5.5px) 0 0/12px 8px repeat-x"></div>'
    beleg = (f'<div style="background:var(--card);border:var(--bw) solid var(--line);border-bottom:none;border-radius:var(--radius) var(--radius) 0 0;padding:12px 14px">'
             f'<div style="display:flex;justify-content:space-between">{small("Dein Abo")}<span style="font:700 11px var(--font);color:var(--mute)">kein Wochenabo</span></div>'
             f'<div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:4px">{H("Jahresabo",30)}{num("29,99 €",24)}</div>'
             '<div style="display:flex;justify-content:space-between;font-size:14px;padding:8px 0;border-top:1px dashed var(--mute);margin-top:8px"><span>Nächste Abbuchung</span><b>14.01.2027</b></div>'
             '<div style="display:flex;justify-content:space-between;font-size:14px;padding:0 0 4px"><span>Gratis-Woche endet</span><b>21.12.2026</b></div>'
             f'<div style="display:flex;gap:10px;margin-top:8px">{btn("Kündigen",None,"flex:1;padding:10px",True)}{btn("Auf Monat wechseln",None,"flex:1.3;padding:10px",True)}</div></div>'
             f'<div style="border-left:var(--bw) solid var(--line);border-right:var(--bw) solid var(--line);background:var(--card)">{perf}</div>')
    inner = (sbar() + P + H("Profil", 30, "margin:6px 0 12px") + beleg
      + f'<div style="margin-top:16px">{small("Einstellungen")}</div>' + box(setrows([("Sprache", "Wie das iPhone"), ("Herkunft der Preise", "Cardmarket, eBay verkauft"), ("Käufe wiederherstellen", "")]), "margin-top:6px")
      + f'<div style="display:flex;gap:10px;align-items:flex-start;margin-top:14px;font-size:13px">{ic("lock",20)}<span>Fotos werden nur zur Auswertung gesendet und nicht gespeichert.</span></div>'
      + f'<div style="margin-top:10px;font-size:12.5px;color:var(--mute);border-top:var(--bw) solid var(--line);padding-top:8px">Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden. Datenschutz · Bedingungen · Hilfe</div>'
      + '</div>' + dock(4))
    return frame(inner)

def s6_v2():
    g = lambda t, items: f'<div style="margin-top:14px">{small(t)}</div>' + box(setrows(items), "margin-top:6px")
    inner = (sbar() + P + H("Profil", 30, "margin:6px 0 8px")
      + box(row(f'<div><div style="font:700 15px var(--font)">Noch 4 von 5 gratis</div>{mute("Danach Monat 4,99 € oder Jahr 29,99 €")}</div>', f'<div>{notches(4)}</div>'))
      + g("Abo", [("Plan", "Gratis"), ("Käufe wiederherstellen", "")]) + g("App", [("Sprache", "Wie das iPhone"), ("Herkunft der Preise", "Cardmarket, eBay")])
      + g("Rechtliches", [("Datenschutz", ""), ("Bedingungen", ""), ("Hilfe", "")])
      + mute("Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden.", 12, "margin-top:10px") + '</div>' + dock(4))
    return frame(inner)

def s6_v3():
    plan = lambda t, p, d, on=False: box(f'<div style="padding:12px">{small(t)}{num(p,26,"display:block;margin:4px 0")}{mute(d,12)}</div>', "flex:1;" + ("border-width:3px;" if on else ""))
    inner = (sbar() + P + H("Profil", 30, "margin:6px 0 10px") + H("Zwei Pläne. Kein Wochenabo.", 22, "margin-bottom:10px")
      + f'<div style="display:flex;gap:10px">{plan("Monat","4,99 €","monatlich kündbar")}{plan("Jahr","29,99 €","= 2,50 € im Monat, 7 Tage gratis",True)}</div>'
      + mute("Abbuchung erst am 21.12.2026. Kündigen hier mit einem Tipper.", 13, "margin:10px 0")
      + btn("Jahr testen", None) + box(setrows([("Sprache", "Wie das iPhone"), ("Herkunft der Preise", "Cardmarket, eBay"), ("Datenschutz", ""), ("Hilfe", "")]), "margin-top:14px")
      + '</div>' + dock(4))
    return frame(inner)

def s6_v4():
    ausweis = (f'<div style="background:var(--ac2);color:var(--onv2);border:var(--bw) solid var(--line);border-radius:var(--radius);padding:16px;box-shadow:var(--sh);position:relative">'
               f'<div style="font:700 11px var(--font);letter-spacing:.1em;opacity:.85">SAMMLERAUSWEIS</div>{H("Jahresabo aktiv",28,"margin:6px 0")}'
               '<div style="display:flex;gap:18px;font-size:13px;margin-top:10px"><div>seit<br><b>14.12.2026</b></div><div>nächste Abbuchung<br><b>14.01.2027</b></div><div>Preis<br><b>29,99 €</b></div></div>'
               f'<div style="position:absolute;right:14px;top:14px">{coinart(46,"K")}</div></div>')
    inner = (sbar() + P + H("Profil", 30, "margin:6px 0 12px") + ausweis + btn("Abo kündigen", None, "margin-top:10px", True)
      + box(setrows([("Sprache", "Wie das iPhone"), ("Herkunft der Preise", "Cardmarket, eBay"), ("Käufe wiederherstellen", ""), ("Datenschutz", "")]), "margin-top:14px")
      + mute("Fotos werden nur zur Auswertung gesendet und nicht gespeichert. Unabhängig, nicht mit Herstellern oder Marktplätzen verbunden.", 12, "margin-top:12px")
      + '</div>' + dock(4))
    return frame(inner)

# ================================================================ 7 Gesamtbild (Ablauf auf einen Blick)
def mini(title, body):
    return (f'<div style="width:112px;flex:none"><div style="font:700 11px var(--font);margin-bottom:4px;text-align:center">{title}</div>'
            f'<div style="height:236px;border:2px solid var(--fg);border-radius:14px;background:var(--bg);overflow:hidden;padding:8px 6px;box-sizing:border-box;font-size:8px;line-height:1.25;position:relative">{body}</div></div>')
def arrow():
    return f'<div style="display:grid;place-items:center;width:10px;color:var(--mute)">{ic("chev",14)}</div>'
def blk(h, bg="var(--chip)", extra="", t=""):
    return f'<div style="height:{h}px;background:{bg};border:1px solid var(--line);border-radius:var(--radius);margin-bottom:4px;{extra}">{t}</div>'

def flow(title, sub, minis, note, stats=()):
    m = arrow().join(minis)
    st = "".join(f'<div style="flex:1;padding:10px 0;border-top:var(--bw) solid var(--line)">{num(a,40)}<div style="font-size:12px;color:var(--mute);margin-top:4px">{b}</div></div>' for a, b in stats)
    return frame(sbar() + P + H(title, 26, "margin:8px 0 4px") + mute(sub, 13, "margin-bottom:16px") + f'<div style="display:flex;gap:4px;justify-content:center">{m}</div>' + mute(note, 13, "margin:18px 0 18px;border-top:var(--bw) solid var(--line);padding-top:10px") + f'<div style="display:flex;gap:12px">{st}</div></div>')

def s7_mf():
    a = mini("Start", '<div style="display:flex;gap:3px">' + blk(40, extra="flex:1") + blk(40, extra="flex:1") + '</div>' + blk(50) + blk(18) + '<div style="display:flex;gap:3px">' + blk(36, extra="flex:1") + blk(36, extra="flex:1") + '</div><div style="position:absolute;left:0;right:0;bottom:0;height:20px;border-top:1px solid var(--line)"><i style="position:absolute;left:44px;top:-8px;width:20px;height:20px;border-radius:50%;background:var(--ac)"></i></div>')
    b = mini("Ergebnis", blk(70) + blk(10, "var(--fg)", "width:70%") + blk(6) + blk(30) + blk(40) + '<div style="height:14px;border-radius:8px;background:var(--ac)"></div>')
    c = mini("Portfolio", blk(10, "var(--fg)", "width:60%") + f'<svg width="98" height="40"><polyline points="0,34 20,28 40,30 60,18 80,20 98,6" style="fill:none;stroke:var(--ac);stroke-width:2"/></svg>' + blk(16) + blk(16) + blk(16) + blk(16))
    return flow("Ablauf beim Marktführer", "Nachzeichnung zum Vergleich, wird nie gebaut", [a, b, c], "Zwei Kacheln oben, Ergebnis mit großem Bild und Preistabelle, Sammlung als Kurs mit Linie.", (("4", "Tipper bis zum Wert"), ("1", "Preis je Erhaltung, keine Spanne"), ("–", "Urteil in Worten")))

def s7_emp():
    def step(n, t, body):
        return (f'<div style="display:flex;gap:12px;margin-bottom:12px"><div style="width:34px;flex:none;text-align:center">{num(n,30)}<div style="width:0;height:100%;margin:4px auto 0;border-left:var(--bw) dashed var(--line)"></div></div>'
                f'<div style="flex:1">{small(t)}<div style="margin-top:4px">{body}</div></div></div>')
    a = box(f'<div style="padding:8px 10px">{small("Sammlung · 214 Stück")}{num("1.180–1.640 €",26)}</div><div style="height:8px;background:var(--deco);border-top:var(--bw) solid var(--line)"></div>', "overflow:hidden") + f'<div style="margin-top:6px;background:var(--fg);color:var(--bg);border-radius:var(--radius);padding:10px 12px;display:flex;gap:8px;align-items:center">{ic("cam",22)}{H("Bestimmen",22)}</div>'
    b = box(f'<div style="padding:8px 10px;display:flex;gap:8px;align-items:center"><span style="font:800 11px var(--font);border:var(--bw) solid var(--line);padding:0 4px">DE</span><b>1. Auflage · Holo</b></div><div style="padding:0 10px 8px;font-size:12px;color:var(--mute)">Erkennst du an: Stempel „Edition 1“</div>', "border-width:3px;border-color:var(--ac)")
    c = (f'<div style="display:flex;gap:10px;align-items:center">{cardart(46,64)}<div>{stamp("w",13)}<div style="font:700 16px var(--font);margin-top:4px">Glurak · 4/102</div></div></div>'
         + box(f'<div style="padding:6px 10px">{num("300–550 €",28)}{wertband("300 €","550 €",30,55,("0 €","1.000 €"),10)}</div>', "margin-top:8px"))
    inner = (sbar() + P + H("Ein Fund, drei Schritte", 28, "margin:6px 0 4px") + mute("Unser Ablauf auf einen Blick · 3 Tipper bis zum Wert", 13, "margin-bottom:14px")
             + step("1", "Start: Wert-Etikett und Sucher", a) + step("2", "Nur wenn unsicher: Ausgabe wählen", b) + step("3", "Ergebnis: Stempel und Wertband", c) + '</div>' + dock(0))
    return frame(inner)

def s7_v2():
    a = mini("Kamera", blk(150, "var(--fg)") + blk(30, "var(--card)", "border-radius:10px 10px 0 0", '<div style="padding:3px;font:700 9px var(--font)">Glurak · Wertvoll</div>'))
    b = mini("Hochziehen", blk(40, "var(--fg)") + blk(150, "var(--card)", "", '<div style="padding:3px;font:700 9px var(--font)">300–550 €</div>'))
    return flow("Alles über der Kamera", "Ergebnis als Blatt, das man hochzieht", [a, b], "Schnell, aber Sammlung und Profil liegen weiter weg.", (("2", "Tipper bis zum Wert"), ("1", "Bildschirm für alles")))

def s7_v3():
    ms = [mini(f"Schritt {i+1}", blk(10, "var(--fg)", f"width:{30+i*30}%") + blk(90) + blk(30, "var(--ac)")) for i in range(3)]
    return flow("Geführt in Schritten", "Foto · Ausgabe · Wert, je ein Bildschirm mit Fortschritt", ms, "Sehr klar für Neue, für Vielsammler zu langsam.", (("5", "Tipper bis zum Wert"), ("3", "Bildschirme")))

def s7_v4():
    a = mini("Sammlung", blk(20, "var(--card)") + "".join(blk(20) for _ in range(6)) + '<div style="position:absolute;right:6px;bottom:24px;width:26px;height:26px;background:var(--ac);border-radius:var(--radius)"></div>')
    b = mini("Ergebnis", blk(22, "var(--v1)") + blk(70) + blk(40, "var(--card)"))
    return flow("Sammlung zuerst", "Start ist die Sammlung, Kamera als Knopf in der Ecke", [a, b], "Gut für Wiederkehrer mit großer Sammlung.", (("3", "Tipper bis zum Wert"), ("214", "Stück sofort sichtbar")))

# ---------------------------------------------------------------- Bewertung
W = {"A": 25, "B": 20, "C": 15, "D": 10, "E": 20, "F": 10}
def bw(A, B, C, D, E, F):
    d = dict(A=A, B=B, C=C, D=D, E=E, F=F)
    d["summe"] = round(sum(d[k] * W[k] for k in W) / 5, 1)
    return d

SICHT = ["Farbwelt", "Schrift", "Formen", "Symbole", "Anordnung Start", "Wortwahl"]
AUFB = ["a Hauptelement", "b Anordnung", "c Diagramme", "d Hauptknöpfe", "e Gruppierung", "f Aufteilung"]
def ab(sicht, aufb, mz, note=""):
    return {"sichtbar": [{"punkt": p, "wert": v} for p, v in zip(SICHT, sicht)],
            "aufbau": [{"punkt": p, "wert": v} for p, v in zip(AUFB, aufb)],
            "markenzeichen": mz, "ergebnis": note}

MZ = ["Wert-Etikett oben: Sammlungswert als Spanne mit eigenem Wertband (Skala mit Teilstrichen) und Strichcode-Kante – der Marktführer zeigt eine Einzelzahl in einer Zeile.",
      "Sucher-Feld „Bestimmen“: breites dunkles Feld mit Sucher-Ecken und Kartenumriss statt runder Kamera-Kreis/zwei Kacheln.",
      "Urteil-Stempel an jedem Fund (Wertvoll · Ein paar Euro · Kleinkram) schon in „Zuletzt bestimmt“."]
A_ = "anders"; S_ = "gleich"

SCREENS = [
 ("Startseite", [
   ("Zwei Kacheln oben, Kamera-Feld, Entdecken", s1_mf, "marktfuehrer", "Nachzeichnung CoinSnap/Collectr: Titel mit PRO-Knopf, zwei Kacheln „Bestimmen“ und „Zustand“ mit Symbol im Kreis, Kamera-Feld, Sammlungszeile, Entdecken-Artikel.", None, None),
   ("Wert-Etikett, Sucher-Feld, Urteil-Stempel", s1_emp, "empfehlung", "Anders als der Marktführer: Sammlungswert als Etikett mit Wertband ganz oben, ein breites Sucher-Feld statt zwei Kacheln, Zustand als zweiter Weg daneben mit ehrlichem Gratis-Zähler, zuletzt bestimmte Funde mit Urteil-Stempel. Ablauf wie gebaut (Umschalter, Bestimmen, Zustand, Kurzblick, Gratis).",
    bw(5, 5, 5, 4, 5, 4), ab([A_, A_, A_, A_, A_, A_], [A_, A_, A_, A_, A_, S_], MZ, "6/6 sichtbar, 5/6 Aufbau anders (f gleich: Start bleibt ein Bildschirm). Gegenprobe Graustufen: eigene Einschätzung „klar andere App“; Astra-Runde steht aus.")),
   ("Kamera randlos oben", s1_v2, "", "Halber Bildschirm Live-Kamera mit Umschalter darin, darunter zwei Knöpfe und Sammlungswert.", bw(5, 4, 4, 4, 4, 4), None),
   ("Laufband und Karte/Münze-Wahl", s1_v3, "", "Laufband mit letzten Werten, große Wahl Karte oder Münze, dann Foto-Knopf.", bw(4, 4, 4, 3, 4, 3), None),
   ("Funde zuerst", s1_v4, "", "Raster der letzten Funde mit Urteil, Bestimmen als breiter Knopf über der Leiste.", bw(4, 4, 4, 3, 3, 4), None)]),
 ("Kernablauf „Welche Ausgabe ist es?“", [
   ("Trefferliste mit Preis und Plus je Zeile", s2_mf, "marktfuehrer", "Nachzeichnung Collectr/CoinSnap: Foto, Filter-Chips, Trefferliste mit Preis und rundem Plus je Zeile (englische Namen, Preis vor der Ausgabe).", None, None),
   ("Ausgaben als Etiketten mit Erkennungs-Hinweis", s2_emp, "empfehlung", "Anders: Schrittleiste Foto · Ausgabe · Wert, jede Ausgabe als Etikett mit Sprach-Kürzel und „Erkennst du an:“, kein Preis, solange die Ausgabe offen ist (Messlatte Nr. 37), breiter Knopf unten. Ablauf wie gebaut (B3).",
    bw(5, 5, 5, 4, 5, 4), ab([A_, A_, A_, A_, A_, A_], [A_, A_, A_, A_, A_, A_], MZ[:2], "6/6 sichtbar, 6/6 Aufbau anders.")),
   ("Münze: Vorder- und Rückseite", s2_v2, "", "Dunkle Kamera mit zwei Kreisen Vorderseite ✓ / Rückseite und Grund, warum die Rückseite nötig ist.", bw(5, 4, 5, 4, 4, 4), None),
   ("Ausgaben als Bild-Kacheln", s2_v3, "", "Drei Bild-Kacheln nebeneinander, Sprache ändern, „Weiß ich nicht“.", bw(4, 3, 4, 4, 4, 3), None),
   ("Frage für Frage", s2_v4, "", "Eine Ja/Nein-Frage zum Erkennungsmerkmal statt Liste.", bw(4, 5, 5, 2, 5, 4), None)]),
 ("Menüleiste", [
   ("Standard-Leiste, runder Kamera-Kreis", s3_mf, "marktfuehrer", "Nachzeichnung: fünf Reiter mit großem rundem Kamera-Kreis in der Mitte, Wörter klein.", None, None),
   ("Flache Leiste, Sucher-Knopf mit Wort", s3_emp, "empfehlung", "Anders: eckiger Sucher-Knopf mit Wort „Bestimmen“, aktiver Platz mit Strich oben und Großbuchstaben, Linie statt Schatten. Plätze wie gebaut: Start · Sammlung · [Kamera] · Wert · Profil.",
    bw(5, 5, 4, 5, 4, 5), ab([A_, A_, A_, A_, S_, A_], [S_, S_, S_, A_, A_, A_], ["Sucher-Knopf mit Wort", "Strich-Markierung des aktiven Platzes"], "5/6 sichtbar, 3/6 Aufbau anders (a–c gleich: Menüleiste unten ist Apple-Standard, erlaubt).")),
   ("Schwebende Kapsel", s3_v2, "", "Leiste als schwebende Kapsel mit gefülltem Kamera-Knopf (bisheriger Bau).", bw(5, 4, 4, 5, 3, 4), None),
   ("Breiter Knopf über vier Reitern", s3_v3, "", "Bestimmen als breiter Knopf über der Leiste, darunter nur vier Reiter.", bw(5, 5, 4, 4, 4, 3), None),
   ("Daumen-Knopf rechts", s3_v4, "", "Großer eckiger Knopf rechts unten im Daumenbereich, vier Reiter links.", bw(4, 4, 4, 3, 4, 3), None)]),
 ("Sammlung", [
   ("Portfolio mit Kurslinie", s4_mf, "marktfuehrer", "Nachzeichnung Collectr: Gesamtwert als Einzelzahl mit Prozent, Linien-Diagramm, Zeitraum-Chips, Kartenliste mit Kursänderung.", None, None),
   ("Ordner mit Fächer-Streifen", s4_emp, "empfehlung", "Anders: Gesamtwert als Spanne mit Wertband statt Kurslinie, Ordner-Zeilen mit Füllstand der letzten Seite als neun Fächer und wertvollstem Stück; Liste/Seiten-Umschalter wie gebaut.",
    bw(5, 4, 5, 4, 5, 4), ab([A_, A_, A_, A_, A_, A_], [A_, A_, A_, S_, A_, A_], MZ[:1] + ["Fächer-Streifen als Füllstand"], "6/6 sichtbar, 5/6 Aufbau anders.")),
   ("Ordnerseite zu neun", s4_v2, "", "Echte Albumseite 3×3 mit leeren Fächern und Seitenpunkten.", bw(4, 4, 4, 3, 5, 3), None),
   ("Wertvollste zuerst", s4_v3, "", "Umschalter Karten/Münzen, sortiert nach Wert, Urteil vor jeder Zeile.", bw(5, 5, 4, 4, 4, 5), None),
   ("Regal mit Buchrücken", s4_v4, "", "Ordner als Buchrücken im Regal, Höhe = Anzahl.", bw(3, 3, 4, 2, 5, 2), None)]),
 ("Ergebnis mit Urteil und Wertspanne", [
   ("Großes Bild, Regler, Preistabelle", s5_mf, "marktfuehrer", "Nachzeichnung CoinSnap: großes Bild oben, Name, Land/Jahr, Seltenheits-Regler, Preis je Erhaltung als Tabelle, breiter Knopf „Zur Sammlung“.", None, None),
   ("Urteil-Stempel, Etikett, Wertband", s5_emp, "empfehlung", "Anders: Urteil-Stempel zuerst, Bild klein neben dem Etikett (Set, Nummer, Auflage, „Deutsch · ändern“, Seltenheit als 5 Felder), Wert als Spanne mit Wertband, Quelle und Abrufzeit, Zustand in drei Worten; zwei Knöpfe nebeneinander. Bausteine wie gebaut (VerdictBand, RarityMeter, SoldItemsButton).",
    bw(5, 4, 5, 4, 5, 4), ab([A_, A_, A_, A_, A_, A_], [A_, A_, A_, A_, A_, A_], MZ, "6/6 sichtbar, 6/6 Aufbau anders.")),
   ("Münze beidseitig mit Rat", s5_v2, "", "Vorder- und Rückseite nebeneinander, Datenblatt, Rat Einzeln/Paket/Behalten.", bw(4, 4, 5, 4, 4, 4), None),
   ("Wert-Leiter je Zustand", s5_v3, "", "Wert je Zustand als Leiter mit markierter eigener Münze.", bw(4, 4, 5, 4, 4, 4), None),
   ("Rat zuerst", s5_v4, "", "Drei Wege Einzeln, Paket, Behalten mit Summen; Wert klein oben.", bw(4, 4, 4, 2, 5, 4), None)]),
 ("Profil mit Abo-Karte", [
   ("Premium-Banner und lange Liste", s6_mf, "marktfuehrer", "Nachzeichnung: goldenes „Premium holen“-Banner oben, dann Einstellungsliste mit Teilen/Bewerten.", None, None),
   ("Abo als Beleg mit Abreißkante", s6_emp, "empfehlung", "Anders: Abo als Beleg mit Abbuchungsdatum, Ende der Gratis-Woche, Kündigen in einem Tipper und „kein Wochenabo“; wenige Einstellungen, Datenschutz-Satz, „unabhängig“. Wie gebaut (Abo oben, CoreSettingsLayout).",
    bw(5, 5, 5, 4, 5, 4), ab([A_, A_, A_, A_, A_, A_], [A_, A_, S_, A_, A_, A_], ["Beleg mit Abreißkante", "Abbuchung als Datum"], "6/6 sichtbar, 5/6 Aufbau anders.")),
   ("Gruppierte Liste mit Gratis-Zähler", s6_v2, "", "iPhone-artige Gruppen, oben Gratis-Zähler als Felder.", bw(4, 5, 4, 5, 3, 5), None),
   ("Zwei Pläne nebeneinander", s6_v3, "", "Monat und Jahr nebeneinander, „Kein Wochenabo“ als Titel.", bw(4, 4, 5, 3, 4, 4), None),
   ("Sammlerausweis", s6_v4, "", "Abo als Ausweis-Karte mit Daten, Kündigen darunter.", bw(4, 4, 4, 3, 4, 4), None)]),
 ("Gesamtbild (Ablauf)", [
   ("Kacheln → Bild + Tabelle → Kurslinie", s7_mf, "marktfuehrer", "Nachzeichnung des Ablaufs beim Marktführer in drei Bildschirmen.", None, None),
   ("Etikett → Ausgabe → Stempel", s7_emp, "empfehlung", "Unser Ablauf: Wert-Etikett und Sucher, Ausgabe nur bei Unsicherheit, Urteil-Stempel und Wertband; drei Tipper bis zum Wert.",
    bw(5, 4, 5, 4, 5, 4), ab([A_, A_, A_, A_, A_, A_], [A_, A_, A_, A_, A_, A_], MZ, "6/6 sichtbar, 6/6 Aufbau anders.")),
   ("Alles über der Kamera", s7_v2, "", "Ergebnis als hochziehbares Blatt über der Kamera.", bw(5, 3, 4, 3, 4, 3), None),
   ("Geführt in Schritten", s7_v3, "", "Je Schritt ein Bildschirm mit Fortschritt.", bw(3, 4, 4, 4, 3, 4), None),
   ("Sammlung zuerst", s7_v4, "", "Start ist die Sammlung, Kamera-Knopf in der Ecke.", bw(4, 4, 4, 3, 4, 4), None)]),
]

def build():
    bild = []
    for nr, (titel, vs) in enumerate(SCREENS, 1):
        var = []
        for name, fn, marke, text, bew, abst in vs:
            v = {"name": name, "marke": marke, "text": text, "html": fn()}
            if marke == "marktfuehrer":
                v["bild_repo"] = f"Apps/Kartenwert/entwuerfe/bilder/{nr}-marktfuehrer.jpg"
            if marke == "empfehlung":
                v["bild_repo"] = f"Apps/Kartenwert/entwuerfe/bilder/{nr}-empfehlung.jpg"
            if bew: v["bewertung"] = bew
            if abst: v["abstand"] = abst
            var.append(v)
        bild.append({"titel": titel, "varianten": var})
    doc = {
     "id": "kartenwert-entwuerfe", "projekt": "kartenwert", "art": "entscheidung",
     "frage": "Für „Kartenwert“ wird mit Platz 1 je Bildschirm und dem Grundstil „Grading-Etikett“ gebaut (Vorab-Zusage 14.12. 18:15). Möchten Sie später etwas ändern?",
     "warum": "Die fünf Grundstile stammen aus der Welt der Sammler: Grading-Etikett, Münzkapsel, Börsen-Kursblatt, Auktionskatalog und Stickeralbum. Der bisherige Petrol-Kopf mit weißen runden Karten fällt weg (Einheitslook). Abläufe bleiben wie gebaut, nur Aussehen und Aufbau werden eigenständig.",
     "stile": STILE, "bildschirme": bild,
     "optionen": ["Passt so", "Ich möchte etwas ändern (bitte im Kommentar, z. B. „Stil 3, Start D“)"], "empfehlung": 0,
     "prio": 2, "status": "offen", "quelle": "Apps/Kartenwert/entwuerfe/kartenwert-entwuerfe.json (Zweig claude/kartenwert-leitbild)",
     "erstellt": "2026-12-14T19:00:00Z",
     "bewertung": {"regel": "SOLL.md 17:00/17:15/17:30/18:15, Gewichte A25 B20 C15 D10 E20 F10, Summe = Σ Punkte×Gewicht/5 (max. 100); Bewerter: App-Chat; Astra-Runde steht aus", "datei": "Apps/Kartenwert/entwuerfe/bewertung.md"},
     "zweig": "claude/kartenwert-leitbild"}
    return doc

if __name__ == "__main__":
    doc = build()
    for b in doc["bildschirme"]:
        for v in b["varianten"]:
            n = len(v["html"].encode())
            flag = "  <-- zu groß" if n > 8600 else ""
            print(f'{b["titel"][:22]:22} {v["marke"]:12} {n:6}{flag}  {v["name"]}')
    json.dump(doc, open(os.path.join(HERE, "kartenwert-entwuerfe.json"), "w"), ensure_ascii=False, indent=1)
    print("ok")
