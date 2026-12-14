from common import *

# ---------- V1 Marktführer (grau): Grundstoff/Zusatzstoff, Themenliste mit Prozentbalken ----------
def mf_zeile(t):
    pct = round(t[4] / summe(t) * 100)
    return (f'<div style="display:flex;align-items:center;gap:12px;padding:11px 16px;border-bottom:1px solid var(--line)"><div style="flex:1">'
            f'<div style="display:flex;justify-content:space-between;font-size:15px"><span>{t[0]}</span><span style="color:var(--mute)">{pct} %</span></div>'
            f'<div style="height:5px;border-radius:3px;background:var(--line);margin-top:6px"><div style="width:{pct}%;height:5px;border-radius:3px;background:var(--ac)"></div></div></div>'
            f'<svg width="8" height="14" viewBox="0 0 8 14" style="fill:none;stroke:var(--mute);stroke-width:2"><path d="M1 1l6 6-6 6"/></svg></div>')

v1 = wrap_mf(sb() +
    '<div style="padding:4px 16px 10px;font-size:26px;font-weight:700">Lernen</div>'
    '<div style="margin:0 16px 12px;display:flex;border:1px solid var(--ac);border-radius:8px;overflow:hidden;font-size:14px;font-weight:600">'
    '<div style="flex:1;text-align:center;padding:8px;background:var(--ac);color:var(--onac)">Grundstoff</div><div style="flex:1;text-align:center;padding:8px;color:var(--ac)">Zusatzstoff B</div></div>'
    '<div style="border-top:1px solid var(--line)">' + "".join(mf_zeile(t) for t in THEMEN) + '</div>'
    '<div style="padding:14px 16px 6px;font-size:13px;color:var(--mute)">WEITERE</div>'
    + "".join(f'<div style="padding:12px 16px;border-top:1px solid var(--line);font-size:15px;display:flex;justify-content:space-between"><span>{a}</span><span style="color:var(--mute)">{b}</span></div>'
              for a, b in [("Markierte Fragen", "12"), ("Fehlerfragen", "96")]) + tabs_mf("Lernen"))

sortiert = sorted(THEMEN, key=lambda t: -t[2] / summe(t))
FILTER = ["Alle", "Unsicher", "Zahlenfragen", "Nie gesehen"]

def filter_text(active=0):
    return ('<div style="display:flex;gap:18px;font-size:14px;margin-top:16px;white-space:nowrap;border-bottom:1px solid var(--line)">' + "".join(
        f'<div style="padding-bottom:10px;{"color:var(--fg);box-shadow:inset 0 -1.5px 0 var(--fg)" if i == active else "color:var(--mute)"}">{f}</div>'
        for i, f in enumerate(FILTER)) + '</div>')

# ---------- V2 Empfehlung: unsicherste zuerst, feine Vier-Fächer-Linie, große leichte Zahl rechts ----------
def zeile(t):
    return (f'<div style="display:flex;gap:18px;align-items:center;padding:13px 0;border-bottom:1px solid var(--line)">'
            f'<div style="flex:1"><div style="font-size:15.5px">{t[0]}</div><div style="margin-top:8px">{kasten_linie(t[1:], 3, 2)}</div></div>'
            f'<div style="width:52px;text-align:right"><div style="font-size:24px;font-weight:300;line-height:1">{t[2]}</div>'
            f'<div style="font-size:11px;color:var(--mute);margin-top:3px">unsicher</div></div></div>')

v2 = wrap(sb() +
    '<div style="padding:10px 24px 0">'
    '<div style="display:flex;justify-content:space-between;align-items:baseline">' + big("Themen", 32, 300) + label("1.127 Fragen") + '</div>'
    + filter_text(0) +
    label("Unsicherste zuerst. Antippen = nur dieses Thema.", "margin-top:12px") +
    "".join(zeile(t) for t in sortiert[:7]) +
    '</div><div style="position:absolute;left:24px;right:24px;bottom:100px">' + btn("96 unsichere üben") + '</div>'
    + tabs("Themen"))

