# ZK-0001 Zutatenklar: Teilwort-Treffer im Lexikon beheben

| Feld | Inhalt |
| --- | --- |
| Ziel | „Tomatenfruchtfleisch“ löst nicht mehr „Fleisch“ aus, „Weingeistessig“ nicht mehr „Ethanol“; E492 steht im Lexikon. |
| Abnahmekriterien | Tests mit den Fällen 8076809513692 (Barilla Napoletana) und 87157277 (Heinz Ketchup) aus `qa/testfotos/zutatenklar-zutaten.json` (PR 17) grün; bestehende Lexikon-Tests grün. |
| Eingaben | `Apps/Zutatenklar/Sources/Lexicon.swift`, `Rules.swift`, `Lexicon.json` (hebc7k); Fund aus A-2026-12-05-15. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | A-2026-12-05-15 (PR 17) zusammengeführt (Zutatenklar vorgezogen 6.12.; PR auf Sammelzweig `claude/zugang2-zutatenklar-nah`) |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 03:25 UTC |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 5.12.2026. Zutatenklar ist bis ca. 9.12. pausiert; Paket danach.
Angenommen von Zugang 1 am 5.12.2026 23:20 UTC.
