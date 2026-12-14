# Bildschirme 4-7 (Fall-Detail, Akten/Rueckhol-Konto, Bezahlseite, Ich)
from gen_stile import phone, tabbar, mftabs

M = 'style="background:color-mix(in srgb,var(--ac2) 45%,transparent);padding:0 2px"'

# ---------- 4 Fall-Detail ----------
S4 = []
S4.append(("Fallseite mit „Claim“-Knopf nach draußen (So macht es der Marktführer)", "Nachzeichnung: Logo-Kopf, „bis zu“-Betrag, Beschreibung, Berechtigung, ein Knopf führt zum externen Formular.", "marktfuehrer", phone("""
<div style="display:flex;align-items:center;gap:6px;margin:6px 0 14px;font-weight:600;color:#555"><svg class="i" style="transform:rotate(180deg)"><use href="#g-chev"/></svg>Entdecken</div>
<div style="display:flex;gap:14px;align-items:center"><div class="logo" style="width:64px;height:64px">LOGO</div><div><div style="font:800 22px var(--font)">Datenleck-Vergleich</div><div style="color:#777;font-size:14px">Soziales Netzwerk</div></div></div>
<div class="cd" style="margin-top:16px;display:flex;justify-content:space-around;text-align:center"><div><div style="font-size:12px;color:#777">Auszahlung</div><b style="font-size:20px">Bis zu 600 $</b></div><div><div style="font-size:12px;color:#777">Frist</div><b style="font-size:20px">12.01.</b></div><div><div style="font-size:12px;color:#777">Beleg</div><b style="font-size:20px">Nein</b></div></div>
<div style="font:700 18px var(--font);margin:18px 0 6px">Worum geht es?</div>
<div style="color:#555;font-size:14.5px">Nutzerdaten wurden 2021 öffentlich. Wer betroffen ist, kann einen Anspruch stellen.</div>
<div style="font:700 18px var(--font);margin:18px 0 6px">Wer ist berechtigt?</div>
<div style="color:#555;font-size:14.5px">Alle Nutzer, deren Daten betroffen waren.</div>
<div class="pill" style="position:absolute;left:18px;right:18px;bottom:14px;text-align:center;padding:16px;font-size:17px">Anspruch stellen ↗</div>
""", mftabs("Entdecken"), mf=True)))

S4.append(("Anschreiben mit Fristenweg", "Statt Knopf nach draußen: fertiges Anschreiben mit markierten Angaben zum Kopieren, darüber der Weg Geschickt → Frist 1 → Frist 2 → Schlichtung.", "empfehlung", phone(f"""
<div style="display:flex;justify-content:space-between;align-items:center;padding:4px 0 6px"><div style="font-weight:700;color:var(--mute)">‹ Akten</div><div style="display:flex;gap:2px;font-size:11px;font-weight:700;letter-spacing:.06em;text-transform:uppercase"><span style="padding:3px 8px;background:var(--card);border:1px solid var(--line);border-bottom:none">Brief</span><span style="padding:3px 8px;color:var(--mute);border:1px solid var(--soft);border-bottom:none">Belege</span><span style="padding:3px 8px;color:var(--mute);border:1px solid var(--soft);border-bottom:none">Verlauf</span></div></div>
<div class="mo" style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute);border-top:1.5px solid var(--line);border-bottom:1px solid var(--line);padding:3px 0;margin-bottom:6px"><span>Az. F-2611 · Fahrgastrechte</span><span>angelegt 14.11.2026</span></div>
<div style="display:flex;justify-content:space-between;align-items:baseline"><div class="hd" style="font-size:28px;font-weight:600;line-height:1.05">LH 1172 · Flug</div><div class="mo" style="font-size:24px;font-weight:700">400 €</div></div>
<div style="display:grid;grid-template-columns:repeat(4,1fr);margin:12px 0 4px;position:relative">
<div style="position:absolute;left:8px;right:12%;top:7px;border-top:2px solid var(--line)"></div>
""" + "".join(f'<div style="position:relative"><i style="display:block;width:16px;height:16px;{s};margin-bottom:4px"></i><div style="font-size:12px;font-weight:700;line-height:1.15">{a}</div><div class="mo" style="font-size:11.5px;color:var(--mute)">{b}</div></div>' for a, b, s in [("Geschickt", "14.11. ✓", "background:var(--fg)"), ("Frist 1", "bis 14.12.", "background:var(--ac);outline:3px solid var(--ac);outline-offset:2px"), ("Frist 2", "bis 14.01.", "background:var(--bg);border:2px solid var(--fg)"), ("Schlichtung", "söp", "background:var(--bg);border:2px solid var(--fg)")]) + f"""</div>
<div style="display:flex;justify-content:space-between;align-items:baseline;margin-top:12px"><div class="k">Anschreiben 2 · Erinnerung</div><div class="note">markiert = aus Ihrer Akte</div></div>
<div class="mo" style="background:var(--card);border:1.5px solid var(--line);border-left:8px solid var(--soft);padding:10px 12px;font-size:12.6px;line-height:1.45;margin-top:4px">
An: Deutsche Lufthansa AG, Kundenservice<br>
Betreff: Ausgleichszahlung Flug <b {M}>LH 1172</b> am <b {M}>08.11.2026</b>, Buchung <b {M}>K7Q2XM</b><br><br>
Sehr geehrte Damen und Herren,<br>mein Flug von Frankfurt nach Lissabon kam <b {M}>3 Std. 40 Min.</b> verspätet an. Nach Art. 7 Abs. 1 b VO (EG) 261/2004 stehen mir <b {M}>400 €</b> zu. Mein Schreiben vom 14.11. blieb ohne Antwort. Bitte zahlen Sie bis <b {M}>14.01.2027</b> auf <b {M}>DE12 •••• 4890</b>.<br>Mit freundlichen Grüßen, <b {M}>Jana Wolf</b></div>
<div style="display:flex;gap:8px;margin-top:10px"><div class="btn" style="flex:1.2"><svg class="i"><use href="#i-copy"/></svg>Text kopieren</div><div class="btn2" style="flex:1"><svg class="i"><use href="#i-mail"/></svg>In Mail öffnen</div></div>
<div class="btn2" style="margin-top:8px;min-height:44px;font-size:14px;justify-content:space-between"><span>Beleg-Mappe: Bordkarte, Buchung (2)</span><span>PDF ›</span></div>
<div class="note" style="margin-top:8px">Sie schicken selbst; Mitklage reicht nichts ein. Keine Rechtsberatung.</div>
""", tabbar("Akten"))))


