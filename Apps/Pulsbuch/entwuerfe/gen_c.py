#!/usr/bin/env python3
"""Pulsbuch · Entwurfssatz C (SOLL.md Nachträge 15:40–18:15): 5 eigene Grundstile, je Bildschirm 5 Varianten
(1 × Marktführer SmartBP nachgezeichnet, 4 eigene, 1 Empfehlung). Alle Bildschirme nutzen nur CSS-Variablen der Stile,
damit ein Stilwechsel alles umfärbt. Ausgabe: entwuerfe/c/entwuerfe.json und entwuerfe/c/auswahl.html.
Alle Zahlen sind Beispiele."""
import json, html, pathlib

HIER = pathlib.Path(__file__).parent / "c"
HIER.mkdir(exist_ok=True)

def gf(*fam):
    return ('<link href="https://fonts.googleapis.com/css2?' + "&".join("family=" + f for f in fam)
            + '&display=swap" rel="stylesheet">')

# ---------------------------------------------------------------- Grundstile
STILE = [
 {"id": "saeule", "name": "Quecksilbersäule", "marke": "empfehlung",
  "inspiration": "Klassisches Quecksilber-Blutdruckgerät nach Riva-Rocci (Glasröhre mit mm-Hg-Skala, Messingfuß, Etikett der Praxis)",
  "text": "Übernommen vom Messgerät: die senkrechte mm-Hg-Skala mit Teilstrichen als Markenzeichen (Startseite, Diagramm), schmale Zahlen wie auf der Skala, Etiketten statt Karten. Bewusst eigen: Pflaume statt Quecksilber-Silber als Hauptfarbe, Honig nur für die eine Handlung je Bildschirm, kühles Hellgrau statt Creme. Warum passend: Zielgruppe 50+ misst morgens und abends; große, ruhige Zahlen, Kontrast über 11:1, nichts Rotes, das erschreckt. Weit weg vom Blau-Rot des Marktführers.",
  "fonts": gf("Sofia+Sans+Extra+Condensed:wght@600;800", "Schibsted+Grotesk:wght@400;500;700", "Azeret+Mono:wght@500;700"),
  "vars": {"--bg": "#EEF0F2", "--fg": "#15171A", "--mute": "#545A62", "--ac": "#5B2A6E", "--ac2": "#F2A93B", "--onac": "#FFFFFF",
           "--onac2": "#1E1206", "--card": "#FFFFFF", "--line": "#15171A", "--soft": "#D9DCE1", "--radius": "3px", "--bw": "1.5px",
           "--font": "'Schibsted Grotesk', Arial, sans-serif", "--font-head": "'Sofia Sans Extra Condensed', 'Arial Narrow', sans-serif",
           "--font-num": "'Azeret Mono', ui-monospace, monospace", "--tt": "uppercase", "--hw": "800",
           "--tick": "repeating-linear-gradient(0deg,#15171A 0 1px,transparent 1px 8px)"}},
 {"id": "praxis", "name": "Praxisblatt", "marke": "",
  "inspiration": "Blutdruck-Protokollblatt der Hausarztpraxis (vorgedruckte Tabelle, Durchschlag, Kugelschreiber-Einträge)",
  "text": "Übernommen: Tabellenlinien, Spalten Morgen/Abend, Einträge wie mit Kugelschreiber in Tintenblau-Schwarz. Bewusst eigen: Kopierstift-Grünblau nur für Linien, Senf als Markierung über dem Zielbereich, Schreibmaschinen-Titel. Warum passend: genau dieses Blatt kennen Patienten vom Arzt, der Bericht sieht danach aus.",
  "fonts": gf("Courier+Prime:wght@400;700", "Public+Sans:wght@400;600;800"),
  "vars": {"--bg": "#FFFFFF", "--fg": "#1B2330", "--mute": "#5A6472", "--ac": "#1D5E73", "--ac2": "#E0B000", "--onac": "#FFFFFF",
           "--onac2": "#1B2330", "--card": "#F6F8FA", "--line": "#9DB3BF", "--soft": "#E3EAEE", "--radius": "0px", "--bw": "1px",
           "--font": "'Public Sans', Arial, sans-serif", "--font-head": "'Courier Prime', 'Courier New', monospace",
           "--font-num": "'Courier Prime', 'Courier New', monospace", "--tt": "none", "--hw": "700",
           "--tick": "repeating-linear-gradient(0deg,#9DB3BF 0 1px,transparent 1px 24px)"}},
 {"id": "abend", "name": "Abendmessung", "marke": "",
  "inspiration": "Nachttischlampe und Leuchtziffern eines Radioweckers: gemessen wird abends im Halbdunkel",
  "text": "Übernommen: dunkler Grund, warm leuchtende Ziffern, eine einzige Lichtquelle (Bernstein). Bewusst eigen: Aubergine statt Schwarz, Ziffern in Segment-naher Monospace, keine Verläufe, kein Glas. Warum passend: blendet abends nicht, Zahlen bleiben riesig.",
  "fonts": gf("Red+Hat+Mono:wght@500;700", "Red+Hat+Text:wght@400;500;700", "Red+Hat+Display:wght@700;900"),
  "vars": {"--bg": "#1A1320", "--fg": "#F3E9DA", "--mute": "#A99BB1", "--ac": "#FFB547", "--ac2": "#FFB547", "--onac": "#1A1320",
           "--onac2": "#1A1320", "--card": "#251C2D", "--line": "#4A3C55", "--soft": "#2F2438", "--radius": "10px", "--bw": "1px",
           "--font": "'Red Hat Text', Arial, sans-serif", "--font-head": "'Red Hat Display', Arial, sans-serif",
           "--font-num": "'Red Hat Mono', ui-monospace, monospace", "--tt": "none", "--hw": "900",
           "--tick": "repeating-linear-gradient(0deg,#4A3C55 0 1px,transparent 1px 8px)"}},
 {"id": "dose", "name": "Wochendose", "marke": "",
  "inspiration": "Tabletten-Wochendose mit sieben farbigen Fächern und Klappdeckeln",
  "text": "Übernommen: sieben Fächer als Wochenstreifen, Deckel-Farben je Tageszeit, runde Kunststoff-Kanten. Bewusst eigen: nur zwei Deckelfarben (Morgen Koralle, Abend Mitternacht), Rest weiß, keine Pastell-Verläufe. Warum passend: die Dose steht neben dem Messgerät; die App erinnert an dieselbe Routine.",
  "fonts": gf("Lexend:wght@400;600;800", "Lexend+Zetta:wght@700"),
  "vars": {"--bg": "#FFFFFF", "--fg": "#1C2340", "--mute": "#5D6380", "--ac": "#1C2340", "--ac2": "#FF6F59", "--onac": "#FFFFFF",
           "--onac2": "#1C2340", "--card": "#F2F3F7", "--line": "#1C2340", "--soft": "#E4E6EE", "--radius": "18px", "--bw": "2px",
           "--font": "'Lexend', Arial, sans-serif", "--font-head": "'Lexend Zetta', Arial, sans-serif",
           "--font-num": "'Lexend', Arial, sans-serif", "--tt": "none", "--hw": "700",
           "--tick": "repeating-linear-gradient(90deg,#1C2340 0 2px,transparent 2px 14px)"}},
 {"id": "ekg", "name": "Messstreifen", "marke": "",
  "inspiration": "Thermo-Druckstreifen eines Praxis-Messgeräts (Millimeter-Raster, Nadeldruck, abgerissene Kante)",
  "text": "Übernommen: Millimeter-Raster in zartem Zinnoberrosa, Nadeldruck-Ziffern, gezackte Abrisskante als Trenner. Bewusst eigen: Schwarz als Hauptfarbe, Zinnober nur im Raster, keine Herzkurve als Kitsch. Warum passend: wirkt wie ein echtes Messprotokoll, sachlich und prüfbar.",
  "fonts": gf("DotGothic16", "Instrument+Sans:wght@400;600;700"),
  "vars": {"--bg": "#FFF8F6", "--fg": "#111111", "--mute": "#5E5552", "--ac": "#111111", "--ac2": "#E8553D", "--onac": "#FFFFFF",
           "--onac2": "#FFFFFF", "--card": "#FFFFFF", "--line": "#111111", "--soft": "#F6D9D2", "--radius": "0px", "--bw": "2px",
           "--font": "'Instrument Sans', Arial, sans-serif", "--font-head": "'Instrument Sans', Arial, sans-serif",
           "--font-num": "'DotGothic16', ui-monospace, monospace", "--tt": "uppercase", "--hw": "700",
           "--tick": "repeating-linear-gradient(0deg,#F2C2B7 0 1px,transparent 1px 6px),repeating-linear-gradient(90deg,#F2C2B7 0 1px,transparent 1px 6px)"}},
]

