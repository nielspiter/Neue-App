# WW-0113 Wiederwert: „Preise bewegen“ – Vorschlag von selbst im Stapel

| Feld | Inhalt |
| --- | --- |
| Ziel | Soll Fassung 3, Kaskade „Preise bewegen“ („14 Tage ohne Anfrage. Um 10 % senken?“): Ab zwei Ladenhütern zeigt der Stapel eine Karte „x Teile warten schon lange“ mit „Preise ansehen“ (öffnet `BulkPriceSheet` mit vorausgewählten Ladenhütern, Bestätigung und Rückgängig aus WW-0106) und „Nicht jetzt“ (14 Tage). |
| Abnahmekriterien | Tests (fester Zeitpunkt, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn`; nichts ändert sich ohne Bestätigung; Texte DE + EN; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; `docs/branche/zugang2/Wiederwert-soll-vermittler.html` (Kaskade). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | WW-0091, WW-0106 (drin) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~04:15 UTC); Wiederwert-Strang |
| Ergebnis | PR 371 (https://github.com/nielspiter/Neue-App/pull/371), Zweig claude/konto1-ww-0113, Opus. Wegwerf-Lauf 47985092927 grün, 660 Tests (`WW0113BulkSuggestTests`). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~04:15 UTC (aus dem Soll-Konzept Fassung 3, Auftrag Koordinator).
