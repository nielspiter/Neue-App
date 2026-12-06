# VORSCHLAG Z2-HG-3 Habgut: Filter „unsicher geschätzt“

| Feld | Inhalt |
| --- | --- |
| Ziel | In der Filter-Auswahl der Räume gibt es mit Schalter eine Liste aller Einträge mit unsicherer KI-Schätzung. |
| Abnahmekriterien | Neuer Fall in `ItemFilter` (`Apps/Habgut/Sources/Search.swift`), passend zu `Item.isUnsureEstimate` (`Valuation.swift`, Z. 147); Menüeintrag nur mit Schalter sichtbar; Test `testSearchAndFilters` um den neuen Fall ergänzt (bestätigter Eintrag fällt heraus); Texte DE + EN; CI grün. |
| Eingaben | `Apps/Habgut/Sources/Search.swift`, `Apps/Habgut/Sources/Views/RoomsView.swift`, `Apps/Habgut/Tests/HabgutTests.swift`, Sprachdateien (hebc7k) |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | HG-1; nicht gleichzeitig mit HG-2 (gleiche Datei `RoomsView.swift`) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 02:30 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/45 im Sammelzweig claude/zugang2-habgut-nah (61245581). Neuer Fall `ItemFilter.unsure` („Unsicher geschätzt“ / „Estimated with low certainty“), Menü über `ItemFilter.menuCases()` – ohne Schalter genau die alten 5 Fälle. Test `testSearchAndFilters` ergänzt (bestätigte Vase fällt heraus). **Nicht kompiliert** (Habgut in der CI pausiert). |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-3; Tabelle Zeile H12). Habgut-Bau startet etwa am 24.12.2026; vorher nicht nehmen. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
