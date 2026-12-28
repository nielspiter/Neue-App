# Lichtung (FotoSaldo): Ergebnis Runde 3
App-Zweig `claude/speicher-leitbild`, Commit `a388330cb9ef5cae662b6cb4a7fa01cf63efe40d`. Kern, Proxy und gemeinsame Skripte unverändert. Sicherungen gegen ungewolltes Löschen unverändert.

**Der Stand ist für iOS noch nicht kompiliert.** Unter Linux laufen nur Rechenlogik und Texte, nicht die Ansichten. Alles Sichtbare ist ungesehen, bis die Läufe fertig sind.

| Lauf auf `claude/pruef-lichtung3` (`1264e9f8d`) | Stand bei Übergabe |
|---|---|
| CI 52192180031 | abgebrochen, siehe Nachbesserung unten |
| Fotos 52192178693 (voller Satz, ein Mac) | läuft |

Der Prüfzweig hat den Zusatzschritt „Testzahl belegen“ (Zeilen „Executed“, bestandene und rote Testfälle in der Zusammenfassung des Laufs).

| Punkt | Änderung | Test |
|---|---|---|
| F5/G3 „Original“ | Begrüßung, Duplikate, Durchgang: „ein Bild bleibt“, 8 Sprachen | `testNoTextClaimsToKnowTheOriginal` |
| F1 | eigene Wahl gilt auch nach „Zurücknehmen“ | `testOwnChoiceStaysAfterUndo` |
| F2 | nur eindeutig verstandene Strecke ist sicher, höchstens ein Zug | `GegenbeispieleTests` erweitert |
| F3 | weitere Datumsformen; Garantie und Gültigkeit über Monate oder Jahre nie vorgeschlagen | `testFutureDateIsNeverAnOldScreenshot` erweitert |
| F4 | Verschontes zählt nicht zu „kann weg“ | `testSparedCopyIsNotCounted`, `testSparedTicketIsNotCounted` |
| E1 | leere Bereiche: Satz, 4×2 Bilder, ein Hauptknopf zum größten nicht leeren Bereich, sonst Durchgang | `testEmptyAreaLeadsToAnAreaWithSomethingInIt`, `testEmptyAreaShowsTwoRowsOfPhotos` |
| E2 | Etikett, Unterstrich und graue Fläche weg; feste Farbe je Bereich; gewählter Abschnitt 26, übrige 18; kleines iPhone Vorschau 72 | `testSelectedPartIsTaller…`, `testEveryAreaKeepsItsOwnColor`, `testSmallPhoneGetsTheLowPicture` |
| E3/G2 | Bordkarte als Kurzfassung; Videofeld kann die Seite nicht mehr verbreitern | `testSmallPhoneGetsTheShortBoardingPass`, `testWideTilesDoNotWidenThePage` |
| E4 | Punktlinien weg, zwei Zeilen zu 44, Auswahlkreis 22 | `testOldScreenshotLinesInEveryLanguage` (nur Texte) |
| E5 | kleines iPhone: Fotostreifen weg, Karten 60; kein Pflichttext geändert oder entfernt | `testSmallPhoneLeavesOutOnlyThePictures` (nur Maße) |
| E6 | „6 von 7 weg“, schwarzer Strich zuerst, eine Kopfzeile, „i“ kurz | `testKeptStrokeComesFirstInTheList`, `testInfoIsShortInEveryLanguage` |
| G1 | `TabView` durch eigene Seitenwahl ersetzt, damit keine iOS-Leiste entsteht | **kein eigener Test**, nur an den Fotos zu sehen |
| 8 zu frühe Bilder | Vorhang (`ShotCurtain`), bis die verlangte Ansicht sich meldet; keine feste Wartezeit. Notbremse nach 12 s zeigt, was da ist | `testPhotoWaitsForTheViewItIsAbout` |

**Tests:** 200 Prüfungen im Quelltext (vorher 184), dazu 3 Bedien-Tests. Unter Linux 176 gerechnet; rot nur sechs, die dort an Umgebung und Nachbau scheitern (Bilder, App-Dateien, Zahlenformat), keine der neuen. `testResetLeavesOnlyTheFreeCounter` ist im Nachbau zeitweise rot, schon seit Runde 2. `check_strings.py`: OK.
**Gegenprobe** (Änderung zurückgenommen, Test wird rot): F1, F2, F3, F4, E1, E6 (Striche). Für F5, E2 bis E5, den „i“-Text und die Foto-Auslöser nicht gemacht.

