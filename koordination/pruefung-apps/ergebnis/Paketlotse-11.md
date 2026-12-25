# Paketlotse (Pakuno): Ergebnis Runde 11
25.12.2026 (UTC) · `claude/paket-leitbild` · Programm `10acc4890`, darüber nur der Foto-Commit `0b0d76f1c`. Baubericht, kein Prüfurteil.

**Stand: Bau und alle 133 Tests grün** (Lauf 4). Der Fehler aus Lauf 3 ist behoben: Bei größter Schrift entfällt der Bandrest, und der Abstand zu „Rückgängig“ ist 8 statt 16. Vorher für alle 8 Sprachen gerechnet (327 breit, größte Schrift, 10 kurze Wörter und Stände je Sprache, mit Ersatzschrift, an zwei gemessenen Werten geeicht): Nur „Zustellversuch“ war mit 3 pt Luft knapp, darum der kleinere Abstand. Der Test prüft jetzt auch alle Stände in allen Sprachen.
**Kleiner Rest:** „Kleid, Größe 38 abgeschickt“ steht dort dreizeilig statt höchstens zweizeilig, die „38“ allein (Foto 154). Kein Wort zerteilt, nichts abgeschnitten; nicht mehr geändert.

| ID | Stand | Umsetzung | Beleg |
|---|---|---|---|
| V1 | umgesetzt | „Geld erwartet bis etwa 4. Jan.“ und „Schätzung: 14 Tage“; danach schwarz „Geld sollte da sein.“, „Schau nach.“; rot nur bei selbst eingetragenem Tag | `testEstimatedMoneyDayIsNeverRed`, Fotos 19, 22, 34 |
| V2 | umgesetzt | Einzelansicht liest Code, Ort, Frist; „Kopieren“ als Aktion; abgelaufene Frist bei Problem als Satz | `testDetailReadsCodeAndDeadline`; Satz ohne Foto, nicht angehört |
| V3 | umgesetzt | „Kopieren“ nur mit Code | Test prüft nur, wann ein Code da ist, nicht die Aktion |
| V4 | umgesetzt | 0,6 s Sperre für Zeilen- und große Knöpfe | `testQuickSecondTapIsIgnored`, nicht getippt |
| V5 | umgesetzt | „Erwartet …“ mit Pfeil; „Kommt heute“ nur bei „In Zustellung“ | `testExpectedDayIsCalledExpected`, Fotos 32, 33 |
| V6 | umgesetzt | ohne Betrag „Ist das Geld für „…“ zurück? Jetzt prüfen.“ | `testReminderWithoutAnAmountNamesTheItem` |
| 01/46/130 | umgesetzt | „Ist angekommen“ im Kopf, nur bei genau einem Paket heute | Fotos |
| 13 | umgesetzt | ein großer Knopf, Dienst als Zeile unten; gilt für alles, was heute kommt | Fotos 13, 93, 112 |
| 71 | umgesetzt | Titel „Code eintragen“, großes Feld „Abholcode“ | Foto 71 |
| 91/150 | umgesetzt | Code einzeilig, wenn der Knopf sonst nicht ganz über die Leiste passt | Fotos 52, 53, 54, 90, 91, 150 bis 152 |
| 83 | umgesetzt | „Dziś:“ / „3 przesyłki“, polnisch gebeugt; Zahl nie allein, alle Sprachen | `testNumberStaysWithItsWord`, Fotos 83, 153 |
| 08/18 | umgesetzt | kleines Band bis 14 Tage, höchstens 112 breit; drängt auf keinem Foto | Fotos 08, 18, 135 |
| Band reißt | umgesetzt | von links nach rechts in 0,45 s, danach Bandrest (nicht bei größter Schrift) | Fotos 09, 11; Bewegung selbst nicht gesehen |
| 26 | umgesetzt | Etikettfeld mit Bandstück; läuft beim Lesen über die Oberkante | Fotos 26, 114, 133; Bewegung nicht gesehen |
| 11 | umgesetzt | passt der Name nicht, nur „Abgeholt“ | `testUndoNeverCutsAName`, Fotos 11, 103, 154 |

**Abweichungen:** Knöpfe 48 und 56 hoch wie überall statt 50 und 58. Auf dem kleinen iPhone steht „Ist angekommen“ in der Zeile des Dienstes, sonst verschwände „Zugestellt“. Langer Name bei größter Schrift nicht verkleinert, der Knopf passt auch so. Band 12 statt 11 je Tag, wie auf dem Start. „Ist angekommen“ zeigt ebenfalls den Bandrest. Mit der Zeile „Rückgängig“ steht der Code bei größter Schrift einzeilig, damit der Abholknopf ganz zu sehen bleibt (103). Bei größter Schrift stehen die Knöpfe in den Formularen 98 und 99 weiter unter dem Rand, durch Rollen erreichbar. „Überfällig“ und „Verzögert“ bleiben rot, weil der Nutzer Tag oder Stand eingetragen hat. Niederländisch: Rückgängig heißt jetzt „Herstel“, Wiederherstellen „Terugzetten“.

**Läufe** (Tests / Fotos) · alle auf `claude/pruef-paketlotse`
1. `1efe38d66`: Bau-Fehler beim Foto-Lauf 51698656956, behoben; Test-Lauf 51698527670 vom nächsten eigenen Stand abgelöst und abgebrochen.
2. `e5d0c8b65`: 51701434781 rot, 133 Tests, nur `testUndoNeverCutsAName` (niederländisch) · 51702738545 grün, 62 Fotos.
3. `36f4de32c` = Programm `8694e72a1`: 51720020028 gebaut, 133 Tests, wieder nur dieser Test rot (deutsch, 327 breit) · 51720119612 grün, 10 Fotos.
4. `dd3f009f4` = Programm `10acc4890`: 51748878400 grün, 133 Tests, 0 Fehler · 51749035362 grün, 2 Fotos. Nachträglich freigegeben.

Tests: 10 neue in `RundeElfTests`. Angepasst: Band jetzt bis 14 Tage (`testSmallTapeCountsEveryDay` ersetzt `testSmallTapeEndsAfterSevenDays`), Geldtag-Wortlaut, Rat als Text, zerlegter Name im Rückgängig entfällt. `check_strings.py`: „Übersetzungen OK“. Kern unverändert.

**Geänderte Fotos (63), alle angesehen.** Lauf 4: 103, 154. Lauf 3: 01, 09, 11, 46, 70, 71, 130, 138, 151. Lauf 2: 07, 08, 13, 17 bis 20, 22, 23, 26, 28, 32 bis 34, 49 bis 54, 73, 83 bis 86, 90 bis 102, 112 bis 114, 131 bis 137, 149, 150, 152, 153. Neu: 32, 33, 34, 151 bis 154. Die übrigen 66 stammen aus Runde 10 (`a44c48ee7`); der Satz (129) ist also nicht aus einem einzigen Stand.

**Nicht geprüft:** echtes iPhone, VoiceOver, Bewegungen und „Bewegung reduzieren“, Kamera, Kauf, Laden-Fassung, Muttersprachler für die neuen Sätze.
