# ZK-1 Zutatenklar: Schalter neue Oberfläche und Gestaltungswerte

| Feld | Inhalt |
| --- | --- |
| Ziel | Zutatenklar hat einen Schalter für die neue Oberfläche (Startargument `-newSurface YES`, ab Werk aus) und alle Gestaltungswerte (Farben, Eckenradius, Knopfform, Kartenstil, Abstände) an einer Stelle im App-Ordner. |
| Abnahmekriterien | Neue Dateien `Apps/Zutatenklar/Sources/NewSurface.swift` und `Sources/Design/SurfaceStyle.swift`; Test `NewSurfaceTests` (aus ohne Argument, an mit `-newSurface YES`) grün; ohne Schalter sieht die App unverändert aus; `PhotoCore` unverändert; CI grün. |
| Eingaben | Vorbild `Apps/GainPlate/Sources/NewSurface.swift` (hebc7k `6847b757`); `Apps/Zutatenklar/Sources/Recipe.swift`, `project.yml`; Plan `docs/branche/zugang2/Zutatenklar-bauplan.md` (PR ZK-0003). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | Zutatenklar-Pause bis ca. 9.12.; ZK-0001 zuerst (nicht dieselben Dateien, aber gleiche App). |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, 6.12. 10:43 UTC), Prüfung und Zusammenführen in zutatenklar-nah durch Zugang 2 (Opus) |
| Ergebnis | |

Vorgeschlagen von Zugang 2 am 6.12.2026. Passt für beide Leitbilder (TagHalal oder CodeCheck).

Angenommen von Zugang 1 am 6.12.2026 01:20 UTC (Zutatenklar vorgezogen, Inhaber 5.12. 16:25). PRs bis Mi 9.12. 11:00 Wien auf den Sammelzweig `claude/zugang2-zutatenklar-nah` (Zugang 2 legt ihn von `hebc7k` an und führt dort selbst zusammen); danach führt Zugang 1 gesammelt nach `hebc7k`. Reihenfolge: nach den offenen WW-Paketen.
