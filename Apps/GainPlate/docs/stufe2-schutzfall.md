# Stufe 2 im Schutzfall (D227, Paket GP-0057)

- Datum: 6.12.2026 · Zugang 2 · Stand Zweig `claude/project-thread-rszyxa`.
- Schutzfall im Code: `GateState.protection` (aus `CareStatus.current(plan:)`, gleichbedeutend mit `Protection(plan:).isActive`),
  geprüft über `ProtectionGate.display(_:_:)` (Schutzmatrix V3). Im Schutzfall gilt für jede Zahl-Ausgabe `.noNumbers`
  oder `.hidden`; `.streaks` ist in jedem Zustand `.hidden`.
- Gefragt je Stelle: zeigt Stufe 2 im Schutzfall Restzahlen, Serie, Zielwerte/Ziel-Ringe oder Wertungen?
- Grundlage ist der Quelltext (kein Mac). Bildpaare: `privat-schutz-*` in `screenshots.txt` (Stufe 1 gegen Stufe 2, `-seedED YES`).

## Befundtabelle

| Nr | Stelle (Datei:Zeile) | Ergebnis vorher | Behebung |
|---|---|---|---|
| 1 | Plan-Satz D209: `Views/PlanRevealView.swift:108`, `Z2PlanSentence.swift` (`text`) | **Befund:** im Schutzfall stand „Dein Tagesziel: X kcal und Y g Eiweiß.“ (Zielwert, Stufe-2-Neuerung) | `Z2PlanSentence.text` gibt im Schutzfall `nil`: kein Satz. Die Plan-Karte darunter bleibt wie in Stufe 1 (siehe Hinweis A) |
| 2 | Strichcode-Ergebnis „Je 100 g / Deine Menge“: `Views/NewBarcodeFlowView.swift:341` | **Befund:** Stufe 2 zeigte im Schutzfall zusätzliche Kalorien- und Nährwert-Spalten (keine Restzahl, aber mehr Zahlen als Stufe 1) | Neue Regel `NewBarcodeLogic.showsCompareColumns(stage2:gate:)`: nur Stufe 2 und nur ohne Schutzfall (`EntryNumbers.inDetail`). Stufe 1 unverändert |
| 3 | Heute, Kalorien-Karte mit „übrig“, Ring, Nährwert-Ringe: `Views/NewTodayView.swift:59`, `:384` | Schutzfall: ruhige Karte `calmCard` (`:392`) nur mit Anzahl der Einträge; keine Restzahl, kein Ring | – |
| 4 | Heute, Tagesring in der Wochenleiste: `Views/NewTodayView.swift:297` | nur mit `showsNumbers`; im Schutzfall nur der Punkt „Tag mit Einträgen“ (keine Serie, kein Ziel) | – |
| 5 | Heute, Gruppen nach Tageszeit mit Summe (D205): `Views/NewTodayView.swift:654`, Zeilen `:691`, `:705` | Summe und Werte nur mit `EntryNumbers.inRows` (im Schutzfall aus) | – |
| 6 | Heute, Wisch-Karten / eine Karte (D210), weitere Nährwerte (D219): `Views/NewTodayView.swift:59`, `Views/NewTodayPages.swift` | liegen ganz hinter `showsNumbers`; im Schutzfall nicht da | – (D219-Ringe: offene PR 119, siehe unten) |
| 7 | Tagesübersicht D220: `Views/NewTodayView.swift:434` (öffnet `NewDaySheet`), `Views/NewDaySheet.swift:78` | nur über den Ring der Zahlen-Karte erreichbar; im Schutzfall gibt es den Ring nicht (`NewDayStatus.isAvailable`) | – |
| 8 | Fortschritt, Tage mit Einträgen D196: `Views/NewProgressView.swift:67`, `DaysWithEntries.swift:23` | im Schutzfall `nil`, keine Karte; Serie nie (`showsStreaks = false`, `.streaks` immer verborgen) | – |
| 9 | Fortschritt, Wochenrückblick D211: `Views/NewProgressView.swift:72`, `WeekReview.swift:41` | im Schutzfall nur der ruhige Satz `p5.report.neutral`, keine Zahl | – |
| 10 | Fortschritt, Gewicht mit Wochenkurve (D208), Wochenkarte, Zielfortschritt: `Views/NewProgressView.swift:51`, `:61` | im Schutzfall verborgen (`showsWeightNumbers`, `showsWeekCard`); ruhige `WeightHeaderCard` | – |
| 11 | Suche, Herkunfts-Etikett D198: `Views/NewSearchSheet.swift:532` | Etikett ohne Zahl und ohne Wertung | – (Zahlen in Trefferzeilen: Hinweis B) |
| 12 | Foto-Ergebnis, Spanne D197: `Views/MealResultView.swift:582` | steht in `approxNumbers`, das nur mit `showsNumbers` gezeigt wird (`:223`); im Schutzfall keine Spanne | – |
| 13 | Foto-Ergebnis, Statuszeile nach dem Buchen: `Views/MealResultView.swift:392` | im Schutzfall ohne Zahl | – |
| 14 | Foto-Ergebnis, Mengen je Zutat (D215) | liegt in offener PR 120 (GP-0045); dort kcal nur mit `showsNumbers`, Gramm bleiben | – (nicht hier geändert) |
| 15 | Eintrag-Detail D216: `Views/DiaryView.swift:987`, Rückgängig `Z2EntryDetail.swift` | Werte im Schutzfall aus (`EntryNumbers.inDetail`); Leiste sagt nur „Werte geändert“ | – |
| 16 | Eigene Mahlzeit / eigenes Lebensmittel (D217): `Views/OwnFoodViews.swift:394`, `Views/OwnDishViews.swift:267` | nur Eingabe-Hinweise, keine Ziele, keine Wertung | – |
| 17 | Hilfe, Häufige Fragen D218: `Views/HelpCenterView.swift:38`, `HelpFAQ.swift` | Antworten sind die vorhandenen Artikel; vom Schutz verborgene Artikel fehlen auch hier; keine Zahl | – |
| 18 | Rückgängig-Leiste D199: `Views/UndoBarView.swift:137`, `UndoBar.swift` | Texte ohne Zahl („… gelöscht“, „Menge geändert“) | – |
| 19 | Profil-Gruppen D191/Nr. 21: `Views/NewProfileView.swift:257` | dieselben Zeilen wie Stufe 1 (Schutzprüfung je Zeile), Hilfe im Schutzfall vorn | – |
| 20 | Training (D206): `Views/NewQuickSheets.swift:91` | Blatt im Schutzfall nicht erreichbar (`ExerciseRules.showsSection`) | – |

