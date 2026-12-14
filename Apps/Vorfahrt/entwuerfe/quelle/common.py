"""Gemeinsame Bausteine für die Vorfahrt-Entwürfe (nur Generator, kein Liefergegenstand)."""

H = "font-family:var(--font-head)"
ROOT = '<div style="width:390px;height:844px;position:relative;overflow:hidden;background:var(--bg);color:var(--fg);font-family:var(--font)">'


def wrap(inner):
    return ROOT + inner + "</div>"


def sb():
    return ('<div style="height:44px;display:flex;justify-content:space-between;align-items:center;padding:0 26px 0 32px;font-size:15px;font-weight:700">'
            '<span>9:41</span><svg width="62" height="12" viewBox="0 0 62 12" style="fill:currentColor"><path d="M0 9h3v3H0zM5 6h3v6H5zM10 3h3v9h-3zM15 0h3v12h-3z"/>'
            '<rect x="36" y="1" width="22" height="10" rx="2.5" style="fill:none;stroke:currentColor"/><rect x="38" y="3" width="15" height="6" rx="1"/></svg></div>')


# Eigene Menüleiste: Fahrbahn mit gestrichelter Leitlinie, Verkehrszeichen-Formen als Symbole
SHAPES = {
    "raute": '<path d="M11 1.5L20.5 11L11 20.5L1.5 11Z"/>',
    "quadrat": '<rect x="2.5" y="2.5" width="17" height="17"/>',
    "achteck": '<path d="M7.3 1.5h7.4l5.3 5.3v7.4l-5.3 5.3H7.3L2 14.2V6.8Z"/>',
    "dreieck": '<path d="M11 2.5L20.5 19.5H1.5Z"/>',
    "kreis": '<circle cx="11" cy="11" r="9"/>',
}
TABS = [("Heute", "raute"), ("Themen", "quadrat"), ("Prüfung", "achteck"), ("Schilder", "dreieck"), ("Ich", "kreis")]


def tabs(active):
    out = ['<div style="position:absolute;left:0;right:0;bottom:0;height:82px;background:var(--card);border-top:3px dashed var(--line);display:flex;padding:0 6px;font-size:11.5px;color:var(--mute);text-align:center">']
    for name, sh in TABS:
        on = name == active
        st = "fill:var(--ac);stroke:var(--fg);stroke-width:1.5" if on else "fill:none;stroke:var(--mute);stroke-width:2"
        out.append(f'<p style="flex:1;margin:0{";font-weight:800;color:var(--fg)" if on else ""}"><i style="display:block;width:30px;height:4px;margin:-3px auto 9px{";background:var(--ac)" if on else ""}"></i>'
                   f'<svg width="22" height="22" viewBox="0 0 22 22" style="{st}">{SHAPES[sh]}</svg><br>{name}</p>')
    out.append("</div>")
    return "".join(out)


MF_ICONS = {
    "Start": '<path d="M3 11L12 3l9 8v10h-6v-6H9v6H3Z"/>',
    "Lernen": '<path d="M3 5h7a2 2 0 012 2v13a2 2 0 00-2-2H3ZM21 5h-7a2 2 0 00-2 2v13a2 2 0 012-2h7Z"/>',
    "Prüfung": '<path d="M6 3h12v18H6ZM9 8h6M9 12h6M9 16h4"/>',
    "Statistik": '<path d="M4 20V11M10 20V5M16 20v-7M21 20H3"/>',
    "Mehr": '<path d="M5 12h.1M12 12h.1M19 12h.1"/>',
}


def tabs_mf(active):
    out = ['<div style="position:absolute;left:0;right:0;bottom:0;height:82px;background:var(--card);border-top:1px solid var(--line);display:flex">']
    for name, p in MF_ICONS.items():
        c = "var(--ac)" if name == active else "var(--mute)"
        sw = "3.5" if name == "Mehr" else "1.8"
        out.append(f'<div style="flex:1;text-align:center;padding-top:9px;color:{c}"><svg width="24" height="24" viewBox="0 0 24 24" '
                   f'style="fill:none;stroke:currentColor;stroke-width:{sw};stroke-linecap:round;stroke-linejoin:round">{p}</svg>'
                   f'<div style="font-size:10.5px">{name}</div></div>')
    out.append("</div>")
    return "".join(out)


# Verkehrszeichen (Schildfarben über --sr/--sw/--sy, damit auch sie zum Stil gehören)
def vg(w=40):
    h = round(w * 0.9)
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 40 36"><path d="M3 3H37L20 33Z" style="fill:var(--sw);stroke:var(--sr);stroke-width:4.5;stroke-linejoin:round"/></svg>')


def stopp(w=40):
    return (f'<svg width="{w}" height="{w}" viewBox="0 0 40 40"><path d="M12 1h16l11 11v16L28 39H12L1 28V12Z" style="fill:var(--sr)"/>'
            f'<text x="20" y="24.5" text-anchor="middle" style="fill:var(--sw);font:700 11px var(--font)">STOP</text></svg>')


def vstr(w=40):
    return (f'<svg width="{w}" height="{w}" viewBox="0 0 40 40"><path d="M20 1L39 20L20 39L1 20Z" style="fill:var(--sw)"/>'
            f'<path d="M20 8L32 20L20 32L8 20Z" style="fill:var(--sy)"/></svg>')


def gefahr(w=40, txt="!"):
    h = round(w * 0.9)
    return (f'<svg width="{w}" height="{h}" viewBox="0 0 40 36"><path d="M20 3L37 33H3Z" style="fill:var(--sw);stroke:var(--sr);stroke-width:4.5;stroke-linejoin:round"/>'
            f'<text x="20" y="29" text-anchor="middle" style="fill:var(--sk);font:800 15px var(--font)">{txt}</text></svg>')


