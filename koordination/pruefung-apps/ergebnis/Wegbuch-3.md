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
