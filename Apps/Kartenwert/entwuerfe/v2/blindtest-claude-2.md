# Blindtest Design – Kartenwert v2 (ist2), Prüfer: Claude (2)

Geprüft wurden nur die 8 Bilder in `entwuerfe/v2/ist2/`. Code, Repo und frühere Berichte habe ich nicht angesehen.
Graue Fotos und Inter statt SF Pro habe ich nicht abgewertet.

Gesamteindruck: Die Grundlage stimmt. Der Hintergrund ist hell, die Karten sind weiß und weich gerundet, die großen Zahlen leicht (Start, Ordner, Ergebnis, Münze) und es gibt keine Serifen und kein Beige. Was fehlt, ist der letzte Schliff, der ein Studio-Design von einer Vorlage unterscheidet. Gemeint sind dunkle Balken (Wert-Diagramm, Seltenheit, Zähler), zu viele fette Überschriften pro Bild, doppelt gezeigte Zahlen und ein roter Scan-Knopf über die volle Breite, der dauerhaft über der Menüleiste steht. Dieser Knopf ist das bekannteste Muster typischer KI-Foto-Apps. Rot wird außerdem gleichzeitig als Knopf-, Warn- und Sicherheitsfarbe benutzt.

## 1. Bewertung je Bild

Bestanden nur bei (a) ja, (b) menschlich, (c) nein.

