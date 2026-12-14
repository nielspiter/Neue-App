# Bildschirme 5–7 (Akten, Bezahlseite, Ich)
from gen_v2_basis import phone, tabbar, mftabs, ic, fristfaden, rueckbogen, legende
from gen_v2_a import kopf

# ---------------- 5 Akten ----------------
S5 = []
S5.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Summenkarte mit Ring „erwartete Auszahlung“, darunter Anträge mit Logo und Status-Chip.", "–", phone(f'''
<div style="font-size:27px;font-weight:750;margin:8px 0 14px">Meine Anträge</div>
<div class="card" style="display:flex;gap:18px;align-items:center;padding:18px">
<svg width="92" height="92" viewBox="0 0 92 92"><circle cx="46" cy="46" r="38" fill="none" stroke="#E9ECF0" stroke-width="10"/><circle cx="46" cy="46" r="38" fill="none" stroke="#12B76A" stroke-width="10" stroke-dasharray="122 239" transform="rotate(-90 46 46)" stroke-linecap="round"/></svg>
<div><div class="sub">Erwartete Auszahlung</div><div style="font-size:32px;font-weight:800">1.222 €</div><div class="sm">4 Anträge</div></div></div>
<div class="h3" style="margin:20px 0 6px">Alle Anträge</div>
{"".join(f'<div class="row"><div class="logo">LOGO</div><div class="grow"><b style="font-size:15px">{a}</b><div class="sm">{b}</div></div><span class="badge{c2}">{c}</span></div>' for a, b, c, c2 in [("Airline-Verspätung","Eingereicht 14.11.","Wartet"," o"),("Bahn-Verspätung","Eingereicht 03.12.","Bezahlt",""),("Airline-Annullierung","Eingereicht 20.05.","Bezahlt",""),("Datenleck","Gemerkt","Offen"," o")])}
''', mftabs("Anträge"), mf=True), False))

def akte(d, t, s, v, cls=""):
    return f'<div class="row"><div class="grow"><div style="font-weight:600;font-size:15px">{t}</div><div class="sm">{s}</div></div><div style="text-align:right"><div class="amt" style="{cls}">{v}</div><div class="sm">{d}</div></div></div>'
S5.append(("Rückhol-Bogen", "Eigenes Diagramm statt Ring: der Anspruch geht als Linie hinaus und kommt im Bogen zu Ihnen zurück – voll = zurückgeholt, gepunktet = offen, rot = abgelehnt; darunter Akten als ruhige Kontozeilen.", "1, 2, 3, 5, 6", phone(f'''
{kopf("Akten", '<span class="chip g">2026</span>')}
<div class="card" style="padding:18px 16px 14px">
 <div class="sm">Zurückgeholt</div>
 <div style="display:flex;align-items:baseline;gap:6px;margin:4px 0 10px"><span class="num" style="font-size:50px">422,48</span><span style="font-size:22px">€</span></div>
 {rueckbogen(422.48, 400.0, 0.0, 322, 96)}
 {legende([("zurück","422,48 €","background:var(--ac)"),("offen","400,00 €","background:var(--tint);box-shadow:inset 0 0 0 1.5px var(--ac)"),("abgelehnt","0,00 €","background:#F3A5A8")])}
 <div class="hr"></div>
 <div class="sm">Bei einem Inkasso-Portal hätten Sie ca. 126 € abgegeben. Hier: <b style="color:var(--fg)">0 €</b>.</div>
