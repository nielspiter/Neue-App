# Änderungsliste (bereit, nicht gebaut): Paket 1 des Videos und Text-Bündel A–C

Stand 10.12.2026. Zeilen beziehen sich auf `700d324a` (TestFlight 137). Gebaut wird erst nach den Läufen für
`claude/gp-0342-schutz` und `claude/gp-0343-buendel2`, als eigener Zweig darauf.

## Paket 1 des Videos: Wortmarke rechts, Wochenleiste ganz oben

Soll (Platz 1 aus `docs/entwuerfe/gainplate-2026-12-09/gpaus.py`, `head_open`): eine Kopfzeile mit „Heute“ und Datum
links, rechts Kalender-Knopf und GainPlate-Zeichen; direkt darunter die Wochenleiste (bzw. der aufgeklappte Monat).

| Nr. | Datei:Zeile | Änderung |
|---|---|---|
| 1 | `Sources/Views/NewTodayView.swift:450-457` (`topBar`) | Reihenfolge: links Titel (aus `dayLineText`, siehe 2), `Spacer`, rechts `calendarToggle` und `Z2HeaderMark()`; Serie (`Z2StreakChip`) bleibt links neben dem Titel bzw. bei `previewHome` wie bisher. Bei Bedienungshilfen-Größen bleibt das Zeichen weg (wie heute). |
| 2 | `Sources/Views/NewTodayView.swift:86-87` und `:496-514` (`dayLine`, `dayLineText`) | Die eigene Datumszeile unter der Leiste entfällt; „Heute, Mittwoch, 9. Dezember“ steht als Titel in der Kopfzeile (bei größter Schrift zweizeilig, `Z2TwoPart`/`Z2XxlStack`). Damit steht die Wochenleiste direkt unter dem Kopf. |
| 3 | `Sources/Views/NewTodayView.swift:396-402` (alter Kopf GP-0293) | Nur Kommentar: gilt nur ohne `Z2TodayHead`. |
| 4 | `Sources/Views/Z2HeaderMark.swift` (Kopfkommentar) | Kommentar „rechts oben“ stimmt dann für den aktiven Kopf. |
| 5 | `Tests/Z2Gp0270CardTargetTests.swift:65` | Prüft den Quelltext „dayLine … if Z2CardBook.isOn() { pendingCards }“ – an die neue Reihenfolge anpassen (Kopf, Leiste, Karten). |
| 6 | `Tests/Z2Gp0298TodayHeadTests.swift:36` | Schlüssel `gp298.dayLine.today` bleibt in Gebrauch (Titel); Test bleibt gültig. Neuer Test: `topBar` enthält `Z2HeaderMark()` nach `Spacer`. |

Schutz: unverändert (die Kopfzeile zeigt keine Zahlen). Vorlesen: Titel bleibt Überschrift (`.isHeader`), Kalender-Knopf
44 pt mit Bezeichnung, Zeichen ohne Vorlesen (Schmuck).

## Text-Bündel A–C

Die vollständigen Schlüssel-Listen mit Vorschlag DE/EN stehen in `text-runde.md` (Abschnitt „Vorbereitete
Korrektur-Bündel“). Zusammenfassung zum Bauen:

| Bündel | Inhalt | Dateien |
|---|---|---|
| A Schutzfall- und Budget-Sprache (15 Schlüssel) | Fortschritts-Legende ohne „bis rot (weit davon weg)“, kein „nicht näher gekommen“; „frei“/„left“ → „noch offen“/„to go“; „Defizit“ in der Bilanz neutral; „gewertet“ → „gezählt“. Code: Farbskala der Legende (`Sources/Views/Z2ProgressRangeCards.swift`), Gewichtsgrenzen in `gp302.weightRange` aus `Units` statt fester kg. | `Resources/de.lproj/Localizable.strings`, `Resources/en.lproj/Localizable.strings`, `Z2ProgressRangeCards.swift`, `Z2Recalculate.swift` (Grenzen-Text) |
| B Begriffe vereinheitlichen (25 Schlüssel) | Sollbereich/target range, Tagesziel/daily target, Tagesbedarf/daily need, Gegessen/Eaten, noch offen/to go, Zunehmen/Gain, eintragen/log, „Nur zur Orientierung“/„For guidance only“ mit „Richtwert“/„guide value“. | beide `Localizable.strings` |
| C Englisch-Feinschliff (24 Schlüssel) | wörtliche Übersetzungen („calculates with maintaining“, „Burned is estimated“, „Since the start“, „Avg“ im Satz), Leerzeichen vor %, „Bilanz heute“ einheitlich, `gp309.report.inRange` mit `%1$d`/`%2$d`. | `en.lproj/Localizable.strings` (eine Formatangabe auch DE) |

Prüfung je Bündel: `scripts/check_strings.py`, Tests, die Schlüssel oder Text prüfen (`grep -rn 'gp30[0-9]\|gp31[0-9]\|gp32[0-9]' Tests`).
