#!/usr/bin/env python3
"""Blattkunde (Pflanzen bestimmen) – Entwurfsrunde 2 (Verbesserungen aus bewertung.md v1) (14.12.2026, Konto 2) nach SOLL.md-Nachträgen 15:40–19:15.

Erzeugt stile.json (5 Grundstile) und bildschirme.json (6 Bildschirme × 5 Varianten, statisches HTML nur mit CSS-Variablen).
Bilder: render.py. Alle Pflanzen sind gezeichnet (keine Fotos, keine fremden Bilder oder Logos).
"""
import json, os

HERE = os.path.dirname(os.path.abspath(__file__))

STILE = [
    {"id": "herbar", "name": "Herbarbeleg", "marke": "empfehlung",
     "inspiration": "Herbarbogen im Naturkundemuseum: kühles Montagepapier, Klebestreifen über dem Stängel, getipptes Etikett unten rechts, Sammlernummer",
     "text": "Für Spaziergänger, Gärtner und Eltern, die wissen wollen, was sie vor sich haben: Jede Bestimmung wird zum Herbarbeleg mit Etikett. "
             "Kühles Bogengrau statt Creme, Tusche fast schwarz, Etikettenviolett nur für Nummern und Stempel, Ocker für Klebestreifen. Eckig, Haarlinien, "
             "Etikettenfelder wie im Museum, Zahlen in Schreibmaschinen-Mono. Übernommen vom Thema: Bogen, Etikett, Klebestreifen; eigen: "
             "Merkmal-Pfeile am gezeichneten Blatt, Gießstreifen statt Kacheln. Kein Grün als Hauptfarbe, keine runden Karten, kein Schatten.",
     "vars": {"--bg": "#E9ECEA", "--fg": "#16191B", "--mute": "#596066", "--ac": "#5B37C8", "--ac2": "#C99A2E",
              "--card": "#F7F8F6", "--line": "#A7AFB3", "--radius": "0px", "--font": "'Geologica', sans-serif",
              "--font-head": "'Petrona', serif", "--font-num": "'Sometype Mono', monospace", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Geologica:wght@400;600;800&family=Petrona:ital,wght@0,600;0,800;1,600&family=Sometype+Mono:wght@400;600&display=swap"},
    {"id": "blaudruck", "name": "Blaudruck", "marke": "",
     "inspiration": "Cyanotypie der Botanikerin Anna Atkins (1843): weiße Pflanzen-Schattenrisse auf Preußischblau",
     "text": "Für Leute, die Pflanzen schön finden und sammeln: jede Pflanze erscheint als weißer Schattenriss auf tiefem Preußischblau, "
             "Sonnengelb nur für die Hauptaktion. DM Serif Display für Namen, Kanit für Text. Flächen ohne Rahmen, keine Karten, Pflanze als Bild-Mitte.",
     "vars": {"--bg": "#173A8A", "--fg": "#F4F7FF", "--mute": "#AFC0EC", "--ac": "#FFD23F", "--ac2": "#FFFFFF",
              "--card": "#1F4699", "--line": "#5674C2", "--radius": "0px", "--font": "'Kanit', sans-serif",
              "--font-head": "'DM Serif Display', serif", "--font-num": "'Kanit', sans-serif", "--on-ac": "#14244F"},
     "fonts": "https://fonts.googleapis.com/css2?family=DM+Serif+Display&family=Kanit:wght@300;400;600&display=swap"},
    {"id": "lampe", "name": "Pflanzenlampe", "marke": "",
     "inspiration": "Pflanzenlampe im dunklen Zimmer: violett-pinkes Wachstumslicht, Messgeräte-Anzeigen",
     "text": "Für Zimmerpflanzen-Fans, die abends gießen und pflegen: dunkler Raum, Magenta wie eine Pflanzenlampe als einziger Akzent, "
             "Messwerte in Mono. Bai Jamjuree für Titel, Reddit Mono für Werte. Dünne Linien, kantige Felder.",
     "vars": {"--bg": "#111015", "--fg": "#F2EEF7", "--mute": "#9C95AA", "--ac": "#FF3FD2", "--ac2": "#8FD8FF",
              "--card": "#1B1921", "--line": "#3A3545", "--radius": "3px", "--font": "'Bai Jamjuree', sans-serif",
              "--font-head": "'Bai Jamjuree', sans-serif", "--font-num": "'Reddit Mono', monospace", "--on-ac": "#111015"},
     "fonts": "https://fonts.googleapis.com/css2?family=Bai+Jamjuree:wght@400;600;700&family=Reddit+Mono:wght@400;600&display=swap"},
    {"id": "samentuete", "name": "Samentüte", "marke": "",
     "inspiration": "Bedruckte Samentüten aus dem Gartenmarkt: kräftige Flächenfarben, große Schrift, Aussaat-Kalender auf der Rückseite",
     "text": "Für Hobbygärtner im Beet: warmes Tütengelb, Tomatenrot und Kornblau als flache Druckfarben, Shrikhand für Namen, Be Vietnam Pro für Text. "
             "Breite Bänder statt Karten, Kalenderleisten wie auf der Tütenrückseite.",
     "vars": {"--bg": "#FFE9A8", "--fg": "#2A1608", "--mute": "#6E5434", "--ac": "#E4421B", "--ac2": "#2D5BFF",
              "--card": "#FFF6D8", "--line": "#2A1608", "--radius": "10px", "--font": "'Be Vietnam Pro', sans-serif",
              "--font-head": "'Shrikhand', cursive", "--font-num": "'Be Vietnam Pro', sans-serif", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Shrikhand&family=Be+Vietnam+Pro:wght@400;600;800&display=swap"},
    {"id": "schluessel", "name": "Bestimmungsschlüssel", "marke": "",
     "inspiration": "Gedruckter Bestimmungsschlüssel (Flora-Buch): nummerierte Gabeln 1a/1b, Strichzeichnungen, Randziffern",
     "text": "Für Genaue und Naturkundige: reines Weiß, Schwarz, Signalorange nur für die Gabel-Nummern. Gentium Book Plus für Text wie im Buch, "
             "Kumbh Sans für Bedienelemente. Randziffern, Strichzeichnungen, keine Flächen.",
     "vars": {"--bg": "#FFFFFF", "--fg": "#0B0B0B", "--mute": "#5C5C5C", "--ac": "#FF5A00", "--ac2": "#0B0B0B",
              "--card": "#FFFFFF", "--line": "#0B0B0B", "--radius": "0px", "--font": "'Kumbh Sans', sans-serif",
              "--font-head": "'Gentium Book Plus', serif", "--font-num": "'Kumbh Sans', sans-serif", "--on-ac": "#FFFFFF"},
     "fonts": "https://fonts.googleapis.com/css2?family=Gentium+Book+Plus:ital,wght@0,400;0,700;1,400&family=Kumbh+Sans:wght@400;600;800&display=swap"},
]

BASE = ("*{box-sizing:border-box;margin:0;padding:0}.s{width:390px;height:844px;overflow:hidden;position:relative;background:var(--bg);"
        "color:var(--fg);font:15px/1.35 var(--font)}.h{font-family:var(--font-head)}.n{font-family:var(--font-num)}.m{color:var(--mute)}"
        ".ac{color:var(--ac)}.b{font-weight:700}.sb{height:44px;display:flex;justify-content:space-between;padding:14px 22px 0;font:600 14px var(--font)}"
        ".hl{border-top:1px solid var(--line)}.it{font-style:italic}")

# ---------------------------------------------------------------- Zeichnungen (eigene, keine Fotos)
LEAF = {
    "ahorn": "M32 60V36M32 36L14 40l6-8-12-6 10-2-4-12 12 8 6-16 6 16 12-8-4 12 10 2-12 6 6 8z",
    "eiche": "M32 62V12M32 12c-6 2-10 6-8 10-6 0-8 6-4 9-6 2-6 8-1 10-4 4-1 9 5 9M32 12c6 2 10 6 8 10 6 0 8 6 4 9 6 2 6 8 1 10 4 4 1 9-5 9",
    "farn": "M32 62C30 40 34 20 32 4" + "".join(f"M{32 - (i % 2) * 0}{' '}{58 - i * 6}l{-12 + i}{' '}{-4}M32 {58 - i * 6}l{12 - i} -4" for i in range(8)),
    "bluete": "M32 62V34M32 34c-4-10-14-10-14-2s10 6 14 2zm0 0c4-10 14-10 14-2s-10 6-14 2zm0 0c-10-4-10-16-2-16s6 12 2 16zm0 0c10-4 10-16 2-16s-6 12-2 16zM32 50c-8-6-14-2-12 2",
    "monstera": "M32 62V46M32 46C14 46 4 34 6 20C8 8 20 4 32 12C44 4 56 8 58 20C60 34 50 46 32 46zM32 12V46M8 24l9 3M7 33l10 1M56 24l-9 3M57 33l-10 1",
    "salbei": "M32 62V8M32 20c-10-2-14 4-10 8 4 2 8-2 10-8zM32 20c10-2 14 4 10 8-4 2-8-2-10-8zM32 36c-12-2-16 6-10 9 5 1 8-3 10-9zM32 36c12-2 16 6 10 9-5 1-8-3-10-9z",
}


def leaf(kind, w=64, h=64, col="var(--fg)", sw=1.6, fill="none"):
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 64 64"><path d="{LEAF[kind]}" fill="{fill}" stroke="{col}" '
            f'stroke-width="{sw}" stroke-linejoin="round" stroke-linecap="round"/></svg>')


ICON = {
    "start": '<path d="M4 20V9l8-5 8 5v11M9 20v-6h6v6" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "doktor": '<path d="M12 3v6M9 6h6M5 21c0-6 3-9 7-9s7 3 7 9" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M12 14v5" stroke="currentColor" stroke-width="1.8"/>',
    "garten": '<path d="M4 20h16M7 20v-5c0-3 2-5 5-5s5 2 5 5v5M12 10V4M12 6c-2-2-5-1-5 1M12 6c2-2 5-1 5 1" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "profil": '<path d="M5 4h14v16H5zM8 9h8M8 13h8M8 17h5" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "cam": '<path d="M3 8h4l2-3h6l2 3h4v11H3z" fill="none" stroke="currentColor" stroke-width="1.8"/><circle cx="12" cy="13" r="3.5" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "lupe": '<circle cx="10" cy="10" r="6" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M15 15l6 6" stroke="currentColor" stroke-width="2"/>',
    "tropfen": '<path d="M12 3c4 6 6 9 6 12a6 6 0 0 1-12 0c0-3 2-6 6-12z" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "sonne": '<circle cx="12" cy="12" r="4" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M12 2v3M12 19v3M2 12h3M19 12h3M5 5l2 2M17 17l2 2M5 19l2-2M17 7l2-2" stroke="currentColor" stroke-width="1.6"/>',
    "thermo": '<path d="M10 4h4v10a4 4 0 1 1-4 0z" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "erde": '<path d="M3 14h18l-2 7H5zM12 14V6M12 8c-2-3-6-2-6 0" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "gift": '<path d="M12 3l9 17H3z" fill="none" stroke="currentColor" stroke-width="1.8"/><path d="M12 10v5M12 17v1" stroke="currentColor" stroke-width="2"/>',
    "plus": '<path d="M12 5v14M5 12h14" stroke="currentColor" stroke-width="2"/>',
    "blitz": '<path d="M13 2L5 14h6l-1 8 8-12h-6z" fill="none" stroke="currentColor" stroke-width="1.8"/>',
    "bild": '<path d="M3 5h18v14H3zM3 16l5-5 4 4 3-3 6 6" fill="none" stroke="currentColor" stroke-width="1.8"/>',
}


def ic(name, size=22):
    return f'<svg width="{size}" height="{size}" viewBox="0 0 24 24">{ICON[name]}</svg>'


def dock(active, kind="eigen"):
    """Menüleiste. eigen: Start · Doktor · [Bestimmen] · Garten · Profil, Mittelknopf eckig als Etikett; marktfuehrer: runder Kamera-Knopf."""
    names = [("start", "Start"), ("doktor", "Doktor"), None, ("garten", "Garten"), ("profil", "Profil")]
    if kind == "marktfuehrer":
        names = [("start", "Für dich"), ("doktor", "Diagnose"), None, ("garten", "Meine Pfl."), ("profil", "Mehr")]
    cells = []
    for it in names:
        if it is None:
            if kind == "marktfuehrer":
                cells.append(f'<div style="width:62px;height:62px;border-radius:50%;background:var(--ac);color:var(--on-ac);display:flex;align-items:center;justify-content:center;margin-top:-26px;box-shadow:0 4px 12px rgba(0,0,0,.25)">{ic("cam",28)}</div>')
            else:
                cells.append(f'<div style="height:48px;padding:0 12px;background:var(--fg);color:var(--bg);display:flex;align-items:center;gap:6px;border-radius:var(--radius);font:700 13px var(--font)">{ic("lupe",20)}Bestimmen</div>')
            continue
        k, t = it
        on = k == active
        col = "var(--ac)" if on else "var(--mute)"
        bar = 'border-top:3px solid var(--ac);' if (on and kind != "marktfuehrer") else 'border-top:3px solid transparent;'
        cells.append(f'<div style="{bar}padding-top:6px;width:58px;text-align:center;color:{col};font:600 10px var(--font)">{ic(k)}<div>{t}</div></div>')
    return (f'<div style="position:absolute;left:0;right:0;bottom:0;height:84px;background:var(--card);border-top:1px solid var(--line);'
            f'display:flex;justify-content:space-around;align-items:flex-start;padding:0 4px">{"".join(cells)}</div>')


def stamp(t, rot=-5, size=11):
    return (f'<span style="display:inline-block;border:2px solid var(--ac);color:var(--ac);padding:2px 6px;font:700 {size}px var(--font-num);'
            f'letter-spacing:.08em;transform:rotate({rot}deg);text-transform:uppercase">{t}</span>')


def tape(x, y, rot=-8, w=54):
    return f'<div style="position:absolute;left:{x}px;top:{y}px;width:{w}px;height:16px;background:var(--ac2);opacity:.55;transform:rotate({rot}deg)"></div>'


def sicher(stufe):
    """Sicherheits-Skala als drei Kästchen (unsicher · wahrscheinlich · sicher) statt Prozent-Ring."""
    names = ["unsicher", "wahrscheinlich", "sicher"]
    out = "".join(f'<div style="flex:1;height:10px;background:{"var(--fg)" if i < stufe else "transparent"};border:1px solid var(--fg)"></div>' for i in range(3))
    return (f'<div style="display:flex;gap:3px;width:120px">{out}</div><div class="n" style="font-size:11px;margin-top:3px">{names[stufe - 1]}</div>')


def giesstreifen(rows, today=2):
    """Markenzeichen 2: Gießstreifen – je Pflanze eine Wochenzeile, Tropfen an den fälligen Tagen, heute markiert."""
    days = ["Mo", "Di", "Mi", "Do", "Fr", "Sa", "So"]
    head = "".join(f'<div class="n" style="width:30px;text-align:center;font-size:11px;{"color:var(--ac);font-weight:700" if i == today else "color:var(--mute)"}">{d}</div>' for i, d in enumerate(days))
    out = f'<div style="display:flex;padding-left:104px">{head}</div>'
    for name, due in rows:
        cells = "".join(
            f'<div style="width:30px;height:26px;display:flex;align-items:center;justify-content:center;{"background:var(--card);" if i == today else ""}">'
            + (f'<svg width="12" height="15" viewBox="0 0 24 30"><path d="M12 2c6 9 9 13 9 18a9 9 0 0 1-18 0c0-5 3-9 9-18z" fill="{"var(--ac)" if i == today else "var(--fg)"}"/></svg>' if i in due else
               '<div style="width:3px;height:3px;background:var(--line)"></div>') + '</div>' for i in range(7))
        out += f'<div style="display:flex;align-items:center;border-top:1px solid var(--line)"><div style="width:104px;font-size:13px;white-space:nowrap;overflow:hidden">{name}</div>{cells}</div>'
    return out


def page(body, extra=""):
    return f'<style>{BASE}{extra}</style><div class="s"><div class="sb n"><span>9:41</span><span>●●● ▮</span></div>{body}</div>'


def btn(t, icon=None, full=True, inv=False):
    bg, fg = ("var(--fg)", "var(--bg)") if not inv else ("var(--ac)", "var(--on-ac)")
    i = ic(icon, 20) if icon else ""
    return (f'<div style="{"width:100%;" if full else ""}height:54px;background:{bg};color:{fg};display:flex;align-items:center;justify-content:center;gap:8px;'
            f'border-radius:var(--radius);font:700 16px var(--font)">{i}{t}</div>')


def rund_card(inner, pad=14):
    """nur für Marktführer-Nachzeichnungen"""
    return f'<div style="background:var(--card);border-radius:16px;padding:{pad}px;box-shadow:0 2px 8px rgba(0,0,0,.08)">{inner}</div>'


# ---------------------------------------------------------------- 1 Start
def start_mf():
    tiles = "".join(rund_card(f'<div style="width:40px;height:40px;border-radius:50%;background:var(--ac);color:var(--on-ac);display:flex;align-items:center;justify-content:center">{ic(i)}</div>'
                              f'<div class="b" style="margin-top:8px">{t}</div><div class="m" style="font-size:12px">{s}</div>')
                    for i, t, s in [("cam", "Bestimmen", "Pflanze erkennen"), ("doktor", "Diagnose", "Krankheit finden")])
    arts = "".join(f'<div style="min-width:160px">{rund_card(f"<div style=height:70px;border-radius:10px;background:var(--line);opacity:.5></div><div class=b style=font-size:12px;margin-top:6px>{t}</div>", 8)}</div>' for t in ["10 Zimmerpflanzen für Anfänger", "Giftige Pflanzen"])
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Pflanzen-Erkenner</div>'
         f'<div style="margin-top:10px;height:42px;border-radius:21px;background:var(--card);display:flex;align-items:center;gap:8px;padding:0 14px" class="m">{ic("lupe",18)} Pflanzen suchen</div>'
         f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:16px">{tiles}</div>'
         f'<div class="b" style="margin-top:20px;font-size:17px">Pflege-Tipps</div><div style="display:flex;gap:12px;margin-top:8px;overflow:hidden">{arts}</div>'
         f'<div class="b" style="margin-top:18px;font-size:17px">Heute fällig</div>'
         f'<div style="margin-top:8px">{rund_card("<div style=display:flex;gap:10px;align-items:center><div style=width:44px;height:44px;border-radius:12px;background:var(--line)></div><div><div class=b>Monstera gießen</div><div class=m style=font-size:12px>Mein Garten</div></div></div>", 10)}</div></div>')
    return page(b + dock("start", "marktfuehrer"))


def start_p1():
    marks = [(150, 88, "Blattrand gelappt"), (200, 150, "Blattstiel lang"), (60, 170, "7 Lappen")]
    pfeile = "".join(f'<div class="n" style="position:absolute;left:{x}px;top:{y}px;font-size:11px;border-top:1px solid var(--ac);padding-top:2px;color:var(--ac);white-space:nowrap">{t}</div>' for x, y, t in marks)
    bogen = (f'<div style="margin:8px 16px 0">{btn("Pflanze bestimmen · 1–4 Fotos", "cam")}</div>'
             f'<div style="position:relative;margin:8px 16px 0;height:250px;background:var(--card);border:1px solid var(--line)">'
             f'<div style="position:absolute;left:40px;top:26px">{leaf("ahorn", 150, 180, sw=1.3)}</div>{tape(96, 196, -10)}{pfeile}'
             f'<div style="position:absolute;right:10px;bottom:10px;width:178px;border:1px solid var(--fg);background:var(--bg);padding:7px 8px">'
             f'<div class="n" style="font-size:11px;color:var(--ac)">BELEG Nr. 0042 · 14.12.</div>'
             f'<div class="h b" style="font-size:19px;line-height:1.1">Spitz-Ahorn</div><div class="h it m" style="font-size:13px">Acer platanoides</div>'
             f'<div style="margin-top:5px">{sicher(3)}</div></div>'
             f'<div style="position:absolute;left:10px;top:8px">{stamp("erkannt an 3 Merkmalen", -3, 10)}</div></div>')
    gift = (f'<div style="display:flex;margin:10px 16px 0;border:1px solid var(--line)">' + "".join(
        f'<div style="flex:1;padding:6px 8px;{"border-left:1px solid var(--line);" if i else ""}"><div class="n m" style="font-size:11px">{k}</div><div class="b" style="font-size:13px">{v}</div></div>'
        for i, (k, v) in enumerate([("KINDER", "ungiftig"), ("KATZE", "ungiftig"), ("HUND", "ungiftig")])) + '</div>')
    b = (f'<div style="padding:2px 16px 0;display:flex;justify-content:space-between;align-items:baseline"><div class="h b" style="font-size:30px">Blattkunde</div>'
         f'<div class="n m" style="font-size:11px">42 Belege · 6 im Garten</div></div>{bogen}{gift}'
         f'<div style="margin:14px 16px 0"><div class="n" style="font-size:11px;letter-spacing:.08em">GIESSEN DIESE WOCHE</div>{giesstreifen([("Monstera", [2, 6]), ("Basilikum", [0, 2, 4]), ("Zitronenbaum", [5])])}</div>'
         f'<div style="margin:12px 16px 0;border:1px dashed var(--fg);padding:8px;display:flex;justify-content:space-between;align-items:center"><div style="font-size:13px"><b>Doktor · Fall 07</b> Fensterblatt · Nachkontrolle 28.12.</div>{stamp("offen", -3, 10)}</div>')
    return page(b + dock("start"))


def start_v2():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:30px">Was wächst da?</div>'
         f'<div style="margin-top:14px;height:240px;border:2px solid var(--fg);display:flex;align-items:center;justify-content:center;position:relative">'
         f'<div class="m" style="text-align:center">{ic("cam",40)}<div>Blatt oder Blüte ins Feld</div></div></div>'
         f'<div style="margin-top:12px">{btn("Foto machen", "cam")}</div>'
         f'<div class="n" style="margin-top:20px;font-size:11px">ZULETZT</div>' + "".join(
             f'<div class="hl" style="display:flex;gap:12px;padding:10px 0;align-items:center">{leaf(k, 36, 36)}<div><div class="b">{n}</div><div class="m it" style="font-size:12px">{l}</div></div></div>'
             for k, n, l in [("eiche", "Stiel-Eiche", "Quercus robur"), ("bluete", "Wald-Storchschnabel", "Geranium sylvaticum")]) + '</div>')
    return page(b + dock("start"))


def start_v3():
    b = (f'<div style="padding:6px 20px"><div class="n m" style="font-size:11px">MITTWOCH, 14. DEZEMBER</div><div class="h b" style="font-size:28px">Heute im Garten</div>'
         f'<div style="margin-top:10px">{giesstreifen([("Monstera", [2, 6]), ("Basilikum", [0, 2, 4]), ("Zitronenbaum", [5]), ("Orchidee", [2])])}</div>'
         f'<div style="margin-top:16px;display:flex;gap:8px"><div style="flex:2">{btn("Bestimmen", "lupe")}</div><div style="flex:1">{btn("Doktor", None, inv=True)}</div></div>'
         f'<div class="n" style="margin-top:18px;font-size:11px">LETZTER BELEG</div><div class="hl" style="display:flex;gap:12px;padding:10px 0">{leaf("monstera", 54, 54)}<div><div class="h b" style="font-size:18px">Fensterblatt</div><div class="m it">Monstera deliciosa</div></div></div></div>')
    return page(b + dock("start"))


def start_v4():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:28px">Blattkunde</div>'
         f'<div style="display:grid;grid-template-columns:1fr 1fr;gap:0;margin-top:14px;border:1px solid var(--fg)">'
         f'<div style="padding:16px;border-right:1px solid var(--fg);height:150px">{ic("lupe",30)}<div class="h b" style="font-size:20px;margin-top:30px">Bestimmen</div></div>'
         f'<div style="padding:16px;height:150px">{ic("doktor",30)}<div class="h b" style="font-size:20px;margin-top:30px">Pflanze krank?</div></div></div>'
         f'<div class="n" style="margin-top:18px;font-size:11px">JETZT BLÜHT IN DEUTSCHLAND</div>' + "".join(
             f'<div class="hl" style="display:flex;justify-content:space-between;padding:10px 0"><span>{n}</span><span class="n m" style="font-size:12px">{z}</span></div>'
             for n, z in [("Christrose", "Dez–Mär"), ("Winterjasmin", "Dez–Mär"), ("Zaubernuss", "Jan–Mär")]) + '</div>')
    return page(b + dock("start"))


