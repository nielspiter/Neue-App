# Haltungscheck (Setfolio), Lauf 1: N1 bis N5 und K1 bis K9

## Stand
- App-Zweig `claude/training-leitbild`: `d92ca68255f7333e12ca98cf3f6ee0b655055911` (vorher `0bbd62894`).
- Prüfzweig `claude/pruef-haltungscheck1`: `a911f6c8295bbc3c5f3548a70403ddd332f9fe71` (gleicher Stand, Intel-Mac, nur Haltungscheck).
- Kern, Vermittler und gemeinsame Skripte sind unverändert.

## Prüflauf
- GitHub, Bau und Tests: Lauf **52204353583**. Voller Fotosatz: Lauf **52204382624**. Bei der Übergabe ohne Ergebnis.
- Linux: 60 Tests ohne iPhone-Teile, 0 Fehler (21 neue, 39 vorhandene). Übersetzungen OK, Syntaxprüfung aller geänderten Swift-Dateien ohne Fehler.
- **Nicht belegt:** Die geänderte Oberfläche wurde noch nie übersetzt oder angesehen. Die Video-Auswertung lief nur mit gerechneten Körperpunkten, nie mit einem echten Video.

## Je Punkt
Neue Tests stehen in `Tests/NachpruefungTests.swift`. „Gegenprobe rot“: Ich habe die Änderung im Linux-Nachbau zurückgenommen, und der genannte Test wurde rot.

| Nr. | Änderung | Test | Gegenprobe |
|---|---|---|---|
| N1 | Statistik, „Ich“ und Verlauf zählen dieselben Kalenderwochen. „Alles“ beginnt mit der Woche des ersten Trainings, ohne Obergrenze von 260 Wochen | `testAllTimeStartsWithTheFirstWorkout` (Beispiel des Prüfers: 1.440 + 520 = 1.960 kg), `testStatsMeAndHistoryAgreeEverywhere` (336 Zufallsverläufe, 8 Zeitzonen, Wochenbeginn Sonntag, Montag und Samstag, die Hälfte um Neujahr), `testWeekEndsBeforeTheNextOne` | rot (die ersten zwei) |
| N2 | Ein geändertes Gewicht gilt für folgende offene Sätze, die leer sind oder denselben Wert hatten. Erledigte, Aufwärm- und Dropsätze bleiben. Fehlt das Gewicht beim Haken, fragt die App einmal je Übung nach | `testWeightOfTheFirstSetHoldsForAll` (60 kg einmal, drei Haken: 1.440 kg), `testWeightLeavesOtherSetsAlone`, `testMissingWeightIsAskedOnce` (nur die Regel, nicht das Fenster) | rot |
| N3 | Ausgewertet werden nur klare Wiederholungen, beim Halten nur die Zeit im Liegen. Unter zwei klaren Wiederholungen oder 2 Sekunden Halten: „Nicht sicher zu beurteilen“. Gezeigt wird die mittlere Wiederholung, nicht die tiefste. Ein einzelnes falsch erkanntes Bild zählt nicht | `testGettingUpDoesNotCountForThePlank`, `testCrouchToTheIPhoneDoesNotCountForTheSquat`, `testTooFewClearRepsAreNotJudged`, `testOneBadFrameChangesNothing`, `testHangingArmsAreNoPress` | rot, außer `testHangingArmsAreNoPress` (keine eigene) |
| N4 | Das Training beginnt mit dem letzten Gewicht. Mehr steht nur als „Vorschlag: 70 kg“ da und gilt nach dem Tipp. Kein Vorschlag nach mehr als 21 Tagen Pause, ab RPE 9, bei „sehr schwer“ oder angegebenen Schmerzen; der Grund steht dabei. Startseite und Training rechnen gemeinsam | `testMoreWeightIsOnlyOffered` (3, 21, 22 und 120 Tage, RPE 8,5 bis 10, Schmerz), `testAcceptedOfferGoesOnTheBar` | rot (erster Test) |
| N5 | C617.1 eingetragen, CA92.1 bleibt | `testPrivacyFileNamesBothReasons` | Eintrag fehlte im alten Stand; Test noch nicht gelaufen |
| K1 | Das Eingabefeld schreibt kein Tausenderzeichen mehr | `testBigNumbersSurviveTheInputField` (8 Sprachen, 1.050 lb) | rot |
| K2 | Nach Mitternacht, beim Zurückkommen und bei gestellter Uhr zeichnen Training, Verlauf, „Ich“ und Statistik neu | `testNewDayIsNoticed` (nur der Tageswechsel, nicht das Neuzeichnen) | rot |
| K3 | Von der App eingesetzte Wiederholungen gelten nicht mehr als eingetragen | `testOnlyOwnEntriesCountAsFilled`, `testOlderSetsStayReadable` | rot (erster Test) |
| K4 | Beim Übungstausch bleibt das Ziel nur bei gleicher Zählart | `testSwapKeepsTheGoalOnlyForTheSameCount` | rot |
| K5 | „(geschätzt)“ steht direkt an Tiefe und „Im Zielbereich“, 8 Sprachen | `testHonestVideoTextsInAllLanguages` | nur am Text verglichen |
| K6 | Hängt die Körperlinie in einem anderen Bild durch und ist das der wichtigste Punkt, zeigt der Bericht dieses Bild und seinen Wert | `testPushupShowsTheFrameThatSags` | rot |
| K7 | „Fehler“ heißt dort jetzt „Auffälligkeiten“, geschätzt | `testVideoEstimatesAreNotCalledFaults` | nur am Text verglichen |
| K8 | 25-kg-Scheibe ist zurück (100 kg: 25 + 15 je Seite) | `testPlateRackHas25`, `testPlatesPerSide` | rot |
| K9 | Muskelgruppen zählen dieselben Kalenderwochen wie die Summen | `testStatsMeAndHistoryAgreeEverywhere` | rot |

