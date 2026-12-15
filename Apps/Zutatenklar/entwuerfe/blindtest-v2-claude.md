# Blindtest Aussehen v2 (Claude, blind, nur Auftrag + 5 Bildschirmfotos)

Bezug: Cal AI (leicht, modern, hochwertig). Grundstil bleibt: kühl-hell, weiße Karten, SF Pro, Akzent Mandarine, schwarze Pillen-Knöpfe.

## Urteil je Bildschirm

| Bildschirm | (a) leicht/modern/hochwertig | (b) Studio oder KI-Standard | (c) Ähnlichkeit Yuka/CodeCheck/Cal AI |
|---|---|---|---|
| Start (Prüfen) | teilweise | gemischt | etwas (Cal AI) |
| Ergebnis hell | teilweise | gemischt | nein |
| Verlauf | nein | KI-Standard | nein |
| Profil | teilweise | KI-Standard | nein |
| Ergebnis dunkel | teilweise | gemischt | nein |
| **Gesamt** | **teilweise** | **gemischt (Verlauf/Profil kippen in KI-Standard)** | **etwas (Cal AI, nicht Yuka/CodeCheck)** |

### Start
- (a) teilweise: Großer, fetter Titel und die pfirsichfarbene Fotokarte wirken frisch. Darunter aber fällt der Bildschirm in ungestaltete Textzeilen auf grauem Grund zurück; Abgeschnittenes („Beispiel…“, „Nuss-Müsliriegel · B…“) wirkt billig. Das Etikett „Zutaten:“ mit Doppelpunkt ist ein Formular-Rest.
- (b) gemischt: Die Fotokarte wirkt gestaltet, der Rest (Abschnittsüberschrift + Zeile + grauer Hilfstext) ist typischer SwiftUI-Standard.
- (c) etwas: Der schwarze runde Knopf in der Mitte der Menüleiste plus großer Titel auf hellgrauem Grund erinnert deutlich an Cal AI. Yuka/CodeCheck: nein (kein Barcode, keine Punktzahl-Ampel).

### Ergebnis (hell)
- (a) teilweise: Die markierten Zutaten mit hochgestellten Nummern (wie Fußnoten) sind eigenständig und hochwertig gedacht. Aber der Kopf ist überladen: „fraglich“ riesig in Senfgelb, direkt darunter nochmal „Halal … fraglich“, dann zwei Zeilen fett-gelber Hinweis, dann graue Kleinzeile. Vier Stufen Gelb/Grau ohne klare Rangfolge. Das Senfgelb wirkt eher trüb als hochwertig.
- (b) gemischt: Fußnoten-Markierung = menschliche Idee. Viele kleine orange Textlinks und graue Mini-Metazeilen = KI-Standard.
- (c) nein.

### Verlauf
- (a) nein: Der schwächste Bildschirm. Zahlenleiste mit abgeschnittenen Beschriftungen („nicht vollständig g…“, „nichts Fragliches g…“), in der Liste abgeschnittene Status („nicht vollständig gele…“, „nichts Fragliches gef…“), Zeichen „★ □“ im Fließtext wirken wie ein Darstellungsfehler. Oben links Kamera, oben rechts Wagen + Teilen ohne erkennbare Bedeutung.
- (b) KI-Standard: Textlastige Liste, Status nur als farbiger Text, Strichliste als Zahl-Deko – wirkt zusammengesetzt statt entworfen.
- (c) nein.

### Profil
- (a) teilweise: Sauber und ruhig, aber großer Leerraum über dem Titel und unruhige Einrückung (Zeilen mit und ohne Symbol springen in der Textkante).
- (b) KI-Standard: Unveränderte iOS-Einstellungsliste; das Funkel-Symbol bei „Premium freischalten“ ist das typische KI-App-Klischee.
- (c) nein (Ähnlichkeit nur zur iOS-Einstellungs-App).

### Ergebnis (dunkel)
- (a) teilweise: Gut umgesetzt – Markierungen braun mit heller Schrift lesbar, heller Knopf unten sauber umgekehrt. Gleiche Schwächen wie hell (überladener Kopf, viele Kleinzeilen); Senfgelb auf Schwarz wirkt etwas schmutzig.
- (b) gemischt. (c) nein.

## Die 8 wichtigsten Verbesserungen (nach Wirkung)

