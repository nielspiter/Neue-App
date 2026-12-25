# Bauplan gegenüber Stand 5ed0ae66, nach Wirkung
**Nachgezogen nach den „muss“-Punkten der Prüfer. Wo unten etwas anderes steht, gilt dieser Abschnitt:**
- Eigenes Foto: rechteckig 46 bis 56 neben Art und Tag, wenn es eins gibt (02 neben der Zahl, 05 neben dem Namen, Listen vorn). Am Lineal immer die Zeichnung. `CatchThumb` zeigt darum Foto zuerst.
- Schätzspanne ganz über dem Schonmaß (07): Titel „Wohl über dem Schonmaß, heute keine Schonzeit“ (`verdict.above.guess`), darunter halbfett „Nur geschätzt, vor dem Mitnehmen nachmessen.“ (`verdict.guess.note`). Hauptknopf „Ins Fangbuch“, „Nachmessen“ als Verweis unter „Aus dem Foto geschätzt“. Berührt die Spanne das Schonmaß, bleibt „Nachmessen“ der volle Knopf.
- 11: Art 22 halbfett mit „Andere Art“ über dem Fisch, Lineal y 284, „Zahl antippen und eingeben“ unter der Zahl; Schonzeitzeile „Heute keine Schonzeit (15. Februar bis 30. April)“ (`verdict.season.line.today`).
- 01: Spanne als Tönung auf dem Maßband selbst, kein grauer Balken hinter dem Schwanz.
- 04: Worte über, im und unter dem Band rechtsbündig an einer Kante (373).
- 06: Satz `paywall.benefit` 15 über den Preisen, Preise mit Zeitraum, Grenzen 13 am Knopf.
- 09: Skalenzahlen 22; Text wächst höchstens auf das 2,6-Fache (17 wird 44) statt 3,2-fach, sonst bricht „Fischereibehörde“ mitten durch.
- 10: „Gewässer: Loisach“ (`today.water`). Barsch, Karpfen und Forelle sind neu gezeichnet (`marke/fische`).
- Nicht erfüllt: ein echtes Foto mit ganzem Fisch am Maßband für 03/07, keins nachweislich frei verfügbar.

Pfade unter `Apps/Fangbuch/Sources`. Maße in pt bei 393 × 852, y ab Bildschirmoberkante. Lineal hängend unverändert: Latte x 48, Zahlen rechtsbündig x 40. Neu: `HangMath.end = 373` (Bildschirmbreite − 20) als rechtes Ende aller Linien und Bänder; nur der Anschlag (2 pt) läuft über die volle Breite. Alle Linien liegen HINTER dem Fisch. Neue Texte in allen 8 Sprachen anlegen, hier de/en.

## 1. Bildregel: am Lineal nur Zeichnungen (alle Bilder)
- `Style/FishPicture.swift`: `of(_:)` und `of(cutout:species:)` geben immer `.drawing(.of(species))`. Fall `.cutout` und Parameter danach entfernen. `CatchThumb` = Foto, sonst `FishThumb(.drawing)`.
- `Views/CatchResultView.swift`: `fish` entfällt, `figure` = Zeichnung, das Foto steht immer oben (`floats` nur noch von der Schriftgröße abhängig). `task { cutOut() }` entfällt; ebenso `CatchCutout`-Aufrufe in `ManualEntryView` und der Nachlauf. Gespeicherte Freisteller nicht löschen, Datenmodell und Sicherung unverändert.
- `ShareCardView`: `picture` nil, also Foto, Zahl, Name (Zweig besteht). Fang ohne eigenes Foto: Zeichnung.
- `Views/WaterView.swift` `CatchPicture`: Foto zeigen, sobald `showsPhoto` und Foto da (Bedingung `cutout == nil` streichen). `CatchColumns`: Fotokachel 48 × 38 entfällt.
- `Views/HeroViews.swift` `ExampleCatch.picture` = `.drawing(.perch)`; `beispiel-barsch` aus Assets und LIZENZEN entfernen.
- `Views/FangPaywall.swift` `shown`: Bedingung `cutout != nil` wird `photo != nil`; Test anpassen.
- Ungemessene Rekorde bleiben `.outline`.

