# Stufe 2: Bedienungshilfen-Befund (DA-0027)

Stand: Zweig `claude/project-thread-rszyxa` plus die Behebungen unten. Geprüft wurde, was Stufe 2 neu macht oder ändert
(GP-0020 bis GP-0041, GP-0044, GP-0046 bis GP-0048, GP-0050). Maßstab: Vorlesetext vorhanden, Schrift wächst mit der
Systemeinstellung, Tippfläche mindestens 44 pt. Geprüft im Quelltext (keine Geräteprobe, es gibt keinen Mac).
Zeilennummern gelten nach den Behebungen. „V“ = Vorlesetext, „S“ = große Schrift, „T“ = Tippfläche.

Nicht angefasst, weil parallel in Arbeit: GP-0045 (Mengen-Blatt), GP-0049 (Mikro-Ringe, `NewTodayPages.swift`/`Z2MicroRings`),
GP-0051 (Teller statt Ring, Kalorienring der ersten Heute-Karte, `NewTodayView.swift` `kcalContent`/`ring`).
GP-0022 (Spanne im Foto-Ergebnis) steht in `AUFGABEN.md` noch offen, der Code (`Z2PhotoRange`) ist aber da und mitgeprüft.
GP-0027 bis GP-0030, GP-0033 und GP-0043 tauchen in `AUFGABEN.md` nicht als Bau-Pakete auf (Blindurteile, Notizen); nichts zu prüfen.

## Liste je Element

