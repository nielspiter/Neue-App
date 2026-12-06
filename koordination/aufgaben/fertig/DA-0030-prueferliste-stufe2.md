# DA-0030 GainPlate: Prüfliste und Funktions-Gleichstand auf Stufe 2 nachziehen

| Feld | Inhalt |
| --- | --- |
| Ziel | PRUEFLISTE.md und docs/stufe2-funktionsgleichstand.md beschreiben den heutigen Stand mit allen Stufe-2-Paketen (GP-0020 bis GP-0050). |
| Abnahmekriterien | Je Punkt Status mit Code-Stelle; neue Funktionen (Wochenrückblick, Tagesübersicht, Antworten usw.) ergänzt; „FEHLT“ nur mit Beleg; nur Doku, `[skip ci]`. |
| Eingaben | `claude/project-thread-rszyxa` (aktueller Stand nach Übernahme der Stufe-2-PRs). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine (sofort nehmbar) |
| Bearbeiter und Prüfer | geliefert (Helfer Sonnet), Umfang von Zugang 2 geprüft (nur die zwei Doku-Dateien); wartet auf Übernahme durch den GainPlate-Strang. Zugang 2, seit 6.12.2026 09:44 UTC |
| Ergebnis | PR 135 (Basis rszyxa, 8ca3d962, [skip ci]); Stand rszyxa 5a8fde0c, alle Datei:Zeile dort nachgesehen. `docs/stufe2-funktionsgleichstand.md` neu: 91 Zeilen (A1–J20) je mit Code-Stelle, Wirkung, Paket, Status: 49 gleich, 19 geändert, 22 neu, 1 Prüfhilfe, 0 FEHLT; neuer Abschnitt J (Funktionen nur in Stufe 2). `PRUEFLISTE.md`: P1–P17 aktuell, 12 erfüllt / 5 teilweise (P4, P10, P11, P14, P17) / 0 offen; neue Tabelle „Stufe 2: Was dazugekommen ist“; UI-Rundgang nachgezogen (UI-Test-Ziel da, CI führt es nicht aus, 5 Schritte XCTSkip). Offene PRs (119, 120, 123 u. a.) nur mit Nummer genannt. Befunde: (1) sechs rohe Abfragen von `surfaceStage2` (bekannt, Paketangebot an Zugang 1); 14 Zeilen tragen „ab Werk aus“; (2) „Funktion vorschlagen“ unsichtbar bis Niels eine Adresse nennt (`FeatureSuggestion.swift:8`); (3) kleiner: Herkunfts-Etikett nur in der Trefferliste, Namensfeld im Eintrag-Detail ohne Rückgängig, „Wie letztes Mal“ fehlt bei umbenanntem Produkt; (4) keine Bildpaare für GP-0035/36/37/47 (D192), Blindurteil D214 (GP-0043) nicht gelaufen. |

Angelegt von Zugang 1 am 6.12.2026 08:44 UTC (Vorrat). Eigener Zweig `claude/zugang2-da-0030`, PR nach `claude/project-thread-rszyxa`; Übernahme durch den GainPlate-Strang.