## 2. Urteil als Antwort für heute (03, 07, 11) `Views/VerdictBlock.swift`
Werte in `Rules.swift` NICHT anfassen. `VerdictText.title` aus `rule`, `date`, `outcome`:
| Fall | Titel de | en | Farbe |
|---|---|---|---|
| gemessen, Maß erreicht | Über dem Schonmaß, heute keine Schonzeit | Above the minimum size, no closed season today | ink |
| `.measure` | Bitte nachmessen, heute keine Schonzeit | Please measure, no closed season today | ink |
| kein Maß, `seasons` leer | Kein Schonmaß, keine Schonzeit | No minimum size, no closed season | ink |
| kein Maß, Schonzeit an anderem Tag | Kein Schonmaß, heute keine Schonzeit | No minimum size, no closed season today | ink |
| `.closedSeason` | Heute Schonzeit, bis 15. März | Closed season today, until March 15 | bad |
| `.undersized` | Unter dem Schonmaß | Below the minimum size | bad |
| `.borderline`, `.oversized`, `.protected`, `.confirmSpecies`, `.checkArea`, ohne `rule` | wie bisher | | |
- „heute“ nur, wenn der Fangtag in deutscher Zeit (`RuleCheck.calendar`) gleich `FangClock.now` ist, sonst „am Fangtag“ / “on the day of the catch”.
- Zusatz „keine Schonzeit“ nur, wenn `rule` da ist, `outcome.areaNote == nil`, `lookalike == nil` und keine `season.contains(MonthDay(date:))` gilt, auch keine mit `area`. Sonst Titel ohne Zusatz. Nie „erlaubt“, nie Grün. Vereinsregel: Titel wie bisher.
- Schlüssel: `verdict.season.today.none` „%@, heute keine Schonzeit“, `verdict.season.day.none` „%@, am Fangtag keine Schonzeit“, `verdict.season.today` „Heute Schonzeit, bis %@“, `verdict.season.day` „Schonzeit am Fangtag, bis %@“, `verdict.noRules` „Kein Schonmaß, keine Schonzeit“, `verdict.noSize.short` „Kein Schonmaß“.
- Aufbau: Titel 24 halbfett (Zeile 29), +3 Schonzeit 15, +6 Vorbehalt 13 grau links (höchstens zwei Zeilen, Breite 215), rechts mittig der Verweis 15 halbfett Petrol. `notes` darunter wie bisher.
- `verdict.unproven`: „Laut Tabelle für %@, noch nicht amtlich bestätigt.“ / “Per the table for %@, not yet officially confirmed.” (`region.title`). Mit Beleg weiter `verdict.checked`.
- `verdict.rule`: „Beim Amt prüfen“ / “Check official text”; öffnet weiter `RuleSheet`, dort steht der amtliche Verweis.
- `text.detail` („Mindestens 26 cm in Bayern“) entfällt, wo ein Lineal mit Schonmaß darüber steht; ohne Länge bleibt es.
- Tests: `LinealTests` um Zeile 168, `LieferstandTests` 130; neu: 13. Juni und 1. Oktober je Forelle, Fangtag gestern, Gebiets-Schonzeit ergibt keinen Zusatz.

## 3. Fangkarte, ein Aufbau für 03 und 07 `CatchResultView.top`, `speciesAndLength`
- Foto 0–190, Anschlag y 190, Lineal 60 cm = 270 hoch (4,5 pt je cm), Fisch x 76.
- Textspalte x 170 (nie näher als 12 am Fisch): Art 26 halbfett y 198; Herkunft 13 y 231; „Andere Art“ 15, Tippfläche 44.
- Schonmaß: Linie 1,5 von 48 bis 373, darunter rechts „Schonmaß 26 cm“ 13 halbfett (`card.minsize` „Schonmaß %@“ / “Minimum size %@”); unterschritten beide rot. Die 26 auf der Latte bleibt halbfett, Zahlen näher als 20 pt entfallen.
- Gemessen: Zahl 64 leicht, auf der Längenlinie; rechts daneben „Nachmessen“ (statt „Neu messen“, `measure.again` entfällt); unter der Linie „Selbst gemessen“ 15. Passt „Nachmessen“ nicht daneben (`ViewThatFits`), rutscht es unter „Selbst gemessen“.
- Liegt die Länge unter dem Schonmaß oder keine 80 pt darunter: Zahl unter die tiefere der beiden Linien, „Schonmaß …“ über seine Linie.
- Geschätzt: Band 49–55, Zahl 48 darüber, „Aus dem Foto geschätzt“ darunter. Knopf „Nachmessen“ voll (y 714), „Ins Fangbuch“ als Text (y 770), wie `asksForMeasure` schon entscheidet.
- 03: Urteil y 476, Linie 612, Gewässer 613–665, Schalter 678, Knopf 750. 07: 476, 606, 607–653, 654, 714.