| Paket | Element | Datei:Zeile | V | S | T | Befund |
| --- | --- | --- | --- | --- | --- | --- |
| GP-0020 | Wochenleiste (Mo zuerst, Punkt) | `Views/NewTodayView.swift:263-321` | ja (Tag, Datum, „Einträge vorhanden“, Hinweis, ausgewählt) | begrenzt: bis „xxxLarge“ (Absicht: sieben Kreise passen sonst nicht) | 44 pt hoch, Breite 1/7 | in Ordnung; Kappung bewusst und im Code begründet |
| GP-0020 | Zahlen in gerundeter Schrift | `NewTodayView.swift:297`, `:445`, `:473` | ja | große kcal-Zahl feste 44 pt (`.system(size: 44)`), wächst nicht; Rest wächst | nur Anzeige | Lücke, aber in der ersten Heute-Karte (GP-0051): nur erwähnt, nicht geändert |
| GP-0021 | „Tage mit Einträgen: 5 von 7“ | `Views/NewProgressView.swift:505-525` | ja (Karte als ein Satz) | ja | nur Anzeige | in Ordnung |
| GP-0023 | Herkunfts-Etikett je Suchtreffer | `Views/NewSearchSheet.swift:532-541` | ja (im Trefferknopf, plus eigenes Label) | ja (`caption2`) | Zeile 44 pt, Lesezeichen 44x44 | in Ordnung |
| GP-0024 | Rückgängig-Leiste | `Views/UndoBarView.swift:46-100` | ja (Ansage, „Schließen“-Knopf mit Label) | ja; bei Bedienungshilfen-Größen wird die Zeile eng | „Rückgängig“ 44x44, Zweitknopf Höhe 44 | Behoben: Zweitknopf jetzt mindestens 44 breit (`:68`). Risiko: bei größter Schrift Text und Knöpfe sehr eng, nicht geändert |
| GP-0025 | Eintragen-Blatt (Tätigkeiten, „Merken“) | `Views/NewEntrySheet.swift:63-83` | ja (Zeile zusammengefasst) | ja | Zeilenhöhe mindestens Knopfhöhe (52-56) | in Ordnung |
| GP-0026 | Profil in Gruppen, Datenkarte | `Views/NewProfileView.swift:256-318` | ja (Gruppen-Überschrift, Zeile mit Name + Zweck als Hinweis, Datenkarte zusammengefasst) | ja | Zeilen über 44 pt | in Ordnung; siehe Befund „Schalter“ unten |
| GP-0031 | Foto-Ergebnis: Kopfzeile, kcal-Zahl, Knöpfe | `Views/MealResultView.swift:578-610`, `:1045-1075` | ja | Zahl über `textRole(.figure)` wächst; Knöpfe `lineLimit(1)` mit Verkleinerung bis 0,7 | Chips und „Kleiner Teller“ 44 pt, „ausgewählt“ gesagt | in Ordnung; bei größter Schrift werden „Etwa die Hälfte“ und „Menge ändern“ klein gedrückt, nicht geändert |
| GP-0022 | Spanne im Foto-Ergebnis (Code vorhanden) | `Views/MealResultView.swift:582-590` | ja (Text) | ja (`caption`, kein Zeilenlimit) | nur Anzeige | in Ordnung |
| GP-0032 | Fett-Ring kräftiger (Heute) | `Views/NewTodayView.swift:544-585` (Kachel), Farbe in `Design/SurfaceStyle.swift` | ja (eine Aussage je Kachel) | Kachelschrift wächst; bei Bedienungshilfen-Größen untereinander | nur Anzeige | in Ordnung |
| GP-0034 | „Heute eingetragen“ nach Tageszeit | `Views/NewTodayView.swift:648-673` | ja (Name, Anzahl, Summe; im Schutzfall ohne Zahl; Überschrift-Merkmal) | ja | Zeilen sind Karten, nur Anzeige in der Kopfzeile | in Ordnung |
| GP-0035 | Training: große Knöpfe, Schnellwahl Dauer, Ergebniszeile | `Views/NewQuickSheets.swift:131-198` | Ergebniszeile ja; große Knöpfe hatten Symbol ohne eigenen Text | ja (Textstile) | Knöpfe mindestens 44 (`Stage2Training.minButtonHeight`), Dauerknöpfe 44 | Behoben: Vorlesetext = Name der Art (`:161`). Weitere Arten: „ausgewählt“ jetzt nur in Stufe 2 (`:219`). Zahl „Minuten“ (feste 40 pt, `:231`) wächst nicht, gilt auch in Stufe 1, nicht geändert |
| GP-0036 | Strichcode: „Je 100 g“ neben „Deine Menge“, „Wie letztes Mal“ | `Views/NewBarcodeFlowView.swift:388-420`, `:451-510` | Vergleich ja (ein Satz); Auswahl-Chips hatten kein „ausgewählt“ | ja (untereinander, wenn eng) | Chips 44 pt; Minus/Plus waren nur etwa 30 pt | Behoben: Minus/Plus mindestens 44x44 nur in Stufe 2 (`:465`, `:484`); „ausgewählt“ für Chips nur Stufe 2 (`:505`) |
| GP-0037 | Gewichtskurve mit Band | `Views/NewProgressView.swift:209-250` | Kurve für VoiceOver aus (Absicht); Zeitraum, Änderung, letzter Wert und Richtungssatz werden gesprochen | Diagrammhöhe wächst (`NewTypeScaling`) | Zeitraum-Auswahl (Systemelement) | in Ordnung; geglätteter Wochenwert wird nicht einzeln vorgelesen, der Satz zur Richtung deckt es ab |
| GP-0038 | Plan als kurzer Satz | `Views/PlanRevealView.swift:108-113` | ja (Text) | ja | nur Anzeige | in Ordnung |
| GP-0039 | Eine Karte mit „Mehr Nährwerte“ | `Z2TodayOneCard.swift:40-57` | Knopf las Text und Wert doppelt („Mehr Nährwerte, Mehr Nährwerte“) | ja (Höhe nicht fest) | 44 pt | Behoben: gleichlautender `accessibilityValue` entfernt (`:54`); der Knopfname wechselt zwischen „Mehr Nährwerte“ und „Weniger zeigen“ und sagt den Zustand |
| GP-0040 | Wochenrückblick-Karte | `WeekReview.swift:59-94` | ja (Karte als Ganzes); Titel war keine Überschrift | ja | nur Anzeige | Behoben: Titel als Überschrift (`:68`). Hinweis: „≈“ vor dem Durchschnitt wird je nach Stimme als „ungefähr gleich“ gelesen, nicht geändert |
| GP-0041 | „Funktion vorschlagen“ im Profil/Hilfe | `Views/HelpCenterView.swift:161-169` | ja (Text + Hinweis) | ja | Standard-Zeile (44 pt) | in Ordnung; ohne Adresse (heute leer) nicht sichtbar |
| GP-0044 | Grundlebensmittel in der Suche | `Views/NewSearchSheet.swift` (Trefferzeilen, siehe GP-0023) | ja | ja | 44 pt | in Ordnung, keine eigene Oberfläche |
| GP-0046 | Eintrag-Detail (Ändern/Löschen) | `Views/DiaryView.swift:1040-1130`, `Z2EntryDetail.swift` | ja (System-Formular, Lesezeichen mit Label) | ja (System) | System-Zeilen | in Ordnung; Rückgängig läuft über die eine Leiste (siehe GP-0024) |
| GP-0047 | „Eigene Mahlzeit“ / „Eigenes Lebensmittel“ | `Views/NewOwnFormParts.swift:8-97`, `Views/OwnFoodViews.swift:452-560`, `Views/OwnDishViews.swift:311-500` | ja (Feld = „Name, Einheit“; Hinweis über dem Hauptknopf) | ja (bei Bedienungshilfen-Größen Feld unter Name) | Felder und Zeilen mindestens 44 pt, Hauptknopf Knopfhöhe | in Ordnung. Zutaten-Gramm-Feld `OwnDishViews.swift:360` ist 64 breit fest (Höhe 44): bei größter Schrift knapp, nicht geändert |
| GP-0048 | Häufige Fragen aufklappbar | `Views/HelpCenterView.swift:36-60` | ja (Frage als Knopf, Antwort Text) | ja | Frage und „Zum Artikel“ mindestens 44 pt | in Ordnung |
| GP-0050 | Tagesübersicht „erreicht / noch offen“ | `Views/NewDaySheet.swift:55-90` | ja (Haken ausgeblendet, Text sagt es; Zeile zusammengefasst) | ja | Link „Ringe erklärt“ hatte keine Mindesthöhe | Behoben: Mindesthöhe 44 nur in Stufe 2 (`:29`) |
| GP-0045 | Mengen-Blatt | nicht geprüft (parallel) | | | | nur erwähnt |
| GP-0049 | Mikro-Ringe (`NewTodayPages.swift`, `Z2MicroRings`) | nicht geprüft (parallel) | | | | nur erwähnt; bisherige Seite hat Wertkacheln mit `combine` und Schriftkappe `accessibility1` |
| GP-0051 | Teller statt Ring (erste Heute-Karte) | nicht geprüft (parallel) | | | | nur erwähnt; Ring-Knopf hat Vorlesetext „Tagesübersicht“, Fläche 84x84 |

