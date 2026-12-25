# Lucevia (BibelGlaube): Meisterentwurf

Quelle: `quelle/` (`buch.py` = Buch in Blender gerechnet, `szenen.py` = alle Bilder in Teilen unter zwei Minuten, `packen.py` = verkleinern als WebP für Entwurf und App, `seiten.js`, `stil.css`, gebaut mit `bau.sh`). Ergebnis `entwurf.html`, `bilder/`, `tafel.png` (01 bis 07). Zusätzlich 08 Pläne mit Rückstand und 09 Vers-Werkzeuge, weil dort Befunde aus geraet2 liegen.

**Kern:** Die Leitidee bleibt (die Kapitel von heute stehen als Blätter im aufgeschlagenen Buch), aber das Buch ist jetzt ein Buch und kein Liniendiagramm: Papier, Einband, Lesebändchen, Schatten. Groß gezeigt nur auf Einstieg, Heute, Geschafft und Plus. Überall sonst steht dasselbe Blatt klein und flach.

## Ein Satz je Seite
| Bild | Satz | groß | gestrichen |
|---|---|---|---|
| 01 Einstieg | Jeden Tag ein Stück, Gelesenes wird golden. | Buch mit goldener Seite | „Psalm 23“ am Bändchen |
| 02 Heute | Zwei Kapitel sind gelesen, Psalm 23 ist dran. | Buch mit fünf Blättern | Datum, Kapitelbereich (steht am Buch), „von 30“ |
| 03 Lesen | Du liest Psalm 23. | Titel und Text | zweite Kapitelzahl, „Tag 5 · Kapitel 3 von 5“, Streifen mit 150 Kapiteln |
| 04 Geschafft | Tag 5 ist geschafft. | fünf goldene Blätter | Zahlen am Buch, Serie, „Als Nächstes“ |
| 05 Ich | So viel der Bibel hast du schon gelesen. | 66 Bücher | Buchzeichnung, Liste nach Büchern |
| 06 Plus | Drei Pläne, drei Bändchen. | drei Bändchen, jedes führt zu seinem Plan | Häkchenliste, „statt 1 / 5 / 1“ |
| 07 größte Schrift | wie 02 | Tagesvers | Plan und Tag folgen beim Rollen |
| 08 Pläne | Vier von dreißig Tagen sind gelesen. | 30 Blätter | Katalog (eigene Seite „Neuer Plan“), „In deinem Tempo“ |

## Eine Bedeutung je Zeichen
Gold = gelesen. Blaues Blatt = jetzt dran. Helles Blatt = offen. Bändchen = hier bist du; ein Bändchen je Plan. Bunter Reiter = eigene Markierung (Blau-Indigo ohne Farbe = Notiz). Grau hinter Text = Auswahl. Blau sonst nur für Knopf und Verweis.

## Maße (393 × 852)
Rand 24. Titel 34/41 bold bei y 62. Hauptknopf 56 hoch, Kapsel, 18 semibold; über der Menüleiste 20 Abstand, ohne Leiste 42 über dem Bildrand. Runde Kopfknöpfe 44, `card`, im Leser und auf Plus 16 vom Rand.
- 01: Bild y 20, 393 × 562, Titel 40/45 bold bei y 594.
- 02: Vers 26/34 regular bei y 70, ab 130 Zeichen 22/30; Stelle 15, Teilen als Symbol 22 (Tippfläche 44); Buch 424 breit, x −16, y 218; Plan 20 semibold bei y 594.
- 03: Titel 46/52 bold an der Textkante, Lesetext Literata 20/31, Versnummer 12 in 16 pt Randspalte. Beim Rollen wandert „Psalm 23 ⌄ / Lutherbibel 1912“ klein in den Kopf (Bild 09). Fuß 96 hoch: ein Blatt je Kapitel des Tages, 46 hoch, Abstand 9, Radius 5.
- 04: Bild y 34, 393 × 480; Titel 44/50; Vers 20/28.
- 05: 7 Spalten, Zelle 41 hoch, Abstand 4 (Tipp-Raster 45), Schrift 13, Füllung = gelesener Anteil von unten, mindestens 16 % sobald ein Kapitel gelesen ist. Reiter 7 × 7 rechts, untereinander.
- 06: Bild y 34; Pläne x 178, Zeilenabstand 56 ab y 194; Titel 25 bold einzeilig; Preiszeilen 54, Preis 22 medium.
- 07: Vers 40/47, Buch 393 breit, Zahlen 24, Knopf 68 mit 29 pt.
- 08: 6 Spalten, Zelle 50 hoch, Abstand 7. Ab 41 Tagen: 10 Spalten, 30 hoch; Jahresplan: je Monat eine Zeile mit gefülltem Anteil, Tipp öffnet den Monat.

