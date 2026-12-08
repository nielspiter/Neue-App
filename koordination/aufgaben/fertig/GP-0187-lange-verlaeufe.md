# GP-0187 GainPlate: Leistung bei langen Verläufen (Qualität vor dem Bau-Ziel 17.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die neuen Modelle aus Masterplan Nr. 1 (Soll/Ist GP-0182, Körperwerte GP-0171, Zähler GP-0183, Kalender GP-0181) rechnen auch mit drei Jahren Daten schnell. |
| Abnahmekriterien | Test `Z2Gp0187LongHistoryPerformanceTests`: 1095 Tage, Median aus 5 Läufen, Grenze 500 ms je Modell (weit über der Erwartung, wie GP-0126); fester Zeitpunkt und feste Zeitzone; nur Tests, keine Oberflächenänderung; Kern, Bezahlseite, `Estimate.swift`, CI unverändert; CI grün. |
| Eingaben | Auftrag des Koordinators 8.12. 01:43 UTC („Leistung bei langen Verläufen“), Muster `Z2Gp0126YearPerformanceTests`. |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0187-lange-verlaeufe` |
| Ergebnis | Test `Z2Gp0187LongHistoryPerformanceTests` grün, PR 340 zusammengeführt 8.12.2026 02:50 UTC. |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.

- 8.12.2026: PR https://github.com/nielspiter/Neue-App/pull/340 offen, CI läuft (Lauf 47971924128).
- 8.12.2026: PR 340 grün, an Koordinator gemeldet.
- 8.12.2026 02:50 UTC: PR 340 zusammengeführt.
