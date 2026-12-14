from common import *

GRATIS = "15 Fragen und 1 Übungsprüfung am Tag, alle Schilder, 3 Schild-Fotos"
DATEN = "Dein Lernstand bleibt auf diesem iPhone. Kein Konto, keine Werbung. Nur ein Schild-Foto geht auf Knopfdruck kurz zur Auswertung und wird nicht gespeichert."
HINWEIS = "Übungsfragen nach dem Prüfungsstoff – nicht der amtliche Fragenkatalog."

def row(a, b, last=False):
    return (f'<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;padding:14px 0;{"" if last else "border-bottom:1px solid var(--line);"}font-size:15.5px">'
            f'<span>{a}</span><span style="display:flex;gap:10px;align-items:center;color:var(--mute)">{b}{CHEV}</span></div>')

# ---------- V1 Marktführer (grau): Mehr-Menü als Liste mit GOLD-Banner ----------
MF_CHEV = '<svg width="8" height="14" viewBox="0 0 8 14" style="fill:none;stroke:var(--mute);stroke-width:2;flex:none"><path d="M1 1l6 6-6 6"/></svg>'
def mf_row(a, b, last=False):
    return (f'<div style="display:flex;justify-content:space-between;align-items:center;padding:13px 0;{"" if last else "border-bottom:1px solid var(--line);"}font-size:15.5px">'
            f'<span>{a}</span><span style="display:flex;gap:10px;align-items:center;color:var(--mute)">{b}{MF_CHEV}</span></div>')

def gruppe(titel, rows):
    return (f'<div style="padding:16px 16px 6px;font-size:12.5px;color:var(--mute)">{titel}</div><div style="margin:0 16px;padding:0 14px;background:var(--card);border-radius:var(--radius);border:1px solid var(--line)">'
            + "".join(mf_row(a, b, i == len(rows) - 1) for i, (a, b) in enumerate(rows)) + '</div>')

v1 = wrap_mf(sb() +
    '<div style="padding:4px 16px 4px;font-size:26px;font-weight:700">Mehr</div>'
    '<div style="margin:10px 16px 0;padding:16px;background:var(--ac);color:var(--onac);border-radius:var(--radius)">'
    '<div style="font-size:18px;font-weight:800">Upgrade auf GOLD</div><div style="font-size:14px;margin-top:4px">Alle Fragen, Videos, alle Sprachen · 9,99 €</div></div>'
    + gruppe("KONTO", [("Anmelden / Registrieren", ""), ("Geräte abgleichen", "Aus")])
    + gruppe("EINSTELLUNGEN", [("Führerscheinklasse", "B"), ("App-Sprache", "Deutsch"), ("Fragen-Sprache", "Deutsch"), ("Prüfungstermin", "23.01.")])
    + gruppe("INFO", [("Hilfe", ""), ("Datenschutz", ""), ("Impressum", "")])
    + tabs_mf("Mehr"))

# ---------- V2 Empfehlung: Termin groß und leicht, ruhiger Kauf-Block, Daten-Satz ----------
v2 = wrap(sb() +
    '<div style="padding:14px 24px 0">'
    + label("Deine Prüfung") +
    '<div style="display:flex;justify-content:space-between;align-items:flex-end;margin-top:6px">' + big(hl("23.01."), 60, 300) +
    '<div style="text-align:right;font-size:14px;line-height:1.45">noch 40 Tage<br><span style="color:var(--mute)">ändern</span></div></div>'
    '<div style="margin-top:22px">' + row("Klasse und Land", "B · Deutschland") + row("Sprache", "Deutsch") + row("Erinnerung", "19:30 Uhr", True) + '</div>'
    '<div style="margin-top:14px;padding:20px;border-radius:var(--radius);box-shadow:inset 0 0 0 1px var(--line)">'
    '<div style="display:flex;justify-content:space-between;align-items:baseline"><div style="font-size:16px;font-weight:600">Bis zur Prüfung</div>'
    '<div style="font-size:28px;font-weight:300">9,99 €</div></div>'
    '<div style="font-size:13.5px;color:var(--mute);margin-top:4px">einmal zahlen · kein Abo · gilt bis du bestanden hast</div>'
    '<div style="font-size:14px;line-height:1.5;margin-top:12px">Unbegrenzt Etappen, Übungsprüfungen und Schild-Fotos.<br>'
    f'<span style="color:var(--mute)">Gratis bleibt: {GRATIS}.</span></div>'
    '<div style="margin-top:16px">' + btn("Freischalten", "height:48px;font-size:15px") + '</div>'
    '<div style="text-align:center;font-size:13px;color:var(--mute);margin-top:10px">Kauf wiederherstellen</div></div>'
    f'<div style="font-size:12.5px;line-height:1.5;color:var(--mute);margin-top:16px">{DATEN}</div>'
    '</div>' + tabs("Ich"))

