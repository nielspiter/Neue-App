# Rasenrat, Umsetzung 1 (28.12.2026)

**Übergeben, noch nicht vom Mac bestätigt.** App-Bau, App-Tests und Fotos sind gestartet, nicht abgewartet.

| Was | Wert |
|---|---|
| App-Zweig | `claude/rasenrat-leitbild`, Commit `2509c0b63f6d64bea60a5df7cbb9f90295e70c7c` (Ausgang `c4f2e56e0494bea1fadcdd52c7d12d738759cc71`) |
| Prüfzweig | `claude/pruef-rasenrat1`, Commit `1768d5c8983c9b19039146953a3c668b6759e3fd` |
| Prüflauf (Bau, Tests, Übersetzungen, Vermittler) | GitHub-Lauf `52215308260` |
| Voller Fotosatz (126 Bilder, 3 Macs) | GitHub-Lauf `52215317885` |
| Abgebrochen, weil überholt | `52215167627`, `52215177465` |
| **Vor dem Hochladen veröffentlichen** | Rezept **`lawn`** (`proxy/src/recipes/lawn.ts`) |

Kern und gemeinsame Skripte sind unverändert, der Grundstil des Umbaus auch. Nur im Prüfzweig fehlt der Ordner `Apps/Restitu`: Er enthält nur eine Datendatei ohne Texte, und daran bricht die Übersetzungs-Prüfung schon im Ausgangsstand ab.

## Was selbst gelaufen ist
- Rechenteile unter Linux aus den echten Dateien übersetzt: 59 Tests, 0 Fehler. Nicht dabei: Ansichten, Bilder, Bezahlseite und `SprachenTests` (laufen erst am Mac).
- 200.000 Zufallsfälle nach dem Umbau wiederholt: 0 Verstöße (Mengen im Rechner, Grenze je Gabe und Jahr, Rat im passenden Monat auf beiden Halbkugeln, kein Dünger nach der Antwort trocken, Tier, frisch gedüngt oder weiß nicht und nicht nach einer frischen Düngung). 701 Fälle davon raten zum Düngen.
- Gegenprobe: Grenze je Gabe absichtlich falsch gesetzt, der Test schlägt an. Für die übrigen Punkte wurde die Gegenprobe nicht einzeln gemacht.
- Vermittler-Tests zu `lawn`: 5 von 5. Weitere Vermittler-Tests ließen sich hier zum Teil nicht starten (Paket `openai` fehlt), im Prüflauf ist der Teil „Übersetzungen und Proxy“ grün.
- Texte: 8 Sprachen mit je 447 Einträgen und gleichen Platzhaltern; keine Entwarnung in einem App-Text oder Beispiel.

## Mittlere Mängel
Tests ohne Zusatz stehen in `Tests/NachpruefungTests.swift`.

| Nr. | Änderung | Test |
|---|---|---|
| M1 | Beispiel nur noch für Bildschirmfotos im Testbau. Ohne KI-Adresse: „Zurzeit nicht möglich“, nichts verschickt, gespeichert oder gezählt. Ohne Kern-Änderung | `SprachenTests.testWithoutAddressThereIsNoExampleAndAnHonestMessage`, Foto `12-ohne-ki-adresse` |
| M2 | Dünger nur bei wahrscheinlichem Nährstoffmangel. Bei gelben oder braunen Stellen kurze Frage (trocken, Tier, frisch gedüngt, blass, weiß nicht). Sechs Wochen Pause nach jeder Düngung; Haken und Tagebuch zählen | `testYellowLawnAsksBeforeFeeding`, `testClearCauseNeedsNoQuestion`, `testBrownPatchesDoNotPutFeedingInFront`, `testDryLawnBlocksFeedingInPlan`, `testDiaryFeedingBlocksAndTicks` |
| M3 | Wässern, Ausstechen, höher mähen und Ausspülen gelten in der Wachstumszeit sofort, auch auf der Südhalbkugel. Alte Trockenheit zählt nach sechs Wochen nicht mehr | `testAdviceFitsMonthAndHemisphere`, `testOldFindingNoLongerWaters` |
| M4 | Neuer Rasen wird nicht neu eingesät. Nachsaat nur für betroffene Stellen, jede mit eigener Fläche | `testNewLawnIsNotSownAgain`, `testSeedingCoversAffectedAreaOnly` |
| M5 | Geteilter Plan: jede Gabe einmal mit Menge, danach „falls noch nicht erledigt“; Wasser „pro Woche“ | `testSharedPlanNamesEachAmountOnce` |
| M6 | Erinnerungen für zwei Jahre, neu geplant bei jedem Start und jeder Änderung; Erledigtes ausgelassen | `testRemindersCoverTwoYearsAndSkipDone` |
| M7 | Fester Satz „Nie essen oder verfüttern“, Warnung bei Giftpflanzen (Liste am Gerät in acht Sprachen und neues KI-Feld `toxic`), Pilze nie mit Namen, „harmlos“ und „essbar“ werden entfernt | `testPoisonousPlantsWarnInEveryLanguage`, `testNoAllClearReachesTheUser`, `testOldAnswerWithoutToxicFieldDecodes`, `SprachenTests.testNoTextSaysHarmlessOrEdible`, zwei Tests in `proxy/test/lawn.test.ts` |
| M8 | Regen abziehen und Gießverbot prüfen, bei Wässern, Nachsäen und in der Erinnerung | `SprachenTests.testWateringBanAndDeviceIDAreNamedInEveryLanguage` |
| M9 | Entwicklung je Stelle; der Plan nimmt den jüngsten Befund jeder Stelle | `testCoursesDoNotMixSpots`, `testPlanUsesEverySpot` |
| M10 | C617.1, Gerätekennung und freier Text ergänzt; auch in Zustimmung, Datenblatt und Datenschutzseite | `SprachenTests.testPrivacySheetNamesDeviceIDAndSettings` |

