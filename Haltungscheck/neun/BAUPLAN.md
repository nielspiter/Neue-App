# Runde 5 (geht allem darunter vor; umgesetzt)
- 04/14: Scheibe mit ablaufendem Rand zurück (Stand 7cc7e75d), D 345, Zeit 128 statt 108.
- 02/08/09: „Je Seite …“ und die Sätze in den Zeilen entfallen, „Andere Routine“ und „Leeres Training“ sind helle Kapseln.
- 06: je Training nur die erste Übung mit Zahl (32) und Bild. 07/15: Preise als offene Zeilen, ein Satz statt zwei. 18: Titel, Preis, Knopf im ersten Bild.
- 11/12: eine Silhouette, Gelenke mittig unter den Punkten, Scheibe hinter dem Körper, Arm mit Spalt abgesetzt.
- 19/20 Fragen, 21/22 Ich: Zahl groß im Kreis, Geräte statt Haken, Bestwerte mit Weg zu allen Übungen, Wochenziel als Kreise.

# Runde 4, Ursachen (geht allem darunter vor; umgesetzt)
- 11/12: Rot #D92D20 / #FF6B5E nur für „daneben“: Glied 6 breit, fehlender Winkel 22 %, Punkt und Wert. Ziel gestrichelt in Tinte.
- 07: Hantel mit drei vollen und drei umrandeten Scheiben, darunter „3 Routinen gratis“ und „Mit Abo beliebig viele“, ein Satz statt Liste und Beispiel.
- 04/14: Zeit 168 optisch mittig, darunter füllt sich die Hantel des nächsten Satzes. Die Scheibe mit Ring entfällt.
- 13/16: Zahl = Summe des Zeitraums („bewegt in 4 Wochen“). Wochen als Scheibenstapel, „Eine Scheibe sind 1.000 kg“. Nicht-Gewicht und Jahr: Balken.
- Frage: Punktreihe entfällt. 17: oranger Ring an beiden Kurzhantelköpfen außen. „Noch nicht steigern“ steht jetzt hinter dem Grund.

# Runde 3, Ursachen (geht allem darunter vor; umgesetzt)
- Orange = genau der Zuwachs. Die Scheiben vom letzten Mal bleiben dunkel, dazu kommt je Seite eine orange, die so viel wiegt wie der Zuwachs (65 auf 70: 20 + 2,5 + **2,5**). Nie eine getauschte Scheibe. Technik-Check, Pause und Sperrbildschirm ohne Orange.
- 03: Übung, Hantel, Gewicht, Wiederholungen, Knopf. Neben der Hantel nur „Je Seite 20 + 2,5 + 2,5 kg“. Wiederholungen 64 mit − und +, Tippen öffnet die Tastatur; fünf Kapseln, „Andere Zahl“, „2,5 kg mehr“ und „Stange 20 kg“ entfallen.
- 11/12: Figur als eine Form in Stahlgrau, davor die Scheibe der App von vorn. Ziel gestrichelt in Tinte, daneben liegende Werte mit offenem Punkt.
- 07: keine Hantel. Eigene Routinen 1 bis 3 mit „gratis“, groß die 4 mit dem Beispiel. Zeilen 40 hoch, Nummern in 34 breiter Spalte.
- 02/08: „Andere Routine“ links, „Leeres Training“ rechts unter dem Knopf. 09: „Je Seite 2,5 kg mehr“ unter „Starten“.

# Nachtrag vor dem Bau (Urteile Runde 2, geht allem darunter vor)
- Satz überall „Je Seite 2,5 kg mehr“ (Unterschied je Seite, nicht die neue Scheibe); die Fassungen „%@ statt %@“ und „%@ dazu“ entfallen. 03: unter „20 + 5 kg“ steht „2,5 kg mehr“.
- 02, 03, 08, 09, 05: Scheiben liegen bündig aneinander (Lücke 3 mm). Zahl auf großen Scheiben nah am Rand, damit die kleinere sie nicht verdeckt.
- 05: Schaft 36 mm, rundes Ende mitten im Bund mit weichem Schatten, Bogenhöhe 10 bei 70 kg.
- 03: „Andere Zahl“ bleibt Kapsel. 04: Tasten 32 unter der Scheibe. 06: „Nachtragen“ bleibt beschriftet.
- 07: Hantel mit langem Griff, „im Jahr“ / „im Monat“ unter dem Betrag, Rand der zweiten Karte in Stahl. 09: „als letztes Mal“ bleibt.

# Bauplan gegenüber Stand 565ee007 (Apps/Haltungscheck/Sources), nach Wirkung
Maße in pt bei 393 × 852. Zeichnung zum Nachsehen: arbeit/hantel.js, arbeit/seiten.js.