# ---------------------------------------------------------------- 2 Kamera / Aufnahme
def cam_mf():
    b = (f'<div style="position:absolute;inset:0;background:#2b2f2a"></div>'
         f'<div style="position:absolute;left:55px;top:200px;width:280px;height:280px;border:3px solid #fff;border-radius:24px"></div>'
         f'<div style="position:absolute;left:105px;top:250px;opacity:.7">{leaf("monstera", 180, 180, "#fff")}</div>'
         f'<div style="position:absolute;top:60px;left:0;right:0;text-align:center;color:#fff;font:600 14px var(--font)">Tipps für gute Fotos</div>'
         f'<div style="position:absolute;bottom:150px;left:0;right:0;display:flex;justify-content:center;gap:22px;color:#fff;font:600 13px var(--font)"><span style="opacity:.6">Diagnose</span><span style="border-bottom:2px solid #fff">Bestimmen</span><span style="opacity:.6">Pilze</span></div>'
         f'<div style="position:absolute;bottom:50px;left:0;right:0;display:flex;justify-content:space-around;align-items:center;color:#fff">{ic("bild",28)}'
         f'<div style="width:76px;height:76px;border-radius:50%;border:5px solid #fff;background:var(--ac)"></div>{ic("blitz",28)}</div>')
    return page(b)


