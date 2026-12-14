#!/usr/bin/env python3
"""Erzeugt die Entwurfs-Frage für Wiederwert (SOLL.md Nachträge 15:40–18:15 vom 14.12.2026).

Ausgabe: entwuerfe.json (Format koordination/projektseite/fragen/<id>-entwuerfe.json) und auswahl.html (zum Ansehen im Repo).
Alle Bildschirme nutzen nur CSS-Variablen der Stile, damit ein Stilwechsel alles umfärbt.
"""
import json, os, html as H

HERE = os.path.dirname(os.path.abspath(__file__))

# ---------------------------------------------------------------- Stile
def fonts(q):
    return f'<link href="https://fonts.googleapis.com/css2?{q}&display=swap" rel="stylesheet">'

STILE = [
    {
        "name": "Preisauszeichner",
        "inspiration": "Die Etikettierpistole vom Flohmarkt und das gelochte Hängeetikett am Gebrauchtteil",
        "text": "Übernommen vom Preisetikett: jedes Teil bekommt ein Hängeetikett mit Lochung und großer Preiszahl, Perforation als Trennlinie, "
                "Schwarz auf Weiß mit einem einzigen kräftigen Etiketten-Pink für Preise und Handlungen. Bewusst eigen: keine Karten mit Schatten, "
                "sondern Etiketten und Linien; Zahlen in einer Schreibmaschinen-Schrift wie aus dem Auszeichner; der Ablauf als Laufband statt Kacheln. "
                "Warum passend: Verkaufen heißt Preis setzen – das Etikett ist das Bild dafür, und Schwarz auf Weiß ist draußen und für Ältere gut lesbar. "
                "Klar anders als das Blau-Weiß der Marktplatz-Apps und als alle Stile im Register (kein Pink mit diesem Schriftpaar).",
        "fonts": fonts("family=Bricolage+Grotesque:opsz,wght@12..96,700;12..96,800&family=Atkinson+Hyperlegible:wght@400;700&family=DM+Mono:wght@500"),
        "vars": {"--bg": "#FFFFFF", "--fg": "#141414", "--mute": "#5A5A5A", "--ac": "#E8175D", "--ac2": "#141414", "--onac": "#FFFFFF",
                 "--card": "#FFFFFF", "--soft": "#F2F2F2", "--line": "#141414", "--radius": "3px", "--bw": "1.5px",
                 "--font": "'Atkinson Hyperlegible', Arial, sans-serif", "--font-head": "'Bricolage Grotesque', 'Arial Black', sans-serif",
                 "--font-num": "'DM Mono', 'Courier New', monospace", "--hw": "800", "--tt": "none"},
        "marke": "empfehlung",
    },
    {
        "name": "Versandetikett",
        "inspiration": "Paketaufkleber und Lieferschein: nummerierte Felder, Strichcode, dicke Rahmen",
        "text": "Übernommen vom Paketaufkleber: nummerierte Feldkästen, Strichcode-Streifen als Schmuck, dicke schwarze Rahmen, Ultramarin als Stempelfarbe. "
                "Bewusst eigen: alles in schmalen Großbuchstaben, keine Rundungen, Informationen in Feldern statt Karten. "
                "Warum passend: Verkaufte Teile werden verschickt – das Etikett steht für „geht raus“. Kühl, sachlich, sehr dicht.",
        "fonts": fonts("family=Archivo+Narrow:wght@500;700&family=Archivo:wght@400;600;800"),
        "vars": {"--bg": "#F4F5F7", "--fg": "#0B0B0B", "--mute": "#4B4F57", "--ac": "#2340FF", "--ac2": "#0B0B0B", "--onac": "#FFFFFF",
                 "--card": "#FFFFFF", "--soft": "#E6E8EC", "--line": "#0B0B0B", "--radius": "0px", "--bw": "3px",
                 "--font": "'Archivo', Arial, sans-serif", "--font-head": "'Archivo Narrow', 'Arial Narrow', sans-serif",
                 "--font-num": "'Archivo Narrow', 'Arial Narrow', sans-serif", "--hw": "700", "--tt": "uppercase"},
        "marke": "",
    },
    {
        "name": "Auktionskatalog",
        "inspiration": "Gedruckter Katalog eines Auktionshauses: Losnummern, viel Weißraum, kursive Titel",
        "text": "Übernommen vom Auktionskatalog: große Losnummern, Haarlinien, kursive Titel, ein Siegelrot nur für Nummern und Handlungen. "
                "Bewusst eigen: reinweißer Grund statt Creme, serifenlose Grundschrift für Lesbarkeit, Fotos groß und randlos. "
                "Warum passend: Gebrauchtes wirkt wertvoller, wenn es wie ein Los präsentiert wird. Ruhig, edel, für bessere Stücke.",
        "fonts": fonts("family=Instrument+Serif:ital@0;1&family=Instrument+Sans:wght@400;600;700"),
        "vars": {"--bg": "#FFFFFF", "--fg": "#1B1B1B", "--mute": "#5E5E5E", "--ac": "#C8102E", "--ac2": "#1B1B1B", "--onac": "#FFFFFF",
                 "--card": "#FFFFFF", "--soft": "#F3F3F1", "--line": "#1B1B1B", "--radius": "0px", "--bw": "0.75px",
                 "--font": "'Instrument Sans', Arial, sans-serif", "--font-head": "'Instrument Serif', Georgia, serif",
                 "--font-num": "'Instrument Serif', Georgia, serif", "--hw": "400", "--tt": "none"},
        "marke": "",
    },
    {
        "name": "Nachtflohmarkt",
        "inspiration": "Flohmarkt unter Lichterketten: dunkler Platz, leuchtende Preisschilder in Limette und Pink",
        "text": "Übernommen vom Nachtmarkt: dunkler Grund, zwei leuchtende Signalfarben (Limette für „geht“, Pink für „wichtig“), Umriss-Formen statt Flächen. "
                "Bewusst eigen: flach ohne Leuchten und ohne Verläufe, breite Display-Schrift für Zahlen, Umrandungen in 2 px. "
                "Warum passend: abends auf dem Sofa wird verkauft; dunkel schont die Augen. Für jüngere Verkäufer (Kleidung, Sneaker).",
        "fonts": fonts("family=Syne:wght@700;800&family=Hanken+Grotesk:wght@400;600;700"),
        "vars": {"--bg": "#14121A", "--fg": "#F3F1EA", "--mute": "#B4B0BE", "--ac": "#B8FF3A", "--ac2": "#FF6BD6", "--onac": "#14121A",
                 "--card": "#1E1B27", "--soft": "#26222F", "--line": "#F3F1EA", "--radius": "10px", "--bw": "2px",
                 "--font": "'Hanken Grotesk', Arial, sans-serif", "--font-head": "'Syne', 'Arial Black', sans-serif",
                 "--font-num": "'Syne', 'Arial Black', sans-serif", "--hw": "800", "--tt": "none"},
        "marke": "",
    },
    {
        "name": "Basar-Aufkleber",
        "inspiration": "Kinderkleider-Basar: runde Klebepunkte, Tomatenrot, Himmelblau, Nummern auf Aufklebern",
        "text": "Übernommen vom Basar: runde Klebepunkte mit Nummern, dicke Umrisse, Tomatenrot auf Himmelblau. "
                "Bewusst eigen: große runde Formen (22 px), Sticker leicht schräg, freundliche runde Schrift. "
                "Warum passend: viele verkaufen Kinder- und Haushaltssachen; freundlich und nahbar, nimmt die Scheu vor dem ersten Inserat.",
        "fonts": fonts("family=Baloo+2:wght@600;800&family=Lexend:wght@400;600"),
        "vars": {"--bg": "#E9F3FF", "--fg": "#10213A", "--mute": "#46597A", "--ac": "#E8452A", "--ac2": "#10213A", "--onac": "#FFFFFF",
                 "--card": "#FFFFFF", "--soft": "#D6E7FB", "--line": "#10213A", "--radius": "22px", "--bw": "2px",
                 "--font": "'Lexend', Arial, sans-serif", "--font-head": "'Baloo 2', 'Arial Rounded MT Bold', sans-serif",
                 "--font-num": "'Baloo 2', 'Arial Rounded MT Bold', sans-serif", "--hw": "800", "--tt": "none"},
        "marke": "",
    },
]

