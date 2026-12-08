# GP-0178 GainPlate: verbrannte Kalorien nicht aufs Tagesziel (Masterplan Nr. 1, E10)

| Feld | Inhalt |
| --- | --- |
| Ziel | Zielerhöhung aus GP-0116 aus (`Z2Activity.addsToGoal = false`), Wahl im Profil › Apple Health entfällt, Satz unter den Karten „Zählt nicht zum Tagesziel. Bewegung und Essen bleiben getrennt.“; Karte „Verbrannt“ bleibt als Anzeige. |
| Abnahmekriterien | Masterplan Nr. 1 umgesetzt; Regel bleibt im Code und ist mit `enabled: true` weiter geprüft, wo sie ruht; Stufe 1 unverändert; DE+EN; Tests; Kern, Bezahlseite, Estimate.swift unberührt. |
| Eingaben | GainPlate · Masterplan Nr. 1 (`docs/masterplan/GainPlate-Masterplan.html`), intern `docs/masterplan/intern/GainPlate-Umsetzung.md`, rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 08.12.2026 00:00 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 00:54 UTC; PR https://github.com/nielspiter/Neue-App/pull/324 (Zweig `claude/gp-0178-verbrannt-getrennt`); CI grün (2092 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 08.12.2026 aus dem Masterplan Nr. 1 (Rückbau).
