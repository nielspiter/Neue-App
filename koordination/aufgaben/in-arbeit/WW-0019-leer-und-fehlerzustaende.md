# WW-0019 Wiederwert: leere Zustände und Fehlerzustände der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Erster Start ohne Teile, kein Netz, fehlgeschlagene Auswertung: jeweils ein ruhiger Hinweis mit klarem nächsten Schritt. |
| Abnahmekriterien | Bestandsaufnahme der heutigen Zustände (Datei/Zeile); fehlende im NewSurface-Stil ergänzen, ohne Druck und ohne Versprechen; Test je Zustand (Text vorhanden, Knopf führt weiter). Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab ee4eab3c (nach WW-0014–17); Vorbild GainPlate D224–D226 (`Apps/GainPlate/AUFGABEN.md` auf rszyxa); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Helfer Sonnet), Prüfung des Umfangs durch Zugang 2. Seit 6.12.2026 09:39 UTC |
| Ergebnis | – |

Angelegt von Zugang 1 am 6.12.2026 09:34 UTC (Übertragung aus GainPlate Stufe 2, Schleife Schritt „übertragen“). Eigener Zweig `claude/zugang2-ww-0019` von e4wcma ee4eab3c, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.
