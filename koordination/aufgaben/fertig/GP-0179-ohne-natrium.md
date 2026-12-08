# GP-0179 GainPlate: Kacheln auf Heute ohne Natrium (Masterplan Nr. 1, E12)

| Feld | Inhalt |
| --- | --- |
| Ziel | Seite 2 der Heute-Kacheln zeigt nur Ballaststoffe und Zucker (`Z2MicroRings.todayRings`); Natrium bleibt gespeichert und in den Detail-Seiten. |
| Abnahmekriterien | Masterplan Nr. 1 umgesetzt; Regel bleibt im Code und ist mit `enabled: true` weiter geprüft, wo sie ruht; Stufe 1 unverändert; DE+EN; Tests; Kern, Bezahlseite, Estimate.swift unberührt. |
| Eingaben | GainPlate · Masterplan Nr. 1 (`docs/masterplan/GainPlate-Masterplan.html`), intern `docs/masterplan/intern/GainPlate-Umsetzung.md`, rszyxa |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (seit 08.12.2026 00:00 UTC), Prüfer: GainPlate-Strang |
| Ergebnis | zusammengeführt 08.12. 00:47 UTC; PR https://github.com/nielspiter/Neue-App/pull/325 (Zweig `claude/gp-0179-ohne-natrium`); CI grün (2087 Tests, 0 Fehler). Konto 1 Dauerlauf, Opus |

Angelegt von Konto 1 Dauerlauf GainPlate am 08.12.2026 aus dem Masterplan Nr. 1 (Rückbau).