## Behobene Lücken (alle nur hinter Stufe 2)

1. `Z2TodayOneCard.swift:54`: doppelter Vorlesewert am Knopf „Mehr Nährwerte“ entfernt. Gilt nur im Layout der einen Karte (Stufe 2).
2. `Views/NewQuickSheets.swift:161`: große Trainingsknöpfe lesen den Namen der Art (Stufe-2-Ansicht).
3. `Views/NewQuickSheets.swift:219`: „ausgewählt“ bei den weiteren Arten nur mit `stage2`.
4. `Views/NewBarcodeFlowView.swift:463-468` und `:484-488`: Minus/Plus-Knöpfe mindestens 44x44 pt, nur `isStage2`.
5. `Views/NewBarcodeFlowView.swift:505`: „ausgewählt“ bei den Mengen-Chips nur `isStage2`.
6. `Views/NewDaySheet.swift:29`: „Ringe erklärt“ mindestens 44 pt hoch, nur in Stufe 2 (`NewDayStatus.isStage2()`).
7. `WeekReview.swift:68`: Titel der Wochenrückblick-Karte als Überschrift (Karte erscheint nur in Stufe 2).
8. `Views/UndoBarView.swift:68`: Zweitknopf der Leiste mindestens 44 pt breit (Leiste nur in Stufe 2 aktiv).

Stufe 1 ist unverändert: jede Änderung hängt an `isStage2`, `stage2` oder liegt in Ansichten, die nur in Stufe 2 erscheinen.

## Test

`Tests/Z2Da0027A11yTests.swift`: prüft in Deutsch und Englisch die Vorlesetexte der neuen Karten (Wochenleiste, Gruppen-Kopfzeile
mit und ohne Zahl, „Mehr/Weniger“, Tagesübersicht, Strichcode-Vergleich, Rückgängig-Ansage, Tage mit Einträgen, Wochenrückblick,
Etiketten, Training, Hilfe) und die Mindestmaße 44 pt (`Stage2Training.minButtonHeight`, `QuickPickMetrics.minHeight`).

## Befunde ohne Änderung (für den Strang)

- **Stufe-2-Schalter wird an mehreren Stellen roh gelesen** (`stage2DefaultsKey` direkt, ohne Ab-Werk-Wert aus D202): 
  `Views/NewProgressView.swift:65` (Tage mit Einträgen/Serie), `UndoBar.swift:56` (Rückgängig-Leiste), `Z2SearchOrigin.swift:38`,
  `Z2PhotoRange.swift:9`, `Design/Stage2Wording.swift:20`, `Views/NewProfileView.swift:186` (`@AppStorage` mit Vorgabe `false`).
  Ohne gespeicherte Wahl (TestFlight ab Werk, `SurfaceStyle.current` = Stufe 2) greifen diese Stellen deshalb NICHT; erst nach
  einmaligem Umschalten im Test-Schalter. Das betrifft auch die Bedienungshilfen (z. B. Rückgängig-Leiste fehlt ab Werk). Ich habe es
  nicht geändert, weil es Verhalten ab Werk ändert und über dieses Paket hinausgeht; Vorschlag: eigenes Paket, alle auf
  `SurfaceStyle.current(defaults:) == .stage2` umstellen.
- Feste Schriftgrößen ohne Mitwachsen, auch in Stufe 1: große kcal-Zahl (44 pt, Heute und Strichcode `NewBarcodeFlowView.swift:332`),
  „Minuten“ im Training (40 pt). Sie haben Verkleinerungs-Spielraum, wachsen aber nicht mit. Nicht geändert (gemeinsam mit Stufe 1 bzw. GP-0051).
- Kappung der Schrift: Wochenleiste bis `xxxLarge`, Wisch-/Eine-Karte bis `accessibility1` (`NewTodayPages.swift`), bewusst begründet.
- Gerät-Probe mit VoiceOver und größter Schrift steht aus (kein Mac).