**Geschärfter Test:** `testHonestVideoTextsInAllLanguages` verlangt „geschätzt“ jetzt in jeder Sprache direkt an allen drei Tiefen-Texten und an „Im Zielbereich“.

**Geänderte alte Tests**, weil sich die Vorgabe geändert hat:
- `testPlatesPerSide` und `testOldPlatesStayAndOnlyTheGainIsOrange`: 25-kg-Scheibe.
- `testDemoPlansAreCompleteAndPlankHolds`: letztes Gewicht (65 kg) statt Steigerung, dazu der Vorschlag.
- `testSaggingPlankFoundAnywhereInVideo`: Durchhängen braucht drei Bilder hintereinander, ein einzelnes zählt nicht.
- Die Prüfung „100 Tage = 15 Wochen“ schrieb den Mangel aus N1 fest; sie verlangt jetzt die Kalenderwochen.

## Entscheidungen
- **21 Tage Pause:** McMaster u. a. 2013 (Sports Medicine 43, S. 367–384): Kraft hält bis etwa drei Wochen. Untersucht wurden Leistungssportler, für Freizeitsportler ist das nur ein Anhalt. Wie viel leichter, sagt die App nicht, weil dafür keine Zahl belegt ist.
- **RPE 9 und „sehr schwer“** sind vorsichtig gewählt, ohne eigene Quelle.
- **Schmerz** kommt aus dem Fragebogen und gilt für alle Übungen. Die Pause geht in der Anzeige vor.
- **Grenzen der Video-Auswertung** (Mindestbewegung 25°, ähnliche Wiederholungen innerhalb 25°, Haltungen) sind eigene, vorsichtige Werte ohne Quelle. Ein Video mit nur einer Wiederholung bekommt kein Urteil mehr.
- Schon gespeicherte Sätze ohne kg bleiben, wie sie sind.
- Auf der Startseite ist keine Scheibe mehr orange, weil dort noch nichts angenommen ist. Der Vorschlag steht nur an der ersten Übung, im Training an jeder.

## Offen
- Ergebnis beider Läufe. Danach am Bild ansehen: Startseite und Satz-Seite mit „Vorschlag“, auch in größter Schrift, und die Technik-Seite mit den längeren Texten.
- Der Fotosatz hat keine eigenen Bilder für „Nicht sicher zu beurteilen“, die Frage nach dem Gewicht und die Hinweise nach Pause, RPE oder Schmerz.
- Technik-Check mit echten Videos auf einem iPhone, besonders Kniebeuge mit Weg zum iPhone und Liegestütz mit Aufstehen.
- Die neuen Texte in sieben Fremdsprachen hat niemand mit dieser Muttersprache gelesen.
