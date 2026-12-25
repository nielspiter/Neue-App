# Restlos: Bauplan, nach Wirkung sortiert
Maße in pt bei 393 Breite. Alle Pfade unter `Apps/Restlos/Sources/`. Texte: de / en. Weitere Sprachen der App folgen.

## 1. `Views/Kante.swift` (neu): die Bausteine
- `KantenZeile(name, tage, stufe)`: Brett 4 hoch von links bis zur Kante x = Breite − 109. Wort 27 Semibold, Grundlinie auf dem Brett, Unterlängen laufen davor.
- Abstand Wortende zur Kante nach Tagen 1…14: 56, 72, 84, 92, 99, 104, 110, 116, 122, 128, 134, 140, 146, 152; darüber 152. Passt das Wort nicht (links mindestens 20 frei): erst Schrift bis 80 %, dann Abstand verkleinern, zuletzt zwei Zeilen. Die Tage stehen immer als Text daneben (15, 10 vor der Kante).
- `KippWort`: heute oder überfällig, 41 groß, 95 Überstand, 8 Grad im Uhrzeigersinn um die Brettkante. Zweifarbig: dasselbe Wort zweimal, je mit `.clipShape` links Textfarbe, rechts Weiß; das zweite `accessibilityHidden`.
- Nur das erste fällige Wort kippt groß. Weitere heutige kippen in 27, überfällige ebenso mit „drüber“ statt „heute“.
- `RezeptBrett`: schwarz, volle Breite, 12 (Haupt) oder 6 hoch.
- `HohlWort`: Kontur 1,6 über `strokeText` (UIKit-Label mit `.strokeWidth`), ab 34 groß; bei „Kontrast erhöhen“ gefüllt mit Zusatz „fehlt“.
- VoiceOver je Zeile: „Feta, noch 1 Tag, geschätzt“, Aktionen Gegessen, Weggeworfen, 2 Tage länger.
- Statusleiste liegt über der Kante: Rot ist dort 109 breit, damit die Zeichen ganz darauf stehen. Bei schmalem Rot (28, 44, 56) kann iOS sie nicht zweifarbig zeichnen: dort beginnt das Rot unter der Statusleiste (y 54), so gezeichnet.

## 2. `Recipe.swift`
Akzent #DE1B2C nur für Fälliges, Hauptknopf schwarz, `fontDesign: .default`, Grund weiß ohne Tönung, Leiste fest mit vier Reitern statt schwebend. `Assets.xcassets/AccentColor` angleichen. App-Symbol: weiß, rechte Kante rot, ein kippendes schwarzes „R“, in Rot weiß.

## 3. `Views/HomeView.swift` + `Views/PantryView.swift` → eine Seite „Kühlschrank“ (02, 09, 10)
- Titel 32 „Was zuerst weg muss“ / „What needs to go first“. Rot 109 breit, volle Höhe bis zur Leiste. Erstes Brett y 216, dann +62, danach je 58.
- Unter der Liste, 14: „Tippe an, was weg ist. Tage geschätzt, die Packung gilt.“ / “Tap what's gone. Days are estimates; the package date counts.”
- Unten: gespeichertes, nicht gekochtes Rezept, das die fälligste Zutat nutzt (`Pantry.matches`): Name 19, „20 Min, alles da“ / “20 min, you have everything”. Knöpfe „Foto“ 110 breit und „Jetzt kochen“ / “Cook now”.
- Gibt es kein passendes Rezept: ein Knopf „Kühlschrank fotografieren“ / “Take a fridge photo”.
- Mehr als 7 Sachen: Liste rollt, Fuß bleibt stehen, Linie darüber nur beim Rollen. Leer: ein leeres Brett und derselbe Knopf.
- „+“ für Handeintrag ans Ende der Liste als Zeile „Etwas ergänzen“ / “Add something”.
- Fleisch und Fisch: unter dem Wort die vorhandene Warnung `pantry.meatWarn`. Den Text zu „mindestens haltbar“ und „zu verbrauchen bis“ in Seite 13 behalten.
- Ab `accessibility1`: Rot 44, Wort links, Tage darunter, Kippen 7 Grad; am größten Wert Wort 58, Text 53, Knopf 84 hoch. „Foto“ und Rezeptname stehen dann am Listenende.

## 4. `Views/FridgeResultView.swift` in zwei Schritte teilen (03, 04)
- Schritt 1 „7 Sachen erkannt. Stimmt das?“ / “Found 7 things. Is that right?” Zeilen 54, Haken links, Tage rechts, Rot 28. Unsicher: Fragezeichen am Wort und „Nur vermutet. Stimmt es nicht, abwählen.“ / “Just a guess. Untick it if it's wrong.” Knopf „7 in den Kühlschrank“ / “Put 7 in the fridge” ruft `addToPantry`.
- Wurde etwas geändert und `scan.canReanalyze`: danach `reanalyze`, sonst direkt Schritt 2.
- Schritt 2 „Das rettet den Reis“ / “This saves the rice”; der Name darin ist der Zutatname, bei mehr als 12 Zeichen „Das rettet, was heute weg muss“ / “This saves what's due today”.
- Rezepte nach fälligster Zutat sortieren, dann alles da vor „fehlt“. Wort über dem Brett = genutzte Zutaten mit höchstens 2 Tagen; gibt es keine: Brett ohne Wort, kein Rot.
- Schutz bleibt: Rezepte gegen Ernährung oder Allergie ausblenden und zählen, Hinweise bei abgewählten Zutaten.

