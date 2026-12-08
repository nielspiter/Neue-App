# GP-0228 GainPlate: Kamera-Satz ohne doppeltes „zur Auswertung“

| Feld | Inhalt |
| --- | --- |
| Ziel | Neubewertung 8.12. 14:00, Top 5: Kamera-Satz (~480 Zeichen) kürzen, ohne neue Aussage. |
| Umsetzung | `gp201.capture.privacy(.fine)` DE+EN beginnen mit „Dafür …“ statt „Zur Auswertung …“. Test `Z2Gp0228CaptureLineShortTests`. Wirkung bei größter Schrift erst am nächsten Foto 2 sichtbar. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0228-kamera-satz-kuerzer` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/464, CI grün (Lauf 48077187617), zusammengeführt 14:17 UTC |