def field(lbl, val):
    return f'<div style="display:flex;align-items:center;gap:8px;padding:8px 0;border-top:1px solid var(--line)"><div style="flex:1"><div class="k" style="font-size:10px">{lbl}</div><div class="mo" style="font-weight:700;font-size:15px">{val}</div></div><div class="btn2" style="min-height:44px;width:44px;padding:0"><svg class="i"><use href="#i-copy"/></svg></div></div>'


S4.append(("Formularfelder einzeln kopieren", "Für die Anmeldung beim Bundesamt: jedes Formularfeld als Zeile mit eigenem Kopier-Knopf, in der Reihenfolge des Amtsformulars.", "", phone("""
<div style="font-weight:700;color:var(--mute);padding:4px 0 6px">‹ Verfahren</div>
<div class="hd" style="font-size:24px;font-weight:600;line-height:1.1">Anmeldung Datenleck 2021</div>
<div style="font-size:13.5px;color:var(--mute);margin:4px 0 8px">Formular des Bundesamts für Justiz, Schritt 2 von 4. Öffnen Sie das Formular und kopieren Sie Feld für Feld.</div>
""" + field("Aktenzeichen Verfahren", "VKl 3/24 (Beispiel)") + field("Beklagtes Unternehmen", "Soziales Netzwerk Ltd.") + field("Ihr Konto seit", "03/2012") + field("Betroffene Telefonnummer", "+49 151 •••• 2207") + field("Anspruch", "Schadensersatz Datenleck 2021") + """
<div class="btn" style="margin-top:12px">Amtliches Formular öffnen ↗</div>
<div class="note" style="margin-top:8px">Kostenlos, ohne Anwalt. Mitklage füllt nichts für Sie aus. Keine Rechtsberatung.</div>
""", tabbar("Verfahren"))))

S4.append(("Brief auf ganzer Seite", "Das Anschreiben füllt den Bildschirm wie ein Blatt Papier; alles andere ist darunter.", "", phone(f"""
<div style="background:var(--card);border:1.5px solid var(--line);margin-top:6px;padding:18px 16px;height:560px;font-size:13.5px;line-height:1.5">
<div style="text-align:right" class="mo">Jana Wolf<br>Berlin, 10.12.2026</div><br>
<div>Deutsche Lufthansa AG<br>Kundenservice</div><br>
<b>Ausgleichszahlung Flug LH 1172 vom 08.11.2026</b><br><br>
Sehr geehrte Damen und Herren,<br><br>mein Flug von Frankfurt nach Lissabon (Buchung K7Q2XM) kam 3 Std. 40 Min. verspätet an. Nach Art. 7 Abs. 1 b VO (EG) 261/2004 stehen mir 400 € zu. Mein Schreiben vom 14.11. blieb ohne Antwort.<br><br>Bitte zahlen Sie bis 14.01.2027 auf mein Konto DE12 •••• 4890.<br><br>Mit freundlichen Grüßen<br>Jana Wolf</div>
<div style="display:flex;gap:8px;margin-top:10px"><div class="btn" style="flex:1">Kopieren</div><div class="btn2" style="flex:1">Mail</div><div class="btn2" style="flex:1">PDF</div></div>
<div class="note" style="margin-top:6px">Frist 2 bis 14.01., danach Schlichtung söp. Keine Rechtsberatung.</div>
""", tabbar("Akten", "t2"))))

S4.append(("Ein Schritt pro Seite", "Große Schrittzahl und genau eine Aufgabe pro Seite statt einer langen Fallseite.", "", phone("""
<div style="display:flex;justify-content:space-between;padding:4px 0"><span style="font-weight:700;color:var(--mute)">‹ LH 1172</span><span class="k">Schritt 2 von 4</span></div>
<div style="display:flex;gap:4px;margin:6px 0 18px">""" + "".join(f'<i style="flex:1;height:6px;background:{c}"></i>' for c in ["var(--fg)", "var(--ac)", "var(--soft)", "var(--soft)"]) + """</div>
<div class="hd" style="font-size:96px;line-height:.85;font-weight:700;color:var(--ac)">2</div>
<div class="hd" style="font-size:30px;font-weight:600;line-height:1.1;margin:8px 0">Erinnerung an Lufthansa schicken</div>
<div style="font-size:15px">Frist 1 endet am 14.12. Der Text ist fertig, mit Ihren Angaben. Sie schicken ihn selbst per E-Mail oder Kontaktformular.</div>
<div style="border:1.5px solid var(--line);background:var(--card);padding:10px;margin-top:14px;font-size:13px" class="mo">Betreff: Ausgleichszahlung LH 1172, 08.11.2026 – 400 € nach Art. 7 VO 261/2004 …</div>
<div class="btn" style="margin-top:14px">Text kopieren</div><div class="btn2" style="margin-top:8px">Geschickt – weiter zu Schritt 3</div>
<div class="note" style="margin-top:8px">Keine Rechtsberatung.</div>
""", tabbar("Akten"))))

