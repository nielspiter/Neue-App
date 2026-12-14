# Bildschirme 1-3 (Fristen, Pruefen-Ergebnis, Verfahren). Jede Variante: (name, unterschied, marke, html)
from gen_stile import phone, tabbar, mftabs


def ticks(total=30, done=26):
    t = []
    for i in range(total):
        if i < done:
            t.append('<i style="flex:1;height:12px;background:var(--fg)"></i>')
        elif i == done:
            t.append('<i style="flex:1;height:22px;background:var(--ac)"></i>')
        else:
            t.append('<i style="flex:1;height:12px;border:1.5px solid var(--ac)"></i>')
    return "".join(t)


# ---------- 1 Fristen ----------
S1 = []
S1.append(("Fallkarten mit „bis zu“-Betrag (So macht es der Marktführer)", "Nachzeichnung Catch: Entdecken-Liste mit Logo, Betrag, Frist und Claim-Knopf.", "marktfuehrer", phone("""
<div style="font:800 32px var(--font);margin:6px 0 12px">Entdecken</div>
<div style="display:flex;align-items:center;gap:8px;background:#E4E4E9;border-radius:12px;padding:10px 12px;color:#888"><svg class="i"><use href="#g-search"/></svg>Firma oder Marke suchen</div>
<div style="display:flex;gap:8px;margin:12px 0"><span class="chip" style="background:#111;color:#fff">Alle</span><span class="chip">Kein Beleg nötig</span><span class="chip">Endet bald</span></div>
<div class="k" style="margin:4px 0 8px">Für Marken, die du nutzt</div>
""" + "".join(f"""<div class="cd" style="margin-bottom:10px;display:flex;gap:12px;align-items:center"><div class="logo">LOGO</div><div style="flex:1"><div style="font-weight:700">{a}</div><div style="font-size:13px;color:#777">{b}</div><div style="font-weight:800;font-size:17px;margin-top:3px">Bis zu {c}</div></div><span class="pill">Anspruch</span></div>""" for a, b, c in [("Social-Media-Datenleck", "Frist 12.01. · Kein Beleg nötig", "600 $"), ("Airline Verspätung", "Frist 30.01. · Beleg nötig", "600 €"), ("Streaming-Abo", "Frist 05.02. · Kein Beleg nötig", "75 $"), ("Snack-Etikett", "Frist 18.02. · Kein Beleg nötig", "20 $")]), mftabs("Entdecken"), mf=True)))

S1.append(("Frist-Stempel mit Tage-Lineal", "Statt einer Liste von Lockbeträgen steht oben nur die eine nächste Frist als Stempel mit Tage-Lineal; Geld zeigt die App erst als ehrliche Summe unten.", "empfehlung", phone(f"""
<div style="display:flex;justify-content:space-between;align-items:flex-end;padding:4px 0 9px;border-bottom:1.5px solid var(--line)"><div class="hd" style="font-size:30px;font-weight:600;line-height:1">Fristen</div><div class="mo" style="font-size:14px;color:var(--mute)">Do 10.12.2026</div></div>
<div style="margin-top:14px;background:var(--card);border:1.5px solid var(--line);border-left:10px solid var(--ac2);padding:12px 14px 10px">
<div class="k">Nächste Frist · Akte F-2611</div>
<div style="display:flex;align-items:center;gap:7px;margin-top:5px;font-weight:700;font-size:17px"><svg class="i"><use href="#i-plane"/></svg>LH 1172 Frankfurt → Lissabon</div>
<div style="font-size:13.5px;color:var(--mute)">Frist 1: Lufthansa soll 400 € zahlen. Anschreiben am 14.11. geschickt.</div>
<div style="display:flex;align-items:center;gap:18px;margin-top:12px">
<div class="stamp" style="transform:rotate(-4deg);padding:5px 12px 3px;text-align:center;margin-left:4px"><div style="font-size:12px">Frist endet</div><div style="font-size:44px;line-height:1;font-weight:700">14.12.</div><div style="font-size:12px">Mo · 24:00 Uhr</div></div>
<div><div class="hd" style="font-size:64px;line-height:.85;font-weight:700">4</div><div style="font-weight:700;font-size:15px">Tage noch</div></div></div>
<div style="display:flex;gap:2px;margin-top:14px;height:22px;align-items:flex-end">{ticks()}</div>
<div class="mo" style="display:flex;justify-content:space-between;font-size:11.5px;color:var(--mute);margin-top:3px"><span>14.11. geschickt</span><span>heute</span><span>14.12.</span></div></div>
<div style="display:flex;gap:8px;margin-top:10px"><div class="btn" style="flex:1.6;font-size:15px">Erinnerung vorbereiten</div><div class="btn2" style="flex:1">Geld ist da</div></div>
<div class="k" style="margin:16px 0 2px">Danach</div>
<div style="display:flex;gap:12px;padding:9px 0;border-top:1px solid var(--line)"><div class="mo" style="width:52px;font-weight:700">14.01.</div><div style="flex:1">LH 1172 · Frist 2, sonst Schlichtung beim söp</div></div>
<div style="display:flex;gap:12px;padding:9px 0;border-top:1px solid var(--line)"><div class="mo" style="width:52px;font-weight:700">27.01.</div><div style="flex:1">Fernwärme · letzter Tag zum Anmelden beim Bundesamt für Justiz <span class="tag" style="color:var(--ac)">Muster&shy;feststellung</span></div></div>
<div style="display:flex;gap:12px;padding:9px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line)"><div class="mo" style="width:52px;font-weight:700;color:var(--mute)">offen</div><div style="flex:1">Datenleck 2021 · Anmelden möglich, Ende noch nicht festgelegt</div></div>
<div style="position:absolute;left:0;right:0;bottom:0;padding:9px 18px 10px;border-top:1.5px solid var(--line);background:var(--card);display:flex;justify-content:space-between;align-items:center">
<div><div class="k">Zurückgeholt 2026</div><div class="mo" style="font-size:22px;font-weight:700">422,48 €</div></div>
<div style="text-align:right;font-size:12.5px;line-height:1.3"><b>Provision bei uns: 0 €</b><br><span style="color:var(--mute)">Inkasso-Portal: ca. 126 €</span></div></div>
""", tabbar("Fristen"))))