**Entscheidungen**
- Fotos 03c, 06c, 07b, 08c leeren nur noch den gezeigten Bereich (`-shotState areaEmpty`), sonst wäre der Knopf zum nächsten Bereich nie zu sehen. Neu: 21d (alte Screenshots leer).
- Von einem leeren Bereich ersetzt der nächste die Seite; „Zurück“ führt zum Start.
- Liste der Serien: Wochentag kurz („Do., 10. Sept.“), sonst passt „6 von 7 weg“ nicht daneben. VoiceOver liest das volle Datum.
- Hinweise „noch nicht verglichen“ stehen jetzt am Ende von Serien und Duplikaten statt im „i“. Der Satz, warum Ungelesenes zählt, steht am Seitenende.
- Auf Bildschirmfotos sind Übergänge ausgeschaltet; ohne Foto-Startargumente ändert sich nichts.
- Nicht gebaut wie verlangt: Rückgängig-Knopf im Durchgang, Raster beim ersten Durchsehen, Breite bei Zweier-Serien.

**Offen**
- Ergebnis beider Läufe. Besonders ansehen: G1 (keine helle Kapsel), klein-13 (alles ohne Rollen lesbar), klein-02 („Große Videos“ mindestens angeschnitten), klein-01, klein-08, die 8 früher zu frühen Bilder.
- E4: Das erste Bild in 21c beginnt gerechnet bei etwa 266 Punkt, ein Prüfer nannte 230.
- Fotos sind noch nicht auf dem App-Zweig; `STORE.md` nennt weiter die 8 fehlenden.
- Inhaber: Name, Anschrift und E-Mail in `privacy.html` und `support.html`.

**Nicht geprüft:** echtes iPhone, echter Kauf, VoiceOver, neue Texte nicht muttersprachlich gelesen.
**Regel verletzt:** einmal `sed -n` nur zum Lesen benutzt; geändert wurde damit nichts.

# Nachbesserung M1, S1–S4 (28.12.)
App-Zweig `claude/speicher-leitbild`, Commit `872417c3df612c9ccfb37039ffabc3aaa66faa1a`. Ersetzt oben den Stand `a388330cb`. **Für iOS noch nicht kompiliert.**

| Lauf | Stand bei Übergabe |
|---|---|
| CI 52192180031 (`1264e9f8d`, alter Stand) | wartete noch auf einen Mac, abgebrochen |
| CI 52194056041 (`8931f6fb4`, neuer Stand, `claude/pruef-lichtung3`) | angefordert |
| Fotos 52192178693 (voller Satz, alter Stand) | Bau lief schon, läuft zu Ende |
| Fotos 52194058242 (`0a5105680`, neuer Stand, `claude/pruef-lichtung3b`): 03c, 06c, 07b, 08c, 21d und alle, die mit 25 beginnen | angefordert |

Der zweite Prüfzweig war nötig, weil ein neuer Fotolauf auf demselben Zweig den laufenden abbräche. Für 03c, 06c, 07b, 08c, 21d und 25* gelten nur die Bilder aus 52194058242.

