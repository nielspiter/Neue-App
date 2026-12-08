# GP-0206 GainPlate: Belegfoto 4 zeigt das echte Korrektur-Blatt

| Feld | Inhalt |
| --- | --- |
| Ziel | Neubewertung 8.12. 09:20, Top 2 (A11, B1.1): Belegfoto 4 „Ergebnis korrigieren“ zeigte die Detailansicht eines Eintrags statt des Blatts, das neu auswertet. |
| Umsetzung | `MealResultView` öffnet `showCorrection` gleich, wenn der Kern-Schalter `scan.opensCorrectionForShot` (`-shotCorrect YES`) greift und ein Fotolauf läuft (`Z2BelegShots.opensCorrection`); Fotozeile `privat-s2-beleg-4-korrigieren`; `pflichtfotos` Nr. 4 umgestellt. Test `Z2Gp0206CorrectionShotTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0206-belegfoto-korrigieren` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/425, CI grün (Lauf 48032758917, 8.12. 10:01 UTC), zusammengeführt 10:01 UTC |
