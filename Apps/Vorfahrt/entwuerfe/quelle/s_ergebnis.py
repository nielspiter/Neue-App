from common import *

FEHLER = [("Gefahrenlehre", 4, "Womit müssen Sie rechnen? (Ball, Kind)"),
          ("Vorfahrt", 2, "Wer fährt zuerst? (Rechts vor links)"),
          ("Technik", 2, "Wann ist der Reifendruck zu prüfen?")]
FALSCH = {7, 15, 24}
X = '<svg width="18" height="18" viewBox="0 0 18 18" style="fill:none;stroke:var(--fg);stroke-width:1.5;stroke-linecap:round"><path d="M3 3l12 12M15 3L3 15"/></svg>'

# ---------- V1 Marktführer (grau): Kopf „Bestanden!“, Raster aller 30 Fragen, zwei Knöpfe ----------
zellen = "".join(
    f'<div style="width:54px;line-height:44px;text-align:center;font-weight:700;border-radius:var(--radius);background:{"var(--bad)" if i in FALSCH else "var(--ok)"};color:#fff">{i}</div>' for i in range(1, 31))
v1 = wrap_mf(sb() +
    '<div style="padding:4px 16px 0;font-size:15px;display:flex;justify-content:space-between"><span style="color:var(--ac);font-weight:700">Schließen</span><b>Prüfung Klasse B</b><span style="width:60px"></span></div>'
    '<div style="margin:14px 16px 0;padding:18px;background:var(--ok);color:#fff;border-radius:var(--radius);text-align:center">'
    '<div style="font-size:26px;font-weight:800">Bestanden!</div><div style="font-size:15px;margin-top:4px">8 Fehlerpunkte · 27 von 30 richtig · 31:40 min</div></div>'
    '<div style="padding:18px 16px 8px;font-size:16px;font-weight:700">Übersicht</div>'
    f'<div style="display:flex;flex-wrap:wrap;gap:6px;padding:0 16px">{zellen}</div>'
    '<div style="padding:14px 16px;font-size:13px;color:var(--mute)">Grundstoff 1–20 · Zusatzstoff 21–30</div>'
    '<div style="margin:0 16px;height:50px;border-radius:var(--radius);background:var(--ac);color:var(--onac);display:flex;align-items:center;justify-content:center;font-weight:700">Fehler ansehen</div>'
    '<div style="margin:10px 16px 0;height:50px;border-radius:var(--radius);border:1.5px solid var(--ac);color:var(--ac);display:flex;align-items:center;justify-content:center;font-weight:700">Neue Prüfung</div>'
    + tabs_mf("Prüfung"))

KOPF = ('<div style="display:flex;justify-content:space-between;align-items:center;padding:6px 24px 0">' + X +
        '<span style="font-size:13px;color:var(--mute)">Übungsprüfung 4 · 31:40 Min.</span></div>')

def lineal(p=8, grenze=10, mx=12):
    ticks = "".join(f'<div style="position:absolute;left:{i/mx*100:.2f}%;top:{0 if i % 5 == 0 else 4}px;height:{14 if i % 5 == 0 else 6}px;width:1px;background:var(--line)"></div>' for i in range(mx + 1))
    return (f'<div style="position:relative;height:40px;margin-top:6px">{ticks}'
            f'<div style="position:absolute;left:0;width:{p/mx*100:.2f}%;top:20px;height:6px;border-radius:3px;background:var(--fg)"></div>'
            f'<div style="position:absolute;left:{grenze/mx*100:.2f}%;top:12px;height:22px;width:1.5px;background:var(--bad)"></div></div>'
            f'<div style="position:relative;height:16px;font-size:12px;color:var(--mute)"><span style="position:absolute;left:0">0</span>'
            f'<span style="position:absolute;left:{p/mx*100:.2f}%;transform:translateX(-50%)">8</span>'
            f'<span style="position:absolute;left:{grenze/mx*100:.2f}%;transform:translateX(-50%);color:var(--bad)">Grenze 10</span></div>')

def kosten(th, p, q, last=False):
    return (f'<div style="display:flex;gap:14px;align-items:center;padding:14px 0;{"" if last else "border-bottom:1px solid var(--line)"}">'
            f'<div style="flex:1"><div style="font-size:15.5px">{th}</div><div style="font-size:13px;color:var(--mute);margin-top:2px">{q}</div></div>'
            f'<div style="font-size:24px;font-weight:300">−{p}</div></div>')

# ---------- V2 Empfehlung: leichte große Punktzahl, Lineal bis zur Grenze, Ursachen ----------
v2 = wrap(sb() + KOPF +
    '<div style="padding:22px 24px 0">'
    '<div style="font-size:15px;font-weight:600">Bestanden – aber knapp.</div>'
    '<div style="display:flex;align-items:baseline;gap:10px;margin-top:10px">' + big(hl("8"), 76, 300) +
    '<div style="font-size:15px;color:var(--mute);line-height:1.35">von höchstens 10<br>Fehlerpunkten</div></div>'
    + lineal() +
    '<div style="font-size:15px;font-weight:600;margin-top:28px">Was Punkte gekostet hat</div>'
    + "".join(kosten(*f, last=i == 2) for i, f in enumerate(FEHLER)) +
    '<div style="margin-top:14px;padding:16px 18px;background:var(--card);border-radius:var(--radius);font-size:14px;line-height:1.5">'
    'Die 3 Fragen kommen morgen in Etappe 13 wieder.<br>Bestehens-Chance jetzt <b style="font-weight:600">66–80 %</b> <span style="color:var(--mute)">(vorher 63–78 %)</span></div>'
    '</div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:104px">' + btn("3 Fehler ansehen") + '</div>'
    + tabs("Prüfung"))

