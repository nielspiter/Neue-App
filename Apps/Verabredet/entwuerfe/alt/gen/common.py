# Gemeinsame Bausteine für die Entwürfe (nur Erzeugung; jede Variante bleibt eine eigenständige HTML-Schnipsel-Datei).
STILE = [
    {"key": "programmheft", "name": "Programmheft", "marke": "empfehlung",
     "inspiration": "Wochenprogramm einer Stadtzeitung / Kinoprogramm-Heft (Spalten nach Tag, Uhrzeit vorne, Haarlinien, Leuchtmarker)",
     "text": "Wie das Programm einer Stadtzeitung: Tage als linke Randspalte, Uhrzeit groß in Festbreite, Titel in einer Zeitungs-Antiqua, Person nur klein darunter. Flaschengrün als Zusage-Farbe („geht klar“), gelber Leuchtmarker nur für das, was diese Woche zählt. 0-px-Ecken, doppelte Kopflinie, keine Schatten. Weit weg vom Rot/Pink des Marktführers und von runden Foto-Karten.",
     "warum": "Die Startseite ist ein Wochenprogramm – genau die Idee „erst der Plan“. Man liest es wie ein gewohntes Heft, große Uhrzeiten sind auch mit großer Schrift lesbar, Grün und Gelb haben in der Dating-Kategorie niemand.",
     "vars": {"--bg": "#EEF0F1", "--card": "#FFFFFF", "--ink": "#101214", "--sub": "#50565D", "--line": "#101214", "--hair": "#C8CDD2",
              "--ac": "#0B6E4F", "--onac": "#FFFFFF", "--ac2": "#FFE03A", "--warn": "#B3261E", "--ok": "#0B6E4F", "--tint": "#E2EFE9",
              "--radius": "0px", "--rule": "2px", "--font": "'DM Sans', Arial, sans-serif", "--font-head": "'DM Serif Display', Georgia, serif",
              "--font-num": "'Fragment Mono', 'Courier New', monospace"},
     "fonts": "family=DM+Sans:opsz,wght@9..40,400;9..40,600;9..40,700&family=DM+Serif+Display&family=Fragment+Mono",
     "schriftpaar": "DM Sans / DM Serif Display (+ Fragment Mono)",
     "formen": "0 px, doppelte Kopflinie (2 px + Haarlinie), Tages-Randspalte, Leuchtmarker-Balken, Stempelrahmen, keine Schatten"},
    {"key": "eintrittskarte", "name": "Eintrittskarte", "marke": "",
     "inspiration": "Theater- und Konzertkarte mit Abriss (Abschnitt, Perforation, Reihe/Platz-Felder)",
     "text": "Jeder Plan ist eine Karte mit Abriss: links das Datum im Abschnitt, rechts das Programm, dazwischen eine Lochreihe. Dunkler Saal (Anthrazit), Bernstein wie Saallicht, schmale hohe Antonio-Ziffern für Uhrzeiten, Jost für Text.",
     "warum": "Ein Treffen fühlt sich wie eine Karte für einen Abend an; dunkel ist abends angenehm.",
     "vars": {"--bg": "#16181D", "--card": "#23262E", "--ink": "#F2F0EB", "--sub": "#A7AAB2", "--line": "#F2F0EB", "--hair": "#3A3E48",
              "--ac": "#FFB020", "--onac": "#16181D", "--ac2": "#7FD1FF", "--warn": "#FF6B5E", "--ok": "#6FD39A", "--tint": "#3A2F14",
              "--radius": "6px", "--rule": "1.5px", "--font": "'Jost', 'Trebuchet MS', sans-serif", "--font-head": "'Antonio', 'Arial Narrow', sans-serif",
              "--font-num": "'Antonio', 'Arial Narrow', sans-serif"},
     "fonts": "family=Jost:wght@400;500;600;700&family=Antonio:wght@400;600;700",
     "schriftpaar": "Jost / Antonio",
     "formen": "6 px, Kartenabriss mit Lochreihe und Halbkreis-Kerben, Reihe/Platz-Felder, Bernstein nur als Saallicht-Akzent"},
    {"key": "abfahrtsplan", "name": "Abfahrtsplan", "marke": "",
     "inspiration": "Gelber Abfahrtsplan am Bahnsteig (Aushangfahrplan: Uhrzeit-Spalte, Ziel, Gleis, Hinweise)",
     "text": "Vollgelbe Fläche wie der Aushang am Bahnsteig, schwarze Tabellenlinien, Uhrzeit links in Monospace, Ziel fett, Hinweise in Rot. Keine Ecken, keine Karten – alles Zeilen.",
     "warum": "Sofort erkennbar und sehr gut lesbar; ungewöhnlich laut für eine Partnersuche.",
     "vars": {"--bg": "#F8E45C", "--card": "#FFF5B0", "--ink": "#141414", "--sub": "#4A4520", "--line": "#141414", "--hair": "#C9B73A",
              "--ac": "#141414", "--onac": "#F8E45C", "--ac2": "#D7261E", "--warn": "#D7261E", "--ok": "#1D6B2E", "--tint": "#FFF5B0",
              "--radius": "0px", "--rule": "1px", "--font": "'Reddit Sans', Arial, sans-serif", "--font-head": "'Reddit Sans', Arial, sans-serif",
              "--font-num": "'Reddit Mono', 'Courier New', monospace"},
     "fonts": "family=Reddit+Sans:wght@400;600;800;900&family=Reddit+Mono:wght@500;700",
     "schriftpaar": "Reddit Sans / Reddit Mono",
     "formen": "0 px, nur Tabellenlinien 1 px, schwarze Kopfbalken, Rot nur für Hinweise"},
    {"key": "ballkarte", "name": "Tanzkarte", "marke": "",
     "inspiration": "Wiener Ball-Tanzkarte (Damenspende) mit Tanzfolge, Goldschnitt-Linie und Kordel",
     "text": "Weiße Karte mit feiner Goldlinie und Tanzfolge-Liste: Playfair kursiv für Titel, Josefin Sans in Sperrsatz für Etiketten, Tiefpetrol als Hauptfarbe. Ovale Knöpfe wie Kordel-Ösen.",
     "warum": "Erwachsen, festlich, wienerisch; die Tanzfolge passt zur Wochenfolge.",
     "vars": {"--bg": "#FFFFFF", "--card": "#F4F5F8", "--ink": "#1B1A24", "--sub": "#5E5C6B", "--line": "#1B1A24", "--hair": "#DCDDE6",
              "--ac": "#0D5C63", "--onac": "#FFFFFF", "--ac2": "#B08D2E", "--warn": "#A4262C", "--ok": "#2E7D4F", "--tint": "#E3F0F1",
              "--radius": "18px", "--rule": "1px", "--font": "'Josefin Sans', 'Century Gothic', sans-serif", "--font-head": "'Playfair Display', Georgia, serif",
              "--font-num": "'Playfair Display', Georgia, serif"},
     "fonts": "family=Josefin+Sans:wght@400;600;700&family=Playfair+Display:ital,wght@0,600;0,800;1,600",
     "schriftpaar": "Josefin Sans / Playfair Display",
     "formen": "18 px ovale Knöpfe, Goldlinie doppelt, Sperrsatz-Etiketten, Kursiv-Titel"},
    {"key": "postkarte", "name": "Postkarte", "marke": "",
     "inspiration": "Ansichtskarte mit Briefmarkenfeld, Wellen-Poststempel und Adresslinien",
     "text": "Himmelgraue Fläche, weiße Karten mit hartem 2-px-Rand, rechts oben ein Markenfeld, Wellenstempel als Datum. Vollkorn für Titel, Nunito Sans für Text, Poststempel-Blau mit Ziegel-Orange.",
     "warum": "Freundlich und persönlich, wie eine Einladung per Karte.",
     "vars": {"--bg": "#DDE6EC", "--card": "#FFFFFF", "--ink": "#182430", "--sub": "#4D5E6E", "--line": "#182430", "--hair": "#B3C2CE",
              "--ac": "#2B50C8", "--onac": "#FFFFFF", "--ac2": "#E06A2C", "--warn": "#B5321F", "--ok": "#2F7A4B", "--tint": "#E8EEFB",
              "--radius": "3px", "--rule": "2px", "--font": "'Nunito Sans', Verdana, sans-serif", "--font-head": "'Vollkorn', Georgia, serif",
              "--font-num": "'Vollkorn', Georgia, serif"},
     "fonts": "family=Nunito+Sans:opsz,wght@6..12,400;6..12,600;6..12,800&family=Vollkorn:wght@600;800",
     "schriftpaar": "Nunito Sans / Vollkorn",
     "formen": "3 px, harte 2-px-Ränder, Markenfeld mit Zackenrand, Wellenstempel, Adresslinien"},
]

