# Wohnidee (Etapio), Lauf 1: Bericht des Bauers

Stand: `claude/einrichten-leitbild`, Commit `d09797e21385e004a8edd3312db9218fab5eafb3` (Basis c22d7d7b8), [skip ci]. Auftrag: nachpruefung/Wohnidee.md, N1–N6, K1–K12 und die beiden kleinen Verluste.

## Prüflauf
- **Mit Xcode steht noch kein Ergebnis fest.** Prüfzweig `claude/pruef-wohnidee1`, Commit `0d5cedf7107b15404963556231d3e1bdbb58a2be` (App-Stand d09797e21; geändert nur Intel-Mac und 150 Minuten; die Liste stand schon auf „Wohnidee“).
  - Bau und Tests: Lauf **52193501918** (CI). Übersetzungen und Proxy erfolgreich, der App-Bau stand bei der Übergabe noch aus.
  - Voller Fotosatz: Lauf **52193500966** (Bildschirmfotos), gestartet, noch ohne Fotos.
- **Die Oberfläche (SwiftUI) und die Speicherteile (SwiftData) wurden hier nur auf Schreibfehler gelesen, nicht auf Typfehler geprüft.** Dort sind Baufehler am ehesten möglich.
- Hier unter Linux: Rechenteile mit einfachen Ersatzteilen übersetzt. 23 der 36 neuen und 17 der 79 vorhandenen Tests ausgeführt, kein Fehler. Die übrigen brauchen iOS und liefen noch nie.
- Gegenprobe an den Rechenteilen: 11-mal je eine Änderung zurückgenommen, 10-mal scheiterte ein passender Test. Ausnahme: „Betrag setzt Gekauft“ ist doppelt abgesichert (Eingabe und Rechnung), eine Rücknahme allein bleibt folgenlos und unbemerkt. Für die 13 nicht ausgeführten Tests gibt es keine Gegenprobe.
- `check_strings.py`: Übersetzungen OK. Vorhandene Tests unverändert, neue in `Tests/WohnideeLauf1Tests.swift`. Kern, Proxy, gemeinsame Skripte und testflight.yml unverändert.

## Je Punkt
„(offen)“ = Test geschrieben, aber noch nie gelaufen.

