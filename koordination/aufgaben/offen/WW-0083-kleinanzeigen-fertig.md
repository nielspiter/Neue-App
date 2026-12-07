# WW-0083 Wiederwert: Kleinanzeigen-Anbindung fertig (Foto, Kategorie, Preis, Cookie) (Erste Fassung, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Aus der Probe: Foto-Fehler „Fehler beim Hochladen“ klären (echtes JPEG, Größe, Antwort der Börse lesen); Kategorie-Vorschlag der Börse anwählen; Preis und Preisart (Festpreis/VB) setzen; Cookie-Abfrage beim ersten Mal sauber durchlassen. Nutzer tippt selbst „Veröffentlichen“. Grundlage: `docs/branche/zugang2/Wiederwert-fahrplan.html` (To-do „Erste Fassung (Kleinanzeigen und eBay)“), Richtung Niels 7.12.: Übergabe wie clasify im App-Fenster, auf eigene Verantwortung des Nutzers. |
| Abnahmekriterien | Probe in Niels' Konto nur so, wie Niels es freigibt (Fahrplan „Was gerade blockiert“: Weg 1 Niels tippt „Ausfüllen“); nichts veröffentlichen ohne ihn. Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; keine Passwörter, kein Server-Speicher, Sitzung nur auf dem Gerät. X-Prüfung. Wegwerf-Lauf `claude/zugang2-ww-0083-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) grün vor dem PR, wo Code betroffen ist. |
| Eingaben | `claude/project-thread-e4wcma` @ e7639be3 bzw. aktueller Kopf; Bitte Zugang 2 an die Steuerung 7.12. ~20:20 UTC. |
| Klasse und Modell | M (Opus), Mac-Werkstatt, Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) – Wiederwert vor GainPlate bei Engpass |
| Bearbeiter und Prüfer | Zugang 2 (Mac-Werkstatt); Wiederwert-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 07.12.2026 20:49 UTC. Eigener Zweig `claude/zugang2-ww-0083`, PR nach `claude/project-thread-e4wcma`.
