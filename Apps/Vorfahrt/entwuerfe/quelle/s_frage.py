from common import *

Q = "Womit müssen Sie rechnen?"
ANT = [("Ein Kind läuft hinter dem Ball auf die Fahrbahn", True),
       ("Eine Autotür wird plötzlich geöffnet", True),
       ("Der Ball rollt weiter, die Straße bleibt frei", False)]

CHECK = '<svg width="16" height="12" viewBox="0 0 16 12" style="fill:none;stroke:currentColor;stroke-width:3"><path d="M1.5 6l4.5 4.5L14.5 1.5"/></svg>'

# ---------- V1 Marktführer: Bild oben, Ankreuzfelder, Abgeben unten ----------
def mf_ant(t, on):
    box = (f'<div style="width:24px;height:24px;flex:none;border:2px solid {"var(--ac)" if on else "var(--mute)"};border-radius:4px;'
           f'background:{"var(--ac)" if on else "transparent"};color:var(--onac);display:flex;align-items:center;justify-content:center">{CHECK if on else ""}</div>')
    return f'<div style="display:flex;gap:14px;align-items:center;padding:14px 16px;border-bottom:1px solid var(--line);font-size:16px">{box}<span>{t}</span></div>'

v1 = wrap(sb() +
    '<div style="display:flex;justify-content:space-between;align-items:center;padding:4px 16px 10px;font-size:15px">'
    '<span style="color:var(--ac);font-weight:700">Beenden</span><b>Frage 7 / 30</b><span style="font-variant-numeric:tabular-nums">38:12</span></div>'
    '<div style="display:flex;gap:3px;padding:0 16px 10px">' + "".join(f'<div style="flex:1;height:4px;background:{"var(--ac)" if i<6 else "var(--line)"}"></div>' for i in range(30)) + '</div>'
    + szene(210) +
    '<div style="padding:14px 16px 6px;display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>Grundstoff · Gefahrenlehre</span><b style="color:var(--fg)">4 Punkte</b></div>'
    f'<div style="padding:0 16px 10px;font-size:20px;font-weight:700">{Q}</div>'
    '<div style="border-top:1px solid var(--line)">' + "".join(mf_ant(t, on) for t, on in ANT) + '</div>'
    '<div style="position:absolute;left:0;right:0;bottom:0;height:96px;background:var(--card);border-top:1px solid var(--line);display:flex;align-items:center;gap:10px;padding:0 16px 14px">'
    '<div style="width:48px;height:48px;border:1px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center"><svg width="22" height="22" viewBox="0 0 24 24" style="fill:none;stroke:var(--fg);stroke-width:2"><path d="M15 5l-7 7 7 7"/></svg></div>'
    '<div style="width:48px;height:48px;border:1px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center"><svg width="22" height="22" viewBox="0 0 24 24" style="fill:none;stroke:var(--fg);stroke-width:2"><path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9Z"/></svg></div>'
    '<div style="flex:1;height:48px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:17px">Abgeben</div>'
    '<div style="width:48px;height:48px;border:1px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center"><svg width="22" height="22" viewBox="0 0 24 24" style="fill:none;stroke:var(--fg);stroke-width:2"><path d="M9 5l7 7-7 7"/></svg></div></div>')

# ---------- V2 Empfehlung: Szene, Frage groß, Antwortzeilen mit Kästchen rechts, breiter Prüfen-Knopf ----------
def zeile(t, on):
    bord = "var(--ac)" if on else "var(--line)"
    box = (f'<div style="width:30px;height:30px;flex:none;border:2.5px solid {"var(--ac)" if on else "var(--mute)"};background:{"var(--ac)" if on else "transparent"};'
           f'color:var(--onac);display:flex;align-items:center;justify-content:center">{CHECK if on else ""}</div>')
    return (f'<div style="display:flex;gap:12px;align-items:center;justify-content:space-between;margin-top:10px;padding:13px 14px;border:2.5px solid {bord};'
            f'border-radius:var(--radius);font-size:16.5px;line-height:1.3;{"font-weight:700;" if on else ""}"><span>{t}</span>{box}</div>')

