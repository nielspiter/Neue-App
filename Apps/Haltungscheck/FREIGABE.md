# Freigabe-Selbstprüfung: Setfolio (App-Ordner Haltungscheck)

Stand: 16.12.2026 · Zweig `claude/training-leitbild` · **Code-Stand `60f08ea1`** (16.12., 11:30 UTC; Prüflauf CI 49786322216
grün, TestFlight-Lauf 49788868335 grün) · Maßstab: `docs/MESSLATTE.md` **Fassung 3.2** auf `claude/project-thread-cznay1`
(Commit `f8f5f99c`), Freigaberegel **Fassung 3.1 Nr. 11** (gilt unverändert, ergänzt um Nr. 12, 24, 27, 30, 35–40) ·
Soll: `SOLL.md` Abschnitte 3 und 5–7b (Tagebuch) und Anhang 1c (Baustein Technik).

**Art der Bewertung:** Selbstbewertung des App-Strangs, also **vorläufig** (Messlatte „Punktzahl“: gilt erst nach
unabhängiger Gegenprüfung). Grundlage: Quelltext und Tests (gelesen, nicht nur angenommen), Texte in `Resources/*.lproj`,
`store/*.md`, `docs/haltungscheck/*.html`, `Resources/PrivacyInfo.xcprivacy` und die Bildschirmfotos
`docs/screenshots/Haltungscheck-*.jpg`. Kein iPhone, kein Testkauf, kein KI-Lauf.

**Wichtig zu den Fotos:** Alle Fotos stammen aus Commit `6ed595d5` (Lauf vom 15.12.) und sind damit **älter als der
Code-Stand `60f08ea1`** (Einheit kg/lb, Pausen-Ring, Warnung bei kurzem Training, Mehrzahl „Rekorde“). Nach Messlatte
„Belegfotos“ zählen sie streng genommen nicht. Der neue Fotolauf 49788871887 stand bei Abschluss dieser Prüfung noch in
der Warteschlange. Deshalb stehen unten zwei Zahlen: mit den Fotos vom 15.12. und streng ohne sie.

---

## Kurzurteil

**Noch nicht freigabereif**, weil (Einzelheiten in Abschnitt 4):

1. Die Punktzahl liegt bei **75,6** (mit Fotos vom 15.12.) bzw. **56,7** (streng), also unter 85.
2. **8 von 13 Pflichtpunkten** sind nur „teilweise“ belegt. Darunter ist ein echter Fehler: Die Spalte „Letztes Mal“
   zeigt im ersten Arbeitssatz den Wert des **Aufwärmsatzes**. Das ist auf allen acht App-Store-Fotos „Training läuft“
   zu sehen.
3. Die Sperrpunkte **A1, A4, A12, A19 und A20** sind nicht voll erfüllt. Nr. 24 (Direktvergleich), Nr. 30 (Grundabläufe)
   und die Sperrfragen aus Nr. 40 sind nicht geprüft.
4. Der **Freigabetest des Bausteins Technik** ist nie gelaufen: `qa/testfotos/faelle.json` hat 0 Fälle, und in
   `docs/qualitaet/Haltungscheck/kennzahlen.md` steht überall „noch nicht gemessen“. „Nicht geprüft“ ist nicht „bestanden“.
5. Es fehlen der **Vergleich mit Hevy** (Nr. 12) oder ein Beschluss „Marktversuch“ in `docs/PORTFOLIO.md`, der Technik-Rundgang
   am Gerät, eine unabhängige Gegenprüfung und das **Ja des Inhabers**.
6. Vor dem Einreichen muss der Inhaber noch einiges selbst erledigen: Name und Anschrift auf der Datenschutzseite,
   Support-Adresse, Markenprüfung „Setfolio“, Preise und Einträge in App Store Connect.

---

## 1. Messlatte Teil A (Sperrpunkte mit ⛔)

Legende: **erfüllt** / **teilweise** / **offen**. „Code“ = im Quelltext gelesen, „Test“ = Unit-Test vorhanden und im
grünen Prüflauf 49786322216 gelaufen, „Foto“ = Bildschirmfoto vom 15.12.

