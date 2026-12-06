# WW-0023 Wiederwert: große Schrift in der neuen Oberfläche

| Feld | Inhalt |
| --- | --- |
| Ziel | Mit Schriftgröße „AX3“ ist in den NewSurface-Hauptbildschirmen nichts abgeschnitten oder überlappt. |
| Abnahmekriterien | Bildpaare nur privat (keine Bilder ins Repo); gefundene Stellen beheben, Liste im PR. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab 00b2cee4; Vorbild GainPlate D223 (`Apps/GainPlate/AUFGABEN.md` auf rszyxa); `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Prüfung Opus), Übernahme durch den Wiederwert-Strang |
| Ergebnis | PR 158 (baee9ee9), nach e4wcma, nicht gemergt. Nur NewSurface-Weg, ab Bedienungshilfen-Größe (isAccessibilitySize, AnyLayout): Stapelzeile Foto über Text und Titel ohne Grenze; Marke/Größe/Zustand und Kategorie Wert unter Name; Käufer-Antworten Titel/Kopieren untereinander; Übergabe-Knopf (Vorschau, Ergebnis) ohne Zeilengrenze. Bildzeilen privat-w08..w17 mit AX3 (AccessibilityXL). Gemeinsam mit alter Oberfläche nur gelistet (PriceKindRow, choiceLabel, Preiszahl, Stapel-Moment, Einnahmen-Balken). Keine neuen Texte. Wegwerf-Lauf claude/zugang2-ww-0023-lauf (7ec41549 = Kopf + nur aktive_apps.txt), „App bauen (Wiederwert)“ grün, 225 Tests, 0 Fehler. Bildpaare noch im privaten Lauf zu prüfen. |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 11:15 UTC (Übertragung aus GainPlate Stufe 2, Schleife Schritt „übertragen“). Eigener Zweig `claude/zugang2-ww-0023` von e4wcma 00b2cee4, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