S1.append(("Fristen-Fahrplan", "Zeitleiste wie ein Abfahrtsplan statt Fallkarten: Datum links, nächste Frist als erste „Abfahrt“ hervorgehoben.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 2px">Fristen</div>
<div style="font-size:14px;color:var(--mute);margin-bottom:12px">Was als Nächstes fällig wird</div>
<div style="display:grid;grid-template-columns:62px 1fr;border-top:2px solid var(--line)">
<div class="mo" style="padding:10px 0;font-size:13px;color:var(--mute);border-bottom:1px solid var(--line)">Datum</div><div class="k" style="padding:12px 0;border-bottom:1px solid var(--line)">Was</div>
<div style="padding:12px 0;background:var(--ac);color:var(--acfg);margin-left:-18px;padding-left:18px"><div class="hd" style="font-size:24px;font-weight:700;line-height:1">14.12.</div><div style="font-size:12px">in 4 Tagen</div></div>
<div style="padding:12px 0;background:var(--ac);color:var(--acfg);margin-right:-18px;padding-right:18px"><b style="font-size:17px">LH 1172 · Frist 1</b><br><span style="font-size:13.5px">400 € von Lufthansa. Danach Frist 2 bis 14.01.</span></div>
""" + "".join(f"""<div class="mo" style="padding:12px 0;font-weight:700;border-bottom:1px solid var(--line)">{d}</div><div style="padding:12px 0;border-bottom:1px solid var(--line)"><b>{a}</b><br><span style="font-size:13.5px;color:var(--mute)">{b}</span></div>""" for d, a, b in [("14.01.", "LH 1172 · Frist 2", "Zahlt Lufthansa nicht: Schlichtung beim söp, kostenlos"), ("27.01.", "Fernwärme · Anmeldung", "Musterfeststellung, letzter Tag vor dem ersten Termin"), ("02.03.", "ICE 597 · erledigt", "22,48 € am 09.12. ausgezahlt"), ("offen", "Datenleck 2021", "Anmelden möglich, Ende noch nicht festgelegt")]) + """</div>
<div class="btn" style="margin-top:14px">Erinnerung an Lufthansa vorbereiten</div>
<div class="note" style="margin-top:8px">Zurückgeholt 422,48 € · Provision 0 € (Inkasso-Portal ca. 126 €)</div>
""", tabbar("Fristen"))))

cal = "".join(
    f'<div style="height:34px;display:flex;align-items:center;justify-content:center;font-size:13px;font-weight:700;'
    + ("background:var(--bad);color:#fff;" if d == 14 else "outline:2px solid var(--fg);outline-offset:-2px;" if d == 10 else "color:var(--mute);" if d < 10 else "")
    + f'">{d}</div>' for d in range(1, 32))
S1.append(("Monatsband", "Ein Dezember-Kalenderband zeigt alle Fristtage auf einen Blick, statt einzelne Karten durchzublättern.", "", phone(f"""
<div style="display:flex;justify-content:space-between;align-items:baseline;margin:4px 0 8px"><div class="hd" style="font-size:30px;font-weight:600">Dezember</div><div class="k">3 Fristen</div></div>
<div style="display:grid;grid-template-columns:repeat(7,1fr);gap:2px;border-top:1.5px solid var(--line);padding-top:6px">{"".join(f'<div class="k" style="text-align:center;font-size:10px">{w}</div>' for w in ["Di","Mi","Do","Fr","Sa","So","Mo"])}{cal}</div>
<div style="margin-top:16px;border:1.5px solid var(--line);background:var(--card);padding:14px">
<div class="k" style="color:var(--bad)">Montag 14.12. · in 4 Tagen</div>
<div class="hd" style="font-size:26px;font-weight:600;line-height:1.1;margin:4px 0">LH 1172: Lufthansa muss 400 € zahlen</div>
<div style="font-size:14px;color:var(--mute)">Frist 1 aus Ihrem Anschreiben vom 14.11. Zahlt sie nicht, folgt Frist 2 bis 14.01.</div>
<div class="btn" style="margin-top:12px">Erinnerung vorbereiten</div></div>
<div style="margin-top:14px;font-size:14px"><div style="padding:8px 0;border-top:1px solid var(--line)"><b class="mo">27.01.</b> Fernwärme · Anmeldung beim Bundesamt für Justiz</div><div style="padding:8px 0;border-top:1px solid var(--line)"><b class="mo">offen</b> Datenleck 2021 · Anmelden möglich</div></div>
""", tabbar("Fristen", "t2"))))

S1.append(("In ganzen Sätzen", "Die Frist steht als großer, gesprochener Satz da, ohne Karten, ohne Logo.", "", phone("""
<div class="k" style="margin-top:10px">Do 10.12. · Ihre nächste Frist</div>
<div class="hd" style="font-size:38px;line-height:1.08;font-weight:600;margin:8px 0 12px">Lufthansa hat noch <span style="color:var(--ac)">4 Tage</span>, um Ihnen 400 € zu zahlen.</div>
<div style="font-size:15px;color:var(--mute)">Frist 1 endet Montag, 14.12., 24:00 Uhr. Flug LH 1172 vom 08.11., Anschreiben am 14.11. geschickt.</div>
<div style="display:flex;gap:8px;margin:16px 0 20px"><div class="btn" style="flex:1.5">Erinnerung schreiben</div><div class="btn2" style="flex:1">Geld ist da</div></div>
<div class="hr"></div>
<p style="font-size:17px;line-height:1.35;margin:12px 0"><b>Am 27.01.</b> endet die Anmeldung zur Musterfeststellung „Preiserhöhung Fernwärme“.</p>
<div class="hr1"></div>
<p style="font-size:17px;line-height:1.35;margin:12px 0"><b>Ohne Datum:</b> Beim Datenleck 2021 können Sie sich jetzt schon anmelden.</p>
<div class="hr1"></div>
<p style="font-size:14px;margin:12px 0;color:var(--mute)">Zurückgeholt 2026: 422,48 €. Davon haben Sie niemandem etwas abgegeben.</p>
""", tabbar("Fristen"))))

# ---------- 2 Pruefen-Ergebnis ----------
S2 = []
S2.append(("Treffer-Karte „Bis zu 600 €“ (So macht es der Marktführer)", "Nachzeichnung: grüner Treffer-Haken, Firmenlogo, „bis zu“-Betrag, ein großer Antrags-Knopf.", "marktfuehrer", phone("""
<div style="display:flex;align-items:center;gap:6px;margin:6px 0 18px;font-weight:600;color:#555"><svg class="i" style="transform:rotate(180deg)"><use href="#g-chev"/></svg>Zurück</div>
<div class="cd" style="text-align:center;padding:26px 18px">
<svg style="width:64px;height:64px;color:#444"><use href="#g-check"/></svg>
<div style="font:800 26px var(--font);margin:10px 0 4px">Treffer gefunden!</div>
<div style="color:#777">Du könntest berechtigt sein</div>
<div style="display:flex;align-items:center;gap:12px;margin:20px 0;text-align:left"><div class="logo">LOGO</div><div><b>Airline-Verspätung</b><div style="font-size:13px;color:#777">Flug am 08.11.</div></div></div>
<div style="font:800 40px var(--font)">Bis zu 600 €</div>
<div style="font-size:13px;color:#777;margin-top:4px">Beleg nötig: Ja</div></div>
<div class="pill" style="margin-top:20px;text-align:center;padding:16px;font-size:17px">Jetzt Anspruch stellen</div>
<div style="text-align:center;font-size:12px;color:#999;margin-top:10px">Wir übernehmen den Rest · 25 % Erfolgsgebühr</div>
""", mftabs("Entdecken"), mf=True)))

S2.append(("Bescheid mit Rechenweg", "Statt „bis zu“ und Logo: gelesene Bordkarte, fester Betrag mit Bedingung, sichtbarer Rechenweg und Quelle, Anschreiben statt Abgabe an ein Portal. Runde 2: Weg ohne Foto (Flug-/Zugnummer + Datum) über dem Ergebnis; Foto bleibt Hauptweg.", "empfehlung", phone("""
<div style="display:flex;justify-content:space-between;align-items:flex-end;padding:4px 0 8px;border-bottom:1.5px solid var(--line)"><div class="hd" style="font-size:30px;font-weight:600;line-height:1">Prüfen</div><div class="k">Foto wird nicht gespeichert</div></div>
<div class="btn2" style="margin-top:10px;min-height:48px;border-width:2px;font-size:16px"><svg class="i"><use href="#i-cam"/></svg>Bordkarte oder Ticket fotografieren</div>
<div class="k" style="margin:9px 0 4px">oder ohne Foto</div>
<div style="display:flex;gap:6px;align-items:stretch">
<div style="flex:1.15;min-height:44px;border:1.5px solid var(--line);background:var(--card);padding:3px 8px;border-radius:var(--radius)"><div style="font-size:10.5px;color:var(--mute);font-weight:700">Flug- oder Zugnummer</div><div class="mo" style="font-weight:700;font-size:15px">LH 1172</div></div>
<div style="flex:.9;min-height:44px;border:1.5px solid var(--line);background:var(--card);padding:3px 8px;border-radius:var(--radius)"><div style="font-size:10.5px;color:var(--mute);font-weight:700">Datum</div><div class="mo" style="font-weight:700;font-size:15px">08.11.2026</div></div>
<div class="btn" style="flex:none;min-height:44px;width:76px;font-size:15px;padding:0">Prüfen</div></div>
<div style="display:flex;justify-content:space-between;align-items:baseline;margin:14px 0 4px;border-top:1.5px solid var(--line);padding-top:6px"><div class="hd" style="font-size:17px;font-weight:600">Ergebnis</div><div class="k">aus Bordkarte gelesen</div></div>
<div style="display:grid;grid-template-columns:1.1fr .9fr .6fr;border:1.5px solid var(--line);background:var(--card);border-right:4px dashed var(--line)">
<div style="padding:4px 9px;border-right:1px solid var(--line)"><div class="k" style="font-size:9.5px">Flug</div><div class="mo" style="font-weight:700;font-size:16px">LH 1172</div></div>
<div style="padding:4px 9px;border-right:1px solid var(--line)"><div class="k" style="font-size:9.5px">Datum</div><div class="mo" style="font-weight:700;font-size:16px">08.11.</div></div>
<div style="padding:4px 9px"><div class="k" style="font-size:9.5px">Sitz</div><div class="mo" style="font-weight:700;font-size:16px">23C</div></div>
<div style="padding:4px 9px;border-top:1px solid var(--line);grid-column:1/4"><span class="mo" style="font-weight:700;font-size:16px">FRA → LIS</span> <span style="font-size:12.5px;color:var(--mute)">· Ankunft 3 h 40 min später</span></div></div>
<div style="display:flex;align-items:center;gap:16px;margin:12px 0 8px">
<div class="stamp" style="transform:rotate(-5deg);font-size:14px;font-weight:600;padding:5px 9px">Kommt in<br>Frage</div>
<div class="mo" style="font-size:48px;font-weight:700;line-height:1">400 €</div></div>
<div style="font-size:13.5px;margin-bottom:6px">… wenn die Verspätung nicht durch außergewöhnliche Umstände kam (z. B. Unwetter, Fluglotsen-Streik).</div>
<div style="font-size:13.5px">
<div style="display:flex;justify-content:space-between;padding:5px 0;border-top:1px solid var(--line)"><span>Strecke 1.880 km</span><b>1.500–3.500 km → 400 €</b></div>
<div style="display:flex;justify-content:space-between;padding:5px 0;border-top:1px solid var(--line)"><span>Ankunft 3 h 40 min später</span><b>ab 3 h ✓</b></div>
<div style="display:flex;justify-content:space-between;padding:5px 0;border-top:1px solid var(--line);border-bottom:1px solid var(--line)"><span>Abflug in der EU</span><b>jede Airline ✓</b></div></div>
<div style="display:flex;justify-content:space-between;font-size:12.5px;margin:6px 0 10px"><span>Sicherheit: <b>hoch</b> <span style="display:inline-flex;gap:2px;vertical-align:-1px"><i style="width:10px;height:10px;background:var(--fg)"></i><i style="width:10px;height:10px;background:var(--fg)"></i><i style="width:10px;height:10px;background:var(--fg)"></i></span></span><span>Quelle: Art. 7 VO 261/2004</span></div>
<div class="btn">Anschreiben an Lufthansa vorbereiten</div>
<div class="note" style="margin-top:6px">Keine Rechtsberatung. Sie schicken selbst; Mitklage reicht nichts ein und nimmt keine Provision.</div>
""", tabbar("Prüfen"))))


def ruler(lbl, marks, pos, val):
    m = "".join(f'<span style="position:absolute;left:{p}%;top:0;height:14px;border-left:1.5px solid var(--fg)"></span><span class="mo" style="position:absolute;left:{p}%;top:16px;font-size:11px;transform:translateX(-50%)">{t}</span>' for p, t in marks)
    return f'''<div class="k" style="margin-top:14px">{lbl}</div><div style="position:relative;height:56px;margin:6px 8px 0;border-top:2px solid var(--fg)">{m}
<span style="position:absolute;left:{pos}%;top:-14px;width:0;height:0;border:8px solid transparent;border-top:12px solid var(--ac);transform:translateX(-50%)"></span><span style="position:absolute;left:{pos}%;top:32px;transform:translateX(-50%);background:var(--ac);color:var(--acfg);font-weight:700;font-size:13px;padding:1px 6px;white-space:nowrap">{val}</span></div>'''


S2.append(("Rechen-Lineale", "Zwei Lineale (Entfernung, Verspätung) zeigen, wo Ihr Flug liegt, statt nur eine Zahl zu nennen.", "", phone(f"""
<div class="hd" style="font-size:26px;font-weight:600;margin:6px 0 2px">LH 1172 · 08.11.</div>
<div style="color:var(--mute);font-size:14px">Frankfurt → Lissabon, aus Ihrer Bordkarte gelesen</div>
{ruler("Entfernung", [(0,"0"),(30,"1.500"),(70,"3.500 km")], 37.6, "1.880 km → 400 €")}
{ruler("Verspätung am Ziel", [(0,"0"),(50,"2 h"),(75,"3 h")], 92, "3:40")}
<div style="margin-top:18px;border:1.5px solid var(--line);padding:12px;background:var(--card)"><div class="k">Ergebnis</div><div class="hd" style="font-size:30px;font-weight:700">400 € kommen in Frage</div><div style="font-size:13.5px;color:var(--mute)">wenn kein außergewöhnlicher Umstand vorlag · Sicherheit hoch · Art. 7 VO 261/2004</div></div>
<div class="btn" style="margin-top:14px">Anschreiben vorbereiten</div>
<div class="note" style="margin-top:8px">Keine Rechtsberatung. Sie schicken selbst.</div>
""", tabbar("Prüfen"))))

S2.append(("Prüfbogen zum Abhaken", "Ein Formular mit Ja/Nein-Kästchen, das der Nutzer gegenprüfen kann, statt einer fertigen Treffermeldung.", "", phone("""
<div class="hd" style="font-size:26px;font-weight:600;margin:6px 0 8px">Prüfbogen Flug</div>
<div style="display:grid;grid-template-columns:1fr 44px 44px;border:1.5px solid var(--line);background:var(--card);font-size:14px">
<div class="k" style="padding:8px">Frage</div><div class="k" style="padding:8px 0;text-align:center">Ja</div><div class="k" style="padding:8px 0;text-align:center">Nein</div>
""" + "".join(f'<div style="padding:10px 8px;border-top:1px solid var(--line)">{q}</div><div style="border-top:1px solid var(--line);display:flex;align-items:center;justify-content:center"><i style="width:22px;height:22px;border:1.5px solid var(--fg);{"background:var(--fg)" if a=="j" else ""}"></i></div><div style="border-top:1px solid var(--line);display:flex;align-items:center;justify-content:center"><i style="width:22px;height:22px;border:1.5px solid var(--fg);{"background:var(--fg)" if a=="n" else ""}"></i></div>' for q, a in [("Abflug in der EU (Frankfurt)?", "j"), ("Ankunft 3 h oder mehr später? (3 h 40)", "j"), ("Strecke 1.500–3.500 km? (1.880)", "j"), ("Wetter oder Streik als Grund genannt?", "n"), ("Schon Geld von Lufthansa bekommen?", "n")]) + """</div>
<div style="display:flex;align-items:baseline;justify-content:space-between;margin:16px 0 4px"><span class="hd" style="font-size:22px;font-weight:600">Ergebnis</span><span class="mo" style="font-size:36px;font-weight:700">400 €</span></div>
<div style="font-size:13.5px;color:var(--mute)">kommt in Frage · Sicherheit hoch · Quelle Art. 7 VO 261/2004</div>
<div class="btn" style="margin-top:14px">Anschreiben vorbereiten</div><div class="note" style="margin-top:8px">Keine Rechtsberatung.</div>
""", tabbar("Prüfen"))))

S2.append(("Gelesen | daraus folgt", "Zwei Spalten trennen, was aus dem Foto gelesen wurde, und was daraus rechtlich folgt.", "", phone("""
<div class="hd" style="font-size:26px;font-weight:600;margin:6px 0 10px">Ergebnis</div>
<div style="display:grid;grid-template-columns:1fr 1fr;border-top:2px solid var(--line)">
<div class="k" style="padding:8px 8px 8px 0;border-right:1px solid var(--line)">Gelesen</div><div class="k" style="padding:8px 0 8px 10px">Folgt daraus</div>
""" + "".join(f'<div style="padding:9px 8px 9px 0;border-top:1px solid var(--line);border-right:1px solid var(--line);font-size:14px"><b class="mo">{a}</b></div><div style="padding:9px 0 9px 10px;border-top:1px solid var(--line);font-size:14px">{b}</div>' for a, b in [("LH 1172", "Lufthansa ist zuständig"), ("FRA → LIS", "1.880 km, Stufe 400 €"), ("08.11.2026", "Anspruch verjährt erst Ende 2029"), ("+3 h 40 min", "über 3 h: Ausgleich möglich")]) + """</div>
<div style="background:var(--ac);color:var(--acfg);padding:14px;margin-top:16px"><div style="font-size:13px;font-weight:700">Kommt in Frage</div><div class="mo" style="font-size:44px;font-weight:700;line-height:1.05">400 €</div><div style="font-size:13px">wenn kein außergewöhnlicher Umstand vorlag</div></div>
<div class="note" style="margin-top:8px">Sicherheit hoch · Quelle Art. 7 VO 261/2004 · Keine Rechtsberatung</div>
<div class="btn" style="margin-top:12px">Anschreiben vorbereiten</div>
""", tabbar("Prüfen"))))

# ---------- 3 Verfahren ----------
S3 = []
S3.append(("Suchfeld und Logo-Karten (So macht es der Marktführer)", "Nachzeichnung Catch/Settlemate: Suche, Filter-Chips, Fallkarten mit Logo und „bis zu“-Betrag.", "marktfuehrer", phone("""
<div style="font:800 32px var(--font);margin:6px 0 12px">Vergleiche</div>
<div style="display:flex;align-items:center;gap:8px;background:#E4E4E9;border-radius:12px;padding:10px 12px;color:#888"><svg class="i"><use href="#g-search"/></svg>Suchen</div>
<div style="display:flex;gap:8px;margin:12px 0"><span class="chip" style="background:#111;color:#fff">Beliebt</span><span class="chip">Neu</span><span class="chip">Hohe Beträge</span></div>
""" + "".join(f"""<div class="cd" style="margin-bottom:10px"><div style="display:flex;gap:12px;align-items:center"><div class="logo">LOGO</div><div style="flex:1"><div style="font-weight:700">{a}</div><div style="font-size:13px;color:#777">{b}</div></div></div><div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px"><div style="font-weight:800;font-size:18px">Bis zu {c}</div><span class="pill">Antrag</span></div></div>""" for a, b, c in [("Soziales Netzwerk", "Endet 12.01. · 2,1 Mio. Anträge", "600 €"), ("Fernwärme-Anbieter", "Endet 27.01.", "?"), ("Bank Kontogebühren", "Endet 15.03.", "250 €")]), mftabs("Entdecken"), mf=True)))


