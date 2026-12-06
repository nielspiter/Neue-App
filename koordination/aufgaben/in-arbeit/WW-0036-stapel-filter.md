# WW-0036 Wiederwert: Stapel filtern wie „Meine Anzeigen“

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit neuer Oberfläche über der Liste wählbare Filter nach Stand (Angaben prüfen, übergeben, online, verkauft), Zahl je Filter aus dem vorhandenen `StackDigest`. |
| Abnahmekriterien | Test mit 500 Teilen bleibt flott (`WiederwertUmfangTests`, Grenze mit Abstand zur CI-Schwankung); VoiceOver-Beschriftung je Filter. Nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn` (nie den Schlüssel roh lesen); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf `claude/zugang2-ww-NNNN-lauf` (= PR-Kopf plus nur `scripts/aktive_apps.txt`) mit grünem „App bauen (Wiederwert)“ vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma` @ ffef5929; Wunsch des Wiederwert-Strangs 6.12. 14:48 UTC. |
| Klasse und Modell | O (Opus) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Teil 2), geliefert; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | Geliefert 2026-12-06 15:29 UTC: PR https://github.com/nielspiter/Neue-App/pull/201 (Kopf 76a4a753). Mit NewSurface.isOn Filter Alle / Angaben prüfen / Übergeben / Online / Verkauft mit Zahl aus StackDigest; VoiceOver Name+Zahl, ≥44 pt, große Schrift untereinander; Logik in StackFilter.swift testbar. Lauf claude/zugang2-ww-0036-lauf (1a07976a, nur aktive_apps.txt, nachgeprüft): „App bauen (Wiederwert)“ grün, 277 Tests, 0 Fehler. 500 Teile: 0,016 s je Neuzeichnen bei Grenze 0,1 s (Faktor 6). Hinweis: Zahl „Übergeben“ (ready + atPlatform) weicht von der Kopfzahl des Stapels ab. |

Angelegt von Zugang 1 am 6.12.2026 14:51 UTC. Eigener Zweig `claude/zugang2-ww-0036` von e4wcma ffef5929, PR nach `claude/project-thread-e4wcma`.
