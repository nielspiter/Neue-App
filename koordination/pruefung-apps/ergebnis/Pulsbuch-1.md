# Pulsbuch (TensiNote), Lauf 1: Bau nach der Nachprüfung

**Stand:** App-Zweig `claude/blutdruck-leitbild`, Commit `0bb9491260d632f891fd30d1fdaa338841c45f81` (vorher 2f975d312).
**Prüflauf:** Zweig `claude/pruef-pulsbuch1`, Commit `e49b66c5dedb5a2147ddc1ee779ad262580665fd`. Bau und Tests: Lauf 52193125384. Voller Fotosatz: Lauf 52193124024.
**Beide abgebrochen, bevor ein Bau begann** (überholt durch die Nachbesserung unten).
**Vorher selbst geprüft:** Texte-Prüfung in Ordnung. 18 der 23 neuen Tests liefen vorab unter Linux mit nachgebauter Datenbank in drei Zeitzonen
(649 Prüfungen, keine Abweichung). Die App selbst, die Ansichten, das PDF, das Öffnen älterer Daten und die vorhandenen Tests sind noch nirgends
gebaut oder gelaufen. Der Kern ist unverändert.

Alle neuen Tests stehen in `Apps/Pulsbuch/Tests/SicherheitTests.swift`. Vorhandene Tests sind unverändert. Dass jeder neue Test am alten Stand
scheitert, wurde nicht einzeln ausprobiert; viele rufen Teile auf, die es vorher nicht gab.

## Schwere Punkte
| Punkt | Änderung | Test |
|---|---|---|
| N1 Ziel | Zielfrage und Zielseite sagen: Ziel für Messungen zu Hause, mit der Praxis absprechen. Ziel über 135/85 (z. B. 140/90) bleibt gespeichert und sichtbar, wird aber nirgends verglichen; Hinweis an Zielfrage, Zielseite, Einstellungen, Plan, Heute und im PDF. Gilt auch für schon gespeicherte Ziele. | `testInTargetNeverContradictsTheGuide`, `testPracticeTargetInPDFIsNotCompared`, `testGoalTextsNameHomeInEveryLanguage` |
| N2 Notruf | Nach der Ländereinstellung des iPhones, nie nach der Sprache: EU 112, CH 144, GB 999, US/CA/MX 911, BR 192, AU 000, NZ 111, sonst „örtlicher Notruf“. | `testEmergencyNumberFollowsTheCountry`, `testNoLanguageCarriesItsOwnNumber` |
| N3 Datenschutz-Datei | Grund für Dateizeiten (C617.1) ergänzt. | `testPrivacyFileNamesFileTimestamps` |

## Kleine Punkte und Auftrag
| Punkt | Änderung | Test |
|---|---|---|
| Warnhinweis | Steht auf „Heute“, bis er geschlossen wird, auch nach niedrigeren Werten, Neustart und Tagen. Beim Eintragen nimmt ein halb getippter Puls ihn nicht weg. Solange er offen ist, kein „Im Ziel“. | `testNoticeStaysUntilClosed`, `testClosedNoticeStaysClosedAndNextOneOpens`, `testEntryNoticeDependsOnBothValuesOnly`, `testNoVerdictWhileResting` |
| Feier, Bewertungsfrage | An Tagen mit sehr hohem Wert (egal bei welcher Person) keine Feier, kein Abzeichen, keine Bewertungsfrage. | `testQuietDay` (nur die Regel und die Abzeichen; Feier und Bewertungsfrage in der Ansicht haben keinen Test) |
| Apple Health | Ein Eintrag von Hand steht für höchstens eine Messung. Zwei gleiche Messungen bleiben zwei, gleiche Werte im selben Augenblick sind eine. Puls wird nur noch zu neuen Messungen gesucht. | `testTwoEqualMeasurementsAreBothKept`, `testSameMomentIsOneMeasurement`, `testRepeatedImportAddsNothingTwice` |
| Speichern, Ändern, Löschen | An einer Stelle gebündelt; schlägt das Schreiben fehl, bleibt alles wie vorher. | `testSaveChangeDelete`, `testFailedWriteChangesNothing` |
| Person entfernen, Tabelle | Nur deren Messungen gehen; die Hauptperson bleibt. | `testRemovePersonTakesOnlyTheirReadings` |
| Alle Daten löschen | Entfernt auch Sprache, Zähler und alle Schalter. | `testEraseEverythingLeavesNothing` |
| Ältere Daten | Kein Umbau der Datenbank. | `testOldDatabaseOpensWithoutLoss` |
| Reise, Zeitumstellung | Neueste Messung nach wirklicher Zeit; Uhrzeit am Messort auch rund um die Umstellung richtig. | `testNewestIsByRealTimeAfterFlyingWest`, `testWallTimeAcrossClockChange`, `testWeekAcrossClockChange` |
| Prozent im Bericht | 249 von 250 sind 99 %, nicht 100 %. | `testPercentNeverRoundsUpToAll` |
| Texte, Papiere | „Europäische Leitlinien“ in allen Sprachen, Satz zur Schwangerschaft, STORE.md in 8 Sprachen, SOLL.md, APP.md, UEBERGABE.md. Zwei Fotos der Liste getauscht oder ergänzt (Zielfrage mit 140/90, Heute mit sehr hohem Wert statt drittem Tag). | Texte-Prüfung |