# ---------- 5 Akten / Rueckhol-Konto ----------
S5 = []
S5.append(("„Meine Anträge“ mit Summenkarte (So macht es der Marktführer)", "Nachzeichnung: Summenkarte mit Ring, darunter Anträge mit Logo und Status-Chip.", "marktfuehrer", phone("""
<div style="font:800 32px var(--font);margin:6px 0 12px">Meine Anträge</div>
<div class="cd" style="display:flex;align-items:center;gap:16px"><svg width="86" height="86" viewBox="0 0 36 36"><circle cx="18" cy="18" r="15" fill="none" stroke="#ddd" stroke-width="5"/><circle cx="18" cy="18" r="15" fill="none" stroke="#333" stroke-width="5" stroke-dasharray="48 100" transform="rotate(-90 18 18)"/></svg><div><div style="font-size:13px;color:#777">Erwartete Auszahlung</div><div style="font:800 28px var(--font)">822 €</div><div style="font-size:13px;color:#777">3 Anträge</div></div></div>
""" + "".join(f"""<div class="cd" style="margin-top:10px;display:flex;gap:12px;align-items:center"><div class="logo">LOGO</div><div style="flex:1"><b>{a}</b><div style="font-size:13px;color:#777">{b}</div></div><span class="chip">{c}</span></div>""" for a, b, c in [("Airline Verspätung", "Eingereicht 14.11.", "Wartet"), ("Bahn Verspätung", "Eingereicht 03.12.", "Bezahlt"), ("Airline Annullierung", "Eingereicht 20.05.", "Bezahlt"), ("Datenleck", "Gemerkt", "Offen")]), mftabs("Meine Anträge"), mf=True)))

S5.append(("Kontoblatt mit Rückhol-Lineal", "Statt Ring und Logo-Liste: ein Euro-Lineal (zurückgeholt · offen · abgelehnt) und Akten als Kontozeilen mit Datum und Betrag.", "empfehlung", phone("""
<div style="display:flex;justify-content:space-between;align-items:flex-end;padding:4px 0 9px;border-bottom:1.5px solid var(--line)"><div class="hd" style="font-size:30px;font-weight:600;line-height:1">Akten</div><div class="k">Rückhol-Konto 2026</div></div>
<div class="mo" style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute);border-bottom:1px solid var(--line);padding:3px 0"><span>Konto-Nr. RK-2026 · 4 Akten</span><span>Stand 10.12.</span></div>
<div style="display:flex;align-items:baseline;gap:10px;margin-top:10px"><div class="mo" style="font-size:44px;font-weight:700;line-height:1">422,48 €</div><div style="font-weight:700">zurückgeholt</div></div>
<div style="position:relative;margin:14px 0 0;height:34px;display:flex;border:1.5px solid var(--line)">
<div style="width:51.4%;background:var(--fg)"></div><div class="hatch" style="width:48.6%;border-left:2px solid var(--line)"></div></div>
<div style="position:relative;height:20px">""" + "".join(f'<span style="position:absolute;left:{p}%;top:0;height:6px;border-left:1.5px solid var(--fg)"></span><span class="mo" style="position:absolute;left:{p}%;top:6px;font-size:10.5px;white-space:nowrap;transform:translateX({-0 if p==0 else -100 if p>95 else -50}%)">{t}</span>' for p, t in [(0, "0"), (24.3, "200"), (48.6, "400"), (72.9, "600"), (99.8, "822 €")]) + """</div>
<div style="display:grid;grid-template-columns:repeat(3,1fr);margin-top:8px;border-top:1px solid var(--line)">
<div style="padding:7px 0"><div style="display:flex;align-items:center;gap:5px" class="k"><i style="width:12px;height:12px;background:var(--fg)"></i>zurück</div><b class="mo" style="font-size:16px">422,48 €</b></div>
<div style="padding:7px 0 7px 8px;border-left:1px solid var(--line)"><div style="display:flex;align-items:center;gap:5px" class="k"><i class="hatch" style="width:12px;height:12px;border:1px solid var(--ac)"></i>offen</div><b class="mo" style="font-size:16px">400,00 €</b></div>
<div style="padding:7px 0 7px 8px;border-left:1px solid var(--line)"><div style="display:flex;align-items:center;gap:5px" class="k"><i style="width:12px;height:12px;border:1.5px solid var(--fg)"></i>abgelehnt</div><b class="mo" style="font-size:16px">0,00 €</b></div></div>
<div style="font-size:13.5px;padding:8px 10px;background:var(--card);border-left:6px solid var(--ac2);margin-top:6px">Bei einem Inkasso-Portal hätten Sie ca. <b>126 €</b> abgegeben. Hier: <b>0 €</b>.</div>
<div class="k" style="margin:14px 0 2px">Akten</div>
""" + "".join(f'<div style="display:grid;grid-template-columns:48px 1fr auto;gap:8px;padding:8px 0;border-top:1px solid var(--line);align-items:baseline"><span class="mo" style="font-size:13px;color:var(--mute)">{d}</span><span><b>{a}</b><br><span style="font-size:12.5px;color:var(--mute)">{b}</span></span><span class="mo" style="font-weight:700;text-align:right;{c}">{v}</span></div>' for d, a, b, v, c in [("14.11.", "LH 1172 Frankfurt → Lissabon", "Az. F-2611 · offen · Frist 1 bis 14.12.", "400,00", "color:var(--ac)"), ("09.12.", "ICE 597 Köln → München", "Az. F-2607 · ausgezahlt · 25 % von 89,90 €", "+22,48", ""), ("03.07.", "EW 582 Hamburg → Palma", "Az. F-2603 · ausgezahlt · annulliert", "+400,00", ""), ("–", "Datenleck 2021", "Az. V-2601 · vorgemerkt · 100–600 €", "–", "color:var(--mute)")]) + """
<div class="btn2" style="margin-top:8px;min-height:44px">Beleg-Mappe als PDF</div>
""", tabbar("Akten"))))

