# GP-0211 GainPlate: Schalter Nutri-Score für E10 (zurückgehalten)

| Feld | Inhalt |
| --- | --- |
| Ziel | Auslegungsfrage E10 „keine Noten fürs Essen“ (Nutri-Score A–E in Stufe 2), Sammelfrage des Koordinators an den Inhaber; Bau vorbereitet, damit die Antwort nur ein Umlegen ist. |
| Umsetzung | `Sources/Z2NoFoodGrades.swift` (`enabled = false`, ab Werk unverändert); Mengen-Blatt, Fußtext und Trefferzeilen fragen `Z2NoFoodGrades.shown`. Test `Z2Gp0211NutriScoreSwitchTests` (beide Stellungen, jede Anzeige-Stelle). |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0211-nutriscore-schalter` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/438 „[ZURÜCKHALTEN E10]“, CI grün (Lauf 48049066682); wartet auf die Antwort des Inhabers |
