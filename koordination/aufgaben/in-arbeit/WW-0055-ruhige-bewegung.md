# WW-0055 Wiederwert: Ruhige Bewegung

| Feld | Inhalt |
| --- | --- |
| Ziel | Übergänge der neuen Oberfläche (Vorschau, Seite nach der Übergabe, Filter) achten auf „Bewegung reduzieren“, über eine kleine Hilfsfunktion. |
| Abnahmekriterien | Test für beide Fälle. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f86cabd9; Wunsch des Wiederwert-Strangs 6.12. 20:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 21:16 UTC: PR https://github.com/nielspiter/Neue-App/pull/251. WWMotion (bei Bewegung reduzieren + neue Oberfläche keine Animation, sonst wie bisher); umgestellt: StackFilterBar, StackView (Saison-Hinweis), SellPlanView (4 Stellen), ItemResultView (Sprung zum Preis); ListingPreviewSheet/AfterSharePage hatten keine; Tests inkl. Quelltext-Test. Lauf claude/zugang2-ww-0055-lauf (4c01410e, nur aktive_apps.txt, nachgeprüft): grün, 346 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 20:52 UTC. Eigener Zweig `claude/zugang2-ww-0055` von e4wcma f86cabd9, PR nach `claude/project-thread-e4wcma`.