## Kleine Mängel
| Nr. | Änderung | Test |
|---|---|---|
| K1 | Gehalt und Art der Packung je Gabe, Jahressumme, Grenze nicht überschreitbar, Schatten weniger | `testNitrogenLimits`, `testNitrogenNeverAboveLimitForRandomInput`, `testExtraFeedingLowersTheRest`, `testLateTickIsNotAFreshFeeding` |
| K2 | Warnung zu Eisensulfat ohne Menge; Kinder und Tiere erst nach dem Einwässern auf den Rasen | nur Foto (`03b`, `12-rechner-kalk`) |
| K3 | Unkraut-Liste zeigt Sicherheit und Gift | nur Foto (`10`) |
| K4 | Text verspricht jetzt „passenden Schritt oder Probe“ | nur Text |
| K5 | Winterfenster gilt über den Jahreswechsel | `testJanuaryBelongsToWinterThatBeganInDecember` |
| K6 | Boden wirkt: Lehm bringt Belüften, Sand und Lehm eigene Wässer-Hinweise | `testSoilChangesTheCalendar` |
| K7 | Sicherung wird nach jeder Änderung neu geschrieben; auf neuem iPhone gelten ihre Angaben | `testBackupKeepsAnswersAndFeedPacks` (Einspielen); neu schreiben ohne Test |
| K8 | Erklärung und Weg in die Einstellungen, wenn Mitteilungen abgelehnt sind | kein Test |
| K9 | Vertikutieren: „Frühjahrsdünger, keine zusätzliche Gabe“ | nur Text |
| Bodentest | Knopf führt direkt zum Kalkrechner | kein Test |

## Sprachen
DE, EN, FR, ES, IT, PT, NL, PL: App-Texte, Kamera-Hinweis, Beispiele, Warnlisten, `docs/rasenrat/privacy.html`, `docs/rasenrat/support.html`, neu `Apps/Rasenrat/docs/store-texte.md` (Entwurf, ohne Preise). Test: `SprachenTests.testEveryLanguageHasEveryTextWithTheSamePlaceholders`, `testExamplesExistInEveryLanguage`.

## Quellen je Zahl (alle „nur Suchauszug“, keine selbst im Ganzen gelesen)
| Zahl | Quelle |
|---|---|
| 5 g N/m² je Gabe, mineralisch | [Plantura](https://www.plantura.garden/rasen/duengen/stickstoffduenger-fuer-rasen); Bayerische Gartenakademie, zitiert bei [garden-shop.at](https://www.garden-shop.at/bewaesserung-duengung/duengerrechner/) |
| 10 g N/m² organisch | [LWG](https://www.lwg.bayern.de/mam/cms06/landespflege/dateien/rasenpflege.pdf); im Auszug offen, ob je Gabe oder im Jahr |
| 20 g N/m² im Jahr | [Deutsche Rasengesellschaft](https://rasengesellschaft.de/rasenthema-detailansicht/rasenthema-dezember-2013) 10 bis 20 g, [neuer](https://rasengesellschaft.de/rasenthema-detailansicht/maerz-2022-03) 15 bis 28 g; [Landwirtschaftskammer Niedersachsen](https://www.lwk-niedersachsen.de/gartenakademie/news/38976_Einen_schoenen_dichtgruenen_Rasen) 20 bis 25 g |
| Eisensulfat | [RHS](https://www.rhs.org.uk/advice/profile?pid=422), Lawnsmith |
| Giftpflanzen | [BfR](https://www.bfr.bund.de/cm/350/risiko-pflanze-einschaetzung-und-hinweise.pdf) |

**Ohne Quelle, eigene vorsichtige Festlegung:** 10 g N im Schatten, sechs Wochen Pause, 28 % Stickstoff bis zur Eingabe, Kalkmenge.

## Selbst entschieden
- Jahresgrenze 20 g N/m²; jede weitere Düngung aus dem Tagebuch zählt mit 5 g.
- Ein alter eigener Grammwert für Dünger wird nicht übernommen, denn der Gehalt dazu fehlt.
- Ohne Stellenname wird die betroffene Fläche aus dem Anteil im Foto geschätzt (10, 25, 50, 80 %), ohne Befund 10 m²; beides einstellbar.
- Ein Befund gilt ein Jahr, Trockenheit und Schnitt sechs Wochen.

## Offen
- Ergebnis von Bau, Tests und Fotos; die Ansichten sind bisher nirgends übersetzt, Bilder nicht angesehen.
- Rezept `lawn` veröffentlichen; echte KI-Antworten zu Giftpflanzen und Pilzen sind ungeprüft.
- Quellen selbst lesen: Die Seiten von LWG und Hauert waren hier gesperrt.
- FR, ES, IT, PT, NL, PL von Muttersprachlern gegenlesen.
- Inhaber: Name, Anschrift und Support-Adresse in den beiden Hilfeseiten; Name im Store und Marke.
