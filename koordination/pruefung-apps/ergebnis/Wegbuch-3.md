# Wegbuch (Kilovia), Lauf 3: Bericht des Bauers, 28.12.2026

**Stand:** App-Zweig `claude/fahrtenbuch-leitbild` 6768e5ca2 (Ausgang 7a202e3fd). Prüfzweig `claude/pruef-wegbuch3` 12901f169 mit demselben App-Code.
**Prüflauf:** GitHub-Lauf 52202142180 gestartet, Ergebnis offen. Die Ansichten aus Lauf 2 und 3 sind noch auf keinem Mac übersetzt; geprüft ist nur ihre Schreibweise (Swift-Parser).
**Abgebrochen:** 52191883351 und 52189942372, bei beiden hatte der App-Bau noch nicht begonnen.
**Lokal (Swift für Linux):** 152 der 168 Tests in Berliner, New Yorker und indischer Zeit. Rot nur `testPdfContainsData`, weil der Linux-Ersatz kein PDF
erzeugt. Nach New York und Indien kamen nur noch Fotodaten (Testbau) und ANNAHMEN.md dazu. 16 Tests laufen nur auf dem Mac.

## Änderungen
| Punkt | Änderung | Test |
| --- | --- | --- |
| N2, Reihenfolge | „Stände ergänzen“ öffnet die älteste Fahrt der Lücke, beim nächsten Antippen die nächste (`Rules.nextToComplete`) | `testAddingStandsStartsWithTheOldestTripAndKeepsTheGap`: Beispiel des Prüfers über alle zehn Fahrten, Lücke immer 30 km, Unterschied 0 |
| N2, Beginn | Fahrten ohne Stand davor zählen im Vorschlag mit (11.12.: 1.180 bis 1.200). Beginn und Ende tragen „gerechnet“, wenn niemand sie abgelesen hat | `testStandBeforeATripCountsTheTripsWithoutStands` |
| N2, Aufzeichnung | Derselbe Vorschlag gilt für „Fahrt starten“ und „Fahrt von Hand“. Vorher begann eine neue Aufzeichnung nach erkannten Fahrten mit dem alten Stand | `testRecordingStartsAfterTheTripsWithoutStands` |
| N2, nie doppelt | Auch eine Fahrt ganz ohne Kilometer in der Lücke wird erst ergänzt, statt dass „Nachtragen“ sie ein zweites Mal anlegt | `testTripWithoutKilometresIsCompletedNotEnteredTwice` |
| N2, Zufall | 120 Bücher, über 1.000 Schritte, der Reihe nach und durcheinander, danach alle Lücken nachgetragen: Summe immer Tacho, nichts doppelt, kein neuer Prüfpunkt | `testRandomBooksStayRightWhileStandsAreAdded` |
| N2, Runden | Bruchteile werden mitgeführt, der Vorschlag geht nie über den nächsten bekannten Stand | `testRoundingDoesNotAddUp` |
| N2, Anzeige | Bei schon eingeordneten Fahrten fehlte der Vorschlag im eingeklappten Formular; er steht jetzt bei den fehlenden Ständen | nur am Bild prüfbar (Motiv 30) |
| k6 | Reihenfolge nach echter Zeit, Monat nach Ortszeit | `testHeadAndSumUseTheSameClock`: Fahrten in Berlin, New York, Indien, Auckland; Kopf und Summe je Monat |
| k7 | Wird der gerechnete Stand später abgelesen, fällt der Vermerk in App, PDF und Tabelle weg | `testReadingTheCalculatedStandRemovesTheNote` |
| k8 | Zusammenführen gesperrt, wenn dazwischen abgelesen wurde. Liegt ein gerechneter Endstand bis 1 km über dem danach abgelesenen, gilt der abgelesene | `testNoMergeAcrossAReading`, `testReadingBeatsACalculatedStandSlightlyAbove` |
| k9 | „Davon ohne Tachostand davor oder danach“, 8 Sprachen | `testKilometresWithoutStandsAreNamedRight` |

