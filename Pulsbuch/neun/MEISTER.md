# TensiNote, Entwurf „neun“, Runde 3
## Runde 7 (dritte Runde am Gerät): gilt vor allem darunter
Stand davor: `arbeit/runde6/`.
1. **Unten zu hoch:** Der Strich endet gerade am gemessenen Wert; bis zur Linie ein oben offener Umriss in Himbeere, ohne Fuge. Oben bleibt gefüllt. Überall gleich.
2. **Heute:** Der Kreis bleibt auch nach der ersten Woche (letzte sieben Tage, „24 von 28“), Titel „Ihre Messwoche“. Die flache Woche mit Grenz- und Tageszahlen entfällt, die Legende steht rechts neben dem Kreis.

## Runde 6 (Ursachen, dritte Geräteprüfung): gilt vor allem darunter
Stand davor: `arbeit/runde5/`.
1. **Himbeere = genau die Strecke zwischen Wert und Ziellinie**, oben und unten, maßstäblich (mindestens 3). Unten hängt das Stück am Balkenende und endet an der Linie. Außen rund, an der Fuge gerade, volle Breite; die Fuge liegt im Balken. Überall gleich, auch PDF und Kreis.
2. **Messwoche:** Kreis 353 im Seitenrand; Mitte = Gehäuse des Messgeräts mit Mittel und Urteil; darunter „6 von 7 Morgen im Ziel“, „7 von 7 Abenden im Ziel“ (Satz und Legende zugleich), dann die rote Legende.
3. **Kleiner Kreis auf Heute:** Tage außen, Mitte „10“ über „von 28“ (nicht „10/28“: das läse sich wie ein Blutdruck).
4. **Heute:** eine Zeile „Morgens im Mittel, Puls 69“ in 17. Rote Legende weg, dafür 135/85 an den Linien der Woche und der Wert über früheren Tagen außerhalb des Ziels.
5. **Leer:** nur noch der leere Kreis, darunter der erste Schritt. Umriss mit „Oben/Unten“ entfällt.
6. **Bericht:** „mmHg“ beim Namen, „Das PDF ist gratis“ nur noch auf der Bezahlseite. **Bezahlseite:** Urteilswörter über den Spalten entfallen, mehr Abstand; größte Schrift: ein Satz Nutzen vor den Preisen.
7. **Größte Schrift:** „mmHg“ an beiden Zahlen 28, gleiche Kante; Zahlen 128. **Einstellungen:** „aus“ ohne Zeichen.

## Runde 5 (Ursachen, zweite Geräteprüfung)
Stand davor: `arbeit/runde4/`.
1. **Heute:** der neueste Strich groß auf seiner Skala („unter 135“, „unter 85“), links die zwei Zahlen untereinander mit Name und mmHg, wie beim Eintragen. Puls in der Zeile unter dem Urteil. Die Woche flach, ohne Zahlen über den Strichen und ohne Grenzzahlen rechts.
2. **Zu hoch:** Pfeil nach oben neben jeder Zahl, die nicht im Ziel ist, auch neben der unteren. Unten ist das rote Zeichen das Strichende, kein Punkt. Legende überall: „Nicht im Ziel: oben ab 135 oder unten ab 85“ (Zahlen aus dem eigenen Ziel).
3. **Messwoche:** Kreis über die ganze Breite, ohne Legende. In den ersten sieben Tagen steht er statt der Woche auf Heute und füllt sich, daneben „10 von 28 Messungen“ (z12, leer z0).
4. **Eintragen:** Zahlen nicht im Ziel sind auch hier Himbeere, sobald beide Werte stehen.
5. **Größte Schrift:** mmHg an beiden Zahlen; Bezahlseite: Titel, Preise, Bedingungen, Nutzen, Bild; kein Verweis auf „dieser Vergleich“.
6. **Leer:** „Oben“ und „Unten“ klein neben dem Umriss.

## Runde 4 (Ursachen aus der Geräteprüfung)
Stand davor: `arbeit/runde3/`.
1. **Himbeere = nur der Abstand zum Ziel.** Oben das Stück über der Linie (mindestens 3), unten Punkt am Wert und dünne Strecke bis zur Linie. Ohne Linie im Bild (Verlauf, Personen) nur der Punkt.
2. **Messwoche: geschlossener Kreis** aus denselben Strichen, Ergebnis in der Mitte (46). Ersetzt die Wochenzeichnung, die gleich aussah wie Heute.
3. **Bezahlseite:** Bedingungen in zwei Zeilen; Erinnerung nur, wenn Mitteilungen schon erlaubt sind. „PDF bleibt gratis“ ohne Zusatz. Keine Schlösser an den Zeiträumen: Premium steht dort, wo das Diagramm fehlt.
4. **Eintragen:** Skala mit „unter 135“/„unter 85“ zurück, die zwei Hilfslinien weg. Knopf bei der ersten von zwei Messungen „Speichern und 2. Messung“.
5. **Heute:** Urteil zuerst, dann „133 Oben, mmHg“, „84 Unten, mmHg“, Puls. Größte Schrift: Zahlen untereinander neben dem Strich mit beiden Grenzen. In der Woche „140“ über „88“ an jedem Tag, der das Ziel verfehlt, auch am ersten und bei größter Schrift.
6. **App-Symbol:** zwei Striche zwischen den gepunkteten Ziel-Linien.

