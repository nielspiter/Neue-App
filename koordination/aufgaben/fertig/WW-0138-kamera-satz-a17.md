# WW-0138 Wiederwert: Kamera-Datenschutz-Satz vollständig (A17)

| Feld | Inhalt |
| --- | --- |
| Ziel | Satz in `capture.privacy.ww` mit dem Pflicht-Zusatz zu Training und kurzem Vorhalten (wie Begrüßung/Zustimmung) und dem eingetippten Text; Test gegen APP.md-Datenblatt; danach Foto 2 neu (Lücke 1, `Localizable.strings:62`, `Recipe.swift:147`). |
| Abnahmekriterien | Tests (fester Zeitpunkt/Zeitzone, nie `Date()`); nur `Apps/Wiederwert`; hinter `NewSurface.isOn` (außer 0138, der Satz gilt immer); Bewegung nur über `WWMotion`; Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert. Wegwerf-Lauf grün vor dem PR. Neuer App-Code macht die Belegfotos älter: nach dem Einmischen neuer Fotolauf. |
| Eingaben | `claude/project-thread-e4wcma`; Neubewertung `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-0850.md` (Abschnitt 5b). |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~08:50 UTC); Wiederwert-Strang |
| Ergebnis | PR 418, Wegwerf-Lauf 48023556805 grün (08.12.); vom Wiederwert-Strang eingemischt (08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 (vierte Bewertung).
