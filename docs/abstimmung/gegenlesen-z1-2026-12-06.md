# Gegenlesen: Commits von Zugang 1 auf GainPlate (5.12.2026 ab 02:00 UTC)

Paket DA-0002, geprüft von Zugang 2 am 6.12.2026. Nichts am Code geändert.

## Kurz-Zusammenfassung

- Geprüft: **225 Commits** von Zugang 1 auf `claude/project-thread-rszyxa` (`--first-parent --no-merges`, ab 5.12. 02:00 UTC;
  Bildschirmfoto-Commits des Bots und Commits aus Zugang-2-Zweigen ausgenommen). Gelesen: alle Swift-Änderungen und die
  Text-Änderungen (DE/EN). `scripts/check_strings.py` auf dem Stand des Zweigs: Übersetzungen OK, keine Warnung für GainPlate.
- Funde: **3 hoch, 3 mittel, 9 klein** (davon 7 mit „prüfen“, also nicht sicher ein Fehler).
- Wichtigste drei:
  1. **Die Prüfliste stimmt nicht mehr mit der App überein.** Nach dem letzten Prüflisten-Stand (5.12. 14:31) kamen Reiter in der
     Suche, „Gericht anlegen“, eine sechste Zeile im Plus-Blatt und eine Wasser-Seite auf „Heute“ dazu. P3, P5, P6 und P7 stehen
     trotzdem auf „erfüllt“ und beschreiben das Gegenteil.
  2. **Fett-Ziel kann auf 0 g fallen**, obwohl das Feld nur 20 bis 300 g erlaubt (Tagesziele bearbeiten).
  3. **Frage „Wünsche“ im Fragebogen ohne Wirkung** (Messlatte A18: jede Frage braucht einen Nutzen) und eine
     mitlaufende Prozentzahl bei „Plan wird erstellt“, die nur 2 Sekunden hochzählt (A5, prüfen).

## Funde

