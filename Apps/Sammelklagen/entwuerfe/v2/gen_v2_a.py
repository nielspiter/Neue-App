# Bildschirme 1–4 (Fristen, Prüfen, Verfahren, Fall). Variante: (titel, unterschied, anders, html, empfehlung)
from gen_v2_basis import phone, tabbar, mftabs, ic, fristfaden, rueckbogen

def kopf(titel, rechts=""):
    return f'<div style="display:flex;justify-content:space-between;align-items:flex-end;margin:6px 0 14px"><div class="h1">{titel}</div>{rechts}</div>'

FADEN_LH = [("Geschickt", "14.11."), ("Frist 1", "14.12."), ("Frist 2", "14.01."), ("Schlichtung", "söp")]

# ---------------- 1 Fristen ----------------
S1 = []
mf_karten = "".join(f'''<div class="card" style="padding:14px;margin-bottom:10px;display:flex;gap:12px;align-items:center">
<div class="logo">LOGO</div><div class="grow"><div style="font-weight:650;font-size:15px">{a}</div>
<div style="margin-top:5px;display:flex;gap:6px"><span class="badge{' o' if 'Endet' in b else ''}">{b}</span></div></div>
<div style="text-align:right"><div class="sm">bis zu</div><div style="font-weight:750;font-size:18px">{c}</div></div></div>'''
    for a, b, c in [("Social-Media-Datenleck", "Kein Beleg nötig", "600 $"), ("Airline-Verspätung", "Endet bald", "600 €"),
                    ("Streaming-Abo", "Kein Beleg nötig", "75 $"), ("Snack-Etikett", "Kein Beleg nötig", "20 $")])
S1.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Begrüßung mit „bis zu“-Summe, Fallkarten mit Logo-Platzhalter und Abzeichen, vier Reiter.", "–", phone(f'''
<div style="margin:8px 0 2px" class="sub">Hallo Jana</div>
<div style="font-size:27px;font-weight:750;letter-spacing:-.02em;line-height:1.15">Bis zu <span style="color:#0B7A47">1.295 $</span><br>warten auf dich</div>
<div class="field" style="margin:16px 0 12px;display:flex;gap:8px;align-items:center;color:#9AA1AB">{ic("suche",18)}<span style="font-size:15px">Firma oder Marke suchen</span></div>
<div style="display:flex;gap:8px;margin-bottom:14px"><span class="chip" style="background:#0B1F33;color:#fff">Alle</span><span class="chip g">Kein Beleg nötig</span><span class="chip g">Endet bald</span></div>
<div class="h3" style="margin-bottom:10px">Für dich ausgewählt</div>{mf_karten}''', mftabs("Entdecken"), mf=True), False))

S1.append(("Fristfaden", "Oben steht nur die eine nächste Frist mit eigenem Fristfaden (geschickt → Frist 1 → Frist 2 → Schlichtung) und der Zahl der Resttage; Geld erscheint erst unten als ehrliche Summe ohne „bis zu“.", "1, 2, 3, 4, 5, 6", phone(f'''
{kopf("Fristen", '<span class="sm" style="padding-bottom:4px">Do, 10. Dez.</span>')}
<div class="card" style="padding:18px 18px 14px">
 <div style="display:flex;justify-content:space-between;align-items:flex-start">
  <div><div class="sm">Nächste Frist · Flug</div><div class="h2" style="margin-top:2px">LH 1172 Frankfurt → Lissabon</div></div>
  <div class="ico">{ic("flug",20)}</div></div>
 <div style="display:flex;align-items:baseline;gap:10px;margin:14px 0 2px"><span class="num" style="font-size:56px">4</span><span style="font-size:17px;font-weight:550">Tage</span><span class="sub">bis Mo, 14.12.</span></div>
 <div class="sub" style="margin-bottom:12px">Lufthansa soll 400 € zahlen. Ihr Anschreiben ging am 14.11. raus.</div>
 {fristfaden(FADEN_LH, 0, 1, 312, heute=0.87)}
 <div style="display:flex;gap:10px;margin-top:10px"><div class="btn" style="flex:1.5;height:48px;font-size:15px;white-space:nowrap">Erinnerung schreiben</div><div class="btn3" style="flex:1;white-space:nowrap">Geld ist da</div></div>
</div>
<div class="h3" style="margin:20px 0 4px">Danach</div>
<div>
 <div class="row"><div style="width:52px"><b style="font-size:15px">14.01.</b></div><div class="grow"><div style="font-weight:550;font-size:15px">LH 1172 · Frist 2</div><div class="sm">sonst Schlichtung beim söp, kostenlos</div></div><span class="chev">{ic("pfeil",16)}</span></div>
 <div class="row"><div style="width:52px"><b style="font-size:15px">27.01.</b></div><div class="grow"><div style="font-weight:550;font-size:15px">Fernwärme · anmelden</div><div class="sm">letzter Tag beim Bundesamt für Justiz</div></div><span class="chev">{ic("pfeil",16)}</span></div>
 <div class="row"><div style="width:52px"><b style="font-size:15px;color:var(--mute)">offen</b></div><div class="grow"><div style="font-weight:550;font-size:15px">Datenleck 2021</div><div class="sm">anmelden möglich, Ende noch offen</div></div><span class="chev">{ic("pfeil",16)}</span></div>
