# GP-0210 GainPlate: Soll-Kurve folgt der Phase (E14)

| Feld | Inhalt |
| --- | --- |
| Ziel | Masterplan Nr. 1, E14 „Phasen“. Prüfung Masterplan gegen Code 8.12. 11:20: Soll-Linie rechnete immer mit Aufbau-Tempo; beim Halten/Körperumbau „unter dem Plan“, obwohl der Wochen-Abgleich „im Plan“ misst. |
| Umsetzung | `Z2PlanCourse.sollKg` knickt bei Halten und Definieren ab `phaseSince` mit `checkedPacePerWeek` (bis `defineUntil`); `planPathKg` = bisheriger Weg. Test `Z2Gp0210PlanPhasesTests`. Phasenstrich in der Karte nicht gebaut (später, eigenes Paket). |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0210-soll-phasen` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/437, CI grün (Lauf 48048903150), zusammengeführt 11:45 UTC; mit Phasenstrich auf der Karte |
