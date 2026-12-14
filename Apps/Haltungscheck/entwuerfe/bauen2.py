#!/usr/bin/env python3
"""Baut entwuerfe/auswahl.html (Grunddesign wählen + 7 Bildschirme x 5 Varianten), README-Abschnitte und empfehlung.json.

Neu ab 14.12.2026 (Regeln des Inhabers): Variante 1 je Bildschirm ist eine Nachzeichnung des Marktführers (nur Vergleich,
wird nie gebaut), Varianten 2-5 sind eigene Aufbauten, genau eine trägt „Empfehlung“. Alle Farben, Schriften und Ecken
kommen aus CSS-Variablen; ein Klick auf ein Grunddesign setzt body[data-theme] und färbt alle Bildschirme um.
Aufruf: python3 bauen2.py  (schreibt auswahl.html, empfehlung.json, README.md)
"""
import html, json, pathlib

D = pathlib.Path(__file__).parent
E = html.escape

# --------------------------------------------------------------------------------------------- Grunddesigns
GRUND = [
    dict(id="nacht", name="Wettkampfscheibe", art="dunkel · stark", schrift="Teko (Titel, alle Zahlen) + Archivo (Text)", ecken="knapp (3 px Karten und Knöpfe), Satz-Punkte als Scheiben",
         symbole="kräftig, eckig, eigene Scheiben-Punkte", empf=True,
         inspiration="Wettkampf-Hantelscheiben (Farbcode nach Gewicht: Gelb 15 kg, Rot 25 kg) und die Anzeigetafel der Kampfrichter beim Gewichtheben",
         v=dict(bg="#111214", sf="#1B1C20", sf2="#26282E", tx="#F2F2EF", mu="#A3A3A0", ln="#34363D", cb="#34363D",
                ac="#F5C400", act="#F5C400", onac="#0B0B0B", ac2="#E0262B", onac2="#FFFFFF", acs="#3A3110", acst="#FFD84D",
                hero="#F5C400", onhero="#0B0B0B", done="#2A2610", bar="#141518",
                fh="'Teko','Arial Narrow',sans-serif", fb="'Archivo',system-ui,sans-serif", hw="600", htt="uppercase", hls=".02em",
                r="3px", rb="3px", rf="3px", rc="2px", rdot="50%", bw="1px", sh="none",
                iw="2.4", icap="square", ijoin="miter", ifl="none"),
         satz="Übernommen vom Wettkampf: Farbe hat Bedeutung (Gelb = jetzt dran, Rot = Rekord) und Zahlen stehen groß wie auf der Anzeigetafel. Eigen: Graphit statt Bühnenschwarz, Satz-Punkte als kleine Scheiben, schmale Tafel-Ziffern; aus Armlänge und unter Studiolicht am besten lesbar.",
         grund="Beste Lesbarkeit beim schnellen Blick zwischen zwei Sätzen, Farbe mit Bedeutung statt Schmuck, und kein Mitbewerber nutzt Gelb/Rot auf Graphit (der Marktführer setzt auf Blau auf Weiß). Gegenprobe siehe bewertung.md."),
    dict(id="kraft", name="Trainingskarte", art="hell · Papier", schrift="Space Mono (Titel, Zahlen) + Instrument Sans (Text)", ecken="eckig (0 px), Karo-Linien, Stempel-Etiketten",
         symbole="Linie, wie mit Filzstift", empf=False,
         inspiration="Papier-Trainingskarte aus dem Karteikasten am Studio-Eingang, mit Leuchtmarker angestrichen",
         v=dict(bg="#FFFFFF", sf="#FFFFFF", sf2="#F4F0F6", tx="#151316", mu="#6A6470", ln="#E2DCE6", cb="#151316",
                ac="#C026D3", act="#A21CAF", onac="#FFFFFF", ac2="#151316", onac2="#FFFFFF", acs="#F7DBFA", acst="#A21CAF",
                hero="#151316", onhero="#FFFFFF", done="#FBE7FD", bar="#FFFFFF",
                fh="'Space Mono',ui-monospace,monospace", fb="'Instrument Sans',system-ui,sans-serif", hw="700", htt="none", hls="-.02em",
                r="0px", rb="0px", rf="0px", rc="0px", rdot="0px", bw="1.5px", sh="none",
                iw="2", icap="round", ijoin="round", ifl="none"),
         satz="Übernommen: Spalten wie auf der Karteikarte (Satz · kg · Wdh.). Eigen: Fuchsia als Leuchtmarker nur für das Wichtigste, Schreibmaschinen-Zahlen, harte Linien statt Karten. Sehr klar, im dunklen Studio aber hell."),
    dict(id="kreide", name="Kreidetafel", art="dunkel · handgemacht", schrift="Kalam (Titel) + Atkinson Hyperlegible (Text, Zahlen)", ecken="eckig (0 px), gestrichelte Kreidelinien",
         symbole="Linie, unregelmäßig", empf=False,
         inspiration="Kreidetafel mit dem Tagesplan im Box-Studio und Magnesia an den Händen",
         v=dict(bg="#22252A", sf="#2B2F35", sf2="#353A41", tx="#EDEDE6", mu="#A6A9A4", ln="#4A4F57", cb="#4A4F57",
                ac="#FF8A3D", act="#FF8A3D", onac="#1A1200", ac2="#F2F2EA", onac2="#22252A", acs="#4A3324", acst="#FFB27D",
                hero="#2B2F35", onhero="#EDEDE6", done="#3A332B", bar="#1D2024",
                fh="'Kalam',cursive", fb="'Atkinson Hyperlegible',system-ui,sans-serif", hw="700", htt="none", hls="0",
                r="0px", rb="0px", rf="0px", rc="0px", rdot="0px", bw="1.5px", sh="none",
                iw="2", icap="round", ijoin="round", ifl="none"),
         satz="Übernommen: die handgeschriebene Tafel des Tagesplans. Eigen: Orange als einzige Kreidefarbe, Zahlen in einer Schrift für schlechte Augen. Persönlich und eigen, Handschrift-Titel aber nicht in jeder Sprache gleich gut."),
    dict(id="gletscher", name="Gummiboden", art="dunkel · bunt gesprenkelt", schrift="Sofia Sans Extra Condensed (Titel, Zahlen) + Sofia Sans (Text)", ecken="weich-dick (12 px, 2 px Kanten wie Gummimatten)",
         symbole="gefüllt, rund", empf=False,
         inspiration="Gesprenkelter Gummiboden im Freihantelbereich",
         v=dict(bg="#2A2B2E", sf="#34363A", sf2="#3F4146", tx="#F5F3F0", mu="#B4B1AC", ln="#4B4D52", cb="#4B4D52",
                ac="#FF4F8B", act="#FF4F8B", onac="#1B0710", ac2="#FFD23F", onac2="#1B1400", acs="#4A2735", acst="#FF8DB3",
                hero="#FF4F8B", onhero="#1B0710", done="#45303A", bar="#24252A",
                fh="'Sofia Sans Extra Condensed','Arial Narrow',sans-serif", fb="'Sofia Sans',system-ui,sans-serif", hw="800", htt="uppercase", hls=".01em",
                r="12px", rb="12px", rf="10px", rc="8px", rdot="50%", bw="2px", sh="none",
                iw="2.2", icap="round", ijoin="round", ifl="color-mix(in srgb,currentColor 30%,transparent)"),
         satz="Übernommen: die Farbsprenkel des Studiobodens als kleine Punkte im Hintergrund. Eigen: Pink und Gelb als Sprenkelfarben, dicke Kanten. Lebendig, aber unruhiger als Platz 1."),
    dict(id="koralle", name="Vereinsheft", art="hell · klassisch", schrift="Zilla Slab (Titel, Zahlen) + Libre Franklin (Text)", ecken="2 px, Doppellinien, Rekorde als Siegel",
         symbole="Linie, mit Rahmen", empf=False,
         inspiration="Mitgliedsheft und Urkunde eines Sportvereins (Vereinsrot, Siegel, Doppellinien)",
         v=dict(bg="#FFFFFF", sf="#FFFFFF", sf2="#F5F1F1", tx="#1A1414", mu="#6B6060", ln="#E5DCDC", cb="#1A1414",
                ac="#D7002B", act="#B40024", onac="#FFFFFF", ac2="#1A1414", onac2="#FFFFFF", acs="#FCE0E5", acst="#B40024",
                hero="#D7002B", onhero="#FFFFFF", done="#FCE9EC", bar="#FFFFFF",
                fh="'Zilla Slab',Georgia,serif", fb="'Libre Franklin',system-ui,sans-serif", hw="700", htt="none", hls="-.01em",
                r="2px", rb="2px", rf="2px", rc="2px", rdot="50%", bw="1px", sh="none",
                iw="1.8", icap="butt", ijoin="miter", ifl="none"),
         satz="Übernommen: Vereinsrot, Siegel für Rekorde, Doppellinien wie auf einer Urkunde. Eigen: weiße Seite statt Creme, Slab-Ziffern. Vertraut und ehrlich, wirkt aber eher wie Verein als wie Studio."),
]
EMPF_GRUND = next(g for g in GRUND if g["empf"])


def theme_css():
    out = []
    for g in GRUND:
        decl = ";".join(f"--{k}:{v}" for k, v in g["v"].items())
        out.append(f'body[data-theme="{g["id"]}"],.t-{g["id"]}{{{decl}}}')
    # Marktführer-Nachzeichnung bleibt immer in dessen Aussehen (Blau auf Weiß, Systemschrift), damit der Abstand sichtbar wird.
    hv = dict(bg="#FFFFFF", sf="#FFFFFF", sf2="#F2F3F5", tx="#111827", mu="#6B7280", ln="#E5E7EB", cb="#E5E7EB",
              ac="#1E88E5", act="#1E88E5", onac="#FFFFFF", ac2="#1E88E5", onac2="#FFFFFF", acs="#E3F0FC", acst="#1565C0",
              hero="#1E88E5", onhero="#FFFFFF", done="#E8F5E9", bar="#FFFFFF",
              fh="-apple-system,'Helvetica Neue',Arial,sans-serif", fb="-apple-system,'Helvetica Neue',Arial,sans-serif", hw="700", htt="none", hls="0",
              r="10px", rb="10px", rf="8px", rc="8px", rdot="50%", bw="0px", sh="none", iw="1.8", icap="round", ijoin="round", ifl="none")
    out.append(".shot.t-hevy,.t-hevy{" + ";".join(f"--{k}:{v}" for k, v in hv.items()) + "}")
    return "\n".join(out)


# --------------------------------------------------------------------------------------------- Bausteine
ICONS = {
    "verlauf": '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    "training": '<path d="M2.5 9.5v5M5.5 6.5v11h2v-11zM16.5 6.5v11h2v-11zM21.5 9.5v5M7.5 12h9"/>',
    "ich": '<circle cx="12" cy="8" r="4"/><path d="M4 21c1-4.5 4-6.5 8-6.5s7 2 8 6.5z"/>',
    "home": '<path d="M3 11l9-7 9 7v10H3z"/><path d="M10 21v-6h4v6"/>',
    "plus": '<path d="M12 5v14M5 12h14"/>',
    "check": '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    "camera": '<path d="M3 8h4l2-3h6l2 3h4v12H3z"/><circle cx="12" cy="13.5" r="4"/>',
    "chart": '<path d="M5 20V11h3v9zM10.5 20V5h3v15zM16 20v-6h3v6z"/>',
    "folder": '<path d="M3 6h6l2 2.5h10V19H3z"/>',
    "gear": '<circle cx="12" cy="12" r="3.2"/><path d="M12 2.5v3M12 18.5v3M2.5 12h3M18.5 12h3M5.3 5.3l2.1 2.1M16.6 16.6l2.1 2.1M5.3 18.7l2.1-2.1M16.6 7.4l2.1-2.1"/>',
    "play": '<path d="M8 5l11 7-11 7z"/>',
    "timer": '<circle cx="12" cy="13.5" r="7.5"/><path d="M12 9.5v4l2.5 1.5M9.5 2.5h5"/>',
    "ruler": '<path d="M3 16.5L16.5 3 21 7.5 7.5 21z"/><path d="M7 12.5l2 2M10 9.5l2 2M13 6.5l2 2"/>',
    "cal": '<path d="M3.5 5.5h17v15h-17zM3.5 10h17M8 3v4.5M16 3v4.5"/>',
    "list": '<path d="M8 6h13M8 12h13M8 18h13M3.5 6h.5M3.5 12h.5M3.5 18h.5"/>',
    "heart": '<path d="M12 20s-8-5-8-11a4 4 0 0 1 8-1.5A4 4 0 0 1 20 9c0 6-8 11-8 11z"/>',
    "comment": '<path d="M4 5h16v11H10l-6 4z"/>',
    "share": '<path d="M12 3v12M7 8l5-5 5 5M5 14v6h14v-6"/>',
    "search": '<circle cx="11" cy="11" r="6.5"/><path d="M20 20l-4.3-4.3"/>',
    "bell": '<path d="M6 16.5V11a6 6 0 0 1 12 0v5.5l2 2H4zM10 21h4"/>',
    "trophy": '<path d="M8 4h8v6a4 4 0 0 1-8 0zM8 6H4.5v1.5A3.5 3.5 0 0 0 8 11M16 6h3.5v1.5A3.5 3.5 0 0 1 16 11M12 14v4M8 21h8"/>',
    "lock": '<path d="M5 11h14v10H5zM8 11V7.5a4 4 0 0 1 8 0V11"/>',
    "up": '<path d="M12 19V5M6 11l6-6 6 6"/>',
    "back": '<path d="M15 5l-7 7 7 7"/>',
    "down": '<path d="M5 9l7 7 7-7"/>',
    "more": '<path d="M5 12h.5M12 12h.5M19 12h.5"/>',
    "next": '<path d="M9 5l7 7-7 7"/>',
    "body": '<circle cx="12" cy="4.5" r="2.2"/><path d="M7 8h10l-1.5 6H8.5zM9 14l-1 7M15 14l1 7"/>',
    "book": '<path d="M4 4.5h7v15H4zM13 4.5h7v15h-7z"/>',
    "flame": '<path d="M12 21c-4 0-6.5-2.5-6.5-6 0-4 3.5-5.5 4-10 3 2 5 5 5 7.5 1-1 1.5-2 1.5-3.5 2 1.5 2.5 3.5 2.5 6 0 3.5-2.5 6-6.5 6z"/>',
}


def I(name, cls="", s=22):
    return f'<svg class="i {cls}" viewBox="0 0 24 24" width="{s}" height="{s}" aria-hidden="true">{ICONS[name]}</svg>'


OURS = [("Verlauf", "verlauf"), ("Training", "training"), ("Ich", "ich")]
HEVY = [("Start", "home"), ("Training", "training"), ("Profil", "ich")]


def tb(items, on, kind="cap"):
    a = []
    for n, (lab, ic) in enumerate(items):
        cl = "on" if n == on else ""
        if kind == "fab" and n == 1:
            a.append(f'<a class="fb {cl}"><span class="ib">{I("plus", s=30)}</span>{lab}</a>')
        else:
            a.append(f'<a class="{cl}"><span class="ib">{I(ic)}</span>{lab}</a>')
    return f'<nav class="tb {kind}">{"".join(a)}</nav>'


SB = ('<div class="sb"><span>9:41</span><span class="sbi"><i></i><i></i><i></i><i></i><u></u></span></div>')


def phone(body, tab="", top=""):
    return f'<div class="ph ui">{SB}{top}<div class="bd">{body}</div>{tab}</div>'


def kv(*pairs, cls=""):
    return f'<div class="kv {cls}">' + "".join(f'<div><span class="mu">{a}</span><b>{b}</b></div>' for a, b in pairs) + "</div>"


def setrow(n, prev, kg, wdh, done=False, big=False, hevy=False):
    ck = f'<span class="ck{" on" if done else ""}">{I("check", s=20)}</span>'
    cls = "sr" + (" dn" if done else "") + (" big" if big else "")
    fdc = "fd ph0" if not done else "fd"
    return f'<div class="{cls}"><span class="n">{n}</span><span class="pv">{prev}</span><span class="{fdc}">{kg}</span><span class="{fdc}">{wdh}</span>{ck}</div>'


def sethead(rpe=False):
    return '<div class="sr hd"><span class="n">Satz</span><span>Vorher</span><span class="c">kg</span><span class="c">Wdh.</span><span class="c">' + I("check", s=14) + "</span></div>"


