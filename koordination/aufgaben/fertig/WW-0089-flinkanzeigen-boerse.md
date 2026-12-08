# WW-0089 Wiederwert: Flinkanzeigen als Börse (Voller Umfang DE, Fahrplan 7.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Flinkanzeigen (flinkanzeigen.de, DE) als Börse in `Boerse`: Kennung, Felder in Formular-Reihenfolge (soweit belegt, sonst als unbelegt markiert), feste Adressen (App/Web), Vorauswahl-Regel (Reihenfolge Niels: Kleinanzeigen, eBay, Flinkanzeigen, Vinted), Kopier-Assistent und Sicherheitsrahmen (WW-0084) gelten automatisch. Dazu Mail-Entwurf für eine Partnerschaft (nur Entwurf in `docs/branche/zugang2/`, Versand nur durch Niels). |
| Abnahmekriterien | Tests (fester Zeitpunkt und feste Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; alles Neue hinter `NewSurface.isOn`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; nur feste Adressen, keine Daten in Links. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `claude/project-thread-e4wcma`; Fahrplan To-do „Flinkanzeigen anbinden, vorher Mail-Entwurf“; Entscheidung Niels 7.12. 23:00 (Reihenfolge DE). |
| Klasse und Modell | S (Sonnet) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 07.12. ~22:56 UTC); Wiederwert-Strang |
| Ergebnis | PR 315 (https://github.com/nielspiter/Neue-App/pull/315), Zweig claude/konto1-ww-0089, Opus. Wegwerf-Lauf 47937875520 grün, 514 Tests, 0 Fehler; neu WW0089FlinkanzeigenTests (4). Mail-Entwurf docs/branche/zugang2/Wiederwert-flinkanzeigen-mail-entwurf.md (Versand nur Niels). |

Angelegt von Konto 1 Dauerlauf Wiederwert am 07.12.2026 ~22:55 UTC (Auftrag Koordinator: Pakete aus Fahrplan und Soll ableiten).
