# Satz A: eigene Entwürfe für Wandklar. Schreibt setA.html (gleiche Form wie setB.html).
SAGE = "#4F7D57"; OCK = "#C98A2B"; OCKT = "#7A4E0E"; INK = "#1E2620"; SUB = "#5A6459"; LINE = "#E4E8E2"; RED = "#9B2C2C"
SER = "font-family: Fraunces, Georgia, serif; font-weight: 800"
SH = "box-shadow: 0 2px 10px rgba(0,0,0,.08)"

def svg(path, size=18, color=INK, w=1.8):
    return (f'<svg width="{size}" height="{size}" viewBox="0 0 24 24" fill="none" stroke="{color}" stroke-width="{w}" '
            f'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{path}</svg>')

I = {
    "check": '<circle cx="11" cy="11" r="6"></circle><path d="M20 20l-4.5-4.5"></path>',
    "hist": '<circle cx="12" cy="12" r="8"></circle><path d="M12 8v4l3 2"></path>',
    "cam": '<path d="M4 8h3l2-2h6l2 2h3v11H4z"></path><circle cx="12" cy="13" r="3.5"></circle>',
    "wind": '<path d="M3 9h11a3 3 0 1 0-3-3"></path><path d="M3 14h15a3 3 0 1 1-3 3"></path>',
    "user": '<circle cx="12" cy="8" r="4"></circle><path d="M4 20c1.5-4 5-5 8-5s6.5 1 8 5"></path>',
    "img": '<rect x="4" y="5" width="16" height="14"></rect><circle cx="9" cy="10" r="1.5"></circle><path d="M20 16l-5-5-8 8"></path>',
    "chev": '<path d="M9 6l6 6-6 6"></path>',
    "down": '<path d="M6 9l6 6 6-6"></path>',
    "up": '<path d="M6 15l6-6 6 6"></path>',
    "bell": '<path d="M6 16V11a6 6 0 0 1 12 0v5l2 2H4z"></path><path d="M10 21h4"></path>',
    "doc": '<path d="M6 3h8l4 4v14H6z"></path><path d="M14 3v4h4"></path><path d="M9 13h6M9 17h6"></path>',
    "home": '<path d="M4 11l8-7 8 7v9H4z"></path>',
    "shield": '<path d="M12 3l7 3v6c0 4-3 7-7 9-4-2-7-5-7-9V6z"></path>',
    "drop": '<path d="M12 3c3 4 6 7 6 11a6 6 0 0 1-12 0c0-4 3-7 6-11z"></path>',
    "trend_dn": '<path d="M4 7l6 6 4-4 6 6"></path><path d="M20 11v4h-4"></path>',
    "trend_up": '<path d="M4 17l6-6 4 4 6-6"></path><path d="M20 13V9h-4"></path>',
    "flat": '<path d="M4 12h16"></path>',
    "x": '<path d="M6 6l12 12M18 6L6 18"></path>',
    "info": '<circle cx="12" cy="12" r="8"></circle><path d="M12 11v5M12 8h.01"></path>',
    "plus": '<path d="M12 5v14M5 12h14"></path>',
    "ok": '<path d="M5 12l4 4 10-10"></path>',
}

def wall(w, h, spots=((0.55, 0.45, 0.16, 0.55), (0.62, 0.52, 0.09, 0.7), (0.48, 0.55, 0.07, 0.6), (0.7, 0.38, 0.05, 0.5)), bg="#D9D6CF", extra=""):
    circ = "".join(f'<circle cx="{x*w:.0f}" cy="{y*h:.0f}" r="{r*min(w,h)*1.6:.0f}" fill="#2F3A2A" opacity="{o}"></circle>' for x, y, r, o in spots)
    return (f'<div style="position: relative; width: {w}px; height: {h}px; background: {bg}; overflow: hidden; flex-shrink: 0">'
            f'<svg width="{w}" height="{h}" viewBox="0 0 {w} {h}" aria-hidden="true" style="position: absolute; inset: 0">'
            f'<path d="M0 {h*0.78:.0f} H{w}" stroke="#C4C0B6" stroke-width="2"></path>{circ}</svg>{extra}</div>')

