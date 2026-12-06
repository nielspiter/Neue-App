# WW-0024 Wiederwert: einheitliche Abstände, Radien und Hauptknöpfe

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle NewSurface-Ansichten nutzen gemeinsame Abstands-/Radius-Werte und eine gemeinsame Hauptknopf-Ansicht (Höhe ≥ 44 pt). |
| Abnahmekriterien | Liste der Ausreißer (Datei/Zeile) im PR, Angleichung; Test für die Mindesthöhe. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 00b2cee4; Vorbild GainPlate D238/D239 (`Apps/GainPlate/AUFGABEN.md` auf rszyxa); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Prüfung Opus), Übernahme durch den Wiederwert-Strang |
| Ergebnis | – |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 11:15 UTC (Übertragung aus GainPlate Stufe 2, Schleife Schritt „übertragen“). Eigener Zweig `claude/zugang2-ww-0024` von e4wcma 00b2cee4, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
