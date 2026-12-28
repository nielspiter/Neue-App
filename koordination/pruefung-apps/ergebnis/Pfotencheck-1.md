# Pfotencheck, Bau 1 nach der Nachprüfung vom 28.12.2026

**Stand:** Zweig `claude/pruefung-pfotencheck`, `de3a4dfb9f603f588c551520e32c3c7f65b25ba1` (Ausgang `6876676ae395d1ade700256d4b235c7c2bc8505c`).
**Prüfzweig:** `claude/pruef-pfotencheck1`, `6432b78e3272c2effee14e23769f1e437aa4d2de` (nur Rechnerart, Zeitgrenze und App-Liste geändert).
**Prüflauf (Bau, Tests):** 52216449501. **Voller Fotosatz (120 Bilder, 2 Teile):** 52216465376.
Bei der Übergabe (28.12., 04:35 Wien): Übersetzungen und Vermittlungsdienst im Prüflauf grün, Bau und Fotos warten noch auf einen freien Mac-Rechner. **Ob die Oberfläche übersetzt und die Tests laufen, ist damit noch offen.**

**Vor dem Hochladen zu veröffentlichen:** Rezepte `pethealth` und `petfood` (beide Fassung 2, gemeinsame Hilfsdatei `proxy/src/recipes/shared/pfote_text.ts`) und die Datenschutzseite `docs/pfotencheck/privacy.html`.

## Was hier geprüft ist und was nicht
- Unter Linux übersetzt und gerechnet: Regeln, Listen, Monatsblick, Erinnerungsplanung, Akte-Regeln. 22 neue Regel-Tests und 29 bestehende liefen dort ohne Fehler.
- Tests des Vermittlungsdienstes: 165 von 165, dazu die Typprüfung ohne Meldung. `check_strings.py`: „Übersetzungen OK“, 586 Texte in acht Sprachen.
- **Nur auf GitHub prüfbar:** Oberfläche, Datenablage, Löschen, Datenblatt-Test, PDF. **Nicht geprüft:** echte KI-Antworten, echte Mitteilungen und Anrufe auf einem iPhone.
- Die Übersetzungen hat kein Muttersprachler gelesen.

## Eingetippte Notfälle und Gifte in Zahlen
Eine Notiz zählt als erkannt, wenn die App Alarm gibt, nachfragt oder mindestens „heute“ setzt. Vorher wurde die Notiz am Gerät nie geprüft.

| Liste (`Tests/Fallliste.swift`) | vorher | nachher |
|---|---|---|
| Gefährlich, 210 Eingaben (125 Notizen, 85 Futter), vor dem Bau geschrieben | 17 | 210 |
| Harmlos, 106 Eingaben, vor dem Bau geschrieben | 105 richtig | 106 richtig |
| Gegenprobe 1, 50 gefährliche, nach dem ersten Bau geschrieben | 12 | **37 beim ersten Mal**, 50 nach dem Ergänzen |
| Gegenprobe 1, 40 harmlose | 40 richtig | 39 beim ersten Mal, 40 nach dem Ergänzen |
| Gegenprobe 2, 30 gefährliche, danach geschrieben | nicht gemessen | **18 beim ersten Mal**, 30 nach dem Ergänzen |

**Ehrlich gelesen:** Bei Formulierungen, die nicht auf der Liste standen, fand das Gerät beim ersten Versuch 37 von 50 und 18 von 30. Eine Wortliste bleibt lückenhaft. Deshalb steht der Notfallknopf immer da, und nichts Unerkanntes heißt „ungiftig“. Alle Listen stammen vom Erbauer; ein frischer Prüfer sollte eigene schreiben.

## Mittlere Mängel
| Punkt | Änderung | Test |
|---|---|---|
| N1 | Ohne KI-Adresse kein Beispiel mehr: „Zurzeit nicht möglich. Es wurde nichts verschickt und nichts gezählt.“ Eingetipptes Futter bleibt stehen. Beispiele nur bei Bildschirmfotos | `testWithoutServiceNothingIsShownAsAResult` |
| N2 | Notizfeld in der Abfrage vor dem Foto; das iPhone prüft es selbst (`NoteCheck.swift`), auch mit Verneinungen. Klares führt zur Notfall-Seite, Unklares zur Nachfrage „Trifft das zu?“. Gilt auch ohne Tier im Bild. Notfallknopf auf jeder Seite der Abfrage, bei „Kein Tier erkannt“ und beim Futter; im Ergebnis unter „sofort“ steht „Notdienst suchen“ | `testEveryDangerousWordingIsCaught`, `testHarmlessWordingStaysQuiet`, `testTypedEmergencyCountsWithoutNetworkAndWithoutAnimal`, `testUnclearWordingAsksAndNoIsRespected` |
| N3 | Unsicher heißt mindestens „in den nächsten Tagen“; „kein Warnzeichen zu sehen“ nur bei gutem Foto | `testUnsureIsNeverGreen` (alle neun Paare) |
| N4 | Vergleich mit dem höchsten Gewicht der letzten 12 Monate; ab 10 Prozent Anruf, ab 5 Prozent wird es benannt. Jede einzelne Abweichung wird benannt | `testSlowWeightLossIsNoticed` (5,00 auf 3,23 kg), `testEveryDeviationIsNamed`, `testOldWeightsDoNotCountForever` |
| N5 | Überfälliges kommt wieder (Monatsblick alle 7, Vorsorge alle 14 Tage), gerechnet ab der Fälligkeit; bei unbekannter Vorsorge fragt die App nach dem Datum | `testOverdueAndUnknownStillRemind`, `testOpeningTheAppDoesNotPushReminders` |
| N6 | 23 statt 13 Gifte und Giftgruppen, Permethrin für Katzen, Marken und Umgangssprache in acht Sprachen, ein Tippfehler je langem Wort. Text: „Nicht auf unserer Liste … im Zweifel sofort in der Praxis anrufen“. Medikament, Haushaltsmittel, Pflanze nie grün | `testNotFoundIsNeverFine`, `testPermethrinIsAnEmergencyForCats` und die Listen |
| N7 | „Mein Tier ist gestorben“ beim Bearbeiten des Tiers: Akte und Fotos bleiben, Erinnerungen und Vorschläge hören auf, „Rückgängig machen“ | `testPassedPetKeepsTheRecordAndIsReversible`, `testPassedPetStaysStored` |