# ---------------------------------------------------------------- Bausteine
def ph(inner):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);'
            'font:16px/1.35 var(--font);box-sizing:border-box">'
            '<div style="display:flex;justify-content:space-between;padding:14px 28px 4px;font:600 15px var(--font)">'
            '<span>9:41</span><span>&#9679;&#9679;&#9679; &#9646;</span></div>' + inner + '</div>')

HEAD = "font-family:var(--font-head);font-weight:var(--hw);text-transform:var(--tt);letter-spacing:.02em"
NUM = "font-family:var(--font-num);font-variant-numeric:tabular-nums"
LBL = "font:700 12px var(--font);letter-spacing:.08em;text-transform:uppercase;color:var(--mute)"

def h1(t, sub=""):
    s = f'<div style="padding:10px 22px 6px"><div style="{HEAD};font-size:38px;line-height:1">{t}</div>'
    if sub:
        s += f'<div style="font-size:15px;color:var(--mute);margin-top:4px">{sub}</div>'
    return s + "</div>"

def etikett(t, on=False):
    st = ("background:var(--ac);color:var(--onac);border-color:var(--ac)" if on else "background:transparent;color:var(--fg)")
    return (f'<span style="display:inline-block;border:var(--bw) solid var(--line);border-radius:var(--radius);padding:5px 10px;'
            f'font:600 14px var(--font);margin:0 6px 6px 0;{st}">{t}</span>')

def knopf(t, bottom=96):
    return (f'<div style="position:absolute;left:18px;right:18px;bottom:{bottom}px;background:var(--ac2);color:var(--onac2);'
            f'border-radius:var(--radius);padding:17px 0;text-align:center;{HEAD};font-size:24px">{t}</div>')

def leiste(on=0, mitte="Eintragen", art="etikett"):
    tabs = ["Heute", "Verlauf", "", "Bericht", "Ich"]
    out = ('<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:var(--bw) solid var(--line);'
           'display:flex;justify-content:space-around;align-items:flex-start;padding-top:10px;font:600 13px var(--font)">')
    for i, t in enumerate(tabs):
        if i == 2:
            if art == "etikett":
                out += (f'<div style="background:var(--ac);color:var(--onac);border-radius:var(--radius);padding:9px 14px;margin-top:-2px;'
                        f'{HEAD};font-size:17px">+ {mitte}</div>')
            elif art == "rund":
                out += ('<div style="width:56px;height:56px;border-radius:50%;background:var(--ac);color:var(--onac);margin-top:-22px;'
                        'display:grid;place-items:center;font-size:30px">+</div>')
            continue
        st = ("color:var(--fg);border-top:3px solid var(--ac);padding-top:6px" if i == on
              else "color:var(--mute);border-top:3px solid transparent;padding-top:6px")
        out += f'<div style="{st}">{t}</div>'
    return out + "</div>"

def saeule(sys=128, dia=82, x=22, top=0, h=430, w=64, lo=60, hi=180, ziel=(135, 85), label=True):
    """Senkrechte mm-Hg-Skala mit Zielbereich, oberem und unterem Wert (Markenzeichen)."""
    def y(v):
        return h - (v - lo) / (hi - lo) * h
    s = f'<div style="position:absolute;left:{x}px;top:{top}px;width:{w}px;height:{h}px">'
    s += (f'<div style="position:absolute;left:{w-14}px;top:0;width:14px;height:{h}px;background:var(--tick)"></div>')
    for v in range(lo, hi + 1, 20):
        s += (f'<div style="position:absolute;left:0;top:{y(v)-8}px;width:{w-18}px;text-align:right;{NUM};font-size:11px;'
              f'color:var(--mute)">{v}</div>')
    zt, zb = y(ziel[0]), y(ziel[1] - 25)
    s += (f'<div style="position:absolute;left:{w+2}px;top:{zt}px;width:18px;height:{zb-zt}px;background:var(--soft);'
          f'border-left:var(--bw) solid var(--line)"></div>')
    s += (f'<div style="position:absolute;left:{w+8}px;top:{y(sys)}px;width:6px;height:{y(dia)-y(sys)}px;background:var(--ac)"></div>')
    for v in (sys, dia):
        s += (f'<div style="position:absolute;left:{w-16}px;top:{y(v)-2}px;width:44px;height:4px;background:var(--ac)"></div>')
        if label:
            s += (f'<div style="position:absolute;left:{w+32}px;top:{y(v)-11}px;{NUM};font-size:14px;font-weight:700">{v}</div>')
    return s + "</div>"

