# GP-0219 GainPlate: Prüfregel 44-pt-Tippflächen

| Feld | Inhalt |
| --- | --- |
| Ziel | Folge von GP-0213: zu kleine Tippflächen in der neuen Oberfläche nicht wieder einschleichen lassen. |
| Umsetzung | Test `Z2Gp0219TapTargetGuardTests` (Knopf-Beschriftung mit festem Rahmen unter 44 pt braucht `minWidth`/`minHeight` 44; Zier mit `accessibilityHidden(true)` ausgenommen). Am Stand ohne Treffer. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0219-tippflaechen-pruefung` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/452, CI grün (Lauf 48059692370), gemeldet; Einmischen nach Ablage der Belegfotos |
