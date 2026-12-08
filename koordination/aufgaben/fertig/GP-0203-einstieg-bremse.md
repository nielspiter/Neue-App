# GP-0203 GainPlate: Bremse gegen neues Anwachsen des Einstiegs

| Feld | Inhalt |
| --- | --- |
| Ziel | Messlatte A18, zweite Selbstbewertung 8.12. Top 4: Jede Einstiegsseite der Stufe 2 braucht einen belegten Nutzer; die Seitenzahl wächst nicht unbemerkt. |
| Umsetzung | `Sources/Z2StartUsers.swift` (Seite → Datei, die die Antwort liest, Merkmal im Code, Zweck; Obergrenze 17 Seiten in Stufe 2 am Stand von GP-0202). Test `Z2Gp0203StartUsersTests`: jede Seite hat einen Nutzer, die Datei enthält das Merkmal, keine veralteten Einträge, Zahl ≤ Obergrenze. Keine Vergleichszahl anderer Apps. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0203-einstieg-bremse` (auf GP-0202 aufgebaut; PR erst nach dem Einmischen von PR 413) |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/417, CI grün (Lauf 48027356753, 8.12. 09:32 UTC), zusammengeführt 09:33 UTC |
