# MEISTER Setfolio (Ordner Haltungscheck)

Leitidee bleibt: die Stange ist die Anzeige. Dunkel lag letztes Mal, Orange kommt heute dazu. Neu ist, wie man sie sieht: **schräg auf das Hantelende, wie beim Aufstecken**. Die kleine orange Scheibe sitzt vorn auf der großen dunklen. Dazu gibt es genau ein zweites Bild, die gebogene Stange von vorn, nur im Erfolg: gehoben.
Zeichenregeln ausführbar in `arbeit/hantel.js` (`ende`, `gehoben`), Seiten in `arbeit/seiten.js`, dunkel in `arbeit/dunkel.png`.

## Ein Satz je Seite
| Bild | Satz | groß und eigen |
|---|---|---|
| 01 Einstieg | Setfolio zeigt, was heute auf die Stange kommt. | Hantelende, beschriftet „Letztes Mal“ / „Heute dazu“ (60 auf 65 kg: je Beschriftung genau eine Scheibe) |
| 02 Training | Heute 70 kg, 5 mehr als letztes Mal, 2,5 je Seite. | Hantelende neben der 70 |
| 03 Satz | Je Seite 25 kg, die Stange wiegt 20: zusammen 70. | auseinandergezogene Scheiben |
| 04 Geschafft | So schwer war deine Kniebeuge noch nie. | gebogene Stange über „+5 kg“ |
| 05 Verlauf | Noch ein Training diese Woche. | Wochentage, darunter eine Zeile je Training |
| 06 Bezahlseite | Auch deine vierte Routine wird jedes Mal ein bisschen schwerer. | größtes Hantelende der App nach 01, rechts angeschnitten |
| 07 größte Schrift | wie 02 | wie 02 |