1. **Orange eindeutig**, `Log/LoadMath.swift` `plates`: `fresh` ist 1 für jede Scheibe, die in der Beladung vom letzten Mal nicht vorkommt (Mehrfachmenge vergleichen), sonst 0; bei weniger oder gleich viel Gewicht immer 0. `LoadPainter.plate`: Zweig `isPart` entfällt für Langhantelscheiben; `LiftDrawing.end` `.disc`: `fresh` 1, sobald `share` über 0. Kurzhantel, Kettlebell und Block unverändert. `SideLoad.plus` als Differenz der beiden Seitengewichte, nicht aus `fresh`. Tests anpassen: `LoadBarTests` Zeilen 17, 18, 29.
2. **Der Satz zur Scheibe**, neu in `LoadViews.swift`: `SideLoad` bekommt `added` und `removed` (heute gegen letztes Mal, gleiche Scheiben gestrichen, schwerste zuerst).
   - Tausch: „Je Seite %@ statt %@“ → „Je Seite 5 statt 2,5 kg“
   - Nur dazu: „Je Seite %@ dazu“ → „Je Seite 2,5 kg dazu“
   - Mehrere mit „ + “ („15 statt 10 + 2,5 kg“); zusammen mehr als drei Scheiben: „Je Seite 42,5 kg“
   - Nichts neu, keine Langhantel oder nicht ladbar: keine Zeile.
   Schrift 17 muted, `added` in Orange Medium (AttributedString), Einheit nur am Ende, geschütztes Leerzeichen davor. VoiceOver liest den Satz ganz.
