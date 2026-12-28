# Notenpult, Lauf 11 (28.12.2026)
App-Zweig `claude/instrument-leitbild`, Commit **151ae038af4c1a81c44a8e232610357d03c8d51d** ([skip ci]).
**Noch nicht gebaut:** Der Stand ist weder kompiliert (nur die Notenerkennung und Reihenrechnung unter Linux) noch getestet noch fotografiert, weil Prüflauf und Fotosatz ausgesetzt sind. CI 52200245729 (grün) gilt nur für den Stand davor, 33fefb761.

## Behoben
| Punkt | Umsetzung | Beleg |
|---|---|---|
| Springen beim Start (25 zu 25b) | Abschnitt üben, normale Schrift: Titel und Noten beim Spielen an derselben Stelle, gleiche Größe, gleicher Abstand; unten kommen Reihen dazu, der Rest geht an die Taktlinie. Beim Durchspielen bleibt der Titel stehen. | Rechnung unter Linux, 7 iPhone-Größen: gleiche Reihen, alles im Platz. Bei hohen Zeilen mit langem Takt sprang die Größe vorher in 14 von 14 Fällen. Neuer Test. Bilder offen |
| K1 große dreistellige Taktzahl links | Suche bis 5 statt 3 Linienabstände; reicht der Druck weiter, ist es Text und bleibt | Gezeichnete Blätter: vorher bis 19 Bildpunkte abgeschnitten, jetzt höchstens 2 (weicher Rand, 1 Fall). Neuer Test |
| K2 Klavier mit Klammer, Strich und Zahl | Zeile beginnt erst, wo alle fünf Linien liegen | 18 Fälle: Rand vorher 21 bis 33 Bildpunkte zu weit links, jetzt am Strich (2 Bildpunkte). Beispielblatt unverändert erkannt. Neuer Test |
| E6 Motiv p07 | Der Foto-Mac war sehr langsam, die Rechnung beim Auslösen nicht fertig. Motiv steht jetzt direkt nach 14 | Kein Programmfehler; **ob es hilft, zeigt erst der nächste Fotosatz** |
| Antwort nach dem Urteil brach auf zwei Zeilen um | Kurze Sätze in 8 Sprachen („Gut, jetzt 80“), Platz oben links unverändert | Breiten nachgerechnet, neuer Test |
| Fund 41 | Datum und Zahlen folgen der Textsprache, Region bleibt | Neuer Test |
| Datenschutz-Angabe | Geräte-Kennung ergänzt | Neuer Test |

Neue Tests in `Tests/RundeElfTests.swift` (8), keine alte Erwartung geändert.

## Zurückgestellt: E1 bis E5
Zurückgenommen, nicht im App-Stand. Der Entwurf liegt als `Notenpult-11-entwurf-E1-E5.patch` hier (gegen 33fefb761, **nie kompiliert**, nicht einfach übernehmen: überschneidet sich mit dem Obigen).
- **E1** Antwort statt „Start/Ziel“ direkt unter der Treppe, 4 Sekunden, sauber in Blau.
- **E2** Ein Hinweis mit Knopf „Takte markieren“ über den Noten, vor dem Start etwa vier Zeilen, darunter „Mehr Zeilen“.
- **E3** Alle Zeilen bis zum Rand 24. Beispielblatt: Linienabstand 8,3 bis 10,4 bei 375 pt; dafür müssen Zeilen bis 1,3-fach verschieden groß sein, die ±12 % der Prüfer reichen nicht (das Beispiel braucht 1,22). Durchspielen: schon vor dem Start dieselben Reihen.
- **E4** Klammern einfarbig, in der Liste „76 von 120“.
- **E5** Echter Fahrplan-Ausschnitt statt Schmucktreppe, Linie zwischen Plus und Gratis, Erinnerung in der Jahreskarte, Abbuchungstext vollständig.

## Offen
1. Prüflauf und Fotosatz für 151ae038a. Besonders 16, 17, 23c, 25, 25b, 19, 21, 22, p02, p07.
2. **Durchspielen (15 zu 16 beim ganzen Stück)** wechselt beim Start weiter vom ganzen Blatt zu großen Reihen; das löst erst E3.
3. **Kurze Abschnitte (eine Notenzeile):** Weil die Noten oben stehen bleiben, sind auf großen iPhones beim Spielen rechnerisch etwa 180 bis 260 pt zwischen Noten und Taktlinie leer. Bewusst so gelassen, gehört in die Sollbeschreibung.
4. Die Fotos aus d45556d6a sind noch nicht auf dem App-Zweig.
5. K1, K2 nur an gezeichneten Blättern geprüft: Klavierblätter mit Strich bei den etwa 20 echten Blättern ansehen.
6. Nur am iPhone prüfbar: Ton, Mikrofon, Bluetooth, VoiceOver, echte Notenfotos.

**AUFLAGE (unverändert):** KI-Dienst mit dem Feld `bar_flow` vor oder mit der App veröffentlichen.
