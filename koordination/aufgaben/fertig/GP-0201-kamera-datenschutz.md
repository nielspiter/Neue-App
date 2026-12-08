# GP-0201 GainPlate: eigener Kamera-Datenschutz-Satz und Belegfoto 2 (Kamera)

| Feld | Inhalt |
| --- | --- |
| Ziel | Belegfoto 2 (MESSLATTE „Belegfotos“): Kamera mit Datenschutz-Satz. Der Kern-Satz sagt „von uns nicht gespeichert“, GainPlate legt das Mahlzeit-Foto aber im Tagebuch ab. Eigener Satz nur mit Fakten aus dem Datenblatt `APP.md`. |
| Umsetzung | `Sources/Z2CapturePrivacy.swift`; `capturePrivacyLine` (Kern-Feld `ScanFlowConfig`) in `Recipe.scanConfig` (1280 Pixel), `Recipe.scanConfig(mode:)` und `OwnFoodPhoto.scanConfig()` (2048 Pixel, `sendsFineDetail`); Texte `gp201.capture.privacy(.fine)` DE+EN; Fotozeile `privat-s2-beleg-2-kamera` (`-shotScan YES -shotCameraPreview YES`), `Z2BelegShots.pflichtfotos` Nr. 2; Test `Z2Gp0201CapturePrivacyTests`, `Z2Gp0199BelegShotsTests` prüft jetzt alle 8. Belegfoto 4 bleibt `privat-gp0152-eintrag-detail-` (GainPlate nutzt `-shotCorrect` nicht). |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0201-kamera-datenschutz` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/411, CI grün (Lauf 48021166181, 8.12. 08:49 UTC), zusammengeführt; Fotolauf 48023305149 am Stand d2d517e6 erledigt (Teil qa/privat/GainPlate-auswahl-1.enc) |
