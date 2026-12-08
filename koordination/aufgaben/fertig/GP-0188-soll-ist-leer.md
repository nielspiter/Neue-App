# GP-0188 GainPlate: leerer Zustand „Soll und Ist“ (Qualität vor dem Bau-Ziel 17.12.)

| Feld | Inhalt |
| --- | --- |
| Ziel | Die Karte „Soll und Ist“ (GP-0182, E14) verschwindet bisher ganz, solange es weniger als zwei Wiegungen seit dem Start gibt. Neu: ein ruhiger Satz, wann der Verlauf erscheint. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; gleiche Bedingungen wie die Karte, im Schutzfall und zahlenarm nichts; genau eins von Karte oder Satz; DE+EN; `scripts/check_strings.py` grün; Werte nur aus `SurfaceStyle` (D276); Kern, Bezahlseite, `Estimate.swift` unverändert; Test `Z2Gp0188PlanCourseWaitingTests`; CI grün. |
| Eingaben | Auftrag des Koordinators 8.12. („Fehlerfälle und leere Zustände“), Masterplan Nr. 1 E14. |
| Klasse und Modell | S |
| Abhängigkeiten | GP-0182 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0188-soll-ist-leer` |
| Ergebnis | Leerer Zustand „Soll und Ist“ mit Test `Z2Gp0188PlanCourseWaitingTests`; PR 344 zusammengeführt 8.12.2026 03:03 UTC. |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.

- 8.12.2026: PR https://github.com/nielspiter/Neue-App/pull/344 offen, CI läuft (Lauf 47974035942).
- 8.12.2026: PR 344 grün (App bauen GainPlate success), an Koordinator gemeldet.
- 8.12.2026 03:03 UTC: PR 344 zusammengeführt.