3. **Training**, `Log/Views/TrainingScreen.swift`: Satz aus 2 unter „als letztes Mal“, Abstand 10. Textblock beginnt 30 unter der Bildoberkante. Bild 300 hoch, `LoadPlace.today`: 250 × 300, D 262, Bund 184, Lücke 34, Hülse 58. Zahl 96. „Leeres Training“ aus dem Fuß in `RoutinesSheet`, erste Zeile. „Andere Routine“ als Textknopf, 48 hoch, mittig. `PlannedRow` einzeilig, 54 hoch: Name 17 Medium, Sätze 15 muted daneben (Abstand 10); passt es nicht, zweizeilig wie heute.
4. **Pause**, `Log/MotionArc.swift` `RestPage`: statt der sich füllenden Hantel eine Scheibe von vorn, D 313, mittig, neu `RestPlate` (Canvas).
   - Kreis r 155,5: `plate.faces` senkrecht, Rand 1,6 in `plate.edges`. Darin Kreis r 126,5: `plate.wells`, Linie 1,2 in `plate.bottom` 55 %.
   - Spur r 141,5, 8 breit, Weiß 12 % (dunkel: Schwarz 12 %). Rest darauf in Weiß (dunkel #1B222C), runde Enden, ab 12 Uhr im Uhrzeigersinn, Länge = Rest / Gesamt, also 1 − `MotionArc.progress`.
   - Zeit 108 leicht in der Mitte, gleiche Farbe wie der Rest. Fünfstellig („10:00“) auf 80.
   - −15 s / +15 s: 104 × 44, `surface2`, 24 darunter, bündig mit den Scheibenkanten; nicht mehr im Fuß.
   - „Danach Satz 2 von 3“ 26 semibold, darunter „Kniebeuge, 8 × 70 kg“ 19 muted, Abstand 4; Tippen zeigt wie heute den Satz. Bei der nächsten Übung „Danach %@“ mit Name. Ohne nächsten Satz entfällt der Block.
   - Oben „Satz 1 ist eingetragen, 8 × 70 kg“ 17 muted. Seitengrund `Brand.page` statt `calm`, Kopfleiste ebenso; Menü rechts bleibt auch in der Pause.
   - Kleine iPhones: D 260, dann 220. Größte Schrift: keine Scheibe, nur die Zeit in Tinte.
5. **Satz**, `Log/Views/SetControls.swift`:
   - `SetLoad.numbers`: „Je Seite“ 15, „20 + 5 kg“ 26 (neue Scheibe orange), „5 statt 2,5 kg“ 15 (5 orange; bei reinem Zuwachs entfällt die Zeile), „Stange 20 kg“ 15 muted, Abstand 14. Ab vier Scheiben je Seite die Summe statt der Kette.
   - `LoadPlace.set`: 393 × 236, D 220, Bund 326, Lücke 29, Hülse 52 (Lücke im selben Verhältnis wie in 02). Zahl 108.
   - `RepsPicker.capsule`: gewählt `Brand.ink` gefüllt, Zahl `Brand.onInk` Medium, kein Rand. `choiceSurface` an anderen Stellen bleibt.
   - „Andere Zahl“ / „Fertig“: Text 17 Medium ohne Fläche, Tippfläche 44 hoch, rechtsbündig, Reihe 6 darunter.
6. **Bezahlseite**, `Views/SetPaywall.swift`: `RoutineBar` entfällt. Unter dem Titel (Abstand 32), linksbündig:
   - „Als vierte zum Beispiel“ 17 muted; ab vier vorhandenen Routinen „Als nächste zum Beispiel“ (`Shelf.isFourth`)
   - `Shelf.next.title` 26 semibold, Abstand 2
   - die ersten vier Übungen, je 30 hoch, 17, erste Medium, Abstand 10; bei mehr als vier die ersten drei und „und %d weitere“
   - rechts das Gerät der ersten Übung ohne Zahl und ohne Orange, Rahmen 157 × 163, rechts 15, 32 unter der Blockoberkante. Langhantel: `onePlate()`, `LoadPlace.offer`. Lange Namen brechen vor dem Bild um (Textbreite höchstens 200). Keine Vorlage mehr übrig: Block entfällt.
   - Abstand 28, dann 17 muted „Dazu beliebig viele eigene Übungen.“, Abstand 8, „Drei Routinen, Verlauf und Gewichtsvorschläge bleiben gratis.“ (Zahl aus `FreeLimits.routines`)
   - `planRow`: beide 62 hoch, Abstand 8, nicht gewählt mit 1 pt Rand in `Brand.line`. Preise, Pflichttext und Verweise unverändert.
   - Kleinere iPhones: Bild 130, dann ohne Bild. Größte Schrift: Titel, Preise, Knopf, Pflichttext, dann Beispiel und Gratis-Satz, ohne Bild.
7. **Geschafft**, `FinishViews.swift`: Satz aus 2 unter der Überschrift, Abstand 8, mittig. `ClimbRow` ohne Bilder, drei Werte links, mittig, rechts bündig, frühere muted, heute Tinte. Hantel D 172, Bogenhöhe 22 (vorher 42), Bild 206 hoch, 24 vom Rand. `LoadArc`: Abstand zwischen den Scheiben 34 mm (vorher 3), Hülse 52 mm, Stange in der Lücke sichtbar; so steht rechts etwa 6 pt Orange hinter der großen Scheibe vor. „+5“ 128.
8. **Verlauf**, `HistoryScreen.swift`: `head` mit rundem `HeadIcon("plus")` statt Kapsel (VoiceOver „Training nachtragen“ bleibt). `TimelineRow`: Übungsnamen in Tinte, erste Zeile mit Gewicht Medium, zweite Regular. Letzte Zeile „dazu Rudern und Unterarmstütz“ 15 muted; ab drei weiteren „dazu Rudern und 2 weitere“. Bild 96 × 96, rechts bündig, D 88, Bund fest bei x 77, ohne Stange rechts davon (neues Feld in `LoadPlace`), Lücke 9, Hülse 46, ohne `previous`. Zeilenabstand oben 21, unten 20.
9. **Größte Schrift**
   - `TrainingScreen.dueLarge`: „als letztes Mal“ entfällt. Der Satz aus 2 steht direkt unter „Starten“ (Abstand 12), dann Linie, dann die nächste Übung. Bild D 160 ohne Aufdruck (`isMute`).
   - `ActiveWorkoutView.focusBlock`, `BigNumber`: Tasten 72, Zahl 96, „kg“ 44 daneben (nicht darunter); „62,5 kg“ wird bis auf 70 % kleiner. „Wiederholungen“ einzeilig, dafür bis 85 % kleiner. Reihenfolge: Titel, Gewicht, „Bei 65 kg bleiben“ (volle Breite, 74 hoch, Schrift 44), Wiederholungen, Linie, `step.caption` ganz, dann Bild. „Letztes Mal …“ steht hier also nicht mehr unter dem Titel. „Eintragen“ bleibt fest unten.
10. **Einstieg**, Text `welcome.today`: „Heute neu“ statt „Heute dazu“. Sonst unverändert.
11. **Leere Stange gerade**, `LoadViews.swift` `EmptyBar`: `bend: 0.16` auf 0. `LoadBarMath.bend`: 0 bis 20 kg, dann gleichmäßig bis 1 bei 120. Test ergänzen.
12. **Scheiben**, `LoadDrawing.swift` `plate`: auf der Vertiefung ein Radialverlauf Weiß 20 % (dunkel 34 %) auf 0, Mitte 30 % / 16 %, Radius 62 %; dazu feine Linie bei 93 %, Weiß 7 %.
13. **Beispieldaten**, `DemoLog.swift`: Unterarmstütz (3 × 30 s) in jedes A, Ausfallschritt in jedes B. Tests, die Übungen oder Sätze zählen, prüfen.

**Texte** (de / en; die übrigen Sprachen ebenso, danach `scripts/check_strings.py`)
| de | en |
|---|---|
| Heute neu | New today |
| Je Seite %@ statt %@ | %@ instead of %@ per side |
| Je Seite %@ dazu | %@ added per side |
| Je Seite %@ | %@ per side |
| %@ statt %@ | %@ instead of %@ |
| Danach Satz %d von %d | Next: set %d of %d |
| Danach %@ | Next: %@ |
| Satz %d ist eingetragen, %@ | Set %d is logged, %@ |
| Als vierte zum Beispiel | Your fourth, for example |
| Als nächste zum Beispiel | Your next one, for example |
| und %d weitere | and %d more |
| Dazu beliebig viele eigene Übungen. | Plus as many custom exercises as you want. |
| %@ Routinen, Verlauf und Gewichtsvorschläge bleiben gratis. | %@ routines, your history and weight suggestions stay free. |
| dazu %@ und %@ | plus %@ and %@ |
| dazu %@ und %d weitere | plus %@ and %d more |
