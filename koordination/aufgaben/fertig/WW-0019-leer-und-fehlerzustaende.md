# WW-0019 Wiederwert: leere Zustände und Fehlerzustände der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Erster Start ohne Teile, kein Netz, fehlgeschlagene Auswertung: jeweils ein ruhiger Hinweis mit klarem nächsten Schritt. |
| Abnahmekriterien | Bestandsaufnahme der heutigen Zustände (Datei/Zeile); fehlende im NewSurface-Stil ergänzen, ohne Druck und ohne Versprechen; Test je Zustand (Text vorhanden, Knopf führt weiter). Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab ee4eab3c (nach WW-0014–17); Vorbild GainPlate D224–D226 (`Apps/GainPlate/AUFGABEN.md` auf rszyxa); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer), geprüft von Zugang 2 (Opus): nur Apps/Wiederwert, mergebar (clean); Lauf-Stand 634ee503 unterscheidet sich vom PR-Kopf daf740cf nur in scripts/aktive_apps.txt |
| Ergebnis | PR 148 geliefert (Kopf daf740cf). Wegwerf-Lauf `claude/zugang2-ww-0019-lauf` grün: https://github.com/nielspiter/Neue-App/actions/runs/47637992816 (221 Tests, 0 Fehler). Nur hinter NewSurface.isOn: `QuietNotice` ordnet Zustand/Fehlerart (Kern-`AnalysisError`, nur gelesen) Text und Knopf zu; leerer Stapel mit „Erstes Teil fotografieren“, Hinweis im Reiter Verdienst ohne Teile, Hinweis nach fehlgeschlagener Auswertung oben im Stapel, Ausweg „Zum Stapel“ auf der Fehlerseite. Texte `quiet.*` DE+EN, 7 Tests QuietStatesTests. Mögliche Textkonflikte mit PR 140 (Quiet.swift, StackView). Keine Bildpaare. Merge durch den Wiederwert-Strang. |

Angelegt von Zugang 1 am 6.12.2026 09:34 UTC (Übertragung aus GainPlate Stufe 2, Schleife Schritt „übertragen“). Eigener Zweig `claude/zugang2-ww-0019` von e4wcma ee4eab3c, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.