**Seit Runde 2 geändert:** Heute zeigt ein Zahlenpaar mit einem Urteil und dieselbe Woche wie Bild 04 (Regel 1 gilt nur noch für 07). Die Legende heißt überall „Nicht im Ziel: ab 135 oder ab 85“. Bericht und PDF: je Tageszeit ein Band. PDF mit Zeile für Name und Geburtsdatum. Einzelheiten: `BAUPLAN.md`, erster Abschnitt.
Bilder `bilder/01…11` (11 = PDF, Seite 1), Zustände `quelle/z1…z8`, Daten `daten.md`, Umbau `BAUPLAN.md`. Neu rechnen: `node quelle/shot.js`, prüfen: `node quelle/pruefen.js`. Runde 1 samt Prüferantworten: `arbeit/runde1/`, Runde 2: `arbeit/runde2/`.

## Regeln
1. **Jede große Zahl hängt an ihrer Grenze.** Gepunktete Linie = Ziel; darunter = im Ziel, darüber und in Himbeere = nicht.
2. **Himbeere = genau dieser Wert ist nicht im Ziel.** Abgesetztes Ende am Strich, oben oder unten. Auf Heute und in der Messwoche stehen die zwei Zahlen darüber („140/88“). Die Legende nennt die Grenze: „Ab 135 oder ab 85“.
3. **Dunkel = morgens, Blaugrau = abends**, Umriss = noch offen, kurzer Strich = keine Messung.
4. **Ein Strich = das Mittel einer Tageszeit**, überall, auch im PDF. Gezählt werden Striche („20 von 28 Tagen im Ziel“).

## Satz je Seite
01 Aus den Zahlen auf dem Gerät wird ein Strich. 02 Heute Morgen 133 zu 84, beides unter dem Ziel. 03 Abtippen, speichern. 04 Sieben Tage geschafft, im Mittel 131/83. 05 So war jeder Tag. 06 Ein Monat, bereit für die Praxis. 07 Vorher und jetzt am Ziel gemessen. 09/10 wie 02, rollt. 11 Die Praxis sieht zuerst zwei Mittel und das Ziel, dann das Bild, dann jede Messung.

## Was die Prüfer verlangten und wie es gelöst ist
- **Einzelne Messung speichern (03):** Knopf heißt immer „Speichern“. Kein zweiter Knopf: Die App speichert schon heute genau eine Messung, und Heute bietet danach die zweite mit Pause an (z6). „1. von 2“ steht im Kopf.
- **Zeitraum (06/07):** Die Bezahlseite übernimmt den angetippten Zeitraum. „90 Tage“ und „Alles“ tragen im Bericht ein Schloss; im Verlauf nicht, dort ist alles gratis.
- **Rot erklären:** Regel 2.
- **Tageszeit bei größter Schrift (09):** „Morgens“ steht über „Im Ziel“.
- **PDF fehlte:** Bild 11, Schwarzweiß z8. Ohne Farbe trägt die Fuge das Zeichen.

## Selbst entschieden
- **Kranz (04) ersetzt durch die Woche als gerade Striche.** Ein Prüfer wollte ihn 15 % kleiner, der andere senkrechte Striche. Beide sagten: Schmuck, Höhen nicht vergleichbar. Damit gilt eine Zeichnung für die ganze App; der alte Kranz liegt in `arbeit/runde1/`.
- **PDF-Bild zeigt Mittel je Tageszeit statt jede Messung** (heute im Code: jede Messung). Sonst sähe die Praxis ein anderes Bild als der Nutzer. Jede Messung steht weiter in der Tabelle, der Anteil einzelner Messungen im Ziel bleibt.
- **„Zu hoch“ steht nirgends:** Es wäre eine Wertung. Die App vergleicht nur mit dem Ziel vom Arzt.
- **„Filter“ bleibt:** Er filtert nach Tageszeit oder Stichwort und zeigt danach seinen Namen. Dafür zeigt jede Zeile im Verlauf mit einem Pfeil, dass sie sich öffnen und berichtigen lässt.
- 03 zeigt kein Ziel: Beim Tippen wird nicht geurteilt.
- Fachlich unverändert: Grenzwerte, Vergleich „unter“, Hinweis bei sehr hohem Wert (Wortlaut wie im Code, z7), „ersetzt keinen Arzt“, Zwei-Messungen-Regel.
- Bewegung: 02 und 04 Striche wachsen von links nach rechts, danach das Urteil. „Bewegung reduzieren“: nur einblenden.