def cam_p1():
    felder = [("BLATT", True, "eiche"), ("BLÜTE", False, None), ("GANZE PFLANZE", True, "farn"), ("RINDE / FRUCHT", False, None)]
    cells = "".join(
        f'<div style="border:1px {"solid" if ok else "dashed"} var(--fg);height:84px;padding:5px;position:relative;background:{"var(--card)" if ok else "transparent"}">'
        f'<div class="n" style="font-size:11px">{t}</div>'
        + (f'<div style="position:absolute;right:6px;bottom:4px">{leaf(k, 46, 46)}</div><div class="n ac" style="font-size:11px;position:absolute;left:5px;bottom:5px">✓ da</div>' if ok else
           '<div class="n m" style="font-size:11px;position:absolute;left:5px;bottom:5px">+ frei</div>') + '</div>' for t, ok, k in felder)
    b = (f'<div style="margin:4px 16px 0;height:330px;background:#232624;position:relative">'
         + "".join(f'<div style="position:absolute;{p};width:26px;height:26px;border-color:var(--ac);border-style:solid;border-width:{w}"></div>'
                   for p, w in [("left:14px;top:14px", "3px 0 0 3px"), ("right:14px;top:14px", "3px 3px 0 0"), ("left:14px;bottom:14px", "0 0 3px 3px"), ("right:14px;bottom:14px", "0 3px 3px 0")])
         + f'<div style="position:absolute;left:110px;top:70px;opacity:.8">{leaf("bluete", 170, 190, "#ffffff")}</div>'
         f'<div class="n" style="position:absolute;left:0;right:0;bottom:22px;text-align:center;color:#fff;font-size:12px">Jetzt: die BLÜTE von vorn, formatfüllend</div></div>'
         f'<div style="margin:10px 16px 0;display:grid;grid-template-columns:1fr 1fr 1fr 1fr;gap:6px">{cells}</div>'
         f'<div class="m" style="margin:8px 16px 0;font-size:12px">Je mehr Teile, desto sicherer. Ein Foto reicht zum Start.</div>'
         f'<div style="position:absolute;left:16px;right:16px;bottom:98px;display:flex;gap:8px"><div style="flex:1">{btn("Auslösen · 3 von 4", "cam")}</div>'
         f'<div style="width:96px">{btn("Auswerten", None, inv=True)}</div></div>')
    return page(b + dock("", "eigen"))