Farben wie `Palette`. Geändert: Gold flach E6B647 (dunkel E0AC4E) statt D39A2D, damit es zum Buch passt; leeres Blatt F1F2F6; Auswahl E5E7EC statt Hellblau; Linie E6E8ED. Text auf Gold immer 111318. Serifen weiter nur im Bibeltext.

## Das Buch in der App
Gebaut wie `buchHeute` in `seiten.js`: ein Grundbild (Buch, Schatten) und darüber je Kapitel ein durchsichtiges Bild, gezeichnet von rechts nach links. So stimmt jeder Stand ohne eigenes Gesamtbild. Alle Bilder sind selbst gerechnet, nichts Fremdes.
- `python3 szenen.py satz 3 32 roh` (Endstand 3 heißt: noch einmal aufrufen), ebenso `gross` und `text`; dann `python3 packen.py <Ziel>`. Ergebnis: WebP mit Transparenz, zusammen rund 5 MB, dazu `spitzen.json` mit den Blattecken.
- Zahlen sind Text der App, nicht im Bild: über der hinteren Ecke jedes Blatts, beim letzten über der vorderen (18 medium, jetzt dran 24 bold blau). Mehrere Bücher am Tag: Kürzel vor der Zahl wie bisher (`BookLeaf.day`).
- Mehr als 7 Kapitel: erste 7, der Bereich steht dann unter dem Plan.
- Dunkel: dieselben Bilder auf 0B0B0F, Schatten entfällt. Am Gerät ansehen.
- Die Buchseiten zeigen echten Text der Lutherbibel 1912 aus `luther1912.txt` (`textseite.py`). In 01 ist er lesbar, darum 01 und 04 je Sprache einmal mit der jeweiligen Übersetzung rechnen (Dateiname in `textseite.py` tauschen).
- VoiceOver: ein Element je Blatt wie heute („Psalm 22, gelesen“, Lesen, Abhaken). Tippfläche: Blattoberkante plus Zahl, mindestens 44.

## Bewegung
01: Das Blatt wendet von rechts, wird dabei golden (0,9 s). 02: Nach dem Lesen blendet das blaue Blatt zu Gold über (0,5 s), das nächste wird blau, Haptik. 04: Blätter erscheinen nacheinander (je 0,12 s). 05: Gold steigt in den Zellen (0,6 s). 06: Bändchen gleiten nacheinander nach unten. „Bewegung reduzieren“: sofort Endstand.

## Änderungen im Code
| Bild | Datei / Ansicht |
|---|---|
| 01 | `WelcomeView`: Bild statt `OpenBook` |
| 02, 07 | `TodayView`: `date` entfällt, `dailyVerse` 26 mit Teilen als Symbol, `dayBook` neu als `BookPicture` (Grundbild und Blätter), `planLines` Name und Tag; bei Rückstand „Tag 5 und 6 offen“ statt „Tag 5“ |
| 02 ohne Plan | gleiches Grundbild mit einem blauen Blatt, Text „66 Bücher warten auf dich“, Knopf „Plan wählen“ |
| 03 | `ReaderView`: `header` leer bis gerollt, `opening` als Titel, `chapterBar` zeigt mit Plan die Kapitel des Tages (`nav.open(ref, plan:)`), ohne Plan bleibt sie wie heute |
| 04 | `DayDoneView`: Bild; `summary` ohne Serie; `next` und Erinnerungszeile folgen darunter beim Rollen |
| 05 | `ProfileView`: `book` und `byBook` werden zum Raster (Tipp öffnet das Buch: Einträge und nächstes Kapitel über `Shelf.nextChapter`); Suche und Ordnen ziehen auf die Seite „Markierungen und Notizen“, Lesezeichen ebenso als Filter; Abzeichen und „Über die Texte“ hinter den Knopf oben rechts |
| 06 | `PlusView`: `planBook` und `benefits`; `PlusText.places` liefert weiter eigene Pläne vor Beispielen, „Beispiel mit drei Plänen“ entfällt bei drei eigenen. Erinnerungs-Zusage (`plus.remindAsk`) und Gratis-Liste in voller Länge stehen beim Rollen darunter, der Kaufbereich bleibt fest |
| 08 | `PlansView`: `week` wird Raster aller Tage, `backlogRow` einzeilig, `catalog` eigene Seite |
| 09 | Markierung als eine Form (unten), Farben als Kreis 30 |
| `BookSheet` | entfällt; Tipp auf den Stapel öffnet „Ich“ |