| Nr. | Status | Beleg und Begründung |
| --- | --- | --- |
| A1 ⛔ | teilweise | Code: Bezahlseite erst nach dem ersten gespeicherten Training, genau einmal (`Sources/Views/RootView.swift:16`, `:65`, `:183–189`, Schlüssel `satzbuch.paywallAfterFirst`); Eintragen und Verlauf ohne Grenze; 3 Gratis-KI-Checks (`Sources/Recipe.swift:40`). Einstieg `planThenMain`, deshalb bietet der Kern nach dem ersten Technik-Ergebnis keine eigene Bezahlseite an (`PhotoCore/Capture/ScanFlow.swift:512`). Kein Rundgang auf dem Gerät, kein Foto vom Ablauf |
| A2 | offen | Im Fragebogen steht kein Preis (`Resources/de.lproj/Localizable.strings:197–227`, Foto `1-fragebogen`). Der Preis erscheint erst auf der Bezahlseite und im Store-Text |
| A3 ⛔ | erfüllt (Foto) | Foto `9-bezahlseite`: Preis, Zeitraum, „7 Tage kostenlos testen“, „Erste Abbuchung am 22. Dezember 2026“, Schließen-Kreuz sichtbar, „Käufe wiederherstellen“. Einschränkung: Das Foto zeigt Beispielpreise (29,99 €), keinen echten Store-Preis |
| A4 ⛔ | teilweise | Code: nur Jahres- und Monatsabo (`Recipe.swift:41–45`), kein Wochenabo, die Bezahlseite erscheint von selbst nur einmal. Ob der angezeigte Preis dem abgebuchten Betrag entspricht, zeigt erst ein Testkauf (Nr. 10). Die Preise sind in App Store Connect noch nicht angelegt |
| A5 | erfüllt | Code: keine weiteren Kaufstellen, keine Scan-Pakete, keine Wartezeit (`Recipe.swift`, `FreeLimits` in `Sources/Log/Views/TrainingScreen.swift:6`) |
| A6 | teilweise | Code: „Abo verwalten oder kündigen“ mit Erklärung (`PhotoCore/Profile/CoreSettingsView.swift:149–158`), erreichbar über Ich → Einstellungen (`MeScreen.swift:64–65`, `:175`). Kein aktuelles Foto (Belegfoto 5 fehlt) |
| A7 | erfüllt | Foto `4-ergebnis`: Winkel als Spanne („75–85°“); Tests `testAnglesShownAsRoundedRange`, `testTwoConfidenceWords` |
| A8 | erfüllt | Foto `s-de-2-training-laeuft`: „Steigern? … weil alle 3 Sätze …“. Technik: Fehlerbild mit Grund (`FaultCard`, Tests `testFaultsSortedBySeverity`) |
| A9 | teilweise | Ergebnisse werden gespeichert (SwiftData `TechniqueCheck`), Winkel vom Gerät sind stabil. Es gab keinen Doppeltest mit Testfotos (`kennzahlen.md`: „Wiederholbarkeit noch nicht gemessen“) |
| A10 | teilweise | „Nicht beurteilbar“ als eigenes Ergebnis (Test `testNotJudgeableIsOwnResult`, Foto `4b-nicht-beurteilbar` mit Beispieldaten). Keine echten Fehlfotos gelaufen |
| A11 | teilweise | Code: „Andere Übung“, Beschreibungsfeld, Rückfrage (`user_question`), Sätze im Tagebuch bearbeiten. Kein Rundgang-Beleg |
| A12 ⛔ | teilweise | Tests zu Nr. 37/38 vorhanden (`testUncertainFaultStaysUncertainEverywhere`, `testDegreesOnlyFromJointPointsWithOrigin`, `testNoGreenVerdictFromOnePhoto`). **Der Sperrfehler „Entwarnung bei rundem Rücken“ wurde nie gemessen.** Texte: `video.privacy` nennt Video-Winkel „Messungen“ (`de.lproj:321`, EN `:321`) statt Schätzungen. Auf der Hilfeseite stand „schätzt die KI die Winkel“; das habe ich behoben (Abschnitt 5) |
| A13 | erfüllt | Foto `4-ergebnis`: „Gradzahlen hat das iPhone … gerechnet … Von der KI kommen keine Gradzahlen“; 1-Wdh.-Maximum als „geschätzt (Epley)“ gekennzeichnet (`de.lproj:538`, `:542`) |
| A14 | erfüllt | Foto `s-de-2`: „Heute 70 kg probieren“ (konkrete Handlung); Technik: Merksatz für den nächsten Satz |
| A15 | erfüllt | Foto `s-de-1-verlauf` (Wochen-Serie, Karten nach Datum); Erinnerungen „täglich üben / samstags prüfen“ (`Sources/Views/ProfileScreen.swift:11–12`, `:69`) |
| A16 | teilweise | Rechnet auf dem Gerät (Volumen, Rekorde, Epley, Scheibenrechner, Aufwärmsätze; Tests). Nach Nr. 24 zählt A16 aber erst als erfüllt, wenn der Direktvergleich bestanden ist, und der ist nicht gelaufen |
| A17 | erfüllt | Abfang-Test `Tests/DataSheetTests.swift` (`testPhotoAnalysisSendsOnlyTheDataSheetFields`, `testContextWithoutPlanHasNoPersonalData`), Foto `3-zustimmung`, CSV-Export ohne Abo (`Sources/Log/Views/MeScreen.swift:51`, Test `testExportCSV`). Wortlaut-Hinweis: `privacy.photo` (`de.lproj:298`) sagt erst „ein Standbild wird übertragen“ und dann „deine Fotos … bleiben auf dem iPhone“. Besser wäre „werden nur auf dem iPhone gespeichert“ (Liste 4a) |
| A21 ⛔ | erfüllt | Foto `3-zustimmung`: Empfänger „OpenAI“ genannt, „Nicht jetzt“, „Ohne deine Zustimmung wird kein Foto übertragen“; Datenschutzseite nennt Cloudflare und OpenAI. Vorbehalt: Wechselt der Vermittler den Anbieter (`PROVIDER`), müssen der Zustimmungstext und die Datenschutzseite angepasst werden |
| A18 | erfüllt | 5 Fragen (Geburtsjahr, Ort, Tage pro Woche, Erfahrung, Schmerzen; `Recipe.swift:121–162`); Ort und Tage bestimmen den Startplan (Foto `2-plan`: „Vorschlag für 3 Trainings pro Woche“), Erfahrung geht an die KI, Schmerzen lösen einen Hinweis aus |
| A19 ⛔ | teilweise | Bau und 64 Tests grün (CI 49786322216); `scripts/check_strings.py` ohne Befund für Haltungscheck (nur Hinweise auf unbenutzte Schlüssel); Fotos dunkel (`10-training-dunkel`) und größte Schrift (`3c`, `6b`, `4f`, `bezahlseite-groesste-schrift`) ohne Abschneiden. Offen: kein Stufe-1-Rundgang am Stand `60f08ea1`, Absturzfreiheit am Gerät ungeprüft, Vorwert-Fehler (siehe P4). Die Kern-Bildschirme (Bezahlseite, Zustimmung, Einstellungen) gibt es nur auf Deutsch und Englisch (`PhotoCore/Resources` hat nur `de.lproj`, `en.lproj`), obwohl der Store-Text in 8 Sprachen vorliegt |
| A20 ⛔ | teilweise | Eigener Nutzen (Tagebuch plus Technik-Reiter), eigener Name, eigene Schriften und Farben, eigene Texte; Ähnlichkeit zu Formwerk 75 % Bild / 1 % Sätze (`kennzahlen.md`, Stand 29.11., also vor dem Umbau). Es gibt keinen Fotovergleich mit Schwester-Apps am heutigen Aussehen. Altersfreigabe in App Store Connect ist nicht gesetzt (in der App ab 16: `Recipe.swift:51`). `APP.md` beschreibt das Aussehen noch veraltet (Fuchsia/Violett, Kniebeuge-Symbol) |