def zeile(l, r, sub="", fett=False):
    return (f'<div style="display:flex;justify-content:space-between;align-items:baseline;padding:11px 0;border-bottom:var(--bw) solid var(--soft)">'
            f'<span style="font-size:16px;{"font-weight:700" if fett else ""}">{l}'
            + (f'<br><span style="font-size:13px;color:var(--mute)">{sub}</span>' if sub else "")
            + f'</span><span style="{NUM};font-size:17px">{r}</span></div>')

# Beispielwerte (14 Messungen, 7 Tage)
WOCHE = [("Mo", 131, 84, 124, 79), ("Di", 138, 87, 126, 80), ("Mi", 129, 83, 121, 77), ("Do", 133, 85, 128, 81),
         ("Fr", 127, 82, 119, 76), ("Sa", 136, 86, 125, 80), ("So", 128, 82, None, None)]

# ---------------------------------------------------------------- Bildschirme
def start():
    v = []
    # Marktführer
    v.append({"name": "So macht es der Marktführer (SmartBP)", "marke": "marktfuehrer",
      "text": "Nachgezeichnet: farbige Kopfleiste, großer Knopf „Messung hinzufügen“ oben, Karte „Letzte Messung“ mit Farbband nach Leitlinie, kleines Liniendiagramm, Liste der letzten Werte, rundes Plus. Nur zum Vergleich, wird nie gebaut.",
      "html": ph('<div style="background:var(--ac);color:var(--onac);padding:12px 20px 16px;font:700 22px var(--font)">Zusammenfassung</div>'
        '<div style="margin:14px 16px;background:var(--ac);color:var(--onac);border-radius:12px;padding:14px;text-align:center;font:700 18px var(--font)">+ Messung hinzufügen</div>'
        '<div style="margin:0 16px;background:var(--card);border-radius:12px;padding:14px;box-shadow:0 2px 8px rgba(0,0,0,.12)">'
        '<div style="font-size:13px;color:var(--mute)">Letzte Messung · Heute 7:12</div><div style="display:flex;align-items:center;gap:12px;margin-top:6px">'
        '<div style="width:8px;height:54px;background:#E5B300;border-radius:4px"></div><div style="font:700 40px var(--font)">128/82</div>'
        '<div style="font-size:14px;color:var(--mute)">Puls 64<br>Erhöht</div></div></div>'
        '<div style="margin:14px 16px;background:var(--card);border-radius:12px;height:150px;box-shadow:0 2px 8px rgba(0,0,0,.12);position:relative">'
        '<svg width="358" height="150"><polyline points="20,60 70,40 120,70 170,50 220,75 270,45 330,62" fill="none" stroke="var(--ac)" stroke-width="3"/>'
        '<polyline points="20,110 70,100 120,115 170,105 220,118 270,102 330,110" fill="none" stroke="var(--mute)" stroke-width="3"/></svg></div>'
        '<div style="margin:0 16px;font:700 16px var(--font)">Neueste</div>'
        + "".join(f'<div style="margin:6px 16px;display:flex;justify-content:space-between;padding:8px 0;border-bottom:1px solid var(--soft)"><span>{d}</span><span>{a}/{b}</span></div>' for d, a, b, *_ in WOCHE[:3])
        + leiste(0, art="rund"))})
    # Empfehlung: Säule
    v.append({"name": "Säule und Tagesetiketten", "marke": "",
      "text": "Der letzte Wert steht auf einer senkrechten mm-Hg-Skala neben dem eigenen Zielbereich (Markenzeichen 1), daneben die Zahlen groß. Darunter zwei Etiketten „Morgen erledigt / Abend offen“ (Markenzeichen 2) und ein breiter Knopf unten statt rundem Plus.",
      "html": ph(h1("Heute", "Montag, 14. Dezember")
        + '<div style="position:relative;height:360px">' + saeule(x=22, top=8, h=340, label=False)
        + f'<div style="position:absolute;left:142px;top:16px"><div style="{LBL}">Morgens · 7:12</div>'
          f'<div style="{NUM};font-size:64px;font-weight:700;line-height:1.05">128</div>'
          f'<div style="{NUM};font-size:64px;font-weight:700;line-height:1.05;color:var(--mute)">82</div>'
          f'<div style="font-size:15px;margin-top:6px">mm Hg · Puls <b style="{NUM}">64</b></div>'
          f'<div style="margin-top:14px;border-left:4px solid var(--ac);padding-left:10px;font-size:15px">Im eigenen Zielbereich<br><span style="color:var(--mute)">unter 135 zu 85</span></div></div></div>'
        + '<div style="display:flex;gap:10px;padding:4px 18px">'
          '<div style="flex:1;border:var(--bw) solid var(--line);border-radius:var(--radius);padding:10px"><div style="' + LBL + '">Morgen</div><div style="font:700 18px var(--font)">&#10003; erledigt</div></div>'
          '<div style="flex:1;border:var(--bw) dashed var(--line);border-radius:var(--radius);padding:10px"><div style="' + LBL + '">Abend</div><div style="font:700 18px var(--font)">offen · 20:00</div></div></div>'
        + knopf("Wert eintragen") + leiste(0))})
    # Wochenstreifen
    cols = ""
    for d, a, b, c, e in WOCHE:
        cols += (f'<div style="flex:1;text-align:center"><div style="height:150px;position:relative;border-left:var(--bw) solid var(--soft)">'
                 f'<div style="position:absolute;left:30%;width:8px;top:{(180-a)*1.25}px;height:{(a-b)*1.25}px;background:var(--ac)"></div>'
                 + (f'<div style="position:absolute;left:58%;width:8px;top:{(180-c)*1.25}px;height:{(c-e)*1.25}px;background:var(--ac2)"></div>' if c else "")
                 + f'</div><div style="font:600 13px var(--font);margin-top:4px">{d}</div></div>')
    v.append({"name": "Wochenstreifen zuerst", "marke": "",
      "text": "Hauptelement ist die Woche: je Tag zwei Spannen (morgens, abends). Der letzte Wert steht klein darüber; Eintragen über das Etikett in der Leiste.",
      "html": ph(h1("Diese Woche", "7 Tage · 13 Messungen")
        + f'<div style="padding:4px 22px;{NUM};font-size:30px;font-weight:700">128/82 <span style="font:500 14px var(--font);color:var(--mute)">heute 7:12</span></div>'
        + f'<div style="display:flex;padding:12px 18px 0">{cols}</div>'
        + '<div style="padding:12px 22px;font-size:14px;color:var(--mute)">&#9632; morgens &nbsp; <span style="color:var(--ac2)">&#9632;</span> abends</div>'
        + '<div style="margin:6px 22px;border-top:var(--bw) solid var(--line);padding-top:10px">' + zeile("Mittel morgens", "132/84") + zeile("Mittel abends", "124/79") + '</div>'
        + leiste(0))})
    # Protokollzeile
    rows = "".join(f'<tr><td style="padding:7px 0">{d}</td><td style="{NUM}">{a}/{b}</td><td style="{NUM}">{(str(c)+"/"+str(e)) if c else "—"}</td></tr>' for d, a, b, c, e in WOCHE[::-1][:6])
    v.append({"name": "Protokollblatt mit heutiger Zeile", "marke": "empfehlung",
      "text": "Oben die heutige Zeile des Protokolls zum Ausfüllen (Morgen/Abend), darunter die letzten Tage als Tabelle wie beim Arzt.",
      "html": ph(h1("Protokoll")
        + '<div style="margin:6px 18px;border:var(--bw) solid var(--line);border-radius:var(--radius)"><div style="display:flex">'
          f'<div style="flex:1;padding:12px;border-right:var(--bw) solid var(--line)"><div style="{LBL}">Heute morgen</div><div style="{NUM};font-size:30px;font-weight:700">128/82</div></div>'
          f'<div style="flex:1;padding:12px;background:var(--soft)"><div style="{LBL}">Heute abend</div><div style="font:700 20px var(--font);margin-top:6px">+ eintragen</div></div></div></div>'
        + f'<table style="margin:14px 22px;width:346px;border-collapse:collapse;font-size:16px"><tr style="{LBL}"><td>Tag</td><td>Morgen</td><td>Abend</td></tr>{rows}</table>'
        + leiste(0))})
    # Satz
    v.append({"name": "Ein Satz statt Kacheln", "marke": "",
      "text": "Die Woche in einem großen Satz mit drei Schriftstufen, darunter nur der letzte Wert und der Knopf. Sehr ruhig, wenig Zahlen.",
      "html": ph('<div style="padding:30px 24px 0"><div style="' + LBL + '">Woche bis heute</div>'
        f'<div style="{HEAD};font-size:44px;line-height:1.02;margin-top:8px">Ihr Mittel: <span style="color:var(--ac)">129 zu 82</span>. Im eigenen Zielbereich.</div>'
        '<div style="font-size:16px;color:var(--mute);margin-top:12px">13 Messungen, 2 über 135 zu 85 (Di, Sa morgens).</div></div>'
        f'<div style="margin:30px 24px;border-top:var(--bw) solid var(--line);padding-top:12px"><div style="{LBL}">Zuletzt · heute 7:12</div><div style="{NUM};font-size:40px;font-weight:700">128/82 <span style="font-size:18px">&#9829; 64</span></div></div>'
        + knopf("Wert eintragen") + leiste(0))})
    return {"titel": "Startseite „Heute“", "varianten": v}