</div>
<div style="display:flex;justify-content:space-between;align-items:center;margin-top:10px;padding:12px 14px;border-radius:16px;background:var(--tint)">
 <div><div class="sm">Zurückgeholt 2026</div><div style="font-weight:650;font-size:17px">422,48 €</div></div><div class="sm" style="text-align:right">Provision bei uns 0 €<br>Inkasso-Portal ca. 126 €</div></div>
''', tabbar("Fristen")), False))

def tagzelle(d, wd, art=""):
    st = {"frist": "background:var(--ac);color:var(--onac)", "heute": "box-shadow:inset 0 0 0 1.5px var(--fg)", "": ""}[art]
    return f'<div style="flex:1;text-align:center;padding:7px 0;border-radius:12px;{st}"><div style="font-size:11px;opacity:.7">{wd}</div><div style="font-weight:600;font-size:15px;margin-top:2px">{d}</div></div>'
S1.append(("Zwei-Wochen-Leiste", "Eine schmale Leiste mit 14 Tagen zeigt Fristtage als gefüllte Tage; darunter je Frist eine schlichte Zeile, keine Fallkarten.", "1, 2, 3, 5", phone(f'''
{kopf("Fristen", '<span class="chip">3 offen</span>')}
<div class="card" style="padding:12px">
 <div style="display:flex;gap:2px">{"".join(tagzelle(d, w, a) for d, w, a in [(10,"Do","heute"),(11,"Fr",""),(12,"Sa",""),(13,"So",""),(14,"Mo","frist"),(15,"Di",""),(16,"Mi","")])}</div>
 <div style="display:flex;gap:2px;margin-top:2px">{"".join(tagzelle(d, w, "") for d, w in [(17,"Do"),(18,"Fr"),(19,"Sa"),(20,"So"),(21,"Mo"),(22,"Di"),(23,"Mi")])}</div>
</div>
<div class="sub" style="margin:18px 0 8px">Montag, 14.12. · in 4 Tagen</div>
<div class="card">
 <div style="display:flex;gap:12px;align-items:center"><div class="ico">{ic("flug",20)}</div><div class="grow"><div class="h3">Lufthansa muss 400 € zahlen</div><div class="sm">LH 1172 · Frist 1 aus Ihrem Anschreiben vom 14.11.</div></div></div>
 <div class="btn" style="margin-top:14px;height:48px;font-size:15px">Erinnerung vorbereiten</div>