S5.append(("Treppe übers Jahr", "Zurückgeholtes Geld als Treppe Monat für Monat; jede Stufe ist eine ausgezahlte Akte.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0">Akten</div>
<div class="mo" style="font-size:38px;font-weight:700">422,48 €</div><div class="note">zurückgeholt 2026 · offen 400 € · abgelehnt 0 €</div>
<svg viewBox="0 0 354 170" style="width:354px;height:170px;margin-top:10px"><g stroke="var(--line)" stroke-width="1" opacity=".4"><line x1="0" y1="20" x2="354" y2="20"/><line x1="0" y1="80" x2="354" y2="80"/><line x1="0" y1="140" x2="354" y2="140"/></g>
<path d="M0 140 H175 V61 H325 V59 H354" fill="none" stroke="var(--fg)" stroke-width="3"/><path d="M325 59 H354 V20" fill="none" stroke="var(--ac)" stroke-width="3" stroke-dasharray="5 4"/>
<text x="180" y="54" font-size="11" fill="var(--fg)" font-family="var(--font)">Jul · EW 582 +400</text><text x="214" y="96" font-size="11" fill="var(--fg)" font-family="var(--font)">Dez · ICE +22,48</text><text x="250" y="14" font-size="11" fill="var(--ac)" font-family="var(--font)">offen LH 1172 +400</text>
<g font-size="10" fill="var(--mute)" font-family="var(--font)"><text x="0" y="160">Jan</text><text x="170" y="160">Jul</text><text x="325" y="160">Dez</text></g></svg>
<div class="note">Inkasso-Portal hätte ca. 126 € behalten.</div>
""" + "".join(f'<div style="display:flex;justify-content:space-between;padding:10px 0;border-top:1px solid var(--line)"><span><b>{a}</b><br><span class="note">{b}</span></span><b class="mo">{v}</b></div>' for a, b, v in [("LH 1172", "offen · Frist 14.12.", "400,00"), ("ICE 597", "ausgezahlt 09.12.", "22,48"), ("EW 582", "ausgezahlt 03.07.", "400,00")]), tabbar("Akten"))))

S5.append(("Säule je Akte", "Jede Akte ist eine Säule in Euro-Höhe; voll = ausgezahlt, schraffiert = offen.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 10px">Akten</div>
<div style="display:flex;align-items:flex-end;gap:16px;height:220px;border-bottom:2px solid var(--line);padding:0 6px">
""" + "".join(f'<div style="flex:1;text-align:center"><div class="mo" style="font-size:12px;font-weight:700">{v}</div><div class="{h}" style="height:{p}px;{s}"></div></div>' for v, p, h, s in [("400", 180, "hatch", "border:1.5px solid var(--ac)"), ("400", 180, "", "background:var(--fg)"), ("22,48", 10, "", "background:var(--fg)"), ("?", 2, "", "border-top:2px dashed var(--mute)")]) + """</div>
<div style="display:flex;gap:16px;padding:6px 6px 0;font-size:12px;text-align:center"><div style="flex:1">LH 1172<br>offen</div><div style="flex:1">EW 582<br>bezahlt</div><div style="flex:1">ICE 597<br>bezahlt</div><div style="flex:1">Daten&shy;leck</div></div>
<div style="display:flex;justify-content:space-between;margin-top:18px;border-top:1.5px solid var(--line);padding-top:10px"><span>Zurückgeholt</span><b class="mo" style="font-size:22px">422,48 €</b></div>
<div style="display:flex;justify-content:space-between;padding-top:6px"><span>Offen</span><b class="mo">400,00 €</b></div>
<div style="display:flex;justify-content:space-between;padding-top:6px"><span>Abgelehnt</span><b class="mo">0,00 €</b></div>
<div class="note" style="margin-top:10px">Ohne Provision. Ein Inkasso-Portal hätte ca. 126 € behalten.</div>
""", tabbar("Akten"))))