| Nr. | Änderung | Test |
|---|---|---|
| N1 | Das Beispiel gibt es nur noch bei automatischen Bildschirmfotos. Ohne KI-Adresse sagt die App, dass es gerade nicht geht; nichts wird gezählt | testWithoutServiceNoExampleIsReturned, testScanFlowWithoutServiceFailsAndCountsNothing (ganzer Ablauf; wird übersprungen, falls der Testlauf kein Fenster hat), testMissingServiceIsSaidPlainlyInEveryLanguage, testWithoutNetworkTheReasonIsNamed (alle offen) |
| N2 | Maße werden mit der Farbprobe gesichert. Ohne eigene Eingabe steht „angenommen“, und die Menge kommt nicht auf die Einkaufsliste. Alte Mengen ohne Maße bleiben; eine kleinere neue Menge wird benannt | testAssumedPaintIsNeverSavedAsTheUsersOwn, testOwnWallsSurviveReopening, testOldLitresAreKeptAndNeverSilentlySmaller |
| N3 | Ein Stand je Posten (offen, gekauft, bezahlt) für Budget und Einkaufsliste. Betrag eintragen heißt gekauft. Beim Zurücknehmen fragt die App nach Kauf und Betrag | testEveryStateMeansTheSameForBudgetAndShopping, testTakingBackNeverLeavesAPaidOpenItem, testReopeningOnlyTheStepKeepsThePurchase, testAnAmountInTheEditorMeansBought, testEditingADoneStepKeepsTickAndPurchaseTogether, testOldPaidStepsWithoutTickAreReadAsPaid |
| N4 | Höchstens zwei kurze Sätze am Schritt: Strom, Kippen, Bohren, Leiter, Fassade. Lampen heißen „mit Stecker selbst machbar“ | testSafetyStandsWhereTheWorkIs, testSafetyTextsAreShortInEveryLanguage, testLampsAreNotPromisedAsDoItYourself |
| N5 | C617.1 ergänzt, dazu Gerätekennung und Angaben zum Raum | testPrivacyFileNamesWhatIsSentAndRead (offen) |
| N6 | Rückfrage nur bei echten Änderungen. Der Vorschlag wird gesichert, bevor er zählt; schlägt das fehl, zählt er nicht. Sichern ohne Tipp behält Farbton und Menge | testOnlyRealChangesAsk, testSavingAfterAProgressPhotoKeepsToneAndLitres; testFinishedProposalSurvivesARestart (echte Datei), testDraftIsUpdatedFinishedOrDiscarded (offen) |
| K1 | Cent-Beträge in allen Schreibweisen, auf ganze Euro gerundet; Feld mit Komma-Tastatur | testAmountsWithCentsInEveryWriting, testAmountsRoundTripInEveryLanguageAndRegion (8 Sprachen, 13 Regionen), testFieldsAreFilledWithoutSeparators |
| K2 / Verlust 1 | Satz zum Budget ist zurück: passt, könnte darüber liegen, liegt darüber | testBudgetSentence (offen) |
| K3 | Liste, Summe und geteilter Text sagen „geschätzt“ oder „bezahlt“ | testShoppingSumOverSeveralRooms |
| K4 | „Anderen Stil probieren“ nimmt das neueste Foto; neue Räume heißen „Wohnzimmer 2“ | testRoomsGetDifferentNames (nur der Name; **Fotowahl ohne Test**) |
| K5 | Beim neuen Foto fragt die App, ob es derselbe Ausschnitt ist; sonst fallen nur die Nummern weg | testAnotherViewRemovesOnlyTheNumbers |
| K6 | Maße als Zahl eingeben (392 cm oder 3,92 m), Möbel bis 6 m | testExactSizesCanBeEntered |
| K7 | Speicherfehler werden gemeldet | testFailedSavingIsReported (offen; **Anzeige ohne Test**) |
| K8 | „Was wird übertragen?“ nennt Sprache, Land und Gerätekennung; SOLL 8a nachgezogen | testConsentNamesEverythingThatIsSent (offen) |
| K9 | „Alle Daten löschen“ entfernt alle Merker, wartet, bis Blätter zu sind, und sagt vorher, was bleibt | testDeleteAllLeavesNoKeyBehind, testDeleteQuestionSaysWhatStays (offen; **das Warten nur am Gerät prüfbar**) |
| K10 | Store-Text und Datenschutzseite nennen die iCloud-Sicherung des iPhones | kein Test (reiner Text) |
| K11, K12 | Nicht geändert, siehe „Vor dem Hochladen“ | – |
| Verlust 2 | Knopf zum Kopieren der Farbcodes ist zurück | testPaletteTextForTheClipboardHasNamesAndCodes (offen; nur der Text, **nicht der Knopf**) |

Dazu Tests für bisher ungetestete Teile: Türen in linker und rechter Wand (testDoorsInTheSideWallsNeedTheirSwing), Abstände gedrehter Möbel (testDistancesOfTurnedFurniture).

Texte in 8 Sprachen; die Übersetzungen neben Deutsch und Englisch hat kein Muttersprachler gelesen.

## Entscheidungen
- Eine angenommene Farbmenge kommt erst auf die Einkaufsliste, wenn die Person die Wand selbst einstellt.
- Ein Schritt, der nur abgehakt ist (alte Daten ohne „gekauft“), zählt im Budget, steht aber nicht unter „Gekauft“. Ein vorhandener Test verlangt das.
- Ein nicht bestätigter, aber gesicherter Vorschlag bleibt nach einem Abbruch der App als Raum stehen. Wer ihn bewusst schließt und das bestätigt, löscht ihn.
- Beim Löschen aller Daten bleiben Gratiszähler, Gerätekennung, Abo und die Erinnerung vor Testende. Sonst gäbe es Gratisvorschläge ohne Ende, und die Erinnerung schützt vor ungewollten Kosten.
- Sicherheitshinweise erkennt die App an Schrittart und Wortstämmen im Namen. Ungewöhnliche Namen eigener Schritte können durchrutschen.
- Räume bleiben rechteckig (K6), alles andere wäre ein Umbau.
- Früher als Beispiel gesicherte Räume bleiben mit ihrer Kennzeichnung bestehen.