</div>
<div class="sub" style="margin:20px 0 4px">Später</div>
<div class="row"><div class="ico g">{ic("flug",18)}</div><div class="grow"><b style="font-weight:550">LH 1172 · Frist 2</b><div class="sm">14.01. · danach Schlichtung</div></div></div>
<div class="row"><div class="ico g">{ic("waage",18)}</div><div class="grow"><b style="font-weight:550">Fernwärme anmelden</b><div class="sm">27.01. · Bundesamt für Justiz</div></div></div>
<div class="row"><div class="ico g">{ic("schild",18)}</div><div class="grow"><b style="font-weight:550">Datenleck 2021</b><div class="sm">ohne Datum · jetzt möglich</div></div></div>
''', tabbar("Fristen")), False))

S1.append(("Ein ruhiger Satz", "Die nächste Frist steht als großer Satz mit einer feinen Tage-Linie da; alles Weitere ist eine kurze Liste ohne Karten und Logos.", "1, 2, 3, 6", phone(f'''
<div class="sm" style="margin:14px 0 18px">Donnerstag, 10. Dezember</div>
<div style="font-size:31px;font-weight:600;letter-spacing:-.025em;line-height:1.2">Lufthansa hat noch <span style="color:var(--acInk)">4 Tage</span>, um Ihnen 400 € zu zahlen.</div>
<div class="sub" style="margin-top:10px">Frist 1 endet Montag um 24 Uhr. Flug LH 1172 vom 08.11.</div>
<div style="margin:22px 0 6px;display:flex;gap:4px">{"".join(f'<div style="flex:1;height:6px;border-radius:3px;background:{c}"></div>' for c in ["var(--ac)"]*26 + ["var(--line2)"]*4)}</div>
<div style="display:flex;justify-content:space-between" class="sm"><span>14.11. geschickt</span><span>14.12.</span></div>
<div style="display:flex;gap:10px;margin:22px 0 26px"><div class="btn" style="flex:1.3">Erinnerung schreiben</div><div class="btn3" style="flex:1;height:52px">Geld ist da</div></div>
<div class="row"><div class="grow"><b style="font-weight:550">27.01. Fernwärme anmelden</b><div class="sm">Musterfeststellung · Bundesamt für Justiz</div></div><span class="chev">{ic("pfeil",16)}</span></div>
<div class="row"><div class="grow"><b style="font-weight:550">Datenleck 2021</b><div class="sm">jetzt anmelden möglich</div></div><span class="chev">{ic("pfeil",16)}</span></div>
<div class="row"><div class="grow"><b style="font-weight:550">422,48 € zurückgeholt</b><div class="sm">davon niemandem etwas abgegeben</div></div><span class="chev">{ic("pfeil",16)}</span></div>
''', tabbar("Fristen")), False))

# ---------------- 2 Prüfen ----------------
S1.append(("Ein Satz (Runde 2)", "Kein Kasten, keine große Tageszahl, kein Zeitstrahl: oben steht ein ganzer Satz, wer bis wann wie viel zahlen soll; darunter die Reihe der nächsten Fristen direkt auf der Fläche; der Fristfaden lebt nur im Fall.", "1, 2, 3, 4, 5, 6", phone(f'''
{kopf("Fristen", '<span class="sm" style="padding-bottom:4px;font-size:13px">Do, 10. Dez.</span>')}
<div style="font-size:30px;line-height:1.22;font-weight:400;letter-spacing:-.015em;margin:18px 0 10px">Lufthansa hat noch <b style="font-weight:650;color:var(--ac)">4&nbsp;Tage</b>, um auf Ihre Forderung über <b style="font-weight:650">400&nbsp;€</b> zu antworten.</div>
<div style="font-size:15px;color:#4B5260;line-height:1.45;margin-bottom:18px">Flug LH 1172 Frankfurt → Lissabon, 3 Std. 40 Min. zu spät. Ihr Anschreiben ging am 14.11. raus; die Frist endet am Mo, 14.12.</div>
<div style="display:flex;gap:10px"><div class="btn" style="flex:1.4;height:50px;font-size:16px;white-space:nowrap">Erinnerung schreiben</div><div class="btn3" style="flex:1;height:50px;font-size:16px;white-space:nowrap">Geld ist da</div></div>
<div style="height:1px;background:var(--line);margin:26px 0 6px"></div>
<div style="font-size:13px;color:#4B5260;margin:10px 0 2px">Danach</div>
<div>
 <div class="row" style="padding:13px 0"><div style="width:62px;font-size:15px;font-weight:600">14.01.</div><div class="grow"><div style="font-weight:550;font-size:16px">LH 1172 · Frist 2</div><div style="font-size:13px;color:#4B5260">sonst Schlichtungsstelle, kostenlos</div></div><span class="chev">{ic("pfeil",16)}</span></div>
 <div class="row" style="padding:13px 0"><div style="width:62px;font-size:15px;font-weight:600">27.01.</div><div class="grow"><div style="font-weight:550;font-size:16px">Fernwärme · anmelden</div><div style="font-size:13px;color:#4B5260">letzter Tag beim Bundesamt für Justiz</div></div><span class="chev">{ic("pfeil",16)}</span></div>
 <div class="row" style="padding:13px 0"><div style="width:62px;font-size:15px;font-weight:600;color:#4B5260">offen</div><div class="grow"><div style="font-weight:550;font-size:16px">Datenleck 2021</div><div style="font-size:13px;color:#4B5260">Anmeldung möglich, Ende noch offen</div></div><span class="chev">{ic("pfeil",16)}</span></div>
