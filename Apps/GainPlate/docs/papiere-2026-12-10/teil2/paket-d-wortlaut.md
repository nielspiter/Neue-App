# Paket D: Wortlaut, wenn der Wochen-Abgleich an der Grenze bleibt (Vorschlag, nicht gebaut)

Fall: Der Wochen-Abgleich würde senken (Gewicht steigt schneller als geplant), aber das Tagesziel liegt schon an der
Grenze aus Paket D (Zunehmen: Tagesbedarf; Halten/Körperumbau: Bedarf − 200 kcal). Heute zeigt die App dann
`weekly.keep` „Passt: Dein Ziel bleibt bei … kcal.“ (`Sources/Views/ProgressAreas.swift:888`). „Passt“ stimmt nicht,
denn die Waage weicht ab; ein Druck-Satz („zu viel“, „du musst“) wäre aber falsch.

## Vorschlag Texte (Du-Form, ohne Wertung, ohne Versprechen)

| Schlüssel (neu) | DE | EN |
|---|---|---|
| `gp344.weekly.heldGain` | Dein Ziel bleibt bei %1$@ kcal. Dein Gewicht steigt gerade etwas schneller als geplant. Unter deinen Tagesbedarf geht GainPlate beim Zunehmen nicht. Wenn du magst, passt du das Tempo unter „Ziel und Tempo“ an. | Your target stays at %1$@ kcal. Your weight is going up a little faster than planned. While gaining, GainPlate doesn't go below your daily need. If you like, you can adjust the pace under “Goal and pace”. |
| `gp344.weekly.heldHold` | Dein Ziel bleibt bei %1$@ kcal. Dein Gewicht steigt gerade etwas. Beim Halten bleibt dein Ziel höchstens 200 kcal unter deinem Tagesbedarf. | Your target stays at %1$@ kcal. Your weight is going up a little. While maintaining, your target stays at most 200 kcal below your daily need. |

Im Schutzfall erscheint keiner der Sätze (der Abgleich zeigt dort `.protected`). Kein Rot, kein Warn-Symbol; Symbol wie
bei „Passt“ bzw. `info.circle`.

## Änderungsliste (nach den wartenden Läufen)

1. `Sources/Z2TargetRange.swift` (`weeklyLimited`): zusätzlich melden, ob begrenzt wurde (z. B. Rückgabe
   `(target: Double, held: Bool)` oder eigene Funktion `heldAtLimit(proposed:limited:)`).
2. `Sources/WeeklyCheck.swift` (`evaluate`, Paket D): Feld `heldAtLimit: Bool` im Ergebnis (`Result`), gesetzt, wenn ein
   Senken durch die Grenze ganz entfiel (Ergebnis `.keep`).
3. `Sources/Views/ProgressAreas.swift:888`: bei `heldAtLimit` statt `weekly.keep` den Satz je Ziel
   (`Z2TargetRange.goal(of: plan)`: `.gain` → `gp344.weekly.heldGain`, `.hold` → `gp344.weekly.heldHold`).
4. Texte DE/EN in beiden `Localizable.strings`; Test: Ergebnis mit `heldAtLimit` bei Gewicht schnell steigend und Ziel am
   Bedarf, Schlüssel vorhanden in DE und EN, kein `heldAtLimit` im Schutzfall.
