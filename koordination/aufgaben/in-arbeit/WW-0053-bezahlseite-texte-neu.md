# WW-0053 Wiederwert: Bezahlseite-Texte passend zur neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Eigene `paywall.*`-Texte als `.new`-Varianten mit dem Wort „Entwurf“ statt „fertig“; Zahlen nur aus `FairCap`; `q.welcome.b3` unverändert. |
| Abnahmekriterien | `FairCapTests` erweitert; ehrliche Bezahlseite (Preis und erste Abbuchung sichtbar, nichts versprechen); Bezahlseite selbst (Kern) unverändert. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f86cabd9; Wunsch des Wiederwert-Strangs 6.12. 20:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 21:12 UTC: PR https://github.com/nielspiter/Neue-App/pull/249. Mit NewSurface.isOn eigene paywall-Texte als .new: „Entwürfe erstellen“, „Entwurf für den Inseratstext“, Gratis-Zahl %d aus config.freeScans, Test-/Abo-Zahlen aus FairCap; q.welcome.b3 und Kern-Preistexte unverändert; 4 Tests. Lauf claude/zugang2-ww-0053-lauf (nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 345 Tests, 0 Fehler. Hinweis: paywall ist static let – Umschalten wirkt erst nach Neustart. |

Angelegt von Zugang 1 am 6.12.2026 20:52 UTC. Eigener Zweig `claude/zugang2-ww-0053` von e4wcma f86cabd9, PR nach `claude/project-thread-e4wcma`.