1. **Verlauf – nichts mehr abschneiden, Status als Plakette.** Status nicht rechts neben den Namen, sondern als kleine farbige Pille (Symbol + Wort, 13 pt halbfett, Hintergrund Statusfarbe 12 % Deckkraft) in die zweite Zeile unter den Produktnamen. Datum ohne Jahr („15. Dez.“). „★ □“ entfernen; gemerkt = SF-Symbol `star.fill` 13 pt in Mandarine rechts, das leere Kästchen ganz weg. Zahlenleiste: kurze Wörter („passt nicht“, „unvollständig“, „fraglich“, „unauffällig“) zweizeilig erlaubt, alle vier Spalten in eine weiße Karte, Strichlisten durch kleinen farbigen Punkt (8 pt) ersetzen.

2. **Ergebnis – Kopf entschlacken.** Riesiges „fraglich“ behalten, aber auf 34 pt fett mit einem Statussymbol davor (z. B. `questionmark.circle.fill`). Die doppelte Zeile „Halal … fraglich“ streichen; „Halal“ als kleine graue Pille neben den Produktnamen oben. Den Hinweis „Schon am 15. Dez. … geprüft“ nicht fett-gelb, sondern als eine graue Infokarte (15 pt normal, 12 pt Innenabstand, Symbol `clock.arrow.circlepath`). Die Metazeile „Ganze Liste gelesen · 12 Zutaten …“ darunter auf eine Zeile, 13 pt, einheitliches Grau.

3. **Farben trennen: Mandarine nur für Handlungen, eigenes Bernstein für „fraglich“.** Derzeit liegen Senfgelb (Status) und Orange (Links) so nah beieinander, dass alles gleich laut wirkt. Status-Bernstein dunkler und sauberer (Richtung #B7791F hell / #E0A43A dunkel), Grün und Rot gleich satt; Mandarine ausschließlich für tippbare Dinge. Pfirsich-Markierungen in der Zutatenliste bleiben, Nummern darin in Statusfarbe.

4. **Start – eine Hauptaktion, Liste in Karten.** „Zutaten:“-Etikett streichen, Karte direkt mit „Zutatenliste fotografieren“ beginnen (20 pt halbfett), Innenabstand 20 pt. „Offene Frage“ und „Zuletzt geprüft“ jeweils in eine weiße Karte (wie oben), Abschnittstitel 15 pt halbfett statt grau-klein, Produktnamen zweizeilig statt abgeschnitten, Status als Pille wie in Nr. 1. Den Menüpunkt „Prüfen“ links und den runden Mittelknopf nicht mit fast gleichem Symbol doppeln: linken Reiter umbenennen/neues Symbol (z. B. `house`) oder entfernen.

5. **Schriftstufen festlegen und Grau-Kleintext abbauen.** Nur noch: Titel 34 fett, Abschnitt 20 halbfett, Text 17 normal, Neben-Info 13 in genau einem Grau. Auf dem Ergebnis die Zeilen „Aus der Listinta-Tabelle“ und „Tierart auf der Packung nicht angegeben.“ zu einer Zeile zusammenfassen; „Zutaten, wie gelesen“ als 15 pt halbfett statt 13 pt grau.

6. **Ergebnis – Zutaten-Erklärung als Karte, Links als Knöpfe.** Block „1 Gelatine fraglich“ in eine weiße Karte (16 pt Innenabstand, 16 pt Ecken), Nummer in einem runden Abzeichen in Markierungsfarbe statt freistehender gelber Ziffer. „Ich weiß mehr“ und „Im Lexikon“ als kleine getönte Pillen (Mandarine 12 %, 15 pt halbfett) statt nackter Textlinks. „Ganzer Text wie auf der Packung“ und „Text berichtigen und neu prüfen“ in eine gemeinsame Karte mit zwei Zeilen und Pfeil.

7. **Profil – Kante und Premium.** Entweder alle Zeilen mit Symbol (24 pt, Mandarine) oder keine, damit die Textkante nicht springt. Funkel-Symbol ersetzen (z. B. `crown` oder ohne Symbol) und „Premium freischalten“ als eigene, leicht mandarin-getönte Karte über der Abo-Liste. Leerraum über „Profil“ um ca. 40 pt verringern (gleiche Höhe wie bei „Verlauf“).

8. **Verlauf – Kopfleiste klären.** Kamera-Symbol oben links entfernen (Mittelknopf reicht). Wagen und Teilen nur zeigen, wenn sie etwas tun, und den Wagen beschriften („Einkaufsliste“) oder ins Menü „…“ legen. Schalter „Nur gemerkte Produkte“ als Filter-Pille neben das Suchfeld statt freistehender Zeile.
