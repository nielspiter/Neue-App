# Stufe 2: Funktions-Gleichstand (D194, Paket GP-0019)

- Datum: 6.12.2026 · Zugang 2 · nur Doku, kein Code geändert.
- Niels' Bedingung (6.12. 04:21 UTC): Stufe 2 hat mindestens die gleichen Funktionen wie die nahe Fassung (Stufe 1), das Aussehen ist besser, nie schlechter. Hier wird nur die erste Hälfte geprüft: **fehlt irgendeine Funktion?**
- Grundlage: `PRUEFLISTE.md` (P1 bis P17), `AUFGABEN.md` (D-Aufgaben der neuen Oberfläche, Abschnitt „Stufe 2“), `docs/stufe2-vorschlaege.md` (Nr. 1 bis 24), `docs/D155-stufe2-liste.md`, die Tests in `Tests/` und der Code unter `Sources/` (Stand Zweig `claude/project-thread-rszyxa`).
- Der Status stammt aus dem Quelltext, nicht aus einem Lauf. Ein Mac fehlt; Swift wird nur in der CI gebaut.

## Ergebnis in drei Sätzen

1. **Heute fehlt nichts.** Der Schalter `surfaceStage2` (`SurfaceStyle.current(defaults:)`, `Sources/Design/SurfaceStyle.swift:155`) tauscht nur Design-Werte aus. `SurfaceStyle.stage2` ist im Moment eine reine Kopie von `stage1` (`SurfaceStyle.swift:122-145`). Außer dem Test-Schalter und `SurfaceStyle` liest kein Code den Schalter (Suche nach `surfaceStage2`/`stage2` in `Sources/`: nur `SurfaceStyle.swift` und `Views/TestSurfaceSwitch.swift`). Es gibt also keine Funktion, die Stufe 2 ausblendet.
2. **Verloren gehen kann etwas erst durch die Pakete GP-0016 und GP-0020 bis GP-0026.** Sie ändern Werte, Wochenleiste, Serie, Foto-Ergebnis, Suche, Rückgängig, Eintragen-Blatt und Profil. Unten steht je Paket, welche Funktionen es berührt (Checkliste), und welche davon beim Umbau nicht verschwinden dürfen.
3. **Drei Stellen verlangen besondere Aufmerksamkeit** (siehe „Befunde“): der Tagesring in der Wochenleiste (GP-0020), die Serie (GP-0021, ist schon ab Werk aus) und die Beschriftung „Gespeichert“/„Eintragen“ in UI-Test und Hilfe (GP-0025).

## Wie die Tabelle zu lesen ist

- **Funktion**: was die nahe Fassung kann (Quelle: PRUEFLISTE Punkt, D-Aufgabe, Test).
- **Code (Stufe 1)**: wo es im Code liegt (Datei, wo bekannt mit Zeile).
- **Ändert oder verbirgt Stufe 2?**: aus dem Schalter im Code und den Stufe-2-Plänen (Vorschlag Nr., Paket). „Nein, nur Werte“ heißt: Stufe 2 ändert nur Farben, Radien, Formen, Abstände, Anordnung (`SurfaceStyle`).
- **Status**: `gleich` (Funktion und Verhalten wie Stufe 1), `geändert, Funktion bleibt` (Darstellung oder Ablauf ändern sich laut Plan, die Funktion bleibt), `FEHLT` (nichts davon, siehe Befunde).
- Spalte „Pakete“ verweist auf die Checkliste weiter unten.

## Tabelle

