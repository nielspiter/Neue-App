from common import *

FEHLER = [("Gefahrenlehre", 4, "Womit müssen Sie rechnen? (Ball, Kind)"),
          ("Vorfahrt", 2, "Wer fährt zuerst? (Rechts vor links)"),
          ("Technik", 2, "Wann ist der Reifendruck zu prüfen?")]
FALSCH = {7, 15, 24}

# ---------- V1 Marktführer: Kopf bestanden, Raster aller 30 Fragen, Knöpfe ----------
zellen = "".join(
    f'<div style="width:54px;line-height:44px;text-align:center;font-weight:700;border-radius:var(--radius);background:{"var(--bad)" if i in FALSCH else "var(--ok)"};color:var(--bg)">{i}</div>' for i in range(1, 31))
v1 = wrap(sb() +
    '<div style="padding:4px 16px 0;font-size:15px;display:flex;justify-content:space-between"><span style="color:var(--ac);font-weight:700">Schließen</span><b>Prüfung Klasse B</b><span style="width:60px"></span></div>'
    '<div style="margin:14px 16px 0;padding:18px;background:var(--ok);color:var(--bg);border-radius:var(--radius);text-align:center">'
    '<div style="font-size:26px;font-weight:800">Bestanden!</div><div style="font-size:15px;margin-top:4px">8 Fehlerpunkte · 27 von 30 richtig · 31:40 min</div></div>'
    '<div style="padding:18px 16px 8px;font-size:16px;font-weight:700">Übersicht</div>'
    f'<div style="display:flex;flex-wrap:wrap;gap:6px;padding:0 16px">{zellen}</div>'
    '<div style="padding:14px 16px;font-size:13px;color:var(--mute)">Grundstoff 1–20 · Zusatzstoff 21–30</div>'
    '<div style="margin:0 16px;height:50px;border-radius:var(--radius);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700">Fehler ansehen</div>'
    '<div style="margin:10px 16px 0;height:50px;border-radius:var(--radius);border:1.5px solid var(--ac);color:var(--ac);display:flex;align-items:center;justify-content:center;font-weight:700">Neue Prüfung</div>'
    + tabs_mf("Prüfung"))

# ---------- V2 Empfehlung: Punkte-Lineal bis zur Grenze 10, was Punkte gekostet hat, was jetzt passiert ----------
FARBEN = ["var(--bad)", "var(--warn)", "var(--mute)"]
lineal = []
for (th, p, _), c in zip(FEHLER, FARBEN):
    lineal += [c] * p
lineal_html = "".join(f'<div style="flex:1;height:34px;background:{lineal[i] if i < len(lineal) else "transparent"};border-right:2px solid var(--bg)"></div>' for i in range(12))
v2 = wrap(sb() +
    '<div style="padding:2px 20px 0">'
    '<div style="font-size:13px;color:var(--mute)">Übungsprüfung 4 · 30 Fragen · 31:40 Min.</div>'
    f'<div style="{H};font-size:50px;font-weight:700;line-height:1;margin-top:10px">Bestanden.</div>'
    '<div style="font-size:17px;margin-top:8px;line-height:1.35"><b>8 von höchstens 10 Fehlerpunkten.</b> Nur 2 Punkte Luft – knapp.</div>'
    '<div style="position:relative;margin-top:24px">'
    f'<div style="display:flex;border:2px solid var(--fg)">{lineal_html}</div>'
    '<div style="position:absolute;left:calc(83.3% - 2px);top:-10px;bottom:-10px;border-left:4px solid var(--bad)"></div></div>'
    '<div style="position:relative;height:20px;font-size:12px;color:var(--mute);margin-top:12px"><span style="position:absolute;left:0">0</span>'
    '<span style="position:absolute;left:62%">8</span><span style="position:absolute;left:76%;color:var(--bad);font-weight:700">Grenze 10</span></div>'
    f'<div style="{H};font-size:20px;font-weight:700;margin-top:20px">Was Punkte gekostet hat</div>'
    + "".join(f'<div style="display:flex;gap:12px;padding:11px 0;border-bottom:1px dashed var(--line)"><div style="width:6px;background:{c}"></div>'
              f'<div style="flex:1"><div style="font-weight:800;font-size:15px">{th}</div><div style="font-size:13px;color:var(--mute)">{q}</div></div>'
              f'<div style="{H};font-size:22px;font-weight:700">−{p}</div></div>' for (th, p, q), c in zip(FEHLER, FARBEN)) +
    '<div style="margin-top:16px;font-size:14.5px;line-height:1.45">Die 3 Fragen liegen jetzt im Fach <b>unsicher</b> und kommen morgen in Etappe 13 wieder.<br>'
    'Prüfungsreife: <b>66–80 %</b> <span style="color:var(--mute)">(vorher 63–78 %)</span></div>'
    '</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:104px;display:flex;gap:12px;align-items:center">'
    '<div style="flex:1">' + btn("3 Fehler ansehen") + '</div><div style="font-weight:700;text-decoration:underline">Fertig</div></div>'
    + tabs("Prüfung"))

