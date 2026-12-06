# GP-0118 GainPlate: Tageswertung mit Punktzahl

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Tagesübersicht zeigt wie Cal AI eine Tageswertung (Zahl 1 bis 10) mit kurzer Erklärseite, wie sie zustande kommt. Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | Wertung aus vorhandenen Werten (Kalorien, Eiweiß, Kohlenhydrate, Fett gegen Ziel), Regel in eigener Datei mit Tests; Erklärseite mit eigenen Texten; ruhige Farben, kein Rot; im Schutzfall keine Wertung (bleibt „erreicht/noch offen“ aus D220). Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. `NewDaySheet.swift`, `NewDayStatus.swift`. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Übernahme GainPlate-Strang (Gewichte bestätigen) |
| Ergebnis | Geliefert 2026-12-06 17:24 UTC: PR https://github.com/nielspiter/Neue-App/pull/220 (Kopf 7e2cca83). Stufe 2: Tageswertung 1–10 in der Tagesübersicht mit Erklärseite. Regel (NewDayScore.swift): Kalorien 40 %, Eiweiß 30 %, KH/Fett je 15 %; Anteil am Ziel zählt voll bis 115 % (Zunehmen) bzw. 105 % (sonst), darüber langsam sinkend, nie unter die Hälfte; ohne Plan/Einträge/Kalorien- oder Eiweißziel keine Zahl. Nicht im Schutzfall und nicht zahlenarm. 12 Tests. CI „App bauen (GainPlate)“ grün, 1717 Tests, 0 Fehler (nachgeprüft). Zu entscheiden (Strang/Niels): Gewichte und Grenzen hat der Helfer gesetzt; morgens niedrige Zahl kann Druck machen. |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
