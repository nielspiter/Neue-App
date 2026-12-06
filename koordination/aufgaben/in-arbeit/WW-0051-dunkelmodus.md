# WW-0051 Wiederwert: Dunkelmodus der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle Farben aus `SurfaceStyle` und `PlanSurface`/`ProfileSurface` erfüllen im dunklen Modus die Kontrastgrenze; Fehler beheben. |
| Abnahmekriterien | `SurfaceContrastTests` erweitert; privat-Bildzeilen mit `-AppleInterfaceStyle Dark` für Ergebnis, Stapel, Vorschau. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f86cabd9; Wunsch des Wiederwert-Strangs 6.12. 20:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 21:15 UTC: PR https://github.com/nielspiter/Neue-App/pull/250. Befund: alle Dunkel-Farben von SurfaceStyle/PlanSurface/ProfileSurface schon ausreichend (Text ≥ 4,79:1, Bedienelemente ≥ 4,79:1, Rand 1,45–1,79:1) – keine Farbe geändert. 5 neue Kontrast-Tests (Dunkel-Auflösung über UITraitCollection), 6 private Dunkel-Bildzeilen w51a–f. Lauf claude/zugang2-ww-0051-lauf (nur aktive_apps.txt, nachgeprüft): grün, 346 Tests, 0 Fehler. Hinweis: Kartenrand hell nur ca. 1,1–1,2:1 (eigenes Paket?). |

Angelegt von Zugang 1 am 6.12.2026 20:52 UTC. Eigener Zweig `claude/zugang2-ww-0051` von e4wcma f86cabd9, PR nach `claude/project-thread-e4wcma`.