### A. Heute

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| A1 | Kalorien-Karte: große Zahl „kcal übrig“, gegessen, Ziel, Ring; nie negative „übrig“ (P2, P9; Tests `NewTodayTests`) | `Views/NewTodayView.swift`, `NewTodaySummary.swift` | Nein, nur Werte (Farben, Karte mit Rand statt Schatten). Nr. 23: gerundete Zahlenschrift | GP-0016, GP-0020 | gleich |
| A2 | Umschalter, ob die Zahl „übrig“ oder „gegessen“ zeigt (`ns.kcalShowsEaten`) | `NewSurface.swift` (`NewSurfacePrefs`), `NewTodayView.swift` | Nein | – | gleich |
| A3 | Drei Nährwert-Kacheln Eiweiß, Kohlenhydrate, Fett mit Farbpunkt, Name, „98 von 119 g“ und Vorlesetext (P1, D157; Test `testEveryStyleHasEachMacroExactlyOnce`) | `NewTodayView.swift:545-571` (`tile`), `SurfaceStyle.macroOrder` | Farben neu (Nr. 1). `tileArrangement` darf auf senkrecht stehen (Nr. 4, „später“); bei größter Schrift stehen die Kacheln schon jetzt untereinander (`NewTodayView.swift:545`), das muss bleiben | GP-0016 | gleich (Farben ab GP-0016 geändert, Funktion bleibt) |
| A4 | Bei Bedienungshilfen-Schrift: Kacheln untereinander, Wischkarten wachsen mit der Schrift (D113, D158) | `NewTodayView.swift:545`, `NewTodayPages.swift` | Nein | GP-0016, GP-0020 | gleich |
| A5 | Wochenleiste: sieben Tage, jeder mind. 44 pt, Vorlesetext je Tag, Tag antippen wechselt den Tag (D104, D143) | `NewTodayView.swift:292-340` (`weekStrip`, `weekDay`), `NewTodayWeek` | **Ja, GP-0020 (Nr. 7):** Montag zuerst, deutsche Kürzel, Punkt für Tage mit Einträgen statt Ring um den Tag | GP-0020 | geändert, Funktion bleibt (Prüfpunkt, siehe Befund 1) |
| A6 | Tagesring in der Wochenleiste: wie weit das Kalorienziel an diesem Tag erreicht ist, nur wo Zahlen gezeigt werden (D143 „Ring = Ziel erreicht, Punkt = Einträge“) | `NewTodayView.swift:322-330`, `NewTodayWeek.progress` | Vorschlag Nr. 7 nennt „Punkt statt Ring um den Tag“. Der Ring würde entfallen | GP-0020 | **Prüfpunkt** (FEHLT, wenn der Ring ersatzlos wegfällt; Befund 1) |
| A7 | Antippen der Kalorien-Karte öffnet die Tagesübersicht (Nährwerte, `NewDaySheet`), „Was die Farben bedeuten“ (`NewRingsExplainedView`) | `Views/NewDaySheet.swift`, `Views/NewRingsExplainedView.swift` | Nur Werte; Seite „Farben“ zieht die neuen Farben mit (Nr. 1) | GP-0016 | gleich |
| A8 | Wisch-Karten: Nährwerte, Ballaststoffe/Zucker/Salz, Wasser (P3, D22 bis D24) | `Views/NewTodayPages.swift` | Nein (Nr. 6 „Mehr Nährwerte aufklappen“ ist „später“, nicht geplant) | – | gleich |
| A9 | Wasser-Karte (+250/+500/+750 ml, Minus), im Schutz aus | `NewTodayPages.swift:77` (`waterPage`), `NewTodayView.swift:58` | Nein. Berührt von GP-0015 (Wasser nur mit „Wasser erfassen“, Mengen genau), unabhängig von Stufe 2 | GP-0015 | gleich |
| A10 | Liste „Heute eingetragen“ mit Uhrzeit, Name nach Tageszeit, Wischen: Merken, Löschen (D40, D58, P7) | `NewTodayView.swift` (Liste, `mealUndoRow` Zeile 222) | Nr. 8 (Gruppen nach Tageszeit) ist „später“. Sonst nur Werte | GP-0016, GP-0024, GP-0025 | gleich |
| A11 | Rückgängig nach Löschen von Mahlzeit und Training, 5 Sekunden (D108, D110) | `NewTodayView.swift:118, 222-258` | **Ja, GP-0024:** eine Leiste, 8 Sekunden, auch beim Ändern | GP-0024 | geändert, Funktion bleibt |
| A12 | Leerer Tag: Karte mit Satz, Symbol und Knopf „Erste Mahlzeit eintragen“ (D57, D83) | `NewTodayView.swift` | Nein, nur Werte | GP-0016 | gleich |
| A13 | Eintrag einer anderen Woche anwählen, Zeile „Eingetragen für …“ (D86) | `Views/DiaryView.swift` (`MealDetailView`) | Nein | – | gleich |
| A14 | Kein Phasen-Etikett, keine Zunehm-Texte bei Halten/Körperumbau (P2, P9, P16; Tests `NewSurfaceWordingTests`) | `NewSurfaceWording.swift` | Nein (Texte, nicht Aussehen) | GP-0025 (Wortwahl) | gleich |
| A15 | „ca.“ höchstens einmal je Bildschirm (P3) | `NewSurfaceWording.swift`, Tests `NewSurfaceWordingTests` | Nr. 9 fügt eine Spanne hinzu; Risiko „zweites ca.“ ist im Plan genannt (nur eine Zeile) | GP-0022 | gleich (Prüfpunkt, Befund 4) |

