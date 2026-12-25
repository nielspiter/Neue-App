# Etavo (Vorfahrt): Meisterentwurf

Quelle: `quelle/` (`daten.js` = einzige Datenquelle, `zeichnen.js`, `seiten.js`, `auto.py`, gebaut mit `bau.sh`), Ergebnis `entwurf.html`, `bilder/`, `tafel.png`. Dazu `zusatz/` (Auflösung und erster Plan), weil dort Befunde aus geraet3 liegen. Codestellen: `Apps/Vorfahrt/Sources`. Fragen und Prüfungsregeln bleiben unverändert.

## Letzter Stand nach den Prüfern 1 und 2 (gilt vor allem Weiteren)
- 05: Ziellinie statt Haltelinie, bestanden liegt dahinter (oben), 15 pt je Fehlerpunkt, Mindestabstand 22 nur bei Zahlen an der Grenze. Links „Bestanden bis 10“, unter jeder Zahl „Fehlerpunkte“. Urteil mit Grund: Bestehens-Chance (daraus ist es gerechnet) und unsicherstes Thema (= Knopf).
- 04: Zielgerade, waagerecht und nah, „13 von 15 richtig“ groß. 02: „7 von 15 Fragen geschafft“, Straße 78, Auto 48. 01: Name „Etavo“.
- 03: gelber Pfeil endet mitten in der Spur, blauer endet vorher. Linke Kante überall 24.
- 06: „Bleibt dauerhaft freigeschaltet, auch nach Ihrer Prüfung.“ (im Code läuft der Einmalkauf nie ab). 07: Tage bis zur Prüfung wieder da.

## Ein Satz je Seite
| Bild | Satz | groß | gestrichen |
|---|---|---|---|
| 01 Einstieg | Jeden Tag ein Stück bis zur Prüfung. | Straße mit Auto | nichts Neues, Kleintext auf zwei Zeilen |
| 02 Heute | Etappe 12, sieben Fragen sind geschafft, weiterfahren. | die Etappe als Straße | Reiterwort „Heute“ als Titel (steht in der Leiste) |
| 03 Frage | Gelb will links abbiegen: Wer darf zuerst? | die Kreuzung | „8 von 15“ und Thema (Balken zeigt den Stand; für VoiceOver bleibt beides) |
| 04 Geschafft | Etappe 12 ist geschafft. | Auto hinter der Ziellinie | dritte „12“, die 80-pt-Zahl |
| 05 Prüfung | Zuletzt knapp vor der Linie, erst Vorfahrt üben. | drei Spuren vor der Haltelinie | Satz „Üben Sie zuerst Vorfahrt“ (stand doppelt zum Knopf) |
| 06 Bezahlseite | Gratis hält man nach 15 Fragen an, mit der Vollversion fährt man weiter. | eine durchgehende Straße | zweite Straße, Spalte „gratis nur“ |
| 07 Größte Schrift | wie 02 | Zähler | Pfeil im Knopf, Resttage |

## Eine Bedeutung je Zeichen
Gelb: eigenes Auto, beantwortete Frage, oder „hier fehlt noch etwas“ (gelber Rand). Auch nicht bestandene Prüfungen haben jetzt das gelbe Auto; Grau und Blau sind nur noch fremde Autos in Kreuzungen. Weißer Strich quer: hier ist Schluss (Grenze 10, Gratis-Grenze). Schachbrett: Ziel. Eine Markierung = eine Frage, auch auf der Bezahlseite (15 gelbe bis zur Haltelinie).