def bars(vals, hi=None, h=100, labels=None):
    m = max(vals)
    out = "".join(f'<i class="{"o" if (hi is not None and k != hi) else ""}" style="height:{max(4, round(v / m * h))}px"></i>' for k, v in enumerate(vals))
    lab = ""
    if labels:
        lab = '<div class="bl">' + "".join(f"<span>{l}</span>" for l in labels) + "</div>"
    return f'<div class="bars" style="height:{h}px">{out}</div>{lab}'


def ring(frac, size=110, sw=12, txt="", sub=""):
    r = (size - sw) / 2
    c = 2 * 3.14159 * r
    return (f'<div class="rg" style="width:{size}px;height:{size}px"><svg viewBox="0 0 {size} {size}" width="{size}" height="{size}">'
            f'<circle cx="{size/2}" cy="{size/2}" r="{r}" fill="none" stroke="var(--sf2)" stroke-width="{sw}"/>'
            f'<circle cx="{size/2}" cy="{size/2}" r="{r}" fill="none" stroke="var(--ac)" stroke-width="{sw}" stroke-linecap="round" '
            f'stroke-dasharray="{c*frac:.1f} {c:.1f}" transform="rotate(-90 {size/2} {size/2})"/></svg>'
            f'<div class="rgt"><b class="num">{txt}</b><span class="mu">{sub}</span></div></div>')


def figure(stroke="var(--ac)", w=200, h=190, arc=True, label="92°", ghost=False):
    """Seitliche Strichfigur in der Kniebeuge (eigene Zeichnung)."""
    col = stroke
    a = (f'<path d="M106 128 A22 22 0 0 0 124 142" fill="none" stroke="#fff" stroke-width="3" stroke-dasharray="4 4"/>'
         f'<text x="96" y="154" fill="#fff" font-size="15" font-weight="700" font-family="system-ui">{label}</text>') if arc else ""
    return (f'<svg viewBox="0 0 200 190" width="{w}" height="{h}" aria-hidden="true">'
            f'<g stroke="{col}" stroke-width="7" stroke-linecap="round" fill="none" opacity="{0.45 if ghost else 1}">'
            f'<path d="M78 62 L66 112"/><path d="M66 112 L128 122"/><path d="M128 122 L112 172"/><path d="M112 172 L138 172"/>'
            f'<path d="M80 66 L122 84"/><path d="M58 58 L104 58"/></g>'
            f'<circle cx="84" cy="44" r="13" fill="{col}" opacity="{0.45 if ghost else 1}"/>'
            f'<g fill="#fff"><circle cx="66" cy="112" r="4.5"/><circle cx="128" cy="122" r="4.5"/><circle cx="112" cy="172" r="4.5"/></g>{a}</svg>')


def appicon(size=72):
    return (f'<div class="aic" style="width:{size}px;height:{size}px">'
            + figure(stroke="var(--onac)", w=size - 10, h=size - 10, arc=False) + "</div>")


def body_svg(back=False):
    hi = "var(--ac)"
    lo = "var(--sf2)"
    chest = lo if back else hi
    backc = hi if back else lo
    return (f'<svg viewBox="0 0 80 150" width="80" height="150" aria-hidden="true"><circle cx="40" cy="14" r="10" fill="{lo}"/>'
            f'<rect x="24" y="28" width="32" height="22" rx="6" fill="{chest if not back else backc}"/>'
            f'<rect x="26" y="50" width="28" height="24" rx="5" fill="{lo}"/>'
            f'<rect x="10" y="30" width="11" height="44" rx="5" fill="{lo}"/><rect x="59" y="30" width="11" height="44" rx="5" fill="{lo}"/>'
            f'<rect x="25" y="76" width="13" height="40" rx="6" fill="{hi}"/><rect x="42" y="76" width="13" height="40" rx="6" fill="{hi}"/>'
            f'<rect x="26" y="118" width="11" height="28" rx="5" fill="{lo}"/><rect x="43" y="118" width="11" height="28" rx="5" fill="{lo}"/></svg>')


def radar():
    import math
    pts = lambda rs: " ".join(f"{90+r*math.sin(k*math.pi/3):.1f},{90-r*math.cos(k*math.pi/3):.1f}" for k, r in enumerate(rs))
    grid = "".join(f'<polygon points="{pts([s]*6)}" fill="none" stroke="var(--ln)" stroke-width="1.5"/>' for s in (25, 50, 75))
    labs = ["Brust", "Rücken", "Arme", "Beine", "Schultern", "Rumpf"]
    t = "".join(f'<text x="{90+88*math.sin(k*math.pi/3):.0f}" y="{94-82*math.cos(k*math.pi/3):.0f}" text-anchor="middle" font-size="11" fill="var(--mu)">{l}</text>' for k, l in enumerate(labs))
    return (f'<svg viewBox="0 0 180 180" width="190" height="170" aria-hidden="true">{grid}'
            f'<polygon points="{pts([60,50,38,72,40,28])}" fill="var(--acs)" stroke="var(--ac)" stroke-width="2.5"/>{t}</svg>')


def line_chart(vals, w=330, h=110, area=False):
    m, n = max(vals), len(vals)
    lo = min(vals) * 0.85
    p = [(i * w / (n - 1), h - 8 - (v - lo) / (m - lo) * (h - 20)) for i, v in enumerate(vals)]
    d = "M" + " L".join(f"{x:.0f} {y:.0f}" for x, y in p)
    ar = f'<path d="{d} L{w} {h} L0 {h}Z" fill="var(--acs)"/>' if area else ""
    dots = "".join(f'<circle cx="{x:.0f}" cy="{y:.0f}" r="4" fill="var(--ac)"/>' for x, y in p) if not area else ""
    return f'<svg viewBox="0 0 {w} {h}" width="100%" height="{h}" preserveAspectRatio="none" aria-hidden="true">{ar}<path d="{d}" fill="none" stroke="var(--ac)" stroke-width="3"/>{dots}</svg>'


def barbell(done, goal, w=200, h=58, fg="currentColor"):
    """Eigenes Diagramm: Wochenziel als Hantelstange, je Training eine Scheibe (voll = erledigt, Umriss = offen)."""
    cx = w / 2; parts = [f'<rect x="4" y="{h/2-2.5}" width="{w-8}" height="5" fill="{fg}" opacity=".55"/>',
                         f'<rect x="{cx-14}" y="{h/2-5}" width="28" height="10" fill="{fg}" opacity=".35"/>']
    per = (goal + 1) // 2
    for side in (-1, 1):
        parts.append(f'<rect x="{cx+side*20-(4 if side<0 else 0)}" y="{h/2-9}" width="4" height="18" fill="{fg}"/>')
        for k in range(per):
            idx = k * 2 + (0 if side < 0 else 1)
            if idx >= goal: continue
            x = cx + side * (30 + k * 15) - (12 if side < 0 else 0)
            hh = h - 6 - k * 6
            if idx < done:
                parts.append(f'<rect x="{x}" y="{(h-hh)/2}" width="12" height="{hh}" rx="2" fill="{fg}"/>')
            else:
                parts.append(f'<rect x="{x+1}" y="{(h-hh)/2+1}" width="10" height="{hh-2}" rx="2" fill="none" stroke="{fg}" stroke-width="2" stroke-dasharray="3 2"/>')
    return f'<svg class="bb" viewBox="0 0 {w} {h}" width="{w}" height="{h}" aria-label="{done} von {goal} Trainings diese Woche">{"".join(parts)}</svg>'


def tiles(items, cols=2, h=96):
    return f'<div class="tg" style="grid-template-columns:repeat({cols},1fr)">' + "".join(
        f'<div class="tl" style="min-height:{h}px"><span class="ib2">{I(ic)}</span><b>{t}</b>{f"<span class=mu>{s}</span>" if s else ""}</div>' for t, ic, s in items) + "</div>"


def lst(rows):
    return '<div class="lst">' + "".join(rows) + "</div>"


def lrow(ic, t, right="", sub=""):
    ibx = f'<span class="ib2">{I(ic)}</span>' if ic else ""
    s = f'<span class="mu">{sub}</span>' if sub else ""
    return f'<div>{ibx}<span class="sp col0"><b>{t}</b>{s}</span>{right}<span class="chev">{I("next", s=16)}</span></div>'


def flow(steps):
    out = []
    for n, (t, sub, taps, hl) in enumerate(steps, 1):
        tp = f'<span class="ch{" gr" if not hl else ""}">{taps}</span>' if taps else ""
        out.append(f'<div class="fs{" hl" if hl else ""}"><span class="fn">{n}</span><span class="sp col0"><b>{t}</b>'
                   f'{f"<span class=mu>{sub}</span>" if sub else ""}</span>{tp}</div>')
    return '<div class="fl">' + "".join(out) + "</div>"


def tabstrip(names, on):
    return '<div class="tsp">' + "".join(f'<span class="{"on" if k == on else ""}">{n}</span>' for k, n in enumerate(names)) + "</div>"


def seg(names, on, kind="seg"):
    return f'<div class="{kind}">' + "".join(f'<span class="{"on" if k == on else ""}">{n}</span>' for k, n in enumerate(names)) + "</div>"


def hdr_back(title, sub="", right=""):
    return (f'<div class="r"><span class="ac">{I("back")}</span><span class="mu">{sub}</span><span class="sp"></span>{right}</div>'
            f'<div class="h1">{title}</div>')


# --------------------------------------------------------------------------------------------- 1 Verlauf
def s1v1():
    feed = ('<div class="cd col">'
            '<div class="r"><span class="av">MK</span><span class="col0"><b>Mara K.</b><span class="mu">vor 3 Std.</span></span><span class="sp"></span><span class="mu">' + I("more") + '</span></div>'
            '<div class="h2">Oberkörper Montag</div>'
            + kv(("Zeit", "1 Std 4 Min"), ("Volumen", "7.120 kg"), ("Rekorde", '<span class="ac">2</span>')) +
            '<div class="exl"><div><span class="th"></span>4 Sätze Bankdrücken (Langhantel)</div><div><span class="th"></span>3 Sätze Schrägbankdrücken</div>'
            '<div><span class="th"></span>3 Sätze Fliegende am Seilzug</div><span class="mu">3 weitere Übungen ansehen</span></div>'
            '<div class="hr"></div><div class="r soc">' + I("heart") + '<span>12</span>' + I("comment") + '<span>3</span><span class="sp"></span>' + I("share") + '</div></div>')
    sug = '<div class="r" style="gap:8px">' + "".join(
        f'<div class="cd mini"><span class="av">{a}</span><b>{n}</b><span class="bt xs">Folgen</span></div>' for a, n in (("JL", "Jonas L."), ("SB", "Sara B."), ("TK", "Tim K."))) + "</div>"
    body = ('<div class="r"><span class="h2">Folge ich</span>' + I("down", s=18) + '<span class="sp"></span>' + I("search") + I("bell") + '</div>'
            + feed + '<div class="lb">Vorgeschlagene Sportler</div>' + sug +
            '<div class="cd col"><div class="r"><span class="av">JL</span><span class="col0"><b>Jonas L.</b><span class="mu">gestern</span></span></div><div class="h2">Beine schwer</div></div>')
    return phone(body, tb(HEVY, 0, "plain"))


def days(done, today):
    return '<div class="days">' + "".join(
        f'<span class="{"f" if k in done else ""}{" t" if k == today else ""}">{d}</span>' for k, d in enumerate("Mo Di Mi Do Fr Sa So".split())) + "</div>"


def wcard(title, date, dur, vol, rec, ex):
    exs = "".join(f'<div><span>{a}</span><span class="mu">{b}</span></div>' for a, b in ex)
    return (f'<div class="cd col"><div class="r"><span class="h2">{title}</span><span class="sp"></span><span class="mu">{date}</span></div>'
            + kv(("Dauer", dur), ("Volumen", vol), ("Rekorde", rec)) + f'<div class="exr">{exs}</div></div>')


def s1v2():
    body = ('<div class="h1">Verlauf</div>'
            '<div class="cd col"><div class="r"><b class="h3">3 Wochen in Folge</b><span class="sp"></span><span class="ch">Woche 51</span></div>' + days({0, 5}, 0) + '</div>'
            + wcard("Push A", "Mo, 14.12.", "58 Min", "6.240 kg", '<span class="ac">2</span>', [("Bankdrücken", "4 × 8 · 80 kg"), ("Schulterdrücken", "3 × 10 · 40 kg"), ("Seitheben", "3 × 12 · 10 kg")])
            + wcard("Beine", "Sa, 12.12.", "64 Min", "9.880 kg", '<span class="ac">1</span>', [("Kniebeuge", "5 × 5 · 100 kg"), ("Rum. Kreuzheben", "3 × 8 · 90 kg")]))
    return phone(body, tb(OURS, 0, "cap"))


def tlrow(dw, d, t, meta, chips=""):
    return (f'<div class="tlr"><span class="dc"><span class="mu">{dw}</span><b class="num">{d}</b></span>'
            f'<span class="col0 sp"><b class="h3">{t}</b><span class="mu">{meta}</span>{chips}</span><span class="chev">{I("next", s=16)}</span></div>')


def s1v3():
    wk = "".join(f'<i style="height:{h}px"></i>' for h in (10, 14, 12, 18, 14, 20, 16, 22, 18, 24, 20, 14))
    band = ('<div class="band"><div class="r"><b class="num" style="font-size:66px;line-height:.85">7</b>'
            '<span class="col0"><b style="font-size:18px">Wochen in Folge</b><span style="opacity:.8;font-size:13px">diese Woche 2 von 3 Trainings</span></span>'
            f'<span class="sp"></span>{barbell(2, 3, 120, 52)}</div><div class="bdv"></div>'
            '<div class="r"><span class="col0"><span style="opacity:.8;font-size:12px;font-weight:700;letter-spacing:.06em">ALS NÄCHSTES</span>'
            '<b style="font-size:18px">Pull A · 5 Übungen</b></span><span class="sp"></span><span class="bt sm inv">' + I("play", "f", 16) + ' Starten</span></div></div>')
    rows = (tlrow("MO", "14", "Push A", "58 Min · 6.240 kg · 18 Sätze", '<span class="r g6"><span class="ch k2">' + I("trophy", s=13) + ' 2 Rekorde</span></span>')
            + tlrow("SA", "12", "Beine", "64 Min · 9.880 kg · 16 Sätze", '<span class="r g6"><span class="ch k2">' + I("trophy", s=13) + ' Kniebeuge 100 kg</span></span>')
            + tlrow("DO", "10", "Pull A", "52 Min · 5.410 kg · 17 Sätze")
            + tlrow("MO", "7", "Push A", "55 Min · 6.020 kg · 18 Sätze")
            + tlrow("SA", "5", "Beine", "61 Min · 9.400 kg · 16 Sätze"))
    body = '<div class="h1">Verlauf</div>' + band + '<div class="lb">Dezember</div><div class="tln">' + rows + "</div>"
    return phone(body, tb(OURS, 0, "ln"))


def s1v4():
    cells = '<span class="w">Mo</span><span class="w">Di</span><span class="w">Mi</span><span class="w">Do</span><span class="w">Fr</span><span class="w">Sa</span><span class="w">So</span><span></span>'
    for d in range(1, 32):
        c = "f" if d in (1, 3, 5, 7, 10, 12, 14) else ""
        if d == 14: c += " t"
        if d > 14: c += " e"
        cells += f'<span class="c {c}">{d}</span>'
    body = ('<div class="r"><span class="h1">Verlauf</span><span class="sp"></span><span class="ch gr">' + I("list", s=14) + ' Liste</span></div>'
            '<div class="cd"><div class="r" style="margin-bottom:8px"><b class="h2">Dezember 2026</b><span class="sp"></span><span class="ac">' + I("back", s=18) + I("next", s=18) + '</span></div>'
            f'<div class="cg">{cells}</div></div>'
            '<div class="lb">Woche 51 · 1 Training</div>' + lst([lrow("", "Push A", '<span class="mu">6.240 kg</span>', "Mo, 14.12. · 58 Min")])
            + '<div class="lb">Woche 50 · 3 Trainings</div>' + lst([lrow("", "Beine", '<span class="mu">9.880 kg</span>', "Sa, 12.12. · 64 Min"),
                                                                    lrow("", "Pull A", '<span class="mu">5.410 kg</span>', "Do, 10.12. · 52 Min")]))
    return phone(body, tb(OURS, 0, "cap"))


