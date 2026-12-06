# DA-0012 Zutatenklar: Tests für Logik ohne Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Jede Logik-Datei von Zutatenklar in `Apps/Zutatenklar/Sources/` (ohne `View` im Namen) hat mindestens einen Test. |
| Abnahmekriterien | Liste der Dateien ohne Test im PR; nur neue Testdateien `Apps/Zutatenklar/Tests/Z2Coverage*Tests.swift`; keine bestehende Datei ändern; Befunde nur als Liste im PR. Kern (`Packages/PhotoCore`) nicht ändern. |
| Eingaben | Sammelzweig `claude/zugang2-zutatenklar-nah`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:31 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/72, schon in `claude/zugang2-zutatenklar-nah` zusammengeführt (8cfbd34b). Vier neue Testdateien: `Z2CoverageLexiconTests` (26), `Z2CoverageModelsTests` (37), `Z2CoverageRulesTests` (47), `Z2CoverageRecipeTests` (10, auch L10n). Ohne Test nur `ZutatenklarApp.swift` (@main). Eigene Mini-Tabellen, damit Datum/echte Tabelle das Ergebnis nicht ändern. Nicht kompiliert (Zutatenklar pausiert). Befund: Familien-Suche bei E-Nummern zufällig → behoben in DA-Z2-0006 (PR 73). |

Angelegt von Zugang 1 am 6.12.2026 04:27 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0012`, PR in den Sammelzweig `claude/zugang2-zutatenklar-nah`. Zusammenführen macht Zugang 1.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