### B. Eintragen-Blatt (Mittelknopf) und Wege

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| B1 | Runder Foto-Knopf in der Mitte öffnet das Blatt „Eintragen“ (P5) | `RootView.swift:95` (`onScan`), `Views/NewEntrySheet.swift` | Nein | GP-0016 (Form) | gleich |
| B2 | Sechs Wege in fester Reihenfolge: Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht (Training, Gewicht je nach Schutz) | `NewEntryChoice.swift:6`, `NewEntrySheet.swift:26`; UI-Test erwartet sechs (`UITests/NewSurfaceTourUITests.swift`) | **Ja, GP-0025 (Nr. 11):** Wortwahl als Tätigkeit („Teller fotografieren“, „Packung scannen“ …), „Gespeichert“ wird „Gemerkt“. Nr. 11 nennt auch „zuletzt benutzter Weg oben“ (nur als Vorschlag; alternativ Markierung) | GP-0025 | geändert, Funktion bleibt (Prüfpunkt Befund 3) |
| B3 | „Gespeichert“ öffnet die Suche im Reiter „Gespeichert“, „Suchen“ im Reiter „Alle“ (D78) | `NewEntryChoice.swift:28`, `NewEntrySheet.swift:30-32` | Nur Beschriftung (GP-0025) | GP-0025 | geändert, Funktion bleibt |
| B4 | Kurzanleitung vor dem ersten Foto, 3 Seiten, „Verstanden“, danach nie wieder; „Hinweise wieder zeigen“ in der Hilfe (D54, D82; Test `testPhotoIntroOnce`) | `Views/NewPhotoIntroView.swift`, `NewSurface.swift` | Nein | GP-0016 | gleich |

### C. Foto-Weg und Ergebnis

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| C1 | Foto aufnehmen, KI-Auswertung über den Proxy, Entdecken-Moment (Kern `ScanFlowView`) | Kern, `Recipe.swift` | Nein (Kern und `Estimate.swift` bleiben unberührt) | – | gleich |
| C2 | Foto-Ergebnis: große Zahl, drei Nährwerte, Mengen-Knöpfe „Alles / Etwa die Hälfte / Menge ändern“, Regler, Bestandteile (D37, D69, D148) | `Views/MealResultView.swift` | Nur Werte (Knopf-Form, Rand statt Schatten). **GP-0022 (Nr. 9):** zusätzlich Spanne und „geschätzt aus deinem Foto“ | GP-0016, GP-0022 | gleich (GP-0022 ergänzt, nimmt nichts weg) |
| C3 | „Ins Tagebuch eintragen“, schwarzer/auch Tiefgrün Hauptknopf (D117) | `MealResultView.swift` (`surfacePrimaryButton`) | Hauptknopf Tiefgrün (Nr. 2) statt Schwarz | GP-0016 | geändert, Funktion bleibt |
| C4 | Mahlzeit-Detail: Kopf mit großer Zahl, Plakette „+38/−38“, Antippen der Zahl öffnet „Werte“, Lesezeichen (Merken), Rückgängig beim Löschen (D55, D56, D70, D123) | `Views/DiaryView.swift` (`MealDetailView`), `NewMealSummaryHeader.swift`; Tests `NewMealSummaryHeaderTests` | Nur Werte. Rückgängig und „Merken“-Wort durch GP-0024/GP-0025 berührt | GP-0016, GP-0024, GP-0025 | gleich |
| C5 | Schätzung wird mit Funkel-Zeichen als „geschätzt“ markiert (P3) | `NewTodayView.swift` (Liste) | Nr. 12 fügt Herkunfts-Etikett in der Suche hinzu | GP-0023 | gleich |
| C6 | Ehrliche Schätzung: Spanne, Korrekturregeln, kleine Portionen sicher (Tests `EstimateHonestyTests`, `SmallPortionSafeguardTests`) | `Estimate.swift` | Nein, ausdrücklich unberührt | GP-0022 (nur Anzeige) | gleich |

