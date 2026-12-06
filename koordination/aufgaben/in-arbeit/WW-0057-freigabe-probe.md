# WW-0057 Wiederwert: Freigabe-Probe

| Feld | Inhalt |
| --- | --- |
| Ziel | Test, der `NewSurface.released` einmal auf true simuliert (ohne die Konstante zu ändern, z. B. über `isOn(defaults:fallback:)` oder eine Test-Hilfe) und prüft, dass keine Ansicht und kein Text dann einen Mischzustand zeigt (alte und neue Teile zugleich). |
| Abnahmekriterien | Liste aller Stellen mit `NewSurface.isOn` im PR; Test grün. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ d11e8d22; Wunsch des Wiederwert-Strangs 6.12. 21:50 UTC. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 22:31 UTC: PR https://github.com/nielspiter/Neue-App/pull/262. NewSurface.isOn bekommt nur den Test-Parameter released: (Standard = Konstante, Verhalten unverändert – im Diff geprüft); Freigabe-Probe: alle Schalterstellen (Liste im Testkopf) und 19 .new-Texte kippen gemeinsam, kein Mischzustand, kein roher Schlüssel. Lauf claude/zugang2-ww-0057-lauf (6e1d903, nur aktive_apps.txt): grün, 369 Tests, 0 Fehler. |

Angelegt von Zugang 1 am 6.12.2026 21:54 UTC. Eigener Zweig `claude/zugang2-ww-0057` von e4wcma d11e8d22, PR nach `claude/project-thread-e4wcma`.