def dock(active="check", style=1):
    items = [("check", "Prüfen"), ("hist", "Verlauf"), None, ("wind", "Lüften"), ("user", "Profil")]
    cells = []
    for it in items:
        if it is None:
            cells.append(f'<button aria-label="Foto prüfen" style="width: 50px; height: 50px; margin-top: -18px; border: none; border-radius: 4px; background: {SAGE}; display: flex; align-items: center; justify-content: center; {SH}">{svg(I["cam"], 24, "#FFFFFF", 2)}</button>')
            continue
        k, t = it
        on = k == active
        col = SAGE if on else SUB
        lab = f'<div style="font-size: 9px; font-weight: {700 if on else 500}; color: {col}">{t}</div>'
        if style == 2:
            ind = f'<div style="width: 18px; height: 3px; background: {SAGE if on else "transparent"}"></div>'
            cells.append(f'<button style="border: none; background: none; display: flex; flex-direction: column; align-items: center; gap: 4px; width: 48px; padding: 6px 0">{ind}<div style="font-size: 10px; font-weight: {800 if on else 500}; color: {INK if on else SUB}">{t}</div></button>')
        elif style == 3:
            bg = "#E6EEE7" if on else "transparent"
            cells.append(f'<button style="border: none; background: {bg}; border-radius: 4px; display: flex; flex-direction: column; align-items: center; gap: 2px; width: 46px; padding: 5px 0">{svg(I[k], 17, col)}{lab}</button>')
        else:
            cells.append(f'<button style="border: none; background: none; display: flex; flex-direction: column; align-items: center; gap: 2px; width: 46px; padding: 4px 0">{svg(I[k], 18, col)}{lab}</button>')
    return (f'<div style="position: absolute; left: 0; right: 0; bottom: 0; height: 58px; background: #FFFFFF; border-top: 1px solid {LINE}; '
            f'display: flex; justify-content: space-around; align-items: flex-start; padding: 6px 4px 0; box-sizing: border-box">{"".join(cells)}</div>')

def root(inner, h=563, bg="#FFFFFF"):
    return (f'<div style="position: relative; width: 260px; height: {h}px; overflow: hidden; background: {bg}; font-family: Inter, system-ui, sans-serif; '
            f'font-size: 11px; color: {INK}; box-sizing: border-box">{inner}</div>')

def h1(t, size=20): return f'<div style="{SER}; font-size: {size}px; line-height: 1.15; color: {INK}">{t}</div>'
def p(t, size=11, col=SUB): return f'<div style="font-size: {size}px; line-height: 1.4; color: {col}">{t}</div>'
def btn(t, icon=None, primary=True, full=True):
    st = f"background: {SAGE}; color: #FFFFFF; border: 1px solid {SAGE}" if primary else f"background: #FFFFFF; color: {INK}; border: 1px solid #C9D1C7"
    ic = svg(I[icon], 16, "#FFFFFF" if primary else INK) if icon else ""
    return (f'<button style="{st}; border-radius: 4px; padding: 11px 12px; font-size: 12px; font-weight: 700; display: flex; align-items: center; '
            f'gap: 8px; {"width: 100%" if full else ""}; font-family: Inter, system-ui, sans-serif; box-sizing: border-box">{ic}{t}</button>')
def card(inner, pad=10, gap=6): return f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 6px; {SH}; padding: {pad}px; display: flex; flex-direction: column; gap: {gap}px">{inner}</div>'
def chip(t, kind):
    c = {"grun": ("#E6EEE7", "#2F5A37"), "ocker": ("#F6E8CF", OCKT), "rot": ("#F4DEDE", RED), "grau": ("#EEF0ED", SUB)}[kind]
    return f'<span style="display: inline-block; padding: 2px 6px; border-radius: 3px; background: {c[0]}; color: {c[1]}; font-size: 9px; font-weight: 700; white-space: nowrap">{t}</span>'
def col(inner, gap=10, pad="16px 14px 70px"): return f'<div style="display: flex; flex-direction: column; gap: {gap}px; padding: {pad}">{inner}</div>'
def row(a, b="", gap=8, align="center"): return f'<div style="display: flex; align-items: {align}; gap: {gap}px">{a}{b}</div>'
def label(t): return f'<div style="font-size: 9px; font-weight: 700; letter-spacing: .6px; text-transform: uppercase; color: {SUB}">{t}</div>'

def spotrow(title, sub, ch, kind, w=44, last=False):
    return (f'<div style="display: flex; align-items: center; gap: 9px; padding: 8px 0; {"" if last else f"border-bottom: 1px solid {LINE}"}">'
            f'{wall(w, w)}<div style="flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px">'
            f'<div style="font-size: 11px; font-weight: 700">{title}</div><div style="font-size: 9.5px; color: {SUB}">{sub}</div></div>{chip(ch, kind)}</div>')

