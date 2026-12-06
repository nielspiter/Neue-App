# WW-0041 Wiederwert: Teil nachträglich ändern

| Feld | Inhalt |
| --- | --- |
| Ziel | Im Teil aus dem Stapel lassen sich Titel, Preis, Preisart und Kategorie mit neuer Oberfläche ändern, ohne neue Auswertung. Erst prüfen, was es schon gibt, nur Lücken schließen. |
| Abnahmekriterien | Tests; nichts wird an den KI-Dienst gesendet. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 16:12 UTC: PR https://github.com/nielspiter/Neue-App/pull/208. Schon da: Preis ändern (Preiskarte), Kategorie-Zeile im Entwurf. Neu mit NewSurface.isOn: Karte „Teil ändern“ im Stapel-Teil (Titel am Teil gespeichert, bleibt unter der Belegregel; Preisart Festpreis/VB vor online; Kategorie-Auswahl auch im Stapel); Selling.listing(titleOverride:) mit Standard nil; 13 Tests, kein Netzweg in den neuen Dateien. Lauf claude/zugang2-ww-0041-lauf (40b35da1, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 298 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0041` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.
