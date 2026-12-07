# WW-0077 Wiederwert: mehrere Fotos je Teil speichern (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Bis 10 Fotos je Teil (Fahrplan 7.12.: Galerie mit Mehrfachwahl, bis 10 Fotos in voller Größe; vorher 8) lokal speichern (Modellfeld mit Standardwert), damit der Einstell-Assistent alle Aufnahme-Fotos als neueste Bilder ablegt (BoerseAssistantView.extraPhotos / BoersePhotoHook.moreData sind vorbereitet, PR 301). |
| Abnahmekriterien | Leichte Migration ohne Datenverlust (Test mit altem Datenstand); Speicherbedarf geprüft und im PR genannt (z. B. verkleinerte Speicherung); Tests mit festem Zeitpunkt und fester Zeitzone; nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Nutzerdaten nur lokal; X-Prüfung. Wegwerf-Lauf `claude/zugang2-ww-0077-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 5af85d46 bzw. aktueller Kopf; Paket-Wunsch Zugang 2 in STATUS.md, 7.12. 14:30 UTC. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | nach WW-0073 auf dem Kopf (PR 301); bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~22:37 UTC); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | PR 307 (https://github.com/nielspiter/Neue-App/pull/307), Zweig claude/konto1-ww-0077, Opus. Wegwerf-Lauf claude/konto1-ww-0077-lauf: Lauf 47936073388 grün, 520 Tests, 0 Fehler, 1 übersprungen; neu WW0077ItemPhotosTests (10). Speicher: 2048 Pixel, JPEG 0,85, meist 1,5–3,5 MB je Teil, max. ~9 MB. X-Prüfung offen. |

Angelegt von Zugang 1 am 07.12.2026 14:49 UTC. Eigener Zweig `claude/zugang2-ww-0077`, PR nach `claude/project-thread-e4wcma`.
