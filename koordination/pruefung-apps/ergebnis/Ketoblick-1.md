# Ketoblick, Bau-Lauf 1 (N1–N12, K1–K9) · 28.12.2026

**Stand:** Zweig `claude/ketoblick-leitbild`, Commit `33f0c32d8b541857cc123e571732ec00c834c9a4` (vorher `fbc6c96bc`).
**Kern-Commit Hilfe-Nummern (für GainPlate, Grünteller, Menüwahl):** `b2a1e7da493301b7054d673380ddd4ca245e895a`. Nur `Packages/PhotoCore` (Safety.swift, acht Sprachen, `HelpResourcesTests`), einzeln übernehmbar.

## Prüflauf
- **GitHub:** Prüfzweig `claude/pruef-ketoblick1`, Commit `cadc86d501d2d7461de4b51b26ce04fc7c052245`, App-Stand wie oben, macos-26-intel, nur Ketoblick.
  - **Bau, App-Tests und Kern-Tests: Lauf 52216022399.** „Übersetzungen und Proxy“ grün, Kern-Tests und App-Bau warten auf einen Mac.
  - Lauf 52215766315 abgebrochen (Bau hatte nicht begonnen): Er hätte die Kern-Tests übersprungen. Auf App-Zweigen laufen sie nur bei einem von Hand gestarteten Lauf; das betrifft auch GainPlate, Grünteller und Menüwahl.
  - **Voller Fotosatz: Lauf 52215765886.** Wartet auf einen Mac, Fotos nicht da und nicht angesehen.
  - Nur im Prüfzweig ist der Ordner `Apps/Restitu` entfernt: Er hat keine Texte, deshalb endet `check_strings.py` sonst mit Fehler. **Auf dem App-Zweig bleibt „Übersetzungen und Proxy“ darum rot, bis Restitu Texte hat.**
- **Linux, nur Logik:** 26 Logik-Tests, 0 Fehler. 400 Zufallstagebücher, 14.000 Tage, 0 Fehler (Tagessumme und Serie).
- **Proxy:** alle 173 Tests und die Typprüfung der Rezepte ohne Fehler (nach der letzten Typkorrektur nur die 12 Keto-Tests und die Typprüfung wiederholt).
- **Oberfläche, `NachpruefungTests` und Kern-Tests sind noch nirgends übersetzt oder gelaufen.**
- **Gegenprobe:** Mit dem alten Rezept scheitern 7 der 12 Keto-Tests. Die Swift-Tests nutzen neue Funktionen und lassen sich am alten Stand nicht übersetzen. Ersatz: 16 Regeln einzeln ausgebaut (Halbe-Regel, offene Soße, geratene Menge, unlesbares Etikett, unsichere Zahl, SGLT2, Schwangerschaft, Weglassen …), jedes Mal scheitert mindestens ein Test. Für `NachpruefungTests` (N1, N2, N10, N11, K5) und N12 gibt es keine Gegenprobe.

## Je Punkt
Tests: L = `LogicTests` (lief auf Linux), N = `NachpruefungTests` (nur Mac), P = `keto.test.ts`.

