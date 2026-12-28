# Haltungscheck (Setfolio), Lauf 1: N1 bis N5 und K1 bis K9

## Stand
- App-Zweig `claude/training-leitbild`: `d92ca68255f7333e12ca98cf3f6ee0b655055911` (vorher `0bbd62894`).
- Prüfzweig `claude/pruef-haltungscheck1`: `a911f6c8295bbc3c5f3548a70403ddd332f9fe71` (gleicher Stand, Intel-Mac, nur Haltungscheck).
- Kern, Vermittler und gemeinsame Skripte sind unverändert.

## Prüflauf
- GitHub, Bau und Tests: Lauf **52204353583**. Voller Fotosatz: Lauf **52204382624**. Bei der Übergabe ohne Ergebnis.
- Linux: 60 Tests ohne iPhone-Teile, 0 Fehler (21 neue, 39 vorhandene; zwei weitere neue Tests laufen nur auf dem iPhone). Übersetzungen OK, Syntaxprüfung aller geänderten Swift-Dateien ohne Fehler.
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

# Nachtrag Lauf 2: N6, N7 und K10 bis K15

## Stand
- App-Zweig `claude/training-leitbild`: `d16f9318241fd2ea024294a9f17b7121e29254fb` (vorher `d92ca6825`).
- Prüfzweig `claude/pruef-haltungscheck2`: `d5826c000a5f34edc0738c49e851cebd71aa0902` (gleicher Stand, Intel-Mac, nur Haltungscheck).
- Kern, Vermittler und gemeinsame Skripte sind unverändert.

## Prüflauf
- Bau und Tests auf GitHub: Lauf **52207481544**, bei der Übergabe in der Warteschlange.
- 52204353583 ist abgebrochen, der App-Bau hatte noch nicht begonnen.
- Fotosatz **52204382624** wartet weiter. Er zeigt den Stand von Lauf 1; am Aussehen der fotografierten Seiten habe ich nichts geändert.
- Linux: 68 Tests ohne iPhone-Teile, 0 Fehler (8 neue). Übersetzungen OK, Syntaxprüfung ohne Fehler.
- **Nicht belegt:** Die Oberfläche beider Läufe wurde noch nie übersetzt. Alle Videos sind gerechnet, keines ist echt.

## Je Punkt
| Nr. | Änderung | Test | Gegenprobe |
|---|---|---|---|
| N6 | Kreuzheben zählt nur mit einer Hüfte bis 130 Grad | `testStepsToTheBarAreNoDeadlift` und die Übungsreihe unten | rot |
| N7 | Ausfallschritt: Hüfte bis 145 oder Knie bis 110 Grad | `testLungeWithTheBackLegInFrontIsJudged` und die Übungsreihe | rot |
| Übungsreihe | Alle sechs Übungen, beide Seiten, Ausfallschritt auch mit dem hinteren Bein; Gehen 0, 2 und 4,5 Sekunden vorher und 3 Sekunden nachher; 1 oder 2 schwere, 8 normale, 2 sehr langsame Wiederholungen (6,5 Sekunden). 3.360 gerechnete Videos mit Zittern, fehlenden und falschen Punkten; je Fall höchstens 1 von 20 falsch und 2 von 20 nicht beurteilt | `testEveryExerciseSurvivesWalkingAndEveryView`, `testWalkingAloneIsNeverJudged` | rot |
| Dabei gefunden | Bei genau zwei Wiederholungen blieben je nach Übung bis zu 6 von 20 Videos unbeurteilt, weil ein einzelnes falsches Bild mitten in der Bewegung eine Wiederholung zerriss. Solche Bilder fallen jetzt weg, und die Haltung wird über drei Bilder geglättet | Übungsreihe | rot |
| K10 | War eine Übung mit Kurzhantel, Kettlebell oder sonstigem Gerät letztes Mal ganz ohne Gewicht, fragt die App nicht wieder. Bei Langhantel, Maschine und Kabelzug fragt sie weiter | `testWithoutWeightIsRemembered` | rot |
| K11 | Nach 14 Tagen fragt die App vor dem Training wieder nach Schmerzen. „Nein“ gibt die Vorschläge frei | `testPainIsAskedAgain` (nur die Regel, nicht das Fenster) | rot |
| K12 | Bei Liegestützen steht dabei: nur mit gestreckten Beinen und den Händen am Boden | `testTooFewClearRepsAreNotJudged` | rot |
| K13 | Vor der Aufnahme steht: mindestens zwei ganze Wiederholungen, die ersten 20 Sekunden zählen. Vorher stand dort „ein bis zwei“ | `testFilmingHintNamesTheRules` (nur auf dem iPhone) | keine |
| K14 | Bei wenig gebeugtem Knie muss sich die Hüfte etwa gleich weit beugen (höchstens 15 Grad Unterschied) | `testStepsBendTheKneeMoreThanTheHip` | rot |
| K15 | „1.050“ auf Deutsch und „1,050“ auf Englisch gelten als 1050 | `testTypedThousandsAreUnderstood` | rot |

