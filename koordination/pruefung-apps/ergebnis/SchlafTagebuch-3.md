# SchlafTagebuch (Tintono) – Bau Lauf 3, 28.12.
Zweig `claude/schlaf-leitbild`. Vorher `9dadd9c94`, jetzt `5f4ac040b2de420b0c25b9b2b875d511514ea033`. Kern, Proxy und gemeinsame Skripte unverändert. Pfade ab `Apps/SchlafTagebuch/`.

## Stand der Prüfung
- GitHub, Prüfzweig `claude/pruef-schlaf2`, Stand `4be5cd09db68dc6a488a9781f6e1420d11ee8dda` (App-Code wie oben): Prüflauf (Bau, Tests) **52260138139**, voller Fotosatz **52260144702**. Beide laufen noch. **Die Oberfläche ist bisher auf keinem Mac übersetzt, kein Foto angesehen.** Alle Maße unten sind gerechnet, nicht gemessen.
- Linux: 30 Tests aus `FunktionTests.swift` mit nachgebauter Datenbank und nachgebautem Wecker, 0 Fehler. Darunter sind 7 der 11 neuen; die anderen 4 laufen nur auf dem Mac.
- `check_strings.py`: „Übersetzungen OK“. Die neuen Texte in 7 Sprachen hat kein Muttersprachler gelesen.
- Läufe 52259905242 und 52259905952 (von mir) abgebrochen: vorsorgliche Korrektur an einer Stelle, die nicht übersetzt hätte werden können.

## Gestaltung
| Punkt | Änderung | Test |
|---|---|---|
| E1 | Horizont 74 pt höher (kleine iPhones 52). „Bettzeit merken“ kräftig, volle Breite, 52 pt, 20 pt unter dem Horizont. Sonne gleich groß. Beim Tipp sinkt der Horizont auf den alten Platz, 02-nacht bleibt | `testSetHorizonLeavesRoomForTheMainButton` |
| E2 | Bei Überschneidung oder zu langer Nacht ist Speichern gesperrt. Warnung und „Vorhandenen Eintrag öffnen“ stehen unter den Zeitfeldern, die Seite rollt hin. Neue Zeiten werden sofort geprüft | `testMorningEntryLocksWhileTheTimesClash`; Hinrollen ohne Test |
| E3 | Blasse Sonnenkontur statt des grauen Satzes. Bei offenen Zeiten Sonne 104 statt 252 pt breit. „Schlecht“ und die Stufe darüber zeigen dort kein Wort in der Sonne, es steht in der Leiste | wie E2 (Maße) |
| E4 | Sieben Sonnen zuerst, dann eine Aussage, dann eine Zeile Vergleich. 30 Tage: zweiter Block heißt nur „Vor oder nach Mitternacht“ | `testWeekProofIsOneLine`; Reihenfolge ohne Test |
| E5 | Linie durchgehend; fehlender Tag mit Zahl und offenem Kreis, Tipp öffnet das Nachtragen für diesen Tag oder den Eintrag, dem noch eine Zeit fehlt | `testProtocolPictureShowsTheNightsOfThePDF`, `testMissingDayOpensTheRightEntry` |
| E6 | „Klingelt trotzdem“, „Kaum zu hören“, „Klingelt nicht“, je Fall eine Zeile. Alle acht Fälle in jeder Erlaubnislage da, keiner doppelt | `testFactsPromiseOnlyWhatTheBackupCanDo` |

## Kleine Punkte der Nachprüfung
| Punkt | Änderung | Test |
|---|---|---|
| Unterbrochene Nacht | Stellt man den kürzeren Teil auf Nacht um, zählt der andere weiter, wenn höchstens 2 Std. dazwischen liegen. Das PDF nennt, was nicht mitgezählt ist | `testInterruptedNightKeepsBothPartsWhenOneIsSwitched`, `testProtocolSaysWhatIsLeftOut` |
| Eingenickt am Abend | Verdeckt im Kalender die Nacht desselben Tages nicht mehr | `testCalendarShowsTheNightAndNotTheEveningNap` |
| Abend-Notiz | Wandert vom Einnicken zur Nacht, sobald diese endet | `testNotesMoveFromTheEveningNapToTheNight` |
| Kurzer Wecker nachts | Zwischen 0 und 5 Uhr an zwei Tagen gleich gestellt: wird die gewohnte Zeit | `testShortNightAlarmBecomesTheHabitOnTheSecondDay` |
| Ortsnamen | In der Sprache der App: „Wien“ | `testPlacesAreNamedInTheLanguageOfTheApp` |
| Speicher voll, Nacht abbrechen | Die Weckzeit wird aus der stehen gebliebenen Nacht genommen | `testCancelledNightNeverRingsAgainEvenIfDeletingFails` |

## Entscheidungen
- E5: Einzeln stehen bis zu zwei fehlende Tage hintereinander (bei mehr als 20 Plätzen nur einer). Eine längere Pause ist ein Platz mit „…“ und nicht antippbar; das Tagebuch kann dort weiter nachtragen.
- Zwei Teile einer unterbrochenen Nacht werden nicht von selbst zusammengerechnet, nur nach dem Umstellen.
- E6: Aus „nach einem Update“ wurde in fr, es, it, pt, pl nur „nach Neustart“, damit die Zeile kurz bleibt.
- Siesta ab zwei Stunden ohne Nacht: unverändert, laut Nachprüfung hinnehmbar.

## Geänderte alte Tests
- `StellenTests`, Protokollbild: zwei fehlende Tage ergeben jetzt 14 statt 13 Plätze, weil jeder Tag seinen Platz hat. Neu geprüft: welcher Tag es ist, lange Pause.
- `StellenTests` und `FunktionTests`, „So klingelt er“: neue Gruppen; Lautstärke steht unter „Kaum zu hören“ statt „klingelt nicht“, ihr Hinweis unter der Gruppe. Neu: Vollständigkeit aller Fälle.

## Offen
- Ergebnis der beiden Läufe, danach Fotos ansehen: besonders 04-gestellt (fr, pl, kleines iPhone), 06-ueberschneidung, 06-nacht-nachtragen, 13-so-klingelt-er (Länge höchstens 1,3 Bildschirme).
- Bleibt der Speicher bis zum Beenden der App voll, ist auch die entfernte Weckzeit nicht gesichert.
- Name und Anschrift (S12).