## Hinweise (nicht in diesem Paket geändert)

- **A. Plan-Karte „Dein Plan ist fertig“ (Stufe 1 und 2):** zeigt auch im Schutzfall Tagesziel und Nährwert-Ziele groß
  (`Views/PlanRevealView.swift`, Karte nach Zeile 120), obwohl `.planHeader` im Schutzfall `.noNumbers` ist. Gehört nicht zu
  Stufe 2; Entscheidung durch den GainPlate-Strang.
- **B. Zahlen in Suche und Strichcode (Stufe 1 und 2):** Trefferzeilen und die große Zahl im Strichcode-Ergebnis zeigen auch
  im Schutzfall kcal (keine Restzahl, kein Ziel). Ebenfalls Fassung 1, nicht Stufe 2.
- **C. Rohes Lesen des Stufe-2-Schalters** (`stage2DefaultsKey`, eigenes Paket): an den sechs Stellen ohne Schutz-Folge.
  `NewProgressView:65` fällt ohne gespeicherte Wahl auf den Serien-Zweig zurück, der aber nie gezeigt wird
  (`showsStreaks = false`, im Schutzfall ohnehin `nil`); `Z2PhotoRange:9` liegt hinter `showsNumbers`; `Z2SearchOrigin:38`,
  `UndoBar:56`, `Stage2Wording:20`, `NewProfileView:186` tragen keine Zahl.
- **D. Offene PRs:** 119 (D219-Ringe) zeigt Richtwerte nur mit `.nutrients`, im Schutzfall verborgen, und die Karte liegt
  ohnehin hinter `showsNumbers`. 123 (Teller) liegt in der Zahlen-Karte, im Schutzfall nicht da. 120 siehe Nr. 14.

## Tests

`Tests/Z2Gp0057SchutzfallTests.swift`: je Behebung ein Test im Schutzfall (Plan-Satz, Strichcode-Spalten) und je
geprüfter Neuerung (Heute, D196, D211, D220, Spanne) ein Test auf die Regel, an der die Ansicht hängt.