IC = {
 "uhr": '<circle cx="12" cy="12" r="8.5"/><path d="M12 7v5l3.5 2"/>',
 "ort": '<path d="M12 21s-6.5-6-6.5-11a6.5 6.5 0 0 1 13 0c0 5-6.5 11-6.5 11z"/><circle cx="12" cy="10" r="2.2"/>',
 "tasse": '<path d="M4 9h12v5a6 6 0 0 1-12 0z"/><path d="M16 10.5h1.5a2.2 2.2 0 0 1 0 4.4H16M7 3.5c-.8 1 .8 2 0 3M11 3.5c-.8 1 .8 2 0 3"/>',
 "blatt": '<path d="M5 4h14v17H5z"/><path d="M8 9h8M8 13h8M8 17h5"/><circle cx="12" cy="4" r="1.6"/>',
 "meine": '<path d="M6 3h9l3 3v15H6z"/><path d="M15 3v3h3M9 12l2 2 4-4"/>',
 "plus": '<path d="M12 5v14M5 12h14"/>',
 "stift": '<path d="M4 20l1-4L16 5l3 3L8 19z"/><path d="M14 7l3 3"/>',
 "ich": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4.5 4-6.5 8-6.5s7 2 8 6.5"/>',
 "haken": '<path d="M5 12.5l4.5 4.5L19 7"/>',
 "teilen": '<path d="M12 3v12M7.5 7.5L12 3l4.5 4.5M5 13v7h14v-7"/>',
 "schild": '<path d="M12 3l7 3v6c0 4.5-3 7.5-7 9-4-1.5-7-4.5-7-9V6z"/><path d="M9 12l2.2 2.2L15.5 10"/>',
 "flagge": '<path d="M6 21V4M6 4h11l-2.5 4L17 12H6"/>',
 "kamera": '<path d="M3.5 8h4l2-3h5l2 3h4v11h-17z"/><circle cx="12" cy="13" r="3.6"/>',
 "zurueck": '<path d="M15 5l-7 7 7 7"/>',
 "chat": '<path d="M4 5h16v11H10l-6 4z"/>',
 "schloss": '<path d="M6 11h12v9H6z"/><path d="M9 11V8a3 3 0 0 1 6 0v3"/>',
 "glocke": '<path d="M6 16V11a6 6 0 0 1 12 0v5l1.5 2h-15z"/><path d="M10 21h4"/>',
 "kreuz": '<path d="M6 6l12 12M18 6L6 18"/>',
 "pfeil": '<path d="M5 12h14M13 6l6 6-6 6"/>',
 "sprache": '<path d="M4 5h9M8.5 3v2M6 5c0 4 3 7 6 8M11 5c0 4-3 7-6 8M13 21l4-10 4 10M14.5 17.5h5"/>',
 "licht": '<circle cx="12" cy="12" r="4"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M19 5l-2 2M7 17l-2 2"/>',
 "gruppe": '<circle cx="8" cy="9" r="3"/><circle cx="16" cy="9" r="3"/><path d="M2.5 20c.8-3.5 3-5 5.5-5s4.7 1.5 5.5 5M10.5 20c.8-3.5 3-5 5.5-5s4.7 1.5 5.5 5"/>',
 "stern": '<path d="M12 4l2.4 5 5.4.6-4 3.7 1.1 5.4L12 16l-4.9 2.7 1.1-5.4-4-3.7 5.4-.6z"/>',
 "herz": '<path d="M12 20s-7.5-4.6-7.5-10A4.3 4.3 0 0 1 12 7.4 4.3 4.3 0 0 1 19.5 10c0 5.4-7.5 10-7.5 10z"/>',
 "blitz": '<path d="M13 3L5 14h6l-1 7 8-11h-6z"/>',
 "rueck": '<path d="M5 9a8 8 0 1 1-1 6M5 4v5h5"/>',
 "regler": '<path d="M4 7h10M18 7h2M4 17h4M12 17h8"/><circle cx="16" cy="7" r="2"/><circle cx="10" cy="17" r="2"/>',
 "flamme": '<path d="M12 21c-4 0-6.5-2.6-6.5-6 0-4 3.5-5.5 3.5-10 3 2 4 4 4 6 1-1 1.5-2 1.5-3 2 1.5 4 4 4 7 0 3.4-2.5 6-6.5 6z"/>',
 "pin": '<circle cx="12" cy="7" r="3.5"/><path d="M12 10.5V21"/>',
 "pfeilr": '<path d="M9 5l7 7-7 7"/>',
}


