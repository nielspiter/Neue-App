# SchlafTagebuch (Tintono) – Bau Lauf 1, 27.12.
Zweig `claude/schlaf-leitbild`. Vorher `0e94c8a07`, jetzt `c68f98e10`. Kern, Proxy und gemeinsame Skripte unverändert. Neue Tests: `Tests/FunktionTests.swift`. Pfade ab `Apps/SchlafTagebuch/Sources/`.

## Läufe
- Prüfstand `f13817d23` (Zweig `claude/pruef-schlaf1`): App-Code wie `c68f98e10`, nur Prüflauf-Einstellungen anders.
- Mac des Inhabers: **140 Tests, 0 Fehler**, laut Koordinator. Das Protokoll habe ich nicht gesehen; die Zahl passt zu den 140 Testfunktionen (117 alte, 23 neue).
- GitHub, Bau und Tests: Lauf 52178682094, wartet noch auf einen Mac.
- GitHub, voller Fotosatz: Lauf 52183384560, angefordert 27.12. 22:46 UTC auf `f13817d23`, 91 Motive auf einem Mac. **Noch keine Fotos eingesammelt oder angesehen.**
- `check_strings.py`: „Übersetzungen OK“.

## N1–N4
| Punkt | Änderung | Test |
|---|---|---|
| N1 Mittagsschlaf | Eigene Art (`SleepKind`): Beginn 9 bis 18 Uhr, kürzer als vier Stunden. Steht im Tagebuch und in der Tabelle, nie in Schnitt, Vergleich, Kalender oder PDF. Ein Wecker am Tag ergibt nur einen Vorschlag mit „Nicht eintragen“. Im Eintrag umstellbar (Schichtarbeit). Die Weckzeit dafür wird nicht zur neuen Vorgabe, die Abend-Notiz bleibt für die Nacht liegen | `testNapsNeverChangeTheAverageOfTheNights`, `testNapStandsInTheTableWithItsKind`, `testNapDoesNotHideTheNightInTheCalendar`, `testShiftWorkersChooseTheKindThemselves`, `testAlarmAtNoonIsOnlyASuggestion` |
| N2 Lautstärke | „das iPhone sehr leise gestellt ist oder Kopfhörer verbunden sind“ steht bei jeder Erlaubnis unter „Er klingelt nicht, wenn“, dazu: Spätere Änderungen sieht Tintono nicht | `testVolumeAndRestartAreNamedWithEveryPermission` |
| N3 Zeitzone | Jede Nacht speichert die Zeitzone beim Zubettgehen und beim Aufstehen. Anzeige, Tag, Schnitt, PDF und Tabelle rechnen damit. Alte Einträge bekommen beim ersten Start die Zeitzone des iPhones und behalten so ihre Uhrzeit | `testNightInTokyoReadsTheSameInViennaAndNewYork`, `testNightInNewYorkReadsTheSameInVienna`, `testClockChangeKeepsTheRealLength`, `testOldEntriesKeepTheirClockOnTheNextTrip` |
| N4 vermutete Zeit | Hat niemand „Aufstehen“ getippt oder liegt der Tipp mehr als drei Stunden nach der Weckzeit, fragt die App „Wann sind Sie aufgestanden?“. Bis zum Speichern zählt die Nacht nicht | `testGuessedWakeTimeCountsOnlyAfterAnAnswer`, `testOpeningLongAfterTheAlarmIsNoProof` |