**Gegenprobe:** elf Stellen einzeln zurückgenommen (N2 sechs, k6 zwei, k7 eine, k8 zwei); jedes Mal wurde ein Test rot. Für k9 keine Gegenprobe gemacht.
**Alte Tests:** nur der neue Pflichtwert `readings` in den fünf Aufrufen zum Zusammenführen, keine Erwartung geändert.

## Entscheidungen
- **Regel für die Uhr (k6), ein Satz:** Jede Fahrt zählt an dem Tag, den die Uhr vor Ort beim Losfahren zeigte, ein abgelesener Tachostand nach der Uhr der Fahrt davor. Der Satz steht im PDF, wenn Fahrten in einer anderen Zeitzone als der des iPhones liegen.
- Ist der Beginn wirklich abgelesen (im Beispiel 1.000), trägt er keinen Vermerk.
- Grenzt eine Lücke an gerechnete Stände, erhöht sich die Messungenauigkeit um je 0,5 km. Sonst meldet das Runden allein einen Unterschied.
- Ist bis zum nächsten bekannten Stand kein Platz mehr, gibt es keinen Vorschlag.
- Kern, Proxy und gemeinsame Skripte unverändert.

## Bilder
Fotosatz auf dem Prüfzweig neu angefordert: Lauf 52202234922. Vier neue Motive, nur dort: 29 Lücke mit Fahrten ohne Stand und Unterschied zum Tacho,
30 Stände ergänzen, 31 Knopf „am Tacho nachgesehen“, 32 Bericht. 32 zeigt den Anfang der Seite; der Punkt in der Prüfliste kann tiefer liegen.

## Offen
- Ergebnis beider GitHub-Läufe, Fotos einsammeln und ansehen, PDF und Tabelle in echt öffnen.
- k6, Rest: Wer um Mitternacht des Monatswechsels nach Westen über eine Zeitzonengrenze fährt, kann eine spätere Fahrt im alten Monat haben. Dann passen Kopf und Summe dort weiter nicht zusammen.
- Eine von Hand gespeicherte Fahrt ohne Kilometer und Stände bekommt keinen Vorschlag; die Stände der Lücke muss man selbst eintippen.
- Unverändert: widersprüchliche Stände (Tippfehler) können die Summe verfälschen, die Prüfliste nennt sie. Name und Anschrift (Inhaber), Steuerberater-Prüfung.

# Nachtrag, Lauf 4: N3 und k10 bis k12, 28.12.2026

**Stand:** App-Zweig `claude/fahrtenbuch-leitbild`, Commit 26740986432685d8678446c8d43590e1f2c77862.
**Prüflauf:** Zweig `claude/pruef-wegbuch4`, Lauf 52208532113, bei Übergabe noch ohne Ergebnis. Der ältere Lauf 52202142180 (Lauf 3) ist abgebrochen, der App-Bau hatte nicht begonnen.
**Fotos:** Lauf 52202234922 läuft weiter und zeigt den Stand von Lauf 3. Neu im Aussehen sind nur eine Zeile in der Prüfliste (k11) und zwei Zahlen im Vermerk von PDF und Tabelle (k12).
**Lokal (Linux):** 161 von 177 Tests in Berlin, New York und Indien; rot nur `testPdfContainsData`, weil es dort kein PDF gibt. Die 16 Oberflächentests und die Ansichten wurden nur auf Schreibfehler geprüft; seit Lauf 2 hat kein Mac die Ansichten übersetzt. Übersetzungen OK (8 Sprachen).

