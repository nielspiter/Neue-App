# Habgut, Lauf 2: N9, K10 bis K14, Reste von N3 und K3

Grundlage `8aa1c84552776e912090765fd3bf5b5f1f3d2444`. Neuer Stand `2734b476e85dcb97b3c86b8465c19a7d3b2c5b27` auf `claude/pruefung-habgut`.
Prüfzweig `claude/pruef-habgut2`: `1cc3fe541f90e937e6db630a1896042dbce2d680` (nur Intel-Macs, 150 Minuten, `aktive_apps.txt`, neuere Fassung von `scripts/screenshots.sh`).

## Belege
- **Xcode:** noch kein Ergebnis. Prüflauf 52215104857, voller Fotosatz 52215122045 (4 Teile), beide gestartet. **Ansichten und App-Tests aus Lauf 1 und 2 sind weiterhin nicht übersetzt und nicht gelaufen**, nur syntaktisch gelesen. Die Läufe 52212729542 und 52212745136 sind abgebrochen (erzwungen, der normale Abbruch griff nicht); ihr App-Bau hatte noch nicht begonnen.
- **Linux, Belegpreis:** 5.000 zufällige Abläufe zu je 25 Schritten (Anzahl ändern, Beleg übernehmen, ersetzen, entfernen, Preis tippen, Sicherung einlesen), nach jedem Schritt gegen ein eigenes Modell in Cent: 746.113 Vergleiche, 0 Abweichungen. Geprüft: Gesamtbetrag, Herkunft, Summe, Tabelle, Teilmenge der Schadensakte, Sicherung. Die Angaben-Zeile des PDF nutzt denselben Betrag, das PDF selbst lief nicht.
- **Linux, übrige Summen:** 3.000 Listen, 56.658 Vergleiche, 0 Abweichungen.
- **Toleranz:** Teil und Rest dürfen zusammen einen Cent abweichen. Mein erster Durchgang meldete das 1.395-mal: Bei einem halben Cent werden beide Teile aufgerundet. Die App zeigt nie Teil und Rest nebeneinander, der ganze Betrag bleibt genau.
- **Gegenprobe** (Änderung zurücknehmen): nicht gemacht.
- **Texte:** 502 Texte in 8 Sprachen, Übersetzungen OK; nicht von Muttersprachlern gegengelesen.

## Je Punkt
| Nr. | Änderung | Test (`NachpruefungTests`) |
|---|---|---|
| N9, K3 | Der Belegbetrag steht als eigener fester Wert an der Sache (`receiptTotal`), der Stückpreis wird immer daraus gerechnet. Unter dem Preisfeld steht „Auf dem Beleg: 600,00 € für alle 4 Stück“ | `testReceiptAmountSurvivesANewCount`, `testNoCentIsLost`, `testPartOfAReceiptIsNamedAsShare`, `testOwnPriceStaysPerPiece`, `testReceiptAmountIsInTheBackup` |
| K10, N3 | `laptop` zu den seltenen Formen; gleichbedeutende Wörter (16 Gruppen, dazu „-leuchte“ = „-lampe“) | `testSameThingUnderAnotherName` |
| K11 | Rückfrage nennt die Zahl der Fotos, die nur auf dem iPhone sind und wegfallen (Raum, Sachen, Belege), und sagt, dass keine Sache wegfällt | `testRestoreSaysWhatWouldBeLost` |
| K12 | Umräumen zählt als Änderung | `testMovingToAnotherRoomIsAChange` |
| K13 | Steht die Währung nur bei einem anderen Betrag, der eine Umrechnung sein kann: „Sind das Euro?“ | `testConvertedEuroLineIsNoProof` |
| K14 | „499,- €“, „499 €“, „4 990 Kč“, „CHF 1'299.-“ in der Summenzeile | `testAmountsWithoutCents` |

## Wege des Belegpreises
| Weg | Ergebnis |
|---|---|
| Anzahl vor oder nach dem Beleg | Gesamtbetrag bleibt 600 €, je Stück neu geteilt, „laut Beleg“ |
| Teilmenge im Schadensfall | 1 von 4: 150 €, „Anteil; auf dem Beleg stehen 600,00 € für alle 4 Stück“ |
| Beleg ersetzt | Preis bleibt als „eigene Angabe, Beleg vorhanden“, bis der neue Betrag übernommen ist |
| Beleg entfernt | Preis bleibt, „eigene Angabe, ohne Beleg“ |
| Von Hand geändert | gilt je Stück, „eigene Angabe, Beleg vorhanden“ |
| Duplizieren | Belegbetrag wird nicht mitkopiert, sonst stünde der Einkauf doppelt da; der Hinweis darunter sagt es |
| Zusammenführen | gibt es in der App nicht; „Dieselbe“ ändert Anzahl und Preis nicht |
| Sicherung | Betrag geht mit und bleibt fest |
| Tabelle, PDF, Summe | der ganze Belegbetrag, auf den Cent |

## Entscheidungen
- Ist die Anzahl nur aus dem Foto gezählt, gilt ein Belegbetrag trotzdem als genau (kein „etwa“).
- Nach dem Entfernen eines Belegs über 100 € für drei bleiben 100 €. Wird danach die Anzahl geändert, zählt der Stückpreis wie angezeigt (33,33 €).
- K13 fragt eher einmal zu oft, zum Beispiel wenn nur ein Artikel ein €-Zeichen trägt.
- Ist ein Beleg über mehrere verschiedene Sachen, übernimmt die App weiter die Gesamtsumme; der Nutzer sieht sie vorher.

## Geänderte eigene Tests aus Lauf 1
Drei Tests setzen den Belegpreis jetzt über den festen Betrag statt über den früheren Schalter; ihre Aussagen sind gleich. Die älteren Tests in `HabgutTests.swift` sind unverändert.

## Fotos, auf die der Prüfer wartet
`12-doppelt-frage`, `12-beleg-fremd`, `12-beleg-frage`, `12-schaden-teil`, `12-ohne-dienst`, `01-einstieg` (Zeile „Ich habe schon eine Sicherung“); neu `12-beleg-anzahl` und `12-sicherung-rueckfrage`. Alle neuen Motive auch groß, dunkel und klein, außer `12-beleg-frage`, `12-beleg-euro` und `12-ohne-netz` (nur hell).

## Offen
- Ergebnis von Bau, Tests und Fotos.
- „Speichern gescheitert“ beim Einlesen hat weiter keinen Test.
- Vor dem Hochladen: Rezept `inventory` auf `claude/project-thread-hebc7k` übernehmen und veröffentlichen (in diesem Lauf nicht geändert).
- Am iPhone wie in Lauf 1: echte Tastatur, Kamera, PDF aus Dateien, 300 Sachen, zweites iPhone.
