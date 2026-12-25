# Aspekta (Astrologie): Meisterentwurf „Der Winkel“
Bilder `bilder/01…11`, `tafel.png`; Zustände `quelle/z1` Rechnung, `z2` Geburtspunkt unter dem Horizont. Neu rechnen: `node quelle/daten.js`, `python3 quelle/mond.py mond`, `node quelle/shot.js` (misst Rand, Überlappung, Kontrast; die zwei Kontrast-Meldungen zu 09 sind Fehlalarm, weiße Schrift liegt auf dem Himmel). `daten.js` und `mond.py` brauchen `/tmp/astroeng` (npm `astronomy-engine`) und `/tmp/moonpkg` (npm `globe.gl`). Inter steht für SF Pro.

## Was nur diese App hat
Sie rechnet jeden Tag einen echten Winkel aus: vom Mond draußen zu einer Stelle deiner Geburt. Du stehst im Scheitel, ein Schenkel zeigt zum Mond, der andere zu deinem Geburtspunkt. Daraus entsteht alles:
- **Heute:** ein Winkel. **Horoskop:** alle Geburtspunkte auf derselben Scheibe. **Tagebuch:** jeder Tag steht dort, wo der Mond stand; nach 27 Tagen ist er herum. **Muster:** gleiche Mondstellung liegt übereinander, Zusammenhänge werden als Einschnürung sichtbar.

Geprüft und verworfen: Panorama als Hauptseite (`quelle/skizzen.png`, rechts). Dort stimmen Höhen, aber der Winkel wird verzerrt. Es trägt jetzt die Seite Himmel.

## Satz und große Stelle je Seite
| Seite | In drei Sekunden | Groß |
|---|---|---|
| 01 Einstieg | Zwischen Mond und Geburt liegt ein Winkel. | Mond |
| 02, 07, 08 Heute | Bring etwas zu Ende; dieser Winkel ist der Grund. | Kuppel mit 120° |
| 03 Tag eintragen | Wie war dein Tag? | Tagesstück der Scheibe |
| 04 Muster | Stand der Mond quer, war der Tag schwerer. | Scheibe mit rechtem Winkel |
| 05 Tagebuch | Ein Mondumlauf aus deinen Tagen. | Scheibe mit Fotos |
| 06 Plus | Passt der Himmel zu deinen Tagen? | Beispiel eines Musters |
| 09 Himmel | Vier stehen gerade über dir. | Himmel mit Höhenlinien |
| 10 Horoskop | So stand der Himmel bei deiner Geburt. | Scheibe |
| 11 Profil | Deine Geburt, und was das iPhone verlässt. | kleine Scheibe |

## Zeichen (überall gleich)
- **Mitternachtsblau = Himmel über dem Horizont**, blasse Fläche = darunter. Im Tagebuch gibt es keinen Horizont, dort ist die Scheibe ganz blau.
- **Orange = deine Geburt, sonst nichts.** Das ändert die heutige Regel (Sonne, Mond, Aszendent orange): Die heutige Sonne wird weiß mit Ring. Stilregister Zeile 285 anpassen.
- **Weiß = heute / gemessen.** Weißer Ring im Scheitel = du. Mondfoto = der Mond, immer in echter Phase und Neigung.
- Tagebuch: oben immer die Geburts-Sonne, gegen den Uhrzeigersinn; Abstand und Größe des Punkts = Stimmung. 90° links und rechts = Quadrat.

