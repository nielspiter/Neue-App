# Stufe 2: Funktions-Gleichstand (D194; nachgezogen mit DA-0030 auf alle Stufe-2-Pakete GP-0020 bis GP-0050)

- Stand: 6.12.2026 · Zugang 2 · nur Doku, kein Code geändert. Grundlage ist der Zweig `claude/project-thread-rszyxa` bei `5a8fde0c`; alle `Datei:Zeile` sind dort nachgesehen.
- Niels' Bedingung (6.12. 04:21 UTC): Stufe 2 hat mindestens die gleichen Funktionen wie die nahe Fassung (Stufe 1), das Aussehen ist besser, nie schlechter. Geprüft wird die erste Hälfte: **fehlt irgendeine Funktion?**
- Der Status stammt aus dem Quelltext, nicht aus einem Lauf. Ein Mac fehlt; Swift wird nur in der CI gebaut. Test-Zahlen stehen in den Paketdateien (`koordination/aufgaben/fertig/`).
- **Welche Pakete beschrieben sind (übernommen in rszyxa):** GP-0020 bis GP-0026, GP-0030 bis GP-0042 (ohne GP-0043), GP-0044, GP-0046, GP-0047, GP-0048, GP-0050 und DA-0025, DA-0028. Frühere Pakete GP-0016 (Werte in `stage2`) und GP-0019 (diese Liste) gelten als Grundlage.
- **Nicht beschrieben, weil nicht übernommen:** GP-0043 (zweites Blindurteil, D214, offen), GP-0045 (Mengen-Blatt, **PR offen**, #120), GP-0049 (Weitere Nährwerte als Ringe, **PR offen**, #119), GP-0051 (Teller statt Ring, **PR offen**, #123), GP-0052 (Abgleich neu zählen, offen). Ebenfalls PR offen, ohne Funktion: DA-0026, DA-0027, DA-0031 und DA-Z2-0009 (Suche versteht ae/oe/ue/ss und Mehrzahl, #130).

## Ergebnis in vier Sätzen

1. **Keine Stufe-1-Funktion ist in Stufe 2 verschwunden.** Alle Zeilen A bis I unten stehen auf `gleich` oder `geändert, Funktion bleibt`; ein Tagesring der Wochenleiste (früher Prüfpunkt) bleibt erhalten (`Views/NewTodayView.swift:292-300`).
2. **Stufe 2 ist nicht mehr nur eine Kopie von Stufe 1.** `SurfaceStyle.stage2` hat eigene Werte (`Design/SurfaceStyle.swift:148`, Stufe 1 bei `:120`) und in der TestFlight-Fassung gilt Stufe 2 ab Werk (`SurfaceStyle.swift:183` `stage2Default` = `NewSurface.testDefault`, `NewSurface.swift:16`); App Store, Tests und Bilder bleiben aus.
3. **Ein echter Befund (Abschnitt „Befunde“, Nr. 1):** Sechs Stufe-2-Zusätze lesen den Schalter roh (`bool(forKey:)`) statt über `SurfaceStyle.current(defaults:)`. Solange in der TestFlight-Fassung nie jemand den Schalter „Eigenes Aussehen (Test)“ berührt hat (dann ist kein Wert gespeichert), sind diese sechs Zusätze ab Werk **aus**, obwohl das Aussehen schon Stufe 2 ist.
4. **Neu seit der ersten Fassung dieser Liste** stehen im Abschnitt J die Funktionen, die es nur in Stufe 2 gibt (Wochenrückblick, Tage mit Einträgen, Tagesübersicht mit Haken, Eintrag-Detail mit Rückgängig, Eigene Mahlzeit und Eigenes Lebensmittel als Formulare, Häufige Fragen, Plan-Satz usw.).

**Zählung der 91 Zeilen (A1 bis J20):** 49 `gleich`, 19 `geändert, Funktion bleibt`, 22 `neu` (davon 1 mit Adresse leer, Befund 2), 1 Prüfhilfe (J20), **0 `FEHLT` bei Stufe-1-Funktionen**. Von den 91 Zeilen hängen 14 an den sechs rohen Schalter-Abfragen aus Befund 1 (A12, B2, C3, D1, D4, F7, G1, J1, J2, J3, J12, J13, J17, J18; Vermerk „ab Werk aus“); J10 ist bewusst aus.

## Wie die Tabelle zu lesen ist

- **Funktion**: was die nahe Fassung kann (Quelle: PRUEFLISTE-Punkt, D-Aufgabe, Test).
- **Code-Stelle**: Datei und Zeile in rszyxa `5a8fde0c`, relativ zu `Apps/GainPlate/Sources/`.
- **Stufe 2**: was Stufe 2 daran tut (Paket in der Spalte „Pakete“). „Nein, nur Werte“ heißt: nur Farben, Radien, Formen, Abstände (`SurfaceStyle`).
- **Status**: `gleich` (Funktion und Verhalten wie Stufe 1), `geändert, Funktion bleibt` (Darstellung oder Ablauf ändern sich, die Funktion bleibt), `neu` (gibt es nur in Stufe 2), `FEHLT` (nur mit Beleg, siehe Befunde). Zusatz „(ab Werk aus)“ heißt: laut Quelltext sichtbar erst, wenn der Schalter einmal gesetzt wurde (Befund 1).

## Tabelle

### A. Heute

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| A1 | Kalorien-Karte: große Zahl „kcal übrig“, gegessen, Ziel, Ring; nie negative „übrig“ (P2, P9) | `Views/NewTodayView.swift:434` (Ring), `:494` (`ring(progress:)`), `NewTodaySummary.swift:6` (`NewTodaySummary`), `:51` (`kcalProgress`) | Nur Werte; Zahlen in gerundeter Schrift (`SurfaceStyle.numberDesign`, `SurfaceStyle.swift:85`, Stufe 2 `.rounded` bei `:172`) | GP-0016, GP-0020 | gleich |
| A2 | Umschalter „übrig“ oder „gegessen“ (`ns.kcalShowsEaten`) | `NewSurface.swift:49`, `Views/NewTodayView.swift:24` | Nein | – | gleich |
| A3 | Drei Nährwert-Kacheln mit Farbpunkt, Name, „98 von 119 g“, Vorlesetext (P1, D157) | `Views/NewTodayView.swift:521-531`, `:544` (`tile`), `Design/SurfaceStyle.swift:82` (`macroOrder`) | Farben neu (Stufe 2: Fett Oliv `SurfaceStyle.swift:163`) | GP-0016, GP-0032 | gleich (Farben geändert) |
| A4 | Fett-Ring und Restspur gut erkennbar (D204) | `Design/SurfaceStyle.swift:89-91` (`fatRingTrackOpacity`, `ringTrackOpacity(for:)`), `Views/NewTodayView.swift:557` (Spur) | **Neu:** Spur für Fett 0,35 statt 0,2, Fett-Farbe dunkler/heller (`SurfaceStyle.swift:163`); Test `SurfaceContrastTests` | GP-0032 | neu |
| A5 | Bedienungshilfen-Schrift: Kacheln untereinander, Wischkarten wachsen mit (D113, D158) | `Views/NewTodayView.swift:521-531`, `:271` (`dynamicTypeSize(...xxxLarge)` an der Wochenleiste) | Nein | GP-0016, GP-0020 | gleich |
| A6 | Wochenleiste: sieben Tage, je mind. 44 pt, Vorlesetext je Tag, Antippen wechselt den Tag (D104, D143) | `Views/NewTodayView.swift:263` (`weekStrip`), `:276-310` (`weekDay`), `NewTodaySummary.swift:56` (`NewTodayWeek`) | Montag zuerst, Kürzel Mo–So / Mon–Sun, Punkt für Tage mit Einträgen, gerundete Tageszahlen (`NewTodayWeek.stripDays` `:75`, `weekdayLabel` `:80`, `entryDots` `:88`); Test `Z2WeekStripTests`, `Z2RandfallWeekStripTests` | GP-0020 | geändert, Funktion bleibt |
| A7 | Tagesring der Wochenleiste: wie weit das Kalorienziel an dem Tag erreicht ist (D143) | `Views/NewTodayView.swift:292-300`, `NewTodaySummary.swift:99` (`NewTodayWeek.progress`) | **Bleibt** zusätzlich zum Punkt (früherer Befund 1 ist erledigt) | GP-0020 | gleich |
| A8 | Antippen der Kalorien-Karte: Tagesübersicht (`NewDaySheet`), „Was die Farben bedeuten“ | `Views/NewTodayView.swift:172` (Sheet), `Views/NewDaySheet.swift:6`, `Views/NewRingsExplainedView.swift:5` | Siehe J5 (Haken); Farbenseite zieht die Stufe-2-Farben mit | GP-0016, GP-0050 | gleich |
| A9 | Wisch-Karten: Nährwerte, Ballaststoffe/Zucker/Salz, Wasser (P3, D22 bis D24) | `Views/NewTodayPages.swift:30` (Wisch-Seiten), `:82` (`waterPage`), `:135` (`NewWaterAmounts`), `:144` (`showsCard`) | Wahlweise eine Karte „Mehr Nährwerte“, siehe J10 (nur mit Startargument) | GP-0039 | gleich |
| A10 | Wasser-Karte (+250/+500/+750 ml, Minus), nur mit „Wasser erfassen“, im Schutz aus | `Views/NewTodayPages.swift:82`, `:144`; `Views/NewTodayView.swift:30-31`, `:61` | Nein | GP-0015 (nicht Stufe 2) | gleich |
| A11 | Liste „Heute eingetragen“ mit Uhrzeit, Name nach Tageszeit, Wischen: Merken, Löschen (D40, D58, P7) | `Views/NewTodayView.swift:73` (Titel), `:592` (`mealEntry`) | Gruppen nach Tageszeit, siehe J4; sonst nur Werte | GP-0016, GP-0034 | geändert, Funktion bleibt |
| A12 | Rückgängig nach Löschen von Mahlzeit und Training (D108, D110) | `Views/NewTodayView.swift:181` (`mealUndoRow`), `:200-201`, `:220-221` | Eine Leiste, 8 Sekunden (`UndoBar.swift:17`, `:55` `isActive`), siehe J1 | GP-0024 | geändert, Funktion bleibt (ab Werk aus, Befund 1) |
| A13 | Leerer Tag: Karte mit Satz, Symbol und Knopf „Erste Mahlzeit eintragen“ (D57, D83) | `Views/NewTodayView.swift:135` (`nt3.empty`) | Nein, nur Werte | GP-0016 | gleich |
| A14 | Eintrag einer anderen Woche anwählen, Zeile „Eingetragen für …“ (D86) | `Views/DiaryView.swift:940` (`MealDetailView`) | Nein | – | gleich |
| A15 | Kein Phasen-Etikett, keine Zunehm-Texte bei Halten/Körperumbau (P2, P9, P16) | `NewSurfaceWording.swift:21` (`showsFillUpIdeas`), `:40` (`showsBuildPhaseLabel`) | Nein | – | gleich |
| A16 | „ca.“ höchstens einmal je Bildschirm (P3) | `NewSurfaceWording.swift`; Tests `NewSurfaceWordingTests`, `Z2Da0028ApproxRuleTests` | DA-0028 prüft das je Bildschirm-Zustand in Stufe 2 (Spanne und Etikett bringen kein zweites „ca.“) | DA-0028, GP-0022 | gleich |

### B. Eintragen-Blatt (Mittelknopf) und Wege

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| B1 | Runder Foto-Knopf in der Mitte öffnet das Blatt „Eintragen“ (P5) | `Views/RootView.swift:95` (`onScan`), `Views/NewEntrySheet.swift:5` | Nein (Form nur Werte) | GP-0016 | gleich |
| B2 | Sechs Wege in fester Reihenfolge: Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht (je nach Schutz weniger) | `NewEntryChoice.swift:6`, `:56` (`visible`), `Views/NewEntrySheet.swift:26`; UI-Test `UITests/NewSurfaceTourUITests.swift:18` und `:20` | Tätigkeitswörter „Foto machen, Strichcode scannen, Suchen, Gemerkte wählen, Training eintragen, Gewicht eintragen“ (`Design/Stage2Wording.swift:7`, Schlüssel `s2.np45.choice.*`); Reihenfolge fest (D115), kein „zuletzt benutzt“ | GP-0025 | geändert, Funktion bleibt (ab Werk aus, Befund 1) |
| B3 | „Gespeichert“ öffnet die Suche im Reiter „Gespeichert“, „Suchen“ im Reiter „Alle“ (D78) | `NewEntryChoice.swift:28`, `Views/NewEntrySheet.swift:30-32` | Nur Beschriftung („Gemerkte wählen“) | GP-0025 | geändert, Funktion bleibt |
| B4 | Kurzanleitung vor dem ersten Foto, 3 Seiten, nie wieder; „Hinweise wieder zeigen“ in der Hilfe (D54, D82) | `Views/NewPhotoIntroView.swift:5`, `NewSurface.swift:56` (`resetIntros`), `Views/HelpCenterView.swift:106` | Nein | – | gleich |

### C. Foto-Weg und Ergebnis

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| C1 | Foto aufnehmen, KI-Auswertung über den Proxy, Entdecken-Moment | Kern (`ScanFlowView`), `Recipe.swift` | Nein (Kern und `Estimate.swift` unberührt) | – | gleich |
| C2 | Foto-Ergebnis: große Zahl, drei Nährwerte, Mengen-Knöpfe, Regler, Bestandteile (D37, D69, D148) | `Views/MealResultView.swift:8` | Werte; Kontrast Kopfzeile/Zahl/Erklärtext, Karte „War Öl, Butter …“ nicht verdeckt, Knopf-Abstand (`Z2PhotoContrast.swift:6`, `MealResultView.swift:204`, `:226`, `:565-575`, `:994`, `:1046`) | GP-0016, GP-0031 | gleich (ergänzt, nimmt nichts weg) |
| C3 | Spanne und Herkunft unter der großen Zahl („Meist zwischen 520 und 640 kcal · geschätzt aus deinem Foto“) | `Z2PhotoRange.swift:6`, `:21` (`line`), `Views/MealResultView.swift:582-583` | **Neu**, nur Stufe 2, aus vorhandener Spanne, `Estimate.swift` unberührt | GP-0022 | neu (ab Werk aus, Befund 1) |
| C4 | „Ins Tagebuch eintragen“ als Hauptknopf (D117) | `Views/MealResultView.swift` (`surfacePrimaryButton`) | Hauptknopf Tiefgrün statt Schwarz | GP-0016 | geändert, Funktion bleibt |
| C5 | Mahlzeit-Detail: Kopf mit großer Zahl, Plakette „+38/−38“, „Werte“, Lesezeichen (D55, D56, D70, D123) | `Views/DiaryView.swift:940`, `Views/NewMealSummaryHeader.swift:7` | Löschen und Ändern mit der einen Rückgängig-Leiste, siehe J2 | GP-0016, GP-0024, GP-0046 | geändert, Funktion bleibt |
| C6 | Ehrliche Schätzung: Spanne, Korrekturregeln, kleine Portionen sicher | `Estimate.swift` | Nein, ausdrücklich unberührt | – | gleich |

### D. Suche, Gespeichert, Strichcode

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| D1 | Suchen-Blatt mit Suchfeld und vier Reitern Alle / Mahlzeiten / Lebensmittel / Gespeichert (P4, P6) | `Views/NewSearchSheet.swift:9`, `:119-122` (Picker), `:705` (`NewSearchTab`); `NewSearchLogic.swift:39` (`isTyping`) | Reiter-Wort „Gemerkt“ (`NewSearchSheet.swift:120` über `Stage2Wording.key`) | GP-0016, GP-0025 | geändert, Funktion bleibt (ab Werk aus, Befund 1) |
| D2 | Inhalte der Reiter: „Alle“ (Gespeichert, Zuletzt), „Mahlzeiten“, „Lebensmittel“, „Gespeichert“, beim Tippen Treffer | `Views/NewSearchSheet.swift:210` (`idleContent`), `:246`, `:267`, `:284`, `:414` (`typingContent`); `NewSearchLogic.swift:109` (`idleSections`) | Nur Werte | GP-0016 | gleich |
| D3 | Grundlebensmittel zuerst, deutsche Reihenfolge, keine englischen Treffer, „nichts gefunden“ (P4) | `NewSearchLogic.swift:82` (`basicSearch`), `Views/NewSearchSheet.swift:73`, `P2BasicFoods.swift:75`, `GermanFoodSearch.swift`, `Grundlebensmittel.swift` | Einbindung nachgeholt: zehn Alltagsbegriffe finden das Grundlebensmittel auf Platz 1 (Stufe 1 und 2 gleich); Tests `Z2SucheGrundlebensmittelTests`, `Z2SucheAlltagsbegriffeTests` | GP-0044 | gleich |
| D4 | Herkunfts-Etikett je Treffer: Grundlebensmittel, Packung, eigene Werte, geschätzt | `Z2SearchOrigin.swift:5`, `:37` (`isShown`), `Views/NewSearchSheet.swift:532` | **Neu**, nur in der Trefferliste (nicht auf „Gespeichert“/„Zuletzt“) | GP-0023 | neu (ab Werk aus, Befund 1) |
| D5 | Ernährungsform ordnet Treffer, nur Reihenfolge (D45, D46) | `NewSearchLogic.swift`, `FoodDatabase.swift` | Nein | – | gleich |
| D6 | „Gespeichert“ mit Lesezeichen, Entfernen mit „Rückgängig“ (D39, D62, D79) | `Views/NewSearchSheet.swift:325` (`undoRow`), `:342-343`, `:178-179` (`undoBarInSheet`) | Eine Leiste mit 8 s, Wort „Gemerkt“ | GP-0024, GP-0025 | geändert, Funktion bleibt |
| D7 | „Zuletzt“ mit Tag bei älteren Einträgen (D87) | `NewSearchLogic.swift:109` | Nein | – | gleich |
| D8 | „Mahlzeit erstellen“, „Lebensmittel anlegen“, „Eigenes Lebensmittel anlegen“ bei leerem Treffer (P7, D106) | `Views/NewSearchSheet.swift:136`, `:247`, `:268`, `:430`; `Views/OwnDishViews.swift:27` (`OwnDishEditor`) | Formulare neu, siehe J7 | GP-0047 | geändert, Funktion bleibt |
| D9 | Eigene Lebensmittel und Gerichte verwalten, Suchfeld ab 10 Einträgen, Löschen mit Rückgängig (D109, D112) | `Views/OwnFoodsScreen.swift:10`, `:124`, `:159`, `:313` | Rückgängig-Leiste 8 s | GP-0024 | geändert, Funktion bleibt |
| D10 | Mengen-/Portionsblatt: Schnellwahl ½/1/1½/2, Gramm, großer Kopf, Ballaststoffe/Zucker/Salz (D53, D75, D100, D145, D146) | `Views/FoodLookupSection.swift`, `Views/P1AmountTools.swift`, `Views/OwnFoodViews.swift` | Nur Werte (Mengen-Blatt im Foto-Ergebnis: GP-0045, PR offen) | GP-0016 | gleich |
| D11 | Strichcode-Ablauf: Kamera, Ergebnis-Karte, Menge g/Portion, Mahlzeit, „Eintragen“; unbekannter Code: Etikett oder von Hand; ohne Netz Hinweis (P10, P11) | `Views/NewBarcodeFlowView.swift:9`, `NewBarcodeLogic.swift:5` | Siehe J8 (je 100 g, „Wie letztes Mal“) | GP-0016, GP-0036 | gleich |
| D12 | Einmalige Strichcode-Einweisung (D64) | `Views/NewBarcodeFlowView.swift:48` (`introSeen`) | Nein | – | gleich |

### E. Training und Gewicht

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| E1 | Training-Blatt: Art, Dauer (+/−), kcal-Richtwert, „kcal selbst eintragen“ (max. 1.500), Ziel bleibt (P11, D52, D74) | `Views/NewQuickSheets.swift:7` (`NewTrainingSheet`), `NewQuickSheetsLogic.swift` | Siehe J9 (Ergebniszeile, große Knöpfe, Dauer-Schnellwahl) | GP-0035 | geändert, Funktion bleibt |
| E2 | Bestätigung nach „Speichern“ mit Ring-Symbol und Wert (D74, D76) | `Views/NewQuickSheets.swift` | Nein | – | gleich |
| E3 | Gewicht-Blatt, Gewichtsverlauf mit Wochentag und Veränderung, Löschen mit Rückgängig (D111, D88) | `Views/NewQuickSheets.swift:270` (`NewWeightSheet`), `Views/WeightLogView.swift:7`, `:113-114` | Rückgängig-Leiste 8 s | GP-0024 | geändert, Funktion bleibt |
| E4 | Im Schutzfall keine Gewichtszahl, kein Training (P9) | `ProtectionGate.swift:118`, `NewEntryChoice.swift:56` | Nein | – | gleich |

### F. Fortschritt

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| F1 | Gewichtskurve mit Zeitraum 1 M / 3 M / 6 M / Alles, Ziel, „noch X“, Zielmonat (P13, D101, D103) | `Views/NewProgressView.swift:11`, `:167-176`, `NewProgressSummary.swift` | Wochenwert, Band und Richtungssatz, siehe J11 | GP-0016, GP-0037 | geändert, Funktion bleibt |
| F2 | Gewichtsveränderungen 3/7/14/30/90 Tage/gesamt (D50) | `Views/NewProgressView.swift` | Nein | – | gleich |
| F3 | Wochen-Kalorien als Balken, Umschalter Wochen, Vorlesetext je Balken (D63, D105) | `Views/NewProgressView.swift:371` (`weekCard`) | Nur Werte | GP-0016 | gleich |
| F4 | Karte „Änderungen im Energieverbrauch“ 3 bis 90 Tage, nicht im Schutzfall (D68) | `Views/NewProgressView.swift:306` (`energyCard`) | Nein | – | gleich |
| F5 | „Nächstes Wiegen in N Tagen“ (D51) | `Views/NewProgressView.swift:251-253` | Nein | – | gleich |
| F6 | Wochen-Vorschlag des lernenden Verbrauchs (`WeeklyCheckCard`), nur wenn heute einer fällig ist; Vorschlag nur mit Premium (GP-0029) | `Views/NewProgressView.swift:77`, `Views/ProgressAreas.swift:527`, `:713` | Nein | GP-0029 (Texte) | gleich |
| F7 | **Serie** (Tage in Folge): Code und Test da, ab Werk aus (`showsStreaks = false`), nie im Schutzfall | `NewProgressSummary.swift:65`, `Views/NewProgressView.swift:68-69`, `:529` (`streakCard`) | Ersetzt durch „Tage mit Einträgen: 5 von 7“ (J12); Serie bleibt für Stufe 1 | GP-0021 | geändert, Funktion bleibt (ab Werk aus, Befund 1) |
| F8 | Leere Zustände als Karte mit Symbol und Satz (D84) | `Views/NewProgressView.swift` | Nein | – | gleich |

### G. Profil und Einstellungen

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| G1 | Profil: zehn Zeilen (Angaben, Ziele, Erinnerungen, Apple Health, Einstellungen, Abo, Daten, Hilfe, Rechtliches, Alles löschen); im Schutzfall Hilfe oben (P13, D116) | `Views/NewProfileView.swift:12` (`NewProfileRows`), `:151` (`order`) | In Gruppen Ich / Ziele / Daten / Hilfe mit einheitlichen Linien-Symbolen (`:116-138`, `:90` `stage2Symbol`, `:256` `stage2Content`); alle zehn Zeilen bleiben | GP-0026 | geändert, Funktion bleibt (ab Werk aus, Befund 1) |
| G2 | Meine Angaben: Geschlecht, Geburtsjahr ab 18, Größe, Name, Ernährungsform; „Fragen neu beantworten“; Neurechnung (D44) | `Views/NewPersonalDataView.swift:8`, `PersonalDataUpdate.swift:9` | Nur Werte | – | gleich |
| G3 | Meine Ziele: Ziel und Tempo, Tagesziele nur Kalorien/Eiweiß/KH/Fett, Nährstoffliste eine Seite tiefer (P15, D42) | `Views/NewNutritionGoalsSection.swift:6`, `NutritionGoalEdit.swift:31` | Nur Werte (Kontrast-Grau) | GP-0016 | gleich |
| G4 | Erinnerungen mit Vorschau-Karte und „Nächste Erinnerung“ (D48, D89, D96, D97) | `Views/ReminderPreviewCard.swift:5`, `ReminderTimes.swift` | Nur Werte | GP-0016 | gleich |
| G5 | Apple Health: Anleitung bei abgelehntem Zugriff (D65), Schritte nur über Health (P11) | `Views/HealthViews.swift`, `HealthSync.swift` | Nein | – | gleich |
| G6 | Einstellungen: Einheiten (kg/lb), Widgets, Heute-Layout, Sprache (D43, D85, D90 bis D94) | `Units.swift:10`, `Views/TodayCustomizeSheet.swift` | Nein | – | gleich; Stufe 2: Seite Widgets mit Vorschau und „Wie hinzufügen?“ (GP-0154, `Z2WidgetsPage.swift`, Test `Z2Gp0154WidgetsPageTests`) |
| G7 | Abo-Zeile und Bezahlseite (Kern, `PaywallView`) | `Views/NewProfileView.swift` (Zeile `.subscription`), `Views/PremiumViews.swift` | Nein; Bezahlseite und Kern unberührt | – | gleich |
| G8 | Export und Sicherung, „Alles löschen“ inkl. Merker der neuen Oberfläche (D66) | `Backup.swift`, `Export.swift`, `Views/BackupViews.swift`; `NewSurface.swift:52` (`allKeys`) | Datenkarte mit ehrlichem Satz, siehe J13 | GP-0026, GP-0028 | gleich |
| G9 | Hilfe-Zentrum: Themen-Knöpfe, Artikel, „So hängt GainPlate zusammen“, „Hinweise wieder zeigen“ (D61, D80, D142 bis D144, D160 bis D180) | `Views/HelpCenterView.swift:6`, `:22`, `:106`; `HelpCenter.swift`, `HelpArticlesP8.swift`, `Views/HelpCenterView.swift:277` (`HelpTopics`) | Texte zu Rückgängig (8 s) und Merken/Gemerkt angepasst; zusätzlich Häufige Fragen (J14) | GP-0024, GP-0025, GP-0048 | geändert, Funktion bleibt |
| G10 | Version und Bau-Nummer klein unten (D99) | `Views/NewProfileView.swift:215-216` | Nein | – | gleich |
| G11 | Test-Schalter „Neue Oberfläche (Test)“ und „Eigenes Aussehen (Test)“, nur in TestFlight | `Views/TestSurfaceSwitch.swift:6`, `:12`, `:19` | Schalter selbst; Ab-Werk-Wert `SurfaceStyle.stage2Default` | – | gleich |

### H. Fragebogen, Plan, Schutz

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| H1 | Fragebogen: eine Frage je Seite, Ziele Aufbauen/Halten/Körperumbau, Ernährungsform (P6, P17, D41) | `NewQuestionnaire.swift`, Kern `OnboardingFlow` | Nur Werte (Kern bleibt) | – | gleich |
| H2 | Plan nach dem Fragebogen: Prozent-Fortschritt, „Werte jetzt anpassen“, Quelle je Ziel (D42, D60, D71) | `Views/PlanRevealView.swift:6` | Plan-Satz oben, siehe J6 | GP-0016, GP-0038 | gleich (ergänzt) |
| H3 | Schutz: Alterssperre, Essstörungs-Hilfe, wenige Zahlen, Hinweis; Abnehmen/Definieren bleiben aus | `ProtectionGate.swift:118`, `Protection.swift`, `P9Protection.swift`, `GoalModes.swift:98` und `:111` (`LoseRules.released = false`) | Nein; jede Stufe-2-Neuerung mit Zahlen hat Schutz-Zweig (siehe J) | – | gleich |
| H4 | Mahlzeit-Buchung, Schutz vor Doppelbuchung, Sicherung fertiger Auswertungen 7 Tage lokal | `Booking.swift:775`, `:786` (`commit`), `BookingGuard.swift`, `PendingStore.swift:7` | Nein | – | gleich |
| H5 | Nutzerdaten nur lokal, Foto nur zur Auswertung an den Proxy | `Backup.swift`, `DataStatements.swift` | Datenkarte nennt alle Datenflüsse (J13) | GP-0026, GP-0028 | gleich |

### I. Querschnitt

| Nr | Funktion | Code-Stelle | Stufe 2 | Pakete | Status |
|---|---|---|---|---|---|
| I1 | Dunkles Design | `Design/SurfaceStyle.swift:120` (Stufe 1), `:148` (Stufe 2) | Anthrazit statt Schwarz | GP-0016 | geändert, Funktion bleibt |
| I2 | Lesbarer Kontrast Nebentext (mind. 4,5:1), Test `SurfaceContrastTests` | `Design/SurfaceStyle.swift` (`secondaryText`), `Tests/SurfaceContrastTests.swift` | Dunkleres Grau in `stage2`; Test deckt auch Fett-Ring (GP-0032) und Foto-Ergebnis (`Tests/Z2PhotoContrastTests.swift`, GP-0031) | GP-0016, GP-0031, GP-0032 | geändert, Funktion bleibt |
| I3 | Tipp-Flächen mind. 44 pt, Vorlesetexte (D104, D145, D146, D157) | New*-Ansichten; `Tests/Z2CoverageButtonHeightTests.swift` | Knopfhöhe 52 statt 56, weiter über 44 pt; neue Knöpfe in J mind. 44 pt (`Stage2Training.swift:17`, `NewBarcodeFlowView.swift:495`) | GP-0016 | gleich |
| I4 | Deutsch und Englisch für alle Texte (`scripts/check_strings.py`) | `Resources/*.lproj/Localizable.strings` | Alle Stufe-2-Pakete bringen DE+EN (`z2.*`, `s2.*`, `gp26.*`, `gp41.*`, `gp48.*`); DA-0025 prüfte die EN-Texte | GP-0023 bis GP-0050, DA-0025 | gleich |
| I5 | Schalter `surfaceStage2`: Startargument `-surfaceStage2 YES`, in TestFlight ab Werk an, sonst aus; Stufe 1 bleibt Fassung 3 (D190, D202) | `Design/SurfaceStyle.swift:179-190`, `NewSurface.swift:16`, `FASSUNGEN.md` | Ist der Schalter selbst | alle | gleich |

### J. Funktionen, die es nur in Stufe 2 gibt (neu seit GP-0020)

Alle hängen an Stufe 2. „Schutz“ nennt, was im Schutzfall (Alter, Essstörungs-Hilfe, „wenige Zahlen“) wegfällt. „Schalter-Abfrage“ zeigt, ob der Ab-Werk-Wert gilt (`SurfaceStyle.current(defaults:)`) oder der rohe Schlüssel (Befund 1).

| Nr | Funktion | Code-Stelle | Schutz | Schalter-Abfrage | Pakete | Status |
|---|---|---|---|---|---|---|
| J1 | **Eine Rückgängig-Leiste** für Löschen, Eintragen, „Entfällt“ und Mengenänderung, 8 Sekunden, VoiceOver-Ansage, ohne Zeitbalken bei „Bewegung reduzieren“, über Blättern sichtbar | `UndoBar.swift:17`, `:21` (`seconds = 8`), `:55-56`, `:69` (`show`); `Views/UndoBarView.swift`; Tests `Z2UndoBarTests`, `Z2RandfallUndoBarTests` | – | roh (`UndoBar.swift:56`) | GP-0024 | neu (ab Werk aus) |
| J2 | **Eintrag-Detail** (Antippen auf Heute): Kopf mit kcal und Makros, Bestandteile, Ändern von kcal, Eiweiß, KH, Fett, Menge und Löschen laufen über die eine Leiste („Werte geändert · Rückgängig“, mehrere Änderungen in 8 s zusammengefasst) | `Z2EntryDetail.swift:11`, `:18` (`valuesChanged`), `Views/DiaryView.swift:940`, `:1034`, `:1183-1228`; Test `Z2EntryDetailTests` | – | Ab-Werk-Wert (`Z2EntryDetail.swift:13-14`), die Leiste selbst aber roh (J1) | GP-0046 | neu (Leiste ab Werk aus). Namensfeld ohne Rückgängig |
| J3 | **Herkunfts-Etikett** je Suchtreffer | siehe D4 | – | roh | GP-0023 | neu (ab Werk aus) |
| J4 | **„Heute eingetragen“ nach Tageszeit** (Frühstück 5–11, Mittag 11–15, Abend 17–22 usw., mit Summe je Gruppe) | `TodayTimeGroups.swift:5`, `:48` (`groups`), `Views/NewTodayView.swift:151-154`, `:648` (`groupHeader`); Test `TodayTimeGroupsTests` (6) | – | Ab-Werk-Wert (`NewTodayView.swift:260`) | GP-0034 | neu |
| J5 | **Tagesübersicht mit Haken**: je Nährwert „erreicht“ oder „noch offen“ mit Haken bzw. leerem Kreis, ohne Punktzahl, Schwelle 95 % | `NewDayStatus.swift:6`, `:11`, `:16`, `:25`; `Views/NewDaySheet.swift:59`, `:78`; Test `Z2DayStatusTests` | Übersicht im Schutzfall und bei „wenige Zahlen“ nicht erreichbar (`NewDayStatus.swift:22`) | Ab-Werk-Wert (`:25-26`) | GP-0050 | neu |
| J6 | **Plan-Satz** oben auf „Dein Plan ist fertig“ (Ziel-kcal, Eiweiß, Richtung; ohne Versprechen), Zahlen darunter | `Z2PlanSentence.swift:6`, `:47`, `Views/PlanRevealView.swift:108`; Test `Z2PlanSentenceTests` (12) | Schutzfall: nur Tagesziel (`Z2PlanSentence.swift:21`) | Ab-Werk-Wert (`:15-16`) | GP-0038 | neu |
| J7 | **Eigene Mahlzeit** und **Eigenes Lebensmittel** als Formulare mit Karten, Zahlenfeldern mit Einheit und Hauptknopf „Speichern“ unten; Knopf aus, bis alles da ist; altes Formular bleibt für Stufe 1 | `OwnFormRules.swift:6`, `:8`, `:25`, `:47`; `Views/OwnDishViews.swift:27`, `:271` (`newForm`/`legacyForm`), `:311`; `Views/OwnFoodViews.swift:305` (`legacyForm`), `:394-398`; `Views/NewOwnFormParts.swift`; Test `OwnFormRulesTests` (9) | – | Ab-Werk-Wert (`OwnFormRules.swift:8-9`) | GP-0047 | neu (Optik nicht gesehen) |
| J8 | **Strichcode-Ergebnis**: „Je 100 g“ neben „Deine Menge“, bei großer Schrift untereinander; „Wie letztes Mal: N g“ als erster Knopf bei bekanntem Produkt (nicht vorausgewählt) | `Views/NewBarcodeFlowView.swift:340`, `:388` (`compareColumns`), `:423`, `:432`, `:510`; `NewBarcodeLogic.swift:53`, `:84` (`lastAmount`) | – | Ab-Werk-Wert (`:385`) | GP-0036 | neu. Umbenanntes Produkt: kein Knopf |
| J9 | **Training-Blatt**: Ergebniszeile „Etwa N kcal, dein Tagesziel bleibt gleich“, drei häufigste Arten als große Knöpfe, übrige unter „Weitere“, Dauer-Schnellwahl 15/30/45/60/90 | `Stage2Training.swift:9`, `:11`, `:21`, `:43`, `:67`; `Views/NewQuickSheets.swift:29`, `:87`, `:133`, `:145`, `:187`, `:236`; Test `Z2Gp0035TrainingTests` (10) | – | Ab-Werk-Wert (`Stage2Training.swift:21`) | GP-0035 | neu |
| J10 | **Heute als eine Karte** mit „Mehr Nährwerte“ / „Weniger zeigen“, nur mit Startargument `-todayOneCard YES`, ab Werk aus | `Z2TodayOneCard.swift:7`, `:13-15`, `:27`; `Views/NewTodayPages.swift:23-25`; `NewSurface.swift:52` (Merker `ns.todayMoreOpen`) | Wasser nur wenn erlaubt | Ab-Werk-Wert plus Startargument | GP-0039 | neu (bewusst aus) |
| J11 | **Gewichtskurve**: geglätteter Wochenwert, helles Band für die Tagesschwankung, Satz zur Richtung ohne Versprechen | `WeightWeekCurve.swift:20`, `:130` (`weekCurve`); `Views/NewProgressView.swift:176`, `:207-210` (`weekCurveChart`); Test `Z2WeightWeekCurveTests` (15) | Im Schutzfall und zahlenarm leer | über `style` (Ab-Werk-Wert) | GP-0037 | neu |
| J12 | **„Tage mit Einträgen: 5 von 7“** statt Serie, ohne Kauf, ohne Zurücksetzen | `DaysWithEntries.swift:21`, `NewProgressSummary.swift:69` (`recentEntryDays`), `Views/NewProgressView.swift:65-67`, `:505`; Tests `Z2CoverageDaysWithEntriesTests` | Nie im Schutzfall und nie in der Pause (`DaysWithEntries.swift:23`) | roh (`NewProgressView.swift:65`) | GP-0021 | neu (ab Werk aus) |
| J13 | **Profil in Gruppen** mit Symbolfamilie und **Datenkarte** mit allen Datenflüssen (Auswertung, gerundete Tageswerte, Open Food Facts; Einträge bleiben auf dem iPhone) | `Views/NewProfileView.swift:116-138`, `:186`, `:203-204`, `:256`, `:267`, `:276` (`dataCard`); Text `gp26.dataCard.body`; Tests `Z2CoverageProfileRowsTests`, `NewProfileTests` | Im Schutzfall Gruppe Hilfe mit Zeile Hilfe zuerst | roh (`NewProfileView.swift:186`, ab Werk `false`) | GP-0026, GP-0028 | neu (ab Werk aus) |
| J14 | **Häufige Fragen** (Antworten) unter den Themen-Knöpfen der Hilfe: vier Fragen, Antwort = wortgleich der vorhandene Artikel, „Zum Artikel“; nur ohne Suchtext | `HelpFAQ.swift:6`, `:29-30`, `:34`; `Views/HelpCenterView.swift:38-49`; Test `HelpFAQTests` (4) | Artikel, die der Schutz ausblendet, bleiben weg | Ab-Werk-Wert (`HelpFAQ.swift:30`) | GP-0048 | neu |
| J15 | **Wochenrückblick** auf Fortschritt: Ø kcal, Tage mit Einträgen, Gewichtsänderung, ein Satz; nur Sonntag/Montag über die letzte Woche; keine Mitteilung | `WeekReview.swift:8`, `:20` (`shows`), `:39` (`content`), `:54` (`isAvailable`), `:59` (`WeekReviewCard`); `Views/NewProgressView.swift:72-76`; Test `Z2WeekReviewTests` (5) | `numberFree`: nur der Satz, keine Zahlen (`WeekReview.swift:41`) | Ab-Werk-Wert (`:54-55`) | GP-0040 | neu |
| J16 | **„Funktion vorschlagen“** in der Hilfe: öffnet die Mail-App nur mit Betreff (App-Name, Version), keine Daten | `FeatureSuggestion.swift:5`, `:8` (`address = ""`), `:12`, `:28`; `Views/HelpCenterView.swift:161-167`; Test `Z2Gp0041FeatureSuggestionTests` | – | Ab-Werk-Wert (`FeatureSuggestion.swift:13`) | GP-0041 | neu, **ausgeblendet, solange `address` leer ist** (Befund 2) |
| J17 | **Wortwahl** der Stufe 2: Tätigkeitswörter im Eintragen-Blatt, „Merken/Gemerkt“ überall (Suche, Detail, Hilfe) | `Design/Stage2Wording.swift:7`, `:20`, `:23`; Test `Z2Gp0025WordingTests`, `Z2RandfallWordingTests` | – | roh (`Stage2Wording.swift:20`) | GP-0025 | neu (ab Werk aus) |
| J18 | **Spanne und Herkunft** im Foto-Ergebnis | siehe C3 | – | roh (`Z2PhotoRange.swift:9`) | GP-0022 | neu (ab Werk aus) |
| J19 | **Foto-Ergebnis lesbar** (Kontrast, Karte nicht verdeckt) und **Fett-Ring** deutlicher | siehe C2 und A4 | – | über `SurfaceStyle.current` | GP-0031, GP-0032 | neu |
| J20 | **Hilfe-Suche „Foto“** als privater Fotolauf-Fall (nur Prüfhilfe, keine App-Funktion) | `Apps/GainPlate/screenshots.txt` (Block `privat-hilfe-foto-s2-*`) | – | – | GP-0033 | Prüfhilfe, Bild noch nicht aufgenommen |

## Befunde (echte Lücken, mit Beleg)

1. **Sechs Stufe-2-Zusätze lesen den Schalter roh und kennen den Ab-Werk-Wert nicht (FEHLT ab Werk).** Alle anderen Stufe-2-Zusätze fragen `SurfaceStyle.current(defaults:)`, das bei fehlendem gespeichertem Wert auf `stage2Default` zurückfällt (`Design/SurfaceStyle.swift:188-189`). Diese sechs fragen `bool(forKey: "surfaceStage2")`, das ohne gespeicherten Wert `false` liefert:
   - Rückgängig-Leiste 8 s (J1): `UndoBar.swift:56`
   - Spanne und Herkunft im Foto-Ergebnis (J18): `Z2PhotoRange.swift:9`
   - Wortwahl, „Merken/Gemerkt“, Reiter-Wort in der Suche (J17, B2, D1): `Design/Stage2Wording.swift:20`
   - Herkunfts-Etikett in der Suche (J3, D4): `Z2SearchOrigin.swift:37-38`
   - „Tage mit Einträgen“ statt Serie (J12, F7): `Views/NewProgressView.swift:65`
   - Profil in Gruppen mit Datenkarte (J13, G1): `Views/NewProfileView.swift:186` (`@AppStorage(...) = false`)
   Wirkung (aus dem Quelltext, nicht aus einem Lauf): In der TestFlight-Fassung gilt Stufe 2 ab Werk (`SurfaceStyle.swift:183`), aber ohne einmal gesetzten Schalter („Eigenes Aussehen (Test)“, `TestSurfaceSwitch.swift:19`; dessen `@AppStorage` schreibt den Ab-Werk-Wert erst beim Umschalten) zeigen diese sechs Zusätze das Stufe-1-Verhalten (Serie statt Tage, 5-Sekunden-Rückgängig, „Gespeichert“, altes Profil, kein Etikett, keine Spanne). Die Stufe-1-Funktionen bleiben also alle da; es fehlen ab Werk nur die sechs Zusätze. Bildpaare und Blindurteil (D193) liefen mit `-surfaceStage2 YES`, dort wirken sie. Stufe-2-Tests setzen den Schlüssel selbst (z. B. `Tests/Z2SearchOriginTests.swift:35`), sehen den Fehler darum nicht. Das Paket GP-0030 hatte dieses Muster schon vermerkt („fünf Stufe-2-Funktionen lesen den Schalter ohne Ab-Werk-Wert“). **Vorschlag, nicht Teil dieses Pakets:** alle sechs auf `SurfaceStyle.current(defaults:)` umstellen, je mit einem Test „ohne gespeicherten Wert gilt der Ab-Werk-Wert“ (Muster `Tests/Z2WeekReviewTests.swift:68-71`).
2. **„Funktion vorschlagen“ ist nicht sichtbar:** `FeatureSuggestion.address` ist leer (`FeatureSuggestion.swift:8`), also bleibt die Zeile überall ausgeblendet (`:12-13`), bis Niels eine Adresse nennt (Paket GP-0041). Das ist beabsichtigt, aber für Niels offen.
3. **Kleine Einschränkungen ohne eigene Zeile FEHLT:** Herkunfts-Etikett nur in der Trefferliste, nicht auf „Gespeichert“/„Zuletzt“ (GP-0023); „Namensfeld“ im Eintrag-Detail ohne Rückgängig (GP-0046); „Wie letztes Mal“ fehlt bei umbenanntem Produkt (GP-0036); Optik von Eigener Mahlzeit/Eigenem Lebensmittel nicht gesehen (GP-0047).
4. **Ohne Beleg im Bild:** Es gibt noch kein Vorher-Nachher-Bild für GP-0035 bis GP-0037 und GP-0047 (kein Mac; D192 ist offen, `AUFGABEN.md:284`); ein zweites Blindurteil (D214, GP-0043) ist nicht gelaufen.

Der frühere Prüfpunkt „Tagesring in der Wochenleiste“ ist erledigt (A7). Die früheren Hinweise zu den Beschriftungen und „ca.“ sind mit den Tests `Z2Gp0025WordingTests` und `Z2Da0028ApproxRuleTests` belegt.

## Checkliste je Paket (übernommen)

Beim Prüfen: Funktion in Stufe 2 da, Stufe-1-Verhalten bei Schalter aus unverändert, Tests grün (CI-Zahlen stehen im Paket).

- [x] **GP-0016 Werte in `stage2`:** A1, A3, C2, C4, I1 bis I3 (Grundlage).
- [x] **GP-0020 Wochenleiste, Zahlenschrift:** A1, A6, A7. Tagesring bleibt.
- [x] **GP-0021 Tage mit Einträgen:** F7, J12 (Befund 1).
- [x] **GP-0022 Spanne und Herkunft:** C3, J18 (Befund 1).
- [x] **GP-0023 Herkunfts-Etikett:** D4, J3 (Befund 1).
- [x] **GP-0024 Rückgängig-Leiste 8 s:** A12, C5, D6, D9, E3, G9, J1 (Befund 1).
- [x] **GP-0025 Wortwahl, Merken/Gemerkt:** B2, B3, D1, G9, J17 (Befund 1).
- [x] **GP-0026 Profil in Gruppen, Datenkarte:** G1, G8, J13 (Befund 1); GP-0028 Datenkarten-Text.
- [x] **GP-0027, GP-0029 (nicht Stufe 2):** Export-Vorschau-Text, Wochen-Abgleich-Texte (F6).
- [x] **GP-0030 Plan „später“:** `docs/stufe2-spaeter-plan.md`, keine Funktion.
- [x] **GP-0031 Foto-Ergebnis lesbar:** C2, J19.
- [x] **GP-0032 Fett-Ring:** A4, J19.
- [x] **GP-0033 Hilfe-Foto-Lauf:** J20.
- [x] **GP-0034 „Heute eingetragen“ nach Tageszeit:** A11, J4.
- [x] **GP-0035 Training-Blatt:** E1, J9.
- [x] **GP-0036 Strichcode je 100 g, wie letztes Mal:** D11, J8.
- [x] **GP-0037 Gewichtskurve:** F1, J11.
- [x] **GP-0038 Plan-Satz:** H2, J6.
- [x] **GP-0039 Eine Karte „Mehr Nährwerte“:** A9, J10 (bewusst aus).
- [x] **GP-0040 Wochenrückblick:** J15.
- [x] **GP-0041 Funktion vorschlagen:** J16 (Adresse fehlt, Befund 2).
- [x] **GP-0042 Fragebogen-Lücken:** nur Vorschlag `docs/fragebogen-luecken.md`, keine Funktion.
- [x] **GP-0044 Grundlebensmittel in der neuen Suche:** D3.
- [x] **GP-0046 Eintrag-Detail:** C5, J2.
- [x] **GP-0047 Eigene Mahlzeit, Eigenes Lebensmittel:** D8, J7.
- [x] **GP-0048 Häufige Fragen:** G9, J14.
- [x] **GP-0050 Tagesübersicht mit Haken:** A8, J5.
- [x] **DA-0025 EN-Texte, DA-0028 „ca.“-Regel je Bildschirm:** I4, A16.
- [ ] **GP-0043 zweites Blindurteil:** offen. **GP-0045, GP-0049, GP-0051:** PR offen (#120, #119, #123), nicht beschrieben. **GP-0052:** offen.

## Später geplant (Vorschläge ohne Paket)

Nr. 4, 5, 10 und 16 aus `docs/stufe2-vorschlaege.md` sind nicht oder nur teilweise gebaut (Nr. 5 Teller statt Ring: GP-0051, PR offen; Nr. 10 Schnellwahl weniger/passt/mehr: Teil von GP-0045, PR offen). Kurzpläne stehen in `docs/stufe2-spaeter-plan.md`. Wer sie baut, prüft vorher gegen diese Liste (A1, A9, A11, C2, D10, E1).

## Nicht geprüft

- Kein Lauf auf dem iPhone und keine CI-Ausführung mit leerem Schalter: Der Gleichstand und Befund 1 sind am Quelltext belegt. Ein UI-Rundgang mit Stufe 2 existiert (`UITests/NewSurfaceTourUITests.swift:35` setzt `-surfaceStage2 YES`; Ziel `GainPlateUITests` in `project.yml:215` und `:241`), läuft aber nur von Hand, nicht in der CI (`.github/workflows/ci.yml:116`), und fünf Schritte sind `XCTSkip`.
- Kern (`Packages/PhotoCore`: Kamera-Ablauf, Bezahlseite) wurde nicht neu gelesen; er ist vom Schalter nicht betroffen.
