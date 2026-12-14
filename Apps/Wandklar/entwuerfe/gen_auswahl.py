#!/usr/bin/env python3
"""Erzeugt Apps/Wandklar/entwuerfe/auswahl.html (SOLL.md Nachträge 14:40/14:50/15:00):
oben „Grunddesign wählen“ (5 Farbwelten, CSS-Variablen), darunter je Bildschirm 5 Varianten:
1 = „So macht es der Marktführer (Mold Finder AI)“ (Nachzeichnung zum Vergleich, wird nie gebaut), 2–5 eigene, eine „Empfehlung“.
Aufruf: python3 Apps/Wandklar/entwuerfe/gen_auswahl.py"""
import pathlib, html

OUT = pathlib.Path(__file__).with_name("auswahl.html")
LEADER = "Mold Finder AI"

# ---------- Grunddesigns ----------
THEMES = [
    ("klarblau", "Klarblau", True,
     "Kühles, sauberes Blau steht für frische Luft und trockene Wände; Orange bleibt frei für die Stufe „Bald handeln“. Wirkt wie ein vertrauenswürdiges Prüfgerät, ohne Arzt-Kälte.",
     dict(bg="#F4F7FB", card="#FFFFFF", ink="#0F1B2D", sub="#56657A", acc="#1F5FAE", on="#FFFFFF", acc2="#14A3C7", line="#DCE4EE",
          fh="'Inter',system-ui,sans-serif", fw="800", fb="'Inter',system-ui,sans-serif", r="10px", br="8px")),
    ("nacht", "Taupunkt-Nacht", False,
     "Dunkel mit Mint: angenehm abends im Schlafzimmer, wenn man die Ecke prüft; Messwerte leuchten wie auf einem Hygrometer.",
     dict(bg="#0E141F", card="#18212F", ink="#E8EEF6", sub="#93A1B5", acc="#46D7B8", on="#062019", acc2="#7AA7FF", line="#273244",
          fh="'Inter',system-ui,sans-serif", fw="700", fb="'Inter',system-ui,sans-serif", r="14px", br="12px")),
    ("werkzeug", "Werkzeug-Gelb", False,
     "Schwarz und Signalgelb wie ein Messgerät vom Bau: klar, kräftig, für Handwerker-Gefühl und Eigentümer, die selbst anpacken.",
     dict(bg="#FFFFFF", card="#F6F6F4", ink="#111111", sub="#55534E", acc="#111111", on="#FFD21F", acc2="#FFD21F", line="#E2E0DA",
          fh="'Archivo',system-ui,sans-serif", fw="800", fb="'Inter',system-ui,sans-serif", r="2px", br="2px")),
    ("kalk", "Kalkweiß & Indigo", False,
     "Helles Kalkweiß mit Indigo und einem Hauch Himbeere: freundlich und wohnlich, nimmt dem Thema Schimmel den Schrecken.",
     dict(bg="#FBFAF7", card="#FFFFFF", ink="#1D1B3A", sub="#6A6785", acc="#3D3A8C", on="#FFFFFF", acc2="#D6336C", line="#E7E4F0",
          fh="'Fraunces',Georgia,serif", fw="700", fb="'Inter',system-ui,sans-serif", r="18px", br="22px")),
    ("petrol", "Petrol & Koralle", False,
     "Tiefes Petrol mit Koralle: frisch und modern, erinnert an Wasser und Luft, deutlich anders als die üblichen Haus-Apps.",
     dict(bg="#F2F6F6", card="#FFFFFF", ink="#0B2A31", sub="#4E6A70", acc="#0E5E6F", on="#FFFFFF", acc2="#F0644A", line="#D7E3E4",
          fh="'Inter',system-ui,sans-serif", fw="700", fb="'Inter',system-ui,sans-serif", r="12px", br="999px")),
]

# ---------- Bausteine ----------
def wall(h=110, size=26, tiles=False):
    t = "".join(f'<line x1="{x}" y1="0" x2="{x}" y2="{h}" stroke="#c9ced3" stroke-width="1"/>' for x in range(0, 260, 40)) if tiles else \
        '<rect x="130" y="0" width="130" height="200" fill="#dcd9d2"/>'
    dots = "".join(f'<circle cx="{130 + dx}" cy="{h*0.62 + dy}" r="{r}" fill="#2b2f2a" opacity="{o}"/>'
                   for dx, dy, r, o in [(-8, -4, size*0.35, .7), (6, 3, size*0.3, .55), (-2, 8, size*0.22, .6), (12, -8, size*0.18, .5),
                                        (-14, 6, size*0.15, .45), (2, -12, size*0.14, .5), (16, 10, size*0.12, .4)])
    return f'<svg class="ph" viewBox="0 0 260 {h}" preserveAspectRatio="xMidYMid slice"><rect width="260" height="{h}" fill="#e8e5de"/>{t}{dots}</svg>'

def thumb(tiles=False):
    return f'<div class="th">{wall(60, 18, tiles)}</div>'

STAGE = {"ob": ("Beobachten", "#1F8A70"), "so": ("Bald handeln", "#C46A09"), "fa": ("Fachleute nötig", "#B42318")}

