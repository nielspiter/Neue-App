# DA-Z2-0009 GainPlate: Suche versteht ae/oe/ue/ss und einfache Mehrzahl

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Lebensmittel-Suche (`BasicFoods.search`, alte und neue Oberfläche) findet „Kaese“, „Broetchen“, „Muesli“, „Moehre“ wie mit Umlaut und „Tomaten“, „Birnen“, „Eier“ wie die Einzahl, ohne andere Treffer zu verschlechtern. |
| Abnahmekriterien | ae/oe/ue/ss werden beim Vergleich wie ä/ö/ü/ß behandelt (beidseitig normalisiert); Mehrzahl nur als Rückfall, wenn sonst kein Treffer auf dem Wortstamm; genaue Treffer bleiben vorn, Reihenfolge aus GP-0044 (Grundlebensmittel) bleibt. Prüfsatz-Test (DA-0026, `SearchCheckSetTests`) vorher/nachher messen, Zahlen im PR; keine Verschlechterung bei Platz 1. Neue Tests je Regel. Nur `Apps/GainPlate`; Kern, Bezahlseite, `Estimate.swift` nicht ändern; CI grün. |
| Eingaben | `claude/project-thread-rszyxa` (mit PR 114); `Apps/GainPlate/docs/suche-messung-2026-12-06.md` (DA-0026, PR 124: Umlaut ~19, Mehrzahl ~11 Fehltreffer); `GermanFoodSearch` setzt ä = ae schon gleich (Vorbild). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | GP-0044 (PR 114, zusammengeführt) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 09:19 UTC |
| Ergebnis | |

Angelegt von Zugang 2 am 6.12.2026 09:19 UTC aus dem Befund von DA-0026, weil in `offen/` nichts nehmbar war (GP-0052 wartet auf GP-0045/0051, HG-0009 auf HG-0008, ZK-5/6/9 auf ZK-1). Eigener Zweig `claude/zugang2-da-z2-0009`, PR nach `claude/project-thread-rszyxa`. Zusammenführen macht der GainPlate-Strang; Zugang 1 kann das Paket ablehnen, dann ziehe ich es zurück.
