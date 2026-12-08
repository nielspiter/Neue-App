# GainPlate gegen die Messlatte: vorläufige Selbstbewertung

- **Maßstab:** `docs/MESSLATTE.md` Fassung 3.2 (Stand 28.11., mit den Nachträgen 36 bis 42 und 38a) auf `cznay1`.
- **Produktgrundlage:** GainPlate-Masterplan Nr. 1 vom 8.12.2026 (E1 bis E17, F1 bis F12; F13 vorgeschlagen in `docs/masterplan/intern/GainPlate-Umsetzung.md`).
- **Code-Stand:** `claude/project-thread-rszyxa` bei `808ccf19` (GP-0188). Die CI des Vorgängers `71d9d812` ist grün, der Lauf für `808ccf19` lief beim Lesen noch.
- **Bewertete Oberfläche:** die neue Oberfläche mit Stufe 2 (`NewSurface.isOn` und `SurfaceStyle.isStage2`; in TestFlight ab Werk ein, im App Store ab Werk aus).
- **Art der Prüfung:** nur gelesen, kein Gerät, kein KI-Lauf. Die Bewertung ist **vorläufig** und keine Prüfer-Zahl (Messlatte, Abschnitt Punktzahl).

**Wichtige Regel für die Zahl.** Für den heutigen Code-Stand gibt es keine Belegfotos. Die Fotos in `docs/qualitaet/GainPlate/` sind vom 29.11. und zeigen die alte Oberfläche. Nach der Messlatte zählt „erfüllt“ nur aus Code als „teilweise“, wenn ein Foto oder eine Messung möglich wäre. Ohne Fotos neuer als der Code gilt ein Punkt höchstens als „teilweise“ (Abschnitt „Belegfotos“). Deshalb steht unten zusätzlich die Spalte „Code allein“: Dort sieht man, was der Code schon hergibt.

Die letzte Prüfer-Zahl, 88,3 vom 30.11. (Teil A 35 von 42, Teil B 7 von 8, Soll 30 von 32), betraf die alte Oberfläche und älteren Code. Nach Nr. 5 und Nr. 35 d gilt sie für diesen Stand nicht.

## 1. Tabelle je Punkt

Zeichen: ⛔ = Sperrpunkt. Belegstufe: Code / Foto / gemessen / Menschen.
Code-Pfade sind relativ zu `Apps/GainPlate/`, `de.strings` steht für `Resources/de.lproj/Localizable.strings`.

### Teil A