def eintragen():
    v = []
    v.append({"name": "So macht es der Marktführer (SmartBP)", "marke": "marktfuehrer",
      "text": "Nachgezeichnet: Formular mit Datum/Uhrzeit, drei Drehräder für oben/unten/Puls, Notizfeld, „Sichern“ oben rechts in der Kopfleiste.",
      "html": ph('<div style="background:var(--ac);color:var(--onac);padding:12px 20px 16px;display:flex;justify-content:space-between;font:700 18px var(--font)"><span>Abbrechen</span><span>Neue Messung</span><span>Sichern</span></div>'
        + '<div style="margin:14px 16px;background:var(--card);border-radius:12px;padding:0 14px">' + zeile("Datum", "14.12.2026") + zeile("Uhrzeit", "07:12") + '</div>'
        + '<div style="margin:0 16px;background:var(--card);border-radius:12px;height:220px;display:flex;justify-content:space-around;align-items:center;font:600 24px var(--font)">'
        + "".join(f'<div style="text-align:center;color:var(--mute)">{a}<br><span style="color:var(--fg);font-size:34px">{b}</span><br>{c}<div style="font-size:13px">{l}</div></div>' for a, b, c, l in [(127, 128, 129, "Systolisch"), (81, 82, 83, "Diastolisch"), (63, 64, 65, "Puls")])
        + '</div><div style="margin:14px 16px;background:var(--card);border-radius:12px;padding:14px;color:var(--mute)">Notizen …</div>')})
    keys = "".join(f'<div style="background:var(--card);border:var(--bw) solid var(--soft);border-radius:var(--radius);padding:13px 0;text-align:center;{NUM};font-size:26px">{k}</div>' for k in "123456789")
    keys += f'<div></div><div style="background:var(--card);border:var(--bw) solid var(--soft);border-radius:var(--radius);padding:13px 0;text-align:center;{NUM};font-size:26px">0</div><div style="padding:13px 0;text-align:center;font-size:22px">&#9003;</div>'
    feld = lambda l, w, on: (f'<div style="flex:1;border-bottom:{"4px solid var(--ac)" if on else "var(--bw) solid var(--line)"};padding:6px 4px">'
                             f'<div style="{LBL}">{l}</div><div style="{NUM};font-size:44px;font-weight:700;{"" if w else "color:var(--soft)"}">{w or "––"}</div></div>')
    v.append({"name": "Drei Felder, springt selbst weiter, Etiketten", "marke": "empfehlung",
      "text": "Drei Zahlenfelder nebeneinander, nach drei Ziffern springt der Zeiger weiter; Tageszeit wird als Etikett gesetzt, Stichworte als Etiketten, breiter Knopf „Speichern“. 3 Zahlen + 1 Tipp.",
      "html": ph(h1("Eintragen", "heute · 7:12 · Etikett „Morgen“ gesetzt")
        + '<div style="display:flex;gap:14px;padding:6px 22px">' + feld("Oben", "128", False) + feld("Unten", "82", False) + feld("Puls", "6", True) + '</div>'
        + '<div style="padding:14px 22px 4px">' + etikett("Morgen", True) + etikett("Abend") + etikett("Nach Tablette") + etikett("Stress") + etikett("Kaffee") + '</div>'
        + f'<div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;padding:6px 22px">{keys}</div>'
        + knopf("Speichern", 24))})
    v.append({"name": "Eine Zahl nach der anderen an der Säule", "marke": "",
      "text": "Riesige Einzelzahl, links wandert die Marke an der mm-Hg-Säule mit; für sehr große Schrift. Ein Schritt je Zahl.",
      "html": ph(h1("Oberer Wert", "Schritt 1 von 3") + '<div style="position:relative;height:380px">' + saeule(128, 128, x=24, top=10, h=360, label=False)
        + f'<div style="position:absolute;left:150px;top:90px;{NUM};font-size:110px;font-weight:700">128</div>'
          f'<div style="position:absolute;left:156px;top:230px;font-size:16px;color:var(--mute)">mm Hg · danach unterer Wert</div></div>'
        + knopf("Weiter", 24))})
    v.append({"name": "Schieben statt Tippen", "marke": "",
      "text": "Drei senkrechte Schieber nebeneinander wie drei kleine Säulen; Daumen zieht die Marke, Zahl erscheint darüber.",
      "html": ph(h1("Eintragen") + '<div style="display:flex;justify-content:space-around;padding:20px 10px">'
        + "".join(f'<div style="text-align:center"><div style="{NUM};font-size:36px;font-weight:700">{z}</div><div style="{LBL}">{l}</div>'
                  f'<div style="margin:10px auto;width:46px;height:380px;background:var(--soft);border-radius:var(--radius);position:relative">'
                  f'<div style="position:absolute;left:0;right:0;bottom:0;height:{p}%;background:var(--ac);border-radius:var(--radius)"></div>'
                  f'<div style="position:absolute;left:-6px;right:-6px;bottom:calc({p}% - 6px);height:12px;background:var(--fg);border-radius:var(--radius)"></div></div></div>'
                  for z, l, p in [(128, "Oben", 57), (82, "Unten", 37), (64, "Puls", 30)]) + '</div>' + knopf("Speichern", 24))})
    v.append({"name": "Zettel mit Zeilen", "marke": "",
      "text": "Wie ein Zettel vom Arzt: Zeilen „oben / unten / Puls“ mit Linien, Werte stehen auf der Linie, Notiz als letzte Zeile. Tastatur des iPhones.",
      "html": ph(h1("Neuer Eintrag", "14.12. · 7:12") + '<div style="margin:8px 22px;background:var(--tick);background-size:100% 46px;padding-top:4px">'
        + "".join(f'<div style="display:flex;justify-content:space-between;height:46px;align-items:flex-end;font-size:18px"><span>{l}</span><span style="{NUM};font-size:30px;font-weight:700">{w}</span></div>' for l, w in [("oben", "128"), ("unten", "82"), ("Puls", "64"), ("Notiz", "")])
        + '</div><div style="position:absolute;left:0;right:0;bottom:0;height:290px;background:var(--soft)"></div>' + knopf("Speichern", 300))})
    return {"titel": "Wert eintragen", "varianten": v}

