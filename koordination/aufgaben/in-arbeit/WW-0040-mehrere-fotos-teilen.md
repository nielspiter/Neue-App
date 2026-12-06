# WW-0040 Wiederwert: Mehrere Fotos übergeben

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit neuer Oberfläche gehen beim Teilen alle Fotos des Teils (Teil, Etikett, Mängel, in dieser Reihenfolge) statt nur eines mit. |
| Abnahmekriterien | Tests für 1, 2 und 3 Fotos; alte Oberfläche unverändert; Vorschau zeigt dieselben Fotos. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 16:11 UTC: PR https://github.com/nielspiter/Neue-App/pull/207 (Kopf ff761c09). Mit NewSurface.isOn teilt das Ergebnis bis zu 3 Fotos (Teil, Etikett, Mängel; erstes = Übergabefoto), Vorschau zeigt dieselben; alte Oberfläche 1 Foto; 9 Tests; keine neuen Texte. Lauf claude/zugang2-ww-0040-lauf (5c7ac365, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 294 Tests, 0 Fehler. Grenze: im Stapel weiter 1 Foto (ClosetItem speichert nur eins). |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0040` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.