# ---------------------------------------------------------------- Bausteine
B = "var(--bw) solid var(--line)"
HEAD = "font-family:var(--font-head);font-weight:var(--hw);text-transform:var(--tt)"
NUM = "font-family:var(--font-num)"

def frame(inner):
    return ('<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);'
            'font:16px/1.35 var(--font);box-sizing:border-box">'
            '<div style="display:flex;justify-content:space-between;padding:14px 26px 6px;font:600 15px var(--font)"><span>9:41</span><span>●●● ▮</span></div>'
            + inner + '</div>')

def tabs(active, items=("Übersicht", "Teile", "Profil"), style="line"):
    cells = []
    for i, t in enumerate(items):
        on = i == active
        if style == "line":
            cells.append(f'<div style="flex:1;text-align:center;padding:10px 0 26px;font:{"700" if on else "400"} 13px var(--font);'
                         f'border-top:{"4px solid var(--ac)" if on else "4px solid transparent"};color:{"var(--fg)" if on else "var(--mute)"}">{t}</div>')
        else:  # Marktplatz-Stil: Symbol + Wort
            cells.append(f'<div style="flex:1;text-align:center;padding:8px 0 26px;font:500 11px var(--font);color:{"var(--ac)" if on else "var(--mute)"}">'
                         f'<div style="font-size:20px">{["⌂","☰","◯","✉","☺"][i]}</div>{t}</div>')
    return f'<div style="position:absolute;left:0;right:0;bottom:0;display:flex;background:var(--bg);border-top:{B}">' + "".join(cells) + '</div>'

def tag(price, title, sub="", w="100%", hole=True, tilt=0):
    holeh = ('<span style="position:absolute;left:10px;top:50%;width:10px;height:10px;margin-top:-5px;border-radius:50%;border:'
             + B + ';background:var(--bg)"></span>') if hole else ""
    return (f'<div style="position:relative;width:{w};box-sizing:border-box;border:{B};border-radius:var(--radius);padding:10px 12px 10px 30px;'
            f'display:flex;align-items:center;gap:10px;transform:rotate({tilt}deg);background:var(--card)">{holeh}'
            f'<div style="flex:1;min-width:0"><div style="font-weight:700;white-space:nowrap;overflow:hidden;text-overflow:ellipsis">{title}</div>'
            f'<div style="font-size:13px;color:var(--mute)">{sub}</div></div>'
            f'<div style="{NUM};font-size:22px;color:var(--ac);white-space:nowrap">{price}</div></div>')

def btn(text, full=True, ghost=False, extra=""):
    if ghost:
        return (f'<div style="{"display:block" if full else "display:inline-block"};text-align:center;padding:14px 18px;border:{B};'
                f'border-radius:var(--radius);font-weight:700;{extra}">{text}</div>')
    return (f'<div style="{"display:block" if full else "display:inline-block"};text-align:center;padding:16px 18px;background:var(--ac);color:var(--onac);'
            f'border-radius:var(--radius);font-weight:700;font-size:17px;{extra}">{text}</div>')

def photo(label, w=64, h=64, tone="var(--soft)", r="var(--radius)"):
    return (f'<div style="width:{w}px;height:{h}px;flex:none;background:{tone};border-radius:{r};display:flex;align-items:flex-end;'
            f'justify-content:flex-start;font:11px var(--font);color:var(--mute);padding:4px;box-sizing:border-box">{label}</div>')

def h1(t, size=30):
    return f'<div style="{HEAD};font-size:{size}px;line-height:1.05;letter-spacing:-0.5px">{t}</div>'

def small(t):
    return f'<div style="font-size:12px;letter-spacing:1px;text-transform:uppercase;color:var(--mute);font-weight:700">{t}</div>'

def logo():
    # Eigenes Markenzeichen: Etikett mit Pfeil im Kreis (Platzhalter bis Name/Logo entschieden)
    return ('<div style="width:34px;height:34px;border:' + B + ';border-radius:var(--radius);position:relative;transform:rotate(-8deg)">'
            '<span style="position:absolute;left:6px;top:6px;width:7px;height:7px;border-radius:50%;border:' + B + '"></span>'
            '<span style="position:absolute;right:5px;bottom:3px;font:700 14px var(--font-num);color:var(--ac)">€</span></div>')

PAD = "padding:8px 20px"
BOERSEN = ["Kleinanzeigen", "eBay", "Vinted", "willhaben"]
TEILE = [("Kinderfahrrad 16 Zoll", "60 €", "5 Fotos · gut erhalten"), ("Lego Feuerwehr 60110", "25 €", "4 Fotos · vollständig"),
         ("Winterjacke Gr. 140", "18 €", "3 Fotos · wie neu")]