def reg(title, who, tags, amount, src, extra=""):
    t = "".join(f'<span class="tag" style="{st}">{x}</span>' for x, st in tags)
    return f'''<div style="padding:6px 0 6px 12px;border-top:1px solid var(--line);border-left:4px solid var(--soft);margin-left:-2px">
<b style="font-size:16px;line-height:1.2">{title}</b>
<div style="font-size:12.5px;color:var(--mute)">{who}</div>
<div style="display:flex;gap:5px;flex-wrap:wrap;align-items:center;margin-top:4px">{t}{extra}</div>
<div style="font-size:13.5px;margin-top:3px"><b class="mo">{amount}</b> <span style="font-size:12px;color:var(--mute)">· {src}</span></div></div>'''


TG_OHNE = ("kein Beleg nötig", "color:var(--ok)")
TG_MIT = ("Beleg nötig", "color:var(--fg)")
S3.append(("Register mit Klage-Arten", "Statt Logo-Karten ein amtlich wirkendes Register, gruppiert nach Klage-Art, mit Verband, Gericht, Spanne und Quelle; Anmeldung immer beim Amt. Runde 2: Kennzeichen Beleg/Frist je Verfahren, ein Verfahren „demnächst“ mit Erinnern, ehrliche Dauer 2–5 Jahre, keine Stempel mehr.", "empfehlung", phone(f"""
<div style="display:flex;justify-content:space-between;align-items:flex-end;padding:4px 0 8px"><div class="hd" style="font-size:30px;font-weight:600;line-height:1">Verfahren</div><div class="k">Register BfJ · Stand 10.12.</div></div>
<div style="display:flex;gap:18px;font-weight:700;font-size:14px;border-bottom:1.5px solid var(--line)"><span style="padding:12px 0 8px;border-bottom:4px solid var(--ac);margin-bottom:-1.5px">Alle (14)</span><span style="padding:12px 0 8px;color:var(--mute)">Betrifft mich (1)</span><span style="padding:12px 0 8px;color:var(--mute)">Österreich (3)</span></div>
<div style="font-size:13px;margin:8px 0 4px;padding:7px 10px;background:var(--card);border-left:6px solid var(--ac2);line-height:1.35">Mitmachen heißt: beim <b>Bundesamt für Justiz</b> eintragen – kostenlos, ohne Anwalt.<br><b>Bis Geld fließt, dauert es oft 2–5 Jahre.</b></div>
<div class="hd" style="font-size:16px;font-weight:600;margin-top:6px">Abhilfeklage <span style="font-family:var(--font);font-weight:400;font-size:12.5px;color:var(--mute)">– Geld direkt aus dem Urteil</span></div>
{reg("Datenleck Soziales Netzwerk 2021", "vzbv · OLG Hamburg · Sie hatten 2021 ein Konto", [("betrifft Sie", "color:var(--ac);background:var(--card)"), TG_OHNE, ("Frist offen", "color:var(--mute)")], "möglich 100–600 €", "Quelle: Klageantrag vzbv")}
{reg("Kontogebühren ohne Zustimmung", "vzbv · OLG Frankfurt", [TG_MIT, ("Frist offen", "color:var(--mute)")], "Gebühren zurück", "Kontoauszug als Beleg")}
<div class="hd" style="font-size:16px;font-weight:600;margin-top:6px">Musterfeststellung <span style="font-family:var(--font);font-weight:400;font-size:12.5px;color:var(--mute)">– erst Urteil, dann Geld</span></div>
{reg("Preiserhöhung Fernwärme", "Verbraucherzentrale · OLG Düsseldorf", [TG_MIT, ("Frist 27.01.", "color:var(--bad)")], "Betrag nach Urteil", "Quelle: Register")}
<div class="hd" style="font-size:16px;font-weight:600;margin-top:6px">Demnächst <span style="font-family:var(--font);font-weight:400;font-size:12.5px;color:var(--mute)">– angekündigt, noch nicht im Register</span></div>
{reg("Ticket-Servicegebühren", "vzbv · Klage angekündigt", [("demnächst", "color:var(--warn)"), TG_OHNE], "Höhe offen", "Quelle: Mitteilung vzbv", '<span class="btn2" style="min-height:44px;font-size:14px;padding:0 12px;flex:none;margin:-10px 0 -10px auto"><svg class="i" style="width:18px;height:18px"><use href="#i-clock"/></svg>Erinnern</span>')}
<div class="btn2" style="margin-top:6px;min-height:44px;font-size:14px"><svg class="i"><use href="#i-cam"/></svg>Brief fotografieren: betrifft es mich?</div>
<div class="note" style="margin-top:3px">Keine Rechtsberatung.</div>
""", tabbar("Verfahren"))))