## Vor dem Hochladen
1. **KI-Adresse:** Der Ablauf zum Hochladen warnt ohne Adresse nur. Ein solcher Bau erfindet nichts mehr, kann aber auch keinen Vorschlag machen.
2. **KI-Rezept (K12):** Dieser Zweig hat Fassung 2 mit Stellen im Foto, der Sammelzweig (`870de4ef4`) Fassung 1 ohne. Wird der Dienst vom Sammelzweig veröffentlicht, fehlen Nummern im Foto und die automatische Farbprobe. Vorher abgleichen. Von mir wurde nichts veröffentlicht.
3. **Platzhalter (K11):** Name, Anschrift und E-Mail in `docs/wohnidee/privacy.html` und `support.html`.
4. **App-Datenschutz im Store:** Angaben wie im neuen Abschnitt von STORE.md eintragen.

## Offen
- Ergebnis der beiden Läufe, danach alle Fotos ansehen. Für neue Rückfragen und Meldungen gibt es keine eigenen Motive.
- Vorschlag für das KI-Rezept (Proxy, hier nicht geändert): Festanschluss von Strom nie als „selbst machbar“ einstufen. Bis dahin fängt es nur der Hinweis in der App ab.
- Nur am Gerät prüfbar: Kamera, Käufe, Erinnerung, Löschen bei zuvor geöffnetem Raum, echte KI-Antworten.

---

# Nachbesserung vom 28.12. (P1 bis P5)

**Gilt vor allem oben.** Stand: `claude/einrichten-leitbild`, Commit `e2d5dcf09a2caf172763fd0d1a7018623b2502db` (Basis d09797e21), [skip ci]. Auftrag: nachpruefung/Wohnidee.md, Abschnitt „28.12., Funktion nach Lauf 1“.

## Prüflauf
- **Mit Xcode steht weiter kein Ergebnis fest.** Prüfzweig `claude/pruef-wohnidee2`, Commit `1d8ac4ee3421091a8b4f6cb00593868f5f70d1a1` (geändert nur Intel-Mac und 150 Minuten).
  - Bau und Tests: Lauf **52197125068** (CI). Übersetzungen und Proxy erfolgreich, App-Bau wartet auf einen Mac.
  - Voller Fotosatz: Lauf **52197124335**, wartet auf einen Mac.
- Abgebrochen: 52193501918 und 52193500966. Bei beiden war der App-Bau bis zuletzt nur in der Warteschlange; Übersetzungsfehler konnten sie also noch nicht zeigen. Der gewöhnliche Abbruch blieb ohne Wirkung, deshalb der erzwungene.
- **Oberfläche und Speicherteile sind weiter nur auf Schreibfehler gelesen, nicht auf Typfehler geprüft.** Beim Nachlesen fiel ein Aufruf in IdeasView auf, der nicht gebaut hätte; er ist behoben. Weitere solche Fehler sind möglich.
- Hier unter Linux: alle 16 neuen Tests, dazu 23 aus Lauf 1 und 17 alte, kein Fehler. Gegenprobe: 15 Änderungen einzeln zurückgenommen, jedes Mal scheiterte mindestens ein Test.
- Jetzt 131 Tests im Quelltext (79 + 36 + 16). Vorhandene Tests unverändert. `check_strings.py`: Übersetzungen OK. Kern, Proxy und gemeinsame Skripte unverändert.

## Je Punkt
Tests in `Tests/WohnideeFarblisteTests.swift`.