| Punkt | Änderung | Test |
|---|---|---|
| M1 | „bleiben“ lässt alles weg, was vorgeschlagen, vorgemerkt, alter Screenshot oder unter „Abgelaufen“ ist. Betrachtet werden nur die 8 neuesten Fotos (leerer Start 12), nichts rückt nach; bei null entfällt der Block samt Satz | `testPhotosThatStayAreNeverProposed` (alle fünf Bereiche, frische Serie, null), `testMissingPhotosAreNotFilledUp` |
| S1 | „Ich“ prüft Erinnerung und Preis bei jedem Wechsel dorthin und jeder Rückkehr in die App | `testReminderIsCheckedOnEveryVisit` (nur die Regel, kein Bedien-Test) |
| S2 | bleibt nur Verschontes, zeigt der Start „Hier ist schon aufgeräumt“, die Zeile zum Bereich bleibt darunter. Abgewähltes sicheres Ticket heißt „1 Bild“ statt „1 zum Prüfen“ | `testOnlySparedCopiesMeansNothingToDo` (nicht die Ticket-Beschriftung) |
| S3 | „Mon.“, „J.“, „expires“, „läuft“, Mitte, Anfang, Jahreszeiten, MHD, Vignette, auch in anderen Sprachen; Gelesenes wird neu gelesen (Fassung 7) | `testFutureDateIsNeverAnOldScreenshot` erweitert, mit Gegenbeispielen |
| S4 | beide Hinweise als zwei kurze Sätze unter „Ich“, „Abo, Datenschutz, Hilfe“, Abschnitt Hilfe | `testHelpTextsInEveryLanguage` |

**Tests:** 204 im Quelltext. Unter Linux 179 gerechnet, dieselben sechs rot wie oben; `testResetLeavesOnlyTheFreeCounter` im Nachbau weiter zeitweise rot (hier 2 von 4 Wiederholungen), im Prüflauf beachten. `check_strings.py`: OK.
**Gegenprobe:** M1, S2 und S3 werden ohne die Änderung rot. Für S1 und S4 nicht gemacht.

**Entscheidungen**
- S4 steht unter Hilfe und nicht im „i“ des Starts: Dort gilt aus E6 höchstens drei Sätze plus Stand. Die Serienliste bleibt unberührt.
- In den Beispieldaten bleibt bei vier der fünf leeren Bereiche eine Reihe mit vier Bildern, bei „Abgelaufen“ zwei. Für das Foto 06c sind die Bilder des geleerten Bereichs auch aus der Mediathek der Beispiele genommen, sonst stünde dort die abgelaufene Bordkarte.
- Der Satz „Deine neuesten Bilder bleiben“ ist unverändert, auch wenn neue Bilder ausgelassen sind.

# Zweite Nachbesserung: wackliger Test, R1–R3 (28.12.)
App-Zweig `claude/speicher-leitbild`, Commit `516a163e3b9e8ee33a8c11714baf75b856e07e89`. Ersetzt den Stand `872417c3d`. **Für iOS noch nicht kompiliert.**

| Lauf | Stand bei Übergabe |
|---|---|
| CI 52194056041 (alter Stand) | App-Bau hatte noch nicht begonnen, abgebrochen |
| CI 52196592183 (`bf3ae223e`, neuer Stand, `claude/pruef-lichtung3`) | angefordert |
| Fotos 52192178693 und 52194058242 | nicht angefasst, beide warten auf einen Mac |

| Punkt | Änderung | Test |
|---|---|---|
| T1 | `LibraryStore` bekommt einen Ordner für alles, was er speichert; die App nutzt weiter ihren Zwischenspeicher. Jeder Test, der einen echten Speicher anlegt, gibt seinen eigenen Ordner mit (`Tests/TestOrdner.swift`). Keine Prüfung entfernt, keine Wartezeit, nichts übersprungen; dazu prüft der Test jetzt vorher, dass die Dateien wirklich da sind | **60-mal hintereinander der ganze Satz: 0-mal rot** (vorher 12 von 20 beim Prüfer) |
| R1 | „mi“ nur noch als „mi-27“; Zimmer, Zimt, „połączenie“, „konieczne“, „lata 30“ (Jahre) und „il a été 28“ sind kein Datum; nicht vor Währung, Prozent, Grad, Zeit, Gewicht, Länge; höchstens zehn Jahre voraus; „Mon“ ohne Punkt nur direkt bei Garantie; „seit 3 Jahren“ (de, en, fr, es, nl) ist keine Zusage | alle Beispiele des Prüfers und 13 weitere aus anderen Sprachen in der Gegenprobe von `testFutureDateIsNeverAnOldScreenshot`, neun künftige Daten zusätzlich geschützt; `testWednesdayTicketIsExpired` |
| R2 | eigener Baustein `ReminderSwitch`: keine Prüfung während des Einschaltens, nach Erfolg steht der Schalter auf „ein“, eine verspätete Prüfung schaltet nichts aus | `testSwitchStaysOnWhileTheReminderIsBeingPlanned`, `testLateCheckDoesNotUndoSwitchingOn` |
| R3 | Namen aller früheren Dateien werden berechnet statt aufgezählt, damit keine mehr fehlt | `testFilesOfEveryEarlierVersionAreRemoved` |