SPOTS = [("Schlafzimmer · Außenwandecke", "Kontrolle fällig seit 2 Tagen", "wächst", "rot"),
         ("Bad · Fuge an der Wanne", "seit 12.11. · 4 Fotos", "wird kleiner", "grun"),
         ("Küche · Fensterlaibung", "seit 28.11. · 2 Fotos", "unverändert", "grau")]

out = []
def add(screen, idx, name, html, h=563):
    out.append(f'<div class="mock" data-screen="{screen}" data-idx="{idx}" data-name="{name}" data-h="{h}">{html}</div>')

# ---------- 1 Startseite ----------
add(1, 1, "Zwei Knöpfe, Notiz", root(col(
    h1("Fleck entdeckt?", 22) + p("Fotografiere die Stelle oder wähle ein Foto. Du erfährst, was es sein kann, wie dringend es ist und was jetzt hilft.")
    + btn("Foto aufnehmen", "cam") + btn("Aus Fotos wählen", "img", False)
    + f'<div style="border: 1px solid #C9D1C7; border-radius: 4px; padding: 9px 10px; font-size: 10px; color: {SUB}">Notiz, freiwillig: Wo sitzt es, was ist vorher passiert?</div>'
    + label("Fällig") + card(spotrow("Schlafzimmer · Außenwandecke", "Kontrollfoto seit 2 Tagen fällig", "wächst", "rot", 40, True), 8)
    + p("Kein Gutachten. Fotos werden nur zur Auswertung gesendet.", 9)) + dock()))

add(1, 2, "Großes Fotofeld", root(col(
    h1("Was ist das an der Wand?", 20)
    + f'<button style="border: 1px dashed #A9B5A6; background: #F6F8F5; border-radius: 6px; height: 150px; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8px; width: 100%">'
      f'<div style="width: 46px; height: 46px; border-radius: 4px; background: {SAGE}; display: flex; align-items: center; justify-content: center">{svg(I["cam"], 24, "#FFFFFF", 2)}</div>'
      f'<div style="font-size: 12px; font-weight: 700; color: {INK}">Stelle fotografieren</div><div style="font-size: 10px; color: {SUB}">oder Foto aus der Mediathek wählen</div></button>'
    + label("So wird das Foto gut")
    + "".join(f'<div style="display: flex; gap: 8px; align-items: center"><div style="width: 18px; height: 18px; border-radius: 3px; background: #F6E8CF; color: {OCKT}; font-size: 10px; font-weight: 800; display: flex; align-items: center; justify-content: center">{n}</div><div style="font-size: 10.5px">{t}</div></div>'
              for n, t in [(1, "Bei Tageslicht, ohne Blitz"), (2, "Einmal aus 1–2 m Abstand"), (3, "Einmal nah, mit Münze daneben")])
    + card(row(svg(I["bell"], 16, OCKT), f'<div style="flex: 1; font-size: 10.5px"><b>1 Kontrollfoto fällig</b><br><span style="color: {SUB}">Schlafzimmer · Außenwandecke</span></div>' + svg(I["chev"], 14, SUB)), 9)
  ) + dock()))

add(1, 3, "Lage zuerst", root(col(
    f'<div style="font-size: 10px; color: {SUB}">Samstag, 13. Dezember</div>' + h1("3 Stellen im Blick", 20)
    + f'<div style="display: flex; gap: 6px">{chip("1 wächst", "rot")}{chip("1 wird kleiner", "grun")}{chip("1 unverändert", "grau")}</div>'
    + card(f'<div style="display: flex; justify-content: space-between; align-items: center"><div style="{SER}; font-size: 13px">Heute fällig</div>{chip("Kontrolle", "ocker")}</div>'
           + spotrow("Schlafzimmer · Außenwandecke", "letztes Foto am 29.11.", "wächst", "rot", 38, True) + btn("Kontrollfoto machen", "cam"))
    + f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px">{btn("Neue Stelle", "cam")}{btn("Aus Fotos", "img", False)}</div>'
    + card(row(svg(I["wind"], 16, SAGE), f'<div style="flex: 1; font-size: 10.5px"><b>Lüften heute: 2 von 4</b><br><span style="color: {SUB}">nächstes Mal um 14 Uhr, 5 Minuten</span></div>'), 9)
  ) + dock()))

