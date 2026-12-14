from common import *

GRATIS = "15 Fragen am Tag, 1 Übungsprüfung am Tag, alle Schilder, 3 Schild-Fotos"
DATEN = "Dein Lernstand bleibt auf diesem iPhone. Kein Konto, keine Werbung. Nur ein Schild-Foto geht auf Knopfdruck kurz zur Auswertung und wird nicht gespeichert."
HINWEIS = "Übungsfragen nach dem Prüfungsstoff – nicht der amtliche Fragenkatalog."
CHEV = '<svg width="8" height="14" viewBox="0 0 8 14" style="fill:none;stroke:var(--mute);stroke-width:2;flex:none"><path d="M1 1l6 6-6 6"/></svg>'

def row(a, b, last=False):
    return (f'<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;padding:13px 0;{"" if last else "border-bottom:1px solid var(--line);"}font-size:15.5px">'
            f'<span>{a}</span><span style="display:flex;gap:10px;align-items:center;color:var(--mute)">{b}{CHEV}</span></div>')

# ---------- V1 Marktführer: Mehr-Menü als Liste mit GOLD-Banner ----------
def gruppe(titel, rows):
    return (f'<div style="padding:16px 16px 6px;font-size:12.5px;color:var(--mute)">{titel}</div><div style="margin:0 16px;padding:0 14px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line)">'
            + "".join(row(a, b, i == len(rows) - 1) for i, (a, b) in enumerate(rows)) + '</div>')

v1 = wrap(sb() +
    '<div style="padding:4px 16px 4px;font-size:26px;font-weight:700">Mehr</div>'
    '<div style="margin:10px 16px 0;padding:16px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">'
    '<div style="font-size:18px;font-weight:800">Upgrade auf GOLD</div><div style="font-size:14px;margin-top:4px">Alle Fragen, Videos, alle Sprachen · 9,99 €</div></div>'
    + gruppe("KONTO", [("Anmelden / Registrieren", ""), ("Geräte abgleichen", "Aus")])
    + gruppe("EINSTELLUNGEN", [("Führerscheinklasse", "B"), ("App-Sprache", "Deutsch"), ("Fragen-Sprache", "Deutsch"), ("Prüfungstermin", "23.01.")])
    + gruppe("INFO", [("Hilfe", ""), ("Datenschutz", ""), ("Impressum", "")])
    + tabs_mf("Mehr"))

# ---------- V2 Empfehlung: Prüfungstermin groß, ehrlicher Kauf, Daten-Satz ----------
v2 = wrap(sb() +
    '<div style="padding:2px 20px 0">'
    '<div style="display:flex;justify-content:space-between;align-items:flex-end;padding-bottom:14px;border-bottom:3px solid var(--fg)">'
    f'<div><div style="font-size:13px;color:var(--mute)">Deine Prüfung</div><div style="{H};font-size:58px;font-weight:700;line-height:1">23.01.</div></div>'
    '<div style="text-align:right;font-size:14px;line-height:1.4">noch <b>40 Tage</b><br><span style="text-decoration:underline">ändern</span></div></div>'
    + row("Klasse und Land", "B · Deutschland") + row("Sprache", "Deutsch") + row("Erinnerung", "19:30 Uhr") +
    '<div style="margin-top:18px;border:3px solid var(--ac);border-radius:var(--radius);padding:16px">'
    f'<div style="display:flex;justify-content:space-between;align-items:baseline"><div style="{H};font-size:22px;font-weight:700">Bis zur Prüfung</div>'
    f'<div style="{H};font-size:26px;font-weight:700">9,99 €</div></div>'
    '<div style="font-size:14px;color:var(--mute);margin-top:2px">einmal zahlen · kein Abo · gilt bis du bestanden hast</div>'
    '<div style="font-size:14.5px;line-height:1.45;margin-top:10px">Unbegrenzt Etappen, Übungsprüfungen und Schild-Fotos.<br>'
    f'<span style="color:var(--mute)">Gratis bleibt: {GRATIS}.</span></div>'
    '<div style="margin-top:12px">' + btn("Für 9,99 € freischalten", "height:50px;font-size:16px") + '</div>'
    '<div style="text-align:center;font-size:13px;margin-top:8px;text-decoration:underline">Kauf wiederherstellen</div></div>'
    f'<div style="display:flex;gap:10px;margin-top:16px;font-size:13px;line-height:1.4"><div style="width:4px;flex:none;background:var(--ok)"></div><div>{DATEN}</div></div>'
    f'<div style="font-size:12px;color:var(--mute);margin-top:10px">{HINWEIS}</div>'
    '</div>' + tabs("Ich"))