| Nr. | Kurzname | Stand | Beleg-stufe | Code allein | Beleg | Grund in einem Satz |
|---|---|---|---|---|---|---|
| A1 ⛔ | Gratis-Ergebnis vor Bezahlseite | **offen** | Code | nein | `Sources/Recipe.swift:37` `freeScans: 0`; `Sources/PremiumRules.swift:121` `estimateStart` → `.premiumNeeded` ohne Zugang | Ein Foto-Ergebnis gibt es nur im Apple-Test (gilt als Abschluss eines Abos zu 0 €) oder mit Abo. Das folgt der Entscheidung des Inhabers vom 30.11. und E6, widerspricht aber dem Wortlaut von A1. |
| A2 | Preis früh genannt | **offen** | Code | nein | `Sources/NewQuestionnaire.swift:174-290`, `Sources/Z2StartFlow.swift`: kein Preis und kein Test-Hinweis im Fragebogen und auf der Plan-Seite | Der Preis erscheint erst auf der Bezahlseite, wenn man ein Foto versucht. |
| A3 ⛔ | Bezahlseite vollständig | teilweise | Code | ja | Kern `PaywallView` (`paywall: .calm`, `Recipe.swift:23`), Inhalt `Recipe.swift:78-96`; `trialDays: 14` `Recipe.swift:42` | Preis, Abbuchungstag, Schließen und Wiederherstellen stammen aus dem Kern. Die Testzeit ist 14 statt 7 Tage (E5). Ein Foto am aktuellen Stand fehlt. |
| A4 ⛔ | Echter Betrag, kein Wochenabo | teilweise | Code | ja | Nur Jahr und Monat (`Recipe.swift:38-45`), kein zweites Angebot im App-Code gefunden | Im Code erfüllt; Foto und Rundgang nach dem Schließen fehlen. |
| A5 | Keine Zusatzkäufe, kein künstliches Warten | teilweise | Code | ja | `PremiumRules.swift` (nur Abo; Tagesgrenze 5/8 ohne Wartezeit, Hinweis erst kurz davor) | Im Code erfüllt; Durchsicht am Gerät fehlt. |
| A6 | Kündigen im Profil erklärt | teilweise | Code | ja | `Sources/Views/NewProfileView.swift:579-597`; `de.strings:4544-4545` „Abo verwalten oder kündigen“ | Im Code vorhanden (Apple-Blatt). Belegfoto 5 fehlt. |
| A7 | Spanne und Sicherheitsstufe (für GainPlate ersetzt durch Nr. 38a: eine Zahl mit „ca.“ und Circa-Hinweis) | teilweise | Code | **nein** | „ca.“-Zahl `Sources/Views/MealResultView.swift:554-556`; **zusätzlich Spanne** `MealResultView.swift:589` mit `Sources/Z2PhotoRange.swift:21-24` („Meist zwischen %1$@ und %2$@ kcal“, `de.strings:5280`) | Stufe 2 zeigt unter der „ca.“-Zahl wieder eine Spanne mit ungerundeten Grenzen. Das widerspricht 38a („keine Spanne“). Laut `AUFGABEN.md:289` ist D197 noch offen. |
| A8 | Begründung je Aussage | teilweise | Code | ja | `MealResultView.swift:238-245` und `:321-337` (Grund, gemischtes Gericht, Größenbezug, übersprungene Frage) | Im Code erfüllt; Ergebnis-Foto am Stand fehlt. |
| A9 | Gleiches Foto, gleiches Ergebnis | teilweise | gemessen (alter Stand) | – | `SOLL.md:51`, `:95` (575–580 kcal, Testmodell); verdeckter Lauf 30.11. mit 2 weiten Fehlschätzungen (`SOLL.md:206-213`) | Gemessen nur an älterem Rezept und Code; nach Nr. 35 d gilt das nicht für diesen Stand. |
| A10 | Schlechte Fotos abgelehnt | teilweise | gemessen (alter Stand) | ja (Vermittler) | `docs/qualitaet/GainPlate/kennzahlen.md` (4 von 4, 30.11.) | Die Messung ist älter als das Rezept `gainplate@6`. |
| A11 | Ergänzen, korrigieren, neu auswerten | teilweise | Code | ja | Kern „Stimmt was nicht?“ (`user_correction`, `APP.md:103`); Menge und Portion `MealResultView.swift:234-247`; „Menge berichtigen“ (G-18, `SOLL.md:819`) | Im Code erfüllt; Belegfoto 4 am Stand fehlt. |
| A12 ⛔ | Nie mehr behaupten als das Foto hergibt | teilweise | gemessen und Code | nein | G-15 mit Terra nicht bestanden (`SOLL.md:732-747`); verdeckter Lauf mit 3 Sperrfehlern (`SOLL.md:206-213`); Stufe-2-Zeile „Meist zwischen …“ (`Z2PhotoRange.swift:21`) | Die Genauigkeit ist nicht belegt. „Meist“ behauptet eine Trefferquote, die gemessen nicht erreicht wurde (hoch/mittel im Band 4 von 8 bis 6 von 10). |
| A13 | Quelle, Stand, „geschätzt“ getrennt | teilweise | Code | ja | `SourceNote(.estimated)` `MealResultView.swift:248`; Herkunft je Wert (G-A7, `SOLL.md:730`); Rechtliches › Quellen `NewProfileView.swift:611-614` | Im Code erfüllt; Foto fehlt. |
| A14 | Konkreter nächster Schritt | teilweise | Code | ja | `Sources/Views/NewTodayView.swift:172` (`NewTodayIdeasCard`), „noch X kcal“ (`NewTodaySummary.swift`) | Im Code erfüllt; Foto fehlt. |
| A15 | Verlauf, Vergleich, Erinnerung | teilweise | Code | ja | Fortschritt Soll und Ist (GP-0182), Kalender (GP-0181), Erinnerungen `NewProfileView.swift:152` | Im Code erfüllt; Fotos fehlen. |
| A16 | Mehr als ChatGPT | teilweise | Code und gemessen (nur App-Seite) | – | Messlatte Nr. 24 und 36 c; `docs/qualitaet/GainPlate/hauptablauf.md` (2 bis 3 Tipper, 20–29 s, Stand 29.11.) | Gilt erst als erfüllt, wenn der Direktvergleich bestanden ist. Der Weg über einen KI-Chat ist nicht gemessen. |
| A17 | Datenschutz-Satz vor dem ersten Foto, Export frei | teilweise | Code und Test | **teils** | Satz `de.strings:288`, Datenblatt `APP.md:26-105`, `Tests/DataSheetTests.swift`; Export ohne Abo (`PremiumRules.swift:17-20`); **Rücknahme der Zustimmung in Stufe 2 nicht erreichbar** (siehe A21) | Datenblatt und Test sind gut. Der Satz verspricht aber die Rücknahme „unter Plan › App und Daten“, und diesen Weg gibt es in der neuen Oberfläche nicht. |
| A21 ⛔ | Zustimmung vor dem ersten Foto, mit Dienstname | teilweise | Code | **teils** | Kern-Zustimmung mit Texten `Recipe.swift:56-70`, Dienst „OpenAI“ (`Sources/DataStatements.swift:28`, `de.strings:696`). Rücknahme nur über `CoreSettingsView` (Kern `CoreSettingsView.swift:176-178`), erreichbar nur über `AppDataScreen` ← `PlanScreen`; in der neuen Oberfläche zeigt `RootView.swift:88` statt `PlanScreen` `NewProfileView`; kein Aufruf von `withdrawAIConsent` im App-Code | Die Zustimmung vor dem ersten Foto ist da. Zurücknehmen geht in Stufe 2 nicht, und der Text nennt einen Weg, den es dort nicht gibt (`de.strings:286`). |
| A18 | Fragebogen kurz, jede Frage nützt | teilweise | Code | nein | `NewQuestionnaire.swift:174-290`: bis zu etwa 20 Seiten; „Wie bist du auf GainPlate gekommen?“ (`:243`), andere Apps und Hürden (`:246-247`) ändern laut Kommentar den Plan nicht. Die Seite „Verbrannte Kalorien zum Tagesziel zählen?“ (`:289`, `de.strings:4975-4980`) bietet „Ja, dazuzählen“ an, obwohl `Z2Activity.addsToGoal = false` (`Sources/Z2Activity.swift:66`) | Mehrere Seiten ohne sichtbaren Nutzen. Eine Frage verspricht eine Wirkung, die es nach E10 nicht mehr gibt. E4 („kürzer als Cal AI“) ist nicht umgesetzt. |
| A19 ⛔ | Technik sauber | teilweise | Code und Tests | – | CI grün bei `71d9d812`; Tests zu Kontrast, XXL und Dunkel (`Tests/Z2Gp0080XxlTests.swift`, `Z2Gp0150XxlPagesTests.swift`, `Z2Gp0104DarkStage2Tests.swift`); DE und EN je 5057 Schlüssel; in `kennzahlen.md` stehen Abstürze, Abschneiden und Kontrast auf „noch nicht gemessen“ | Ein Stufe-1-Rundgang am aktuellen Stand fehlt. |
| A20 ⛔ | Eigenständig, Altersfreigabe, Schutz | teilweise | Code | teils | 18+ (`Recipe.swift:52`), Essstörungs-Hilfe; `docs/VARIANTEN.md:55` (cznay1) beschreibt noch den alten Aufbau (`dock`, `gradient`), der Code hat `quiet` und `calm` (`Recipe.swift:17-28`); Ähnlichkeitsmessung vom 30.11. | Die Zeile in VARIANTEN ist veraltet. Der Abgleich mit Schwester-Apps am aktuellen Stand fehlt, und die Rechtsfrage 18+ ist offen. |

