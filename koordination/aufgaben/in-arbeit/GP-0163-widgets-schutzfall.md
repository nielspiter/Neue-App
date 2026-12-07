# GP-0163 GainPlate: Widgets und Uhr im Schutzfall ohne Namen und Zahlen (VORRANG)

| Feld | Inhalt |
| --- | --- |
| Ziel | Befund X-Prüfung PR 291 (Wunsch Zugang 2, 7.12. 02:39 UTC). (a) Großes Widget „Dein Tag“ zeigt im Schutzfall und zahlenarm weiter „Nochmal: <Mahlzeit>“ und „+1 Glas · n“ (Widget/GainPlateWidget.swift:239-241); „Schnell eintragen“ fragt Schutzfall/zahlenarm nicht ab (Widget/WidgetIntents.swift:178-183); Mahlzeitname wird immer in die App-Group geschrieben (Sources/Views/DeviceSync.swift:68). Widerspricht ProtectionViews.swift:232-233 („alle Widgets nur Eintragen“). (b) Uhr-Komplikation zeigt kcal immer außer zahlenarm, Sperrbildschirm-Schalter wird nicht beachtet (WatchWidget/GainPlateWatchWidget.swift:65-95). |
| Abnahmekriterien | Im Schutzfall/zahlenarm keine Namen, keine Zahlen, keine Gläserzahl in allen Widgets und auf der Uhr; Name im Schutzfall gar nicht erst in die Ablage schreiben; Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); Text prot4.widget.lock.d DE/EN danach angleichen; X-Prüfung. Nur `Apps/GainPlate/`; Prüftests D237/D276/D283 beachten. Eigener Lauf „App bauen (GainPlate)“ grün. |
| Eingaben | rszyxa @ 8702b1dd; Paket-Wunsch in STATUS.md. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar, VORRANG vor anderen GP-Paketen) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 3, Opus-Helfer); X-Prüfung (frischer Opus) läuft; Übernahme GainPlate-Strang |
| Ergebnis | Geliefert 2026-12-07 04:05 UTC: PR https://github.com/nielspiter/Neue-App/pull/292 (Kopf 72658558). Schutzfall/zahlenarm: „Nochmal“ ohne Namen, „+1 Glas“ ohne Zahl in Dein Tag und Schnell eintragen; Name nicht in App-Group (auch zahlenarm), beim Wechsel gelöscht; Uhr-Komplikation zeigt Zahlen nur mit Sperrbildschirm-Schalter, nie zahlenarm/Schutzfall; Text prot4.widget.lock.d angepasst; 6 Tests. CI grün: Executed 2033 tests, 1 skipped, 0 failures. Offen: Watch-Ziel nicht in CI kompiliert; Uhr-App bekommt im Schutzfall weiter Mahlzeitnamen (meals) – X-Prüfung läuft. |

Angelegt von Zugang 1 am 07.12.2026 03:48 UTC. Eigener Zweig `claude/zugang2-gp-0163`, PR nach `claude/project-thread-rszyxa`.