def s1v5():
    t3 = ('<div class="tg" style="grid-template-columns:repeat(3,1fr)">'
          '<div class="tl"><span class="mu">Trainings</span><b class="num" style="font-size:30px">2/3</b><span class="mu">Ziel: 3</span></div>'
          '<div class="tl"><span class="mu">Volumen</span><b class="num" style="font-size:30px">16,1 t</b><span class="ac" style="font-size:12px;font-weight:700">+8 %</span></div>'
          '<div class="tl"><span class="mu">Rekorde</span><b class="num" style="font-size:30px">3</b><span class="mu">neu</span></div></div>')
    body = ('<div class="h1">Verlauf</div><div class="lb">Diese Woche</div>' + t3 + '<div class="lb">Neue Rekorde</div>'
            + lst([lrow("trophy", "Kniebeuge 100 kg × 5", "", "Sa, 12.12. · schwerstes Gewicht"),
                   lrow("trophy", "Bankdrücken ~101 kg", "", "Mo, 14.12. · geschätztes 1-Wdh.-Max"),
                   lrow("trophy", "Klimmzüge 10 Wdh.", "", "Do, 10.12. · meiste Wiederholungen")])
            + '<div class="lb">Letztes Training</div>'
            + wcard("Push A", "Mo, 14.12.", "58 Min", "6.240 kg", "2", [("Bankdrücken", "4 × 8 · 80 kg"), ("Schulterdrücken", "3 × 10 · 40 kg")]))
    return phone(body, tb(OURS, 0, "cap"))


# --------------------------------------------------------------------------------------------- 2 Training eintragen
def restbar(big=False):
    return ('<div class="rest' + (" big" if big else "") + '"><div class="pg"><i style="width:58%"></i></div><div class="r">'
            '<span class="num" style="font-size:' + ("30" if big else "22") + 'px">1:24</span><span class="mu">Pause</span><span class="sp"></span>'
            '<span class="bt gr ' + ("sm" if big else "xs") + '">−15</span><span class="bt gr ' + ("sm" if big else "xs") + '">+15</span>'
            '<span class="bt s2 ' + ("sm" if big else "xs") + '">Weiter</span></div></div>')


def s2v1():
    top = ('<div class="r tp">' + I("down") + '<b>Training protokollieren</b><span class="sp"></span>' + I("timer") + '<span class="bt xs">Beenden</span></div>'
           '<div class="tpk">' + kv(("Dauer", "24 Min 10 s"), ("Volumen", "3.120 kg"), ("Sätze", "6")) + '</div>')
    body = ('<div class="r"><span class="th"></span><b class="h3 ac">Bankdrücken (Langhantel)</b><span class="sp"></span>' + I("more") + '</div>'
            '<span class="mu">Notiz hinzufügen …</span><div class="r ac" style="font-size:14px;font-weight:600">' + I("timer", s=18) + ' Pausen-Uhr: 2 Min 0 s</div>'
            + sethead() + setrow(1, "80 kg × 8", "80", "8", True) + setrow(2, "80 kg × 8", "80", "8", True) + setrow(3, "80 kg × 7", "80", "7") + setrow(4, "75 kg × 8", "75", "8")
            + '<div class="bt gr sm">' + I("plus", s=18) + ' Satz hinzufügen</div>'
            '<div class="r"><span class="th"></span><b class="h3 ac">Schulterdrücken (Kurzhantel)</b><span class="sp"></span>' + I("more") + '</div>'
            + sethead() + setrow(1, "20 kg × 10", "20", "10")
            + '<div class="bt">' + I("plus", s=18) + ' Übung hinzufügen</div>'
            '<div class="two"><span class="bt gr sm">Einstellungen</span><span class="bt gr sm" style="color:#DC2626">Verwerfen</span></div>')
    return phone(body, restbar(), top)


def steig(text, why):
    return f'<div class="hint">{I("up", s=20)}<span class="col0"><b>{text}</b><span class="mu">{why}</span></span></div>'


def s2v2():
    top = ('<div class="r tp"><span class="col0"><b class="num" style="font-size:28px">24:10</b><span class="mu">Push A</span></span><span class="sp"></span><span class="bt sm">Beenden</span></div>'
           '<div class="tpk">' + kv(("Volumen", "3.120 kg"), ("Sätze", "6 von 14"), ("Übung", "2 von 5")) + "</div>")
    body = ('<div class="cd col"><div class="r"><b class="h2">Bankdrücken</b><span class="sp"></span><span class="ch">' + I("timer", s=13) + ' 2:00</span></div>'
            + sethead() + setrow(1, "80 × 8", "80", "8", True, True) + setrow(2, "80 × 8", "80", "8", True, True) + setrow(3, "80 × 8", "80", "8", True, True) + setrow(4, "80 × 8", "80", "8", True, True)
            + steig("Nächstes Mal 82,5 kg versuchen", "Alle 4 Sätze mit 8 Wdh. geschafft (Ziel 8).") + '</div>'
            '<div class="cd col"><div class="r"><b class="h2">Schulterdrücken</b><span class="sp"></span><span class="ch gr">0 von 3</span></div>'
            + sethead() + setrow(1, "40 × 10", "40", "10", False, True) + "</div>")
    return phone(body, restbar(), top)


def stepper(lab, val):
    return (f'<div class="col0" style="flex:1;gap:4px"><span class="lb">{lab}</span><div class="stp"><span class="m">−</span>'
            f'<b class="num v">{val}</b><span class="m">+</span></div></div>')


def collapsed(ic, t, right, cls=""):
    return f'<div class="cl {cls}">{ic}<b>{t}</b><span class="sp"></span><span class="mu">{right}</span></div>'


def s2v3():
    top = ('<div class="r tp"><span class="col0"><span class="lb">Push A</span><b class="num" style="font-size:30px">24:10</b></span><span class="sp"></span>'
           '<span class="mu" style="margin-right:6px">3.120 kg</span><span class="bt sm">Beenden</span></div>')
    sd = '<div class="sdots"><i class="d"></i><i class="d"></i><i class="c"></i><i></i></div>'
    focus = ('<div class="cd col fc"><div class="r"><b class="h2" style="font-size:24px">Bankdrücken</b><span class="sp"></span><span class="ch">Satz 3 von 4</span></div>' + sd +
             '<div class="pvc">Letztes Mal <b>80 kg × 8</b><span class="sp"></span><b class="ac">übernehmen</b></div>'
             '<div class="r" style="gap:10px;align-items:stretch">' + stepper("kg", "80") + stepper("Wdh.", "8") + '</div>'
             '<div class="bt" style="height:62px;font-size:20px">' + I("check", s=24) + ' Satz erledigt</div>'
             + steig("Steigern? Noch offen", "Satz 1 und 2: je 8 Wdh. Schaffst du Satz 3 und 4 auch, schlagen wir 82,5 kg vor.") + '</div>')
    body = (collapsed(f'<span class="ck on">{I("check", s=16)}</span>', "Kniebeuge", "5 von 5 Sätzen", "dn")
            + focus
            + collapsed('<span class="nb">3</span>', "Schulterdrücken", "3 Sätze · 40 kg")
            + collapsed('<span class="nb">4</span>', "Seitheben", "3 Sätze · 10 kg")
            + '<div class="cl dash">' + I("plus", s=18) + '<b>Übung hinzufügen</b></div>')
    return phone(body, restbar(True), top)


def s2v4():
    top = ('<div class="r tp"><span class="mu">Push A · 24:10</span><span class="sp"></span><span class="bt xs">Beenden</span></div>')
    body = ('<div class="ctr">' + ring(0.58, 190, 16, "1:24", "Pause") + '</div>'
            '<div class="r" style="justify-content:center;gap:10px"><span class="bt gr sm">−15 s</span><span class="bt gr sm">+15 s</span><span class="bt s2 sm">Überspringen</span></div>'
            '<div class="cd col"><div class="r"><b class="h2">Bankdrücken</b><span class="sp"></span><span class="mu">Satz 3 von 4</span></div>'
            + sethead() + setrow(1, "80 × 8", "80", "8", True) + setrow(2, "80 × 8", "80", "8", True) + setrow(3, "80 × 8", "80", "8") + setrow(4, "80 × 8", "80", "8") + '</div>'
            '<div class="cd r"><span class="ib2">' + I("next") + '</span><span class="col0 sp"><span class="mu">Danach</span><b>Schulterdrücken · 3 × 10 · 40 kg</b></span></div>')
    return phone(body, "", top)


def s2v5():
    top = ('<div class="r tp">' + I("down") + '<span class="mu">Übung 2 von 5</span><span class="sp"></span><span class="bt xs">Beenden</span></div>')
    big = lambda lab, v: (f'<div class="col0 ctr" style="gap:2px"><span class="lb">{lab}</span><div class="r" style="gap:18px;justify-content:center">'
                          f'<span class="m2">−</span><b class="num" style="font-size:92px;line-height:1">{v}</b><span class="m2">+</span></div></div>')
    body = ('<div class="edots"><i class="d"></i><i class="c"></i><i></i><i></i><i></i></div>'
            '<div class="ctr col0" style="gap:6px"><div class="h1" style="text-align:center">Bankdrücken</div><span class="ch">Satz 3 von 4</span></div>'
            + big("kg", "80") + big("Wdh.", "8") +
            '<div class="ctr mu">Letztes Mal 80 kg × 8</div>'
            '<div class="bt" style="height:76px;font-size:22px">' + I("check", s=28) + ' Satz erledigt</div>'
            '<div class="ctr mu">‹ wischen für andere Übungen ›</div>')
    return phone(body, "", top)


# --------------------------------------------------------------------------------------------- 3 Reiter Training + Leiste
def rcard(t, ex):
    return (f'<div class="cd col"><div class="r"><b class="h3">{t}</b><span class="sp"></span>{I("more")}</div>'
            f'<span class="mu">{ex}</span><div class="bt sm">Routine starten</div></div>')


def s3v1():
    body = ('<div class="h1">Training</div><div class="lb">Schnellstart</div>'
            '<div class="bt gr">' + I("plus", s=20) + ' Leeres Training starten</div>'
            '<div class="r"><b class="h2">Routinen</b><span class="sp"></span>' + I("folder") + '</div>'
            '<div class="two"><span class="bt gr sm">' + I("list", s=18) + ' Neue Routine</span><span class="bt gr sm">' + I("search", s=18) + ' Entdecken</span></div>'
            '<div class="r mu">' + I("down", s=16) + ' Meine Routinen (3)</div>'
            + rcard("Push A", "Bankdrücken, Schulterdrücken, Seitheben, Trizepsdrücken")
            + rcard("Pull A", "Klimmzüge, Rudern, Facepulls, Bizepscurls")
            + rcard("Beine", "Kniebeuge, Rum. Kreuzheben, Beinpresse"))
    return phone(body, tb(HEVY, 1, "plain"))


def s3v2():
    fold = ('<div class="tg"><div class="tl"><span class="ib2">' + I("folder") + '</span><b>Push / Pull</b><span class="mu">2 Routinen</span></div>'
            '<div class="tl"><span class="ib2">' + I("folder") + '</span><b>Ganzkörper</b><span class="mu">3 Routinen</span></div></div>')
    plans = ('<div class="tg" style="grid-template-columns:repeat(3,1fr)">' + "".join(
        f'<div class="tl sm"><b>{a}</b><span class="mu">{b}</span></div>' for a, b in (("Ganzkörper", "2 Tage"), ("Ober/Unter", "4 Tage"), ("Push Pull Beine", "3 Tage"))) + "</div>")
    body = ('<div class="h1">Training</div><div class="bt">' + I("plus", s=20) + ' Leeres Training</div>'
            '<div class="r"><span class="lb">Meine Ordner</span><span class="sp"></span><b class="ac" style="font-size:14px">Neu</b></div>' + fold
            + '<div class="lb">Zuletzt benutzt</div>'
            + lst([lrow("", "Push A", '<span class="ch">Starten</span>', "zuletzt vor 4 Tagen"), lrow("", "Beine", '<span class="ch">Starten</span>', "zuletzt vor 2 Tagen")])
            + '<div class="lb">Einsteiger-Pläne</div>' + plans)
    return phone(body, tb(OURS, 1, "plain"))


def s3v3():
    hero = ('<div class="band col ol"><span style="font-size:12px;font-weight:700;letter-spacing:.06em;opacity:.85">ALS NÄCHSTES · 2 VON 3 IN PUSH/PULL</span>'
            '<b class="num" style="font-size:34px;line-height:1">Pull A</b><span style="opacity:.85;font-size:14px">5 Übungen · ca. 55 Min · zuletzt vor 4 Tagen</span>'
            '<div class="bt" style="margin-top:4px">' + I("play", "f", 20) + ' Starten</div></div>')
    two = ('<div class="r g6 lnk"><span class="lk">' + I("plus", s=18) + ' Leeres Training</span><span class="sp"></span>'
           '<span class="lk">' + I("camera", s=18) + ' Technik prüfen</span></div>')
    pl = lambda: f'<span class="pl">{I("play", "f", 14)}</span>'
    body = ('<div class="h1">Training</div>' + hero + two
            + '<div class="r"><span class="lb">Routinen</span><span class="sp"></span><b class="ac" style="font-size:14px">+ Neu</b></div>'
            + '<div class="lst">' + "".join(f'<div><span class="col0 sp"><b>{a}</b><span class="mu">{b}</span></span>{pl()}</div>' for a, b in
                                            (("Push A", "6 Übungen · vor 2 Tagen"), ("Beine", "5 Übungen · vor 2 Tagen"))) +
            f'<div><span class="col0 sp"><b>Ganzkörper</b><span class="mu">Ordner · 3 Routinen</span></span><span class="chev">{I("next", s=16)}</span></div></div>'
            + '<div class="lb">Einsteiger-Pläne</div><div class="r g6"><span class="ch gr">Ganzkörper 2×</span><span class="ch gr">Ober/Unter</span><span class="ch gr">Push Pull Beine</span></div>')
    return phone(body, tb(OURS, 1, "ln"))


def s3v4():
    big = lambda t, ic, s, st="": f'<div class="tl big" style="{st}"><span class="ib2">{I(ic, s=26)}</span><b>{t}</b><span class="mu">{s}</span></div>'
    body = ('<div class="h1">Training</div><div class="tg">'
            + big("Leeres Training", "plus", "sofort los", "background:var(--ac);color:var(--onac)")
            + big("Routine wählen", "list", "5 gespeichert")
            + big("Einsteiger-Plan", "book", "6 fertige Pläne")
            + big("Technik prüfen", "camera", "Foto oder Video", "background:var(--ac2);color:var(--onac2)") + '</div>'
            '<div class="lb">Zuletzt</div>' + lst([lrow("", "Push A", "", "Mo, 14.12. · 58 Min"), lrow("", "Beine", "", "Sa, 12.12. · 64 Min")]))
    return phone(body, tb(OURS, 1, "ln"))


def s3v5():
    body = ('<div class="dim"></div><div class="sheet"><span class="grab"></span><div class="h1" style="font-size:26px">Training starten</div>'
            '<div class="bt">' + I("plus", s=20) + ' Leeres Training</div><div class="lb">Routinen</div>'
            + lst([lrow("play", "Pull A", "", "als Nächstes"), lrow("play", "Push A", "", "6 Übungen"), lrow("play", "Beine", "", "5 Übungen"),
                   lrow("book", "Einsteiger-Pläne", "", "6 fertige Pläne")]) + '</div>')
    items = [("Verlauf", "verlauf"), ("Start", "plus"), ("Ich", "ich")]
    return phone(body, tb(items, 1, "fab"))


# --------------------------------------------------------------------------------------------- 4 Übung + Technik
def photo(h=210, label="Video · Seitenansicht", chips=""):
    return (f'<div class="photo" style="height:{h}px"><span class="ptag">{label}</span>{figure(w=int(h*1.05), h=h-14)}{chips}</div>')


def s4v1():
    body = ('<div class="r"><span class="ac">' + I("back") + '</span><b>Kniebeuge (Langhantel)</b><span class="sp"></span>' + I("more") + '</div>'
            + seg(["Übersicht", "Verlauf", "Anleitung"], 0, "utab") +
            '<div class="photo light" style="height:150px">' + figure(stroke="var(--mu)", w=150, h=140, arc=False) + '</div>'
            '<span class="mu">Primär: Oberschenkel vorn · Sekundär: Gesäß, unterer Rücken</span>'
            '<div class="cd col"><div class="r"><b>Schwerstes Gewicht</b><span class="sp"></span><span class="ch gr">Letzte 3 Monate ' + I("down", s=12) + '</span></div>'
            + line_chart([85, 85, 90, 90, 92.5, 95, 95, 100], h=90) +
            '<div class="r g6"><span class="ch">Schwerstes</span><span class="ch gr">1-Wdh.-Max</span><span class="ch gr">Bestes Volumen</span></div></div>'
            '<div class="lb">Persönliche Rekorde</div>'
            + lst([f'<div><span class="sp">Schwerstes Gewicht</span><b>100 kg</b></div>', f'<div><span class="sp">Bestes 1-Wdh.-Max</span><b>117 kg</b></div>',
                   f'<div><span class="sp">Bestes Satz-Volumen</span><b>800 kg</b></div>']))
    return phone(body, tb(HEVY, 2, "plain"))


