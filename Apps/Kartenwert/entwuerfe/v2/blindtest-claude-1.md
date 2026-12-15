# Blindtest Design – Valtago v2 (IST), Prüfer: Claude 1

Grundlage: 8 Bilder in `entwuerfe/v2/ist/`. Maßstab: Regel des Inhabers (hell wie Cal AI, eine Akzentfarbe, feine Karten, viel Weißraum; verboten: Beige, Serifen, Großbuchstaben-Etiketten, dicke dunkle Rahmen, Stempel-/Papierlook, klobige Knöpfe, überladene Flächen).

## 1. Urteil je Bild

(a) leicht/modern/hochwertig wie Cal AI? · (b) Design-Studio oder KI-Standard? · (c) ähnelt typischer KI-Foto-App?
Bestanden nur mit ja / menschlich / nein.

| Bild | (a) | (b) | (c) | Bestanden | Verbotene Muster / Hauptmängel |
|---|---|---|---|---|---|
| 1 Start | teils | KI-Standard | ja | nein | Großflächige rosa Fläche mit roten Sucher-Ecken und 40-pt-Wort „Bestimmen“ (schwer, laut); drei Wege zum selben Ziel (Kachel, „Zustand schätzen“, roter Knopf) = überladen; „NR 0214“ wirkt wie Etikett/Katalogstempel; Fortschritts-Kästchen; Liste läuft unter den festen Knopf |
| 2 Ausgabe | teils | KI-Standard | ja | nein | Schritt-Leiste mit schwarzer Vollfläche und dunklem Rahmen (dick, kantig); angeschnittene schwarze Seltenheits-Balken oben; umrandetes „DE“-Kästchen (Etikett-Look); zwei unterstrichene Textlinks untereinander; graue Ja/Nein-Blöcke klobig; zu viele Ebenen (Erkannt, Frage, Offen-Karte, Anzahl, Knopf) |
| 3 Seiten | teils | KI-Standard | nein | nein | Raster in Karte in Karte (doppelte Rahmen); bunte Zustands-Abzeichen (rot NM, blau EX/GD) = zweite und dritte Akzentfarbe; „kein Beleg“ in Oliv/Braun; abgeschnittene Namen |
| 4 Sammlung | teils | gemischt | nein | nein | Unter der großen Zahl 4 Zeilen grauer Kleintext (überladen); schwarze Füllstand-Blöcke (dicke dunkle Balken); Suchfeld über dem Titel verschiebt die Hierarchie |
| 5 Ergebnis | nein | KI-Standard | ja | nein | **Stempel „Ein paar Euro“** (blau, Doppelrahmen, gedreht) = verbotener Stempel-Look und Fremdfarbe; schwarze Seltenheits-Balken (dick, dunkel); Urteil steht über der Karte, der Preis erst ganz unten; Titel 32 pt fett statt halbfett |
| 6 Profil | teils | gemischt | nein | nein | Großbuchstaben-Überschrift „SAMMLUNG“; gestrichelte Trennlinie (Kassenbon-/Papier-Look); roter Scan-Knopf auch im Profil (unnötig); „kein Wochenabo“ fett klein rechts oben wirkt wie Etikett |
| 7 Wert | nein | KI-Standard | ja | nein | Kennzahl-Kacheln abgeschnitten („etwa 1.68…“, „etwa +45 …“) = Lesbarkeit kaputt; satte rote Vollbalken im Diagramm (schwer, rot = Verlust); Dreifarb-Balken rot/blau/gelb; drei Kacheln mit Symbol oben links = typisches KI-Dashboard |
| 8 Münze | nein | KI-Standard | ja | nein | Stempel wie Bild 5; „Erkennung der Karte“ bei einer Münze (inhaltlich falsch); Seltenheit zeigt „häufig“ doppelt; schwarzer Balken; Titel zweizeilig 32 pt fett |
| **Gesamt** | **teils** | **KI-Standard** | **ja** | **nein** | Grundgerüst (weiß/hellgrau, Inter, Rundungen 16–24, Pillen-Knopf) stimmt. Es scheitert an: Stempel, schwarzen Balken/Leisten, rosa Kachel, Mehrfarbigkeit, abgeschnittenen Zahlen, Überladung. Roter Pillen-Knopf über der Tab-Leiste + rosa Scan-Kachel = sehr verbreitetes Muster von Scan-Apps |

## 2. Punkte (A Hauptaufgabe 25, B Lesbarkeit 20, C Ehrlichkeit 15, D vertrauter Ablauf 10, E Eigenständigkeit/kein KI-Look 20, F in SwiftUI baubar 10)

| Bild | A | B | C | D | E | F | Summe |
|---|---|---|---|---|---|---|---|
| 1 Start | 20 | 16 | 13 | 9 | 12 | 9 | **79** |
| 2 Ausgabe | 18 | 14 | 14 | 7 | 11 | 9 | **73** |
| 3 Seiten | 20 | 15 | 13 | 9 | 13 | 9 | **79** |
| 4 Sammlung | 21 | 15 | 14 | 9 | 14 | 9 | **82** |
| 5 Ergebnis | 20 | 16 | 14 | 8 | 9 | 8 | **75** |
| 6 Profil | 20 | 17 | 14 | 9 | 13 | 10 | **83** |
| 7 Wert | 17 | 11 | 13 | 9 | 9 | 9 | **68** |
| 8 Münze | 19 | 16 | 10 | 8 | 9 | 8 | **70** |
| **Schnitt** | | | | | | | **76** |

