# Bauplan gegenüber dem heutigen Code (Zweig claude/jagdkarte-leitbild, 02324996)
Nach Wirkung sortiert. Maße in pt bei üblicher Schrift. Bildquelle für jedes Maß: `quelle/seiten.js`.
1. **Karte, übliche Schrift** (02, 08)
   - `Views/Support.swift` `FacilityPin`: nicht gewählte Sitze als Urteilszeichen Radius 12 mit weißem Rand 2 (wie `WindArt.seat` auf der Bezahlseite), ohne Sitz-Zeichen; Tippfläche bleibt 52. Sitz ohne Urteil (kein Wind): heutiges Sitz-Zeichen behalten. Gewählt: Radius 22, Ring 28, Name 17 semibold.
   - `FacilityPin.lines`: das Wort „passt/knapp/passt nicht“ entfällt. Gewählter Sitz nur Name. Sonst Name 14 semibold und höchstens eine Zeile 13 medium, hell #3F4650, dunkel #C3C8D0, nie in Urteilsfarbe. Inhalt in dieser Reihenfolge: `outlook.nextGood` → `seat.fitsFrom` („Passt ab 16 Uhr“); jetzt gut und `outlook.change` → `seat.tightFrom`/`seat.badFrom` („Ab 16 Uhr knapp“); knapp oder schlecht ohne Änderung → `SeatText.needs`, erster Buchstabe groß, höchstens zwei Winde (heute drei); jetzt gut ohne Änderung → keine Zeile. Dafür bekommt `FacilityPin` den `SeatOutlook` ab der gewählten Stunde (`timeline.starting(at: hour).outlook`) statt nur der Windrichtung. VoiceOver sagt Name, Urteil und diese Zeile.
   - Zieht man das Band auf 16 Uhr, wechseln Zeichen, Fahnen und Zeilen mit; das folgt aus demselben `outlook`.
   - `MapScreen.plumeView`: Deckkraft 0,62 für nicht gewählte Sitze. Ist keiner gewählt, alle voll.
   - `MapScreen.choice`: über dem Namen 15 grau `sit.best.today`; bei gewählter Stunde oder Wind von Hand `sit.best.now` bzw. die Stunde. Grüne Zeile: Ist `goodUntil` des Besten später als bei jedem anderen jetzt passenden Sitz, neuer Text `fit.longest` mit `SeatText.until`. Ist er der einzige jetzt passende, bleibt `SeatText.state`. Passen mehrere gleich lang, oben `sit.fits.today` statt „Beste Wahl heute“, darunter `SeatText.state`. Blatt wird 18 höher.
   - `MapScreen.map`: Schleier außerhalb der Grenze, im Code heute nicht vorhanden: `MapPolygon` aus einem großen `MKPolygon` mit der Reviergrenze als `interiorPolygons`, Füllung `AppRecipe.page` mit Deckkraft 0,58 hell, 0,42 dunkel; unter Grenze, Fahnen und Zeichen. Nicht beim Zeichnen oder Verschieben.
   - `NameLayout`: ob ein Name über Gewässer liegt, kann die App nicht prüfen (Apple liefert die Flächen nicht); durch die kürzere Zeile ist der Fall selten.
2. **Karte, größte Schrift** (07), `MapScreen`, `NameLayout`
   - Name jedes Sitzes 20 semibold (heute 24) unter dem eigenen Zeichen, auch beim gewählten: in `nameSpots` `size: .zero` und `spots[chosen] = nil` streichen. Plätze bei großer Schrift: darunter mittig, darunter um höchstens 22 nach links oder rechts, dann mittig darüber; die Plätze neben dem Zeichen entfallen. Mindestens 16 Abstand zu jedem fremden Zeichen, nicht über die Grenze. Passt keiner, entfällt der Name (`keepsSeats: false`), das Zeichen bleibt antippbar.
   - Übrige Sitze Radius 17, gewählter 28 mit Ring 34. Kopf: Reviername 40 regular (`revierMenu`, heute wie der Sitz), Sitzname 56 semibold, „bis 16:59“ 53, Restzeit 33. Dafür die Grenze `.dynamicTypeSize(...accessibility2)` am Blatt aufheben; die Stundenanzeige ist 53.
   - Ebenen als grauer Kreis 56 rechts in der Zeile „bis 16:59“, Standort als weißer Kreis 56 unten rechts auf der Karte, 12 über der Quellenzeile frei von der Grenze. Passt die Zeile nicht (lange Sprache), Ebenen zurück zum Standort.
