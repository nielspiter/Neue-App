from common import *

# ---------- V1 Marktführer: Start mit Prüfungsampel und großen Feldern ----------
def mf_feld(titel, sub, icon, bar=None):
    b = ""
    if bar is not None:
        b = (f'<div style="height:6px;background:var(--line);border-radius:3px;margin-top:10px"><div style="width:{bar}%;height:6px;background:var(--ac);border-radius:3px"></div></div>')
    return (f'<div style="margin:0 16px 12px;padding:18px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line)">'
            f'<div style="display:flex;align-items:center;gap:14px"><svg width="34" height="34" viewBox="0 0 24 24" style="fill:none;stroke:var(--ac);stroke-width:1.8;stroke-linejoin:round">{icon}</svg>'
            f'<div style="flex:1"><div style="font-size:20px;font-weight:700">{titel}</div><div style="font-size:13px;color:var(--mute)">{sub}</div></div>'
            f'<svg width="10" height="16" viewBox="0 0 10 16" style="fill:none;stroke:var(--mute);stroke-width:2"><path d="M2 2l6 6-6 6"/></svg></div>{b}</div>')

v1 = wrap(sb() +
    '<div style="padding:6px 16px 10px;display:flex;justify-content:space-between;align-items:center"><div><div style="font-size:13px;color:var(--mute)">Erstprüfung</div>'
    '<div style="font-size:24px;font-weight:700">Führerschein Klasse B</div></div>'
    '<div style="width:38px;height:38px;border:2px solid var(--line);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;font-weight:800">B</div></div>'
    '<div style="margin:4px 16px 14px;padding:14px 16px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line);display:flex;align-items:center;gap:14px">'
    '<div style="display:flex;gap:6px;padding:7px 9px;background:var(--fg);border-radius:20px">'
    '<span style="width:16px;height:16px;border-radius:50%;background:var(--bad);opacity:.3"></span><span style="width:16px;height:16px;border-radius:50%;background:var(--warn)"></span>'
    '<span style="width:16px;height:16px;border-radius:50%;background:var(--ok);opacity:.3"></span></div>'
    '<div><div style="font-weight:700">Prüfungsampel: Gelb</div><div style="font-size:13px;color:var(--mute)">Noch nicht ganz bereit für die Prüfung</div></div></div>'
    + mf_feld("Lernen", "Nach Themen oder Fragebögen · 62 % gelernt", '<path d="M3 5h7a2 2 0 012 2v13a2 2 0 00-2-2H3ZM21 5h-7a2 2 0 00-2 2v13a2 2 0 012-2h7Z"/>', 62)
    + mf_feld("Prüfung", "Prüfungssimulation wie echt · 30 Fragen", '<path d="M6 3h12v18H6ZM9 8h6M9 12h6M9 16h4"/>')
    + mf_feld("Statistik", "Lernstand und letzte Prüfungen", '<path d="M4 20V11M10 20V5M16 20v-7M21 20H3"/>')
    + mf_feld("Fragebögen", "77 Bögen für Klasse B", '<path d="M5 3h14v18H5ZM8 7h8M8 11h8M8 15h5"/>')
    + '<div style="margin:0 16px;padding:14px 16px;border:1px dashed var(--line);border-radius:var(--radius);font-size:14px;display:flex;justify-content:space-between"><span>Upgrade auf GOLD</span><b style="color:var(--ac)">9,99 €</b></div>'
    + tabs_mf("Start"))

# ---------- V2 Empfehlung: Etappe zuerst + Fahrbahn-Strecke + Spanne ----------
def marker(pos_pct, txt):
    return (f'<div style="position:absolute;left:{pos_pct}%;top:0;transform:translateX(-50%);text-align:center;font-size:12px;font-weight:800;white-space:nowrap">{txt}'
            f'<svg width="12" height="8" viewBox="0 0 12 8" style="display:block;margin:1px auto 0;fill:var(--ac)"><path d="M0 0h12L6 8Z"/></svg></div>')

