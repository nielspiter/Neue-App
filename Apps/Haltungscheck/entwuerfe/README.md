# Satzbuch (Trainings-Tagebuch): Design-Auswahl

Stand 14.12.2026 · Regeln des Inhabers vom 14.12.2026 · Leitbild `../LEITBILD.md` (Hevy).
Seite: `auswahl.html` (neu gebaut mit `python3 bauen2.py`, schreibt auch `empfehlung.json` und diese Datei).
Frühere Seite und Rangliste (Platz 1–4, Satz A/B): `bauen.py`, `rangliste.json`, `satz-a.html`, `satz-b.html` bleiben als Rohmaterial liegen.
Bitte wählen: ein Grunddesign und je Bildschirm eine Variante. Bis dahin wird mit den Empfehlungen gebaut (`empfehlung.json`).

Zeichen: **So macht es der Marktführer (Hevy)** = Variante 1, nur zum Vergleich nachgezeichnet, wird nie gebaut (keine Logos, Bilder, Texte).
**Empfehlung** = die Variante, die wir bauen würden (beste Bedienung, erfolgreiches Aussehen, eigenständig).

## Grunddesigns

- **Wettkampfscheibe** (dunkel · stark) · **Empfehlung**: Akzent `#F5C400`, Akzent 2 `#E0262B`, Hintergrund `#111214`, Fläche `#1B1C20`, Text `#F2F2EF`; Schrift Teko (Titel, alle Zahlen) + Archivo (Text); Ecken knapp (3 px Karten und Knöpfe), Satz-Punkte als Scheiben; Symbole kräftig, eckig, eigene Scheiben-Punkte. Übernommen vom Wettkampf: Farbe hat Bedeutung (Gelb = jetzt dran, Rot = Rekord) und Zahlen stehen groß wie auf der Anzeigetafel. Eigen: Graphit statt Bühnenschwarz, Satz-Punkte als kleine Scheiben, schmale Tafel-Ziffern; aus Armlänge und unter Studiolicht am besten lesbar. Warum Empfehlung: Beste Lesbarkeit beim schnellen Blick zwischen zwei Sätzen, Farbe mit Bedeutung statt Schmuck, und kein Mitbewerber nutzt Gelb/Rot auf Graphit (der Marktführer setzt auf Blau auf Weiß). Gegenprobe siehe bewertung.md.
- **Trainingskarte** (hell · Papier): Akzent `#C026D3`, Akzent 2 `#151316`, Hintergrund `#FFFFFF`, Fläche `#FFFFFF`, Text `#151316`; Schrift Space Mono (Titel, Zahlen) + Instrument Sans (Text); Ecken eckig (0 px), Karo-Linien, Stempel-Etiketten; Symbole Linie, wie mit Filzstift. Übernommen: Spalten wie auf der Karteikarte (Satz · kg · Wdh.). Eigen: Fuchsia als Leuchtmarker nur für das Wichtigste, Schreibmaschinen-Zahlen, harte Linien statt Karten. Sehr klar, im dunklen Studio aber hell.
- **Kreidetafel** (dunkel · handgemacht): Akzent `#FF8A3D`, Akzent 2 `#F2F2EA`, Hintergrund `#22252A`, Fläche `#2B2F35`, Text `#EDEDE6`; Schrift Kalam (Titel) + Atkinson Hyperlegible (Text, Zahlen); Ecken eckig (0 px), gestrichelte Kreidelinien; Symbole Linie, unregelmäßig. Übernommen: die handgeschriebene Tafel des Tagesplans. Eigen: Orange als einzige Kreidefarbe, Zahlen in einer Schrift für schlechte Augen. Persönlich und eigen, Handschrift-Titel aber nicht in jeder Sprache gleich gut.
- **Gummiboden** (dunkel · bunt gesprenkelt): Akzent `#FF4F8B`, Akzent 2 `#FFD23F`, Hintergrund `#2A2B2E`, Fläche `#34363A`, Text `#F5F3F0`; Schrift Sofia Sans Extra Condensed (Titel, Zahlen) + Sofia Sans (Text); Ecken weich-dick (12 px, 2 px Kanten wie Gummimatten); Symbole gefüllt, rund. Übernommen: die Farbsprenkel des Studiobodens als kleine Punkte im Hintergrund. Eigen: Pink und Gelb als Sprenkelfarben, dicke Kanten. Lebendig, aber unruhiger als Platz 1.
- **Vereinsheft** (hell · klassisch): Akzent `#D7002B`, Akzent 2 `#1A1414`, Hintergrund `#FFFFFF`, Fläche `#FFFFFF`, Text `#1A1414`; Schrift Zilla Slab (Titel, Zahlen) + Libre Franklin (Text); Ecken 2 px, Doppellinien, Rekorde als Siegel; Symbole Linie, mit Rahmen. Übernommen: Vereinsrot, Siegel für Rekorde, Doppellinien wie auf einer Urkunde. Eigen: weiße Seite statt Creme, Slab-Ziffern. Vertraut und ehrlich, wirkt aber eher wie Verein als wie Studio.