</div>
<div style="margin-top:12px">
{akte("Frist 14.12.", "LH 1172 Frankfurt → Lissabon", "Az. F-2611 · offen", "400,00 €", "color:var(--acInk)")}
{akte("09.12.", "ICE 597 Köln → München", "Az. F-2607 · ausgezahlt", "+22,48 €", "color:var(--okInk)")}
{akte("03.07.", "EW 582 Hamburg → Palma", "Az. F-2603 · ausgezahlt", "+400,00 €", "color:var(--okInk)")}
{akte("vorgemerkt", "Datenleck 2021", "Az. V-2601 · 100–600 €", "–", "color:var(--mute)")}
</div>
''', tabbar("Akten")), True))

def treppe():
    # Monate Jan..Dez, x 0..300; Stufen: Jul +400, Dez +22.48 ; offen gestrichelt bis 822,48
    W, H = 316, 150; sx = lambda m: 10 + (m - 1) * 27; sy = lambda v: H - 20 - v / 822.48 * 110
    p = f'M{sx(1)} {sy(0)} H{sx(7)} V{sy(400)} H{sx(12)} V{sy(422.48)} H{sx(12)+10}'
    s = f'<svg width="{W}" height="{H}" viewBox="0 0 {W} {H}" style="display:block"><line x1="10" y1="{sy(0)}" x2="{W-6}" y2="{sy(0)}" stroke="var(--line2)"/>'
    s += f'<line x1="10" y1="{sy(822.48)}" x2="{W-6}" y2="{sy(822.48)}" stroke="var(--line2)" stroke-dasharray="3 4"/>'
    s += f'<path d="{p}" fill="none" stroke="var(--ac)" stroke-width="2.5" stroke-linejoin="round"/>'
    s += f'<line x1="{sx(12)+10}" y1="{sy(422.48)}" x2="{sx(12)+10}" y2="{sy(822.48)}" stroke="var(--ac)" stroke-width="2.5" stroke-dasharray="2 5" stroke-linecap="round"/>'
    s += f'<circle cx="{sx(7)}" cy="{sy(400)}" r="4" fill="var(--ac)"/><circle cx="{sx(12)}" cy="{sy(422.48)}" r="4" fill="var(--ac)"/>'
    s += f'<text x="{sx(7)-4}" y="{sy(400)-10}" text-anchor="end" class="bg-l">Jul · EW 582 +400</text>'
    s += f'<text x="{sx(12)-4}" y="{sy(422.48)-10}" text-anchor="end" class="bg-l">Dez · ICE +22,48</text>'
    s += f'<text x="{sx(12)-4}" y="{sy(822.48)-6}" text-anchor="end" class="bg-l">mit LH 1172 offen 822,48</text>'
    s += f'<text x="10" y="{H-2}" class="bg-l">Jan</text><text x="{sx(7)}" y="{H-2}" text-anchor="middle" class="bg-l">Jul</text><text x="{sx(12)}" y="{H-2}" text-anchor="middle" class="bg-l">Dez</text></svg>'
    return s
S5.append(("Treppe übers Jahr", "Zurückgeholtes Geld als feine Treppenlinie Monat für Monat; jede Stufe ist eine ausgezahlte Akte, das Offene hängt gepunktet darüber.", "1, 2, 3, 6", phone(f'''
{kopf("Akten")}
<div class="num" style="font-size:48px">422,48 €</div>
<div class="sub" style="margin-top:6px">zurückgeholt 2026 · offen 400 € · abgelehnt 0 €</div>
<div class="card" style="margin-top:16px;padding:16px 14px 10px">{treppe()}</div>
<div class="sm" style="margin:10px 2px 8px">Ein Inkasso-Portal hätte ca. 126 € behalten.</div>
{akte("offen · 14.12.", "LH 1172", "Frist 1 läuft", "400,00 €", "color:var(--acInk)")}
{akte("09.12.", "ICE 597", "ausgezahlt", "+22,48 €", "color:var(--okInk)")}
{akte("03.07.", "EW 582", "ausgezahlt", "+400,00 €", "color:var(--okInk)")}
''', tabbar("Akten")), False))

def saeule(v, h, art, name, st):
    fill = {"voll": "background:var(--ac)", "offen": "background:var(--tint);box-shadow:inset 0 0 0 1.5px var(--ac)", "leer": "border-top:2px dashed var(--line3)"}[art]
    return f'<div style="flex:1;display:flex;flex-direction:column;align-items:center;justify-content:flex-end;gap:6px"><span style="font-size:13px;font-weight:600">{v}</span><div style="width:44px;height:{h}px;border-radius:10px;{fill}"></div><span style="font-size:12.5px;font-weight:550">{name}</span><span class="sm" style="font-size:11.5px">{st}</span></div>'
S5.append(("Säule je Akte", "Jede Akte ist eine Säule in Euro-Höhe; voll = ausgezahlt, hell umrandet = offen; Summen stehen darunter in drei ruhigen Zahlen.", "2, 3, 6", phone(f'''
{kopf("Akten")}
<div class="card" style="padding:18px 10px 14px"><div style="display:flex;height:250px;align-items:flex-end">
{saeule("400", 170, "offen", "LH 1172", "offen")}{saeule("400", 170, "voll", "EW 582", "bezahlt")}{saeule("22,48", 10, "voll", "ICE 597", "bezahlt")}{saeule("?", 2, "leer", "Datenleck", "vorgemerkt")}
</div></div>
<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:10px;margin-top:14px">
{"".join(f'<div class="card" style="padding:12px"><div class="sm">{a}</div><div style="font-weight:620;font-size:17px;margin-top:2px">{b}</div></div>' for a, b in [("Zurück","422,48 €"),("Offen","400,00 €"),("Abgelehnt","0,00 €")])}
</div>
<div class="sm" style="margin-top:14px">Ohne Provision. Ein Inkasso-Portal hätte ca. 126 € behalten.</div>
<div class="btn3" style="margin-top:16px">{ic("ab",18)} Beleg-Mappe als PDF</div>
''', tabbar("Akten")), False))

# ---------------- 6 Bezahlseite (ohne Menü) ----------------
S6 = []
S6.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Vorteile mit Haken, Jahresabo vorausgewählt, Servicegebühr klein gedruckt, kein Weg ohne Abo sichtbar.", "–", phone(f'''
<div style="display:flex;justify-content:flex-end;color:#9AA1AB;margin:6px 0 16px">{ic("x",22)}</div>
<div style="font-size:28px;font-weight:800;letter-spacing:-.02em;line-height:1.15">Hol dir dein<br>Geld zurück</div>
<div style="margin:22px 0">{"".join(f'<div style="display:flex;gap:10px;align-items:center;margin-bottom:12px"><span style="color:#12B76A">{ic("haken",20,2.2)}</span><span style="font-size:15.5px">{t}</span></div>' for t in ["Alle Vergleiche freischalten","Formulare automatisch ausgefüllt","Bis zu 1.000 $ im Jahr"])}</div>
<div class="card" style="border:2px solid #0B1F33;position:relative;padding:16px"><span class="badge" style="position:absolute;top:-11px;right:14px;background:#0B1F33;color:#fff">Beliebt</span><div style="display:flex;justify-content:space-between"><b>Jährlich</b><b>34,99 $</b></div><div class="sm">nur 0,67 $ pro Woche</div></div>
<div class="card" style="margin-top:10px;padding:16px"><div style="display:flex;justify-content:space-between"><b>Monatlich</b><b>13,99 $</b></div></div>
<div class="btn" style="margin-top:26px;height:56px">Weiter</div>
<div class="sm" style="text-align:center;margin-top:12px;font-size:11px">Verlängert sich automatisch. 10 % Servicegebühr auf Auszahlungen über 50 $.<br>Wiederherstellen · AGB · Datenschutz</div>
''', "", mf=True), False))

def posten(t, v, sub=""):
    return f'<div class="row" style="padding:9px 0"><span style="color:var(--ok);display:flex">{ic("haken",17,2)}</span><div class="grow"><div style="font-size:15px">{t}</div>{f"<div class=sm>{sub}</div>" if sub else ""}</div><span class="sm">{v}</span></div>'
S6.append(("Gratis zuerst, Probezeit als Fristfaden", "Zuerst steht, was immer gratis bleibt; die 7 Probetage erscheinen als derselbe Fristfaden wie in der App (heute → Erinnerung → erste Zahlung), und „Ohne Plus weiter“ ist gleichwertig.", "1, 2, 3, 4, 6", phone(f'''
<div style="display:flex;justify-content:space-between;align-items:center;margin:4px 0 12px"><span class="sm">Restitu Plus</span><span style="color:var(--mute)">{ic("x",22)}</span></div>
<div class="h1" style="font-size:28px">Ihr Geld bleibt Ihres.<br>Plus nur, wenn es hilft.</div>
<div class="card" style="margin-top:14px;padding:6px 16px">
 <div class="sm" style="padding:8px 0 0">Immer gratis</div>
 {posten("Prüfen per Foto oder Nummer", "0 €")}{posten("Verfahren-Katalog", "0 €")}{posten("1 Fall mit Anschreiben", "0 €")}