def leisten():
    v = []
    fill = ('<div style="padding:24px 22px">' + "".join(f'<div style="height:{h}px;background:var(--soft);margin-bottom:14px;border-radius:var(--radius)"></div>' for h in (60, 220, 40, 40, 40)) + '</div>')
    v.append({"name": "So macht es der Marktführer (SmartBP)", "marke": "marktfuehrer",
      "text": "Nachgezeichnet: fünf Reiter mit Symbolen (Übersicht, Verlauf, Diagramme, Berichte, Mehr), Hinzufügen als Knopf auf der Startseite.",
      "html": ph('<div style="background:var(--ac);color:var(--onac);padding:12px 20px 16px;font:700 22px var(--font)">Zusammenfassung</div>' + fill
        + '<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--soft);display:flex;justify-content:space-around;padding-top:10px;font-size:12px">'
        + "".join(f'<div style="text-align:center;color:{"var(--ac)" if i == 0 else "var(--mute)"}"><div style="font-size:22px">{s}</div>{t}</div>' for i, (s, t) in enumerate([("&#8962;", "Übersicht"), ("&#9776;", "Verlauf"), ("&#8599;", "Diagramme"), ("&#9636;", "Berichte"), ("&#8943;", "Mehr")]))
        + '</div>')})
    v.append({"name": "Textreiter mit Etikett „+ Eintragen“ in der Mitte", "marke": "",
      "text": "Reiter nur als Wort (große Schrift, keine Symbol-Rätsel), aktiver Reiter mit Strich oben; in der Mitte ein beschriftetes Etikett „+ Eintragen“ statt rundem Plus.",
      "html": ph(fill + leiste(0))})
    v.append({"name": "Rundes Plus in der Mitte", "marke": "",
      "text": "Wortreiter, aber das Plus als runder Knopf über der Leiste (bisheriger Bau).",
      "html": ph(fill + leiste(0, art="rund"))})
    v.append({"name": "Breiter Knopf über drei Reitern", "marke": "empfehlung",
      "text": "Nur drei Reiter (Heute, Verlauf, Bericht; Ich oben rechts), darüber ein breiter Knopf „Wert eintragen“ fest am unteren Rand.",
      "html": ph('<div style="position:absolute;right:22px;top:52px;font:700 15px var(--font)">Ich</div>' + fill + knopf("Wert eintragen", 92)
        + '<div style="position:absolute;left:0;right:0;bottom:0;height:80px;background:var(--card);border-top:var(--bw) solid var(--line);display:flex;justify-content:space-around;padding-top:16px;font:700 16px var(--font)"><span style="color:var(--ac)">Heute</span><span style="color:var(--mute)">Verlauf</span><span style="color:var(--mute)">Bericht</span></div>')})
    v.append({"name": "Seitenleiste mit Reitern als Etiketten", "marke": "",
      "text": "Reiter als Karteikarten-Etiketten am rechten Rand (wie ein Ringbuch); eigenständig, aber ungewohnt.",
      "html": ph(fill + '<div style="position:absolute;right:0;top:120px;width:44px">' + "".join(f'<div style="writing-mode:vertical-rl;background:{"var(--ac)" if i == 0 else "var(--card)"};color:{"var(--onac)" if i == 0 else "var(--fg)"};border:var(--bw) solid var(--line);padding:14px 10px;margin-bottom:6px;font:700 14px var(--font)">{t}</div>' for i, t in enumerate(["Heute", "Verlauf", "+ Eintragen", "Bericht", "Ich"])) + '</div>')})
    return {"titel": "Menüleiste", "varianten": v}