</div>
<div style="font-size:14px;color:#4B5260;margin-top:16px;line-height:1.45">2026 zurückgeholt: <b style="color:var(--fg,#15171C)">422,48 €</b> – ohne Provision. Ein Inkasso-Portal hätte ca. 126 € behalten.</div>
''', tabbar("Fristen")), True))

S2 = []
S2.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Treffer-Jubel, Logo, „bis zu“-Betrag, ein großer Antrags-Knopf, Gebühr klein gedruckt.", "–", phone(f'''
<div style="display:flex;align-items:center;gap:4px;color:#0B1F33;margin:6px 0 30px">{ic("zurueck",20)}<span style="font-size:15px">Zurück</span></div>
<div style="width:72px;height:72px;border-radius:50%;background:#E3F8EE;color:#12B76A;display:flex;align-items:center;justify-content:center;margin:0 auto">{ic("haken",38,2.2)}</div>
<div style="text-align:center;font-size:26px;font-weight:750;margin-top:18px">Treffer gefunden!</div>
<div style="text-align:center" class="sub">Du könntest berechtigt sein</div>
<div class="card" style="margin-top:26px;display:flex;gap:12px;align-items:center"><div class="logo">LOGO</div><div class="grow"><b>Airline-Verspätung</b><div class="sm">Flug am 08.11.</div></div><span class="badge o">Beleg nötig</span></div>
<div class="card" style="margin-top:12px;text-align:center;padding:22px"><div class="sub">Auszahlung</div><div style="font-size:40px;font-weight:800;letter-spacing:-.02em">bis zu 600 €</div></div>
<div class="btn" style="margin-top:30px;height:56px">Jetzt Anspruch stellen</div>
<div class="sm" style="text-align:center;margin-top:12px">Wir übernehmen den Rest · 25 % Erfolgsgebühr</div>
''', mftabs("Entdecken"), mf=True), False))

S2.append(("Zwei Wege, ein Bescheid mit Rechenweg", "Foto oder Flugnummer + Datum führen zum selben Bescheid: fester Betrag mit Bedingung, drei nachprüfbare Rechenschritte, Sicherheit und Quelle; der Knopf bereitet das eigene Anschreiben vor statt einer Abgabe.", "1, 3, 4, 5, 6", phone(f'''
{kopf("Prüfen", '<span class="sm" style="display:flex;gap:4px;align-items:center;padding-bottom:4px">{0} Foto wird nicht gespeichert</span>'.format(ic("schloss",14)))}
<div class="seg"><div>{"Foto"}</div><div class="on">Flug- oder Zugnummer</div></div>
<div style="display:flex;gap:10px;margin-top:10px"><div class="field" style="flex:1.2"><small>Nummer</small><b>LH 1172</b></div><div class="field" style="flex:1"><small>Datum</small><b>08.11.2026</b></div></div>
<div class="card" style="margin-top:14px;padding:18px">
 <div style="display:flex;justify-content:space-between;align-items:center"><span class="chip ok">{ic("haken",13,2)} Kommt in Frage</span><span class="sm">Sicherheit: hoch</span></div>
 <div style="display:flex;align-items:baseline;gap:8px;margin-top:12px"><span class="num" style="font-size:52px">400</span><span style="font-size:22px;font-weight:400">€</span></div>
 <div class="sub" style="margin-top:6px">… wenn die Verspätung nicht durch außergewöhnliche Umstände kam (z. B. Unwetter, Fluglotsen-Streik).</div>
 <div style="margin-top:12px">
  <div class="row"><div class="grow"><b style="font-weight:550;font-size:14.5px">Strecke 1.880 km</b><div class="sm">1.500–3.500 km ergibt 400 €</div></div><span style="color:var(--ok)">{ic("haken",18,2)}</span></div>
  <div class="row"><div class="grow"><b style="font-weight:550;font-size:14.5px">Ankunft 3 h 40 min später</b><div class="sm">ab 3 Stunden</div></div><span style="color:var(--ok)">{ic("haken",18,2)}</span></div>
  <div class="row"><div class="grow"><b style="font-weight:550;font-size:14.5px">Abflug in der EU (Frankfurt)</b><div class="sm">gilt für jede Airline</div></div><span style="color:var(--ok)">{ic("haken",18,2)}</span></div>
 </div>
 <div class="sm" style="margin-top:6px">Quelle: Art. 7 VO (EG) 261/2004</div>
</div>
<div class="btn" style="margin-top:14px">Anschreiben an Lufthansa vorbereiten</div>
<div class="sm" style="text-align:center;margin-top:8px">Keine Rechtsberatung. Sie schicken selbst, ohne Provision.</div>
''', tabbar("Prüfen")), False))

def lineal(titel, wert, marks, pos, stufe):
    m = "".join(f'<div style="position:absolute;left:{p}%;top:16px;white-space:nowrap;transform:translateX({-100 if p == 100 else (0 if p == 0 else -50)}%)" class="sm">{t}</div><div style="position:absolute;left:{p}%;top:4px;width:1px;height:8px;background:var(--line3)"></div>' for p, t in marks)
    return f'''<div style="margin-top:18px"><div style="display:flex;justify-content:space-between"><b style="font-weight:600;font-size:15px">{titel}</b><span class="sub">{wert}</span></div>
<div style="position:relative;height:38px;margin-top:8px"><div style="position:absolute;left:0;right:0;top:7px;height:2px;background:var(--line2);border-radius:2px"></div>
<div style="position:absolute;left:{stufe[0]}%;width:{stufe[1]-stufe[0]}%;top:5px;height:6px;background:var(--tint);border-radius:3px"></div>{m}
<div style="position:absolute;left:{pos}%;top:0;width:16px;height:16px;border-radius:50%;background:var(--ac);transform:translateX(-50%);box-shadow:0 0 0 4px var(--cardsolid)"></div></div></div>'''
S2.append(("Rechen-Lineale", "Zwei feine Lineale (Entfernung, Verspätung) zeigen, wo der Flug liegt und welche Stufe gilt; die Zahl 400 € folgt sichtbar daraus.", "1, 3, 4, 6", phone(f'''
<div style="display:flex;align-items:center;gap:4px;color:var(--acInk);margin:8px 0 14px">{ic("zurueck",20)}<span style="font-size:15px">Prüfen</span></div>
<div class="sm">Aus Ihrer Bordkarte gelesen</div>
<div class="h1" style="margin-top:2px">LH 1172 · 08.11.</div>
<div class="sub">Frankfurt → Lissabon · Sitz 23C</div>
<div class="card" style="margin-top:16px;padding:4px 18px 18px">
 {lineal("Entfernung", "1.880 km", [(0,"0"),(30,"1.500"),(70,"3.500 km")], 37.6, (30,70))}
 {lineal("Verspätung bei Ankunft", "3 h 40 min", [(0,"0"),(50,"3 h"),(100,"6 h")], 61, (50,100))}