</div>
<div class="sm" style="margin:12px 2px 8px">Plus: alle Fälle, Fristen-Wache, Beleg-Mappe als PDF</div>
<div style="display:flex;gap:10px">
 <div class="card" style="flex:1;padding:12px 14px;box-shadow:inset 0 0 0 2px var(--ac),var(--sh)"><div style="display:flex;justify-content:space-between"><b style="font-size:15px">Jahr</b><span style="color:var(--acInk)">{ic("haken",16,2.2)}</span></div><div style="font-weight:650;font-size:19px;margin-top:4px">19,99 €</div><div class="sm">= 1,67 € im Monat</div></div>
 <div class="card" style="flex:1;padding:12px 14px"><b style="font-size:15px">Monat</b><div style="font-weight:650;font-size:19px;margin-top:4px">2,99 €</div><div class="sm">monatlich kündbar</div></div>
</div>
<div style="margin:10px 0 0">{fristfaden([("Heute","gratis"),("Tag 5","Erinnerung"),("Tag 7","19,99 €")], 0, 1, 350)}</div>
<div class="btn" style="margin-top:8px">7 Tage gratis testen</div>
<div class="btn3" style="margin-top:8px;height:46px">Ohne Plus weiter</div>
<div class="sm" style="text-align:center;margin-top:8px">Provision auf Ihr Geld: 0 € · Kündigen in den iPhone-Einstellungen<br>Käufe wiederherstellen · Bedingungen · Datenschutz</div>
''', ""), True))

S6.append(("Zwei Spalten: Gratis | Plus", "Ein schlichter Vergleich in zwei Spalten statt Vorteils-Haken; beide Wege haben einen eigenen Knopf.", "2, 3, 4", phone(f'''
<div style="display:flex;justify-content:flex-end;color:var(--mute);margin:4px 0 10px">{ic("x",22)}</div>
<div class="h1">Was kostet was?</div>
<div class="sub" style="margin-top:6px">Keine Provision auf Ihr Geld – in keiner Stufe.</div>
<div class="card" style="margin-top:18px;padding:6px 16px">
 <div style="display:flex;padding:10px 0;font-weight:600;font-size:14px"><div style="flex:1.6"></div><div style="flex:1;text-align:center">Gratis</div><div style="flex:1;text-align:center;color:var(--acInk)">Plus</div></div>
 {"".join(f'<div class="row" style="padding:10px 0"><div style="flex:1.6;font-size:14.5px">{t}</div><div style="flex:1;text-align:center">{a}</div><div style="flex:1;text-align:center;color:var(--acInk)">{b}</div></div>' for t, a, b in [("Prüfen (Foto, Nummer)", ic("haken",17,2), ic("haken",17,2)), ("Verfahren-Katalog", ic("haken",17,2), ic("haken",17,2)), ("Fälle mit Anschreiben", "1", "alle"), ("Fristen-Wache", "–", ic("haken",17,2)), ("Beleg-Mappe PDF", "–", ic("haken",17,2)), ("Provision", "0 €", "0 €")])}
