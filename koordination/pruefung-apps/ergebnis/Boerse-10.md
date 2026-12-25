# Belego (Boerse): neue Oberfläche nach Entwurf H2

Zweig `claude/boerse-leitbild`, Ausgang 155106432. Endstand 8acc4f887 (Programm d4ffd6ff8, darauf nur Fotos).

## Offen, bitte zuerst lesen
1. **Beleg-Ausschnitt in Prüfen fliegt beim Öffnen ein.** Foto `9-fr-pruefen-gebuehr-offen` (Durchgang 4) zeigt ihn winzig unten links,
   oben ist Leere. Dieselbe Ansicht ist auf de, nl, 320 pt und größter Schrift richtig, auf fr im Durchgang 3 auch. Vermutung, nicht bewiesen: Foto mitten in
   der Öffnungsbewegung. Lösung: `BelegAusschnitt.fenster` in den ersten 0,6 s ohne Bewegung. Das fehlerhafte Foto liegt so im Repo.
2. Lesemoment (Bild 06): Alle Zeilen sind ganz zu sehen, aber links und rechts bleibt ein schmaler dunkler Streifen vom Tisch des
   Testfotos. Lösung: außerhalb des Papiers weiß füllen (`Leseblick.zeichne`).
Beides erst in den letzten Fotos gesehen; die vier erlaubten Durchgänge waren verbraucht, ungeprüft wurde nichts nachgebessert.

## Vorgaben und Stand
1. Oberfläche nach H2: gebaut, alle Bildschirme. Jedes Foto neben das Entwurfsbild gelegt, Befunde behoben (unten).
   - „Keine Gebühren“/„Keine Steuern“ überall statt nur „Keine“.
   - Rechenzeile über der Fußleiste ganz sichtbar (Bild 49): enger gesetzt; der doppelte Hinweis „ergibt nicht die Summe“
     entfällt, solange die Gebühr offen ist und der Unterschied schon als Vorschlag dasteht.
   - „Weitere Angaben“ und „Verwerfen“ überall in einer Zeile (auch Bild 14).
   - „netto erhalten“/„Vor Steuern“ (Bild 29): ein Satz erklärt, ob und wie sich beides unterscheidet.
   - Lesemoment: schiefe, hochkante Fotos werden gerade gerückt und zugeschnitten; Testbild so angelegt, Winkel -14 bis 90 Grad getestet.
   - „Auf dem Beleg nicht erkannt“ bricht neben der Taste nicht um; passt es nicht, steht die Taste darunter (320 pt).
2. Funktionsliste vorher aufgeschrieben und verglichen: unten.
3. Schätzungen heißen „geschätzt“/„Schätzung“, Muster-Belege tragen „Beispiel“; Rot nur bei belegtem Problem.
4. 17 neue und 13 geänderte Texte in 8 Sprachen, 8 unbenutzte entfernt; `check_strings.py`: Übersetzungen OK. Kern unverändert (kein Unterschied).
   16 neue Tests plus 1 (Name bricht vor dem Zusatz). 4 alte Tests an neue Maße angepasst, weil H2 Marker, Band und Startplan
   anders bemaßt; keine Rechenerwartung geändert. Leser und Rechenregeln unverändert. In `Rechner.swift` heißt in der Verteilung
   nach Anbieter eine Einzelaktie jetzt mit ihrem Kurznamen (Vorgabe H2), Zahlen gleich.
5. Bau, Tests, Fotos: siehe Läufe.
6. Endstand mit Fotos auf dem Zweig: 136 Fotos, eines entfernt (7-ich-franzoesisch).