| Nr. | Änderung | Test |
|---|---|---|
| N1 | Ohne KI-Adresse ehrliche Meldung in der App, kein Beispiel, nichts zählt. | N `testWithoutAddressThereIsNoResult`, `testUnusableAnswersDoNotCount` |
| N2 | Neues Foto nach „Beschreiben“ wird ausgewertet, der alte Satz geht nicht mit. | L `testDescribedMealNeverReachesTheCamera`, N `testNewPhotoAfterDescribingCarriesNoText` |
| N3 | Unlesbares Etikett, unsichere Zahl oder geratene Menge: „Noch unklar“ mit der einen Frage. Teller und Packung werden getrennt beurteilt. | L `testUnreadableLabelNeverFits`, `testLabelWithoutPrintedValueIsNotRead`, `testDoubtfulLabelNumberAsksFirst`, `testGuessedPortionIsNeverSure`, `testPlateAndPackageAreJudgedOnTheirOwn`; P |
| N4 | Erythrit ganz, alle anderen Zuckeralkohole zur Hälfte, Rechenweg sichtbar. Das iPhone rechnet auch Antworten des alten Rezepts nach. | L `testSugarAlcoholRule`, `testAppRecalculatesOldAnswersFromTheService`; N `testStepsShowTheHalfRule`; P |
| N5 | Soßenfrage ohne Vorauswahl. „Zu viel“ bleibt stehen, wenn es auch ohne Soße zu viel ist. | L `testOpenQuestionNeverFits`, `testOpenQuestionDoesNotHideTooMuch`, `testNoSureVerdictWithAnOpenPoint` |
| N6 | Eigene Frage nach SGLT2-Hemmern, egal warum; Ketoazidose als Notfall mit Warnzeichen. Dazu Nierenfrage. | L `testMedicationQuestionsLeadToCautions`, N `testQuestionnaireAsksForSGLT2AndKidneys` |
| N7 | Schwanger oder stillend: keine Grenze, kein Urteil, Verweis auf die Praxis. | L `testPregnancyHasNoLimitAndNoVerdict`, N `testPregnancySendsNoLimit` |
| N8 | Mit einem Gesundheitshinweis kein Rat zum Weglassen; keine Sprache, die Verzicht belohnt. | L `testNoAdviceToEatLessWithACaution`, N `testNoTextAsksToSkipFood` |
| N9 | Selbst eintragen: Nachkommastellen, je 100 g mit Menge, Zuckeralkohole. | L `testDecimalInput`, `testLabelPer100GramsNeedsTheAmount`, `testLabelByHandMatchesThePhoto` |
| N10 | Datenschutz-Datei: C617.1, Geräte-Kennung, freier Text. | N `testPrivacyManifestIsComplete` |
| N11 | Acht Sprachen: App (je 433 Texte), Wortlisten, Beispiele, Store-Texte, Hilfe und Datenschutz. | N `testEightLanguagesAreComplete`, `testExampleExistsInEveryLanguage`, `testFoodWordsInEveryLanguage`; Store-Texte und Seiten ohne Test |
| N12 | Hilfe-Nummern nach Region des iPhones, siehe unten. | Kern `HelpResourcesTests` |
| K1 | Nur eigene Kohlenhydrate machen einen Eintrag „selbst eingetragen“. | L `testOnlyOwnCarbsMakeAnEntryManual` |
| K2 | Neues Budget bewertet alte Tage nicht neu. | L `testNewBudgetDoesNotRejudgeOldDays` |
| K3 | Mahlzeiten behalten nach einem Flug ihren Tag. | L `testMealsKeepTheirDayAfterAFlight` |
| K4 | Erneuter Fragebogen behält eigene Werte. | L `testRedoKeepsOwnValues` |
| K5 | Begrüßung und Datenschutzseite nennen alles, was verschickt wird; „Ich“ statt „Profil“. | N `testWelcomeNamesEverythingThatIsSent` |
| K6 | Export ohne Kalorien bei Essstörung. | L `testExportWithoutCalories` |
| K7 | Rezept: nur Zutatenliste, „per serving“, Allulose. | P |
| K8 | Die App prüft Tausch-Ideen selbst; vegetarisch, vegan, Gluten wählbar. | L `testSwapsRespectWhatIsNotEatenInEveryLanguage`, N `testVegetarianVeganAndGlutenCanBeChosen` |
| K9 | Scheitert das Speichern, sagt die App es. | L `testFailedSaveIsReportedAndUndone` |

## Hilfe-Nummern (N12)
Alle Quellen **nur Suchauszug**, die Seiten selbst waren gesperrt. Vor dem Hochladen einmal nachsehen.