# ---------------------------------------------------------------- Bildschirme
def s_start():
    V = []
    # Marktführer (Marktplatz-Apps/Clasify): Suchleiste oben, 2x2 Kennzahl-Kacheln, Liste mit Vorschaubildern, rundes Plus unten rechts
    grid = "".join(f'<div style="background:var(--soft);border-radius:12px;padding:12px"><div style="font:700 24px var(--font)">{n}</div>'
                   f'<div style="font-size:13px;color:var(--mute)">{t}</div></div>' for n, t in [("2", "Prüfen"), ("1", "Übergeben"), ("3", "Online"), ("5", "Verkauft")])
    rows = "".join(f'<div style="display:flex;gap:12px;align-items:center;padding:10px 0;border-bottom:1px solid var(--soft)">{photo("",56,56,r="10px")}'
                   f'<div style="flex:1"><div style="font-weight:600">{t}</div><div style="font-size:13px;color:var(--mute)">{s}</div></div><b>{p}</b></div>' for t, p, s in TEILE)
    V.append({"name": "Kacheln + Liste, rundes Plus", "marke": "marktfuehrer",
              "text": "So machen es die Marktplatz-Apps und Clasify: Suchleiste oben, 2×2-Kacheln mit Zahlen, Liste mit Vorschaubildern, rundes Plus unten rechts, fünf Reiter (nachgezeichnet, wird nie gebaut).",
              "html": frame(f'<div style="{PAD}"><div style="font:700 28px var(--font)">Meine Artikel</div>'
                            f'<div style="margin:10px 0;padding:10px 14px;border-radius:12px;background:var(--soft);color:var(--mute)">⌕ Suchen</div>'
                            f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px">{grid}</div><div style="margin-top:12px">{rows}</div></div>'
                            '<div style="position:absolute;right:22px;bottom:100px;width:58px;height:58px;border-radius:50%;background:var(--ac);color:var(--onac);font:400 34px/58px var(--font);text-align:center">+</div>'
                            + tabs(0, ("Start", "Artikel", "Neu", "Nachrichten", "Profil"), style="icon"))})
    # Empfehlung: Laufband + Hängeetiketten
    stations = [("2", "Prüfen", True), ("0", "Übergeben", False), ("1", "Online", False), ("5", "Verkauft", False)]
    band = "".join(f'<div style="flex:1;padding:8px 6px;border-right:{B if i < 3 else "0"};{"background:var(--ac);color:var(--onac)" if on else ""}">'
                   f'<div style="{NUM};font-size:26px;line-height:1">{n}</div><div style="font-size:13px;line-height:1.15;margin-top:4px;font-weight:700">{t}</div></div>'
                   for i, (n, t, on) in enumerate(stations))
    V.append({"name": "Laufband und Etiketten", "marke": "empfehlung",
              "text": "Oben die Summe als große Preiszahl, darunter der Weg eines Teils als Laufband (vier Stationen in einer Reihe, aktive Station farbig), dann die Teile, die dich brauchen, als Hängeetiketten. Breiter Knopf unten statt rundem Plus.",
              "html": frame(f'<div style="{PAD}"><div style="display:flex;justify-content:space-between;align-items:center">{h1("Wiederwert",26)}{logo()}</div>'
                            f'<div style="margin-top:18px">{small("liegt bereit")}<div style="{NUM};font-size:64px;line-height:1;letter-spacing:-2px">103 €</div>'
                            f'<div style="color:var(--mute)">in 3 Teilen, die noch nicht verkauft sind</div></div>'
                            f'<div style="display:flex;margin-top:18px;border:{B};border-radius:var(--radius);overflow:hidden">{band}</div>'
                            f'<div style="font-size:13px;color:var(--mute);margin-top:4px">→ so wandert jedes Teil, vom Foto bis verkauft</div>'
                            f'<div style="margin:16px 0 8px;display:flex;justify-content:space-between;align-items:baseline">{small("brauchen dich")}<span style="font-size:13px;border-bottom:{B}">⌕ Teil suchen</span></div>'
                            f'<div style="display:flex;flex-direction:column;gap:8px">{tag("60 €", "Kinderfahrrad 16 Zoll", "Preis prüfen · 5 Fotos")}{tag("25 €", "Lego Feuerwehr 60110", "Börse wählen · 4 Fotos")}</div>'
                            f'<div style="margin-top:18px;border-top:2px dashed var(--line);padding-top:10px">{small("diese Woche verkauft")}'
                            f'<div style="display:flex;justify-content:space-between;margin-top:6px;{NUM};font-size:15px"><span>Mixer · Kleinanzeigen</span><span>22 €</span></div>'
                            f'<div style="display:flex;justify-content:space-between;{NUM};font-size:15px"><span>Winterjacke · Vinted</span><span>18 €</span></div></div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:92px">{btn("Teil fotografieren")}</div></div>' + tabs(0))})
    # Alternative: Spalten wie ein Regal (Stationen als Spalten)
    cols = "".join(f'<div style="flex:1;border-left:{B if i else "0"};padding:0 6px"><div style="font-size:11px;font-weight:700">{t}</div><div style="{NUM};font-size:22px">{n}</div>'
                   + "".join(f'<div style="height:44px;background:var(--soft);border-radius:var(--radius);margin-top:6px"></div>' for _ in range(int(n) if int(n) < 4 else 3)) + '</div>'
                   for i, (n, t) in enumerate([("2", "Prüfen"), ("1", "Übergeben"), ("3", "Online"), ("5", "Verkauft")]))
    V.append({"name": "Regal mit vier Fächern", "marke": "",
              "text": "Die vier Stationen als Regalfächer nebeneinander, jedes Teil als Kästchen im Fach; Summe klein oben. Sehr anschaulich, aber Teilenamen sind zu klein.",
              "html": frame(f'<div style="{PAD}">{h1("Wiederwert",26)}<div style="margin:8px 0 14px;color:var(--mute)">80 € liegen bereit · 2 brauchen dich</div>'
                            f'<div style="display:flex;border-top:{B};border-bottom:{B};padding:10px 0;height:330px">{cols}</div>'
                            f'<div style="margin-top:14px;padding:12px;border:{B};border-radius:var(--radius);color:var(--mute)">⌕ Teil suchen</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:92px">{btn("+ Angebot einstellen")}</div></div>' + tabs(0))})
    # Alternative: Tagesaufgabe zuerst
    V.append({"name": "Eine Aufgabe zuerst", "marke": "",
              "text": "Ganz oben genau eine nächste Aufgabe als großes Etikett mit Knopf, darunter die vier Stationen als Textzeilen mit Zahl. Sehr geführt, Übersicht erst beim Scrollen.",
              "html": frame(f'<div style="{PAD}">{h1("Wiederwert",26)}<div style="margin-top:16px;border:{B};border-radius:var(--radius);padding:16px">'
                            f'{small("als Nächstes")}<div style="{HEAD};font-size:26px;margin:6px 0">Preis fürs Kinderfahrrad prüfen</div>'
                            f'<div style="display:flex;gap:6px;margin-bottom:12px">{photo("1")}{photo("2")}{photo("3")}</div>{btn("Jetzt prüfen")}</div>'
                            + "".join(f'<div style="display:flex;justify-content:space-between;padding:14px 2px;border-bottom:{B}"><span>{t}</span><span style="{NUM}">{n}</span></div>'
                                      for t, n in [("Prüfen &amp; einstellen", "2"), ("Übergeben", "1"), ("Online", "3"), ("Verkauft · 80 €", "5")])
                            + f'<div style="margin-top:12px;color:var(--mute)">⌕ Teil suchen</div></div>' + tabs(0))})
    # Alternative: Zeitleiste
    tl = "".join(f'<div style="display:flex;gap:12px;padding:8px 0"><div style="{NUM};width:46px;color:var(--mute);font-size:13px">{d}</div>'
                 f'<div style="flex:1;border-left:{B};padding-left:12px"><b>{t}</b><div style="font-size:13px;color:var(--mute)">{s}</div></div></div>'
                 for d, t, s in [("heute", "Kinderfahrrad", "fotografiert – Preis prüfen"), ("heute", "Lego Feuerwehr", "Börse wählen"),
                                 ("gestern", "Winterjacke", "online bei Vinted"), ("Mo", "Mixer", "verkauft · 22 €")])
    V.append({"name": "Zeitleiste der Teile", "marke": "",
              "text": "Alles als Zeitleiste: was heute, gestern, diese Woche mit den Teilen passiert ist; Stationen nur als Filter oben. Gut für Vielverkäufer, schwächer für den schnellen Überblick.",
              "html": frame(f'<div style="{PAD}">{h1("Wiederwert",26)}<div style="display:flex;gap:6px;margin:12px 0;font-size:13px">'
                            + "".join(f'<span style="padding:6px 10px;border:{B};border-radius:var(--radius);{"background:var(--ac);color:var(--onac)" if i == 0 else ""}">{t}</span>' for i, t in enumerate(["Alle", "Prüfen 2", "Online 3", "Verkauft 5"]))
                            + f'</div>{tl}<div style="position:absolute;left:20px;right:20px;bottom:92px">{btn("Teil fotografieren")}</div></div>' + tabs(0))})
    return {"titel": "Übersicht (Start)", "varianten": V}