def chip(k):
    t, c = STAGE[k]
    return f'<span class="chip" style="color:{c};background:{c}1A">{t}</span>'

def row(title, sub, k=None, tiles=False):
    return f'<div class="row">{thumb(tiles)}<div class="rt"><b>{title}</b><small>{sub}</small></div>{chip(k) if k else ""}<i class="chev">›</i></div>'

def btn(t, sub="", kind="p"):
    s = f"<small>{sub}</small>" if sub else ""
    return f'<div class="btn {kind}"><span>{t}</span>{s}</div>'

def bar(items, active=0, style="dock"):
    ic = {"Prüfen": "◎", "Verlauf": "↺", "Lüften": "≋", "Profil": "◯", "Einstellungen": "⚙", "Stellen": "▦", "Start": "⌂", "Hilfe": "?"}
    cells = []
    for i, t in enumerate(items):
        if t == "CAM":
            cells.append('<div class="cam">▣</div>')
        else:
            cells.append(f'<div class="tab{" on" if i == active else ""}"><em>{ic.get(t, "•")}</em>{t}</div>')
    return f'<div class="bar {style}">{"".join(cells)}</div>'

DOCK = ["Prüfen", "Verlauf", "CAM", "Lüften", "Profil"]
LEADBAR = ["Prüfen", "Verlauf", "Einstellungen"]

def phone(body, tabbar="", title=""):
    t = f'<div class="nav">{title}</div>' if title else ""
    return f'<div class="phone"><div class="status">9:41</div>{t}<div class="scr">{body}</div>{tabbar}</div>'

def note(t):
    return f'<p class="note">{t}</p>'

PRIV = note("Fotos werden nur zur Auswertung gesendet und nicht gespeichert.")
ROWS = (row("Schlafzimmer – Außenwandecke", "Wächst · Kontrollfoto fällig", "so") +
        row("Bad – Fuge an der Wanne", "Seit 12.11. · wird kleiner", "ob", True) +
        row("Küche – Fensterlaibung", "Seit 03.12. · unverändert", "ob"))

# ---------- Bildschirme: (Titel, [ (Name, Unterschied, html, empfohlen) ×5 ]) ----------
S = []

# 1 Start
S.append(("Start (Prüfen)", [
    ("Nachzeichnung", "", phone(
        '<div class="center"><h2>Schimmel prüfen</h2><p class="sub">Foto der verdächtigen Stelle machen oder wählen.</p>'
        + btn("Aus Fotos wählen", kind="p") + btn("Foto aufnehmen", kind="p") + '<p class="link">Aus Zwischenablage einfügen</p></div>',
        bar(LEADBAR, 0, "plain")), False),
    ("Heute dran + Stellen", "Statt leerer Startseite zuerst das, was heute zu tun ist, dann die eigenen Stellen mit Stufe; Kamera und Mediathek als zwei große Knöpfe.", phone(
        '<h2>Fleck prüfen</h2><p class="sub">Foto der verdächtigen Stelle machen oder wählen.</p>'
        '<div class="card due"><b>Kontrollfoto fällig</b><small>Schlafzimmer – Außenwandecke · letztes Foto 07.12.</small><span class="mini">Jetzt</span></div>'
        + btn("Foto aufnehmen", "Am besten bei Tageslicht") + btn("Aus Fotos wählen", "Ein vorhandenes Bild", "s")
        + '<h4>Zuletzt geprüft</h4>' + ROWS + PRIV, bar(DOCK, 0)), True),
    ("Raum-Kacheln", "Startet mit den Räumen als Kacheln; gut bei mehreren Stellen, aber ein Tipper mehr bis zur Kamera.", phone(
        '<h2>Deine Räume</h2><div class="grid">'
        + "".join(f'<div class="tile"><b>{r}</b><small>{n}</small></div>' for r, n in
                  [("Schlafzimmer", "1 Stelle · fällig"), ("Bad", "1 Stelle"), ("Küche", "1 Stelle"), ("Flur", "erledigt")])
        + '</div>' + btn("Neue Stelle fotografieren") + PRIV, bar(DOCK, 0)), False),
    ("Ampel-Kopf", "Großer Zustands-Kopf (3 im Blick, 1 fällig) vor allem anderen; wirkt wie ein Messgerät.", phone(
        '<div class="hero"><small>Deine Wohnung</small><b>3 Stellen im Blick</b><span>1 Kontrollfoto heute fällig</span></div>'
        + btn("Foto aufnehmen") + ROWS, bar(DOCK, 0)), False),
    ("Frage zuerst", "Fragt zuerst, wo der Fleck ist (Wand, Decke, Fenster, Fuge), dann Foto; genauer, aber langsamer.", phone(
        '<h2>Wo ist der Fleck?</h2><div class="grid">'
        + "".join(f'<div class="tile c"><b>{w}</b></div>' for w in ["Wand", "Decke", "Fenster", "Fuge"])
        + '</div>' + btn("Foto aufnehmen") + btn("Aus Fotos", kind="s") + PRIV, bar(DOCK, 0)), False),
]))

