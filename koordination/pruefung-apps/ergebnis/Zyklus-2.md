# Zyklus (Calendula), Lauf 2: M1, M2, K11 bis K15

Grundlage `da338a843`. Neuer Stand `cb213bc59fe14cfc0b74674ce9d05883cfda00eb` auf `claude/zyklus-leitbild`.
Prüfzweig `claude/pruef-zyklus1`: `858744374be1748404a5a969181d38ca172c96c9`.

## Belege
- **Xcode:** kein Ergebnis. Seit Beginn der Nachprüfung hat noch kein Bau mit Xcode stattgefunden. Prüflauf 52193076950 (Übersetzungen und Proxy grün, „App bauen“ wartet) und voller Fotosatz 52193934977 (angelaufen) gehören zu `858744374`. Die überholten Läufe 52190067927 und 52190558616 warteten noch und sind abgebrochen (erzwungen, weil der Baujob den normalen Abbruch übergeht).
- **Linux:** Rechen-, Tagebuch- und Berichtsteil (Datenbank als Liste nachgebildet): 124 Tests, 0 Fehler. `testOpeningTheAppLogsNothing` und 13 ältere Tests laufen dort nicht. Alle Quelldateien und Tests lassen sich syntaktisch lesen; die Ansichten sind damit **nicht** übersetzt.
- **Gegenprobe:** 13 Änderungen einzeln zurückgenommen, jedes Mal schlug mindestens ein passender Test an (M1 vier, M2 fünf, K12, K13, K14, K15 je eine).
- **Texte:** 8 Sprachen, `check_strings.py`: Übersetzungen OK. 7 neue Texte, 3 geänderte; Übersetzungen nicht von Muttersprachlern gegengelesen.

## Je Punkt
| Nr. | Änderung | Test (`NachpruefungTests`) |
|---|---|---|
| M1 | `CycleMath.verdicts`: Vergleich mit den letzten sechs gezählten Zyklen davor; zwei lange unter drei aufeinanderfolgenden zählen, auch über 60 Tagen. Rat aus allen Längen ohne positiven Test, auch den vermuteten: „Fehlt kein Eintrag, sprich mit deiner Frauenärztin“ | `testCyclesThatBecomeLongCount` (die vier Reihen; Mittel 50, 40, 55, 66), `testTransitionFromShortToLong`, `testForgottenPeriodsStayAGuess`, `testAdviceSeesSuspectedLengths` |
| M2 | Eigener Vermerk „Dauer nicht bekannt“. Kalender und Einlesen beenden nur geänderte Perioden. „Nein“ fragt nach dem letzten Tag (auch „Weiß ich nicht“). „1 Tag“ lässt sich am Tag im Kalender ändern, die Tabelle weist darauf hin | `testCalendarEndsOnlyWhatWasChanged`, `testCalendarKeepsTheRunningPeriod`, `testNoAsksForTheLastDay`, `testLastDayUnknownOrFirstDay`, `testOldOneDayCanBeChanged`, `testImportLeavesSingleDaysAsStart`, `testUndoOfTheStartKeepsUnknownLength` |
| K11 | Erster Start: derselbe erklärende Satz wie beim Nachtragen | **kein Test**, reine Anzeige; am Foto zu prüfen |
| K12 | Ohne zwei eigene Zyklen fruchtbare Tage drei Tage früher und später, je Zyklus voraus mehr | `testFertileDaysAreWiderWithoutHistory` |
| K13 | Kalender zeigt Umriss und blaue Fläche übereinander, auch vorgelesen | `testCalendarShowsBothSigns` |
| K14 | Eigene Spalte „Wohlbefinden“ (ruhig, glücklich, energiegeladen), Vorschau und PDF aus demselben Inhalt | `testReportSeparatesWellbeing` |
| K15 | Ende-Vermerk bleibt, wenn ein früherer Tag dazukommt; nur eine neue Blutung heute öffnet die Periode wieder | `testEarlierDayKeepsTheEnd` |

## Geänderte ältere Tests (bitte ansehen)
K12 widerspricht vier alten Tests, die sieben Tage auch ohne eigene Zyklen festschrieben. Dort stehen jetzt die neuen genauen Werte, kein Test ist entfernt: `testForecastWithoutHistoryUsesQuestionnaire`, `testProjectedCalendarDays`, `testUpcomingFertileShiftsPastWindow`, `testReminderDates`.

## Entscheidungen
- **Zwei nacheinander vergessene Perioden** ergeben einen Abstand von etwa 84 Tagen: bleibt Vermutung. Zwei einzeln vergessene kurz hintereinander (56, 56) sind von echten langen Zyklen nicht zu unterscheiden und zählen, wie beauftragt; der Rat sagt deshalb „Fehlt kein Eintrag“.
- Zwei lange gelten nur als Wiederholung, wenn der längere unter dem 1,75-Fachen des kürzeren liegt (50 und 100: Im zweiten fehlt eher eine Periode).
- Werden Zyklen allmählich länger, zählt auch der Vergleich mit dem letzten Zyklus.
- Ein einzelner nachgetragener Tag (Kalender, Eintrag, Sicherung) gilt als „nur der Beginn“. Wer eine längere Periode bewusst auf einen Tag kürzt, hat die Dauer angegeben.
- Eine Sicherung enthält keine Enden: Eine echte eintägige Periode steht nach dem Einlesen auf „–“ und lässt sich bestätigen.
- Beim ersten Start bleiben die üblichen Tage eingetragen (vom Prüfer als Möglichkeit genannt), jetzt mit Ansage.

## Offen
- Bau und Tests mit Xcode, Fotos; am Gerät: Auswahl des letzten Tages, Zeichen übereinander, fünf Spalten im PDF bei langen Wörtern (nl, fr).
- Die Musterseite im Verlauf (Premium) zählt weiter auch „ruhig“ und „glücklich“; ihr Titel ist neutral, die Store-Texte sprechen von „Beschwerden“. Nicht beauftragt, nicht geändert.
- Marke, Anschrift, Ja des Inhabers zu den fruchtbaren Tagen.