## Warum die Bilder stimmen
- **Scheibe (02, 07, 08, 10, z1, z2):** Bildschirmwinkel = 180° + Länge − Aszendent (`WheelLayout.angle`). Alle Winkel sind echt, die waagrechte Linie ist der wahre Horizont, links Osten. Keine Höhenangaben auf dieser Scheibe, denn bei Körpern abseits der Ekliptik weicht die Höhe leicht ab.
- **Himmel (09):** y = Horizont − Höhe × 5, x = Himmelsrichtung. Dieselben Zahlen speisen Bild und Liste: Uranus 48°, Mond 46°, Saturn 41°, Neptun 38°. Pluto steht unter dem Horizont (−7°). **Damit ist der Pluto-Fehler behoben:** Bisher zeigte der Bogen den Stand auf dem eigenen Tagesweg (`ArcPlace.t`), nicht die Höhe.
- Gerechnet für 22.12.2026, 19:14, Wien, Beispielperson Mara; z2 für 23.12., 16:20. Satz, Uhrzeit und Tipps folgen `DailyReading`.
- **Muster:** 56 erfundene Tage, durch einen Nachbau von `PatternReport` gelaufen: 4 Tage, 1,5 zu 3,8, Zufall 0,2 % (Grenze 1,5 %). Er findet zusätzlich Quadrat zum Geburts-Jupiter, weil Sonne und Jupiter bei Mara nur 2° auseinanderliegen; deshalb „Zweiter Fund“.

## Farben (hell / dunkel)
Himmel 1B2350 / 232F75 · Stimmungsfläche 2A3570 / 35449A · unter dem Horizont E9EDF7 / 15182A · Horizont C3CADF / 363C5C · Geburt F47B2B, als Schrift B84B08 / FF9A57 · leise auf Blau B9C2E6 / C6CEF2 · Knopf 1B2350 / 9DAEFF · Grund FFFFFF / 0B0B0F.

## Maße (pt)
- Rand 20, Titel 34/40 Semibold, Kopfknopf 44, Hauptknopf 54, 14 bis 23 über der Leiste bzw. 42 vom unteren Rand.
- **Kuppel:** Radius 182, Horizont y 398, Bahn 126, Mond 66 breit, Geburtspunkt 20, Schenkel 2,5, Winkelbogen Radius 30, Zahl 44 Light in der Winkelmitte. Teilstriche 22 lang an den zwölf Zeichengrenzen, Zeichen 14.
- Liegt der Geburtspunkt unter dem Horizont, steht die ganze Scheibe da (Radius 150, z2). Eher tun/lassen folgt dann beim Rollen. Satz mit drei Zeilen schiebt die Scheibe nach unten.
- **Mondscheibe:** Muster Radius 162, Tagebuch 140, Plus 102. Stimmung 1 bis 5 bei 30, 44, 58, 72, 86 % des Radius. Fläche = gewichteter Schnitt je Richtung (Glocke, 7°). Fotos 48 auf dem Rand mit Linie zum Punkt. Liegen zwei Fotos näher als 20°, zeigt nur das neuere ein Bild.
- **Tagesstück (03):** etwa ein Tag Mondweg (14°), Tippfeld je Stufe 65 × 84. Anfangs ist nichts gewählt.
- Größte Schrift (07): Titel 44, Text 28, Knopf 72; Zeichen am Rand und die Beschriftung am Mond entfallen, der Grund steht als Text darunter.

## Bewegung
Heute: Der Schenkel zum Mond dreht sich in 0,7 s vom Geburtspunkt auf, die Zahl zählt mit; einmal je Tag. Tag sichern: Das Stück dreht sich an seine Stelle in der Scheibe. Bei reduzierter Bewegung sofort im Endstand.