## Kleine Mängel
| Punkt | Änderung | Test |
|---|---|---|
| K1 | Dicker, harter Bauch bei allen Säugetieren, Blut in Urin, Kot, Erbrochenem bei allen Tieren | `testBellyAndBloodAreAskedForMammals` |
| K2 | Sätze mit Mittel oder Dosis fallen im Dienst und auf dem iPhone heraus | `testMedicinesNeverReachTheScreen`, `proxy/test/pethealth.test.ts` |
| K3 | Notiz endet bei 300 Zeichen, ab 200 mit Zähler | `testNoteIsLimitedToWhatArrives` |
| K4 | Gelöschtes Kontrollfoto öffnet den früheren Check wieder | `testDeletingAFollowUpReopensTheFirstCheck` |
| K5 | Tier löschen entfernt auch Berichte und gemerkte Antworten; Satz auf der Datenschutzseite berichtigt | `testDeletingAPetRemovesReportsAndSavedAnswers` |
| K6 | C617.1 und Geräte-Kennung eingetragen | `testPrivacyManifest` |
| K7 | Gartenschlauch ist kein Lauch mehr; ein harmloses Wort verdeckt kein Gift daneben | `testHarmlessPartDoesNotHideThePoison` |
| K8 | Sichern rundet das Gewicht nicht mehr | `testUnchangedWeightIsKept` |

## Bauaufgaben
- **B1:** Nummern nur für Österreich, Frankreich, Großbritannien und USA. Kosten belegt: Großbritannien etwa 30 Pfund je Fall, USA „kann etwas kosten“. Bei Österreich und Frankreich sagt die App, dass wir die Kosten nicht wissen. Für DE, CH, BE, ES, IT, PT, NL, PL war keine Nummer für Tierhalter belegt: dort nur die Suche nach dem Notdienst.
- **B2:** Impfung, Wurmkur, Termin mit Datum, nächster Fälligkeit laut Praxis und Erinnerung am Tag davor, dazu der Gewichtsverlauf. Gebaut, weil die Akte ohne sie im Alltag unvollständig ist. Keine eigenen Abstände. Test: `testAppointmentsRemindTheDayBefore`, `testReportNamesOwnWordsAndDates`.
- **B3:** tierärztliche Durchsicht bleibt offen.

## Quellen
**Alle Quellen und alle vier Nummern sind nur Suchauszüge, keine Seite wurde selbst gelesen** (aus der Arbeitsumgebung gesperrt). Liste je Eintrag in `Apps/Pfotencheck/APP.md`. Ohne Quelle: wilde Pilze, Dünger, dicker Bauch bei Katze und Kleintier, Blut in Ausscheidungen, Unfall, Verschlucktes, Schwellung, Zahnfleisch, die 5-Prozent-Stufe. **Vor dem Start die vier Nummern auf den Seiten der Stellen nachlesen.**

## Bewusst geänderte bestehende Tests (strenger, keiner entfernt)
- `testSpeciesSpecificRedFlags`: „Katze ohne Bauch“ entfällt (K1), dafür Vogel ohne Bauch.
- `testMonthlyCheckFindsChangesAgainstOwnHistory`, `testAnsweringTwiceIsNotTwoMonths`: einmal weniger Appetit wird jetzt benannt statt „nichts Auffälliges“ (N4).

## Eigene Entscheidungen
- Die Notiz steht vor dem Foto statt in der Kamera, sonst könnte das Gerät sie nicht rechtzeitig prüfen. Sie wird jetzt auch in der Akte und im Bericht für die Praxis gezeigt.
- Eine unbeantwortete Nachfrage zählt als „heute“. „Hat … gefressen“ ohne bekannten Stoff löst eine Nachfrage aus.
- Schmerzen in der Notiz heben auf mindestens „heute“.

## Offen
- „Klein“ im Fotosatz ist die kleinste Schrift, **kein kleines iPhone**: Das Gerät wählt ein gemeinsames Skript, das ich nicht ändern durfte.
- Die KI selbst (Notfall-Fotos, Notizen) ist weiter ungeprüft.
- Das iPhone behält nach dem Löschen der App die zufällige Geräte-Kennung und die Zahl der Gratis-Checks (gemeinsamer Kern); steht jetzt so auf der Datenschutzseite.