</div>
<div class="sm" style="margin:14px 2px">Plus: 19,99 € im Jahr oder 2,99 € im Monat · 7 Tage gratis, Erinnerung 2 Tage vor Ende</div>
<div class="btn">Plus 7 Tage gratis testen</div>
<div class="btn3" style="margin-top:10px">Gratis weiter</div>
<div class="sm" style="text-align:center;margin-top:10px">Wiederherstellen · Bedingungen · Datenschutz</div>
''', ""), False))

S6.append(("Rechnung gegen Provision", "Rechnet am eigenen Beispiel vor, was ein Inkasso-Portal behalten hätte und was Plus kostet – der Preis erscheint als Vergleich, nicht als Angebot.", "1, 3, 6", phone(f'''
<div style="display:flex;justify-content:flex-end;color:var(--mute);margin:4px 0 10px">{ic("x",22)}</div>
<div class="sm">Ihr Jahr 2026 bisher</div>
<div class="num" style="font-size:48px;margin-top:4px">422,48 €</div>
<div class="sub">zurückgeholt</div>
<div class="card" style="margin-top:18px;padding:16px">
 <div style="display:flex;justify-content:space-between;font-size:15px"><span>Inkasso-Portal (ca. 30 %)</span><b>126,74 €</b></div>
 <div style="height:8px;border-radius:4px;background:var(--line2);margin:8px 0 16px"><div style="width:100%;height:8px;border-radius:4px;background:var(--acSoft)"></div></div>
 <div style="display:flex;justify-content:space-between;font-size:15px"><span>Restitu Plus, Jahr</span><b>19,99 €</b></div>
 <div style="height:8px;border-radius:4px;background:var(--line2);margin:8px 0 16px"><div style="width:16%;height:8px;border-radius:4px;background:var(--ac)"></div></div>
 <div style="display:flex;justify-content:space-between;font-size:15px"><span>Restitu gratis</span><b>0 €</b></div>