def ex_head(tabs_kind="seg"):
    return (hdr_back("Kniebeuge", "Übungen") + seg(["Übersicht", "Verlauf", "Technik", "Rekorde"], 2, tabs_kind))


def s4v2():
    scale = ('<div class="scl"><span class="zone" style="left:33%;width:33%"></span><span class="meas" style="left:47%;width:10%"></span></div>'
             '<div class="r mu sclb"><span>60°</span><span class="sp"></span><span>Ziel 80–100°</span><span class="sp"></span><span>130°</span></div>')
    hints = ('<div class="hl2"><span class="dot g"></span><b>Rücken bleibt gerade</b></div>'
             '<div class="hl2"><span class="dot y"></span><span class="col0"><b>Knie wandern leicht nach innen</b><span class="mu">Knie in Richtung Fußspitzen schieben</span></span></div>'
             '<div class="hl2"><span class="dot g"></span><b>Tiefe erreicht</b></div>')
    body = (ex_head() + photo(190)
            + '<div class="cd col" style="gap:6px"><div class="r"><span class="lb">Kniewinkel unten</span><span class="sp"></span><b class="num" style="font-size:22px">etwa 88–96°</b></div>' + scale + '</div>'
            + '<div class="cd col" style="gap:8px">' + hints + '</div>'
            + '<div class="r g6"><span class="ch gr">Sicherheit: mittel · Knie teils verdeckt</span></div>'
            + '<div class="two"><span class="bt sm">' + I("camera", s=18) + ' Neu prüfen</span><span class="bt s2 sm">In 1 Woche erinnern</span></div>')
    return phone(body, tb(OURS, 1, "cap"))


def s4v3():
    body = (ex_head("utab")
            + '<div class="cd r" style="gap:14px"><div class="photo" style="width:130px;height:150px;flex:none">' + figure(w=124, h=118) + '</div>'
            '<div class="col0" style="gap:4px"><span class="lb">Kniewinkel</span><b class="num" style="font-size:44px;line-height:1">92°</b><span class="mu">Ziel 80–100°</span><span class="ch">im Ziel</span></div></div>'
            '<div class="lb">3 Hinweise</div>'
            + lst([f'<div><span class="nb">{n}</span><span class="col0 sp"><b>{a}</b><span class="mu">{b}</span></span></div>' for n, a, b in
                   ((1, "Knie fallen leicht nach innen", "ab der Hälfte der Bewegung"), (2, "Fersen bleiben am Boden", "gut so"), (3, "Blick leicht nach unten", "Kopf in Verlängerung des Rückens"))])
            + '<div class="cd merk"><b>Merksatz:</b> Knie folgen den Zehen.</div>'
            + '<div class="bt">' + I("camera", s=20) + ' Foto oder Video aufnehmen</div>')
    return phone(body, tb(OURS, 1, "cap"))


def gauge():
    return ('<svg viewBox="0 0 240 130" width="240" height="130" aria-hidden="true">'
            '<path d="M20 120 A100 100 0 0 1 220 120" fill="none" stroke="var(--sf2)" stroke-width="18"/>'
            '<path d="M70 33 A100 100 0 0 1 170 33" fill="none" stroke="var(--ac)" stroke-width="18"/>'
            '<path d="M120 120 L132 30" stroke="var(--tx)" stroke-width="5" stroke-linecap="round"/><circle cx="120" cy="120" r="9" fill="var(--tx)"/>'
            '<text x="20" y="128" font-size="12" fill="var(--mu)" text-anchor="middle">60°</text><text x="220" y="128" font-size="12" fill="var(--mu)" text-anchor="middle">130°</text></svg>')


def s4v4():
    hist = "".join(f'<div><span class="sp">{d}</span><span class="r g6">{"".join("<span class=\"dot y\"></span>" for _ in range(k))}</span><b style="width:92px;text-align:right;white-space:nowrap">{k} Hinweis{"e" if k > 1 else ""}</b></div>'
                   for d, k in (("2. Nov.", 3), ("16. Nov.", 2), ("14. Dez.", 1)))
    body = ('<div class="hdk">' + hdr_back("Kniebeuge", "Übungen") + seg(["Übersicht", "Verlauf", "Technik", "Rekorde"], 2) + '</div>'
            '<div class="cd col ctr" style="gap:0">' + gauge() + '<b class="num" style="font-size:36px;margin-top:-8px">92°</b><span class="mu">Kniewinkel unten · Ziel 80–100°</span></div>'
            '<div class="lb">Fehlerbilder über Zeit</div><div class="lst">' + hist + '</div>'
            '<div class="cd r"><span class="dot y"></span><span class="col0 sp"><b>Bleibt: Knie nach innen</b><span class="mu">seit 3 Prüfungen</span></span></div>'
            '<div class="bt">' + I("camera", s=20) + ' Neue Prüfung</div>')
    return phone(body, tb(OURS, 1, "cap"))


def s4v5():
    ph = lambda lab, a, b: (f'<div class="col0" style="flex:1;gap:6px"><div class="photo" style="height:200px">{figure(w=150, h=170, label=a)}</div>'
                            f'<b>{lab}</b><span class="mu">{b}</span></div>')
    body = (ex_head("utab")
            + '<div class="r" style="gap:10px;align-items:flex-start">' + ph("2. Nov.", "104°", "3 Hinweise") + ph("14. Dez.", "92°", "2 Hinweise") + '</div>'
            '<div class="cd col"><div class="r">' + I("up", "ac") + '<b>Besser: Tiefe</b><span class="sp"></span><b class="num">104° → 92°</b></div>'
            '<div class="r"><span class="dot y"></span><b>Bleibt: Knie nach innen</b></div></div>'
            '<div class="bt">' + I("camera", s=20) + ' Neues Vergleichsfoto</div>')
    return phone(body, tb(OURS, 1, "cap"))


# --------------------------------------------------------------------------------------------- 5 Statistik
def s5v1():
    body = ('<div class="r"><span class="ac">' + I("back") + '</span><span class="h2">Statistik</span></div>'
            '<div class="cd col"><b>Muskeln · letzte 7 Tage</b><div class="r" style="justify-content:space-around">' + body_svg() + body_svg(True) + '</div></div>'
            '<div class="cd col"><div class="r"><b>Muskelverteilung</b><span class="sp"></span><span class="ch gr">30 Tage ' + I("down", s=12) + '</span></div>'
            '<div class="ctr">' + radar() + '</div></div>'
            + lst([lrow("cal", "Monatsbericht November"), lrow("trophy", "Jahresrückblick"),
                   f'<div><span class="ib2">{I("lock")}</span><span class="sp mu">Diagramme älter als 3 Monate nur mit Abo</span></div>']))
    return phone(body, tb(HEVY, 2, "plain"))


def hbars(items):
    return '<div class="hb">' + "".join(f'<div><span>{n}</span><span class="tr"><i style="width:{p*2.6}%"></i></span><b>{p} %</b></div>' for n, p in items) + "</div>"


def s5v2():
    vol = [14, 16, 15, 18, 17, 19, 12, 20, 21, 19, 22, 16]
    chart = ('<div class="ax"><div class="yl"><span>20 t</span><span>10 t</span><span>0</span></div><div class="sp">' + bars(vol, 11, 96) +
             '<div class="bl"><span>KW 40</span><span>KW 45</span><span>KW 51</span></div></div></div>')
    body = ('<div class="r"><span class="ac">' + I("back") + '</span><span class="mu">Ich</span></div><div class="h1">Statistik</div>'
            + seg(["4 Wo.", "3 Mon.", "Jahr", "Alles"], 3)
            + '<div class="cd col"><div class="r"><b>Volumen je Woche</b><span class="sp"></span><span class="ch">+8 %</span></div>' + chart + '</div>'
            + '<div class="cd col"><b>Sätze je Muskel</b>' + hbars([("Beine", 32), ("Brust", 22), ("Rücken", 20), ("Schultern", 14), ("Arme", 12)]) + '</div>'
            + '<div class="cd col" style="gap:6px"><div class="r"><b>Rekorde</b><span class="sp"></span><span class="mu">ganzer Zeitraum gratis</span></div>'
            + "".join(f'<div class="r rr">{I("trophy", "ac", 18)}<span class="sp">{a}</span><b>{b}</b><span class="mu" style="width:44px;text-align:right">{c}</span></div>'
                      for a, b, c in (("Kniebeuge", "100 kg × 5", "12.12."), ("Bankdrücken", "85 kg × 3", "30.11."), ("Kreuzheben", "140 kg × 2", "21.11."))) + '</div>')
    return phone(body, tb(OURS, 2, "cap"))


def s5v3():
    kp = lambda a, b, c: f'<div class="tl"><span class="mu">{a}</span><b class="num" style="font-size:30px">{b}</b><span class="ac" style="font-size:12px;font-weight:700">{c}</span></div>'
    body = ('<div class="h1">Statistik</div>' + seg(["Woche", "Monat", "Jahr"], 1)
            + '<div class="tg">' + kp("Trainings", "12", "+2") + kp("Volumen", "72 t", "+8 %") + kp("Zeit", "11 Std", "+1 Std") + kp("Rekorde", "9", "+3") + '</div>'
            + '<div class="cd col"><div class="r"><b>Volumen</b><span class="sp"></span><span class="ch gr">Dauer</span><span class="ch">Volumen</span><span class="ch gr">Wdh.</span></div>'
            + bars([12, 15, 14, 17, 16, 19, 18, 21], 7, 130, ["Nov.", "", "", "Dez."]) + '</div>')
    return phone(body, tb(OURS, 2, "cap"))


def donut():
    segs = [(32, "var(--ac)"), (22, "var(--ac2)"), (20, "var(--mu)"), (26, "var(--sf2)")]
    out, off, c = "", 0, 2 * 3.14159 * 50
    for p, col in segs:
        out += f'<circle cx="70" cy="70" r="50" fill="none" stroke="{col}" stroke-width="22" stroke-dasharray="{c*p/100:.1f} {c:.1f}" stroke-dashoffset="{-c*off/100:.1f}" transform="rotate(-90 70 70)"/>'
        off += p
    return f'<svg viewBox="0 0 140 140" width="140" height="140" aria-hidden="true">{out}</svg>'


def s5v4():
    body = ('<div class="h1">Statistik</div>'
            '<div class="cd col"><div class="r"><b>Volumen</b><span class="sp"></span><b class="num" style="font-size:22px">72 t</b></div>' + line_chart([12, 14, 13, 16, 15, 18, 17, 21, 20, 23], h=140, area=True) + '</div>'
            '<div class="cd r" style="gap:16px">' + donut() + '<div class="col0" style="gap:6px">'
            '<span class="r"><i class="lg" style="background:var(--ac)"></i>Beine 32 %</span><span class="r"><i class="lg" style="background:var(--ac2)"></i>Brust 22 %</span>'
            '<span class="r"><i class="lg" style="background:var(--mu)"></i>Rücken 20 %</span><span class="r"><i class="lg" style="background:var(--sf2)"></i>Rest 26 %</span></div></div>')
    return phone(body, tb(OURS, 2, "cap"))


def s5v5():
    import random
    random.seed(7)
    cells = "".join(f'<i style="opacity:{random.choice([0.12, 0.12, 0.35, 0.7, 1])}"></i>' for _ in range(84))
    body = ('<div class="h1">Statistik</div><div class="r"><span class="ch">Kniebeuge ' + I("down", s=12) + '</span><span class="ch gr">Bankdrücken</span><span class="ch gr">Kreuzheben</span></div>'
            '<div class="cd col"><span class="mu">Höchstgewicht</span><b class="num" style="font-size:40px;line-height:1">100 kg</b><span class="ac" style="font-weight:700;font-size:13px">+15 kg seit September</span>'
            + line_chart([85, 85, 87.5, 90, 90, 92.5, 95, 95, 97.5, 100], h=110) + '</div>'
            '<div class="cd col"><b>Trainingstage · 12 Wochen</b><div class="heat">' + cells + '</div></div>')
    return phone(body, tb(OURS, 2, "cap"))


# --------------------------------------------------------------------------------------------- 6 Ich
def s6v1():
    body = ('<div class="r"><b class="h2">mara.k</b><span class="sp"></span>' + I("share") + I("gear") + '</div>'
            '<div class="r" style="gap:14px"><span class="av big">MK</span><div class="col0" style="gap:4px"><b>Mara K.</b>'
            + kv(("Trainings", "142"), ("Follower", "38"), ("Folge ich", "51")) + '</div></div>'
            '<div class="cd col"><div class="r"><b>4 Std 10 Min diese Woche</b></div>' + bars([3, 4, 2, 5, 4, 3, 5, 4, 6, 5, 4, 5], 11, 70) +
            '<div class="r g6"><span class="ch">Dauer</span><span class="ch gr">Volumen</span><span class="ch gr">Wdh.</span></div></div>'
            '<div class="lb">Übersicht</div>' + tiles([("Statistik", "chart", ""), ("Übungen", "training", ""), ("Maße", "ruler", ""), ("Kalender", "cal", "")], 2, 56)
            + '<div class="lb">Trainings</div><div class="cd"><b>Push A</b></div>')
    return phone(body, tb(HEVY, 2, "plain"))


def footer_abo():
    return '<div class="abo">' + I("lock", s=14) + ' Satzbuch Plus · mehr Routinen und KI-Technik-Checks <span class="sp"></span>' + I("next", s=14) + '</div>'


def s6v2():
    body = ('<div class="h1">Ich</div>'
            '<div class="cd col"><div class="r"><b class="num" style="font-size:40px;line-height:1">142</b><span class="col0"><b>Trainings</b><span class="mu">seit März 2026</span></span></div>'
            + bars([2, 3, 3, 2, 4, 3, 3, 4, 2, 3, 4, 2], 11, 60, ["KW 40", "", "KW 51"]) + '</div>'
            + lst([lrow("chart", "Statistik"), lrow("training", "Übungen"), lrow("ruler", "Maße"), lrow("cal", "Kalender"),
                   lrow("camera", "Technik-Korrekturen", '<span class="ch">2 offen</span>'), lrow("gear", "Einstellungen")]) + footer_abo())
    return phone(body, tb(OURS, 2, "cap"))


def s6v3():
    head = ('<div class="band col" style="gap:4px"><span style="font-size:12px;font-weight:700;letter-spacing:.06em;opacity:.85">WOCHENZIEL · NOCH 1 BIS SONNTAG</span>'
            '<div class="r"><b class="num" style="font-size:58px;line-height:.85">2/3</b><span class="sp"></span>' + barbell(2, 3, 150, 58) + '</div>'
            '<span style="font-size:13px;opacity:.85">Serie 7 Wochen · 142 Trainings seit März</span></div>')
    rows = "".join(f'<div class="tr"><b>{a}</b><span class="sp"></span><span class="num tv">{v}</span><span class="tu">{u}</span></div>' for a, v, u in
                   (("Statistik", "72", "t gesamt"), ("Übungen", "64", "3 eigene"), ("Maße", "82,4", "kg · 12.12."), ("Kalender", "142", "Trainings")))
    tech = '<div class="tr hi"><b>Technik</b><span class="sp"></span><span class="ch k2">2 OFFEN</span></div>'
    body = ('<div class="h1">Ich</div>' + head + '<div class="tl2">' + rows + tech + '</div>'
            + '<div class="tr sm"><span class="mu">Einstellungen · Sprache · Daten</span><span class="sp"></span><span class="chev">' + I("next", s=16) + '</span></div>'
            + '<div class="sp"></div>' + footer_abo())
    return phone(body, tb(OURS, 2, "ln"))


def s6v4():
    body = ('<div class="h1">Ich</div>'
            + lst([lrow("chart", "Statistik", '<b>16,1 t</b>', "Volumen diese Woche"), lrow("training", "Übungen", "<b>64</b>", "davon 3 eigene"),
                   lrow("ruler", "Maße", "<b>82,4 kg</b>", "Körpergewicht, 12.12."), lrow("cal", "Kalender", "<b>142</b>", "Trainings seit März")])
            + lst([lrow("camera", "Technik-Korrekturen", '<span class="ch">2 offen</span>', "Kniebeuge, Bankdrücken"), lrow("gear", "Einstellungen")])
            + footer_abo())
    return phone(body, tb(OURS, 2, "cap"))