# ---------- V3 Fahrkarte: Kauf als Ticket zuerst, Einstellungen darunter ----------
v3 = wrap(sb() +
    '<div style="margin:6px 20px 0;background:var(--ac);color:var(--onac);border-radius:var(--radius);position:relative">'
    '<div style="padding:16px 18px 14px"><div style="font-size:12px;font-weight:800;letter-spacing:.1em">FAHRKARTE</div>'
    f'<div style="{H};font-size:30px;font-weight:700;line-height:1.05;margin-top:4px">Bis zur Prüfung</div>'
    '<div style="font-size:14px;margin-top:6px">gültig bis 23.01. – und bis du bestanden hast</div></div>'
    '<div style="border-top:2px dashed var(--onac);display:flex;justify-content:space-between;align-items:center;padding:14px 18px">'
    f'<div style="font-size:13px;line-height:1.3">einmal · kein Abo</div><div style="{H};font-size:28px;font-weight:700">9,99 €</div></div></div>'
    '<div style="margin:12px 20px 0;height:50px;border:2px solid var(--fg);border-radius:var(--radius);display:flex;align-items:center;justify-content:center;font-weight:800;font-size:16px">Fahrkarte kaufen</div>'
    f'<div style="margin:8px 20px 0;font-size:13px;color:var(--mute);line-height:1.4">Ohne Kauf: {GRATIS}.</div>'
    '<div style="margin:16px 20px 0">' + row("Prüfungstermin", "23.01.") + row("Klasse", "B · Deutschland") + row("Sprache", "Deutsch") + row("Kauf wiederherstellen", "", True) + '</div>'
    f'<div style="margin:12px 20px 0;padding:12px;border:1.5px dashed var(--line);border-radius:var(--radius);font-size:13px;line-height:1.4">{DATEN}</div>'
    + tabs("Ich"))

# ---------- V4 Satz zum Ausfüllen: Einstellungen als ein Satz ----------
def feld(t):
    return f'<span style="border-bottom:3px solid var(--ac);font-weight:800">{t}</span>'

v4 = wrap(sb() +
    f'<div style="padding:10px 22px 0;{H};font-size:26px;font-weight:700;line-height:1.35">'
    f'Ich mache Klasse {feld("B")} in {feld("Deutschland")}, meine Prüfung ist am {feld("23.01.")} und ich lerne auf {feld("Deutsch")}.</div>'
    '<div style="padding:8px 22px 0;font-size:13px;color:var(--mute)">Unterstrichenes antippen zum Ändern.</div>'
    '<div style="margin:24px 22px 0;padding-top:16px;border-top:3px solid var(--fg)">'
    f'<div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:18px">Bis zur Prüfung</b><b style="{H};font-size:24px">9,99 €</b></div>'
    '<div style="font-size:14px;line-height:1.45;margin-top:6px">Einmal zahlen, kein Abo. Alles unbegrenzt bis zur Prüfung.</div>'
    f'<div style="font-size:13.5px;line-height:1.45;margin-top:6px;color:var(--mute)">Gratis bleibt: {GRATIS}.</div>'
    '<div style="margin-top:14px">' + btn("Freischalten", "height:52px") + '</div>'
    '<div style="font-size:13px;margin-top:8px;text-decoration:underline">Kauf wiederherstellen</div></div>'
    f'<div style="margin:22px 22px 0;padding-top:14px;border-top:1px solid var(--line);font-size:13.5px;line-height:1.45"><b>Deine Daten.</b> {DATEN}</div>'
    f'<div style="margin:10px 22px 0;font-size:12px;color:var(--mute)">{HINWEIS}</div>'
    + tabs("Ich"))

