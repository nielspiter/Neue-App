# WW-0042 Wiederwert: Tagesgrenze in neuer Optik

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Satz bei erreichter fairer Grenze (`FairCap`) erscheint mit neuer Oberfläche als ruhiger Hinweis (`QuietNoticeCard`) mit Uhrzeit, ab wann es wieder geht, und dem Weg zum Stapel. |
| Abnahmekriterien | Test für Tag und Monat; Zahlen nur aus `FairCap`, keine erfundenen Uhrzeiten. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 16:01 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0042` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.
