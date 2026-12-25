# Margino (Rotstift): Meisterentwurf, 25.12.2026
Leitidee, jetzt auf jeder Seite gleich: **Gelbe Fläche = hier wartet eine Frage. Gelber Strich = war gelb, ist geklärt. Haken = stimmt.** Die Heftzeile des Kindes ist immer das Große.
Bauen `bau.sh` (Daten `daten.js`, Seiten `seiten.js`, Stil `stil.css`), messen `node pruef.js`, Einstiegsbild `szenen/` (`textur.py`, `szene.js`, braucht three.js 0.170 unter `/tmp/m3/package`). Maße in pt, 393 × 852. Schrift im Bild Inter, in der App SF Pro. Code nur gelesen, Stand 0ee4010b.

## Ein Satz je Seite
| Bild | Satz | Groß |
|---|---|---|
| 01 Einstieg | Margino markiert, wo es hakt, und fragt nach. | Heftseite mit Textmarker |
| 02 Heute | Vier stimmen, zwei klärt ihr noch, los mit a. | das Blatt |
| 03 Frage | Wie viel ist 8 · 8, und was heißt das für 7 · 8? | die Frage |
| 04 Gefunden | Aus 54 wurde 56, selbst herausgefunden. | 7 · 8 = 56 |
| 05 Mappe | Ein Blatt hat noch zwei Fragen, zwei sind geklärt. | das offene Blatt |
| 06 Bezahlseite | So hilft Margino bei eurem Fehler, unbegrenzt mit Premium. | die eigene Fehlerzeile |
| 07 Heute, größte Schrift | wie 02, Knopf ohne Rollen sichtbar | |

## Daten (eine Quelle, Heute = 12. November 2026)
Drei Arbeiten = genau die drei Gratis-Korrekturen: My weekend (26. Oktober), Schriftliche Addition (30. Oktober), Einmaleins und Plus/Minus (heute; a und e falsch, 4 von 6). Kauf heute, 7 Tage, erste Abbuchung 19. November. Rechenaufgaben, Summe, Tage und Monatspreis werden gerechnet; Abweichungen meldet `daten.js`.
Für gleiche Gerätefotos `ScreenshotSupport.samples` auf diese drei kürzen (Abstand 0, 13, 17 Tage) und `-shotDecided YES` setzen. In `DemoRechnen.json` die Erklärung zu a auf „8 · 8 ist 64. Einmal 8 weniger ist 56.“ kürzen und zu e Frage und Tipp ergänzen (dort fehlt `think_question_child`, es käme der Ersatzsatz). `demo-englisch.jpg` durch `szenen/englisch.jpg` ersetzen („walked home“ klebte zusammen, Lage der Stellen unverändert).

## Farben, Zeichen, Schrift
- Tinte #111317, Nebentext #5F6672, Marker #FFE45C, graue Fläche #F2F3F6. **Neu:** Randlinie #EFB9BD statt Grau, gleiche Farbe wie die Randlinie im Heft; dunkel #5A3A3E. Sie ist nur Rand, nie Fehler.
- `MarginSign.again`: gelbe Scheibe mit `questionmark` statt Auge. Das Auge musste erklärt werden, das Fragezeichen stimmt wörtlich: Zu jeder Stelle gibt es eine Denkfrage (`thinkText`, notfalls `child.think.default`). Offene Lesung bleibt der gestrichelte Ring, darin `pencil.line` statt Fragezeichen; „üben“ behält `pencil` ohne Ring. VoiceOver: „Hier wartet eine Frage“.
- Haken 20 ohne Fläche. Gelber Strich: Höhe 15 % des Markers, unten an der Stelle. Er ersetzt `MarginSign.improved`.
- Titel 32 bold, Frage 29 semibold (Zeile 37), Rechnung in 03 46 light, in 04 77 light, Text 17, Nebentext 15, klein 13. Hauptknopf 56 hoch. Runde Kopfknöpfe 44, #F2F3F6, x 16, y 62, überall gleich, auch in der Zustimmung.