# ---------- 2 Kernablauf ----------
thumbs = "".join(f'<div style="flex-shrink: 0">{wall(52, 52)}</div>' for _ in range(2)) + "".join(
    f'<div style="width: 52px; height: 52px; border: 1px dashed #A9B5A6; display: flex; align-items: center; justify-content: center; flex-shrink: 0">{svg(I["plus"], 16, SUB)}</div>' for _ in range(2))
add(2, 1, "Bis zu vier Fotos", root(
    wall(260, 300, extra=f'<button aria-label="Schließen" style="position: absolute; top: 10px; left: 10px; width: 30px; height: 30px; border: none; border-radius: 4px; background: rgba(255,255,255,.9); display: flex; align-items: center; justify-content: center">{svg(I["x"], 16)}</button>')
    + col(row(h1("Foto 2 von 4", 16), f'<div style="margin-left: auto">{chip("freiwillig mehr", "grau")}</div>')
          + p("Noch eins aus 1–2 m Abstand hilft, die Größe zu schätzen.")
          + f'<div style="display: flex; gap: 8px">{thumbs}</div>' + btn("Auswerten", "check"), 10, "12px 14px 14px")))

beam = (f'<div style="position: absolute; left: 0; right: 0; top: 118px; height: 3px; background: {OCK}"></div>'
        f'<div style="position: absolute; left: 0; right: 0; top: 0; height: 118px; background: rgba(79,125,87,.18)"></div>')
steps = "".join(f'<div style="display: flex; align-items: center; gap: 8px; font-size: 11px; color: {INK if d else SUB}">'
                f'<div style="width: 16px; height: 16px; border-radius: 3px; background: {SAGE if d else "#EEF0ED"}; display: flex; align-items: center; justify-content: center">{svg(I["ok"], 11, "#FFFFFF", 2.4) if d else ""}</div>{t}</div>'
                for t, d in [("Wandfläche erkannt", True), ("Fleck vermessen", True), ("Mögliche Ursachen", False), ("Dringlichkeit", False)])
add(2, 2, "Scan-Strahl mit Schritten", root(wall(260, 280, extra=beam) + col(h1("Wird geprüft …", 18) + steps
    + p("Dauert meist unter 20 Sekunden. Das Foto wird danach nicht gespeichert.", 10), 9, "14px 14px 14px")))

add(2, 3, "Ein Foto fehlt noch", root(col(
    f'<div style="display: flex; gap: 8px">{wall(110, 110)}<div style="width: 110px; height: 110px; border: 1px dashed {OCK}; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 4px; color: {OCKT}; font-size: 10px; font-weight: 700">{svg(I["plus"], 18, OCKT)}Abstand</div></div>'
    + h1("Bitte noch ein Foto", 18)
    + p("Auf dem Foto ist nur der Fleck zu sehen. Damit ich die Größe und den Ort einschätzen kann, brauche ich eins aus zwei Metern Abstand, mit Ecke oder Fenster im Bild.")
    + card(row(svg(I["info"], 15, SAGE), p("Dieser Versuch zählt nicht als Befund.", 10, INK)), 8)
    + btn("Foto aus Abstand aufnehmen", "cam") + btn("Trotzdem auswerten", None, False), 10, "18px 14px 14px")))

# ---------- 3 Menüleiste ----------
def barscreen(style, extra=""):
    return root(col(extra, 8, "12px 14px") + dock("check", style), 230)
mini = card(spotrow("Bad · Fuge an der Wanne", "seit 12.11.", "wird kleiner", "grun", 34, True), 8) + card(spotrow("Küche · Fensterlaibung", "seit 28.11.", "unverändert", "grau", 34, True), 8)
add(3, 1, "Symbole mit Wörtern", barscreen(1, mini), 230)
add(3, 2, "Nur Wörter, Strich", barscreen(2, mini), 230)
add(3, 3, "Hinterlegt", barscreen(3, mini), 230)

# ---------- 4 Verlauf ----------
add(4, 1, "Nach Räumen", root(col(
    h1("Verlauf", 22) + p("Jede Stelle sammelt ihre Fotos.")
    + label("Schlafzimmer") + card(spotrow(*SPOTS[0], 44, True), 6)
    + label("Bad") + card(spotrow(*SPOTS[1], 44, True), 6)
    + label("Küche") + card(spotrow(*SPOTS[2], 44, True), 6)
    + label("Erledigt") + p("Flur · Decke über der Tür, abgeschlossen am 02.11.", 10)) + dock("hist")))