**Teil A:** erfüllt 10 (A3, A5, A7, A8, A13, A14, A15, A17, A18, A21), teilweise 10, offen 1 (A2) → 30 von 42 → **28,6 von 40**.
Streng (Fotos vom 15.12. zählen nicht): nur A5 erfüllt, A2 offen, Rest teilweise → 21 von 42 → **20,0**.

## 2. Messlatte Teil B (Gruppe B3, Baustein Technik)

Wie bei der letzten unabhängigen Prüfung zählen B3.1 bis B3.4. B3.5 ist eine Konzeptfrage und kein Prüfpunkt.

| Nr. | Status | Beleg |
| --- | --- | --- |
| B3.1 Aufnahme-Schablone | erfüllt | Umriss bzw. letztes Foto durchscheinend in der Kamera (`Recipe.swift:89–91`), Selbstauslöser mit Umriss (Foto `4e-selbstausloeser`), Aufstell-Hilfe (Foto `s-de-4-uebung-waehlen`) |
| B3.2 Vergleich nebeneinander, Zeitstrahl mit Erinnerung | teilweise | Code: Vergleich und Technik-Verlauf (`Sources/Views/ProgressScreen.swift`), Erinnerungen. Kein aktuelles Foto vom Vergleich |
| B3.3 Keine Gesamtnote, ab 16 | erfüllt | Keine Punkte für Personen (Test `testNoGreenVerdictFromOnePhoto`), Altersfrage (`q.birth.sub` „ab 16“), Foto `4-ergebnis` |
| B3.4 Keine medizinisch klingenden Messwerte ohne Einordnung | teilweise | Foto-Weg korrekt („etwa“, Herkunft). Der Video-Bericht nennt Winkel aber „Messungen aus 2D-Bildern“ (`video.privacy`, alle 8 Sprachen), entgegen Nr. 38 und dem eigenen Wort „geschätzt“ |

**Teil B:** 6 von 8 → **15,0 von 20**. Streng: 4 von 8 → **10,0**.

## 3. Eigenes Soll (`SOLL.md`)

### Pflicht P1–P13