legende = ('<div style="display:flex;margin-top:8px">' + "".join(
    f'<div style="flex:1;padding-left:{0 if i==0 else 8}px;{"border-left:2px dashed var(--line);" if i else ""}"><div style="{H};font-size:22px;font-weight:700;line-height:1.1">{n}</div>'
    f'<div style="font-size:12px;color:var(--mute)">{lab}</div></div>'
    for i, (lab, n) in enumerate([("neu", 412), ("unsicher", 96), ("fast", 188), ("sicher", 431)])) + '</div>')

v2 = wrap(sb() +
    '<div style="padding:4px 20px 0">'
    '<div style="display:flex;justify-content:space-between;font-size:13px;color:var(--mute)"><span>Prüfung am 23.01. · noch 40 Tage</span><span>Klasse B</span></div>'
    f'<div style="margin-top:22px;font-size:13px;font-weight:800;letter-spacing:.12em;color:var(--ac)">HEUTE</div>'
    f'<div style="{H};font-size:64px;font-weight:700;line-height:.95;letter-spacing:-.01em">Etappe 12</div>'
    '<div style="font-size:17px;margin-top:8px;line-height:1.35"><b>18 Fragen</b> · davon 6 Wiederholungen<br><span style="color:var(--mute)">ca. 15 Minuten · passt in eine Busfahrt</span></div>'
    '<div style="margin-top:18px">' + btn("Etappe fahren") + '</div>'
    f'<div style="margin-top:30px;display:flex;justify-content:space-between;align-items:baseline"><div style="{H};font-size:20px;font-weight:700">Deine Strecke</div><div style="font-size:13px;color:var(--mute)">1.127 Fragen</div></div>'
    '<div style="position:relative;height:30px;margin-top:8px">' + marker(18, "12 neu") + marker(41, "6 zurück") + '</div>'
    + strasse() + legende +
    f'<div style="margin-top:26px;display:flex;justify-content:space-between;align-items:baseline"><div style="{H};font-size:20px;font-weight:700">Prüfungsreife</div>'
    '<div style="font-size:13px;color:var(--mute)">Sicherheit: mittel</div></div>'
    f'<div style="{H};font-size:34px;font-weight:700;margin:2px 0 6px">63–78 %<span style="font-size:15px;font-family:var(--font);font-weight:400;color:var(--mute)"> Bestehens-Chance</span></div>'
    + spanne() +
    '<div style="font-size:13.5px;line-height:1.4;margin-top:6px"><b>Warum:</b> Vorfahrt noch wackelig (31 unsicher), 2 von 3 Übungsprüfungen bestanden.</div>'
    '</div>' + tabs("Heute"))

# ---------- V3 Strecke senkrecht: Etappen als Kilometersteine bis zur Prüfung ----------
def stein(nr, txt, sub, state):
    col = {"done": "var(--mute)", "heute": "var(--fg)", "next": "var(--fg)"}[state]
    dot = {"done": "background:var(--mute)", "heute": "background:var(--ac);width:22px;height:22px;left:-11px", "next": "background:var(--bg);border:2px solid var(--fg)"}[state]
    return (f'<div style="position:relative;padding:0 0 18px 38px;color:{col}"><div style="position:absolute;left:-8px;top:3px;width:16px;height:16px;{dot}"></div>'
            f'<div style="font-size:12px;letter-spacing:.08em;font-weight:700">{nr}</div><div style="font-size:16px;font-weight:700">{txt}</div><div style="font-size:13px;color:var(--mute)">{sub}</div></div>')