</div>
<div style="display:flex;align-items:baseline;gap:8px;margin-top:22px"><span class="num" style="font-size:52px">400 €</span><span class="sub">kommen in Frage</span></div>
<div class="sub" style="margin-top:6px">wenn kein außergewöhnlicher Umstand vorlag · Sicherheit hoch · Art. 7 VO 261/2004</div>
<div class="btn" style="margin-top:22px">Anschreiben vorbereiten</div>
<div class="sm" style="text-align:center;margin-top:8px">Keine Rechtsberatung. Foto wird nicht gespeichert.</div>
''', tabbar("Prüfen")), False))

S2.append(("Gelesen und was daraus folgt", "Zwei Spalten trennen, was die App gelesen hat, von dem, was rechtlich folgt; jede Zeile lässt sich antippen und korrigieren.", "1, 2, 3, 4", phone(f'''
{kopf("Ergebnis")}
<div class="card" style="padding:6px 16px">
 <div style="display:flex;padding:10px 0 6px" class="sm"><div style="flex:1">Gelesen</div><div style="flex:1.3">Folgt daraus</div></div>
 {"".join(f'<div class="row" style="align-items:flex-start"><div style="flex:1;font-weight:600;font-size:15px">{a}</div><div style="flex:1.3;font-size:14px;line-height:1.35">{b}</div></div>' for a, b in [("LH 1172","Lufthansa ist zuständig"),("FRA → LIS","1.880 km, Stufe 400 €"),("08.11.2026","verjährt erst Ende 2029"),("+3 h 40 min","über 3 h: Ausgleich möglich")])}
</div>
<div class="sm" style="margin:8px 4px 0">Falsch gelesen? Zeile antippen und ändern.</div>
<div class="card" style="margin-top:16px;background:var(--tint);box-shadow:none">
 <div class="sm">Kommt in Frage</div><div class="num" style="font-size:46px;margin-top:4px">400 €</div>
 <div class="sub" style="margin-top:6px">wenn kein außergewöhnlicher Umstand vorlag</div>
 <div class="sm" style="margin-top:6px">Sicherheit hoch · Quelle Art. 7 VO 261/2004</div>
</div>
<div class="btn" style="margin-top:18px">Anschreiben vorbereiten</div>
<div class="sm" style="text-align:center;margin-top:8px">Keine Rechtsberatung.</div>
''', tabbar("Prüfen")), True))

# ---------------- 3 Verfahren ----------------
S3 = []
S3.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Suche, Filter-Chips, Logo-Karten mit „bis zu“-Betrag, Antragszahl und Frist-Abzeichen.", "–", phone(f'''
<div style="font-size:27px;font-weight:750;margin:8px 0 12px">Vergleiche</div>
<div class="field" style="display:flex;gap:8px;align-items:center;color:#9AA1AB">{ic("suche",18)}<span style="font-size:15px">Suchen</span></div>
<div style="display:flex;gap:8px;margin:12px 0 16px"><span class="chip" style="background:#0B1F33;color:#fff">Beliebt</span><span class="chip g">Neu</span><span class="chip g">Hohe Beträge</span><span class="chip g">Kein Beleg</span></div>
{"".join(f'<div class="card" style="margin-bottom:12px"><div style="display:flex;gap:12px;align-items:center"><div class="logo">LOGO</div><div class="grow"><b style="font-size:15.5px">{a}</b><div class="sm">{b}</div></div></div><div style="display:flex;justify-content:space-between;align-items:center;margin-top:12px"><div><span class="badge">{d}</span></div><div style="text-align:right"><span class="sm">bis zu </span><b style="font-size:18px">{c}</b></div></div></div>' for a, b, c, d in [("Soziales Netzwerk","2,1 Mio. Anträge","600 €","Kein Beleg nötig"),("Fernwärme-Anbieter","Endet 27.01.","?","Endet bald"),("Bank Kontogebühren","Endet 15.03.","250 €","Beleg nötig"),("Mobilfunk Drittanbieter","Neu","90 €","Kein Beleg nötig")])}
''', mftabs("Entdecken"), mf=True), False))

def vf(titel, wer, spanne, tags, extra=""):
    t = "".join(f'<span class="chip {c}">{x}</span>' for x, c in tags)
    return f'''<div class="row" style="align-items:flex-start;padding:12px 0"><div class="grow"><div style="font-weight:600;font-size:15.5px">{titel}</div>
