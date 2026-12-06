# WW-0059 Wiederwert: Fehler beim Teilen

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit neuer Oberfläche ehrliche, ruhige Hinweise, wenn das Teilen-Menü abgebrochen wird, die Plattform-App fehlt (Webseite öffnen) oder der Fotozugriff fürs Sichern verweigert ist. |
| Abnahmekriterien | Tests je Fall; nichts gilt als „übergeben“, wenn abgebrochen. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ d11e8d22; Wunsch des Wiederwert-Strangs 6.12. 21:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 22:28 UTC: PR https://github.com/nielspiter/Neue-App/pull/260. Mit NewSurface.isOn ruhige Hinweise: Teilen abgebrochen (nichts übergeben, Stufe bleibt), Plattform-App fehlt (gleiche sellURL als Webseite, DataSheetTests-Liste angepasst), Fotozugriff verweigert (Knopf „Einstellungen öffnen“). Tests je Fall. Lauf claude/zugang2-ww-0059-lauf (nur aktive_apps.txt, nachgeprüft): grün, 376 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 21:54 UTC. Eigener Zweig `claude/zugang2-ww-0059` von e4wcma d11e8d22, PR nach `claude/project-thread-e4wcma`.
