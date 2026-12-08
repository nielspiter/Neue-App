# WW-0090 Wiederwert: eigene Text-Fassung je Börse von der KI (Voller Umfang DE, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Auswertung liefert je gewählter Börse einen passenden Titel und Text (Länge, Ton, übliche Angaben je Börse; Kleinanzeigen mit etwas Werbewirkung, Wunsch Niels im Video 7.12.), ohne unbelegte Angaben (Belegregel bleibt). Rezept `proxy/src/recipes/wiederwert.ts` (Schema-Feld mit Standard, ältere App-Fassungen laufen weiter), App liest es optional; ohne Feld wie bisher. |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert` und `proxy/src/recipes/` (eigenes Rezept); Proxy-Tests grün; alles Neue hinter `NewSurface.isOn`; Texte DE + EN; Kern unverändert; Datenblatt angepasst, falls sich Gesendetes ändert (es sollte nicht). Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Fahrplan To-do „Eigene Text-Fassung je Börse von der KI“. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~23:05 UTC); Wiederwert-Strang |
| Ergebnis | PR 338 (https://github.com/nielspiter/Neue-App/pull/338), Zweig claude/konto1-ww-0090, Opus. Lauf 47966097799 grün (595 Tests, Proxy 96 grün); nach Einmischen von 336 Nachweis-Lauf neu. Nach Einmischen Vermittler veröffentlichen. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~22:55 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
