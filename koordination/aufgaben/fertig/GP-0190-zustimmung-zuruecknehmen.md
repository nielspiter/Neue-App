# GP-0190 GainPlate: Zustimmung zur KI-Auswertung in der neuen Oberfläche zurücknehmbar (Messlatte A21/A17)

| Feld | Inhalt |
| --- | --- |
| Ziel | In der neuen Oberfläche ruft keine Stelle `withdrawAIConsent()` auf; der Weg „Plan › App und Daten“ existiert dort nicht. Neu: Abschnitt „Zustimmung zur Auswertung“ unter Profil › Daten mit Stand, Knopf und Rückfrage. |
| Abnahmekriterien | Nur Stufe 2 über `SurfaceStyle.isStage2`; nur Unterseite Daten; Kern-Weg `CoreServices.withdrawAIConsent()`, Kern unverändert; keine Pauschalsätze (A17); DE+EN; Test `Z2Gp0190ConsentLinkTests`; CI grün. |
| Eingaben | Selbstbewertung Messlatte 8.12. (`docs/masterplan/intern/GainPlate-Messlatte-2026-12-08.md`, Top 1), Auftrag Koordinator 8.12. 03:03 UTC. |
| Klasse und Modell | S |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0190-zustimmung-zuruecknehmen` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/348 zusammengeführt 8.12.2026 03:47 UTC. |

Angelegt von Konto 1 Dauerlauf GainPlate am 8.12.2026.
- 8.12.2026: PR 348 grün (nach Text-Konflikt mit 345 neu geprüft), an Koordinator gemeldet.
- 8.12.2026 03:47 UTC: PR 348 zusammengeführt.