S5.append(("Kassenbuch", "Reine Tabelle mit Soll/Haben-Spalten und doppelt unterstrichener Summe, ganz ohne Grafik.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 10px">Rückhol-Konto</div>
<table style="width:100%;border-collapse:collapse;font-size:13.5px"><tr class="k"><td style="padding:6px 0;border-bottom:2px solid var(--line)">Datum</td><td style="border-bottom:2px solid var(--line)">Vorgang</td><td style="text-align:right;border-bottom:2px solid var(--line)">offen</td><td style="text-align:right;border-bottom:2px solid var(--line)">erhalten</td></tr>
""" + "".join(f'<tr><td class="mo" style="padding:10px 0;border-bottom:1px solid var(--line)">{d}</td><td style="border-bottom:1px solid var(--line)">{a}</td><td class="mo" style="text-align:right;border-bottom:1px solid var(--line)">{o}</td><td class="mo" style="text-align:right;border-bottom:1px solid var(--line)">{e}</td></tr>' for d, a, o, e in [("03.07.", "EW 582 annulliert", "", "400,00"), ("14.11.", "LH 1172 Verspätung", "400,00", ""), ("09.12.", "ICE 597 74 min", "", "22,48"), ("–", "Datenleck 2021", "–", "")]) + """
<tr style="font-weight:700"><td colspan="2" style="padding:10px 0">Summe</td><td class="mo" style="text-align:right;border-bottom:4px double var(--line)">400,00</td><td class="mo" style="text-align:right;border-bottom:4px double var(--line)">422,48</td></tr></table>
<div style="margin-top:14px">Abgelehnt: <b class="mo">0,00 €</b></div><div class="note" style="margin-top:6px">Provision: 0 €. Bei einem Inkasso-Portal ca. 126 €.</div>
<div class="btn2" style="margin-top:14px">Beleg-Mappe als PDF</div>
""", tabbar("Akten", "t2"))))

# ---------- 6 Bezahlseite ----------
S6 = []
S6.append(("Abo-Wand nach der Anmeldung (So macht es der Marktführer)", "Nachzeichnung Settlemate: Vorteile mit Haken, Jahresabo vorausgewählt, Provision klein gedruckt.", "marktfuehrer", phone("""
<div style="text-align:right;font-size:22px;color:#999;margin:4px 0">✕</div>
<div style="font:800 30px var(--font);line-height:1.1;margin-bottom:14px">Hol dir dein Geld zurück</div>
""" + "".join(f'<div style="display:flex;gap:10px;align-items:center;margin:9px 0"><svg class="i" style="color:#444"><use href="#g-check"/></svg>{t}</div>' for t in ["Alle Vergleiche freischalten", "Formulare automatisch ausgefüllt", "Bis zu 1.000 $ im Jahr"]) + """
<div class="cd" style="margin-top:18px;border:2px solid #222;position:relative"><span style="position:absolute;top:-11px;right:14px;background:#222;color:#fff;font-size:11px;font-weight:700;padding:2px 8px;border-radius:8px">BELIEBT</span><b>Jährlich</b><div style="font-size:22px;font-weight:800">34,99 $</div><div style="font-size:12px;color:#777">nur 0,67 $ pro Woche</div></div>
<div class="cd" style="margin-top:10px"><b>Monatlich</b><div style="font-size:22px;font-weight:800">13,99 $</div></div>
<div class="pill" style="margin-top:22px;text-align:center;padding:17px;font-size:17px">Weiter</div>
<div style="text-align:center;font-size:10px;color:#aaa;margin-top:10px">Verlängert sich automatisch. 10 % Servicegebühr auf Auszahlungen über 50 $.<br>Wiederherstellen · AGB · Datenschutz</div>
""", "", mf=True)))

S6.append(("Gebührenzettel mit Durchschlag", "Statt Vorteils-Haken und vorausgewähltem Jahresabo: ein amtlicher Gebührenzettel mit Posten und Beträgen, Plus zum Ankreuzen, Provision 0,00 € doppelt unterstrichen, darunter der Durchschlag für Sie; „Ohne Plus weiter“ gleichwertig.", "empfehlung", phone("""
<div style="display:flex;justify-content:space-between;align-items:center;min-height:44px"><div class="k">Mitklage Plus</div><div style="font-weight:700;color:var(--mute);min-width:44px;text-align:right">Schließen</div></div>
<div class="hd" style="font-size:26px;font-weight:600;line-height:1.1;margin:0 0 10px">Was gratis bleibt, was Plus kostet</div>
<div style="position:relative;margin-right:6px">
<div style="position:absolute;left:6px;right:-6px;top:6px;bottom:-6px;background:var(--soft);border:1px solid var(--line)"></div>
<div style="position:relative;background:var(--card);border:1.5px solid var(--line);border-top:6px solid var(--ac2);padding:8px 12px 0">
<div class="mo" style="display:flex;justify-content:space-between;font-size:12px;color:var(--mute);padding-bottom:4px;border-bottom:1.5px solid var(--line)"><span>GEBÜHRENZETTEL</span><span>Nr. 0001 · 10.12.2026</span></div>
<div class="k" style="margin-top:6px">Immer gratis</div>
<div style="font-size:14px">
<div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;padding:5px 0;border-bottom:1px solid var(--soft)"><span>Prüfen: Bordkarte, Ticket, Brief</span><span class="mo" style="font-weight:700">0,00 €</span></div>
<div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;padding:5px 0;border-bottom:1px solid var(--soft)"><span>Verfahren-Katalog</span><span class="mo" style="font-weight:700">0,00 €</span></div>
<div style="display:flex;justify-content:space-between;align-items:baseline;gap:8px;padding:5px 0;border-bottom:1px solid var(--soft)"><span>1 Fall begleiten, mit Anschreiben</span><span class="mo" style="font-weight:700">0,00 €</span></div></div>
<div class="k" style="margin-top:8px">Plus, freiwillig · alle Fälle, Fristen-Wache, PDF</div>
<div style="display:flex;align-items:center;gap:10px;min-height:44px;border-bottom:1px solid var(--soft)"><i style="width:22px;height:22px;border:2px solid var(--ac);flex:none;display:flex;align-items:center;justify-content:center;color:var(--ac)"><svg style="width:16px;height:16px"><use href="#i-check"/></svg></i><span style="flex:1"><b>Jahr</b> <span class="note">= 1,67 € im Monat</span></span><span class="mo" style="font-weight:700;font-size:17px">19,99 €</span></div>
<div style="display:flex;align-items:center;gap:10px;min-height:44px;border-bottom:1px solid var(--soft)"><i style="width:22px;height:22px;border:2px solid var(--fg);flex:none"></i><span style="flex:1"><b>Monat</b> <span class="note">monatlich kündbar</span></span><span class="mo" style="font-weight:700;font-size:17px">2,99 €</span></div>
<div style="display:flex;justify-content:space-between;align-items:baseline;padding:8px 0 6px"><b>Provision auf Ihr Geld</b><span class="mo" style="font-weight:700;font-size:17px;border-bottom:4px double var(--fg)">0,00 €</span></div>
<div style="border-top:2px dashed var(--line);margin:0 -12px;padding:6px 12px 8px;color:var(--ac);font-size:12.5px;line-height:1.45" class="mo">DURCHSCHLAG FÜR SIE<br>7 Tage gratis · Erinnerung 2 Tage vor Ende<br>Kein Wochenabo · keine Provision<br>Kündigen in den iPhone-Einstellungen</div>
</div></div>
<div class="btn" style="margin-top:16px">7 Tage gratis, dann 19,99 € im Jahr</div>
<div class="btn2" style="margin-top:8px;min-height:50px">Ohne Plus weiter</div>
<div class="note" style="text-align:center;margin-top:6px">Käufe wiederherstellen · Bedingungen · Datenschutz</div>
""", "")))

S6.append(("Quittung", "Der Preis steht wie auf einer Quittung, mit Posten und Summe, statt als Angebotsfläche.", "", phone("""
<div class="hd" style="font-size:28px;font-weight:600;margin:6px 0 10px">Plus</div>
<div class="mo" style="background:var(--card);border:1.5px solid var(--line);padding:14px;font-size:14px;line-height:1.7">
<div style="display:flex;justify-content:space-between"><span>Prüfen (Foto)</span><span>gratis</span></div>
<div style="display:flex;justify-content:space-between"><span>1 Fall begleiten</span><span>gratis</span></div>
<div style="display:flex;justify-content:space-between"><span>Alle Fälle + Fristen</span><span>Plus</span></div>
<div style="display:flex;justify-content:space-between"><span>Beleg-Mappe PDF</span><span>Plus</span></div>
<div style="border-top:1.5px dashed var(--line);margin:8px 0"></div>
<div style="display:flex;justify-content:space-between;font-weight:700"><span>Plus im Jahr</span><span>19,99 €</span></div>
<div style="display:flex;justify-content:space-between"><span>oder im Monat</span><span>2,99 €</span></div>
<div style="display:flex;justify-content:space-between"><span>Provision</span><span>0,00 €</span></div>
<div style="display:flex;justify-content:space-between"><span>Wochenabo</span><span>gibt es nicht</span></div></div>
<div style="margin-top:12px;font-size:14px">Erste 7 Tage gratis. Wir erinnern 2 Tage vor Ende.</div>
<div class="btn" style="margin-top:14px">Jahr testen</div><div class="btn2" style="margin-top:8px">Monat testen</div><div class="btn2" style="margin-top:8px;border:0">Gratis weiter</div>
""", "")))

S6.append(("Rechnung gegen Inkasso", "Die Bezahlseite rechnet mit Ihren eigenen Zahlen vor, was ein Portal genommen hätte.", "", phone("""
<div class="hd" style="font-size:28px;font-weight:600;margin:6px 0 4px">Lohnt sich Plus?</div>
<div style="font-size:14px;color:var(--mute)">Mit Ihren Zahlen aus 2026:</div>
<div style="display:grid;grid-template-columns:1fr 1fr;margin-top:14px;border:1.5px solid var(--line)">
<div style="padding:12px;border-right:1px solid var(--line)"><div class="k">Inkasso-Portal</div><div class="mo" style="font-size:30px;font-weight:700;color:var(--bad)">−126 €</div><div class="note">ca. 30 % von 422,48 €</div></div>
<div style="padding:12px;background:var(--card)"><div class="k">Mitklage Plus</div><div class="mo" style="font-size:30px;font-weight:700">−19,99 €</div><div class="note">ein Jahr, ohne Provision</div></div></div>
<div style="margin:14px 0;font-size:14px">Gratis bleibt: Prüfen und 1 Fall. Plus: alle Fälle, Fristen-Wache, Beleg-Mappe. Oder 2,99 € im Monat. Kein Wochenabo.</div>
<div class="btn">7 Tage gratis testen</div><div class="btn2" style="margin-top:8px">Ohne Plus weiter</div>
<div class="note" style="margin-top:8px">Kündigen in den iPhone-Einstellungen. Erinnerung 2 Tage vor Ende.</div>
""", "")))

S6.append(("Preisstempel", "Ein einziger großer Preis-Stempel, darunter die Wahl Jahr/Monat als Umschalter.", "", phone("""
<div style="margin-top:20px" class="k">Mitklage Plus</div>
<div class="stamp" style="transform:rotate(-5deg);margin:20px 0 10px 12px;padding:10px 18px;text-align:center"><div style="font-size:14px">pro Jahr</div><div style="font-size:50px;line-height:1.05;font-weight:700">19,99 €</div><div style="font-size:13px">7 Tage gratis</div></div>
<div style="display:flex;border:1.5px solid var(--line);margin-top:18px"><div style="flex:1;text-align:center;padding:12px;background:var(--fg);color:var(--bg);font-weight:700">Jahr 19,99 €</div><div style="flex:1;text-align:center;padding:12px;font-weight:700">Monat 2,99 €</div></div>
<div style="font-size:14px;margin:14px 0">Alle Fälle begleiten, Fristen-Wache, Beleg-Mappe. Gratis bleiben Prüfen und 1 Fall. Keine Provision, kein Wochenabo.</div>
<div class="btn">Gratis testen</div><div class="btn2" style="margin-top:8px">Ohne Plus weiter</div>
""", "")))

# ---------- 7 Ich ----------
S7 = []
S7.append(("Profil mit Konto und Bankverbindung (So macht es der Marktführer)", "Nachzeichnung: Profilbild, Name, E-Mail, Listenzeilen mit Pfeil, Bankkonto verbinden, Abmelden.", "marktfuehrer", phone("""
<div style="text-align:center;margin-top:16px"><div style="width:84px;height:84px;border-radius:50%;background:#CFCFD4;margin:0 auto"></div><div style="font:800 22px var(--font);margin-top:10px">Max M.</div><div style="color:#777;font-size:14px">max@beispiel.de</div></div>
<div class="cd" style="margin-top:20px;padding:0 14px">""" + "".join(f'<div style="display:flex;justify-content:space-between;align-items:center;padding:15px 0;{"border-top:1px solid #eee" if i else ""}"><span>{t}</span><svg class="i" style="color:#bbb;width:18px"><use href="#g-chev"/></svg></div>' for i, t in enumerate(["Konto", "Mitteilungen", "Bankkonto verbinden", "Abo verwalten", "Hilfe", "Freunde einladen"])) + """</div>
<div style="text-align:center;color:#555;margin-top:18px;font-weight:600">Abmelden</div>
""", mftabs("Profil"), mf=True)))

S7.append(("Aktenvermerk „auf diesem iPhone“", "Kein Konto, kein Bild, keine Bank: Sprache und Land zuerst, dann ein Vermerk, was auf dem Gerät liegt und was es verlässt. Runde 2: Vertrauensanker „Wer macht die App“ mit Impressum; „Stand der Daten“ statt Prüf-Stempel.", "empfehlung", phone("""
<div style="display:flex;justify-content:space-between;align-items:flex-end;padding:4px 0 9px;border-bottom:1.5px solid var(--line)"><div class="hd" style="font-size:30px;font-weight:600;line-height:1">Ich</div><div class="k">kein Konto nötig</div></div>
""" + "".join(f'<div style="display:flex;justify-content:space-between;align-items:center;min-height:46px;border-bottom:1px solid var(--line)"><span class="k" style="width:96px">{a}</span><span style="flex:1;font-weight:700;font-size:15.5px">{b}</span><span style="color:var(--mute)">›</span></div>' for a, b in [("Sprache", "Deutsch"), ("Land", "Deutschland · Katalog DE"), ("Reisen", "Fahrgastrechte EU"), ("Erinnern", "7, 3 und 1 Tag vor Frist")]) + """
<div style="margin-top:12px;background:var(--card);border:1.5px solid var(--line);border-left:8px solid var(--soft);padding:9px 12px">
<div style="display:flex;justify-content:space-between;align-items:center"><div class="hd" style="font-size:17px;font-weight:600">Vermerk: auf diesem iPhone</div><svg class="i"><use href="#i-phone"/></svg></div>
<div class="mo" style="font-size:13px;line-height:1.6;margin-top:4px;display:grid;grid-template-columns:1fr 1fr;column-gap:16px">
<div style="display:flex;justify-content:space-between"><span>Akten</span><span>4</span></div>
<div style="display:flex;justify-content:space-between"><span>Anschreiben</span><span>3</span></div>
<div style="display:flex;justify-content:space-between"><span>Belege</span><span>7</span></div>
<div style="display:flex;justify-content:space-between"><span>Fristen</span><span>3</span></div></div>
<div style="font-size:12.5px;margin-top:6px;padding-top:6px;border-top:1px solid var(--line)"><b>Verlässt das Handy:</b> nur das Foto zur Auswertung, dabei nicht gespeichert. Kein Konto, kein Tracking.</div>
<div class="mo" style="font-size:11.5px;color:var(--mute);margin-top:4px">Stand der Daten: 10.12.2026</div></div>
<div style="display:flex;gap:8px;margin-top:10px"><div class="btn2" style="flex:1.3;min-height:44px">Alles als PDF sichern</div><div class="btn2" style="flex:1;min-height:44px;color:var(--bad);border-color:var(--bad)">Alles löschen …</div></div>
<div class="k" style="margin:14px 0 0;padding-bottom:4px;border-bottom:1.5px solid var(--line)">Wer macht die App</div>
<div style="font-size:13.5px;padding:6px 0;line-height:1.4"><b>App-Studio Niels</b> <span class="note">(Arbeitsname, Platzhalter)</span><br>Keine Kanzlei, kein Inkasso, keine Provision. Wir verdienen nur am freiwilligen Plus-Abo.</div>
<div style="display:flex;justify-content:space-between;align-items:center;min-height:44px;border-top:1px solid var(--line);border-bottom:1px solid var(--line);font-size:14px"><span><b>Impressum</b> <span style="color:var(--mute)">· Anschrift, Kontakt, Datenschutz</span></span><span style="color:var(--mute)">›</span></div>
<div class="note" style="margin-top:6px">Abo: Gratis · Plus ansehen › · Mitklage ist keine Rechtsberatung.</div>
""", tabbar("Ich"))))

S7.append(("Datenblatt-Tabelle", "Was wo liegt als Tabelle mit drei Spalten (Was · Wo · Wie lange), Einstellungen darunter.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 10px">Ich</div>
<table style="width:100%;border-collapse:collapse;font-size:13.5px"><tr class="k"><td style="border-bottom:2px solid var(--line);padding:6px 0">Was</td><td style="border-bottom:2px solid var(--line)">Wo</td><td style="border-bottom:2px solid var(--line)">Wie lange</td></tr>
""" + "".join(f'<tr><td style="padding:9px 0;border-bottom:1px solid var(--line)"><b>{a}</b></td><td style="border-bottom:1px solid var(--line)">{b}</td><td style="border-bottom:1px solid var(--line)">{c}</td></tr>' for a, b, c in [("Foto zum Prüfen", "kurz beim Dienst", "nicht gespeichert"), ("Belege", "iPhone", "bis Sie löschen"), ("Akten, Fristen", "iPhone", "bis Sie löschen"), ("Verfahren-Liste", "lädt öffentlich", "ohne Ihre Daten")]) + """</table>
""" + "".join(f'<div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:1px solid var(--line)"><span>{a}</span><b>{b} ›</b></div>' for a, b in [("Sprache", "Deutsch"), ("Land", "Deutschland"), ("Abo", "Gratis")]) + """
<div class="btn2" style="margin-top:14px">Daten exportieren</div><div class="note" style="margin-top:8px">Keine Rechtsberatung.</div>
""", tabbar("Ich"))))

