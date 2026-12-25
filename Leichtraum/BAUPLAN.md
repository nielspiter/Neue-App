# Bauplan, nach Wirkung sortiert
Pfade ab `Apps/Leichtraum/`. Texte de / en.

1. **Lage der Zonen (Voraussetzung).** `proxy/src/recipes/declutter.ts`: Zone um `top, left, width, height` in Prozent des Fotos ergänzen, Anweisung „Zonen überlappen nicht“. `Sources/Models.swift` `Zone`: dieselben Felder, freiwillig, damit alte Räume lesbar bleiben. Fehlt die Lage oder überlappt sie um mehr als 10 %: ganzes Foto zeigen, geschaffte Zonen nur mit Haken nennen. Braucht eine neue Veröffentlichung des Vermittlers und Test an 20 Fotos. Weiter keine neuen Daten an die KI.
2. **`ZonePhoto` neu** in `Sources/Views/Components.swift`, ersetzt `SpacePhoto`: Foto 393:480, zeigt nur Zonen mit offener Aufgabe, `gap` 0 oder 5, volle Breite, kein Radius. Bedienungshilfe: „Kleiderschrank. Geschafft: Oberes Fach, Schrankboden. Offen: Kleiderstange.“ Eine Zone ist geschafft, wenn alle ihre Aufgaben erledigt sind.
3. **Heute** `HomeView.swift`: Titel y 66, Haken y 170, Streifen y 200, Haken, Aufgabe 22 Semibold, Zeitwahl als Menü, Knopf 14 über der Leiste. `dayHeader`, `GrowingSteps`, `statsRow`, `SpaceTile` entfallen. Sind mehrere Zonen offen, stehen sie alle im Bild und der Titel nennt die aktuelle.
   - `home.left.one` „Nur noch: %@“ / “Only left: %@” (Beispiel „Nur noch die Kleiderstange“ geht nur ohne Artikel sicher), `home.now` „Jetzt: %@“ / “Now: %@”
   - `home.limit` „Ich habe höchstens“ / “I have at most”, `home.start` „%d Minuten starten“ / “Start %d minutes”, groß „%d Min. starten“ / “Start %d min”
4. **Plan** `PlanResultView.swift` `beforeContent`: Foto in Zonen mit Fugen 5, Schild je Zone rechts mit Reihenfolge, Nummer 1 gelb. Darunter erste Aufgabe, Gesamtzeit, `hiddenNote`. Dinge und weitere Aufgaben folgen beim Rollen. Schließen = später.
   - `result.begin` „Fang hier an: %@“ / “Start here: %@”, `result.total` „Alles zusammen dauert höchstens %d Minuten.“ / “All of it takes %d minutes at most.”
5. **Block** `FocusTimerView.swift`: Streifen der Zone, Uhr 112 Light, Schritte, „Pause“ und „Geschafft“ / “Pause”, “Done”. Ring, Konfetti entfallen. Vor dem Start bleiben „starten“ und „Schon erledigt“.
6. **Bezahlseite** `Recipe.swift` `paywall`: Beispiel = letzter fertiger Raum des Nutzers, sonst Schreibtisch mit dem Wort „Beispiel“ / “Example”. Preise, Testtage und Datum immer aus StoreKit. Braucht im Kern eine freie Bildfläche; sonst eigene Ansicht in der App.
   - `paywall.example` „%@: %d Aufgaben, %d Minuten“ / “%@: %d tasks, %d minutes”
   - `paywall.sub` „Premium macht aus beliebig vielen Fotos einen Plan. Gratis hast du noch %d.“ / “Premium turns any number of photos into a plan. You have %d free left.”
7. **Räume** `SpacesView.swift`: zwei Spalten zu 195,5, Fuge 2, darunter „Noch offen“ / “Still open” mit unentschiedenen Dingen und solchen, die noch verkauft oder gespendet werden. Die Raumseite behält Umbenennen, eigene Aufgabe, Reihenfolge, Löschen.
8. **Stapel** neue `DecisionView` statt `ItemDecisionRow`: ein Ding je Seite, Frage groß, vier Zeilen zu 62, Vorschlag mit Grund. „nicht sicher erkannt“ / “not sure” steht neben dem Namen. Tippen entscheidet und geht weiter, Rückgängig 5 s.
9. **Nachher** `BeforeAfterSlider`: volle Breite, 393:480, Teiler startet bei 33 %. Danach höchstens zwei Sätze aus `changes`.
10. **Losgelassen, Ich** `OtherViews.swift`: Namen 26 Regular mit Ziel rechts; Teilen über alle Räume (`ExportText` erweitern). Ich: Nachher-Streifen, ohne Nachher-Foto kein Bild. `leaving.title` „Das ist weg“ / “This is gone”. „Zeit pro Block“ öffnet die Wahl direkt.
11. **Einstieg** `Recipe.swift` `q.welcome`: „Was geschafft ist, verschwindet.“ / “What’s done disappears.” Text wie im Bild. Danach unverändert Ziel, Zeit, Zustimmung vor dem ersten Foto.
12. **Thema** `Recipe.swift`: Akzent F6EE2B, Schrift darauf 14151A, `fontDesign .default`, `headingWeight .regular`, Knopf Kapsel, `shell` feste Leiste statt schwebend.
13. **Beispiel** `DemoPlan.json`, `ScreenshotSeed.swift`: nach `daten.md`; Schreibtisch bekommt eigene Dinge (heute eine Kopie des Schranks, deshalb Widersprüche). Bilder aus `quelle/foto`.
14. **Größte Schrift**: Titel ohne Haken darunter, Streifen 0,53 der Fotohöhe, Knopf 88 fest, Inhalt rollt darunter mit Verlauf 36.
