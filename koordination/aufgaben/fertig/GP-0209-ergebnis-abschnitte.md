# GP-0209 GainPlate: Belegfoto 3 zeigt das ganze Ergebnis bis zum Ende

| Feld | Inhalt |
| --- | --- |
| Ziel | Neubewertung 8.12. 09:20, Top 3 (A7, A8, A13, Pflichtfoto 3): Das Ergebnis war nur ein Bild ohne Rollen. |
| Umsetzung | `Sources/Z2ResultScrollShot.swift` (`-shotScrollTo items|end`, nur mit `-shotStage`); Anker an Posten und Hinweis am Ende in `MealResultView`; Fotozeilen `privat-s2-foto-ergebnis-s2-hell-2-posten` und `-3-ende` (fallen unter den Namensanfang von Pflichtfoto 3). Test `Z2Gp0209ResultSectionsShotTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0209-ergebnis-abschnitte` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/436, CI grün (Lauf 48047866103), zusammengeführt 11:25 UTC |
