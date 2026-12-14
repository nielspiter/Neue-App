from common import *

Q = "Womit müssen Sie rechnen?"
ANT = [("Ein Kind läuft hinter dem Ball auf die Fahrbahn", True),
       ("Eine Autotür wird plötzlich geöffnet", True),
       ("Der Ball rollt weiter, die Straße bleibt frei", False)]
MF_CHECK = '<svg width="16" height="12" viewBox="0 0 16 12" style="fill:none;stroke:currentColor;stroke-width:3"><path d="M1.5 6l4.5 4.5L14.5 1.5"/></svg>'
X = '<svg width="18" height="18" viewBox="0 0 18 18" style="fill:none;stroke:var(--fg);stroke-width:1.5;stroke-linecap:round"><path d="M3 3l12 12M15 3L3 15"/></svg>'

# ---------- V1 Marktführer (grau): Bild oben, Ankreuzfelder, Leiste mit vier Knöpfen ----------
def mf_ant(t, on):
    box = (f'<div style="width:24px;height:24px;flex:none;border:2px solid {"var(--ac)" if on else "var(--mute)"};border-radius:4px;'
           f'background:{"var(--ac)" if on else "transparent"};color:var(--onac);display:flex;align-items:center;justify-content:center">{MF_CHECK if on else ""}</div>')
    return f'<div style="display:flex;gap:14px;align-items:center;padding:14px 16px;border-bottom:1px solid var(--line);font-size:16px">{box}<span>{t}</span></div>'

def mf_k(p):
    return (f'<div style="width:48px;height:48px;border:1px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center">'
            f'<svg width="22" height="22" viewBox="0 0 24 24" style="fill:none;stroke:var(--fg);stroke-width:2">{p}</svg></div>')

v1 = wrap_mf(sb() +
    '<div style="display:flex;justify-content:space-between;align-items:center;padding:4px 16px 10px;font-size:15px">'
    '<span style="color:var(--ac);font-weight:700">Beenden</span><b>Frage 7 / 30</b><span>38:12</span></div>'
    '<div style="display:flex;gap:3px;padding:0 16px 10px">' + "".join(f'<div style="flex:1;height:4px;background:{"var(--ac)" if i<6 else "var(--line)"}"></div>' for i in range(30)) + '</div>'
    + szene(210) +
    '<div style="padding:14px 16px 6px;display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>Grundstoff · Gefahrenlehre</span><b style="color:var(--fg)">4 Punkte</b></div>'
    f'<div style="padding:0 16px 10px;font-size:20px;font-weight:700">{Q}</div>'
    '<div style="border-top:1px solid var(--line)">' + "".join(mf_ant(t, on) for t, on in ANT) + '</div>'
    '<div style="position:absolute;left:0;right:0;bottom:0;height:96px;background:var(--card);border-top:1px solid var(--line);display:flex;align-items:center;gap:10px;padding:0 16px 14px">'
    + mf_k('<path d="M15 5l-7 7 7 7"/>') + mf_k('<path d="M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1L3.2 9.5l6.1-.9Z"/>') +
    '<div style="flex:1;height:48px;background:var(--ac);color:var(--onac);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;font-weight:700;font-size:17px">Abgeben</div>'
    + mf_k('<path d="M9 5l7 7-7 7"/>') + '</div>')

KOPF = ('<div style="display:flex;align-items:center;gap:16px;padding:6px 24px 0">' + X +
        '<div style="flex:1">' + etappe(6, h=4, gap=6) + '</div><div style="font-size:14px;font-variant-numeric:tabular-nums">7/18</div></div>')

# ---------- V2 Empfehlung: Frage zuerst, Bild klein gerundet, Antworten als ruhige Flächen ----------
def karte(t, on):
    return (f'<div style="display:flex;gap:14px;align-items:center;justify-content:space-between;margin-top:10px;padding:16px 18px;'
            f'border-radius:var(--radius);{"background:var(--card);box-shadow:inset 0 0 0 1.5px var(--fg)" if on else "box-shadow:inset 0 0 0 1px var(--line)"};'
            f'font-size:16px;line-height:1.35"><span>{t}</span>{check(on)}</div>')

v2 = wrap(sb() + KOPF +
    '<div style="padding:26px 24px 0">'
    '<div style="display:flex;gap:8px;align-items:center;font-size:13px;color:var(--mute)">' + fp_sign(4, 18) + '<span>4 Punkte · Gefahrenlehre · mehrere richtig</span></div>'
    f'<div style="font-size:28px;font-weight:400;line-height:1.2;letter-spacing:-.01em;margin-top:12px">{Q}</div>'
    '<div style="margin-top:18px;border-radius:var(--radius);overflow:hidden">' + szene(170) + '</div>'
    '<div style="margin-top:8px">' + "".join(karte(t, on) for t, on in ANT) + '</div></div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:34px">' + btn("Prüfen") + '</div>')

