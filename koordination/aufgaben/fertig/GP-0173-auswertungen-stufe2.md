# GP-0173 GainPlate: Weitere Auswertungen auf „Fortschritt“ der Stufe 2

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Bereiche „Verbrauch und Bilanz“, „Alltag“ (Wasser, Schritte, Gewohnheiten), „Rückblick“ (Zeitraum, Jahresrückblick) und „Weg und Abzeichen“ der alten Fortschritt-Seite hatten in der neuen Oberfläche keinen Weg (D29 teilweise, Regel „keine Funktion fällt weg“). Stufe 2: ruhige Liste „Weitere Auswertungen“ unten auf „Fortschritt“, öffnet die vorhandenen Bereiche. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; gleiche Bereiche wie `ProgressArea.groups(for:)` ohne „Körper“ (eigene Karte GP-0171); im Schutzfall ohne Verbrauch; keine neuen Texte; Werte nur aus `SurfaceStyle`. |
| Eingaben | `Sources/Views/NewProgressView.swift`, `Sources/TodayStructure.swift` (`ProgressArea`), `Sources/Views/ProgressAreas.swift`, rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine (verträgt sich mit GP-0171) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 07.12.2026 23:20 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 07.12. 23:29 UTC; PR https://github.com/nielspiter/Neue-App/pull/311 (Zweig `claude/gp-0173-auswertungen`), 4 Tests `Z2Gp0173MoreAreasTests`; CI grün (2065 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 07.12.2026 (Abgleich alte/neue Fortschritt-Seite). Zweig `claude/gp-0173-auswertungen`.