## 5. `Views/RecipeDetailView.swift` (05, 06)
- Kochmodus: ein Schritt je Seite, 42 Semibold, darunter „3 Min starten“ / “Start 3 min”, „Danach“ / “Next”, Knopf „Erledigt, weiter“ / “Done, next”. Rot = 109 × (offene Schritte ÷ alle), wenn eine fällige Zutat gerettet wird; bei Schritt 4 von 5 also 2 offen = 44. Zurück durch Wischen nach rechts.
- Vor dem Kochen die Übersicht behalten: Zutaten schwarz (da) oder hohl (fehlt), „Auf die Einkaufsliste“, Portionen, kcal-Spanne, Grundzutaten-Hinweis.
- Schluss: „Restlos gegessen“ / “All gone” 74, schwarzes Brett 12, Satz mit den Zutaten, „Als Nächstes: Feta, noch 1 Tag“. Konfetti entfällt.

## 6. `Views/OtherViews.swift`: Bilanz (07)
- Titel „6 gegessen, 1 weggeworfen“ / “6 eaten, 1 thrown away”, nur laufende Woche: `Pantry.balance` um denselben Wochenfilter wie `valueUsedThisWeek` ergänzen, Test dazu.
- Breite des Rots = Anteil weggeworfen × Bildschirmbreite (1 von 7 = 56), höchstens 40 %; bei 0 kein Rot. Weggeworfenes steht darin senkrecht, bis 40 groß, höchstens zwei Wörter, sonst „+3“.
- Gegessenes gestapelt, neuestes oben, 43 groß; ab 8 Einträgen rollen.
- Darunter „Reste-Gerichte 2 von 3“ und „Abzeichen 3 von 7“ als Zeilen.

## 7. `Recipe.swift` `paywall` + Bezahlseite (08)
„Jeden Abend wissen, was weg muss“ / “Know every evening what needs to go”. Beispiel: kippendes Wort über dem schwarzen Brett „Gebratener Reis mit Ei, 20 Min“ / “Egg fried rice, 20 min”. Nutzen: „Unbegrenzt Fotos vom Kühlschrank, jedes mit drei passenden Rezepten.“ Gratis-Zeile, zwei Preise mit Zeitraum, Abbuchungstag und Kündigung direkt unter dem Knopf. Preise und Datum aus StoreKit. Braucht im Kern (`PaywallView`) einen Platz für ein eigenes Kopfbild.

## 8. Einkauf, Rezepte, Zutat, Ich (11 bis 14)
- Einkauf wird eigener Reiter: „Fehlt noch“ / “Still missing”, hohles Wort 50, beim Abhaken füllt es sich. Teilen oben rechts, „Etwas aufschreiben“ / “Write something down”.
- Rezepte: Name 38 auf schwarzem Brett, Rot mit „heute“ nur, wenn eine Zutat heute fällig ist. „Gekocht“ darunter.
- Zutat: Wort 92 mit seinem Abstand, „Fällig am …“, 2 Tage länger, Datum, Menge, unten Weggeworfen und Gegessen. Ersetzt die Wischgesten als einzigen Weg; die Gesten dürfen bleiben.
- Ich: „Immer da“ / “Always here” auf Brettern, dann Küche, Erinnerung, Premium, Export, Löschen; darunter Kündigen, Zustimmung zurücknehmen, Rechtliches aus `CoreSettingsView`.

## 9. Einstieg (01) und `Resources/DemoFridge.json`
- „Iss zuerst, was zuerst weg muss.“ / “Eat first what needs to go first.” Kippwort 134 „Reis“ / “Rice”. Datenschutz-Satz: „Foto und Küchenangaben werden dafür gesendet, aber nicht von uns gespeichert. Ohne Konto.“ / “Your photo and kitchen details are sent for this, but we don't store them. No account.” „Alles andere bleibt auf dem iPhone“ wäre falsch: Laut APP.md gehen auch Ernährung, Allergien, Grundvorrat und bald Fälliges mit.
- Demo-Daten und `demo.*`-Texte nach daten.md, „Demo:“ aus den Titeln nehmen (Kennzeichnung über `DemoPill`).
- Tests: Kantenabstand je Tag, zweifarbiges Wort, Wochenbilanz, Rezeptreihenfolge. Fotoläufe in `screenshots.txt` um 03, 04, 05, 06, 13 und größte Schrift ergänzen.