v3 = wrap(sb() +
    '<div style="padding:4px 20px 12px;display:flex;justify-content:space-between;align-items:flex-end;border-bottom:2px solid var(--line)">'
    f'<div><div style="font-size:12px;color:var(--mute)">Bestehens-Chance</div><div style="{H};font-size:30px;font-weight:700;line-height:1">63–78 %</div></div>'
    '<div style="text-align:right;font-size:13px;line-height:1.35"><b>Prüfung 23.01.</b><br><span style="color:var(--mute)">noch 40 Tage · 28 Etappen</span></div></div>'
    '<div style="position:relative;margin:16px 0 0 44px">'
    '<div style="position:absolute;left:-14px;top:-16px;width:28px;height:610px;background:var(--line)"></div>'
    '<div style="position:absolute;left:-1px;top:-16px;height:610px;border-left:2px dashed var(--bg)"></div>'
    + stein("ETAPPE 10", "erledigt", "17 von 18 richtig", "done")
    + stein("ETAPPE 11 · GESTERN", "erledigt", "15 von 18 richtig · 3 kommen heute wieder", "done") +
    '<div style="position:relative;margin:0 18px 18px 26px;padding:16px;border:3px solid var(--ac);border-radius:var(--radius)">'
    '<div style="position:absolute;left:-37px;top:18px;width:24px;height:24px;background:var(--ac)"></div>'
    f'<div style="font-size:12px;letter-spacing:.1em;font-weight:800;color:var(--ac)">HEUTE</div><div style="{H};font-size:40px;font-weight:700;line-height:1">Etappe 12</div>'
    '<div style="font-size:15px;margin:6px 0 14px">18 Fragen · 6 Wiederholungen · ca. 15 Min.</div>' + btn("Losfahren", "height:52px;font-size:17px") + '</div>'
    + stein("ETAPPE 13 · MORGEN", "16 Fragen", "Schwerpunkt Vorfahrt", "next")
    + stein("ETAPPE 14", "16 Fragen", "+ Übungsprüfung", "next") +
    '<div style="position:relative;padding-left:38px"><div style="position:absolute;left:-16px;top:0;width:32px;height:6px;background:var(--fg)"></div>'
    f'<div style="{H};font-size:18px;font-weight:700;padding-top:10px">Prüfung · 23.01.</div><div style="font-size:13px;color:var(--mute)">Haltelinie</div></div>'
    '</div>' + tabs("Heute"))

# ---------- V4 Kartenstapel: erste Frage schon sichtbar, Fächer als Spuren ----------
def spur(lab, n, mx, col):
    return (f'<div style="display:flex;align-items:center;gap:10px;margin-top:9px"><div style="width:68px;font-size:13px">{lab}</div>'
            f'<div style="flex:1;height:14px;border-bottom:2px dashed var(--line)"><div style="width:{round(n/mx*100)}%;height:14px;background:{col}"></div></div>'
            f'<div style="width:36px;text-align:right;{H};font-weight:700">{n}</div></div>')

v4 = wrap(sb() +
    '<div style="padding:6px 20px 0;font-size:14px;display:flex;justify-content:space-between"><b>Prüfung 23.01.</b><span style="color:var(--mute)">Chance 63–78 %</span></div>'
    '<div style="position:relative;margin:26px 20px 0;height:330px">'
    '<div style="position:absolute;left:16px;right:-8px;top:-14px;height:300px;border:2px solid var(--line);border-radius:var(--radius);background:var(--card)"></div>'
    '<div style="position:absolute;left:8px;right:0;top:-7px;height:310px;border:2px solid var(--line);border-radius:var(--radius);background:var(--card)"></div>'
    '<div style="position:absolute;left:0;right:8px;top:0;height:320px;border:2px solid var(--fg);border-radius:var(--radius);background:var(--card);padding:18px;box-sizing:border-box">'
    f'<div style="display:flex;justify-content:space-between;font-size:13px"><b style="color:var(--ac)">ETAPPE 12</b><span>1 / 18</span></div>'
    f'<div style="{H};font-size:26px;font-weight:700;line-height:1.15;margin-top:14px">Wer darf an dieser Kreuzung zuerst fahren?</div>'
    '<div style="display:flex;gap:10px;margin-top:16px;align-items:center">' + vg(46) + vstr(40) +
    '<div style="font-size:13px;color:var(--mute)">Vorfahrt · 5 Fehlerpunkte</div></div>'
    '<div style="position:absolute;left:18px;right:18px;bottom:18px">' + btn("Karte aufdecken", "height:52px;font-size:17px") + '</div></div></div>'
    '<div style="padding:4px 20px 0;font-size:14px">18 Karten heute, davon <b>6 Wiederholungen</b></div>'
    f'<div style="margin:26px 20px 0"><div style="{H};font-size:19px;font-weight:700">Lernkasten</div>'
    + spur("neu", 412, 431, "var(--line)") + spur("unsicher", 96, 431, "var(--bad)") + spur("fast", 188, 431, "var(--warn)") + spur("sicher", 431, 431, "var(--ok)") +
    '</div>' + tabs("Heute"))

