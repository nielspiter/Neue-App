# WW-0153 Wiederwert: Ansagen für Kopieren, Fehler, Erfolg, Rückgängig (A19)

| Feld | Inhalt |
| --- | --- |
| Ziel | VoiceOver hört „… kopiert“ an allen Kopier-Stellen (Prüfkarte, Übergabe-Schritte, Fahrplan, Käufer-Antworten), Fehler (eBay verbinden, Datei-Auswahl, Börsen-App nicht geöffnet, Foto nicht gesichert ohne eigene Karte), Erfolg (verkauft nach Blattwechsel, verschickt, Preis gesenkt) und Rückgängig (Ergebnis, Preise mehrerer). |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; hinter `NewSurface.isOn` (Ansagen und Großschrift-Regeln über `Announce`/`LargeType`); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf grün vor dem PR; Meldung gebündelt, danach Fotolauf. |
| Eingaben | `claude/project-thread-e4wcma` @ 5988c179; unabhängige Durchsicht Barrierefreiheit 8.12. (Befunde 1, 8, 9, nachgeprüft). |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | auf WW-0152 gestapelt |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | PR 465 (WW-0152 und 0153 zusammen), Wegwerf-Lauf 48068330572 grün; eingemischt (08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