## 4. Rekorde liegend (05) `Views/RecordsView.swift` `RecordShelves`; `HangingShelves` entfällt hier (Gewässer nutzt es weiter)
- EIN Lineal, bleibt beim Rollen oben stehen: Anschlag y 116, x 20–373, Ende = nächster Zwanziger über dem längsten (`HangMath.shelfTop`), hier 80, also 4,41 pt je cm. Zahlen alle 20 (13), Striche alle 5 cm (10) und 10 cm (14).
- Je Rekord: Zeichnung ab x 20, Breite = cm × Maßstab; +6: links Name 17 halbfett und Tag 15 grau, rechts Zahl 30 leicht. 44 zwischen Fischunterkante und nächster Oberkante. Bei 20/40/60 dünne Linien (`hairline`) nur hinter dem Fisch, nicht hinter Text.
- Reihenfolge nach Länge. „Nur selbst gemessen“ steht rechts im Kopf, der Satz `records.only` darunter entfällt. Geschätzte: Umriss und Spanne wie bisher. Große Schrift: Name, Tag, Zahl untereinander.

## 5. Fang ohne Foto liegend (11) `Views/ManualEntryView.swift`; neue `LyingStage` in `MeasureTape.swift`
- Lineal y 236, x 20–373, Ende `TapeMath.top` (hier 60). Fisch 10 über der Linie, Fläche 136 hoch; hohe Fische verkleinern den Maßstab, nie das Seitenverhältnis. Schonmaß als senkrechte Linie 2 pt durch Lineal und Fischfläche, darüber „Schonmaß 50 cm“; rot nur darunter.
- Minus, Zahl 84, Plus bei y 320 (56er-Kreise), direkt darunter das Urteil y 416, dann „Hecht / Andere Art“, „Gewässer / Ändern“ (je 52), Schalter 640, „Datum und Foto“ 696, Knopf 750.
- Ziehen bleibt: über die ganze Fischfläche waagerecht, ohne sichtbaren Griff. Ohne gewählte Art wie bisher `manual.empty.title`. „Nachmessen“ (`MeasurePage`) bleibt unverändert hängend.

## 6. Heute (02, 08) `Views/WaterView.swift`
- `CatchColumns` bleibt; Lineal 432 hoch (7,2 pt je cm). Spalten x 72 und 236, Längenlinien 48–220 und 236–373. Zahl 48.
- `CatchHeadline` unter der Zahl: Art 17 halbfett, „Neuer Rekord“ 15 halbfett, „09:12, Loisach“ 15 grau. „Selbst gemessen“ entfällt hier; Geschätztes sagt weiter „geschätzt“. Eine Spalte allein: `HangingHero` wie heute.

## 7. Rekord-Moment (04) `Views/SavedMoment.swift` `versus`
- Nur der neue Fisch: Anschlag y 84, 11 pt je cm. Band 31–36 von 48 bis 373. Bei x 274 über dem Band „Bisher 31 cm“ 15 halbfett und „23. Mai“ 15 grau, im Band „+5 cm“ 28. Unter der Längenlinie rechts „36 cm“ 76. Titel y 574, darunter „Selbst gemessen und eingetragen“ (`saved.measured.short` / “Measured and logged by you”). Neu `saved.before.short` „Bisher %@“ / “Before: %@”; Zeile `saved.before` unten entfällt.
- Band unter 34 pt: „+5 cm“ steht links neben der 36 statt im Band.

