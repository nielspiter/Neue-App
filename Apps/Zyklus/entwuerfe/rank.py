#!/usr/bin/env python3
"""Rangliste Platz 1-4 je Bildschirm (Satz A dieser Chat, Satz B zweites Modell) -> README.md und auswahl.html."""
import html
SA = "Satz A · dieser Chat"; SB = "Satz B · zweites Modell, unabhängig"
R = [
 ("Start", "Startseite „Heute“", [
  ("Start-A1", "Wochenleiste, Zyklus als Ring aus Tagespunkten mit dem Hauptsatz in der Mitte, großer Knopf „Periode beginnt heute“ und vier Kacheln: wie beim Marktführer alles Wichtige auf einen Blick, eigene Form statt gefülltem Kreis."),
  ("Start-B1", "Zyklus als Reihe von Steinen, ruhig und gut lesbar; die Phasen erkennt man nur an der Farbe, die Legende ist klein."),
  ("Start-A2", "Dunkel, der Zyklus als waagrechtes Band mit „heute“-Marke und Phase als Liste; klar, aber weniger freundlich und zwei Knöpfe teilen sich den Platz."),
  ("Start-B2", "Dunkel mit Butter-Gelb, Zyklus als Welle; großer Satz, aber die Welle ist nur ein Sinnbild und erklärt sich nicht.")]),
 ("Eintragen", "Eintragen (Kernablauf)", [
  ("Eintragen-A1", "Alle Gruppen als Chips untereinander auf einem Blatt, Zahl der gewählten Merkmale im Knopf „Speichern (4)“: 1 Tipp je Merkmal, 1 Tipp zum Speichern."),
  ("Eintragen-B2", "Alle Gruppen samt Kinderwunsch-Werten und Notiz auf einem Bildschirm; dichter, Chips am Rand abgeschnitten (seitlich wischen)."),
  ("Eintragen-B1", "Große Tippflächen und Kinderwunsch als eigene Karte; das Blatt ist länger als der Bildschirm, die Notiz erst nach Scrollen."),
  ("Eintragen-A2", "Eine Gruppe nach der anderen mit großen Feldern und „Schon gewählt“; sehr klar, braucht aber mehr Tipps als nötig.")]),
 ("Leiste", "Menüleiste und Kopfzeile", [
  ("Leiste-A2", "Schwebende Pille mit Heute · Kalender · Verlauf · Ich und runder Eintragen-Knopf rechts daneben: genau die feste Aufbau-Variante (schwebend) und sofort mit dem Daumen erreichbar."),
  ("Leiste-B2", "Gleicher Aufbau mit Butter-Gelb und Namen am aktiven Platz; nur der aktive Platz ist beschriftet."),
  ("Leiste-A1", "Schwebende dunkle Leiste mit Plus in der Mitte wie beim Marktführer; vertraut, passt aber nicht zur schwebenden Variante mit Knopf daneben."),
  ("Leiste-B1", "Schwebende Pille mit erhöhtem Ocker-Plus in der Mitte und Beschriftung „Eintragen“; eindeutig, wirkt etwas verspielt.")]),
 ("Kalender", "Kalender", [
  ("Kalender-A1", "Monat mit runden Tagen: Periode gefüllt, Vorausschau gestrichelt, fruchtbare Tage hell, Eisprung umrandet, Punkte für Einträge; eigene Legende, Knopf „Periodentage bearbeiten“ und der Satz „nicht zur Verhütung“."),
  ("Kalender-A2", "Dunkel mit Umschalter Monat/Jahr und den Einträgen des gewählten Tages darunter; praktisch, die Legende ist enger."),
  ("Kalender-B1", "Eckige Tageskacheln mit Ocker-Rand für den Eisprung; eigenständig, unten viel leerer Platz."),
  ("Kalender-B2", "Durchgehende Bänder statt einzelner Tage; Zeiträume sofort lesbar, an Zeilenwechseln aber knapp und auf Dunkel matt.")]),
 ("Verlauf", "Verlauf (Zyklen und Bericht)", [
  ("Verlauf-A1", "Drei Kennzahlen oben (Ø Zyklus, Ø Periode, Schwankung), je Zyklus ein Balken mit Periode und fruchtbaren Tagen plus häufigste Merkmale, darunter „Bericht für die Frauenärztin“."),
  ("Verlauf-B1", "Bericht-Knopf ganz oben, Zyklen mit Balken; gut zu finden, die Merkmale erst nach Scrollen."),
  ("Verlauf-A2", "Kurve der Zykluslänge über 12 Monate mit üblichem Bereich und Merkmale in Prozent; anschaulich, die einzelnen Zyklen fehlen."),
  ("Verlauf-B2", "Gelbe Kennzahl-Karte und Tagesstreifen je Zyklus; Streifen klein, Bericht-Knopf wirkt zweitrangig.")]),
 ("Profil", "Profil „Ich“", [
  ("Profil-B1", "Ziel als Umschalter, übliche Längen direkt mit Plus/Minus, Erinnerungen als Schalter: das Wichtigste ohne Unterseiten änderbar; Abo und Sprache erst nach Scrollen."),
  ("Profil-A1", "Ziel als Umschalter und drei Gruppen Zyklus · Daten · App (mit Sprache); aufgeräumt, Längen und Erinnerungen hinter je einer Zeile."),
  ("Profil-A2", "„Alles bleibt auf diesem iPhone“ mit Zahl der Einträge oben, darunter Kacheln; beruhigend, aber weniger geordnet."),
  ("Profil-B2", "Gegliedert mit Plus/Minus und Schaltern auf Dunkel; Sprache unter der Leiste abgeschnitten, Bereichsname „Konto-frei“ ungünstig.")]),
 ("Gesamtbild", "Gesamtbild (Begrüßung und Farbwelt)", [
  ("Gesamtbild-A1", "Hell: Leinen, Granat für die Periode, Salbei für fruchtbare Tage, dunkle Pflaume für Schrift und Leiste: warm, gut lesbar und weit weg vom Rosa des Marktführers; drei Versprechen und „nicht zur Verhütung“."),
  ("Gesamtbild-B1", "Sand und Waldgrün mit Serifen-Überschriften: ruhig und eigen, für eine Perioden-App ungewohnt kühl."),
  ("Gesamtbild-A2", "Dunkel: Nachtblau mit Kupfer und Minze; edel, bei Tag weniger gut lesbar."),
  ("Gesamtbild-B2", "Dunkles Indigo mit Butter-Gelb und Welle: markant, aber die Welle erklärt sich nicht.")]),
]
md = ["# Zyklusbuch: Entwürfe je Bildschirm und Auswahl", "",
 "Stand 14.12.2026 · Leitbild `Apps/Zyklus/LEITBILD.md` (Flo: Menü und Abläufe wie dort, eigenes Aussehen).",
 "Je Bildschirm zwei Entwürfe aus **Satz A** (dieser Chat, `gen_a.py`) und zwei aus **Satz B** (zweites Modell, unabhängig gezeichnet, `quellen/b/`).",
 "Gemeinsame Rangfolge Platz 1–4 mit je einem Satz. Alle Zahlen sind Beispiele. **Bis zur Wahl des Inhabers wird mit Platz 1 gebaut.**", ""]
