from common import *

def bar(vals, h=12, rand=2):
    segs = "".join(f'<i style="flex:{v};background:{c}"></i>' for v, (_, c) in zip(vals, FACH))
    return f'<div style="display:flex;height:{h}px;border:solid var(--fg);border-width:{rand}px 0">{segs}</div>' if rand else f'<div style="display:flex;gap:2px;height:{h}px">{segs}</div>'

def summe(t):
    return t[1] + t[2] + t[3] + t[4]

# ---------- V1 Marktführer: Grundstoff/Zusatzstoff, Themenliste mit Prozentbalken ----------
def mf_zeile(t):
    pct = round(t[4] / summe(t) * 100)
    return (f'<div style="display:flex;align-items:center;gap:12px;padding:11px 16px;border-bottom:1px solid var(--line)"><div style="flex:1">'
            f'<div style="display:flex;justify-content:space-between;font-size:15px"><span>{t[0]}</span><span style="color:var(--mute)">{pct} %</span></div>'
            f'<div style="height:5px;border-radius:3px;background:var(--line);margin-top:6px"><div style="width:{pct}%;height:5px;border-radius:3px;background:var(--ac)"></div></div></div>'
            f'<svg width="8" height="14" viewBox="0 0 8 14" style="fill:none;stroke:var(--mute);stroke-width:2"><path d="M1 1l6 6-6 6"/></svg></div>')

v1 = wrap(sb() +
    '<div style="padding:4px 16px 10px;font-size:26px;font-weight:700">Lernen</div>'
    '<div style="margin:0 16px 12px;display:flex;border:1px solid var(--ac);border-radius:8px;overflow:hidden;font-size:14px;font-weight:600">'
    '<div style="flex:1;text-align:center;padding:8px;background:var(--ac);color:var(--onac)">Grundstoff</div><div style="flex:1;text-align:center;padding:8px;color:var(--ac)">Zusatzstoff B</div></div>'
    '<div style="border-top:1px solid var(--line)">' + "".join(mf_zeile(t) for t in THEMEN) + '</div>'
    '<div style="padding:14px 16px 6px;font-size:13px;color:var(--mute)">WEITERE</div>'
    + "".join(f'<div style="padding:12px 16px;border-top:1px solid var(--line);font-size:15px;display:flex;justify-content:space-between"><span>{a}</span><span style="color:var(--mute)">{b}</span></div>'
              for a, b in [("Markierte Fragen", "12"), ("Fehlerfragen", "96")]) + tabs_mf("Lernen"))

# ---------- V2 Empfehlung: jede Themen-Fahrbahn, unsicherste zuerst ----------
ZU = ' <span style="font-size:11px;padding:1px 6px;margin-left:4px;background:var(--ac);color:var(--onac)">ZUERST</span>'
sortiert = sorted(THEMEN, key=lambda t: -t[2] / summe(t))
def fahrbahn(t, first):
    return (f'<p style="display:flex;justify-content:space-between;margin:14px 0 5px"><b style="font-size:15.5px;color:var(--fg)">{t[0]}{ZU if first else ""}</b>'
            f'<span><b style="color:var(--bad)">{t[2]} unsicher</b> · {t[4]}/{summe(t)} sicher</span></p>' + bar(t[1:]))

v2 = wrap(sb() +
    '<div style="padding:2px 20px 0">'
    f'<div style="display:flex;justify-content:space-between;align-items:baseline"><div style="{H};font-size:34px;font-weight:700">Themen</div>'
    '<div style="font-size:13px;color:var(--mute)">8 Bereiche · 1.127 Fragen</div></div>'
    '<div style="display:flex;gap:14px;font-size:12px;margin:6px 0 4px">' + "".join(
        f'<span style="display:flex;gap:5px;align-items:center"><span style="width:12px;height:12px;background:{c}"></span>{n}</span>' for n, c in FACH) + '</div>'
    '<div style="font-size:12.5px;color:var(--mute)">Unsicherste zuerst. Antippen = nur dieses Thema fahren.</div>'
    + '<div style="font-size:12.5px;color:var(--mute)">' + "".join(fahrbahn(t, i == 0) for i, t in enumerate(sortiert)) +
    '</div></div><div style="position:absolute;left:20px;right:20px;bottom:98px">' + btn("96 unsichere üben", "height:52px;font-size:17px") + '</div>'
    + tabs("Themen"))

