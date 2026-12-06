# GP-0153 GainPlate: Gemerktes entfernen nur mit Rückgängig-Leiste

| Feld | Inhalt |
| --- | --- |
| Ziel | Befund aus GP-0148 (PR 261): `Favorites.toggle` (Sources/Favorites.swift:105) entfernt Gemerktes ohne UndoBar, auch in Stufe 2. Aufrufer u. a. NewSearchSheet.swift:522/645/659, NewTodayView.swift:685/711, DiaryView.swift:1152, MealResultView.swift:289, QuickAddView.swift:1544, FrequentMealsRow.swift:133. In Stufe 2 alle Wege über `Z2EntrySave.toggle` (Z2EntrySave.swift:30) bzw. die Leiste führen. |
| Abnahmekriterien | Nur Apps/GainPlate; Stufe 2 über SurfaceStyle.isStage2; Stufe 1 unverändert; Bewegung Z2Motion; Test je Aufrufweg (Entfernen → undo stellt wieder her); CI grün. |
| Eingaben | rszyxa Kopf; PR 261 |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 3, Sonnet-Helfer); geprüft von Zugang 2 (Diff nur Favorites.swift + neuer Test; Leiste hängt an RootView-Overlay); Übernahme GainPlate-Strang |
| Ergebnis | Geliefert 2026-12-06 23:26 UTC: PR https://github.com/nielspiter/Neue-App/pull/272. Favorites.toggle leitet in Stufe 2 an Z2EntrySave.toggle (Rückgängig in der einen Leiste), Stufe 1 unverändert; Test über alle 9 Aufrufwege + Stufe-1-Test. CI grün: Executed 1933 tests, 1 skipped, 0 failures. Hinweise: Leiste erscheint in Stufe 2 jetzt auch beim Merken (z2.save.done); Leiste liegt im RootView-Overlay – in offenen Blättern (Suche, Schnell-Eintragen) evtl. verdeckt, auf dem Gerät prüfen. |