seg = (f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); border: 1px solid {SAGE}; border-radius: 4px; overflow: hidden">'
       f'<button style="border: none; background: {SAGE}; color: #FFFFFF; font-size: 11px; font-weight: 700; padding: 7px">Offen (3)</button>'
       f'<button style="border: none; background: #FFFFFF; color: {INK}; font-size: 11px; font-weight: 600; padding: 7px">Erledigt (1)</button></div>')
add(4, 2, "Offen und erledigt", root(col(
    h1("Meine Stellen", 22) + seg
    + "".join(spotrow(*s, 50, i == 2) for i, s in enumerate(SPOTS))
    + btn("Bericht für Vermieter (PDF)", "doc", False)) + dock("hist")))

def tl(date, title, sub, kind, ch, last=False):
    return (f'<div style="display: flex; gap: 10px"><div style="display: flex; flex-direction: column; align-items: center; width: 12px">'
            f'<div style="width: 10px; height: 10px; border-radius: 2px; background: {SAGE}; margin-top: 3px"></div>'
            f'{"" if last else f"<div style=\"flex: 1; width: 2px; background: {LINE}\"></div>"}</div>'
            f'<div style="flex: 1; display: flex; flex-direction: column; gap: 3px; padding-bottom: 12px"><div style="font-size: 9.5px; color: {SUB}">{date}</div>'
            f'<div style="display: flex; gap: 8px; align-items: center">{wall(40, 40)}<div style="flex: 1"><div style="font-size: 11px; font-weight: 700">{title}</div><div style="font-size: 9.5px; color: {SUB}">{sub}</div></div>{chip(ch, kind)}</div></div></div>')
add(4, 3, "Zeitleiste aller Fotos", root(col(
    h1("Verlauf", 22) + p("Alle Prüfungen, neueste zuerst.")
    + tl("Heute", "Bad · Fuge an der Wanne", "Kontrolle · ca. 60 cm²", "grun", "kleiner")
    + tl("29.11.", "Schlafzimmer · Außenwandecke", "Kontrolle · ca. 310 cm²", "rot", "wächst")
    + tl("28.11.", "Küche · Fensterlaibung", "Erster Befund", "grau", "neu")
    + tl("12.11.", "Bad · Fuge an der Wanne", "Erster Befund · ca. 120 cm²", "ocker", "bald", True)) + dock("hist")))

# ---------- 5 Befund und Fortschritt ----------
def block(title, icon, body=None):
    head = (f'<div style="display: flex; align-items: center; gap: 8px">{svg(I[icon], 15, SAGE)}<div style="flex: 1; font-size: 11.5px; font-weight: 700">{title}</div>'
            f'{svg(I["up" if body else "down"], 14, SUB)}</div>')
    return card(head + (p(body, 10.5, INK) if body else ""), 9, 6)
add(5, 1, "Vier Blöcke", root(
    wall(260, 150) + col(
        h1("Wahrscheinlich Schimmel", 17) + f'<div style="display: flex; gap: 6px; align-items: center">{chip("Bald handeln", "ocker")}<span style="font-size: 9.5px; color: {SUB}">13.12. · Sicherheit: mittel</span></div>'
        + block("Was ich sehe", "check", "Dunkle, punktförmige Flecken in der Ecke an der Außenwand, ca. 120 cm² (etwa eine Postkarte).")
        + block("Wie dringend", "shield") + block("Größe und Ausbreitung", "drop") + block("Was jetzt tun", "ok")
        + p("Kann auch sein: Schmutz oder Ruß. Kein Gutachten.", 9.5), 7, "10px 12px 70px") + dock()))

amp = "".join(f'<div style="flex: 1; display: flex; flex-direction: column; gap: 3px; align-items: center"><div style="height: 6px; width: 100%; background: {c if on else "#EEF0ED"}"></div><div style="font-size: 8.5px; font-weight: {800 if on else 500}; color: {INK if on else SUB}">{t}</div></div>'
              for t, c, on in [("Beobachten", "#5E8F66", False), ("Bald handeln", OCK, True), ("Fachleute", RED, False)])
