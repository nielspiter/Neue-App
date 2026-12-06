# WW-0046 Wiederwert: Preis nicht übersehen (Liste Nr. 5)

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit neuer Oberfläche führt der feste Knopf „Inserat ohne Preis teilen“ zuerst zum Preis-Schritt, wenn der noch nicht gesehen wurde; erst danach teilt er. |
| Abnahmekriterien | Test für gesehen/nicht gesehen; der Weg ohne Preis bleibt möglich. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ fac613b7; Liste in PR 212 (WW-0044); Wunsch des Wiederwert-Strangs 6.12. 16:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 17:27 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 16:55 UTC. Eigener Zweig `claude/zugang2-ww-0046` von e4wcma fac613b7, PR nach `claude/project-thread-e4wcma`.