def s6v5():
    head = ('<div class="band col" style="gap:2px"><span style="opacity:.85;font-weight:700;font-size:13px;letter-spacing:.06em">ICH</span>'
            '<b class="num" style="font-size:80px;line-height:.9">142</b><b style="font-size:18px">Trainings seit März</b>'
            '<span style="opacity:.85;font-size:13px">Serie 7 Wochen · 3 Rekorde im Dezember</span></div>')
    body = (head + tiles([("Statistik", "chart", "72 t im Monat"), ("Technik", "camera", "2 offen")], 2, 80)
            + lst([lrow("training", "Übungen"), lrow("ruler", "Maße"), lrow("cal", "Kalender"), lrow("gear", "Einstellungen")]) + footer_abo())
    return phone(body, tb(OURS, 2, "cap"))


# --------------------------------------------------------------------------------------------- 7 Gesamtbild / Fluss
def s7v1():
    body = ('<div class="h2">Ablauf beim Marktführer</div>'
            + flow([("Startbild, Konto anlegen", "Pflicht: Apple, Google oder E-Mail", "", False),
                    ("Fragen zur Einrichtung", "", "", False),
                    ("Bezahlseite", "vor dem ersten Training, wegklickbar", "", True),
                    ("Start: Strom fremder Trainings", "Gefällt mir, Kommentare", "", False),
                    ("Reiter Training › Leeres Training", "", "1", False),
                    ("Übung hinzufügen, wählen, bestätigen", "", "3", False),
                    ("Vorwert antippen, Haken", "Pausen-Uhr startet", "2", False),
                    ("Beenden › Speichern", "Titel, Fotos, Sichtbarkeit", "2", False),
                    ("Zusammenfassung", "Teilen-Karten", "", False)])
            + '<div class="cd r"><b>ca. 8 Tipps bis zum ersten gespeicherten Satz</b></div>' + tabstrip(["Start", "Training", "Profil"], 1))
    return phone(body)


def s7v2():
    body = ('<div class="h2">Gleicher Ablauf, ohne Konto</div>'
            + flow([("Öffnen", "kein Konto, Daten bleiben auf dem iPhone", "", False),
                    ("3 kurze Fragen", "Ziel, Erfahrung, Tage pro Woche", "", False),
                    ("Reiter Training › Leeres Training", "", "1", False),
                    ("Übung hinzufügen, wählen", "", "2", False),
                    ("Vorwert antippen, Haken", "Pausen-Uhr startet", "2", False),
                    ("Beenden & Speichern", "Titel, Notiz, Gefühl 1–5", "1", False),
                    ("Zusammenfassung", "n-tes Training, Serie, Rekorde", "", False),
                    ("Bezahlseite einmal", "erst nach dem ersten Training", "", True)])
            + '<div class="cd r"><b>6 Tipps bis zum ersten gespeicherten Satz</b></div>' + tabstrip(["Verlauf", "Training", "Ich"], 1))
    return phone(body)


def swatches():
    return '<div class="r g6">' + "".join(f'<i class="sw" style="background:var(--{k})"></i>' for k in ("ac", "ac2", "hero", "bg", "sf", "tx")) + "</div>"


def s7v3():
    head = ('<div class="r" style="gap:14px">' + appicon(76) + '<div class="col0" style="gap:4px"><b class="h1" style="margin:0;font-size:30px">Satzbuch</b>' + swatches() + '</div></div>')
    summ = ('<div class="band col" style="gap:4px"><span style="opacity:.85;font-size:12px;font-weight:700;letter-spacing:.06em">GESCHAFFT</span>'
            '<b class="num" style="font-size:30px;line-height:1">Dein 142. Training</b>'
            '<span style="opacity:.9;font-size:14px">58 Min · 6.240 kg · 2 neue Rekorde · Serie 7 Wochen</span></div>')
    body = (head
            + flow([("Öffnen: Verlauf mit Serien-Band", "sofort sichtbar: Serie und nächstes Training", "", False),
                    ("„Starten“ beim nächsten Training", "Routine läuft", "1", True),
                    ("Fokus-Übung: Vorwert, Erledigt", "Pausen-Uhr startet selbst", "2 je Satz", True),
                    ("Beenden & Speichern", "Titel, Notiz, Gefühl 1–5", "1", False),
                    ("Zusammenfassung", "", "", False)])
            + summ
            + flow([("Technik: Übung › Technik › Aufnehmen", "Video bleibt auf dem iPhone", "3", False)])
            + '<div class="mu">Bezahlseite einmal, erst nach dem ersten Training</div>' + tabstrip(["Verlauf", "Training", "Ich"], 0))
    return phone(body)


def s7v4():
    body = ('<div class="h2">Technik als eigener Reiter</div>'
            + flow([("Öffnen: Reiter Training", "", "", False),
                    ("Routine wählen › Starten", "", "2", False),
                    ("Sätze: Vorwert, Haken", "", "2 je Satz", False),
                    ("Beenden & Speichern", "", "1", False),
                    ("Reiter Technik", "eigener Platz in der Leiste", "1", True),
                    ("Übung wählen › Aufnehmen", "", "2", True),
                    ("Ergebnis + Merkzettel", "erscheint auch bei der Übung", "", False)])
            + '<div class="cd r"><b>Technik in 3 Tipps, Leiste mit 4 Plätzen</b></div>' + tabstrip(["Verlauf", "Training", "Technik", "Ich"], 2))
    return phone(body)


def s7v5():
    body = ('<div class="r">' + I("verlauf") + '<span class="sp"></span>' + I("ich") + '</div>'
            '<div class="band col" style="gap:6px"><span style="opacity:.85;font-size:12px;font-weight:700;letter-spacing:.06em">HEUTE</span>'
            '<b class="num" style="font-size:40px;line-height:1">Pull A</b><span style="opacity:.85">5 Übungen · ca. 55 Min</span>'
            '<div class="bt inv">' + I("play", "f", 20) + ' Starten</div></div>'
            + flow([("Öffnen = Startknopf", "keine Leiste, ein Bildschirm", "", True),
                    ("Starten", "", "1", True),
                    ("Sätze: Vorwert, Haken", "", "2 je Satz", False),
                    ("Beenden & Speichern", "", "1", False),
                    ("Verlauf und Ich", "über die Zeichen oben", "1", False)])
            + '<div class="cd r"><b>Schnellster Start, aber Verlauf versteckt</b></div>')
    return phone(body)


# --------------------------------------------------------------------------------------------- Inhalte
HEVY_NOTE = "Nachzeichnung nur zum Vergleich für diese Seite, wird nie gebaut; keine Logos, Bilder oder Texte des Marktführers."