## Entscheidungen
- Die Karte 140/90 bleibt wählbar. Eine stille Umrechnung gibt es nicht, ein Urteil dazu auch nicht.
- Der Hinweis öffnet sich nur bei Messungen der letzten 24 Stunden, nicht bei nachgetragenen alten Werten.
- Schwangerschaft: überholt, siehe N4 in der Nachbesserung.

## Offen
- **Fachlich gegenlesen** vor dem Verkauf: Satz zur Schwangerschaft (neue Fassung unten) und Notruf-Liste. Die amtlichen Seiten ließen sich hier nicht öffnen; gelesen
  wurden nur Auszüge in der Suche (EU-Kommission, ch.ch, nhs.uk, cdc.gov, alberta.ca, gob.mx, gov.br, healthdirect.gov.au, govt.nz, AWMF).
- Texte in den sieben anderen Sprachen hat keine Muttersprache gegengelesen.
- Ohne Test: Erinnerungen, echtes Lesen und Schreiben in Apple Health, Tippen durch die Ansichten.
- Nach „Alle Daten löschen“ bleibt ein Zähler des Kerns für die Bewertungsfrage bis zum Neustart im Arbeitsspeicher (nur mit Kern-Änderung lösbar).
- Name, Anschrift, E-Mail und Verkaufsländer sind weiter offen.
- `scripts/aktive_apps.txt` auf dem App-Zweig vor dem Einmischen zurücksetzen (stand schon vorher so).

# Nachbesserung vom 28.12. (N4 und R1 bis R6)

**Stand:** App-Zweig `claude/blutdruck-leitbild`, Commit `59774df27b89f0e77b7f50e3be76493272933fdb`.
**Prüflauf:** Zweig `claude/pruef-pulsbuch2`, Commit `1437298b207cd907bf65e8e23054c40c4fb0c21a`. Bau und Tests: Lauf 52195166486. Voller Fotosatz: Lauf 52195165363.
Bau und Tests abgebrochen, bevor der App-Bau begann (überholt durch die zweite Nachbesserung). Im Fotolauf ist **die App mit Xcode fehlerfrei gebaut**; die Fotos selbst standen noch aus.
**Vorher selbst geprüft:** Texte-Prüfung in Ordnung. 22 der jetzt 27 Tests in `SicherheitTests.swift` liefen unter Linux mit nachgebauter Datenbank in
drei Zeitzonen (679 Prüfungen, keine Abweichung). Texte in 8 Sprachen, PDF, Datenschutz-Datei und ältere Daten prüft erst der Lauf auf GitHub.
Die App ist weiter noch nirgends gebaut. Der Kern ist unverändert.

| Punkt | Änderung | Test |
|---|---|---|
| N4 Schwangerschaft | Satz in 8 Sprachen neu, wie vorgegeben: eigene Grenzen, ab 135/85 zu Hause die Praxis anrufen, ab 160/110 sofort Hilfe, die Praxis geht vor. Durchgesehen: Der Satz steht nur in der Anleitung; Warnhinweis, PDF, Mitteilungen und Store-Text nennen die Schwangerschaft nicht. | `testGoalTextsNameHomeInEveryLanguage`: 135/85 und 160/110 ja, 140/90 nein, je Sprache |
| R1 Grund | Verlauf, Tagesblatt und Bericht nennen denselben kurzen Grund wie „Heute“. | `testHigherTargetCountsOnlyWhenConfirmed` (nur der Satz; dass er auf den drei Seiten steht, hat keinen Test) |
| R2 Notruf | Unter dem Hinweis klein: „Notruf Schweiz: 144. Im Ausland: örtlicher Notruf.“ Kein Standort. Ohne bekannte Nummer entfällt die Zeile. | `testEmergencyNumberNamesItsCountry`, `testNoLanguageCarriesItsOwnNumber` |
| R3 Kopie | Ist eine von zwei gleichen Messungen im selben Augenblick gelöscht, berichtigt oder zugeordnet, kommt die andere nicht als neue. | `testDeletedCopyStaysDeleted` |
| R4 Höheres Ziel | Schalter „Meine Praxis hat dieses Ziel für zu Hause genannt“ an Zielfrage und Zielseite, ab Werk aus. Nur mit ihm wird verglichen. Ändert man die Zahlen, ist neu zu bestätigen. Alte Ziele gelten als nicht bestätigt. | `testHigherTargetCountsOnlyWhenConfirmed` (Regel und Speichern, nicht das Antippen) |
| R5 Sehr hoher Einzelwert | Eine solche Tageszeit zählt nicht als „Im Ziel“: Zählung, Punkte im Verlauf und in der Wochenliste, PDF. „Heute“ zeigt dann kein Urteil. | `testVeryHighReadingIsNeverInTarget` |
| R6 Leere Zeile | Entfernt. | `testHigherTargetCountsOnlyWhenConfirmed` |

