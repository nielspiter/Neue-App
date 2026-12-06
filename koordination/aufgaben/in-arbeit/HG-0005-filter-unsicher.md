# VORSCHLAG Z2-HG-3 Habgut: Filter „unsicher geschätzt“

| Feld | Inhalt |
| --- | --- |
| Ziel | In der Filter-Auswahl der Räume gibt es mit Schalter eine Liste aller Einträge mit unsicherer KI-Schätzung. |
| Abnahmekriterien | Neuer Fall in `ItemFilter` (`Apps/Habgut/Sources/Search.swift`), passend zu `Item.isUnsureEstimate` (`Valuation.swift`, Z. 147); Menüeintrag nur mit Schalter sichtbar; Test `testSearchAndFilters` um den neuen Fall ergänzt (bestätigter Eintrag fällt heraus); Texte DE + EN; CI grün. |
| Eingaben | `Apps/Habgut/Sources/Search.swift`, `Apps/Habgut/Sources/Views/RoomsView.swift`, `Apps/Habgut/Tests/HabgutTests.swift`, Sprachdateien (hebc7k) |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | HG-1; nicht gleichzeitig mit HG-2 (gleiche Datei `RoomsView.swift`) |
| Bearbeiter und Prüfer | Zugang 2, seit 6.12.2026 02:30 UTC |
| Ergebnis | |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-3; Tabelle Zeile H12). Habgut-Bau startet etwa am 24.12.2026; vorher nicht nehmen. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.
