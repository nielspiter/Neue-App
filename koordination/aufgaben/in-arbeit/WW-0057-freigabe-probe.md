# WW-0057 Wiederwert: Freigabe-Probe

| Feld | Inhalt |
| --- | --- |
| Ziel | Test, der `NewSurface.released` einmal auf true simuliert (ohne die Konstante zu ändern, z. B. über `isOn(defaults:fallback:)` oder eine Test-Hilfe) und prüft, dass keine Ansicht und kein Text dann einen Mischzustand zeigt (alte und neue Teile zugleich). |
| Abnahmekriterien | Liste aller Stellen mit `NewSurface.isOn` im PR; Test grün. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ d11e8d22; Wunsch des Wiederwert-Strangs 6.12. 21:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), genommen 2026-12-06 21:53 UTC, Helfer läuft |
| Ergebnis |  |

Angelegt von Zugang 1 am 6.12.2026 21:54 UTC. Eigener Zweig `claude/zugang2-ww-0057` von e4wcma d11e8d22, PR nach `claude/project-thread-e4wcma`.
