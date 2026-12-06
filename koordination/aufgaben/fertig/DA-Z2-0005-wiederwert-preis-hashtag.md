# DA-Z2-0005 Wiederwert: Preis mit Tausenderpunkt, Hashtags ohne doppeltes #

| Feld | Inhalt |
| --- | --- |
| Ziel | Zwei Fehler aus DA-0011: `Selling.parsePrice("1.250,00")` ergab nil; `ListingText.fullText` machte aus "#retro" "##retro". |
| Abnahmekriterien | Beide behoben, bisherige Fälle unverändert, Tests; nur `Apps/Wiederwert/`. |
| Eingaben | Sammelzweig `claude/zugang2-wiederwert-nah`. |
| Klasse und Modell | S (selbst erledigt, Opus) |
| Abhängigkeiten | DA-0011 |
| Bearbeiter und Prüfer | geliefert, wartet auf Prüfung und Zusammenführen durch Zugang 1. Zugang 2, seit 6.12.2026 04:29 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/70 in `claude/zugang2-wiederwert-nah`. parsePrice erkennt Tausenderpunkt ("1.250", "1.250,00", "1,250.00", "1 250 €"), "24,50"/"12.50" wie bisher (in Python nachgerechnet). fullText entfernt vorhandene "#", leere Tags fallen weg. Test `Z2PriceAndTagFixTests`. Nicht kompiliert (Wiederwert pausiert). |

Angelegt von Zugang 2 am 6.12.2026 04:29 UTC (Befund aus DA-0011).

Fertig (Zugang 1, 6.12. 05:17 UTC): im Sammelzweig; gesammeltes Zusammenführen nach hebc7k durch Zugang 1 ab Mi 9.12. 11:00 Wien (Wiederwert schon in e4wcma).