Nicht gewählt als Grundfarbe: erdig, grün, rost (Regel des Inhabers) und Blau auf Weiß (zu nah am Marktführer).

## 1 · Startseite „Verlauf“

1. **Verlauf-1 · So macht es der Marktführer:** Strom fremder Trainings. Oben „Folge ich“ mit Umschalter, darunter Trainings anderer Leute mit Gefällt-mir und Kommentaren und ein Band mit vorgeschlagenen Sportlern; die eigenen Trainings stehen erst im Profil.
2. **Verlauf-2 · Karten-Verlauf** (Herkunft: Start-A1): Statt fremder Trainings nur die eigenen als Karten mit Dauer, Volumen und Übungen, darüber die Wochen-Serie; aufgebaut wie die Karten im Strom des Marktführers, nur ohne Gefällt-mir.
3. **Verlauf-3 · Serien-Band und Zeitleiste** · **Empfehlung** (Herkunft: Start-B2, verbessert): Kein Strom und kein Kartenstapel: oben ein farbiges Band mit Wochen-Serie und dem nächsten Training (Starten mit einem Tipp), darunter eine dichte Zeitleiste mit Datumsspalte.
   - Warum: Beantwortet beim Öffnen sofort „Bin ich dran?“ und „Was kommt jetzt?“, startet das nächste Training mit einem Tipp, zeigt fünf Trainings statt zwei auf einen Blick und sieht dem Marktführer am wenigsten ähnlich; die Schwäche von Start-B2 (zu wenig je Training) ist mit Zahlen- und Rekord-Zeile behoben.
   - Aufbau: Großer Titel „Verlauf“; Band in Akzentfarbe (Ecken wie Karten) mit großer Serien-Zahl, 12 Mini-Wochenbalken und Zeile „Als Nächstes: Pull A“ mit Knopf „Starten“; darunter Abschnitt „Dezember“ als Liste: links Datumsspalte (Wochentag klein, Tag groß), rechts Titel, „58 Min · 6.240 kg · 18 Sätze“ und Rekord-Chip, Pfeil rechts.
4. **Verlauf-4 · Kalender oben** (Herkunft: Start-A2): Monatskalender mit markierten Trainingstagen als Startbild, darunter Trainings nach Kalenderwochen; der Marktführer versteckt den Kalender im Profil.
5. **Verlauf-5 · Fortschritt zuerst** (Herkunft: neu (aus Start-B1 Rekord-Hinweis)): Zahlen der Woche und neue Rekorde stehen vorne, einzelne Trainings erst darunter; der Marktführer zeigt Zahlen nur je Training.

## 2 · Training eintragen (laufendes Training)

