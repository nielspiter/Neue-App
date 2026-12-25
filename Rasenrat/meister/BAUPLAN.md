# Bauplan Rasenrat, nach Wirkung sortiert
Kern nicht ändern. Maße in pt bei 393 Breite. Vorlage für alle Zeichnungen: quelle/gras.js (Funktionen stueck, maeher, feld, quer, saat, kante).

1. **Zeichnung** neu `Sources/Views/Bahn.swift`: `LaneView` (Fortschritt 0…1, senkrecht/waagerecht), `YearField` (12 Bahnen, jetzige 72 breit, Lücke 1,5), `MowerShape`, `SeedField`, `SeasonEdge`. Halme mit festem Zufallswert; ruhende Bahn einmal als Bild rechnen und je Größe, Hell/Dunkel zwischenspeichern, nur 60 pt um den Mäher live zeichnen. Kurz: 8 lang, 1,6 breit. Hoch: 12 bis 27 lang, 2,1 breit. Für VoiceOver ein Element: „September, 1 von 3 Schritten gemacht“.
2. **Hauptseite** `LawnHomeView.swift`: Bahn 128 breit am linken Rand von oben bis y 666, Textspalte ab x 156. Monat 34/40. Je Schritt: gemacht (Haken, Datum), jetzt (22 semibold, Menge 72 light, Knopf „Erledigt“ 48 hoch), danach. Mäher auf Höhe des jetzigen Schritts. Zeile mit Foto 48 zur Stelle. Knopf „Rasen fotografieren“ 54 hoch, 16 über der Leiste. Verlauf, Tagebuch und Merkmal-Punkte ziehen in Kalender bzw. Stelle um.
   Grenzfälle: Monat ohne Schritt „Diesen Monat hat dein Rasen Pause.“, Bahn ganz gemäht, Mäher am Ende. Kein Befund: gleiche Seite, Fotozeile entfällt. Mehr als drei Schritte: Seite rollt, Bahn wächst mit.
   Ab Bedienungshilfen-Größen: Bahn waagerecht 120 hoch oben, Text volle Breite, „Rasen fotografieren“ wird „Fotografieren“.
3. **Schritt-Seite** neu `Sources/Views/StepView.swift`, ersetzt `MainStepCard` und für Mengen `CalculatorView`: Saatbahn y 120 bis 296, Titel 34, Menge 84 light, Minus/Plus 44, Richtwert-Hinweis (Pflicht), Arbeitsschritte aus `care.<id>.d`, Knopf „… erledigt“. Warntext `calc.warn.*` ersetzt den Hinweis über dem Grenzwert. Rechner aus dem Kalender weiter erreichbar halten (Dünger, Neuansaat, Kalk, Wasser ohne Schritt).
4. **Ergebnis** `CheckResultView.swift`: Foto 286 hoch randlos, Befund 34/40, wahrscheinlichste Ursache mit Probe, Zeile zu weiteren Ursachen (dort auch die vier Merkmale, „Am Foto nicht zu klären“, Unkräuter, Stelle ändern), Bahn 92, Schritt mit g je m². Hinweis `result.estimate` am Ende der Seite behalten. Liegt der Schritt nicht im laufenden Monat, „Im April nachsäen“ statt „Jetzt“.
5. **Kalender** `CareCalendarView.swift`: Ring und Monatskacheln durch `YearField` 353 × 292 ersetzen, Monatsbuchstaben 12 pt; jede Bahn antippbar und mit VoiceOver-Namen (Tippfläche volle Höhe, zusätzlich die Monatszeilen darunter). Knopf „Arbeit eintragen“ öffnet `DiaryEntrySheet`. `calendar.source` unten behalten.
6. **Grundstil** `Recipe.swift`: fontDesign .default, headingWeight .semibold, backdrop weiß, Pillenknopf #14171A, Akzent #4F9120, dunkel #9ACF5B; Moosgrün, Stroh-Gold und Serifen raus. Leiste: Mittelknopf ausblenden (`hidesDockScan` lässt dessen Platz frei, deshalb klassische Leiste mit `hidesScanButtonOn` für alle Bereiche prüfen). Auswahlblatt Rasen/Unkraut entfällt, die Knöpfe sind eindeutig; Hinweis `mode.privacy` muss an die Zustimmungs-Seite.
7. **Bezahlseite**: `PaywallContent` kann laut Kern nur Überschrift, Vorteile und Zeichen. Erst die vorhandenen Ausführungen auf Platz für eine eigene Ansicht prüfen, sonst Kern-Wunsch. Datum, Preis und Monatswert immer rechnen, nie fest eintragen.
8. **Unkraut** `WeedsView.swift`: Foto 128 hoch, Name, erste Lösung, `SeasonEdge` 40 hoch. Monate aus `CareCalendar`: von Hand = weeds_dig, Düngen = feed_*. Ohne passende Aufgabe keine Zeitleiste. Hinweis `weeds.nochem` am Ende behalten.
9. **Ich** `ProfileScreen.swift`: Feld 150 hoch, Maßlinie, Fläche mit Minus/Plus, darunter Zeilen; Boden, Mäher, Sicherung, Abo verwalten und Rechtliches weiter unten auf derselben Seite. Abzeichen entfallen auf der ersten Ansicht.
10. **Einstieg** `Recipe.swift` / `LawnPlanView.swift`: Feld 458 hoch randlos, darunter Monatsbuchstaben. Eigenes Bild im ersten Fragebogenschritt braucht eine Kern-Prüfung; sonst in `LawnPlanView`.