def cam_v2():
    b = (f'<div style="padding:8px 20px"><div class="n m" style="font-size:11px">SCHRITT 1 VON 3</div><div class="h b" style="font-size:26px">Ein Blatt, flach vor hellen Grund</div>'
         f'<div style="margin-top:14px;height:420px;background:#232624;display:flex;align-items:center;justify-content:center">{leaf("eiche", 180, 220, "#fff")}</div>'
         f'<div style="margin-top:14px">{btn("Auslösen", "cam")}</div><div class="m" style="text-align:center;margin-top:10px">Überspringen</div></div>')
    return page(b)


def cam_v3():
    b = (f'<div style="position:absolute;inset:0;background:#232624"></div><div style="position:absolute;left:100px;top:160px">{leaf("salbei", 190, 260, "#fff")}</div>'
         f'<div style="position:absolute;left:0;right:0;bottom:0;height:250px;background:var(--bg);padding:16px">'
         f'<div class="n" style="font-size:11px">WAS FOTOGRAFIERE ICH?</div><div style="display:flex;gap:6px;margin-top:8px">'
         + "".join(f'<div style="padding:8px 10px;border:1px solid var(--fg);{"background:var(--fg);color:var(--bg);" if i == 0 else ""}font-size:13px">{t}</div>' for i, t in enumerate(["Blatt", "Blüte", "Ganz", "Rinde"]))
         + f'</div><div style="margin-top:16px">{btn("Auslösen", "cam")}</div></div>')
    return page(b)


