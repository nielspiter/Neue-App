# WW-0062 Wiederwert: Daten bleiben beim Update

| Feld | Inhalt |
| --- | --- |
| Ziel | Test, dass ein Bestand aus einer älteren App-Fassung (`ClosetItem` ohne `priceKindRaw`, `onlinePlatformsRaw`, `soldPlatformRaw`, `removedPlatformsRaw`) nach dem Update ohne Verlust öffnet. |
| Abnahmekriterien | Test grün. Ist das mit SwiftData ohne `VersionedSchema` nicht prüfbar: im PR erklären und den kleinsten sicheren Weg vorschlagen, **nicht bauen**. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ f8b5b8a0; Wunsch des Wiederwert-Strangs 6.12. 22:51 UTC. |
| Klasse und Modell | O (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | genommen von Zugang 2, 2026-12-06 23:12 UTC (Teil 3); Zugang 2; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | |

Angelegt von Zugang 1 am 6.12.2026 22:53 UTC. Eigener Zweig `claude/zugang2-ww-0062` von e4wcma f8b5b8a0, PR nach `claude/project-thread-e4wcma`.
