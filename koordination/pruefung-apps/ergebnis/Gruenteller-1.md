# Grünteller, Bau 1 (28.12.2026): G1–G11 und K1–K10

- **Stand:** `claude/gruenteller-leitbild`, Commit `810a826334d369db7a19b20f656f01be89b59463` (Ausgang `7cb64544282d28d591f27ce037985616859430d0`)
- **Prüfzweig:** `claude/pruef-gruenteller1` (Intel-Mac, nur Grünteller)
- **Prüflauf (CI):** 52214272243. **Fotolauf (97 Fotos, teile=1):** 52214288049. Beide gestartet, Ergebnis beim Schreiben noch offen.
- **Vorab ohne Mac geprüft:** Die App-Oberfläche ist noch nirgends übersetzt worden, das zeigt erst der Prüflauf. Die reine Logik lief unter Linux mit 63 Testfällen ohne Fehlschlag (App-Teile dort durch Platzhalter ersetzt), Proxy 168 Tests ohne Fehlschlag samt Typprüfung, Textprüfung für Grünteller ohne Beanstandung (Gesamtlauf meldet weiter nur Restitu).
- Dass jeder neue Test ohne die Änderung scheitert, ist nicht einzeln vorgeführt: Die meisten prüfen neue Bausteine und lassen sich am alten Stand gar nicht übersetzen.

- **Im Prüflauf schon rot:** der Schritt „Übersetzungen prüfen“, wegen `Apps/Restitu/Resources` (Ordner ohne Übersetzungen, lag schon im Ausgangsstand). Dadurch entfallen dort die Proxy-Tests; sie liefen nur hier. App-Bau und App-Tests sind davon unabhängig.

## Vor dem Hochladen zu veröffentlichen
**Rezept `vegan`** (`proxy/src/recipes/vegan.ts`): Algen je Zutat, strengere B12-Regel, E120/E441/E901/E904, Molke, Laktose, Antworten auch auf Niederländisch und Polnisch. Alte und neue App vertragen sich mit altem und neuem Rezept.

## Große und mittlere Punkte

| Punkt | Änderung | Test |
|---|---|---|
| G1 | B12-Wochendosis gilt sieben Kalendertage ab Einnahme (`SupplementCover`, einzige Stelle). Woche zeigt „gilt bis …“ | `testWeeklyDoseRollsOverTheEndOfTheWeek`, `testWeeklyDoseSurvivesTheClockChange` |
| G2 | Tag nur mit Haken ist kein Esstag; beim Nährstoff der Ergänzung zählt er | `testDayWithOnlyATickIsNotAnEatingDay` |
| G3 | Schwanger, stillend und (alte Antwort „Ja“) jeweils höherer Wert; Rat zu Ärztin, Arzt oder Hebamme bei Zielen, Woche, Ergebnis, Ich. Gespeicherte Ziele werden einmal angehoben, eigene Zahlen bleiben | `testPregnancyAndBreastfeedingHaveTheirOwnTargets`, `testSavedTargetsAreRaisedOnce`, `testAdviceStandsWithTheTargets` |
| G4 | Werte berichtigt, Quellen unten | `testIronFollowsAgeAndSex` |
| G5 | B12 aus Foto zählt 0, bis „Steht B12 auf der Packung?“ angetippt ist; auch alte gespeicherte Teller; Drink nicht doppelt | `testB12FromAPhotoNeedsConfirmation` |
| G6 | Jod ab 500 µg am Tag und bei Algen „unklar“ mit Hinweis, Eisen-Hinweis über 40 mg, Algen nie als Idee | `testTooMuchIodineIsNeverGood`, `testSeaweedWarnsAndCountsNoIodine`, `testVeryHighIronWarns` |
| G7 | Ohne Adresse „Zurzeit nicht möglich, es wurde nichts verschickt“; Beispiel nur auf Bildschirmfotos der Testfassung | `testWithoutAddressNothingIsSentOrShown` (Zähler und Speichern nicht eigens geprüft: Der Kern zählt nur bei Ergebnis) |
| G8 | Lücken und Ergänzungen gehen gar nicht mehr mit, Ideen ordnet das iPhone. Zustimmung und Datenschutzseite nennen jedes Feld | `testPhotoAnalysisSendsOnlyTheDataSheetFields`, `testScanContextCarriesNothingByItself`, `testConsentNamesEveryField`, `testIdeasAreSortedOnTheDevice` |
| G9 | C617.1, Fotos, Beschreibung, Geräte-Kennung. „Gesundheit“ entfällt, weil sie seit G8 nicht mehr verschickt wird | `testPrivacyFileNamesEverything` |
| G10 | Acht Sprachen: Texte, Kamera-Hinweis, Beispiel, Wortlisten, Datenschutz- und Hilfeseite, Store-Texte (`Apps/Gruenteller/docs/`). Quellensatz nennt DGE/ÖGE als deutsch und österreichisch | `LanguageTests` (8 Tests) |
| G11 | Tag wird bei Mitternacht, Zeitzonenwechsel und Zurückholen erneuert, Erinnerung hängt daran | `testClockMovesOverMidnight`, `testReminderBelongsToTheNewDay`, `testCatchUpKeepsItsDayInAnotherTimeZone` |

