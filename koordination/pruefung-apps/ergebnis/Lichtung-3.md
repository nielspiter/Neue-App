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