### D. Suche, Gespeichert, Strichcode

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| D1 | Suchen-Blatt: Suchfeld, vier Reiter Alle / Mahlzeiten / Lebensmittel / Gespeichert, bei Eingabe Treffer (P4, P6) | `Views/NewSearchSheet.swift:119` (Picker), `NewSearchLogic.swift`; Tests `NewSearchLogicTests`, `NewSurfaceLogicTests` | Nur Werte. Beschriftung „Gespeichert“ wird „Gemerkt“ (GP-0025). Treffer-Etikett neu (GP-0023) | GP-0016, GP-0023, GP-0025 | geändert, Funktion bleibt |
| D2 | Grundlebensmittel zuerst, deutsche Reihenfolge, keine englischen Treffer, „nichts gefunden“ (P4; Tests `GermanFoodSearchTests`, `GrundlebensmittelTests`, `SearchCheckSetTests`) | `BasicFoods`, `Grundlebensmittel.swift`, `GermanFoodSearch.swift` | Nein. GP-0023 fügt nur ein Etikett hinzu | GP-0023 | gleich |
| D3 | Ernährungsform (vegetarisch/vegan) ordnet Treffer, nur Reihenfolge (D45, D46) | `NewSearchLogic.swift`, `FoodDatabase.swift` | Nein | – | gleich |
| D4 | „Gespeichert“ mit Lesezeichen, Entfernen mit „Rückgängig“ (D39, D62, D79) | `NewSearchSheet.swift:213, 282, 323-345` | GP-0024 (8 s), GP-0025 (Wort) | GP-0024, GP-0025 | geändert, Funktion bleibt |
| D5 | „Zuletzt“ mit Tag bei älteren Einträgen (D87) | `NewSearchLogic.swift:100` | Nein | – | gleich |
| D6 | „Mahlzeit erstellen“ (Gericht aus Zutaten) und „Lebensmittel anlegen“; leerer Treffer bietet „Eigenes Lebensmittel anlegen“ (P7, D106) | `NewSearchSheet.swift:136, 245, 266`; `Views/OwnDishViews.swift:27`, `OwnFoodViews.swift` | Nein | GP-0016 | gleich |
| D7 | Eigene Lebensmittel und Gerichte verwalten, Suchfeld ab 10 Einträgen, Löschen mit Rückgängig (D109, D112) | `Views/OwnFoodsScreen.swift` | GP-0024 (Rückgängig) | GP-0024 | gleich |
| D8 | Mengen-/Portionsblatt: Schnellwahl ½/1/1½/2 (44 pt), Gramm daneben, großer Kopf mit Plakette, Ballaststoffe/Zucker/Salz (D53, D75, D100, D145, D146) | `Views/FoodLookupSection.swift`, `P1AmountTools.swift`, `OwnFoodViews.swift` | Nur Werte | GP-0016 | gleich |
| D9 | Strichcode-Ablauf: Kamera, Ergebnis-Karte, Menge g/Portion, Mahlzeit, „Eintragen“; unbekannter Code: Etikett lesen oder von Hand; ohne Netz Hinweis (P10, P11; Tests `NewBarcodeTests`) | `Views/NewBarcodeFlowView.swift`, `NewBarcodeLogic.swift` | Nur Werte (Nr. 14 „je 100 g“ ist „später“) | GP-0016 | gleich |
| D10 | Einmalige Strichcode-Einweisung „Alles klar“ (D64) | `NewBarcodeFlowView.swift`, `NewSurfacePrefs.barcodeIntroKey` | Nein | – | gleich |
| D11 | Open-Food-Facts-Treffer nach Ernährungsform ordnen | `FoodDatabase.swift` | Nein | – | gleich |

### E. Training und Gewicht

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| E1 | Training-Blatt: Art, Dauer (+/−), kcal-Richtwert, Weg „kcal selbst eintragen“ (max. 1.500), Ziel bleibt (P11, D52, D74; `NewQuickSheetsLogic`, Tests `NewQuickSheetsTests`) | `Views/NewQuickSheets.swift:7` (`NewTrainingSheet`) | Nur Werte (Nr. 24 „später“) | GP-0016 | gleich |
| E2 | Bestätigung nach „Speichern“ mit Ring-Symbol und Wert (D74, D76) | `NewQuickSheets.swift` | Nein | – | gleich |
| E3 | Gewicht-Blatt, Gewichtsverlauf mit Wochentag und Veränderung, Löschen mit Rückgängig (D111, D88) | `NewQuickSheets.swift:191` (`NewWeightSheet`), `Views/WeightLogView.swift` | GP-0024 (Rückgängig 8 s) | GP-0024 | gleich |
| E4 | Im Schutzfall keine Gewichtszahl, kein Training (Schutz, P9; Tests `ProtectionGateTests`, `P9ProtectionTests`) | `ProtectionGate.swift`, `NewEntryChoice.visible` | Nein | – | gleich |