3. **Dunkle Karte** (08, 09), `MapKind.style`, `MapKind.imageType`: Die Farben kommen von Apple und lassen sich nicht einzeln setzen. Im Dunkeln `.standard(emphasis: .automatic)` und `.standard` statt `.muted`/`.mutedStandard` probieren; am Gerätefoto messen: Wald gegen Feld mindestens 1,4 : 1, Straßen heller als der Grund. Wird das nicht erreicht, die Kartenebene mit `.contrast(1.25).brightness(0.05)` anheben (nur die Karte, nicht Fahnen und Namen; bei `MapImage` direkt, bei der laufenden Karte nur, wenn die Zeichen als eigene Lage darüber liegen). Zielwerte im Bild: Wald #263E2E, Feld #15181B, Straße #3A3F48, Weg #6E777E, Wasser #3B6C8A.
4. **Sitz** (03, 09), `Views/SeatScreen.swift`
   - `legend` entfällt; `WindRing` bekommt `seat.goodWind`, gerade, zweizeilig mittig, 15 semibold, Grün mit hellem Rand, im Ring auf der Seite des längsten guten Bereichs, Mitte 73 vom Sitz (dort dx -61, dy +35), nie auf Fahne oder Zeiger. Bereich nur eine Richtung oder Text breiter als 62: heutige Zeile im Blatt behalten.
   - `advice`: Fall „Drehung passt auch“ neuer Text `seat.turn.also` statt `seat.turn.ok`, 17, direkt unter der Zeile „16:59, noch …“ (Abstand 2). Alle anderen Fälle wie heute.
   - `last` als Zeile 76 hoch unter einer feinen Linie: grauer Kreis 44 mit Trittsiegel 27 (`TrackIcon`), Name 17 semibold, darunter 15 grau `seat.last.here`, rechts Gewicht 17. Ohne Gewicht rechts leer. Bei Sichtung „3 × Rehwild“ als Name. Kein Pfeil, die Zeile öffnet nichts. Ohne Eintrag entfallen Linie und Zeile.
   - „Hier eintragen“ entfällt; beide Knöpfe mit Pluszeichen statt Fadenkreuz und Auge. `betterRow` bleibt an seinem Platz über den Knöpfen und ersetzt dann die Zeile `last`.
5. **Abschuss**, `Views/Forms.swift` `HarvestForm`, `PlaceCard`: Karte randlos von oben bis y 280, oben weicher Übergang 136 hoch, darüber Titel und Kreuz. Marke bei (130, 176), Radius 27, 0,26 pt je Meter, Fahne in echter Länge. Darüber Blatt (`jkSheet`) ab y 250, Radius 28, innen 20. „Kartenbild“ rechts, 10 über dem Blatt. `FormPage` braucht dafür eine randlose Kopffläche.
   - `SpeciesTiles`: vier Kreise 64, Siegel 40, Abstand gleichmäßig bis an beide Ränder; gewählt schwarz mit weißem Siegel, Wort 14 darunter. „Mehr“ genauso.
   - `chipRow`/`SelectChip`: je Reihe ein grauer Streifen 44 hoch, Radius 22, innen 3; gewählt weißes Feld mit leichtem Schatten. Zweiter Tipp nimmt die Wahl weiter zurück. Ohne Wahl kein weißes Feld. Bei Wildarten mit langen Namen und in anderen Sprachen darf der Text auf 0,8 schrumpfen, bei großer Schrift untereinander wie heute.
   - Abstände: Ort 22 Wildart 22 Alter 8 Geschlecht 32 Gewicht.
