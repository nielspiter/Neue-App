# Bauplan Formwerk, nach Wirkung sortiert
Pfade unter Apps/Formwerk/. Daten: daten.md. Maße in pt bei 393 × 852. H = Körperhöhe, Mitte = Körperachse, Scheitel = y von Körperhöhe 0.
Neue Texte sind hier de/en; die übrigen sechs Sprachen ergänzt der Bau. Der Kern bleibt unberührt.

## 1. Baustein `GapFigure` (Sources/Views/Contour.swift)
Ersetzt `ContourStack` überall. Eingaben: `first`, `newest: BodyOutline`, `height`, `axisX`, `crownY`, `lineWidth`.
Reihenfolge: Körperfläche füllen; Spalt = beide Pfade in EINEM Path mit `eoFill`, #3D3DF5; erste Linie 1,4 grau; neueste Linie schwarz.
Strichstärke: H ab 2400: 3,4 · 1400–1800: 2,6–3 · 1180: 2,4 · 880: 2,1 · 560: 1,8 (dünner, damit der Spalt sichtbar bleibt). Ausblenden oben 40, unten 90 mit Verlaufsmaske.
Wichtig: Die Arme schwanken von Foto zu Foto. Den Spalt nur an Schulter (0,16–0,34 H, Außenseite) und Rumpf (0,26–0,52 H, Innenseite) füllen, sonst wird Armhaltung als Veränderung blau. Unter 2 % keine Füllung. Bei `!comparison.isComparable` weder Füllung noch erste Linie. Dafür Tests: Armhaltung verschieden, kein Blau; unter 2 %, kein Blau; Schulter +3 %, Blau außen.
Verglichen wird überall mit dem ältesten Check-in. `CheckInResultView.previous` (letzte Auswertung) bleibt für die Stufen der Muskelgruppen.

## 2. Farben und Knöpfe (Style.swift, Recipe.swift, RootView.swift)
`FormMainButton`: Ink.text auf Grund, Pille 56. `formText`: Ink.text halbfett. Akzent nur noch über `Ink.gap`. Grund Weiß. Kern-Seiten (Fragebogen, Zustimmung) erhalten Ink als `accent` des Themes, `onAccent` für Dunkel prüfen.
Leiste: Start, Vergleich, Verlauf, Ich / Start, Compare, History, Me; Zeichen 24, Text 11, aktiv schwarz.

## 3. Start (HomeView.swift), Bilder 02, 07, 08
Figur: H 1420, Achse x 402, Scheitel y −36, sichtbar y 56–616; linke Körperseite. Titel y 68. Schwerpunkt 1 bei y 300, 2 bei y 430, sonst auf Höhe ihrer Region (Schultern .22, Brust .27, Arme .33, Rumpf .39, Rücken .30). Beine und Gesäß passen nicht in den Ausschnitt: dann Figur mit Scheitel y −560.
Texte höchstens 160 breit, höchstens 2 Übungen je Schwerpunkt.
„Noch %d Tage für %@.“ / “%d days left for %@.” (Einzahl eigener Text) · „Nächstes Foto am %@“ / “Next photo on %@” · „Blau: verändert seit dem %@“ / “Blue: changed since %@”.
Darunter Training mit Kreisen (28, ersetzt Strichliste); bei mehr als 5 Einheiten nur Text. Knöpfe „Einheit erledigt“ / “Workout done” und „Foto“ / “Photo” (104 breit, öffnet die Kamera, Rückfrage nach unter 3 Tagen bleibt). „Letzten Eintrag zurücknehmen“ erscheint nach dem Abhaken anstelle der Zeile „2 von 4“.
Zustände: fällig: „Heute ist dein nächstes Foto.“ / “Your next photo is today.”, Hauptknopf „Foto machen“, Training als stiller Knopf. Ohne Foto: gestrichelte Vorlage, „Hier entsteht deine erste Linie.“ / “Your first line starts here.” Ein Foto: Linie ohne Blau, ohne Blau-Satz. Ohne Schwerpunkt: „Noch 12 Tage bis zum nächsten Foto.“ / “12 days until your next photo.” Hinweis „ersetzt keine ärztliche Beratung“ rollbar unter dem Training.
Bedienungshilfen-Schrift: Titel 53/60, Figur 280 hoch (H 1760, nur Schulter), danach Schwerpunkte, Training, Foto-Knopf rollend. Unten fest: Einheit erledigt, höchstens 33 pt, Auslauf 32 pt.

## 4. Ergebnis (CheckInResultView.swift), Bild 04
Rechte Schulter: H 2480, Achse x −14, Scheitel y −276, sichtbar y 54–486. „+3 %“ 92 Light bei y 236, darunter 20 halbfett. Zeilen je 46 ab y 486.
„Deine Schultern sind breiter.“ / “Your shoulders are broader.” · schmaler: „Deine Schultern sind schmaler.“ / “Your shoulders are narrower.” · unter 2 %: statt Zahl „gleich“, „Deine Schultern sind gleich breit.“ / “Your shoulders are the same width.” · erstes Foto: „Deine erste Linie.“ / “Your first line.” · nicht vergleichbar: Text aus `align.*`.
„Übungen und alle Muskeln“ / “Exercises and all muscles” klappt die vorhandenen Blöcke auf (Muskelgruppen, Schwerpunkte, Gewicht, Erinnerung, Ergänzen). „Verwerfen“ / “Discard” mit vorhandener Rückfrage.

