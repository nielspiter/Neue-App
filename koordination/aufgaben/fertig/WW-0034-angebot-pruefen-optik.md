# WW-0034 Wiederwert: Angebot prüfen in neuer Optik

| Feld | Inhalt |
| --- | --- |
| Ziel | `BargainView` nutzt mit neuer Oberfläche `SurfaceStyle` (Abstände, Radien, Hauptknopf, große Schrift) wie Ergebnis und Stapel. |
| Abnahmekriterien | Alte Oberfläche unverändert; Test für beide Zustände; privat-Bildzeile in `screenshots.txt`. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ ffef5929; Wunsch des Wiederwert-Strangs 6.12. 14:48 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 15:26 UTC: PR https://github.com/nielspiter/Neue-App/pull/200 (Kopf a8ab2b34). Angebot prüfen (Start, Detail, Ergebnis) mit NewSurface.isOn in SurfaceStyle (Abstände, Karten, Hauptknopf ≥44 pt, Zahlenschrift); Maße in BargainLook; keine neuen Texte; Test BargainLookTests; Bildzeilen w34a/w34b. Lauf claude/zugang2-ww-0034-lauf (f474bd62, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 276 Tests, 0 Fehler. Optik noch nicht angesehen (privater Bildlauf). |

Angelegt von Zugang 1 am 6.12.2026 14:51 UTC. Eigener Zweig `claude/zugang2-ww-0034` von e4wcma ffef5929, PR nach `claude/project-thread-e4wcma`.
