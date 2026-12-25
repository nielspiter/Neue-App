# Lichtprobe

Foto/Video-Befund und Ein-Tipp-Reparatur auf dem Gerät. Projekt-id: fotobearbeitung. Leitbild: CapCut. Zweig: claude/fotobearbeitung-leitbild.
Aufbau-Variante: eigene (Probestreifen-Editor, kein Analyse-Moment mit Server). Steckbrief: SOLL.md.

## Bau (Stand 14.12.2026, Teil 2)
- Rahmen: `project.yml` (XcodeGen, Bundle com.nielspiter.lichtprobe), `Config/Base.xcconfig`, `Sources/LichtprobeApp.swift` (Rahmen `Wurzel`), `Sources/Recipe.swift`.
- Grundstil zentral: `Sources/Farbmischkopf.swift` (Farben, drei Schriftstufen, Knöpfe). Name zentral: `AppRecipe.displayName`.
- Aufbau (25.12.): vier Reiter Licht · Serien · Archiv · Profil ohne Mittelknopf (`RootView`), eigener Einstieg (`Einstieg.swift`: Foto in fünf Streifen, ein Satz, ein Knopf) und eigene Bezahlseite (`VollSeite.swift`: Jahr und Für immer groß, Monat schlicht); Kauf und Freischaltung weiter über `Purchases` des Kerns. Markenzeichen: `FuenfBalken.swift`.
- Bildschirme: `LichtView` (Befund-Zettel mit Fettstift-Markierungen und Mini-Probestreifen), `ProbestreifenView` (5 Stufen), `SerieView` (Filmstreifen, bis 50), `ArchivView` (Vorher/Nachher-Kante), `ProfileScreen` (Sprache, Abo, Daten).
- Logik: `Befund.swift` (Messung, Regeln, Korrektur), `Werkstatt.swift` (Wochenkontingent 5 gratis, Laden/Richten/Sichern als Kopie, Archiv-Modell `Abzug`).
- Tests: `BefundTests`, `WerkstattTests`. Texte: 8 Sprachen in `Resources/<sprache>.lproj`.
