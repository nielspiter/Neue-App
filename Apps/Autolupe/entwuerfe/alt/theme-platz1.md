# Autolupe – Theme für den Swift-Bau (Grundstil „Prüfbericht“, Platz 1)

Quelle: `entwuerfe.json` (Stil 1, `marke: empfehlung`). Alle Werte zentral im Theme der App (`Theme` + `LayoutVariants` im Kern
werden nur über das App-Rezept befüllt), damit ein späterer Wechsel auf einen anderen der 5 Grundstile ohne Umbau geht.

## Farben
| Rolle | CSS-Variable | Hell | Dunkel | Verwendung |
|---|---|---|---|---|
| Hintergrund | --bg | #F5F6F7 | #15181B | Bildschirmgrund |
| Text | --fg | #0F1114 | #EEF0F2 | Text, Linien der Draufsicht, aktive Reiter |
| Nebentext | --mute | #4C535C | #A3AAB3 | Feldbeschriftungen, Erklärungen (Kontrast hell 7,2:1, dunkel 7,6:1) |
| Akzent (Befund) | --ac | #D9381E | #FF5A30 | Befunde „auffällig“, Verhandlungsspanne, Knopf „Besichtigung starten“ |
| Text auf Akzent | --onac | #FFFFFF | #15181B | Schrift auf Zinnober (große, fette Schrift ≥ 16 px) |
| Feld/Fläche | --card | #FFFFFF | #1E2226 | FIN-Kästen, Feldkästen, Kartenflächen ohne Schatten |
| Linie | --line | #0F1114 | #EEF0F2 | Rahmen, Tabellenlinien |
| Füllung leise | --soft | #DADDE1 | #2C3238 | Leerfelder im Stationsstreifen, Bänder (üblicher Bereich) |
| Sucher | --cam | #131518 | #000000 | Kamerafläche |
| Text auf Sucher | --oncam | #FFFFFF | #FFFFFF | Hinweise, Schablone im Sucher |
Regel: Zinnober auf Hell erfüllt knapp 4,5:1 – trotzdem nie für Fließtext unter 16 px (Kontrast 4,6:1); kleine Befund-Nummern in Zinnober nur fett und mit Text daneben.
Bedeutung nie nur über Farbe: auffällig = gefüllter Punkt, nachsehen = gestrichelter Ring, ohne Befund = dünner Ring, offen = graue Fläche.

## Schriften (Google Fonts, OFL; als Datei in die App bündeln)
| Stufe | Schrift | Größe / Gewicht | Verwendung |
|---|---|---|---|
| Titel groß | Antonio 700, Versalien | 30–34 pt, Zeilenhöhe 1,02 | Auto-Name, Urteil im Bericht, Seitentitel |
| Kennzahl | Antonio 700 | 44 pt | Befundzahl auf dem Start |
| Grundtext | Bai Jamjuree 400/500/600/700 | 15–16 pt | Listen, Hinweise |
| Feldbeschriftung | Bai Jamjuree 600, Versalien, Sperrung 0,08 em | 11 pt | „GARAGE · 1 VON 3“, „VERHANDLUNGSSPANNE“ |
| Zahlen/FIN | Fragment Mono 400 | 13–26 pt | FIN-Streifen, Euro, km, mm |
Dynamic Type: alle Stufen relativ (`relativeTo:`), Titel ab Größe XL zweizeilig erlaubt; Antonio ist schmal, deshalb passen lange Wörter
(„Verhandlungsspielraum“, „Négociation“) ohne Kürzung.

## Formen
- Ecken: 2 pt (`--radius`), auch Knöpfe; Ausnahme: Auslöser rund (Apple-Kamera-Gewohnheit).
- Linien: 1,5 pt Rahmen (`--lw`), 1 pt Tabellenlinien; keine Schatten, keine Verläufe.
- Abstände: Seitenrand 16 pt; Zeilen 6–10 pt; bewusst ungleich (Befund groß, Nebensachen klein).
- Symbole: eigene Liniensymbole 24er-Raster, Strich 1,8–2,2 pt, eckige Enden (Garage-Tor, Blätterstapel, Klemmbrett mit Haken, Person eckig,
  Gehender für „Besichtigung“); keine SF-Symbole im farbigen Kreis.