# ---------- V3 Verlauf: alle Übungsprüfungen als Balken mit Grenzlinie ----------
VERLAUF = [("1", 14), ("2", 12), ("3", 9), ("4 · heute", 8)]
balken = "".join(
    f'<div style="display:flex;align-items:center;gap:10px;margin-top:12px"><div style="width:74px;font-size:13px;{"font-weight:800" if "heute" in n else "color:var(--mute)"}">Prüfung {n.split(" ")[0]}</div>'
    f'<div style="flex:1;position:relative;height:26px"><div style="width:{p/16*100:.1f}%;height:26px;background:{"var(--bad)" if p > 10 else ("var(--ac)" if "heute" in n else "var(--ok)")}"></div></div>'
    f'<div style="width:34px;text-align:right;{H};font-size:18px;font-weight:700">{p}</div></div>' for n, p in VERLAUF)
v3 = wrap(sb() +
    '<div style="padding:2px 20px 0">'
    '<div style="display:flex;justify-content:space-between;align-items:baseline"><div style="font-size:13px;color:var(--mute)">Übungsprüfung 4</div><div style="font-size:13px;color:var(--mute)">31:40 Min.</div></div>'
    f'<div style="display:flex;align-items:baseline;gap:12px;margin-top:8px"><div style="{H};font-size:72px;font-weight:700;line-height:1">8</div>'
    '<div style="font-size:17px;line-height:1.3"><b>Fehlerpunkte · bestanden</b><br><span style="color:var(--mute)">erlaubt sind 10</span></div></div>'
    f'<div style="{H};font-size:19px;font-weight:700;margin-top:28px">Deine 4 Prüfungen</div>'
    '<div style="position:relative">' + balken +
    '<div style="position:absolute;left:calc(84px + (100% - 128px) * 0.625);top:4px;bottom:-6px;border-left:3px dashed var(--fg)"></div></div>'
    '<div style="font-size:12px;color:var(--mute);margin:10px 0 0 calc(84px + (100% - 128px) * 0.625 - 20px)">Grenze 10</div>'
    '<div style="margin-top:18px;padding:14px;border:2px solid var(--line);border-radius:var(--radius);font-size:14.5px;line-height:1.45">'
    '3-mal in Folge weniger Punkte. Noch 2 bestandene Prüfungen mit höchstens 6 Punkten, dann steigt die Sicherheit auf <b>hoch</b>.</div>'
    + "".join(f'<div style="display:flex;justify-content:space-between;padding:10px 0;border-bottom:1px solid var(--line);font-size:15px"><span>{th}</span><b>−{p}</b></div>' for th, p, _ in FEHLER) +
    '</div>' + tabs("Prüfung"))

# ---------- V4 Prüfprotokoll: Beleg mit Stempel ----------
def pz(a, b, big=False):
    return (f'<div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:1px dashed var(--line);font-size:15px">'
            f'<span style="color:var(--mute)">{a}</span><b style="{H + ";font-size:20px" if big else ""}">{b}</b></div>')