**Tests:** 208 im Quelltext, 183 unter Linux gerechnet, dieselben sechs rot durch den Nachbau. `check_strings.py`: OK.
**Gegenprobe:** R1 (Mittwoch, Einheiten, zehn Jahre, „seit“), R2 und R3 werden ohne die Änderung rot. Für T1 gibt es keinen eigenen Test, der Beleg ist die Wiederholung.

**Entscheidungen**
- Die Eingrenzung gilt für die Wörter aus S3. Ende, Quartal und Kalenderwoche aus F3 bleiben so weit gefasst wie bisher, nur das polnische „koni…“ ist auf „koniec/końca“ begrenzt.
- „do“ und „tot“ (bis) bleiben, obwohl „Do“ auch Donnerstag heißt: „do 12 27“ ist im Polnischen ein echtes Datum. Folge: „Do 12 28“ ohne Punkt wird weiter verschont.
- `ReadingCache.version` 8: Screenshots werden einmal neu gelesen.

**Offen:** CI 52196592183 und beide Fotoläufe; Mitteilungsfrage (R2) am Gerät; Inhaber: Name, Anschrift, E-Mail.

# Dritte Nachbesserung: roter Bedientest, 36-Minuten-Gruppe (28.12.)
App-Zweig `claude/speicher-leitbild`, Commit `166bb0b00967302b2da95152ffe8465251bb585f`. Ersetzt `516a163e3`. **Für iOS noch nicht kompiliert.**
Prüflauf CI **52221216394** (`claude/pruef-lichtung4`, `a411b492f`), läuft bei Übergabe. Keine neuen Fotos, sichtbar ist nichts anders. Der Lauf gibt zusätzlich die acht langsamsten Tests aus.

**1. `marked.open` nicht antippbar**
- Ursache, aus Protokoll und Aufbau geschlossen, noch nicht im Simulator bestätigt: Gefunden wurde der gleichnamige Knopf der verdeckten Startseite. Kein Übergang, drei Versuche über 16 Sekunden scheiterten gleich. Seit G1 bleiben besuchte Hauptseiten unsichtbar stehen; `accessibilityHidden` außen um einen `NavigationStack` erreicht dessen Inhalt offenbar nicht.
- Sehende Nutzer konnten den sichtbaren Knopf antippen, VoiceOver hätte aber Knöpfe der verdeckten Seite vorgelesen. Darum in der App behoben: `Sources/Views/PageShown.swift` nimmt die ganze Navigation einer verdeckten Seite aus den Bedienhilfen (Start, Serien, Ich).
- Tests: `testHiddenPageIsHiddenFromVoiceOver` (neu); der Bedientest verlangt zusätzlich genau einen `marked.open` und keinen Startknopf. Beide laufen nur auf dem Mac, eine Gegenprobe ohne die Änderung gibt es nicht.

**2. 36 Minuten**
- `testDrawnScreenshotsThroughTextRecognition` zeichnet 146 Bilder und liest jedes mit Apples Texterkennung; 2.161 s sind rund 15 s je Bild. Zugeordnet nach Aufbau, Einzelzeiten standen nicht im Protokoll.
- Die Regel ist nicht die Ursache: unter Linux im Mittel 1 ms je Text, höchstens 9 ms; 100 Zeilen 120 ms, 400 Zeilen 645 ms.
- Auf dem Mac jetzt sechs feste Bilder (erwartet rund 90 s, noch nicht gemessen): zwei abgelaufene, zwei klare Tickets, Hin- und Rückfahrt mit Preis, eines mit festem Startwert. **Weniger Abdeckung:** 140 Bilder gehen nicht mehr bei jedem Lauf durch die echte Texterkennung. Alle Sätze werden weiter als Text geprüft; voller Satz mit `TEST_RUNNER_LICHTUNG_ALLE_BILDER=1`.
- Zufallslauf unter Linux (nachgestellte Lesefehler, nicht Apples Erkennung): 136.504 Texte aus 151 Gegenbeispielen, **9 verschiedene Texte falsch „sicher“**, aus zwei Mustern:
  - Strich hinter dem Datum rutscht in die nächste Zeile („18.10.2026“, dann „–“): offenes Ende wird übersehen.
  - „→ Wien nach Graz“ wird als „- Wien nach Graz“ gelesen.
  - Beides **nicht behoben**, weil nicht im Auftrag. Gehört vor einer Freigabe entschieden, „sicher“ darf nie falsch sein.

