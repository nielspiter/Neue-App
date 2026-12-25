# VentoMap (JagdKarte): Meisterentwurf der sieben Hauptseiten
Leitidee unverändert: **Dein Geruch auf der Karte.** Neu ist das **Lichtband**: ein gelber Strich von jetzt bis zum Ende des Büchsenlichts, auf dem man die Stunde wählt. Ein Bedienelement ersetzt Stundenfelder, Lichtzeile und kleine Rose.
Quellen: `quelle/daten.js` (alle Beispieldaten), `seiten.js` (Zeichnung), `gelaende.py` (gerechnetes Kartenbild), `bau.js` (Bilder), `mess.js` (Prüfung).

## Runde 2: was neu ist
- **Tiere entfallen, Trittsiegel ersetzen sie** (01 Fährte, 04 Wahl, 05 Karte und Legende). Raster 48, Laufrichtung oben, Pfade in `seiten.js` `SPUR`. Rehwild: zwei schmale, spitze Schalen. Schwarzwild: breiter und stumpfer, dahinter seitlich das Geäfter. Fuchs: schmales Oval, die zwei vorderen Zehen weit vor den äußeren, mit Krallen.
- **Übrige Arten beim Bau** (`GameGlyph.swift`, heute elf Zeichen): Rot-, Dam-, Sika-, Muffel- und Gamswild brauchen eigene, nachgeprüfte Schalen; Feldhase, Vögel und Marderartige ebenso. Solange eine Form nicht von einem Jäger bestätigt ist, steht nur das Wort, nie das Siegel einer anderen Art.
- **„Hier ansitzen“ gibt es nicht im Code und ist darum nicht gezeichnet.** Der Reiter „Ansitz“ (`SitView.swift`) zeigt nur Empfehlung, Licht, Mond; `HuntType.stand` ist eine Angabe am Abschuss. Kein Beginn, keine Dauer, kein gespeicherter Ansitz. 03 ist deshalb eine Antwortseite ohne schwarzen Knopf: „Hier eintragen“, darunter Abschuss und Sichtung gleich stark. Wird ein Ansitz später gebaut, wird er dort Hauptknopf.
- **Gewählt** heißt überall schwarzer 2-pt-Rand; schwarz gefüllt sind nur Hauptknopf, Plus und der neueste Eintrag auf der Karte.
- **Schreibweise Wind** überall „Wind SW 3 Bft“, in der Liste „Wind W“ (Stärke wird je Abschuss nicht gespeichert: `Models.swift` `windRaw`).
- **Sitz und Einrichtung:** „Sitz“ steht nur, wo Wind beurteilt oder je Sitz gezählt wird. Die Grenze des Gratis-Umfangs gilt für alle Einrichtungen, auch Kirrung und Kamera (`Recipe.freeFacilities`), darum heißt es auf 06 beide Male „Einrichtungen“.

## Ein Satz je Seite
| Bild | Satz | Die eine große Stelle |
|---|---|---|
| 01 Einstieg | Die Karte zeigt, ob dein Geruch zum Wild zieht. | Fahne, 300 pt |
| 02 Karte (täglich) | Eichenkanzel passt heute bis zum letzten Licht. | Das Revier mit vier Fahnen |
| 03 Sitz | Hier passt der Wind, auch wenn er um 16 Uhr dreht. | Rose, Radius 118 |
| 04 Abschuss (wichtigste Handlung) | Ein Überläufer, 42 kg, hier und jetzt. | Gewicht, 76 light |
| 05 Strecke (Erfolg und Sammlung) | Das achte Stück des Jahres, und wo es lag. | Revier mit Punkten, daneben 92 light |
| 06 Bezahlseite | Premium sagt dir auch im zweiten Revier, welche Sitze passen. | Zwei Reviere auf einer Karte |
| 07 Karte, größte Schrift | Eichenkanzel, bis 16:59. | Name, 56 semibold, derselbe Sitz mit Ring und Name auf der Karte |

## Eine Bedeutung je Zeichen und Farbe
- **Gelb #FFC700 = Büchsenlicht**, sonst nirgends. Plus wird schwarz, Farbpunkte je Wildart entfallen. Auch die Premium-Marke in Eintragen und Ich muss dann von Gelb auf `soft` wechseln. Weicht vom BAU.md ab (dort Plus und Marke gelb).
- Grün, Orange, Rot = Windurteil, immer mit Haken, halbem Kreis oder Kreuz. In 03 steht das Urteil als Wort im Blatt, das Zeichen am Sitz entfällt dort.
- Schwarzes Dreieck an der Rose = Wind jetzt, weißes = Wind später; beide sind beschriftet. Rose zeigt Herkunft, Fahne zeigt Zugrichtung.
- Schwarz = Hauptknopf, Plus, gewählt.

