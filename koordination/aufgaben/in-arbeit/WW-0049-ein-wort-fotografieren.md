# WW-0049 Wiederwert: Ein Wort für Fotografieren (Liste Nr. 3, 11)

| Feld | Inhalt |
| --- | --- |
| Ziel | Mittelknopf, Kamera-Titel und Stapel-Knopf mit neuer Oberfläche einheitlich („Fotografieren“ / „Teil fotografieren“); `scan.step.3` ohne Preisversprechen („grobe Preis-Orientierung“). |
| Abnahmekriterien | Nur als `.new`-Schlüssel, alte Oberfläche unverändert. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ fac613b7; Liste in PR 212 (WW-0044); Wunsch des Wiederwert-Strangs 6.12. 16:50 UTC. |
| Klasse und Modell | R (Haiku) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 18:18 UTC: PR https://github.com/nielspiter/Neue-App/pull/227. Mit NewSurface.isOn: Mittelknopf „Fotografieren“ (statt „Erfassen“), Stapel-Knopf „Teil fotografieren“, Kamera-Titel unverändert „Teil fotografieren“, scan.step.3.new „Schätze eine grobe Preis-Orientierung …“; alte Schlüssel unverändert. Lauf claude/zugang2-ww-0049-lauf (0598ae5e, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 320 Tests, 1 übersprungen (XCTSkipUnless „Schalter aus“ – der Fall „neue Oberfläche an“ läuft in der CI nicht), 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 16:55 UTC. Eigener Zweig `claude/zugang2-ww-0049` von e4wcma fac613b7, PR nach `claude/project-thread-e4wcma`.