**Tests:** 209 im Quelltext, 183 unter Linux gerechnet, dieselben sechs rot durch den Nachbau. `check_strings.py`: OK.

**Eigener Fehler:** Gegen 03:57 UTC habe ich mit `pkill -f "lauf.sh"` alle Prozesse dieses Namens beendet statt nur meine. Läufe anderer Helfer mit gleichnamigem Skript können abgebrochen sein.

# Vierte Nachbesserung: falsch gelesene Striche (28.12.)
App-Zweig `claude/speicher-leitbild`, Commit `1d529cacdf765afdbd1f6da1e7241b59e456dd15`. Ersetzt `166bb0b00`. **Für iOS noch nicht kompiliert.**
Prüflauf CI **52262942557** (`claude/pruef-lichtung5`, `83fb503a9`), läuft bei Übergabe. 52221216394 vor dem App-Bau abgebrochen, ohne Ergebnis.

**Änderung (`SureRule`):** Ein Strich gilt nur noch als verstanden zwischen zwei Orten, zwischen Tag und Uhrzeit oder zwischen zwei Uhrzeiten in derselben Zeile. Jeder andere Strich führt zu „zum Prüfen“. Offenes Ende zählt auch in der nächsten Zeile. `ReadingCache.version` 9, damit kein früher gemerktes „sicher“ stehen bleibt.

| Muster | Test | ohne Änderung |
|---|---|---|
| Strich nach dem Datum in der nächsten Zeile | `testOpenEndOnTheNextLineIsNotSure` | rot |
| Pfeil als Strich gelesen, vor oder hinter der Strecke | `testDashOutsideTheRouteIsNotSure` | rot |
| Verstandene Striche bleiben sicher | `testUnderstoodDashesStaySure` | grün, schützt vor zu vielen Nachfragen |

**Zufallsläufe unter Linux (vollständig, nachgestellte Lesefehler, nicht Apples Erkennung), falsch „sicher“:**

| Texte | vorher | nachher |
|---|---|---|
| alter Startwert, dieselben 136.504 | 9 | 0 |
| neuer Startwert, 136.504 | 8 | 0 |

**Neue Nachfragen bei richtigen Texten:**
- 28 unveränderte richtige Tickets: 0 neu.
- 14.000 richtige mit zufälligen Lesefehlern: 0 neu (6.728 „sicher“, vorher und nachher dieselben; der Rest fragte schon vorher nach).
- 107 Texte, in denen ein Strich zwei Angaben trennt („Bordkarte - Flug OS 231“): **98 neu** (vorher 99 „sicher“, jetzt 1). Das ist der Preis der Änderung. Wie oft echte Tickets so aussehen, ist nicht gemessen.

**Grenze:** Wird „Wien ↔ Graz“ als „Wien - Graz“ gelesen, ist das vom normalen Strich zwischen zwei Orten nicht zu unterscheiden und gälte als „sicher“. Der Zufallslauf stellt diesen Lesefehler nicht nach. Ausschließen ließe er sich nur, wenn jede Strecke mit Strich nachfragt.

**Tests:** 212 im Quelltext, 186 unter Linux gerechnet, dieselben sechs rot durch den Nachbau. `check_strings.py`: OK. Ein Zufallslauf wurde wegen Überlastung nach 550 s abgebrochen und vollständig wiederholt; oben stehen nur vollständige Läufe.
**Aufgeräumt:** alter Arbeitsbaum `scratchpad/licht/pruef` entfernt, sein Commit liegt auf GitHub (`claude/pruef-lichtung2`), offene Dateien gab es nicht. `pruef-lichtung5` ebenfalls entfernt.
