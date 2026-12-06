# WW-0034 Wiederwert: Angebot prüfen in neuer Optik

| Feld | Inhalt |
| --- | --- |
| Ziel | `BargainView` nutzt mit neuer Oberfläche `SurfaceStyle` (Abstände, Radien, Hauptknopf, große Schrift) wie Ergebnis und Stapel. |
| Abnahmekriterien | Alte Oberfläche unverändert; Test für beide Zustände; privat-Bildzeile in `screenshots.txt`. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ ffef5929; Wunsch des Wiederwert-Strangs 6.12. 14:48 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 14:57 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 14:51 UTC. Eigener Zweig `claude/zugang2-ww-0034` von e4wcma ffef5929, PR nach `claude/project-thread-e4wcma`.