Neue Texte in 8 Sprachen: „heute %@“, „Dazu beliebig viele Notizen und Gebete, und deine Notizen teilst du als Text.“, „Gratis bleiben die ganze Bibel, ein Plan, fünf Notizen und ein Gebetsanliegen.“ (Zahlen aus `FreeLimits`), 66 Buch-Kürzel. `BookInfo.shortName` reicht dafür nicht: Philipper und Philemon wären beide „Phi“.
Beispieldaten: Psalmen-Plan 4 statt 6 Tage her beginnen, damit Heute ohne Rückstand ist; Bild 08 behält 6.

## Befunde aus geraet2
| Befund | Lösung |
|---|---|
| 05 „lesen“ und „Aufholen“ konkurrieren, neue Pläne | Rückstand eine Zeile, Knopf unten allein, „Neuer Plan“ eigene Seite |
| 05 nicht alle 30 Tage | alle Tage als Raster |
| Rückstand auch auf Heute | Zeile unter dem Plan |
| Buchbild nur Heute, Geschafft, Begrüßung; Ich als 66 Bücher | so gebaut; Plus zeigt statt Blättern die Bändchen |
| Markierung zerfällt in Balken, ragt übers letzte Wort | eine Form: Zeilenrechtecke aus `Text.Layout` bzw. TextKit, je Zeile bis zum letzten Zeichen plus 5, Höhe = Zeilenabstand, Unterschiede unter 16 pt angleichen, Ecken 8 innen und außen (Rechnung am Ende von `seiten.js`) |
| Auswahl anders als Blau | Grau, Versnummer fett schwarz |
| 08 Goldstück am Falz, Reiter versetzt | Ansicht entfällt, Reiter sitzen fest in der Zelle |
| 18 Knopftext stößt an Kanten | bei größter Schrift innen mindestens 24 je Seite, dann verkleinern (min. 0,8), dann zweizeilig; „danach 24,99 € pro Jahr“ über den Knopf |
| pl-13 Hinweis klebt an Trennlinie | mindestens 16 Abstand nach der letzten Linie |
| 10 Plus-Angebot über eigenem Anliegen | Reihenfolge: eigenes Anliegen, dann Eingabe, zuletzt Plus |
| 05b „Gratis läuft ein Plan“ trotz drei laufender | Zeile nur zeigen, wenn `!hasAccess` und genau ein Plan läuft; Bild 05b mit gesetztem Abo aufnehmen |

## Bibelstellen (Lutherbibel 1912, aus `luther1912.txt`)
Psalm 119,105 · Psalm 23,1 bis 5 · Buchseiten Psalm 17 bis 28. Der Tagesvers passt zum 27. Dezember 2026 (`DailyVerse`), Vers in 04 kommt aus der eigenen Markierung (`TakeawayVerse`).

## Nach der Prüfung geändert (gilt vor den Maßen oben)
Plan und Tag stehen über dem Buch; 03b Kapitelende mit „Gelesen, weiter mit …“; 05 echte Anteile (mindestens 3 pt), Punkte statt Reiter, Legende, Zelle 38; 06 ganzes Buch mit drei Bändchen, „Beispiel mit drei Plänen“ über den Namen; 07 Plan, Tag und Knopf vor dem Buch; 08 Rückstand mit heutigem Tag und blauem Rand; 09 Werkzeuge im Rand 24. Maße: `seiten.js`.