<div class="sm" style="margin-top:2px">{wer}</div><div style="display:flex;gap:6px;flex-wrap:wrap;margin-top:7px">{t}</div>{extra}</div>
<div style="text-align:right"><div class="amt">{spanne}</div><div class="sm">je Person</div></div></div>'''
S3.append(("Register nach Klage-Art", "Statt Logo-Karten: ruhige Zeilen, gruppiert nach Klage-Art, mit Verband, Spanne statt „bis zu“ und Kennzeichen (Beleg, Frist, betrifft Sie); angemeldet wird immer kostenlos beim Amt.", "1, 2, 3, 4, 5", phone(f'''
{kopf("Verfahren", '<span class="sm" style="padding-bottom:4px">Stand 10.12.</span>')}
<div class="seg"><div class="on">Alle 14</div><div>Betrifft mich 1</div><div>Österreich 3</div></div>
<div class="sm" style="margin:12px 2px 4px;display:flex;gap:8px;align-items:flex-start"><span style="flex:none;margin-top:1px">{ic("info",16)}</span><span>Mitmachen heißt: beim Bundesamt für Justiz eintragen – kostenlos, ohne Anwalt. Bis Geld fließt, dauert es oft 2–5 Jahre.</span></div>
<div class="sub" style="margin:14px 0 0;font-weight:600;color:var(--fg)">Abhilfeklage <span class="sm" style="font-weight:400">· Geld direkt aus dem Urteil</span></div>
{vf("Datenleck Soziales Netzwerk 2021", "vzbv · OLG Hamburg", "100–600 €", [("betrifft Sie","") ,("kein Beleg nötig","ok")])}
{vf("Kontogebühren ohne Zustimmung", "vzbv · KG Berlin", "20–250 €", [("Beleg nötig","g")])}
<div class="sub" style="margin:10px 0 0;font-weight:600;color:var(--fg)">Musterfeststellung <span class="sm" style="font-weight:400">· erst Urteil, dann Geld</span></div>
{vf("Fernwärme: Preiserhöhung", "VZ NRW · OLG Hamm", "offen", [("Frist 27.01.","wa"),("Beleg nötig","g")])}
<div class="sub" style="margin:10px 0 0;font-weight:600;color:var(--fg)">Demnächst</div>
<div class="row"><div class="grow"><div style="font-weight:600;font-size:15.5px">Mobilfunk Drittanbieter-Abos</div><div class="sm">angekündigt, noch nicht im Register</div></div><div class="btn2" style="height:36px;padding:0 14px;font-size:14px">{ic("glocke",16)} Erinnern</div></div>
''', tabbar("Verfahren")), True))

def frage(q, d, ja=False):
    return f'''<div class="card" style="margin-bottom:12px;padding:14px 16px"><div style="font-weight:600;font-size:16px;line-height:1.3">{q}</div><div class="sm" style="margin:3px 0 10px">{d}</div>