### Teil B1 (Essen und Ziele)

| Nr. | Kurzname | Stand | Beleg-stufe | Code allein | Beleg | Grund |
|---|---|---|---|---|---|---|
| B1.1 | Nach Fett fragen, Portion anpassbar | teilweise | Code | teils | `questionCard` `MealResultView.swift:237`, `:405`; Menge `eatenRow` `:234` | Frage und Portion sind gebaut. E7 („keine Rückfragen“) und F5 („freiwilliger Knopf“) ändern die Richtung. Foto fehlt. |
| B1.2 | Gemischte Gerichte unsicherer | teilweise | Code und gemessen (alt) | ja | `MealResultView.swift:324` (`result.mixed`, `de.strings:245`); Teller-Messung: Stufe immer „mittel“ (`SOLL.md:100`) | Der Hinweis ist da. Dass die Schätzung bei gemischten Gerichten tatsächlich gröber ausfällt, ist nicht gemessen. |
| B1.3 | Schnelles Nachtragen ohne Foto | teilweise | Code | ja | Plus-Blatt Foto, Strichcode, Suchen, Gemerkte (GP-0180, `Sources/Z2PlusSheet.swift`); „Oft gegessen“, „Zuletzt“ (`NewSearchLogic.swift:109`) | Im Code erfüllt; Foto fehlt. |
| B1.4 | Essstörungs-Hilfe, kein Abnehm-Versprechen, Ziel klar | teilweise | Code und Tests | ja | `Protection.swift`, `ProtectionGate`, `Tests/CareStateTests.swift`, `Z2Gp0090ProtectionAllPagesTests.swift`; Ziel direkt nach der Begrüßung (`NewQuestionnaire.swift:181`); Abnehmen noch nicht in `goalOptions` (`:164-172`, F10) | Im Code erfüllt; Schutzfall-Fotos der Stufe 2 fehlen. |

