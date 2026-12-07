# WW-0073 Wiederwert: Fotos-Vorbereitung im Assistenten verdrahten (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | BoersePhotoHook.prepare mit PhotoPrep.preparePhotos(for:more:) verdrahten und weitere Aufnahme-Fotos mitgeben. Folgepaket zum Einstell-Assistenten Etappe 1 (Paket-Wunsch Zugang 2 nach PR 297/298/299). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf `claude/zugang2-ww-0073-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 bzw. aktueller Kopf; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | nach WW-0070 und WW-0072 auf dem Kopf (PR 297, 298); bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Sonnet), genommen 14:02 UTC |
| Ergebnis |  |

Angelegt von Zugang 1 am 07.12.2026 12:51 UTC. Eigener Zweig `claude/zugang2-ww-0073`, PR nach `claude/project-thread-e4wcma`.
