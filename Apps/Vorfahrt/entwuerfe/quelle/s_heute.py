from common import *

# ---------- V1 Marktführer (Nachzeichnung theorie24, grau): Prüfungsampel + große Felder ----------
def mf_feld(titel, sub, icon, bar=None):
    b = ""
    if bar is not None:
        b = (f'<div style="height:6px;background:var(--line);border-radius:3px;margin-top:10px"><div style="width:{bar}%;height:6px;background:var(--ac);border-radius:3px"></div></div>')
    return (f'<div style="margin:0 16px 12px;padding:18px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line)">'
            f'<div style="display:flex;align-items:center;gap:14px"><svg width="34" height="34" viewBox="0 0 24 24" style="fill:none;stroke:var(--ac);stroke-width:1.8;stroke-linejoin:round">{icon}</svg>'
            f'<div style="flex:1"><div style="font-size:20px;font-weight:700">{titel}</div><div style="font-size:13px;color:var(--mute)">{sub}</div></div>'
            f'<svg width="10" height="16" viewBox="0 0 10 16" style="fill:none;stroke:var(--mute);stroke-width:2"><path d="M2 2l6 6-6 6"/></svg></div>{b}</div>')

v1 = wrap_mf(sb() +
    '<div style="padding:6px 16px 10px;display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:13px;color:var(--mute)">Erstprüfung</div>'
    '<div style="font-size:24px;font-weight:700">Führerschein Klasse B</div></div>'
    '<div style="width:38px;height:38px;border:2px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;font-weight:800">B</div></div>'
    '<div style="margin:4px 16px 14px;padding:14px 16px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line);display:flex;align-items:center;gap:14px">'
    '<div style="display:flex;gap:6px;padding:7px 9px;background:var(--fg);border-radius:20px">'
    '<span style="width:16px;height:16px;border-radius:50%;background:#888;opacity:.4"></span><span style="width:16px;height:16px;border-radius:50%;background:#ddd"></span>'
    '<span style="width:16px;height:16px;border-radius:50%;background:#888;opacity:.4"></span></div>'
    '<div><div style="font-weight:700">Prüfungsampel: Gelb</div><div style="font-size:13px;color:var(--mute)">Noch nicht ganz bereit für die Prüfung</div></div></div>'
    + mf_feld("Lernen", "Nach Themen oder Fragebögen · 62 % gelernt", '<path d="M3 5h7a2 2 0 012 2v13a2 2 0 00-2-2H3ZM21 5h-7a2 2 0 00-2 2v13a2 2 0 012-2h7Z"/>', 62)
    + mf_feld("Prüfung", "Prüfungssimulation wie echt · 30 Fragen", '<path d="M6 3h12v18H6ZM9 8h6M9 12h6M9 16h4"/>')
    + mf_feld("Statistik", "Lernstand und letzte Prüfungen", '<path d="M4 20V11M10 20V5M16 20v-7M21 20H3"/>')
    + mf_feld("Fragebögen", "77 Bögen für Klasse B", '<path d="M5 3h14v18H5ZM8 7h8M8 11h8M8 15h5"/>')
    + '<div style="margin:0 16px;padding:14px 16px;border:1px dashed var(--line);border-radius:var(--radius);font-size:14px;display:flex;justify-content:space-between"><span>Upgrade auf GOLD</span><b>9,99 €</b></div>'
    + tabs_mf("Start"))

KASTEN_ZEILE = ('<div style="display:flex;justify-content:space-between;margin-top:12px">' + "".join(
    f'<div><div style="font-size:22px;font-weight:300;letter-spacing:-.02em">{n}</div><div style="font-size:12px;color:var(--mute);display:flex;gap:5px;align-items:center">'
    f'<span style="width:6px;height:6px;border-radius:50%;background:{c};{"outline:1px solid var(--mute);outline-offset:-1px;" if lab == "neu" else ""}"></span>{lab}</div></div>'
    for (lab, c), n in zip(FACH, KASTEN)) + '</div>')

# ---------- V2 Empfehlung: Etappe zuerst, Spanne leicht und groß ----------
v2 = wrap(sb() +
    '<div style="padding:14px 24px 0">'
    + label("Montag, 14. Dezember · Prüfung in 40 Tagen") +
    '<div style="margin-top:26px;font-size:15px;font-weight:600">Heute</div>'
    + big("Etappe 12", 48, 300, "margin-top:4px") +
    '<div style="font-size:15px;color:var(--mute);margin-top:10px">18 Fragen · ca. 15 Min.</div>'
    '<div style="margin-top:22px">' + etappe(7) + '</div>'
    '<div style="display:flex;justify-content:space-between;font-size:12.5px;color:var(--mute);margin-top:8px"><span>7 von 18 gefahren</span><span>6 wiederholen · 12 neu</span></div>'
    '<div style="margin-top:22px">' + btn("Weiterfahren") + '</div>'
    + hr("34px 0 22px") +
    label("Bestehens-Chance") +
    big(hl("63–78 %"), 46, 300, "margin-top:8px") +
    '<div style="margin-top:14px">' + spanne() + '</div>'
    '<div style="font-size:13.5px;line-height:1.45;margin-top:10px;color:var(--mute)">Sicherheit mittel – Vorfahrt ist noch wackelig (31 unsicher), 2 von 3 Übungsprüfungen bestanden.</div>'
    + hr("24px 0 18px") +
    '<div style="display:flex;justify-content:space-between;align-items:baseline"><div style="font-size:15px;font-weight:600">Lernkasten</div>' + label("1.127 Fragen") + '</div>'
    '<div style="margin-top:12px">' + kasten_linie() + '</div>' + KASTEN_ZEILE +
    '</div>' + tabs("Heute"))