### F. Fortschritt

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| F1 | Gewichtskurve mit Zeitraum 1 M / 3 M / 6 M / Alles, Ziel und „noch X“, Zielmonat (P13, D101, D103; `NewProgressTests`) | `Views/NewProgressView.swift`, `NewProgressSummary.swift` | Nur Werte (Nr. 18 „später“) | GP-0016 | gleich |
| F2 | Gewichtsveränderungen 3/7/14/30/90 Tage/gesamt (D50) | `NewProgressView.swift` | Nein | – | gleich |
| F3 | Wochen-Kalorien als Balken gegen Tagesziel, Umschalter Diese/Letzte/Vor 2/Vor 3 Wochen, Vorlesetext je Balken (D63, D105) | `NewProgressView.swift`, `NewProgressSummary.swift` | Nur Werte | GP-0016 | gleich |
| F4 | Karte „Änderungen im Energieverbrauch“ 3 bis 90 Tage, nicht im Schutzfall (D68) | `NewProgressView.swift`; Test `testEnergyChanges` | Nein | – | gleich |
| F5 | Zeile „Nächstes Wiegen in N Tagen“ (D51) | `NewProgressView.swift`; Test `testDaysUntilWeighDay` | Nein | – | gleich |
| F6 | Wochen-Vorschlag des lernenden Verbrauchs (`WeeklyCheckCard`), nur wenn heute einer fällig ist (P13) | `NewProgressView.swift` | Nein | – | gleich |
| F7 | **Serie** (Tage in Folge): Code und Test da, aber ab Werk aus (`NewProgressSummary.showsStreaks = false`, „Serien offen“, nie im Schutzfall) | `NewProgressView.swift:65, 448` (`streakCard`), Tests `testStreakCountsDaysInARow`, `testStreakHiddenInProtection` | **GP-0021 (Nr. 17):** „Tage mit Einträgen: 5 von 7“ statt Serie, kein Kauf. Die Serie ist heute schon nicht sichtbar, es geht also keine sichtbare Funktion verloren | GP-0021 | geändert, Funktion bleibt (Befund 2) |
| F8 | Leere Zustände als Karte mit Symbol und Satz (D84) | `NewProgressView.swift` | Nein | – | gleich |

### G. Profil und Einstellungen

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| G1 | Profil: zehn Zeilen in Reihenfolge Angaben, Ziele, Erinnerungen, Apple Health, Einstellungen, Abo, Daten, Hilfe, Rechtliches, Alles löschen; im Schutzfall steht Hilfe oben (P13, D116; Tests `NewProfileTests`: `testRowOrder`, `testProtectionPutsHelpFirst`) | `Views/NewProfileView.swift:100` (`NewProfileRows.order`) | **GP-0026 (Nr. 21):** Gruppen Ich / Ziele / Daten / Hilfe, einheitliche Symbolfamilie. Alle zehn Zeilen müssen bleiben, `testRowOrder` zieht mit | GP-0026 | geändert, Funktion bleibt |
| G2 | Meine Angaben: Geschlecht, Geburtsjahr ab 18, Größe, Name, Ernährungsform; „Fragen neu beantworten“ mit Rückfrage; Neurechnung des Plans (D44; Tests `PersonalDataUpdateTests`) | `Views/NewPersonalDataView.swift`, `PersonalDataUpdate.swift` | Nur Werte | GP-0026 | gleich |
| G3 | Meine Ziele: Ziel und Tempo, Tagesziele nur Kalorien/Eiweiß/Kohlenhydrate/Fett, Nährstoffliste eine Seite tiefer, „Werte jetzt anpassen“ (P15, D42; `NutritionGoalEditTests`) | `Views/NewNutritionGoalsSection.swift`, `NutritionGoalEdit.swift` | Nur Werte; Grau wird dunkler (Kontrast-Grau, GP-0016) | GP-0016 | gleich |
| G4 | Erinnerungen mit Vorschau-Karte und „Nächste Erinnerung“ (D48, D89, D96, D97) | `Views/ReminderPreviewCard.swift`, `ReminderTimes.swift` | Nur Werte | GP-0016 | gleich |
| G5 | Apple Health: Anleitung bei abgelehntem Zugriff (D65), Schritte nur über Health (P11) | `Views/HealthViews.swift`, `HealthSync.swift` | Nein | – | gleich |
| G6 | Einstellungen: Einheiten (kg/lb, Vorschau), Widgets, Heute-Layout, Zeile „Sprache“ (D43, D85, D90 bis D94; `Units`-Tests) | `Units.swift`, `Views/TodayCustomizeSheet.swift` | Nein | – | gleich |
| G7 | Abo-Zeile und Bezahlseite (Kern, `PaywallView`) | `NewProfileView.swift:291`, `PremiumViews.swift` | Nein. Bezahlseite und Kern bleiben bis 12.12. unberührt (Nr. 22 ausgeschlossen) | – | gleich |
| G8 | Export und Sicherung (Datei, Wiederherstellen), „Alles löschen“ inkl. Merker der neuen Oberfläche (D66; Tests `BackupTests`, `NewSurfaceTests.testPrefsKeysListed`) | `Backup.swift`, `Export.swift`, `Views/BackupViews.swift` | Nur Werte. Nr. 20 fügt eine Datenkarte hinzu (keine Funktion entfällt) | GP-0026 | gleich |
| G9 | Hilfe-Zentrum: Themen-Knöpfe, Artikel für die neue Oberfläche, Karte „So hängt GainPlate zusammen“, „Hinweise wieder zeigen“ (D61, D80, D142 bis D144, D160 bis D180; Tests `HelpMapNewSurfaceTests`, `HelpTopicsTests`) | `Views/HelpCenterView.swift`, `HelpCenter.swift`, `HelpArticlesP8.swift` | Texte werden von GP-0024 (D142 „Rückgängig“) und GP-0025 („Merken“) angepasst | GP-0024, GP-0025 | geändert, Funktion bleibt |
| G10 | Version und Bau-Nummer klein unten (D99) | `NewProfileView.swift` | Nein | – | gleich |
| G11 | Test-Schalter „Eigenes Aussehen (Test)“ und „Neue Oberfläche (Test)“ nur in TestFlight | `Views/TestSurfaceSwitch.swift` | Ist der Schalter selbst | – | gleich |