def verlauf():
    v = []
    v.append({"name": "So macht es der Marktführer (SmartBP)", "marke": "marktfuehrer",
      "text": "Nachgezeichnet: Liste aller Messungen, je Zeile Datum, Wert, Puls und Farbbalken nach Leitlinie links, Filter oben.",
      "html": ph('<div style="background:var(--ac);color:var(--onac);padding:12px 20px 16px;font:700 22px var(--font)">Verlauf</div>'
        + "".join(f'<div style="margin:0 16px;display:flex;gap:12px;align-items:center;padding:12px 0;border-bottom:1px solid var(--soft)"><div style="width:6px;height:40px;background:{"#E5B300" if a >= 130 else "#3BA55C"};border-radius:3px"></div><div style="flex:1"><div style="font:700 20px var(--font)">{a}/{b}</div><div style="font-size:13px;color:var(--mute)">{d} · 7:1{i}</div></div><div>&#9829; 6{i}</div><div style="color:var(--mute)">&#8250;</div></div>' for i, (d, a, b, *_) in enumerate(WOCHE[::-1]))
        + leiste(1, art="rund"))})
    rows = ""
    for d, a, b, c, e in WOCHE[::-1]:
        def cell(x, y):
            if not x:
                return f'<td style="color:var(--mute)">—</td>'
            hi = x >= 135 or y >= 85
            return f'<td style="{NUM};font-size:19px;font-weight:700;{"box-shadow:inset 0 -5px 0 var(--ac2)" if hi else ""}">{x}/{y}</td>'
        rows += f'<tr style="border-bottom:var(--bw) solid var(--soft)"><td style="padding:11px 0;font-weight:700">{d}<br><span style="font:400 12px var(--font);color:var(--mute)">{8+WOCHE.index((d,a,b,c,e))}.12.</span></td>{cell(a,b)}{cell(c,e)}</tr>'
    v.append({"name": "Protokoll mit Spalten Morgen und Abend", "marke": "empfehlung",
      "text": "Wie das Blatt beim Arzt: je Tag eine Zeile mit Spalte Morgen und Abend; Werte über dem eigenen Zielbereich mit Honig unterstrichen (kein Ampelrot). Oben Zeitraum, Stichwort-Etiketten und das Mittel nur der Auswahl.",
      "html": ph(h1("Verlauf") + '<div style="padding:0 22px">' + etikett("7 Tage", True) + etikett("30 Tage") + etikett("Alle") + etikett("Nach Tablette") + '</div>'
        + f'<div style="margin:6px 22px;border:var(--bw) solid var(--line);border-radius:var(--radius);padding:10px 12px;display:flex;justify-content:space-between"><span style="{LBL};align-self:center">Mittel Auswahl</span><span style="{NUM};font-size:24px;font-weight:700">129/82</span></div>'
        + f'<table style="margin:8px 22px;width:346px;border-collapse:collapse"><tr style="{LBL}"><td style="padding:6px 0">Tag</td><td>Morgen</td><td>Abend</td></tr>{rows}</table>'
        + leiste(1))})
    tl = "".join(f'<div style="display:flex;align-items:center;gap:12px;height:52px;border-left:var(--bw) solid var(--line);margin-left:30px;padding-left:16px"><div style="width:{(a-60)*1.6}px;position:relative;height:14px"><div style="position:absolute;left:{(b-60)*1.6}px;right:0;height:14px;background:var(--ac);border-radius:var(--radius)"></div></div><span style="{NUM};font-size:15px">{a}/{b}</span><span style="font-size:13px;color:var(--mute)">{d}</span></div>' for d, a, b, *_ in WOCHE[::-1])
    v.append({"name": "Zeitleiste mit Spannen", "marke": "", "text": "Senkrechte Zeitleiste; jede Messung als waagrechte Spanne von unten bis oben, so sieht man Ausreißer sofort.",
      "html": ph(h1("Verlauf") + tl + leiste(1))})
    cal = "".join(f'<div style="height:44px;border:var(--bw) solid var(--soft);border-radius:var(--radius);padding:3px;font-size:12px">{i}<div style="display:flex;gap:3px;margin-top:6px"><span style="width:9px;height:9px;border-radius:50%;background:var(--ac)"></span>{"<span style=\"width:9px;height:9px;border-radius:50%;background:var(--ac2)\"></span>" if i % 3 else ""}</div></div>' for i in range(1, 22))
    v.append({"name": "Monatsraster", "marke": "", "text": "Monat als Raster, je Tag zwei Punkte (morgens, abends); Tipp auf den Tag zeigt die Werte. Gut für Lücken, schlecht für Zahlen.",
      "html": ph(h1("Dezember") + f'<div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;padding:6px 16px">{cal}</div>' + leiste(1))})
    v.append({"name": "Liste mit Stichworten", "marke": "", "text": "Klassische Liste nach Tagen, Stichworte als kleine Etiketten unter jedem Wert.",
      "html": ph(h1("Verlauf") + '<div style="padding:0 22px">' + "".join(zeile(f'{a}/{b} · Puls 6{i}', f'{d} 7:1{i}', "Kaffee · Stress" if i % 2 else "Nach Tablette") for i, (d, a, b, *_) in enumerate(WOCHE[::-1])) + '</div>' + leiste(1))})
    return {"titel": "Verlauf", "varianten": v}