S3.append(("Aktenstapel", "Laufende Verfahren als gestaffelte Aktendeckel mit Frist-Stempel auf dem Reiter; der oberste ist aufgeschlagen.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 14px">Verfahren</div>
<div style="position:relative;height:132px">
""" + "".join(f'<div style="position:absolute;left:{(2-i)*0+i*10}px;right:{(2-i)*10}px;top:{i*42}px;height:56px;background:var(--card);border:1.5px solid var(--line);display:flex;justify-content:space-between;align-items:flex-start"><div style="padding:9px 12px;font-weight:700;font-size:15px">{n}</div><div style="background:{c};color:#fff;font-weight:700;font-size:11px;padding:4px 8px;margin:-1.5px -1.5px 0 0;white-space:nowrap">{t}</div></div>' for i, (n, t, c) in enumerate([("Preiserhöhung Fernwärme", "bis 27.01.", "var(--bad)"), ("Kontogebühren", "offen", "var(--mute)"), ("Datenleck 2021", "betrifft Sie", "var(--ac)")])) + """</div>
<div style="background:var(--card);border:1.5px solid var(--line);border-top:4px solid var(--ac);padding:14px;margin-top:-2px">
<div class="k">Abhilfeklage · vzbv · OLG Hamburg</div>
<div class="hd" style="font-size:24px;font-weight:600;line-height:1.15;margin:4px 0">Datenleck Soziales Netzwerk 2021</div>
<div style="font-size:14px">Wer 2021 ein Konto hatte und dessen Daten im Leck auftauchten.</div>
<div class="mo" style="font-size:26px;font-weight:700;margin-top:8px">100–600 €</div><div class="note">möglich je Person · Quelle Klageantrag vzbv</div>
<div class="btn" style="margin-top:12px">Anmeldung vorbereiten</div><div class="note" style="margin-top:6px">Eintragen beim Bundesamt für Justiz, kostenlos. Keine Rechtsberatung.</div></div>
""", tabbar("Verfahren"))))

S3.append(("Gerichtsseite", "Jedes Verfahren als Meldung mit Schlagzeile und Kurztext wie auf einer Zeitungsseite.", "", phone("""
<div style="border-top:4px double var(--line);border-bottom:1px solid var(--line);padding:6px 0;display:flex;justify-content:space-between"><span class="hd" style="font-size:22px;font-weight:700">Verfahren</span><span class="k" style="align-self:center">Ausgabe 10.12.2026</span></div>
<div class="k" style="margin-top:12px;color:var(--ac)">Abhilfeklage · OLG Hamburg</div>
<div class="hd" style="font-size:28px;line-height:1.1;font-weight:700;margin:4px 0">Datenleck 2021: Verbraucherschützer fordern bis 600 € je Person</div>
<div style="font-size:14px;columns:2;column-gap:14px;column-rule:1px solid var(--line)">Der vzbv klagt für alle, deren Daten 2021 veröffentlicht wurden. Möglich sind 100–600 € (Quelle: Klageantrag). Eintragen kostet nichts und geht ohne Anwalt beim Bundesamt für Justiz.</div>
<div class="btn" style="margin-top:12px">Betrifft mich das?</div>
<div class="hr" style="margin-top:16px"></div>
<div style="display:grid;grid-template-columns:1fr 1fr;gap:12px;margin-top:10px"><div><div class="k">Musterfeststellung</div><b class="hd" style="font-size:17px">Fernwärme: Preiserhöhung vor Gericht</b><div class="note">Anmelden bis 27.01.</div></div><div style="border-left:1px solid var(--line);padding-left:12px"><div class="k">Abhilfeklage</div><b class="hd" style="font-size:17px">Kontogebühren ohne Zustimmung</b><div class="note">Anmelden offen</div></div></div>
<div class="note" style="margin-top:12px">Keine Rechtsberatung · Quelle: Verbandsklageregister</div>
""", tabbar("Verfahren", "t2"))))

S3.append(("Frage zuerst", "Jedes Verfahren beginnt mit einer Ja/Nein-Frage an Sie, statt mit Firma und Betrag.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 4px">Verfahren</div>
<div style="font-size:14px;color:var(--mute);margin-bottom:10px">Drei Fragen – dann wissen Sie, wo Sie mitmachen können.</div>
""" + "".join(f'<div style="border-top:1.5px solid var(--line);padding:12px 0"><div style="font-size:18px;font-weight:700;line-height:1.25">{q}</div><div class="note" style="margin:3px 0 8px">{d}</div><div style="display:flex;gap:8px"><div class="{"btn" if s else "btn2"}" style="flex:1;min-height:44px">Ja</div><div class="btn2" style="flex:1;min-height:44px">Nein</div><div class="btn2" style="flex:1;min-height:44px">Weiß nicht</div></div></div>' for q, d, s in [("Hatten Sie 2021 ein Konto bei einem sozialen Netzwerk?", "Datenleck 2021 · Abhilfeklage · möglich 100–600 €", True), ("Hat Ihr Fernwärme-Anbieter seit 2021 die Preise erhöht?", "Musterfeststellung · anmelden bis 27.01.", False), ("Hat Ihre Bank Gebühren ohne Ihre Zustimmung erhöht?", "Abhilfeklage · Gebühren zurück", False)]) + """
<div class="note" style="border-top:1.5px solid var(--line);padding-top:8px">Keine Rechtsberatung. Eintragen beim Bundesamt für Justiz ist kostenlos.</div>
""", tabbar("Verfahren"))))