Hinweis: Der Abschnitt „Genauigkeit der KI“ in Teil B ist kein eigener Zählpunkt. Er steckt in A9, A12 und im Freigabetest (`FREIGABE.md`).

## 2. Vorläufige Punktzahl (Fassung 3.2, Stand `808ccf19`)

Rechenweg: erfüllt 2, teilweise 1, offen oder nicht geprüft 0.

- **Teil A:** A1 und A2 sind offen (je 0). Die übrigen 19 Punkte sind teilweise (je 1). Summe 19 von 42. 19 ÷ 42 × 40 = **18,1**.
- **Teil B (B1):** 4 Punkte teilweise, also 4 von 8. 4 ÷ 8 × 20 = **10,0**.
- **Eigenes Soll (`SOLL.md` Abschnitte 3 bis 5, 16 Punkte):** nur eine grobe Zählung aus dem Code. 15 Punkte stehen auf teilweise, weil Fotos fehlen. P6 (erstes Ergebnis vor der Bezahlseite) ist offen, wegen `freeScans: 0`. Das ergibt 15 von 32, also 15 ÷ 32 × 40 = **18,8**. Diese Zahl ist **nicht belastbar**, weil das Soll inhaltlich veraltet ist: Abschnitt 1 nennt noch „nur zunehmen“, V2 die Spanne, P3 den Überschuss. Der Masterplan (E3, 38a) überholt das. Ein Gegenleser würde das Soll erst neu fassen.
- **Summe (vorläufig): 18,1 + 10,0 + 18,8 = 46,9.**
- Sperrpunkte, die nicht voll erfüllt sind: A1 (offen), A3, A4, A12, A19, A20 und A21 (alle teilweise). **Nicht einreichbar.**

Zur Einordnung, ohne neue Zahl: Würden aktuelle Fotos alles bestätigen, was der Code schon erfüllt (Spalte „Code allein“ = ja), stiegen 11 A-Punkte und 3 B-Punkte von 1 auf 2. Dann wären es Teil A 30 von 42 (28,6) und Teil B 7 von 8 (17,5). Der größte Hebel für die Zahl ist darum ein Fotolauf am aktuellen Stand, nicht neuer Code.