def bericht():
    v = []
    v.append({"name": "So macht es der Marktführer (SmartBP)", "marke": "marktfuehrer",
      "text": "Nachgezeichnet: Liniendiagramm oben/unten vor farbigen Leitlinien-Bändern, Umschalter Tag/Woche/Monat, Tabelle Min/Max/Mittel, Teilen oben rechts.",
      "html": ph('<div style="background:var(--ac);color:var(--onac);padding:12px 20px 16px;display:flex;justify-content:space-between;font:700 22px var(--font)"><span>Diagramme</span><span>&#8679;</span></div>'
        + '<div style="margin:12px 16px;display:flex;background:var(--soft);border-radius:8px;font-size:14px">' + "".join(f'<span style="flex:1;text-align:center;padding:6px;{"background:var(--card);border-radius:8px;font-weight:700" if t == "Woche" else ""}">{t}</span>' for t in ["Tag", "Woche", "Monat", "Jahr"]) + '</div>'
        + '<div style="margin:0 16px;height:260px;background:linear-gradient(#F4C7C3 0 25%,#FCE8B2 25% 50%,#C7E8C9 50%);border-radius:12px"><svg width="358" height="260"><polyline points="20,70 70,45 120,80 170,60 220,90 270,52 330,72" fill="none" stroke="var(--ac)" stroke-width="3"/><polyline points="20,170 70,160 120,178 170,165 220,182 270,162 330,170" fill="none" stroke="var(--fg)" stroke-width="3"/></svg></div>'
        + '<div style="margin:14px 16px;background:var(--card);border-radius:12px;padding:0 14px">' + zeile("Mittel", "131/83") + zeile("Höchster", "138/87") + zeile("Niedrigster", "119/76") + '</div>' + leiste(3, art="rund"))})
    bars = ""
    for i, (d, a, b, c, e) in enumerate(WOCHE):
        x = 60 + i * 44
        y = lambda val: 300 - (val - 60) * 2.2
        bars += f'<div style="position:absolute;left:{x}px;top:{y(a)}px;width:10px;height:{(a-b)*2.2}px;background:var(--ac)"></div>'
        if c:
            bars += f'<div style="position:absolute;left:{x+14}px;top:{y(c)}px;width:10px;height:{(c-e)*2.2}px;border:var(--bw) solid var(--ac);box-sizing:border-box"></div>'
        bars += f'<div style="position:absolute;left:{x}px;top:306px;font:600 12px var(--font)">{d}</div>'
    zt, zb = 300 - (135 - 60) * 2.2, 300 - (60 - 60) * 2.2
    v.append({"name": "Spannen-Diagramm mit Zielband und Praxisblatt-Knopf", "marke": "",
      "text": "Eigenes Diagramm: je Tag eine Säule von unten bis oben (voll = morgens, Rahmen = abends) vor dem eigenen Zielband mit Skala wie am Messgerät; darunter drei große Mittelwerte und der breite Knopf „Blatt für die Praxis (PDF)“. Gratis.",
      "html": ph(h1("Bericht", "8. bis 14. Dezember") + '<div style="padding:0 22px">' + etikett("7 Tage", True) + etikett("30 Tage") + etikett("90 Tage") + '</div>'
        + f'<div style="position:relative;height:330px;margin:4px 0">'
          f'<div style="position:absolute;left:52px;right:22px;top:{zt}px;height:{(135-85)*2.2}px;background:var(--soft)"></div>'
          f'<div style="position:absolute;left:52px;top:{zt-18}px;{LBL}">eigener Zielbereich</div>'
          f'<div style="position:absolute;left:22px;top:0;width:24px;height:300px;background:var(--tick)"></div>' + bars + '</div>'
        + '<div style="display:flex;gap:8px;padding:0 22px">' + "".join(f'<div style="flex:1;border-top:4px solid var(--ac);padding-top:6px"><div style="{LBL}">{l}</div><div style="{NUM};font-size:22px;font-weight:700">{w}</div></div>' for l, w in [("Morgens", "132/84"), ("Abends", "124/79"), ("Puls", "65")]) + '</div>'
        + knopf("Blatt für die Praxis (PDF)") + leiste(3))})
    v.append({"name": "Vorschau des Arztblatts", "marke": "empfehlung", "text": "Zeigt das PDF-Blatt verkleinert, so wie der Arzt es bekommt; Knopf „Senden“ darunter. Diagramm klein.",
      "html": ph(h1("Bericht") + '<div style="margin:6px 40px;height:440px;background:var(--card);border:var(--bw) solid var(--line);padding:18px;font-size:11px"><div style="' + HEAD + ';font-size:20px">Blutdruck-Protokoll</div>8.–14.12.2026 · Mittel 129/82' + "".join(zeile(d, f"{a}/{b}") for d, a, b, *_ in WOCHE) + '</div>' + knopf("Senden") + leiste(3))})
    heat = "".join(f'<div style="height:36px;background:{"var(--ac2)" if (x or 0) >= 135 else ("var(--ac)" if x else "var(--soft)")};opacity:{1 if x else .5}"></div>' for row in [[a for _, a, *_ in WOCHE], [c for *_, c, _ in WOCHE]] for x in row)
    v.append({"name": "Wochenmuster Morgen/Abend", "marke": "", "text": "Zwei Reihen Felder (morgens, abends) je Tag; Honig = über dem eigenen Ziel. Zeigt Muster, aber keine Zahlen.",
      "html": ph(h1("Muster") + f'<div style="display:grid;grid-template-columns:repeat(7,1fr);gap:4px;padding:10px 22px">{heat}</div>' + '<div style="padding:0 22px">' + zeile("Morgens öfter hoch", "2 von 7") + zeile("Abends", "0 von 6") + '</div>' + leiste(3))})
    v.append({"name": "Zwei Zeiträume im Vergleich", "marke": "", "text": "Diese 30 Tage gegen die 30 davor als zwei große Zahlenpaare mit Pfeil; Diagramm erst beim Tippen.",
      "html": ph(h1("Vergleich") + '<div style="display:flex;padding:20px 22px;gap:14px">' + "".join(f'<div style="flex:1;border:var(--bw) solid var(--line);border-radius:var(--radius);padding:14px"><div style="{LBL}">{l}</div><div style="{NUM};font-size:34px;font-weight:700">{w}</div></div>' for l, w in [("Nov.", "134/86"), ("Dez.", "129/82")]) + '</div><div style="padding:0 22px;font-size:18px">5 zu 4 niedriger als im November.</div>' + knopf("PDF für die Praxis") + leiste(3))})
    return {"titel": "Bericht und Diagramm", "varianten": v}