SCREENS = [
    dict(key="Verlauf", name="Startseite „Verlauf“", frage="Was man beim Öffnen sieht. Beim Marktführer ein Strom fremder Trainings, bei uns nur die eigenen.",
         v=[
             dict(fn=s1v1, name="Strom fremder Trainings", text="Oben „Folge ich“ mit Umschalter, darunter Trainings anderer Leute mit Gefällt-mir und Kommentaren und ein Band mit vorgeschlagenen Sportlern; die eigenen Trainings stehen erst im Profil."),
             dict(fn=s1v2, name="Karten-Verlauf", alt="Start-A1", text="Statt fremder Trainings nur die eigenen als Karten mit Dauer, Volumen und Übungen, darüber die Wochen-Serie; aufgebaut wie die Karten im Strom des Marktführers, nur ohne Gefällt-mir.",
                  aufbau="Großer Titel, Karte mit Wochen-Serie (7 Tagespunkte), darunter je Training eine Karte mit drei Kennzahlen und Übungsliste."),
             dict(fn=s1v3, name="Serien-Band und Zeitleiste", alt="Start-B2, verbessert", empf=True,
                  text="Kein Strom und kein Kartenstapel: oben ein farbiges Band mit Wochen-Serie und dem nächsten Training (Starten mit einem Tipp), darunter eine dichte Zeitleiste mit Datumsspalte.",
                  grund="Beantwortet beim Öffnen sofort „Bin ich dran?“ und „Was kommt jetzt?“, startet das nächste Training mit einem Tipp, zeigt fünf Trainings statt zwei auf einen Blick und sieht dem Marktführer am wenigsten ähnlich; die Schwäche von Start-B2 (zu wenig je Training) ist mit Zahlen- und Rekord-Zeile behoben.",
                  aufbau="Großer Titel „Verlauf“; Band in Akzentfarbe (Ecken wie Karten) mit großer Serien-Zahl, 12 Mini-Wochenbalken und Zeile „Als Nächstes: Pull A“ mit Knopf „Starten“; darunter Abschnitt „Dezember“ als Liste: links Datumsspalte (Wochentag klein, Tag groß), rechts Titel, „58 Min · 6.240 kg · 18 Sätze“ und Rekord-Chip, Pfeil rechts."),
             dict(fn=s1v4, name="Kalender oben", alt="Start-A2", text="Monatskalender mit markierten Trainingstagen als Startbild, darunter Trainings nach Kalenderwochen; der Marktführer versteckt den Kalender im Profil.",
                  aufbau="Monatsraster in einer Karte, darunter Listen je Kalenderwoche."),
             dict(fn=s1v5, name="Fortschritt zuerst", alt="neu (aus Start-B1 Rekord-Hinweis)", text="Zahlen der Woche und neue Rekorde stehen vorne, einzelne Trainings erst darunter; der Marktführer zeigt Zahlen nur je Training.",
                  aufbau="Drei Kennzahl-Kacheln, Rekord-Liste, eine Karte „Letztes Training“."),
         ]),
    dict(key="Training", name="Training eintragen (laufendes Training)", frage="Der wichtigste Bildschirm: Sätze eintragen und abhaken, Pause, Hinweis zum Steigern. Im Studio oft mit verschwitzten Händen und kurzem Blick.",
         v=[
             dict(fn=s2v1, name="Lange Tabelle aller Übungen", text="Kopf mit Dauer, Volumen und Sätzen; jede Übung mit Notiz, Pausen-Uhr-Zeile und Tabelle Satz · Vorher · kg · Wdh. · Haken untereinander; unten „Übung hinzufügen“, Pausen-Leiste am unteren Rand."),
             dict(fn=s2v2, name="Tabelle groß mit Steigern-Hinweis", alt="Training-B1", text="Gleiche Tabelle wie beim Marktführer, aber größere Felder, je Übung eine Karte und ein begründeter Steigern-Hinweis direkt unter der Übung.",
                  aufbau="Kopf mit großer Uhr, Karten je Übung mit Satz-Tabelle (Zeilenhöhe 50), Hinweis-Kasten, Pausen-Leiste unten."),
             dict(fn=s2v3, name="Fokus-Übung", alt="Training-B2 und B1 vereint", empf=True,
                  text="Statt einer langen Tabelle ist nur die aktuelle Übung offen: große Zahlenfelder mit Minus und Plus, Vorwert zum Übernehmen und ein großer Erledigt-Knopf; erledigte und kommende Übungen stehen eingeklappt darüber und darunter.",
                  grund="Größte Tippflächen für verschwitzte Hände und aus Armlänge lesbar, gleiche Tippzahl wie beim Marktführer (Vorwert und Erledigt), der Steigern-Hinweis steht genau dort, wo man hinschaut, und alle Übungen bleiben sichtbar (die Schwäche von Training-B2 ist behoben).",
                  aufbau="Kopf: Routinen-Name klein, Trainingsuhr groß, Volumen, Knopf „Beenden“; eingeklappte Zeile je erledigter Übung (Haken, Name, „5 von 5“); offene Karte der aktuellen Übung: Name groß, Chip „Satz 3 von 4“, Satz-Punkte, Zeile „Letztes Mal 80 kg × 8 · übernehmen“, zwei Zähler (kg, Wdh.) mit 52-pt-Knöpfen − und + und Zahl in 40 pt, Knopf „Satz erledigt“ 62 pt hoch über die ganze Breite, Steigern-Hinweis; eingeklappte Zeilen der kommenden Übungen, gestrichelte Zeile „Übung hinzufügen“; Pausen-Leiste unten mit Fortschrittsbalken, Zeit groß, −15, +15, Weiter."),
             dict(fn=s2v4, name="Pausen-Ring oben", alt="Training-A2", text="Ein großer Pausen-Ring steht ganz oben, darunter die Sätze und eine Vorschau auf die nächste Übung; beim Marktführer ist die Pause nur eine schmale Leiste.",
                  aufbau="Ring 190 pt mit Restzeit, Knöpfe ±15 s, Satz-Tabelle der aktuellen Übung, Karte „Danach“."),
             dict(fn=s2v5, name="Ein Satz pro Bildschirm", alt="neu", text="Jeder Satz füllt den ganzen Bildschirm mit riesigen Zahlen wie eine Fernbedienung, andere Übungen nur per Wischen; der Marktführer zeigt alles in einer Liste.",
                  aufbau="Übungs-Punkte oben, Name, zwei riesige Zähler, Erledigt-Knopf 76 pt, Wischen zwischen Übungen."),
         ]),
    dict(key="Leiste", name="Reiter „Training“ mit Menüleiste", frage="Wo man ein Training startet, und wie die Leiste unten aussieht (Pflicht: Verlauf · Training · Ich mit Wörtern).",
         v=[
             dict(fn=s3v1, name="Schnellstart und Routinen-Ordner", text="Breiter Knopf „Leeres Training starten“, darunter Routinen mit „Neue Routine“ und „Entdecken“, aufklappbarer Ordner und je Routine eine Karte mit eigenem Start-Knopf; Leiste Start · Training · Profil."),
             dict(fn=s3v2, name="Ordner-Karten", alt="Leiste-B1", text="Ordner als eigene Karten statt aufklappbarer Liste, zuletzt benutzte Routinen mit Start-Chip und Einsteiger-Pläne als Kacheln; schlichte Leiste nur mit Farbwechsel.",
                  aufbau="Knopf „Leeres Training“, 2 Ordner-Kacheln, Liste „Zuletzt benutzt“, 3 Plan-Kacheln."),
             dict(fn=s3v3, name="Als Nächstes", alt="neu aus Leiste-A2 und B1", empf=True,
                  text="Die nächste fällige Routine steht fertig oben und startet mit einem Tipp; „Leeres Training“ und „Technik prüfen“ als zwei Kacheln daneben, Routinen als schlanke Liste mit Start-Zeichen.",
                  grund="Macht den häufigsten Weg kürzer (Routine starten: 1 statt 2 Tipps), zeigt den eigenen Nutzen Technik-Prüfung sofort und behält die gewohnte Leiste mit Wörtern (Pflicht P1); Leiste-A1 war fast gleich wie beim Marktführer und ist deshalb nicht mehr Empfehlung.",
                  aufbau="Großer Titel „Training“; Band in Akzentfarbe: „Als Nächstes · 2 von 3 in Push/Pull“, Routinen-Name groß, „5 Übungen · ca. 55 Min · zuletzt vor 4 Tagen“, Knopf „Starten“ über die ganze Breite; zwei Kacheln nebeneinander (Leeres Training, Technik prüfen); Abschnitt „Routinen“ mit „+ Neu“, gruppierte Liste mit Start-Kreis rechts, Ordner als Zeile; Einsteiger-Pläne als Chips; Leiste Verlauf · Training · Ich mit Symbol und Wort, aktiver Reiter mit heller Kapsel hinter dem Symbol."),
             dict(fn=s3v4, name="Vier große Kacheln", alt="Leiste-A2", text="Vier große Kacheln (Leer, Routine, Einsteiger-Plan, Technik) ersetzen die Routinen-Liste; Leiste mit Strich über dem aktiven Reiter.",
                  aufbau="2×2-Kacheln, Liste „Zuletzt“, Leiste mit Strich-Markierung."),
             dict(fn=s3v5, name="Start-Knopf in der Leiste", alt="neu", text="Kein eigener Trainings-Reiter: ein runder Start-Knopf in der Mitte der Leiste öffnet ein Blatt mit Leer und Routinen.",
                  aufbau="Leiste Verlauf · (+) · Ich, Blatt von unten mit Routinen."),
         ]),
    dict(key="Uebung", name="Übungs-Seite mit Technik", frage="Unser eigener Baustein: Foto- oder Video-Prüfung mit Gelenkwinkeln im Reiter „Technik“ (gezeigt an der Kniebeuge).",
         v=[
             dict(fn=s4v1, name="Übersicht ohne Technik", text="Reiter Übersicht · Verlauf · Anleitung, oben ein Übungsbild, Muskeln, Diagramm „Schwerstes Gewicht“ und persönliche Rekorde; eine Technik-Prüfung gibt es beim Marktführer nicht."),
             dict(fn=s4v2, name="Skala mit Zielzone und Ampel", alt="Uebung-B1", empf=True,
                  text="Eigener Reiter „Technik“: Aufnahme mit Winkellinien, Winkel als Spanne auf einer Skala mit Zielzone, Hinweise mit Ampelpunkten, ehrliche Sicherheit und ein klarer nächster Schritt.",
                  grund="Am ehrlichsten und am schnellsten verstanden: Spanne statt Scheingenauigkeit, Ampel für den Blick zwischen zwei Sätzen, Sicherheit offen genannt und „In 1 Woche erinnern“ als nächster Schritt; Platz 1 der alten Rangliste, und der Marktführer hat nichts Vergleichbares.",
                  aufbau="Zurück-Zeile, Titel „Kniebeuge“, Segment-Umschalter Übersicht · Verlauf · Technik · Rekorde; dunkle Bildfläche 190 pt mit Strichfigur, Winkelbogen und Schild „Video · Seitenansicht“; Karte „Kniewinkel unten · etwa 88–96°“ mit Skala (grauer Balken, helle Zielzone 80–100°, Messbereich in Akzentfarbe) und Achsen-Beschriftung; Karte mit 3 Hinweisen, je Ampelpunkt, Titel, Tipp; Chip „Sicherheit: mittel“; zwei Knöpfe „Neu prüfen“ und „In 1 Woche erinnern“."),
             dict(fn=s4v3, name="Strichfigur kompakt", alt="Uebung-A1", text="Kleine Strichfigur mit großem Winkelwert, drei nummerierte Hinweise und ein Merksatz; ohne Skala, dafür sehr knapp.",
                  aufbau="Karte Bild + Zahl, nummerierte Liste, Merksatz, Aufnahme-Knopf."),
             dict(fn=s4v4, name="Halbkreis-Anzeige und Fehler-Verlauf", alt="Uebung-B2", text="Eine Tacho-Anzeige zeigt den Winkel, darunter wie sich die Fehlerbilder über mehrere Prüfungen verändert haben.",
                  aufbau="Halbkreis-Anzeige, Liste der Prüfungen mit Punkten, Hinweis, Knopf."),
             dict(fn=s4v5, name="Vorher und Nachher", alt="Uebung-A2", text="Zwei Aufnahmen nebeneinander mit Winkel im Bild, darunter was besser wurde und was bleibt.",
                  aufbau="Zwei Bildflächen nebeneinander, Vergleichskarte, Knopf."),
         ]),
    dict(key="Statistik", name="Statistik", frage="Fortschritt über Wochen, Muskeln und Rekorde; bei uns ist der ganze Zeitraum gratis.",
         v=[
             dict(fn=s5v1, name="Körperbild und Netzdiagramm", text="Oben Körperbild der letzten 7 Tage, darunter Muskelverteilung als Netzdiagramm mit Zeitwahl, Monatsbericht und Jahresrückblick; Diagramme älter als 3 Monate nur mit Abo."),
             dict(fn=s5v2, name="Drei Diagramme untereinander", alt="Statistik-B1", empf=True,
                  text="Kein Körperbild und kein Netzdiagramm, sondern drei schlichte, beschriftete Diagramme untereinander (Volumen je Woche, Sätze je Muskel, Rekorde mit Datum); alles ohne Abo.",
                  grund="Balken mit Achse und Prozentzahl sind am schnellsten richtig abzulesen, Rekorde mit Datum motivieren, und nichts ist gesperrt (beim Marktführer eine häufige Klage); Platz 1 der alten Rangliste und klar anders als der Marktführer.",
                  aufbau="Zurück-Zeile, Titel „Statistik“, Segment 4 Wo. · 3 Mon. · Jahr · Alles; Karte „Volumen je Woche“ mit Chip „+8 %“, Säulen mit y-Achse (0/10/20 t) und Wochen-Beschriftung, aktuelle Woche in Akzentfarbe; Karte „Sätze je Muskel“ als waagrechte Balken mit Prozent; Karte „Rekorde“ mit Pokal, Übung, Wert, Datum und Hinweis „ganzer Zeitraum gratis“."),
             dict(fn=s5v3, name="Kennzahl-Kacheln und Säulen", alt="Statistik-A1", text="Vier Kennzahl-Kacheln mit Veränderung, darunter Säulen mit Umschalter Dauer, Volumen, Wiederholungen.",
                  aufbau="2×2-Kacheln, Säulen-Karte mit Umschalter."),
             dict(fn=s5v4, name="Flächen-Linie und Ring", alt="Statistik-B2", text="Volumen als Flächen-Linie, Muskeln als Ring mit Legende; modern, aber Ringe sind schwerer abzulesen.",
                  aufbau="Linien-Karte, Ring-Karte mit Legende."),
             dict(fn=s5v5, name="Je Übung", alt="Statistik-A2", text="Statt Muskeln steht eine Übung im Mittelpunkt: Höchstgewicht als Linie und ein Raster der Trainingstage.",
                  aufbau="Übungs-Chips, Höchstgewicht-Karte, 12-Wochen-Raster."),
         ]),
    dict(key="Ich", name="Reiter „Ich“", frage="Profil ohne Konto: Einstiege zu Statistik, Übungen, Maßen, Kalender, Technik-Korrekturen und Einstellungen.",
         v=[
             dict(fn=s6v1, name="Profil mit Followern", text="Benutzername oben, Bild, Name und Zahlen für Trainings, Follower und „Folge ich“, Wochen-Diagramm mit Umschalter, vier Kacheln (Statistik, Übungen, Maße, Kalender) und darunter die eigenen Trainings."),
             dict(fn=s6v2, name="Kopf und schlichte Liste", alt="Ich-B1", text="Gleiche Ordnung wie beim Marktführer, aber ohne Follower, Bild und Namen: Kopf mit eigener Trainingszahl und 12-Wochen-Diagramm, darunter eine Liste inklusive Technik-Korrekturen.",
                  aufbau="Kopf-Karte mit Zahl und Balken, gruppierte Liste, kleine Abo-Zeile."),
             dict(fn=s6v3, name="Wochenziel und Kacheln", alt="Ich-A2, verbessert", empf=True,
                  text="Statt Profil mit Followern ein selbst gesetztes Wochenziel als Ring mit Serie, darunter sechs große Kacheln; das Abo nur als kleine Zeile am Ende.",
                  grund="Motiviert mit einem eigenen Ziel statt Vergleich mit anderen (Vermeiden X5), große Kacheln sind mit einem Daumen gut zu treffen, Technik-Korrekturen fallen sofort auf, und der auffällige Abo-Kasten von Ich-A2 ist zur kleinen Zeile geworden; Ich-B1 war am nächsten am Marktführer und ist deshalb nicht mehr Empfehlung.",
                  aufbau="Großer Titel „Ich“; Karte mit Fortschrittsring 112 pt („3/4 Woche“) links, rechts „Wochenziel“, „noch 1 Training bis Sonntag“, Chip „Serie 7 Wochen“, Gesamtzahl; Raster 3×2 Kacheln (Symbol in heller Akzent-Fläche, Name, kleine Zahl): Statistik, Übungen, Maße, Kalender, Technik („2 offen“ in Akzent), Einstellungen; unten kleine Zeile „Satzbuch Plus · mehr Routinen und KI-Technik-Checks“."),
             dict(fn=s6v4, name="Zahlen in den Zeilen", alt="Ich-A1", text="Nur eine Liste, aber jede Zeile trägt ihre wichtigste Zahl (Volumen, Gewicht, Trainings); kein Kopf und keine Kacheln.",
                  aufbau="Zwei gruppierte Listen mit Zahl rechts, Abo-Zeile."),
             dict(fn=s6v5, name="Großer Zahlen-Kopf", alt="Ich-B2", text="Ein großer farbiger Kopf mit der Trainingszahl, darunter zwei Kacheln und eine Liste gemischt.",
                  aufbau="Band mit großer Zahl, 2 Kacheln, Liste, Abo-Zeile."),
         ]),
    dict(key="Fluss", name="Gesamtbild und Fluss", frage="Wie die Teile zusammenhängen: vom Öffnen bis zum gespeicherten Training, wo die Bezahlseite kommt, wie viele Tipps es braucht.",
         v=[
             dict(fn=s7v1, name="Konto, Bezahlseite, Strom, Training", text="Konto ist Pflicht, die Bezahlseite kommt vor dem ersten Training, danach öffnet die App mit dem Strom fremder Trainings; bis zum ersten gespeicherten Satz etwa 8 Tipps."),
             dict(fn=s7v2, name="Gleicher Ablauf ohne Konto", alt="Gesamtbild-A1", text="Derselbe Ablauf wie beim Marktführer, aber ohne Konto, mit nur 3 Fragen und der Bezahlseite erst nach dem ersten Training; 6 Tipps.",
                  aufbau="Drei Reiter, Start auf Training, sonst wie Marktführer."),
             dict(fn=s7v3, name="Als-Nächstes-Fluss mit Stilblatt", alt="Gesamtbild-A2", empf=True,
                  text="Die App öffnet mit dem eigenen Verlauf und dem nächsten Training, startet es mit einem Tipp, trägt in der Fokus-Übung ein und endet mit einer Zusammenfassung; dazu App-Symbol (Figur in der Kniebeuge) und Farben.",
                  grund="Passt zu den empfohlenen Bildschirmen, braucht die wenigsten Tipps (Routine bis erster Satz: 3), zeigt Stimmung und Kernmoment zugleich (Platz 1 der alten Rangliste) und ist im Ablauf klar anders als der Marktführer (kein Konto, kein Strom, Bezahlseite erst danach).",
                  aufbau="Start-Reiter „Verlauf“ (beim allerersten Öffnen „Training“); Verlauf-Band › Starten › Fokus-Übung › Beenden & Speichern (Titel, Notiz, Gefühl 1–5) › Zusammenfassung „Dein 142. Training“ mit Rekorden und Serie › einmalig Bezahlseite nach Training 1; Technik über Übung › Technik › Aufnehmen (3 Tipps); App-Symbol: Strichfigur in der Kniebeuge auf Akzentfarbe."),
             dict(fn=s7v4, name="Technik als vierter Reiter", alt="neu", text="Die Technik-Prüfung bekommt einen eigenen Platz in der Leiste (vier Reiter); beim Marktführer gibt es drei.",
                  aufbau="Leiste Verlauf · Training · Technik · Ich."),
             dict(fn=s7v5, name="Direkt ins Training", alt="neu", text="Keine Leiste: die App öffnet mit einem großen Startknopf für das heutige Training, Verlauf und Ich hinter Zeichen oben.",
                  aufbau="Ein Startbildschirm, zwei Zeichen oben, keine Leiste."),
         ]),
]

for s in SCREENS:
    assert len(s["v"]) == 5 and sum(1 for v in s["v"] if v.get("empf")) == 1 and not s["v"][0].get("empf")
    for n, v in enumerate(s["v"], 1):
        v["id"] = f'{s["key"]}-{n}'

# --------------------------------------------------------------------------------------------- Seite
FONTS = ("https://fonts.googleapis.com/css2?family=Teko:wght@500;600&family=Archivo:wght@400;600;700"
         "&family=Space+Mono:wght@400;700&family=Instrument+Sans:wght@400;600;700&family=Kalam:wght@700"
         "&family=Atkinson+Hyperlegible:wght@400;700&family=Sofia+Sans+Extra+Condensed:wght@700;800&family=Sofia+Sans:wght@400;600;800"
         "&family=Zilla+Slab:wght@600;700&family=Libre+Franklin:wght@400;600;700&display=swap")