## 3. Lückenliste (jeder Punkt, der nicht „erfüllt“ ist)

Klassen: **(a)** allein im App-Code lösbar, ohne den Inhaber · **(b)** braucht eine Entscheidung des Inhabers · **(c)** braucht Kern, Bezahlseite, Vermittler, CI oder Regelwerk · **(d)** braucht Fotos, Messungen oder Menschen. Ein Punkt kann mehrere Klassen haben.

| Nr. | Lücke | Klasse | Was zu tun ist |
|---|---|---|---|
| A1 ⛔ | Kein Gratis-Ergebnis ohne Abschluss des Tests | **(b)** neue Frage | Messlatte A1 steht gegen das Bezahlmodell vom 30.11. und gegen E6. Frage an Inhaber und Messlatten-Strang: Zählt der kostenlose Apple-Test als „Gratis-Auswertung“ im Sinn von A1? Wenn nein, wird die Ausnahme in `PORTFOLIO.md` festgehalten. Keine Code-Änderung ohne Antwort. |
| A2 | Preis erst auf der Bezahlseite | **(b)** F9, danach (a) | Erst nach F9 und dem Bezahlseiten-Block ab 12.12. (Umsetzungsplan, Abschnitt 3). Danach in der App lösbar: eine Zeile auf der Plan-fertig-Seite mit dem Preis aus StoreKit (`Product.displayPrice`), nie eine fest eingetippte Zahl. |
| A3 ⛔ | 14 statt 7 Tage Test, Foto fehlt | **(b)/(c)** F9, E5, App Store Connect; **(d)** | Der Zweig `gp-0170-testzeit-7` liegt bereit und wird absichtlich nicht vor dem 12.12. eingemischt. Dabei den Hilfetext `de.strings:2260` („14 Tage“) mitziehen. |
| A4 ⛔ | nur Code | **(d)** | Foto der Bezahlseite und Rundgang nach dem Schließen, mit StoreKit-Testdatei. |
| A5, A6, A8, A11, A13, A14, A15 | nur Code | **(d)** | Fotolauf am aktuellen Stand mit Stufe 2 (Belegfotos 3 bis 8). |
| A7 | Stufe 2 zeigt neben der „ca.“-Zahl eine Spanne (gegen 38a) | **(a)** | Siehe Top 1. Wünscht der Inhaber die Spanne doch, dann gehört sie in die Antwort auf F4 (b). |
| A9, A10 | Messung nur am alten Stand | **(d)** | Kleiner Satz nur nach Änderung am Rezept (Nr. 36 b); vor der Einreichung einmal mit dem Veröffentlichungs-Modell (Block 2 und 4). |
| A12 ⛔ | Genauigkeit nicht belegt; „Meist zwischen …“ | **(a)** für den Text, **(d)** für den Beleg, **(b)** für das Modell (F3, Block 2) | Text siehe Top 1; G-15 und der verdeckte Lauf gehören zum Prüflauf im Januar. |
| A16 | Direktvergleich fehlt | **(d)** | Kostenloser Teil (Nr. 36 c): Tipper und Zeit gegen einen neuen KI-Chat, dreimal mit Stoppuhr am iPhone. Der Rest nach der Modellwahl. |
| A17 | Rücknahme der Zustimmung nicht erreichbar, falscher Pfad im Text | **(a)**; Wortlaut-Rechtsfrage **(b)** | Siehe Top 2. |
| A21 ⛔ | Dasselbe | **(a)**, dazu Foto **(d)** | Siehe Top 2. |
| A18 | Fragebogen lang; Seite „Verbrannte Kalorien“ verspricht, was nicht passiert | **(a)**; das Ziel „kürzer als Cal AI“ braucht eine belegte Vergleichszahl **(d)** | Siehe Top 3 und Top 5. |
| A19 ⛔ | Rundgang am Stand fehlt | **(c)** Rundgang-Roboter, **(d)** | Dazu kleiner App-Fehler (a): `de.strings:2260` „… und wie viel. vor dem Kauf …“ (kleines „vor“ nach dem Punkt) berichtigen. |
| A20 ⛔ | `VARIANTEN.md` veraltet; Abgleich mit Schwester-Apps; Rechtsfrage 18+ | **(c)** Regelwerk auf `cznay1` (Meldung an den Strang „Apps zum Branchenführer optimieren“), **(d)** Fotos, **(b)** Rechtsfrage | App-Code nicht betroffen. |
| B1.1 | Fett-Frage gegen E7 und F5 | **(b)** F5 | Nach der Antwort: Fett-Frage zum freiwilligen Knopf umbauen (App-Code, `MealResultView.swift:405`). Vorher nichts ändern. |
| B1.2 | Gröbere Schätzung bei gemischten Gerichten nicht gemessen | **(d)** | Teller-Satz mit gemischten Gerichten im Prüflauf getrennt ausweisen. |
| B1.3, B1.4 | nur Code | **(d)** | Fotos, im Schutzfall auch das Tagebuch und den Export (offen aus dem Nachsehen vom 2.12., `SOLL.md:248`). |