## 5. Verlauf (ProgressScreen.swift, Liste aus CompareView.swift), Bild 05
Schulterstück 0,166–0,335 H, H 1480, je Foto auf seinem Datum; höchste Stelle über dem Punkt. 4,86 pt je Tag, waagerecht rollend, neuestes rechts sichtbar. Abstand mindestens 69, sonst nur jedes zweite Foto beschriften. Achse y 424, Datum 13 halbfett mittig, darunter Wert.
Menü: Schultern, Taille, Körperfett, Muskelgruppen, Gewicht, Taille (Maßband). Taille: Rumpfkante 0,26–0,52 H. Körperfett und Gewicht: dieselbe Achse, Spanne beziehungsweise Punkt senkrecht über dem Datum, Wert unter dem Datum.
Überschrift nur aus Schultern: „Deine Schultern sind 3 % breiter.“ / “Your shoulders are 3% broader.”; bei anderer Messgröße steht deren Name als Überschrift.
Ausgelassener Termin „kein Foto“ / “no photo”, künftiger „geplant“ / “planned”. Rollend darunter: ältere Fotos hinzufügen, Abzeichen (offene erst auf Wunsch), nächste 12 Wochen.

## 6. Vergleich (CompareView.swift), Bild 09
Figur H 880, Scheitel y 118. Maßlinie gepunktet bei .215 und .375, Zahl in der Mitte. Zeitleiste y 632; Datum antippen öffnet die Auswahl (ersetzt Vorher/Nachher-Menüs). Zwischenstand: „Dazwischen gerechnet“ statt Zahlen.
„Zwei Fotos“ und „Schieber“: beide Fotos auf Schulter bis Hüfte (0,12–0,56 H) ausschneiden, gleiche Achse und Höhe, neue Linie und Spalt auf dem rechten Foto. Darunter rollend „Das hat sich verändert“.

## 7. Kamera (CheckInCamera.swift), Bild 03
Sucher 361 × 481 ab y 146, Radius 24. Außerhalb der Linie Schwarz 52 %, innen klar, Linie weiß 3. Das durchscheinende Foto entfällt. Sobald der Selbstauslöser läuft, Abdunklung auf 20 %, damit man sich vom Platz aus sieht.
„Stell dich in deine letzte Linie.“ / “Step into your last line.” Ohne frühere Linie: „Stell dich ganz ins Bild.“ / “Fit your whole body in frame.” Seite und Rücken: vorhandene Hinweise. „Linie ausblenden“ / “Hide line”. `camera.private` steht auf der Übersicht nach dem Foto, vor „Auswerten“.

## 8. Bezahlseite (neue Ansicht im App-Ordner oder Kopf für PaywallView), Bild 06
Zuerst prüfen, ob der Kern einen eigenen Kopf zulässt; sonst eigene Seite mit `core.purchases`. Figur H 560, Achse x 104, Scheitel y 116.
„Nach jedem Foto wissen, was dran ist.“ / “Know what to train after every photo.” Beispiel: letzte Auswertung des Nutzers. Ohne eigene Auswertung Beispiel-Linie und „Gezeichnetes Beispiel“ / “Illustrated example”. Bei „Zahlen ausblenden“ ohne Prozent.
Preise, Zeitraum, Abbuchungstag aus dem Store. Wird Monatlich gewählt: Knopf „Premium starten“, kein Gratis-Text.

## 9. Einstieg und Ich (Recipe.swift, icon_motif.py, ProfileScreen.swift), Bilder 01, 10
WelcomeLines neu zeichnen: H 1180, Schultern bis Taille, mit Spalt. „Sieh, was sich verändert.“ / “See what changes.” · „Blau ist der Unterschied zu deinem ersten Foto.“ / “Blue is the difference from your first photo.” Der Satz steht als echter Text über dem Bild, nicht im Bild.
Ich: Kopf H 700, Achse x 282, Scheitel y 66. „Deine Linie gehört dir.“ / “Your line is yours.” Unterseiten: Ziel, Fragebogen neu beginnen, Trainings-Erinnerung, Export, Löschen, Wiederherstellen und Kündigen. „Alle Daten löschen“ höchstens zwei Tipps entfernt.

## 10. Beispieldaten (ScreenshotSupport.swift, ExampleBody.swift)
Linie aus `arbeit/lib.js` (OUT, IN, bump) übernehmen: weichere Schulter, Unterschied nur an Schulter und Taille, Arme gleich. 25. Nov. ohne KI speichern. Rumpf auf Stufe „noch Potenzial“ (unter 4), Schultern ebenso (unter 4), Beine 7,5; Übungen in der Reihenfolge Seitheben, Schulterdrücken. `Achievements` und Tests, die drei Auswertungen erwarten, prüfen.