S7.append(("Schalterleiste", "Einstellungen als große Schalter, jede mit einem Satz, was sie bewirkt.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 10px">Einstellungen</div>
""" + "".join(f'<div style="display:flex;gap:12px;align-items:center;padding:12px 0;border-bottom:1px solid var(--line)"><div style="flex:1"><b>{a}</b><div class="note">{b}</div></div><div style="width:52px;height:30px;border:1.5px solid var(--line);background:{"var(--ac)" if on else "var(--card)"};position:relative"><i style="position:absolute;top:3px;{"right" if on else "left"}:3px;width:22px;height:22px;background:{"var(--acfg)" if on else "var(--fg)"}"></i></div></div>' for a, b, on in [("Fristen-Erinnerung", "7, 3 und 1 Tag vorher", True), ("Neue Verfahren melden", "einmal pro Woche, nur DE", True), ("Fahrgastrechte", "Bahn, Flug und Fernbus prüfen", True), ("Belege in iCloud sichern", "kommt später", False)]) + """
<div style="display:flex;justify-content:space-between;min-height:48px;align-items:center;border-bottom:1px solid var(--line)"><span>Sprache</span><b>Deutsch ›</b></div>
<div style="display:flex;justify-content:space-between;min-height:48px;align-items:center;border-bottom:1px solid var(--line)"><span>Land</span><b>Deutschland ›</b></div>
<div class="note" style="margin-top:10px">Alles bleibt auf diesem iPhone. Nur das Foto wird zur Auswertung geschickt und nicht gespeichert.</div>
""", tabbar("Ich"))))

S7.append(("Land zuerst", "Ganz oben die Länderwahl als Liste mit Katalog-Größe, weil sie bestimmt, welche Verfahren Sie sehen.", "", phone("""
<div class="hd" style="font-size:30px;font-weight:600;margin:4px 0 4px">Ihr Land</div>
<div class="note" style="margin-bottom:8px">bestimmt den Verfahren-Katalog</div>
""" + "".join(f'<div style="display:flex;justify-content:space-between;align-items:center;min-height:48px;border-bottom:1px solid var(--line);{s}"><span style="font-weight:700">{a}</span><span class="mo">{b}</span></div>' for a, b, s in [("Deutschland", "14 Verfahren ✓", "background:var(--card);margin:0 -18px;padding:0 18px;border-left:6px solid var(--ac)"), ("Österreich", "3 Verfahren", ""), ("Niederlande", "bald", "color:var(--mute)"), ("Frankreich", "bald", "color:var(--mute)")]) + """
<div style="display:flex;justify-content:space-between;min-height:48px;align-items:center;border-bottom:1px solid var(--line);margin-top:14px"><span>Sprache</span><b>Deutsch ›</b></div>
<div style="padding:12px 0;font-size:14px"><b>Auf diesem iPhone:</b> 4 Akten, 7 Belege (4,2 MB), 3 Fristen. Nur das Foto verlässt das Handy, ohne Speicherung.</div>
<div class="btn2">Alles löschen</div>
""", tabbar("Ich"))))