Mit dem Rechenprogramm des Prüfers nachgerechnet: Kreuzheben mit und ohne Gang überall 63 bis 69 Grad und höchstens 1 % nicht sicher, Ausfallschritt mit hinterem Bein 0 % nicht sicher. Nur Gehen: Kniebeuge nie beurteilt, Ausfallschritt in weniger als 1 von 100 Fällen.

## Entscheidungen
- **Geräte-Kennung nicht eingetragen:** Version 1.0 sendet nichts an die KI, die Foto-Prüfung ist aus. Bei `Features.swift` steht jetzt, dass sie mit 1.1 in die Datenschutz-Datei gehört.
- **Schmerzen:** Auch nach „Ja“ wird wieder gefragt, denn ältere Pläne unterscheiden „Ja“ und „Manchmal ein Ziehen“ nicht. Bis zur neuen Antwort bleiben die Vorschläge aus. 14 Tage sind vorsichtig gewählt, ohne Quelle. „Abbrechen“ startet kein Training.
- **Merken ohne eigene Liste:** „Ohne Gewicht“ liest die App aus dem letzten Training.
- **Eine einzige Wiederholung** bekommt weiter kein Urteil, außer beim Kreuzheben vom Boden: Dort zählen Bücken und Ablegen als zwei tiefe Punkte.

## Offen
- Ergebnis beider Läufe.
- Beim Kreuzheben vom Boden nennt der Bericht eine Wiederholung zu viel, weil das erste Bücken mitzählt. Das Urteil stimmt. Nicht geändert, weil es nicht zum Auftrag gehört.
- Zwei Personen im Bild, von denen sich beide bewegen: nicht verbessert.
- Technik-Check mit echten Videos auf einem iPhone. Kein Foto zeigt die neue Schmerz-Frage und die Gewichts-Frage.
- Neue Texte in sieben Fremdsprachen hat niemand mit dieser Muttersprache gelesen.

# Nachtrag Lauf 3 (28.12., N8, K16, K17)

## Stand
- App-Zweig `claude/training-leitbild`: `f78222829e008b18f01caef35e80da1f09d57cd4` (vorher `d16f93182`).
- Prüfzweig `claude/pruef-haltungscheck3`: `c69af22d6329a6dcb4c466abbee089fe9ba1825e` (gleicher Stand, Intel-Mac, nur Haltungscheck).

## Prüflauf
- Bau und Tests: Lauf **52209619365**. Voller Fotosatz: Lauf **52209647647**. Beide bei der Übergabe ohne Ergebnis.
- 52207481544 und 52204382624 sind abgebrochen, der App-Bau hatte bei beiden noch nicht begonnen.
- Linux: 70 Tests ohne iPhone-Teile, 0 Fehler. Übersetzungen OK, Syntaxprüfung ohne Fehler.
- **Nicht belegt:** Die Oberfläche der drei Läufe wurde noch nie übersetzt. Alle Videos sind gerechnet, keines ist echt.

## Je Punkt
| Nr. | Änderung | Test | Gegenprobe |
|---|---|---|---|
| N8 | Kniebeuge und Ausfallschritt zählen auch, wenn das Becken um mindestens 8 % der Beinhöhe sinkt | `testStepsKeepTheHipsUp`, `testEveryKnownFaultIsNamed` | rot |
| Fehlerreihe | Alle sechs Übungen, zu flach, halb, sehr tief und mit den Winkelfehlern, die die App meldet, dazu „Knie vor“ und „runder Rücken“: 32 Ausführungen, beide Seiten, mit und ohne Gang, 2.560 gerechnete Videos | `testEveryKnownFaultIsNamed` | rot |
| Dabei gefunden: Kreuzheben | Halbe Hebungen (Hüfte über 130 Grad) und eine zu tiefe Hocke (Knie unter 85 Grad) blieben ohne Urteil. Jetzt zählt die Hüfte bis 150 Grad, wenn der Rumpf mindestens 18 Grad geneigt ist, und das Knie ab 65 Grad | Fehlerreihe | beide rot |
| Dabei gefunden: Drücken | Halb gedrückt (Oberarm unter 110 Grad) blieb ohne Urteil. Jetzt ab 75 Grad | Fehlerreihe | rot |
| K16 | „Ohne Gewicht“ merkt sich die App nur bei Ausfallschritt (drei Arten), Bulgarischer Kniebeuge und Aufsteiger | `testWithoutWeightIsRemembered` | rot |
| K17 | Beim Kreuzheben nennt der Bericht keine Zahl der Wiederholungen mehr | `testDeadliftShowsNoWrongCount` | rot |

