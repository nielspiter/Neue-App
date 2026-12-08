# WW-0137 Wiederwert: Belegfotos der Messlatte in der Fotoliste

| Feld | Inhalt |
| --- | --- |
| Ziel | Messlatte „Belegfotos (Pflicht)“: Fotoliste `Apps/Wiederwert/screenshots.txt` deckt alle 8 Pflichtfotos, soweit in der App machbar: neues Ziel `-shotScrollTo end` (ganzes Ergebnis bis zum Ende), Zeile `4-ergebnis-ende`, dazu `privat-beleg-*` für die neue Oberfläche. Kamera mit Datenschutz-Satz (Nr. 2), Ergebnis korrigieren (Nr. 4) und Profil bis „Abo kündigen“ (Nr. 5) brauchen Kern-Schalter: an den Koordinator gemeldet. |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; Kern unverändert. Wegwerf-Lauf grün vor dem PR. |
| Eingaben | Auftrag Koordinator 08.12. ~07:21 UTC; `docs/MESSLATTE.md` Abschnitt „Belegfotos“. |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | gestapelt auf WW-0134 (gleiche Datei) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12. ~07:27 UTC); Koordinator |
| Ergebnis | Zweig claude/konto1-ww-0137 (Opus), Tests `WW0137BelegShotsTests` (2); Wegwerf-Lauf läuft. |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026 ~07:27 UTC.