add(5, 2, "Stufe oben, zweite Erklärung", root(col(
    row(wall(70, 70), f'<div style="flex: 1; display: flex; flex-direction: column; gap: 4px">{h1("Schimmel, wahrscheinlich", 15)}<div style="font-size: 9.5px; color: {SUB}">Schlafzimmer · 13.12.</div></div>', 10, "flex-start")
    + f'<div style="display: flex; gap: 3px">{amp}</div>'
    + card(f'<div style="font-size: 11px; font-weight: 700">Kann auch sein</div>' + p("Kondenswasser-Rand ohne Schimmel. Unterschied: lässt sich trocken abwischen, kommt nicht wieder.", 10.5, INK), 9)
    + label("Was jetzt tun")
    + "".join(f'<div style="display: flex; gap: 8px; font-size: 10.5px"><b style="color: {SAGE}">{n}</b>{t}</div>' for n, t in [(1, "Heute: 3× täglich 5 Min. stoßlüften"), (2, "Schrank 10 cm von der Wand abrücken"), (3, "In 7 Tagen Kontrollfoto")])
    + btn("Ursache prüfen: 9 Fragen", "check") + p("Kein Gutachten, keine medizinische Beratung.", 9), 9, "14px 14px 70px") + dock()))

curve = (f'<svg width="232" height="70" viewBox="0 0 232 70" aria-hidden="true"><path d="M0 60 H232" stroke="{LINE}"></path>'
         f'<polyline points="8,18 70,26 132,40 194,52" fill="none" stroke="{SAGE}" stroke-width="2.2"></polyline>'
         + "".join(f'<rect x="{x-3}" y="{y-3}" width="6" height="6" fill="{SAGE}"></rect>' for x, y in [(8, 18), (70, 26), (132, 40), (194, 52)]) + '</svg>')
add(5, 3, "Vorher und jetzt", root(col(
    f'<div style="font-size: 10px; color: {SUB}">Bad · Fuge an der Wanne</div>' + h1("Wird kleiner", 20)
    + f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 6px"><div>{wall(113, 100)}<div style="font-size: 9.5px; margin-top: 3px; color: {SUB}">12.11. · ca. 120 cm²</div></div>'
      f'<div>{wall(113, 100, spots=((0.55, 0.45, 0.09, 0.5), (0.6, 0.5, 0.05, 0.6)))}<div style="font-size: 9.5px; margin-top: 3px; color: {SUB}">Heute · ca. 60 cm²</div></div></div>'
    + card(f'<div style="font-size: 10.5px; font-weight: 700">Fläche in cm²</div>' + curve, 9)
    + row(chip("−50 %", "grun"), p("Weiter so lüften. Nächste Kontrolle am 27.12.", 10, INK))
    + btn("Bericht für Vermieter (PDF)", "doc", False)) + dock("hist")))

# ---------- 6 Profil ----------
def setrow(icon, t, v, last=False):
    return (f'<div style="display: flex; align-items: center; gap: 9px; padding: 9px 0; {"" if last else f"border-bottom: 1px solid {LINE}"}">{svg(I[icon], 15, SAGE)}'
            f'<div style="flex: 1; font-size: 11px">{t}</div><div style="font-size: 10px; color: {SUB}">{v}</div>{svg(I["chev"], 12, SUB)}</div>')
add(6, 1, "Gruppierte Zeilen", root(col(
    h1("Profil", 22)
    + label("Zuhause") + card(setrow("home", "Wohnsituation", "Miete") + setrow("user", "Empfindliche Personen", "Kleinkind") + setrow("wind", "Personen im Haushalt", "3", True), 2, 0)
    + label("Erinnerungen") + card(setrow("bell", "Kontrollfotos", "an") + setrow("wind", "Lüften", "4× täglich", True), 2, 0)
    + label("Konto") + card(setrow("shield", "Abo", "2 Befunde gratis") + setrow("doc", "Datenschutz und Hinweise", "", True), 2, 0)
  ) + dock("user")))