## Maße (pt, 393 × 852)
Rand 20. Titel 30/36 semibold, Oberkante 60, Kopfknöpfe 44 rund auf #F3F5F7. Text 17/22, Neben 15/20, klein 13/18, Quellen 11/14 #4A515C.
- **Blatt unten (02, 03, 07):** volle Breite, oben Radius 28, Schatten 0/-4/20 schwarz 7 %. Menüleiste ist Teil des Blatts, 84 hoch, ohne eigene Kapsel. Auf rollenden Seiten eine 1-pt-Linie darüber.
- **Farben neu, damit Weiß darauf lesbar ist (mindestens 4,5:1):** Flächen #0F8655, #BE5800, #CF2440; Schrift auf der Karte #086A44, #8F3A00, #A81330.
- **02:** Blatt 290, Name 26, Zustand 17. Zeile „Büchsenlicht / noch 2 Std. 54 Min.“ 15, Band 353 × 14 mit dunklem Ende (letzte 10 %), Griff 26, je Stunde 44 Tippfläche. Karte 0,17 pt je Meter. Beste Wahl: Kreis 42, Name 17; übrige 34 und 14, darunter das Urteil als Wort, 13 semibold.
- **03:** Sitz bei y 310, 0,3 pt je Meter, Rose Radius 112, Kranz 9, Buchstaben 27 außerhalb, Zeitangaben 14 mit 8 Abstand zum Kranz. Blatt 308, Urteil 28, Ringerklärung 15 mit kleinem Kranz 22, zwei Knöpfe 52 hoch, Abstand 10.
- **04:** Kartenbild 353 × 150. Wildart 96 hoch, Siegel 44. Alter und Geschlecht je eine Reihe 44, Abstand 10. Gewicht 76 light mit feiner Linie (Tipp öffnet Tasten, gibt es schon). Minus und Plus 56.
- **05:** Ausschnitt 214 × 222, weiße Kreise 23 mit Siegel 17, neuester schwarz 30. Kartenhinweis 10 unter dem Bild, 14 bis zur Linie. Zeilen 58 plus Linie.
- **06:** Karte 336 hoch, 0,083 pt je Meter. Preiszeilen 60, Termine als Tabelle mit Spalte 112.
- **07:** Text 53/60, Name 56, gewählter Kreis 56 mit schwarzem Ring 4, Name dort 28, übrige 38. Leiste, Uhr und Apples Angaben wachsen nicht mit.

## Bewegung
Griff ziehen: Fahnen drehen in 0,28 s aus dem Sitz, Farben und Zeichen blenden um, Haptik je Stunde. 04 nach 05: der neue Punkt erscheint, der Ring zieht sich einmal zusammen, die Zahl springt weiter. „Bewegung reduzieren“: nur überblenden.

## Was sich am Code ändert
| Datei | Änderung |
|---|---|
| `Views/MapScreen.swift` | `header`: Titel und eine Zeile „Wind aus Südwest, 2 Sitze passen“. `choiceCard`, `hourRow`, `lightLine` werden Blatt mit Lichtband (`timeline.picks`, `lightEnd`). Standort in die Kapsel oben. `credits` 12 über dem Blatt; `frameCamera` hält 24 Abstand zur Zeile. |
| `Views/RootView.swift` | `FloatingBar` wird feste Leiste, Plus schwarz. |
| `Views/SeatScreen.swift` | Grenze und Schleier entfallen auf dieser Seite. Zweiter Zeiger aus `WindTimeline.turn`. Satz dazu in `SeatText.advice`. `WindRing`-Erklärung als Zeile; `buttons`: beide `.jkQuiet`, darüber „Hier eintragen“. |
| `Views/Forms.swift` | `HarvestForm`: Kartenbild höher, **Geschlecht getrennt vom Alter:** heute legt `GameName.choices` in `Game.swift` männlich und weiblich bei Frischling, Überläufer und Kitz zusammen und speichert „offen“. Neu zwei Reihen, Alter und Geschlecht; Feld `Harvest.sex` und Tabelle können es schon, Namen (Keiler, Bache) bildet weiter `GameName.name`. Gewicht groß, Foto und Notiz als Textknöpfe. |
| `Views/LogView.swift` | Umschalter als Text, Siegel statt Farbpunkte, jüngster Eintrag von heute schwarz, Zeile mit „Wind W“. Nach „Abschuss sichern“ öffnet Strecke (neu, heute schließt sich nur das Formular). |
| `Views/PremiumView.swift` | Statt zweier Ausschnitte eine Karte mit beiden Umrissen, darunter je Revier die Zahl passender Sitze (`WindFit.rate`, ohne Wind entfällt sie); Tabelle Heute, Erinnerung, Abbuchung; `SeatTallySample` entfällt. |
| `Views/PlanView.swift` | `WelcomePicture`: Rehfährte statt Tieren, „Rehfährte“ und „Dein Geruch“ beschriftet. |
| `strings_gen.py` | Neu: „passt bis zum letzten Licht“, „Lichtende“, „Um %@ dreht der Wind auf %@. Das passt hier auch.“, „Dein Geruch“, „Rehfährte“, „Grün im Ring: Wind aus %@ passt“, „Hier eintragen“, „noch %@“, „dunkel“, „Erinnerung, wenn du sie erlaubst“. Je acht Sprachen. |