**Entscheidungen und Rest**
- Die Diagramme zeigen weiter das reine Mittel. Bei R5 kann dort also ein Punkt in der Zielfläche stehen, den die Zählung nicht mitzählt.
  Das Mittel der ganzen Woche und der Zeitraum-Vergleich sind ebenfalls unverändert.
- R4 hatte hier noch keine Obergrenze; behoben mit N5 unten.
- R3: Rundet eine App die Zeit auf Minuten, stehen weiterhin beide Messungen da. Sie zusammenzulegen könnte eine echte Messung verlieren.
- N4: Der Warnhinweis beginnt für alle bei 180 oder 110. Er weiß nichts von einer Schwangerschaft und meldet sich deshalb bei 160 bis 179 oben
  nicht. Wie vorgegeben wurde dafür keine Funktion gebaut.
- Kein neues Foto für R1 und R4 mit Schalter an; die Zielfrage mit 140/90 zeigt den Schalter ausgeschaltet.

# Zweite Nachbesserung vom 28.12. (N5 und R7)

**Stand:** App-Zweig `claude/blutdruck-leitbild`, Commit `fe37a0d05ad96d3d926e0137c2a59b8976912122`.
**Prüflauf:** Zweig `claude/pruef-pulsbuch3`, Commit `61e412a0cceae53cd03513d823e6906a0b7ddc69`. Bau und Tests: Lauf 52198062563, gestartet, **ein Ergebnis liegt noch nicht vor**.
**Vorher selbst geprüft:** Texte-Prüfung in Ordnung. 23 der jetzt 28 Tests in `SicherheitTests.swift` liefen unter Linux mit nachgebauter Datenbank in
drei Zeitzonen (30.522 Prüfungen, keine Abweichung). Mit Xcode gebaut ist bisher nur der Stand davor (`59774df27`, im Fotolauf 52195165363). Kein Test der App
ist bisher auf GitHub gelaufen. Der Kern ist unverändert.

| Punkt | Änderung | Test |
|---|---|---|
| N5 Obergrenze | Der Schalter erscheint nur bei Zielen bis 145/85. Höhere bleiben gespeichert, werden aber nie verglichen, auch nicht mit gespeicherter Bestätigung. Dazu der Satz „Ziele über 145 oben oder 85 unten vergleicht TensiNote nicht.“ | `testConfirmedTargetHasALimit`: alle einstellbaren Ziele, mit und ohne Bestätigung; `testPracticeTargetInPDFIsNotCompared` mit 180/110 |
| N5 Hinweis bleibt | Bei bestätigtem Ziel steht weiter „Zu Hause gilt ein Mittel ab 135/85 als erhöht.“ (Zielfrage, Zielseite, Einstellungen, Plan). | `testConfirmedTargetHasALimit` |
| N5 eine Stelle | Nur `TargetRange.compared` entscheidet. Alle Ansichten nutzen es über `Person.homeTarget`, das PDF direkt. Mitteilungen nennen weder Werte noch Ziel und vergleichen nichts. | wie oben |
| R7 | „Eine Messung war sehr hoch, deshalb nicht im Ziel.“ auf Heute (statt des Urteils und unter der Woche), in Verlauf, Tagesblatt, Bericht, PDF und Wochenabschluss, nur wo Mittel und Zählung auseinandergehen. | `testVeryHighReadingIsNeverInTarget` (die Regel; die Anzeige auf den Seiten hat keinen Test) |

**Entscheidungen und Rest**
- Die Karte 140/90 lässt sich nicht mehr bestätigen, weil 90 über 85 liegt. Sie bleibt wählbar und wird gespeichert, aber nicht verglichen.
- Der Satz nennt beide Zahlen einzeln (145 oben, 85 unten) statt „145/85“, damit er auch bei 140/90 verständlich ist.
- Die Punkte in den Diagrammen bleiben, wo das Mittel liegt; der Satz erklärt den Unterschied.
- Quelle der Grenze: NICE NG136, vom Nachprüfer nur als Suchauszug gelesen. Vor dem Verkauf fachlich gegenlesen.
- **Foto später neu:** `z0-frage-ziel` (Hinweistext geändert). Die übrigen Motive der Liste sind von N5 und R7 nicht betroffen. Der Schalter und der neue
  Satz aus R7 sind auf keinem Foto der Liste.