| Nr. | Status | Beleg |
| --- | --- | --- |
| P1 Menü Verlauf · Training · Ich, Start auf „Training“ | erfüllt | `RootView.swift:20` (`tab = "training"`), `:35–46`; Fotos `s-de-1`, `s-de-5` |
| P2 Leeres Training 1 Tipp, Routine 2 Tipps | erfüllt | Foto `s-de-5-training`: Kachel „Leeres Training“, Start-Knopf je Routine (sogar 1 Tipp). Die Tipps sind am Gerät nicht gezählt |
| P3 Bibliothek ca. 60, Suche, Muskel-Filter, eigene (gratis 7) | teilweise | 61 Übungen (`Sources/Training/ExerciseLibrary.swift:97ff.`), `.searchable` und Muskel-Filter (`LiftPickerSheet.swift:16–26`, `:87`), Grenze 7 (`:108`); Tests `testAboutSixtyExercisesWithUniqueIDs`, `testSearchBothLanguagesAndFilters`. **Kein Foto der Übungs-Liste** (`s-*-4-uebung-waehlen` zeigt die Technik-Auswahl) |
| P4 Satz-Zeilen mit Vorwert, Satz-Art, Tipp übernimmt Vorwert | teilweise, **Befund** | Satz-Arten (`LogModels.swift:6`), „übernehmen“ (`ActiveWorkoutView.swift:610–620`). **Fehler:** `ActiveWorkoutView.swift:291` und `:398` ordnen den Vorwert nach der Satznummer **mit** Aufwärmsätzen zu, `WorkoutSession.start` (`WorkoutSession.swift:72`) aber **ohne**. Folge auf Foto `s-de-2` (und allen `s-*-2`): Satz 1 ist mit 65 kg vorbelegt, „Letztes Mal 40 kg × 10“ ist aber der Aufwärmsatz, und „übernehmen“ würde 40 kg in einen Arbeitssatz schreiben. Dazu kein Test |
| P5 Pausen-Uhr nach Haken, ±15 s, überspringen, Standard, Ton/Vibration | teilweise | Endzeit statt Zähler (`WorkoutSession.swift:35–37`, `:191–215`), Mitteilung (`:218–233`), Standard in Einstellungen (`FinishViews.swift:188–212`, `ProfileScreen.swift:19`), Haptik am Ende (`ActiveWorkoutView.swift:906–909`). Pausen-Ring neu in `60f08ea1` ohne Foto; Ton im Hintergrund nur am Gerät prüfbar |
| P6 Beenden → Speichern (Titel, Notiz, Gefühl 1–5) → Zusammenfassung | teilweise | `FinishViews.swift:14–64` (Gefühl), `:106–130` (n-tes Training, Serie, Rekorde). Kein Foto |
| P7 Routinen in Ordnern, 6 Einsteiger-Pläne, gratis 3 | erfüllt | `LogModels.swift:95`, `:159–165`; Foto `s-de-5` (Ordner „Plan 3×“, „Einsteiger-Pläne · gratis“); Test `testStarterPlansUseLibraryExercises` |
| P8 Übungs-Seite: Übersicht · Verlauf · Technik · Rekorde | teilweise | `LiftDetailView.swift:32`. Kein Foto |
| P9 Verlauf: Serie, Karten (Dauer, Volumen, Übungen, Rekorde) | erfüllt | Foto `s-de-1-verlauf`. Auf dem Foto steht noch „1 Rekorde“; laut Commit `60f08ea1` ist das behoben, ein neues Foto steht aus |
| P10 Ich: Kopf (Zahl, 12-Wochen-Diagramm), Statistik, Übungen, Kalender, Technik, Einstellungen | teilweise | Foto `s-de-3-ich`: alle Einträge da, „6 Trainings gesamt“. Im Kopf steht statt des 12-Wochen-Diagramms das Wochenziel mit Bögen (das Diagramm liegt in Statistik); Soll und Bau weichen voneinander ab |
| P11 Statistik: Volumen je Woche, Muskeln, Rekorde mit Datum, ganzer Zeitraum gratis | teilweise | `MeScreen.swift:333–372` (Zeiträume bis „Alles“, keine Abo-Sperre), `LogMath.weeklyVolume`, `muscleSets`, `records`. Kein Foto |
| P12 Laufendes Training übersteht Schließen | teilweise | Entwurf wird bei jeder Änderung gespeichert und beim Start geladen (`WorkoutSession.swift:31`, `:46–57`). Kein Test für den Neustart. Die Endzeit der Pausen-Uhr (`restEnd`) wird **nicht** gespeichert (die Mitteilung kommt trotzdem). Nur am Gerät prüfbar (App beenden, neu öffnen) |
| P13 DE + EN, Daten nur auf dem iPhone, CSV-Export | erfüllt | `check_strings.py` „Übersetzungen OK“, 8 Sprachen (Test `testAllEightLanguagesAreBundled`); `DataSheetTests`; `LogExport.swift`, Test `testExportCSV`; keine Netzaufrufe in `Sources/` (kein `URLSession`) |

### Vorsprung, Vermeiden, Aussehen