sec = []
for i, (key, title, items) in enumerate(R, 1):
    md += [f"## {i} · {title}", ""]
    figs = []
    for p, (name, why) in enumerate(items, 1):
        s = SA if "-A" in name else SB
        md += [f"**Platz {p} · {name}** ({s}): {why}", ""]
        figs.append(f'<figure><figcaption><b>Platz {p}</b> · {name}<small>{s}</small></figcaption><img src="bilder/{name}.jpg" alt="Entwurf {name}" loading="lazy"><p>{html.escape(why)}</p></figure>')
    sec.append(f'<section id="{key.lower()}"><h2>{i} · {html.escape(title)}</h2><div class="g">{"".join(figs)}</div></section>')
open("README.md", "w").write("\n".join(md))
nav = "".join(f'<a href="#{k.lower()}">{html.escape(t.split(" (")[0])}</a>' for k, t, _ in R)
page = f'''<title>Zyklusbuch Entwürfe</title>
<meta name="claude:search" content="Auswahlseite mit Bildschirm-Entwürfen einer iPhone-App für ein Perioden- und Kinderwunsch-Tagebuch. Je Bildschirm vier Entwürfe nebeneinander mit Platz 1 bis 4 und je einem Satz Begründung. Wirkt wie ein Katalog aus Handy-Bildschirmen.">
<meta name="claude:viewport-fit-sides" content="cover">
<style>
/* VOICE work · IDEA Musterkatalog · PICTURE die Handy-Bildschirme selbst · COLOUR Leinen, Pflaume, Granat #A33A4A, Salbei
   TYPE System rund · LAYOUT Titel oben, je Bildschirm eine Reihe mit vier Handys, am Telefon zwei je Reihe */
:root{{color-scheme:light dark;--bg:light-dark(#fbf8f4,#17121b);--ink:light-dark(#2b2233,#efe9f2);--mu:light-dark(#6b6170,#b5abba);--ac:light-dark(#a33a4a,#e8909c);--line:light-dark(#e6ded6,#352c3b);--tag:light-dark(#f4e1e3,#3e2530)}}
:root[data-theme=light]{{color-scheme:light}}:root[data-theme=dark]{{color-scheme:dark}}
*{{box-sizing:border-box;min-width:0}}
body{{background:var(--bg);color:var(--ink);font:16px/1.5 ui-rounded,system-ui,sans-serif;overflow-x:clip;margin:0}}
main{{max-width:1240px;margin:0 auto;padding-block:28px 48px;padding-left:max(5vw,16px,env(safe-area-inset-left,0px));padding-right:max(5vw,16px,env(safe-area-inset-right,0px))}}
h1{{font-size:clamp(30px,4vw,44px);line-height:1.05;letter-spacing:-.02em;margin:0 0 10px}}
.lead{{color:var(--mu);max-width:70ch;margin:0 0 14px}}
nav{{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:8px}}
nav a{{color:var(--ac);text-decoration:none;border:1px solid var(--line);border-radius:10px;padding:6px 12px;font-size:15px}}
h2{{font-size:24px;margin:36px 0 12px}}
.g{{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:18px}}
figure{{margin:0}}
figcaption{{font-size:16px;margin-bottom:6px}}
figcaption small{{display:block;color:var(--mu);font-size:13px}}
figure:first-child figcaption b{{background:var(--tag);padding:1px 8px;border-radius:6px}}
img{{width:100%;border-radius:14px;border:1px solid var(--line);display:block}}
figure p{{color:var(--mu);font-size:14px;margin:8px 0 0}}
@media(max-width:820px){{.g{{grid-template-columns:repeat(2,minmax(0,1fr))}}}}
</style>
<main>
<h1>Zyklusbuch: Entwürfe je Bildschirm</h1>
<p class="lead">Perioden- und Kinderwunsch-Tagebuch, alles bleibt auf dem iPhone. Menü und Abläufe wie beim Marktführer, eigenes Aussehen. Je Bildschirm zwei Entwürfe aus Satz A (dieser Chat) und zwei aus Satz B (zweites Modell, unabhängig), hier in gemeinsamer Rangfolge. Alle Zahlen sind Beispiele. Bitte je Bildschirm einen Platz wählen; bis dahin wird mit Platz 1 gebaut.</p>
<nav>{nav}</nav>
{"".join(sec)}
</main>
'''
open("auswahl.html", "w").write(page)
print("ok")
