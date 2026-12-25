# Paketlotse (Pakuno): Ergebnis Runde 12
25.12.2026 (UTC) · `claude/paket-leitbild` · Programm `83f82e0a2`, darüber nur der Foto-Commit `19a80666e`. Baubericht, kein Prüfurteil.

**Stand: Bau und alle 144 Tests grün**, alle 138 Fotos angesehen.

| Punkt | Stand | Beleg |
|---|---|---|
| 1 Fristzeile statt kleinem Band | umgesetzt; kleines Band samt Code entfernt. „noch 6 Tage, bis …“, „noch bis morgen, …“, „heute letzter Tag“; ab 2 Tagen Rot | `testDeadlineRowNamesDaysAndDate`, `…FitsItsColumn`, Fotos 01, 03, 07, 08, 18; Rot in einer Zeile auf keinem Foto |
| 2 Hauptknopf gleich | umgesetzt: volle Breite, 56 hoch, „Ändern“ darunter mit 44 Tippfläche | `testMainButtonIsAlwaysFullWidth`, Fotos 01, 04 bis 07, 17 bis 23 |
| 3 „Ich hab’s abgeholt“ auf dem Start | umgesetzt, gleicher Ablauf wie „Abholen“; ohne Rollen auch klein und in größter Schrift | Fotos 02, 104, 155, 158; Tippen selbst nicht gesehen |
| 4 Nebenknopf | umgesetzt: „Abgeholt“/„Abgeschickt“, 44 hoch, auf Höhe des Codes, Linie dazwischen | Fotos 07, 08, 18, 157 |
| 5 Grund bei „Klären“ | umgesetzt: gespeicherter Grund, sonst „Überfällig seit …“, sonst „Bei Hermes nachsehen“ | `testCheckRowNamesTheReason`, Foto 04 |
| 6 Verlauf | umgesetzt: Uhrzeit nur oben und nur von heute; Beispielzeiten fest vor 9:41 | `testOnlyTodayShowsATime`, `testDemoTimesAreBefore…`, Fotos 13 bis 16 |
| 7 Bezahlseite | umgesetzt, Kern unverändert: 15 pt, Abbuchung eigene dunkle Zeile, Platz auf die Lücken verteilt | Fotos 30, 77, 89, 142, 101, 149 |
| 8 Retouren | umgesetzt: „89,95 € sollten da sein“, geschätzt schwarz mit Wort, eigener Tag rot; ein gefüllter Knopf; Nebeneinträge drei Zeilen, gekürzt wird der Laden | `testLateMoneyLeadsWithTheAmount`, `testReturnRowStaysAtThreeLines`, Fotos 18, 22, 34, 86 |
| 9 Pfeile | umgesetzt auf Start, „Zugestellt“ und „Paket auswählen“, eine Flucht | Fotos 01 bis 04, 68, 78 |
| 10 Karton klappt auf | umgesetzt, 0,25 s nach dem Abreißen; „Bewegung reduzieren“: nur Bildwechsel | `testOpeningTheParcelKeepsItsPlace`, Fotos 35 (halb), 36 (offen) |
| W1 | umgesetzt: Sperre an den drei Knöpfen, nicht an der Auswahl | `testDoubleTapOnAgainTodayDoesNotDeliver` |
| W2 | umgesetzt: „Erwartet heute“ | `testOldDeliveryExpectedTodayIsOnlyExpected` |
| W4 | umgesetzt: eigener Geldtag bleibt | `testNewSendDayKeepsTheUsersMoneyDay` |
| W5 | umgesetzt: 0,35 s nach der Bewegung, Knöpfe solange blass | `testQuickSecondTapIsIgnored`, `testButtonsComeBackAfterThePause` |

**Abweichungen:**
- „Verpasste Frist“ bei Retouren hat jetzt auch den gefüllten Hauptknopf (vorher Umriss), weil Punkt 2 überall gleich verlangt.
- Kleines iPhone: Der Code auf „Abholen“ steht einzeilig, sonst läge „Ändern“ unter der Leiste (131).
- Verzögert und Zustellversuch behalten ihr Wort als Grund. Eine Eingabe für Gründe gibt es nicht; gezeigt wird nur, was gespeichert ist.
- Nebenzeilen auf „Abholen“ und „Retouren“ haben keinen Pfeil, dort steht rechts der Knopf. „Schätzung: 14 Tage“ steht nur noch im Blatt der Retoure, in der Liste „bis etwa“.
- Größte Schrift auf dem kleinen iPhone (149): Abbuchung und Preis stehen ganz da, der Satz zur Kündigung erst durch Rollen. Die Verlängerungszeile ist bei größter Schrift eine Stufe kleiner.
- Unverändert: In Foto 154 steht die „38“ im Rückgängig allein in einer Zeile.

**Tests:** 13 neue in `RundeZwoelfTests`; zwei zum kleinen Band entfernt. Umgestellt, weil sich die Vorgabe änderte: Nebenzeilen, Hauptknopf, Geldzeilen, geschätzter Geldtag, Bezahltext, Sperre, Vorlesen bei „Problem“. `check_strings.py`: „Übersetzungen OK“.
**Läufe** (zwei, auf `claude/pruef-paketlotse`): 1. `87d377786` = `9aa16379b`: 51770766248 grün, 144 Tests · 51770901313 grün, 138 Fotos. 2. `802903c53` = `83f82e0a2`: 51826830723 grün, 144 Tests · 51826980102 grün, 5 Fotos.
Der zweite Lauf war nötig: Auf 101 und 149 schnitt der Kaufbereich eine Zeile an. Der Fotosatz: 133 Bilder aus Lauf 1, 5 (52, 101, 106, 149, 151) aus Lauf 2; danach änderte sich nur größte Schrift und Bezahlseite.
**Nicht geprüft:** echtes iPhone, VoiceOver, Tippen, Bewegungen und „Bewegung reduzieren“, blasse Knöpfe (kein Foto), Kauf, Kamera, Muttersprachler für die neuen Sätze.