# ---------- V5 Datenblatt zuerst: was wo liegt, dann Termin und Kauf kompakt ----------
def daten(was, wo, ok=True):
    return (f'<div style="display:flex;justify-content:space-between;padding:9px 0;border-bottom:1px dashed var(--line);font-size:14.5px"><span>{was}</span>'
            f'<b style="color:{"var(--ok)" if ok else "var(--warn)"}">{wo}</b></div>')

v5 = wrap(sb() +
    f'<div style="padding:6px 20px 0"><div style="{H};font-size:28px;font-weight:700">Ich</div>'
    '<div style="display:flex;gap:10px;margin-top:12px">'
    f'<div style="flex:1.3;padding:12px;border:2px solid var(--fg);border-radius:var(--radius)"><div style="font-size:12px;color:var(--mute)">Prüfung</div><div style="{H};font-size:28px;font-weight:700">23.01.</div><div style="font-size:12.5px">noch 40 Tage</div></div>'
    f'<div style="flex:1;padding:12px;border:2px solid var(--line);border-radius:var(--radius)"><div style="font-size:12px;color:var(--mute)">Klasse</div><div style="{H};font-size:28px;font-weight:700">B</div><div style="font-size:12.5px">Deutsch</div></div></div>'
    f'<div style="{H};font-size:18px;font-weight:700;margin-top:22px">Wo deine Daten liegen</div>'
    + daten("Lernstand und Lernkasten", "nur iPhone") + daten("Übungsprüfungen", "nur iPhone") + daten("Einstellungen", "nur iPhone")
    + daten("Schild-Foto", "kurz zur Auswertung", False) +
    '<div style="font-size:12.5px;color:var(--mute);margin-top:8px;line-height:1.4">Kein Konto, keine Werbung, keine Analyse-Dienste. Fotos werden nicht gespeichert.</div>'
    '<div style="margin-top:20px;padding:14px;background:var(--card);border-left:5px solid var(--ac);border-radius:var(--radius)">'
    '<div style="display:flex;justify-content:space-between;align-items:baseline"><b style="font-size:16px">Bis zur Prüfung · einmal</b>'
    f'<b style="{H};font-size:22px">9,99 €</b></div><div style="font-size:13px;color:var(--mute);margin-top:4px;line-height:1.4">kein Abo · gratis bleiben 15 Fragen/Tag und 1 Prüfung/Tag</div>'
    '<div style="margin-top:10px">' + btn("Freischalten", "height:46px;font-size:16px") + '</div></div>'
    f'<div style="font-size:12px;color:var(--mute);margin-top:10px">{HINWEIS}</div>'
    '</div>' + tabs("Ich"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Mehr-Menü mit Upgrade-Banner", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24: Seite „Mehr“ mit Upgrade-Banner oben, Gruppen Konto (Anmelden, Abgleich), Einstellungen, Info als lange Liste."),
    dict(name="Termin groß, Kauf ehrlich", marke="empfehlung", html=v2,
         text="Der Prüfungstermin ist das Wichtigste und steht groß oben; der Kauf ist ein klar umrandeter Block mit Preis, „kein Abo“ und was gratis bleibt; Daten-Satz statt Konto-Bereich."),
    dict(name="Fahrkarte", marke="", html=v3,
         text="Der Kauf als Fahrkarte mit Abriss-Linie „gültig bis zur Prüfung“, Einstellungen als kurze Liste darunter."),
    dict(name="Satz zum Ausfüllen", marke="", html=v4,
         text="Alle Einstellungen in einem Satz mit unterstrichenen Stellen zum Ändern; kein Listen-Menü."),
    dict(name="Datenblatt zuerst", marke="", html=v5,
         text="Zuerst, wo welche Daten liegen (fast alles nur auf dem iPhone), dann Termin und Klasse als zwei Felder und der Kauf kompakt."),
]