**Weitere Befunde gegen den Masterplan (nicht als Messlatten-Punkt gezählt):**

- Der Gesundheitswert je Mahlzeit ist in Stufe 2 an (`MealResultView.swift:253-258`, `Views/DiaryView.swift:1018-1021`). Das widerspricht E10 („keine Noten fürs Essen“). Abbau nach **F1 (b)**; der Zweig `gp-0185` liegt bereit.
- Vitaminlisten (E10): **F13 (b)**, vorgeschlagen.
- Wasser auf Heute: **F7 (b)**.
- Die Tageswertung 1–10 ist ab Werk aus (`NewDayScore.swift:83`), der Code ist noch da. Das ist in Ordnung.

## 4. Top 5 der Klasse (a), nach Nutzen für den Nutzer

1. **Zustimmung zur KI-Auswertung in der neuen Oberfläche zurücknehmbar machen und den Pfad im Text berichtigen (A21 ⛔, A17).**
   - *Lücke:* In der neuen Oberfläche ruft keine Stelle `core.withdrawAIConsent()` auf. Der Zustimmungstext verspricht aber „jederzeit unter Plan › App und Daten“ (`de.strings:286`), und diesen Bereich gibt es dort nicht.
   - *Bau:* In `Sources/Views/NewProfileView.swift` unter „Rechtliches“ (`NewProfileLegalPage`) oder „Export und Sicherung“ eine Zeile „KI-Auswertung“ mit Stand und „Zustimmung zurücknehmen“. Sie ruft die öffentliche Kern-Methode `withdrawAIConsent()` auf, der Kern wird nicht geändert.
   - *Text:* Eine Stufe-2-Fassung des Satzes (z. B. Schlüssel `kern.consent.local.detail.s2` mit „Profil › Rechtliches“), umgeschaltet in `Recipe.config.texts` (`Recipe.swift:63`) nach `NewSurface.isOn`. Beides in DE und EN.
   - *Test:* XCTest, dass `NewProfileRows`/die Rechtliches-Seite die Zeile enthält. Dazu ein String-Test, dass der in der neuen Oberfläche benutzte Zustimmungstext weder „Plan ›“ noch „App und Daten“ enthält (nach dem Muster von `Tests/HelpMapNewSurfaceTests.swift:49-60`).
2. **Spanne „Meist zwischen X und Y kcal“ im Stufe-2-Ergebnis an Nr. 38a angleichen (A7, A12 ⛔, Nr. 38).**
   - *Lücke:* `Z2PhotoRange.line` (`Sources/Z2PhotoRange.swift:21`) wird in `MealResultView.swift:589` gezeigt. Das ist eine zweite, ungerundete Zahlenangabe, und „Meist“ behauptet eine Trefferquote, die nicht gemessen ist.
   - *Bau:* `Z2PhotoRange.isOn` liefert `false`, bis der Inhaber unter F4 etwas anderes sagt. Der Code bleibt, `Estimate.swift` wird nicht berührt.
   - *Test:* `Tests/Z2PhotoRangeTests.swift` und `Z2Da0028ApproxRuleTests.swift` anpassen: In Stufe 2 enthält das Ergebnis keine Zeile `z2.range.*`, und je Bildschirm steht genau ein „ca.“.