def ich():
    v = []
    v.append({"name": "So macht es der Marktführer (SmartBP)", "marke": "marktfuehrer",
      "text": "Nachgezeichnet: Reiter „Mehr“ als lange Einstellungsliste mit farbigen Symbolquadraten, Premium-Werbung oben.",
      "html": ph('<div style="background:var(--ac);color:var(--onac);padding:12px 20px 16px;font:700 22px var(--font)">Mehr</div><div style="margin:12px 16px;background:var(--ac2);color:var(--onac2);border-radius:12px;padding:14px;font-weight:700">Premium holen – ohne Werbung</div>'
        + '<div style="margin:0 16px;background:var(--card);border-radius:12px;padding:0 12px">' + "".join(f'<div style="display:flex;gap:12px;align-items:center;padding:11px 0;border-bottom:1px solid var(--soft)"><span style="width:28px;height:28px;border-radius:7px;background:var(--ac)"></span><span style="flex:1">{t}</span><span style="color:var(--mute)">&#8250;</span></div>' for t in ["Grenzwerte", "Erinnerungen", "Apple Health", "Exportieren", "Profile", "Einheiten", "Hilfe", "Datenschutz"]) + '</div>' + leiste(4, art="rund"))})
    v.append({"name": "Karteikarte oben, Linienliste darunter", "marke": "empfehlung",
      "text": "Oben eine Karteikarte mit dem, was der Arzt vorgibt (Zielbereich, Messzeiten, Erinnerungen) in großer Schrift; darunter schlichte Linien ohne Symbolquadrate: Daten, Sprache, Abo verwalten oder kündigen; Hinweis „misst nicht“ am Ende.",
      "html": ph(h1("Ich") + f'<div style="margin:4px 18px;border:var(--bw) solid var(--line);border-radius:var(--radius);padding:4px 14px 8px;background:var(--card)"><div style="{LBL};padding-top:8px">Vom Arzt</div>'
        + zeile("Zielbereich", "135/85") + zeile("Messzeiten", "7:00 · 20:00") + zeile("Erinnerung", "an") + '</div>'
        + '<div style="padding:10px 22px">' + zeile("Daten exportieren (CSV)", "&#8250;") + zeile("Sprache", "Wie das iPhone") + zeile("Abo verwalten oder kündigen", "&#8250;") + zeile("Hilfe und Datenschutz", "&#8250;") + '</div>'
        + '<div style="padding:4px 22px;font-size:13px;color:var(--mute)">Pulsbuch misst nicht und ersetzt keinen Arzt. Ihre Werte bleiben auf diesem iPhone.</div>' + leiste(4))})
    v.append({"name": "Drei Fragen statt Einstellungen", "marke": "", "text": "Einstellungen als drei große Fragen („Wann messen Sie?“ …) mit Antwort darunter; alles andere unter „Weiteres“.",
      "html": ph(h1("Ich") + '<div style="padding:4px 22px">' + "".join(f'<div style="padding:14px 0;border-bottom:var(--bw) solid var(--line)"><div style="{HEAD};font-size:26px">{q}</div><div style="font-size:17px;color:var(--ac)">{a}</div></div>' for q, a in [("Wann messen Sie?", "7:00 und 20:00"), ("Welcher Zielbereich?", "unter 135 zu 85"), ("Wer liest mit?", "nur Sie · Daten auf dem iPhone")]) + '</div><div style="padding:10px 22px;color:var(--mute)">Weiteres &#8250;</div>' + leiste(4))})
    v.append({"name": "Kacheln 2 × 2", "marke": "", "text": "Vier Kacheln (Ziel, Erinnerungen, Export, Abo). Schnell, aber ein typisches KI-Standardmuster.",
      "html": ph(h1("Ich") + '<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;padding:8px 22px">' + "".join(f'<div style="height:130px;background:var(--card);border:var(--bw) solid var(--soft);border-radius:var(--radius);padding:14px"><div style="{NUM};font-size:24px;font-weight:700">{w}</div><div style="color:var(--mute)">{t}</div></div>' for w, t in [("135/85", "Zielbereich"), ("2×", "Erinnerungen"), ("CSV", "Export"), ("Jahr", "Abo")]) + '</div>' + leiste(4))})
    v.append({"name": "Alles auf einer Seite mit Abschnittsköpfen", "marke": "", "text": "Lange Seite mit großen Abschnittsköpfen (Messen, Daten, Konto) und Linien; wie bisher gebaut.",
      "html": ph(h1("Ich") + '<div style="padding:0 22px">' + "".join((f'<div style="{LBL};margin-top:14px">{k}</div>' + "".join(zeile(t, "&#8250;") for t in ts)) for k, ts in [("Messen", ["Erinnerungen", "Zielbereich"]), ("Daten", ["Export", "Sprache"]), ("Konto", ["Abo verwalten"])]) + '</div>' + leiste(4))})
    return {"titel": "Profil „Ich“", "varianten": v}

BILDSCHIRME = [start(), eintragen(), leisten(), verlauf(), bericht(), ich()]

if __name__ == "__main__":
    for b in BILDSCHIRME:
        for x in b["varianten"]:
            n = len(x["html"].encode())
            assert n < 9000, (b["titel"], x["name"], n)
    (HIER / "entwuerfe.json").write_text(json.dumps({"stile": STILE, "bildschirme": BILDSCHIRME}, ensure_ascii=False, indent=1))
    print("ok", sum(len(b["varianten"]) for b in BILDSCHIRME), "Varianten")