## Behauptungen, am Code geprüft
- Gratis ein Revier, acht Einrichtungen: `Recipe.swift` `freeReviere`, `freeFacilities`; Sperren in `RootView.swift` `revierLocked`, `facilityLocked`. Einträge unbegrenzt: kein Zähler dafür vorhanden.
- Premium „Strecke je Sitz“: `SitView.swift` `perSeatSection`, nur mit `hasAccess`. „Liste als Tabelle“: `LogView.swift` `shareMenu`, CSV nur mit `hasAccess`.
- Mehrere Reviere auf einer Karte: `MapScreen.swift` `ForEach(reviere)`. „Erlengrund“ ist ein Beispiel und so beschriftet, Sitze aus `WindArt.swift` `neighbourSeats`. `choiceCard` rechnet je gewähltem Revier.
- 7 Tage, 22,99 € und 2,99 €: `Recipe.swift` (Beispielpreise, echte kommen von Apple). Probezeit nur beim Jahr. Erinnerung an Tag 5: `Reminders.trialReminderDay`, nur mit erlaubten Mitteilungen; sonst entfällt die Zeile.
- Sitzurteil: `WindFit.rate`, bis wann: `SeatOutlook.goodUntil`. Fahnenlänge: `ScentFlag.length`; in 03 und 04 ist sie auf das Bild angepasst.
- Lichtende 16:59 am 20.12.2026 für 50,505 N, 9,24 O nachgerechnet (bürgerliche Dämmerung wie `Astro`).

## Beispieldaten
Heute ist der 20.12.2026. Abbuchung und Erinnerung werden daraus gerechnet, ebenso Urteile, Anzahl passender Sitze und Strecke (4 + 3 + 1 = 8). Gegenüber `DemoData` geändert: neuer Überläufer heute 16:34, Überläufer vom 28.11. auf 16:48 (vor dem Lichtende), zwei Orte auseinandergerückt; Kirrung und Suhle nicht gezeichnet. Rehkitz bleibt vor der Ricke.

## Befunde aus geraet3.md
1. Kopf der Karte: zwei Zeilen, Büchsenlicht unten im Band.
2. Quellen: eine Zeile, gleiche Grundlinie, nichts läuft hindurch. In der App stehen dort Apples eigene Marken und Links; der Entwurf zeigt nur Platzhalter in Schrift. In langen Sprachen zwei Zeilen.
3. Leere Karte: hier nicht gezeichnet. Im Code zeigt `ExampleGround` ein Beispielrevier; offen bleibt der hellgraue Zustand ohne Netz und das Warten auf geladene Kacheln im Fotomodus.
4. Größte Schrift: Quellen frei über dem Blatt.
5. Sitz: keine Grenzlinie mehr, Zeiger sitzt im grünen Bogen. „Knapp“ wird im Code schon begründet (`seat.nearMiss`).
6. Revier zeichnen (21): nur noch „Punkt am Fadenkreuz setzen“, Satz und Knopf nennen denselben Weg. Der Text steht bereits so in `draw.hint`.

## Größte Schrift, Rest der Seite
Das Blatt mit „Jetzt“ bleibt stehen, Kopf und Karte rollen. Reviername und Ebenen stehen unter der Karte, danach alle Sitze als Liste mit Name und Urteil. Darum trägt die Karte dort keine Namen. Der Code begrenzt heute auf `accessibility2`; diese Grenze muss für Kopf und Blatt fallen.

## Messung
`mess.js`: Rand, Schnitt an Leiste und Blatt, Überlappung, Kontrast 4,5:1, Tippflächen 44. Zwei Meldungen sind leere Zeilenhöhe großer Schrift (8 und „Jagdjahr“, „Jetzt“ und „SW 3 Bft“), die Zeichen berühren sich nicht. Text auf der Karte ist gegen das dunklere Waldgrün gerechnet. Nicht erfasst: Tippflächen von Preiszeilen, Lichtband und Fußzeile (nach Maß 60, 44, 44).
Größte Schrift: Der Standort-Knopf steht dort im Menü Ebenen (wie BAU.md).