add(6, 2, "Zahlen oben", root(col(
    h1("Dein Zuhause", 20)
    + f'<div style="display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 6px">'
    + "".join(f'<div style="border: 1px solid {LINE}; border-radius: 4px; padding: 8px 6px; display: flex; flex-direction: column; gap: 2px"><div style="{SER}; font-size: 18px">{n}</div><div style="font-size: 9px; color: {SUB}">{t}</div></div>'
              for n, t in [("3", "Stellen offen"), ("1", "erledigt"), ("12", "Tage gelüftet")]) + '</div>'
    + card(setrow("home", "Miete, 3 Personen", "ändern") + setrow("user", "Kleinkind im Haushalt", "") + setrow("bell", "Erinnerungen", "an", True), 2, 0)
    + card(f'<div style="{SER}; font-size: 13px">Wandklar Plus</div>' + p("Unbegrenzt prüfen, PDF-Bericht, Kurven. 7 Tage gratis, danach 29,99 € im Jahr.", 10) + btn("Ansehen", None, True), 10)
    + p("Kein Gutachten, keine medizinische oder Rechtsberatung.", 9)) + dock("user")))

add(6, 3, "Schlicht wie Einstellungen", root(col(
    h1("Einstellungen", 22)
    + "".join(setrow(i, t, v, k == 7) for k, (i, t, v) in enumerate([("home", "Wohnsituation", "Miete"), ("user", "Haushalt", "3 Personen"), ("shield", "Empfindliche Personen", "ja"), ("bell", "Kontrollfotos", "alle 14 Tage"), ("wind", "Lüftungsplan", "an"), ("doc", "Absender für Briefe", ""), ("info", "Hinweise und Datenschutz", ""), ("check", "Abo wiederherstellen", "")]))
    + p("Fotos werden nur zur Auswertung gesendet und nicht gespeichert.", 9)) + dock("user")))

# ---------- 7 Gesamtbild ----------
def overview(bg, headbg=None, headfg=INK, cardstyle="shadow"):
    head = (f'<div style="background: {headbg}; padding: 18px 14px 16px; display: flex; flex-direction: column; gap: 6px">'
            f'<div style="font-size: 10px; color: {headfg}; opacity: .85">Samstag, 13. Dezember</div><div style="{SER}; font-size: 20px; color: {headfg}">Fleck entdeckt?</div>'
            f'<div style="font-size: 10.5px; color: {headfg}; opacity: .9">Foto machen, Einschätzung in Sekunden.</div></div>') if headbg else ""
    def c(x):
        if cardstyle == "flat": return f'<div style="background: #FFFFFF; border: 1px solid {LINE}; border-radius: 4px; padding: 9px; display: flex; flex-direction: column; gap: 6px">{x}</div>'
        return card(x, 9)
    body = col(("" if headbg else h1("Fleck entdeckt?", 22) + p("Foto machen, Einschätzung in Sekunden."))
               + f'<div style="display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 8px">{btn("Foto", "cam")}{btn("Aus Fotos", "img", False)}</div>'
               + label("Meine Stellen") + c("".join(spotrow(*s, 36, i == 2) for i, s in enumerate(SPOTS)))
               + c(row(svg(I["wind"], 16, SAGE), f'<div style="flex: 1; font-size: 10.5px"><b>Lüften: 2 von 4</b><br><span style="color: {SUB}">nächstes Mal 14 Uhr</span></div>')), 9, "14px 14px 70px")
    return root(head + body + dock(), 563, bg)
add(7, 1, "Hell und ruhig", overview("#FFFFFF"))
add(7, 2, "Grüne Kopfzeile", overview("#FFFFFF", SAGE, "#FFFFFF"))
add(7, 3, "Foto der fälligen Stelle oben", root(wall(260, 170, extra=f'<div style="position: absolute; left: 12px; bottom: 12px; right: 12px; background: #FFFFFF; padding: 8px 10px; display: flex; align-items: center; gap: 8px"><div style="flex: 1"><div style="font-size: 9px; color: {SUB}">Heute fällig</div><div style="{SER}; font-size: 13px">Schlafzimmer · Außenwandecke</div></div>{chip("wächst", "rot")}</div>')
  + col(btn("Kontrollfoto machen", "cam") + btn("Neue Stelle prüfen", "img", False) + label("Weitere Stellen")
        + "".join(spotrow(*s, 36, i == 1) for i, s in enumerate(SPOTS[1:]))
        + f'<div style="background: #F6E8CF; padding: 9px 10px; display: flex; gap: 8px; align-items: center">{svg(I["wind"], 16, OCKT)}<div style="font-size: 10.5px; color: {OCKT}"><b>Lüften: 2 von 4</b> · nächstes Mal 14 Uhr</div></div>', 9, "12px 14px 70px") + dock()))

open("/tmp/claude-0/s/069819882641/scratchpad/wk/setA.html", "w").write("\n".join(out))
print(len(out))
