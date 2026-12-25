# Bauplan Haarbild, nach Wirkung sortiert
Pfade unter Apps/Haarbild. Texte in tools/texte_a.py und texte_b.py ändern, dann tools/texte.py. Alle 8 Sprachen.

## 1. Neue Bausteine: Sources/Views/Naht.swift (neu)
- `SeamView(before:after:zone:position:)`: altes Foto ganz, darüber das neue, ab der Naht sichtbar (Maske). Kante 3 pt `Ink.signal`, Griff 44 pt weiß, 40 pt über dem unteren Bildrand. Ziehen per DragGesture, für VoiceOver `accessibilityAdjustableAction`. Datum links bei 20, rechts 16 neben der Naht, 17 halbfett weiß mit Schatten.
- `StripBand(checks:zone:upcoming:height:)`: Fuge 2, neuester Streifen mit hellblauer Kante, leere Plätze `Ink.slot` (neu in Style.swift: 0xEEF1F5 / 0x1B1D22).
- `HairZone.crop`: fester Ausschnitt je Bereich als Anteil des Fotos (x, y, Breite). Streifen Ansatz 0,03 / 0,39 / 0,22 (linke Ecke). Verlauf: Ansatz 0,02 / 0,46 / 0,30; Oberkopf 0,28 / 0,30 / 0,43; Wirbel 0,25 / 0,29 / 0,52.
- Nur Checks mit `countsForTrend` bekommen Naht und Streifen. Bei „nicht vergleichbar“ zwei Fotos mit 12 pt Abstand, keine hellblaue Kante.

## 2. Heute: Sources/Views/TodayView.swift
- Datum 15, Urteil 34/39. `LiveHaarfeld`, `ZoneLevels`, `ChangeKey` raus, dafür `StripBand` 266 hoch über die volle Breite, letzte 3 Checks und 1 leerer Platz. Darüber Datum je Streifen.
- Bereich nach Fragebogen: temples = Ansatz; top, part = Oberkopf; crown = Wirbel; sonst Ansatz.
- Leerer Platz: Kamera-Knopf 44 pt und „noch 26 Tage“, öffnet CaptureGuideSheet (ersetzt „Schon jetzt fotografieren“). Ist der Check dran: Platz mit hellblauer Kante, „heute“, Hauptknopf „Check starten“.
- Pflege: erst täglich, dann nach Rest der Woche; 2 Zeilen, „Alle 6“ klappt auf. Hautarzt-Hinweis und Haftungssatz bleiben im Rollbereich.
- Größte Schrift: ohne leeren Platz und Datumszeile, Band 236, Knopf nach der Pflege, danach „Neuer Check in 26 Tagen“ als Knopf.
- Texte: „Jeder Streifen zeigt dieselbe Stelle am %@.“ / “Each strip shows the same spot: %@.” · „noch %d Tage“ / “%d days left” · „Fotos vergleichen“ / “Compare photos” · „Alle %d“ / “All %d” · „Dein Startbild ist da“ / “Your first photo is in” · „Hier kommt dieselbe Stelle daneben.“ / “The same spot goes here next.” · „Mild waschen“ / “Wash gently”

## 3. Ergebnis: Sources/Views/HairResultView.swift (CheckDetailView.swift ebenso)
- Oben `SeamView` 400 hoch bis unter die Statusleiste, Schließen rechts oben. Urteil 29/34, ein Satz, drei Bereichs-Felder 72 hoch, Radius 12, Wahl mit 2 pt Ring; Tipp wechselt das große Bild.
- „Muster, Kopfhaut, Pflege“ springt zu den Einzelheiten (Findings, care, Hinweise), die darunter im Rollbereich bleiben. Mit `seeDoctor` steht DoctorNote direkt unter dem Satz.
- Erster Check: ein Foto ohne Naht. Fehlt ein Bereich, Feld grau mit „nicht fotografiert“.
- Texte: „Dieselbe Stelle, vier Wochen auseinander.“ / “Same spot, four weeks apart.” (Wochen aus HairMath.weeksBetween) · „Schätzung aus Fotos, keine Diagnose.“ / “An estimate from photos, not a diagnosis.”
- **Fehler in der Rechnung, zuerst beheben:** `HairMath.verdict` (HairPlan.swift) mittelt alle Bereiche. Fällt nur der Ansatz um 3 Punkte und bleiben die anderen gleich, ist der Schnitt 1,0, unter 1,5, und die App sagt „Kein Unterschied erkennbar“. Mit der Naht sieht man den Widerspruch sofort. Urteil je Bereich bilden, stärkste Veränderung nennen: „Ansatz etwas lichter“ / “Hairline slightly thinner”. Dazu Test. Ändert das Produktverhalten, vorher absprechen.