1. **Training-1 · So macht es der Marktführer:** Lange Tabelle aller Übungen. Kopf mit Dauer, Volumen und Sätzen; jede Übung mit Notiz, Pausen-Uhr-Zeile und Tabelle Satz · Vorher · kg · Wdh. · Haken untereinander; unten „Übung hinzufügen“, Pausen-Leiste am unteren Rand.
2. **Training-2 · Tabelle groß mit Steigern-Hinweis** (Herkunft: Training-B1): Gleiche Tabelle wie beim Marktführer, aber größere Felder, je Übung eine Karte und ein begründeter Steigern-Hinweis direkt unter der Übung.
3. **Training-3 · Fokus-Übung** · **Empfehlung** (Herkunft: Training-B2 und B1 vereint): Statt einer langen Tabelle ist nur die aktuelle Übung offen: große Zahlenfelder mit Minus und Plus, Vorwert zum Übernehmen und ein großer Erledigt-Knopf; erledigte und kommende Übungen stehen eingeklappt darüber und darunter.
   - Warum: Größte Tippflächen für verschwitzte Hände und aus Armlänge lesbar, gleiche Tippzahl wie beim Marktführer (Vorwert und Erledigt), der Steigern-Hinweis steht genau dort, wo man hinschaut, und alle Übungen bleiben sichtbar (die Schwäche von Training-B2 ist behoben).
   - Aufbau: Kopf: Routinen-Name klein, Trainingsuhr groß, Volumen, Knopf „Beenden“; eingeklappte Zeile je erledigter Übung (Haken, Name, „5 von 5“); offene Karte der aktuellen Übung: Name groß, Chip „Satz 3 von 4“, Satz-Punkte, Zeile „Letztes Mal 80 kg × 8 · übernehmen“, zwei Zähler (kg, Wdh.) mit 52-pt-Knöpfen − und + und Zahl in 40 pt, Knopf „Satz erledigt“ 62 pt hoch über die ganze Breite, Steigern-Hinweis; eingeklappte Zeilen der kommenden Übungen, gestrichelte Zeile „Übung hinzufügen“; Pausen-Leiste unten mit Fortschrittsbalken, Zeit groß, −15, +15, Weiter.
4. **Training-4 · Pausen-Ring oben** (Herkunft: Training-A2): Ein großer Pausen-Ring steht ganz oben, darunter die Sätze und eine Vorschau auf die nächste Übung; beim Marktführer ist die Pause nur eine schmale Leiste.
5. **Training-5 · Ein Satz pro Bildschirm** (Herkunft: neu): Jeder Satz füllt den ganzen Bildschirm mit riesigen Zahlen wie eine Fernbedienung, andere Übungen nur per Wischen; der Marktführer zeigt alles in einer Liste.

## 3 · Reiter „Training“ mit Menüleiste

1. **Leiste-1 · So macht es der Marktführer:** Schnellstart und Routinen-Ordner. Breiter Knopf „Leeres Training starten“, darunter Routinen mit „Neue Routine“ und „Entdecken“, aufklappbarer Ordner und je Routine eine Karte mit eigenem Start-Knopf; Leiste Start · Training · Profil.
2. **Leiste-2 · Ordner-Karten** (Herkunft: Leiste-B1): Ordner als eigene Karten statt aufklappbarer Liste, zuletzt benutzte Routinen mit Start-Chip und Einsteiger-Pläne als Kacheln; schlichte Leiste nur mit Farbwechsel.
3. **Leiste-3 · Als Nächstes** · **Empfehlung** (Herkunft: neu aus Leiste-A2 und B1): Die nächste fällige Routine steht fertig oben und startet mit einem Tipp; „Leeres Training“ und „Technik prüfen“ als zwei Kacheln daneben, Routinen als schlanke Liste mit Start-Zeichen.
   - Warum: Macht den häufigsten Weg kürzer (Routine starten: 1 statt 2 Tipps), zeigt den eigenen Nutzen Technik-Prüfung sofort und behält die gewohnte Leiste mit Wörtern (Pflicht P1); Leiste-A1 war fast gleich wie beim Marktführer und ist deshalb nicht mehr Empfehlung.
   - Aufbau: Großer Titel „Training“; Band in Akzentfarbe: „Als Nächstes · 2 von 3 in Push/Pull“, Routinen-Name groß, „5 Übungen · ca. 55 Min · zuletzt vor 4 Tagen“, Knopf „Starten“ über die ganze Breite; zwei Kacheln nebeneinander (Leeres Training, Technik prüfen); Abschnitt „Routinen“ mit „+ Neu“, gruppierte Liste mit Start-Kreis rechts, Ordner als Zeile; Einsteiger-Pläne als Chips; Leiste Verlauf · Training · Ich mit Symbol und Wort, aktiver Reiter mit heller Kapsel hinter dem Symbol.
