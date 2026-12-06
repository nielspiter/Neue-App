# VORSCHLAG Z2-HG-6 Habgut: englische Texte aus der Prüfung übernehmen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die übrigen 36 Vorschläge der EN-Prüfung (PR 22) sind in den englischen Texten von Habgut umgesetzt oder begründet abgelehnt. |
| Abnahmekriterien | Änderungen in `Apps/Habgut/Resources/en.lproj/Localizable.strings` je Zeile der Prüfungstabelle (außer `profile.lock.unavailable`, das ist HG-5); bei `series.nocamera` auch DE geprüft; Mehrzahl bei `search.count` ohne „1 results“; kurze Liste abgelehnter Vorschläge mit Grund im PR; `scripts/check_strings.py` grün; CI grün. |
| Eingaben | `Apps/Habgut/docs/en-pruefung-2026-12-05.md` (Zweig `claude/zugang2-hg-0001`, PR 22); Sprachdateien unter `Apps/Habgut/Resources/` (hebc7k) |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | HG-5 (gleiche Datei); PR 22 zusammengeführt |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 09:04 UTC (keine WW-/ZK-Pakete frei; ZK-5/6/9 warten auf ZK-1) |
| Ergebnis | |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-6; Tabelle Zeile H26). Habgut-Bau startet etwa am 24.12.2026; vorher nicht nehmen. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.
