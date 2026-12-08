# GP-0191 GainPlate: Frage „Verbrannte Kalorien zum Tagesziel?“ ausblenden (E10, Messlatte A18)

| Feld | Inhalt |
| --- | --- |
| Ziel | Seit GP-0178 zählt Verbranntes nie aufs Tagesziel (`Z2Activity.addsToGoal = false`); die Fragebogen-Seite aus GP-0116 bot trotzdem „Ja, dazuzählen“ an, ohne Wirkung. Neu: Seite folgt `addsToGoal` und erscheint ab Werk nicht. |
| Abnahmekriterien | Regel bleibt im Code und wird mit `enabled: true` weiter getestet; Schutzfall unverändert; keine Texte geändert; Test `Z2Gp0191BurnedQuestionHiddenTests`, `Z2Gp0116ActivityTests` angepasst; CI grün. |
| Eingaben | Selbstbewertung Messlatte 8.12. (Top 3), Masterplan Nr. 1 E10. |
| Klasse und Modell | S |
| Abhängigkeiten | GP-0178 (eingemischt) |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0191-frage-verbrannt-aus` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/354 zusammengeführt 8.12.2026 04:00 UTC. |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.
- 8.12.2026: PR 354 grün, an Koordinator gemeldet.
- 8.12.2026 04:00 UTC: PR 354 zusammengeführt.
