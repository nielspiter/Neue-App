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
- `VergleichStart` (`LookVariant.bold`, Aufbau 2.1.2027, Entwurf 3:0 vorgezogen): Foto randlos bis unter die Uhr mit einem Schnitt zwischen Original und Vorschlag (`VergleichFoto` mit `Titelbild`), derselbe runde Schieber (`Schieber`) wie im neuen Befund; darüber unten die weiße Fläche `StartBlatt` mit runden oberen Ecken: Frage, Knopf, Beispiel, Datenschutzsatz. Die Fläche nimmt, was sie braucht, das Foto bekommt den Rest. Das Beispiel trägt die Marke „Beispiel“.
- Je Hälfte genau eine Aussage, weiß im Foto auf dunklem Verlauf („Zu dunkel, schief“ / „Hell, gerade“), kein zusätzliches „Original“/„Vorschlag“. Sie verschwindet, wenn die Linie sie erreicht. Beim eigenen Foto: links der Befund, rechts nur „Nachher“, weil die Restneigung nicht gespeichert ist.
- Trennlinie beginnt erst unter Uhr und Insel; weder Start noch Befund zeichnen eine Linie am Horizont (wirkte wie ein Bildfehler).
- Große Schrift: Seite rollt, Knöpfe fest unten; bei Bedienungshilfen-Größen stehen die Aussagen unter der Frage statt im Foto.
- 1.1.2027: Fünf gestaffelte Stufen auf dem Start wieder entfernt: Beide Prüfer hielten sie für einen Bildfehler.
- Im neuen Befund heißt das Entzerren über vier Ecken „Perspektive korrigieren“ statt „Schräg richten“ (klang wie das Gegenteil von „Gerade drehen“).
- Neuer Befund: keine Linie am Horizont, das Foto zeigt die Schieflage und die Zeile den Winkel. „Original“/„Vorschlag“ stehen dunkel auf Weiß. Je Zeile rechts ein echter Schalter; Antippen links öffnet die Streifen. Beim Licht Worte statt Stufen („Deutlich heller“ ab 1½ Stufen, `BefundText.wirkung`).
- Der Befund nennt zusätzlich „Dein Original bleibt, wie es war.“ „Perspektive korrigieren“ ist ein nachrangiger Link unter dem Hauptknopf (als dritte Zeile ohne Haken verlor es 1:2). Sonst bleibt er unverändert (gewann im Blindvergleich).
- Kein Kamera-Zeichen im Knopf: Gradino nimmt keine Fotos auf.
- Umschalten: Profil, letzte Zeile unter „App“, nur in Testversionen; voreingestellt „Bisher“, Startargument `-lookVariant bold`. Vor dem Einreichen `LookVariant.inThisBuild` auf `false`.
- 1.1.2027: Eigenes Beispielfoto `meer-satt` (`AppRecipe.beispielFotoNeu`): Auf dem alten lag kein Schleier, die Datei selbst war gleichmäßig abgedunkelt und darum grau. „Beispiel“ steht dunkel auf Weiß.
- 1.1.2027: Die Seite „Jetzt hell und gerade“ verlor am Gerät 0:3 (7,6:7,8) gegen den Vorher-Nachher-Schieber und wurde zurückgenommen.
- 2.1.2027: `meer-satt` ist jetzt 7° schief (vorher 2,5°, auf dem Start kaum zu sehen), durch echte Drehung des Brandungsfotos mit passendem Ausschnitt. Der Befund nennt den gemessenen Winkel, nichts steht fest im Text.
