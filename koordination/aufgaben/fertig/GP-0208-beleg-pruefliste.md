# GP-0208 GainPlate: Prüfliste je Pflicht-Belegfoto

| Feld | Inhalt |
| --- | --- |
| Ziel | Neubewertung 8.12. 09:20, Top 5: Wer die verschlüsselten Belegfotos ansieht, braucht je Foto die Texte, die zu sehen sein müssen. |
| Umsetzung | `Sources/Z2BelegChecklist.swift` (`mussZeigen` für 1, 2, 4, 5, 6; 3, 7, 8 ohne feste Liste mit Begründung). Test `Z2Gp0208BelegChecklistTests`: alle Nummern abgedeckt, jeder Schlüssel DE+EN vorhanden und im Code gezeigt. Eigene Datei, damit sie nicht mit GP-0206/0207 kollidiert. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0208-beleg-pruefliste` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/435, CI grün (Lauf 48047862072), zusammengeführt 11:24 UTC |
