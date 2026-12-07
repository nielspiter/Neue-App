# WW-0093 Wiederwert: eBay-Bausteine ohne Oberfläche und ohne Schlüssel (Vorarbeit zu WW-0081)

| Feld | Inhalt |
| --- | --- |
| Ziel | Teil von WW-0081, der sofort und ohne Konflikt geht: aus einem Teil die Anfragen für die eBay-Sell-Schnittstelle bauen (Inventory Item mit Titel, Text, Zustand, Fotos-Platzhalter, Marke/Größe nur belegt; Offer mit Preis, Währung, Marktplatz EBAY_DE, Menge; Publish), Zustands-Zuordnung als Tabelle (unbelegt markiert), Ablauf Anlegen → Angebot → Veröffentlichen über eine austauschbare Leitung (Attrappe in Tests), ehrliches Ergebnis „eBay noch nicht verfügbar“ ohne Zeichen. Keine Oberfläche, kein Vermittler-Teil (Code-Tausch bleibt in WW-0081), keine Schlüssel. |
| Abnahmekriterien | Tests mit Attrappe der eBay-Antworten (fester Zeitpunkt), nur `Apps/Wiederwert`, nichts gesendet (keine echte Leitung im Code), Belegregel für Titel/Text, Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; `docs/branche/zugang2/Wiederwert-assistent-schnittstellen.md` Teil C.2/D.2; Bericht WW-0080. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (neue Dateien) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:35 UTC); Wiederwert-Strang; WW-0081 baut darauf auf |
| Ergebnis | PR 319 (https://github.com/nielspiter/Neue-App/pull/319), Zweig claude/konto1-ww-0093, Opus. Wegwerf-Lauf 47939186102 grün, 517 Tests, 0 Fehler; neu WW0093EbaySellTests (7). Keine Leitung, keine Schlüssel; Unbelegtes markiert. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:35 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