<div style="display:flex;gap:8px"><div class="{'btn' if ja else 'btn3'}" style="flex:1;height:40px;font-size:14.5px">Ja</div><div class="btn3" style="flex:1;height:40px;font-size:14.5px">Nein</div><div class="btn3" style="flex:1;height:40px;font-size:14.5px">Weiß nicht</div></div></div>'''
S3.append(("Drei Fragen zuerst", "Jedes Verfahren beginnt mit einer Ja/Nein-Frage an Sie statt mit Firma und Betrag; erst die Antworten zeigen, wo Sie mitmachen können.", "1, 2, 3, 4", phone(f'''
{kopf("Verfahren")}
<div class="sub" style="margin:-6px 0 16px">Drei Fragen – dann wissen Sie, wo Sie mitmachen können.</div>
{frage("Hatten Sie 2021 ein Konto bei einem sozialen Netzwerk?", "Datenleck · Abhilfeklage · 100–600 € möglich", True)}
{frage("Heizen Sie mit Fernwärme?", "Preiserhöhung · Anmeldung bis 27.01.")}
{frage("Hat Ihre Bank Gebühren ohne Ihre Zustimmung erhöht?", "Kontogebühren · 20–250 € möglich")}
<div class="sm" style="display:flex;gap:6px;align-items:center;margin-top:6px">{ic("schloss",14)} Antworten bleiben auf diesem iPhone. Keine Rechtsberatung.</div>
''', tabbar("Verfahren")), False))

S3.append(("Verfahren mit Mini-Fristfaden", "Jedes Verfahren zeigt seinen Stand als kurzen Fristfaden (angekündigt → Register → Anmeldeschluss → Urteil), damit man sieht, wie weit es ist.", "2, 3, 5, 6", phone(f'''
{kopf("Verfahren", '<span class="ico g" style="width:36px;height:36px">{0}</span>'.format(ic("suche",18)))}
<div class="card" style="margin-bottom:12px"><div style="display:flex;justify-content:space-between"><div><b style="font-size:15.5px">Fernwärme: Preiserhöhung</b><div class="sm">Musterfeststellung · VZ NRW</div></div><span class="chip wa">27.01.</span></div>
<div style="margin-top:8px">{fristfaden([("Klage","03/26"),("Register","05/26"),("Anmelden bis","27.01."),("Urteil","offen")], 1, 2, 312, heute=0.8)}</div></div>
<div class="card" style="margin-bottom:12px"><div style="display:flex;justify-content:space-between"><div><b style="font-size:15.5px">Datenleck 2021</b><div class="sm">Abhilfeklage · vzbv · 100–600 €</div></div><span class="chip">betrifft Sie</span></div>
<div style="margin-top:8px">{fristfaden([("Klage","11/25"),("Register","02/26"),("Anmelden","jetzt"),("Urteil","offen")], 1, 2, 312, heute=0.35)}</div></div>
<div class="card"><div style="display:flex;justify-content:space-between"><div><b style="font-size:15.5px">Kontogebühren</b><div class="sm">Abhilfeklage · vzbv · 20–250 €</div></div><span class="chip g">Beleg nötig</span></div></div>
<div class="btn3" style="margin-top:14px">{ic("kamera",18)} Brief fotografieren: betrifft es mich?</div>
''', tabbar("Verfahren")), False))

# ---------------- 4 Fall ----------------
S4 = []
S4.append(("So macht es der Marktführer (Settlemate)", "Nachzeichnung: Logo-Kopf, „bis zu“-Betrag, Beschreibung, Berechtigung, ein Knopf führt zum externen Formular.", "–", phone(f'''
<div style="display:flex;align-items:center;gap:4px;color:#0B1F33;margin:6px 0 18px">{ic("zurueck",20)}<span style="font-size:15px">Entdecken</span></div>
<div style="display:flex;gap:14px;align-items:center"><div class="logo" style="width:60px;height:60px">LOGO</div><div><div style="font-size:22px;font-weight:750">Datenleck-Vergleich</div><div class="sub">Soziales Netzwerk</div></div></div>
<div style="display:grid;grid-template-columns:1fr 1fr 1fr;gap:8px;margin:20px 0">{"".join(f'<div class="card" style="padding:12px"><div class="sm">{a}</div><b style="font-size:16px">{b}</b></div>' for a, b in [("Auszahlung","bis 600 $"),("Frist","12.01."),("Beleg","Nein")])}</div>
<div class="h3">Worum geht es?</div><div class="sub" style="margin:6px 0 18px">Nutzerdaten wurden 2021 öffentlich. Wer betroffen ist, kann einen Anspruch stellen.</div>
<div class="h3">Wer ist berechtigt?</div><div class="sub" style="margin:6px 0 18px">Alle Nutzer, deren Daten betroffen waren.</div>
<div style="display:flex;gap:6px;margin-bottom:24px"><span class="badge">Kein Beleg nötig</span><span class="badge o">Endet bald</span></div>
<div class="btn" style="height:56px">Anspruch stellen ↗</div>
''', mftabs("Entdecken"), mf=True), False))

S4.append(("Fristfaden über dem eigenen Anschreiben", "Statt Knopf nach draußen: oben der Fristfaden des Falls, darunter das fertige Anschreiben mit hell markierten Angaben aus der Akte, zum Kopieren oder als Mail.", "1, 2, 3, 4, 5, 6", phone(f'''
<div style="display:flex;justify-content:space-between;align-items:center;margin:6px 0 10px"><div style="display:flex;align-items:center;gap:2px;color:var(--acInk)">{ic("zurueck",20)}<span style="font-size:15px">Akten</span></div><span class="sm">Az. F-2611</span></div>
<div style="display:flex;justify-content:space-between;align-items:flex-end"><div><div class="h1" style="font-size:26px">LH 1172</div><div class="sub">Frankfurt → Lissabon · 08.11.</div></div><div style="text-align:right"><div class="num" style="font-size:34px">400 €</div><div class="sm">offen</div></div></div>
<div style="margin:14px 0 4px">{fristfaden(FADEN_LH, 0, 1, 350, heute=0.87)}</div>
<div class="seg" style="margin-top:4px"><div class="on">Brief</div><div>Belege 2</div><div>Verlauf</div></div>
<div class="card" style="margin-top:12px;padding:14px 16px">
 <b style="font-size:14.5px">Erinnerung an Lufthansa</b><div class="sm" style="margin-top:2px"><span class="mark">markiert</span> = aus Ihrer Akte, antippen zum Ändern</div>
 <div class="letter" style="margin-top:8px">An: <span class="mark">Deutsche Lufthansa AG</span>, Kundenservice<br>Betreff: Ausgleichszahlung Flug <span class="mark">LH 1172</span> am <span class="mark">08.11.2026</span>, Buchung <span class="mark">K7Q2XM</span><br><br>Sehr geehrte Damen und Herren,<br>mein Flug von Frankfurt nach Lissabon kam <span class="mark">3 Std. 40 Min.</span> verspätet an. Nach Art. 7 Abs. 1 b VO (EG) 261/2004 stehen mir <span class="mark">400 €</span> zu. Mein Schreiben vom 14.11. blieb ohne Antwort. Bitte zahlen Sie bis <span class="mark">14.01.2027</span> auf <span class="mark">DE12 •••• 4890</span>.</div>
