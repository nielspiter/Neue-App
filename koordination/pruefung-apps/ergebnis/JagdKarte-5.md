# JagdKarte (VentoMap) – Ergebnis 5
- Zweig `claude/jagdkarte-leitbild`, Stand **642ec01d0** (davor 1321dbb3b = M1–M3, 2fc114ca0 = N1–N13, Beginn 4edc61eba). Kern und Proxy nicht geändert.
- **Tests zu 2fc114ca0:** Lauf 52134442332 rot (1 von 131: fehlende Überschrift „Ohne Netz“, ein alter Fehler der App), nach der Behebung Lauf 52148304331 grün, 131 Tests, 0 Fehler. Intel-Mac, Kern-Tests liefen nicht mit.
- **Tests zu 642ec01d0:** laut Auftraggeber auf dem Mac des Inhabers grün, 147 Tests, 0 Fehler (Commit 85b7268ab, `Apps/JagdKarte` ist dort gleich 642ec01d0). Das Protokoll habe ich nicht gesehen. Der GitHub-Lauf 52178353910 kam nicht bis zum Mac; der Auftraggeber bricht ihn ab, ein voller Lauf folgt nach der Funktions-Prüfung.
- **Fotos:** Lauf 52167496856 (alter Stand) auf Anweisung abgebrochen, ohne Bilder. Zum neuen Stand ist Lauf 52184211437 angefordert (22:54 Uhr UTC, 85b7268ab, 55 Zeilen in `screenshots.txt`). Bis dahin sind keine neuen Bilder angesehen.
- Vorab unter Linux: 31 Tests zu Wind, Uhr, Ansitz und Eintrag laufen dort durch. 15 Gegenproben (je eine Änderung zurückgenommen) schlugen an, eine nicht: Fällt der laufende Ansitz still weg, merkt es nur `testRunningSittingIsNeverDroppedSilently`, und der braucht den Mac.

T = Test, Q = nur Quelltext, kein eigener Test.

| Punkt | Stand | Beleg |
|---|---|---|
| **O1** eine Uhr | umgesetzt, am Gerät offen | Karte, Sitzseite, „Ansitz“ und Windwahl lesen `AppClock`. Gestellt bei jedem Reiterwechsel und Öffnen eines Sitzes, bevor gezeichnet wird, beim Zurückkehren in die App und alle 30 Sekunden. Eine vergangene gewählte Stunde gilt nicht weiter. T `testSeatAndListShareOneClock`, `testClockAgesHandWindAndChosenHour`; Zurückkehren in die App nur Q |
| **O2** Wind im Abschuss | umgesetzt | Fehlt der Wind, steht „ohne Windangabe“ da. Ein zu alter Wert erscheint als Knopf „Wind SW von 18:00 übernehmen?“. Wählbar unter „Ort, Zeit, Wind“, auch beim Bearbeiten. T `testOldHandWindIsOffered`, `testEntryWindCanBeChosen` |
| **O3** Springen mit Netz | umgesetzt | Messwert zählt 45 statt 30 Minuten. T `testMeasuredWindDoesNotFlicker` |
| **O4** Windwahl nach Mitternacht | umgesetzt | T `testPickerForgetsYesterday` |
| **O5** Stand mit Tag | umgesetzt | Eigene Texte in 8 Sprachen. T `testStampWithDayHasItsOwnText` |
| **M1** „Wind jetzt“ | umgesetzt | Eine Stelle entscheidet (`WindStore.current`). T `testOldWindGivesWayToTheForecast`, `testForecastTakesOverAtTheFullHour`, `testOldHandWindNamesItsTime`, `testStrengthKeepsTheShownDirection`, `testHarvestTakesTheWindOfItsHour`, `testCurrentWindAcrossDaylightSaving` |
| **M2** Alter der Vorhersage | umgesetzt | Ab 12 Stunden mit Tag und Uhrzeit. T `testForecastForOtherDaysNamesItsAge` |
| **M3** laufender Ansitz in der Sicherung | umgesetzt | T `testRunningSittingIsNeverDroppedSilently`, `testMergeCountsEverything` |
| **N1** Löschen aus der Sitzseite | umgesetzt, am Gerät offen | T `testDeletingFacilityClosesItsSeatFirst` |
| **N2** Reviergröße | umgesetzt | T `testGroundNamesItsSize`; die Meldung nach dem Neuzeichnen nicht gesehen |
| **N3** Grund C617.1 | umgesetzt | T `testPrivacyFileNamesBothReasons` |
| **N4** Länge der Fahne | umgesetzt | T `testScentLengthIsExplained` |
| **N5, N6** Datenschutz- und Hilfeseite, Ladentext | umgesetzt | Q |
| **N7** Satz ohne Erfolge | umgesetzt | Q |
| **N8** Kirrung und Co. sichtbar | umgesetzt | T `testOtherFacilitiesBecomeVisible` |
| **N9** anderer Tag | umgesetzt | T `testSeatShowsTheChosenDay` |
| **N10** Jagdart in der Strecke | umgesetzt | T `testLogRowNamesTheHunt` |
| **N11** laufender Ansitz gesichert | umgesetzt | T `testBackupKeepsTheRunningSitting` |
| **N12** Sitz außerhalb der Grenze | umgesetzt | T `testSeatOutsideTheBoundaryCounts` |
| **N13** toter Text | umgesetzt | Q |
| **dazu** | umgesetzt | Kein Eintrag in der Zukunft (T `testEntryDatesEndToday`), Wischen fragt vor dem Löschen (Q), Überschrift „Ohne Netz“ (T `testDynamicKeysHaveTexts`) |

## Zu wissen
- **Handwind hat weiter bis Mitternacht Vorrang**, auch vor einer neueren Vorhersage. So steht es in der Windwahl. Nach einer Stunde nennt er seine Uhrzeit.
- **Handwind bis 3 Stunden** steht im Abschuss gleich da, ab einer Stunde mit Uhrzeit. Erst danach wird gefragt.
- Nach 3 Stunden ohne Netz stand bisher „unbekannt“. Jetzt gilt die geladene Vorhersage dieser Stunde weiter, mit ihrem Stand. Nach einem Neustart ohne Netz ist sie weg.
- Geänderte Tests: `Backup.restore` und `merge` geben mehr zurück, die Tests lesen daraus `.added`; die erwarteten Zahlen sind gleich. `testEntryDatesEndToday` ist strenger.
- **N3 betrifft 28 von 29 Apps** (in den übrigen nicht angefasst). Auch der Kern liest Änderungszeiten von Dateien (`PhotoCore/AI/ResultCache.swift`).
- **Jagdzeiten:** Die App zeigt keine und sagt das.
- Neue Fotos in der Liste: 43 bis 48.

## Nicht geprüft
Alle neuen Bilder, besonders 43 bis 48: Passen „Wind um 14:05“ und „Vorhersage“ an Kranz und Fahne, der Knopf „Wind … übernehmen?“ im Formular und die längere Windzeile auf schmalen iPhones, in langen Sprachen und größter Schrift?
Am Gerät: O1, N1, Apple Wetter mit echtem Zugang, Verhalten ohne Netz, VoiceOver, Kauf. Übersetzungen nicht von Muttersprachlern gelesen.
Offen beim Inhaber: Name, Anschrift und Support-Adresse auf der Datenschutzseite.
