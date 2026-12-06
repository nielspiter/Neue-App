# WW-0027 Wiederwert: Randfälle des Inserat-Texts als Tests

| Feld | Inhalt |
| --- | --- |
| Ziel | Der Inserat-Text der neuen Oberfläche ist für Randfälle durch Tests abgesichert. |
| Abnahmekriterien | Tests je Plattform (Kleinanzeigen, Vinted, eBay): ohne Preis, „zu verschenken“, Preis ausgeblendet, eigene Textänderung plus Mängel, Kategorie ohne Pfad. Nur Fehler beheben, die die Tests finden. Nur Dateien unter `Apps/Wiederwert`, alles Neue hinter `NewSurface.isOn`, Texte DE + EN (`scripts/check_strings.py`), Kern unverändert. Vor dem PR auf einem Wegwerf-Zweig bauen und testen (Wiederwert nur dort in `aktive_apps.txt` eintragen), Lauf-Link im PR nennen. |
| Eingaben | Zweig `claude/project-thread-e4wcma` ab e6484fce; `docs/MESSLATTE.md`. |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | Zugang 2 (Sonnet-Helfer, Prüfung Opus); Prüfung und Übernahme Wiederwert-Strang |
| Ergebnis | PR 173 (f258ca40), nach e4wcma, nicht gemergt. Nur neue Testdatei WW0027ListingEdgeCaseTests (15 Tests, je Test Schleife über Kleinanzeigen/Vinted/eBay) gegen Selling.handoverPayload(newSurface: true): ohne Preis, zu verschenken (nur Kleinanzeigen schreibt die Zeile), Preis ausgeblendet, eigener Text plus Mängel, Kategorie ohne Pfad. Alle auf Anhieb grün, kein Fehler gefunden, kein Code geändert. Wegwerf-Lauf claude/zugang2-ww-0027-lauf (f3df65fa = Kopf + nur aktive_apps.txt), „App bauen (Wiederwert)“ grün, 248 Tests, 0 Fehler. |

**Regel (Wiederwert-Strang 6.12. 09:59 UTC):** Neue Stellen fragen nur `NewSurface.isOn` ab, kein `@AppStorage` und kein direktes Lesen des Schlüssels `newSurface`.

Angelegt von Zugang 1 am 6.12.2026 12:31 UTC auf Wunsch des Wiederwert-Strangs. Eigener Zweig `claude/zugang2-ww-0027` von e4wcma e6484fce, PR nach `claude/project-thread-e4wcma`; der Wiederwert-Strang übernimmt.
