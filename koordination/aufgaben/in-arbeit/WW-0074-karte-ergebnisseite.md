# WW-0074 Wiederwert: Karte „Bei den Börsen einstellen“ auf der Ergebnisseite (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Karte „Bei den Börsen einstellen“ auch auf der Ergebnisseite direkt nach dem Foto zeigen. Folgepaket zum Einstell-Assistenten Etappe 1 (Paket-Wunsch Zugang 2 nach PR 297/298/299). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf `claude/zugang2-ww-0074-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 bzw. aktueller Kopf; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | nach WW-0070 auf dem Kopf (PR 297); bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Sonnet), genommen 14:32 UTC |
| Ergebnis |  |

Angelegt von Zugang 1 am 07.12.2026 12:51 UTC. Eigener Zweig `claude/zugang2-ww-0074`, PR nach `claude/project-thread-e4wcma`.