</div>
<div class="sub" style="margin-top:14px">Plus bringt alle Fälle, Fristen-Wache und Beleg-Mappe. Oder 2,99 € im Monat. 7 Tage gratis.</div>
<div class="btn" style="margin-top:18px">7 Tage gratis testen</div>
<div class="btn3" style="margin-top:10px">Ohne Plus weiter</div>
<div class="sm" style="text-align:center;margin-top:10px">Keine Provision · Wiederherstellen · Bedingungen</div>
''', ""), False))

# ---------------- 7 Ich ----------------
S7 = []
S7.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Profilbild, Name, E-Mail, Listenzeilen mit Pfeil, Bankkonto verbinden, Freunde einladen, Abmelden.", "–", phone(f'''
<div style="display:flex;flex-direction:column;align-items:center;margin:16px 0 20px"><div style="width:76px;height:76px;border-radius:50%;background:#E9ECF0;color:#9AA1AB;display:flex;align-items:center;justify-content:center">{ic("ich",40,1.4)}</div><div style="font-size:21px;font-weight:750;margin-top:10px">Max M.</div><div class="sub">max@beispiel.de</div></div>
<div class="card" style="padding:2px 16px">{"".join(f'<div class="row" style="padding:14px 0"><div class="grow" style="font-size:15.5px">{t}</div><span class="chev">{ic("pfeil",16)}</span></div>' for t in ["Konto","Mitteilungen","Bankkonto verbinden","Abo verwalten","Hilfe","Freunde einladen – 5 $ Bonus"])}</div>
<div style="text-align:center;color:#D92D20;margin-top:22px;font-weight:600">Abmelden</div>
''', mftabs("Profil"), mf=True), False))

def zeile(icn, a, b):
    return f'<div class="row"><div class="ico g" style="width:32px;height:32px;border-radius:10px">{ic(icn,17)}</div><div class="grow" style="font-size:15px">{a}</div><span class="sm">{b}</span><span class="chev">{ic("pfeil",15)}</span></div>'
S7.append(("Auf diesem iPhone", "Kein Konto, kein Bild, keine Bank: oben Sprache, Land und Erinnern, dann eine klare Übersicht, was auf dem Gerät liegt und was es verlässt, und wer die App macht.", "1, 2, 4, 5", phone(f'''
{kopf("Ich", '<span class="chip g">kein Konto nötig</span>')}
<div class="card" style="padding:2px 16px">{zeile("sprache","Sprache","Deutsch")}{zeile("welt","Land","Deutschland")}{zeile("glocke","Erinnern","7, 3, 1 Tag vorher")}</div>
<div class="card" style="margin-top:12px">
 <div style="display:flex;gap:8px;align-items:center"><span style="color:var(--acInk)">{ic("schloss",18)}</span><b style="font-size:15.5px">Auf diesem iPhone</b></div>
 <div style="display:grid;grid-template-columns:repeat(4,1fr);margin-top:12px;text-align:center">{"".join(f'<div><div class="num" style="font-size:28px">{n}</div><div class="sm">{t}</div></div>' for n, t in [("4","Akten"),("3","Briefe"),("7","Belege"),("3","Fristen")])}</div>
 <div class="sm" style="margin-top:12px">Verlässt das Handy: nur das Foto zur Auswertung, dabei nicht gespeichert. Kein Konto, kein Tracking. Stand der Daten 10.12.2026.</div>
 <div style="display:flex;gap:8px;margin-top:12px"><div class="btn3" style="flex:1;height:42px;font-size:14px">{ic("ab",16)} Als PDF sichern</div><div class="btn3" style="flex:1;height:42px;font-size:14px;color:var(--badInk)">{ic("muell",16)} Alles löschen …</div></div>
