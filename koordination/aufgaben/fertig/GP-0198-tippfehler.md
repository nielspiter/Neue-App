# GP-0198 GainPlate: Tippfehler im Hilfe-Text zum Abo

| Feld | Inhalt |
| --- | --- |
| Ziel | `help3.subscription.body` (DE): „… und wie viel. vor dem Kauf …“ → „… Vor dem Kauf …“ (Selbstbewertung Messlatte 8.12., A19-Nebenbefund). |
| Abnahmekriterien | Nur dieser eine Buchstabe; `scripts/check_strings.py` grün; CI grün. Hinweis: dieselbe Zeile ändert der zurückgehaltene Zweig Testzeit-7 (PR 390); beim späteren Einmischen von 390 den Konflikt mit beiden Änderungen lösen. |
| Eingaben | `docs/masterplan/intern/GainPlate-Messlatte-2026-12-08.md` |
| Klasse und Modell | R |
| Abhängigkeiten | keine |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0198-tippfehler` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/402 zusammengeführt 8.12.2026 07:56 UTC |
- 8.12.2026: PR 402 grün, an Koordinator gemeldet.