4. **Leiste-4 · Vier große Kacheln** (Herkunft: Leiste-A2): Vier große Kacheln (Leer, Routine, Einsteiger-Plan, Technik) ersetzen die Routinen-Liste; Leiste mit Strich über dem aktiven Reiter.
5. **Leiste-5 · Start-Knopf in der Leiste** (Herkunft: neu): Kein eigener Trainings-Reiter: ein runder Start-Knopf in der Mitte der Leiste öffnet ein Blatt mit Leer und Routinen.

## 4 · Übungs-Seite mit Technik

1. **Uebung-1 · So macht es der Marktführer:** Übersicht ohne Technik. Reiter Übersicht · Verlauf · Anleitung, oben ein Übungsbild, Muskeln, Diagramm „Schwerstes Gewicht“ und persönliche Rekorde; eine Technik-Prüfung gibt es beim Marktführer nicht.
2. **Uebung-2 · Skala mit Zielzone und Ampel** · **Empfehlung** (Herkunft: Uebung-B1): Eigener Reiter „Technik“: Aufnahme mit Winkellinien, Winkel als Spanne auf einer Skala mit Zielzone, Hinweise mit Ampelpunkten, ehrliche Sicherheit und ein klarer nächster Schritt.
   - Warum: Am ehrlichsten und am schnellsten verstanden: Spanne statt Scheingenauigkeit, Ampel für den Blick zwischen zwei Sätzen, Sicherheit offen genannt und „In 1 Woche erinnern“ als nächster Schritt; Platz 1 der alten Rangliste, und der Marktführer hat nichts Vergleichbares.
   - Aufbau: Zurück-Zeile, Titel „Kniebeuge“, Segment-Umschalter Übersicht · Verlauf · Technik · Rekorde; dunkle Bildfläche 190 pt mit Strichfigur, Winkelbogen und Schild „Video · Seitenansicht“; Karte „Kniewinkel unten · etwa 88–96°“ mit Skala (grauer Balken, helle Zielzone 80–100°, Messbereich in Akzentfarbe) und Achsen-Beschriftung; Karte mit 3 Hinweisen, je Ampelpunkt, Titel, Tipp; Chip „Sicherheit: mittel“; zwei Knöpfe „Neu prüfen“ und „In 1 Woche erinnern“.
3. **Uebung-3 · Strichfigur kompakt** (Herkunft: Uebung-A1): Kleine Strichfigur mit großem Winkelwert, drei nummerierte Hinweise und ein Merksatz; ohne Skala, dafür sehr knapp.
4. **Uebung-4 · Halbkreis-Anzeige und Fehler-Verlauf** (Herkunft: Uebung-B2): Eine Tacho-Anzeige zeigt den Winkel, darunter wie sich die Fehlerbilder über mehrere Prüfungen verändert haben.
5. **Uebung-5 · Vorher und Nachher** (Herkunft: Uebung-A2): Zwei Aufnahmen nebeneinander mit Winkel im Bild, darunter was besser wurde und was bleibt.

## 5 · Statistik

