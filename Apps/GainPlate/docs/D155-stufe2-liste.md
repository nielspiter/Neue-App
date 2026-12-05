# D155: Stufe-2-Vorschläge Rückgängig-Leiste, Kontrast-Grau, Schnellwahl-Knöpfe

- Datum: 5.12.2026 · Zugang 2, Modell Opus 5.5 · Quelle: Zweig `claude/zugang2-gainplate-D155`, Commit `b87f0d26`
  (git rev-parse --short HEAD)
- Nur Liste, kein Bau. Gebaut wird erst nach Niels' ausdrücklichem Ja (AUFGABEN.md, Stufe 2).
- Ergänzt `docs/stufe2-vorschlaege.md` (Nr. 1–24, dort auch was über Cal AI belegt ist). Berührt dort Nr. 2 (Grundfläche),
  Nr. 10 und 14 (Mengen), Nr. 24 (Trainingsarten); diese werden hier nicht wiederholt.
- Kontraste nach WCAG 2.1 mit python gerechnet (relative Helligkeit, sRGB). Grenze für normalen Text: 4,5:1.

## 1. Rückgängig-Leiste

**Ist-Zustand.** Auf der neuen Oberfläche gibt es zwei verschiedene Wege nebeneinander:
- Zeile in der Liste, 5 Sekunden: Heute `Sources/Views/NewTodayView.swift:116-119` (Zeile 222-236, Frist 242/258),
  Gespeichert `Sources/Views/NewSearchSheet.swift:213, 323-345`, Wiegungen `Sources/Views/WeightLogView.swift:19-27, 109`,
  eigene Lebensmittel `Sources/Views/OwnFoodsScreen.swift:65-70, 314, 324`. Die Zeile steht an ihrem Platz in der Liste;
  ist die Liste weggescrollt, sieht man sie nicht. Keine Ansage für VoiceOver.
- Schwebende Leiste, 8 Sekunden (`MealUndo.seconds`, `Sources/MealCorrections.swift:154, 186`):
  `Sources/Views/MealUndoOverlay.swift`, über allen Reitern (`Sources/Views/RootView.swift:177`), im alten Stil
  (`.regularMaterial`, `GPRadius`). Kommt z. B. nach „Löschen“ in der Mahlzeit-Ansicht (`Sources/Views/DiaryView.swift:1090`).
- Ändern hat kein Rückgängig: der Anteil in der Mahlzeit-Ansicht speichert sofort (`Sources/Views/DiaryView.swift:1026-1031`).

**Vorschlag.** Eine Leiste für alles, unten über der Menüleiste, im Stil der neuen Oberfläche: Karte `style.card`,
Rand `style.cardBorder`, links Symbol + Satz, rechts Textknopf „Rückgängig“ (mind. 44 pt hoch), dünner Zeitbalken unten.
Gleiche Frist überall: 8 Sekunden (wie heute schon im alten Weg). Gilt für Löschen *und* Ändern.
- Texte (vorhanden): „Mahlzeit gelöscht“ / „Meal deleted“, „Wiegung gelöscht“ / „Weigh-in deleted“,
  „Aus „Gespeichert“ entfernt“ / „Removed from “Saved””, Knopf „Rückgängig“ / „Undo“.
- Texte (neu): „Menge geändert“ / „Amount changed“; VoiceOver-Ansage „Mahlzeit gelöscht. 8 Sekunden lang rückgängig
  machbar.“ / „Meal deleted. You can undo for 8 seconds.“
- Bei „Bewegung reduzieren“ kein Zeitbalken, bei VoiceOver Frist verlängern (Leiste bleibt, bis man sie schließt).

**Begründung.** Ein Ort, eine Frist: weniger Verwirrung, und die Leiste ist auch bei weggescrollter Liste sichtbar.
Apple-Richtlinien (HIG „Undo and redo“): Zerstörendes soll sich leicht zurücknehmen lassen; WCAG 2.2.1 (genug Zeit) und
eine Ansage für VoiceOver machen die Frist für alle nutzbar. Rückgängig auch beim Ändern ist ein eigener Vorteil
gegenüber der nahen Fassung (Stufe 1, bewusst nah an Cal AI); wie Cal AI selbst Rückgängig löst, ist nicht belegt
(siehe `stufe2-vorschlaege.md`, „Was über Cal AI belegt ist“).