| Bild | (a) leicht/modern/hochwertig wie Cal AI | (b) Studio oder KI-Standard | (c) ähnelt typischer KI-Foto-App | Bestanden | Konkrete Mängel |
|---|---|---|---|---|---|
| 1 Start | teils | KI-Standard | ja | nein | Zwei Hauptaktionen (Karte „Bestimmen“ mit rosa Kamerakreis und roter Scan-Leiste unten). Die Spanne steht doppelt: als Zahl 1.740–1.900 € und darunter als Text „1.740 € bis 1.900 €“. Zähler-Striche „3 von 5“ sind dunkel (#333). Der Titel „Valtago“ ist sehr fett. Die Liste „Zuletzt bestimmt“ hat keine Vorschaubilder. Die graue Marke „Ein paar Euro“ tritt mit dem Preis in Konkurrenz. |
| 2 Ausgabe | nein | KI-Standard | ja | nein | Oben wird eine Karte unter der Leiste angeschnitten. Vier fette Überschriften stehen in Konkurrenz („Glutdrache …“, „Welche Ausgabe …“, „Siehst du das …“, „Noch offen“). „Ich weiß nicht“ und „Selbst eintragen“ sehen aus wie normaler Text, nicht wie Knöpfe. Die Karte „Noch offen“ ist eine große leere Fläche. Ja/Nein sind 56pt-Pillen mit Rahmen und wirken klobig. Der rote Hauptknopf ist aktiv, obwohl noch nichts entschieden ist (rein optisch: zu laut). |
| 3 Sammlung Raster | teils | teils | teils | nein | Die Filter-Reihe läuft unter den Sortierknopf („Sa…“ abgeschnitten). Der Filter „Alle“ ist schwarz gefüllt und damit eine zweite Akzentfarbe. Die Zähler ×4/×3 und der Stern sitzen auf dunklen Kreisen. Namen sind abgeschnitten („Torjäger 1996, R…“). Preise sind uneinheitlich: „48 €“ fett 17pt neben „etwa 10–16 €“ in 11pt grau. Die Zustandsmarken NM/EX/GD sind Großbuchstaben-Kürzel in grauen Kästchen. Oben steht eine leere Leiste mit nur einem Teilen-Symbol. |
| 4 Ordner | teils | KI-Standard | teils | nein | Das Suchfeld steht über dem großen Titel (iOS-Gewohnheit ist umgekehrt). Die Spanne steht wieder doppelt. Vier graue Infozeilen unter der Zahl machen die Karte voll. Der Füllstand-Balken ist dunkel. Das rote Teilen-Symbol steht allein in der Ecke. Das Ordner-Symbol ist schwarz, linear und wirkt wie Standard-Symbolik. |
| 5 Ergebnis | teils | teils | teils | nein | Die Seltenheitsbalken sind dick und dunkel (#2B2B2B). Die drei roten Punkte bei „Recht sicher“ lesen sich als Warnung. Der Titel 28pt in Heavy wirkt plump. „Ein paar Euro“ als Marke und „Vermutlich ein paar Euro wert“ daneben sagen dasselbe. Die Spanne steht doppelt („10 € bis 16 €“). Der rote Spannen-Balken ist zu dick (ca. 10pt). Die gute leichte Hauptzahl ist das stärkste Element der ganzen App. |
| 6 Profil | teils | KI-Standard | nein | nein | Der Hintergrund ist lila-grau (#F2F2F7) statt wie sonst grau-weiß, also uneinheitlich. „Premium ansehen“ ist eine große umrandete Pille und wirkt klobig. Die Zahl „35 €“ in grau neben einem Stepper ist zu schwach. „kein Wochenabo“ steht rechts oben als Etikett ohne Bezug. Insgesamt eine reine Einstellungsliste ohne eigene Handschrift. |
| 7 Wert | nein | KI-Standard | ja | nein | Ein schwarzer Dezember-Balken: dunkle, dicke Balken sind ausdrücklich verboten. Die Achse beginnt bei 0, deshalb sind alle Balken gleich hoch und das Diagramm sagt nichts. Die Achsenbeschriftung steht rechts in 1.000er-Schritten ohne €. „etwa +45 € … +80 €“ ist fett und eng. Hier ist es am stärksten PowerPoint-Optik. |
| 8 Münze | teils | teils | teils | nein | Der Titel bricht in 2 Zeilen à 28pt Heavy um. „Prägezeichen A“ bricht um, das „A“ steht allein. Der Seltenheitsbalken hat ein dunkles Segment. Rote Sicherheitspunkte. Die Marke und der Satz „ein paar Euro“ stehen doppelt. Die Zustandstabelle wird vom Knopfbereich abgeschnitten, ohne Übergang. |

**Bestanden: 0 von 8.** Nahe dran sind 5 und 8 (mit Änderungen 2, 3 und 5 unten bestanden) sowie 6 (mit Änderung 8).

## 2. Punkte

A Hauptaufgabe 25 · B Lesbarkeit 20 · C Ehrlichkeit 15 · D vertrauter Ablauf 10 · E Eigenständigkeit/kein KI-Look 20 · F in SwiftUI baubar 10

| Bild | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| 1 Start | 20 | 15 | 12 | 9 | 10 | 9 | 75 |
| 2 Ausgabe | 17 | 12 | 13 | 7 | 11 | 9 | 69 |
| 3 Sammlung Raster | 19 | 13 | 12 | 8 | 12 | 9 | 73 |
| 4 Ordner | 19 | 14 | 14 | 7 | 12 | 9 | 75 |
| 5 Ergebnis | 22 | 16 | 13 | 9 | 13 | 9 | 82 |
| 6 Profil | 20 | 17 | 13 | 9 | 12 | 10 | 81 |
| 7 Wert | 18 | 15 | 14 | 8 | 9 | 9 | 73 |
| 8 Münze | 21 | 15 | 13 | 9 | 13 | 9 | 80 |
| **Summe** | | | | | | | **608** |
| **Schnitt** | | | | | | | **76,0** |

Ehrlichkeit (C) verliert überall Punkte aus demselben Grund: Unsicherheit wird rot dargestellt (Punkte, Balken). So wirkt „recht sicher“ wie ein Alarm, und der Preis-Balken bekommt dieselbe Farbe wie der Kaufknopf.

## 3. Die 8 wichtigsten Änderungen (nur Aussehen)

| # | Bild | Priorität | Änderung mit Zielwerten |
|---|---|---|---|
| 1 | 7 | hoch | Wert-Diagramm: schwarzen Balken entfernen. Vergangene Balken in Akzent mit 18 % Deckkraft, den aktuellen Monat in voller Akzentfarbe. Balkenbreite 28pt, Ecken oben 6pt, Abstand 14pt. Die Achse beginnt nicht bei 0, sondern bei etwa 90 % des Kleinstwerts, alternativ eine Linie mit 2pt und Fläche in Akzent 8 %. Hilfslinien 0,5pt #E6E8EC, Achsentext 11pt #9AA0A6 mit „€“. „etwa +45 € … +80 €“ in 15pt Medium #1C1C1E. |
| 2 | 1, 4, 5, 8 | hoch | Doppelte Spannen-Zeile („1.740 € bis 1.900 €“) als Text löschen und dafür an die Balken-Enden setzen: links und rechts 12pt Regular #8E8E93. Der Spannen-Balken wird 6pt hoch statt ca. 10pt. Spur #ECEEF1, markierter Bereich Akzent, Ecken 3pt. Abstand Zahl zu Balken 12pt, Balken zu Enden 6pt. |
| 3 | 1, 4, 5, 8 | hoch | Alle dunklen Balken (Seltenheit, Zähler „3 von 5“, Füllstand) auf 4pt Höhe und 3pt Lücke umstellen. Gefüllt in Akzent, leer #E9EBEF. Sicherheitspunkte nicht rot, sondern 6pt-Punkte in #1C1C1E / #D1D5DB oder in Akzent. Rot (#D92D20) gibt es nur noch für echte Fehler. |
| 4 | alle | hoch | Schriftstufen festlegen. Großer Titel 34pt Bold. Kartentitel 22pt Semibold (statt 28pt Heavy). Abschnittstitel 17pt Semibold. Fließtext 15pt Regular #3C3F44. Nebentext 13pt #8E8E93. Hauptzahl 44pt Light, Ziffern tabellarisch. Höchstens eine Überschrift ≥ 22pt je Bildschirmhöhe. Bild 2: „Welche Ausgabe …“ 22pt Semibold, Frage 20pt Semibold, „Noch offen“ 17pt Semibold. Bild 8: kein allein stehendes Wort am Zeilenende (geschütztes Leerzeichen bei „Prägezeichen A“). |
| 5 | 1, 3, 4, 5, 7, 8 | hoch | Den dauerhaften Scan-Knopf leichter machen: 50pt hoch statt ca. 56pt, Ecken 25pt, 17pt Semibold, seitlich 20pt Abstand, darüber ein Verlauf von #F6F7F9 mit 0 % auf 100 % über 24pt statt einer harten Kante. Auf Start bekommt die Karte „Bestimmen“ einen neutralen Kamerakreis (48pt, #F1F2F4, Symbol in Akzent), damit es nicht zwei rote Hauptaktionen gibt. |
| 6 | 2 | mittel | Ausgabe-Frage: Ja/Nein als 48pt-Knöpfe, Fläche #F1F2F4 ohne Rahmen, 17pt Medium, Abstand 12pt. „Ich weiß nicht …“ und „Selbst eintragen“ in Akzent, 15pt Medium, je 44pt Tippfläche. Die leere Karte „Noch offen“ auf 72pt Höhe mit 15pt Text verkleinern. Die oben angeschnittene Karte ausblenden, 8pt Abstand unter der Leiste mit Kanten-Ausblendung. Den roten Hauptknopf bis zur Antwort mit 40 % Deckkraft zeigen. |
| 7 | 3 | mittel | Den Filter „Alle“ statt schwarz in Akzent mit 10 % Fläche und Akzent-Text zeigen, andere Filter in #FFFFFF mit 0,5pt #E3E5E8 und 36pt Höhe. Die Filter-Reihe rechts 24pt ausblenden, den Sortierknopf mit 12pt Abstand daneben. Die Marken ×4/×3/★ in Weiß 90 % mit Unschärfe, Text 12pt Semibold #1C1C1E, ohne dunklen Kreis. Zustandsmarken 11pt Medium, #F1F2F4 / #5B5F66, Ecken 6pt. Preis einheitlich 15pt Semibold, eine Spanne darf zwei Zeilen haben, Name höchstens 2 Zeilen. |
| 8 | alle, besonders 4 und 6 | mittel | Einheitlicher Hintergrund #F6F7F9 auf allen Bildern (Profil bekommt nicht mehr #F2F2F7). Karten #FFFFFF, Ecken 20pt, kein Rahmen, Schatten 0/1/3 rgba(0,0,0,0.04). Außenrand 16pt, Innenrand 20pt, 16pt zwischen Karten und 28pt vor Abschnittstiteln. Bild 4: Suchfeld unter den großen Titel (36pt hoch, #ECEEF1). Bild 6: „Premium ansehen“ als 44pt-Textknopf in Akzent statt großer umrandeter Pille, „35 €“ in 17pt #1C1C1E. |

## 4. Akzentfarbe

Das verwendete Rot liegt etwa bei #D7263D. Es ist **nicht** die beste einzelne Akzentfarbe für diese App.

- In einer Wert-App bedeutet Rot „Verlust, Fehler, Achtung“. Hier steht es aber auf Kaufknopf, Preis-Spanne, Sicherheitspunkten und „ändern“. Dadurch liest sich eine gute Nachricht („recht sicher“, „10–16 €“) wie eine Warnung.
- Eine echte Fehler- oder Verlustfarbe bleibt so nicht mehr frei (z. B. „Wert gefallen“ oder „Fälschung möglich“).
- Ein großes rotes Feld über die volle Breite ist das Erkennungszeichen vieler schneller KI-Scanner-Apps.

**Vorschlag: #2F5BEA (klares Blau).** Auf Weiß liegt der Kontrast bei ca. 5,5:1, weißer Text auf dem Knopf erfüllt also AA. Blau steht für Vertrauen und Bewertung (Bank, Auktion, Gutachten) und ist von Gewinn (Grün) und Verlust (Rot) klar getrennt. Es passt außerdem zum hellen Grau-Weiß, ohne kalt zu wirken. Flächenstufen dazu: 10 % #EAF0FE (Marken, Filter), 18 % für vergangene Diagrammbalken. Rot gibt es nur noch als Fehlerfarbe #D92D20 und kommt im Normalfall gar nicht vor.

Falls Rot aus Markengründen bleiben muss, dann etwas ruhiger als #E03A4E: nur auf dem Hauptknopf und nie auf Sicherheitspunkten, Spannen-Balken oder Seltenheit.