## Seite für Seite
- **01** (`WelcomeHero`, `Recipe.questions`): Bild 393 × 540 (`szenen/einstieg.jpg`, 3-fach) randlos bis unter die Uhr, Titel y 572. Text neu: „Margino markiert, wo es hakt. Dann hilft erst eine Frage, danach ein Tipp.“ Entspricht `ThinkState` (check, hint, way). Der Knopf heißt wie im Kern „Weiter“ (`common.continue`). Der Kern legt 24 pt Rand um das Bild: wie heute mit negativem Rand aufheben. Lässt der Kern das Bild nicht bis unter die Uhr, beginnt es unter dem Fortschrittsbalken. Datenschutzsatz bleibt auf der Zustimmung und auf „Heute“ ohne Arbeit.
- **02** (`HomeView`): kein Seitentitel, oben Thema und „Mathe, heute“. Blatt x 52 bis Bildschirmrand, Zeilenabstand 47, Zeichen bei x 26. „4 von 6 stimmen“ 32 bold bei x 68. Unten Hauptknopf und daneben graue Kapsel „Foto“ (116 × 56, `ScanSideButton` mit Wort). „Noch n gratis“ rechts oben, solange n größer 0; bei 0 öffnet „Foto“ die Bezahlseite.
- **02, Reihenfolge:** immer genau ein nächster Schritt: zuerst die unsichere Lesung („Aufgabe e klären: 124 oder 144?“, führt zu `OpenCheckCard`), dann „Aufgabe a klären“, dann e. Dafür in `HomeView.job` `decide` vor `clarify` stellen und die Zeile `todo` streichen, solange `job` etwas liefert. Ist alles geklärt: „Neue Arbeit fotografieren“ über die ganze Breite.
- **03** (`ThinkPage`): „4 Aufgaben stimmen schon“ entfällt (steht auf Heute). Zeile groß (sechs Zehntel des Blatts), Frage, Feld 134 × 76, Radius 20, Rand 2. „Antwort prüfen“ und graue Kapsel „Tipp zeigen“, beide 56 hoch. Tastatur offen: Heftzeile rollt weg, Frage 22, beide Knöpfe nebeneinander über der Tastatur. Ohne `AnswerCheck.expected` kein Feld, dann ist „Tipp zeigen“ der schwarze Knopf. Tipp erscheint unter der Frage.
- **04** (`ThinkPage.solution`): Heftzeile an derselben Stelle, Gelb weg, Strich von Hand über die alte Antwort, darunter „7 · 8 = 56“ mit Haken am Rand und gelbem Strich. „Als Nächstes“ zeigt die nächste Fehlerzeile (`ThinkFlow.order`), Knopf „Weiter zu Aufgabe e“, bei der letzten „Fertig“ ohne diese Zeile. Wurde der Lösungsweg geöffnet, heißt es „So geht der Weg“ statt „Das hast du herausgefunden.“ Lange Antworten: Rechnung bis 40 verkleinern, dann umbrechen.
- Einzelne Heftzeile (03, 04, 06): Tintenreste der Nachbarzeile oben und unten mit 4 pt Weiß abdecken, nie über den Marker.
- **05** (`FolderView`): zwei Gruppen statt Fächern: „Noch zu klären“ (offene Lesung oder `understoodAt` leer), „Geklärt“. Neu ist nur die Sortierung und der gelbe Strich, Daten vorhanden. Offenes Blatt 206 breit mit Thema, Tag, „2 Fragen“ (`ThinkFlow.order(...).count`), weitere offene darunter gleich gebaut; geklärte in zwei Spalten zu 170 × 149. Ab zwei Fächern steht das Fach vor dem Datum. Freie Texte: Striche nur, wenn die Texterkennung das Wort findet. Lernprofil-Filter links neben „Foto“. „Lernstand“ bleibt, dort zählt Gelb weiter Fehler; Legende dort unverändert.
- **06** (`PremiumPage`): eine Zeile mit dem eigenen Fehler, „Frage / Tipp / Weg“ in der Randspalte (13 semibold), Texte aus `PayExample`. Zuerst Beispiel, dann Titel, Preise 62 hoch, Abbuchung vor dem Knopf. „Eure 3 Gratis-Korrekturen sind aufgebraucht“ nur bei `freeScansLeft` = 0, sonst `paywall.sub`. „7 Tage gratis / ohne Gratistage“ aus `PremiumPlan.trialDays`. Ohne eigene Arbeit das Beispielblatt mit der Beschriftung „Beispiel“. „Monat“ gewählt: Knopf, Abbuchung und „Dann monatlich“ wechseln.
- **07**: Fließtext 53, Titel 58, Knopf 53 zweizeilig, 160 hoch. Reihenfolge Blatt, Ergebnis, Knopf, Satz, „Foto“, Thema; alles rollt. `sized()` begrenzt Schriften ab 34 auf 50: Grenze für Titel auf 60 heben, sonst ist der Titel kleiner als der Text.