# 2 Kernablauf
S.append(("Kernablauf (Foto → Prüfung)", [
    ("Nachzeichnung", "", phone(
        f'<div class="ph-full">{wall(240, 34)}</div><div class="center"><div class="spin"></div><p class="sub">Bild wird geprüft …</p></div>', ""), False),
    ("Bis zu 4 Fotos + Scan-Strahl", "Leiste für bis zu vier Fotos (nah, weiter, Ecke, ganze Wand) und ein Scan-Strahl mit sichtbaren Schritten; das Warten fühlt sich ehrlich an.", phone(
        f'<div class="ph-full beam">{wall(170, 34)}<div class="ray"></div></div>'
        '<div class="strip">' + "".join(f'<span class="{c}">{t}</span>' for t, c in [("1 Nah", "on"), ("2 Weiter", "on"), ("3 Ecke", ""), ("4 Wand", "")]) + '</div>'
        '<ul class="steps"><li class="d">Foto angesehen</li><li class="d">Fleck vermessen</li><li class="a">Ursache abwägen</li><li>Fahrplan erstellen</li></ul>', ""), True),
    ("Ein Foto je Seite", "Jedes Foto bekommt eine eigene Seite mit Anleitung; sehr geführt, aber mehr Tipper.", phone(
        f'<p class="kicker">Foto 2 von 4</p><h3>Etwas weiter weg</h3><p class="sub">Etwa einen Meter Abstand, damit die Größe erkennbar ist.</p>{wall(160, 26)}'
        + btn("Auslösen") + '<p class="link">Überspringen</p>', ""), False),
    ("Prüfliste", "Statt Bild eine Liste, die sich abhakt; ruhig, aber zeigt das Foto nicht.", phone(
        '<h3>Prüfung läuft</h3><p class="sub">Etwa 10 Sekunden.</p><ul class="steps big"><li class="d">Ist es Schimmel, Feuchte oder ein Riss?</li>'
        '<li class="d">Wie groß ist die Fläche?</li><li class="a">Woher kommt die Feuchte?</li><li>Was ist jetzt zu tun?</li></ul>', ""), False),
    ("Foto + Notiz", "Ein Foto und ein freiwilliges Notizfeld („seit wann?“); schnell, aber weniger sicher.", phone(
        f'{wall(170, 30)}<div class="field">Notiz (freiwillig): seit Oktober, nach dem Duschen nass</div>' + btn("Prüfen") + PRIV, ""), False),
]))

# 3 Menüleiste
S.append(("Menüleiste", [
    ("Nachzeichnung", "", phone('<div class="spacer"></div>', bar(LEADBAR, 0, "plain")), False),
    ("Dock mit Kamera in der Mitte", "Fünf Plätze mit kantigem Kamera-Knopf in der Mitte; Prüfen ist immer einen Daumen entfernt, Lüften ist unser eigener Bereich.", phone('<div class="spacer"></div>', bar(DOCK, 0, "dock")), True),
    ("Schwebende Pille", "Bereiche in einer schwebenden Pille, Kamera rund daneben; modern, verdeckt aber Inhalt.", phone('<div class="spacer"></div>', bar(["Prüfen", "Verlauf", "Lüften", "Profil", "CAM"], 0, "float")), False),
    ("Oben als Reiter", "Reiter oben unter dem Titel, Kamera als großer Knopf unten; ungewohnt auf dem iPhone.", phone('<div class="seg"><span class="on">Prüfen</span><span>Verlauf</span><span>Lüften</span><span>Profil</span></div><div class="spacer"></div>' + btn("Foto aufnehmen"), ""), False),
    ("Vier Bereiche, Kamera schwebt", "Klassische Leiste mit vier Bereichen, Kamera als runder Knopf darüber rechts.", phone('<div class="spacer"></div><div class="fab">▣</div>', bar(["Prüfen", "Verlauf", "Lüften", "Profil"], 0, "plain")), False),
]))