v2 = wrap(sb() +
    '<div style="display:flex;justify-content:space-between;align-items:center;padding:2px 20px 8px">'
    '<svg width="22" height="22" viewBox="0 0 22 22" style="fill:none;stroke:var(--fg);stroke-width:2.4"><path d="M4 4l14 14M18 4L4 18"/></svg>'
    f'<span style="{H};font-size:17px;font-weight:700">ETAPPE 12</span><span style="font-size:15px;font-weight:700">7 / 18</span></div>'
    '<div style="display:flex;gap:4px;padding:0 20px 12px">' + "".join(f'<div style="flex:1;height:5px;background:{"var(--ac)" if i<6 else ("var(--fg)" if i==6 else "var(--line)")}"></div>' for i in range(18)) + '</div>'
    '<div style="margin:0 20px;border-radius:var(--radius);overflow:hidden">' + szene(196) + '</div>'
    '<div style="padding:14px 20px 0;display:flex;align-items:center;gap:10px">' + fp_sign(4, 30) +
    '<div style="font-size:13.5px;line-height:1.25"><b>4 Fehlerpunkte</b><br><span style="color:var(--mute)">Gefahrenlehre · mehrere Antworten möglich</span></div></div>'
    f'<div style="padding:10px 20px 2px;{H};font-size:28px;font-weight:700;line-height:1.1">{Q}</div>'
    '<div style="padding:0 20px">' + "".join(zeile(t, on) for t, on in ANT) + '</div>'
    '<div style="position:absolute;left:20px;right:20px;bottom:30px;display:flex;gap:12px;align-items:center">'
    '<div style="width:76px;font-size:14px;font-weight:700;text-decoration:underline">Merken</div><div style="flex:1">' + btn("Prüfen") + '</div></div>')

# ---------- V3 Szene randlos, Frage als Band, Antworten A/B/C groß unten ----------
def abc(l, t, on):
    return (f'<div style="display:flex;align-items:stretch;margin-top:10px;border:2px solid {"var(--fg)" if on else "var(--line)"};border-radius:var(--radius);overflow:hidden">'
            f'<div style="width:52px;flex:none;display:flex;align-items:center;justify-content:center;{H};font-size:22px;font-weight:700;'
            f'background:{"var(--ac)" if on else "var(--card)"};color:{"var(--onac)" if on else "var(--fg)"}">{l}</div>'
            f'<div style="padding:15px 14px;font-size:16px;line-height:1.3">{t}</div></div>')

v3 = wrap('<div style="position:relative">' + szene(330) +
    '<div style="position:absolute;top:0;left:0;right:0">' + sb() + '</div>'
    '<div style="position:absolute;left:16px;top:52px;padding:5px 10px;background:var(--bg);font-size:13px;font-weight:700;border-radius:var(--radius)">7 / 18 · Gefahrenlehre</div></div>'
    '<div style="margin-top:-28px;position:relative;margin-left:16px;margin-right:16px;padding:14px 16px;background:var(--bg);border-top:4px solid var(--ac);border-radius:var(--radius)">'
    f'<div style="{H};font-size:25px;font-weight:700;line-height:1.15">{Q}</div><div style="font-size:13px;color:var(--mute);margin-top:4px">Tippe alle richtigen an.</div></div>'
    '<div style="padding:0 16px">' + "".join(abc(l, t, on) for l, (t, on) in zip("ABC", ANT)) + '</div>'
    '<div style="position:absolute;left:16px;right:16px;bottom:30px;display:flex;align-items:center;gap:14px">'
    '<div style="font-size:14px;line-height:1.2"><b style="font-size:20px">4</b> Punkte<br><span style="color:var(--mute)">stehen auf dem Spiel</span></div>'
    '<div style="flex:1">' + btn("Prüfen") + '</div></div>')

# ---------- V4 Frage zuerst, Szene in der Mitte, Antworten als Liste, Punkte als Blöcke ----------
def liste(t, on):
    return (f'<div style="display:flex;gap:14px;align-items:flex-start;padding:14px 0;border-bottom:1px solid var(--line)">'
            f'<div style="width:22px;height:22px;flex:none;margin-top:1px;border:2px solid var(--fg);background:{"var(--fg)" if on else "transparent"};color:var(--bg);display:flex;align-items:center;justify-content:center">{CHECK if on else ""}</div>'
            f'<div style="font-size:16.5px;line-height:1.35">{t}</div></div>')