def cam_v4():
    b = (f'<div style="padding:8px 20px"><div class="h b" style="font-size:26px">Fotos wählen</div><div class="m">Aus der Mediathek, bis zu 4</div>'
         f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:4px;margin-top:14px">' + "".join(
             f'<div style="height:110px;background:var(--card);border:1px solid var(--line);display:flex;align-items:center;justify-content:center">{leaf(k, 60, 60)}</div>'
             for k in ["ahorn", "eiche", "farn", "bluete", "monstera", "salbei", "ahorn", "farn", "eiche"]) + f'</div><div style="margin-top:14px">{btn("2 Fotos auswerten")}</div></div>')
    return page(b)


# ---------------------------------------------------------------- 3 Ergebnis
def erg_mf():
    care = "".join(rund_card(f'<div style="color:var(--ac)">{ic(i)}</div><div class="b" style="font-size:13px">{t}</div><div class="m" style="font-size:11px">{s}</div>', 10)
                   for i, t, s in [("tropfen", "Gießen", "Alle 1–2 Wochen"), ("sonne", "Licht", "Halbschatten"), ("thermo", "Temperatur", "18–30 °C"), ("erde", "Erde", "Locker")])
    b = (f'<div style="height:250px;background:var(--line);opacity:.6;margin-top:-44px"></div>'
         f'<div style="margin-top:-24px;background:var(--bg);border-radius:20px 20px 0 0;padding:18px 20px;position:relative">'
         f'<div class="h b" style="font-size:26px">Monstera</div><div class="m">Fensterblatt · <span class="it">Monstera deliciosa</span></div>'
         f'<div style="display:flex;gap:6px;margin-top:8px"><span style="padding:3px 10px;border-radius:12px;background:#F6D5D5;color:#A01818;font-size:12px">Giftig für Haustiere</span><span style="padding:3px 10px;border-radius:12px;background:var(--card);font-size:12px">Zimmerpflanze</span></div>'
         f'<div class="b" style="margin-top:14px;font-size:17px">Pflegeanleitung</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:10px;margin-top:8px">{care}</div>'
         f'<div style="margin-top:14px;height:50px;border-radius:25px;background:var(--ac);color:var(--on-ac);display:flex;align-items:center;justify-content:center;font-weight:700">Zu Mein Garten hinzufügen</div></div>')
    return page(b)


def erg_p1():
    mk = [(186, 40, "Löcher im Blatt"), (186, 96, "Schlitze bis zum Rand"), (186, 152, "Luftwurzeln")]
    pf = "".join(f'<div class="n b" style="position:absolute;left:{x}px;top:{y}px;font-size:12px;border-top:2px solid var(--ac2);padding-top:3px;color:#F2E6C4;white-space:nowrap;width:160px">{i + 1} {t}</div>' for i, (x, y, t) in enumerate(mk))
    b = (f'<div style="margin:4px 16px 0;background:var(--fg);color:var(--bg);padding:8px 10px;display:flex;gap:8px;align-items:center">{ic("gift",20)}<div><div class="b" style="font-size:15px">Giftig für Katze und Hund</div><div style="font-size:12px">Kinder: Saft reizt den Mund · im Zweifel Giftnotruf</div></div></div>'
         f'<div style="position:relative;margin:6px 16px 0;height:206px;background:#2D332F;border:1px solid var(--line)">'
         f'<div style="position:absolute;left:26px;top:8px">{leaf("monstera", 150, 190, "#D9DED8", 2.2)}</div><div class="n" style="position:absolute;left:6px;bottom:4px;color:#D9DED8;font-size:11px">IHR FOTO 1/3</div>{pf}</div>'
         f'<div style="margin:10px 16px 0;display:flex;justify-content:space-between;align-items:flex-end"><div><div class="n ac" style="font-size:11px">BELEG Nr. 0043 · 14.12.2026</div>'
         f'<div class="h b" style="font-size:30px;line-height:1.05">Fensterblatt</div><div class="h it m" style="font-size:15px">Monstera deliciosa</div></div><div>{sicher(3)}</div></div>'
         f'<div style="margin:10px 16px 0;border:1px solid var(--fg)">'
         f'<div style="display:flex">' + "".join(f'<div style="flex:1;padding:6px 8px;{"border-left:1px solid var(--fg);" if i else ""}{"background:var(--fg);color:var(--bg);" if bad else ""}"><div class="n" style="font-size:11px">{k}</div><div class="b" style="font-size:13px">{v}</div></div>'
                                                for i, (k, v, bad) in enumerate([])) + '</div>'
         f'<div style="padding:7px 8px;border-top:1px solid var(--fg)"><div class="n" style="font-size:11px">NICHT VERWECHSELN MIT</div><div style="font-size:13px"><b>Philodendron</b> – Blätter ohne Löcher, Rand glatt</div></div></div>'
         f'<div style="margin:10px 16px 0;display:flex;gap:14px;font-size:13px">' + "".join(f'<div style="display:flex;gap:4px;align-items:center">{ic(i, 16)}{t}</div>' for i, t in [("tropfen", "alle 7–10 T."), ("sonne", "hell, keine Mittagssonne"), ("thermo", "ab 15 °C")]) + '</div>'
         f'<div style="position:absolute;left:16px;right:16px;bottom:30px;display:flex;gap:8px"><div style="flex:2">{btn("In meinen Garten", "plus")}</div><div style="flex:1">{btn("Ins Herbar", None, inv=True)}</div></div>')
    return page(b)


def erg_v2():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:28px">Fensterblatt</div><div class="m it">Monstera deliciosa</div>'
         f'<div style="display:flex;margin-top:12px;border-bottom:2px solid var(--fg)">' + "".join(f'<div style="padding:8px 12px;{"background:var(--fg);color:var(--bg);" if i == 0 else ""}font-size:13px">{t}</div>' for i, t in enumerate(["Merkmale", "Gift", "Pflege", "Ähnliche"]))
         + f'</div><div style="margin-top:12px;display:flex;gap:12px">{leaf("monstera", 120, 140)}<div>' + "".join(f'<div class="hl" style="padding:6px 0;font-size:14px">{t}</div>' for t in ["Löcher in der Blattfläche", "Schlitze bis zum Rand", "Luftwurzeln am Stamm"]) + '</div></div></div>')
    return page(b)


def erg_v3():
    b = (f'<div style="padding:6px 20px"><div style="background:var(--fg);color:var(--bg);padding:16px"><div class="n" style="font-size:11px">ACHTUNG FÜR HAUSTIERE</div><div class="h b" style="font-size:24px">Giftig für Katze und Hund</div><div style="font-size:13px">Pflanzensaft reizt Mund und Magen.</div></div>'
         f'<div class="h b" style="font-size:26px;margin-top:14px">Fensterblatt</div><div class="m it">Monstera deliciosa · sicher</div>'
         f'<div style="margin-top:10px">{leaf("monstera", 140, 150)}</div></div>')
    return page(b)


def erg_v4():
    rows = [("Fensterblatt", "sicher", 3), ("Philodendron", "möglich", 1), ("Baumfreund", "möglich", 1)]
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:26px">Drei Kandidaten</div>' + "".join(
        f'<div class="hl" style="display:flex;gap:12px;padding:12px 0;align-items:center">{leaf("monstera", 50, 50)}<div style="flex:1"><div class="b">{n}</div></div><div>{sicher(s)}</div></div>'
        for n, t, s in rows) + '</div>')
    return page(b)


