# Kern-Foto: unabhängige Prüfung von drei Kern-Commits (28.12.2026)

Grundlage 4c94e5c379f1eddfe348e12a026d3170fb0158dd, Zweig `claude/pruef-kern-foto1` (Stand per `git ls-remote` bestätigt).

| Commit | Übernehmen | schwer | mittel | klein |
|---|---|---|---|---|
| dab72d7231068524b02635feb1b9b04491e5edca Aufnahmezeit | **JA** | 0 | 0 | 3 |
| 68782e85fa61ada62a2be24090b366c8d880fc1a Schwärzung | **JA, in Rotstift und Briefklar nur zusammen mit M1** | 0 | 1 | 6 |
| 91811470ee427cc030c3d1d0f8f3069cf6d5e0d1 Preisspannen | **JA** | 0 | 0 | 1 |

Alle drei gelten erst mit grünen Kern-Tests. Lauf 52271569919 war beim Schreiben (28.12., etwa 10:40 UTC) nicht fertig: Übersetzungen und Proxy grün; Kern-Tests, GainPlate, MedizinWissen und Wiederwert liefen noch.

**Wie geprüft:** Quelltext gelesen; Suche der Schwärzung (alt gegen neu), Datumslesen und Preisspannen unter Linux gerechnet. Nur gelesen, nicht ausgeführt: Kamera, Mediathek, Bilder, Oberfläche und der Test „Zeit in keiner Anfrage“. 59 App-Zweige durchsucht (Stand 28.12.).

## 1. Aufnahmezeit
- **Verlässt das iPhone nicht über den Kern.** `analysisContext()` nimmt sie nicht auf, `RequestBody` hat kein Feld dafür, `uploadJPEG` zeichnet das Bild neu (keine Kameradaten). Kein Protokoll, keine Sicherung, kein Export im Kern liest das Feld.
- Fehlende, leere und unmögliche Angaben: `nil`. Zeitzone im Foto gilt, sonst die des iPhones. Zeitumstellung (nicht vorhandene und doppelte Stunde) ergibt einen gültigen Zeitpunkt am richtigen Tag.
- Reihenfolge stimmt auch, wenn das erste von mehreren Fotos gelöscht wird; ein neues Foto überschreibt die alte Zeit.
- Alte Daten: Der Kern speichert das Feld nicht. `restored(...)` ohne die Angabe bleibt gültig (GainPlate, Notenpult-Test).

Mängel:
- **A1 klein:** Zeiten in der Zukunft gehen durch (falsch gestellte Kamera: „2099“ wird übernommen). Tagebuch-Apps müssen das abfangen, oder der Kern gibt bei mehr als einem Tag Zukunft `nil`. Test dafür fehlt.
- **A2 klein:** Trägt ein Bildschirmfoto eine Aufnahmezeit, kommt der Moment des Bildschirmfotos an, nicht der des Essens oder Ereignisses. Der Kern unterscheidet das nicht. Apps sollen die Zeit als Vorschlag zeigen, nicht still eintragen. Am iPhone nachsehen.
- **A3 klein:** Fehlt die Zeitzone, liegt ein Foto aus einer anderen Zeitzone daneben. Unvermeidbar, im Bericht genannt.

## 2. Schwärzung
Eigene Seiten: Schulheft, Brief, Rechnung, Arztbrief, Formular; acht Sprachen; gerade, schief (bis 3,4 Grad), enge Spalten, große Schrift; Wörter von Rotstift, Briefklar, MedizinWissen und eine gemischte Liste. MedizinWissen nur 632 Angaben, weil die Liste mit 7.316 Stichwörtern langsam rechnet (alt und neu gleich langsam).

| | Persönliches | offen vorher | offen nachher | davon neu offen | Harmloses | verdeckt vorher | nachher |
|---|---|---|---|---|---|---|---|
| alle Seiten | 115.137 | 80.691 | 78.826 | 70 | 153.645 | 19.207 | 14.615 |
| Rotstift | 38.066 | 22.663 | 21.913 | 39 | 51.007 | 8.586 | 6.476 |
| Briefklar | 38.305 | 37.366 | 37.352 | 0 | 50.892 | 595 | 481 |
| MedizinWissen | 632 | 448 | 444 | 0 | 839 | 81 | 67 |
| gemischte Liste | 38.134 | 20.214 | 19.117 | 31 | 50.907 | 9.945 | 7.591 |

