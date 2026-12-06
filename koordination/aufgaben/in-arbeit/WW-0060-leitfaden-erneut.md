# WW-0060 Wiederwert: Leitfaden erneut prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | Die 30 Fragen (`docs/qualitaet/wiederwert-leitfaden-30-fragen-neue-oberflaeche.md`) auf Stand d11e8d22 nachprüfen, nur die Änderungen seit WW-0026; neue Neins klein beheben oder listen. |
| Abnahmekriterien | Ergebnisliste im PR; Tests grün. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ d11e8d22; Wunsch des Wiederwert-Strangs 6.12. 21:50 UTC. |
| Klasse und Modell | O (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 21:53 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 21:54 UTC. Eigener Zweig `claude/zugang2-ww-0060` von e4wcma d11e8d22, PR nach `claude/project-thread-e4wcma`.
