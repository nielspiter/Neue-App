# DA-0028 GainPlate: „ca.“-Regel (P3) über alle Stufe-2-Bildschirme absichern

| Feld | Inhalt |
| --- | --- |
| Ziel | Auf keinem Bildschirm der Stufe 2 steht „ca.“ mehr als einmal, auch mit Spanne (GP-0022), Strichcode-Ergebnis (GP-0036), Training (GP-0035), Wochenrückblick (GP-0040). |
| Abnahmekriterien | Test, der die Texte je Bildschirm-Zustand zusammensetzt und „ca.“/„approx.“ zählt (Vorbild `NewSurfaceWordingTests`); Verstöße als Befund und minimal beheben; DE+EN. Kern, Bezahlseite, `Estimate.swift` nicht ändern; CI grün. |
| Eingaben | `NewSurfaceWording.swift`, `Tests/NewSurfaceWordingTests.swift` (rszyxa). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 08:45 UTC |
| Ergebnis | PR 121 (Basis rszyxa, 9c4fe047). Neuer Test `Z2Da0028ApproxRuleTests` (7 Tests) setzt Texte je Bildschirm-Zustand aus echten Schlüsseln DE+EN zusammen und zählt mit `NewSurfaceWording.approxCount`: Foto-Ergebnis (mit/ohne Spanne GP-0022), nach dem Eintragen, Strichcode (GP-0036), Training (GP-0035), Wochenrückblick (GP-0040). Ein Verstoß: Foto-Ergebnis nach dem Eintragen zeigte in Stufe 2 zweimal „ca.“ (Statuszeile + Beleg) → Statuszeile zeigt in Stufe 2 nur den Platz, Beleg behält „ca.“; Stufe 1 unverändert; keine Textänderung. CI grün, 1319 Tests. Offen: GP-0038 (PR 106) und DA-0025 (PR 111) erst nach Zusammenführen prüfbar; „≈“ (Wochenrückblick) zählt wie bisher nicht als „ca.“ – Frage an GainPlate-Strang, ob das so gewollt ist. |

Angelegt von Zugang 1 am 6.12.2026 08:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0028`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
