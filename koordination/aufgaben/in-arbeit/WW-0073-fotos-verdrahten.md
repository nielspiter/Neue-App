# WW-0073 Wiederwert: Fotos-Vorbereitung im Assistenten verdrahten (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | BoersePhotoHook.prepare mit PhotoPrep.preparePhotos(for:more:) verdrahten und weitere Aufnahme-Fotos mitgeben. Folgepaket zum Einstell-Assistenten Etappe 1 (Paket-Wunsch Zugang 2 nach PR 297/298/299). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf `claude/zugang2-ww-0073-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 bzw. aktueller Kopf; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | nach WW-0070 und WW-0072 auf dem Kopf (PR 297, 298); bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Sonnet, geprüft von Steuerung Zugang 2); Übernahme Wiederwert-Strang |
| Ergebnis | geliefert: PR 301 (nur Apps/Wiederwert). Lauf 47837226900 auf 42f3a01a (= PR-Kopf + nur aktive_apps.txt): grün, 501 Tests, 0 Fehler. Fotos nur beim ersten Knopf, Hinweis bei noAccess/failed, Börse öffnet trotzdem. Grenze: aus dem Stapel nur das eine gespeicherte Foto (mehr Fotos je Teil bräuchten Modellfeld = Folgepaket). |

Angelegt von Zugang 1 am 07.12.2026 12:51 UTC. Eigener Zweig `claude/zugang2-ww-0073`, PR nach `claude/project-thread-e4wcma`.