## Änderungen
| Punkt | Änderung | Test |
|---|---|---|
| N3 | Messfehler höchstens 1 km und 2 % der Kilometer seit dem letzten abgelesenen Stand. Was hineinpasst, steht als „Unterschied zum Tacho“, der Rest bleibt Lücke | `testMeasuringErrorOfTheChainIsNoGap`: 30 × 20 km bei 611, 640 und 590, vor und nach dem Ergänzen gleich |
| N3, zu viel gemessen | Zeigt der Tacho etwas weniger als gerechnet, gilt der abgelesene Stand; kein falscher Widerspruch, die nächste Fahrt beginnt dort | `testReadingAfterTheChainWithinTheMeasuringError` |
| N3, Zufall | Gleicht ein abgelesener Stand zufällig einem früheren gerechneten, bleibt der gerechnet | `testReadingThatHappensToEqualAnEarlierCalculatedStand` |
| N3, Nachtragen | Beim Schließen einer Lücke übernommene gerechnete Stände bleiben „gerechnet“; der übrige Messfehler wird keine neue Lücke | `testClosingAGapInTheChainKeepsTheRestSmall` |
| N3, Jahresbücher | 12 Jahre mit 0,5 bis 2 % Messfehler am Tag (zu wenig, zu viel, wechselnd), monatlich abgelesen, dazwischen über 20 fehlende Fahrten von 60 bis 139 km; vor dem Ergänzen, danach und monatlich ergänzt. Falsche Lücken 0, verdeckte 0, falsche Prüfpunkte 0, Summe gleich Tacho | `testYearBooksShowEveryRealGapAndNoOther` |
| k10 | Umbuchen verwirft gerechnete Stände und schlägt neue vor. Danach rücken in beiden Fahrzeugen die gerechneten Stände bis zum nächsten abgelesenen nach, ebenso nach dem Löschen, je mit Zeile im Änderungsprotokoll. Abgelesene Stände ändern sich nicht | `testMovingAndDeletingRecalculatesOnlyCalculatedStands`, `testCalculatedStandsNeverMoveToAnotherVehicle` |
| k11 | Neue Zeile „Summe der Unterschiede prüfen“ mit Kilometern, wenn die Summe im Zeitraum über 1 km und 2 % liegt | `testSmallDifferencesOfAYearAreAPoint`: 0,9 km an 336 Tagen (302 km) |
| k12 | Ein deutlich gekürzter Endstand wird gemerkt. Der Hinweis bleibt an der Fahrt, in der Prüfliste und mit „gemessen 100 km, Tacho 90 km“ in PDF und Tabelle | `testCutProposalStaysVisible` |

**Gegenprobe:** zehn Stellen einzeln zurückgenommen, jedes Mal scheiterte der Testlauf. Bei „alles als Messfehler werten“ brach er ab, statt einen einzelnen Test rot zu melden.
Beim zufällig gleichen Stand blieb die erste Gegenprobe grün; erst der dafür ergänzte Test wird ohne die Änderung rot.
**Alte Tests:** keine Erwartung geändert. Neuer Pflichtwert `trips` in vier Aufrufen; der Zufallstest trägt Lücken jetzt so nach wie die App (gerechnete Nachbarstände bleiben gerechnet).

## Entscheidungen
- Passen nicht alle Reste eines Abschnitts in die Toleranz, bleiben die größten Lücken. So verdeckt ein Abschnitt nie mehr als seine Toleranz.
- Nach dem Bestätigen eines gekürzten Endstands am Tacho bleibt der Unterschied sichtbar; wer einen anderen Stand eintippt, für den gilt wieder die übliche Schwelle (5 km und 20 %).
- `ANNAHMEN.md` A6 und A12 nachgezogen. Kern, Proxy und gemeinsame Skripte unverändert.

## Offen
- **Grenze der Regel:** Fehlt eine Fahrt, die kleiner ist als 1 km und 2 % der Kilometer seit dem letzten Ablesen (bei 1.000 km rund 21 km), lässt sie sich nicht vom Messfehler unterscheiden und steht als „Unterschied zum Tacho“ da. Öfter ablesen verkleinert die Grenze. Im Jahrestest sind die fehlenden Fahrten deshalb größer gewählt. Misst der Standort zu viel, kann auch eine etwas größere fehlende Fahrt darin verschwinden.
- Ergebnis des Prüflaufs, Fotos einsammeln und ansehen, neue Zeile der Prüfliste am Bild prüfen.
- Die offenen Punkte aus Lauf 3 gelten weiter.

# Nachtrag, Lauf 5: N4 und k13 bis k15, 28.12.2026