| Nr. | Änderung | Test |
|---|---|---|
| P1 | Fehlt ein Schritt zum Streichen, fragt die App beim Sichern der Farbprobe: „Farbe auf die Einkaufsliste setzen“, „Nur hier merken“ oder „Abbrechen“. Der Schritt steht auch ohne Preis auf der Liste, als „Preis offen“ | testAmountReachesTheListOfARoomWithoutPaintStep, testDecliningAddsNothingAndCanBeDoneLater, testAgreementInTheProposalReachesTheRoom |
| P1 | Ein eigener Schritt „Wand streichen“ wird in 8 Sprachen erkannt und benutzt, auch wenn er erst später angelegt wird. Kommode, Tür oder Decke bekommen die Wandmenge nicht | testOwnPaintStepIsUsedInEveryLanguage, testOtherPaintJobsDoNotGetTheWallAmount, testAddedStepIsAWallStepInEveryLanguage |
| P1 | Der Satz beim Farbbedarf hat drei Fassungen, je nachdem, was beim Sichern passiert | testThePageOnlyPromisesWhatHappens |
| P1 | Budget, Kaufen, Zurücknehmen und Löschen bleiben stimmig. Fehlt der Farbpreis, steht „bis zu … übrig“ statt „mind.“ und unter der Summe „Dazu noch ohne Preis: 1“ | testPaintWithoutPriceKeepsBudgetHonest, testRemovingThePaintTestRemovesOnlyWhatTheAppAdded, testRandomSequencesKeepBudgetAndListsInStep |
| P2 | „Ohne Bohren“ löst in 8 Sprachen keinen Bohrhinweis mehr aus. Bei hohen Möbeln, „nicht ohne Bohren“ oder einem zweiten Bohren daneben bleibt er | testNoDrillingMeansNoDrillHint |
| P3 | Teppich, Pouf, Lowboard und Bett ohne Kipphinweis; Vorhänge und Fernseher an der Wand mit Bohrhinweis, je in 8 Sprachen | testFlatFurnitureDoesNotTip, testCurtainsAndScreensOnTheWallNeedTheDrillHint |
| P4 | Steht eigener Text in der Notiz, zeigt die App „Bisher“ und „Danach“ und fragt. Sie tauscht nur aus, was sie selbst geschrieben hat, sonst hängt sie an | testNewAmountIsOfferedNextToOwnText, testPurelyOwnNoteIsKeptWordForWord |
| P5 | Knopf „Stimmt so“ auf der Seite „Farbe testen“ und in der Rechnung | testAssumedWallIsConfirmedWithOneTap |

**Zufallsfolgen:** 300 Folgen mit je 40 Aktionen, jetzt auch mit Farbprobe sichern, ablehnen und entfernen. Das ist ein eigener Test, nicht der des Prüfers; dessen Programm lag mir nicht vor.

**Ohne eigenen Test:** die Anzeige der Rückfragen und der Knopf selbst (nur die Regeln dahinter sind geprüft).

**Neue Fotomotive:** 42 Bedarf angenommen mit „Stimmt so“, **43 Frage nach der Einkaufsliste (P1)**, 44 Einkaufsliste mit Farbe ohne Preis, 45 wie 43 in größter Schrift.

## Entscheidungen
- Wer „Nur hier merken“ wählt, wird beim nächsten Sichern der Farbprobe wieder gefragt. So lässt es sich nachholen.
- Nimmt jemand die Farbprobe ganz weg, verschwindet ein von der App angelegter Schritt nur, wenn er unberührt ist. Bezahltes, Erledigtes und Bearbeitetes bleibt.
- Ist die Farbe schon gekauft, kommt eine neue Menge an denselben Schritt und nicht wieder unter „Noch zu kaufen“. Der Satz sagt dann „steht beim Schritt“.
- „Stimmt so“ erscheint nicht, wenn aus einer älteren Fassung schon eine Menge ohne Maße gesichert ist. Ein Tippen würde sie sonst durch eine Annahme ersetzen.

## Offen
- Ergebnis der beiden Läufe, danach alle Fotos ansehen, besonders 42 bis 45.
- Liegt der Raum schon über dem Budget und fehlt noch der Farbpreis, kann „bis zu … darüber“ zu niedrig sein. Die Zeile „ohne Preis“ steht nur in der Einkaufsliste.
- Die Erkennung arbeitet mit Wortstämmen; ungewöhnliche Namen eigener Schritte können durchrutschen. Dann fragt die App, statt still nichts zu tun.
- Die neuen Übersetzungen hat kein Muttersprachler gelesen. „Vor dem Hochladen“ oben gilt unverändert.
