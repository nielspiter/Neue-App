# Zyklusbuch – Entwurfssatz 2 (14.12.2026)

Ersetzt den alten Platz 1 (Leinen/Pflaume/Granat/Salbei = Einheitslook). Dateien: `stile.json` (5 Grundstile),
`bildschirme.json` (5 Bildschirme × 5 Varianten), `bauen.py` (erzeugt bildschirme.json), `render.py` (Bilder), `bilder/`.
Alle Bildschirme nutzen Farben, Schriften und Ecken nur über die Stil-Werte (`--bg … --font-head`, dazu `--on-ac` = Schrift auf
Akzentfläche und `--hs` = Größenfaktor für die großen Titel, weil breite Schriften sonst überlaufen).

## Die 5 Grundstile

| Stil | Hauptfarbe | Hintergrund | Schriften (Text / Titel) | Formensprache | Hauptelement Start | Diagrammart | Inspiration |
|---|---|---|---|---|---|---|---|
| **Taschenkalender (Empfehlung)** | Stempelrot #E2462C (+ Kopierstift-Blau #2E46C4, Senf #E9B925) | kühles Graupapier #EDEDE7 | Schibsted Grotesk / Sofia Sans Extra Condensed | Lineatur statt Karten, 2-px-Tintenlinien, 3-px-Ecken, schräger Doppelring-Stempel, Schraffur = geschätzt | geschriebene Vorausschau + Zyklus-Band | Linealband, Strichliste | Papier-Taschenkalender mit Datumsstempel |
| Mondtafel | Mondgold #F2D45C (+ Aquamarin #74CFC3) | Nachtblau #0F1A2B | Atkinson Hyperlegible / Martian Mono | Tabellen, Haarlinien, 2 px, Mondscheiben | Tabellenzeile mit Mondscheibe | Gezeitenkurve, Tabellen | Gezeiten- und Mondtafeln |
| Blaudruck | Indigo #22306F mit Reserveweiß #F5F2EA | Indigo | Albert Sans / Gloock | weiche 18-px-Ecken, Punktrapporte, gepunktete Nähte | Punktrapport des Zyklus | Punktmuster-Reihen | Blaudruck-Stoff (Handwerk) |
| Risodruck | Leuchtorange #FF6A3D (+ Riso-Blau #0078BF) | Weiß #FFFFFF | Instrument Sans / Bricolage Grotesque | 0 px, harte Versatzschatten, zwei Druckfarben | Plakattitel mit Tageszahl | Zweifarben-Balkenstreifen | Risograph-Heft |
| Thermometer-Anzeige | Signalrot #C7362A auf LCD-Grau | LCD-Grau #D6DDD0 | B612 / B612 Mono | Geräteecken 12 px, Skalenstriche, Segmentziffern | Messanzeige mit Tagesskala | Skala mit Zeiger, Temperaturkurve | Basalthermometer, Apothekenskala |

Keine Schrift steht im Stilregister oder bei „Schwangerschaft“; kein Rosé/Magenta, kein Lavendel auf Dunkel, kein Creme + Serife + Grün/Rost.

## Empfehlung je Bildschirm (Bild `bilder/<Bildschirm>-2.jpg`, Marktführer `-1.jpg`)

- **Heute – Zyklus-Band mit Vorausschau in Worten.** (a) waagrechtes Linealband statt gefülltem Kreis, (b) Satz „Periode in 4 Tagen“
  ganz oben statt Wochenleiste, (d) „Periode hat heute begonnen“ als breite Leiste unten statt Knopf im Kreis, (e) letzte Einträge
  statt Geschichten-Kacheln.
- **Eintragen – Tagesformular zum Ankreuzen.** Linierte Zeilen mit Frage links und Kästchen rechts statt runder Symbol-Knöpfe;
  Temperatur auf einer Skala; breiter Speichern-Streifen mit Zahl der Angaben; Tag vor/zurück im Kopf.
- **Kalender – Wochenzeilen mit durchgehenden Bändern.** Periode als schraffiertes Band, fruchtbar als Linie, Eisprung als Punkt,
  Kalenderwochen am Rand und Monatsreiter rechts; Vorausschau als kleine Tabelle; „Periode ändern“ als Textknopf oben.
- **Verlauf – Rapport mit Strichliste.** Ein Satz („Regelmäßig.“) statt „Normal“-Kacheln, alle Zyklen bündig ab Tag 1 mit
  eingezeichneter üblicher Spanne, Strichliste der Beschwerden vor der Periode, Bericht als Abrisszettel.
- **Ich – Karteikarte ohne Symbole.** Fragen links, Einstellungen direkt rechts (Ziel, Längen mit −/+, Schalter „Fruchtbare Tage
  (geschätzt)“, Erinnerungen, Bericht, Sprache), keine Unterseiten, kein Profilbild, keine Werbefläche; Stempel „Nur auf diesem iPhone“.

## Markenzeichen (Startbildschirm)
1. **Zyklus-Band**: der Zyklus als Linealleiste mit Tagesstrichen (gefüllt = Periode, schraffiert = geschätzt, Strich = heute).
2. **Vorausschau in Worten + Tagesstempel**: großer Satz „Periode in 4 Tagen · ca. 18.–20. Dezember“ mit Begründung und schräger
   Stempel „Zyklustag 24“.

## KI-Standardmuster
In den empfohlenen Varianten ist bewusst keines eingesetzt. Am nächsten dran sind die gleichmäßigen Zeilen auf „Ich“; sie sind
gewollt wie bei einer Karteikarte (Linien, Beschriftung links, ohne Symbole und ohne Karten), deshalb werten wir sie nicht als Muster.
Die Marktführer-Nachzeichnungen zeigen solche Muster absichtlich (Symbol im Farbkreis, Kacheln); sie werden nie gebaut.

## Offen
- Gegenprobe (Unter-Agent ohne Vorwissen, Astra) mit `bilder/graustufen-platz1-vs-flo.jpg` steht noch aus.
- Bilder entstanden mit geladenen Google Fonts. Ohne Netz nutzt `render.py` die Ersatzschriften aus den Stil-Werten.
- `render.py` braucht Playwright für Python in der Version des vorhandenen Chromium (hier 1.63.0).
