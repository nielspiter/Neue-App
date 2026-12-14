# Satz A: eigene Entwürfe (Claude), Fragmente für die Entwurfsseite
CSS = """<style>
.a-s{font:13px/1.35 -apple-system,system-ui,sans-serif;color:#1d252c;background:#eef1f4;height:100%;position:relative;font-variant-numeric:tabular-nums}
.a-s.dark{background:#11161b;color:#e7edf2}
.a-sb{display:flex;justify-content:space-between;padding:10px 18px 4px;font-weight:600;font-size:12px}
.a-h{padding:6px 16px 8px}.a-h h1{font-size:26px;margin:0;font-weight:700}.a-h p{margin:2px 0 0;color:#5b6773;font-size:12px}
.a-card{background:#fff;margin:6px 12px;border-radius:8px;padding:10px 12px}.dark .a-card{background:#1d252c}
.a-row{display:flex;justify-content:space-between;align-items:center;gap:8px}
.a-km{font-weight:700;font-size:15px}.a-mut{color:#6b7682;font-size:11px}
.a-due{background:#F4B400;color:#1d252c;border-radius:5px;padding:1px 6px;font-size:10px;font-weight:700}
.a-btn{display:block;text-align:center;background:#33414E;color:#fff;border-radius:8px;padding:10px;margin:8px 12px;font-weight:600}
.dark .a-btn{background:#9FB3C4;color:#11161b}
.a-btn.o{background:transparent;color:#33414E;border:1.5px solid #33414E}
.a-chip{display:inline-block;border-radius:5px;padding:3px 8px;font-size:11px;font-weight:600;background:#dde3e9;margin:2px 2px 0 0}
.a-chip.on{background:#33414E;color:#fff}
.a-tab{position:absolute;left:0;right:0;bottom:0;height:64px;background:#fff;border-top:1px solid #d9dfe5;display:flex;justify-content:space-around;align-items:flex-start;padding-top:8px;font-size:10px;color:#6b7682}
.dark .a-tab{background:#161d23;border-color:#26313a}
.a-tab span{display:flex;flex-direction:column;align-items:center;gap:2px}.a-tab .on{color:#33414E;font-weight:700}.dark .a-tab .on{color:#9FB3C4}
.a-tab i{font-style:normal;font-size:17px;line-height:18px}
.a-plus{width:46px;height:46px;border-radius:10px;background:#33414E;color:#fff!important;font-size:26px!important;display:flex;align-items:center;justify-content:center;margin-top:-14px}
.a-badge{background:#F4B400;color:#1d252c;border-radius:8px;font-size:9px;padding:0 4px;margin-left:2px}
.a-sec{padding:8px 16px 2px;font-size:11px;font-weight:700;color:#6b7682;text-transform:uppercase;letter-spacing:.04em}
.a-gap{margin:4px 12px;border:1.5px dashed #F4B400;border-radius:8px;padding:7px 10px;font-size:11px;color:#7a5b00;background:#fff8e1}
.a-li{display:flex;justify-content:space-between;padding:9px 12px;border-bottom:1px solid #eef1f4}
.a-bar{height:10px;border-radius:3px;background:#dde3e9;overflow:hidden;display:flex}.a-bar b{background:#33414E}.a-bar u{background:#9FB3C4}
.a-sheet{position:absolute;left:0;right:0;bottom:0;background:#fff;border-radius:14px 14px 0 0;padding:12px 0 74px;box-shadow:0 -6px 20px rgba(0,0,0,.18)}
.a-dim{position:absolute;inset:0;background:rgba(17,22,27,.35)}
</style>"""
def tab(active, dark=False, badge=True):
    items=[('Eingang','▤'),('Fahrten','☰'),('+',''),('Bericht','▥'),('Mehr','⋯')]
    out=[]
    for n,ic in items:
        if n=='+': out.append('<span><i class="a-plus">＋</i></span>'); continue
        b=' <em class="a-badge">3</em>' if (n=='Eingang' and badge) else ''
        out.append(f'<span class="{"on" if n==active else ""}"><i>{ic}</i>{n}{b}</span>')
    return '<div class="a-tab">'+''.join(out)+'</div>'
