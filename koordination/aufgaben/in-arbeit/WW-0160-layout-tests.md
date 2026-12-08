# WW-0160 Wiederwert: Barrierefreiheits-Helfer über gemessenes Layout testen (A19)

| Feld | Inhalt |
| --- | --- |
| Ziel | Lücke 7 der Bewertung 16:03: Die Tests zu WW-0153–0155 suchten nur Quelltext. Neu: `LargeTypeRow`, `largeTypeLineLimit` und `tapTarget` werden mit `UIHostingController.sizeThatFits` bei echten Schriftgrößen gemessen (stapelt bei AX5 und bleibt in 390 pt; Knopf-Text wird höher statt abgeschnitten; Tippfläche ≥ 44 × 44). Dafür `surfaceOn` als Parameter (Standard: Schalter der neuen Oberfläche). |
| Abnahmekriterien | Tests; nur `Apps/Wiederwert`; Verhalten unverändert; Wegwerf-Lauf grün vor dem PR (nach dem Fotolauf 48111854954, gebündelt). |
| Eingaben | `docs/branche/zugang2/Wiederwert-messlatte-2026-12-08-1603.md` 5b Nr. 7. |
| Klasse und Modell | S (Opus) |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf Wiederwert (genommen 08.12.); Wiederwert-Strang |
| Ergebnis | Sammel-PR 494 (WW-0160 + 0161), Wegwerf-Lauf 48119783483 grün (822 Tests); Zusammenführen durch den Wiederwert-Strang |

Angelegt von Konto 1 Dauerlauf Wiederwert am 08.12.2026.
