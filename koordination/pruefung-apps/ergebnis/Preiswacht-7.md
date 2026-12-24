# Preiswacht (LimitBell): Ergebnis Runde 7

- Zweig `claude/preisalarme-leitbild` · Code-Stand `e31f8c60b127c36ef4013712446606a88b4a018f`, danach nur Fotos: `f12687f84e95d24798fc7554e5dd334ae0286949`
- Bau und Tests: Lauf 51499244039, grün, 82 Tests, 0 Fehler, Prüfstand `01f636df2` (gleicher App-Ordner und `Packages`; anders nur `scripts/aktive_apps.txt` und die Mac-Sorte in zwei Abläufen).
- Fotos: Lauf 51499380357, derselbe Prüfstand, voller Satz mit 38 Bildern, alle angesehen, unter `docs/screenshots/Preiswacht-*.jpg` auf dem App-Zweig (alte Bilder der App gab es dort nicht).
- „Leeres Bildschirmfoto“: einmal, bei 3-hinzufuegen. Beim ersten Start blieb der Simulator weiß, nach frischem Start war die Seite da; das abgelegte Bild ist gefüllt. Das Protokoll zeigt die App im Leerlauf, keine Endlosschleife. Im Lauf davor kam es bei demselben Bild nicht vor. Ursache nicht geklärt.
- Davor: Lauf 51476479754 grün (82 Tests), Fotos 51476640883 (daran Mängel gefunden, siehe unten).

| ID | Stand | Beleg | Rest |
|---|---|---|---|
| O5 „Gekauft“ mit Euro neben CHF | umgesetzt | `Watch.paidAtOpening`; `testPurchaseOpensWithThePriceOfItsCurrency` (EUR-Wache, CHF-Shop mit 120 → 120, ohne Preis leer). Dazu der fehlende Test zu O4: `testTypedPriceSurvivesAShopChange` | – |
| O6 Angaben zum Foto | umgesetzt | „Verlässt das iPhone“, Datenblatt und Zustimmung in 8 Sprachen, `STORE.md` in 8 Sprachen, `docs/preiswacht/privacy.html` (nennt auch, dass die Kennung nach dem Löschen der App im Schlüsselbund bleibt); Foto 6 | Frage unten. Übersetzungen nicht von Muttersprachlern gelesen |
| O7 Eingabefeld fehlt | umgesetzt, mit D3 | Das Feld ist immer da; Foto 3d mit kopiertem Link | – |
| O8 Frist auf Reisen | umgesetzt | Neues freiwilliges Feld `purchaseZone`; Kauftag, Frist, Resttage, Mitteilung und Erstattungstext gelten am Kaufort. `testDeadlineDayStaysTheOneOfThePurchase` (Los Angeles–Tokio, Berlin–Auckland und zwei weitere), `testOldPurchasesStayReadable` öffnet einen Speicher ohne das Feld | Alte Käufe rechnen wie bisher |
| O9 Rückgängig nach anderer Änderung | umgesetzt | Rückgängig gilt nur für genau den Stand nach dem Löschen (`Watch.canUndo`), dazu wie vorgeschlagen bei Währung, Prüfen und Kauf zurückgesetzt; `testUndoOnlyFitsTheStateItCameFrom` | – |
| D1 Laden am Knopf | umgesetzt | „Zu shop-c.example“ auf Start und im Detail, einzeilig, langer Name mittig gekürzt; Treffer: „bei shop-c.example · mit 4,90 € Versand“; `testShopButtonNamesTheShopItOpens`; Fotos 2d, 4, 11-treffer-klein, 9-treffer-fr | Sehr langer Name auf keinem Foto |
| D2 „Gekauft“ gleich | umgesetzt | Name, Resttage, Betrag, Bild, Knopf in beiden Fällen; Zahl an der Klammer und zweites „Noch 8 Tage“ entfallen; `testRemainingDaysStandOnEveryPurchase`; Fotos 5, 5b, fr, pl | – |
| D3 Link-Seite | umgesetzt | Voller Knopf 16 pt unter dem Feld, kein Fußknopf, Hilfe ein Satz; `testPasteButtonDeliversTheLink`; Fotos 3c, 3d | Liegt etwas in der Zwischenablage, steht dort der Knopf von iOS; er liest ohne Rückfrage, seinen Text („Einsetzen“) bestimmt iOS. Ohne Kopiertes sagt „Link einfügen“, was zu tun ist. Nach dem Einfügen holt die App den Preis gleich; „Preis von der Seite holen“ steht da, sobald man einen Link eintippt (auf keinem Foto) |
| D4 größte Schrift im Detail | umgesetzt | 28 pt vor „Shops“, Kreispfeil in Schriftgröße, „93,90 €“ so groß wie das Datum; Foto 10-detail | Treppe dort etwas flacher, damit „Gerade geprüft“ ohne Rollen zu sehen ist |
| D5 Linie schlägt an | umgesetzt | Dieselbe Bewegung (`RingingStairs`) auf der Begrüßung einmal und je Treffer einmal: 1,2 s zeichnen, Punkt fällt, Tastimpuls, zweimal ausschwingen, Mulde bleibt; „Bewegung reduzieren“ zeigt gleich das Endbild. `testWelcomeRingsOnceAndEndsInTheDent`, `testHitPlaysOncePerHit`; Fotos 1, 2d | Mulde 28 pt wie beim Treffer statt der genannten 20, weil 1 und 2d dieselbe zeigen sollen. Bewegung selbst auf keinem Foto |

Beim Fotovergleich zusätzlich behoben: Satz der Begrüßung bei größter Schrift abgeschnitten; „mit / 4,90 €“ getrennt; halbe Zeile auf der Bezahlseite bei größter Schrift; „30 €“ nicht bündig; Foto 3b zeigte das Blatt nicht.

## Tests
74 → 82, neu 9, einer ersetzt: `testPurchaseIsUrgentInTheLastFourDays` prüfte, dass die Tage nur in den letzten vier Tagen groß stehen. D2 will sie immer; `testRemainingDaysStandOnEveryPurchase` prüft das an fünf Tagen und nach der Frist. In `testClaimAmountStaysInThePicture` ist nur die Lage des Betrags neben der Klammer entfallen, weil er dort nicht mehr steht. Gegen Runde 4 (`6e0d331f7`, 56 Namen) fehlt keiner.

## Frage
Muss die zufällige Kennung in `PrivacyInfo.xcprivacy` und bei Apple als „Device ID“ stehen? Sie wird mit jedem Foto gesendet und bremst zu viele Anfragen; nach Quelltext speichert der Vermittler sie nicht. Ob das nach Apples Kategorien „gesammelt“ heißt, ist nicht sicher, darum ist die Datei unverändert (nur Fotos).

## Nicht geprüft
Echtes iPhone, echte Shops, Einfügen von Hand, Kauf, Mitteilungen, VoiceOver gehört, Bewegungen und Tippen. Kern-Tests liefen hier nicht („skipped“), der Kern ist unverändert. Läufe auf `macos-26-intel`.
