# DA-0028 GainPlate: „ca.“-Regel (P3) über alle Stufe-2-Bildschirme absichern

| Feld | Inhalt |
| --- | --- |
| Ziel | Auf keinem Bildschirm der Stufe 2 steht „ca.“ mehr als einmal, auch mit Spanne (GP-0022), Strichcode-Ergebnis (GP-0036), Training (GP-0035), Wochenrückblick (GP-0040). |
| Abnahmekriterien | Test, der die Texte je Bildschirm-Zustand zusammensetzt und „ca.“/„approx.“ zählt (Vorbild `NewSurfaceWordingTests`); Verstöße als Befund und minimal beheben; DE+EN. Kern, Bezahlseite, `Estimate.swift` nicht ändern; CI grün. |
| Eingaben | `NewSurfaceWording.swift`, `Tests/NewSurfaceWordingTests.swift` (rszyxa). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 08:30 UTC |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 08:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0028`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