| Nr. | Status | Beleg |
| --- | --- | --- |
| V1 Technik-Reiter auf der Übungs-Seite | teilweise | `LiftDetailView.swift:32`, `TechniqueLauncher` (`RootView.swift:68–77`); Technik-Ablauf auf den Fotos `s-de-4`, `4-ergebnis`, den Reiter selbst zeigt kein Foto |
| V2 „Steigern?“ mit Begründung, +2,5 kg / Beine +5 kg | erfüllt | `LogMath.swift:105–122`, Tests `testAdviceIncreaseWhenAllSetsReachTarget`, `testAdviceHoldNamesShortSet`; Foto `s-de-2` (Kniebeuge +5 kg) |
| V3 Kein Konto, Verlauf und Diagramme immer gratis | erfüllt | Keine Abo-Abfrage in Verlauf oder Statistik (`hasAccess` nur bei Routinen und eigenen Übungen) |
| V4 Bezahlseite erst nach Training 1, genau einmal | teilweise | `RootView.swift:183–189`; kein Rundgang am Gerät |
| X1 Kein Strom, kein Konto | erfüllt | keine Netzaufrufe in `Sources/` |
| X2 Keine Schranke vor Eintragen oder Verlauf | erfüllt | wie V3 |
| X3 Pausen-Uhr verliert keine Zeit | erfüllt | Endzeit (`WorkoutSession.swift:35–37`) |
| X4 Keine Versprechen „in X Wochen“ | erfüllt | Textsuche DE ohne Treffer (Muskelzuwachs, garantiert, „in X Wochen“) |
| X5 Kein Vergleich mit anderen | erfüllt | keine Rangliste, kein Teilen-Strom |
| K1 Kein KI-Standardmuster | teilweise | Verlauf auf der Bezahlseite (Foto `9-bezahlseite`, kommt aus dem Kern), Verlauf am Siegel der Zusammenfassung (`FinishViews.swift:115`, `theme.gradient`), Symbol im getönten Quadrat auf den Kacheln „Leeres Training“ und „Technik prüfen“ (Foto `s-de-5`), Kachelraster mit Symbol im Kreis (Foto `s-de-4`) |
| K2 Eigene Schriften, mindestens 3 Stufen | erfüllt | `project.yml:37` (Plus Jakarta Sans, Outfit), `Sources/Log/Brand.swift`; auf allen Fotos zu sehen |
| K3 Eigenes Diagramm (Hantel statt Ring) | teilweise | Bögen statt Hantel (Stilwahl „Bogen“, `entwuerfe/bewertung.md` Runde 3), kein Ring, also sinngemäß erfüllt. Das Soll nennt noch Hantel und „Rot = Rekord“, die Rekord-Marken sind aber orange getönt. Soll nachziehen |
| K4 Zwei Markenzeichen auf dem Start | erfüllt | Foto `s-de-1`: Wochenziel-Bögen mit „Als Nächstes · Starten“, Zeitleiste mit Datumsspalte und Rekord-Marke |
| K5 Abstand zu Hevy | erfüllt (an Entwürfen) | `entwuerfe/bewertung.md` Runde v2b: Bogen 6/6 |
| K6 Blindprüfung | erfüllt (an Entwürfen) | `entwuerfe/bewertung.md` Runde 3 (Astra 88,0, Claude 82,5) |
| K7 Stil zentral | erfüllt | `Brand.swift`, `Recipe.swift:10–35` |
| K8 Leicht und modern | erfüllt | Fotos hell, ein Akzent, echter Dunkelmodus (`10-training-dunkel`) |

**Eigenes Soll:** P 18/26 · V 6/8 · X 10/10 · K 14/16 = 48 von 60 → **32,0 von 40**. Streng: 40 von 60 → **26,7**.

### Freigabetest (Soll Abschnitt 3 und Anhang 1c)

| Teil | Stand |
| --- | --- |
| Tagebuch (rechnet nur Eingetragenes) | durch Tests belegt (`testVolumeCountsOnlyDoneSets`, `testRecordsAndNewRecords`, `testOneRepMax`, Einheiten-Tests) |
| Technik: Sperrfehler (1) Entwarnung bei rundem Rücken / hängender Hüfte, (2) Auswertung trotz falscher Übung oder Person nicht im Bild, (3) Gradzahl ohne Erkennung, (4) Tipp trotz Schmerzen | **nicht geprüft.** (3) und (4) sind durch Tests abgesichert (`testDegreesOnlyFromJointPointsWithOrigin`, `PainCard`). (1) und (2) brauchen den verdeckten Fotosatz: mindestens 20 je Übung, mindestens 4 Übungen. `qa/testfotos/faelle.json` hat 0 Fälle |
| Zielwert 75 % bei beurteilbaren Fällen | nicht gemessen |

## 4. Punktzahl (Messlatte, Abschnitt „Punktzahl“)

| Teil | mit Fotos vom 15.12. | streng (Fotos älter als Code) |
| --- | --- | --- |
| Teil A (40) | 28,6 | 20,0 |
| Teil B3 (20) | 15,0 | 10,0 |
| Eigenes Soll (40) | 32,0 | 26,7 |
| **Summe** | **75,6** | **56,7** |