# 4 Verlauf
S.append(("Verlauf", [
    ("Nachzeichnung", "", phone(
        "".join(f'<div class="row">{thumb()}<div class="rt"><b>{t}</b><small>{d}</small></div><span class="pct">{p}</span></div>'
                for t, d, p in [("Schimmel", "10. Dez. 2026", "92 %"), ("Schimmel", "05. Dez. 2026", "88 %"), ("Wasserfleck", "28. Nov. 2026", "76 %")]),
        bar(LEADBAR, 1, "plain"), "Verlauf"), False),
    ("Stellen mit Stufe + Vergleich + PDF", "Nicht jede Prüfung einzeln, sondern jede Stelle mit Stufe; darunter früher/heute vergleichen und PDF für den Vermieter.", phone(
        '<p class="sub">3 Stellen unter Beobachtung</p>' + ROWS
        + '<div class="act">▭▭ Früher und heute vergleichen ›</div><div class="act">▤ PDF-Bericht für Vermieter ›</div>', bar(DOCK, 1), "Verlauf"), True),
    ("Nach Räumen", "Gruppiert nach Räumen, Erledigtes unten; übersichtlich bei vielen Stellen.", phone(
        '<h4>Schlafzimmer</h4>' + row("Außenwandecke", "Wächst", "so") + '<h4>Bad</h4>' + row("Fuge an der Wanne", "Wird kleiner", "ob", True)
        + '<h4 class="muted">Erledigt</h4>' + row("Flur – Wasserfleck", "Erledigt 24.11.", None), bar(DOCK, 1), "Verlauf"), False),
    ("Zeitleiste", "Alle Fotos als Zeitleiste nach Datum; gut als Nachweis, weniger nach Stellen geordnet.", phone(
        '<div class="tl">' + "".join(f'<div class="tli"><span>{d}</span><b>{t}</b><small>{s}</small></div>' for d, t, s in
                                    [("10.12.", "Bad – Fuge", "Kontrollfoto · kleiner"), ("05.12.", "Schlafzimmer – Ecke", "Kontrollfoto · größer"), ("03.12.", "Küche – Laibung", "Erste Prüfung")])
        + '</div>', bar(DOCK, 1), "Verlauf"), False),
    ("Fällige Stelle groß", "Die fällige Stelle groß oben mit Kontrollfoto-Knopf, die übrigen darunter.", phone(
        f'<div class="card big">{wall(90, 24)}<b>Schlafzimmer – Außenwandecke</b><small>Kontrollfoto seit 2 Tagen fällig</small></div>'
        + btn("Kontrollfoto machen") + row("Bad – Fuge an der Wanne", "Wird kleiner", "ob", True), bar(DOCK, 1), "Verlauf"), False),
]))

# 5 Befund
def fold(t, open_=False, inner=""):
    return f'<div class="fold{" open" if open_ else ""}"><b>{t}</b><i>{"▴" if open_ else "▾"}</i>{inner if open_ else ""}</div>'

S.append(("Befund", [
    ("Nachzeichnung", "", phone(
        f'{wall(110, 30)}<h3>Schimmelbefall</h3><p class="sub">10. Dez. 2026 · Sicherheit 92 %</p>'
        + "".join(f'<div class="lead-block" style="background:{c}"><b>{t}</b><i>▾</i></div>' for t, c in
                  [("Erkennung", "#e7f0ff"), ("Gesundheit und Sicherheit", "#ffe9e6"), ("Wachstum und Ausbreitung", "#fff4d6"), ("Beseitigung", "#e6f7ee")])
        + note("Nur zur Information."), ""), False),
    ("Vier Blöcke mit Stufe", "Aufbau wie beim Marktführer, aber Stufe statt Prozent und immer eine zweite Erklärung.", phone(
        f'{wall(90, 28)}<h3>Wahrscheinlich Schimmel</h3><p class="sub">Heute · Sicherheit: mittel</p>'
        + fold("Was ich sehe", True, '<p class="small">Dunkle Punkte in der Ecke. Kann auch sein: Schmutz oder Ruß.</p>')
        + fold("Wie dringend") + fold("Größe und Ausbreitung") + fold("Was jetzt tun") + note("Kein Gutachten."), ""), False),
    ("Stufe und Schritte zuerst", "Die Stufe und was heute zu tun ist stehen ganz oben, Einzelheiten zum Aufklappen darunter; man weiß in zwei Sekunden, was los ist.", phone(
        f'{wall(80, 28)}<h3>Wahrscheinlich Schimmel</h3><p class="sub">Heute · Sicherheit: mittel · ca. 120 cm²</p>'
        '<div class="stage" style="border-color:#C46A09"><b style="color:#C46A09">Bald handeln</b><small>Nicht selbst entfernen: Kind im Haushalt.</small></div>'
        '<ol class="todo"><li>Täglich 3× stoßlüften</li><li>Möbel 10 cm von der Wand</li><li>Vermieter informieren</li></ol>'
        + fold("Was ich sehe · Kann auch sein") + fold("Größe und Ausbreitung") + fold("Gesundheit und Fachbetrieb") + note("Kein Gutachten, keine medizinische Beratung."), ""), True),
    ("Vorher und jetzt", "Zwei Fotos nebeneinander mit Fahrplan als Zeitleiste; zeigt den Verlauf, der Befund rückt nach unten.", phone(
        f'<div class="two">{wall(80, 30)}{wall(80, 22)}</div><p class="sub">05.12. → heute · wird kleiner</p>'
        '<ul class="steps"><li class="d">Lüften eingerichtet</li><li class="d">Vermieter informiert</li><li class="a">Kontrollfoto in 7 Tagen</li></ul>', ""), False),
    ("Dringlichkeit groß", "Nur Dringlichkeit, drei Schritte und Mängelanzeige; sehr klar, ohne Einzelheiten.", phone(
        '<div class="hero warn"><b>Bald handeln</b><span>innerhalb einer Woche</span></div>'
        '<ol class="todo"><li>Lüften</li><li>Möbel abrücken</li><li>Vermieter informieren</li></ol>' + btn("Mängelanzeige schreiben"), ""), False),
]))

# 6 Profil
def group(title, items):
    return f'<h4>{title}</h4><div class="list">' + "".join(f'<div class="li"><span>{a}</span><small>{b}</small></div>' for a, b in items) + '</div>'

