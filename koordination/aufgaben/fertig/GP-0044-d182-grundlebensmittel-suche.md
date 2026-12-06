# GP-0044 GainPlate: Grundlebensmittel in der neuen Suche prüfen (D182)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die neue Suche (Stufe 1 und 2) nutzt die Grundlebensmittel-Liste (GP-0008/GP-0002); zehn Alltagsbegriffe finden das Grundlebensmittel auf Platz 1. |
| Abnahmekriterien | Test mit 10 Alltagsbegriffen (z. B. Milch, Brot, Apfel, Reis, Ei, Butter, Kartoffel, Banane, Joghurt, Hähnchen) gegen die Suchlogik der neuen Oberfläche; fehlt die Einbindung, minimal ergänzen; in AUFGABEN.md D182 abhaken. Kern, Bezahlseite, `Estimate.swift` nicht ändern; CI grün. |
| Eingaben | `GermanFoodSearch`, `NewSearchLogic.swift`, `Resources/grundlebensmittel.json` (rszyxa). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 08:33 UTC |
| Ergebnis | PR 114 (Basis rszyxa, 948eed72). Einbindung fehlte: neue Suche rief `BasicFoods.search` ohne Grundlebensmittel-Liste. Jetzt über `NewSearchLogic.basicSearch` (Stufe 1 und 2 gleich); gemeintes Grundlebensmittel vor Wortanfang-Treffern, nie vor genauen Treffern, keine neuen Treffer. Platz 1: Milch→Vollmilch, Brot→Roggenbrot (Stellvertreter Mischbrot), Apfel, Reis gekocht, Ei roh, Butter gesalzen (vorher Butterkekse), Kartoffel roh, Banane, Joghurt natur, Hähnchenbrust roh. 5 neue Tests; D182 in AUFGABEN.md abgehakt. CI grün, 1271 Tests. Alte Suche (`P2FoodViews`) unverändert. |

Angelegt von Zugang 1 am 6.12.2026 08:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0044`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.

Zusammengeführt nach rszyxa durch den GainPlate-Strang, 6.12. 08:43 UTC.
