# WW-0084 Wiederwert: Sicherheitsrahmen je Börse: Hinweis, Zustimmung, Tagesgrenze, Ausschalter (Erste Fassung, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Hinweis „auf eigene Verantwortung“ je Börse, ehrlicher als bei clasify, Zustimmung mit Datum lokal merken; Tagesgrenze je Börse; keine doppelten Anzeigen (gleicher Artikel nicht zweimal je Börse); Ausschalter je Börse und ein Notschalter für alle (Apple-Regel 5.2.2: Funktion abschaltbar). Grundlage: `docs/branche/zugang2/Wiederwert-fahrplan.html` (To-do „Erste Fassung (Kleinanzeigen und eBay)“), Richtung Niels 7.12.: Übergabe wie clasify im App-Fenster, auf eigene Verantwortung des Nutzers. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; keine Passwörter, kein Server-Speicher, Sitzung nur auf dem Gerät. X-Prüfung (Datenschutz, Ehrlichkeit der Texte). Wegwerf-Lauf `claude/zugang2-ww-0084-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) grün vor dem PR, wo Code betroffen ist. |
| Eingaben | `claude/project-thread-e4wcma` @ e7639be3 bzw. aktueller Kopf; Bitte Zugang 2 an die Steuerung 7.12. ~20:20 UTC. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) – Wiederwert vor GainPlate bei Engpass |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~22:43 UTC); Wiederwert-Strang |
| Ergebnis | PR 312 (https://github.com/nielspiter/Neue-App/pull/312), Zweig claude/konto1-ww-0084, Opus. Wegwerf-Lauf 47937309676 grün, 517 Tests, 0 Fehler, 1 übersprungen; neu WW0084BoerseSafetyTests (7). Tagesgrenze 10 als Annahme. X-Prüfung offen. |

Angelegt von Zugang 1 am 07.12.2026 20:49 UTC. Eigener Zweig `claude/zugang2-ww-0084`, PR nach `claude/project-thread-e4wcma`.
