# WW-0157 Wiederwert: Sicherung einlesen Teil für Teil dekodieren (F8, A19)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Sicherungsdatei wird nur abgebildet, ihr Aufbau einmal durchlaufen (`StackBackup.scan`), jedes Teil erst beim Anlegen einzeln dekodiert (`restoreScanned`). Kopf (App, Fassung) wird vor dem ersten Teil geprüft, auch wenn er hinter den Teilen steht. Vorher wurde die ganze Datei samt aller Fotos auf einmal dekodiert. |
| Abnahmekriterien | Tests mit beiden Schreibwegen (JSONEncoder und Teil-für-Teil), Sonderzeichen in Texten, kaputter Datei, zu neuer Fassung; nur `Apps/Wiederwert`; Kern unverändert; Wegwerf-Lauf grün vor dem PR. |
| Eingaben | `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-1317.md` 5b Lücke 4. |
| Klasse und Modell | M (Opus) |
| Abhängigkeiten | auf WW-0156 gestapelt |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | PR 477, Wegwerf-Lauf 48093358817 (Stapel 0154–0158) grün (08.12.); eingemischt als Teil von PR 478 (Sammel-PR, 08.12.) |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
