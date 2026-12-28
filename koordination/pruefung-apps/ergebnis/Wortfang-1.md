# Wortfang (Pictolex), Lauf 1: N1, N2, K1–K10 und zwei kleine Verluste

Bericht des Bauers, 28.12.2026. Ob es reicht, entscheidet ein anderer Prüfer.

## Stand

- App-Zweig `claude/sprachen-leitbild`: **a5f19f37658e46bd122facad0c7e3dd51122cce9** (vorher 6b0a28c45), gepusht. Die Änderungen stehen in 30a11ce71, der letzte Commit ändert nur eine Zeile im Verlauf.
- Prüfzweig `claude/pruef-wortfang1`: **d2c3f64e020468df176d088f6df111e1d3baa964** (derselbe App-Stand, dazu Intel-Mac, 150 Minuten, nur Wortfang).

## Prüflauf

| Lauf | Was | Ergebnis |
|---|---|---|
| GitHub 52192697756 | Bau und Tests | gestartet, nicht abgewartet |
| GitHub 52192696943 | voller Fotosatz, ein Mac | gestartet, nicht abgewartet |

**Die Ansichten sind noch nirgends übersetzt.** Unter Linux lief nur die Lernlogik mit dem Speicher: 71 Tests, 0 rot (17 neue, 54 alte; Bild- und Apple-Bausteine nachgebaut). Nicht dabei: 1 neuer Test (Netzdienst fehlt) und 29 alte. Die Ansichten sind nur auf Schreibfehler im Aufbau geprüft. `check_strings.py`: „Übersetzungen OK“.

„Gegenprobe“ heißt: mit altem oder absichtlich verfälschtem Verhalten gerechnet, der Test scheitert.

## Je Punkt

Alle Tests in `Tests/NachpruefungTests.swift`.

| Punkt | Änderung | Test | Gegenprobe |
|---|---|---|---|
| N1 | Ohne Adresse des Netzdienstes gibt es kein Ergebnis; der Kern meldet „Die Auswertung ist noch nicht eingerichtet“ und zählt nichts. Beispiel nur in der Entwicklerfassung mit `-shotScan YES`; die Marke steht dann oben unter dem Titel | `testExampleOnlyOnRequest`, `testWithoutServiceTheAppSaysSoAndCountsNothing` | erster scheitert; zweiter nicht gerechnet (braucht den Kern). Er belegt den Abbruch ohne Ergebnis; dass der Zähler gleich bleibt, folgt aus dem Quelltext des Kerns |
| N2 | Grund C617.1 (Dateizeiten) ergänzt | `testPrivacyFileNamesBothReasons` | scheitert |
| K1 | Neuer Artikel oder neues Wort zieht Geschlecht, Mehrzahl und Satz mit; was sich nicht sicher ableiten lässt, fällt weg. Gilt auch für dasselbe Wort in anderen Fotos | `testCorrectedArticle…`, `testCorrectionKeeps…`, `testCorrectionReaches…` | scheitert |
| K2 | Artikel, Geschlecht, Mehrzahl und Wort werden gegeneinander und gegen sichere Regeln, kurze Listen und das Startpaket geprüft; Widerspruch heißt „bitte prüfen“ mit eigenem Satz | `testContradictionsAsk…`, `testCheckedWordsRaiseNoAlarm` (Startpaket und Beispiele, 8 Sprachen) | erster scheitert; zweiter schützt vor Fehlalarm |
| K3 | Gleiches Wort heißt: gleiche Schreibweise mit Akzenten und gleiche Übersetzung. Nachsicht nur beim Tippen | `testWordsThatDifferOnlyByAccentOrMeaningAreTwo` | scheitert |
| K4 | Löschen fragt nach: „In allen Fotos“ oder „Nur in diesem Foto“ | `testDeletingAWordFromAllPhotosOrOnlyOne` | scheitert |
| K5 | Jede Antwort zählt sofort, Paare je Wort; mit der letzten Antwort ist die Runde gezählt | `testAnswerCountsBeforeContinue` | scheitert |
| K6 | Angefangene Runde bleibt für heute gemerkt | `testInterruptedRoundContinues` (auch nach Neustart) | scheitert |
| K7 | Runden zählen je Lernsprache; Serie und Erinnerung gemeinsam | `testRoundsCountPerLanguage`, `testOldRoundsKeepCounting` | scheitert |
| K8 | Anderes gelerntes Wort mit gleicher Übersetzung ist „auch richtig“; Apostroph darf fehlen | `testSynonymAndMissingApostropheAreRight` | scheitert |
| K9 | Datenblatt, Zustimmung, Datenschutzseite (DE, EN) und Store-Texte (8 Sprachen) nennen App-Sprache und Land; der Satz „Nur das Foto geht …“ ist berichtigt | `testDatasheetNamesCountryAndAppLanguage` (nur App-Texte) | scheitert |
| K10 | Platzhalter bleibt, braucht die Angaben des Inhabers | kein Test | – |
| Wochenzahl | „In den nächsten 7 Tagen sind n Wörter dran“ unter „Morgen fehlen n“, wenn heute alles geschafft ist | `testWeekNumberCountsEachComingWordOnce` | scheitert |
| Dauer | „Runde 1 von 2 · etwa 5 Minuten“ auf „Heute“ | `testRoundLengthFollowsTheNumberOfWords` | scheitert |

## Entscheidungen

- **Alte Daten:** Wörter und Lernstände werden unverändert gelesen. Alte Runden ohne Sprache bekommen die einzige Sprache, in der an dem Tag geübt wurde; sonst zählen sie wie bisher für jede.
- **Schon gespeicherte Wörter** werden nicht nachträglich auf „bitte prüfen“ gesetzt.
- **Folge von K3:** Haben zwei Kopien verschiedene Übersetzungen (etwa nach Wechsel der Erklärsprache), gelten sie als zwei Wörter. Ihr Lernstand bleibt, sie laufen ab dann getrennt.
- **Wischen zum Löschen** in einem Foto meint nur dieses Foto und fragt nicht nach.
- **Dauer** ist die Annahme des Tagesziels (8 Wörter = 5 Minuten), nicht gemessen.
- Kern, Proxy und gemeinsame Skripte unverändert. Kein alter Test geändert oder entfernt.

## Vor dem Hochladen

1. **Proxy-Rezept Fassung 3 vor der App veröffentlichen.** Vom Bauer nicht veröffentlicht.
2. Name, Anschrift und E-Mail des Inhabers in `docs/wortfang/privacy.html` eintragen (K10).
3. Adresse des Netzdienstes muss im Bau stehen, sonst gibt es seit N1 kein Ergebnis zu Fotos.

## Offen

1. Beide Läufe abwarten; bei Rot nachbessern.
2. Fotos einsammeln und ansehen, bisher ist keines angesehen. Besonders: „Heute“ mit Dauer (auch größte Schrift), Ergebnis mit Marke, Rückfrage beim Löschen (wird im Fotosatz nicht aufgenommen).
3. Neue Texte in FR, ES, IT, PT, NL und PL hat kein Muttersprachler gelesen.
4. Die Kopfzeile „Bei n ist sie unsicher“ zählt auch Wörter, bei denen nur unsere Prüfung den Widerspruch fand; der Satz am Wort nennt den richtigen Grund.