S.append(("Profil", [
    ("Nachzeichnung", "", phone(
        group("", [("Premium holen", ""), ("Abo wiederherstellen", ""), ("Dunkle Ansicht", "Premium"), ("Datenschutz", ""), ("Bewerten", ""), ("Kontakt", "")]),
        bar(LEADBAR, 2, "plain"), "Einstellungen"), False),
    ("Zuhause oben", "Wohnsituation und empfindliche Personen ganz oben (sie ändern die Ratschläge), dann Sprache, Daten, ehrliche Grenzen.", phone(
        group("Zuhause", [("Wohnsituation", "Mietwohnung"), ("Im Haushalt", "Kleine Kinder")])
        + group("", [("Sprache", "Wie das iPhone")]) + group("Gespeichert", [("Offene Stellen", "2"), ("Fotos", "6")])
        + group("Abo", [("Wandklar Plus", "jederzeit kündbar")]), bar(DOCK, 4), "Profil"), True),
    ("Abo ehrlich oben", "Abo mit Abbuchungsdatum und „Abo verwalten“ ganz oben; gegen den häufigsten Ärger beim Marktführer.", phone(
        '<div class="card"><b>Wandklar Plus</b><small>Nächste Abbuchung 14.01.2027 · jederzeit kündbar</small><span class="mini">Abo verwalten</span></div>'
        + group("Zuhause", [("Wohnsituation", "Mietwohnung")]) + group("", [("Sprache", "Deutsch"), ("Daten löschen", "")]), bar(DOCK, 4), "Profil"), False),
    ("Zahlen oben", "Drei Zahlen (offen, kleiner, erledigt) als Kopf; zeigt Fortschritt, wirkt aber werblich.", phone(
        '<div class="nums"><div><b>2</b><small>offen</small></div><div><b>1</b><small>kleiner</small></div><div><b>1</b><small>erledigt</small></div></div>'
        + group("Einstellungen", [("Erinnerungen", "an"), ("Sprache", "Deutsch"), ("Datenschutz", "")]), bar(DOCK, 4), "Profil"), False),
    ("Kacheln", "Einstellungen als große Kacheln; spielerisch, aber weniger Platz für Erklärungen.", phone(
        '<div class="grid">' + "".join(f'<div class="tile c"><b>{w}</b></div>' for w in ["Zuhause", "Sprache", "Erinnerungen", "Abo", "Daten", "Hilfe"]) + '</div>',
        bar(DOCK, 4), "Profil"), False),
]))

# 7 Lüften
S.append(("Lüften (eigener Bereich)", [
    ("Nachzeichnung", "", phone(
        '<h3>Aktionsplan</h3>' + "".join(f'<div class="li chk"><span>☐ {t}</span><small>Erinnerung</small></div>' for t in
                                         ["Stelle reinigen", "Raum lüften", "Feuchtigkeit messen", "Fachfirma anrufen"]),
        bar(LEADBAR, 0, "plain")), False),
    ("Heute lüften + Messwert", "Vier Lüft-Zeiten zum Abhaken mit Serie und dem letzten Messwert; der Marktführer hat keinen Lüften-Bereich.", phone(
        '<h3>Lüften heute</h3><p class="sub">2 von 4 erledigt · je 5–10 Minuten</p><div class="slots">'
        + "".join(f'<span class="{c}">{h}</span>' for h, c in [("07:00", "on"), ("12:00", "on"), ("17:00", ""), ("22:00", "")])
        + '</div><div class="card"><b>55 % · 21,0 °C</b><small>Schlafzimmer · gut</small></div>' + btn("Messwert eintragen", kind="s"), bar(DOCK, 3)), True),
    ("Taupunkt zuerst", "Rechner für Taupunkt und Wandtemperatur oben; genau, aber für viele zu technisch.", phone(
        '<h3>Taupunkt</h3><div class="nums"><div><b>21°</b><small>Raum</small></div><div><b>60%</b><small>Feuchte</small></div><div><b>13°</b><small>Taupunkt</small></div></div>'
        '<p class="sub">Wand unter 13 °C wird nass.</p>', bar(DOCK, 3)), False),
    ("Wochenplan", "Die ganze Woche als Raster; gut für Disziplin, heute geht etwas unter.", phone(
        '<h3>Diese Woche</h3><div class="week">' + "".join(f'<span class="{"on" if i < 9 else ""}"></span>' for i in range(28)) + '</div>', bar(DOCK, 3)), False),
    ("Lüft-Wecker", "Ein großer Zeitmesser für das Stoßlüften; einfach, zeigt aber keinen Verlauf.", phone(
        '<div class="center"><div class="ring">7:30</div><p class="sub">Fenster weit auf, gleich wieder zu.</p></div>' + btn("Starten"), bar(DOCK, 3)), False),
]))

