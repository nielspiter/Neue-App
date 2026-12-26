# Wie Gradino misst und wie die Regeln geeicht sind

Stand 22.12.2026. Gerechnet am Rechner in Python mit denselben Formeln wie `Sources/Raster.swift`, `Sources/Horizont.swift`; Licht, Farbe und Horizont im Prüfsatz und Eichsatz außerdem mit dem übersetzten Swift-Code selbst. Ein Teil läuft als Test in der App (`Tests/WirkungTests.swift`).

## Sätze
- **Eichsatz** (184): 29 Alltagsfotos aus `qa/beispielfotos` und 155 Handyfotos aus imazen-26, Teil „train“.
- **Prüfsatz** (184): 159 Handyfotos aus imazen-26, Teile „validate“ und „test“, und 25 Fotos aus GB82. Beim Eichen nicht benutzt. Er wurde zweimal ausgewertet:
  einmal mit einer schärferen ersten Fassung der Licht-Regel, einmal mit der endgültigen (milderen). Beide Male kein Fehlalarm beim Licht.
- **Breiter Satz** (312, nur gemessen, nicht im Repo): CLIC 2025 (Unsplash) und CID22 (CC BY-SA), viele Studio-Porträts und Grafiken. Mit ihm wurde die Licht-Regel milder gestellt, er zählt also zur Eichung.

## Licht
Zu dunkel: Auch die hellste Stelle (99,5 % der Punkte liegen darunter) erreicht nur 30 % (linear). Zu hell: Mindestens 30 % der Punkte stehen in einem Farbkanal am Anschlag, mindestens 8 %
sind dabei farbig, und die Mitten sind hell. Korrektur: heller nur, bis die Lichter fast weiß sind; dunkler höchstens 2 Stufen, Weiß bleibt Weiß.
Seit 25.12. sinken Tiefen beim Abdunkeln nur gut halb so stark wie Mitten, und ab 10 % reinem Weiß sagt die App „teils ausgebrannt, nur etwas zu retten“.
Die neue Abdunkel-Regel ist bisher nur in Python nachgerechnet (29 Projektfotos und die 27 Fotos im Prüfsatz-Ordner, um 2 Stufen überbelichtet): Näher am Original
liegen je 15 von 18 erkannten Fotos, so viele wie vorher; der mittlere Abstand sinkt von 0,233 auf 0,224 und von 0,226 auf 0,219. Die Spalte „zu hell“ der Tabelle stammt noch von der alten Regel.

| | Fehlalarme an guten Fotos | 2 Stufen zu dunkel: erkannt / danach näher am Original | 2 Stufen zu hell: erkannt / danach näher am Original |
|---|---|---|---|
| 29 Projektfotos | 0 von 29 | 26 / 26 von 26 | 16 / 16 von 16 |
| Eichsatz Handy | 0 von 155 | 149 / 149 von 149 | 110 / 110 von 110 |
| **Prüfsatz Handy** | **0 von 159** | 157 / 157 von 157 | 112 / 112 von 112 |
| **Prüfsatz GB82** | **0 von 25** | 23 / 23 von 23 | 8 / 8 von 8 |
| Breiter Satz | 5 von 312 (3 davon Grafiken) | 306 / 303 von 306 | 167 / 167 von 167 |

Grenzen: Kleine Abweichungen bleiben meist ungemeldet: eine Stufe zu dunkel 2 von 159, eine Stufe zu hell 44 von 159, 1,5 Stufen zu dunkel 34 von 159. Etwa jedes dritte zwei Stufen überbelichtete Foto bleibt unerkannt.
Die falschen Belichtungen sind künstlich erzeugt; echte Fehlbelichtungen einer Kamera können anders aussehen. Ein absichtlich sehr dunkles Porträt kann als zu dunkel gelten.

## Horizont
Eine lange Gerade über mindestens 45 % der Breite, oben fast überall heller und ruhiger als unten, keine zweite gleich starke Linie. Gemeldet ab 1° bis 12°.

| | gemeldet | davon falsch |
|---|---|---|
| Eichsatz (184) | 6 | 0 |
| **Prüfsatz (184)** | 5 | **2** (Unterkante einer bemalten Wand, −4,6°, in der Serie nur „ansehen“; Wolkenrand vor einem Berg, 1,3°) |

Von 26 Fotos mit Meer, See oder weitem Land, künstlich um 2 bis 5° gedreht, findet Gradino 6 bis 9; die Abweichung liegt dann unter 0,1°. Die übrigen meldet es als „nicht zu beurteilen“.

## Farbe
Nur fast graue Flächen; neun Zehntel davon müssen in dieselbe Richtung zeigen. „Wirkt kühl/warm“ steht im Prüfsatz bei 15 bis 16 von 184 Fotos (Eis, Berge im Dunst, Lampenlicht) und wird nie ungefragt geändert.
Künstliche Stiche von 20 bis 35 % werden je nach Motiv nur bei etwa 10 bis 22 % der Fotos erkannt; nach dem Ausgleich war kein einziger mehr da.

## Gesicht
Erst wenn das Gesicht dunkel (bis 7 % linear) und das hellste Viertel der Umgebung hell ist (ab 35 %). An 38 Fotos mit Gesicht aus dem breiten Satz: ein Befund (dunkle Person vor weißem Himmel).
Seit 26.12. endet das Aufhellen schon bei 30 % statt 50 % linear (der Hintergrund bleibt gehalten), der Glanz auf Haut ist etwas stärker, und der fünfte Streifen geht bis +3 Stufen (in Python nachgerechnet, am Porträt und an der Montage).
Vorgeschlagen werden höchstens 1½ Stufen, im Hautbereich kommt ein Drittel Stufe Glanz dazu (`Schattenkarte.swift`). An der früheren Montage (jetzt `Tests/Vorlagen`) steigt das Gesicht von 0,045 auf etwa 0,16 (linear, in Python gerechnet);
der Himmel bleibt unverändert, der helle Saum ist weg. Eingestellt an nur einem Foto mit Gesicht, einer Montage; weitere echte Gegenlichtfotos fehlen noch.

## Schärfe
Siehe `Sources/Schaerfe.swift`. Geeicht und geprüft an denselben 29 Fotos; Verwackeln wird nur teilweise erkannt (48 von 58).