</div>
<div style="display:flex;gap:10px;margin-top:12px"><div class="btn" style="flex:1;height:48px;font-size:15px">{ic("kopie",18)} Text kopieren</div><div class="btn3" style="flex:1">{ic("mail",18)} In Mail öffnen</div></div>
<div class="sm" style="text-align:center;margin-top:8px">Sie schicken selbst; Restitu reicht nichts ein.</div>
''', tabbar("Akten")), True))

def feld(l, v):
    return f'<div class="row"><div class="grow"><div class="sm">{l}</div><div style="font-weight:550;font-size:15.5px;margin-top:1px">{v}</div></div><div class="ico" style="width:36px;height:36px;border-radius:50%">{ic("kopie",17)}</div></div>'
S4.append(("Amtsformular Feld für Feld", "Für die Anmeldung beim Bundesamt: jedes Formularfeld als eigene Zeile mit Kopier-Knopf, in der Reihenfolge des amtlichen Formulars.", "1, 3, 4, 5", phone(f'''
<div style="display:flex;align-items:center;gap:2px;color:var(--acInk);margin:6px 0 12px">{ic("zurueck",20)}<span style="font-size:15px">Verfahren</span></div>
<div class="h1" style="font-size:26px">Anmeldung Datenleck 2021</div>
<div class="sub" style="margin-top:4px">Formular des Bundesamts für Justiz · Schritt 2 von 4</div>
<div style="display:flex;gap:4px;margin:12px 0 14px">{"".join(f'<div style="flex:1;height:4px;border-radius:2px;background:{c}"></div>' for c in ["var(--ac)","var(--ac)","var(--line2)","var(--line2)"])}</div>
<div class="card" style="padding:4px 16px">
 {feld("Aktenzeichen Verfahren", "VKl 3/24 (Beispiel)")}{feld("Beklagtes Unternehmen", "Soziales Netzwerk Ltd.")}{feld("Ihr Konto seit", "03/2012")}{feld("Betroffene Telefonnummer", "+49 151 •••• 2207")}{feld("Anspruch", "Schadensersatz Datenleck 2021")}
</div>
<div class="btn" style="margin-top:16px">Amtliches Formular öffnen ↗</div>
<div class="sm" style="text-align:center;margin-top:8px">Kostenlos, ohne Anwalt. Restitu füllt nichts für Sie aus.</div>
''', tabbar("Verfahren")), False))

S4.append(("Ein Schritt pro Seite", "Große Schrittzahl und genau eine Aufgabe je Seite statt einer langen Fallseite; der Brief ist nur als Vorschau sichtbar.", "1, 2, 3, 4", phone(f'''
<div style="display:flex;justify-content:space-between;align-items:center;margin:6px 0 18px"><div style="display:flex;align-items:center;gap:2px;color:var(--acInk)">{ic("zurueck",20)}<span style="font-size:15px">LH 1172</span></div><span class="sm">Schritt 2 von 4</span></div>
<div style="display:flex;gap:4px;margin-bottom:34px">{"".join(f'<div style="flex:1;height:4px;border-radius:2px;background:{c}"></div>' for c in ["var(--ac)","var(--ac)","var(--line2)","var(--line2)"])}</div>
<div class="num" style="font-size:72px;color:var(--acInk)">2</div>
<div style="font-size:26px;font-weight:620;letter-spacing:-.02em;line-height:1.2;margin-top:10px">Erinnerung an Lufthansa schicken</div>
<div class="sub" style="margin-top:10px">Frist 1 endet am 14.12. Der Text ist fertig, mit Ihren Angaben. Sie schicken ihn selbst per E-Mail oder Kontaktformular.</div>
<div class="card" style="margin-top:22px"><div class="sm">Vorschau</div><div class="letter" style="margin-top:6px">Betreff: Ausgleichszahlung LH 1172, 08.11.2026 – 400 € nach Art. 7 VO 261/2004 …</div></div>
<div class="btn" style="margin-top:24px">{ic("kopie",18)} Text kopieren</div>
<div class="btn3" style="margin-top:10px">Geschickt – weiter zu Schritt 3</div>
''', tabbar("Akten")), False))
