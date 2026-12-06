# WW-0015 Wiederwert: Gebührenhinweis in der Inserat-Vorschau (K12a)

| Feld | Inhalt |
| --- | --- |
| Ziel | In „So sieht dein Inserat aus“ steht je Plattform ein kurzer Gebührenhinweis. |
| Abnahmekriterien | Werte nur aus dem Vorhandenen (KeepLinesView / „Dir bleiben“), keine neuen Zahlen erfinden (Messlatte 37/38); Test für die Anzeige je Plattform. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), seit 6.12.2026 09:12 UTC; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0015` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
