# GP-0116 GainPlate: Schritte- und Verbrannt-Karte, verbrannte Kalorien zum Ziel

| Feld | Inhalt |
| --- | --- |
| Ziel | Auf „Heute“ gibt es wie bei Cal AI eine Karte „Schritte“ und eine Karte „verbrannte Kalorien“ aus Apple Health, und im Fragebogen die Frage, ob verbrannte Kalorien zum Tagesziel zählen (Inventar Nr. 23). Anlass: Auftrag Niels 6.12.2026 ~16:25 UTC: GainPlate soll **alle** Funktionen von Cal AI haben (100 %), ausgenommen nur, was eine zentrale Speicherung braucht (Konto, Empfehlungsprogramm, Freunde). Test und Lückenliste: `Apps/GainPlate/docs/calai-test-2026-12-06.md` (cznay1). |
| Abnahmekriterien | Schritte und aktive Kalorien nur lesen (HealthKit, nur auf dem iPhone); Karten auf der dritten Wischseite; ohne Health-Freigabe Karte mit Knopf zur Freigabe (D65); Fragebogen-Seite „Verbrannte Kalorien zum Tagesziel?“ (D47, vorbereitet) einschalten, Standard „Nein“; bei „Ja“ wächst das Tagesziel um die verbrannten Kalorien mit Obergrenze; im Schutzfall keine Zielerhöhung; `DataStatements`/APP.md Datenblatt prüfen (Health-Daten bleiben auf dem Gerät). Nur neue Oberfläche, Stufe 2 über `SurfaceStyle.isStage2(defaults:)`. Schutzfall beachten (`ProtectionGate`). Eigene Texte DE+EN, keine wörtlichen Cal-AI-Texte, keine erfundenen Zahlen. Tests. Bildpaare privat. |
| Eingaben | Zweig `claude/project-thread-rszyxa`, nur `Apps/GainPlate/`. Kern (`Packages/PhotoCore`), Bezahlseite und `Estimate.swift` nicht ändern; braucht es den Kern, nur Vorschlag in `docs/abstimmung/an-ersten-zugang.md`. Erledigt D7 und D47 aus `AUFGABEN.md` (warteten auf Niels; mit dem Auftrag vom 6.12. beantwortet). |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 17:04 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 (Koordinator) am 2026-12-06 16:23 UTC. Pull Request nach `claude/project-thread-rszyxa`, Zusammenführen durch den GainPlate-Strang.
