# Habgut, Lauf 1: N1 bis N8, K1 bis K9

Grundlage `d329406efac3e24956bbad85367cbae5fddfeefc`. Neuer Stand `8aa1c84552776e912090765fd3bf5b5f1f3d2444` auf `claude/pruefung-habgut`.
Prüfzweig `claude/pruef-habgut1`: `5cb531949064832d4e85d3972f80cadcb79d2474` (dazu nur Intel-Macs, 150 Minuten, `aktive_apps.txt` = Habgut, neuere Fassung von `scripts/screenshots.sh` mit „klein“).

## Belege
- **Xcode:** noch kein Ergebnis. Prüflauf 52212729542 (Übersetzungen und Proxy grün; „App bauen“ wartet hinter „Vorrang GainPlate“), voller Fotosatz 52212745136 (wartet ebenso, 4 Teile). **Die Ansichten und alle Tests in `NachpruefungTests.swift` sind bisher nicht übersetzt und nicht gelaufen**, nur syntaktisch gelesen.
- **Linux:** Rechenteil (Datenbank nachgebildet) übersetzt und mit eigenen Zufallslisten nachgerechnet: 3.000 Listen, 56.745 Vergleiche, 0 Abweichungen (eigene Werte, Schätzungen, Kaufpreise, Räume = Gesamt, Tabelle, Schadensakte mit Teilmengen, Sicherung, Tippen, Blättern). Ein erster Durchgang meldete Abweichungen; Ursache war meine Gegenrechnung, die das gewollte Runden gezählter Mengen nicht kannte, nicht die App.
- **Gegenprobe** (Änderung zurücknehmen, Test muss scheitern): **nicht gemacht**. Viele neue Tests rufen neue Bausteine auf und ließen sich ohne die Änderung gar nicht übersetzen.
- **Proxy:** Typprüfung und 164 Tests grün. **Texte:** 8 Sprachen, `check_strings.py`: Übersetzungen OK; nicht von Muttersprachlern gegengelesen.