## Am Code geprüft
| Aussage | Fundstelle |
|---|---|
| 3 gratis, 7 Tage | `Recipe.swift` (`freeScans`, `trialDays`) |
| Premium begrenzt nur die Zahl der Korrekturen; Mappe, Lernstand, Übungsblätter frei | `Recipe.paywall` (`freeNote`), `paywall.free` |
| Frage, Tipp, Lösungsweg nacheinander | `ThinkPage.swift` (`ThinkState`) |
| Eigene Antwort, nur auf dem iPhone geprüft | `AnswerCheck.swift` |
| 2,50 € im Monat | `PremiumPlan.samples` (Jahr ÷ 12) |

## Bewegung (bei „Bewegung reduzieren“ nur überblenden)
02: Haken von oben, je 60 ms, dann zieht das Gelb auf (250 ms). 02 → 03: Zeile a wächst an ihren Platz (350 ms). 03 → 04: Strich über die 54 (200 ms), die getippte 56 rückt unter die Heftzeile (300 ms), der gelbe Strich läuft darunter, Haken, Haptik „Erfolg“. 04 → 03: „Als Nächstes“ wächst nach oben.

## Offene Fehler aus geraet4.md
| Befund | Lösung |
|---|---|
| 01 zwei Schritte, Kamera ohne Wort | 02: ein Schritt, „Foto“ beschriftet |
| 06 korrigierte Rechnung groß, Eltern zweite Ebene | `CorrectionDetailView.finished` bekommt den Aufbau von 04: Heftzeile gestrichen, „348 + 275 = 623“, „Alles besprochen und geübt“, zwei Übungen mit Haken; Stärken, Punkte, Note unter einer Zeile „Für Eltern“ |
| 06 „623“ klebt rechts | steht nicht mehr neben der Heftzeile, sondern darunter ab x 68, rechts 20 Rand |
| 11 kurze Titel, ein Beispiel, Luft | 06 |
| 15 „Antwort prüfen“ angeschnitten | größte Schrift: Knopf steht direkt unter dem Feld im Rollinhalt, kein fester Fuß |
| 17 Kaufknopf nicht im ersten Blick | größte Schrift: Titel, gewählter Preis, Abbuchung und Knopf zuerst, Monat und Beispiel darunter; Knopf fest unten, wenn das nicht passt |
| 13 Leiste ohne Beschriftung | Leiste behält 11 pt wie bei iOS; liegt am `TabShell` des Kerns, dort melden |
| Auge kaum erklärt | Fragezeichen, Satz auf 02 |
| 02 oranges Demo-Etikett | nur im Beispielmodus, dort graue Kapsel „Beispiel“ |
| Schließen in der Zustimmung anders | runder Kopfknopf wie überall |

## Messung
`pruef.js`: Rand, Überlappung, Text auf Foto, Überlauf, Kontrast, Tippflächen: keine Befunde, kleinster Kontrast 5,78. Bei 07 ist der Anschnitt an der Leiste gewollt.
