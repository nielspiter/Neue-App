# WW-0155 Wiederwert: Tippflächen im Etikett (A19)

| Feld | Inhalt |
| --- | --- |
| Ziel | 44-pt-Fläche im Etikett statt außen (Fotos sortieren, Erfolgsseite, eBay-Karte), „N Teile brauchen dich“, Zuschneiden/Zurücksetzen (44 pt, stapelnd), Kopf der Häkchen-Tafel, Plattform-Schalter beim Verkauf; Zieh-Ecken des Zuschnitts und Belege-Symbol für VoiceOver versteckt. |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; hinter `NewSurface.isOn` (Ansagen und Großschrift-Regeln über `Announce`/`LargeType`); Texte DE + EN, `scripts/check_strings.py` grün; Kern unverändert; Wegwerf-Lauf grün vor dem PR; Meldung gebündelt, danach Fotolauf. |
| Eingaben | `claude/project-thread-e4wcma` @ 5988c179; Durchsicht (Befunde 3, 4, 11, 12). |
| Klasse und Modell | S–M (Opus) |
| Abhängigkeiten | auf WW-0154 gestapelt |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | PR 475, Wegwerf-Lauf 48093358817 (Stapel 0154–0158) grün (08.12.); eingemischt als Teil von PR 478 (Sammel-PR, 08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