## Je Punkt
| Nr. | Änderung | Test (`NachpruefungTests`) |
|---|---|---|
| N1 | Blatt hängt an der Kennung (`ItemWalk`), Reihenfolge vom Öffnen bleibt. Beträge gelten erst beim Verlassen des Felds, Fertig, Blättern, Schließen oder Wechsel in den Hintergrund (`AmountDraft`) | `testTypingAValueAlwaysChangesTheOpenItem`, `testPagingKeepsItsOrderAndSkipsDeletedItems`, `testUntouchedAmountKeepsItsExactValue` |
| N2 | Beispiel-Ergebnis nur noch für Bildschirmfotos. Ohne KI-Adresse: „zurzeit nicht möglich, nichts verschickt, kein Gratis-Foto verbraucht“, Knopf „Von Hand eintragen“ | `testNoSampleWithoutService` (Beispiel und Text; der Weg über den Knopf nur am Foto/Gerät) |
| N3 | Mögliche Doppelte nebeneinander, „Ist das dieselbe Sache?“; nie vorab angehakt, auch nicht über „Alle“. Vergleich mit der Liste des Raums und über mehrere Fotos hinweg | `testDuplicatesAreFound`, `testPossibleDuplicatesWaitForAnAnswer`, `testSameThingOnTwoPhotos`, `testKnownItemsAreWholeNames` |
| N4 | Sicherung geht vor: 10 neue Sachen, ein neuer Raum (ab 3 Sachen) oder Änderungen bei einer Sicherung ab 7 Tagen. Auch Akte, Räume und Summe zählen als Änderung | `testUnsavedWorkComesFirst`, `testClaimChangesCountAsUnsaved` |
| N5 | „Wie viele davon? 2 von 4“; App, PDF, Polizeiliste und Summe nehmen dieselbe Teilmenge | `testPartOfAQuantityIsClaimed`, `testRandomClaimsAddUp` |
| N6 | Alle Fotos bleiben beim Raum; Ausschnitt aus dem richtigen Foto; Typenschild kommt zur Sache; ohne sicheren Ort kein falsches Bild. Fotos im Ergebnis zum Wischen | `testEveryPhotoFindsItsPlace` |
| N7 | Belege aus Kamera, Mediathek oder PDF (bis 5 Seiten, alle im Anhang); geschützte und unlesbare Dateien werden benannt | `testPDFInvoiceBecomesReadablePages`, `testLockedPDFIsNamedAsSuch` |
| N8 | Fremde Währung bleibt in Landeswährung an der Sache, zählt in keiner Summe. Unklar: „Sind das Euro?“ | `testForeignCurrencyIsNeverEuro`, `testForeignPriceStaysOutOfTheSums` |
| K1 | C617.1 und Geräte-Kennung | `testPrivacyManifestNamesWhatTheAppUses` |
| K2 | Beide Sätze nennen Raumart, Land und Namen erfasster Sachen | **kein Test**, reiner Text |
| K3 | „laut Beleg“ nur nach „Übernehmen“, sonst „eigene Angabe, Beleg vorhanden“ | `testPriceOriginIsHonest` |
| K4 | Datenschutzseite: Zähler und Kennung bleiben im Schlüsselbund | **kein Test**, reiner Text |
| K5 | „Ich habe schon eine Sicherung“ beim Einstieg; Raumfotos, Summe und Akte kommen mit, Reihenfolge auch in leere Räume; Speicherfehler wird gemeldet | `testRestoreOnTheWelcomePage`, `testRestoreCoversEverything` (Speicherfehler ohne Test) |
| K6 | Zeilen erst beim Rollen, kleine Vorschaubilder, stille Sicherung nur nach Änderung oder nach 24 Stunden | `testListUsesSmallPictures`, `testAutoBackupOnlyAfterChanges`; **Messung am iPhone mit 300 Sachen offen** |
| K7 | Vorgeschlagene Garantie zieht mit dem Kaufdatum mit, bis sie von Hand geändert ist | `testSuggestedWarrantyFollowsThePurchaseDate` |
| K8 | Kein Wert = leere Zelle, Kaufpreis nur in seiner Spalte | `testCSVLeavesUnknownValuesEmpty` |
| K9 | Rezept erweitert (`spot_photo`, `label_photo`, eine Sache nur einmal). **Nicht veröffentlicht** | 2 Tests in `proxy/test/inventory.test.ts` |

**Dieselbe Schwäche wie N1 gesucht:** alle anderen Blätter, Menüs und die Akte hängen an der Sache oder ihrer Kennung. Die Stellen im Foto-Ergebnis beziehen sich auf eine feste Antwort, die sich nicht umordnet.

## Vor dem Hochladen
- Rezept **`inventory`** auf den Sammelzweig `claude/project-thread-hebc7k` übernehmen und veröffentlichen. Dort liegt eine Fassung ohne Stelle im Foto und Möbelform; ohne Veröffentlichung wirkt N6 nicht.

## Entscheidungen
- Fremde Beträge werden geführt, nie umgerechnet. Stehen zwei Währungen in der Summenzeile, schlägt die App keinen Betrag vor.
- Steht keine Währung auf dem Beleg, gilt Euro nur, wenn das iPhone auf ein Euro-Land eingestellt ist; sonst Nachfrage. Ein fremder Beleg ganz ohne Währungsangabe gilt auf einem deutschen iPhone deshalb weiter als Euro.
- Die Frage nach Doppelten kommt lieber einmal zu oft („Tisch“ und „Couchtisch“ werden gefragt).
- Sind alle Funde schon in der Liste, lässt sich nur das Raumfoto behalten.
- `screenshots.txt` nutzt „klein“; das gemeinsame Skript auf dem App-Zweig kennt es noch nicht (nur auf dem Prüfzweig ersetzt).

## Offen
- Bau, Tests und Fotos mit Xcode ansehen.
- Am iPhone: N1 mit echter Tastatur, Kamera und PDF aus „Dateien“, Speicher mit 300 Sachen und Fotos, Sicherung auf ein zweites iPhone, Güte der neuen Rezept-Felder mit echten Fotos.
- Name, Anschrift und E-Mail in `docs/habgut/privacy.html`.