**Aufwand:** M. **Risiko:** gering bis mittel: Leiste darf den Kamera-Knopf und Blätter nicht verdecken
(`ResultReceipt.bottomMargin` beachten); Hilfe-Artikel D142 nennt „5 Sekunden“ und muss mit.
**Betroffene Dateien:** `MealUndoOverlay.swift`, `MealCorrections.swift`, `NewTodayView.swift`, `NewSearchSheet.swift`,
`WeightLogView.swift`, `OwnFoodsScreen.swift`, `DiaryView.swift` (Anteil), Hilfe-Text D142, `Localizable.strings` DE/EN.

## 2. Kontrast-Grau

**Ist-Zustand.** Nebentext nutzt `secondaryText` (`Sources/Design/SurfaceStyle.swift:103`: hell 0x6B6B70, dunkel 0xA1A1A6),
über `Color.surfaceSecondary` (Zeile 259) auch in älteren Ansichten. Gerechnete Kontraste:

| Grau auf Fläche | Verhältnis | 4,5:1? |
|---|---|---|
| 0x6B6B70 auf Karte weiß 0xFFFFFF | 5,30 | ja |
| 0x6B6B70 auf Grundfläche 0xF4F4F6 | 4,83 | knapp |
| 0x6B6B70 auf Kapsel 0xE5E5EA (Delta-Etikett, `NewMealSummaryHeader.swift:41-47`, `.caption`) | 4,22 | **nein** |
| 0x6B6B70 auf „Papier“ 0xF6F4EF (Stufe-2-Nr. 2) | 4,82 | knapp |
| 0xA1A1A6 auf 0x38383A (dunkel, gleiche Kapsel) | 4,55 | knapp |
| System `.secondary` hell, ca. 0x8A8A8E auf weiß (`NewNutritionGoalsSection.swift:57`) | 3,44 | **nein** |
| System `.tertiary` hell, ca. 0xC4C4C7 auf weiß (Pfeil, `NewNutritionGoalsSection.swift:61`) | 1,74 | Schmuck |

Rund 70 Stellen in den New*-Ansichten nutzen das Grau, oft in `.footnote`/`.caption` (kleine Schrift).

**Vorschlag.** `stage2.secondaryText` dunkler: hell 0x5C5C61, dunkel 0xB0B0B5. Ergebnis: 6,65 (weiß), 6,05 (0xF4F4F6
und „Papier“), 5,30 (Kapsel 0xE5E5EA); dunkel 7,88 (Karte 0x1C1C1E), 5,42 (Kapsel 0x38383A). Bei warmem „Papier“
(Nr. 2) passend warm: 0x5E5B55 (6,16). Dazu `NewNutritionGoalsSection.swift:57` auf `style.secondaryText` umstellen.
Keine neuen Texte. Ein kleiner Test kann alle Paare Grau/Fläche aus `SurfaceStyle` auf mind. 4,5:1 prüfen.

**Begründung.** Nebentext (Mengen, „von“-Werte, Uhrzeiten) ist für ältere Augen und draußen in der Sonne schwer
lesbar; WCAG 1.4.3 verlangt 4,5:1, Apple empfiehlt das ebenso (HIG „Accessibility, Color and contrast“) und fragt es in
den Barrierefreiheits-Angaben im App Store ab („Ausreichender Kontrast“). Abstand zu Cal AI: sichtbar ruhiger, eigener
Grauton; das Kapsel-Etikett wird lesbar, ohne die Gestaltung zu ändern.

**Aufwand:** S. **Risiko:** gering: Grau wirkt etwas schwerer, Abstufung zu `primaryText` (0x111111) bleibt deutlich.
**Betroffene Dateien:** `Sources/Design/SurfaceStyle.swift` (nur `stage2`), `Sources/Views/NewNutritionGoalsSection.swift`,
ein Test in `Tests/`.

## 3. Schnellwahl-Knöpfe

