# GP-0207 GainPlate: Belegfotos 1, 2, 3, 5, 6 auch dunkel und in größter Schrift

| Feld | Inhalt |
| --- | --- |
| Ziel | Neubewertung 8.12. 09:20, Top 4 (A19, Pflichtfotos 7 und 8): dunkel und größte Schrift fehlten für Zustimmung, Kamera, Abo und Bezahlseite. |
| Umsetzung | Block in `screenshots.txt` (`privat-s2-beleg-dunkel-*` im Block „dark“, `privat-s2-beleg-xxl-*` hell mit XXXL), gleiche Bildschirme wie die hellen Belegfotos; `Z2BelegShots.darkPrefix`/`xxlPrefix`, `pflichtfotos` Nr. 7 und 8 erweitert. Test `Z2Gp0207BelegDarkXXLTests` (Aussehen je Zeile wie `scripts/screenshots.sh`). Nr. 4 folgt mit GP-0206. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0207-belegfotos-dunkel-xxl` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/426, CI grün (Lauf 48035549030 nach rerun), zusammengeführt 11:30 UTC; nach dem Einmischen von GP-0206 um Belegfoto 4 ergänzt (1 bis 6) |
