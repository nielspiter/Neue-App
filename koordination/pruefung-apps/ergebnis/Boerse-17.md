# Boerse (Belego) – Runde 17 (28.12.2026)

**Stand:** Zweig `claude/boerse-leitbild`, Commit `644f5d14b83d3423620a9bffb8ccb15439de07f6` (enthält auch Runde 16).
**Prüfzweig:** `claude/pruef-boerse17`, Commit `659b621091c2d92648e5d5d9ec7f3d72b7f6dd54` (nur Prüfrechner, Zeitgrenze und App-Liste geändert).
**Läufe:** CI 52200299741, Fotos 52200484060. Beim Schreiben warteten beide auf einen Rechner; Ergebnis und Bilder sind nicht angesehen.
Die Oberfläche übersetzt nur GitHub. Hier geprüft: Syntax aller Dateien, die Tests für Leser und Prüfseite, Übersetzungen, 2.882 fremde Musterbelege.

## Aufgaben
| Nr. | Änderung | Test (`Tests/RundeSiebzehnTests.swift`) |
|---|---|---|
| E1 | Falscher Betrag in Warnfarbe, Hinweis direkt darunter („Auf dem Beleg stehen 30,00 USD. Umgerechnet: 26,44 €.“). Hauptknopf „26,44 € übernehmen“, wenn der gedruckte Kurs eindeutig ist und genau den gelesenen Wert ergibt, sonst „Betrag ändern“. „Speichern“ gibt es so lange nicht. Bei größter Schrift rollt die Seite zum Feld. | testWrongCurrencyIsSolvedAtTheField, testUnknownAmountIsNeverOffered, testUserCanInsistOnTheAmount |
| E2 | „Steuern eintragen“, „Gebühren eintragen“ usw. in 8 Sprachen. Von den Abzügen kommt zuerst, was auf dem Beleg eine Zeile hat. | testButtonNamesWhatIsMissing, testDeductionsOnTheSlipComeFirst |
| E3 | Gemeinsamer Baustein `RollSeite`: deckende Fläche mit feiner Linie, sobald gerollt. Eingebaut in Auswertung, Position, Angaben, Verkaufte, Belege, Erfassen, Prüfseite (auch Korrektur), Startplan, Begrüßung, Bezahlseite, ganzer Beleg. Hauptseiten, Fragebogen und das Rechenblatt hatten schon einen festen Kopf oder brauchen keinen. | testHeaderTurnsOpaqueAsSoonAsThePageMoves (nur die Schwelle; das Aussehen zeigen die Fotos) |
| E4 | Verkauf „+ 1.267,10 €“, „Verkauf, erhalten“; Summe mit Anschaffungswert, nur wenn er zum Rechenkern passt. | testPathAfterSaleShowsProceedsAndCost |
| E5 | „Kosten und Verteilung“ mit den laufenden Kosten, z. B. „37 € im Jahr“, gleiche Rechnung wie auf der Seite dahinter. Fehlt zu einem Fonds die Angabe, steht keine Zahl da. | testAnalysisRowShowsRealCosts |
| E6 | Eine Gruppe hat die Farbe ihrer größten Position im Depot. Benachbarte Farben unterscheiden sich in der Helligkeit, zwischen Gruppen bleibt eine Lücke in den Punkten. | testGroupsKeepTheColourOfTheirLargestHolding, testBandColoursDifferInBrightness, testDotsLeaveAGapBetweenGroups |
| E7 | Auf niedrigen iPhones und bei großer Schrift steht der Knopf fest über der Leiste; bei größter Schrift „Nächster Beleg“ in einer Zeile. „5 Stück“ entfällt, wenn „5 × 126,10 €“ danebensteht. | testNextSlipButtonIsNeverCutByTheTabBar, testPieceCountIsNotRepeated |
| E8 | Siehe unten. Marker steht auf Fotos und bei „Bewegung reduzieren“ sofort da. Das Foto 3d-auswertung-rechnung wartet, bis das Blatt offen ist. | testMarkerIsVisibleWithoutMotion |
| N1 | „St. Leonhardstrasse 25“ ist keine Stückzahl; „500 N-Akt …“ unter „Wir haben für Sie … gekauft“ schon. | testStreetNumberIsNeverAPieceCount |
| N2 | „1 STK = NOM 100,000“ wird übergangen, 45 gelesen. | testUnitDefinitionIsNotAPieceCount |
| N3 | Ausgeführte Stücke vor der Order (1.560 statt 2.600); mehrere Buchungen auf einem Blatt: Stückzahl leer. | testExecutedPiecesCountNotTheOrder, testSeveralBookingsLeaveThePieceCountEmpty |
| N4 | Ursache: Unter „Wechselkurs … fehlt“ wurde aus der Auftragsnummer eine 1 gelesen. Ein Kurs in der nächsten Zeile braucht jetzt Nachkommastellen. Ergebnis 0,9569. | testOrderNumberIsNotAnExchangeRate |