CSS = r"""
:root{color-scheme:light dark;--pg-bg:#F7F7F8;--pg-card:#FFFFFF;--pg-ink:#17171A;--pg-mu:#5E5E66;--pg-line:#E2E2E6;--pg-soft:#EFEFF2}
@media (prefers-color-scheme:dark){:root:not([data-theme="light"]){--pg-bg:#111113;--pg-card:#1B1B1F;--pg-ink:#F2F2F4;--pg-mu:#A8A8B0;--pg-line:#2F2F35;--pg-soft:#26262B}}
:root[data-theme="dark"]{color-scheme:dark;--pg-bg:#111113;--pg-card:#1B1B1F;--pg-ink:#F2F2F4;--pg-mu:#A8A8B0;--pg-line:#2F2F35;--pg-soft:#26262B}
:root[data-theme="light"]{color-scheme:light}
*{box-sizing:border-box;min-width:0}
html,body{margin:0}
body{background:var(--pg-bg);color:var(--pg-ink);font:16px/1.55 -apple-system,BlinkMacSystemFont,"Segoe UI",system-ui,sans-serif;overflow-x:clip}
.wrap{padding-inline:max(16px,4vw,env(safe-area-inset-left,0px));max-width:1480px;margin:0 auto}
header.top{padding-block:36px 20px}
header.top h1{font-size:clamp(30px,5vw,46px);line-height:1.05;letter-spacing:-.02em;margin:0 0 12px}
header.top p{max-width:52em;margin:.4em 0;color:var(--pg-mu)}
header.top p.marks{color:var(--pg-ink);font-size:17px}
.mk{display:inline-flex;align-items:center;gap:5px;font-size:12px;font-weight:700;padding:3px 9px;border-radius:999px;white-space:nowrap;vertical-align:1px}
.mk.mf{background:var(--pg-soft);color:var(--pg-ink);border:1px dashed var(--pg-mu)}
.mk.em{background:var(--ac);color:var(--onac)}
section.band{scroll-margin-top:64px;padding-block:28px;border-top:1px solid var(--pg-line)}
section.band>h2{font-size:clamp(22px,3vw,28px);letter-spacing:-.01em;margin:0 0 4px}
.lead{color:var(--pg-mu);margin:0 0 16px;max-width:60em}
.sticky{position:sticky;top:0;z-index:5;background:color-mix(in srgb,var(--pg-bg) 92%,transparent);backdrop-filter:blur(8px);border-bottom:1px solid var(--pg-line)}
.sticky .wrap{display:flex;align-items:center;gap:10px;padding-block:8px;flex-wrap:wrap}
.sticky b{font-size:14px}
.sticky .cur{font-size:14px;color:var(--pg-mu)}
.dotsel{display:flex;gap:6px}
.dotsel button{all:unset;cursor:pointer;width:30px;height:30px;border-radius:50%;background:var(--ac);border:3px solid var(--bg);box-shadow:0 0 0 1px var(--pg-line)}
.dotsel button[aria-pressed="true"]{box-shadow:0 0 0 2px var(--pg-ink)}
.dotsel button:focus-visible{outline:2px solid var(--pg-ink);outline-offset:2px}
/* Grunddesign-Karten */
.gds{display:grid;grid-template-columns:repeat(auto-fill,minmax(250px,1fr));gap:14px}
.gd{all:unset;box-sizing:border-box;cursor:pointer;display:flex;flex-direction:column;background:var(--pg-card);border:1px solid var(--pg-line);border-radius:16px;overflow:hidden;position:relative}
.gd[aria-pressed="true"]{border:2px solid var(--pg-ink);box-shadow:0 6px 20px rgba(0,0,0,.12)}
.gd:focus-visible{outline:3px solid var(--pg-ink);outline-offset:2px}
.gd .gpv{background:var(--bg);color:var(--tx);font-family:var(--fb);padding:14px;display:flex;flex-direction:column;gap:9px}
.gd .gpv .h2{font-size:22px}
.gd .gpv .r{flex-wrap:wrap}
.gd .gpv .sr{grid-template-columns:30px 1fr 1fr 38px}
.gd .gpv .sr .pv{display:none}
.gd .meta{padding:12px 14px 14px;display:flex;flex-direction:column;gap:6px;font-size:14px}
.gd .meta .nm{display:flex;align-items:center;gap:8px;flex-wrap:wrap}
.gd .meta .nm b{font-size:18px}
.gd .tag{font-size:12px;color:var(--pg-mu);border:1px solid var(--pg-line);border-radius:999px;padding:1px 8px}
.gd .facts{color:var(--pg-mu);font-size:13px;margin:0}
.gd .why{margin:0}
.gd .emp{background:var(--pg-soft);border-radius:10px;padding:8px 10px;font-size:13px;margin:0}
.gd .sel{font-size:13px;font-weight:700;color:var(--pg-mu)}
.gd[aria-pressed="true"] .sel{color:var(--pg-ink)}
.hexs{display:flex;gap:4px;flex-wrap:wrap}
.hexs span{display:inline-flex;align-items:center;gap:4px;font:12px ui-monospace,Menlo,monospace;color:var(--pg-mu)}
.hexs i{width:14px;height:14px;border-radius:4px;border:1px solid var(--pg-line);display:inline-block}
/* Varianten-Reihe */
.row{display:flex;gap:16px;overflow-x:auto;scroll-snap-type:x mandatory;padding:4px 2px 14px;overscroll-behavior-x:contain}
.vc{flex:0 0 auto;width:262px;scroll-snap-align:start;background:var(--pg-card);border:1px solid var(--pg-line);border-radius:16px;padding:12px;display:flex;flex-direction:column;gap:6px}
.vc.em{border:2px solid var(--ac);box-shadow:0 0 0 3px color-mix(in srgb,var(--ac) 25%,transparent)}
.vc.mf{border-style:dashed}
.vc .vn{font-size:13px;font-weight:700;color:var(--pg-mu)}
.vc h3{font-size:17px;margin:2px 0 0;line-height:1.25}
.vc p{font-size:14px;margin:0}
.vc .alt{font-size:12px;color:var(--pg-mu)}
.vc .gr{background:var(--pg-soft);border-radius:10px;padding:8px 10px;font-size:13.5px}
.shot{width:236px;height:511px;overflow:hidden;border-radius:30px;border:6px solid #0b0b0d;position:relative;flex:none;align-self:center;background:#000}
.shot>.ph{transform:scale(.5846);transform-origin:0 0}
.vc.mf .shot::after{content:"Vergleich · wird nie gebaut";position:absolute;left:0;right:0;bottom:0;background:rgba(0,0,0,.72);color:#fff;font:700 11px/1 system-ui;text-align:center;padding:6px 0;letter-spacing:.04em}
footer{padding-block:28px 60px;color:var(--pg-mu);font-size:14px;border-top:1px solid var(--pg-line)}
/* ---------------- Telefon-Bausteine (alle Farben aus dem Grunddesign) ---------------- */
.ph{width:390px;height:844px;overflow:hidden;position:relative;display:flex;flex-direction:column;background:var(--bg);color:var(--tx);font:400 15px/1.32 var(--fb);text-align:left;-webkit-font-smoothing:antialiased}
.ph *{box-sizing:border-box;margin:0;padding:0}
.ui .sb{height:46px;flex:none;display:flex;justify-content:space-between;align-items:center;padding:6px 30px 0 34px;font-weight:600;font-size:15px}
.ui .sbi{display:flex;align-items:flex-end;gap:2px}.ui .sbi i{width:3px;background:currentColor;border-radius:1px;display:block}
.ui .sbi i:nth-child(1){height:4px}.ui .sbi i:nth-child(2){height:6px}.ui .sbi i:nth-child(3){height:8px}.ui .sbi i:nth-child(4){height:10px}
.ui .sbi u{width:24px;height:11px;border:1.5px solid currentColor;border-radius:3px;margin-left:6px;display:block;background:linear-gradient(90deg,currentColor 70%,transparent 70%);background-clip:content-box;padding:1px}
.ui .bd{flex:1;min-height:0;overflow:hidden;padding:4px 16px 12px;display:flex;flex-direction:column;gap:10px;position:relative}
.ui .h1{font-family:var(--fh);font-weight:var(--hw);font-size:34px;line-height:1.05;letter-spacing:var(--hls);text-transform:var(--htt);margin:4px 0 0}
.ui .h2{font-family:var(--fh);font-weight:var(--hw);font-size:20px;line-height:1.15;letter-spacing:var(--hls);text-transform:var(--htt)}
.ui .h3{font-weight:700;font-size:16px}
.ui .lb{font-size:12px;font-weight:700;color:var(--mu);text-transform:uppercase;letter-spacing:.07em}
.ui .mu{color:var(--mu);font-size:13px}
.ui .ac{color:var(--act)}
.ui .num{font-family:var(--fh);font-weight:var(--hw);font-variant-numeric:tabular-nums}
.ui .cd{background:var(--sf);border-radius:var(--r);box-shadow:var(--sh);border:var(--bw) solid var(--cb);padding:14px}
.ui .r{display:flex;align-items:center;gap:8px}
.ui .g6{gap:6px;flex-wrap:wrap}
.ui .col,.ui .col0{display:flex;flex-direction:column;gap:8px}.ui .col0{gap:1px}
.ui .sp{flex:1}
.ui .ctr{display:flex;justify-content:center;align-items:center;text-align:center}
.ui .two{display:flex;gap:10px}.ui .two>*{flex:1}
.ui .hr{height:1px;background:var(--ln)}
.ui .i{width:22px;height:22px;flex:none;fill:var(--ifl);stroke:currentColor;stroke-width:var(--iw);stroke-linecap:var(--icap);stroke-linejoin:var(--ijoin)}
.ui .i.f{fill:currentColor;stroke:none}
.ui .bt{display:flex;align-items:center;justify-content:center;gap:8px;height:52px;padding:0 18px;border-radius:var(--rb);background:var(--ac);color:var(--onac);font-weight:700;font-size:17px;white-space:nowrap;flex:none}
.ui .bt.sm{height:38px;font-size:15px;padding:0 14px}
.ui .bt.xs{height:30px;font-size:13px;padding:0 12px}
.ui .bt.s2{background:var(--acs);color:var(--acst)}
.ui .bt.gr{background:var(--sf2);color:var(--tx)}
.ui .bt.inv{background:var(--onhero);color:var(--hero)}
.ui .ch{display:inline-flex;align-items:center;gap:4px;height:24px;padding:0 9px;border-radius:var(--rc);background:var(--acs);color:var(--acst);font-size:12px;font-weight:700;white-space:nowrap;flex:none}
.ui .ch.k2{background:var(--ac2);color:var(--onac2)}
.ui .ch.gr{background:var(--sf2);color:var(--mu)}
.ui .ch .i{width:13px;height:13px}
.ui .kv{display:flex;gap:20px}.ui .kv b{display:block;font-size:15px}.ui .kv .mu{font-size:12px}
.ui .av{width:40px;height:40px;border-radius:50%;background:var(--sf2);color:var(--mu);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:14px;flex:none}
.ui .av.big{width:78px;height:78px;font-size:24px}
.ui .th{width:30px;height:30px;border-radius:50%;background:var(--sf2);flex:none;display:inline-block}
.ui .exl{display:flex;flex-direction:column;gap:6px;font-size:14px}.ui .exl>div{display:flex;align-items:center;gap:8px}
.ui .soc{color:var(--mu);font-size:14px}
.ui .cd.mini{flex:1;display:flex;flex-direction:column;align-items:center;gap:6px;padding:10px;font-size:13px}
.ui .exr{border-top:1px solid var(--ln);padding-top:8px;display:flex;flex-direction:column;gap:4px;font-size:14px}.ui .exr>div{display:flex;justify-content:space-between}
.ui .days{display:flex;justify-content:space-between}
.ui .days span{width:38px;height:38px;border-radius:var(--rdot);background:var(--sf2);display:flex;align-items:center;justify-content:center;font-size:13px;color:var(--mu)}
.ui .days .f{background:var(--ac);color:var(--onac);font-weight:700}.ui .days .t{box-shadow:0 0 0 3px var(--acs)}
.ui .band{background:var(--hero);color:var(--onhero);border-radius:var(--r);padding:16px;display:flex;flex-direction:column;gap:12px;box-shadow:var(--sh);border:var(--bw) solid var(--cb)}
.ui .band.col{gap:8px}
.ui .band .bdv{height:1px;background:currentColor;opacity:.25}
.ui .wk{display:flex;align-items:flex-end;gap:3px;height:26px}.ui .wk i{width:5px;background:currentColor;opacity:.7;border-radius:2px;display:block}
.ui .tln{display:flex;flex-direction:column;background:var(--sf);border-radius:var(--r);box-shadow:var(--sh);border:var(--bw) solid var(--cb)}
.ui .tlr{display:flex;align-items:center;gap:12px;padding:11px 14px;border-bottom:1px solid var(--ln)}.ui .tlr:last-child{border-bottom:0}
.ui .dc{width:40px;flex:none;display:flex;flex-direction:column;align-items:center;line-height:1}.ui .dc .mu{font-size:11px;font-weight:700}.ui .dc b{font-size:26px}
.ui .chev{color:var(--mu);display:flex}.ui .chev .i{width:16px;height:16px}
.ui .cg{display:grid;grid-template-columns:repeat(7,1fr);gap:4px;text-align:center}
.ui .cg .w{font-size:11px;color:var(--mu);font-weight:700}
.ui .cg .c{height:32px;line-height:32px;border-radius:var(--rdot);font-size:13px}
.ui .cg .f{background:var(--ac);color:var(--onac);font-weight:700}.ui .cg .t{box-shadow:inset 0 0 0 2px var(--tx)}.ui .cg .e{color:var(--mu);opacity:.6}
.ui .lst{background:var(--sf);border-radius:var(--r);box-shadow:var(--sh);border:var(--bw) solid var(--cb);overflow:hidden;flex:none}
.ui .lst>div{display:flex;align-items:center;gap:12px;padding:12px 14px;border-bottom:1px solid var(--ln)}.ui .lst>div:last-child{border-bottom:0}
.ui .ib2{width:36px;height:36px;border-radius:var(--rf);display:flex;align-items:center;justify-content:center;background:var(--acs);color:var(--acst);flex:none}
.ui .tg{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.ui .tl{background:var(--sf);border-radius:var(--r);box-shadow:var(--sh);border:var(--bw) solid var(--cb);padding:12px;display:flex;flex-direction:column;gap:4px;font-size:14px}
.ui .tl.r{flex-direction:row;align-items:center;gap:10px}
.ui .tl.sm{padding:10px 8px;font-size:13px}.ui .tl.sm.ctr{flex-direction:column}
.ui .tl.big{min-height:150px;justify-content:flex-end;font-size:17px}.ui .tl.big .mu{color:inherit;opacity:.8}
.ui .tl.big .ib2{width:48px;height:48px;margin-bottom:auto}
.ui .tp{padding:4px 16px 8px}
.ui .tpk{padding:0 16px 10px;border-bottom:1px solid var(--ln)}
.ui .sr{display:grid;grid-template-columns:34px 1fr 62px 52px 38px;gap:8px;align-items:center;height:42px;font-size:15px;padding:0 4px;border-radius:var(--rf)}
.ui .sr.big{height:50px}.ui .sr.big .fd{height:42px;font-size:18px}
.ui .sr.hd{height:18px;font-size:11px;color:var(--mu);font-weight:700;text-transform:uppercase}.ui .sr.hd .c{text-align:center;display:flex;justify-content:center}
.ui .sr.dn{background:var(--done)}
.ui .sr .n{font-weight:700;text-align:center}.ui .sr .pv{color:var(--mu);font-size:13px}
.ui .fd{display:flex;align-items:center;justify-content:center;height:34px;border-radius:var(--rf);background:var(--sf2);font-weight:700;font-variant-numeric:tabular-nums}
.ui .fd.ph0{color:var(--mu);font-weight:600}
.ui .sr.dn .fd{background:transparent}
.ui .ck{width:34px;height:34px;border-radius:var(--rf);background:var(--sf2);display:flex;align-items:center;justify-content:center;color:var(--mu);flex:none}
.ui .ck.on{background:var(--ac);color:var(--onac)}
.ui .rest{flex:none;background:var(--sf);border-top:1px solid var(--ln);padding:10px 16px 26px;display:flex;flex-direction:column;gap:8px}
.ui .rest.big{padding-bottom:30px}
.ui .pg{height:6px;border-radius:3px;background:var(--sf2);overflow:hidden}.ui .pg i{display:block;height:100%;background:var(--ac)}
.ui .hint{display:flex;gap:10px;align-items:flex-start;background:var(--acs);color:var(--acst);border-radius:var(--rf);padding:10px 12px}
.ui .hint b{color:var(--acst)}.ui .hint .mu{color:var(--tx);opacity:.8}
.ui .cl{display:flex;align-items:center;gap:10px;padding:10px 14px;border-radius:var(--r);background:var(--sf);border:var(--bw) solid var(--cb);font-size:15px;flex:none}
.ui .cl.dn{opacity:.75}.ui .cl .ck{width:26px;height:26px}
.ui .cl.dash{background:transparent;border:2px dashed var(--ln);color:var(--mu);justify-content:center}
.ui .nb{width:26px;height:26px;border-radius:var(--rdot);background:var(--sf2);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:13px;flex:none}
.ui .fc{border:2px solid var(--ac);gap:12px}
.ui .sdots{display:flex;gap:6px}.ui .sdots i{flex:1;height:6px;border-radius:3px;background:var(--sf2);display:block}.ui .sdots .d{background:var(--ac)}.ui .sdots .c{background:var(--acs);box-shadow:inset 0 0 0 2px var(--ac)}
.ui .pvc{display:flex;gap:6px;align-items:center;background:var(--sf2);border-radius:var(--rf);padding:9px 12px;font-size:14px}
.ui .stp{display:grid;grid-template-columns:52px 1fr 52px;gap:6px;align-items:center}
.ui .stp .m{height:56px;border-radius:var(--rf);background:var(--sf2);font-size:28px;font-weight:700;display:flex;align-items:center;justify-content:center}
.ui .stp .v{font-size:40px;text-align:center;line-height:1}
.ui .m2{width:64px;height:64px;border-radius:var(--rb);background:var(--sf2);font-size:34px;font-weight:700;display:flex;align-items:center;justify-content:center}
.ui .edots{display:flex;gap:8px;justify-content:center}.ui .edots i{width:9px;height:9px;border-radius:50%;background:var(--sf2);display:block}.ui .edots .d{background:var(--mu)}.ui .edots .c{background:var(--ac);width:26px;border-radius:5px}
.ui .rg{position:relative;flex:none}.ui .rgt{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center}.ui .rgt b{font-size:30px;line-height:1}
.ui .ctr .rgt b{font-size:46px}
.ui .dim{position:absolute;inset:0;background:var(--tx);opacity:.25}
.ui .sheet{position:absolute;left:0;right:0;bottom:0;top:60px;background:var(--bg);border-radius:var(--r) var(--r) 0 0;padding:10px 16px;display:flex;flex-direction:column;gap:12px;box-shadow:0 -8px 30px rgba(0,0,0,.2)}
.ui .grab{width:40px;height:5px;border-radius:3px;background:var(--ln);align-self:center}
.ui .lnk{padding:2px 2px}.ui .lk{display:inline-flex;align-items:center;gap:6px;font-weight:700;font-size:15px;color:var(--act);border-bottom:2px solid var(--ac);padding-bottom:3px}
.ui .tl2{border-top:2px solid var(--tx)}.ui .tl2 .tr{display:flex;align-items:baseline;gap:10px;padding:11px 2px;border-bottom:1px solid var(--ln)}
.ui .tl2 .tr b{font-size:16px}.ui .tl2 .tv{font-size:30px;line-height:1;font-family:var(--fh);font-weight:var(--hw)}.ui .tl2 .tu{font-size:12px;color:var(--mu);min-width:72px}
.ui .tr.sm{display:flex;align-items:center;padding:8px 2px;font-size:13px}
.ui .ch.sg{background:var(--ac2);color:var(--onac2);font-family:var(--fh);letter-spacing:.06em;font-size:12px}
.ui .bb{flex:none}
.ui .band.ol{background:transparent;color:var(--tx);border:2px solid var(--ac)}
.ui .tb{flex:none;height:84px;display:flex;background:var(--bar);border-top:1px solid var(--ln);padding:8px 6px 0}
.ui .tb a{flex:1;display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11px;font-weight:600;color:var(--mu);position:relative}
.ui .tb .ib{display:flex;align-items:center;justify-content:center;width:58px;height:30px;border-radius:var(--rc)}
.ui .tb .i{width:25px;height:25px}
.ui .tb a.on{color:var(--act)}
.ui .tb.cap a.on .ib{background:var(--acs);color:var(--acst)}
.ui .tb.ln a.on::before{content:"";position:absolute;top:-9px;width:40px;height:3px;background:var(--ac)}
.ui .tb.fab a.fb .ib{width:62px;height:62px;border-radius:var(--rb);background:var(--ac);color:var(--onac);margin-top:-26px;box-shadow:0 6px 16px rgba(0,0,0,.25)}
.ui .tb.fab a.fb .i{width:30px;height:30px}
.ui .seg{display:flex;background:var(--sf2);border-radius:var(--rb);padding:3px;flex:none}
.ui .seg span{flex:1;text-align:center;padding:7px 0;font-size:13px;font-weight:700;color:var(--mu);border-radius:var(--rb)}
.ui .seg .on{background:var(--sf);color:var(--tx);box-shadow:0 1px 3px rgba(0,0,0,.12)}
.ui .utab{display:flex;border-bottom:1px solid var(--ln);flex:none}
.ui .utab span{flex:1;text-align:center;padding:8px 0;font-size:14px;font-weight:600;color:var(--mu)}
.ui .utab .on{color:var(--act);box-shadow:inset 0 -3px 0 var(--ac)}
.ui .photo{border-radius:var(--r);background:linear-gradient(160deg,#3b3644,#17151c);position:relative;display:flex;align-items:center;justify-content:center;flex:none;overflow:hidden}
.ui .photo.light{background:var(--sf2)}
.ui .ptag{position:absolute;left:10px;top:10px;background:rgba(0,0,0,.55);color:#fff;font-size:11px;font-weight:700;padding:3px 8px;border-radius:var(--rc)}
.ui .scl{position:relative;height:16px;background:var(--sf2);border-radius:8px}
.ui .scl .zone{position:absolute;top:0;bottom:0;background:var(--acs);box-shadow:inset 0 0 0 2px var(--ac);border-radius:8px}
.ui .scl .meas{position:absolute;top:-4px;bottom:-4px;background:var(--ac);border-radius:6px}
.ui .sclb{font-size:11px}
.ui .hl2{display:flex;gap:10px;align-items:flex-start}
.ui .dot{width:12px;height:12px;border-radius:50%;flex:none;margin-top:3px;display:inline-block}
.ui .dot.g{background:#16A34A}.ui .dot.y{background:#F59E0B}.ui .dot.rd{background:#DC2626}
.ui .merk{background:var(--acs);color:var(--acst);box-shadow:none;border:0}
.ui .hdk{display:flex;flex-direction:column;gap:10px}
.ui .bars{display:flex;align-items:flex-end;gap:5px}.ui .bars i{flex:1;background:var(--ac);border-radius:min(var(--rc),5px) min(var(--rc),5px) 0 0;display:block}.ui .bars i.o{background:var(--sf2)}
.ui .bl{display:flex;justify-content:space-between;font-size:11px;color:var(--mu);margin-top:4px}
.ui .ax{display:flex;gap:6px}.ui .yl{display:flex;flex-direction:column;justify-content:space-between;font-size:11px;color:var(--mu);height:96px;text-align:right;width:30px}
.ui .hb{display:flex;flex-direction:column;gap:7px}
.ui .hb>div{display:grid;grid-template-columns:78px 1fr 40px;gap:8px;align-items:center;font-size:13px}
.ui .hb .tr{height:12px;background:var(--sf2);border-radius:min(var(--rc),6px);overflow:hidden}.ui .hb .tr i{display:block;height:100%;background:var(--ac)}
.ui .hb b{text-align:right}
.ui .rr{font-size:14px}
.ui .lg{width:12px;height:12px;border-radius:3px;display:inline-block}
.ui .heat{display:grid;grid-template-columns:repeat(12,1fr);grid-auto-flow:column;grid-template-rows:repeat(7,1fr);gap:4px}
.ui .heat i{aspect-ratio:1;background:var(--ac);border-radius:min(var(--rc),3px);display:block}
.ui .abo{display:flex;align-items:center;gap:6px;font-size:12px;color:var(--mu);padding:8px 4px;border-top:1px solid var(--ln);margin-top:auto}
.ui .fl{display:flex;flex-direction:column;gap:0}
.ui .fs{display:flex;align-items:center;gap:10px;padding:6px 0;position:relative;font-size:14px}
.ui .fs+.fs::before{content:"";position:absolute;left:13px;top:-6px;height:12px;width:2px;background:var(--ln)}
.ui .fn{width:28px;height:28px;border-radius:var(--rdot);background:var(--sf2);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:13px;flex:none}
.ui .fs.hl .fn{background:var(--ac);color:var(--onac)}
.ui .fs .mu{font-size:12px}
.ui .tsp{display:flex;border:1px solid var(--ln);border-radius:var(--rc);overflow:hidden;margin-top:auto;flex:none}
.ui .tsp span{flex:1;text-align:center;padding:9px 0;font-size:13px;font-weight:700;color:var(--mu);background:var(--sf)}
.ui .tsp .on{background:var(--acs);color:var(--acst)}
.ui .aic{border-radius:22%;background:var(--ac);display:flex;align-items:center;justify-content:center;flex:none}
.ui .sw{width:22px;height:22px;border-radius:var(--rdot);border:1px solid var(--ln);display:block}
"""

