#!/usr/bin/env python3
"""Rangliste Platz 1-4 je Bildschirm (Satz A dieser Chat, Satz B zweites Modell) -> README.md und auswahl.html."""
import html
SA = "Satz A · dieser Chat"; SB = "Satz B · zweites Modell, unabhängig"
R = [
 ("Start", "Startseite „Heute“", [
  ("Start-A1", "Knopf „Wert eintragen“ ganz oben wie beim Leitbild, letzter Wert groß mit Zielbereich, darunter Morgen- und Abend-Mittel und die nächste Erinnerung: kürzester Weg und alles Wichtige auf einen Blick."),
  ("Start-B1", "Große grüne Karte mit dem letzten Wert, sofort lesbar; der Knopf steht erst unter den Mittelwerten."),
  ("Start-B2", "Zeigt, was heute noch fehlt (morgens erledigt, abends offen) und die Woche als Punkte; gute Idee, aber dichter und der letzte Wert kleiner."),
  ("Start-A2", "Wochenmittel im farbigen Band mit Balken; schön, aber der Knopf rutscht nach unten und die Balken sagen wenig.")]),
 ("Eintragen", "Wert eintragen (Kernablauf)", [
  ("Eintragen-A1", "Drei Felder nebeneinander, springt nach jeder Zahl selbst weiter, Zifferntasten und Stichworte auf einem Bildschirm: 3 Zahlen und 1 Tipp bis gespeichert."),
  ("Eintragen-B1", "Ebenfalls alles auf einer Seite, Gewicht gleich sichtbar; ohne Tastatur gezeichnet und dadurch voller."),
  ("Eintragen-A2", "Eine riesige Zahl nach der anderen, sehr klar für ältere Menschen; Stichworte treten zurück."),
  ("Eintragen-B2", "Schritt für Schritt mit Fortschrittspunkten und „Weiter“-Knopf; braucht mehr Tipps als nötig.")]),
 ("Leiste", "Menüleiste und Kopfzeile", [
  ("Leiste-A1", "Helle Leiste mit fünf Plätzen wie beim Leitbild, das Plus als Aprikosen-Knopf in der Mitte: eindeutig und passt zur festen Aufbau-Variante (Leiste mit Mittelknopf)."),
  ("Leiste-B1", "Grüne Kopfzeile mit Datum und Plus mit der Beschriftung „Eintragen“, hilft Einsteigern; der Kopf nimmt Platz."),
  ("Leiste-A2", "Flache Leiste, „Eintragen“ beschriftet und Strich über dem aktiven Platz; ruhig, aber das Plus fällt weniger auf."),
  ("Leiste-B2", "Schwebende dunkle Kapsel; eigenständig, verdeckt aber Inhalt und passt nicht zur Variante „Leiste mit Mittelknopf“.")]),
 ("Verlauf", "Verlauf (Liste)", [
  ("Verlauf-A1", "Zeitraum oben, Stichwort-Filter, Mittel nur der Auswahl und darunter die Messungen nach Tagen; Werte über dem Zielbereich dezent markiert."),
  ("Verlauf-B2", "Je Tag eine Karte mit Morgen- und Abendspalte, so wie Ärzte es lesen; weniger Tage je Bildschirm."),
  ("Verlauf-B1", "Klassische Liste mit Filtern und Mittelkarte, sehr ähnlich zu Platz 1, etwas mehr Filterfläche oben."),
  ("Verlauf-A2", "Kompakte Tabelle Morgen/Abend, viele Tage auf einmal; Stichworte und Puls fehlen.")]),
 ("Bericht", "Bericht und Diagramm", [
  ("Bericht-A1", "Diagramm mit oberem und unterem Wert vor dem eigenen Zielbereich, Mittel morgens/abends/Puls und der große Knopf „PDF für den Arzt“."),
  ("Bericht-B2", "Vorschau des PDF-Blatts mit Punktdiagramm: man sieht, was der Arzt bekommt; Schrift im Blatt klein."),
  ("Bericht-B1", "Linien für oben, unten und Puls mit Zielstrich, Pulsdruck dazu; klar, aber drei Linien sind schwerer zu lesen."),
  ("Bericht-A2", "PDF-Vorschau mit „Bericht senden“; Diagramm-Bereich klein, Muster nur mit Abo.")]),
 ("Profil", "Profil „Ich“", [
  ("Profil-A1", "Geordnet nach Messen, Daten und Konto; Erinnerungen, Zielbereich und „Abo verwalten oder kündigen“ sofort zu finden, Hinweis „misst nicht“ unten."),
  ("Profil-B1", "Ähnlich geordnet mit Schalter für Apple Health und Hinweis-Kasten; Zielbereich nur als Zeile."),
  ("Profil-B2", "Zielbereich groß mit Plus und Minus, dazu Kacheln; einfach zu ändern, aber Änderung ohne Rücksprache wird leicht gemacht."),
  ("Profil-A2", "Zielbereich als Karte mit Hinweis auf Rücksprache, kurze Liste; weniger Ordnung als Platz 1.")]),
 ("Gesamtbild", "Gesamtbild (Begrüßung und Farbwelt)", [
  ("Gesamtbild-A1", "Hell mit Petrol-Grün und Aprikose: ruhig, gut lesbar, weit weg vom Blau/Rot des Leitbilds; drei Versprechen und der Hinweis „misst nicht“."),
  ("Gesamtbild-B1", "Tannengrün mit Bernstein, großer grüner Kopf: beruhigend, sehr ähnlich zu Platz 1 mit mehr Farbfläche."),
  ("Gesamtbild-B2", "Pflaume mit Honig und kleine App-Karten als Vorschau: zeigt viel vom Inneren, aber viele Elemente auf dem ersten Bildschirm."),
  ("Gesamtbild-A2", "Dunkel, Pflaume und Minze: edel und eigen, für ältere Augen bei Tag aber weniger gut lesbar.")]),
]
md = ["# Pulsbuch: Entwürfe je Bildschirm und Auswahl", "",
 "Stand 14.12.2026 · Leitbild `Apps/Pulsbuch/LEITBILD.md` (SmartBP: Menü und Abläufe wie dort, eigenes Aussehen).",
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
page = f'''<title>Pulsbuch Entwürfe</title>
<meta name="claude:search" content="Auswahlseite mit Bildschirm-Entwürfen einer iPhone-App für ein Blutdruck-Tagebuch. Je Bildschirm vier Entwürfe nebeneinander mit Platz 1 bis 4 und je einem Satz Begründung. Wirkt wie ein Katalog aus Handy-Bildschirmen.">
<meta name="claude:viewport-fit-sides" content="cover">
<style>
/* VOICE work · IDEA Musterkatalog · PICTURE die Handy-Bildschirme selbst · COLOUR weiß, Tinte, Petrol #2F6F68, Aprikose
   TYPE System rund · LAYOUT Titel oben, je Bildschirm eine Reihe mit vier Handys, am Telefon zwei je Reihe */
:root{{color-scheme:light dark;--bg:light-dark(#ffffff,#0f1716);--ink:light-dark(#17302d,#e6efed);--mu:light-dark(#4f6360,#a9bcb8);--ac:light-dark(#2f6f68,#7cc4ba);--line:light-dark(#dce3e1,#2a3a38);--tag:light-dark(#fce9dc,#3a2a1f)}}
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
<h1>Pulsbuch: Entwürfe je Bildschirm</h1>
<p class="lead">Blutdruck- und Werte-Tagebuch. Menü und Abläufe wie beim Marktführer, eigenes Aussehen. Je Bildschirm zwei Entwürfe aus Satz A (dieser Chat) und zwei aus Satz B (zweites Modell, unabhängig), hier in gemeinsamer Rangfolge. Alle Zahlen sind Beispiele. Bitte je Bildschirm einen Platz wählen; bis dahin wird mit Platz 1 gebaut.</p>
<nav>{nav}</nav>
{"".join(sec)}
</main>
'''
open("auswahl.html", "w").write(page)
print("ok")
