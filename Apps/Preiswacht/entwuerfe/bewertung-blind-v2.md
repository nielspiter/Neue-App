# Preiswacht – blinde Design-Bewertung (Runde 2)

Bewerter: unabhängig, ohne Vorwissen. Grundlage: 30 Bilder in `bilder/` (390×844), alle angesehen.
M-Bilder (idealo-Nachzeichnung) dienten nur als Vergleich und wurden nicht bewertet.

## 1. Grundstile

| Rang | Stil | Note | Leicht & modern wie eine Spitzen-App (Bezug Cal AI)? | Nach KI-/Claude-Standarddesign? | Begründung |
|---|---|---|---|---|---|
| 1 | **klar** (Petrol + Gelb, kühles Weiß) | **8,0** | **ja** | **nein** | Ruhig, viel Luft, große Preisziffer als Held. Petrol + Gelb (Wunschpreis-Linie) ist eigenständig und hat eine klare Bedeutung: Gelb = „Ihr Preis“. Einziger Schwachpunkt: die hellgraue Startkarte wirkt etwas blass. |
| 2 | minze (Grün + Violett, graublauer Grund) | 7,0 | ja | eher nein | Frisch, Grün passt zu „Sparen“. Aber Grün für Linie und Ersparnis-Plakette fällt zusammen, Violett als Wunschpreis-Farbe ist unlogisch; der graue Grund nimmt etwas Leichtigkeit. Wirkt wie viele Finanz-Apps. |
| 3 | indigo (Indigo + Gelb, verspielte Ziffern) | 6,0 | teilweise (leicht ja, aber verspielt) | **ja** | Indigo/Violett mit Lavendel-Flächen ist das typische KI-Standardbild. Die Schrift mit verzierten Nullen ist eigenwillig, aber bei Preisen schwerer lesbar und wirkt weniger vertrauenswürdig. |

## 2. Bildschirme

Gewichte: A Klarheit/Nutzen 25 %, B Bedienung 20 %, C Lesbarkeit 15 %, D Umsetzbarkeit SwiftUI 10 %, E Eigenständigkeit/Marke inkl. „leicht & modern“ 20 %, F Abstand zu M 10 %. Einzelnoten 1–10, Gesamt = gewichteter Schnitt.

| Bildschirm | Variante | A | B | C | D | E | F | **Gesamt** | Platz |
|---|---|---|---|---|---|---|---|---|---|
| wache | V1 Held-Karte + Fortschrittsbalken | 9 | 8 | 9 | 8 | 8 | 9 | **8,5** | **1** |
| wache | V2 „Noch so viel bis …“ Karten | 7 | 7 | 7 | 9 | 7 | 9 | 7,4 | 2 |
| wache | V3 senkrechte Leiter zum Ziel | 6 | 6 | 8 | 6 | 9 | 10 | 7,3 | 3 |
| add | V1 Foto/Link/Hand + Formular + Wunschpreis | 9 | 8 | 8 | 9 | 7 | 9 | **8,3** | **1** |
| add | V2 Link erkannt, ein Knopf | 6 | 9 | 9 | 9 | 8 | 9 | 8,1 | 2 |
| add | V3 Kamera mit Erkannt-Karte | 6 | 7 | 8 | 6 | 8 | 10 | 7,3 | 3 |
| detail | V1 Großer Preis + Verlauf + Ø/Tief/Hoch | 9 | 8 | 9 | 9 | 8 | 9 | **8,6** | **1** |
| detail | V2 Vollflächiger Verlauf + Karte | 8 | 7 | 8 | 7 | 9 | 10 | 8,1 | 2 |
| detail | V3 Preis-Tagebuch (Liste) | 6 | 7 | 6 | 8 | 6 | 9 | 6,7 | 3 |
| gekauft | V1 „Jetzt zurückholbar 50 €“ + Frist | 9 | 9 | 9 | 9 | 9 | 10 | **9,1** | **1** |
| gekauft | V2 Zeitleiste der Frist | 7 | 5 | 8 | 8 | 9 | 10 | 7,6 | 3 |
| gekauft | V3 Schlichte Liste mit Knopf | 8 | 8 | 8 | 9 | 7 | 10 | 8,1 | 2 |
| ich | V1 „Gespart 50 €“ + Liste | 7 | 7 | 9 | 10 | 7 | 9 | 7,8 | 2 |
| ich | V2 Datenschutz-Karte (hier / geht hinaus / nie) | 9 | 7 | 8 | 10 | 9 | 10 | **8,7** | **1** |
| ich | V3 Zwei Kacheln + Liste in Karte | 7 | 7 | 8 | 9 | 6 | 8 | 7,3 | 3 |
| willkommen | V1 „Jeder Preis, bewacht.“ mit schräger Preiskarte | 8 | 8 | 9 | 7 | 10 | 10 | **8,7** | **1** |
| willkommen | V2 Name + drei Schritte | 9 | 8 | 8 | 9 | 6 | 9 | 8,1 | 2 |
| willkommen | V3 Frage „Worauf warten Sie gerade?“ | 5 | 8 | 9 | 9 | 5 | 8 | 6,9 | 3 |