# ---------------------------------------------------------------- 4 Doktor / Diagnose
def dok_mf():
    sol = "".join(f'<div style="display:flex;gap:10px;padding:8px 0"><div style="width:24px;height:24px;border-radius:50%;background:var(--ac);color:var(--on-ac);font-size:12px;display:flex;align-items:center;justify-content:center">{i + 1}</div><div style="font-size:14px">{t}</div></div>' for i, t in enumerate(["Befallene Blätter entfernen", "Weniger gießen", "Fungizid sprühen"]))
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:24px">Diagnose-Ergebnis</div>'
         f'<div style="margin-top:12px;height:170px;border-radius:16px;background:var(--line);opacity:.6"></div>'
         f'<div style="margin-top:12px">{rund_card("<div class=b style=font-size:18px>Blattfleckenkrankheit</div><div class=m style=font-size:13px>Pilzbefall</div><div style=margin-top:8px;height:8px;border-radius:4px;background:var(--line)><div style=width:70%;height:8px;border-radius:4px;background:var(--ac)></div></div>")}</div>'
         f'<div class="b" style="margin-top:14px">Lösungen</div>{sol}'
         f'<div style="margin-top:10px;height:50px;border-radius:25px;background:var(--ac);color:var(--on-ac);display:flex;align-items:center;justify-content:center;font-weight:700">Experten fragen</div></div>')
    return page(b + dock("doktor", "marktfuehrer"))


def dok_p1():
    ursachen = [("Zu nass – Wurzelfäule beginnt", 3, "Erde riecht muffig, Blätter gelb von unten"),
                ("Blattflecken-Pilz", 2, "braune Flecken mit gelbem Hof"),
                ("Sonnenbrand", 1, "nur auf der Fensterseite, Flecken trocken")]
    rows = "".join(
        f'<div class="hl" style="padding:9px 0"><div style="display:flex;justify-content:space-between;align-items:center"><div class="b" style="font-size:15px">{chr(65 + i)} · {t}</div>'
        f'<div style="display:flex;gap:2px">' + "".join(f'<div style="width:12px;height:8px;{"background:var(--fg)" if j < s else "border:1px solid var(--fg)"}"></div>' for j in range(3)) + '</div></div>'
        f'<div class="m" style="font-size:12px">Prüfen: {u}</div></div>' for i, (t, s, u) in enumerate(ursachen))
    b = (f'<div style="padding:4px 16px"><div class="n ac" style="font-size:11px">FALL 07 · FENSTERBLATT · 14.12.</div><div class="h b" style="font-size:26px">Gelbe Blätter, braune Ränder</div>'
         f'<div style="display:flex;gap:10px;margin-top:10px"><div style="width:120px;height:120px;background:var(--card);border:1px solid var(--line);display:flex;align-items:center;justify-content:center">{leaf("monstera", 90, 90)}</div>'
         f'<div style="flex:1;border-left:3px solid var(--ac);padding-left:10px"><div class="n" style="font-size:11px">DAS EINE, DAS JETZT HILFT</div><div class="b" style="font-size:16px;line-height:1.2">2 Wochen nicht gießen, Topf ohne Wasser im Übertopf.</div>'
         f'<div class="m" style="font-size:12px;margin-top:4px">Fingerprobe: erst gießen, wenn die oberen 3 cm trocken sind.</div></div></div>'
         f'<div class="n" style="font-size:11px;margin-top:14px">MÖGLICHE URSACHEN · WAHRSCHEINLICHSTE ZUERST</div>{rows}'
         f'<div style="margin-top:10px;border:1px dashed var(--fg);padding:8px;display:flex;justify-content:space-between;align-items:center"><div style="font-size:13px"><b>Nachkontrolle</b> · Foto am 28.12.</div>{stamp("geplant", -3, 10)}</div></div>')
    return page(b + dock("doktor"))


def dok_v2():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:26px">Was fehlt der Pflanze?</div>' + "".join(
        f'<div class="hl" style="display:flex;justify-content:space-between;padding:14px 0;font-size:16px"><span>{t}</span><span>›</span></div>'
        for t in ["Gelbe Blätter", "Braune Spitzen", "Flecken", "Schädlinge", "Hängt schlapp", "Weißer Belag"]) + f'<div style="margin-top:14px">{btn("Foto statt Liste", "cam")}</div></div>')
    return page(b + dock("doktor"))


def dok_v3():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:26px">Fall 07</div><div class="m">Verlauf mit Fotos</div>' + "".join(
        f'<div style="display:flex;gap:12px;margin-top:12px"><div class="n" style="width:56px;font-size:11px">{d}</div><div style="flex:1;border-left:2px solid var(--fg);padding-left:10px"><div class="b">{t}</div><div class="m" style="font-size:12px">{s}</div></div></div>'
        for d, t, s in [("14.12.", "Gelbe Blätter", "wahrscheinlich zu nass"), ("21.12.", "weniger gegossen", "2 neue gelbe Blätter"), ("28.12.", "Nachkontrolle", "Foto fällig")]) + '</div>')
    return page(b + dock("doktor"))


def dok_v4():
    b = (f'<div style="padding:6px 20px"><div class="h b" style="font-size:26px">Ja oder nein?</div><div class="m">Drei Fragen statt Rätselraten</div>' + "".join(
        f'<div style="margin-top:12px;border:1px solid var(--fg);padding:12px"><div class="b">{q}</div><div style="display:flex;gap:8px;margin-top:8px"><div style="flex:1;padding:8px;border:1px solid var(--fg);text-align:center">Ja</div><div style="flex:1;padding:8px;border:1px solid var(--fg);text-align:center">Nein</div></div></div>'
        for q in ["Ist die Erde noch feucht?", "Steht sie in praller Sonne?", "Kleben die Blätter?"]) + '</div>')
    return page(b + dock("doktor"))


# ---------------------------------------------------------------- 5 Garten / Sammlung
def gar_mf():
    cards = "".join(rund_card(f'<div style="height:110px;border-radius:12px;background:var(--line);opacity:.5"></div><div class="b" style="margin-top:6px;font-size:13px">{n}</div>'
                              f'<div style="margin-top:4px;padding:2px 8px;border-radius:10px;background:var(--ac);color:var(--on-ac);font-size:11px;display:inline-block">{t}</div>', 8)
                    for n, t in [("Monstera", "Heute gießen"), ("Basilikum", "Heute gießen"), ("Zitronenbaum", "in 3 Tagen"), ("Orchidee", "in 5 Tagen")])
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Mein Garten</div>'
         f'<div style="display:flex;gap:8px;margin-top:10px">' + "".join(f'<div style="padding:6px 14px;border-radius:16px;{"background:var(--ac);color:var(--on-ac)" if i == 0 else "background:var(--card)"};font-size:13px">{t}</div>' for i, t in enumerate(["Pflanzen", "Erinnerungen", "Sammlung"]))
         + f'</div><div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:12px">{cards}</div></div>')
    return page(b + dock("garten", "marktfuehrer"))