## Kleine Punkte
- **K1** ALA und DHA/EPA getrennt, US-Quelle genannt, 200 mg DHA in Schwangerschaft und Stillzeit. Kein eigener Logiktest (nur Textprüfung).
- **K2** Tierisches wird erkannt und nachgefragt; ohne Foto steht „selbst eingetragen“ (`testTableEntriesAreNotCalledVegan`, `testAnimalFoodsAreAskedAboutInEveryLanguage`).
- **K3** Rezept ergänzt, „Allergien prüft die App nicht“ (`proxy/test/vegan.test.ts`).
- **K4** Ganze Wörter, Hafer- und Mandeldrink eigen, „Nicht gefunden: …“ (`testWordPartsDoNotCount`).
- **K5, K8** Sojajoghurt B12 0; Einkauf und Tabelle stimmen auf 20 % überein (`testShoppingAndTableAgree`).
- **K6** Zeit und Menge am Teller änderbar (`testPortionCanBeCorrectedLater`). Der Name bleibt fest.
- **K7** Haken der letzten sechs Tage im Nährstoffblatt nachtragen (`testCatchUpKeepsItsDayInAnotherTimeZone`).
- **K9** APP.md und SOLL.md angepasst. **K10** offen, braucht den Inhaber.

## Quellen je Wert
**Kein Wert ist selbst im Original gelesen.** Alles „nur Suchauszug“: dge.de, efsa.europa.eu, ods.od.nih.gov, USDA, gesundheit.gv.at und bfr.bund.de sind vom Netz dieser Umgebung gesperrt.

| Wert | Quelle im Suchauszug | Beleg |
|---|---|---|
| Eisen 11 / 16 / 14, schwanger 27, stillend 16 mg | DGE/ÖGE 2024 über gesundheit.gv.at, aerzteblatt.de | nur Suchauszug |
| Jod 150 / 220 / 230 µg | DGE/ÖGE 2025 über BfR-FAQ, Pharmazeutische Zeitung | nur Suchauszug |
| Jod-Grenze 500 µg | D-A-CH über Verbraucherzentrale; EFSA nennt 600, App bleibt vorsichtiger | nur Suchauszug |
| Eisen-Hinweis 40 mg | EFSA 2024, Erwachsene (15 bis 17 Jahre: 35) | nur Suchauszug |
| B12 4,0 / 4,5 / 5,5 µg | DGE-FAQ 2018 | nur Suchauszug |
| Calcium 1000 mg, unter 19 Jahren 1200 | BfR-Dokument | nur Suchauszug |
| Omega-3 ALA 1,1 / 1,6 / 1,4 / 1,3 g | NIH, US-Werte | nur Suchauszug |
| DHA 200 mg in Schwangerschaft und Stillzeit | Verbraucherzentrale, DGE | nur Suchauszug |
| Protein stillend 1,2 g/kg | gesundheit.gv.at | nur Suchauszug |

**Für die Fachperson:** Protein 1,0 g/kg als Grundwert (Referenz 0,8) und für die ganze Schwangerschaft; Eisen für 16- bis 18-Jährige; Altersgrenze 51 statt Wechseljahre; Eisen-Hinweis bei 40 mg auch für 16- und 17-Jährige; Hafer (2,1 mg Eisen je 50 g) und Hirse (1,8 mg je 60 g), deren USDA-Zahl nur mittelbar oder gar nicht bestätigt ist.

## Entscheidungen
- Wochendosis deckt nicht rückwirkend, nur ab der Einnahme.
- Bei Algen bleibt Jod die ganze Woche „unklar“, auch mit Jod-Tablette.
- Bestehende Tests angepasst, weil sie das beanstandete Verhalten festschrieben: Eisen 15 → 16; Wochendosis deckte rückwirkend (zwei Tests, jetzt mit Einnahme davor und Gegenprobe); Hafermilch zählte als Sojadrink; Datenblatt-Tests verlangten Lücken und Ergänzungen im Versand (jetzt verboten).
- Schmales iPhone auf Fotos über `-shotBreite 320` in der Testfassung, weil das gemeinsame Foto-Skript hier kein kleines iPhone kennt. Die Höhe bleibt dabei die des großen Geräts.
- Beispielteller auf Fotos heißen außer in DE und EN nach ihren Zutaten.

## Offen
- Ergebnis beider Läufe ansehen, Fotos prüfen (neu vor allem 60 bis 70: Wochendosis, Schwangerschaft, Algen, ohne KI-Adresse).
- Übersetzungen sind nicht von Muttersprachlern gelesen, auch die Sätze zu Schwangerschaft und Jod.
- Name, Anschrift, E-Mail auf Datenschutz- und Hilfeseite (Inhaber).
- **An den Kern gemeldet, nicht geändert:** `languageName` in `proxy/src/recipes/types.ts` kennt Niederländisch und Polnisch nicht; andere Apps mit diesen Sprachen bekämen englische Antworten. In `vegan.ts` örtlich gelöst.
- KI-Antworten an echten Tellern, Mitteilungen, Kauf und Tageswechsel am Gerät.