# ---------- V3 Spanne oben, 40-Tage-Strecke, Etappe als Fläche mit rundem Knopf ----------
tage = "".join(
    f'<div style="flex:1;height:{26 if i == 11 else 14}px;border-radius:2px;background:{"var(--fg)" if i < 11 else ("var(--mark)" if i == 11 else "var(--line)")}"></div>'
    for i in range(40))
v3 = wrap(sb() +
    '<div style="padding:18px 24px 0">'
    + label("Bestehens-Chance · Sicherheit mittel") +
    big(hl("63–78 %"), 60, 300, "margin-top:10px") +
    '<div style="font-size:14px;color:var(--mute);margin-top:10px;line-height:1.45">Sicher wäre ab 85 %. Vorfahrt zieht dich runter.</div>'
    '<div style="margin-top:38px;display:flex;justify-content:space-between;align-items:baseline"><div style="font-size:15px;font-weight:600">Bis zur Prüfung</div>' + label("23.01. · noch 40 Tage") + '</div>'
    f'<div style="display:flex;gap:2px;align-items:flex-end;margin-top:14px;height:26px">{tage}</div>'
    '<div style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute);margin-top:8px"><span>11 Etappen gefahren</span><span>heute</span><span>Prüfung</span></div>'
    '<div style="margin-top:34px;padding:22px;background:var(--card);border-radius:var(--radius);box-shadow:var(--shadow)">'
    '<div style="display:flex;justify-content:space-between;align-items:center"><div>' + label("Heute") +
    big("Etappe 12", 34, 300, "margin-top:6px") +
    '<div style="font-size:14px;color:var(--mute);margin-top:8px">18 Fragen · 6 davon wiederholen</div></div>' + btn_round(60) + '</div>'
    '<div style="margin-top:20px">' + etappe(7) + '</div>'
    '<div style="font-size:12.5px;color:var(--mute);margin-top:8px">7 von 18 · ca. 9 Min. übrig</div></div>'
    '</div>' + tabs("Heute"))

# ---------- V4 Etappe in drei Abschnitten (die 2 Lücken des Logos trennen sie) ----------
def abschnitt(nr, titel, sub, n, state):
    dot = {"done": "background:var(--mark)", "now": "background:var(--fg)", "next": "border:1.5px solid var(--line)"}[state]
    col = "var(--mute)" if state == "done" else "var(--fg)"
    return (f'<div style="display:flex;gap:16px;align-items:center;padding:18px 0;border-bottom:1px solid var(--line);color:{col}">'
            f'<div style="width:10px;height:10px;border-radius:50%;box-sizing:border-box;flex:none;{dot}"></div>'
            f'<div style="flex:1"><div style="font-size:16px;{"font-weight:600" if state == "now" else ""}">{titel}</div><div style="font-size:13px;color:var(--mute);margin-top:2px">{sub}</div></div>'
            f'<div style="font-size:26px;font-weight:300">{n}</div></div>')

v4 = wrap(sb() +
    '<div style="padding:14px 24px 0">'
    '<div style="display:flex;justify-content:space-between;align-items:baseline">' + label("Etappe 12 · Montag") + label("Prüfung 23.01.") + '</div>'
    '<div style="margin-top:22px;font-size:30px;font-weight:300;line-height:1.2;letter-spacing:-.015em">Noch <b style="font-weight:600">11 Fragen</b>,<br>dann ist die Etappe geschafft.</div>'
    '<div style="margin-top:26px">' + etappe(7, h=8, gap=10) + '</div>'
    '<div style="margin-top:14px">'
    + abschnitt(1, "Wiederholen", "6 Fragen von gestern · alle richtig", "6", "done")
    + abschnitt(2, "Neu: Vorfahrt", "1 von 6 · rechts vor links", "6", "now")
    + abschnitt(3, "Neu: Verkehrszeichen", "6 Fragen · danach Etappe 13 frei", "6", "next") +
    '</div>'
    '<div style="margin-top:22px;display:flex;align-items:baseline;gap:10px"><div style="font-size:34px;font-weight:300;letter-spacing:-.02em">' + hl("63–78 %") + '</div>'
    '<div style="font-size:13px;color:var(--mute);line-height:1.35">Bestehens-Chance<br>Sicherheit mittel</div></div>'
    '<div style="position:absolute;left:24px;right:24px;bottom:104px">' + btn("Weiter mit Frage 8", arrow=True) + '</div>'
    '</div>' + tabs("Heute"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Start mit Ampel und großen Feldern", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24 (grau, nur Vergleich): Prüfungsampel oben, große Felder Lernen, Prüfung, Statistik, Fragebögen; der Nutzer wählt selbst, was er heute tut."),
    dict(name="Etappe zuerst", marke="", html=v2,
         text="Oben die heutige Etappe in großer, leichter Schrift mit Fahrstreifen (2 Lücken wie im Logo, Gelb = gefahren) und einem schwarzen Pillen-Knopf; darunter die Bestehens-Chance als leichte Zahlenspanne mit Leuchtstift und Grund, ganz unten der Lernkasten als feine Linie."),
    dict(name="Spanne und Strecke", marke="", html=v3,
         text="Die ehrliche Spanne steht ganz oben, darunter 40 feine Tagesstriche bis zur Prüfung (heute gelb); die Etappe liegt als ruhige Fläche mit rundem Pfeil-Knopf unten."),
    dict(name="Drei Abschnitte", marke="", html=v4,
         text="Ein Satz statt Kennzahlen („Noch 11 Fragen …“), die Etappe in drei Abschnitten, die genau den drei Teilen des Fahrstreifens entsprechen; Knopf unten am Daumen."),
]