| Commit | Datei:Zeile | Problem | Vorschlag | Schwere |
|---|---|---|---|---|
| a0393f0f (D25), 7e966a94 | `Apps/GainPlate/PRUEFLISTE.md:52-53`, `Sources/Views/NewSearchSheet.swift:119-122` | P6 „Keine Unterreiter … Status: erfüllt“, das Suchen-Blatt hat aber seit 15:03 wieder Reiter (Alle, Mahlzeiten, Lebensmittel, Gespeichert) als segmentierte Auswahl. Widerspruch zur eigenen Prüfliste. | Entweder Reiter wieder entfernen oder P6 neu bewerten (Inhaber fragen, ob Reiter jetzt gewollt sind) und Status ehrlich setzen. | hoch |
| a0393f0f (D25), D106 | `PRUEFLISTE.md:58`, `Sources/Views/NewSearchSheet.swift:136, 245` | P7 sagt „Die alte Seite ‚Gericht anlegen‘ gibt es nur noch in der alten Oberfläche“. Neue Suche hat eine Zeile „Gericht anlegen“, die `OwnDishEditor` öffnet. | P7-Text und Status anpassen oder den Weg in der neuen Oberfläche wieder schließen. | hoch |
| 7e966a94 (D78) | `PRUEFLISTE.md:47`, `Sources/NewEntryChoice.swift:6` | P5 „Erfüllt, wenn: genau fünf große Zeilen: Foto, Strichcode, Suchen, Training, Gewicht“. Jetzt sechs: zusätzlich „Gespeichert“. | P5 neu bewerten (Inhaber) und Liste in der Prüfliste nachziehen. | hoch |
| 5f7b8f92 (D22), 4a3df9ba (D24) | `PRUEFLISTE.md:38` und `:82-83`, `Sources/Views/NewTodayView.swift:58`, `Sources/Views/NewTodayPages.swift:26, 77` | P3 sagt „Eine Wasser-Karte gibt es auf der neuen Heute-Seite nicht“; seit D22/D24 gibt es eine Wasser-Wischkarte mit Knöpfen +250/500/750 ml. Sie erscheint immer (außer Schutzfall), auch wenn „Wasser erfassen“ (`EverydaySettings.waterOn`, ab Werk aus) nie eingeschaltet wurde. P12 (Wasser „nicht durchdacht“) wird damit wieder berührt. | Wasser-Seite an `waterOn` koppeln oder P3/P12 mit dem Inhaber neu entscheiden; Prüfliste anpassen. | hoch (zusammen mit den Zeilen oben: Prüfliste veraltet) |
| b4da492a | `Sources/NutritionGoalEdit.swift:80-85` | `balanceCarbs`: Reicht der Rest nicht, wird `fat = max((kcal − protein·4)/9, 0)` gesetzt. Damit kann Fett unter die eigene Feldgrenze 20 g fallen, bis 0 g (z. B. 1.200 kcal und 300 g Eiweiß → 0 g Fett). Ein Tagesziel ohne Fett ist gesundheitlich nicht vertretbar und widerspricht der angezeigten Spanne. | Fett nach unten auf die Feldgrenze (20 g) kappen und stattdessen Eiweiß begrenzen oder einen Hinweis zeigen; Test für den Grenzfall ergänzen. | mittel |
| 572ef70d (D41), 8018a369 (D44) | `Sources/NewQuestionnaire.swift:16-18, 161`; `Sources/Views/NewPersonalDataView.swift:127-133` | Neue Frage „Wünsche“ (gesünder, Energie, Routine, Kraft) wird nur gespeichert und unter „Meine Angaben“ wieder angezeigt; sie ändert nichts in der App (kein Text, kein Plan, nicht an den Vermittler). Messlatte A18: jede Frage braucht einen Nutzen. (Ernährungsform: gleiche Frage, wird aber für die Sortierung in der Suche genutzt, D45/D46, also in Ordnung.) | Frage streichen oder sichtbar nutzen (z. B. Tipps-Auswahl) und das im Untertitel sagen. | mittel |
| d790a410 (D60) | `Sources/Views/PlanRevealView.swift:77-83` | „Plan wird erstellt“ zählt auf der neuen Oberfläche in 20 × 100 ms von 0 auf 100 %, Haken erscheinen bei 30/60/90 %. Die Zahl misst nichts, der Plan ist schon fertig gerechnet. Kommentar: „die Wartezeit selbst bleibt die bisherige“. Messlatte A5 (keine künstliche Wartezeit) und Ehrlichkeit. | prüfen: Ist die bisherige Wartezeit selbst gewollt? Wenn nein, Plan sofort zeigen; sonst wenigstens keine Prozentzahl, die Arbeit vortäuscht. | mittel (prüfen) |
| 4a3df9ba (D24) | `Sources/Views/NewTodayPages.swift:95-103, 130-132` | Knöpfe heißen „+250 / +500 / +750 ml“, gebucht werden aber ganze Gläser (`max(round(ml/glassMl), 1)`). Bei anderer Glasgröße (z. B. 330 ml) bucht „+250 ml“ ein Glas = 330 ml, „+500 ml“ ebenfalls nur 330 ml. Anzeige und Buchung passen nicht. | Knöpfe in Gläsern beschriften („+1 Glas“) oder Wasser in ml speichern. | klein |
| 4b31d7f5 (D16) | `Sources/Views/NewNutritionGoalsSection.swift:131` | Hinweis „wird auf … gesetzt“ in `.orange` im Fußtext. Orange auf hellem Grau erreicht bei Fußnotengröße den Kontrast 4,5:1 meist nicht (A19). | Sekundärfarbe der Oberfläche mit Symbol nutzen statt Orange. | klein |
| 1fb97722 (D145), 4995f518 (D146) | `Sources/Views/FoodLookupSection.swift:406-407`, `Sources/Views/OwnFoodViews.swift:80-81` | Kommentar „mindestens 44 Punkte hoch“, Code setzt `minHeight: 36`. Mit dem Innenabstand von `.bordered` kommt man vermutlich über 44, belegt ist das nicht. | prüfen (Bildschirmfoto/Accessibility Inspector); sonst 44 setzen oder Kommentar berichtigen. | klein (prüfen) |
| 9d349fa9 (D53) | `Sources/Views/P1AmountTools.swift:72-81` | Schnellknöpfe 0,5/1/1,5/2: Auswahl nur über Farbe (`.tint`), ohne `.accessibilityAddTraits(.isSelected)`; D145/D146 haben das für gleiche Knöpfe ergänzt. Auch Trainingsarten in `Sources/Views/NewQuickSheets.swift:123-136` (P14) ohne „ausgewählt“ für VoiceOver. | `.accessibilityAddTraits(chosen ? .isSelected : [])` ergänzen. | klein |
| 354eec52 (D108), 230e2ffe, 69d6f56f, 06ccdb5a, e06df7fe | `Sources/Views/NewTodayView.swift:208`, `WeightLogView.swift:102`, `OwnFoodsScreen.swift:112`, `NewSearchSheet.swift:95` | Löschen mit 5 s „Rückgängig“: endgültig gelöscht wird erst nach 5 s oder in `onDisappear`. Wird die App in den 5 s beendet, bleibt der Eintrag stehen (kein Datenverlust, aber „gelöscht“ kommt zurück). In `OwnFoodsScreen` löst schon das Öffnen einer Unterseite `onDisappear` aus, das Rückgängig ist dann weg. | prüfen; ggf. beim Wechsel in den Hintergrund (`scenePhase`) ebenfalls festschreiben. | klein (prüfen) |
| 4258b262 (D113), c2689836 | `Sources/Views/NewTodayPages.swift:40-41`, `Sources/Views/NewTodayView.swift` (Wochenleiste, `...xxxLarge`) | Schrift wird auf „Heute“ bei Bedienungshilfen-Größen gedeckelt (Karten bis AX1, Wochenleiste bis xxxLarge). Begründet, aber A19 verlangt, dass große Schrift wirkt. | prüfen, ob ein Umbruch statt Deckel geht; sonst Begründung in Prüfliste/Messlatte festhalten. | klein (prüfen) |
| 3f3f47e2 (D51) | `Sources/Views/NewProgressView.swift:141, 194-202` | „Nächster Wiegetag …“ steht immer, auch wenn keine Wiege-Erinnerung eingeschaltet ist (Wochentag ab Werk Montag). Kann als Aufforderung zum Wiegen wirken, die der Nutzer nie gewählt hat. | prüfen: nur zeigen, wenn die Wiege-Erinnerung an ist. | klein (prüfen) |
| 10f9378a (D97) | `Sources/Views/AppDataScreen.swift:390-396` | „Nächste Erinnerung: …“ wird gezeigt, ohne zu prüfen, ob Mitteilungen in iOS erlaubt sind; dann kommt keine. | prüfen: Erlaubnis abfragen und sonst Hinweis „Mitteilungen in den iPhone-Einstellungen aus“. | klein (prüfen) |
| c8a7427f (D159) | `Sources/Views/RootView.swift:332` | `.tint(...)` auf der obersten Ebene gilt für alle Blätter, auch für die Bezahlseite aus dem Kern (`PaywallView`). Ob Knöpfe dort dann dunkelgrau statt in Akzentfarbe erscheinen und der Kaufknopf noch klar erkennbar ist, ist nicht belegt. | prüfen mit Bildschirmfoto der Bezahlseite auf neuer Oberfläche. | klein (prüfen) |

## Geprüft, ohne Fund

- D41 Ernährungsform/Wünsche gehen nicht an den Vermittler (`Recipe.analysisContext` sendet nur Rest-kcal und Eiweiß); der Satz
  „Bleibt auf deinem iPhone“ stimmt damit.
- P14 Blätter Training und Gewicht: Grenzen, Einheiten, Datum nie in der Zukunft, Gewicht nur ohne Essstörungs-Vorsicht; Tests vorhanden.
- P12 Fortschritt: Wochenkarte und Serie im Schutzfall aus (ac7587b5, cea4e7de), Zahlen nur ohne Schutzfall.
- d830c1c2 Bezahl-Regeln nur verschoben (ohne Verhaltensänderung, Text identisch); Tagesgrenze und Kaufhinweis-Regeln unverändert.
- Texte DE/EN: `check_strings.py` ohne Fehler; Datenschutz-Sätze der neuen Texte (Strichcode „nur die Nummer an Open Food Facts“,
  Hilfe „zur Schätzung geht nur, was du fotografierst oder beschreibst“) sind genau, nicht pauschal (A17).
- D92 Tempo-Texte, D88, D95: keine Auffälligkeit.
