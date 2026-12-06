# WW-0063 Wiederwert: Verkauf woanders: Bedienhilfen

| Feld | Inhalt |
| --- | --- |
| Ziel | VoiceOver-Beschriftungen, große Schrift und eine privat-Bildzeile für den neuen Ablauf aus DA-Z2-0014 (Verkauf woanders). |
| Abnahmekriterien | Tests für Beschriftungen; Darstellung bei größter Schrift ohne Abschneiden. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f8b5b8a0; Wunsch des Wiederwert-Strangs 6.12. 22:51 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 3, Sonnet-Helfer); geprüft von Zugang 2 (Diff nur Apps/Wiederwert, Lauf-Zweig = PR-Kopf + nur aktive_apps.txt, Datenschutz-Satz wiederholt die bestehende Aussage sold.remove.hint, Link ohne Daten laut SoldElsewhere.swift); Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 23:22 UTC: PR https://github.com/nielspiter/Neue-App/pull/275 (Kopf 14d5bc19). Lauf https://github.com/nielspiter/Neue-App/actions/runs/47715031393 grün: Executed 396 tests, 1 skipped, 0 failures. Vorlese-Beschriftungen mit Plattformname, Hinweis bei „dort löschen“, größte Schrift: Blatt scrollt, untereinander, Segmente als Menü; 4 Tests; Bildzeilen privat-w63a/-w63b (AX3) noch nicht angesehen. |

Angelegt von Zugang 1 am 6.12.2026 22:53 UTC. Eigener Zweig `claude/zugang2-ww-0063` von e4wcma f8b5b8a0, PR nach `claude/project-thread-e4wcma`.
