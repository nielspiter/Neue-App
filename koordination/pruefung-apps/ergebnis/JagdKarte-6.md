# JagdKarte (VentoMap), P1 und P2

Stand: `81b695bc3` auf `claude/jagdkarte-leitbild`, aufgesetzt auf `642ec01d0`. Kern (`Packages/`) unverändert.

| Punkt | Stand | Beleg |
|---|---|---|
| **P1** Wind von heute zu einem früheren Tag | umgesetzt | Ein Wind zählt nur, wenn er höchstens 6 Stunden vor oder nach dem Abschuss liegt, sonst „ohne Windangabe“, von Hand wählbar. Gleiche Regel für Apple Wetter und Handwind. Tests `testWindOfTodayIsNotOfferedForEarlierDays` (gestern, 3. Oktober; neu und beim Bearbeiten), `testOfferLimitIsTheSameBothWays` |
| **P2** 22:00 zu 0:20 | umgesetzt | Der letzte Wert bleibt 24 Stunden nur für Einträge gemerkt, auch nach einem Neustart. Als „Wind jetzt“ zählt er nach Mitternacht nicht. Tests `testNightWindSurvivesMidnightForTheEntry`, `testLatestWindIsForgotten` |
| Tag beim Wind | umgesetzt | Stammt der Wind von einem anderen Tag als der Abschuss, steht der Tag im Stand und im Angebot; neuer Text in 8 Sprachen |
| Zeitumstellung | geprüft | Echte Stunden in beiden Nächten. Test `testEntryWindAcrossDaylightSaving` |
| dazu | umgesetzt | Übernommener Wind fällt weg, wenn das Datum danach nicht mehr passt; selbst gewählter bleibt. Test `testTakenOfferLeavesWithTheDate` (Regel; der Anschluss im Formular nur gelesen) |

## Zu wissen
- **Bis 3 Stunden** steht der Wind bei einem Abschuss von eben gleich da, **3 bis 6 Stunden** nur als Angebot. Um 0:20 steht der Handwind von 22:00 also von selbst da, mit „Stand 20. Dez., 22:00“. Die Nachprüfung hatte dafür ein Angebot vorgeschlagen; hier gilt die Stundenregel des Auftrags.
- Liegt der Handwind desselben Tages über 6 Stunden zurück und gibt es eine Vorhersage für die Stunde, wird diese angeboten, nicht still eingetragen.
- Zwei alte Testzeilen lesen den Angebotstext jetzt mit der Zeit des Abschusses; die Erwartung ist gleich.

## Läufe
- Linux, nur Windregeln und Texte: 37 Tests, 0 Fehler. Zwölf Gegenproben (je eine Regel ausgebaut) lassen alle mindestens einen Test scheitern.
- Übersetzungsprüfung OK, 488 Texte je Sprache.
- **Dieser Stand ist noch nicht auf einem Mac übersetzt**, auch die Ansicht (`Forms.swift`) nicht; dort nur Schreibweise geprüft. Testfunktionen in der App: 153.
- Kein GitHub-Testlauf gestartet. Fotolauf 52184211437 (`85b7268ab`) wartete zuletzt noch. In den bestellten Bildern sollte sich nichts ändern: Der Wind auf 48 ist 4 Stunden alt und bleibt ein Angebot.

## Offen
Lauf auf dem Mac, Fotos einsammeln und ansehen. Kein Bild zeigt den längeren Text mit Tag. Am Gerät: Nachtansitz über Mitternacht, Apple Wetter mit echtem Zugang.