SB='<div class="a-sb"><span>9:41</span><span>▮▮▮ ◔</span></div>'
def trip(frm,to,km,when,due=None,purpose=None):
    d=f'<span class="a-due">{due}</span>' if due else ''
    p=f'<span class="a-chip on">{purpose}</span>' if purpose else ''
    return f'<div class="a-card"><div class="a-row"><b>{frm} → {to}</b><span class="a-km">{km}</span></div><div class="a-row"><span class="a-mut">{when}</span>{d}</div>{p}</div>'
M=[]
def mock(screen,i,title,desc,body,dark=False):
    M.append(f'<figure class="mock" data-screen="{screen}" data-id="A{i}"><div class="phone"><div class="a-s{" dark" if dark else ""}">{SB}{body}</div></div><figcaption><b>A{i}</b> {title} – {desc}</figcaption></figure>')
# Eingang
mock('eingang',1,'Frist-Stapel','Offene Fahrten nach Resttagen, älteste Frist oben, ein Knopf bestätigt alle mit dem vorgeschlagenen Zweck.',
 '<div class="a-h"><h1>Eingang</h1><p>3 offen · älteste läuft in 2 Tagen ab</p></div>'
 +trip('Büro','Meier GmbH, Bielefeld','23,4 km','Di 10.12. · 08:12–08:41','noch 2 Tage','Geschäftlich')
 +trip('Meier GmbH','Büro','24,1 km','Di 10.12. · 16:05–16:38','noch 2 Tage','Geschäftlich')
 +trip('Zuhause','Edeka Heepen','4,2 km','Do 12.12. · 18:20','noch 5 Tage','Privat')
 +'<div class="a-btn">Alle 3 bestätigen</div><div style="text-align:center" class="a-mut">Wisch nach rechts: geschäftlich · links: privat</div>'+tab('Eingang'))
mock('eingang',2,'Wochenleiste','Oben die Woche als Punktleiste (welche Tage offen sind), darunter die Fahrten des gewählten Tages.',
 '<div class="a-h"><h1>Eingang</h1></div><div class="a-card"><div class="a-row" style="font-size:11px;text-align:center">'
 +''.join(f'<span>{d}<br><b style="font-size:15px">{n}</b><br><span style="color:{c}">●</span></span>' for d,n,c in [('Mo','9','#9FB3C4'),('Di','10','#F4B400'),('Mi','11','#9FB3C4'),('Do','12','#F4B400'),('Fr','13','#dde3e9'),('Sa','14','#dde3e9'),('So','15','#dde3e9')])
 +'</div></div><div class="a-sec">Dienstag · 2 offen · Frist Di 17.12.</div>'
 +trip('Büro','Meier GmbH','23,4 km','08:12–08:41 · Tacho 84.512 → 84.535')+trip('Meier GmbH','Büro','24,1 km','16:05–16:38 · Tacho 84.535 → 84.559')
 +'<div class="a-btn">Tag bestätigen</div>'+tab('Eingang'))