## Beim Lesen gefundene Fehler
- `CareMark` zählt je Jahr: Wer im April nachsät und abhakt, sieht Nachsäen im September als erledigt. Für Schritte mit zwei Zeitfenstern je Zeitfenster zählen.
- `MainStepCard` nennt Monate mit Lücke als Spanne: Nachsäen [4, 5, 9] wird „April – September“. Richtig: „April, Mai und September“.
- Demodaten (`ScreenshotSupport`) haben keine Fotos; Befund „Dichter Rasen“ passt nicht zu Moos und kahler Erde. Auf daten.md umstellen, sobald Fotos da sind.

## Neue Texte de / en
| Deutsch | Englisch |
|---|---|
| Dein Rasenjahr, Bahn für Bahn | Your lawn year, stripe by stripe |
| Jede Bahn ist ein Monat. Rasenrat sagt dir, was dran ist und wie viel du brauchst. | Each stripe is a month. Rasenrat tells you what to do now and how much you need. |
| Ohne Gift und ohne Produktwerbung. | No weedkiller, no product ads. |
| Jetzt nachsäen | Overseed now |
| 20 g je m² auf 150 m² | 20 g per m² over 150 m² |
| Danach Herbstdünger | Next: autumn feed |
| gemacht am %@ | done on %@ |
| Rasen fotografieren / Fotografieren | Photograph lawn / Take photo |
| Nachsäen erledigt | Overseeding done |
| Üblicher Richtwert ohne geprüfte Quelle. Steht auf deiner Packung etwas anderes, stell es hier ein. | Common guideline, source not verified. If your pack says otherwise, set it here. |
| Zwei weitere Ursachen prüfen | Check two other causes |
| So geht’s | Show me how |
| Rasenjahr %@ / %d von %d Schritten gemacht | Lawn year %@ / %d of %d steps done |
| Arbeit eintragen | Log work |
| Jede Stelle prüfen, so oft du willst | Check any spot, as often as you like |
| Kalender, Mengen und Nachfotos bleiben gratis. | Calendar, amounts and follow-up photos stay free. |
| Hohes Gras zeigt die beste Zeit. | Tall grass marks the best time. |
| Unkraut fotografieren | Photograph a weed |
| Ergibt %@ Saat oder %@ Dünger | Makes %@ of seed or %@ of feed |