def s_fotos():
    V = []
    chips = "".join(f'<span style="padding:8px 12px;border-radius:18px;background:{"var(--ac)" if i < 2 else "var(--soft)"};color:{"var(--onac)" if i < 2 else "var(--fg)"};font-size:14px">{b}</span>' for i, b in enumerate(BOERSEN))
    V.append({"name": "Formular mit Fotozeile", "marke": "marktfuehrer",
              "text": "So machen es die Marktplatz-Apps: Fotozeile oben mit Plus-Feld, darunter ein langes Formular (Titel, Kategorie, Preis), Börsen als runde Chips; Knopf „Weiter“ (nachgezeichnet).",
              "html": frame(f'<div style="{PAD}"><div style="font:700 22px var(--font)">Neuer Artikel</div><div style="display:flex;gap:8px;margin:12px 0">'
                            f'<div style="width:72px;height:72px;border:2px dashed var(--mute);border-radius:10px;text-align:center;line-height:72px;font-size:28px">+</div>{photo("",72,72,r="10px")}{photo("",72,72,r="10px")}</div>'
                            + "".join(f'<div style="padding:14px 0;border-bottom:1px solid var(--soft);color:var(--mute)">{t}</div>' for t in ["Titel", "Kategorie", "Zustand", "Preis"])
                            + f'<div style="margin:14px 0 6px;font-weight:600">Veröffentlichen auf</div><div style="display:flex;flex-wrap:wrap;gap:8px">{chips}</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:40px;padding:15px;border-radius:12px;background:var(--ac);color:var(--onac);text-align:center;font-weight:600">Weiter</div></div>')})
    boxes = "".join(f'<div style="display:flex;align-items:center;gap:12px;padding:12px 0;border-bottom:{B}">'
                    f'<span style="width:24px;height:24px;border:{B};border-radius:var(--radius);{"background:var(--ac2);color:var(--bg)" if i < 2 else ""};text-align:center;line-height:24px;font-weight:700">{"✓" if i < 2 else ""}</span>'
                    f'<span style="flex:1;font-weight:700">{b}</span><span style="font-size:13px;color:var(--mute)">{["Festpreis/VB, Abholung", "Auktion aus, Versand", "nur Versand", "Abholung Wien"][i]}</span></div>' for i, b in enumerate(BOERSEN))
    V.append({"name": "Fotokiste und Börsen-Liste", "marke": "empfehlung",
              "text": "Oben die Fotokiste: alle Fotos eines Teils in einem umrandeten Behälter mit Zähler „5/8“. Darunter die Börsen als Liste mit Häkchen-Kästchen und dem, was dort gilt. Ein breiter Knopf nennt die Menge: „2 Inserate erstellen“.",
              "html": frame(f'<div style="{PAD}">{small("Teil 1 von 2")}{h1("Kinderfahrrad 16 Zoll",28)}'
                            f'<div style="margin-top:12px;border:{B};border-radius:var(--radius);padding:10px;position:relative">'
                            f'<div style="position:absolute;top:-10px;right:12px;background:var(--bg);padding:0 6px;{NUM};font-size:13px">5 / 8 Fotos</div>'
                            f'<div style="display:grid;grid-template-columns:2fr 1fr 1fr;grid-template-rows:76px 76px;gap:6px">'
                            f'<div style="grid-row:span 2;background:var(--soft);border-radius:var(--radius)"></div>' + "".join(f'<div style="background:var(--soft);border-radius:var(--radius)"></div>' for _ in range(3))
                            + f'<div style="border:{B};border-style:dashed;border-radius:var(--radius);text-align:center;line-height:76px;font-weight:700">+ Foto</div></div></div>'
                            f'<div style="margin:18px 0 4px">{small("auf welche Börsen?")}</div>{boxes}'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("2 Inserate erstellen")}'
                            f'<div style="margin-top:8px">' + btn("noch ein Teil fotografieren", ghost=True) + '</div></div></div>')})
    V.append({"name": "Kamera mit Börsenleiste", "marke": "",
              "text": "Die Kamera bleibt offen; unten wachsen die Fotos als Streifen, darüber eine schmale Börsenleiste zum Antippen. Am schnellsten, aber Börsen-Regeln nicht sichtbar.",
              "html": frame(f'<div style="position:absolute;top:44px;left:0;right:0;height:520px;background:var(--fg);opacity:.88"></div>'
                            f'<div style="position:absolute;top:470px;left:16px;right:16px;display:flex;gap:6px">' + "".join(f'<span style="padding:6px 10px;border-radius:var(--radius);background:{"var(--ac)" if i < 2 else "var(--bg)"};color:{"var(--onac)" if i < 2 else "var(--fg)"};font-size:13px;font-weight:700">{b}</span>' for i, b in enumerate(BOERSEN))
                            + f'</div><div style="position:absolute;top:580px;left:16px;right:16px;display:flex;gap:6px">' + "".join(photo(str(i + 1), 56, 56) for i in range(5))
                            + f'</div><div style="position:absolute;bottom:40px;left:0;right:0;display:flex;justify-content:center;align-items:center;gap:40px">'
                            f'<span>Fertig</span><span style="width:70px;height:70px;border-radius:50%;border:4px solid var(--fg)"></span><span>2 Börsen</span></div>')})
    V.append({"name": "Zwei Schritte nacheinander", "marke": "",
              "text": "Erst nur Fotos (großes Raster), dann ein eigener Bildschirm nur für Börsen. Sehr klar, aber ein Tipp mehr.",
              "html": frame(f'<div style="{PAD}">{small("Schritt 1 von 2 · Fotos")}{h1("Fotos vom Teil",28)}<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px;margin-top:14px">'
                            + "".join(f'<div style="height:110px;background:var(--soft);border-radius:var(--radius)"></div>' for _ in range(5))
                            + f'<div style="height:110px;border:{B};border-style:dashed;border-radius:var(--radius);text-align:center;line-height:110px">+</div></div>'
                            f'<div style="margin-top:14px;color:var(--mute)">Tipp: Vorderseite, Rückseite, Schäden, Typenschild.</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Weiter zu den Börsen")}</div></div>')})
    V.append({"name": "Mehrere Teile auf einmal", "marke": "",
              "text": "Mehrere Teile untereinander, je Teil eine Fotozeile; die Börsen gelten für alle zusammen (Matrix entsteht danach). Stark für Haushaltsauflösungen.",
              "html": frame(f'<div style="{PAD}">{h1("3 Teile",28)}' + "".join(
                  f'<div style="margin-top:12px;border-bottom:{B};padding-bottom:10px"><b>{t}</b><div style="display:flex;gap:6px;margin-top:6px">' + "".join(photo("", 52, 52) for _ in range(4)) + '</div></div>' for t, _, _ in TEILE)
                            + f'<div style="margin-top:14px">{small("für alle Teile")}</div><div style="display:flex;gap:6px;flex-wrap:wrap;margin-top:6px">'
                            + "".join(f'<span style="padding:7px 10px;border:{B};border-radius:var(--radius);{"background:var(--ac);color:var(--onac)" if i < 2 else ""}">{b}</span>' for i, b in enumerate(BOERSEN))
                            + f'</div><div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("6 Inserate erstellen")}</div></div>')})
    return {"titel": "Fotos und Börsen wählen", "varianten": V}