# Einordnen
mock('einordnen',1,'Wischkarte','Eine große Karte je Fahrt; Wisch rechts = geschäftlich, links = privat, oben = Arbeitsweg; Zweck vom letzten Mal vorgewählt.',
 '<div class="a-h"><p>Fahrt 1 von 3</p></div><div class="a-card" style="margin:10px 18px;padding:16px;box-shadow:0 8px 24px rgba(0,0,0,.12);transform:rotate(-3deg)">'
 '<div class="a-mut">Di 10.12. · 08:12–08:41</div><div style="font-size:18px;font-weight:700;margin:6px 0">Büro → Meier GmbH</div><div class="a-mut">Bielefeld, Herforder Str. 12</div>'
 '<div style="height:90px;background:#dde3e9;border-radius:6px;margin:10px 0;display:flex;align-items:center;justify-content:center" class="a-mut">Karte der Strecke</div>'
 '<div class="a-row"><span class="a-km" style="font-size:22px">23,4 km</span><span class="a-due">noch 2 Tage</span></div><div class="a-mut" style="margin-top:6px">Vorschlag: Kundentermin · Meier GmbH</div></div>'
 '<div class="a-row" style="padding:6px 24px"><span class="a-chip">← Privat</span><span class="a-chip">↑ Arbeitsweg</span><span class="a-chip on">Geschäftlich →</span></div>'+tab('Eingang'))
mock('einordnen',2,'Blatt mit Pflichtfeldern','Antippen öffnet ein Blatt mit genau den Pflichtangaben; fehlende Angaben gelb, Speichern erst wenn vollständig.',
 '<div class="a-h"><h1>Eingang</h1></div>'+trip('Büro','Meier GmbH','23,4 km','Di 10.12.')+'<div class="a-dim"></div><div class="a-sheet">'
 '<div class="a-sec">Fahrt einordnen</div><div style="padding:0 12px"><span class="a-chip on">Geschäftlich</span><span class="a-chip">Privat</span><span class="a-chip">Arbeitsweg</span></div>'
 '<div class="a-li"><span>Zweck</span><b>Kundentermin</b></div><div class="a-li"><span>Geschäftspartner</span><b>Meier GmbH</b></div>'
 '<div class="a-li"><span>Tacho Beginn / Ende</span><b>84.512 / 84.535</b></div><div class="a-li" style="background:#fff8e1"><span>Umweg?</span><b style="color:#7a5b00">bitte angeben</b></div>'
 '<div class="a-btn">Bestätigen</div></div>'+tab('Eingang'))
# Menü
mock('menue',1,'Plus-Blatt mit drei Wegen','Der Mittelknopf öffnet drei große Zeilen: Fahrt von Hand, Kilometerstand (Foto oder Zahl), Fahrt jetzt starten.',
 '<div class="a-h"><h1>Fahrten</h1></div>'+trip('Zuhause','Büro','12,8 km','Mo 9.12.','', 'Arbeitsweg')+'<div class="a-dim"></div><div class="a-sheet">'
 '<div class="a-li"><span><b>Fahrt von Hand</b><br><span class="a-mut">letzte Orte als Vorschlag</span></span><span>›</span></div>'
 '<div class="a-li"><span><b>Kilometerstand</b><br><span class="a-mut">Tacho fotografieren oder tippen</span></span><span>›</span></div>'
 '<div class="a-li"><span><b>Fahrt jetzt starten</b><br><span class="a-mut">wenn die Erkennung aus ist</span></span><span>›</span></div></div>'+tab('Fahrten'))
mock('menue',2,'Leiste mit Fristen-Zahl','Der Zähler am Reiter „Eingang“ wird gelb, sobald eine Frist unter 3 Tage fällt; das Plus ist ein eckiger Knopf.',
 '<div class="a-h"><h1>Bericht</h1><p>Dezember 2026</p></div><div class="a-card"><div class="a-row"><span>Geschäftlich</span><b>612 km</b></div><div class="a-row"><span>Privat</span><b>288 km</b></div></div>'
 '<div style="position:absolute;bottom:72px;left:12px;right:12px" class="a-card"><b>Leiste:</b> <span class="a-mut">Eingang (mit Zahl) · Fahrten · ＋ · Bericht · Mehr – Wörter unter jedem Zeichen, kein schwebender Knopf</span></div>'+tab('Bericht'))
