# GP-0205 GainPlate: Kamera-Satz mit Zusatz zum KI-Dienst (A17)

| Feld | Inhalt |
| --- | --- |
| Ziel | Neubewertung 8.12. 09:20 (`docs/masterplan/intern/GainPlate-Messlatte-2026-12-08-0920.md`, Top 1): Der Kamera-Satz aus GP-0201 sagte „Der Vermittler speichert nichts“ ohne den Zusatz „nicht zum Training, kann kurz vorhalten“ (MESSLATTE A17) und war nicht mehr „überall gleich“. |
| Umsetzung | `Z2CapturePrivacy.line` = einheitlicher Satz (`GainPrivacy.sentence`) + Fakten aus dem Datenblatt (`gp201.capture.privacy(.fine)`, ohne eigenen „speichert nichts“-Satz) + wortgleich der Zusatz der Zustimmung (`kern.consent.who.detail`). Test `Z2Gp0205CaptureLineAddendumTests`; Verbot von „training“ in `Z2Gp0201CapturePrivacyTests` entfernt. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0205-kamera-satz-zusatz` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/420, CI grün (Lauf 48030579473, 8.12. 09:45 UTC), zusammengeführt 09:46 UTC. Bildschirm ändert sich: Belegfoto 2 danach neu fotografieren. |
