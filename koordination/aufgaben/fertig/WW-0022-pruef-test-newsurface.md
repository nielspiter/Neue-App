# WW-0022 Wiederwert: Prüf-Test gegen rohes Lesen von newSurface

| Feld | Inhalt |
| --- | --- |
| Ziel | Ein Test stellt sicher, dass nur NewSurface.swift den Schlüssel `newSurface` liest. |
| Abnahmekriterien | Test durchsucht die Wiederwert-Quellen; schlägt bei einem absichtlichen Verstoß fehl (im PR zeigen). Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 00b2cee4; Vorbild GainPlate D237 (`Apps/GainPlate/AUFGABEN.md` auf rszyxa); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Prüfung Opus), Übernahme durch den Wiederwert-Strang |
| Ergebnis | PR 164 (8771d669), nach e4wcma, nicht gemergt. Nur neuer Test WW0022RawKeyGuardTests: durchsucht alle Sources-Dateien außer NewSurface.swift nach Textliteralen mit newSurface und NewSurface.defaultsKey (fängt @AppStorage und bool(forKey:)); Kommentare und Namen erlaubt; Selbstprüfung mit Verstoß-Zeilen. Heute kein Verstoß, kein Code geändert. Wegwerf-Lauf claude/zugang2-ww-0022-lauf (157b5067 = Kopf + nur aktive_apps.txt), „App bauen (Wiederwert)“ grün, 228 Tests, 0 Fehler. Grenze: zusammengesetzte Schlüssel und Tests-Ordner werden nicht geprüft. |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 11:15 UTC (Übertragung aus GainPlate Stufe 2, Schleife Schritt „übertragen“). Eigener Zweig `claude/zugang2-ww-0022` von e4wcma 00b2cee4, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
