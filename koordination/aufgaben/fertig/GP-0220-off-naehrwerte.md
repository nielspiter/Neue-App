# GP-0220 GainPlate: Nährwerte aus Open Food Facts geprüft

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Robustheit Kernpfade 8.12., Befund 3: Eiweiß, Kohlenhydrate, Fett aus Open Food Facts ungeprüft (Tippfehler wie Wert je kg, negativ, „nan“ → falsche Summen, möglicher Absturz bei `Int(nan)`). |
| Umsetzung | `OpenFoodFacts.macro` (endlich, 0…100 g je 100 g, sonst 0 = unbekannt), wie bei `extraNutrients`. Test `Z2Gp0220FoodMacroBoundsTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0220-off-naehrwerte` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/456, CI grün (Lauf 48068367242), zusammengeführt 13:54 UTC (nach dem Belegfoto-Lauf, ändert keinen Belegbildschirm) |