## K1–K11
| Punkt | Änderung | Test |
|---|---|---|
| K1 | „Er klingelt nur einmal“; Neustart des iPhones als eigener Punkt; Startseite nennt bei gestelltem Wecker die Grenze, wenn nur Mitteilungen stehen | `testVolumeAndRestartAreNamedWithEveryPermission`, `testHomeNamesTheLimitOfNotifications` |
| K2 | Ersatzwecker wird nachgestellt, sobald er erlaubt ist; Weg in die Einstellungen auch bei erlaubten Mitteilungen | `testAlarmAllowedLaterReplacesTheNotifications`, `testRefusedAlarmStillOffersTheSettings` |
| K3 | Mitteilungen haben einen festen Zeitpunkt mit Zeitzone | `testNotificationRingsAtTheSameMomentInEveryTimeZone` |
| K4 | Überschneidung wird gemeldet, mit Weg zum vorhandenen Eintrag; mehr als 24 Stunden gehen nicht | `testOverlapAndEndlessNightsAreReported` |
| K5 | Tabelle enthält Nächte mit fehlender Zeit, vermutete Zeiten bleiben leer | `testTableKeepsNightsWithoutBedtime` |
| K6 | Ab 17 Uhr stehen „Letzte Nacht eintragen“ und „Abend notieren“ beide da | `testEveningStaysOpenAfterLaterInTheMorning` |
| K7 | Titel der Bezahlseite: „Ihre Abende im Vergleich“ | `testPlusTitleOnlyPromisesAComparison` |
| K8 | Hilfeseite, Datenschutzseite, Laden-Text (8 Sprachen) und Apple-Hinweis nachgezogen | von Hand gegen die App-Texte gelesen, kein Test |
| K9 | C617.1 in der Datenschutz-Datei | `testPrivacyFileNamesFileDates` |
| K10 | 30 Minuten nach der Weckzeit endet auch der stille Ton | `testAfterThirtyMinutesNothingKeepsTheAppAwake` |
| K11 | Misslingt das Sichern, bleibt das Blatt offen und meldet es | `testFailedSaveIsReportedAndLeavesTheDiaryAsItWas` |

## Entscheidungen
- **K1 anders als vorgeschlagen:** Der Neustart steht als eigener Punkt unter „Er klingelt nicht, wenn“, nicht zusammen mit „Tintono beendet“. Ob der Ersatzwecker nach einem Neustart klingelt, ist nicht am Gerät belegt.
- Auch beim Öffnen kurz nach der Weckzeit gilt die Aufstehzeit nach einem Neustart der App als vermutet. Wer dann auch „Bettzeit merken“ vergessen hat, beantwortet zwei Fragen.
- N2: keine zusätzliche Mitteilung bei fallender Lautstärke, nur der ehrliche Satz (so im Auftrag).
- **Alte kurze Einträge am Tag** gelten ab jetzt als Mittagsschlaf und fallen aus dem Schnitt. Sie bleiben erhalten und lassen sich umstellen.
- **Vier Erwartungen in alten Tests geändert, nicht gelockert:** `StellenTests` und `WakeTests` verlangen jetzt zusätzlich, dass die Zeit als vermutet gilt.

## Offen
- **Aussehen ungeprüft.** Beim Ansehen der Fotos zuerst: `15-mittagsschlaf-vorschlag`, `15-aufstehzeit-fehlt`, `10-tagebuch-mittagsschlaf`, `13-so-klingelt-er-unten` (alle neu), dazu die längere Seite „So klingelt der Wecker“ und die Bettzeit-Frage mit zweitem Knopf in größter Schrift, Französisch und Polnisch.
- Ohne eigenes Foto: Startseite mit beiden Wegen am Abend (K6), Meldung bei Überschneidung (K4), Startseite bei nur Mitteilungen (K1).
- Dass die neuen Tests ohne die Änderung scheitern, ist aus dem Quelltext geschlossen, nicht vorgeführt.
- S12: Name und Anschrift auf Hilfe- und Datenschutzseite.
- Nur am Gerät prüfbar: Neustart des iPhones, Fernreise mit gestelltem Wecker, voller Speicher.
- Rechenteile vorab unter Linux geprüft (12 der neuen Tests mit nachgebauter Datenbank, 0 Fehler). Einer dieser Übersetzungsläufe startete bei 4 GB freiem Speicher statt der verlangten 6; danach mit Sperre.
