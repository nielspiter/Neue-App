# Finmetra (Fangbuch): Meisterentwurf „Der Fisch hängt am Maß“
Bilder `bilder/01…07`, `tafel.png`, `entwurf.html`. Quelle in `quelle/`: `daten.js` (einzige Datenquelle), `fische.js` (Fischformen), `seiten.js`. Bauen `node bau.js`, prüfen `node pruefen.js` (zuletzt ohne Befund). Code nur gelesen: `Apps/Fangbuch/Sources`.

## Leitidee, neu gedacht
Das Lineal steht jetzt senkrecht. Oben ist der **Anschlag** (Linie 2 pt über die volle Breite = 0 cm), dort hängen alle Fische mit dem Maul. So wird der Fisch bis zu 375 statt 318 pt lang, die Zahl steht an seinem Schwanzende, und mehrere Fänge hängen im selben Maßstab nebeneinander.

## Satz je Seite
| Bild | In drei Sekunden | Groß |
|---|---|---|
| 01 Einstieg | Ein Foto, und dein Fisch hat Art und Länge. | der Barsch am Maß |
| 02 Heute | Das habe ich heute gefangen. | die Fänge des Tages, gemeinsam am Anschlag |
| 03 Fangkarte | Bachforelle, 52 cm, über dem Schonmaß. | das eigene Foto |
| 04 Rekord | 5 cm länger als der bisherige. | zwei Barsche, der Unterschied als Band |
| 05 Rekorde | Je Art der längste, alle im selben Maßstab. | die sieben Fische |
| 06 Bezahlseite | Aus dem Foto werden Art und Länge. | der eigene Fang mit Ergebnis |
| 07 größte Schrift | wie 02, ein Fang nach dem anderen | Barsch und 36 |

## Eine Bedeutung je Zeichen und Farbe
- Farbiger Fisch = eigenes, freigestelltes Foto. Schiefergraue Zeichnung = kein freigestelltes Bild vorhanden. Gibt es trotzdem ein Foto (Forelle in der Hand), liegt es klein bei der Zahl.
- Petrol #0A7F8A = antippbar, sonst nirgends. Rot #C62828 = Schonmaß, sonst nirgends. Hellgrau #EDF1F3 = Spanne zwischen zwei Längen (geschätzt 34–38, Zuwachs 31–36). Aktiver Reiter: Schriftfarbe.
- Linie 1 pt in Schriftfarbe = Länge dieses Fangs. Schrift #0E1316, Nebentext #5A656F, Haarlinie #E6E9EC, Teilstriche #97A1AB.

## Fische (`quelle/fische.js`, fertige Dateien `quelle/fische/fisch-*.png|svg`)
Elf Formen, von Hand aus den Artmerkmalen gesetzt: Hecht mit weit hinten sitzender Rücken- und Afterflosse, Zander und Barsch mit stacheliger erster Rückenflosse und Binden, Forelle mit Fettflosse und fast geradem Schwanz, Karpfen mit langer Rückenflosse und Barteln, Brachse hochrückig mit langer Afterflosse, Rotauge, Wels, Aal, Rutte, Stör. Bewusst einfarbig wie ein Stich: Sie geben nicht vor, ein Foto zu sein. Ersetzen die elf Bilder `fisch-*` in `Assets.xcassets`; `FishOutlines.swift` aus denselben Pfaden neu erzeugen (Rumpf, Flossen, Schwanz vereinigt). Höhe : Länge: hecht 0,273, zander 0,351, barsch 0,485, forelle 0,378, karpfen 0,516, brachse 0,648, rotauge 0,468, wels 0,282, aal 0,129, rutte 0,276, stoer 0,280. Dunkel: gleiche Bilder, Rücken eine Stufe heller, damit er sich vom Grund abhebt; das ist noch zu prüfen.

## Maße (393 × 852)
- Rand 20. Latte bei x = 48, Teilstriche nach rechts 14/10/6 bei 10/5/1 cm, Zahlen 13 rechtsbündig bei x 40. Fisch ab x ≈ 72. Bild um 90° im Uhrzeigersinn drehen: Maul oben, Rücken rechts.
- pt je cm: 01 10,4 · 02 7,7 (bis 60) · 03 4,9 · 04 9,1 · 05 3,2 · 06 6,9 · 07 7,4. Regel: Endwert nach `TapeMath.top`, Höhe der Latte 02 = 462, 01/04 rund 415/364.
- Anschlag y: 76 · 120 · 300 · 84 · 126 und 472 · 162 · 124.
- Titel 28/34 (01, 04, 06: 34/40), große Zahl Light 72, je Fang 44, Rekorde 28. Knopf 56, Kopfknöpfe immer Kreis 44.
- 04: „+5 cm“ steht genau im Band zwischen 31 und 36 cm. Unter 3 cm Zuwachs passt sie nicht hinein, dann unter die Linie.
- Mehr als zwei Fänge heute: seitlich rollen, Latte bleibt stehen. Ein Fang: Maßstab und Zahl wie 01, daneben „Neuer Rekord“ nur wenn wahr. Heute nichts: letzter Fang mit Datum. Noch nie etwas: Umriss wie bisher (`EmptyTape`), aber hängend.
- 05: nach Länge sortiert, je Anschlag so viele, wie in 303 pt passen; alle Reihen im selben Maßstab, danach Köder, Monate, Ziele wie bisher. Nur Geschätzte als Umriss mit „≈“.