### H. Fragebogen, Plan, Schutz

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| H1 | Fragebogen: eine Frage je Seite, Ziele Aufbauen/Halten/Körperumbau, „Was möchtest du erreichen?“, Ernährungsform (P6, P17, D41; Tests `NewQuestionnaireTests`) | `NewQuestionnaire.swift`, Kern `OnboardingFlow` | Nur Werte (Kern bleibt) | – | gleich |
| H2 | Plan nach dem Fragebogen mit Prozent-Fortschritt, „Werte jetzt anpassen“, Quelle je Ziel (D42, D60, D71) | `Views/PlanRevealView.swift` | Nur Werte (Nr. 15 „später“) | GP-0016 | gleich |
| H3 | Schutz: Alterssperre, Essstörungs-Hilfe, wenige Zahlen, Hinweis; Abnehmen/Definieren bleiben aus (`LoseRules.released = false`) | `Protection.swift`, `ProtectionGate.swift`, `P9Protection.swift` | Nein | – | gleich |
| H4 | Mahlzeit-Buchung: `Booking.commit`, Schutz vor Doppelbuchung, Sicherung fertiger Foto-Auswertungen 7 Tage lokal (Tests `BookingContractTests`, `PendingStoreTests`) | `Booking.swift`, `BookingGuard.swift`, `PendingStore.swift` | Nein | – | gleich |
| H5 | Nutzerdaten nur lokal, Foto geht nur zur Auswertung an den Proxy (Regel) | `Backup.swift`, Datenblatt | Nein. GP-0026 muss den ehrlichen Satz dazu schreiben | GP-0026 | gleich |

### I. Querschnitt (gilt für alle Bildschirme)

| Nr | Funktion | Code (Stufe 1) | Ändert oder verbirgt Stufe 2? | Pakete | Status |
|---|---|---|---|---|---|
| I1 | Dunkles Design (heute reines Schwarz/Weiß-Paar) | `SurfaceStyle.stage1` Werte `dark:` | Anthrazit statt Schwarz (Nr. 2) | GP-0016 | geändert, Funktion bleibt |
| I2 | Lesbarer Kontrast Nebentext (mind. 4,5:1), Test `SurfaceContrastTests` | `SurfaceStyle.secondaryText`, `secondaryTextOnTint` | Dunkleres Grau in `stage2` (D155 Nr. 2); Test muss auch für `stage2` bestehen | GP-0016 | geändert, Funktion bleibt |
| I3 | Tipp-Flächen mind. 44 pt, Vorlesetexte (D104, D145, D146, D157) | New*-Ansichten | Knopfhöhe 52 statt 56 (Nr. 3) bleibt über 44 pt | GP-0016 | gleich (Prüfpunkt Befund 5) |
| I4 | Deutsch und Englisch für alle Texte (`scripts/check_strings.py`) | `Localizable.strings` | GP-0023, 0024, 0025, 0026 bringen neue Texte, je DE+EN | GP-0023 bis GP-0026 | gleich |
| I5 | Schalter `surfaceStage2` ab Werk aus, Startargument `-surfaceStage2 YES`; Stufe 1 bleibt als Fassung 3 erhalten (D190; Test `testStage2SwitchSelectsStyle`) | `SurfaceStyle.swift:149-157`, `FASSUNGEN.md` | Ist der Schalter selbst | alle | gleich |

## Befunde (was beim Umbau nicht verloren gehen darf)

Keine Funktion fehlt heute. Diese fünf Stellen sind die einzigen, an denen ein Paket etwas wegnehmen könnte:

1. **Tagesring der Wochenleiste (A6, GP-0020).** Vorschlag Nr. 7 ersetzt den Ring um den Tag durch einen Punkt für Tage mit Einträgen. Der Ring zeigt in Stufe 1 zusätzlich, wie weit das Kalorienziel an dem Tag erreicht ist (`NewTodayView.swift:322-330`, `NewTodayWeek.progress`; Hilfe-Artikel D143). Vorgabe an GP-0020: Der Punkt kommt zusätzlich oder der Zielstand bleibt auf andere Weise sichtbar (z. B. Ring nur dünn, Punkt darunter). Fällt der Zielstand ersatzlos weg, ist das ein **FEHLT** und gehört vor dem Zusammenführen geklärt (Entscheidung Niels). Der Hilfe-Artikel D143 „Ring = Ziel erreicht, Punkt = Einträge“ muss zum Stand passen.
2. **Serie (F7, GP-0021).** Die Serie ist in Stufe 1 schon aus („Serien offen“, `showsStreaks = false`), also keine sichtbare Funktion, die verloren ginge. „Tage mit Einträgen“ ersetzt sie nur bei Stufe 2. Der Code `streakCard` und die Tests `testStreak…` müssen für Stufe 1 bleiben (nichts löschen). Im Schutzfall bleibt auch „Tage mit Einträgen“ aus (derselbe Grund wie bei der Serie, `NewProgressSummary.swift:57-58`).
3. **Beschriftungen „Gespeichert“ und Wege-Namen (B2, B3, D1, D4, GP-0025).** UI-Test (`UITests/NewSurfaceTourUITests.swift`), Hilfe-Texte (`HelpMapNewSurfaceTests`, `HelpTopicsTests`, D144 Suchwörter „Lesezeichen“, D176 Themen-Knöpfe) und `NewSurfaceWordingTests` lesen Beschriftungen. Wenn GP-0025 „Gespeichert“ in „Gemerkt“ ändert, müssen diese Tests und Suchwörter mitziehen, und es müssen weiter genau sechs Wege (je nach Schutz weniger) im Blatt stehen. Die Reihenfolge „zuletzt benutzter Weg oben“ (Nr. 11) ist riskant für D115 (feste Reihenfolge Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht); empfohlen ist nur die Markierung „zuletzt“.
4. **„ca.“ höchstens einmal (A15, GP-0022).** Die Spanne im Foto-Ergebnis darf kein zweites „ca.“ bringen (Tests `NewSurfaceWordingTests`). Die Zahl bleibt eine Schätzung mit dem Funkel-Zeichen.
5. **Tippflächen und größte Schrift (I3, GP-0016, GP-0020).** Bei Wechsel der Knopfhöhe (56 auf 52) und bei gerundeter Schrift (Nr. 23) müssen 44 pt, Vorlesetexte und die Anordnung bei Bedienungshilfen-Größen (Kacheln untereinander, Wochenleiste `dynamicTypeSize(...xxxLarge)`) erhalten bleiben.

Kein Befund, aber vermerkt: Stufe 1 behält in `SurfaceStyle.stage1` alle Werte; jede Änderung gehört nur nach `stage2`. Wo ein Paket eine Funktion nur „hinter `surfaceStage2`“ ändert, sieht Stufe 1 weiter das Bisherige.

## Checkliste je Paket (zum späteren Abhaken)

Jedes Paket berührt die genannten Funktionen (Nummern aus der Tabelle oben). Beim Prüfen: Funktion in Stufe 2 noch da, Stufe-1-Verhalten unverändert (Schalter aus), Tests der Funktion grün.

