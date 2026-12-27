# SchlafTagebuch (Tintono) – Bau Lauf 2, 27.12.
Zweig `claude/schlaf-leitbild`. Vorher `c68f98e10`, jetzt `9dadd9c94`. Kern, Proxy und gemeinsame Skripte unverändert. Pfade ab `Apps/SchlafTagebuch/`.

## Stand der Prüfung
- Mac des Inhabers, `9dadd9c94`: **151 Tests, 0 Fehler, Kauf-Test ausgelassen**, laut Koordinator; das Protokoll habe ich nicht gesehen. 140 alte, 11 neue.
- Vorab unter Linux liefen 23 der 34 Tests aus `FunktionTests.swift` mit nachgebauter Datenbank und nachgebautem Wecker: 0 Fehler. Darunter sind 10 der 11 neuen. Der elfte (alte Datenbank) läuft nur auf dem Mac.
- `check_strings.py`: „Übersetzungen OK“.
- Fotolauf 52183384560 und alter Testlauf 52178682094 (beide von mir) abgebrochen, weil sich Bildschirme ändern.
- GitHub, voller Fotosatz: Lauf 52186349314, gestartet 27.12. 23:12 UTC, 94 Motive auf einem Mac, Prüfstand `600585959` (Zweig `claude/pruef-schlaf1`, App-Code wie `9dadd9c94`). **Noch keine Fotos eingesammelt oder angesehen.**

## Mängel
| Punkt | Änderung | Test |
|---|---|---|
| M1 | Keine feste Uhrzeit mehr (`SleepDays`): Schlaf unter vier Stunden neben einem längeren am selben Tag ist ein Schläfchen, egal wann. Wer nach 20 Uhr einnickt und noch am Abend aufwacht, zählt zur kommenden Nacht. Ein Wecker in weniger als vier Stunden ändert nie die gewohnte Weckzeit; vorgeschlagen wird die Zeit des Stellens statt 11:30. Der Schalter steht bei jedem Schlaf unter vier Stunden da. Name jetzt „Schläfchen“ | `testShortSleepBesideANightNeverCountsAtAnyHour`, `testEveningNapKeepsTheUsualWakeTime` |
| M2 | Der längste oder einzige Schlaf des Tages zählt, auch mittags: im Schnitt, Kalender und PDF. Im Verlauf, auch im leeren, steht „Nicht mitgezählt: 5 × Schläfchen, 1 × Zeit fehlt“; ein Tipp führt ins Tagebuch | `testOnlySleepOfTheDayCountsAlsoWhenShort`, `testShiftWorkersSeeTheirSleepAndWhatIsLeftOut` |
| M3 | Gilt für einen Eintrag eine andere Zeitzone als hier, steht sie bei den Zeiten, mit „Auf … umstellen“. Die Nacht selbst verschiebt sich nicht | `testWrongTimeZoneIsCorrectedWithOneTap` |
| M4 | Geprüft werden nur neue oder geänderte Zeiten. „Vorhandenen Eintrag öffnen“ fragt, wenn hier schon etwas eingegeben ist | `testOldDoublesCanStillBeEdited`; Rückfrage ohne Test |
| M5 | „Nicht eintragen“ fragt nach. Die Abend-Notizen gehen zurück, gelten aber nicht für den nächsten Abend | `testDecliningGivesTheEveningNotesBack`; Rückfrage ohne Test |
| M6 | Beim Aufstehen steht fest, ob es ein Schläfchen war; dann warten die Notizen auf die Nacht. Bis eine Stunde nach dem Wecker zählt für die Art die Weckzeit | `testNapWithoutAlarmLeavesTheNotesForTheNight`, `testSnoozingDoesNotTurnANapIntoANight` |
| K11, Rest | Stellen, Ändern, Aufstehen, Zurücknehmen, Verwerfen und Löschen melden, wenn das Sichern misslingt (`DiaryStore`). Misslungenes Löschen lässt alles stehen, auch bei „Alle Daten löschen“ | `testEveryFailedSaveIsReported` (ohne Zurücknehmen und Verwerfen); Anzeige der Meldung ohne Test |
| Alte Datenbank | – | `testDiaryFileOfTheOldVersionOpensUnchanged` (Datei im Aufbau von `0e94c8a07`) |

## Entscheidungen
- **Abweichung von „einziger Schlaf ist Hauptschlaf“:** Unter zwei Stunden, nach 6 Uhr begonnen und am selben Tag vorbei bleibt es ein Schläfchen. Sonst zöge ein Nickerchen den Schnitt herunter, sobald jemand die Nacht nicht eingetragen hat. Umstellbar.
- Eine Nacht aus zwei kurzen Teilen am selben Tag: Der längere zählt, der andere steht unter „Nicht mitgezählt“ und lässt sich umstellen.
- M3: Es gibt keine Liste aller Zeitzonen, nur die Umstellung auf die hiesige, je Eintrag einzeln.
- M4: Ein alter doppelter Eintrag ohne Gefühl wird weiter geprüft, sonst käme über „Später“ eine Überschneidung hinein.
- N2 unverändert.

## Geänderte alte Tests
- `testShiftWorkersChooseTheKindThemselves` erwartete 10:00–13:00 allein als Schläfchen; nach dem neuen Auftrag ist es der Hauptschlaf. Umstellen in beide Richtungen wird weiter geprüft.
- `testNapsNeverChangeTheAverageOfTheNights`, `testAlarmAtNoonIsOnlyASuggestion` und `testNightInTokyoReadsTheSameInViennaAndNewYork` fragen die Art jetzt über alle Einträge ab, mit gleicher Erwartung.

## Offen
- **Aussehen ungeprüft.** Fotos aus Lauf 52186349314 einsammeln und ansehen, zuerst die neuen Motive: `07-verlauf-nicht-mitgezaehlt`, `10-tagebuch-schichtarbeit`, `06-ueberschneidung`.
- Ohne Foto: die Rückfragen aus M4 und M5, die Zeitzonen-Zeile, die Meldung bei vollem Speicher.
- Dass die neuen Tests ohne die Änderung scheitern, ist aus dem Quelltext geschlossen, nicht vorgeführt.
- S12: Name und Anschrift auf Hilfe- und Datenschutzseite.