Stufe: **Grundniveau** (ab 70) nur mit den Fotos vom 15.12. Die letzte unabhängig geprüfte Zahl (83,2 vom 30.11.)
galt für die alte Foto-App und ist nicht vergleichbar (Messlatte Nr. 5). Nach dem laufenden Fotolauf 49788871887 gilt
wieder die linke Spalte, sofern die neuen Fotos nichts Schlechteres zeigen.

### Freigaberegel Nr. 11, Punkt für Punkt

| Bedingung | Stand |
| --- | --- |
| mindestens 85 Punkte | **nein** (75,6) |
| alle Pflichtpunkte bestanden | **nein** (P3, P4, P5, P6, P8, P10, P11, P12 teilweise) |
| kein offener Sperrpunkt | **nein** (A1, A4, A12, A19, A20 teilweise; Nr. 24, Nr. 27, Nr. 30 und die Fragen 4, 6, 7, 8, 29 aus Nr. 40 nicht geprüft) |
| kein Sperrfehler im Freigabetest, Mindestleistung erreicht | **nicht geprüft** (Technik-Baustein) |
| Technik-Rundgang und Datenblatt-Prüfung am selben Stand | Datenblatt-Abfangtest grün am Stand `60f08ea1`; **Rundgang fehlt**; `APP.md` ist veraltet (Titel „Satzbuch“, Farben, Zielbereiche „grün/orange/rot“, „Name Haltungscheck ist Arbeitsname“) |
| Vergleich mit der stärksten Alternative (Hevy) oder Ausnahme nach Nr. 12 | **nein**, kein Eintrag in `docs/PORTFOLIO.md` (dort: Haltungscheck „ruht“, Trainings-Tagebuch „Status offen“) |
| Erlebnis-Kennzahlen N2, F1, G4 | nicht gemessen |
| Ja des Inhabers | fehlt |

## 5. Blocker vor dem Einreichen

### (a) Hier im Code oder Text behebbar (App-Strang)

1. **Vorwert-Fehler beheben** (P4): Vorwert-Spalte und Startwerte gleich zuordnen, also Arbeitssätze zu Arbeitssätzen und
   Aufwärmsätze zu Aufwärmsätzen (`ActiveWorkoutView.swift:291`, `:398` gegenüber `WorkoutSession.swift:72`). Dazu ein
   Test. Danach die Store-Fotos `s-*-2` neu erzeugen, denn sie zeigen den Widerspruch „65 kg“ gegen „Letztes Mal 40 kg × 10“.
2. **Überschrift der Bezahlseite**: „Mehr Routinen und Technik-Checks für deine 3 Übungen“ stammt aus dem alten
   Technikplan (`Recipe.swift:57–59`, `paywall.headline.plan`). Für das Tagebuch immer `paywall.headline` verwenden.
3. **`video.privacy`** in 8 Sprachen: „Messungen“ durch „Schätzungen“ ersetzen (Nr. 38, B3.4, A12).
4. **`privacy.photo`** umformulieren: „… werden nur auf deinem iPhone gespeichert“ statt „bleiben auf dem iPhone“ direkt
   nach dem Satz zur Übertragung (A17).
5. **K1**: Verlauf am Siegel der Zusammenfassung entfernen (`FinishViews.swift:115`); getönte Symbol-Quadrate auf den
   Training-Kacheln prüfen. Der Verlauf auf der Bezahlseite kommt aus dem Kern (Wunsch an den Kern, „spotlight“ ohne Verlauf).
6. **Pausen-Uhr nach Neustart**: `restEnd` mit dem laufenden Training speichern (P12). Dazu ein Test „Entwurf überlebt
   Neustart“.
7. **Belegfotos ergänzen** (in `screenshots.txt`): Übungs-Liste mit Suche und Filter, Übungs-Seite mit den vier Reitern,
   Speichern und Zusammenfassung, Pausen-Ring, Statistik, Kalender, Einstellungen mit „Abo kündigen“
   (`-shotScrollTo subscription` gibt es schon), CSV teilen, Vergleich nebeneinander. Den laufenden Fotolauf 49788871887
   abwarten und ansehen.
8. **Unterlagen nachziehen**: `APP.md` (Titel Setfolio, Farben und Symbol „Bogen“, Zielbereich-Farben, offene Punkte,
   Datenblatt-Kopf), `SOLL.md` (Titel „Satzbuch“, K2/K3/K4 auf Bögen, P10 Kopf, Abschnitt 9 Punktzahl), `LEITBILD.md`
   Abschnitt 3 (Farben).
9. **Datenschutz-Etikett und Datei `PrivacyInfo.xcprivacy`** prüfen: Beschreibung und Rückfrage (freier Text) gehen an
   die KI, das wäre „Sonstige Nutzerinhalte“ (`NSPrivacyCollectedDataTypeOtherUserContent`, nicht verknüpft, App-Funktion).
   Bisher ist nur „Fotos oder Videos“ angegeben. Die zufällige Geräte-Kennung für die Anfragen-Grenze bewerten (vermutlich
   nicht „gesammelt“, weil nicht gespeichert, aber mit Begründung festhalten).