3. **Frage „Verbrannte Kalorien zum Tagesziel zählen?“ aus dem Fragebogen nehmen, solange `Z2Activity.addsToGoal == false` (E10, A18, ehrliche Texte).**
   - *Lücke:* Die Seite (`NewQuestionnaire.swift:289`, `Z2Activity.swift:52-55`) bietet „Ja, dazuzählen … höchstens %d kcal am Tag“ an (`de.strings:4979-4980`), ohne jede Wirkung (`Z2Activity.swift:66`). Der Nutzer wird damit falsch informiert.
   - *Bau:* `showsQuestion` gibt zusätzlich nur `true` zurück, wenn `addsToGoal` an ist.
   - *Test:* Erweiterung von `Tests/Z2Gp0178BurnedSeparateTests.swift`: Mit Stufe 2, Health verfügbar und ohne Schutzfall enthält `NewQuestionnaire.questions` (nach `isVisible`) keine Frage mit `Z2Activity.burnedAnswerID`.
4. **Alte Pfade „Plan › …“ in Texten der neuen Oberfläche ersetzen (Bedienbarkeit, Nr. 41 Stammplatz, A19).**
   - *Lücke:* 38 Schlüssel je Sprache nennen „Plan ›“. Mindestens diese erscheinen in Stufe 2: `kern.consent.local.detail` (Zustimmung), `g29.weekly.locked` (`Views/ProgressAreas.swift:866`, Wochen-Abgleich der neuen Oberfläche) und `help3.subscription.body` („Plan › App und Daten › Premium und Gutschein“).
   - *Bau:* Für jeden Schlüssel, den die neue Oberfläche zeigt, eine `.s2`/`ns.`-Fassung mit dem echten Weg (Profil › …). Umschalten wie bei `Z2PhotoPrivacy.swift:27`.
   - *Test:* Eine Liste der in Stufe 2 erreichbaren Schlüssel, geprüft wie `HelpMapNewSurfaceTests.testP8ArticlesAvoidOldWays`.
5. **Fragebogen der Stufe 2 straffen: nur Seiten mit sichtbarem Nutzen (A18, E4-Richtung).**
   - *Lücke:* „Wie bist du auf GainPlate gekommen?“ (`Z2StartExtras.sourcePage`, `NewQuestionnaire.swift:243`) wird nirgends genutzt und nie gesendet. Die Seiten „andere Apps“ und „Hürden“ (`:246-247`) ändern laut Kommentar den Plan nicht.
   - *Bau:* Die Herkunfts-Seite ausblenden. Hürden und Wünsche entweder sichtbar nutzen (z. B. ein Satz auf der Plan-fertig-Seite, der die gewählte Hürde aufgreift, aus fester Textliste) oder ausblenden.
   - *Test:* XCTest zählt die sichtbaren Seiten für die Standardantworten, mit Obergrenze als Bremse gegen neues Anwachsen, und prüft, dass jede sichtbare Frage-ID in einer Liste „wird genutzt von …“ steht.
   - *Grenze:* Keine Zahl „Cal AI hat N Fragen“ erfinden. Der Vergleich mit Cal AI bleibt (d).

Kleiner, aber sofort machbar (a): Großschreibung in `de.strings:2260` („vor dem Kauf“ → „Vor dem Kauf“).

## Was diese Bewertung nicht leistet

- Keine Fotos, kein Gerät, kein KI-Lauf. Alle „teilweise“ aus Code sind Kandidaten für „erfüllt“, sobald ein Fotolauf am Stand `808ccf19` oder neuer sie zeigt.
- Freigabe ist getrennt von der Zahl (Nr. 11): verdeckter Lauf, Direktvergleich, Rechtsprüfung und das Ja des Inhabers fehlen ohnehin.
