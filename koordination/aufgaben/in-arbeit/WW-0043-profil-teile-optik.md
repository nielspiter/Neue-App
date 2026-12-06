# WW-0043 Wiederwert: Profil-Teile von Wiederwert in neuer Optik

| Feld | Inhalt |
| --- | --- |
| Ziel | Die eigenen Abschnitte im Profil (Preis-Orientierung, Ladenhüter-Erinnerung, Versand) mit `SurfaceStyle`, Kern unverändert. |
| Abnahmekriterien | Alte Oberfläche unverändert; Test für beide Zustände; privat-Bildzeile in `screenshots.txt`. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 18:50 UTC: PR https://github.com/nielspiter/Neue-App/pull/236 (Basis 068e6c2b; Probe-Abgleich mit aktuellem e4wcma e464de09 ohne Konflikt). Mit NewSurface.isOn: eigene Profil-Zeilen (Preis-Orientierung, Versand, Abendrunde, Ladenhüter, Ziel, neu starten) mit SurfaceStyle-Fläche, Abständen, großer Schrift; Kern unverändert; keine neuen Texte; Test beide Zustände; Bildzeile privat-w17a-profil. Lauf claude/zugang2-ww-0043-lauf: erster Versuch hing >2 h auf dem Mac (abgebrochen), Neustart grün, 288 Tests, 0 Fehler (nachgeprüft). |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0043` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.
