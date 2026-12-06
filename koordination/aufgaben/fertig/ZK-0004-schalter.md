# ZK-1 Zutatenklar: Schalter neue Oberfläche und Gestaltungswerte

| Feld | Inhalt |
| --- | --- |
| Ziel | Zutatenklar hat einen Schalter für die neue Oberfläche (Startargument `-newSurface YES`, ab Werk aus) und alle Gestaltungswerte (Farben, Eckenradius, Knopfform, Kartenstil, Abstände) an einer Stelle im App-Ordner. |
| Abnahmekriterien | Neue Dateien `Apps/Zutatenklar/Sources/NewSurface.swift` und `Sources/Design/SurfaceStyle.swift`; Test `NewSurfaceTests` (aus ohne Argument, an mit `-newSurface YES`) grün; ohne Schalter sieht die App unverändert aus; `PhotoCore` unverändert; CI grün. |
| Eingaben | Vorbild `Apps/GainPlate/Sources/NewSurface.swift` (hebc7k `6847b757`); `Apps/Zutatenklar/Sources/Recipe.swift`, `project.yml`; Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | Zutatenklar-Pause bis ca. 9.12.; ZK-0001 zuerst (nicht dieselben Dateien, aber gleiche App). |
| Bearbeiter und Prüfer | geliefert und von Zugang 2 in `claude/zugang2-zutatenklar-nah` zusammengeführt (a6ea5f3e). Zugang 2 (Sonnet-Helfer), geprüft von Zugang 2 (Opus), 6.12.2026 11:05 UTC |
| Ergebnis | PR 153 (zusammengeführt in zutatenklar-nah, a6ea5f3e). Neu: `Apps/Zutatenklar/Sources/NewSurface.swift` (Schlüssel `newSurface`, ab Werk aus, `isOn(defaults:fallback:)` kennt den Ab-Werk-Wert, Startargument `-newSurface YES`), `Sources/Design/SurfaceStyle.swift` (Tintenblau, Bernstein, Knopfform rounded 14 aus Recipe.swift; Ampelfarben aus `Verdict.color`; als Vorschlag: Systemgrau-Flächen, Kartenradius 20, Knopfhöhe 52, Abstände 4/8/16/24/32; Bausteine surfaceCard, Surface*ButtonStyle, noch unbenutzt), Test `NewSurfaceTests` (4). Keine Ansicht geändert, PhotoCore unverändert. Lauf `claude/zugang2-zk-0004-lauf` (Eltern genau 377c5603): https://github.com/nielspiter/Neue-App/actions/runs/47639915976 grün, 157 Tests, 0 Fehler. Offen: Kartenradius/Abstände sind Vorschläge – vor ZK-2 ansehen; Kontrast nicht per Test geprüft. |

Vorgeschlagen von Zugang 2 am 6.12.2026. Passt für beide Leitbilder (TagHalal oder CodeCheck).

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