# Fahrten
mock('fahrten',1,'Buch nach Monat','Lückenlose Liste mit Tachoständen; eine Lücke erscheint als eigene gelbe Zeile, Korrekturen mit Stift-Zeichen.',
 '<div class="a-h"><h1>Fahrten</h1><p>Dezember 2026 · Kombi BI-WB 214</p></div>'
 '<div class="a-card" style="padding:0"><div class="a-li"><span>Mo 9.12. Zuhause → Büro<br><span class="a-mut">84.480 → 84.493 · Arbeitsweg</span></span><b>12,8</b></div>'
 '<div class="a-li"><span>Di 10.12. Büro → Meier GmbH<br><span class="a-mut">84.512 → 84.535 · Geschäftlich</span></span><b>23,4</b></div></div>'
 '<div class="a-gap">Lücke 84.493 → 84.512 (19 km) – Fahrt nachtragen oder als privat bestätigen</div>'
 '<div class="a-card" style="padding:0"><div class="a-li"><span>Di 10.12. Meier GmbH → Büro ✎<br><span class="a-mut">korrigiert am 12.12., Grund: Zweck ergänzt</span></span><b>24,1</b></div></div>'+tab('Fahrten'))
mock('fahrten',2,'Zeitstrahl','Fahrten als senkrechter Weg mit Orten als Punkten; Tippen zeigt den Änderungsverlauf der Fahrt.',
 '<div class="a-h"><h1>Fahrten</h1><p>Woche 50</p></div><div style="margin:4px 16px;border-left:3px solid #33414E;padding-left:14px">'
 +''.join(f'<div style="margin:0 0 12px"><b>{o}</b><div class="a-mut">{t}</div></div>' for o,t in [('Zuhause','07:51 · 84.480'),('Büro','08:10 · 12,8 km Arbeitsweg'),('Meier GmbH','08:41 · 23,4 km Geschäftlich'),('Büro','16:38 · 24,1 km Geschäftlich'),('Zuhause','17:30 · 12,9 km Arbeitsweg')])
 +'</div>'+tab('Fahrten'))
# Bericht
mock('bericht',1,'Monat und Teilen','Monat wählen, Aufteilung geschäftlich/privat als Balken, Vorschau des PDF, ein Knopf zum Teilen.',
 '<div class="a-h"><h1>Bericht</h1></div><div style="padding:0 12px"><span class="a-chip">Okt</span><span class="a-chip">Nov</span><span class="a-chip on">Dez</span><span class="a-chip">Jahr 2026</span></div>'
 '<div class="a-card"><div class="a-row"><b>1.218 km</b><span class="a-mut">42 Fahrten</span></div><div class="a-bar" style="margin:8px 0"><b style="width:62%"></b><u style="width:12%"></u></div>'
 '<div class="a-mut">Geschäftlich 755 · Arbeitsweg 146 · Privat 317 km</div></div>'
 '<div class="a-card" style="height:120px"><b>Vorschau PDF</b><div class="a-mut">Seite 1 von 4 · Änderungsprotokoll: 2 Einträge · Prüfsumme 7F3A…C1</div></div>'
 '<div class="a-btn">PDF teilen</div><div class="a-btn o">Tabelle (CSV)</div>'+tab('Bericht'))
mock('bericht',2,'Jahr und Vergleich','Jahresblick mit Anteil der Privatfahrten und ehrlichem Vergleich Fahrtenbuch gegen 1-%-Regel.',
 '<div class="a-h"><h1>Jahr 2026</h1><p>Kombi BI-WB 214</p></div><div class="a-card"><div class="a-row"><span>Privatanteil</span><b style="font-size:22px">24 %</b></div><div class="a-bar" style="margin-top:6px"><b style="width:76%"></b></div></div>'
 '<div class="a-card"><b>Fahrtenbuch oder 1-%-Regel?</b><div class="a-row" style="margin-top:6px"><span>1-%-Regel</span><b>4.320 €</b></div><div class="a-row"><span>Fahrtenbuch</span><b>2.910 €</b></div><div class="a-mut" style="margin-top:4px">geschätzter zu versteuernder Vorteil · Sätze Stand 2026 · keine Steuerberatung</div></div>'
 '<div class="a-btn">Jahresbericht erstellen</div>'+tab('Bericht'))
