# WW-0178 Wiederwert: „Schon da“ auf der Häkchen-Tafel nur bei echtem Vermerk

| Feld | Inhalt |
| --- | --- |
| Ziel | Neuer Fehler der Bewertung 04:45 (durch WW-0177): `isAlreadyOn` meldete über `marketplace` + Stand fälschlich „schon eingestellt“ (z. B. nach dem Häkchen bei Kleinanzeigen „Vinted: schon eingestellt“). Jetzt zählt nur ein echter Vermerk (Häkchen, Anzeige eingestellt/verkauft); „Ist online? Ja“ hält selbst eine Anzeige bei der Plattform fest (`markOnline(_:on:context:)`); `marketplace` + Stand nur noch für Altbestand ohne jeden Vermerk. Dazu Lücke 3 (Rundgang erkennt die Einrichtung am Titel) und Lücke 5 (SOLL-Kopf, §11 vollständig). |
| Abnahmekriterien | Tests `WW0178SchonDaTests`; UI-Rundgänge im Nachweis-Lauf; nur `Apps/Wiederwert`; Kern und CI unverändert. |
| Eingaben | `docs/branche/zugang2/Wiederwert-messlatte-2026-12-09-0445.md` |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | WW-0177 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 09.12.); Wiederwert-Strang |
| Ergebnis | PR 549, Nachweis-Lauf 48231733904 grün (TEST SUCCEEDED, 4 UI-Wege grün); eingemischt (09.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 09.12.2026.