## Bauteile je Bildschirm (Platz 1)
1. **Garage:** Feldbeschriftung + Knopf „FIN prüfen“ (Rahmen); Auto-Name Antonio 34; Kurzzeile; `FinStrip` (17 Kästen, Gruppen 3/3/2/1/1/1/6,
   AU, G, W in Zinnober) mit Legende; `TopViewDamageMap` (Draufsicht 132 pt breit, 12 Stationspunkte) neben Befundzahl, drei Befunden und Spanne;
   `InspectionTimeline` (5 Segmente FIN · Rundgang · Probefahrt · Papiere · Verhandeln); „Gemerkt“-Zeilen.
2. **Rundgang-Station:** Sucher oben (ca. 46 % Höhe) mit Stationsschild „STATION 02 / 12“, Mini-Draufsicht oben rechts, gestrichelte Schablone;
   `StationStrip` (12 Felder: fertig = Schwarz, aktuell = Zinnober, offen = grau); „Worauf achten“ als 3 nummerierte Zeilen; letzte Auswertung als Zeile;
   unten Überspringen · Auslöser · „1 von 4 Fotos“; Hinweise 16 pt.
3. **Prüfbericht:** Feldbeschriftung + PDF; Urteil in einem Satz (Antonio 32); Hinweis „kein Gutachten“; Spanne groß + `RangeBar`; Befundzeilen mit
   Zinnober-Kante (auffällig) oder grauer Kante, Sicherheitsstufe fett, Station, Begründung, Euro; `TreadScale` 0–8 mm; `MileageStrip`.
4. **Menüleiste:** klassische Leiste 84 pt, 4 Reiter + beschrifteter Knopf (Zinnober, 1,5-pt-Rahmen, 18 pt über der Leiste) „Besichtigung starten“,
   während eines unterbrochenen Rundgangs „Rundgang fortsetzen 3/12“; aktiver Reiter mit 3-pt-Strich oben, Wort fett.
5. **Berichte/Vergleich:** Umschalter „Vergleich (3) | Alle (5)“; drei Spalten mit Mini-Draufsicht (nur auffällige Punkte); Zeilen Preis, Kilometer,
   Befunde, Spielraum, Reifen vorn, realistisch; beste Spalte unterlegt; darunter weitere Berichte.
6. **FIN-Ergebnis:** Feldbeschriftung „auf dem iPhone entschlüsselt“; Ergebnis als Satz; `FinStrip` groß; Abgleich mit dem
   Inserat direkt unter dem Streifen („3 von 3 passen“, Haken/Strich); Gegenprobe-Hinweis kurz mit „Mehr“; Link KBA-Rückrufe; ein breiter Knopf „Rundgang starten · 12 Stationen“, darunter Textzeile „Nur in die Garage legen“.
7. **Profil:** Datenschutz-Satz als Titel; Abo-Feld mit Gratis-Umfang, Monat 6,99 € / Jahr 24,99 €, 3 Tage gratis; Einstellungen als Zeilen
   (km | Meilen als Umschalter, Land, Sprache, Währung); „Deine Daten“: PDF sichern; „Alles löschen …“ abgesetzt am Ende, mit Rückfrage.

## Umsetzungshinweise aus der Prüfung (blinder Zweitbewerter)
- Knopf „Besichtigung starten“: Schrift darf bei großer Systemschrift/langen Sprachen schrumpfen (`minimumScaleFactor` 0,8); darunter Kurzform
  „Besichtigen“ (EN „Inspect“) statt Umbruch in drei Zeilen; aktiver Reiter zusätzlich fett (schon so).
- Vergleich: auf kleinen iPhones oder ab Schriftgröße XL zwei Spalten + seitliches Wischen statt drei.
- Prüfbericht: Reifen- und Kilometer-Streifen einklappbar, Befunde bleiben oben; „geschätzt“ an jeder Euro-Spanne.
- Nebentexte mindestens 13 pt in --mute (Kontrast ≥ 7:1), nie heller.

## Andere Grundstile (austauschbar)
Nachtgarage, Plakette, Technikzeichnung, Kennzeichen: Werte in `entwuerfe.json` → `stile[1..4].vars` (gleiche Rollen; `--fst` = Schriftstil der Titel,
`--tt` = Versalien ja/nein, `--hw` = Titelgewicht, `--tex` = Hintergrund-Raster nur bei Technikzeichnung).