1. **Statistik-1 · So macht es der Marktführer:** Körperbild und Netzdiagramm. Oben Körperbild der letzten 7 Tage, darunter Muskelverteilung als Netzdiagramm mit Zeitwahl, Monatsbericht und Jahresrückblick; Diagramme älter als 3 Monate nur mit Abo.
2. **Statistik-2 · Drei Diagramme untereinander** · **Empfehlung** (Herkunft: Statistik-B1): Kein Körperbild und kein Netzdiagramm, sondern drei schlichte, beschriftete Diagramme untereinander (Volumen je Woche, Sätze je Muskel, Rekorde mit Datum); alles ohne Abo.
   - Warum: Balken mit Achse und Prozentzahl sind am schnellsten richtig abzulesen, Rekorde mit Datum motivieren, und nichts ist gesperrt (beim Marktführer eine häufige Klage); Platz 1 der alten Rangliste und klar anders als der Marktführer.
   - Aufbau: Zurück-Zeile, Titel „Statistik“, Segment 4 Wo. · 3 Mon. · Jahr · Alles; Karte „Volumen je Woche“ mit Chip „+8 %“, Säulen mit y-Achse (0/10/20 t) und Wochen-Beschriftung, aktuelle Woche in Akzentfarbe; Karte „Sätze je Muskel“ als waagrechte Balken mit Prozent; Karte „Rekorde“ mit Pokal, Übung, Wert, Datum und Hinweis „ganzer Zeitraum gratis“.
3. **Statistik-3 · Kennzahl-Kacheln und Säulen** (Herkunft: Statistik-A1): Vier Kennzahl-Kacheln mit Veränderung, darunter Säulen mit Umschalter Dauer, Volumen, Wiederholungen.
4. **Statistik-4 · Flächen-Linie und Ring** (Herkunft: Statistik-B2): Volumen als Flächen-Linie, Muskeln als Ring mit Legende; modern, aber Ringe sind schwerer abzulesen.
5. **Statistik-5 · Je Übung** (Herkunft: Statistik-A2): Statt Muskeln steht eine Übung im Mittelpunkt: Höchstgewicht als Linie und ein Raster der Trainingstage.

## 6 · Reiter „Ich“

1. **Ich-1 · So macht es der Marktführer:** Profil mit Followern. Benutzername oben, Bild, Name und Zahlen für Trainings, Follower und „Folge ich“, Wochen-Diagramm mit Umschalter, vier Kacheln (Statistik, Übungen, Maße, Kalender) und darunter die eigenen Trainings.
2. **Ich-2 · Kopf und schlichte Liste** (Herkunft: Ich-B1): Gleiche Ordnung wie beim Marktführer, aber ohne Follower, Bild und Namen: Kopf mit eigener Trainingszahl und 12-Wochen-Diagramm, darunter eine Liste inklusive Technik-Korrekturen.
3. **Ich-3 · Wochenziel und Kacheln** · **Empfehlung** (Herkunft: Ich-A2, verbessert): Statt Profil mit Followern ein selbst gesetztes Wochenziel als Ring mit Serie, darunter sechs große Kacheln; das Abo nur als kleine Zeile am Ende.
   - Warum: Motiviert mit einem eigenen Ziel statt Vergleich mit anderen (Vermeiden X5), große Kacheln sind mit einem Daumen gut zu treffen, Technik-Korrekturen fallen sofort auf, und der auffällige Abo-Kasten von Ich-A2 ist zur kleinen Zeile geworden; Ich-B1 war am nächsten am Marktführer und ist deshalb nicht mehr Empfehlung.
   - Aufbau: Großer Titel „Ich“; Karte mit Fortschrittsring 112 pt („3/4 Woche“) links, rechts „Wochenziel“, „noch 1 Training bis Sonntag“, Chip „Serie 7 Wochen“, Gesamtzahl; Raster 3×2 Kacheln (Symbol in heller Akzent-Fläche, Name, kleine Zahl): Statistik, Übungen, Maße, Kalender, Technik („2 offen“ in Akzent), Einstellungen; unten kleine Zeile „Satzbuch Plus · mehr Routinen und KI-Technik-Checks“.
