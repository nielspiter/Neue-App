# GP-0009 GainPlate: Prüfliste an die neue Oberfläche angleichen (D187)

| Feld | Inhalt |
| --- | --- |
| Ziel | PRUEFLISTE.md beschreibt die neue Oberfläche so, wie der Code sie heute zeigt (Entscheid Zugang 1 6.12.: der Code gilt). |
| Abnahmekriterien | P3 Wasser-Karte auf Heute, P5 sechs Kacheln mit „Gespeichert“, P6 Suchen-Blatt mit Reitern, P7 „Gericht anlegen“ in der neuen Suche stehen richtig in PRUEFLISTE.md; jede geänderte Zeile nennt die Code-Stelle; nur Doku. Nur eigene Dateien der App, Kern nicht ändern; CI grün. |
| Eingaben | `Apps/GainPlate/PRUEFLISTE.md`, Gegenlese-Bericht `docs/abstimmung/gegenlesen-z1-2026-12-06.md` (cznay1, nur lesen). Aufgabenzeile in `Apps/GainPlate/AUFGABEN.md` auf `claude/project-thread-rszyxa`. |
| Klasse und Modell | R (Haiku) oder S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Zugang 2 (geliefert), zusammengeführt durch Zugang 1 am 6.12.2026 04:19 UTC; Ergebnis eingetragen 04:34 UTC |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/63, gemergt (f6db0a0). Nur `Apps/GainPlate/PRUEFLISTE.md`: P3 Wasser-Wischkarte auf Heute (am Schutz, nicht an `waterOn`), P5 sechs Kacheln inkl. „Gespeichert“, P6 Suchen-Blatt mit Reitern Alle/Mahlzeiten/Lebensmittel/Gespeichert, P7 „Mahlzeit erstellen“ im Reiter Mahlzeiten; Kopfzeile und Zählzeile angepasst, Status 12/4/1 unverändert. Offen für Niels: ob Reiter und Wasser-Karte so gewollt sind (in der Prüfliste vermerkt). Hinweis für Zugang 1: P12 verlangt weiter „nirgends Wasser“; die Wasser-Karte auf Heute berührt P12 – Neubewertung offen. Im Code heißt die Zeile „Mahlzeit erstellen“ (`ns.search.createDish`), nicht „Gericht anlegen“. |

Angelegt von Zugang 1 am 6.12.2026 04:16 UTC (Vorrat). Eigener Zweig `claude/zugang2-gp-0009`, Pull Request nach `claude/project-thread-rszyxa`; Zusammenführen macht Zugang 1. Im PR die Aufgabennummer nennen und in AUFGABEN.md abhaken.

Zusammengeführt von Zugang 1 nach rszyxa, 6.12. 04:22 UTC.