# ---------- V5 Fahrplan-Tafel: Abfahrten des Tages + Tagesstreifen bis zur Prüfung ----------
def zeile(zeit, was, info, hl=False):
    st = "background:var(--ac);color:var(--onac);" if hl else ""
    return (f'<div style="display:flex;gap:12px;padding:13px 20px;border-bottom:1px solid var(--line);{st}">'
            f'<div style="width:64px;{H};font-size:17px;font-weight:700">{zeit}</div><div style="flex:1"><div style="font-size:16px;font-weight:700">{was}</div>'
            f'<div style="font-size:13px;opacity:.75">{info}</div></div></div>')

tage = "".join(f'<div style="flex:1;height:22px;background:{"var(--fg)" if i < 11 else ("var(--ac)" if i == 11 else "var(--line)")}"></div>' for i in range(40))
v5 = wrap(sb() +
    f'<div style="padding:8px 20px 14px"><div style="{H};font-size:30px;font-weight:700">Fahrplan</div><div style="font-size:14px;color:var(--mute)">Montag, 14.12. · Klasse B</div></div>'
    '<div style="border-top:3px solid var(--fg)">'
    + zeile("JETZT", "Etappe 12 · 18 Fragen", "12 neue + 6 Wiederholungen · ca. 15 Min. · antippen zum Start", True)
    + zeile("danach", "Übungsprüfung", "1 von 1 gratis heute · 30 Fragen")
    + zeile("morgen", "Etappe 13 · 16 Fragen", "Schwerpunkt Vorfahrt")
    + zeile("23.01.", "Prüfung", "noch 40 Tage") + '</div>'
    f'<div style="margin:24px 20px 0"><div style="display:flex;justify-content:space-between;font-size:13px"><b>40 Tage bis zur Prüfung</b><span style="color:var(--mute)">11 gefahren</span></div>'
    f'<div style="display:flex;gap:2px;margin-top:8px">{tage}</div></div>'
    f'<div style="margin:22px 20px 0"><div style="font-size:13px"><b>Lernkasten</b> · neu 412 · unsicher 96 · fast 188 · sicher 431</div><div style="margin-top:8px">' + strasse(h=22, rand=2, mitte=False) + '</div></div>'
    f'<div style="margin:22px 20px 0;padding-top:12px;border-top:1px solid var(--line);font-size:14px;line-height:1.45"><b style="{H};font-size:22px">63–78 %</b> Bestehens-Chance · Sicherheit mittel<br>'
    '<span style="color:var(--mute)">weil Vorfahrt noch unsicher ist</span></div>'
    + tabs("Heute"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Start mit Ampel und großen Feldern", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24: Prüfungsampel oben, darunter große Felder Lernen, Prüfung, Statistik, Fragebögen; der Nutzer wählt selbst, was er heute tut."),
    dict(name="Etappe zuerst", marke="empfehlung", html=v2,
         text="Statt Feldern zum Aussuchen steht die fertige Tagesetappe groß oben mit einem breiten Startknopf; darunter der Lernkasten als Fahrbahn und die Prüfungsreife als ehrliche Spanne mit Grund."),
    dict(name="Strecke bis zur Prüfung", marke="", html=v3,
         text="Eine senkrechte Fahrbahn mit Etappen als Stationen bis zur Haltelinie „Prüfung“; zeigt gestern, heute und die nächsten Tage statt einzelner Bereiche."),
    dict(name="Kartenstapel", marke="", html=v4,
         text="Die erste Frage der Etappe liegt schon als Karte oben auf; der Lernkasten steht als vier Spuren darunter statt einer Statistik-Seite."),
    dict(name="Fahrplan-Tafel", marke="", html=v5,
         text="Der Tag als Abfahrtstafel (jetzt, danach, morgen, Prüfung) mit 40-Tage-Streifen; kein Feld- oder Kachelaufbau."),
]