v4 = wrap(sb() +
    f'<div style="padding:6px 20px 0;{H};font-size:24px;font-weight:700">Prüfprotokoll</div>'
    '<div style="position:relative;margin:14px 20px 0;padding:18px 20px 22px;background:var(--card);border:2px solid var(--fg);border-radius:var(--radius)">'
    '<div style="font-size:12px;letter-spacing:.1em;font-weight:800">ÜBUNGSPRÜFUNG KLASSE B · 14.12.</div>'
    + pz("Fragen", "30 (20 + 10)") + pz("richtig", "27") + pz("Zeit", "31:40 Min.") + pz("Fehlerpunkte", "8 / 10", True) + pz("5-Punkte-Fehler", "0") +
    '<div style="position:absolute;right:14px;top:-20px;transform:rotate(-8deg);border:3px solid var(--ok);color:var(--ok);padding:6px 10px;'
    f'{H};font-size:20px;font-weight:700;letter-spacing:.06em;background:var(--card)">BESTANDEN</div>'
    '<div style="position:absolute;left:-2px;right:-2px;bottom:-9px;height:16px;border-bottom:2px dashed var(--fg)"></div></div>'
    f'<div style="margin:30px 20px 0;{H};font-size:18px;font-weight:700">Fehler nach Thema</div>'
    '<div style="margin:0 20px">' + "".join(
        f'<div style="padding:10px 0;border-bottom:1px solid var(--line)"><div style="display:flex;justify-content:space-between;font-size:15px"><b>{th}</b><span>−{p} Punkte</span></div>'
        f'<div style="font-size:13px;color:var(--mute)">{q}</div></div>' for th, p, q in FEHLER) + '</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:104px">' + btn("Fehler wiederholen") + '</div>'
    + tabs("Prüfung"))

# ---------- V5 Themen-Wegweiser: alle 8 Themen mit richtig/falsch-Strichen ----------
PRO_THEMA = [("Gefahrenlehre", 5, 1), ("Verhalten im Verkehr", 6, 0), ("Vorfahrt", 3, 1), ("Verkehrszeichen", 4, 0),
             ("Umweltschutz", 2, 0), ("Betrieb der Fahrzeuge", 3, 0), ("Technik", 4, 1), ("Eignung", 3, 0)]
def striche(r, f):
    return "".join(f'<div style="width:16px;height:16px;{"background:var(--ok)" if i < r - f else "background:var(--bad)"}"></div>' for i in range(r))

v5 = wrap(sb() +
    '<div style="margin:2px 20px 0;padding:12px 16px;border:3px solid var(--ok);border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center">'
    f'<div><div style="{H};font-size:28px;font-weight:700;line-height:1">Bestanden</div><div style="font-size:13px;color:var(--mute);margin-top:4px">27 von 30 richtig · 31:40 Min.</div></div>'
    f'<div style="text-align:right"><div style="{H};font-size:34px;font-weight:700;line-height:1">8<span style="font-size:16px">/10</span></div><div style="font-size:12px;color:var(--mute)">Fehlerpunkte</div></div></div>'
    '<div style="padding:22px 20px 4px;font-size:14px;color:var(--mute)">Jedes Feld = eine Frage. Rot = falsch.</div>'
    '<div style="padding:0 20px">' + "".join(
        f'<div style="display:flex;align-items:center;justify-content:space-between;padding:10px 0;border-bottom:1px solid var(--line)">'
        f'<div style="font-size:15px;{"font-weight:800" if f else ""}">{th}</div><div style="display:flex;gap:3px">{striche(r, f)}</div></div>' for th, r, f in PRO_THEMA) + '</div>'
    '<div style="padding:16px 20px 0;font-size:14.5px;line-height:1.4">Gefahrenlehre hat am meisten gekostet (4 Punkte). Etappe 13 legt dort einen Schwerpunkt.</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:104px">' + btn("Fehler ansehen") + '</div>'
    + tabs("Prüfung"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Ergebnis-Kopf und Fragen-Raster", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24: farbiger Kopf „Bestanden“, Raster aller 30 Fragen grün/rot, darunter Fehler ansehen und Neue Prüfung."),
    dict(name="Punkte-Lineal", marke="empfehlung", html=v2,
         text="Statt eines Rasters ein Lineal bis zur Grenze 10, das zeigt, wie knapp es war, und welche Themen die Punkte gekostet haben; dazu, was jetzt passiert (Fragen kommen morgen wieder, neue Spanne)."),
    dict(name="Verlauf mit Grenzlinie", marke="", html=v3,
         text="Große Punktzahl und alle Übungsprüfungen als Balken mit Grenzlinie – der Fortschritt über die Zeit statt nur der einen Prüfung."),
    dict(name="Prüfprotokoll", marke="", html=v4,
         text="Ergebnis als Beleg mit Stempel und Abrisskante; Fehler nach Thema darunter als Liste."),
    dict(name="Themen-Wegweiser", marke="", html=v5,
         text="Alle 8 Themen mit je einem Feld pro Frage (grün/rot) – zeigt, wo die Fehler lagen, ohne Nummern-Raster."),
]
