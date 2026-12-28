# Lichtung (FotoSaldo): Ergebnis Runde 3
App-Zweig `claude/speicher-leitbild`, Commit `a388330cb9ef5cae662b6cb4a7fa01cf63efe40d`. Kern, Proxy und gemeinsame Skripte unverändert. Sicherungen gegen ungewolltes Löschen unverändert.

**Der Stand ist für iOS noch nicht kompiliert.** Unter Linux laufen nur Rechenlogik und Texte, nicht die Ansichten. Alles Sichtbare ist ungesehen, bis die Läufe fertig sind.

| Lauf auf `claude/pruef-lichtung3` (`1264e9f8d`) | Stand bei Übergabe |
|---|---|
| CI 52192180031 | läuft |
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
