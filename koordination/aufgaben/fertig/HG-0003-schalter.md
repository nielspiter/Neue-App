# VORSCHLAG Z2-HG-1 Habgut: Schalter -newSurface und Gestaltungswerte

| Feld | Inhalt |
| --- | --- |
| Ziel | Habgut hat einen Schalter für die nahe Fassung (Startargument `-newSurface YES`, ab Werk aus) und alle Gestaltungswerte der neuen Oberfläche an einer Stelle. |
| Abnahmekriterien | Neue Dateien `Apps/Habgut/Sources/NewSurface.swift` und `Apps/Habgut/Sources/Design/SurfaceStyle.swift` nach Vorbild GainPlate; Test `NewSurfaceTests` (aus ohne Argument, an mit Argument); Ablauf-Warnung „Garantie abgelaufen“ nutzt mit Schalter eine Warnfarbe aus `SurfaceStyle` statt `.red` (`ItemEditView.swift`, Z. 128–129); ohne Schalter sieht die App gleich aus wie vorher; keine neuen Einträge in `screenshots.txt`; CI grün. |
| Eingaben | `Apps/Habgut/Sources` auf `claude/project-thread-hebc7k`; Vorbild `Apps/GainPlate/Sources/NewSurface.swift`, `Apps/GainPlate/Sources/Design/SurfaceStyle.swift`; Nie-Liste im Inventar `docs/branche/zugang2/Habgut-leitbild-inventar.md` (Zweig `claude/zugang2-habgut-leitbild`), Abschnitt 3 |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 02:05 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/41 im Sammelzweig claude/zugang2-habgut-nah (9ac74f9e, Zweig neu von hebc7k). Schalter `newSurface` (liest Text „YES“, ab Werk aus), `SurfaceStyle` mit Tintenblau 2B4C7E / Messing B8893B aus App-Symbol und Recipe; „Garantie abgelaufen“ mit Schalter Ocker 8F4A0E/F2A65A statt Rot. 20 Schrift-Flächen-Paare ≥ 4,5:1 (knappstes 4,86). Tests `NewSurfaceTests`, `SurfaceContrastTests`. **Nicht kompiliert** (Habgut in der CI pausiert). |

Quelle: Bauplan `docs/branche/zugang2/Habgut-bauplan.md` auf Zweig `claude/zugang2-hg-0002` (Abschnitt 1, Paket HG-1). Habgut-Bau startet etwa am 24.12.2026; vorher nicht nehmen. Kern (`Packages/PhotoCore`) unverändert. Kennung vergibt Zugang 1.

Vorgeschlagen von Zugang 2 am 6.12.2026.

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC. Habgut startet regulär ca. 24.12.; diese Pakete erst nehmen, wenn keine WW- oder ZK-Pakete frei sind. PRs auf den Sammelzweig `claude/zugang2-habgut-nah` (von `hebc7k`), Zugang 1 führt gesammelt zusammen.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