def gar_p1():
    reiter = [("Garten", 6, True), ("Herbar", 42, False), ("Doktor", 1, False)]
    tabs = "".join(f'<div style="padding:7px 12px;border:1px solid var(--fg);border-bottom:{"none" if on else "1px solid var(--fg)"};{"background:var(--card);" if on else ""}font-size:13px;margin-right:-1px"><b>{t}</b> <span class="n m">{n}</span></div>' for t, n, on in reiter)
    zeilen = [("Fensterblatt", "Monstera deliciosa", "monstera", "heute", True), ("Basilikum", "Ocimum basilicum", "salbei", "heute", True),
              ("Zitronenbaum", "Citrus limon", "eiche", "Sa", False), ("Frauenhaarfarn", "Adiantum", "farn", "Fr", False), ("Weihnachtsstern", "Euphorbia pulcherrima", "bluete", "Mo", False)]
    rows = "".join(
        f'<div style="display:flex;gap:10px;align-items:center;padding:8px 0;border-top:1px solid var(--line)"><div style="width:46px;height:46px;background:var(--card);border:1px solid var(--line);display:flex;align-items:center;justify-content:center">{leaf(k, 36, 36)}</div>'
        f'<div style="flex:1"><div class="b" style="font-size:15px">{n}</div><div class="m it" style="font-size:12px">{l}</div></div>'
        f'<div style="text-align:right"><div class="n" style="font-size:11px">GIESSEN</div><div class="b {"ac" if hot else ""}" style="font-size:14px">{w}</div></div></div>' for n, l, k, w, hot in zeilen)
    b = (f'<div style="padding:4px 16px"><div style="display:flex;justify-content:space-between;align-items:baseline"><div class="h b" style="font-size:28px">Garten</div><div class="n m" style="font-size:11px">Fensterbank · Balkon</div></div>'
         f'<div style="display:flex;margin-top:8px">{tabs}<div style="flex:1;border-bottom:1px solid var(--fg)"></div></div>'
         f'<div style="margin-top:10px">{giesstreifen([("Fensterblatt", [2, 6]), ("Basilikum", [0, 2, 4])])}</div>'
         f'<div style="margin-top:8px">{rows}</div></div>')
    return page(b + dock("garten"))


def gar_v2():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Herbar</div><div class="m">42 Belege · seit März</div>'
         f'<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:6px;margin-top:12px">' + "".join(
             f'<div style="height:130px;background:var(--card);border:1px solid var(--line);position:relative;padding:4px">{leaf(k, 80, 80)}<div class="n" style="position:absolute;left:4px;bottom:4px;font-size:11px">Nr. {40 - i:04d}</div></div>'
             for i, k in enumerate(["ahorn", "eiche", "farn", "bluete", "salbei", "monstera", "eiche", "farn", "ahorn"])) + '</div></div>')
    return page(b + dock("garten"))


def gar_v3():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Nach Monat</div>' + "".join(
        f'<div class="n" style="margin-top:12px;font-size:11px">{m}</div>' + "".join(f'<div class="hl" style="padding:8px 0">{n}</div>' for n in ns)
        for m, ns in [("DEZEMBER", ["Christrose", "Fensterblatt"]), ("NOVEMBER", ["Stechpalme", "Efeu", "Mistel"])]) + '</div>')
    return page(b + dock("garten"))


def gar_v4():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Garten-Plan</div>'
         f'<div style="margin-top:10px;border:1px solid var(--fg);height:300px;display:grid;grid-template-columns:1fr 1fr;grid-template-rows:1fr 1fr">' + "".join(
             f'<div style="border:1px solid var(--line);padding:8px"><div class="n" style="font-size:11px">{r}</div><div class="b">{n}</div></div>' for r, n in [("FENSTER SÜD", "3 Pflanzen"), ("BALKON", "2 Pflanzen"), ("BAD", "1 Pflanze"), ("BEET", "leer")]) + '</div></div>')
    return page(b + dock("garten"))


# ---------------------------------------------------------------- 6 Profil
def pro_mf():
    rows = "".join(f'<div style="display:flex;gap:12px;align-items:center;padding:12px 0;border-bottom:1px solid var(--line)"><div style="width:30px;height:30px;border-radius:8px;background:var(--ac);opacity:.8"></div><div style="flex:1">{t}</div><div class="m">›</div></div>' for t in ["Meine Bestimmungen", "Erinnerungen", "Sprache", "Hilfe", "Datenschutz"])
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Ich</div>'
         f'<div style="margin-top:12px;border-radius:16px;background:var(--ac);color:var(--on-ac);padding:18px"><div class="b" style="font-size:18px">Premium holen</div><div style="font-size:13px;opacity:.9">Unbegrenzt bestimmen, Experten fragen</div></div>'
         f'<div style="margin-top:12px">{rund_card(rows, 12)}</div></div>')
    return page(b + dock("profil", "marktfuehrer"))


def pro_p1():
    langs = ["Wie iPhone", "DE", "EN", "FR", "ES", "IT", "PT", "NL", "PL"]
    lt = "".join(f'<div style="padding:6px 7px;border:1px solid var(--fg);margin:-1px 0 0 -1px;font-size:12px;{"background:var(--fg);color:var(--bg);" if i == 1 else ""}">{t}</div>' for i, t in enumerate(langs))
    gratis = "".join(f'<div style="width:42px;height:42px;border:2px {"solid" if i < 2 else "dashed"} var(--ac);display:flex;align-items:center;justify-content:center;color:var(--ac)" class="n b">{"✓" if i < 2 else ""}</div>' for i in range(3))
    zeilen = [("Abo", "frei · 3 Bestimmungen je Tag"), ("Erinnerungen", "Gießen 8:00"), ("Fotos", "bleiben auf dem iPhone"), ("Kündigen", "Einstellungen › Apple-ID › Abos"), ("Hilfe", "hilfe@blattkunde.app")]
    b = (f'<div style="padding:4px 16px"><div class="h b" style="font-size:28px">Profil</div>'
         f'<div style="margin-top:10px;border:1px solid var(--fg);padding:10px"><div class="n" style="font-size:11px">HEUTE GRATIS</div><div style="display:flex;gap:6px;margin-top:6px;align-items:center">{gratis}<div style="margin-left:8px;font-size:13px">2 von 3 genutzt</div></div>'
         f'<div style="margin-top:8px;font-size:13px">Unbegrenzt: <b>3,99 € im Monat</b> oder <b>24,99 € im Jahr</b>, kein Wochen-Abo.</div></div>'
         f'<div style="display:flex;padding:12px 0;margin-top:10px;border-top:1px solid var(--line)"><div class="n m" style="width:110px;font-size:11px">SPRACHE</div><div style="flex:1;font-size:15px"><b>Deutsch</b> <span class="m">· 9 zur Wahl</span></div><div>›</div></div>'
         + "".join(f'<div style="display:flex;padding:9px 0;border-top:1px solid var(--line)"><div class="n m" style="width:110px;font-size:11px">{k.upper()}</div><div style="font-size:14px">{v}</div></div>' for k, v in zeilen)
         + f'<div class="m" style="font-size:11px;margin-top:8px">Bestimmung ist eine Einschätzung. Bei Pilzen und Verdacht auf Vergiftung: Giftnotruf.</div></div>')
    return page(b + dock("profil"))


def pro_v2():
    b = f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Profil</div>' + "".join(
        f'<div class="hl" style="display:flex;justify-content:space-between;padding:14px 0"><span>{k}</span><span class="m">{v}</span></div>' for k, v in [("Abo", "frei"), ("Sprache", "Deutsch"), ("Erinnerungen", "8:00"), ("Hilfe", "›")]) + '</div>'
    return page(b + dock("profil"))


def pro_v3():
    b = f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Sprache</div>' + "".join(
        f'<div class="hl" style="display:flex;justify-content:space-between;padding:12px 0"><span>{k}</span><span class="ac">{"✓" if i == 1 else ""}</span></div>' for i, k in enumerate(["Wie das iPhone", "Deutsch", "English", "Français", "Español", "Italiano", "Português", "Nederlands", "Polski"])) + '</div>'
    return page(b + dock("profil"))


def pro_v4():
    b = (f'<div style="padding:4px 20px"><div class="h b" style="font-size:28px">Profil</div><div style="display:grid;grid-template-columns:1fr 1fr;margin-top:12px;border:1px solid var(--fg)">' + "".join(
        f'<div style="padding:16px;border:1px solid var(--line);height:110px"><div class="n" style="font-size:11px">{k}</div><div class="b" style="font-size:18px;margin-top:20px">{v}</div></div>' for k, v in [("ABO", "frei"), ("SPRACHE", "DE"), ("BELEGE", "42"), ("HILFE", "›")]) + '</div></div>')
    return page(b + dock("profil"))