# ---------- V3 Lernkasten zuerst: vier Fächer als große leichte Zahlen in einer Reihe, Themen kompakt ----------
FAECHER = [("neu", 412, "noch nie"), ("unsicher", 96, "morgen"), ("fast", 188, "in 3 Tagen"), ("sicher", 431, "in 7 Tagen")]
fach_reihe = ('<div style="display:flex;margin-top:22px">' + "".join(
    f'<div style="flex:1;padding:0 0 0 {0 if i == 0 else 12}px;{"border-left:1px solid var(--line);" if i else ""}">'
    f'<div style="width:18px;height:3px;border-radius:2px;background:{c}"></div>'
    f'<div style="font-size:30px;font-weight:300;letter-spacing:-.02em;margin-top:10px">{n}</div>'
    f'<div style="font-size:13px;margin-top:2px">{lab}</div><div style="font-size:11.5px;color:var(--mute)">{w}</div></div>'
    for i, ((lab, n, w), (_, c)) in enumerate(zip(FAECHER, FACH))) + '</div>')

def kurz(t):
    return (f'<div style="display:flex;justify-content:space-between;align-items:center;padding:12px 0;border-bottom:1px solid var(--line);font-size:15px">'
            f'<span>{t[0]}</span><span style="display:flex;gap:12px;align-items:center;color:var(--mute);font-size:13.5px">{t[2]} unsicher{CHEV}</span></div>')

v3 = wrap(sb() +
    '<div style="padding:10px 24px 0">'
    + big("Lernkasten", 32, 300) +
    label("Jede Frage wandert nach rechts, wenn du sie richtig hast.", "margin-top:8px") + fach_reihe +
    '<div style="margin-top:18px">' + kasten_linie(h=4) + '</div>'
    '<div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:34px"><div style="font-size:15px;font-weight:600">Nach Thema</div>' + label("unsicherste zuerst") + '</div>'
    + "".join(kurz(t) for t in sortiert[:6]) +
    '</div>' + tabs("Themen"))

# ---------- V4 Punktdiagramm: je Thema ein Punkt auf 0–100 % sicher ----------
def punkt(t):
    pct = round(t[4] / summe(t) * 100)
    return (f'<div style="padding:12px 0"><div style="display:flex;justify-content:space-between;font-size:14.5px"><span>{t[0]}</span>'
            f'<span style="font-weight:300;font-size:18px">{pct} %</span></div>'
            f'<div style="position:relative;height:14px;margin-top:6px"><div style="position:absolute;left:0;right:0;top:6px;height:1px;background:var(--line)"></div>'
            f'<div style="position:absolute;left:85%;top:2px;width:1px;height:10px;background:var(--mute)"></div>'
            f'<div style="position:absolute;left:0;width:{pct}%;top:6px;height:1.5px;background:var(--fg)"></div>'
            f'<div style="position:absolute;left:calc({pct}% - 5px);top:2px;width:10px;height:10px;border-radius:50%;background:var(--fg)"></div></div></div>')

nach_sicher = sorted(THEMEN, key=lambda t: t[4] / summe(t))
v4 = wrap(sb() +
    '<div style="padding:10px 24px 0">'
    '<div style="display:flex;justify-content:space-between;align-items:baseline">' + big("Themen", 32, 300) +
    '<div style="font-size:13px;color:var(--mute)">Strich = sicher ab 85 %</div></div><div style="height:12px"></div>'
    + "".join(punkt(t) for t in nach_sicher) +
    '</div><div style="position:absolute;left:24px;right:24px;bottom:100px;display:flex;gap:10px">'
    '<div style="flex:1">' + btn_ghost("Zahlenfragen") + '</div><div style="flex:1.3">' + btn("Schwächstes üben") + '</div></div>'
    + tabs("Themen"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Themenliste mit Prozent", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24 (grau): Umschalter Grundstoff/Zusatzstoff, Themenbereiche mit Prozent-Balken, darunter markierte Fragen und Fehlerfragen."),
    dict(name="Unsicherste zuerst", marke="", html=v2,
         text="Filter als Textreiter (Alle, Unsicher, Zahlenfragen, Nie gesehen), Themen nach „am unsichersten“ sortiert, je Thema eine feine Vier-Fächer-Linie und die Zahl der unsicheren groß und leicht rechts; ein Knopf für alle unsicheren."),
    dict(name="Lernkasten zuerst", marke="", html=v3,
         text="Die vier Fächer stehen als große, leichte Zahlen in einer Reihe mit „kommt wieder: morgen / in 3 Tagen …“; Themen nur als kurze Liste darunter."),
    dict(name="Punktdiagramm", marke="", html=v4,
         text="Je Thema ein Punkt auf einer feinen Linie 0–100 % sicher mit Strich bei 85 % – statt Prozent-Balken; zwei Knöpfe unten."),
]