10. **Store-Texte (optional)**: Die App kann jetzt auch lb. Für en-US/en-GB wäre „weight“ statt „kg“ treffender. Die Texte
    stimmen mit dem Generator `store/pruefen.py` überein, alle Grenzen eingehalten. Änderungen nur über das Skript.
11. **Kern-Aufgabe (nicht in diesem Zweig)**: Bezahlseite, Zustimmung und Einstellungen gibt es nur auf Deutsch und
    Englisch. Entweder der Kern bekommt FR/ES/IT/PT/NL/PL, oder der Start bleibt auf DE/EN-Storefronts (Entscheidung b).
12. **Lücken gegenüber dem Leitbild (Nr. 27)** benennen oder bewusst „später“ eintragen: RPE je Satz (optional bei Hevy),
    Pausen-Uhr auf dem Sperrbildschirm, Körpermaße außer Gewicht.

### (b) Braucht den Inhaber (Niels)

1. **Datenschutzseite**: Vor- und Nachname, Anschrift und E-Mail eintragen (`docs/haltungscheck/privacy.html`, gelber
   Platzhalter unter „Verantwortlich“).
2. **Hilfeseite**: Support-E-Mail eintragen (`docs/haltungscheck/support.html`, zweimal: deutsch und englisch).
3. **Name „Setfolio“**: Markenprüfung (DPMA, EUIPO, USPTO), ob der Name im App Store frei ist, Domain. Bisher gibt es nur
   eine Websuche ohne Treffer (`UEBERGABE.md` Stand 15.12. 00:15).
4. **Preis bestätigen**: 2,99 €/Monat und 21,99 €/Jahr mit 7 Tagen gratis sind eine Annahme vom 14.12. nach der
   10-%-Regel (`APP.md:20`, `:77`).
5. **App Store Connect**: App-Eintrag (Bundle `com.nielspiter.haltungscheck`), Name und Untertitel aus `store/*.md`, beide
   Abos in einer Gruppe mit Preisen und Probezeit, Kategorie Gesundheit & Fitness, Datenschutz-Etikett (siehe a9),
   Datenschutz-URL und Support-URL, Altersfreigabe (die App fragt „ab 16“; in App Store Connect passend wählen), Angaben
   als Händler nach EU-Recht (DSA), Prüfhinweise für Apple.
6. **Rechtsfrage**: Körperfotos gehen an einen KI-Dienst in den USA, dazu Hinweise zur Trainingstechnik. Das steht seit
   der Prüfung vom 30.11. offen.
7. **Modellwahl** mit Zahlen (Nr. 25, 36d; Handbuch Schritt 11), danach einmal Direktvergleich Nr. 24 mit dem
   Veröffentlichungs-Modell. Dazu das Ja zum bezahlten Freigabe-Lauf des Technik-Bausteins (Test-Strang, verdeckter
   Fotosatz, mindestens 4 × 20 Fotos).
8. **Vergleich mit Hevy** (Nr. 12) beauftragen oder einen „Marktversuch, Vorsprung ungeprüft“ beschließen und in
   `docs/PORTFOLIO.md` eintragen. Den Status der App dort festlegen (heute: Haltungscheck „ruht“, Trainings-Tagebuch
   „offen“). Dazu klären, ob die Reihenfolge nach Nr. 22 (Pilot zuerst) und der Einreich-Takt aus Handbuch Schritt 11 passen.
9. **Möglicher Ausweg**: Version 1.0 ohne KI-Foto-Check (nur Tagebuch und Video-Auswertung auf dem iPhone). Dann
   entfallen der Freigabetest des Bausteins, Zustimmung, Datenübertragung und Rechtsfrage für den Start. Das ist eine
   Entscheidung des Inhabers und bräuchte eine Code-Änderung.
10. **Trainerin oder Trainer** liest die Zielwinkel gegen (`APP.md` „Tabelle Zielwinkel“, Ablaufdatum 2027-05-31).
11. **Ja zum Einreichen**.

### (c) Braucht einen Test am echten iPhone (TestFlight-Fassung vom Lauf 49788868335)

1. Testkauf in der Sandbox: Probezeit, angezeigter Preis gleich Abbuchung, Datum der ersten Abbuchung, Abbrechen,
   Wiederherstellen, Kündigen über Ich → Einstellungen (A3, A4, A6).
2. Bezahlseite erscheint genau einmal nach dem ersten gespeicherten Training und nicht vorher, auch wenn man zuerst die
   Technik prüft (A1, V4).
3. Pausen-Uhr: läuft im Hintergrund richtig, Mitteilung mit Ton, Vibration am Ende, ±15 s, überspringen (P5, X3).
4. Laufendes Training: App ganz beenden, neu öffnen, alles noch da, Pausen-Uhr auch (P12).
5. Kamera, Selbstauslöser mit Ton, Video aufnehmen (Mikrofon-Frage), Video aus der Mediathek, Standbild an die KI.
   Zustimmung „Nicht jetzt“ sendet nichts (A17, A21).
