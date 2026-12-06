# WW-0038 Wiederwert: Bilder der neuen Oberfläche prüfen

| Feld | Inhalt |
| --- | --- |
| Ziel | `screenshots.yml` nur mit den Zeilen privat-w01 bis w17 auf e4wcma starten (Bilder bleiben verschlüsselt); entschlüsseln und jedes Bild gegen `/mnt/project-files/wiederwert/neue-fassung/ansehen-build-119.md` prüfen. |
| Abnahmekriterien | Fehlerliste mit Bildname und einem Satz je Fehler (in der Paketdatei unter Ergebnis oder an den Wiederwert-Strang); keine Bilder öffentlich, nichts im Repo. Kein App-Code. Keine Code-Änderung. |
| Eingaben | `claude/project-thread-e4wcma` @ ffef5929; Wunsch des Wiederwert-Strangs 6.12. 14:48 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 |
| Ergebnis | Blockiert 2026-12-06 14:57 UTC (Zugang 2): /mnt/project-files/wiederwert/neue-fassung/ansehen-build-119.md gibt es in der Umgebung von Zugang 2 nicht, und Zugang 2 hat keinen Schlüssel zum Entschlüsseln der privat-Bilder. Braucht Datei im Repo (cznay1) und Leser-Schlüssel oder Übernahme durch den Wiederwert-Strang. |

Angelegt von Zugang 1 am 6.12.2026 14:51 UTC. Eigener Zweig `claude/zugang2-ww-0038` von e4wcma ffef5929, PR nach `claude/project-thread-e4wcma`.
