# DA-0026 GainPlate: Suche-Prüfsatz nach GP-0002 neu messen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Trefferquote des Suche-Prüfsatzes (250 Begriffe) ist nach GP-0002/GP-0008 neu gemessen und mit D183 (Platz 1: 46,0 %, Top 3: 50,4 %) verglichen. |
| Abnahmekriterien | Bestehenden Prüfsatz-Test laufen lassen bzw. Messung ausgeben; Ergebnis mit Zahlen in `Apps/GainPlate/docs/suche-messung-2026-12-06.md` (vorher/nachher, größte verbleibende Lücken nach Art: Umlaut-Umschreibung, Tippfehler, Mehrzahl); keine Suchlogik ändern, nur messen und Vorschläge. Kern, Bezahlseite, `Estimate.swift` nicht ändern; CI grün. |
| Eingaben | `docs/suche-pruefsatz.json`, Test aus D183 (PR 39), rszyxa. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 09:17 UTC |
| Ergebnis | PR 124 (Basis rszyxa; nur Testausgabe + `docs/suche-messung-2026-12-06.md`, keine Suchlogik). Stand rszyxa 61b87c03, `BasicFoods.search` (alte und neue Oberfläche): Platz 1 115/250 = 46,0 %, Top 3 50,4 % – unverändert zu D183, weil GP-0002/0008 nur `GermanFoodSearch` (ohne Daten, nicht in der Oberfläche) betreffen. Mit PR 114 (GP-0044, Wegwerf-Messzweig `claude/zugang2-da-0026-mit114`): 123/250 = 49,2 % (+8), Top 3 52,0 %. Größte Lücken: Tippfehler ~21, Umlaut ae/oe/ue ~19, Mehrzahl ~11, Wortanfang ~11, Mehrwort ~9; 58 Fälle fehlen in der Datenbank (BLS, D20). Vorschläge: ae/oe/ue/ss in `BasicFoods.search` gleichsetzen (~15 Fälle), Mehrzahl-Rückfall, Tippfehler als Suchwörter, Test-Untergrenze 0,40 anheben. CI grün; Hinweis: erster Lauf rot in `StoreFlowTests` (testPricesAndTrialAreShown, testPurchaseRestoreAndExpiry) ohne Bezug, bei Wiederholung grün – wirkt unzuverlässig. |

Angelegt von Zugang 1 am 6.12.2026 08:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0026`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