## Bewegung
Fisch gleitet vom Anschlag nach unten (0,6 s), die Längenlinie läuft mit, die Zahl zählt. 03: rote Linie erscheint zuletzt. 04: alter Fisch hängt schon, der neue wächst an ihm vorbei, das Band füllt sich, `.success`. Bewegung reduzieren: sofort fertig.

## Was sich im Code ändert
| Bild | Datei / Ansicht |
|---|---|
| alle | `Views/MeasureTape.swift`: `MeasureTape`, `FishAtTape`; `Style/FishPicture.swift`: `FishOnTape` senkrecht. `TapeMath` bleibt bis auf die Lage |
| 01 | `HeroViews.swift` `WelcomeHero`: Bild über dem Titel, Datenschutzsatz unverändert und vollständig |
| 02, 07 | `WaterView.swift` `heroBlock` zeigt alle Fänge von heute; `CatchHeadline` je Fisch; „Alle 12 Fänge“ in den Kopf. Schonzeiten-Zeile und Gewässer/Köder folgen beim Rollen direkt unter den Fängen, nichts entfällt |
| Leiste | `FangShell.swift`: Mittelpille entfällt, dafür der volle Knopf „Fang fotografieren“ über der Leiste auf allen vier Reitern (nicht auf Unterseiten). Rollt Inhalt darunter durch, kommt die Haarlinie |
| 03 | `CatchResultView.swift` `top`, `facts`; `VerdictBlock.swift`: Zeichen `VerdictSign` entfällt hier, das Lineal zeigt es selbst. Mit freigestelltem Fisch: gleiche Seite, der eigene Fisch hängt groß links, das Foto entfällt |
| 04 | `SavedMoment.swift` `stage`, `gain`, `words` |
| 05 | `RecordsView.swift` `RecordPanorama` |
| 06 | `FangPaywall.swift` `stage`, `planList` (Zeilen statt Karten), `charge` |
| Nachmessen, ohne Foto | `MeasurePage.swift`, `ManualEntryView.swift`: gleiche Latte, senkrecht ziehen statt waagerecht; nicht gezeichnet |
Beißzeit bleibt waagerecht (Tageszeit, keine Länge). Tests anpassen: `LinealTests`, `LeitbildTests`.

## Texte (8 Sprachen)
Neu: „Alle %d Fänge“, „Fotografieren“ (große Schrift), „Nur selbst gemessen“, „Art aus deinem Foto“, „Länge geschätzt am Maßband im Foto“, „%@ in %@ laut Tabelle, noch nicht amtlich bestätigt.“, „Jährlich“, „Monatlich“, „%d Tage gratis, bis %d Fotos am Tag und %d insgesamt.“, „Ab %@ %@ im Jahr, jederzeit kündbar.“, „Dein längster %@“ (Artikel je Fisch beachten: der Barsch, die Forelle, das Rotauge; sonst weiter „Neuer Rekord: %@“).
Bleibt Pflicht: „noch nicht amtlich bestätigt“ samt Verweis „Amtliche Regel“ auf der Fangkarte; bei belegten Arten weiter der Vergleichstag. Hinweis, Warnung bei Entnahme und Quelle unter dem Knopf unverändert.

## Belege
26 cm Bachforelle Bayern: `Rules.swift:185`. 25 am Tag, 150 im Monat, Testwoche 10 und 30: `FairCap.swift`. 3 Gratis-Fotos, 7 Tage, 24,99 €/4,99 €: `Recipe.swift` (Preis am Gerät von Apple). Alle sieben Rekorde aus den zwölf Beispielfängen (`RootView.samples`). Probe endet 7 Tage nach dem 13.6. = 20.6.
06 zeigt eine Schätzung (34–38). Ist der eigene Fang nachgemessen, dort „36 cm, selbst gemessen“ (`stage` unterscheidet das schon); ohne eigenen freigestellten Fang das Beispiel mit dem Wort „Beispiel“.

## Befunde aus geraet4.md
| Befund | Behebung |
|---|---|
| 02 Lineal unter dem Foto misst scheinbar das Bild | Es misst jetzt einen ganzen Fisch, links unter dem Foto; das Foto endet am Anschlag |
| 02 zu viel, Herkunft eine Zeile | links der Vergleich, rechts Art, Länge, Urteil; Herkunft eine Zeile |
| „Andere Art“, „Ändern“, „Amtliche Regel“ als Verweis erkennbar | überall Petrol, halbfett, 44 pt hoch |
| Fischbilder zu gleichförmig, wirken erzeugt | neue Formen je Art, ein Ton; eigenes Foto auch in Rekorden |
| 06 Beißzeit: Fische, „Jetzt“-Linie, Beschriftung | nicht Teil dieser sieben. Neue Formen einsetzen, 26 pt breit, Mitte = Uhrzeit, Linie über die ganze Höhe, Sonnenzeiten außerhalb der Flächen |
| Erste und letzte Zahl nicht am Strich, 35 und 40 rücken zusammen | senkrecht steht jede Zahl mittig an ihrem Strich, nur alle 10 (05: alle 20), die 0 ist der Anschlag. Neben dem Schonmaß entfällt eine Zahl unter 15 pt Abstand |
| 14 Schließen-Knopf auf dem Maul | auf der Fangkarte Foto so legen, dass der Kopf unter y 110 beginnt; bei großer Schrift Kopfzeile wie im Code |
| „Ohne Foto“ | „Ohne Foto eintragen“ |

Offen: 07 nutzt 40 pt Text, weil die App bei `.accessibility3` begrenzt ist. Es gibt nur ein freistellbares Beispielfoto, darum trägt derselbe Barsch fünf Bilder; ein zweites gemeinfreies Fischfoto von der Seite würde helfen.