USED = []


def I(name, size=18, sw=None, extra=""):
    """Strich-Symbol; Form steht einmal je Variante als <symbol>, verwendet per <use>."""
    if name not in USED:
        USED.append(name)
    s = f' stroke-width="{sw}"' if sw else ""
    return f'<svg width="{size}" height="{size}" viewBox="0 0 24 24"{s}{extra}><use href="#@@{name}"/></svg>'


def P(size=32, r="0"):
    """Neutrale Personen-Fläche (Silhouette, nur CSS)."""
    rr = f";border-radius:{r}" if r != "0" else ""
    return f'<i class="pf" style="width:{size}px;height:{size}px{rr}"></i>'


def base(c):
    return (f'.{c}{{width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--ink);font:15px/1.35 var(--font);box-sizing:border-box}}'
            f'.{c} *{{box-sizing:border-box;margin:0;padding:0}}'
            f'.{c} svg{{fill:none;stroke:currentColor;stroke-width:1.7;stroke-linecap:round;stroke-linejoin:round;flex:none}}'
            f'.{c} .h{{font-family:var(--font-head)}}.{c} .n{{font-family:var(--font-num)}}.{c} .s{{color:var(--sub)}}'
            f'.{c} .pf{{display:inline-block;flex:none;background:var(--hair);position:relative;overflow:hidden;vertical-align:middle}}'
            f'.{c} .pf::before{{content:"";position:absolute;left:32%;top:16%;width:36%;height:36%;border-radius:50%;background:var(--sub)}}'
            f'.{c} .pf::after{{content:"";position:absolute;left:12%;top:62%;width:76%;height:70%;border-radius:50% 50% 0 0;background:var(--sub)}}'
            f'.{c} .r{{display:flex;align-items:center}}.{c} .sb{{display:flex;justify-content:space-between;padding:14px 28px 6px;font-size:14px;font-weight:600}}')