6. **Bezahlseite** (06), `Views/PremiumView.swift`
   - `smallPlan`: rechts unter dem Preis (22 regular) 13 grau `plan.perPeriod`. Links bleibt „1,92 € im Monat“ bzw. „jederzeit kündbar“.
   - `terms` als Strich 2 stark mit Punkten bei 0, Erinnerungstag/Testtage (5/7) und 1; erster und zweiter Radius 4 hohl, letzter 5 gefüllt. Darunter 15 semibold das Datum (`shortDay`), 13 grau der Text: links linksbündig, Mitte rechtsbündig bis 29 rechts vom Punkt, rechts rechtsbündig. Bei `Reminders.Promise.ifAllowed` „Erinnerung auf Wunsch“, bei `.sure` „Erinnerung“, bei `.none` entfällt der Punkt. Ohne Gratis-Test (Monat) entfällt der Strich, der Knopf nennt den Preis wie heute.
   - `paywall.sub` neu. Unter dem Knopf 13 mittig: `pay.renews.year` (vorhanden), darunter `pay.free.short`. Passt der Strich in einer langen Sprache nicht, heutige Tabelle. Größte Schrift unverändert.
7. **Lichtband**, `Views/WindArt.swift` `LightBand.band`: Stundenpunkte näher als 19 an der Mitte des Griffs nicht zeichnen (heute schneidet der Griff den ersten Punkt).
8. **Strecke**, `Views/LogView.swift`, `Views/WindArt.swift` `SpotLayout.spread`: heute Abstand 22 bei Radius 11, Marken berühren sich also, und die schwarze (15) überdeckt Nachbarn. Neu 4 Luft zwischen den Rändern; die schwarze bleibt stehen, die anderen weichen.
   - „Kartenbild: Apple Karten“ 21 unter dem Kartenrand, 35 über der ersten Linie.
9. **Einstieg** (01), `Views/PlanView.swift` `WelcomePicture`: `welcome.seat` 17 semibold, linksbündig 40 rechts und 24 unter der Sitzmitte (Grundlinie). Schwarzer Pfeil, Strich 3 mit weißem Rand, von 68 bis 38 vor der Sitzmitte, aus Südwest auf den Sitz zu. Darunter `welcome.wind` 17 semibold, links bei 22, Grundlinie 82 unter der Sitzmitte. Unterer Übergang erst danach, 60 statt 90 hoch.
## Neue und geänderte Texte (de / en, dazu die sechs übrigen Sprachen)
| Schlüssel | Deutsch | English |
|---|---|---|
| `fit.longest` | passt am längsten, bis %@ | good the longest, until %@ |
| `sit.fits.today` | Passt heute | Good today |
| `seat.goodWind` | guter Wind | good wind |
| `seat.turn.also` | Auch bei Wind aus %2$@ ab %1$@. | Also with wind from the %2$@ from %1$@. |
| `seat.last.here` | zuletzt hier, %@ | last here, %@ |
| `welcome.seat` | Dein Sitz | Your stand |
| `welcome.wind` | Wind aus Südwest | Wind from the southwest |
| `paywall.sub` | Beliebig viele Reviere und Einrichtungen, dazu die Strecke je Sitz und als Tabelle. | As many grounds and facilities as you like, plus harvest per stand and as a table. |
| `pay.line.today` | gratis starten | start free |
| `pay.line.remind` | Erinnerung | Reminder |
| `pay.line.remind.ask` | Erinnerung auf Wunsch | Reminder if you like |
| `pay.free.short` | Gratis bleiben ein Revier, acht Einrichtungen, alle Einträge. | One ground, eight facilities and all entries stay free. |

Entfallen, wenn sonst unbenutzt: `seat.turn.ok`, `seat.legend` (bleibt als Ausweichzeile), `pay.step.*` (bleibt als Ausweichtabelle).
Nicht gezeichnet, aus neun.md offen: Tagesverlauf auf 20 (Wind), Karte auf 22 (Sichtung), angeschnittene Zeile auf 28 (Bezahlseite, größte Schrift). 22 folgt beim Bau dem neuen Aufbau aus Nr. 5.

## Nachtrag (vor dem Bau, geht vor)
- Sitz: Hauptknopf `sitting.begin`/`sitting.finish`, darüber Abschuss und Sichtung 44 mit Plus.
- 04: `PlaceCard` mit Sitz und Stück getrennt und Knopf „Ort verschieben“. 06: `pay.free` 15 unter `paywall.sub` statt `pay.free.short`.
- 07: Name 40, „bis“ 34, Restzeit 20 vor der Vergrößerung; Ebenen und Standort bleiben zusammen auf der Karte.
