# GP-0119 GainPlate: Essensvorschläge auf der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Auf „Heute“ der neuen Oberfläche erscheinen wie bei Cal AI Essensvorschläge passend zu dem, was heute noch fehlt. Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | `TodayIdeas` (bisher nur alte Oberfläche) als Karte unter der Eintragsliste; höchstens zwei Vorschläge, zuerst eigene Speisen; „Heute nicht“ und Pause wie bisher; im Schutzfall nie (`Protection.allowsFoodSuggestions`); Antippen trägt mit Mengen-Blatt ein. Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. `TodayIdeas.swift`, `TodayNextStepCard.swift` als Vorlage. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 16:50 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
