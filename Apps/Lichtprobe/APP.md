# Lichtprobe

Foto/Video-Befund und Ein-Tipp-Reparatur auf dem Gerät. Projekt-id: fotobearbeitung. Leitbild: CapCut. Zweig: claude/fotobearbeitung-leitbild.
Aufbau-Variante: eigene (Foto randlos, Vergleichslinie und fünf Streifen, kein Analyse-Moment mit Server). Steckbrief: SOLL.md.

## Bau (Stand 27.12.2026)
- Rahmen: `project.yml` (XcodeGen, Bundle com.nielspiter.lichtprobe), `Config/Base.xcconfig`, `Sources/LichtprobeApp.swift` (Rahmen `Wurzel`), `Sources/Recipe.swift`.
- Grundstil zentral: `Sources/Farbmischkopf.swift` (Farben, Schriftstufen, Knöpfe, fester Fuß). Name zentral: `AppRecipe.displayName`.
- Aufbau (Entwurf 25.12.): vier Reiter Prüfen · Serien · Archiv · Profil (`RootView`), Rahmen `Wurzel`. Jede Foto-Seite nutzt `FotoSeite` (Foto oben über die ganze Breite, ein Satz, Zeilen, fester Hauptknopf).
- Seiten: `StartSeite` (Foto in fünf Streifen vom Fehler zum Ergebnis), `BefundSeite` (`VergleichFoto` mit Zieh-Linie, danach dieselbe Seite als Ergebnis; bei nur einer Sache steht `StufenReihe` direkt unter dem Befund: fünf Streifen, beim Horizont eine Winkelskala), `StreifenSeite` (je Sache fünf Fassungen: 1 = Original, 3 = Vorschlag, 5 = doppelt; darunter Wörter wie „etwas heller“, Zahlen erst beim Schieber, Winkel immer in Grad), `SerieView` (vor der Auswahl Raster aus 20 Beispielfotos; ansehen / gerichtet / schon gut), `ArchivView` (neuestes Paar groß, ältere klein), `ProfileScreen`, `VollSeite` (ein großes Foto, vorher/nachher am Streifengriff; bei sehr großer Schrift ein kleines Paar; drei gleiche Tarife; Kauf über `Purchases` des Kerns). Markenzeichen: `FuenfBalken`.
- Logik: `Befund.swift` (Messung, Regeln, Korrektur), `BefundText.swift` (alle Sätze zum Befund), `Werkstatt.swift` (Wochenkontingent 5 gratis, Laden/Richten/Sichern als Kopie, Archiv-Modell `Abzug`).
- Selbst einstellen: Helligkeit und Horizont immer (`BefundRegeln.einstellbar`), auch ohne Befund; der Schieber geht in beide Richtungen (`Korrektur.reichweite`).
- Archiv: Eintrag erst nach dem Sichern oder Teilen (`Pruefung.eintragen`); Serien, Beispiel und Unverändertes kommen nicht hinein. Serien lassen sich beim Prüfen und Sichern abbrechen.
- Tests: `BefundTests`, `WerkstattTests`, `WirkungTests`, `NachUmbauTests`. Texte: 8 Sprachen, Mehrzahl über `TZahl` (`.eins/.wenige/.viele`).