## Maße (393 × 852)
Rand 24. Titel 36/42 SemiBold bei y 62, Unterzeile 17/23 bei y 106, auf allen Reitern gleich. Aussage 50/52 Light (01, 04), 38/44 (Auflösung, Plan). Knopf 56, Fuß 42 über dem Bildrand. Kopfknöpfe immer Kreis 44 in `card`. Farben wie `Palette`, neu nur Randstreifen #ECEEF1 (dunkel #1C1E24).
- Straße: Asphalt als Kacheltextur (`asphalt.png`, 256 pt), Randstreifen 6 je Seite, Randlinie innen bei 7,5 % der Breite, Mittelstrich 6 % (gelb 8,2 %).
- Heute: Breite 68 (vorher 88), Weg `M-60 536H172A160 160 0 0 0 172 216H-60`, s0 0,087, s1 0,841, Ziel 0,95 Teilungen danach. Zahl 76 Light bei y 318.
- Ziel: 8 × 3 Felder, **nur zwischen den Randlinien**.
- Kreuzung: 264 hoch, halbe Fahrbahn 49, Auto 1,12; Auflösung 220 hoch, 44, 0,98. Eckradius 20, weißer Bordstein 6.
- Prüfung: Fläche 300 hoch, drei Spuren zu 131, Linie bei y 182, 10 dick, 15 pt je Fehlerpunkt; Autospitze = Linie − (Punkte − Grenze) × 15. Über der Grenze steht das Auto mindestens 9 pt ganz hinter der Linie, darunter mindestens 5 pt ganz davor. Bei der Erweiterung gilt dieselbe Rechnung mit Grenze 6.
- Bezahlseite: Weg `M-60 200H8A62 62 0 0 1 70 262V528A62 62 0 0 1 8 590H-60`, Breite 72, Haltelinie y 338, Ziel y 516, Text ab x 132.

## Auto
Neues Bild statt der flachen Zeichnung: aus einem eigenen Höhenmodell gerechnet (`auto.py`, keine fremden Bilder), drei Farben, 1560 × 760 Pixel mit Durchsichtigkeit, Bildbreite = 59,5 Einheiten bei 54 langem Auto. Als Bild in `Assets.xcassets`; `CarArt.draw` zeichnet es per `ctx.draw(Image)`. Schatten getrennt und vor dem Drehen versetzt, damit er immer nach rechts unten fällt.

## Bewegung
01 Auto rollt 0,8 s ein. 02 nach einer Runde fährt es um die neuen Markierungen weiter, sie färben sich dabei. 03 nach „Prüfen“ fahren die Autos in der Reihenfolge 1, 2, 3 an (je 0,5 s), dann erscheinen die Zahlen. 04 Fahrt über die Ziellinie 1,6 s (gibt es schon). 05 Autos rollen von unten an ihre Stelle. 06 Auto hält an der Linie. „Bewegung reduzieren“: sofort der Endstand.

## Änderungen im Code
| Seite | Ansicht |
|---|---|
| 01 | `RoadView.swift` `WelcomeView`, `RoadForm.welcome` |
| 02, 07 | `TodayView.swift` `header`: „Etappe 12“ wird `ScreenTitle`; `RoadForm.all` alle fünf Formen auf Breite 68; `large` neu |
| 03 | `QuizView.swift` `QuestionBody.ask`: Lage klein, letzter Satz groß (`lastSentence` gibt es schon, bei „Was gilt?“ bleibt der ganze Text groß); `QuestionHeader` ohne zweite Zeile, Punkte in die Hinweiszeile; `IconButton` mit Kreis |
| 04 | `RootView.swift` `LegDoneView`, `RoadForm.goal`: Serie in den Satz statt 80-pt-Zahl |
| 05 | `ExamLanes.swift` senkrecht statt waagerecht, Zahl, Tag und Ergebnis unter der Spur; `ExamViews.swift` `readiness` zeigt immer `exam.level.*`, „So rechnen wir“ als Kapsel. Der Hinweis zu zwei Fragen mit 5 Punkten (`exam.fiveRule`) steht dort schon und muss dort bleiben |
| 06 | `PaywallPage.swift` `content`, `FreeLane` entfällt |
| Auflösung | `QuizView.swift` `verdict`, `AnswerRow`: „Gehört auch dazu.“ statt „Verpasst: gehört dazu“ |
| Plan | `VorfahrtApp.swift` `FirstPlanView` |

