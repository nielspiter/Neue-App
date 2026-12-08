# WW-0169 Wiederwert: Einzahl statt „1 Teile“, Mediathek-Hinweis im Börsen-Assistenten

| Feld | Inhalt |
| --- | --- |
| Ziel | Rest der Lücke Nr. 8 (Bewertung 22:24): „Sicherung erstellen (1 Teil)“ und Teilerfolg in der Einzahl; Gratis-Zeilen ohne Nomen nach der Zahl; `boerse.assist.lead` sagt vorab, dass die Fotos in die Mediathek gelegt werden. |
| Abnahmekriterien | DE + EN, `check_strings.py` grün; Test `WW0169EinzahlTests`; nur `Apps/Wiederwert`; Kern unverändert. |
| Eingaben | `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-2224.md` Nr. 8 |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | WW-0168 (gestapelt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | Sammel-PR 521 (WW-0167/0168/0169), Wegwerf-Lauf 48188766168 grün (846 Tests); eingemischt (08.12., f0c1020d) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