Die vielen offenen Angaben sind kein neuer Fehler: Sie stehen ohne passendes Feldwort auf der Seite oder die App sucht das Feld mit Absicht nicht (Briefklar deckt nur Geburtsdatum und Versicherungsnummern).

**Neu offen haben nur zwei Ursachen** (S1 und S2). Der absichtlich eingebaute Name „Lees van den Berg“ macht den größten Teil aus. Der Satz des Bauers „nichts offen, was vorher schwarz war“ stimmt also nicht ganz.

Mängel:
- **M1 mittel: Zwei App-Tests passen nicht mehr.** Der Bauer schreibt, die Apps müssten nichts tun; für den App-Code stimmt das, für die Tests nicht. Beides unter Linux mit den Wörtern der Apps nachgerechnet:
  - Rotstift, `SchwaerzungTests.testKnownGapsBelowEmptyFields`: erwartet, dass „Lindenweg 12“ unter „Anschrift“ offen bleibt (`XCTExpectFailure`). Jetzt ist es schwarz, der erwartete Fehler bleibt aus, der Test wird rot. Zeile in eine normale Prüfung umwandeln.
  - Briefklar, `NachpruefungKernTests.testLetterheadBarsLeaveDeadlinesReadable`: erwartet „Datum: 20.11.2026“ neben der Versichertennummer schwarz. Jetzt bleibt es lesbar (gewollt und besser). Erwartung anpassen. Ab 2028 wäre es wieder schwarz, weil die Regel das laufende Jahr nimmt: im Test `year: 2026` angeben.
- **S1 klein:** Nachnamen, die wie eine Aufforderung aussehen, mit klein geschriebenem Zusatz: „Lees van den Berg“, „Kies van Dijk“, „Leggi di Marco“ gelten rechts neben einem Feld als Aufgabe und bleiben offen. Selten. Lösung: keine Aufgabe, wenn auf das Verb „van, von, de, di, dos, le …“ und später ein großes Wort folgt.
- **S2 klein:** Sehr große Handschrift auf der Schreiblinie, die nicht erkannt wurde und in die zweite Spalte hineinläuft, ist am Ende sichtbar (12 Fälle, 50 bis 69 % bleiben schwarz). Ebenso nicht erkannte Handschrift rechts hinter der letzten Aufgabe, dort war früher alles schwarz.
- **S3 klein:** Klein geschriebene Namen hinter einer Aufgabe bleiben offen: „Aufgabe 2: mia muster“, „Opdracht 3: van mia jansen“, „Wer ist mia muster?“. Groß geschriebene Vor- und Nachnamen bleiben schwarz.
- **S4 klein:** Bekannte Restlücke „Muster, 3. Mai 2026“, siehe unten.
- **S5 klein:** Unter „Anschrift“ gilt jede kurze Zeile mit Zahl als Teil der Anschrift, bis vier Zeilen. In Arztbriefen verdeckt das Werte wie „RR 130/80“ oder „Metformin 500 mg“ (Harmloses dort 3.581 vorher, 3.835 nachher, als einzige Seitenart mehr).
- **S6 klein:** Steht das Briefdatum nicht auf Höhe des Worts „Anschrift“, sondern auf Höhe der ersten Zeile darunter, bleibt es schwarz (8 von 8 Sprachen). Wegtippen hilft.

### Restlücke „Muster, 3. Mai 2026“: Empfehlung
**Vertretbar, kein Grund zum Warten.** Es braucht einen Namen, ein Datum aus diesem oder dem Vorjahr und die Lage genau neben „Anschrift“; wirklich vorkommen kann es fast nur bei Geburtsdaten von Säuglingen. Briefklar ist mit seiner Wortliste nicht betroffen.

Gemessen, acht Sprachen, Datum neben „Anschrift“, Block mit Name, Straße, Ort (1 von 8 ist immer schwarz):

| Wort vor dem Datum | heute | Regel „steht im Namen oder in der Anschrift“ | nur Zeilen ohne Zahl | alle Briefdaten zu |
|---|---|---|---|---|
| Absenderort gleich Wohnort (harmlos) | 1 | **8** | 1 | 8 |
| anderer Ort (harmlos) | 1 | 1 | 1 | 8 |
| Nachname oder Vorname aus dem Block | 1 | 8 | 8 | 8 |
| Kind, das nicht im Block steht | 1 | 1 | 1 | 8 |

