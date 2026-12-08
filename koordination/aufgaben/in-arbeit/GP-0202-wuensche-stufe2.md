# GP-0202 GainPlate: Seite „Wünsche“ im Einstieg der Stufe 2 ausblenden

| Feld | Inhalt |
| --- | --- |
| Ziel | Messlatte A18 (Einstieg ohne Leerlauf), zweite Selbstbewertung 8.12. Top 3: „Wünsche“ ändert weder Plan noch Anzeige und wird nur unter „Meine Angaben“ zurückgezeigt. |
| Umsetzung | `NewQuestionnaire.wishesPage(trimmed:)`, `Z2StartTrim.pageIDs` um `wishesID` ergänzt (Regel wie GP-0196, nur Stufe 2, abschaltbar über `enabled`); Zeile unter „Meine Angaben“ bleibt; Ernährungsform bleibt (Suche). Test `Z2Gp0202WishesTrimTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0202-wuensche-stufe2` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/413, CI grün (Lauf 48023512104, 8.12. 09:03 UTC), gemeldet; Einmischen nach dem Fotolauf |