**K14-Test geändert:** Er heißt jetzt `testStepsKeepTheHipsUp`. Die alten Winkel (Knie 116, Hüfte 138) hat auch eine echte flache Wiederholung, der Test hat also genau den Fehler N8 verlangt. Mit Körperpunkten gilt: Becken sinkt 5 %, kein Urteil; 15 %, fünf Wiederholungen.

Mit dem Rechenprogramm des Prüfers (400 Videos je Fall): Alle flachen Fälle 0 % nicht beurteilt und 0 % falsch, auch mit hinterem Bein. Nur Gehen: Kniebeuge etwa 1 %, alle anderen gerechneten Übungen 0 %. Kreuzheben, Drücken und Liegestütz mit Gang unverändert gegenüber Lauf 2.

## Entscheidungen
- **Kreuzheben ohne Zahl:** Das erste Bücken abzuziehen wäre falsch, wenn jemand von oben beginnt.
- **Eigene Übungen** merken sich „ohne Gewicht“ nicht, sie fragen einmal je Training.

## Offen
- Ergebnis beider Läufe.
- „Runder Rücken“ und „Knie zu weit vor“ hat die App nicht als eigene Meldung. Solche Videos werden beurteilt, genannt werden nur die Winkel, die sie misst.
- Grenzfälle der eigenen Reihe: Ein Ausfallschritt mit nur 135 Grad Kniebeugung senkt das Becken um genau 8 % und blieb in bis zu 3 von 20 Videos ohne Urteil. Ein Unterarmstütz, bei dem der Oberkörper mehr als 40 Grad aufgerichtet ist, gilt nicht als Liegen und bleibt ohne Urteil. Die Reihe prüft deshalb 130 Grad und 36 Grad.
- Beim Kreuzheben ist das Knie jetzt ab 65 statt 85 Grad erlaubt. Wer sich zum iPhone mit so gebeugten Knien bückt, könnte mitgezählt werden; mit echten Videos prüfen.

# Nachtrag Lauf 4 (28.12., Baufehler, K18, K19)

## Stand
- App-Zweig `claude/training-leitbild`: `b9a4cba0694dc3294eb77c6d553702d9137ed8bc` (vorher `f78222829`).
- Prüfzweig `claude/pruef-haltungscheck4`: `77d212c6f3fba4e77d891c97791048d65e5adcae`, nur Prüflauf **52261160647**, bei der Übergabe ohne Ergebnis.
- Fotolauf 52209647647 wartet weiter. Es hat sich nichts Sichtbares geändert.

## Je Punkt
| Nr. | Änderung | Test | Gegenprobe |
|---|---|---|---|
| Baufehler | Lauf 52209619365: Die Testdatei wurde nicht übersetzt, gemeldet war ein zu langer Ausdruck. Er und sechs weitere in den Tests sowie zwei in der App (`LogMath.bestSet`, `WorkoutSession.update`) sind in Schritte mit festen Typen zerlegt | Zeitmessung des Übersetzers unter Linux; `testBestSetIsTheHeaviestThenTheLongest` sichert die Reihenfolge | rot (bestSet) |
| K19 | Beim Kreuzheben muss der Rumpf unten mindestens 12 Grad weiter geneigt sein als zu Beginn der Wiederholung | `testWalkingBentForwardIsNoDeadlift` | rot |
| K18 | Beim Kreuzheben gehören nur Wiederholungen zusammen, deren Knie höchstens 25 Grad auseinanderliegen | `testCrouchesBeforeTheLiftAreNotJudged` | rot |

- **Übersetzungszeit:** Vorher brauchten einzelne Ausdrücke bis 4 Sekunden. Über 0,1 Sekunden liegt jetzt nur noch die Übungsliste (0,25). Gemessen sind nur die Dateien ohne Oberfläche, mit Swift 6.0.3.
- Linux: 73 Tests, 0 Fehler. Übersetzungen OK.
- Rechenprogramm des Prüfers für K19: Gang mit 6 bis 20 Grad Neigung und 1, 2 oder 5 Hebungen überall 0 % falsch und 0 % nicht beurteilt (vorher bis 100 % falsch). Halbe, steife, tiefe und richtige Hebungen praktisch unverändert.

## Entscheidung
- K18 ist behoben, obwohl der Prüfer keine Änderung verlangte. Zwei Hocken und nur eine Hebung können jetzt „nicht sicher“ ergeben, weil dann zwei Hocken gegen Greifen und Ablegen stehen.

## Offen
- Ergebnis beider Läufe. Die Tests sind auf dem Mac noch nie gelaufen; kein Video ist echt.
- Mehr Hocken als Hebungen (etwa drei Hocken, eine Hebung) können weiter als Übung gelten.