## Zeichen und Farben
- Hantel = echtes Gewicht einer Übung, nie mehr Woche, Anstrengung, Routine oder Antwort. Haken im Kreis = trainierter Tag oder gewählt.
- Orange = mehr als letztes Mal, sonst nichts. Die Zeichen der Reiter sind deshalb ganz in Tinte. Auf der Bezahlseite steht Orange nur am Zuwachs. Das Wort „Premium“ kommt nicht mehr vor.
- Farben wie BAU.md: Tinte #19212D, Nebentext #5A6472, Linie #E3E8EF, Fläche #EBEFF5, Akzent #BE450F (dunkel #FF9562). Bezahlseite auf Weiß, ohne Karten.
- Scheibe dunkel: Rand oben #66738A, Mantel #29333F bis #0C1118, Fläche #333E4D bis #161D27, Zahl #AEB9C9. Orange: oben #F58A52, Mantel #BE450F bis #7C2806, Fläche #D45A20 bis #B03D0B, Zahl #FFE3D3. Stahl: #8E98A6, #F7F9FB, #C9D0D9, #7B8593, #525C6A.
- Dunkelmodus: Scheiben hell (#EEF2F7, #AEB8C6, #747F8E; Zahl #1B222C), Orange #FFC29E, #FF9562, #C95A26 (Zahl #5A2006).

## Hantelende zeichnen
Alles in Millimetern der echten Scheibe, u = Bildhöhe / 450. Durchmesser/Breite: 25: 450/62, 20: 450/52, 15: 400/46, 10: 325/38, 5: 230/32, 2,5: 190/26, 1,25: 160/20. Hülse 50, Griff 28, Bund 84.
Blick 30° zur Scheibenfläche: Ellipse halb so breit wie hoch, Längen × 0,87. Reihenfolge rechts nach links: Griff (läuft bis zum Bildrand), Bund, Scheiben von innen nach außen, Hülse. Je Scheibe: Mantel mit Verlauf von oben, Fläche, Kante 1,6, Vertiefung 86 %, Nabe, Zahl (auf 50 % gestaucht), weicher Schlagschatten der nächsten Scheibe, auf die Fläche beschnitten.
Scheibenhöhe D: 330 (01), 248 (02), 240 (03), 322 (06), 186 (07), 84 (05), 70 (04); in 04/05 ohne Zahl. Lücke zwischen Scheiben: 16 (01), 19 (02), 46 (03), 9 (05), 5 (04), 18 (06), 12 (07); in 03 bei mehr als drei Scheiben 138 / (Anzahl − 1), mindestens 8. Eine Zahl, die die nächste Scheibe anschneiden würde, entfällt ganz (Regel `zu` in `hantel.js`), sonst liest man „5“ statt „2,5“. Reicht die Breite nicht, wird das Bild kleiner.
Zoll-Gewichte: Zahl und Einheit der echten Scheibe („45“, „LB“). Kurzhantel, Maschine, Körpergewicht: kein Hantelende, denn es wäre falsch beladen. Dort steht nur die Zahl, links, gleiche Größe; im Verlauf bleibt der Bildplatz mit dem Zeichen der Geräteart gefüllt.

## Maße
Rand 20. Kopfknöpfe 44 rund, #EBEFF5; „Nachtragen“ 44 hoch mit Plus und Wort. Hauptknopf 58. Titel 34/40 (01: 40/44). Zahl 92 (02), 104 (03), 112 (04), 72 (06), 108 (07); kg = 36 % der Zahl. Zeile 60 (02), 118 (05: Name 136, Gewicht 64 rechtsbündig, Zuwachs; Hantel läuft rechts aus dem Bild, letzte Zeile rollt unter die Leiste). Wochentag 42 rund.
03: „Bei 65 kg bleiben“ 44 hoch direkt unter der 70, über 200 pt über dem Hauptknopf. Unten liegt nur „Satz geschafft“.
06: Preiszeilen 62 und 58, nur die gewählte mit Rahmen 2,5, Radius 22; Pflichttext und Verweise 15, Verweise 44 hoch.
07: Fließtext und Knopf 53/62, Titel 58 mit −2 Laufweite (iOS 60, sonst bricht „Ganzkörper A“ um), Knopf 92 hoch. Die Seite rollt; die nächste Übung ist unten angeschnitten.

## Bewegung
- 01/02: orange Scheibe gleitet von links auf die Hülse, rastet an der dunklen ein (0,5 s, Dämpfung 0,8, leichte Haptik).
- 02 zu 03: Scheiben ziehen sich auseinander. „Satz geschafft“ schiebt sie zusammen (0,25 s), dann Pause. +/− steckt eine Scheibe auf oder zieht sie ab.
- 04: Stange kommt von unten, biegt sich, federt einmal (0,7 s, Dämpfung 0,55), danach zählt „+5“ hoch; Erfolgs-Haptik. Die drei Stufen folgen im Abstand von 80 ms.
- „Bewegung reduzieren“: nur Überblendung.

## Änderungen im Code
- Neu `HantelEnde` (Canvas) neben `LoadBar`; Beladung weiter aus `LiftLoad.plates`, Stangengewicht aus `LiftLoad.bar` (20 kg Langhantel, 10 kg SZ; `LoadViews.swift`). `ArrivingBar` nutzt es.
- `SetfolioRoot.swift` `WelcomeView`: Zahl weg, zwei Beschriftungen am Bild. `TabGlyph`: kein Orange, „Training“ mit zwei statt vier Scheiben.
- `TrainingScreen.swift` `hero`: Übung und „3 × 8“ über der 70, darunter „5 kg mehr“ und „2,5 kg je Seite“ (nur bei Langhantel und SZ). `textButton` in Tinte statt Grau. `dueLarge`: Bild neben der Zahl; die Dauer entfällt dort.
- `ActiveWorkoutView.swift` `actions`: Knopf `offer.stayTitle` / `offer.title` wandert aus dem Fuß unter `SetHero` (Textknopf; ändert nur das Gewicht über `applyAdvice`, speichert nichts). `caption` („Letztes Mal 3 × 8 mit 65 kg geschafft“) unter den Titel. „Satz 1 von 3“ in die Leiste, „Beenden“ und Umbenennen ins Drei-Punkte-Menü.
- `SetControls.swift` `SetLoad`: links im Bild „Je Seite“ und „Stange“ als zwei Werte, rechts die auseinandergezogenen Scheiben; Tipp öffnet weiter den Scheibenrechner. Kurzhantel, Maschine: beide Werte entfallen.
- `FinishViews.swift` `gain`: „+5 kg“ unter dem Bogen mit Luft; `climbLine` wird zu Stufen mit Hantelende und Datum (Datum aus `LogMath.bestPerWorkout`, `climb` gibt heute nur kg zurück; gezeigt wird der Tag, an dem der Bestwert zuerst fiel). Ohne Steigerung: bewegte kg, kein Orange, keine Stufen.
- `HistoryScreen.swift` `StreakBand`: Wochentage (`LogMath.weekDays`) statt `BarbellGoal`. `TimelineRow` = ein Training: Name und Tag, zwei Übungen, Hantelende der Hauptübung. Auswahl: `LiftLoad.main`, dann die nächste mit `isMore`, sonst die zweite. Alle Sätze stehen in der Einzelansicht. `HistoryMonth`-Überschrift erst ab dem Monatswechsel. Langer Übungsname einzeilig mit Auslassung („Schulterdrücken stehend“ steht als „Schulterdrücken“).
- `SetPaywall.swift`: `RoutineShelf` entfällt, auch kein Kartenstapel. Neu: Hantelende mit der ersten Langhantel-Übung des ersten Einsteiger-Plans, den es noch nicht als Routine gibt und der eine hat. Beschriftung „Deine vierte, zum Beispiel“ (bei mehr als drei Routinen „Deine nächste, zum Beispiel“). Gewicht: der eigene Bestwert plus Steigerung, sonst Beispiel 50 auf 55 kg. `planRow` bleibt, Rahmen nur noch bei der gewählten. „ohne Probezeit“ und „7 Tage“ nur aus den Daten von Apple; bei Monatlich „Jetzt starten“.
- Größte Schrift der Bezahlseite: Titel, Satz „Drei Routinen …“, Preise, Knopf, danach das Bild.
- Neue Texte in acht Sprachen: „Letztes Mal“, „Heute dazu“, „%@ je Seite“, „Stange“, „Letztes Mal %@ mit %@ geschafft“, „Nachtragen“, „ohne Probezeit“, „Deine vierte, zum Beispiel“, der Satz der Bezahlseite, „So schwer war deine Kniebeuge noch nie“ (nur mit hinterlegtem Geschlecht der Übung, sonst `summary.never`).

## Behauptungen am Code geprüft
- Drei Routinen gratis, weitere im Abo: `TrainingScreen.swift` `FreeLimits.routines = 3`, `canAddRoutine`. Eigene Übungen: 7 gratis (`FreeLimits.customLifts`), im Abo ohne Grenze (`LiftsScreen.swift` 42). Deshalb „beliebig viele“, nicht „eigene Übungen nur im Abo“.
- Eintragen und Verlauf gratis: Kommentar und Aufbau `FreeLimits`, Text `paywall.free.diary`. Die Video-Prüfung ist ebenfalls gratis, wird hier aber nicht mehr genannt, weil sie niemand erklärt.
- Beine und Gesäß, Rumänisches Kreuzheben 3 × 10: `LogModels.swift` `StarterPlan` „lower“; Langhantel, Schritt 5 kg: `ExerciseLibrary.swift` 180, `Lifts.swift` `increment`.
- 21,99 / 2,99 €, 7 Tage nur jährlich: `Recipe.swift` `SubscriptionConfig`, `SetPaywall.offers`.
- Vorschlag 70 und 55, Rudern bleibt 47,5: `LogMath.advice` (letztes Mal 8/8/8, 8/8/8, 8/8/7). Zuwachs gegen den Bestwert davor: `LiftLoad.byWorkout`.
- Nachtragen: `HistoryScreen.swift`, Plus öffnet `WorkoutEditor`.

## Fehler aus geraet4.md
- Bedeutung der Hantel: oben geregelt. Anstrengung (Seite „Wie schwer war es?“) wird fünf gleich breite Felder von „Sehr leicht“ bis „Sehr schwer“, Statistik schlichte Wochenbalken ohne Stange, Fragebogen ohne Scheiben mit „Frage 5 von 6“. Übungsseite: Verlaufslinie der Gewichte statt grauer Hanteln, heutiger Punkt orange, wenn mehr.
- 02: Übung und Sätze links über der Zahl: gezeichnet. Verlauf gleich gebaut: gezeichnet.
- 20 Bezahlseite größte Schrift: „Drei Routinen, Eintragen und Verlauf sind gratis …“ direkt unter den Titel, vor die Preise; das Hantelende folgt nach dem Knopf.
- 10 leerer Verlauf: leere Woche mit Wochentagen statt hohler Scheiben, der Fehler entfällt samt Bild. Eine leere Stange bleibt nur im leeren Training.
- 04 „Schwer“ versetzt: das gewählte Wort steht im selben Textfeld wie die Endpunkte, eine Grundlinie.
- 18 „Schulterdrü-cken“, 08 „Rudern vorge-beugt“: automatische Trennung aus (`hyphenationFactor` 0), nur die eigenen weichen Trennstellen („Schulter|drücken“); passt es nicht, wird das Wort bis 85 % kleiner. „vorgebeugt“ hat keine Trennstelle und rückt in die nächste Zeile.
- 07 Technik: Figur 8 % kleiner, mindestens 16 über dem Kopf.
- 05 „Als Routine speichern“: nur zeigen, wenn weder `routineID` gesetzt noch eine Routine mit denselben Übungen vorhanden ist (Einsteiger-Pläne starten ohne `routineID`; auch `DemoLog` setzt keine, dort ergänzen).

## Beispieldaten
Alles aus `arbeit/daten.js` (Objekt `D0`, Werte wie `DemoLog.swift`), Heute = Fr 18.12.2026. Gerechnet werden Daten, Zuwächse, Wochentage, offene Trainings, „7. Training“, Stufen, je Seite, Preis je Monat und Abbuchungstag 25.12. Nur 01 (60 auf 65) und 06 (50 auf 55) sind freie Beispiele.

## Geprüft
`arbeit/mess.js`: 200 Textstellen auf Rand, Überlappung und Text gegen Scheiben, 184 auf Kontrast 4,5:1 (hell), dazu alle Tippflächen auf 44 pt. Einzige Treffer: der gewollte Anschnitt der rollenden Inhalte an der Leiste in 05 und 07. Zahlen auf den Scheiben sind Zeichnung und nicht mitgemessen; dunkel nur angesehen (`arbeit/dunkel.png`).