# ---------- V3 Bild randlos oben, Buchstaben A/B/C leicht, Knopf rechts mit Merken links ----------
def abc(l, t, on):
    return (f'<div style="display:flex;gap:16px;align-items:center;padding:15px 0;border-bottom:1px solid var(--line)">'
            f'<div style="width:36px;height:36px;flex:none;border-radius:50%;display:flex;align-items:center;justify-content:center;font-size:16px;'
            f'{"background:var(--fg);color:var(--bg);font-weight:600" if on else "box-shadow:inset 0 0 0 1px var(--line);color:var(--mute)"}">{l}</div>'
            f'<div style="font-size:16px;line-height:1.35">{t}</div></div>')

v3 = wrap('<div style="position:relative">' + szene(300) +
    '<div style="position:absolute;top:0;left:0;right:0">' + sb() + '</div></div>'
    '<div style="padding:20px 24px 0">'
    '<div style="display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>Etappe 12 · Frage 7 von 18</span><span>4 Punkte</span></div>'
    f'<div style="font-size:26px;font-weight:400;line-height:1.2;margin-top:8px">{Q}</div>'
    '<div style="margin-top:6px">' + "".join(abc(l, t, on) for l, (t, on) in zip("ABC", ANT)) + '</div></div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:34px;display:flex;gap:14px;align-items:center">'
    '<div style="flex:1;font-size:15px;color:var(--mute)">Merken</div><div style="width:190px">' + btn("Prüfen", arrow=True) + '</div></div>')

# ---------- V4 Bild als Grund, Blatt mit runden Ecken darüber ----------
def zeile(t, on):
    return (f'<div style="display:flex;gap:14px;align-items:center;padding:15px 0;border-bottom:1px solid var(--line)">{check(on, 22, False)}'
            f'<div style="font-size:16px;line-height:1.35">{t}</div></div>')

v4 = wrap('<div style="position:relative">' + szene(370) +
    '<div style="position:absolute;top:0;left:0;right:0">' + sb() + '</div>'
    '<div style="position:absolute;left:20px;top:52px;display:flex;gap:10px;align-items:center;padding:7px 12px;background:var(--bg);border-radius:20px;font-size:13px">'
    + fp_sign(4, 16) + '<span>4 Fehlerpunkte · Gefahrenlehre</span></div></div>'
    '<div style="position:absolute;left:0;right:0;top:330px;bottom:0;background:var(--bg);border-radius:24px 24px 0 0;padding:24px 24px 0">'
    '<div style="width:100%">' + etappe(6, h=3, gap=6) + '</div>'
    f'<div style="font-size:25px;font-weight:400;line-height:1.2;margin-top:18px">{Q}</div>'
    + label("Tippe alle richtigen an.", "margin-top:4px") +
    '<div style="margin-top:4px">' + "".join(zeile(t, on) for t, on in ANT) + '</div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:34px;display:flex;gap:10px">'
    '<div style="width:120px">' + btn_ghost("Später") + '</div><div style="flex:1">' + btn("Prüfen") + '</div></div></div>')

VARIANTEN = [
    dict(name="So macht es der Marktführer: Bild oben, Ankreuzen, Abgeben", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24 (grau): Kopfzeile Frage x/30 mit Uhr, 30 Fortschrittsstriche, Bild oben, Ankreuzfelder links, unten Leiste mit Zurück, Stern, Abgeben, Weiter."),
    dict(name="Frage zuerst", marke="", html=v2,
         text="Erst die Frage groß und leicht, dann das Bild gerundet, Antworten als ruhige Flächen mit Kreis-Haken rechts; Fortschritt als Etappen-Streifen mit 2 Lücken, ein Pillen-Knopf „Prüfen“."),
    dict(name="A · B · C", marke="", html=v3,
         text="Szene randlos oben, Antworten mit leichten Buchstaben-Kreisen als Haarlinien-Liste, „Prüfen“ als Pille rechts am Daumen, „Merken“ als Text links."),
    dict(name="Blatt über der Szene", marke="", html=v4,
         text="Die Szene füllt den oberen Teil, die Frage liegt als weißes Blatt mit runden Ecken darüber; „Später“ und „Prüfen“ nebeneinander."),
]