6. Video-Auswertung mit echten Menschen (Erkennung, „nicht beurteilbar“, Wiederholungen zählen).
7. VoiceOver und größte Schrift bedienen, nicht nur ansehen (Nr. 10, A19); Dunkelmodus.
8. CSV teilen (Dateien-App, Mail), Sprache wechseln, kg/lb wechseln, „Alle Daten löschen“.
9. Update über eine bestehende Installation mit gefülltem Tagebuch, ohne Datenverlust (Nr. 9).
10. Kurze Durchsicht durch den Inhaber (etwa 20 Minuten, Handbuch Schritt 10).

## 6. In dieser Runde direkt geändert (nur Text, kein Swift, nicht committet)

| Datei | Änderung | Grund |
| --- | --- | --- |
| `docs/haltungscheck/support.html` | „Winkel wirken falsch?“: „Bei einem Foto von vorn schätzt die KI die Winkel nur“ → „zeigt die App keine Gradzahlen, nur Hinweise in Worten; von der KI kommen nie Gradzahlen“; „gemessen“ → „schätzt das iPhone … aus den erkannten Gelenkpunkten“ | Widersprach Sperrfehler (3), Nr. 38 und dem Ergebnis-Bildschirm (Foto `4-ergebnis`, Test `testCombineShowsOnlyMeasuredAnglesFromSide`) |
| `docs/haltungscheck/support.html` | „Ergebnisse ungenau? … Alle Werte sind Schätzungen“ → „Technik-Check ungenau? … Hinweise und Winkel des Technik-Checks sind Schätzungen“ | Eingetragene Trainingswerte sind keine Schätzungen |
| `docs/haltungscheck/support.html`, `privacy.html` | „Alle Daten löschen“ entfernt laut Seite auch „Einstellungen“ → genaue Liste (Trainings, Routinen, eigene Übungen, Körpergewicht, laufendes Training, Technik-Aufnahmen, Erinnerungen, Fragebogen-Antworten, Zustimmung; Sprache, Gewichts-Einheit und Standard-Pause bleiben) | Geprüft an `Sources/Views/ProfileScreen.swift:133–148` und `PhotoCore/Shell/CoreServices.swift:202–206` |
| `docs/haltungscheck/privacy.html` | „Übertragen wird nur ein Foto“ → „nur Fotos … (höchstens drei je Auswertung)“; Abschnitt „Fotos und KI-Auswertung“ und englische Fassung ebenso | Datenblatt `APP.md:56` und `Recipe.swift:85–89`: Hauptfoto plus bis zu zwei Zusatzfotos |
| `docs/haltungscheck/privacy.html` | Gerätekennung „nicht gespeichert“ → „nicht dauerhaft gespeichert“ | Die Anfragen-Grenze des Vermittlers (`proxy/src/index.ts:45`, `PER_DEVICE`) zählt kurz mit; „nie gespeichert“ ist nicht belegt |
| `docs/haltungscheck/privacy.html` | „Stand: 14. Dezember 2026“ → „16. Dezember 2026“ | Inhalt geändert |

Geprüft und **nicht** geändert: `store/*.md` (kein übrig gebliebenes „Satzbuch“; alle 8 Dateien stimmen Byte für Byte mit
dem Generator `store/pruefen.py` überein; Apples Zeichengrenzen eingehalten), Erwähnung „Setfolio hieß früher
‚Haltungscheck‘“ auf beiden Seiten (inhaltlich richtig, passt zur Adresse `…/haltungscheck/…`; ob sie bleiben soll,
entscheidet der Inhaber). In den App-Texten (`Resources/*.lproj`) kommt der alte Name „Satzbuch“ nicht mehr vor, nur
als interner Speicher-Schlüssel `satzbuch.*` (bewusst, `UEBERGABE.md` 15.12. 00:15).

## Namens-Vorprüfung „Setfolio“ (16.12.2026, Websuche, keine Rechtsprüfung)
- Kein Treffer für „Setfolio“ als App, Produkt oder Marke (Suchen „"Setfolio" app“, „"Setfolio" trademark OR workout OR fitness“).
- Nächste Treffer: **FITFOLIO** (US-Marke, Arbeitshefte zu Fitness/Ernährung, https://trademarks.justia.com/975/04/fitfolio-97504570.html) – anderes Wort, andere Ware;
  **Setio** (Trainings-Tagebuch im App Store, Sätze + Pausen-Uhr, https://apps.apple.com/app/setio/id6760195855) – ähnlicher Klang im selben Feld, Verwechslungsgefahr gering bis mittel.
- Offen vor dem Einreichen: EUIPO/DPMA-Suche (Klassen 9, 41, 42), App-Store-Namensreservierung in App Store Connect (Inhaber), Domain.