Die fünf Tests zu N1 bis N4 scheitern nachweislich am alten Stand (hier ausgeführt). Bei E1 bis E8 ist das nicht einzeln ausgeführt: Sie rufen
meist Funktionen auf, die es vorher nicht gab. Tests mit Oberfläche oder Datenspeicher laufen erst auf GitHub.

## E8: Kann ein Kunde kurz eine leere Seite sehen?
Nach dem Quelltext nein. Die Begrüßung wird ohne Bedingung gezeichnet, das Depot zeigt entweder Positionen oder die Ansicht „leer“. Die einzige
Stelle, die eine Seite unsichtbar hält, gilt nur im Fotobetrieb. Im Protokoll standen beide Apps in Ruhe, ohne Rechenlast; betroffen war jeweils die
erste Aufnahme auf einem frisch gestarteten Testgerät. Das spricht für den Simulator, bewiesen ist es nicht. Ein eigener Test dafür fehlt.

## Musterbelege (Stand Runde 16 → jetzt)
| | Deutschland | Schweiz |
|---|---|---|
| Stückzahl richtig, ohne Frage | 595 → 607 | 621 → 634 |
| Stückzahl falsch, ohne Frage | 13 → 9 | 9 → 5 |
Kein vorher richtig gelesener Beleg wurde schlechter. Fremder Betrag getippt, ohne Warnung: Deutschland 16 → 13, Schweiz 1 → 1.

## Geänderte alte Tests
- `WirkungTests.testHoldingPathOnlyWhenTheRowsAddUp`: Nach einem Teilverkauf verlangte er keinen Betrag; E4 verlangt ihn. Jetzt wird der Wert geprüft.
- `OberflaecheTests.testMissingTaxCanBeNone`: Reihenfolge jetzt Steuern zuerst, weil „Kapitalertragsteuer“ auf dem Beleg steht (E2).

## Entscheidungen
- Ausweg bei Fehlalarm: „30,00 € stimmt“ steht klein unter dem Feld. Ohne ihn käme niemand weiter, falls die Warnung einmal irrt.
- Umgeordnet werden nur die Abzüge untereinander, damit die Felder beim Antworten nicht springen.
- Steht ein Beleg mit drei oder mehr Wertpapieren da und ist die Stückzahl nicht bewiesen, bleibt sie leer.

## Fotos
Neu: gerollte Seiten bei größter Schrift (Position, Auswertung, Prüfseite, Position dunkel), Anbieter dunkel, Dollar-Warnung dunkel,
11-ein-beleg-groesste-schrift. Die Dollar-Warnung bei größter Schrift zeigt jetzt den Anfang, nicht das Ende der Seite.

## Offen
- Falsche Stückzahl ohne Frage bleibt bei vier Anleihen mit Einstellung Deutschland (ingdiba/Kauf12, 17, 18, 20: Nennwert statt Stück) und bei fünf Kontoauszügen von sbroker (beide Länder).
- Die Farben ab der sechsten Position sind weiter ein gemeinsames Grau.

## Nachbesserung (28.12., nach der Nachprüfung)
**Stand:** `f3b7f0b7ffeb645ac35db04b4aff156481964c2f`, Prüfzweig `71f90d0b7a868c32b5c89d9fe188d19e02f905b3`, neuer CI-Lauf **52205393642**. Der alte CI-Lauf 52200299741 ist
zum Abbruch gemeldet. Der Fotolauf 52200484060 bleibt; er zeigt den Stand `644f5d14b`, an den Motiven ändert sich nichts.
- **T1:** Beide Tests übergeben die Schritte jetzt neuester zuerst und liefen hier unter Linux ohne Fehler (ohne die Zeilen, die `PositionView` brauchen).
  In der App ruft nur `PositionView.swift:34` `bestandsweg` auf, mit umgedrehter Liste, also richtig. Die Reihenfolge steht jetzt im Kommentar.
- **N5:** Ein Tag unter „Wir haben für Sie gekauft“ ist keine Stückzahl. Test: testDateBelowTheHeadlineIsNotAPieceCount.
- **N6:** Bei Kauf und Verkauf zählen Zeilen mit „Bestand“ oder „bisher“ nicht, bei Ausschüttungen weiter schon. Test: testHoldingIsNotTheTradedAmount.
- **N7:** Bei 0 € Kosten steht keine Zahl da. Test: testAnalysisRowShowsRealCosts, erweitert.
- Tests zu N5 und N6 scheitern am vorigen Stand. Die Lesung der 2.882 Musterbelege ist unverändert.
- Berichtigung: „Kein vorher richtig gelesener Beleg wurde schlechter“ gilt nur für Käufe und Verkäufe (siehe Nachprüfung, Abschnitt c).
