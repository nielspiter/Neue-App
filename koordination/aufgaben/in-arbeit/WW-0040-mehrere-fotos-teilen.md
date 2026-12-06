# WW-0040 Wiederwert: Mehrere Fotos übergeben

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit neuer Oberfläche gehen beim Teilen alle Fotos des Teils (Teil, Etikett, Mängel, in dieser Reihenfolge) statt nur eines mit. |
| Abnahmekriterien | Tests für 1, 2 und 3 Fotos; alte Oberfläche unverändert; Vorschau zeigt dieselben Fotos. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ 068e6c2b; Wunsch des Wiederwert-Strangs 6.12. 15:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 16:01 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 15:55 UTC. Eigener Zweig `claude/zugang2-ww-0040` von e4wcma 068e6c2b, PR nach `claude/project-thread-e4wcma`.