| Land | Nummern | Quelle |
|---|---|---|
| DE | 0221 892031 · 0800 1110111 | bundesgesundheitsministerium.de · hannover.de, familienportal.de |
| AT | 0800 201120 · 142 | sozialministerium.gv.at, wien.gv.at · gesundheit.gv.at |
| CH | 143, dazu aes.ch ohne Nummer | zh.ch |
| FR | 09 69 325 900 | helloasso.com (FFAB), findahelpline.com |
| IT | 800 180 969 | ilfattoalimentare.it, findahelpline.com |
| BE | 106 (niederländisch) · 107 (französisch) | brussels.be, findahelpline.com |
| PL | 116 123 (Erwachsene) | gov.pl |
| PT | 808 24 24 24, Taste 4 | portugal.gov.pt, rtp.pt |
| GB | 0808 801 0677 | nhs.uk |
| IE | 01 210 7906 | bodywhys.ie |
| US | +1 888 375 7767 · 988 | anad.org, womenshealth.gov · samhsa.gov |
| **ES, NL**, alle übrigen | nur das Verzeichnis findahelpline.com | |

- BE, PL und PT sind allgemeine Krisen- oder Gesprächstelefone; ein eigenes Telefon für Essstörungen war dort nicht belegt.
- ES: gefunden nur Nummern für Madrid und die Suizid-Linie 024. NL: 085-1304617 (WEET) steht nur auf einer Seite ohne Datum.
- GB: Ein Verzeichnis nennt für Schottland (0808 801 0432), Wales (0433) und Nordirland (0434) eigene Nummern. Das iPhone meldet für alle „GB“, deshalb steht dort die eine Nummer und die Internetseite.

## Entscheidungen
- „Weiß nicht“ bei SGLT2 und Nieren zählt wie „Ja“. Bei Nierenkrankheit kein Eiweiß-Ziel.
- Ohne Grenze gehen auch Keto-Stil und Rest nicht an die KI.
- Bei Angabe einer Essstörung kein erfundenes Mindestbudget, dafür keine Kalorien, Serien, Abzeichen, Etappen.
- Mit einem Gesundheitshinweis auch keine Tipps zu den ersten Tagen und neutrale Überschriften.
- Der Tausch-Filter lässt lieber eine Idee zu wenig zu: „Mandelmilch“ fällt auch bei Milchprodukten weg.
- Tagesrechnung, Grundstil und Aufbau unverändert.

## Vor dem Hochladen
- **Rezept `proxy/src/recipes/keto.ts` (Fassung 3) veröffentlichen.** Auf dem Sammelzweig lag bei der letzten Nachsicht noch die alte Fassung.
- KI-Adresse kontrollieren: Ohne sie wertet die App nichts aus und sagt das nur.
- Gesundheitssätze fachlich gegenlesen, sechs Übersetzungen von Muttersprachlern (niemand hat sie gegengelesen).
- Name, Anschrift und E-Mail auf Hilfe- und Datenschutzseite eintragen (gelb markiert, je Sprache).

## Quellen Gesundheit und Etikett
Alle **nur Suchauszug**; gesperrt waren unter anderem dtc.ucsf.edu, fda.gov, ema.europa.eu, oesterreich.gv.at, 143.ch, bodywhys.ie, findahelpline.com.
- Halbe-Regel: UCSF Diabetes Teaching Center. Erythrit: WebMD; VO (EU) 1169/2011 Anhang XIV. Allulose: FDA-Leitfaden 2020.
- Ketoazidose unter SGLT2-Hemmern: EMA; Fälle unter Keto: PMC8325382, PMC7924151. Für Menschen ohne Diabetes fand sich kein eigener Beleg, die App warnt trotzdem.
- 175 g Schwangerschaft, 210 g Stillzeit: National Academies. Ketoazidose in der Stillzeit: PMC4591635, PMC10634626. Nieren: KDIGO 2024.

## Offen
- Ergebnis beider Läufe.
- Echte Lesung durch die KI mit dem neuen Rezept nicht geprüft.
- Kern, nur gemeldet: `languageName` im Proxy kennt Niederländisch und Polnisch nicht; im Keto-Rezept selbst gelöst, andere Apps sind betroffen.
