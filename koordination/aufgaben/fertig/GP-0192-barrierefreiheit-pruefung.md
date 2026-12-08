# GP-0192 GainPlate: Prüfregeln Barrierefreiheit (Auftrag Koordinator Nr. 3)

| Feld | Inhalt |
| --- | --- |
| Ziel | Den sauberen Stand des Durchgangs vom 8.12. (siehe `docs/masterplan/intern/GainPlate-Umsetzung.md`) mit Tests festhalten: Knöpfe nur mit Symbol brauchen einen VoiceOver-Namen, einzeilige Texte müssen schrumpfen statt abschneiden. |
| Abnahmekriterien | Test `Z2Gp0192AccessibilityGuardTests` über alle Z2*/New*-Dateien in `Sources`, mit Selbsttests der Prüflogik; Ausnahmen nur mit Begründung; keine Code-Änderung nötig (0 Treffer am 8.12.); CI grün. |
| Eingaben | Auftrag Koordinator 8.12. 03:03 und 04:13 UTC. |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0192-barrierefreiheit-pruefung` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/362 zusammengeführt 8.12.2026 04:54 UTC. |

Kontrast ist schon durch `SurfaceContrastTests`, `Z2Gp0079ContrastTests`, `Z2Gp0141ContrastTests` und `Z2PhotoContrastTests` geprüft; die größte Schrift durch GP-0053, GP-0080 und GP-0150.
- 8.12.2026: PR 362 grün, an Koordinator gemeldet.
- 8.12.2026 04:54 UTC: PR 362 zusammengeführt.