MF = "So macht es der Marktführer (PictureThis)"
BILDSCHIRME = [
    ("start", "Start", [
        (start_mf, MF, "Suchfeld oben, zwei große runde Karten „Bestimmen“ und „Diagnose“ mit Symbol im Kreis, Pflege-Artikel als Karussell, „Heute fällig“ als runde Karte, runder grüner Kamera-Knopf in der Mitte der Leiste.", "marktfuehrer"),
        (start_p1, "Herbarbogen (Empfehlung)", "Hauptelement ist der letzte Beleg als Herbarbogen: gezeichnete Pflanze mit Klebestreifen, Merkmal-Pfeilen („erkannt an“), Etikett mit Belegnummer und Sicherheits-Skala; darunter Gift-Zeile Kinder/Katze/Hund und der Gießstreifen der Woche. Unterschied: Beleg statt Werbe-Kacheln, Merkmale statt Artikel, Wochenstreifen statt Karte, eckiger Etikett-Knopf „Bestimmen“ in der Leiste.", "empfehlung"),
        (start_v2, "Sucher zuerst", "Großes Aufnahmefeld oben mit Knopf, letzte Funde als Liste darunter.", ""),
        (start_v3, "Gießplan zuerst", "Startet mit dem Gießstreifen der Woche, Bestimmen und Doktor als zwei Knöpfe darunter.", ""),
        (start_v4, "Zwei Felder + Blühkalender", "Zwei gleich große Felder Bestimmen/Krank, darunter „Jetzt blüht“.", ""),
    ]),
    ("kamera", "Aufnahme", [
        (cam_mf, MF, "Vollbild-Kamera mit rundem Rahmen, Modus-Leiste Diagnose/Bestimmen/Pilze, runder Auslöser, Galerie links, Blitz rechts.", "marktfuehrer"),
        (cam_p1, "Aufnahmebogen (Empfehlung)", "Sucher mit Ecken und genauer Ansage („Jetzt: die Blüte von vorn“), darunter vier Felder Blatt/Blüte/Ganz/Rinde, die sich füllen (✓ da / + frei); breiter Auslöser mit Zähler und eigener Knopf „Auswerten“. Unterschied: mehrere Teile statt ein Foto, Formular statt Modus-Leiste, kein runder Auslöser.", "empfehlung"),
        (cam_v2, "Schritt für Schritt", "Ein Teil je Bildschirm mit Anleitung, überspringbar.", ""),
        (cam_v3, "Teil wählen", "Vollbild, unten Auswahl Blatt/Blüte/Ganz/Rinde und Auslöser.", ""),
        (cam_v4, "Mediathek", "Bis zu 4 vorhandene Fotos wählen.", ""),
    ]),
    ("ergebnis", "Ergebnis", [
        (erg_mf, MF, "Großes Foto oben, Name, farbige Etikett-Pillen, Pflegeanleitung als 2×2-Kacheln mit Symbol, runder grüner Knopf „Zu Mein Garten“.", "marktfuehrer"),
        (erg_p1, "Beleg mit Beweis (Empfehlung)", "Gezeichnete Pflanze mit nummerierten Merkmal-Pfeilen, Name groß mit Belegnummer und Sicherheits-Skala, Gift-Zeile Kinder/Katze/Hund (giftig schwarz hinterlegt), „Nicht verwechseln mit“ samt Unterschied, Pflege in einer Zeile; zwei Knöpfe Garten/Herbar. Unterschied: Beweis und Verwechslung statt Foto und Kacheln.", "empfehlung"),
        (erg_v2, "Reiter", "Merkmale, Gift, Pflege, Ähnliche als Reiter.", ""),
        (erg_v3, "Warnung zuerst", "Giftwarnung groß oben, Name darunter.", ""),
        (erg_v4, "Drei Kandidaten", "Liste der möglichen Arten mit Sicherheit.", ""),
    ]),
    ("doktor", "Pflanzen-Doktor", [
        (dok_mf, MF, "Foto oben, Krankheit als runde Karte mit Balken, nummerierte Lösungen in Kreisen, runder Knopf „Experten fragen“.", "marktfuehrer"),
        (dok_p1, "Fallblatt (Empfehlung)", "Fallnummer, Beschwerde als Titel, daneben „Das eine, das jetzt hilft“ mit Prüfprobe; darunter drei mögliche Ursachen A–C mit Kästchen-Sicherheit und je einem Prüfhinweis; Nachkontrolle mit Datum als Stempel. Unterschied: mehrere Ursachen statt ein Etikett, ein Schritt statt Liste, Nachkontrolle eingebaut.", "empfehlung"),
        (dok_v2, "Beschwerde-Liste", "Erst Beschwerde wählen, Foto optional.", ""),
        (dok_v3, "Fallverlauf", "Zeitleiste eines Falls mit Fotos.", ""),
        (dok_v4, "Ja/Nein-Fragen", "Drei Prüffragen statt Rätselraten.", ""),
    ]),
    ("garten", "Garten und Herbar", [
        (gar_mf, MF, "Filter-Pillen, 2-spaltiges Raster runder Foto-Karten mit grünem „Heute gießen“-Etikett.", "marktfuehrer"),
        (gar_p1, "Register mit Gießstreifen (Empfehlung)", "Reiter Garten/Herbar/Doktor mit Anzahl, oben der Gießstreifen der Woche, darunter Zeilen mit gezeichnetem Blatt, Name + botanisch und „Gießen heute/Sa“ rechts. Unterschied: Liste statt Foto-Raster, Wochenstreifen statt Etiketten, Herbar und Fälle im selben Register.", "empfehlung"),
        (gar_v2, "Herbar-Raster", "Belege als Bogen-Raster mit Nummer.", ""),
        (gar_v3, "Nach Monat", "Funde nach Monat gruppiert.", ""),
        (gar_v4, "Orte", "Pflanzen nach Standort (Fenster, Balkon, Beet).", ""),
    ]),
    ("profil", "Profil", [
        (pro_mf, MF, "Großes farbiges Premium-Banner, runde Liste mit farbigen Symbol-Quadraten.", "marktfuehrer"),
        (pro_p1, "Stammblatt (Empfehlung)", "Gratis-Bestimmungen des Tages als drei Stempelfelder, Preis klar darunter (kein Wochen-Abo), Sprache als 9 Kürzel-Felder direkt wählbar, Zeilen mit Feldnamen links inkl. „So kündigen Sie“, Hinweis Einschätzung/Giftnotruf.", "empfehlung"),
        (pro_v2, "Schlichte Liste", "Einfache Zeilen mit Wert rechts.", ""),
        (pro_v3, "Sprache zuerst", "Sprachliste mit Häkchen.", ""),
        (pro_v4, "Vier Felder", "Abo, Sprache, Belege, Hilfe im Raster.", ""),
    ]),
]


def main():
    out = []
    for sid, name, vs in BILDSCHIRME:
        out.append({"id": sid, "name": name, "varianten": [{"name": n, "text": t, "marke": m, "html": f()} for f, n, t, m in vs]})
    json.dump(STILE, open(os.path.join(HERE, "stile.json"), "w"), ensure_ascii=False, indent=1)
    json.dump(out, open(os.path.join(HERE, "bildschirme.json"), "w"), ensure_ascii=False, indent=1)
    big = max((len(v["html"]), b["id"], v["name"]) for b in out for v in b["varianten"])
    print("größtes HTML:", big)


if __name__ == "__main__":
    main()
