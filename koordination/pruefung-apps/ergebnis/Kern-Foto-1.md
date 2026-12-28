# Kern-Foto-1: Aufnahmezeit, Schwärzung, Preisspannen (28.12.2026)

Grundlage 4c94e5c379f1eddfe348e12a026d3170fb0158dd, Zweig `claude/pruef-kern-foto1`, nur Kern-Dateien und Kern-Tests.

| Nr. | Commit | Inhalt |
|---|---|---|
| 1 | dab72d7231068524b02635feb1b9b04491e5edca | Aufnahmezeit (Fund 28) |
| 2 | 68782e85fa61ada62a2be24090b366c8d880fc1a | Schwärzung (Fund 35) |
| 3 | 91811470ee427cc030c3d1d0f8f3069cf6d5e0d1 | Preisspannen `Money.range` (Nachtrag) |

Prüflauf: CI 52271569919, von Hand gestartet auf 91811470ee427cc030c3d1d0f8f3069cf6d5e0d1, beim Schreiben wartend. Er baut auch die Apps aus `scripts/aktive_apps.txt` (GainPlate, Wiederwert, MedizinWissen).

**Was unter Linux gerechnet wurde:** Lesen der Zeitangabe, die ganze Suche der Schwärzung (alte und neue Kern-Tests dazu, ohne die zwei mit Bildern und Fingerbewegung) und die Preisspannen, jeweils ohne roten Test. **Was nur der Mac prüfen kann:** alles mit Oberfläche und Bildern, also `CaptureView`, `ScanFlowView`, `PendingScan`, das Lesen aus der Foto-Datei und der Test, dass die Zeit in keiner Anfrage steht. Davon ist bisher nur die Schreibweise geprüft, nicht übersetzt.

## 1. Aufnahmezeit
- Neu: `ScanResult.capturedAt`, `PendingScan.capturedAt` (beide `Date?`, Hauptfoto), Vorgabewert `capturedAt: nil` bei `PendingScan.restored(...)`, öffentlich `ImagePrep.captureDate(data:)`.
- Kamerafoto: Moment des Auslösens. Mediathek: nur die Aufnahmezeit im Foto, nicht Bearbeitung oder Speichern. Keine, leere oder unmögliche Angabe: `nil`.
- Zeitzone aus dem Foto, falls genannt; sonst gilt die Uhrzeit in der Zeitzone des iPhones.
- Nie in der Anfrage: Die Angaben für die KI entstehen ohne dieses Feld. Der Test liest Adresse, Kopfzeilen, Angaben und Bilder der Anfrage.
- Der Kern speichert selbst keine Aufnahmen; alte Sicherungen der Apps bleiben unberührt.

## 2. Schwärzung
**(a)** Der Balken endet kurz vor der zweiten Spalte, wenn dort sicher nichts Persönliches steht: Rechnung, Aufgabe mit Nummer, Arbeitsauftrag, Frage, Betrag, Überschrift, Briefdatum mit Ort. Alles Unbekannte bleibt schwarz, auch die Lücke davor (dort kann nicht erkannte Handschrift stehen). Er wird also nicht so kurz wie die erkannte Zeile. Steht hinter der Aufgabe noch etwas Unklares, reicht er weiter bis zum Rand.
**(b)** Straße mit Hausnummer unter "Anschrift" (acht Sprachen) wird schwarz, auch unter "Name". Unter "Anschrift" zählt der ganze Block (bis vier Zeilen), auch wenn rechts daneben das Datum steht.
**(c) weggelassen.** Gemessen mit 21 harmlosen und 26 persönlichen Sätzen, heute alle schwarz:

| Regel | harmlos frei | persönlich offen |
|---|---|---|
| nach dem Feldwort klein weiter | 20 von 21 | 26 von 26 |
| dazu ohne "ist, heißt, von …" | 18 von 21 | 9 von 26 |
| dazu danach nichts Großgeschriebenes | 14 von 21 | 1 von 26 ("die klasse besucht mia muster") |

Klein geschriebene Namen (Kinderschrift) lassen sich am Satzbau nicht erkennen. Deshalb bleibt es beim Balken, den man wegtippen kann.

**Messwerte (eigene Seiten, acht Sprachen, vorher ist 4c94e5c37):**