## Was sich im Code ändert
| Datei | Änderung |
|---|---|
| `Views/SkyArc.swift` | `SkyArc` entfällt; neu `AngleDome` (Heute, Einstieg, Rechnung) und `SkyPanorama` (Himmel, Höhe × Richtung). `MoonDisc` zeichnet das Mondfoto mit gerechnetem Schatten. |
| `Views/TodayView.swift` | Datum, Satz, Kuppel, Grund als tippbare Zeile zur Rechnung, zwei Zeilen Tipps, Knopf. Weiter unten bleiben: Mehr Tipps, Nur Text, Tiefer schauen, Teilen, Hinweis „Unterhaltung“, Hinweis zum Ort. |
| `Views/SkyScreen.swift` | Panorama 70° bis 236°, sonst seitlich wischen; Standort-Link und Kamera-Hinweis unter der Liste. |
| `Views/DiaryViews.swift` | Scheibe statt Punktstreifen, `MoodPicker` als Tagesstück, `PatternSection` wird eigene Seite. Ändern des Tages bleibt am Datum oben. |
| `Views/BirthWheel.swift`, `ChartScreen.swift` | obere Hälfte blau, untere blass, alle Punkte orange; Verbindungen erst nach Antippen. Ohne Geburtszeit gibt es keinen Horizont: ganze Scheibe blass, Hinweis wie heute. |
| `Views/ProofView.swift` | Scheibe wie Heute statt `AngleFigure`; Regel und Satz „am Himmel jetzt“ bleiben darunter. |
| `Views/ProfileScreen.swift` | Kopf mit eigener Scheibe, Abschnitt „Das verlässt dein iPhone“. Abzeichen, Datenschutz und Löschen bleiben darunter. |
| `Recipe.swift` / Kern `PaywallView` | eigene Bezahlseite statt Vergleichstabelle, Preis und Datum aus dem Apple-Angebot. |

**Heute ohne Geburtszeit:** Uhrzeit weglassen, Scheibe ohne „genau um“. **Tage ohne Mond-Winkel (4 %):** Statt des Mondes steht der auslösende Planet als weißer Punkt im Schenkel. **Neumond:** Mond nur als Rand, bleibt durch den Schenkel auffindbar.

## Fehler aus note.md
1. **Pluto über dem Mond:** siehe oben. Prüfung für den Bau: Test, dass die Reihenfolge der y-Werte der Reihenfolge der Höhen entspricht.
2. **Ort widerspricht sich:** `birth.note` und `birth.place.footer` in `texte/de_en.py` (und sieben Sprachdateien). Neu eine einzige Aussage: „Bei der Suche gehen Suchwort und Ort an Apple. Deine Geburtsdaten bleiben auf diesem iPhone.“ `birth.place.optional` angleichen; `data.apple` nennt „Suchwort und Ort“. Im Profil so gezeichnet (11).
3. **Bezahlseite am Fuß angeschnitten:** 06 passt ganz auf 852 pt. Bei kleineren Geräten schrumpft zuerst die Scheibe; Knopf, Abbuchung und Links bleiben sichtbar. Größte Schrift rollt.
4. **Blass:** volle Himmelsfläche und echtes Mondfoto.

## Fotos
- **Mond:** `quelle/mond.png` ist aus der Mondkarte im npm-Paket `globe.gl` gerechnet (vermutlich NASA, Herkunft nicht belegt). **Vor dem Bau ersetzen** durch die NASA-Karte „CGI Moon Kit“ (Scientific Visualization Studio, `lroc_color_poles`); Nutzungsbedingungen dabei prüfen. Der Server war hier gesperrt.
- Tagebuch: Nudeln und Frühstück aus der App, Katze (Pfotencheck) und Curry (Grünteller) aus dem Repo, alle dort als CC0 geführt. Gebraucht werden noch drei private wirkende Winterfotos: Spaziergang am Kanal im Dezemberlicht, Regenfenster, Kaffee mit zwei Händen. `demo-wiese.jpg` passt nicht zum Dezember.

## Noch schwach
- Der Begriff „Geburts-Saturn“ bleibt für Neulinge erklärungsbedürftig; die Zeile führt zur Rechnung.
- Die Scheibe im Tagebuch braucht ihre Erklärzeile. Mit wenigen Tagen ist sie leer, dieser Anfangszustand ist noch nicht gezeichnet.
- Der Einstieg ist ein Schaubild: Vor der Eingabe kennt die App weder Ort noch Geburt, deshalb steht dort keine Gradzahl.
- Viel Nachtblau auch am Tag. Am Gerät mittags prüfen.
