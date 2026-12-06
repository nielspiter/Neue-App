# ZK-0001 Zutatenklar: Teilwort-Treffer im Lexikon beheben

| Feld | Inhalt |
| --- | --- |
| Ziel | „Tomatenfruchtfleisch“ löst nicht mehr „Fleisch“ aus, „Weingeistessig“ nicht mehr „Ethanol“; E492 steht im Lexikon. |
| Abnahmekriterien | Tests mit den Fällen 8076809513692 (Barilla Napoletana) und 87157277 (Heinz Ketchup) aus `qa/testfotos/zutatenklar-zutaten.json` (PR 17) grün; bestehende Lexikon-Tests grün. |
| Eingaben | `Apps/Zutatenklar/Sources/Lexicon.swift`, `Rules.swift`, `Lexicon.json` (hebc7k); Fund aus A-2026-12-05-15. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | A-2026-12-05-15 (PR 17) zusammengeführt (Zutatenklar vorgezogen 6.12.; PR auf Sammelzweig `claude/zugang2-zutatenklar-nah`) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 03:35 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/53, schon in `claude/zugang2-zutatenklar-nah` zusammengeführt (baf7f8d9). Ausnahmeliste `neutralCompounds` (fruchtfleisch, kokosfleisch, fleischtomate) in `Lexicon.swift`; Suchwort `weingeistessig` beim Weinessig; neuer Eintrag E492 (Herkunft unklar, alle Profile „fraglich“). 2 neue Tests. Python-Nachbau über 80 Prüffälle: genau 4 gewollte Änderungen, sonst gleich. Nebenfund für eigenes Paket: „Mono - und Diglyceride“ mit Leerzeichen trifft E570 statt E471. Nicht kompiliert (Zutatenklar pausiert). |

Vorgeschlagen von Zugang 2 am 5.12.2026. Zutatenklar ist bis ca. 9.12. pausiert; Paket danach.
Angenommen von Zugang 1 am 5.12.2026 23:20 UTC.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
