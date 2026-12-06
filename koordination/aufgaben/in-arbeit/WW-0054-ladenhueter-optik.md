# WW-0054 Wiederwert: Ladenhüter in neuer Optik

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Hinweis „liegt lange, Preis senken?“ im Stapel und im Teil mit `SurfaceStyle` als `QuietNoticeCard`, nur auf Wunsch (Einstellung bleibt); Zahlen nur aus `Selling.staleSuggestion`. |
| Abnahmekriterien | Tests für an/aus; alte Oberfläche unverändert. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f86cabd9; Wunsch des Wiederwert-Strangs 6.12. 20:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 21:13 UTC: PR https://github.com/nielspiter/Neue-App/pull/248. Mit NewSurface.isOn: Ladenhüter-Hinweis als QuietNoticeCard (surfaced-Flag, Standard aus), im Stapel mit „Teil ansehen“, im Teil ohne Knopf; nur bei Einstellung an + Preisanzeige an + Selling.staleSuggestion; 6 Tests. Lauf claude/zugang2-ww-0054-lauf (9c4c8100, nur aktive_apps.txt, nachgeprüft): grün, 347 Tests, 0 Fehler. Verhaltensänderung neue Oberfläche: ohne Einstellung keine Stapel-Karte mehr (gewollt „nur auf Wunsch“). |

Angelegt von Zugang 1 am 6.12.2026 20:52 UTC. Eigener Zweig `claude/zugang2-ww-0054` von e4wcma f86cabd9, PR nach `claude/project-thread-e4wcma`.