</div>
<div class="card" style="margin-top:12px">
 <b style="font-size:15.5px">Wer macht die App</b>
 <div class="sub" style="margin-top:4px">App-Studio Niels (Arbeitsname). Keine Kanzlei, kein Inkasso, keine Provision – wir verdienen nur am freiwilligen Plus.</div>
 <div class="sm" style="margin-top:8px">Impressum · Kontakt · Datenschutz</div>
</div>
<div class="row" style="margin-top:4px"><div class="grow" style="font-size:15px">Abo: Gratis</div><span style="color:var(--acInk);font-weight:600;font-size:14.5px">Plus ansehen</span></div>
''', tabbar("Ich")), True))

S7.append(("Datenblatt als Tabelle", "Was wo liegt als Tabelle (Was · Wo · Wie lange), Einstellungen erst darunter; das Datenblatt wird zur Hauptsache.", "1, 2, 4, 5", phone(f'''
{kopf("Ich")}
<div class="sub" style="margin:-6px 0 12px">Was Restitu speichert – und wo.</div>
<div class="card" style="padding:4px 14px">
 <div style="display:flex;padding:10px 0 6px" class="sm"><div style="flex:1.3">Was</div><div style="flex:1">Wo</div><div style="flex:1">Wie lange</div></div>
 {"".join(f'<div class="row" style="font-size:14px;align-items:flex-start"><div style="flex:1.3;font-weight:550">{a}</div><div style="flex:1">{b}</div><div style="flex:1;color:var(--mute)">{c}</div></div>' for a, b, c in [("Foto zum Prüfen","kurz beim Dienst","nicht gespeichert"),("Belege","iPhone","bis Sie löschen"),("Akten, Fristen","iPhone","bis Sie löschen"),("Verfahren-Liste","lädt öffentlich","ohne Ihre Daten")])}
</div>
<div class="card" style="padding:2px 16px;margin-top:14px">{zeile("sprache","Sprache","Deutsch")}{zeile("welt","Land","Deutschland")}{zeile("stern","Abo","Gratis")}</div>
<div class="btn3" style="margin-top:14px">{ic("ab",18)} Daten exportieren</div>
<div class="sm" style="margin-top:12px;text-align:center">Keine Kanzlei, kein Inkasso. Impressum · Datenschutz</div>
''', tabbar("Ich")), False))

S7.append(("Schalter mit einem Satz", "Einstellungen als große Schalter, jeder mit einem Satz, was er bewirkt; Datenschutz steht als ruhiger Hinweis darunter.", "1, 2, 5", phone(f'''
{kopf("Ich")}
<div class="card" style="padding:2px 16px">
{"".join(f'<div class="row" style="padding:14px 0"><div class="grow"><div style="font-weight:600;font-size:15.5px">{a}</div><div class="sm">{b}</div></div><div class="tog{" on" if on else ""}"></div></div>' for a, b, on in [("Fristen-Erinnerung","7, 3 und 1 Tag vorher",True),("Neue Verfahren melden","einmal pro Woche, nur Deutschland",True),("Fahrgastrechte","Bahn, Flug und Fernbus prüfen",True),("Belege in iCloud sichern","kommt später",False)])}
</div>
<div class="card" style="padding:2px 16px;margin-top:12px">{zeile("sprache","Sprache","Deutsch")}{zeile("welt","Land","Deutschland")}</div>
<div class="sm" style="margin-top:14px;display:flex;gap:8px"><span style="flex:none">{ic("schloss",16)}</span><span>Alles bleibt auf diesem iPhone. Nur das Foto wird zur Auswertung geschickt und nicht gespeichert.</span></div>
''', tabbar("Ich")), False))