## 8. Einstieg (01) `Views/HeroViews.swift` `WelcomeHero` (statt `HangingPanel`)
- Fläche 345 × 292, Ecken 20, `shade`; vier Sucherecken 26 lang, 2,5 stark, 10 vom Rand. Barsch 277 breit (7,7 pt je cm) ab x 40. Darunter das Maßband: weiß, 322 × 30, Ecken 2, Schatten 1/2, Haken 3 breit bei 0, Zahlen 12 halbfett. Spanne 34–38 als Fläche #DEE5E9 (dunkel #2A3138) hinter dem Schwanz bis zum Band.
- Darunter links „Flussbarsch“ 22 / „Beispiel“ 15, rechts „34–38 cm“ 44 / „Am Maßband geschätzt“ 15 (`hero.length` / “Estimated from the tape”). Kleine Geräte: Fläche auf 240 verkleinern.

## 9. Bezahlseite (06) `Views/FangPaywall.swift`
Aufbau bleibt. Titel „Art und Länge aus dem Foto“ / “Species and length from the photo” (nur de ändert sich), Bild 272 hoch, Fisch und Worte wie heute, Band bis x 373, Schlusszeile 13 mittig. „Startet sofort“ beim Monat kommt schon aus `FangPlan.detail`.

## 10. Größte Schrift (09, 10)
- `FangStyle.bounded`: Text (< 20) wächst bis 53 (`min(scaled, size * 3.2)`), Überschriften mindestens so groß wie Fließtext; Zahlen ab 44 weiter höchstens × 1,25. Test `LinealTests` 440–444 anpassen. Danach alle Seiten in AX5 am Gerät ansehen, Verweise und Knöpfe umbrechen statt schrumpfen.
- Heute: alle Fänge des Tages untereinander, jeder mit eigenem Anschlag (5 pt je cm, Zahlen alle 20), Zahl 92 auf der Linie, Texte 53 darunter. Danach in dieser Reihenfolge: „Alle 12 Fänge“, „Noch 1 Foto gratis“, „Ohne Foto eintragen“, Gewässer, Schonzeiten.
- Knopf „Fotografieren“ 78 hoch, Schrift 48, auf weißem Grund mit 1-pt-Linie darüber, kein Verlauf.

## 11. Farbe
`FangStyle.band` hell #E9EEF1. Dunkel: Zeichnungen 12 % heller (`.brightness(0.05)` am Gerät prüfen).

## Nachtrag „Ursachen“ (gilt vor allem oben)
- 03/07: Kopfzeile, Foto 56 neben der Art, Lineal 300 hoch als Hauptbild, Urteil, eine Zeile Verbleib/Gewässer/Köder, ein Knopf. Merkmale, Umgang, Foto groß: Blatt zur Art.
- 12 Beißzeit: je Art eine Zeile, ein Punkt je Fang. 13 Detail: Art neben dem Fisch. 14 Listen: Zeichnung statt Foto. 15 leer: Schatten statt Umriss.
- Karpfen, Hecht, Barsch, Forelle neu gezeichnet. „Fang fotografieren“ voll nur auf Heute.

## Vierte Runde (gilt vor allem oben)
- 03/07/09: Antwort 26 mit Zeichen, zweite Zeile 17; Stift am Namen, Lineal an der Zahl; „Schonzeit und Quelle“ klappt auf, beim Verbot offen; Kreuz rechts; Foto höher. 16: Name groß über dem Fisch, zwei je Anschlag. 05: Zahlen mittig unter den Strichen.

## Dritte Runde (gilt vor allem oben)
- 03/07: Foto über die volle Breite (196), dann Urteil 22, Lineal 240 mit Art und Zahl, „Nachmessen“ als Knopf, Schonzeit, Quelle in einer Zeile, Ort, Verbleib-Schalter.
- 01: Fisch am Lineal der App über die ganze Breite statt Sucherrahmen. 14: Foto 60 × 48 ohne leeren Rand. 16: ein Eintrag je Gewässer.
- 11: „Datum und Foto“ klappt unter seiner Zeile auf. 12: Sonnenauf- und -untergang benannt, Kamera beschriftet. 20: „Heute“ am Strich.
- 17 bis 19: größte Schrift für Fangkarte, Bezahlseite (Knopf fest) und Beißzeit (Tönung nur hinter den Punkten).