**Stand:** App-Zweig `claude/fahrtenbuch-leitbild`, Commit f3395510f71b1086565d393a4512f1f0d7c1818d.
**Prüflauf:** Zweig `claude/pruef-wegbuch5` (2e7ef41b1), Tests 52212233189, voller Fotosatz 52212232418, beide bei Übergabe ohne Ergebnis.
**Ältere Läufe:** 52202234922 abgebrochen, der App-Bau hatte nicht begonnen. 52208532113 wartet beim App-Bau noch auf einen Mac; daraus gab es also keine Bau- oder Testfehler mitzunehmen.
**Lokal (Linux):** 168 von 184 Tests in Berlin, New York und Indien; rot nur `testPdfContainsData` (dort kein PDF). Oberflächentests nicht gelaufen, Ansichten nur auf Schreibfehler geprüft. Übersetzungen OK (8 Sprachen).

## Änderungen
| Punkt | Änderung | Test |
|---|---|---|
| N4, Eingang | „lückenlos im …“ nur ohne Unterschied zum Tacho ab 1 km (Summe oder ein einzelner Abschnitt), darunter ruhig „Unterschied zum Tacho: +20 km“. Statt „Alles im Buch“ steht dann „Alle Fahrten eingeordnet“ | `testSeamlessNeedsMatchingOdometer` (1.010, 990 und 975 km), `testSeamlessLooksAtEveryDifference`, `testInboxHeadNamesTheDifference` |
| N4, Bericht | „Keine Angaben offen“ nur ohne solchen Unterschied, dazu eine Zeile mit den Kilometern. Sie zählt nicht als Aufgabe | dieselben |
| N4, weitere Stellen | Mitteilung am Monatsende versprach eine „lückenlose“ Kette, die Store-Texte „Lücken fallen sofort auf“. Beide sagen jetzt, dass der eingetragene Tachostand zeigt, ob Kilometer fehlen (8 Sprachen). PDF und Tabelle behaupten nichts dergleichen. „lückenlos“ in den Pflichtregeln beschreibt das Gesetz und bleibt | nur gelesen |
| k13 | Mit „am Tacho nachgesehen“ bestätigte Stände werden an der Fahrt gemerkt (neues optionales Feld) und rücken nie nach. Im Beispiel bleibt B bei 1.020 bis 1.050, die 12 km zu viel stehen als Unterschied da | `testConfirmedStandNeverMoves`, mit und ohne Bestätigung |
| k14 | „Summe der Unterschiede prüfen“ und die neue Zeile öffnen ein Blatt mit jedem Abschnitt, in dem Tacho und Fahrten auseinanderliegen (Datum, Stände, Kilometer), gleich wie im PDF. In „Fahrten“ stehen Unterschiede ab 1 km als ruhige Zeile | `testListOfDifferencesAddsUpToTheLine`; das Öffnen nur am Bild (Motiv 35) |
| k15 | Grenze unverändert. Passt die Lücke noch zu 3 Prozent Messfehler, steht dabei „Vielleicht nur ein Messfehler, keine fehlende Fahrt.“ in App, PDF und Tabelle | `testGapsJustAboveTheLimitAreWordedCarefully`: 2,5 und 3 Prozent mit, 6 Prozent ohne Zusatz |
| Älterer Rest | Nicht behoben: Der abgelesene Stand liegt hier weiter unter dem gerechneten, als die Messtoleranz erlaubt. Ihn trotzdem gelten zu lassen, wäre eine neue Regel. Stattdessen steht in Prüfliste und PDF „Solange Tachostände sich widersprechen, kann die Summe vom Tacho abweichen.“ | `testContradictingStandsAreAPoint` belegt den Fall und den Prüfpunkt, nicht den Satz |

**Gegenprobe:** fünf Stellen einzeln zurückgenommen (N4 drei, k13, k15), jedes Mal wurde der zugehörige Test rot. Für Eingangs-Überschrift, k14 und den Satz zum älteren Rest keine Gegenprobe.
**Alte Tests:** unverändert.

## Entscheidungen
- Heben sich Unterschiede auf, stehen beide da („+5 km / −5 km“), statt nichts zu zeigen.
- Ist die Summe schon ein Prüfpunkt, steht sie nur dort, nicht doppelt.
- Bestätigungen aus älteren Ständen der App sind nicht nachträglich gemerkt; die App ist noch nicht erschienen.
- Mitbehoben: Ein widersprüchlicher Stand zählt für „lückenlos“ jetzt nach derselben Ortszeit wie im Bericht (ohne eigenen Test).