# ---------- V3 Karteikasten: vier Fächer als Kastenfächer, Themen als Reiter darunter ----------
def fach(n, lab, tage, col, cnt):
    lines = "".join(f'<div style="height:3px;background:{col};margin-top:4px;opacity:{1 - i * 0.12:.2f}"></div>' for i in range(min(7, max(1, cnt // 60))))
    return (f'<div style="flex:1;border:2px solid var(--fg);border-top:8px solid {col};border-radius:var(--radius);padding:10px 8px;min-height:190px;position:relative;background:var(--card)">'
            f'<div style="font-size:11px;font-weight:800;letter-spacing:.06em">{f"FACH {n}" if n else "VORRAT"}</div><div style="font-size:14px;font-weight:700">{lab}</div>'
            f'<div style="{H};font-size:30px;font-weight:700;margin-top:8px">{cnt}</div>'
            f'<div style="position:absolute;left:8px;right:8px;bottom:36px">{lines}</div>'
            f'<div style="position:absolute;left:8px;bottom:9px;font-size:11px;color:var(--mute)">{tage}</div></div>')

v3 = wrap(sb() +
    f'<div style="padding:2px 18px 0"><div style="{H};font-size:30px;font-weight:700">Lernkasten</div>'
    '<div style="font-size:14px;color:var(--mute);margin:2px 0 14px">Richtig = ein Fach weiter. Falsch = zurück in Fach 1.</div>'
    '<div style="display:flex;gap:6px">' + fach(0, "neu", "noch offen", "var(--line)", 412) + fach(1, "unsicher", "heute", "var(--bad)", 96)
    + fach(2, "fast", "in 3 Tagen", "var(--warn)", 188) + fach(3, "sicher", "in 7 Tagen", "var(--ok)", 431) + '</div>'
    f'<div style="{H};font-size:18px;font-weight:700;margin-top:24px">Nach Thema</div>'
    '<div style="display:flex;flex-wrap:wrap;gap:8px;margin-top:10px;font-size:14px">' + "".join(
        f'<div style="padding:9px 12px;border:2px solid var(--{"fg);font-weight:800" if t[2] > 20 else "line)"};border-radius:var(--radius)">'
        f'{t[0]} <b style="color:var(--bad)">{t[2]}</b></div>' for t in THEMEN) + '</div>'
    '<div style="font-size:12.5px;color:var(--mute);margin-top:10px">Rote Zahl = unsichere Fragen in diesem Thema.</div>'
    '</div>' + tabs("Themen"))

# ---------- V4 Tabelle: Themen × Fächer mit Zahlen ----------
mx = 96
def zelle(v, c):
    return f'<td style="box-shadow:inset 0 -{min(36, round(v / mx * 36))}px {c}">{v}</td>'

v4 = wrap(sb() +
    f'<div style="padding:2px 16px 12px"><div style="{H};font-size:30px;font-weight:700">Themen</div>'
    '<div style="font-size:13px;color:var(--mute)">Fragen je Fach. Die Säule in jeder Zelle zeigt die Menge.</div></div>'
    '<table cellpadding="8" cellspacing="0" style="margin:0 16px;width:358px;border-collapse:collapse;font-size:14px;text-align:right;font-weight:700;color:var(--fg)">'
    '<tr style="font-size:12px;color:var(--mute);font-weight:400;border-bottom:2px solid var(--fg)"><td style="text-align:left;padding-left:0">Thema</td>'
    + "".join(f'<td>{n}</td>' for n, _ in FACH) + '</tr>' + "".join(
        f'<tr style="border-bottom:1px solid var(--line)"><td style="text-align:left;font-weight:400;padding-left:0">{t[0]}</td>'
        + "".join(zelle(v, "var(--card)" if i == 0 else c) for i, (v, (_, c)) in enumerate(zip(t[1:], FACH))) + '</tr>' for t in THEMEN) +
    '<tr style="border-bottom:2px solid var(--fg)"><td style="text-align:left;padding-left:0">Gesamt</td>' + "".join(f'<td>{v}</td>' for v in (412, 96, 188, 431)) + '</tr></table>'
    '<div style="margin:16px 16px 0;font-size:14px;line-height:1.4">Am meisten offen: <b>Vorfahrt</b> (31 unsicher). Antippen einer Zeile startet nur dieses Thema.</div>'
    + tabs("Themen"))

# ---------- V5 Schildformen: jedes Thema mit eigener Zeichenform, Anteil sicher als Zahl ----------
FORM = ["dreieck", "quadrat", "achteck", "raute", "kreis", "quadrat", "kreis", "raute"]
def sym(f):
    return f'<svg width="22" height="22" viewBox="0 0 22 22" style="fill:none;stroke:var(--fg);stroke-width:2">{SHAPES[f]}</svg>'

v5 = wrap(sb() +
    f'<div style="padding:2px 20px 0"><div style="display:flex;justify-content:space-between;align-items:baseline"><b style="{H};font-size:30px">Themen</b><span style="font-size:13px;color:var(--mute)">Anteil sicher</span></div>'
    '<div style="display:flex;border:2px solid var(--fg);border-radius:var(--radius);margin:10px 0 6px;font-size:14px;font-weight:700;overflow:hidden">'
    '<div style="flex:1;padding:8px;text-align:center;background:var(--fg);color:var(--bg)">Alle 8</div><div style="flex:1;padding:8px;text-align:center">Nur unsichere</div></div>'
    + "".join(
        f'<div style="display:flex;gap:12px;align-items:center;padding:10px 0;border-bottom:1px solid var(--line)">{sym(f)}<div style="flex:1">'
        f'<b style="font-size:15px">{t[0]}</b><div style="margin-top:5px">' + bar(t[1:], 6, 0) +
        f'</div></div><b style="width:60px;text-align:right;{H};font-size:20px">{round(t[4] / summe(t) * 100)} %</b></div>'
        for t, f in zip(THEMEN, FORM)) +
    '</div>' + tabs("Themen"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Themenliste mit Prozent", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24: Umschalter Grundstoff/Zusatzstoff, Liste der Themenbereiche mit Prozent-Balken, darunter markierte Fragen und Fehlerfragen."),
    dict(name="Themen-Fahrbahnen", marke="empfehlung", html=v2,
         text="Jedes Thema als eigene kleine Fahrbahn mit den vier Fächern (neu/unsicher/fast/sicher), sortiert nach „am unsichersten zuerst“, mit einem Knopf für alle unsicheren Fragen."),
    dict(name="Karteikasten", marke="", html=v3,
         text="Die vier Fächer stehen als Kastenfächer nebeneinander mit dem Wiederholungs-Abstand; Themen sind nur noch Reiter darunter."),
    dict(name="Tabelle Thema × Fach", marke="", html=v4,
         text="Eine dichte Zahlentabelle mit Säulen in den Zellen – alle 32 Werte auf einen Blick statt Prozent-Balken."),
    dict(name="Schildformen", marke="", html=v5,
         text="Jedes Thema mit eigener Verkehrszeichen-Form, dünner Vier-Fächer-Streifen und „x % sicher“ rechts groß; Umschalter Alle/Nur unsichere statt Grundstoff/Zusatzstoff."),
]