# ---------- V3 Verlauf: feine Säulen aller Übungsprüfungen mit Grenzlinie ----------
VERLAUF = [("1", 17), ("2", 13), ("3", 9), ("4", 8)]
saeulen = "".join(
    f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;height:100%">'
    f'<div style="font-size:{22 if i == 3 else 14}px;font-weight:300;margin-bottom:6px;{"" if i == 3 else "color:var(--mute)"}">{v}</div>'
    f'<div style="width:{14 if i == 3 else 8}px;height:{v*8}px;border-radius:7px;background:{"var(--fg)" if i == 3 else "var(--line)"}"></div></div>'
    for i, (n, v) in enumerate(VERLAUF))
v3 = wrap(sb() + KOPF +
    '<div style="padding:22px 24px 0">'
    + label("Fehlerpunkte") +
    '<div style="display:flex;align-items:baseline;gap:12px;margin-top:6px">' + big("8", 76, 300) +
    '<div style="font-size:16px">Bestanden.<br><span style="color:var(--mute);font-size:14px">1 Punkt besser als letztes Mal</span></div></div>'
    '<div style="position:relative;height:200px;margin-top:30px;display:flex;gap:24px;padding:0 10px;border-bottom:1px solid var(--line)">'
    f'<div style="position:absolute;left:0;right:0;bottom:{10*8}px;border-top:1px dashed var(--bad)"></div>'
    '<div style="position:absolute;right:0;bottom:84px;font-size:11px;color:var(--bad)">Grenze 10</div>' + saeulen + '</div>'
    '<div style="display:flex;gap:24px;padding:8px 10px 0;font-size:12px;color:var(--mute);text-align:center">'
    + "".join(f'<div style="flex:1">Nr. {n}</div>' for n, _ in VERLAUF) + '</div>'
    '<div style="font-size:14.5px;line-height:1.5;margin-top:26px">Gefahrenlehre −4 · Vorfahrt −2 · Technik −2<br><span style="color:var(--mute)">Alle 3 Fragen kommen morgen wieder.</span></div>'
    '</div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:104px;display:flex;gap:10px"><div style="flex:1">' + btn_ghost("Fertig") + '</div>'
    '<div style="flex:1.4">' + btn("Fehler ansehen") + '</div></div>'
    + tabs("Prüfung"))

# ---------- V4 Luft zur Grenze als Satz, Fehler als Fragen-Liste zum Antippen ----------
def fz(th, p, q):
    return (f'<div style="display:flex;gap:14px;align-items:center;padding:16px 18px;margin-top:10px;border-radius:var(--radius);box-shadow:inset 0 0 0 1px var(--line)">'
            f'{fp_sign(p, 22)}<div style="flex:1"><div style="font-size:15px;line-height:1.35">{q}</div><div style="font-size:12.5px;color:var(--mute);margin-top:2px">{th}</div></div>{CHEV}</div>')

v4 = wrap(sb() + KOPF +
    '<div style="padding:30px 24px 0">'
    '<div style="font-size:32px;font-weight:300;line-height:1.2;letter-spacing:-.015em">Bestanden mit<br>' + hl("2 Punkten Luft") + '.</div>'
    '<div style="font-size:14px;color:var(--mute);margin-top:12px">8 Fehlerpunkte · 27 von 30 richtig</div>'
    '<div style="font-size:15px;font-weight:600;margin-top:32px">Diese 3 Fragen schauen wir uns an</div>'
    + "".join(fz(*f) for f in FEHLER) +
    '<div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:26px;padding-top:18px;border-top:1px solid var(--line)">'
    '<div style="font-size:14px;color:var(--mute)">Bestehens-Chance</div><div style="font-size:26px;font-weight:300">66–80 %</div></div>'
    '</div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:104px">' + btn("Zurück zu Etappe 12", arrow=True) + '</div>'
    + tabs("Prüfung"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Ergebnis-Kopf und Fragen-Raster", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24 (grau): farbiger Kopf „Bestanden!“, Raster aller 30 Fragen richtig/falsch, darunter „Fehler ansehen“ und „Neue Prüfung“."),
    dict(name="Punkte-Lineal", marke="", html=v2,
         text="Große, leichte „8“ mit Leuchtstift, ein feines Lineal bis zur Grenze 10, darunter was Punkte gekostet hat und was jetzt passiert (Fragen kommen morgen wieder, neue Spanne)."),
    dict(name="Verlauf", marke="", html=v3,
         text="Alle Übungsprüfungen als schlanke Säulen mit gestrichelter Grenzlinie – zeigt den Weg über die Zeit statt nur dieser einen Prüfung."),
    dict(name="Luft als Satz", marke="", html=v4,
         text="Ein Satz „Bestanden mit 2 Punkten Luft“ statt Zahlenkopf; die 3 Fehler als antippbare Fragen, die neue Spanne klein darunter."),
]