## Bilder
Auf dem Prüfzweig zusätzlich: 33 Eingang mit Unterschied, 34 Bericht mit Unterschied, 35 Liste der Unterschiede, 36 Fahrten mit Unterschied.

## Offen
- Ergebnis beider Läufe, Fotos einsammeln und ansehen, besonders 33 bis 36 und 25/26 (längere Wörter).
- Die Grenze aus Lauf 4 bleibt: Eine kurze vergessene Fahrt erscheint als Unterschied, nicht als Lücke.
- Die offenen Punkte aus Lauf 3 gelten weiter.

# Nachtrag, Lauf 6: N5, k16 und k17, 28.12.2026

**Stand:** App-Zweig `claude/fahrtenbuch-leitbild`, Commit e8c2133d9b2df3a7692d02e2ccee74b15d887691.
**Prüflauf:** Zweig `claude/pruef-wegbuch6` (e64defddd), Tests 52215826332, voller Fotosatz 52215825604, beide bei Übergabe ohne Ergebnis. 52212233189 und 52212232418 abgebrochen, der App-Bau hatte nicht begonnen.
**Lokal (Linux):** 173 von 189 Tests in Berlin, New York und Indien; rot nur `testPdfContainsData` (dort kein PDF). Oberflächentests nicht gelaufen, Ansichten nur auf Schreibfehler geprüft. Übersetzungen OK (8 Sprachen).

## Änderungen
| Punkt | Änderung | Test |
|---|---|---|
| N5, Eingang | „Alles im Buch“ und „lückenlos“ nur, wenn der letzte Endstand abgelesen ist oder danach abgelesen wurde. Sonst „Alle Fahrten eingeordnet“ und „Ob eine fehlt, zeigt der nächste abgelesene Tachostand.“, dazu die Zeile „Tachostand ablesen“ | `testSeamlessNeedsAReadingAfterTheLastTrip`: 28 Fahrten ohne Ablesen, am 10. abgelesen, danach passend, danach 40 km mehr |
| N5, Willkommen | „Fehlt eine, zeigt es der nächste abgelesene Tachostand.“ in 8 Sprachen | nur gelesen |
| N5, andere Stellen | Bezahlseite, Hilfeseite, Mitteilungen, Siri-Antworten und Store-Texte durchgesehen: kein weiteres solches Versprechen | nur gelesen |
| k16 | Fehlen in einem anderen Monat Kilometer oder weicht der Tacho ab, nennt der Eingang den jüngsten solchen Monat („November: Unterschied zum Tacho +5 km“), bis es geklärt ist | `testOlderDifferenceStaysUntilItIsSettled` |
| Beim Durchrechnen gefunden | „Alles im Buch“ stand auch bei einer Lücke in einem früheren Monat, bei widersprüchlichen Ständen und bei überschneidenden Fahrten. Jetzt nennt der Eingang den Grund | `testInboxNamesOtherProblems`, Tabelle unten |
| k17 | `VORSTELLUNG.md` an die Store-Texte angeglichen, `ANNAHMEN.md` A6 ergänzt | |

## Alle Zustände des Eingangs
Fest als Test: `testEveryStateOfTheInboxHasItsSentence` (18 Zustände, jeder auch mit offener Fahrt), `testInboxBeforeTheFirstTripOfTheMonth`, `testInboxNamesOtherProblems`.
„Unterschied“ heißt ab 1 km, „ungelesen“: seit der letzten Fahrt nicht abgelesen.