# ---------- V3 Einstellungen als ein Satz ----------
def u(t):
    return f'<span style="box-shadow:inset 0 -1.5px 0 var(--fg)">{t}</span>'

v3 = wrap(sb() +
    '<div style="padding:22px 24px 0">'
    + label("Über dich · antippen zum Ändern") +
    f'<div style="font-size:27px;font-weight:300;line-height:1.45;letter-spacing:-.01em;margin-top:14px">Ich mache Klasse {u("B")} in {u("Deutschland")}, '
    f'lerne auf {u("Deutsch")} und habe am {u("23.01.")} Prüfung. Erinnere mich um {u("19:30")}.</div>'
    '<div style="display:flex;justify-content:space-between;align-items:center;margin-top:36px;padding:18px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line)">'
    '<div><div style="font-size:16px">Bis zur Prüfung freischalten</div><div style="font-size:13px;color:var(--mute);margin-top:3px">9,99 € einmal · kein Abo</div></div>'
    '<div style="width:110px">' + btn("Kaufen", "height:44px;font-size:15px") + '</div></div>'
    f'<div style="font-size:13px;color:var(--mute);margin-top:12px;line-height:1.5">Gratis bleibt: {GRATIS}.</div>'
    f'<div style="font-size:13px;line-height:1.5;margin-top:24px">{DATEN}</div>'
    f'<div style="font-size:12px;color:var(--mute);margin-top:10px">{HINWEIS}</div>'
    '</div>' + tabs("Ich"))

# ---------- V4 Datenblatt zuerst ----------
def ort(was, wo, on=True):
    return (f'<div style="display:flex;justify-content:space-between;padding:12px 0;border-bottom:1px solid var(--line);font-size:15px">'
            f'<span>{was}</span><span style="color:{"var(--mute)" if on else "var(--fg)"}">{wo}</span></div>')

v4 = wrap(sb() +
    '<div style="padding:14px 24px 0">'
    '<div style="font-size:30px;font-weight:300;line-height:1.2;letter-spacing:-.015em">Alles bleibt<br>auf diesem iPhone.</div>'
    + label("Kein Konto, keine Werbung, kein Tracking.", "margin-top:10px") +
    '<div style="margin-top:20px">' + ort("Lernstand und Antworten", "nur hier") + ort("Übungsprüfungen", "nur hier") + ort("Schild-Foto", "kurz zur Auswertung", False) + '</div>'
    '<div style="display:flex;gap:28px;margin-top:30px">'
    '<div>' + label("Prüfung") + '<div style="font-size:28px;font-weight:300;margin-top:4px">23.01.</div></div>'
    '<div>' + label("Klasse") + '<div style="font-size:28px;font-weight:300;margin-top:4px">B</div></div>'
    '<div>' + label("Sprache") + '<div style="font-size:28px;font-weight:300;margin-top:4px">DE</div></div></div>'
    '<div style="margin-top:30px;padding:18px 20px;background:var(--card);border-radius:var(--radius);display:flex;justify-content:space-between;align-items:center;gap:12px">'
    '<div><div style="font-size:15px">Bis zur Prüfung · <b style="font-weight:600">9,99 €</b></div><div style="font-size:12.5px;color:var(--mute);margin-top:3px">einmal · kein Abo · gratis bleibt viel</div></div>' + btn_round(48) + '</div>'
    f'<div style="font-size:12px;color:var(--mute);margin-top:14px">{HINWEIS}</div>'
    '</div>' + tabs("Ich"))

VARIANTEN = [
    dict(name="So macht es der Marktführer: Mehr-Menü mit Upgrade-Banner", marke="marktfuehrer", html=v1,
         text="Nachzeichnung theorie24 (grau): Seite „Mehr“ mit Upgrade-Banner oben, Gruppen Konto (Anmelden, Abgleich), Einstellungen, Info als lange Liste."),
    dict(name="Termin groß, Kauf ruhig", marke="", html=v2,
         text="Der Prüfungstermin groß und leicht mit Leuchtstift oben, drei Einstellungen als Haarlinien-Liste, der Kauf als ruhiger Rahmen mit Preis, „kein Abo“ und was gratis bleibt; Daten-Satz statt Konto-Bereich."),
    dict(name="Ein Satz", marke="", html=v3,
         text="Alle Einstellungen in einem leichten Satz mit unterstrichenen Stellen zum Ändern; der Kauf als eine Zeile mit kleinem Knopf."),
    dict(name="Datenblatt zuerst", marke="", html=v4,
         text="Zuerst, wo welche Daten liegen (fast alles nur auf dem iPhone), dann Termin, Klasse, Sprache als drei leichte Werte, der Kauf kompakt."),
]