JS = r"""
(function(){
  var KEY='satzbuch-grunddesign', NAMES=%s;
  function setT(t){
    if(!NAMES[t]) t='%s';
    document.body.setAttribute('data-theme',t);
    var bs=document.querySelectorAll('[data-set]');
    for(var i=0;i<bs.length;i++) bs[i].setAttribute('aria-pressed', bs[i].getAttribute('data-set')===t ? 'true':'false');
    var c=document.getElementById('cur'); if(c) c.textContent=NAMES[t];
    try{localStorage.setItem(KEY,t)}catch(e){}
  }
  document.addEventListener('click',function(e){var b=e.target.closest('[data-set]'); if(b) setT(b.getAttribute('data-set'));});
  var t='%s'; try{t=localStorage.getItem(KEY)||t}catch(e){}
  setT(t);
})();
"""


def gd_card(g):
    v = g["v"]
    hexs = "".join(f'<span><i style="background:{v[k]}"></i>{v[k]}</span>' for k in ("ac", "ac2", "bg", "sf", "tx"))
    prev = (f'<div class="gpv ui"><div class="r"><b class="h2">Bankdrücken</b><span class="sp"></span><span class="ch">Satz 3 von 4</span></div>'
            + setrow(2, "80 × 8", "80", "8", True) + setrow(3, "80 × 8", "80", "8") +
            '<div class="bt sm">' + I("check", s=18) + ' Satz erledigt</div>'
            '<div class="r" style="gap:14px;color:var(--act)">' + I("verlauf") + I("training") + I("ich") + I("camera") + I("chart") + '</div></div>')
    emp = (f'<p class="emp"><span class="mk em">★ Empfehlung</span> {E(g["grund"])}</p>' if g["empf"] else "")
    return (f'<button class="gd t-{g["id"]}" data-set="{g["id"]}" aria-pressed="false" type="button">{prev}<div class="meta">'
            f'<div class="nm"><b>{E(g["name"])}</b><span class="tag">{E(g["art"])}</span></div>'
            f'<div class="hexs">{hexs}</div>'
            f'<p class="facts">Herkunft: {E(g.get("inspiration",""))} · Schrift: {E(g["schrift"])} · Ecken: {E(g["ecken"])} · Symbole: {E(g["symbole"])}</p>'
            f'<p class="why">{E(g["satz"])}</p>{emp}<span class="sel">Klicken zum Anwenden</span></div></button>')


def vcard(s, n, v):
    if n == 1:
        return (f'<article class="vc mf" id="{v["id"]}"><span class="vn">Variante 1</span><span class="mk mf">So macht es der Marktführer (Hevy)</span>'
                f'<div class="shot t-hevy">{v["fn"]()}</div><h3>{E(v["name"])}</h3><p>{E(v["text"])}</p><p class="alt">{E(HEVY_NOTE)}</p></article>')
    em = v.get("empf")
    badge = '<span class="mk em">★ Empfehlung</span>' if em else ""
    why = f'<p class="gr"><b>Warum Empfehlung:</b> {E(v["grund"])}</p>' if em else ""
    return (f'<article class="vc{" em" if em else ""}" id="{v["id"]}"><span class="vn">Variante {n} · eigene</span>{badge}'
            f'<div class="shot">{v["fn"]()}</div><h3>{E(v["name"])}</h3><p><b>Anders als der Marktführer:</b> {E(v["text"])}</p>{why}'
            f'<p class="alt">Herkunft: {E(v.get("alt", "neu"))}</p></article>')


def page():
    names = json.dumps({g["id"]: g["name"] for g in GRUND}, ensure_ascii=False)
    secs = []
    for k, s in enumerate(SCREENS, 1):
        cards = "".join(vcard(s, n, v) for n, v in enumerate(s["v"], 1))
        secs.append(f'<section class="band" id="b{k}"><div class="wrap"><h2>{k} · {E(s["name"])}</h2><p class="lead">{E(s["frage"])}</p>'
                    f'<div class="row">{cards}</div></div></section>')
    dots = "".join(f'<button type="button" class="t-{g["id"]}" data-set="{g["id"]}" aria-pressed="false" title="{E(g["name"])}" aria-label="{E(g["name"])}"></button>' for g in GRUND)
    return f"""<!doctype html>
<html lang="de">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>Satzbuch Design-Auswahl</title>
<meta name="description" content="Auswahlseite für das Krafttraining-Tagebuch Satzbuch: fünf Grunddesigns zum Umschalten und sieben Bildschirme mit je fünf Varianten, eine davon als Vergleich mit dem Marktführer, eine als Empfehlung.">
<link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="{FONTS}">
<style>{CSS}
{theme_css()}
</style>
</head>
<body data-theme="{EMPF_GRUND['id']}">
<header class="top"><div class="wrap">
<h1>Satzbuch: Design auswählen</h1>
<p class="marks">Zwei Zeichen helfen beim Vergleich: <span class="mk mf">So macht es der Marktführer (Hevy)</span> zeigt nur zum Vergleich nachgezeichnet, wie die erfolgreichste Trainings-App den Bildschirm aufbaut (wird nie gebaut), und <span class="mk em">★ Empfehlung</span> markiert in jeder Reihe die Variante, die wir bauen würden.</p>
<p>Oben zuerst das Grunddesign wählen (Farben, Schrift, Ecken, Symbole): ein Klick färbt alle eigenen Bildschirme darunter sofort um; die Nachzeichnung des Marktführers bleibt in dessen Aussehen (Blau auf Weiß). Danach je Bildschirm eine Variante wählen, zum Beispiel „Wettkampfscheibe; Verlauf 3, Training 3 …“. Alle Namen und Zahlen sind Beispiele.</p>
</div></header>
<div class="sticky"><div class="wrap"><b>Grunddesign:</b><div class="dotsel">{dots}</div><span class="cur" id="cur"></span></div></div>
<section class="band" id="grund"><div class="wrap"><h2>Grunddesign wählen</h2>
<p class="lead">Fünf deutlich verschiedene Welten. Gedacht für das Studio: helles oder grelles Licht, verschwitzte Hände, kurze Blicke zwischen zwei Sätzen, und Lust aufs nächste Training.</p>
<div class="gds">{"".join(gd_card(g) for g in GRUND)}</div></div></section>
{"".join(secs)}
<footer><div class="wrap">Stand 14.12.2026 · Quelle: Apps/Haltungscheck/entwuerfe/bauen2.py · Leitbild und Belege: LEITBILD.md, leitbild-recherche.md · Die Nachzeichnungen des Marktführers beruhen auf Hilfe-Texten und Testberichten (die Seiten des Marktführers waren nicht direkt abrufbar), Einzelheiten können abweichen.</div></footer>
<script>{JS % (names, EMPF_GRUND['id'], EMPF_GRUND['id'])}</script>
</body>
</html>
"""


def empfehlung():
    g = EMPF_GRUND
    v = g["v"]
    return {
        "grunddesign": {
            "id": g["id"], "name": g["name"],
            "farben": {"akzent": v["ac"], "akzent2": v["ac2"], "hintergrund": v["bg"], "flaeche": v["sf"], "text": v["tx"]},
            "schrift": "Teko 600 für Titel (Großbuchstaben) und alle Zahlen, Archivo 400/600/700 für Text; beide Schriften (SIL OFL) werden in die App eingebettet, bis dahin SF Pro .condensed als Ersatz",
            "ecken": "3 pt Karten, Bänder, Knöpfe und Felder; 2 pt Chips; Satz-Punkte rund wie Scheiben; Karten mit 1 pt Rand #34363D statt Schatten",
            "begruendung": g["satz"] + " " + g["grund"],
            "weitere_farben": {"flaeche2": v["sf2"], "text_gedaempft": v["mu"], "linie": v["ln"], "auf_akzent": v["onac"],
                               "akzent_hell": v["acs"], "akzent_hell_text": v["acst"], "satz_erledigt": v["done"], "leiste": v["bar"]},
            "symbole": "SF Symbols in Strichstärke .bold/.heavy, eckige Enden; aktiver Reiter in Akzentfarbe mit Strich darüber (keine Kapsel)",
        },
        "bildschirme": [
            {"bildschirm": s["name"], "empfehlung_id": e["id"], "name": e["name"], "begruendung": e["grund"], "aufbau": e["aufbau"]}
            for s in SCREENS for e in s["v"] if e.get("empf")
        ],
    }


def readme():
    L = ["# Satzbuch (Trainings-Tagebuch): Design-Auswahl", "",
         "Stand 14.12.2026 · Regeln des Inhabers vom 14.12.2026 · Leitbild `../LEITBILD.md` (Hevy).",
         "Seite: `auswahl.html` (neu gebaut mit `python3 bauen2.py`, schreibt auch `empfehlung.json` und diese Datei).",
         "Frühere Seite und Rangliste (Platz 1–4, Satz A/B): `bauen.py`, `rangliste.json`, `satz-a.html`, `satz-b.html` bleiben als Rohmaterial liegen.",
         "Bitte wählen: ein Grunddesign und je Bildschirm eine Variante. Bis dahin wird mit den Empfehlungen gebaut (`empfehlung.json`).", "",
         "Zeichen: **So macht es der Marktführer (Hevy)** = Variante 1, nur zum Vergleich nachgezeichnet, wird nie gebaut (keine Logos, Bilder, Texte).",
         "**Empfehlung** = die Variante, die wir bauen würden (beste Bedienung, erfolgreiches Aussehen, eigenständig).", "",
         "## Grunddesigns", ""]
    for g in GRUND:
        v = g["v"]
        mark = " · **Empfehlung**" if g["empf"] else ""
        L.append(f'- **{g["name"]}** ({g["art"]}){mark}: Akzent `{v["ac"]}`, Akzent 2 `{v["ac2"]}`, Hintergrund `{v["bg"]}`, Fläche `{v["sf"]}`, Text `{v["tx"]}`; '
                 f'Schrift {g["schrift"]}; Ecken {g["ecken"]}; Symbole {g["symbole"]}. {g["satz"]}' + (f' Warum Empfehlung: {g["grund"]}' if g["empf"] else ""))
    L += ["", "Nicht gewählt als Grundfarbe: erdig, grün, rost (Regel des Inhabers) und Blau auf Weiß (zu nah am Marktführer).", ""]
    for k, s in enumerate(SCREENS, 1):
        L += [f"## {k} · {s['name']}", ""]
        for n, v in enumerate(s["v"], 1):
            if n == 1:
                L.append(f'1. **{v["id"]} · So macht es der Marktführer:** {v["name"]}. {v["text"]}')
            else:
                tag = " · **Empfehlung**" if v.get("empf") else ""
                L.append(f'{n}. **{v["id"]} · {v["name"]}**{tag} (Herkunft: {v.get("alt", "neu")}): {v["text"]}')
                if v.get("empf"):
                    L.append(f'   - Warum: {v["grund"]}')
                    L.append(f'   - Aufbau: {v["aufbau"]}')
        L.append("")
    L += ["## Abweichungen von der alten Rangliste", "",
          "- Verlauf: Start-A1 war Platz 1, ist aber am nächsten am Marktführer (Karten wie im Strom). Empfehlung jetzt Serien-Band und Zeitleiste (aus Start-B2, mit Zahlen je Training).",
          "- Training: Training-B1 war Platz 1, ist aber die Tabelle des Marktführers mit größeren Feldern. Empfehlung jetzt Fokus-Übung (B2 und B1 vereint, andere Übungen bleiben eingeklappt sichtbar).",
          "- Leiste: Leiste-A1 war „wie beim Leitbild“; sie ist jetzt durch Variante 1 vertreten. Empfehlung „Als Nächstes“ (1 Tipp bis zur Routine).",
          "- Übung (B1), Statistik (B1), Gesamtbild (A2): Platz 1 bleibt Empfehlung, weil diese nicht dem Marktführer gleichen.",
          "- Ich: Ich-B1 war „wie beim Leitbild“. Empfehlung jetzt Wochenziel und Kacheln (aus Ich-A2, Abo nur noch als kleine Zeile).", ""]
    return "\n".join(L)


if __name__ == "__main__":
    out = page()
    (D / "auswahl.html").write_text(out)
    (D / "empfehlung.json").write_text(json.dumps(empfehlung(), ensure_ascii=False, indent=1) + "\n")
    (D / "README.md").write_text(readme())
    print("auswahl.html", len(out), "Zeichen")
