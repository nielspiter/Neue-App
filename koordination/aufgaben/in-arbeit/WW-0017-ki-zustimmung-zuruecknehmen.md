# WW-0017 Wiederwert: KI-Auswertung abschalten / Zustimmung zurücknehmen klären (K18, nur Doku)

| Feld | Inhalt |
| --- | --- |
| Ziel | Klar ist, ob und wo der Nutzer die KI-Auswertung abschalten oder die Zustimmung zurücknehmen kann. |
| Abnahmekriterien | Kern lesen, nicht ändern; kurze Notiz `Apps/Wiederwert/docs/ki-zustimmung.md`: heutiger Weg (Dateien/Zeilen), Lücke, Vorschlag; nur Doku, `[skip ci]`, Bauen entfällt. Datenschutz-Bereich: Endprüfung Klasse X. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 81ec7554 (Build 119); Bauplan `docs/branche/zugang2/Wiederwert-bauplan.md` (cznay1); `docs/MESSLATTE.md`. |
| Klasse und Modell | M (Opus), Endprüfung X |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Opus), seit 6.12.2026 09:12 UTC; Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | – |

Angelegt von Zugang 1 am 6.12.2026 09:10 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0017` von e4wcma 81ec7554, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
