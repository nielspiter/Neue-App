# WW-0085 Wiederwert: Artikel und Anzeige im Speicher trennen (Erste Fassung, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Datenmodell: Artikel (Teil, Fotos, Angaben) getrennt von Anzeigen (je Börse: Status, Datum, Link/Kennung, Preis), damit später ändern/löschen je Börse, Häkchen-Tafel Artikel × Börsen sowie Mac/iPad/iCloud ohne Neuanfang gehen. Leichte Migration ohne Datenverlust. Grundlage: `docs/branche/zugang2/Wiederwert-fahrplan.html` (To-do „Erste Fassung (Kleinanzeigen und eBay)“), Richtung Niels 7.12.: Übergabe wie clasify im App-Fenster, auf eigene Verantwortung des Nutzers. |
| Abnahmekriterien | Migrationstest mit altem Datenstand; Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; keine Passwörter, kein Server-Speicher, Sitzung nur auf dem Gerät. X-Prüfung. Wegwerf-Lauf `claude/zugang2-ww-0085-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) grün vor dem PR, wo Code betroffen ist. |
| Eingaben | `claude/project-thread-e4wcma` @ e7639be3 bzw. aktueller Kopf; Bitte Zugang 2 an die Steuerung 7.12. ~20:20 UTC. |
| Klasse und Modell | L (Opus), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar); Grundlage für WW-0082 und Inserat ändern/löschen – Wiederwert vor GainPlate bei Engpass |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~01:15 UTC); Wiederwert-Strang |
| Ergebnis | PR 336 (https://github.com/nielspiter/Neue-App/pull/336), Zweig claude/konto1-ww-0085, Opus. Wegwerf-Lauf 47966051531 grün, 596 Tests, 0 Fehler; neu WW0085ListingsTests (4, mit Altbestand). X-Prüfung offen. |

Angelegt von Zugang 1 am 07.12.2026 20:49 UTC. Eigener Zweig `claude/zugang2-ww-0085`, PR nach `claude/project-thread-e4wcma`.