## Funktionen vorher/jetzt (Liste: boerse10-design/funktionen-vorher.md, A bis T)
| Bereich | vorher | jetzt |
|---|---|---|
| Begrüßung, Frage, Startplan (A–C) | 3+3+2 | alle da |
| Leiste (D) | 6 | alle da, Erfassen zusätzlich mit großer Vorschau bei großer Schrift |
| Depot (E) | 18 | alle da |
| Erfassen (F) | 11 | alle da; ohne Rest „Mit Plus weiter auslesen“ als eigene Taste |
| Prüfen, ganzer Beleg (G, H) | 21+5 | alle da; Name antippen macht ihn zum Feld (auch per VoiceOver) |
| Belegliste, Position, Angaben, Korrektur, Verkaufte (I–M) | 4+8+13+2+1 | alle da |
| Erträge, Auswertung, Wissen (N–P) | 7+8+5 | alle da |
| Ich, Bezahlseite, Gesperrt, Blätter (Q–T) | 16+10+1+1 | alle da |

Gegenprobe durch Zählen im Programmtext: Tasten 32 auf 33, Menüs 2 auf 3, VoiceOver-Aktionen 3 auf 4, Namen 21 auf 28, Hinweise
10 auf 11, alle alten Kennungen vorhanden (neu: mitPlus). Weniger einzelne Überschriften-Markierungen, weil alle Titel einen gemeinsamen Baustein nutzen.
Der Vergleich ist am Programmtext gemacht, nicht durch Bedienen auf einem Gerät.

## Läufe (Wegwerf-Zweig claude/pruef-boerse, vier Durchgänge)
1. 51710807141: App übersetzt, eine Testzeile nicht. Fotos 51710944084: 34 Bilder, dann von mir abgebrochen (Warteschlange).
2. 51720728611: 174 Tests, 1 rot (meine Testgrenze lag im gewollten Marker), behoben.
3. 51750110307: 175 Tests grün. Fotos 51750221755: 136 von 136.
4. 51787187731: 175 Tests grün. Fotos 51787390030: 136 von 136 aufgenommen, eines fehlerhaft (oben, Punkt 1).

Auf den Fotos gefunden und behoben: fehlendes Band nach dem Speichern, fehlendes Band in Prüfen (Bild 07; in Durchgang 4 hell und
dunkel da, Ursache vermutlich dieselbe Öffnungsbewegung), abgeschnittene letzte
Zeile im Lesemoment, umbrechende Tabelle der Bezahlseite, dreizeiliger Name bei 320 pt, zu fette Aufforderungen, Pfeile, Stift, Auge,
Titel „Angaben und Buchungen“ nicht mittig, Marker bei größter Schrift über die ganze Zeile, Sperrbild zu hoch.

## Abweichungen vom Entwurf
- Fotogerät 402x874 statt 393x852: Zeilen sitzen 2 bis 3 pt anders; Blätter und Schalter haben die Form von iOS 26.
- „Beispiel“ steht zusätzlich über den Muster-Belegen (Auftrag Punkt 3).
- Von Hand: Pfeil direkt hinter „Weitere Angaben“, „Verwerfen“ daneben (Prüfer-Zusatz).
- Prüfen: Ausschnitt legt die gewählte Zeile in die Mitte, darum steht manchmal der Name statt der ISIN zuoberst; ohne Marker
  drei bis vier statt fünf Zeilen.
- Vorschlag „632,00 € − 630,50 €, 1,50 € übernehmen“ steht zusätzlich da (gab es vorher schon).
- Größte Schrift: insgesamt etwa ein Zehntel kleiner als im Entwurf, dafür weniger Umbrüche.
- Hinter dem Blatt „Depotwert“ ist der Marker im Depot weg: Er wandert ins Blatt (Funktion E18).
- „Buchungen“ in „Angaben“ zeigt wie bisher auch Ausschüttungen; im Entwurf nur Käufe.
- 320 pt: „Wofür sind die 1,50 €?“ passt in eine Zeile, im Entwurf zwei.

## Nicht geprüft
- Kein echtes iPhone: Kamera, Haptik, Kauf, Face ID und VoiceOver nicht von Hand bedient.
- 320 pt ist auf einem 375er Gerät nachgestellt (grauer Rand), echte 320er Geräte gibt es für iOS 17 nicht.
- es, it, pt ohne Fotos; nur Vollständigkeit der Texte geprüft, kein Muttersprachler.
- Lesemoment nur mit dem erzeugten Testbild, nicht mit echten Belegfotos.
