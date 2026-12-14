# Erzeugt auswahl.html (Entwurfsseite) und README.md aus der Rangliste.
import pathlib, html
R = [
 ("Start", "Startseite „Ideen“", [
  ("Start-B1","B","Große Frage oben, breite Petrol-Kachel „Zimmer umgestalten“, vier Werkzeuge und der zuletzt bearbeitete Raum: alles Wichtige auf einen Blick, Hauptaufgabe mit einem Tipp."),
  ("Start-A1","A","Gleicher Aufbau mit gezeichnetem Raum oben; ruhiger, aber der Kamera-Weg ist weniger betont."),
  ("Start-B2","B","Weitermachen-Karte zuerst, Werkzeuge als Liste: gut für Wiederkehrer, für den ersten Start zu leer."),
  ("Start-A2","A","Dunkler Kopf mit Fortschritt; schön, aber Neue sehen zuerst einen Fahrplan, den sie noch nicht haben.")]),
 ("Kernablauf", "Kernablauf: Stil und Budget", [
  ("Kernablauf-B1","B","Alle 16 Stile mit kleiner Raum-Zeichnung auf einer Seite, Budget und großer Knopf darunter: ein Tipp für den Stil, einer für los."),
  ("Kernablauf-B2","B","Große Kacheln zum Scrollen mit festem Blatt unten; Knopf immer sichtbar, aber mehr Wischen."),
  ("Kernablauf-A1","A","Neun Stile im Raster über dem Foto; klar, zeigt aber nicht alle Stile auf einmal."),
  ("Kernablauf-A2","A","Foto groß, Stile als Band zum Wischen; elegant, aber nur fünf Stile sichtbar.")]),
 ("Ergebnis", "Ergebnis (Vorschlag)", [
  ("Ergebnis-B1","B","Foto mit Stilname groß, „bleibt erhalten“ als Chips, Farbpunkte und Liste mit Preis und „selbst machbar“: genau das Leitbild plus unser Vorsprung."),
  ("Ergebnis-B2","B","Nummerierte Markierungen im Foto passend zur Liste; stark, braucht aber Positionsangaben der KI (später)."),
  ("Ergebnis-A1","A","Foto, Titel, Farbtafel, Preisliste mit Summe; sachlich und vollständig, weniger Gefühl."),
  ("Ergebnis-A2","A","Stil groß ohne großes Foto, Farbband und nummerierte Schritte; gut lesbar, das eigene Zimmer tritt zurück.")]),
 ("Leiste", "Menüleiste", [
  ("Leiste-B1","B","Helle Pille, aktiver Reiter als Terrakotta-Kapsel, Kamera rund daneben: genau die feste Aufbau-Variante, gut lesbar."),
  ("Leiste-A1","A","Helle Pille mit farbigem Symbol und Text; ruhiger, aktiver Reiter weniger deutlich."),
  ("Leiste-B2","B","Dunkle Petrol-Pille mit Punkt; edel, auf hellem Grund aber schwer."),
  ("Leiste-A2","A","Nur der aktive Reiter beschriftet; spart Platz, ist aber schwerer zu verstehen.")]),
 ("Raeume", "Meine Räume", [
  ("Raeume-B1","B","Karten mit Bild, Stil-Chip, Datum und Fortschrittsbalken, Filter oben: übersichtlich bei vielen Räumen."),
  ("Raeume-A1","A","Ähnliche Liste mit Prozentzahl; schlicht, ohne Filter."),
  ("Raeume-B2","B","Versetztes Foto-Raster mit kleinem Ring; schön bei eigenen Fotos, bei wenigen Räumen lückenhaft."),
  ("Raeume-A2","A","Zwei-Spalten-Raster mit Filter; Fortschritt nur als Text.")]),
 ("Fahrplan", "Fahrplan", [
  ("Fahrplan-B1","B","Fortschrittsring, nächster Schritt als große Karte mit „Erledigt“, Rest kompakt: ein Tipp pro Schritt."),
  ("Fahrplan-A1","A","Punkte-Leiste und große Karte, darunter alle Schritte; sehr klar, etwas länger."),
  ("Fahrplan-B2","B","Senkrechte Zeitleiste mit Nachher-Foto als Ziel; anschaulich, braucht mehr Platz."),
  ("Fahrplan-A2","A","Reine Zeitleiste; schlicht, der nächste Schritt hebt sich wenig ab.")]),
 ("Profil", "Profil", [
  ("Profil-B1","B","Abo-Karte mit drei Strichen für die Gratis-Vorschläge, dann Einstellungen; der Datenschutz-Satz wird beim Bau ehrlich formuliert (das Foto geht kurz an die KI)."),
  ("Profil-A1","A","Farbige Abo-Karte, darunter Sprache, Erinnerung, Datenschutz; kompakt."),
  ("Profil-B2","B","Persönlicher Kopf und eigene Datenschutz-Karte; freundlich, etwas lang."),
  ("Profil-A2","A","Zeigt die Sprachauswahl ausgeklappt; nützlich als Unterseite, nicht als Profil.")]),
 ("Gesamtbild", "Gesamtbild", [
  ("Gesamtbild-B1","B","Hell, warm, mit gezeichneten Räumen: wirkt wie ein Wohnmagazin und bleibt ruhig."),
  ("Gesamtbild-A1","A","Hell und sachlich; einheitlich, aber weniger eigen."),
  ("Gesamtbild-B2","B","Dunkle Petrol-Fassung; edel, aber für ein Einrichtungsthema zu schwer."),
  ("Gesamtbild-A2","A","Petrol-Kopf mit hellen Karten; Mischung, weniger klar.")]),
]
MF = {"Start":"Start-B1","Kernablauf":"Kernablauf-A2","Ergebnis":"Ergebnis-B1","Leiste":"Leiste-A1","Raeume":"Raeume-A2","Fahrplan":None,"Profil":"Profil-B1","Gesamtbild":"Gesamtbild-B1"}
EMPF = {"Start":("Start-B2","Weitermachen steht vorn: wer einen Raum begonnen hat, kommt mit einem Tipp zum nächsten Schritt; neue Nutzer sehen die große Kachel."),
 "Kernablauf":("Kernablauf-B1","Alle 16 Stile und das Budget auf einer Seite: ein Tipp für den Stil, einer zum Start, kein Wischen."),
 "Ergebnis":("Ergebnis-A2","Stil, Farben und nummerierte Schritte mit Preis stehen vorn – genau das, was die Vorbild-App nicht bietet."),
 "Leiste":("Leiste-B1","Der aktive Reiter ist als farbige Kapsel sofort zu sehen; Kamera rund daneben."),
 "Raeume":("Raeume-B1","Liste mit Fortschrittsbalken zeigt bei vielen Räumen am schnellsten, wo man steht."),
 "Fahrplan":("Fahrplan-B1","Großer nächster Schritt mit „Erledigt“ und Ring: ein Tipp pro Schritt."),
 "Profil":("Profil-B2","Eigene Datenschutz-Karte macht ehrlich sichtbar, was die KI bekommt und was nur auf dem iPhone liegt."),
 "Gesamtbild":("Gesamtbild-A1","Hell und sachlich, unterscheidet sich klar vom bildlastigen Aufbau der Vorbild-App.")}