def s_matrix():
    V = []
    cards = "".join(f'<div style="display:flex;gap:12px;padding:12px;margin-top:10px;border-radius:12px;background:var(--soft)">{photo("",64,64,r="10px")}'
                    f'<div style="flex:1"><div style="font-weight:600">{t}</div><div style="font-size:13px;color:var(--mute)">{b}</div><div style="font-weight:700;margin-top:4px">{p}</div></div></div>'
                    for (t, p, _), b in [(TEILE[0], "Kleinanzeigen"), (TEILE[0], "eBay"), (TEILE[1], "Kleinanzeigen"), (TEILE[1], "eBay")])
    V.append({"name": "Liste von Entwürfen", "marke": "marktfuehrer",
              "text": "So machen es Clasify und die Marktplatz-Apps: jedes Inserat als eigene Karte mit Bild, Börse als graue Zeile, untereinander (nachgezeichnet).",
              "html": frame(f'<div style="{PAD}"><div style="font:700 22px var(--font)">Entwürfe (4)</div>{cards}'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:40px;padding:15px;border-radius:12px;background:var(--ac);color:var(--onac);text-align:center;font-weight:600">Alle veröffentlichen</div></div>')})
    head = "".join(f'<div style="font-size:12px;font-weight:700;text-align:center;padding:6px 2px;border-left:{B}">{b}</div>' for b in BOERSEN[:2])
    body = ""
    for t, p, _ in TEILE[:2]:
        body += f'<div style="padding:10px 6px 10px 0;border-top:{B}"><b style="font-size:15px">{t}</b></div>'
        for j, _b in enumerate(BOERSEN[:2]):
            st = ["fertig", "1 Feld fehlt"][(j + (t[0] == "L")) % 2]
            body += (f'<div style="border-top:{B};border-left:{B};padding:8px 6px;text-align:center"><div style="{NUM};font-size:20px;color:var(--ac)">{p}</div>'
                     f'<div style="font-size:12px;{"color:var(--mute)" if st == "fertig" else "font-weight:700"}">{"✓ " if st == "fertig" else "! "}{st}</div></div>')
    V.append({"name": "Inserate-Tafel Teil × Börse", "marke": "",
              "text": "Alle Inserate als Tafel: Zeilen = Teile, Spalten = Börsen, in jedem Feld Preis und Zustand („fertig“ oder „1 Feld fehlt“). Man sieht auf einen Blick, was 2 × 2 = 4 Inserate sind und wo noch etwas fehlt.",
              "html": frame(f'<div style="{PAD}">{small("erstellt")}{h1("4 Inserate",32)}<div style="color:var(--mute);margin:4px 0 14px">2 Teile × 2 Börsen · tippe ein Feld zum Prüfen</div>'
                            f'<div style="display:grid;grid-template-columns:1.3fr 1fr 1fr;border-bottom:{B};border-right:{B}"><div></div>{head}{body}</div>'
                            f'<div style="margin-top:14px;padding:10px 12px;border-left:4px solid var(--ac);background:var(--soft);font-size:14px">eBay will die Paketgröße. Einmal wählen, gilt dann für alle.</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Weiter zum Veröffentlichen")}</div></div>')})
    V.append({"name": "Je Teil ein Stapel", "marke": "",
              "text": "Je Teil ein Etikett, dahinter die Börsen-Fassungen als aufgefächerter Stapel. Schön, aber Fehlendes ist versteckt.",
              "html": frame(f'<div style="{PAD}">{h1("4 Inserate",30)}' + "".join(
                  f'<div style="position:relative;height:120px;margin-top:20px"><div style="position:absolute;left:14px;right:-4px;top:-8px;height:96px;border:{B};border-radius:var(--radius);background:var(--soft)"></div>'
                  f'<div style="position:absolute;left:0;right:10px;top:0">{tag(p, t, "Kleinanzeigen · eBay")}</div></div>' for t, p, _ in TEILE[:2])
                            + f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Weiter")}</div></div>')})
    V.append({"name": "Nach Börse gruppiert", "marke": "",
              "text": "Oben Reiter je Börse, darunter die Teile dieser Börse. Vertraut, aber der Vergleich zwischen Börsen fehlt.",
              "html": frame(f'<div style="{PAD}">{h1("Inserate",30)}<div style="display:flex;border-bottom:{B};margin-top:10px">'
                            + "".join(f'<div style="padding:8px 10px;{"border-bottom:4px solid var(--ac);font-weight:700" if i == 0 else "color:var(--mute)"}">{b}</div>' for i, b in enumerate(BOERSEN[:2]))
                            + '</div>' + "".join(f'<div style="margin-top:10px">{tag(p, t, "fertig")}</div>' for t, p, _ in TEILE[:2])
                            + f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Weiter")}</div></div>')})
    mini = "".join(f'<span style="display:inline-block;width:22px;height:22px;margin:0 3px 3px 0;border:{B};border-radius:var(--radius);{"background:var(--ac)" if ok == 0 else ""}"></span>'
                   for ok in [1, 0, 0, 1])
    V.append({"name": "Prüfliste: erst was fehlt, dann was fertig ist", "marke": "empfehlung",
              "text": "Oben die Menge als kleine Kästchen-Reihe (4 Inserate, 2 brauchen noch etwas), darunter nur, was noch fehlt – je Zeile Teil, Börse, fehlendes Feld und ein Knopf „wählen“. Fertige Inserate als Etiketten mit Preis darunter. Man arbeitet von oben nach unten ab.",
              "html": frame(f'<div style="{PAD}">{small("2 Teile × 2 Börsen")}<div style="display:flex;align-items:flex-end;gap:12px">{h1("4 Inserate",32)}<div style="padding-bottom:4px">{mini}</div></div>'
                            f'<div style="margin:16px 0 4px">{small("fehlt noch (2)")}</div>'
                            + "".join(f'<div style="display:flex;align-items:center;gap:10px;padding:12px 0;border-bottom:{B}"><div style="flex:1"><b>{f}</b><div style="font-size:14px;color:var(--mute)">{t} · {b}</div></div>'
                                      f'<span style="padding:8px 12px;border:{B};border-radius:var(--radius);font-weight:700">wählen</span></div>' for f, t, b in [("Paketgröße", "Kinderfahrrad", "eBay"), ("Marke", "Lego Feuerwehr", "Kleinanzeigen")])
                            + f'<div style="margin:18px 0 6px">{small("fertig (2)")}</div><div style="display:flex;flex-direction:column;gap:8px">{tag("60 €", "Kinderfahrrad", "Kleinanzeigen · fertig")}{tag("25 €", "Lego Feuerwehr", "eBay · fertig")}</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Weiter zum Veröffentlichen")}</div></div>')})
    return {"titel": "Inserate (Teil × Börse)", "varianten": V}


def s_inserat():
    V = []
    V.append({"name": "Langes Formular", "marke": "marktfuehrer",
              "text": "So macht es die Kleinanzeigen-App: großes Foto oben, darunter ein langes Formular mit grauen Feldern, Preis weit unten (nachgezeichnet).",
              "html": frame('<div style="height:230px;background:var(--soft)"></div><div style="padding:12px 20px">'
                            + "".join(f'<div style="margin-top:10px"><div style="font-size:12px;color:var(--mute)">{l}</div><div style="padding:10px 12px;border-radius:8px;background:var(--soft)">{v}</div></div>'
                                      for l, v in [("Titel", "Kinderfahrrad 16 Zoll"), ("Kategorie", "Fahrräder › Kinder"), ("Zustand", "Gut"), ("Beschreibung", "Gut erhaltenes…"), ("Preis", "60 € VB")]) + '</div>')})
    fields = "".join(f'<div style="display:flex;padding:11px 0;border-bottom:1px dashed var(--line)"><span style="width:104px;flex:none;font-size:12px;font-weight:700;text-transform:uppercase;color:var(--mute);padding-top:2px">{l}</span>'
                     f'<span style="flex:1">{v}</span></div>' for l, v in [("Titel", "Kinderfahrrad 16 Zoll, blau, mit Stützrädern"), ("Kategorie", "Fahrräder › Kinderfahrräder"),
                                                                            ("Zustand", "Gut – leichte Kratzer am Rahmen"), ("Preisart", "VB (aus deiner Voreinstellung)"), ("Versand", "nur Abholung · 1010 Wien")])
    V.append({"name": "Etikett oben, Felder als Zeilen", "marke": "empfehlung",
              "text": "Oben schaltet man zwischen den Börsen-Fassungen um. Der Preis hängt groß als Etikett neben dem Foto, mit „gebraucht meist 45–70 €“. Darunter genau die Felder dieser Börse als ruhige Zeilen, Beschriftung links.",
              "html": frame(f'<div style="{PAD}"><div style="display:flex;border:{B};border-radius:var(--radius);overflow:hidden;font-size:14px;font-weight:700">'
                            + "".join(f'<div style="flex:1;text-align:center;padding:8px;{"background:var(--ac2);color:var(--bg)" if i == 0 else ""}">{b}</div>' for i, b in enumerate(BOERSEN[:2]))
                            + f'</div><div style="display:flex;gap:12px;margin-top:14px">{photo("5 Fotos",150,150)}<div style="flex:1;position:relative;border:{B};border-radius:var(--radius);padding:12px 12px 12px 26px;transform:rotate(-2deg);align-self:flex-start;margin-top:12px">'
                            f'<span style="position:absolute;left:8px;top:16px;width:9px;height:9px;border-radius:50%;border:{B}"></span>'
                            f'<div style="{NUM};font-size:34px;color:var(--ac);line-height:1">60 €</div><div style="font-size:12px">VB</div><div style="font-size:12px;color:var(--mute);margin-top:6px">gebraucht meist 45–70 € (Schätzung)</div></div></div>'
                            f'<div style="margin-top:12px">{fields}</div><div style="margin-top:10px;font-size:14px;color:var(--mute)">Beschreibung (3 Sätze) ›</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Passt so")}</div></div>')})
    V.append({"name": "Vorschau wie bei der Börse", "marke": "",
              "text": "Das Inserat sieht aus wie später bei der Börse (ohne deren Logo); Antippen eines Teils öffnet die Bearbeitung. Gut zur Kontrolle, weniger gut zum Ändern.",
              "html": frame(f'<div style="{PAD}">{small("so sieht es bei Kleinanzeigen aus")}<div style="margin-top:8px;border:{B};border-radius:var(--radius);overflow:hidden">'
                            f'<div style="height:200px;background:var(--soft)"></div><div style="padding:12px"><div style="{NUM};font-size:24px">60 € VB</div><b>Kinderfahrrad 16 Zoll, blau</b>'
                            f'<div style="font-size:13px;color:var(--mute)">1010 Wien · Abholung</div><div style="margin-top:8px;font-size:14px">Gut erhaltenes Kinderfahrrad, leichte Kratzer am Rahmen …</div></div></div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Passt so")}</div></div>')})
    V.append({"name": "Vergleich nebeneinander", "marke": "",
              "text": "Beide Börsen-Fassungen in zwei Spalten, Unterschiede markiert. Gut für Profis, eng auf kleinen iPhones.",
              "html": frame(f'<div style="{PAD}">{h1("Fahrrad",28)}<div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-top:10px;font-size:13px">'
                            + "".join(f'<div style="border:{B};border-radius:var(--radius);padding:8px"><b>{b}</b>' + "".join(f'<div style="padding:6px 0;border-bottom:1px dashed var(--line)">{x}</div>' for x in xs) + '</div>'
                                      for b, xs in [("Kleinanzeigen", ["60 € VB", "Abholung", "Kinderfahrräder"]), ("eBay", ["60 € Festpreis", "<b style=\"color:var(--ac)\">Paket L?</b>", "Kinder › 16 Zoll"])])
                            + f'</div><div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Passt so")}</div></div>')})
    V.append({"name": "Karteikarten zum Wischen", "marke": "",
              "text": "Jedes Feld eine große Karte, Wischen = bestätigen. Sehr einfach für Ungeübte, aber langsam bei vielen Feldern.",
              "html": frame(f'<div style="{PAD}">{small("Feld 3 von 7 · Kleinanzeigen")}<div style="margin-top:40px;border:{B};border-radius:var(--radius);padding:24px;height:300px">'
                            f'{small("Zustand")}<div style="{HEAD};font-size:34px;margin-top:10px">Gut</div><div style="margin-top:8px;color:var(--mute)">leichte Kratzer am Rahmen</div></div>'
                            f'<div style="display:flex;gap:10px;margin-top:20px">{btn("ändern",ghost=True,extra="flex:1")}{btn("stimmt →",extra="flex:1")}</div></div>')})
    return {"titel": "Inserat prüfen", "varianten": V}


def s_publish():
    V = []
    V.append({"name": "Alles-Knopf", "marke": "marktfuehrer",
              "text": "So macht es Clasify: Liste der Börsen mit Schaltern, ein großer Knopf „Jetzt veröffentlichen“, Fortschritt als Kreis (nachgezeichnet).",
              "html": frame(f'<div style="{PAD}"><div style="font:700 22px var(--font)">Veröffentlichen</div>'
                            + "".join(f'<div style="display:flex;justify-content:space-between;padding:14px 0;border-bottom:1px solid var(--soft)"><span>{b}</span><span style="width:46px;height:28px;border-radius:14px;background:{"var(--ac)" if i < 2 else "var(--soft)"}"></span></div>' for i, b in enumerate(BOERSEN))
                            + '<div style="margin:40px auto 0;width:120px;height:120px;border-radius:50%;border:10px solid var(--soft);border-top-color:var(--ac)"></div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:40px;padding:15px;border-radius:12px;background:var(--ac);color:var(--onac);text-align:center;font-weight:600">Jetzt veröffentlichen</div></div>')})
    rows = ""
    for b, items in [("Kleinanzeigen", [("Kinderfahrrad", "60 €", True), ("Lego Feuerwehr", "25 €", True)]), ("eBay", [("Kinderfahrrad", "60 €", True), ("Lego Feuerwehr", "25 €", False)])]:
        rows += f'<div style="margin-top:14px;display:flex;justify-content:space-between;align-items:baseline">{small(b)}<span style="font-size:12px;color:var(--mute)">{"öffnet die App der Börse" if b != "eBay" else "direkt, wenn verbunden"}</span></div>'
        for t, p, on in items:
            rows += (f'<div style="display:flex;align-items:center;gap:12px;padding:11px 0;border-bottom:1px dashed var(--line)">'
                     f'<span style="width:24px;height:24px;border:{B};border-radius:var(--radius);{"background:var(--ac2);color:var(--bg)" if on else ""};text-align:center;line-height:24px;font-weight:700">{"✓" if on else ""}</span>'
                     f'<span style="flex:1">{t}</span><span style="{NUM}">{p}</span></div>')
    V.append({"name": "Abhakliste je Börse mit Ehrlichkeits-Zeile", "marke": "",
              "text": "Je Börse eine Gruppe mit Häkchen je Inserat und einer ehrlichen Zeile, was beim Tippen passiert („öffnet die App der Börse“). Unten ein Knopf mit Zahl: „3 veröffentlichen“. Danach wandert jedes Teil auf dem Laufband zu „Übergeben“.",
              "html": frame(f'<div style="{PAD}">{small("letzter Schritt")}{h1("Veröffentlichen",32)}{rows}'
                            f'<div style="margin-top:14px;font-size:13px;color:var(--mute)">Wiederwert speichert kein Passwort. Bei der Börse tippst du nur noch „Abschicken“.</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("3 veröffentlichen")}</div></div>')})
    prog = "".join(f'<div style="flex:1;height:8px;border:{B};border-radius:var(--radius);{"background:var(--ac)" if i == 0 else ""}"></div>' for i in range(2))
    chk = "".join(f'<div style="display:flex;align-items:center;gap:12px;padding:10px 0;border-bottom:1px dashed var(--line)">'
                  f'<span style="width:24px;height:24px;border:{B};border-radius:var(--radius);background:var(--ac2);color:var(--bg);text-align:center;line-height:24px;font-weight:700">✓</span>'
                  f'<span style="flex:1">{t}</span><span style="{NUM};color:var(--ac)">{p}</span></div>' for t, p in [("Kinderfahrrad 16 Zoll", "60 €"), ("Lego Feuerwehr 60110", "25 €")])
    V.append({"name": "Eine Börse nach der anderen", "marke": "empfehlung",
              "text": "Geführte Reihe, weil man ohnehin nacheinander in die Börsen springt: „Börse 1 von 2 · Kleinanzeigen“, die Inserate dieser Börse mit Häkchen (abwählbar), eine ehrliche Zeile, was passiert, und ein großer Knopf „Bei Kleinanzeigen öffnen“. Danach kommt automatisch eBay.",
              "html": frame(f'<div style="{PAD}">{small("Börse 1 von 2")}<div style="display:flex;gap:6px;margin:6px 0 10px">{prog}</div>{h1("Kleinanzeigen",34)}'
                            f'<div style="margin-top:12px">{chk}</div>'
                            f'<div style="margin-top:14px;padding:10px 12px;border-left:4px solid var(--ac);background:var(--soft);font-size:15px">Die App von Kleinanzeigen öffnet sich mit beiden Inseraten. Dort tippst du nur noch „Anzeige aufgeben“. Kein Passwort in Wiederwert.</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Bei Kleinanzeigen öffnen")}<div style="margin-top:8px">' + btn("eBay zuerst", ghost=True) + '</div></div></div>')})
    V.append({"name": "Stempelkarte", "marke": "",
              "text": "Jedes Inserat als Feld auf einer Stempelkarte; beim Veröffentlichen kommt ein Stempel drauf. Spielerisch, aber Ablauf weniger klar.",
              "html": frame(f'<div style="{PAD}">{h1("Veröffentlichen",30)}<div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:14px">'
                            + "".join(f'<div style="height:120px;border:{B};border-style:dashed;border-radius:var(--radius);padding:10px;font-size:13px;position:relative"><b>{t}</b><div>{b}</div>'
                                      f'{"<div style=\"position:absolute;right:10px;bottom:10px;border:2px solid var(--ac);color:var(--ac);padding:2px 6px;transform:rotate(-12deg);font-weight:700\">ONLINE</div>" if i == 0 else ""}</div>'
                                      for i, (t, b) in enumerate([("Fahrrad", "Kleinanzeigen"), ("Fahrrad", "eBay"), ("Lego", "Kleinanzeigen"), ("Lego", "eBay")]))
                            + f'</div><div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Nächstes stempeln")}</div></div>')})
    V.append({"name": "Zusammenfassung mit einem Knopf", "marke": "",
              "text": "Nur ein Satz („4 Inserate auf 2 Börsen, 1 fehlt noch etwas“) und ein Knopf; Einzelheiten aufklappbar. Schnell, aber weniger Kontrolle.",
              "html": frame(f'<div style="{PAD};padding-top:120px">{h1("4 Inserate auf 2 Börsen",34)}<div style="margin-top:12px;color:var(--mute)">eBay will noch die Paketgröße für das Lego.</div>'
                            f'<div style="margin-top:20px;border-bottom:{B};padding-bottom:6px">Einzelheiten ›</div>'
                            f'<div style="position:absolute;left:20px;right:20px;bottom:36px">{btn("Alle veröffentlichen")}</div></div>')})
    return {"titel": "Veröffentlichen", "varianten": V}


def s_profil():
    V = []
    V.append({"name": "Einstellungsliste mit Symbolen", "marke": "marktfuehrer",
              "text": "So machen es die Marktplatz-Apps: Profilbild oben, darunter graue Gruppen mit Symbol im farbigen Quadrat vor jeder Zeile (nachgezeichnet).",
              "html": frame(f'<div style="{PAD}"><div style="width:72px;height:72px;border-radius:50%;background:var(--soft);margin:10px auto"></div><div style="text-align:center;font-weight:700">Mein Konto</div>'
                            + "".join(f'<div style="display:flex;gap:12px;align-items:center;padding:12px 0;border-bottom:1px solid var(--soft)"><span style="width:28px;height:28px;border-radius:7px;background:var(--ac)"></span><span style="flex:1">{t}</span><span style="color:var(--mute)">›</span></div>'
                                      for t in ["Verbundene Konten", "Benachrichtigungen", "Versand", "Abo", "Datenschutz", "Hilfe"]) + '</div>' + tabs(4, ("Start", "Artikel", "Neu", "Nachrichten", "Profil"), style="icon"))})
    conn = "".join(f'<div style="display:flex;align-items:center;gap:10px;padding:12px 0;border-bottom:{B}"><b style="flex:1">{b}</b>'
                   + (f'<span style="border:2px solid var(--ac);color:var(--ac);padding:1px 6px;font-size:12px;font-weight:700;transform:rotate(-4deg)">VERBUNDEN</span>' if b == "eBay" else f'<span style="font-size:13px;color:var(--mute)">über die App der Börse</span>')
                   + '</div>' for b in BOERSEN)
    V.append({"name": "Börsen zuerst, Rest als Register", "marke": "empfehlung",
              "text": "Ganz oben die Börsen: eBay mit Stempel „verbunden“, die anderen ehrlich „über die App der Börse“. Darunter die übrigen Einstellungen als Register-Leiste in zwei Spalten ohne Symbol-Quadrate.",
              "html": frame(f'<div style="{PAD}">{h1("Profil",30)}<div style="margin-top:12px">{small("deine Börsen")}</div>{conn}'
                            f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:0;margin-top:18px;border-top:{B}">'
                            + "".join(f'<div style="padding:12px 4px;border-bottom:1px dashed var(--line);{"border-right:1px dashed var(--line);" if i % 2 == 0 else "padding-left:12px;"}font-size:15px">{t}</div>'
                                      for i, t in enumerate(["Preisart: VB", "Fester Satz am Ende", "Preis-Orientierung", "Ladenhüter-Erinnerung", "Sicherung", "Sprache: Deutsch", "Abo verwalten", "Datenschutz", "Hilfe", "Kontakt"]))
                            + '</div></div>' + tabs(2))})
    V.append({"name": "Schieber je Börse", "marke": "",
              "text": "Wie im Video gewünscht: je Börse ein Schieber; darunter die Einstellungen als einfache Liste. Vertraut, aber Schieber versprechen eine Verbindung, die es nur bei eBay gibt.",
              "html": frame(f'<div style="{PAD}">{h1("Profil",30)}' + "".join(f'<div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:{B}"><span>{b}</span><span style="width:46px;height:26px;border-radius:13px;border:{B};{"background:var(--ac)" if b == "eBay" else ""}"></span></div>' for b in BOERSEN)
                            + "".join(f'<div style="padding:12px 0;border-bottom:1px dashed var(--line)">{t}</div>' for t in ["Börsen und Angaben", "Fester Satz am Ende", "Sprache", "Abo"]) + '</div>' + tabs(2))})
    V.append({"name": "Verkäufer-Ausweis", "marke": "",
              "text": "Oben eine Ausweiskarte des Verkäufers (Ort, Preisart, Versand, Satz am Ende) – das, was in jedes Inserat kommt; darunter Börsen und Rest.",
              "html": frame(f'<div style="{PAD}"><div style="border:{B};border-radius:var(--radius);padding:14px;margin-top:6px">{small("so verkaufst du")}<div style="{HEAD};font-size:24px;margin:6px 0">VB · Abholung · 1010 Wien</div>'
                            f'<div style="font-size:14px;color:var(--mute)">„Privatverkauf, keine Garantie oder Rücknahme.“</div></div>'
                            + "".join(f'<div style="padding:12px 0;border-bottom:{B}">{b}</div>' for b in BOERSEN) + '</div>' + tabs(2))})
    V.append({"name": "Zwei Reiter: Börsen | Einstellungen", "marke": "",
              "text": "Oben zwei Reiter, Börsen und Einstellungen getrennt. Aufgeräumt, aber Einstellungen sind einen Tipp weiter weg.",
              "html": frame(f'<div style="{PAD}">{h1("Profil",30)}<div style="display:flex;border:{B};border-radius:var(--radius);overflow:hidden;margin-top:10px">'
                            f'<div style="flex:1;text-align:center;padding:8px;background:var(--ac2);color:var(--bg)">Börsen</div><div style="flex:1;text-align:center;padding:8px">Einstellungen</div></div>'
                            + "".join(f'<div style="padding:14px 0;border-bottom:{B}">{b}</div>' for b in BOERSEN) + '</div>' + tabs(2))})
    return {"titel": "Profil", "varianten": V}


BILDSCHIRME = [s_start(), s_fotos(), s_matrix(), s_inserat(), s_publish(), s_profil()]


def main():
    for b in BILDSCHIRME:
        assert sum(v["marke"] == "empfehlung" for v in b["varianten"]) == 1
        assert sum(v["marke"] == "marktfuehrer" for v in b["varianten"]) == 1
        for v in b["varianten"]:
            n = len(v["html"].encode())
            assert n < 9000, (b["titel"], v["name"], n)
    bew = {}
    p = os.path.join(HERE, "bewertung.json")
    if os.path.exists(p):
        bew = json.load(open(p))
    for b in BILDSCHIRME:
        for v in b["varianten"]:
            k = f'{b["titel"]}|{v["name"]}'
            if k in bew.get("varianten", {}):
                v["bewertung"] = bew["varianten"][k]
        if b["titel"] in bew.get("abstand", {}):
            b["abstand"] = bew["abstand"][b["titel"]]
    out = {
        "id": "wiederwert-entwuerfe", "projekt": "wiederwert", "art": "entscheidung",
        "frage": "Für Wiederwert wird mit Platz 1 je Bildschirm und dem Grundstil „Preisauszeichner“ gebaut (Ihre Vorab-Zusage vom 14.12.). Möchten Sie später etwas ändern?",
        "warum": "Gebaut wird mit den markierten Empfehlungen. Die fünf Stile kommen aus der Welt des Gebrauchtverkaufs: Preisetikett, Paketaufkleber, Auktionskatalog, "
                 "Nachtflohmarkt und Basar-Aufkleber. Alle übrigen Entwürfe bleiben erhalten und lassen sich später ohne Umbau wählen.",
        "stile": STILE, "bildschirme": BILDSCHIRME,
        "optionen": ["So lassen (Platz 1 + Preisauszeichner)", "Anderen Stil oder andere Variante (bitte im Kommentar nennen)"],
        "empfehlung": 0, "prio": 2, "status": "erledigt",
        "quelle": "Apps/Wiederwert/entwuerfe/ (Zweig claude/project-thread-e4wcma)",
        "erstellt": "2026-12-14T15:40:00Z",
        "antwort": "Inhaber 14.12. 17:00/18:15: überall Platz 1 + empfohlener Grundstil, vorab freigegeben nach Abstimmung; Änderungen später",
    }
    if bew.get("einigung"):
        out["einigung"] = bew["einigung"]
    json.dump(out, open(os.path.join(HERE, "entwuerfe.json"), "w"), ensure_ascii=False, indent=1)
    # Ansichtsseite: Stil umschaltbar
    css = {s["name"]: ";".join(f"{k}:{v}" for k, v in s["vars"].items()) for s in STILE}
    page = ['<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Wiederwert Entwürfe</title>',
            "".join(s["fonts"] for s in STILE),
            '<style>body{margin:0;padding:16px;font:15px system-ui;background:#ddd}.row{display:flex;gap:16px;overflow-x:auto;padding-bottom:12px}'
            '.v{flex:none;width:390px}.v p{font-size:13px;margin:6px 0}.m{font-weight:700}</style>',
            '<h1>Wiederwert: Entwürfe</h1><p>Grundstil: ' + " ".join(f'<button onclick="st(\'{H.escape(s["name"])}\')">{H.escape(s["name"])}{" (Empfehlung)" if s["marke"] else ""}</button>' for s in STILE) + '</p>',
            '<div id="all" style="' + css[STILE[0]["name"]] + '">']
    for b in BILDSCHIRME:
        page.append(f'<h2>{H.escape(b["titel"])}</h2><div class="row">')
        for v in b["varianten"]:
            lab = {"empfehlung": "EMPFEHLUNG · ", "marktfuehrer": "SO MACHT ES DER MARKTFÜHRER · "}.get(v["marke"], "")
            page.append(f'<div class="v"><p class="m">{lab}{H.escape(v["name"])}</p>{v["html"]}<p>{H.escape(v["text"])}</p></div>')
        page.append('</div>')
    page.append('</div><script>const C=' + json.dumps(css, ensure_ascii=False) + ';function st(n){document.getElementById("all").setAttribute("style",C[n])}</script>')
    open(os.path.join(HERE, "auswahl.html"), "w").write("\n".join(page))
    print("ok", sum(len(b["varianten"]) for b in BILDSCHIRME), "Varianten")


if __name__ == "__main__":
    main()