**Empfehlung: die Regel mit dem nächsten Kern-Bau aufnehmen, aber nur gegen überdeckte Zeilen ohne Zahl vergleichen (also den Namen), nicht gegen die ganze Anschrift.** Sonst wird jeder Brief aus dem eigenen Ort wieder schwarz. Das ist besser, als alle Briefdaten zu verdecken: Es schließt die Lücke für Namen aus dem Block und lässt das Datum lesbar. Offen bliebe nur ein Name, der sonst nirgends auf dem Blatt überdeckt ist.

## 3. Preisspannen
- 1.881 Fälle gegen `NumberFormatter`: 19 Schreibweisen (acht Sprachen samt Ländern), neun Währungen (Euro, Dollar, Pfund, Franken, Zloty, Kronen, Real, Yen), von 0 bis 9 Billiarden. **Keine Abweichung.**
- Gleiche und gleich gerundete Beträge stehen einmal da; null, negativ, „keine Zahl“ und unendlich ohne Absturz.
- Portugiesisch wie in Portugal auch in `Money.format`: **bricht keine App und keinen gefundenen Test.** Wiederwert vergleicht mit `Money.format` selbst; Fundwert nimmt schon `pt_PT`. Kartenwert ebenso ohne feste Erwartung.
- **P1 klein:** Auf einem brasilianischen iPhone steht jetzt „150 R$“ statt „R$ 150“. Die Texte sind für Portugal geschrieben, daher vertretbar.
- Hinweis: „1250–12.500 €“ auf Spanisch und „1250–12 500 €“ auf Portugiesisch und Polnisch sind die Regel des Systems, kein Fehler.

## 4. Verträglichkeit
- Gesucht in `Apps/*/Sources/*.swift` von 59 App-Zweigen, Gegenprobe `ScanFlowConfig(`: 43 Treffer in 38 Apps, die Suche greift also.
- `ScanResult(` wird in keiner App selbst gebaut. `PendingScan.restored(` nur in GainPlate (und im Notenpult-Test), beide ohne `capturedAt`: übersetzt durch den Vorgabewert unverändert. `Money.range` in Wiederwert (3), `Money.format` in Wiederwert, Fundwert, Kartenwert: Namen und Vorgabewerte gleich. Handfest hat ein eigenes `Money`, wie bisher.
- Kein alter Kern-Test wurde geändert oder abgeschwächt; es kamen nur drei Testdateien dazu.
- Beim Lesen kein Typfehler-Muster gefunden. `PendingScan` bleibt `@MainActor`, der Test dazu ist ausgezeichnet, `CaptureDate` und `SecondColumn` haben keinen veränderlichen Zustand. Das Urteil hat der Übersetzer auf dem Mac.
- Probe-Zusammenführung mit 12 App-Zweigen: Commit 1 und 3 überall ohne Konflikt. Commit 2 ohne Konflikt in Briefklar, Rotstift, MedizinWissen; in den anderen neun Konflikt in `Redaction.swift`, weil dort die fünf früheren Kern-Commits fehlen. **Commit 2 nie ohne diese fünf.**
- Mit 81a980115 (getippter Text) gibt es Konflikte in `ScanFlow.swift` und `PendingScan.swift`: beide Felder behalten.

## Offen
- Ergebnis von Lauf 52271569919. Rotstift und Briefklar baut er nicht; M1 zeigt sich dort also nicht.
- Am iPhone: Mediathek-Foto mit und ohne Zeitzone, Bildschirmfoto, Schwärzung an echten schiefen Blättern.

## Kern-Paket 1 (28.12.2026)

Geprüft: `claude/pruef-kern-paket1`, e192a9dbcde3c51c50b347997dbdcf55f5aea83c gegen 870de4ef400432dcd8a17221da86944d56ae6c23.

**Übernehmen: JA, sobald die Kern-Tests im Lauf 52277748630 grün sind.** Sie liefen bei Abgabe noch, ebenso die Bauten GainPlate und Wiederwert. Kein schwerer, kein mittlerer Mangel im Kern. Auf Linux lassen sich die Kern-Oberfläche (SwiftUI) und die App-Bauten nicht übersetzen; dort ist nur gelesen und die Schreibweise geprüft.

**1. Inhalt.** 13 von 14 Commits sind zeichengleich mit den geprüften (Vergleich über patch-id). a513771eb fehlt zu Recht, es ist derselbe Inhalt wie 3632b5fb7. Abweichend ist nur dab72d723 → cb425b081 durch die Konflikte in `ScanFlow.swift` und `PendingScan.swift`. Gelesen: Notiz und Aufnahmezeit werden beide angelegt, übergeben und beim Wiederaufnehmen zurückgeholt; beide haben Vorgabewerte, alte Aufrufe und alte gespeicherte Antworten bleiben gültig. Außerhalb von `Packages/PhotoCore` ändert das Paket nichts; der Ordner ist auf d90a38913 (Lauf) und e192a9dbc derselbe.