## 4. Kamera
- Links steht das letzte Foto deckend, rechts läuft das Kamerabild, Naht in der Mitte. `AppRecipe.referenceImages` kann Bilder mit durchsichtiger rechter Hälfte liefern.
- Der Kern zeigt Vorlagen mit 35 % Deckkraft (PhotoCore/Capture/CaptureView.swift, um Zeile 68). **Kern-Wunsch:** `ScanFlowConfig.referenceOpacity` (Standard 0,35), hier 1. Bis dahin halbe Vorlage mit 35 %.
- „Vorlage ausblenden“ aus dem Kern bleibt, im Bild nicht gezeichnet. Datenschutz-Satz am Auslöser bleibt Pflicht, im Bild nicht gezeichnet.
- Erster Check: gezeichneter Umriss wie bisher.
- Texte: „Bring beide Hälften zusammen“ / “Line up both halves” · „Ansatz, Foto 1 von 3“ / “Hairline, photo 1 of 3”

## 5. Vergleich: Sources/Views/TimelineScreen.swift
- Erste Seite: Zeilen = Bereiche, Spalten = letzte 3 Checks (ältere durch Wischen), je 113 hoch. Tipp auf ein Bild öffnet CheckDetailView.
- „Zwei Checks vergleichen“ öffnet `SeamView` 600 hoch (Bild z2) mit ältestem und neuestem Paar aus `comparePair`, Datum als Menü. Überblenden entfällt, „Nebeneinander“ bleibt als Umschalter im Menü der Seite und ist bei größter Schrift Standard.
- Änderung mit „Eintragen“. Ältere Fotos und Termine darunter im Rollbereich. PlanDots durch `StripBand` ersetzen.
- Texte: „Kein Unterschied in %@ Wochen“ / “No difference in %@ weeks” (Zahl bis zwölf als Wort) · „Zwei Checks vergleichen“ / “Compare two checks” · „Eintragen“ / “Add”

## 6. Bezahlseite: Sources/Recipe.swift, HaarbildApp.swift (paywallHero)
- `paywallHero` = `StripBand` mit allen Terminen aus `currentDates`, 212 hoch, eigene Fotos. Ohne eigenen Check: Beispielbilder und das Wort „Beispiel“.
- Titel aus der echten Zahl offener Termine. Kommt jemand über „Ich“ und hat noch Gratis-Checks, Text „Noch %d Gratis-Checks“.
- Preise aus StoreKit, Bild zeigt die Vorschläge aus APP.md. Pflichtsätze kommen aus dem Kern (`paywall.fine.trialDate`).
- Texte: „Noch %@ Checks bis %@“ / “%@ more checks until %@” · „Deine drei Gratis-Checks sind gemacht. Mit dem Abo füllst du die leeren Plätze, für alle drei Bereiche.“ / “Your three free checks are done. A subscription fills the empty spaces, for all three areas.” · „Verlauf und Vergleich bleiben gratis.“ / “History and comparison stay free.”

## 7. Einstieg und Plan: HaarbildApp.swift (onboardingHero), PlanRevealView.swift
- `onboardingHero` = `SeamView` Wirbel, 500 hoch, „Früher“ und „Heute“, nicht ziehbar. PlanReveal: `StripBand` mit 7 leeren Plätzen.
- Text: „Zwei Fotos derselben Stelle, eine Naht. Laufen die Haare durch, ist kein Unterschied zu sehen.“ / “Two photos of the same spot, one seam. If the hair runs straight through, there is no visible difference.”
- Der volle Satz zu Fotos **und Angaben** an den KI-Dienst steht weiter auf der Zustimmungs-Seite.

## 8. Ich: Sources/Views/ProfileScreen.swift
- Kopf „Dein halbes Jahr“, „3 von 7 Checks, bis 14. April“, `StripBand` Wirbel 120 hoch, darunter eine Liste mit 52er Zeilen ohne Kästen. Routine und Datenschutz auf Unterseiten. „Dein Stand“ bleibt, in der Pflege-Unterseite.
- Texte: „Dein halbes Jahr“ / “Your six months” · „%d von %d Checks, bis %@“ / “%d of %d checks, until %@”

## 9. Aufräumen und Beispiele
- Haarfeld.swift, HaarfeldPlaces.swift, tools/haarfeld.py und zugehörige Tests entfernen, wenn 2 bis 8 fertig sind. HairMark bleibt im Symbol und Widget, in der Leiste entfällt es.
- ScreenshotSupport.swift: drittes Foto je Bereich für den 25. November, sonst sind zwei Streifen identisch. `demo.summary` sagt „Oberkopf und Wirbel wirken dicht“, die Stufe ist „mittel“: Text auf „wirken gleichmäßig“ ändern.
- Alle Beispielfotos durch echte ersetzen (Liste in MEISTER.md).