| Zustand | Überschrift | Zeile darunter | Unter dem Monatsbild |
|---|---|---|---|
| Fahrt läuft | Unterwegs seit … | Beim Beenden Tacho und Ziel eintragen | – |
| Offene Fahrt, egal was sonst ist | … Fahrt einordnen | Frist | – |
| Angaben fehlen | Bei … Fahrt fehlen Angaben | – | – |
| Lücke in diesem Monat | Hier fehlen … km | Zwischen zwei Fahrten fehlen Kilometer | – |
| Noch keine Fahrt | Begrüßung | Text zur ersten Fahrt | – |
| Abgelesen, alles passt | **Alles im Buch** | – | **lückenlos im Dezember** |
| Abgelesen, Unterschied in diesem Monat | Alle Fahrten eingeordnet | – | im Dezember, Unterschied zum Tacho |
| Abgelesen, Unterschied im früheren Monat | Alle Fahrten eingeordnet | November: Unterschied zum Tacho … | lückenlos im Dezember |
| Abgelesen, Lücke im früheren Monat | Alle Fahrten eingeordnet | November: … km fehlen | lückenlos im Dezember |
| Ungelesen, sonst alles passend | Alle Fahrten eingeordnet | Ob eine fehlt, zeigt der nächste abgelesene Tachostand | im Dezember |
| Ungelesen mit Unterschied oder früherer Lücke | Alle Fahrten eingeordnet | beide Zeilen | im Dezember, eigener Unterschied dazu |
| Stände widersprechen sich | Alle Fahrten eingeordnet | … Tachostand passt nicht | je nach Monat |
| Fahrten überschneiden sich | Alle Fahrten eingeordnet | … Fahrten überschneiden sich | je nach Monat |

**Gegenprobe:** vier Stellen einzeln zurückgenommen (N5 zwei, k16, Widerspruch), jedes Mal wurden zugehörige Tests rot. Beim Widerspruch blieb die erste Gegenprobe grün; der Fall im früheren Monat ist deshalb als Test ergänzt.
**Alte Tests:** unverändert.

## Entscheidungen
- Der Satz ist kürzer als im Auftrag: „Alle Fahrten eingeordnet“ steht schon in der Überschrift, und „erkannten“ passt nicht auf Fahrten von Hand.
- k16 gilt für jeden früheren Monat, nicht nur den letzten. **Folge:** Ein reiner Messfehler ab 1 km lässt sich nicht wegtippen und bleibt als Zeile stehen; „Alles im Buch“ erscheint dann nicht mehr. Bei Nutzern mit Fahrterkennung kann das der Normalfall werden. Ein „so in Ordnung“ wäre eine neue Funktion und ist nicht gebaut.
- „Keine Angaben offen“ im Bericht hängt nicht am Ablesen, es spricht nur von Angaben. Der Bericht bittet weiter um einen Stand, wenn im Zeitraum keiner abgelesen wurde.

## Bilder
Zusätzlich 37: Eingang ohne Ablesen.

## Offen
- Ergebnis beider Läufe, Fotos einsammeln und ansehen, besonders 33 bis 37.
- k18: Auf der Hilfeseite fehlt die E-Mail-Adresse (Sache des Inhabers).
- Die offenen Punkte aus Lauf 3 und die Grenze aus Lauf 4 gelten weiter.

---

# Nachtrag Lauf 7: Messabweichung geprüft (28.12.2026)

**Stand:** `claude/fahrtenbuch-leitbild`, Commit `ab5aa1fc697118cd6be24be32bd8f26226dbc0db`.
**Prüflauf:** `claude/pruef-wegbuch7`, Commit `25e13e42522bde2369c7462fff12fa64e0c153b5`. CI 52219771111, Fotosatz 52219770799, beide gestartet, Ergebnis offen. Die Läufe 52215826332 und 52215825604 sind abgebrochen; ob ihr App-Bau schon begonnen hatte, ist vor dem Abbruch nicht noch einmal nachgesehen worden.
**Lokal (Linux):** 178 Tests in Berlin, New York und Indien. Rot ist nur `testPdfContainsData`, weil dort kein PDF entsteht. 16 weitere Tests laufen nur auf dem Mac. Nach den Läufen in New York und Indien kamen noch zwei Prüfungen in bestehende Tests, diese liefen nur in Berlin. Die Ansichten sind nur auf Schreibfehler geprüft, seit Lauf 2 hat sie kein Mac übersetzt.