Kurzbefunde zu den Nicht-Siegern:
- wache V2: „−50,00 €“ unter der Überschrift „Noch so viel bis …“ ist doppelt negativ und missverständlich; Reihenfolge (50 vor 30) nicht nachvollziehbar.
- wache V3: Höhe auf der Leiter passt nicht zu den Zahlen (Kaffeevollautomat „noch 50 €“ steht näher am Ziel als Sony „noch 30 €“); große Leerfläche oben.
- add V2/V3: kein Feld für den Wunschpreis – der Kernschritt fehlt. V3 ohne Schließen-Knopf.
- detail V3: Zahlen springen waagerecht (nicht bündig), Verlauf nur als Mini-Bild.
- gekauft V2: kein Knopf zum Handeln, Bedeutung von „+50,00 €“ ohne Erklärung unklar.
- ich V3: dünne Linie über der Listenkarte wirkt wie ein Fehler.
- willkommen V2: Schritt 3 ist eingerückt anders als 1 und 2.
- Übergreifend: Der App-Name schwankt (Datei „Preiswacht“, Bilder „Lowtag“) – vor dem Bau festlegen. Auf allen Detail-Bildern fehlt ein Zurück-Pfeil.

## 3. Verbesserungsvorschläge je Platz 1

| Bildschirm | Platz 1 | Vorschlag (ein Satz) |
|---|---|---|
| Stil | klar | Die Startkarte (Held) etwas kräftiger absetzen – weißer Grund mit feinem Petrol-Rand statt Hellgrau –, damit der Stil nicht blass wirkt. |
| wache | V1 | Den gelben Strich am Balkenende mit „Ihr Preis“ beschriften und den Fortschritt als „noch 30 €“ direkt am Balken zeigen, damit Neulinge den Balken sofort verstehen. |
| add | V1 | Den gewählten Rabatt-Knopf (−5/−10/−15 %) sichtbar hervorheben und den Wunschpreis als antippbares Eingabefeld mit Rahmen zeigen, damit klar ist, dass man ihn ändern kann. |
| detail | V1 | Einen Zurück-Pfeil oben links und eine kleine Zeile „zuletzt geprüft vor 12 Min.“ unter dem Preis ergänzen (wie in V2), damit Vertrauen und Orientierung stimmen. |
| gekauft | V1 | Den Knopf ehrlich benennen („So holen Sie 50 € zurück“), weil die App das Geld nicht selbst zurückholt, sondern nur den Weg zeigt. |
| ich | V2 | Über der Datenschutz-Karte die Ersparnis aus V1 („Gespart 50 €“) als kleine Zeile ergänzen, aber nur bereits erstattete Beträge als „gespart“ zählen. |
| willkommen | V1 | Unter „Los geht’s“ eine kleine Zeile „Ohne Konto · Daten bleiben auf dem iPhone“ ergänzen, damit der Vertrauensvorteil schon beim ersten Blick sichtbar ist. |
