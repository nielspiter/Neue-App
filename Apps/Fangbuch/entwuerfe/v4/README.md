# Fangbuch – Entwürfe Fassung 4 (leicht)

Ansehen: `index.html` (alle 15 Bildschirme, ein Stil je Zeile). Einzelbilder: `bilder/<stil>-<nr>.jpg`
(a = Messbrett, b = Seenebel, c = Tusche; 1 Heute, 2 Fang-Ergebnis, 3 Fangbuch, 4 Statistik, 5 Ich; je 390×844).
Neu erzeugen: `python3 werkzeug/gen.py` und danach `node werkzeug/shot.js` (aus dem Repo-Ordner).
Die früheren, schweren Entwürfe (Chartreuse, Stempel, Etiketten usw.) liegen jetzt unter `../alt/`.

Gleiche Beispiele in allen drei Stilen: Montag, 14. Dezember, 8:20 Uhr, Ammersee, Gummifisch 12 cm, Hecht 64 cm
(KI-Spanne 61–67 cm), Barsch 31 cm, Zander 55–61 cm, Region Bayern (Mindestmaß Hecht 50 cm, Schonzeit ab 15. Februar).

## Die drei Stile

| | A · Messbrett | B · Seenebel | C · Tusche |
|---|---|---|---|
| Inspiration | Ein gutes Messgerät aus Aluminium: weiß, genau, feine Teilstriche. | Ein stiller Wintermorgen am See: kühles Hellgrau, weiße Karten. | Ein sauber gesetztes Notizbuch: Schwarz auf Weiß, Sätze statt Kacheln. |
| Schrift | Manrope (Zahlen 300, Titel 600) | Plus Jakarta Sans (Zahlen 300, Titel 600) | SF Pro / Systemschrift (Zahlen und Sätze 300, Titel 600) |
| Farben | Grund #FFFFFF, Petrol #0E9AA7, Linie #ECEDF0, Nebentext #6B7280 | Grund #F6F7F9, Karte #FFFFFF, Petrol #0891B2, Petrol hell #E6F4F8 | Grund #FFFFFF, Tinte #0B0B0C, Petrol-Spur #0E7C86, Haarlinie #ECEDF0 |
| Formen | Karten nur als 1-px-Linie, Radius 20; große leichte Zahlen; feine Teilstriche | Weiße Karten, Radius 24, Hauchschatten 0 4 16 rgba(0,0,0,.05); runde Formen | Keine Karten, nur Haarlinien und Tabellen; Text führt; Knopf schwarz |
| Markenzeichen Start | Feine Längenskala 30–90 cm (Mindestmaß gestrichelt, Fang als Petrol-Strich) · 24-h-Beißzeit-Streifen in Petrol-Stufen | 24-h-Beißzeit-Ring mit Jetzt-Zeiger · Schonzeit-Band (12 Monate je Art) | Tageslinie (Fänge als Punkte, Beißfenster als Petrol-Strich) · ganzer Satz statt Zahlen („Zwei Fänge am Ammersee.“) |
| Hauptknopf | Petrol-Pille „Fang“ in der Leiste; „Ins Fangbuch“ auf dem Ergebnis | wie A, Petrol etwas blauer | schwarze Pille mit Petrol-Kamera |

## Empfehlung: Stil A · Messbrett

1. **Passt zum Versprechen der App.** Das Wichtigste am Fangbuch ist die ehrliche Länge und das Mindestmaß. Die feine Skala zeigt
   beides auf einen Blick (Spanne als helle Fläche, Mindestmaß gestrichelt) und zieht sich als Markenzeichen durch Start, Ergebnis
   und Statistik. Das hat sonst keine Angel-App.
2. **Am leichtesten und genauesten im Gefühl** (nah an Cal AI, ohne es zu kopieren): weiß, Linien statt Schatten, große leichte Zahlen.
3. **Einfach und sicher zu bauen:** nur 1-px-Linien, eine Akzentfarbe, keine Kreisgrafik; in der App kann statt Manrope die
   Systemschrift SF Pro stehen, ohne dass der Stil verloren geht.
4. Vom Stil B lohnt sich das **Schonzeit-Band** für den Tab „Beißzeit“ (Kalender) – es passt auch in A.

B wirkt am weichsten und freundlichsten, ist aber mit Ring und Schatten etwas verspielter und farblich näher an Blau.
C ist am eigenständigsten und ruhigsten, aber für Anfänger am wenigsten bildhaft.

## Selbstprüfung gegen die Verbote

| Verbot | A | B | C |
|---|---|---|---|
| Beige/Creme/Papier, Braun/Ocker/Oliv/Rot/Grün/Chartreuse als Marke | nein | nein | nein |
| Stempel, Etiketten, Kapitälchen über jedem Kasten | nein (Titel in normaler Schreibweise) | nein | nein |
| Dicke dunkle Rahmen/Bänder, Retro, klobige Knöpfe | nein (1 px) | nein | nein (nur 1-px-Linie unter Abschnittstiteln, 2-px-Petrol-Strich am Urteil) |
| 2×2-Kacheln Zahl + grauer Untertitel | nein (eine große Zahl + Satz) | nein | nein (Sätze) |
| Symbol im farbigen Kreis vor jeder Zeile | nein (Fotovorschau bzw. nichts) | nein | nein |
| Begrüßung, Verläufe/Glas, Emoji, Funkel-Symbole | nein | nein | nein |
| Ampelfarben nur klein | ja, nur 7–9-px-Punkt | ja, Urteilskarte weiß mit Punkt | ja, Punkt |
| Ein Hauptknopf je Bildschirm, Pillenform | ja | ja | ja |
| Weißraum, 8er-Raster, Radius 16–24, Schatten ≤ 0 4 16 .05 | ja | ja | ja |

Hinweis: Fisch-Fotos sind Platzhalter (graue Hecht-Silhouette); in der App steht dort das echte Foto.

## Abgrenzung zu Fishbrain (6 sichtbare Punkte)

| Fishbrain | A | B | C |
|---|---|---|---|
| 1 Start ist ein Feed fremder Fänge | anders: eigener Tag, Beißzeit, Mindestmaß | anders: Beißzeit-Ring, Schonzeit | anders: Satz + Tageslinie + Regeln |
| 2 Karte als Hauptbild | anders: keine Karte | anders | anders |
| 3 Blau als Markenfarbe | anders: Petrol-Türkis | eher ähnlich (Petrol mit Blaustich #0891B2) | anders: Schwarz mit Petrol-Spur |
| 4 Großer Plus-Kreis in der Mitte | anders: Pille „Fang“ mit Kamera | anders | anders (schwarze Pille) |
| 5 Gemeinschaft (Likes, Kommentare, Profile anderer) | anders: alles privat, nur auf dem iPhone | anders | anders |
| 6 Werbe-/Pro-Banner im Inhalt | anders: keiner | anders | anders |
| **Anders** | **6 von 6** | **5 von 6** | **6 von 6** |

Alle drei erfüllen die Vorgabe (mindestens 4 von 6).
