# Bauplan Ketoblick, nach Wirkung sortiert
Maße und Farben: MEISTER.md. Pfade ab `Apps/Ketoblick/`.

| Nr. | Datei, Ansicht | Was |
|---|---|---|
| 1 | neu `Sources/Views/LunchBox.swift` | `LunchBox(meals, budget, size, style: .full/.mini)`, Fachregel als reine Funktion `BoxLayout.columns` mit Tests (Flächen, Reihenfolge, Überlauf, Budget 15 bis 150). Vorlesetext: `blocks.a11y` |
| 2 | `Sources/Recipe.swift` `theme` | Aubergine, Füllung einfarbig, Hintergrund weiß, Überschrift semibold |
| 3 | `TodayView.lightCard`, `macroRow` | Datum, Titel, Dose 353 × 304, Liste, Zeile Eiweiß und Fett, Knöpfe fest über der Leiste. `TrafficLight`, `CarbBlocks`, `StatTile` entfallen |
| 4 | `KetoResultView` | Kopf, `nextStep`, `dayImpact`, `swapCard` werden 03 und 04. Weitere Tausche unter „Andere Tausche“. Rest beim Rollen |
| 5 | `proxy/src/recipes/keto.ts`, `ManualAddSheet` | Etikett EU/US richtig rechnen, Test je Art |
| 6 | `WeekView` | sieben kleine Dosen; Etappen, fünf Wochen und Tagebuch darunter; `JourneyView` wird von hier geöffnet |
| 7 | Bezahlseite | Kern-Bezahlseite mit eigenem Kopfbild (zwei Dosen). Braucht einen Platz für eine App-Ansicht im Kern |
| 8 | `RootView` | Reiter Heute, Verlauf, Ich; kein Mittelknopf. „Ohne Foto“ öffnet Auswahl Beschreiben (zählt als Auswertung) oder selbst eintragen |
| 9 | `ProfileScreen` | Dose mit − und + (5 g je Tipp, Grenzen wie bisher), übrige Zeilen |
| 10 | Fragebogen, erste Seite | 01; Datenschutzsatz `q.welcome.b3` bleibt darunter beim Rollen |
| 11 | `ScreenshotSupport`, `DemoKeto.json` | Daten aus `daten.md`, Fotos Salat, Ei, Curry samt Lizenzzeile |
| 12 | Größte Schrift | Dose 353 × 196, Zahl bleibt 128, Text daneben entfällt und steht darunter; Knopf 72 hoch, 40 pt |

## Neue Texte
| Schlüssel | de | en |
|---|---|---|
| `welcome.title` | Passt das noch in deinen Tag? | Does it still fit your day? |
| `welcome.body` | In deine Dose passen die Kohlenhydrate für einen Tag. Was wenig davon hat, braucht wenig Platz. Ein Foto vor dem Essen zeigt, ob es passt. | Your box holds one day of carbs. Food with few carbs takes little room. A photo before you eat shows whether it fits. |
| `box.room` | Heute ist noch Platz | There is still room today |
| `box.room.short` | Noch Platz | Still room |
| `box.empty` | Die Dose ist leer | Your box is empty |
| `box.over` | Mehr als geplant | More than planned |
| `box.free` | g Netto-Kohlenhydrate frei | g net carbs left |
| `box.free.short` | g netto frei | g net left |
| `box.estimated` | geschätzt %@ bis %@ | estimated %@ to %@ |
| `box.overBy` | g drüber | g over |
| `box.tomorrow` | Morgen ist die Dose wieder leer. | Tomorrow your box is empty again. |
| `scan.food` | Essen fotografieren | Photograph food |
| `add.noPhoto` | Ohne Foto | Without photo |
| `result.no` | Das passt nicht rein | This doesn't fit |
| `result.yes` | Jetzt passt es | Now it fits |
| `result.yes.sure` | Auch am oberen Ende der Schätzung. | Even at the high end of the estimate. |
| `result.yes.maybe` | Passt wahrscheinlich | Probably fits |
| `result.swapFits` | Mit %@ statt %@ passt es | It fits with %@ instead of %@ |
| `result.swapDo` | Tauschen | Swap |
| `result.asIs` | So eintragen | Log as is |
| `result.with` | mit %@ gerechnet | calculated with %@ |
| `result.undo` | Tausch zurücknehmen | Undo swap |
| `portion.*` | Halb, Normal, Anderthalb | Half, Normal, One and a half |
| `week.fit` | %d von %d Tagen | %d of %d days |
| `week.fit.sub` | passten in die Dose | fit in your box |
| `paywall.title` | Vorher wissen, ob es passt | Know before you eat |
| `paywall.what` | Mahlzeiten unbegrenzt fotografieren oder beschreiben, mit Tausch-Ideen. | Photograph or describe unlimited meals, with swap ideas. |
| `paywall.free` | Gratis bleiben Eintragen ohne Foto und Verlauf. | Logging without a photo and your history stay free. |

Deutsche Tauschnamen aus der KI können sperrig sein („Halloumi, gegrillt“). Der Prompt soll zusätzlich `swap_short` liefern, höchstens zwei Wörter ohne Komma; fehlt es, gilt `swap_to`.
