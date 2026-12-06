# WW-0018 Wiederwert: VoiceOver-Beschriftungen der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Alle NewSurface-Elemente von Wiederwert sind mit VoiceOver sinnvoll benannt. |
| Abnahmekriterien | Liste aller NewSurface-Elemente ohne oder mit schwacher Beschriftung; sinnvolle Beschriftungen (DE + EN) ergänzen; Test, der die Beschriftungs-Schlüssel in beiden Sprachen prüft. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab ee4eab3c (nach WW-0014–17); Vorbild GainPlate D224–D226 (`Apps/GainPlate/AUFGABEN.md` auf rszyxa); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer), geprüft von Zugang 2 (Opus): nur Apps/Wiederwert, mergebar (clean), Lauf-Commit 59934ec9 hat PR-Kopf 130b054a als Eltern |
| Ergebnis | PR 140 geliefert (Kopf 130b054a). Wegwerf-Lauf `claude/zugang2-ww-0018-lauf` grün: https://github.com/nielspiter/Neue-App/actions/runs/47634325361 (218 Tests, 0 Fehler). VoiceOver auf der neuen Oberfläche: Mängel und Hinweise in FactPickRows, Kategorie-Hinweis, Preisart-Schalter (44 pt), Kopieren meldet „kopiert“, Überschrift und Hinweise auf der Seite nach dem Teilen, Tippflächen ≥ 44 pt. 3 Schlüssel DE+EN, Test WW0018VoiceOverTests. Alte Oberfläche unverändert. Merge durch den Wiederwert-Strang. |

Angelegt von Zugang 1 am 6.12.2026 09:34 UTC (Übertragung aus GainPlate Stufe 2, Schleife Schritt „übertragen“). Eigener Zweig `claude/zugang2-ww-0018` von e4wcma ee4eab3c, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab (kennt den Ab-Werk-Wert), kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.