SB = '<div class="sb"><span>9:41</span><span>&#9646;&#9646;&#9646; 82 %</span></div>'


def tab(c, active):
    names = [("blatt", "Pläne"), ("meine", "Meine Pläne"), (None, "Vorschlagen"), ("tasse", "Treffen"), ("ich", "Ich")]
    css = (f'.{c} .tb{{position:absolute;left:0;right:0;bottom:0;height:84px;display:flex;border-top:var(--rule) solid var(--line);background:var(--bg);padding:6px 4px 0}}'
           f'.{c} .tb>div{{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;font-size:10.5px;color:var(--sub)}}'
           f'.{c} .tb>.on{{color:var(--ink);font-weight:700}}'
           f'.{c} .tb>.v{{color:var(--onac);flex:1.25}}.{c} .tb>.v b{{background:var(--ac);border-radius:var(--radius);width:62px;height:34px;display:flex;align-items:center;justify-content:center}}.{c} .tb>.v span{{color:var(--ink);font-weight:700}}')
    h = '<div class="tb">'
    for i, (ic, lab) in enumerate(names):
        if ic is None:
            h += f'<div class="v"><b>{I("stift", 20, 2)}</b><span>{lab}</span></div>'
        else:
            h += f'<div class="{"on" if i == active else ""}">{I(ic, 24)}<span>{lab}</span></div>'
    return css, h + '</div>'


def wrap(c, css, body):
    css = css.replace("&.", "& .").replace("&", "." + c)
    defs = "".join(f'<symbol id="{c}-{n}" viewBox="0 0 24 24">{IC[n]}</symbol>' for n in USED)
    USED.clear()
    body = body.replace("#@@", "#" + c + "-")
    return f'<div class="{c}"><style>{base(c)}{css}</style><svg width="0" height="0" style="position:absolute">{defs}</svg>{body}</div>'


# Marktführer-Nachzeichnung: gemeinsame Teile
def mtab(c, active):
    css = (f'.{c} .mt{{position:absolute;left:0;right:0;bottom:0;height:82px;display:flex;justify-content:space-around;padding-top:12px;background:var(--bg);border-top:1px solid var(--hair)}}'
           f'.{c} .mt span{{color:var(--hair)}}.{c} .mt .on{{color:var(--warn)}}')
    ics = ["flamme", "blatt", "stern", "chat", "ich"]
    return css, '<div class="mt">' + "".join(f'<span class="{"on" if i == active else ""}">{I(x, 28, 2)}</span>' for i, x in enumerate(ics)) + '</div>'
