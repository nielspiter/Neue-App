# GP-0114 GainPlate: fehlende Einstiegs-Seiten wie bei Cal AI (ohne Kern-Änderung)

| Feld | Inhalt |
| --- | --- |
| Ziel | Der erste Start von GainPlate (neue Oberfläche) hat die Seiten, die Cal AI zeigt und uns fehlen, soweit das App-Rezept sie ohne Kern-Änderung kann. Anlass: Niels 6.12.2026 („die allerersten Bildschirme und das ganze Prozedere fehlen“), Test `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1), Bereich „Erster Start“ nur 56 %. |
| Abnahmekriterien | In `Apps/GainPlate/Sources/NewQuestionnaire.swift` neue Seiten mit vorhandenen Fragearten des Kerns (`.choice`, `.multiChoice`, `.info`, `.showcase`): (1) „Hast du schon andere Kalorien-Apps benutzt?“ (ja/nein), (2) „Was hat dich bisher abgehalten?“ (Mehrfachwahl: keine Zeit, zu kompliziert, Appetit fehlt, weiß nicht was essen, keine Ergebnisse), (3) eine Motivations-Seite nach dem Ziel (eigene Texte, KEINE erfundenen Zahlen oder Studien, kein Versprechen), (4) eine Seite „Apple Health verbinden“ mit „Später“ vor der Mitteilungs-Frage, nur wenn Health verfügbar ist. Antworten bleiben auf dem iPhone und ändern den Plan nicht; (2) darf auf Heute einen passenden Tipp auswählen (nur lokal). „Fragen neu beantworten“ und „Alles löschen“ setzen die neuen Antworten mit zurück. Texte DE+EN (`scripts/check_strings.py`). Tests: Reihenfolge, Sichtbarkeit, Rücksetzen, Plan unverändert. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`; `NewQuestionnaire.swift`, `Resources/*/Localizable.strings`, Tests unter `Apps/GainPlate/Tests/`. Kern (`Packages/PhotoCore`) NICHT ändern. Nicht Teil dieses Pakets: Anmelden/Konto, „Woher kennst du uns?“, Empfehlungscode (Entscheidung Niels offen), Frage „verbrannte Kalorien zum Ziel“ (D47). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 16:12 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 (Koordinator) am 6.12.2026. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