## Änderungen
| Punkt | Änderung | Test |
|---|---|---|
| Bestätigen | Seite „Unterschied zum Tacho“: „Keine Fahrt vergessen, nur Messabweichung“ bei kleinen Unterschieden. Dazu „Fahrt nachtragen“ (nur wenn der Tacho mehr zeigt) und „Stand berichtigen“, über der Grenze nur diese beiden. Weg dorthin vom Eingang („Unterschiede ansehen“) und vom Bericht | Regel: `testOnlySmallDifferencesCanBeChecked`; Knöpfe nur gelesen |
| Nichts umgerechnet | Die Bestätigung ist eine eigene Zeile im Buch. Fahrten, Stände und Summen bleiben | `testEveryStateOfTheInboxAfterChecking`, `testCheckIsNamedInReportAndLogOfAClosedMonth` |
| PDF und CSV | Der Unterschied bleibt stehen, dazu „Geprüft am …: keine Fahrt vergessen, nur Messabweichung (eigene Angabe).“ | CSV und Text geprüft; PDF nutzt denselben Text, nur gelesen |
| Abgeschlossener Monat | Alle früheren Zeilen bleiben gleich, dazu eine Zeile mit Zeitpunkt im Änderungsprotokoll des Monats, in dem der Abschnitt endet | `testCheckIsNamedInReportAndLogOfAClosedMonth` |
| Wegfall | Fahrt geändert, gelöscht oder nachgetragen, Stand berichtigt oder dazwischen abgelesen: Die Bestätigung fällt weg, mit eigener Protokollzeile. Zweck oder Ziel ändern lässt sie stehen | `testCheckFallsAwayWhenTheSectionChanges` (sechs Änderungen) |
| Rückgängig | Als Korrekturzeile, danach erneut möglich | derselbe |
| Sicherung | Mit und ohne Bestätigung einlesbar | `testBackupWithAndWithoutChecks` |

**Gegenprobe:** acht Stellen einzeln zurückgenommen, zu jeder wird ein Test rot. Zwei blieben zuerst grün (Lücke im selben Abschnitt, „lückenlos“ beim Monat selbst); dafür sind Prüfungen ergänzt.
**Alte Tests:** unverändert.

## Die Grenze
Etwa 1 km plus 2 % der gemessenen Strecke seit dem letzten abgelesenen Stand, dazu bis 1 km für das Runden gerechneter Stände, höchstens 10 km.
Das ist enger als der Vorschlag (2 km oder 3 %). Grund: Genau ab dieser Grenze zeigt die App den Unterschied als fehlende Kilometer. Mit 3 % hieße dasselbe Stück zugleich „Hier fehlen … km“ und „nur Messabweichung“.
**Folge:** Zwischen 2 und 3 % sagt der Lückentext weiter, es könne ein Messfehler sein, bestätigen lässt es sich dort aber nicht. Auch 2 km auf 10 km Strecke gelten als Lücke.
**Grenze der Aussage:** Eine vergessene kurze Fahrt kann in der Abweichung stecken. Deshalb steht überall „eigene Angabe“.

## Zustandstabelle, Ergänzung
| Zustand nach dem Bestätigen | Überschrift | Zeile darunter | Unter dem Monatsbild |
|---|---|---|---|
| Abgelesen, alle Unterschiede bestätigt | **Alles im Buch, n Messabweichungen geprüft** | – | im Dezember |
| Abgelesen, dazu eine Lücke im früheren Monat | Alle Fahrten eingeordnet | November: … km fehlen | im Dezember |
| Ungelesen, Unterschiede bestätigt | Alle Fahrten eingeordnet | Ob eine fehlt, zeigt der nächste abgelesene Tachostand | im Dezember |
| Ungelesen, dazu eine Lücke im früheren Monat | Alle Fahrten eingeordnet | beide Zeilen | im Dezember |
| Zurückgenommen oder weggefallen | wie vor dem Bestätigen | wie vorher | wie vorher |

## Entscheidungen
- Gezählt wird im ganzen Buch. Solange irgendwo eine Bestätigung gilt, steht nirgends „lückenlos“, auch nicht bei einem Monat ohne Unterschied.
- Bestätigt wird der Abschnitt zwischen zwei abgelesenen Ständen, nicht der einzelne Unterschied darin.
- Unter der Seite steht: „Ob sie genügt, entscheidet das Finanzamt.“

## Bilder
Zusätzlich 38 (Eingang nach dem Bestätigen) und 39 (Liste mit „Rückgängig“). 35 zeigt die Liste mit dem Knopf.

## Offen
- Ergebnis beider Läufe, Fotos einsammeln und ansehen, besonders 33 bis 39.
- Die offenen Punkte der früheren Läufe gelten weiter.
