# GP-0222 GainPlate: Wochen-Abgleich fällig, wenn „heute“ angezeigt wird

| Feld | Inhalt |
| --- | --- |
| Ziel | Prüfung Robustheit Kernpfade 8.12., Befund 1: ohne festen Wochentag Freigabe nach 7 × 24 h, Anzeige ab Tagesbeginn → „heute fällig“, Karte erst abends; Zeitumstellung. |
| Umsetzung | `WeeklyCheckSettings.isDue` immer `now >= nextDue`. Test `Z2Gp0222WeeklyCheckDueTests`. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0222-abgleich-faellig` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/458, CI grün (Lauf 48068725308), zusammengeführt 13:54 UTC (nach dem Belegfoto-Lauf, ändert keinen Belegbildschirm) |