# ---------- Seite ----------
def theme_css():
    out = []
    for key, _, _, _, v in THEMES:
        out.append(f'body[data-t="{key}"]{{--bg:{v["bg"]};--card:{v["card"]};--ink:{v["ink"]};--sub:{v["sub"]};--acc:{v["acc"]};--on:{v["on"]};'
                   f'--acc2:{v["acc2"]};--line:{v["line"]};--fh:{v["fh"]};--fw:{v["fw"]};--fb:{v["fb"]};--r:{v["r"]};--br:{v["br"]}}}')
    return "\n".join(out)

CSS = """
:root{--page:#F5F5F7;--pink:#111;--pt:#555}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--page:#111214;--pink:#F2F2F2;--pt:#A8A8AE}}
:root[data-theme="dark"]{--page:#111214;--pink:#F2F2F2;--pt:#A8A8AE}
*{box-sizing:border-box}body{margin:0;background:var(--page);color:var(--pink);font:15px/1.45 'Inter',system-ui,sans-serif}
header{max-width:1400px;margin:0 auto;padding:24px 16px 8px}h1{font-size:28px;margin:0 0 6px}
.lead{color:var(--pt);max-width:900px}.marks{display:flex;gap:16px;flex-wrap:wrap;margin:10px 0}
.mk{display:inline-block;font-size:12px;font-weight:700;padding:3px 8px;border-radius:6px}
.mk.lead{background:#5B5B66;color:#fff}.mk.rec{background:#E8A400;color:#111}
section{max-width:1400px;margin:0 auto;padding:12px 16px 24px}h2.sec{font-size:20px;margin:18px 0 10px}
.themes{display:grid;grid-template-columns:repeat(auto-fill,minmax(230px,1fr));gap:12px}
.tcard{border:2px solid transparent;border-radius:12px;padding:12px;background:rgba(127,127,127,.08);cursor:pointer;text-align:left;color:inherit;font:inherit}
.tcard[aria-pressed="true"]{border-color:#E8A400}.sw{display:flex;gap:4px;margin:6px 0}.sw i{width:26px;height:26px;border-radius:6px;display:block;border:1px solid rgba(0,0,0,.1)}
.tcard p{margin:4px 0 0;font-size:13px;color:var(--pt)}
.variants{display:flex;gap:14px;overflow-x:auto;padding-bottom:10px;scroll-snap-type:x mandatory}
.v{flex:0 0 272px;scroll-snap-align:start}.v h5{margin:8px 0 2px;font-size:14px}.v p{margin:0;font-size:12.5px;color:var(--pt)}
.phone{width:272px;height:540px;border-radius:34px;border:6px solid #1b1b1d;background:var(--bg);color:var(--ink);position:relative;overflow:hidden;font-family:var(--fb);display:flex;flex-direction:column}
.phone.leader{filter:none;outline:3px dashed #5B5B66;outline-offset:3px}
.status{font-size:11px;font-weight:600;padding:8px 18px 2px}.nav{font-family:var(--fh);font-weight:var(--fw);font-size:20px;padding:2px 14px 4px}
.scr{flex:1;overflow:hidden;padding:6px 12px 8px;display:flex;flex-direction:column;gap:7px}
.scr h2{font-family:var(--fh);font-weight:var(--fw);font-size:24px;margin:4px 0 0;line-height:1.1}.scr h3{font-family:var(--fh);font-weight:var(--fw);font-size:18px;margin:2px 0 0}
.scr h4{font-size:10px;letter-spacing:.12em;text-transform:uppercase;color:var(--acc);margin:6px 0 0}.scr h4.muted{color:var(--sub)}
.sub{color:var(--sub);font-size:12px;margin:0}.small{font-size:11.5px;margin:6px 0 0;color:var(--sub)}.note{font-size:10px;color:var(--sub);margin:2px 0 0}
.kicker{font-size:10px;font-weight:700;color:var(--acc);margin:0;text-transform:uppercase;letter-spacing:.1em}
.center{display:flex;flex-direction:column;align-items:center;text-align:center;gap:10px;margin-top:40px}
.btn{background:var(--acc);color:var(--on);border-radius:var(--br);padding:11px 14px;font-weight:700;font-size:14px;display:flex;flex-direction:column;width:100%}
.btn small{font-weight:500;font-size:11px;opacity:.85}.btn.s{background:transparent;color:var(--acc);border:1.5px solid var(--acc)}
.link{color:var(--acc);font-size:12px;font-weight:600;margin:0}
.row{display:flex;align-items:center;gap:8px;background:var(--card);border:1px solid var(--line);border-radius:var(--r);padding:6px}
.th{width:38px;height:38px;border-radius:calc(var(--r) / 1.5);overflow:hidden;flex:0 0 auto}.th svg{width:100%;height:100%}
.rt{flex:1;min-width:0;display:flex;flex-direction:column}.rt b{font-size:11.5px;line-height:1.2}.rt small{font-size:10px;color:var(--sub)}
.chip{font-size:9px;font-weight:700;padding:3px 5px;border-radius:4px;white-space:nowrap}.chev{color:var(--sub);font-style:normal}
.pct{font-weight:800;color:var(--acc);font-size:13px}
.ph{width:100%;display:block;border-radius:var(--r)}.ph-full{position:relative;margin:0 -12px}.ph-full .ph{border-radius:0}
.beam .ray{position:absolute;left:0;right:0;top:45%;height:3px;background:var(--acc2);box-shadow:0 0 14px 4px var(--acc2)}
.strip{display:flex;gap:4px}.strip span{flex:1;font-size:10px;text-align:center;padding:6px 0;border:1px dashed var(--line);border-radius:6px;color:var(--sub)}
.strip span.on{border:1.5px solid var(--acc);color:var(--acc);font-weight:700}
.steps{list-style:none;margin:0;padding:0;display:flex;flex-direction:column;gap:5px;font-size:12px}
.steps li{padding-left:20px;position:relative;color:var(--sub)}.steps li:before{content:"○";position:absolute;left:0}
.steps li.d{color:var(--ink)}.steps li.d:before{content:"●";color:var(--acc)}.steps li.a{color:var(--ink);font-weight:700}.steps li.a:before{content:"◐";color:var(--acc2)}
.steps.big{font-size:14px;gap:12px}
.card{background:var(--card);border:1px solid var(--line);border-radius:var(--r);padding:9px;display:flex;flex-direction:column;gap:2px;position:relative}
.card b{font-size:13px}.card small{font-size:10.5px;color:var(--sub)}.card.due{border-color:var(--acc2)}.card.big .ph{margin-bottom:6px}
.mini{position:absolute;right:8px;top:8px;background:var(--acc2);color:var(--ink);font-size:10px;font-weight:700;padding:3px 7px;border-radius:var(--br)}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:7px}.tile{background:var(--card);border:1px solid var(--line);border-radius:var(--r);padding:12px 8px;display:flex;flex-direction:column}
.tile.c{align-items:center;justify-content:center;min-height:64px}.tile b{font-size:13px}.tile small{font-size:10px;color:var(--sub)}
.hero{background:var(--acc);color:var(--on);border-radius:var(--r);padding:14px;display:flex;flex-direction:column}.hero b{font-family:var(--fh);font-weight:var(--fw);font-size:22px}
.hero small,.hero span{font-size:11px;opacity:.9}.hero.warn{background:#C46A09;color:#fff}
.bar{display:flex;align-items:flex-end;justify-content:space-around;border-top:1px solid var(--line);background:var(--card);padding:6px 6px 16px}
.tab{display:flex;flex-direction:column;align-items:center;font-size:9.5px;color:var(--sub);gap:2px;flex:1}.tab em{font-style:normal;font-size:17px}
.tab.on{color:var(--acc);font-weight:700}.cam{width:50px;height:46px;background:var(--acc);color:var(--on);border-radius:var(--br);display:grid;place-items:center;font-size:20px;margin-top:-18px;flex:0 0 auto}
.bar.plain .tab{font-size:10px}.bar.float{margin:0 10px 18px;border:1px solid var(--line);border-radius:999px;padding:8px;align-items:center}
.bar.float .cam{margin:0;border-radius:999px;width:42px;height:42px}
.seg{display:flex;gap:4px;background:var(--card);border:1px solid var(--line);border-radius:var(--br);padding:3px}.seg span{flex:1;text-align:center;font-size:10.5px;padding:6px 0;border-radius:var(--br)}
.seg span.on{background:var(--acc);color:var(--on);font-weight:700}.spacer{flex:1}
.fab{position:absolute;right:16px;bottom:78px;width:52px;height:52px;border-radius:999px;background:var(--acc);color:var(--on);display:grid;place-items:center;font-size:20px;box-shadow:0 4px 14px rgba(0,0,0,.25)}
.act{border:1.5px solid var(--acc);color:var(--acc);border-radius:var(--r);padding:9px;font-weight:700;font-size:12px}
.tl{border-left:2px solid var(--acc);margin-left:8px;padding-left:12px;display:flex;flex-direction:column;gap:12px}
.tli{position:relative;display:flex;flex-direction:column}.tli:before{content:"";position:absolute;left:-18px;top:3px;width:10px;height:10px;border-radius:50%;background:var(--acc)}
.tli span{font-size:10px;color:var(--acc);font-weight:700}.tli b{font-size:12.5px}.tli small{font-size:10.5px;color:var(--sub)}
.fold{background:var(--card);border:1px solid var(--line);border-radius:var(--r);padding:8px 10px;display:flex;flex-wrap:wrap;justify-content:space-between}
.fold b{font-size:12.5px;color:var(--acc)}.fold i{font-style:normal;color:var(--acc)}.fold p{flex-basis:100%}
.lead-block{border-radius:12px;padding:10px;display:flex;justify-content:space-between;color:#222}.lead-block b{font-size:12.5px}.lead-block i{font-style:normal}
.stage{border:2px solid;border-radius:var(--r);padding:8px;display:flex;flex-direction:column}.stage b{font-size:15px}.stage small{font-size:11px;color:var(--sub)}
.todo{margin:0;padding-left:18px;font-size:12px;display:flex;flex-direction:column;gap:3px}
.two{display:flex;gap:6px}.two .ph{width:50%}
.list{background:var(--card);border:1px solid var(--line);border-radius:var(--r)}.li{display:flex;justify-content:space-between;padding:9px 10px;border-bottom:1px solid var(--line);font-size:12.5px}
.li:last-child{border-bottom:0}.li small{color:var(--sub);font-size:11px}.li.chk{background:var(--card);border:1px solid var(--line);border-radius:var(--r)}
.nums{display:flex;gap:6px}.nums div{flex:1;background:var(--card);border:1px solid var(--line);border-radius:var(--r);padding:10px 4px;text-align:center;display:flex;flex-direction:column}
.nums b{font-family:var(--fh);font-weight:var(--fw);font-size:20px;color:var(--acc)}.nums small{font-size:10px;color:var(--sub)}
.slots{display:grid;grid-template-columns:repeat(4,1fr);gap:5px}.slots span{text-align:center;padding:12px 0;border-radius:var(--br);font-size:11px;font-weight:700;background:var(--line);color:var(--sub)}
.slots span.on{background:var(--acc);color:var(--on)}
.week{display:grid;grid-template-columns:repeat(4,1fr);gap:5px}.week span{height:22px;border-radius:5px;background:var(--line)}.week span.on{background:var(--acc)}
.ring{width:150px;height:150px;border-radius:50%;border:10px solid var(--acc);display:grid;place-items:center;font-family:var(--fh);font-weight:var(--fw);font-size:32px}
.spin{width:44px;height:44px;border-radius:50%;border:5px solid var(--line);border-top-color:var(--acc)}
.field{border:1px solid var(--line);background:var(--card);border-radius:var(--r);padding:9px;font-size:11.5px;color:var(--sub)}
@media (max-width:600px){h1{font-size:22px}}
"""

