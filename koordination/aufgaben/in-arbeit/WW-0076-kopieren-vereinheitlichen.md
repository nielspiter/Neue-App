# WW-0076 Wiederwert: Altes Kopieren auf BoerseClipboard vereinheitlichen (VORRANG, Niels 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Kopieren ohne Ablauf/localOnly vereinheitlichen auf BoerseClipboard: StackView.swift:1088, ListingCheckCard.swift:198, BuyerRepliesCard.swift:30 (Befund 9 der X-Prüfung PR 299). Zwischenablage nur auf diesem Gerät, mit Ablaufzeit. Folgepaket zum Einstell-Assistenten Etappe 1 (Paket-Wunsch Zugang 2 nach PR 297/298/299). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf `claude/zugang2-ww-0076-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 700c4694 bzw. aktueller Kopf; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | S (Sonnet), Endprüfung X |
| Abhängigkeiten | nach WW-0071 auf dem Kopf (PR 299); bis dahin WARTEN – **VORRANG vor GainPlate-Paketen** |
| Bearbeiter und Prüfer | Zugang 2 · Teil 4 (Helfer Sonnet, X-Prüfung Opus: frei mit Hinweisen, alle behoben; geprüft von Steuerung Zugang 2); Übernahme Wiederwert-Strang |
| Ergebnis | geliefert: PR 300 (nur Apps/Wiederwert). Lauf 47847109501 auf 4f1c98a6 (= PR-Kopf + nur aktive_apps.txt): grün, 499 Tests, 0 Fehler. Alle Zwischenablage-Zugriffe über BoerseClipboard (localOnly, 10 Min.), beim Öffnen neu kopiert; bewusst auch alte Oberfläche (Paket verlangt es); APP.md Datenschutz ergänzt. |

Angelegt von Zugang 1 am 07.12.2026 12:51 UTC. Eigener Zweig `claude/zugang2-ww-0076`, PR nach `claude/project-thread-e4wcma`.

**Nachtrag Steuerung 7.12. 14:52 UTC (VORRANG):** PR 301/302 sind in e4wcma (Kopf 59847093). PR 300 bitte auf 59847093 bringen (Kopf einmischen, kein Force-Push) und den Wegwerf-Lauf neu; der nächste TestFlight-Bau des Wiederwert-Strangs folgt nach PR 300.
