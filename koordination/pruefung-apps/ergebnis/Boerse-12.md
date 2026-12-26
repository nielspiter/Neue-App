# Boerse (Belego), Runde 12: Baubericht
Zweig `claude/boerse-leitbild`, Programmstand 89369d147, Fotosatz 7954ba778 (151 Bilder). Kern unverändert. Funktion und Noten entscheidet die Nachprüfung.

## Funktion
- **G1:** „vor Steuern“ beweist nichts mehr. Verkauf und Ausschüttung fragen nach der Steuer und sagen, wo sie steht (Steuermitteilung nur, wenn der Beleg sie nennt). Liegt die Steuerseite im selben Dokument, passen Kennung und Betrag und geht sie auf den Cent auf, wird sie gelesen, auch als Erstattung. Tests: comdirect- und Commerzbank-Aufbau, Verkauf einbehalten/erstattet/ohne Seite, Dividende ebenso, fremde oder kaputte Seite.
- **G2:** Punkt statt Komma, „Stücke“, „Berechtigte Anzahl“, „Datum der Zahlung“, Gesamtbetrag vor Gesamt, Richtung des Kurses durch die Beträge bewiesen. Unbewiesenes bleibt leer (alle Banken); „laut Beleg“ nur bei wirklich gedrucktem Kurs.
  Höchstens eine Frage: Trade Republic 27 von 35 (vorher 12), Scalable 8 von 12 (vorher 0). Die übrigen 12 stellen 5 bis 6 Fragen: meist fremdsprachig, dazu Storno, Zinszahlung, Wiederanlage, unkenntlich gemacht; Trade Republic Dividende06 geht schon auf dem Papier um 10 Cent nicht auf.
  Erst auf dem Foto gefunden: Als Name stand „12.000000 Stücke 2.1 USD“. Behoben bei 16 echten Belegen, bei keinem anderen der 1.402 ein geänderter Name.
- **G3** Jahr vor 1990 wird gefragt. **G4** Sammelabrechnung wird abgewiesen und erklärt (alle 5, kein neuer Fehlalarm bei 1.089 Belegen). **G5** unter 5 Cent zählt nur die genaue Rechnung.

## Messung (richtig / nachgefragt / still falsch; falsche Vorschläge)
| Probe | vorher | nachher |
|---|---|---|
| A | 104 / 91 / 0; 47 | 111 / 84 / 0; 2 |
| B | 107 / 87 / 0; 45 | 115 / 79 / 0; 5 |
| C | 71 / 91 / 0; 60 | 73 / 89 / 0; 8 |
| D (301 des Prüfers) | 102 / 190 / 9; 141 | 132 / 167 / 2; 12 |
| E (328, rund 40 neue Banken) | 116 / 208 / 4; 189 | 127 / 200 / 1; 6 |
| T, U (Beleg + Steuerseite, 21 + 20) | 1 / 26 / 14; 18 | 20 / 21 / 0; 0 |
- **Ungesehen, vor der Nachbesserung:** E 125 / 198 / 5 (zwei der 5 hatte mein eigener Umbau neu erzeugt, dab), U 8 / 12 / 0. Danach an E nachgebessert: E ist nicht mehr ungesehen, U schon.
- **Noch still falsch (3):** Erste Bank Kauf17, onvista Dividende mit Barausgleich, Sutor Sammelabrechnung; alle drei fragen mehrere andere Felder ab, das falsche aber nicht.
- **Strittig:** Bei 7 Belegen druckt der Beleg etwas anderes als der Sollwert; sie zählen vorher wie nachher nicht als falsch (Liste in `boerse12-arbeit/mess12.py`). Darum weicht D „vorher“ vom Prüfbericht ab.
- **Mehr Fragen als vorher:** 31 Dividenden von comdirect/Commerzbank (gewollt, G1), Trade Republic Verkauf06 (G5), Swissquote Dividende12, Trade Republic Dividende15; bei E drei Belege, die vorher still falsch waren.
- **Verlesene Zeichen** (296 Belege, 24.680 Veränderungen): 212 unbemerkt, überwiegend eine Ziffer im Datum. Das kann keine Rechnung erkennen.

## Oberfläche
- **Klarheit:** je offener Angabe ein Block, ein umrandeter Vorschlag (mindestens 44 pt), andere Wege leise darunter; ohne Vorschlag ist „Eintragen“ der Hauptweg. Die Fußzeile nennt alles Offene, „Speichern“ bleibt der einzige gefüllte Knopf.
- **Handwerk:** Die große Zahl blendet beim Rollen aus und steht klein neben dem Titel (Depot, Erträge); alle vier Seiten mit gemeinsamem Kopf. Ausschnitt so hoch wie sein Inhalt, Nachbarzeilen rechnerisch über 4,5 : 1. Auf der Prüfseite läuft der Inhalt über dem Fuß weich aus.
- **Marker:** endet nach dem Speichern auf der geänderten Position mit „80 + 5 = 85 Stück“; bei größter Schrift schmales Band im Rand.
- **Unlesbares Foto:** eigenes Foto (nur im Speicher), ein Satz, ein Hauptknopf. 17 neue Texte in 8 Sprachen; nicht von Muttersprachlern gegengelesen.

## Läufe und Tests
- Zwei Mac-Läufe (Intel-Ausweichweg), beide mit 210 Tests ohne Fehler. Im ersten brach Foto-Teil 4 ab (Mac verloren), davor scheiterte ein Download; neu angestoßen. Der zweite holte Fehlendes und Geändertes nach.
- **Fotosatz gemischt:** Geändertes vom Endstand, Übriges aus Lauf 1 oder unverändert. `11-pruefen-gebuehr-offen` stammt aus Lauf 1 (im zweiten mitten im Öffnen aufgenommen), Abstand und Grau dort minimal älter.
- Zwei alte Erwartungen geändert: unsicherer Tag steht neben statt im Feld (strenger); Centkurs-Verkauf fragt die Stückzahl (G5). Band-Test für die neue Lage neu geschrieben.
- Nicht geprüft: echtes iPhone, echte Kamerafotos, Bewegung beim Rollen (nur Standbilder).