| Seiten | Persönliches offen vorher | nachher | Harmloses verdeckt vorher | nachher |
|---|---|---|---|---|
| Schulheft, zwei Spalten | 60 von 204 | 0 | 272 von 272 | 32 |
| Brief, Datum rechts | 114 von 192 | 0 | 128 von 128 | 85 |
| Persönliches rechts (55 Formen) | 0 von 9.240 | 0 | 1.320 von 1.320 | 1.320 |
| 8.000 Zufallsseiten, schief | 19.910 von 50.791 | 18.084 | 20.902 von 40.446 | 17.063 |

- Auf den Zufallsseiten war nichts offen, was vorher ganz schwarz war. Ein früherer Lauf fand solche Fälle auf schiefen Fotos; sie sind behoben und haben einen Test. Die hohe Zahl offener Angaben dort kommt daher, dass viele ohne Feldwort irgendwo auf der Seite stehen; das sucht der Kern nicht.
- Die 32 im Schulheft sind Zeilen wie "Datum: 3.5.2026", in der Schulliste selbst ein Feld.
- Brief, 85 weiter verdeckt: Ein bloßes "03.05.2026" oder "3 May 2026" kann ein Geburtsdatum sein; dazu "Datum: …" (in der Testliste ein Feld) und Daten neben einer Kundennummer ohne "den/le/…".
- "Persönliches rechts": Dort steht das Harmlose immer zwischen zwei persönlichen Angaben, das Verdecken ist gewollt.

**Bekannte Restlücke:** "Muster, 3. Mai 2026" rechts neben einer Anschrift ist von "Wien, 3. Mai 2026" nicht zu unterscheiden und bliebe offen, vorher war es schwarz. Es gilt nur neben einer erkannten Anschrift, nur mit einem einzelnen Wort vor dem Komma und nur für dieses und das vorige Jahr. Die Messseiten enthalten diese Form nicht. Wer das nicht will, streicht in `SecondColumn.isLetterDate` den Fall `.address`; dann bleibt jedes Briefdatum verdeckt.

## 3. Preisspannen
- Vorher en "150–€400", nl "150–€ 400", pt "150–€ 400"; auch "150–$400", "150–£400", "150–CHF 400". Jetzt "€150–400", "€ 150–400", "150–400 €", "$150–400", "£150–400", "CHF 150–400", "150–400 zł".
- Gleiche Beträge (auch nach dem Runden) stehen einzeln da: "150 €".
- 13 Schreibweisen mal 5 Währungen mal 5 Spannen stimmen unter Linux mit `NumberFormatter` überein. Mit dem alten Code werden die Tests rot.
- Portugiesisch folgt immer Portugal, auch auf einem brasilianischen iPhone. Das gilt auch für `Money.format`, sonst stünden zwei Schreibweisen nebeneinander.

## Was die Apps beim Übernehmen tun
- Alle: nichts am Code nötig. Commit 2 nur zusammen mit den fünf Kern-Commits bis 4c94e5c37.
- Tagebuch-Apps: `result.capturedAt` als Vorschlag für Tag und Uhrzeit nehmen, bei `nil` fragen oder jetzt. Wer Auswertungen selbst sichert (GainPlate), speichert das Datum als freiwilliges Feld mit und gibt es an `restored(...)`; danach den Behelf mit der Bildgröße (K13) entfernen.
- Apps mit eigener Fotoauswahl: `ImagePrep.captureDate(data:)` benutzen. Das Datum nie in `context` legen.
- Briefklar, Rotstift: Der Kern kennt "Anschrift" nicht als Feldwort. Wer die Anschrift verdecken will, trägt sie in `keywords` ein.
- Hinweistexte, die "bis zum rechten Rand" sagen, anpassen.
- Fundwert: Die eigene `Geld.range` kann bleiben oder auf den Kern zurück. Bei gleichen Beträgen zeigt der Kern nur einen.
- Tests, die eine alte Spanne wie "150–€400" fest erwarten, anpassen (in Fundwert, Handfest, Wiederwert, Verkaufsklar keine gefunden).

## Offen
- Ergebnis von Lauf 52271569919, unabhängige Prüfung.
- Am echten iPhone: Foto aus der Mediathek mit und ohne Zeitzone; ob die Fotoauswahl die Aufnahmezeit immer mitliefert.
- `ScanFailure` und `presetImages` tragen keine Aufnahmezeit (nicht beauftragt): Bei einem behaltenen Entwurf geht sie verloren.
- Die Kern-Commits für den getippten Text (Fund 24) ändern dieselbe Stelle in `ScanResult`; beim Zusammenführen beide Felder behalten.