SETNAME = {"A":"Satz A · dieser Chat","B":"Satz B · zweites Modell, unabhängig"}
css = """/* VOICE work. IDEA a printed sample board of a furnishing studio. PICTURE the phone screens themselves.
   COLOUR linen ground, petrol ink, terracotta accent. TYPE Fraunces + Inter. LAYOUT title band, then one row of four screens per topic. */
:root{color-scheme:light dark;--bg:light-dark(#F3EDE4,#14201f);--card:light-dark(#fff,#1d2b2a);--ink:light-dark(#1d2326,#eee6da);--mute:light-dark(#5d676b,#a9b3b1);--acc:#B5583A;--pet:light-dark(#23484F,#8fc1c8)}
:root[data-theme=light]{color-scheme:light}:root[data-theme=dark]{color-scheme:dark}
*{box-sizing:border-box;min-width:0}
body{background:var(--bg);color:var(--ink);font:16px/1.55 Inter,system-ui,sans-serif;margin:0;overflow-x:clip}
.band{padding-block:clamp(24px,4vw,48px);padding-left:max(5vw,16px,env(safe-area-inset-left,0px));padding-right:max(5vw,16px,env(safe-area-inset-right,0px));max-width:1400px;margin:0 auto}
h1{font:700 clamp(32px,5vw,48px)/1.05 Fraunces,Georgia,serif;letter-spacing:-.02em;color:var(--pet);margin:0 0 10px}
h2{font:700 26px/1.1 Fraunces,Georgia,serif;color:var(--pet);margin:0 0 14px}
.lead{max-width:70ch;color:var(--mute);margin:0}
.row{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:14px}
.wide .row{grid-template-columns:repeat(2,minmax(0,1fr))}
figure{margin:0;background:var(--card);border-radius:16px;padding:10px;display:flex;flex-direction:column;gap:8px}
figure img{width:100%;border-radius:10px;display:block}
.rank{display:flex;align-items:center;gap:8px;font-weight:600}
.no{background:var(--acc);color:#fff;border-radius:999px;padding:2px 10px;font-size:14px;white-space:nowrap}
.set{color:var(--mute);font-size:13px}
figcaption{font-size:14px;color:var(--ink)}
.p1{outline:3px solid var(--acc)}\n.mf{background:var(--pet);color:var(--bg);border-radius:8px;padding:3px 8px;font-size:13px;font-weight:600;align-self:flex-start}\n.em{background:#fbe3da;color:#7a2e17;border-radius:8px;padding:6px 8px;font-size:13px;font-weight:600}
nav{display:flex;flex-wrap:wrap;gap:8px;margin-top:16px}
nav a{color:var(--pet);background:var(--card);border-radius:999px;padding:6px 12px;text-decoration:none;font-size:14px}
@media(max-width:900px){.row{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media(max-width:520px){.wide .row{grid-template-columns:minmax(0,1fr)}}"""
out = ['<title>Wohnidee Entwürfe</title>','<meta name="claude:search" content="Entwurfsseite der iPhone-App Wohnidee (Einrichten mit KI): je Bildschirm vier Entwürfe aus zwei unabhängigen Sätzen mit Rangliste Platz 1 bis 4 und je einem Satz Begründung. Warme Leinen-, Petrol- und Terrakotta-Töne, Telefon-Bildschirme nebeneinander.">',
 '<meta name="claude:viewport-fit-sides" content="cover">',
 '<link rel="preconnect" href="https://fonts.googleapis.com"><link href="https://fonts.googleapis.com/css2?family=Fraunces:wght@700&family=Inter:wght@400;600&display=swap" rel="stylesheet">',
 f'<style>{css}</style>',
 '<div class="band"><h1>Wohnidee: Entwürfe je Bildschirm</h1><p class="lead">Einrichten mit KI · Stand 14.12.2026 · Leitbild Home AI (Menü und Abläufe wie dort, eigenes Aussehen). Je Bildschirm zwei Entwürfe aus Satz A (dieser Chat) und zwei aus Satz B (zweites Modell, unabhängig gezeichnet), Rangfolge Platz 1 bis 4. Alle Zahlen und Räume sind Beispiele. Die Marke „Wie beim Marktführer (Home AI)“ zeigt den Entwurf, dessen Aufbau der Vorbild-App am nächsten kommt; die Marke „Empfehlung“ zeigt den besten der deutlich anderen Entwürfe. Bis zu Ihrer Wahl wird mit der Empfehlung (Platz 1) gebaut; ändern können Sie das über die Frage „einrichten-entwurf“ auf der Projektseite.</p><nav>' + "".join(f'<a href="#{k}">{html.escape(t)}</a>' for k,t,_ in R) + '</nav></div>']