# Mehr
mock('mehr',1,'Gruppierte Liste','Fahrzeuge, Orte, Arbeitszeiten, Erkennung, Erinnerung, Sicherung, Sprache, Abo – mit klarer Zeile „Alles bleibt auf diesem iPhone“.',
 '<div class="a-h"><h1>Mehr</h1></div><div class="a-card" style="padding:0">'+''.join(f'<div class="a-li"><span>{a}</span><span class="a-mut">{b} ›</span></div>' for a,b in [('Fahrzeuge','1'),('Orte','7'),('Arbeitszeiten','Mo–Fr 8–17'),('Erkennung','an')])+'</div>'
 '<div class="a-card" style="padding:0">'+''.join(f'<div class="a-li"><span>{a}</span><span class="a-mut">{b} ›</span></div>' for a,b in [('Erinnerung Frist','5. Tag'),('Sicherung','vor 3 Tagen'),('Sprache','Wie das iPhone'),('Abo','Test noch 5 Tage')])+'</div>'
 '<div class="a-mut" style="padding:6px 16px">🔒 Alles bleibt auf diesem iPhone. Kein Konto.</div>'+tab('Mehr'))
mock('mehr',2,'Fahrzeug-Karte oben','Oben das aktive Fahrzeug mit Tachostand und Jahresbeginn, darunter Kacheln für Orte, Zeiten, Sicherung.',
 '<div class="a-h"><h1>Mehr</h1></div><div class="a-card" style="background:#33414E;color:#fff"><div class="a-mut" style="color:#c9d3dc">Aktives Fahrzeug</div><b style="font-size:17px">Kombi · BI-WB 214</b><div class="a-row" style="margin-top:6px"><span>Tacho</span><b>84.559 km</b></div><div class="a-row"><span>Stand 1.1.2026</span><b>61.020 km</b></div></div>'
 '<div style="display:grid;grid-template-columns:1fr 1fr;gap:0;margin:0 6px">'+''.join(f'<div class="a-card" style="margin:6px"><b>{a}</b><div class="a-mut">{b}</div></div>' for a,b in [('Orte','7 gespeichert'),('Arbeitszeiten','Mo–Fr'),('Sicherung','Datei mit Schlüssel'),('Abo','5 Tage Test')])+'</div>'+tab('Mehr'))
# Gesamt
mock('gesamt',1,'Dunkel, ruhig','Dunkler Modus: helles Blaugrau als Akzent, Gelb bleibt nur für Fristen.',
 '<div class="a-h"><h1>Eingang</h1><p>2 offen</p></div>'+trip('Büro','Meier GmbH','23,4 km','Di 10.12.','noch 2 Tage','Geschäftlich')+trip('Zuhause','Büro','12,8 km','Mi 11.12.','noch 4 Tage','Arbeitsweg')+'<div class="a-btn">Beide bestätigen</div>'+tab('Eingang',True),dark=True)
mock('gesamt',2,'Hell, Papier-Charakter','Heller Hintergrund, Kilometer in großen tabellarischen Ziffern wie in einem gedruckten Buch.',
 '<div class="a-h"><h1>Wegbuch</h1><p>Dezember · Kombi</p></div><div class="a-card"><div class="a-mut">Tacho heute</div><div style="font-size:34px;font-weight:700;letter-spacing:1px">84.559</div><div class="a-mut">+ 1.218 km im Dezember</div></div>'
 +trip('Meier GmbH','Büro','24,1 km','Di 10.12.',None,'Geschäftlich')+tab('Eingang'))
open('satzA.html','w').write(CSS+'\n'.join(M))
print(len(M))
