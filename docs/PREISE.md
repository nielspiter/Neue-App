# Abo-Preise je App

Stand 28.11.2026. Entscheidung Niels: Preise der Konkurrenz je Abo-Modell nehmen und etwa 10 % darunter bleiben.
Für alle Apps gilt: 7 Tage gratis testen, danach Abo. Es gibt ein Jahresabo und ein Monatsabo, kein Wochenabo.

So gerechnet: Für jede App wurde der übliche Preis der nächsten Konkurrenten genommen (Quelle: Funktionsvergleich
`docs/branche/funktionen/<App>.md`). Davon 10 % abgezogen und auf die nächste Apple-Preisstufe darunter gerundet.
Die Zahlen für das Anlegen bei Apple stehen in `scripts/asc_preise.json`.

| App | Vergleich (Monat / Jahr) | Konkurrenz-Bezug | Unser Monat | Unser Jahr |
|---|---|---|---|---|
| GainPlate | 6,99 / 34,99 € | BULKR (6,99 / 29,99–39,99), The Weight Gain App (6,99 / 35,99) | 5,99 € | 30,99 € |
| Restlos | 6,99 / 29,99 € | Crave AI (6,99 / 29,99), KI Koch (Jahr 29,99) | 5,99 € | 26,99 € |
| Wiederwert | 5,99 / 34,99 € | RKFY (4,99–6,99 / 29,99–39,99) | 4,99 € | 30,99 € |
| Formwerk | 7,99 / 44,99 € | GainFrame (6,99–8,99 / 44,99–59,99), trackBod (9,99 / 34,99–69,99) | 6,99 € | 39,99 € |
| Rotstift | – / 32,99 € | GradeUp (Jahr 21,49–44,99); Monatspreis nicht belegt, 4,99 € angenommen | 4,99 € | 28,99 € |
| Briefklar | 3,99 / 24,99 € | Brief verstanden (3,99 / 19,99), Postklar (3,99 / 24,99), PAPERWORK (4,99 / 39,99) | 3,49 € | 21,99 € |
| Kartenwert | 6,99 / 59,99 € | Collectr (7,99 / 59,99), PriceCharting (6,99 / 69,99), PokéCardex (4,99 / 49,99) | 5,99 € | 53,99 € |
| Pfotencheck | 4,99 / 39,99 € | Pet Manager (4,99 / 39,99), FellAkte Pro (3,99 / 39,99) | 4,49 € | 35,99 € |
| Handfest | 7,99 / 44,99 € | BauSmart (7,99 / 44,99), Fix AI (Jahr 44,99) | 6,99 € | 39,99 € |
| Habgut | 5,69 / 39,90 € | Retinelle (5,69 / 39,90), Under My Roof (5,99 / 39,99), Store DE 28.11. | 4,99 € | 35,99 € |

Andere Länder: Apple rechnet den deutschen Preis automatisch in passende Preise der anderen Länder um.

Offen in den Apps selbst (nicht hier): GainPlate, Restlos, Wiederwert, Rotstift und Kartenwert haben in `Recipe.swift`
noch `trialDays: 3` statt 7 und ein Wochenabo eingetragen. Verkaufsklar, Kaufradar und Möbelwert bekommen keine eigenen
Abos (aufgegangen in Wiederwert bzw. Fundwert). Welle-2-Apps folgen, sobald sie in App Store Connect angelegt sind.