def fp_sign(n, w=30):
    """Fehlerpunkte als kleines Warndreieck mit Zahl."""
    return (f'<svg width="{w}" height="{round(w*0.9)}" viewBox="0 0 40 36"><path d="M20 3L37 33H3Z" style="fill:var(--ac);stroke:var(--fg);stroke-width:3;stroke-linejoin:round"/>'
            f'<text x="20" y="29" text-anchor="middle" style="fill:var(--onac);font:800 17px var(--font)">{n}</text></svg>')


def szene(h=190, extra=""):
    """Gezeichnete Verkehrsszene: Wohnstraße, parkende Autos, Ball, Kind."""
    return (f'<svg width="100%" height="{h}" viewBox="0 0 360 200" preserveAspectRatio="xMidYMid slice" style="display:block">'
            '<rect width="360" height="200" style="fill:var(--card)"/>'
            '<path d="M128 0h104l80 200H48Z" style="fill:var(--line)"/>'
            '<path d="M180 0V200" style="stroke:var(--sw);stroke-width:4;stroke-dasharray:18 16"/>'
            '<rect x="218" y="28" width="30" height="50" rx="6" style="fill:var(--mute)"/>'
            '<rect x="236" y="110" width="40" height="70" rx="8" style="fill:var(--mute)"/>'
            '<rect x="223" y="38" width="20" height="12" rx="2" style="fill:var(--card)"/>'
            '<rect x="242" y="124" width="28" height="16" rx="3" style="fill:var(--card)"/>'
            '<circle cx="208" cy="97" r="8" style="fill:var(--sr)"/>'
            '<circle cx="262" cy="84" r="7" style="fill:var(--fg)"/><rect x="255" y="92" width="14" height="22" rx="5" style="fill:var(--fg)"/>'
            '<path d="M96 200q84-40 168 0Z" style="fill:var(--ac)"/>' + extra + '</svg>')


def foto_schild(h=300):
    """Gezeichnetes Kamerafoto: Mast mit Schild 'Vorfahrt gewähren', Erkennungsrahmen."""
    return (f'<svg width="100%" height="{h}" viewBox="0 0 390 300" preserveAspectRatio="xMidYMid slice" style="display:block">'
            '<rect width="390" height="300" style="fill:var(--card)"/>'
            '<path d="M0 230h390v70H0Z" style="fill:var(--line)"/><path d="M0 222h390" style="stroke:var(--mute);stroke-width:4"/>'
            '<path d="M40 230V120M320 230V90" style="stroke:var(--mute);stroke-width:2;opacity:.5"/>'
            '<rect x="191" y="140" width="8" height="90" style="fill:var(--mute)"/>'
            '<path d="M150 62H240L195 142Z" style="fill:var(--sw);stroke:var(--sr);stroke-width:10;stroke-linejoin:round"/>'
            '<path d="M128 44v-14h14M248 30h14v14M262 150v14h-14M142 164h-14v-14" style="fill:none;stroke:var(--ac);stroke-width:4"/>'
            '</svg>')


THEMEN = [
    # name, neu, unsicher, fast, sicher
    ("Gefahrenlehre", 38, 22, 41, 89),
    ("Verhalten im Verkehr", 70, 14, 40, 96),
    ("Vorfahrt", 21, 31, 24, 34),
    ("Verkehrszeichen", 52, 10, 30, 88),
    ("Umweltschutz", 30, 2, 8, 20),
    ("Betrieb der Fahrzeuge", 66, 6, 15, 23),
    ("Technik", 92, 8, 20, 40),
    ("Eignung", 43, 3, 10, 41),
]
FACH = [("neu", "var(--line)"), ("unsicher", "var(--bad)"), ("fast", "var(--warn)"), ("sicher", "var(--ok)")]


def strasse(vals=(412, 96, 188, 431), h=36, rand=3, mitte=True):
    """Lernkasten als Fahrbahn: vier Abschnitte, Randlinien, gestrichelte Mitte."""
    segs = "".join(f'<div style="flex:{v};background:{c}"></div>' for v, (_, c) in zip(vals, FACH))
    mid = (f'<div style="position:absolute;left:0;right:0;top:{h//2-1}px;border-top:2px dashed var(--bg)"></div>' if mitte else "")
    return (f'<div style="position:relative;display:flex;height:{h}px;border-top:{rand}px solid var(--fg);border-bottom:{rand}px solid var(--fg)">'
            f'{segs}{mid}</div>')


def spanne(lo=63, hi=78, h=14):
    return (f'<div style="position:relative;height:{h}px;border:1.5px solid var(--fg)">'
            f'<div style="position:absolute;left:{lo}%;width:{hi-lo}%;top:0;bottom:0;background:var(--ac)"></div>'
            f'<div style="position:absolute;left:85%;top:-6px;bottom:-6px;border-left:2px dashed var(--fg)"></div></div>'
            f'<div style="position:relative;height:16px;font-size:11px;color:var(--mute);margin-top:4px">'
            f'<span style="position:absolute;left:0">0</span><span style="position:absolute;left:46%">50</span>'
            f'<span style="position:absolute;left:78%">sicher ab 85</span></div>')


def btn(txt, extra="", arrow=True):
    a = ('<svg width="22" height="16" viewBox="0 0 22 16" style="fill:none;stroke:currentColor;stroke-width:2.6"><path d="M0 8h19M13 2l6 6-6 6"/></svg>' if arrow else "")
    return (f'<div style="display:flex;justify-content:space-between;align-items:center;height:58px;padding:0 20px;background:var(--ac);color:var(--onac);'
            f'border-radius:var(--radius);font-weight:800;font-size:18px;{H};{extra}"><span>{txt}</span>{a}</div>')