**2. d90a38913.**
- Name neben Datum: Die Regel verdeckt nur zusätzlich, sie öffnet nichts. 960 Zufallsseiten (8 Sprachen, Kern- und Schulwörter) gegen 91811470e: keine Person neu offen, kein harmloser Text neu verdeckt. Die 14 Tests zur Schwärzung laufen auf Linux ohne Fehler.
- Gezielte Fälle: Nachname, Doppelname, Großschreibung, ß/ss neben dem Datum sind jetzt zu. Briefdaten mit dem eigenen Ort bleiben lesbar, wenn die Postleitzahl in derselben Zeile steht.
- K1 klein: Steht der Ort ohne Zahl in einer verdeckten Zeile („Wohnort: Graz“, „Schule: Volksschule Graz“, „Leeds“ über der Postleitzahl), wird „Graz, 14.12.2026“ mit verdeckt. Richtung ist sicher, der Balken lässt sich wegtippen.
- K2 klein: Offen bleibt der Name neben dem Datum, wenn die Namenszeile eine Zahl enthält („Patient: Probst, Erika, geb. 4.2.1951“), bei ü/ue, ł/l, Lesefehlern und Namen, die nicht im Block stehen. Selten, schon vor diesem Commit so.
- Zukunft: Eine echte Zeit geht verloren, wenn die Kamera-Uhr vorgeht (etwa noch Sommerzeit, Foto jünger als eine Stunde), ein Foto ohne Zeitzone weiter östlich entstand und gleich eingelesen wird, oder das iPhone nachgeht. Folge ist nur „keine Angabe“; das Foto ist dann meist ganz frisch. Nicht schlimm. iPhone-Fotos nennen ihre Zeitzone. Falsche Zeiten in der Vergangenheit erkennt die Regel nicht, deshalb bleibt es ein änderbarer Vorschlag.

**3. Zwischenspeicher und Schwärzung.** Der Schlüssel enthält die Bilddaten, wie sie gesendet werden, also mit den Balken. Ein anders geschwärztes Bild hat einen anderen Schlüssel; eine alte Antwort dazu wird nicht gezeigt.
- K3 klein: Die Rezeptfassung steckt nicht im Schlüssel. Nach einer Änderung am Rezept kommt für dasselbe Bild bis zu 14 Tage die alte Antwort.
- K4 klein: Einträge mit einem Datum in der Zukunft (iPhone-Uhr war vorgestellt) laufen erst 14 Tage nach diesem Datum ab.

**4. Anleitung.** Durchgespielt mit Ketoblick (ohne Konflikt), Menüwahl, Briefklar und GainPlate, bis zum Lösen auch Grünteller und Zeilenweise. Nach dem Lösen in den ersten vier: keine Marken, Swift-Schreibweise und `check_strings.py` in Ordnung. Nachgerechnet für die 48 Zweige aus der App-Liste in ABLAUF.md: 41 ohne Konflikt, 7 mit; dazu Menüwahl und Grünteller auf ihren neuen Zweigen. Das sind genau die neun Apps der Anleitung. Menüwahls `ScanFlow.swift` darf wirklich nicht ersetzt werden (eigene Bezahlseite). Der Falle-Befehl findet in GainPlate genau die zwei stehen gebliebenen Aufrufe. Die Anpassung des Briefklar-Tests stimmt.

In der Anleitung berichtigt: normale Meldungen von git, `git add` nach dem Lösen, genaue Lösung für GainPlate, Menüwahl und Zeilenweise, leerer cherry-pick (`--skip`, trat bei Ketoblick auf). Damit reicht sie ohne Rückfrage.

**5. Fehlte, jetzt in der Anleitung.**
- Fertiger Datenschutzsatz in acht Sprachen (aus Menüwahl, ohne Besuche), dazu die Bedingung, dass die App über den Kern löscht. `AIConsent.withdraw()` allein leert den Speicher nicht.
- Vorlage für den Balken-Absatz im KI-Rezept, `version` hochzählen, zentral veröffentlichen vor dem Hochladen. MedizinWissen und Autolupe haben noch keinen solchen Absatz.
- `PrivacyInfo.xcprivacy`: Geräte-Kennung und Datei-Zeitstempel.