bloecke = "".join(f'<div style="width:14px;height:14px;background:{"var(--ac)" if i<4 else "transparent"};border:2px solid var(--fg)"></div>' for i in range(5))
v4 = wrap(sb() +
    '<div style="padding:4px 22px 0;display:flex;justify-content:space-between;align-items:center;font-size:13px;color:var(--mute)"><span>Etappe 12 · Frage 7 von 18</span>'
    f'<span style="display:flex;gap:3px;align-items:center">{bloecke}<b style="color:var(--fg);margin-left:6px">4</b></span></div>'
    f'<div style="padding:18px 22px 16px;{H};font-size:32px;font-weight:700;line-height:1.08">{Q}</div>'
    '<div style="margin:0 22px;border:2px solid var(--fg);border-radius:var(--radius);overflow:hidden">' + szene(180) + '</div>'
    '<div style="padding:6px 22px 0">' + "".join(liste(t, on) for t, on in ANT) + '</div>'
    '<div style="position:absolute;left:0;right:0;bottom:0;padding:14px 22px 30px;border-top:2px solid var(--fg);display:flex;gap:12px;align-items:center;background:var(--bg)">'
    '<div style="height:58px;padding:0 18px;display:flex;align-items:center;border:2px solid var(--fg);border-radius:var(--radius);font-weight:700">Später</div>'
    '<div style="flex:1">' + btn("Prüfen") + '</div></div>')

# ---------- V5 Szene oben, Blatt mit Antwort-Schaltern, Erklärung angekündigt ----------
def schalter(t, on):
    knob = "right:3px;background:var(--onac)" if on else "left:3px;background:var(--mute)"
    return (f'<div style="display:flex;gap:12px;align-items:center;justify-content:space-between;padding:13px 0;border-bottom:1px dashed var(--line)">'
            f'<div style="font-size:16px;line-height:1.3;{"font-weight:700" if on else ""}">{t}</div>'
            f'<div style="position:relative;width:52px;height:30px;flex:none;border-radius:15px;background:{"var(--ac)" if on else "var(--card)"};border:1.5px solid var(--line)">'
            f'<div style="position:absolute;top:3px;{knob};width:24px;height:24px;border-radius:12px"></div></div></div>')

v5 = wrap('<div style="position:relative">' + szene(360) +
    '<div style="position:absolute;top:0;left:0;right:0">' + sb() + '</div>'
    '<div style="position:absolute;right:16px;top:52px;display:flex;gap:6px;align-items:center;padding:4px 10px 4px 6px;background:var(--bg);border-radius:var(--radius)">'
    + fp_sign(4, 24) + '<b style="font-size:13px">Fehlerpunkte</b></div></div>'
    '<div style="position:absolute;left:0;right:0;top:320px;bottom:0;background:var(--bg);border-radius:22px 22px 0 0;padding:10px 22px 0">'
    '<div style="width:40px;height:5px;border-radius:3px;background:var(--line);margin:0 auto 12px"></div>'
    '<div style="font-size:12px;letter-spacing:.1em;font-weight:800;color:var(--mute)">FRAGE 7 · ETAPPE 12</div>'
    f'<div style="{H};font-size:26px;font-weight:700;line-height:1.1;margin:4px 0 4px">{Q}</div>'
    + "".join(schalter(t, on) for t, on in ANT) +
    '<div style="font-size:13px;color:var(--mute);margin-top:10px">Nach dem Prüfen kommt die Erklärung, warum.</div>'
    '<div style="position:absolute;left:22px;right:22px;bottom:30px">' + btn("Prüfen") + '</div></div>')

VARIANTEN = [
    dict(name="So macht es der Marktführer: Bild oben, Ankreuzen, Abgeben", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24: Kopfzeile mit Frage x/30 und Zeit, Bild oben, Fragetext, Ankreuzfelder links, unten Leiste mit Zurück, Markieren, Abgeben, Weiter."),
    dict(name="Große Antwortzeilen", marke="empfehlung", html=v2,
         text="Antworten als ganze, große Tippflächen mit Kästchen rechts am Daumen, Fehlerpunkte als Warndreieck neben dem Thema, ein breiter Prüfen-Knopf statt einer Leiste mit vier Knöpfen."),
    dict(name="A · B · C unten", marke="", html=v3,
         text="Szene randlos über die ganze Breite, Frage als Band darüber, Antworten mit großen Buchstaben-Feldern; Punkte stehen direkt beim Prüfen-Knopf."),
    dict(name="Frage zuerst", marke="", html=v4,
         text="Die Frage steht vor dem Bild (erst lesen, dann schauen), Fehlerpunkte als fünf Blöcke, Antworten als ruhige Liste; „Später“ statt Markieren-Stern."),
    dict(name="Blatt mit Schaltern", marke="", html=v5,
         text="Szene als Hintergrund, die Frage liegt als Blatt darüber, Antworten werden mit Schaltern an- und ausgemacht; die Erklärung wird angekündigt."),
]
