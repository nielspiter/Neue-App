# Lichtprobe

Foto/Video-Befund und Ein-Tipp-Reparatur auf dem Gerät. Projekt-id: fotobearbeitung. Leitbild: CapCut. Zweig: claude/fotobearbeitung-leitbild.
Aufbau-Variante: eigene (Foto randlos, Vergleichslinie und fünf Streifen, kein Analyse-Moment mit Server). Steckbrief: SOLL.md.

## Bau (Stand 28.12.2026)
- Rahmen: `project.yml` (XcodeGen, Bundle com.nielspiter.lichtprobe), `Config/Base.xcconfig`, `Sources/LichtprobeApp.swift` (Rahmen `Wurzel`), `Sources/Recipe.swift`.
- Grundstil zentral: `Sources/Farbmischkopf.swift` (Farben, Schriftstufen, Knöpfe, fester Fuß). Name zentral: `AppRecipe.displayName`.
- Aufbau (Entwurf 25.12.): vier Reiter Prüfen · Serien · Archiv · Profil (`RootView`), Rahmen `Wurzel`. Jede Foto-Seite nutzt `FotoSeite` (Foto oben über die ganze Breite, ein Satz, Zeilen, fester Hauptknopf).
- Seiten: `StartSeite` (Foto in fünf Streifen vom Fehler zum Ergebnis), `BefundSeite` (`VergleichFoto` mit Zieh-Linie, danach dieselbe Seite als Ergebnis; bei nur einer Sache steht `StufenReihe` direkt unter dem Befund: fünf Streifen, beim Horizont dieselbe `WinkelSkala` wie beim Drehen von Hand), `StreifenSeite` (je Sache fünf Fassungen: 1 = Original, 3 = Vorschlag, 5 = doppelt; darunter Wörter wie „etwas heller“, Zahlen erst beim Regler; beim Horizont stattdessen das ganze Foto, das mitdreht, und die Winkelskala), `SerieView` (vor der Auswahl Raster aus 20 Beispielfotos; ansehen / gerichtet / schon gut), `ArchivView` (neuestes Paar groß, ältere klein), `ProfileScreen`, `VollSeite` (ein großes Foto, vorher/nachher am Streifengriff; bei sehr großer Schrift ein kleines Paar; drei gleiche Tarife; Kauf über `Purchases` des Kerns). Markenzeichen: `FuenfBalken`.
- Logik: `Befund.swift` (Messung, Regeln, Korrektur), `BefundText.swift` (alle Sätze zum Befund), `Werkstatt.swift` (Wochenkontingent 5 gratis, Laden/Richten/Sichern als Kopie, Archiv-Modell `Abzug`).
- Regler (`Masse.swift`, `NullRegler`, `WinkelSkala`): Nullpunkt sichtbar, gefüllt nur ab dem Original, so herum wie die Streifen, Wert in Worten („1 Stufe dunkler“, „2,5° links“). Ist alles auf Original, heißt der Knopf „Original behalten“.
- Kleines iPhone (`FotoMass.niedrig`, unter 700 Punkte hoch): Das Foto gibt nach, nie der Text; auf der Bezahlseite stehen alle drei Preise ohne Rollen.
- Uhr auf Fotos: immer weiß, dahinter `UhrVerlauf` (mindestens 4,5 : 1), sobald das Foto dort hell ist.
- Während der Arbeit: das eigene Foto mit laufenden Streifen, bei Serien ihr Raster (`SerienLauf`) mit einem Balken.
- Gratis-Zahl: alle Seiten beobachten `GratisStand.gemeinsam`.
- App-Ende: Ein ungesichertes einzelnes Foto liegt im Hintergrund in `Ablage` und ist beim nächsten Start wieder offen. Serien nicht (dafür müsste die App alle Originale kopieren); Prüfen und Sichern bitten iOS um Restzeit (`Restzeit`).
- Selbst einstellen: Helligkeit und Horizont immer (`BefundRegeln.einstellbar`), auch ohne Befund; der Schieber geht in beide Richtungen (`Korrektur.reichweite`).
- Archiv: Eintrag erst nach dem Sichern oder Teilen (`Pruefung.eintragen`); Serien, Beispiel und Unverändertes kommen nicht hinein. Serien lassen sich beim Prüfen und Sichern abbrechen.
- Tests: `BefundTests`, `WerkstattTests`, `WirkungTests`, `NachUmbauTests`, `DesignRundeTests`. Texte: 8 Sprachen, Mehrzahl über `TZahl` (`.eins/.wenige/.viele`).

## Neue Gestaltung des Starts (nur zum Testen)
- `StufenStart` (`LookVariant.bold`): eine Frage, darunter das Foto in fünf Stufen vom Original bis zum gerichteten Foto. Griff ziehen, Stufe antippen oder VoiceOver wählt eine Stufe, sie wird breit. Maße rein in `StufenMass`.
- Was am Original nicht stimmt, steht direkt unter der ersten Stufe, das Ergebnis unter der letzten. Beim eigenen Foto heißt es dort nur „Nachher“, weil die Restneigung nicht gespeichert ist.
- Befund (Runde 21, „Ergebnis zuerst“, `BefundSeite.ergebnisSeite`): Lässt sich Licht, Person oder Horizont richten, steht sofort das ganze gerichtete Foto da, das ganze Original liegt klein darin (`KleinesOriginal`). Gedrückthalten auf dem Foto oder dem kleinen Bild zeigt das Original groß. Darunter Ergebnis, was vorher nicht stimmte, was unrettbar bleibt, die Kopie und ihre Verluste. In Fotos kommt es erst mit dem Knopf.
- Alles gut, nur unscharf, nur ein Farbton und ganz auf Original gestellt behalten den bisherigen Aufbau.
- Wo steht jetzt was: einzelne Punkte ändern oder weglassen, ihre Werte und fünf Stufen unter „Selbst einstellen“; Teilen, Zuschneiden, Schräg richten im Menü oben rechts.
- Platz: `FotoMass.platzErgebnis` (nie beschnitten; zu hohe Fotos bündig rechts neben dem Zurück-Knopf; Text und Hinweise zuerst, das Foto gibt nach), `FotoMass.kleinesOriginal` (unten links, rechts, wenn es links ein Gesicht verdeckt).
- Kein Kamera-Zeichen im Knopf: Gradino nimmt keine Fotos auf.
- Umschalten: Profil, letzte Zeile unter „App“, nur in Testversionen; voreingestellt „Bisher“, Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