md = ["# Wohnidee: Entwürfe je Bildschirm und Auswahl","","Stand 14.12.2026 (ergänzt um Marktführer-Marke und Empfehlung, Auftrag 14:40). Satz A: dieser Chat (`quellen/a/gen_a.py`), Satz B: zweites Modell, unabhängig (`quellen/b/satz_b.html`). Bis zur Wahl des Inhabers wird mit der Empfehlung (jeweils Platz 1) gebaut.",""]
for k,t,items in R:
    e = EMPF[k][0]
    items = sorted(items, key=lambda x: (x[0] != e, items.index(x)))
    out.append(f'<section class="band {"wide" if k=="Gesamtbild" else ""}" id="{k}"><h2>{html.escape(t)}</h2><div class="row">')
    md.append(f"## {t}\n")
    for i,(img,s,why) in enumerate(items,1):
        out.append(f'<figure class="{"p1" if i==1 else ""}"><img src="bilder/{img}.jpg" alt="Entwurf {img}" loading="lazy"><div class="rank"><span class="no">Platz {i}</span><span>{img}</span></div><div class="set">{SETNAME[s]}</div>{('<div class="mf">Wie beim Marktführer (Home AI)</div>' if MF[k]==img else '')}{('<div class="em">Empfehlung: '+html.escape(EMPF[k][1])+'</div>' if img==e else '')}<figcaption>{html.escape(why)}</figcaption></figure>')
        md.append(f"**Platz {i} · {img}** ({SETNAME[s]}){' · Wie beim Marktführer (Home AI)' if MF[k]==img else ''}{' · EMPFEHLUNG: '+EMPF[k][1] if img==e else ''}: {why}\n")
    if MF[k] is None: out.append('<p class="set" style="grid-column:1/-1">Wie beim Marktführer: Die Vorbild-App hat keinen Fahrplan; das ist unser eigener Zusatz.</p>')
    out.append('</div></section>')
out.append('<div class="band"><p class="lead">Gebaut wird mit den Empfehlungen: Weitermachen-Karte und Werkzeugliste, alle 16 Stile auf einer Seite, Ergebnis mit Farbband und nummerierten Schritten samt Preis, Liste der Räume, Fahrplan mit großem nächsten Schritt. Menüleiste und Profil kommen weitgehend aus dem gemeinsamen Kern. Keine Bilder, Texte oder Namen anderer Apps übernommen.</p></div>')
p = pathlib.Path(__file__).resolve().parent
(p/"auswahl.html").write_text("\n".join(out), encoding="utf-8")
(p/"README.md").write_text("\n".join(md), encoding="utf-8")
