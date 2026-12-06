# DA-0011 Wiederwert: Tests für Logik ohne Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Jede Logik-Datei von Wiederwert in `Apps/Wiederwert/Sources/` (ohne `View` im Namen) hat mindestens einen Test, auch die neuen Dateien aus WW-1 bis WW-8. |
| Abnahmekriterien | Liste der Dateien ohne Test im PR; nur neue Testdateien `Apps/Wiederwert/Tests/Z2Coverage*Tests.swift`; keine bestehende Datei ändern; Befunde (vermutete Fehler) nur als Liste im PR, nicht beheben. Kern (`Packages/PhotoCore`) nicht ändern. |
| Eingaben | Sammelzweig `claude/zugang2-wiederwert-nah`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:29 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/68, schon in `claude/zugang2-wiederwert-nah` zusammengeführt (6b1ae30d). Zwei neue Testdateien: `Z2CoverageModelsTests` (L10n, Models, PriceChoice) und `Z2CoverageRecipeTests` (Recipe, TaskScreenshots, SurfaceStyle, ListingHandover). Übrige Logik-Dateien hatten schon Tests; ohne Test nur @main-Einstieg und reine Oberflächen-Dateien. Nicht kompiliert (Wiederwert pausiert). Zwei Fehler gefunden → behoben in DA-Z2-0005 (PR 70). |

Angelegt von Zugang 1 am 6.12.2026 04:27 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0011`, PR in den Sammelzweig `claude/zugang2-wiederwert-nah`; nach WW-0010 nehmen, falls beide frei. Zusammenführen macht Zugang 1.

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