- [ ] **GP-0016 (D191 Werte in `stage2`):** A1, A3, A4, A7, A10, A12, B1, B4, C2, C3, C4, D1, D6, D8, D9, E1, F1, F3, G3, G4, H2, I1, I2, I3. Nur `SurfaceStyle.stage2`: Farben Nr. 1, Papier und Tiefgrün Nr. 2, Anthrazit, Formen Nr. 3, Kontrast-Grau. Prüfen: `SurfaceContrastTests` auch für `stage2`; Radien und Höhen lassen 44 pt zu; Anordnung bei größter Schrift bleibt.
- [ ] **GP-0017 (D192 Vorher-Nachher-Bilder):** keine Funktion, nur Beleg. Bildpaare je Hauptbildschirm zeigen, dass alle Funktionen aus A bis G sichtbar sind (Heute, Eintragen-Blatt, Foto-Ergebnis, Suche, Strichcode, Fortschritt, Profil).
- [ ] **GP-0018 (D193 Urteil):** keine Funktion. Das Urteil „besser/gleich/schlechter“ sollte zusätzlich vermerken, wenn eine Funktion im Bild fehlt (Bezug auf diese Liste).
- [ ] **GP-0020 (D195 Wochenleiste, Zahlenschrift):** A1, A4, A5, A6 (Befund 1), I3. Wochenbeginn Montag, deutsche Kürzel (`NewTodayWeek.days`), Punkt für Tage mit Einträgen; Tagesring/Zielstand erhalten; Vorlesetext je Tag (D104), 44 pt; Hilfe-Artikel D143 anpassen.
- [ ] **GP-0021 (D196 Tage mit Einträgen statt Serie):** F7 (Befund 2), Hilfe-Text zur Serie. `streakCard`-Code und Serien-Tests bleiben für Stufe 1; Schutzfall ohne die Anzeige; kein Bezahl-Bezug.
- [ ] **GP-0022 (D197 Spanne und Herkunft im Foto-Ergebnis):** C2, C5, C6, A15 (Befund 4). Nur Anzeige, `Estimate.swift` nicht anfassen; ein „ca.“ je Bildschirm; Mengen-Knöpfe, Regler, Bestandteile unverändert.
- [ ] **GP-0023 (D198 Herkunfts-Etikett je Suchtreffer):** C5, D1, D2, D4, I4. Treffer, Grundlebensmittel-Reihenfolge, „nichts gefunden“ und „Eigenes Lebensmittel anlegen“ (D106) bleiben; Etikett nur Zusatz; Texte DE+EN.
- [ ] **GP-0024 (D199 Rückgängig-Leiste 8 s):** A10, A11, C4, D4, D7, E3, G9. Löschen von Mahlzeit, Training, Wiegung, Merk-Eintrag, eigenem Lebensmittel und Gericht muss überall weiter rückgängig gehen (D108, D110 bis D112, D79); neu dazu: Ändern. Zeile `mealUndoRow` und Hilfe-Artikel D142 („5 Sekunden“) anpassen; VoiceOver-Ansage; Kamera-Knopf und Blätter nicht verdecken.
- [ ] **GP-0025 (D200 Wortwahl, „Merken/Gemerkt“):** A14, B2, B3, C4, D1, D4, G9, I4 (Befund 3). Sechs Wege bleiben in fester Reihenfolge; UI-Test, `HelpMapNewSurfaceTests`, Hilfe-Suchwörter (D144, D176) und `NewSurfaceWordingTests` mitziehen; `check_strings.py` grün.
- [ ] **GP-0026 (D201 Profil in Gruppen, Datenkarte):** G1, G2, G8, G9, H5. Alle zehn Zeilen aus `NewProfileRows.order` bleiben, im Schutzfall Hilfe oben (D116), `testRowOrder`, `testEveryDestinationMapsToAnExistingRoute`, `testDestinationIDsAreUnique` mitziehen; Satz der Datenkarte: Fotos gehen zur Auswertung, Einträge bleiben auf dem iPhone.
- [ ] **GP-0015 (Wasser-Karte, nicht Stufe 2):** A9. Unabhängig vom Schalter `surfaceStage2`; hier nur zur Abgrenzung genannt.
- [ ] **D202 (Stufe 2 ab Werk an, Zugang 1):** erst wenn D193 keinen Bildschirm „schlechter“ meldet und diese Liste ohne offenes **FEHLT** ist. Vor D202 diese Tabelle noch einmal mit dem Stand der Pakete abgleichen.

## Später geplant (Vorschläge ohne Paket, nach D193)

Nr. 4, 5, 6, 8, 10, 14, 15, 16, 18, 19, 24 stehen unter „Später“ (AUFGABEN.md, Stufe 2). Berühren sie später die Wisch-Karten (A8), die Liste „Heute eingetragen“ (A10), Foto-Mengen (C2, D8), Tagesübersicht (A7) oder Training (E1), gilt dieselbe Regel: Funktion bleibt, Stufe 1 bleibt unverändert. Nr. 5 (Teller statt Ring) und Nr. 6 (aufklappbare Nährwerte) würden Funktionen A1 und A8 umbauen und brauchen dann eine eigene Prüfung gegen diese Liste.

## Nicht geprüft

- Kein Lauf auf dem iPhone und keine CI-Ausführung der Tests mit `-surfaceStage2 YES`: Der Gleichstand ist am Quelltext belegt. Ein UI-Rundgang mit eingeschaltetem Stufe-2-Schalter (UITests-Ziel fehlt noch in `project.yml`, siehe `docs/D150-ui-rundgang.md`) wäre der beste Beleg.
- Kern (`Packages/PhotoCore`: Kamera-Ablauf, Bezahlseite) wurde nicht neu gelesen; er ist vom Schalter nicht betroffen.
