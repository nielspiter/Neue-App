# WW-0052 Wiederwert: Schutz-Test für .new-Schlüssel

| Feld | Inhalt |
| --- | --- |
| Ziel | Ein Test findet alle Schlüssel mit Endung `.new` und prüft, dass es sie in DE und EN gibt und dass ihr Grundschlüssel unverändert weiter existiert (alte Oberfläche bleibt gleich). |
| Abnahmekriterien | Test grün; keine Texte geändert. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f86cabd9; Wunsch des Wiederwert-Strangs 6.12. 20:50 UTC. |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 21:16 UTC: PR https://github.com/nielspiter/Neue-App/pull/247 (nur Tests/WW0052NewKeysTests.swift). Findet 14 .new-Schlüssel, je DE+EN vorhanden, Grundschlüssel DE+EN vorhanden. Lauf claude/zugang2-ww-0052-lauf (nur aktive_apps.txt, nachgeprüft): grün, 343 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 20:52 UTC. Eigener Zweig `claude/zugang2-ww-0052` von e4wcma f86cabd9, PR nach `claude/project-thread-e4wcma`.
