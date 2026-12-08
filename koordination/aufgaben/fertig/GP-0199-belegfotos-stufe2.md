# GP-0199 GainPlate: Pflicht-Belegfotos der neuen Oberfläche in der Fotoliste (Auftrag Koordinator 8.12. 07:56)

| Feld | Inhalt |
| --- | --- |
| Ziel | MESSLATTE „Belegfotos“ 1–8 für die neue Oberfläche (Stufe 2) aus der Fotoliste erzeugen können. |
| Befund | Schon da: 3 Ergebnis (`privat-s2-foto-ergebnis-*`), 4 Korrigieren (`privat-gp0152-eintrag-detail-*`), 7 dunkel, 8 größte Schrift (`privat-s2-xxl-`). Fehlten: 1 Zustimmung, 5 Profil mit „Abo verwalten oder kündigen“, 6 Bezahlseite. 2 Kamera mit Datenschutz-Satz braucht den Kern-Schalter `-shotCameraPreview` (Kern-Strang). |
| Umsetzung | Fotozeilen `privat-s2-beleg-1-zustimmung`, `-5-abo` (neues Startargument `-npRow subscription`, wirkt nur mit `-shotStage`), `-6-bezahlseite`; Zuordnung in `Sources/Z2BelegShots.swift`; Test `Z2Gp0199BelegShotsTests`. |
| Offen | Foto 2 nach dem Kern-Schalter; danach Fotolauf `[fotos:privat-s2-beleg-,privat-s2-foto-ergebnis-,privat-gp0152-eintrag-detail-,privat-s2-xxl-]` und `docs/qualitaet/GainPlate/LIESMICH.md` (Fotoname, Teil, Code-Stand, Lauf-ID) durch den Zugang mit Leser-Schlüssel. Nebenbefund: `privat-gp0120-woher-*` (`-shotQuestion 10`) zeigt seit GP-0196 eine andere Seite, weil „Woher“ in Stufe 2 entfällt; Zeilen bei Gelegenheit streichen. |
| Bearbeiter und Prüfer | Konto 1 Dauerlauf GainPlate (8.12.2026), Zweig `claude/gp-0199-belegfotos-stufe2` |
| Ergebnis | PR https://github.com/nielspiter/Neue-App/pull/407 zusammengeführt; Fotos `privat-gp0120-woher-*` entfernt; Fotolauf 48023305149 (Stand d2d517e6) erledigt, Teil `qa/privat/GainPlate-auswahl-1.enc` |
- 8.12.2026: PR 407 grün, an Koordinator gemeldet.
- 8.12.2026 08:22 UTC: PR 407 zusammengeführt. Paket bleibt in Arbeit bis Foto 2 (Kern-Schalter -shotCameraPreview) und dem Fotolauf.
