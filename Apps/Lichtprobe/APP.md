# Lichtprobe

Foto/Video-Befund und Ein-Tipp-Reparatur auf dem Gerät. Projekt-id: fotobearbeitung. Leitbild: CapCut. Zweig: claude/fotobearbeitung-leitbild.
Aufbau-Variante: eigene (Probestreifen-Editor, kein Analyse-Moment mit Server). Steckbrief: SOLL.md.

## Bau (Stand 14.12.2026, Teil 2)
- Rahmen: `project.yml` (XcodeGen, Bundle com.nielspiter.lichtprobe), `Config/Base.xcconfig`, `Sources/LichtprobeApp.swift` (CoreRoot), `Sources/Recipe.swift`.
- Grundstil zentral: `Sources/Farbmischkopf.swift` (Farben, drei Schriftstufen, Knöpfe). Name zentral: `AppRecipe.displayName`.
- Kern-Varianten: Menüleiste `.quiet` (Licht · Serien · [Foto prüfen] · Archiv · Profil), Einstieg `.straightToScan`, Bezahlseite `.calm` (15.12.: nächste Kern-Variante zum „Preiszettel“; eigene Bezahlseite bräuchte einen Kern-Haken), Fragebogen `.counter`/`.rows`.
- Bildschirme: `LichtView` (Befund-Zettel mit Fettstift-Markierungen und Mini-Probestreifen), `ProbestreifenView` (5 Stufen), `SerieView` (Filmstreifen, bis 50), `ArchivView` (Vorher/Nachher-Kante), `ProfileScreen` (Sprache, Abo, Daten).
- Logik: `Befund.swift` (Messung, Regeln, Korrektur), `Werkstatt.swift` (Wochenkontingent 5 gratis, Laden/Richten/Sichern als Kopie, Archiv-Modell `Abzug`).
- Tests: `BefundTests`, `WerkstattTests`. Texte: 8 Sprachen in `Resources/<sprache>.lproj`.
