# GP-0120 GainPlate: restliche Einstiegs-Seiten (Woher, Sprache, Bewertung)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die restlichen Einstiegs-Seiten wie bei Cal AI: „Woher kennst du uns?“, Sprache beim Start, Bitte um Bewertung nach dem fertigen Plan. Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | „Woher kennst du uns?“ als Auswahl (Antwort bleibt auf dem iPhone, wird nie gesendet); Seite „Sprache“ mit Knopf zu den iPhone-Einstellungen der App (wie D269) direkt nach dem Willkommen; nach dem fertigen Plan einmal die Bewertungs-Bitte von Apple über den vorhandenen Weg in `CoreServices` auslösen (nur wenn der Kern das ohne Änderung erlaubt, sonst Vorschlag); Rücksetzen mit „Fragen neu beantworten“. Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Nicht doppelt zu GP-0114 (dort: andere Apps, Hindernisse, Mut-Seite, Health im Einstieg) – andere Fragen, gleiche Datei: erst nach GP-0114 nehmen. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | GP-0114 |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 20:14 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
