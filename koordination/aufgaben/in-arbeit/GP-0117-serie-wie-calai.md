# GP-0117 GainPlate: Serie und Abzeichen wie Cal AI

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Serie (aufeinanderfolgende Tage mit Eintrag) ist wie bei Cal AI sichtbar: kleiner Zähler auf „Heute“, Serie- und Abzeichen-Blatt auf Fortschritt. Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | Zähler mit Symbol oben auf Heute, Antippen öffnet Blatt mit Woche und Abzeichen (`Achievements.swift`, `Streaks` vorhanden); KEIN Kauf von „Serie retten“ und kein Druck: ein verpasster Tag wird freundlich überbrückt; im Schutzfall ganz aus; „Tage mit Einträgen“ (D196) bleibt zusätzlich. Ersetzt die offene Fragebogen-Frage „Serien“ (Niels 6.12.: alles wie Cal AI). Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. `NewProgressSummary.showsStreaks`, `DaysWithEntries.swift`. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 16:58 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
