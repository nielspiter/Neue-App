# WW-0095 Wiederwert: Fotostapel selbst zu Artikeln sortieren, Baustein auf dem Gerät (Soll Fassung 3, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Soll „30 Fotos auf einmal aus der Galerie, die App sortiert sie selbst zu Artikeln“: Baustein, der eine Reihe Fotos in Gruppen (je Artikel) teilt, auf dem Gerät mit Apples Bildmerkmalen (Vision, Merkmalsabdruck) und Aufnahmezeit; kein Server, keine KI-Anfrage. Regeln rein und testbar (Abstand je Paar austauschbar), Schwelle als Konstante; Ergebnis mit „unsicher“-Kennzeichen, damit die Oberfläche (WW-0082) den Nutzer Gruppen zusammenlegen/teilen lässt. Noch keine Oberfläche. |
| Abnahmekriterien | Tests (fester Zeitpunkt, nie `Date()`); nur `Apps/Wiederwert`; nichts übertragen; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; `docs/branche/zugang2/Wiederwert-soll-vermittler.html`. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine (neue Dateien) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:15 UTC); Wiederwert-Strang |
| Ergebnis | PR 316 (https://github.com/nielspiter/Neue-App/pull/316), Zweig claude/konto1-ww-0095, Opus. Wegwerf-Lauf 47942490856 grün, 534 Tests, 0 Fehler; neu WW0095PhotoGroupingTests (7). Schwellen als Annahme, vor Start eichen. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~23:15 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