4. **Ich-4 · Zahlen in den Zeilen** (Herkunft: Ich-A1): Nur eine Liste, aber jede Zeile trägt ihre wichtigste Zahl (Volumen, Gewicht, Trainings); kein Kopf und keine Kacheln.
5. **Ich-5 · Großer Zahlen-Kopf** (Herkunft: Ich-B2): Ein großer farbiger Kopf mit der Trainingszahl, darunter zwei Kacheln und eine Liste gemischt.

## 7 · Gesamtbild und Fluss

1. **Fluss-1 · So macht es der Marktführer:** Konto, Bezahlseite, Strom, Training. Konto ist Pflicht, die Bezahlseite kommt vor dem ersten Training, danach öffnet die App mit dem Strom fremder Trainings; bis zum ersten gespeicherten Satz etwa 8 Tipps.
2. **Fluss-2 · Gleicher Ablauf ohne Konto** (Herkunft: Gesamtbild-A1): Derselbe Ablauf wie beim Marktführer, aber ohne Konto, mit nur 3 Fragen und der Bezahlseite erst nach dem ersten Training; 6 Tipps.
3. **Fluss-3 · Als-Nächstes-Fluss mit Stilblatt** · **Empfehlung** (Herkunft: Gesamtbild-A2): Die App öffnet mit dem eigenen Verlauf und dem nächsten Training, startet es mit einem Tipp, trägt in der Fokus-Übung ein und endet mit einer Zusammenfassung; dazu App-Symbol (Figur in der Kniebeuge) und Farben.
   - Warum: Passt zu den empfohlenen Bildschirmen, braucht die wenigsten Tipps (Routine bis erster Satz: 3), zeigt Stimmung und Kernmoment zugleich (Platz 1 der alten Rangliste) und ist im Ablauf klar anders als der Marktführer (kein Konto, kein Strom, Bezahlseite erst danach).
   - Aufbau: Start-Reiter „Verlauf“ (beim allerersten Öffnen „Training“); Verlauf-Band › Starten › Fokus-Übung › Beenden & Speichern (Titel, Notiz, Gefühl 1–5) › Zusammenfassung „Dein 142. Training“ mit Rekorden und Serie › einmalig Bezahlseite nach Training 1; Technik über Übung › Technik › Aufnehmen (3 Tipps); App-Symbol: Strichfigur in der Kniebeuge auf Akzentfarbe.
4. **Fluss-4 · Technik als vierter Reiter** (Herkunft: neu): Die Technik-Prüfung bekommt einen eigenen Platz in der Leiste (vier Reiter); beim Marktführer gibt es drei.
5. **Fluss-5 · Direkt ins Training** (Herkunft: neu): Keine Leiste: die App öffnet mit einem großen Startknopf für das heutige Training, Verlauf und Ich hinter Zeichen oben.

## Abweichungen von der alten Rangliste

- Verlauf: Start-A1 war Platz 1, ist aber am nächsten am Marktführer (Karten wie im Strom). Empfehlung jetzt Serien-Band und Zeitleiste (aus Start-B2, mit Zahlen je Training).
- Training: Training-B1 war Platz 1, ist aber die Tabelle des Marktführers mit größeren Feldern. Empfehlung jetzt Fokus-Übung (B2 und B1 vereint, andere Übungen bleiben eingeklappt sichtbar).
- Leiste: Leiste-A1 war „wie beim Leitbild“; sie ist jetzt durch Variante 1 vertreten. Empfehlung „Als Nächstes“ (1 Tipp bis zur Routine).
- Übung (B1), Statistik (B1), Gesamtbild (A2): Platz 1 bleibt Empfehlung, weil diese nicht dem Marktführer gleichen.
- Ich: Ich-B1 war „wie beim Leitbild“. Empfehlung jetzt Wochenziel und Kacheln (aus Ich-A2, Abo nur noch als kleine Zeile).