## 3. Die 8 wichtigsten Änderungen (nur Aussehen, Abläufe und Inhalte bleiben)

| Rang | Prio | Element (Bild) | Zielwert |
|---|---|---|---|
| 1 | hoch | Stempel „Ein paar Euro“ (5, 8) | Stempel entfernen. Ersetzen durch eine schlichte Zeile in der Preiskarte: Text 15 pt Regular #6B7080 „Vermutlich ein paar Euro wert“ + kleine Kapsel (Höhe 24, Radius 12, Fläche #F3F4F6, Text 13 pt Medium #1C1D22). Kein Rahmen, keine Drehung, kein Blau. Preiskarte direkt unter den Kartennamen schieben |
| 2 | hoch | Kennzahl-Kacheln (7) | Statt 3 Kacheln eine Karte: Wert-Spanne 40 pt Light, darunter 2 Zeilen 15 pt („205 Karten“, „+45 € seit Kauf“). Nie abschneiden: `minimumScaleFactor(0.7)` oder Umbruch |
| 3 | hoch | Schwarze Balken/Leisten: Seltenheit (2, 5, 8), Füllstand (4), Schritt-Leiste (2) | Seltenheit als 5 Punkte 8×8 oder dünne Leiste 4 pt hoch, aktiv #1C1D22 bei 80 %, leer #ECEDF0, Abstand 4. Schritt-Leiste als Text „Schritt 2 von 3“ 13 pt #6B7080 + Fortschrittslinie 2 pt Akzent; keine schwarze Vollfläche, kein Rahmen |
| 4 | hoch | Scan-Kachel (1) | Rosa Fläche und Sucher-Ecken entfernen. Weiße Karte (Radius 24, Haarlinie #ECEDF0), „Bestimmen“ 28 pt Semibold, Untertext 15 pt #6B7080, rechts Kamera-Symbol in Kreis 56 pt Akzent 10 %. „Zustand schätzen“ als Textzeile mit Chevron in derselben Karte statt eigener grauer Block |
| 5 | mittel | Eine Akzentfarbe durchsetzen (3, 7) | Zustands-Abzeichen NM/EX/GD einheitlich: Fläche #F3F4F6, Text 11 pt Semibold #1C1D22. Diagramm-Balken #1C1D22 bei 12 %, nur letzter Monat Akzent. Aufteilung nach Art in Graustufen (#1C1D22 / #9AA0AC / #D5D8DE). „kein Beleg“ #6B7080 statt Oliv |
| 6 | mittel | Titel und Zahlen (2, 5, 8) | Titel 28 pt Semibold (nicht Bold 32); Preise 44–48 pt Light (wie Startseite), Zeilenabstand 1.1. Frage-Überschrift in 2: 24 pt Semibold. Abstand zwischen Karten einheitlich 16, Innenabstand 20 |
| 7 | mittel | Überladene Textblöcke (4, 2) | In 4 die 4 Erklärzeilen in eine aufklappbare Zeile „Wie gerechnet?“ (15 pt, Chevron). In 2 die zwei unterstrichenen Links als eine Zeile „Andere Ausgabe wählen“ 15 pt Medium Akzent ohne Unterstreichung; Ja/Nein als Pillen (Höhe 52, Radius 26), „Ja“ dunkel #1C1D22 weiß, „Nein“ weiß mit Haarlinie |
| 8 | niedrig | Profil-Details (6) und Text (8) | „SAMMLUNG“ als „Sammlung“ 13 pt Semibold #6B7080; gestrichelte Linie → Haarlinie #ECEDF0 1 px; roter Scan-Knopf im Profil ausblenden. In 8 „Erkennung der Münze“ und Seltenheit-Zeile ohne doppeltes „häufig“; „NR 0214“ (1) entfernen oder 12 pt #9AA0AC ohne Großbuchstaben |

## 4. Akzentfarbe #D7263D

| Frage | Antwort |
|---|---|
| Beste einzelne Akzentfarbe? | **Nein, nur bedingt.** Rot hebt sich gut von den üblichen blauen/lila Sammler-Apps ab, aber in einer Wert-App liest man Rot als „Verlust/Warnung“. Es kollidiert mit Wertverlauf, Preis-Markierung und dem NM-Abzeichen. Außerdem ist #D7263D recht dunkel und wirkt flächig schwer (Bild 7). |
| Vorschlag | **#F2463A** (frisches, helleres Zinnoberrot): bleibt eigenständig und markentreu, wirkt leichter und weniger nach Fehlermeldung. Bedingung: nur Hauptknopf, aktiver Tab, eine Markierung je Bild. Wertsteigerungen und Diagramme neutral dunkel (#1C1D22) statt rot. |