def page():
    tcards = "".join(
        f'<button class="tcard" data-k="{k}" aria-pressed="{"true" if rec else "false"}"><b>{n}</b> {"<span class=\"mk rec\">Empfehlung</span>" if rec else ""}'
        f'<div class="sw">' + "".join(f'<i style="background:{v[c]}"></i>' for c in ("acc", "acc2", "bg", "ink")) + f'</div><p>{html.escape(why)}</p></button>'
        for k, n, rec, why, v in THEMES)
    secs = []
    for title, vs in S:
        cells = []
        for i, (name, diff, ph, rec) in enumerate(vs):
            if i == 0:
                label = f'<span class="mk lead">So macht es der Marktführer ({LEADER})</span>'
                ph = ph.replace('class="phone"', 'class="phone leader"', 1)
                text = "Nachzeichnung zum Vergleich nach Store-Bildern und Beschreibung; wird nie gebaut (eigene Farben, keine fremden Bilder oder Texte)."
            else:
                label = f'<b>{i + 1}. {name}</b> ' + ('<span class="mk rec">Empfehlung</span>' if rec else "")
                text = html.escape(diff)
            cells.append(f'<div class="v">{ph}<h5>{label}</h5><p>{text}</p></div>')
        secs.append(f'<section><h2 class="sec">{title}</h2><div class="variants">{"".join(cells)}</div></section>')
    return f"""<!doctype html><html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Wandklar Entwürfe</title>
<link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700;800&family=Fraunces:wght@700;800&family=Archivo:wght@800&display=swap" rel="stylesheet">
<style>{CSS}
{theme_css()}</style></head>
<body data-t="klarblau">
<header><h1>Wandklar – Grunddesign und Entwürfe je Bildschirm</h1>
<p class="lead">Oben wählen Sie das Grunddesign (Farben, Schrift, Ecken); ein Klick färbt alle Bildschirme darunter um. Je Bildschirm gibt es fünf Aufbau-Varianten:
die erste zeigt zum Vergleich, <b>wie es der Marktführer {LEADER} macht</b> (Nachzeichnung, wird nie gebaut), die übrigen vier sind eigene Varianten.
Die <b>Empfehlung</b> ist die Variante mit eigenständigem Design und der besten Bedienung; gebaut wird mit den Empfehlungen, bis Sie anders wählen.</p>
<div class="marks"><span class="mk lead">So macht es der Marktführer</span><span class="mk rec">Empfehlung</span></div></header>
<section><h2 class="sec">1. Grunddesign wählen</h2><div class="themes">{tcards}</div></section>
<section><h2 class="sec" style="margin-bottom:0">2. Bildschirme (fünf Varianten je Bildschirm, seitlich wischen)</h2></section>
{"".join(secs)}
<script>
document.querySelectorAll('.tcard').forEach(function(b){{b.addEventListener('click',function(){{
document.body.setAttribute('data-t',b.dataset.k);
document.querySelectorAll('.tcard').forEach(function(x){{x.setAttribute('aria-pressed',x===b?'true':'false')}});
try{{localStorage.setItem('wandklar-t',b.dataset.k)}}catch(e){{}}}})}});
try{{var s=localStorage.getItem('wandklar-t');if(s){{var b=document.querySelector('.tcard[data-k="'+s+'"]');if(b)b.click()}}}}catch(e){{}}
</script></body></html>"""

OUT.write_text(page(), encoding="utf-8")
print(OUT, OUT.stat().st_size)
