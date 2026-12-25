# Rasenrat: Meisterentwurf (25.12.2026)
## Leitidee: Dein Rasenjahr, Bahn für Bahn
Nur diese App kennt Fläche, Menge und Monat zugleich. Der Gegenstand dafür ist die Mähbahn: Eine Bahn ist ein Monat, zwölf Bahnen sind das Jahr. Gemäht = gemacht oder vorbei, hoch = noch dran, der Mäher steht bei heute. Hakt man einen Schritt ab, fährt der Mäher weiter und das Gras legt sich hinter ihm.
Verworfen: Grashalme als Säulen (heute im Code, austauschbar), Quadratmeter-Kästchen, Fortschrittsring, Gesamtnote.
Gegenüberstellung (quelle/skizze.png): A ganzes Jahr plus Liste, B die Bahn dieses Monats als Weg neben den Schritten. B gewinnt die Hauptseite, weil Bild und Aufgabenliste dasselbe sind; A wurde der Kalender. Beim Ergebnis gewinnt das große Foto; Foto auf der Bahn verdeckte den Mäher.

## Ein Satz je Seite
| Bild | Satz | laute Stelle |
|---|---|---|
| 01 Einstieg | Jede Bahn ist ein Monat. | Feld mit Mäher |
| 02 Rasen | Jetzt nachsäen, 3,0 kg. | Bahn mit Mäher |
| 03 Nachsäen | So viel Saat brauchst du. | Saat auf der Bahn |
| 04 Ergebnis | Moos und kahle Erde, wohl zu wenig Licht, jetzt nachsäen. | Foto |
| 05 Kalender | So weit ist dein Rasenjahr. | Feld |
| 06 Bezahlseite | Jede Stelle prüfen, so oft du willst. | Beispiel Am Zaun |
| 07 / 07b | Hauptseite in 53 pt, rollbar | Menge |
| 08 | Hauptseite dunkel | Bahn |
| 09 Ich | Dein Rasen hat 150 m². | Feld mit Maß |
| 10 Unkraut | Hohes Gras zeigt die beste Zeit. | Fotos |

## Farben
Weiß #FFFFFF, Schrift und Hauptknopf #14171A, Nebentext #626872, Linie #E8EAEE, stille Fläche #F3F5F7. Dunkel #0B0C0F, Linie #25282E, Fläche #1B1E23.
**Akzentvorschlag: Halmgrün #4F9120 (dunkel #9ACF5B)**, exakt nicht im STILREGISTER. Nur für Gras und Haken, nie als Schrift (Kontrast 3,9), Knopf oder Hintergrund. Nachbarn mit Grün: Avinota #2F7A14, Zapuno #087F55, Klarilo #0E7C53, Metriva #A3E635; dort ist Grün Bedienfarbe, hier nur das Gras selbst. Muss der Inhaber bzw. das Register bestätigen: Das Feld ist eine große grüne Abbildung auf weißem Grund, kein grüner Hintergrund.
Halme: gemäht hell #CDEB9E #B6DF7B #A2D25D #C2E68E, gemäht dunkel #86C240 #74B22F #98CE57 #65A226, hoch #4F9120 #66A92C #83C043 #3E7A17 #A3D45F. Hell und dunkel entstehen durch die Fahrtrichtung. Saat #FBF0CC bis #C09C55.
Schrift SF Pro, große Zahlen SF Pro Display Light (im Bild ersatzweise Inter). Keine Serifen.

## Bewegung
- Erledigt: Mäher fährt 0,9 s zum nächsten Schritt, Halme kippen in 24 pt Abstand hinter ihm, am Ende leichter Stoß in der Hand. Letzter Schritt: Er wendet in die nächste Bahn.
- Hauptseite zu Kalender: Die Bahn schrumpft an ihren Platz im Feld.
- Minus und Plus beim Nachsäen: Körner kommen dazu oder gehen; keine Behauptung über echte Stückzahl.
- Bewegung reduzieren: nur Überblenden.

## Fotos
- moos.jpg: Luftbild-Textur aerial_grass_rock (Poly Haven, dort CC0), Farbe von oliv nach grün verschoben. **Nur Platzhalter.**
- klee.jpg: Rasen mit Klee aus scikit-image (dort als CC0 geführt), schwarzweiß, nachträglich eingefärbt. **Nur Platzhalter.**
- loewe.jpg: Pusteblumen aus der Fotosammlung von Lichtprobe, Herkunft vor dem Einbau dort nachsehen.
Gebraucht werden: (1) Moos und kahle Erde am Zaun, stehend schräg fotografiert, Zaunschatten sichtbar; (2) dieselbe Stelle sechs Wochen später, dicht; (3) Weißklee im Rasen von oben, 30 cm, Farbe; (4) Löwenzahn-Rosette mit gelber Blüte im kurzen Rasen. Alle ab 1500 px, Tageslicht, eigene oder CC0.

## Noch schwach
- Das Platzhalter-Foto zeigt keinen Zaun und keinen Schatten, obwohl der Befund davon spricht.
- Mäher und Bahn stehen auf sieben von zehn Seiten; das prägt, kann aber auf Ergebnis und Bezahlseite zu viel werden. Dort zuerst kürzen.
- Bezahlseite ist dicht und muss auf kleinen iPhones rollen.
- Mähroboter-Nutzer sehen einen Handmäher, bis die zweite Zeichnung da ist.
- Preise 24,99 € und 4,99 € sind Vorschläge aus APP.md, in der App kommen sie von Apple.
- Selbst geprüft, nicht blind benotet.

## Runde „auf 8“
- Vergangene Monate: gemähter Anteil = abgehakt, Rest graues hohes Gras. Startseite nennt den ersten Schritt des Befunds. Klee-Zeichnung entfernt.
- Bezahlseite: Bahnen = abgedeckte Monate (12 oder 1). Leeres Tagebuch: hohes Gras. Leeres Unkraut: Löwenzahn-Beispiel.