**Ist-Zustand.** Schnellwahl gibt es schon bei Mengen: Strichcode „1 Portion / 2 Portionen / 100 g“
(`Sources/Views/NewBarcodeFlowView.swift:432-446`, Logik `Sources/NewBarcodeLogic.swift:59-67`, nur 40 pt hoch),
Lebensmittel-Mengen (`Sources/Views/FoodLookupSection.swift:263-266, 404-413`, D145) und Faktoren ½–2
(`Sources/Views/P1AmountTools.swift:73`). Es fehlt:
- Training-Dauer: nur +/− in 5-Minuten-Schritten ab 30 (`Sources/Views/NewQuickSheets.swift:147-152`); 90 Minuten = 12 Tipps.
- Mahlzeit-Typ: verstecktes Aufklapp-Menü (`Sources/Views/NewBarcodeFlowView.swift:465-478`), Wahl ist nicht auf einen Blick sichtbar.
- Häufige Lebensmittel: Suchblatt zeigt „Gespeichert“ und „Zuletzt“ als Karten (`Sources/Views/NewSearchSheet.swift:205-217`),
  aber keinen Ein-Tipp-Weg für das, was man fast täglich isst (die alte Oberfläche hat `FrequentMealsRow.swift`).

**Vorschlag.**
- a) Training: Reihe „15 · 30 · 45 · 60 Min.“ / „15 · 30 · 45 · 60 min“ unter der großen Zahl; +/− bleibt für Feinheiten.
- b) Mahlzeit: vier Knöpfe nebeneinander „Frühstück · Mittag · Abend · Snack“ / „Breakfast · Lunch · Dinner · Snack“
  (Namen aus `MealSlots`), vorgewählt nach Tageszeit (wie D58); bei sehr großer Schrift zwei Reihen.
- c) Suchblatt oben: Reihe „Oft gegessen“ / „Often eaten“ mit bis zu 3 Knöpfen (Name + Menge von letztem Mal, z. B.
  „Haferflocken 80 g“); Tipp öffnet das Mengen-Blatt mit dieser Menge, nichts wird ohne Bestätigen gebucht.
- Alle Knöpfe wie D145/D148: mind. 44 pt hoch (Strichcode-Reihe von 40 auf 44 pt), gewählt dunkel, VoiceOver „ausgewählt“.

**Begründung.** Weniger Tippen bei Dingen, die sich ständig wiederholen; das ist der eigentliche Nutzen einer
Tagebuch-App (Apple 4.3: eigener Nutzen). Große, beschriftete Knöpfe statt verstecktem Menü und kleinen +/− erfüllen
die HIG-Mindestgröße 44 × 44 pt und sind mit VoiceOver und Schalterbedienung schneller. Abstand zu Cal AI: eigene
Abläufe (Dauer-Reihe, „Oft gegessen“ mit eigener Menge) statt der Ein-Knopf-Führung der nahen Fassung.

**Aufwand:** a) S, b) S, c) M. **Risiko:** gering; bei c) Liste nur aus lokalen Einträgen (Regel: Daten nur lokal),
keine Vorschläge aus dem Netz; bei b) darf ein Wechsel des Mahlzeit-Typs nichts Gebuchtes verschieben.
**Betroffene Dateien:** `NewQuickSheets.swift`, `NewQuickSheetsLogic.swift` (Dauer-Liste), `NewBarcodeFlowView.swift`,
`NewSearchSheet.swift`, `NewSearchLogic.swift` (häufigste Einträge, Test), `Localizable.strings` DE/EN.

## Reihenfolge-Empfehlung

1. **Kontrast-Grau** (S): nur Werte in `stage2` plus eine Zeile, behebt einen echten Fehler (4,22:1 und 3,44:1), mit Test.
2. **Schnellwahl a) und b)** (S): kleiner Bau, sofort spürbar; zusammen mit der 44-pt-Korrektur der Strichcode-Reihe.
3. **Rückgängig-Leiste** (M): erst nach 1, damit die Leiste gleich im neuen Grau gebaut wird; Hilfe-Artikel D142 anpassen.
4. **Schnellwahl c) „Oft gegessen“** (M): zuletzt, braucht eine kleine Rechenregel mit Test und Niels' Blick auf die Auswahl.
