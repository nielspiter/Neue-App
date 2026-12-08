# GP-0189 GainPlate: Kachel-Varianten A/B/C für Heute vorgebaut (F7)

| Feld | Inhalt |
| --- | --- |
| Ziel | Antwort auf F7 vorbauen: drei Varianten wie im Entwurf `docs/masterplan/fragebogen/GainPlate-Heute-Varianten.html`; nach Niels' Antwort nur noch einmischen. |
| Abnahmekriterien | Grundpaket ab Werk aus (`Z2TileVariant.chosen = nil`, Heute unverändert); je Variante ein eigener Zweig, der nur `chosen` setzt; kein Natrium und keine Bewegung auf Heute; Stufe 2 nur über `SurfaceStyle.isStage2`; Werte aus `SurfaceStyle`; DE+EN; Tests; CI grün. |
| Eingaben | Masterplan Nr. 1 E12/F7, Auftrag Koordinator 8.12. 03:03 UTC („Antworten vorbauen“). |
| Klasse und Modell | M |
| Abhängigkeiten | keine (Grundpaket); Antwort-Zweige: F7 |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026) |
| Ergebnis | Grundpaket PR https://github.com/nielspiter/Neue-App/pull/345 grün (8.12.). Antwort-Zweige: `claude/gp-0189-f7-a`, `claude/gp-0189-f7-b`, `claude/gp-0189-f7-c` (je ein Commit auf dem Grundpaket, PR folgt mit „[ZURÜCKHALTEN F7-…]“). |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.
- 8.12.2026 03:18 UTC: Grundpaket PR 345 zusammengeführt (ab Werk aus). Paket bleibt in Arbeit, bis F7 beantwortet und der passende Antwort-Zweig eingemischt ist.
- 8.12.2026: Antwort-PRs grün und zurückgehalten: F7-A PR 357, F7-B PR 359, F7-C PR 361.
