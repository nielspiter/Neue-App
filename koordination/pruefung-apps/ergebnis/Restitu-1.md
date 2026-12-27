# Restitu, Lauf 1 (Bericht des Bauers, 27.12.2026)

App-Zweig `claude/sammelklagen-leitbild`, Stand `2f452dda5`. Prüfzweig `claude/pruef-restitu1`, Stand `0418b36fa` (gleicher App-Code, nur Prüf-Einstellungen).

## Prüflauf
- Tests: Laut Koordinator auf dem Mac des Inhabers mit `0418b36fa`: 171 Tests, 0 Fehler (StoreFlowTests dort ausgelassen, falls vorhanden). Ich habe diesen Lauf nicht selbst gesehen.
- GitHub-Testlauf 52179106277 kam nicht an einen Mac (nur Warteschlange). Ich habe ihn abgebrochen, damit nur ein Lauf wartet. Es gibt also kein GitHub-Testergebnis.
- Vorab unter Linux: 19 der 22 neuen Tests (ohne Kamera, Listen-Laden, Datenschutz-Datei und die Oberflächen-Zeilen). 18 ohne Fehler; in `testLetterLanguageAndCompanyAddress` scheiterte eine zu enge Datumsprüfung. Test angepasst, danach nicht mehr unter Linux gelaufen, aber im Mac-Lauf enthalten.
- `check_strings.py`: Übersetzungen OK. `pruefe_verfahren.py`: Liste OK, 7 Klagen.
- Fotosatz: angefordert (GitHub-Lauf 52183256215), Ergebnis offen. **Kein Foto dieses Standes ist angesehen.**

## Punkte (Tests in `Tests/NachpruefungTests.swift`)
Dass jeder Test ohne die Änderung scheitert, habe ich nicht durch einen Lauf gegen den alten Stand gezeigt; viele nutzen neue Funktionen und ließen sich dort gar nicht übersetzen.

| Punkt | Änderung | Test |
|---|---|---|
| N1 | Nächstliegender Tag statt Vorjahr. Anderes Jahr oder über 60 Tage entfernt: Tage mit Jahr zeigen, bestätigen lassen. Absagen bis 13 Monate voraus; ab 14 Tagen vorher steht die Ankündigung fest, sonst nur mögliche Antworten. Bahn im Voraus: Erstattung statt Betrag | `testPassYearIsNeverSetSilently`, `testCancelledInAdvance`, `testRailCancelledInAdvanceNamesTheRefund` |
| N2 | Land von Abfahrt und Ankunft wird bei Bahn und Bus gefragt. Bahn nur EU–EU, Bus mit einem Ende in der EU, sonst „Dafür haben wir keine geprüfte Regel.“ Bahn außerhalb Deutschlands mit Vorbehalt zu Regionalzügen; Zeitkarten-Beträge nur Deutschland | `testCountriesDecideTheRule`, `testCountryListIsComplete` |
| N3 | Reise und Vorfall ändern über dieselben Schritte wie beim Prüfen; Betrag, Gründe, Frist, Brief neu. Verschickter Brief bleibt, ist „überholt“, neuer Brief ersetzt das Anmahnen, alter bleibt nachlesbar | `testEveryChangeRecalculates`, `testSentLetterStaysAndIsMarkedOutdated`, `testOlderCaseKeepsItsProof`, `testBackupKeepsTheNewFields` |
| N4 | „Keine Wahl angeboten“ nur nach „Nein“. Ausfall/Nichtmitnahme: „hatte eine Buchung“ statt „war Fluggast“. Keine Ankunft ohne Zeitangabe. Zusätze wie „gültige Fahrkarte“ und „einzige Buchung“ entfernt. Alle Briefsätze in 8 Sprachen durchgesehen | `testLetterClaimsOnlyWhatWasSaid`, `testDelayWithoutTimeIsAGap` |
| N5 | Verjährungs-Erinnerung bleibt nach Absage (Flug) | `testLimitReminderSurvivesARejection` |
| N6 | Datei-Zeitstempel C617.1 in `PrivacyInfo.xcprivacy` | `testPrivacyManifestNamesFileTimestamps` |
| K1 | My BahnCard nicht aufgenommen: Klage vor dem OLG Frankfurt berichtet, Aktenzeichen und Registereintrag nicht belegbar | – |
| K2 | Unter 4 € auch bei höherer Gewalt „sammeln“ | `testSmallSeasonAmountIsCollectedAlsoWithForceMajeure` |
| K3 | Erledigte, schon gezeigte Mitteilungen werden entfernt | `testSettledNotificationsAreRemoved` |
| K4 | Verpasster Erinnerungstag: nächster Morgen, solange die Frist läuft | `testMissedReminderComesTheNextMorning` |
| K5 | Kamera nicht erlaubt: eigener Hinweis mit Weg in die Einstellungen | `testCameraStates` |
| K6 | Kein doppeltes Kürzel („LH LH1172“) | `testCarrierCodeIsNotDoubled` |
| K7 | Liste gilt erst nach Erfolg als geladen | `testListIsLoadedAgainAfterAFailure` |
| K8 | Datenblatt nennt auch das Laden beim Start | nur Text |
| K9 | Briefsprache je Akte, Anschrift des Unternehmens freiwillig | `testLetterLanguageAndCompanyAddress` |
| K10 | Der geteilte Wortlaut mit seinem Datum wird als Beleg gesichert | `testTheSharedTextIsTheProof` |
| K11 | Angemeldete Klagen belegen den Gratis-Platz nicht | `testRegisteredClaimsLeaveTheFreePlace` |
| K12 | VORSTELLUNG, BEGRUENDUNG, APP.md, Datenschutz-Angaben nachgezogen | – |

## Entscheidungen
- VO (EU) 2026/2202: Geltungstag 23.10.2027 über EFTA gefunden. 9 Monate und Halbierung bis 4 Stunden fand ich nur in Ratgebern, der Verordnungstext war gesperrt (eur-lex.europa.eu). Flüge ab diesem Tag bekommen deshalb keinen Betrag; die 9 Monate stehen nur als vorsichtiger Rat da.
- „Schon angemeldet“ öffnet keine Bezahlseite mehr.
- Neues Foto `11b-bahn-eintippen`.

## Geänderte bestehende Tests
- `testLawChangesOnTravelDay`: erwartete 200 € nach neuem Recht, jetzt 0 € mit Hinweis. `testLimitsOnTheStartAreAlwaysNamed`: erwartet dort jetzt „2026/2202“ statt „4“. Grund: unbelegte Werte. **Bitte gegenprüfen.**
- Drei Bahn- und Bus-Tests nennen jetzt Länder; ihre Erwartungen sind gleich. Ein Test umbenannt (`testBoardingPassDateIsTheNearestDay`).

## Offen
- Fotos ansehen, bevor der Lauf beurteilt wird.
- Belege: Text der VO 2026/2202; Ausnahmen einzelner Staaten bei der Bahn; Art. 2 VO 181/2011 nur über eine Suchzusammenfassung belegt; Regeln für Schweiz, Großbritannien und Norwegen fehlen.
- Name und Anschrift des Anbieters (Inhaber), Muttersprachler- und Rechtsprüfung der neuen Texte.
- Kern, Proxy und gemeinsame Skripte: nicht geändert (nur im Prüfzweig die vorgesehenen Einstellungen).