Neue Texte in 8 Sprachen: „Etappe %ld geschafft“ zweizeilig, „%ld von %ld richtig, %ld Tage in Folge.“, „Grenze“/„%ld Fehlerpunkte“, „Gratis“, „Vollversion“, „Üben ohne Tagesgrenze, auch Ihre %ld unsicheren Fragen“ (bei 0 unsicheren nur „Üben ohne Tagesgrenze“, Einzahl bei 1), „Mehrere Antworten möglich, %ld Punkte“, „Gehört auch dazu.“, „%ld Fragen lernen Sie bis dahin kennen“.

## Behauptungen und Fundstellen
- 15 Fragen, 1 Übungsprüfung am Tag, 3 Fotos insgesamt: `Recipe.swift` `FreeLimits`. Ohne Grenze nach dem Kauf: `Store.setAccess`, `ExamHomeView.freeUsedUp`.
- Unsichere Fragen gezielt üben: `TopicsView.practice(.shaky)`. „Vorfahrt üben“: `ExamHomeView.focus`, `Store.mostShaky`.
- „Noch nicht sicher genug“: `Readiness.Level.unsure`. Grenze 10, 30 Fragen: `ExamRules`.
- „Gilt, bis Sie bestanden haben …“: vorhandener Text `paywall.sub`. Einmalkauf: `Recipe.swift` `oneTime`. Der Preis kommt am Gerät von Apple; 19,99 € ist der Beispielpreis aus `FullVersion.samplePrice`.
- Plan: 14 Tage, 253 neue Fragen; `DailyPlan` nachgerechnet: 15 → 75, 25 → 125, 40 → 200.

## Beispieldaten (für `seedDemo`)
Heute Di., 19.01.2027, Prüfung Fr., 26.02.2027, also 38 Tage. Geschafft 07. bis 09. und 11. bis 18.01. (elf Tage, 10.01. ausgelassen): heute Etappe 12, nach dem Abschluss **9** Tage in Folge. 15 beantwortet, 13 richtig, 2 falsch (p35, t03). Übungsprüfungen 12.01. 19, 15.01. 14, 18.01. 9 Punkte. 253 = 9 unsicher + 118 neu + 84 fast sicher + 42 sicher.

## Befunde aus geraet3.md
| Befund | Behebung |
|---|---|
| 02 „Etappe 12“ war Titel, jetzt „Heute“ | Etappe wieder Seitentitel an derselben Stelle wie auf allen Reitern |
| Plan beginnt mit dem Scheitern | erst das Erreichbare („75 Fragen …“), Vergleich darunter, Rechnung in einer Zeile |
| Plan: 14 × 15 = 210 unklar | „Jede kommt mehrmals dran, bis sie sitzt.“ |
| 04, 22: verpasste Antwort wirkt angekreuzt | leeres Kästchen, gelber Rand 3, „Gehört auch dazu.“ (Code hat das Kästchen schon so) |
| 04, 22: Frage nach dem Prüfen eine Zeile | Kreuzung bleibt stehen, die Frage entfällt im Bild. In Fragen **ohne** Bild (22) den Fragesatz ganz über dem Urteil zeigen, nie abschneiden |
| 01, 02, 12 Straße schmaler | Heute 88 → 68; Einstieg behält 222, dort ist sie das Bild |
| 02, 06 Ziellinie verschwindet im Weiß | Schachbrett nur zwischen den Randlinien |
| 08 Auto mit 14 Punkten auf der Haltelinie | senkrechte Spuren, Mindestabstand 9 pt |
| 23 Auto vor der Linie, trotzdem nicht bestanden | „nicht bestanden“ steht unter der Spur, darunter `exam.laneNote` nur in diesem Fall; Ergebnis-Seite behält `result.twoFives` |
| 09 Hinweistext am Fuß angeschnitten | `ExamResultView`: Abstand unter dem Inhalt 24, letzter Absatz als eigener Block, der erst nach dem Rollen beginnt |
| 06 dreimal die 12 | Beispieldaten: 13 richtig, 9 Tage |

Gemessen am Entwurf: Kontrast der Texte auf Flächen ab 4,5:1, Tippflächen ab 44, kein Anschnitt außer dem gewollten in 07. Zwei gemeldete „Überlappungen“ (01, 02) sind nur Zeilenkästen, die Buchstaben berühren sich nicht.
