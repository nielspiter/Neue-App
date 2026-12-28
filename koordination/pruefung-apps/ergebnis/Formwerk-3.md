# Formwerk, Runde 3 nach der Nachprüfung „Funktion nach Lauf 2“ (R1 bis R5)

- App-Zweig `claude/pruefung-formwerk`: Ausgang `4c64e8e1f7b9fc1173a0064c32ab93cdd0e0e9e7`, neuer Stand `45ae707908bd08c2eeafb48fe9af6d7719b48eed` (gepusht, enthält `fb360026868c97dd4903ba6af50e46ad9ae93b83`; **dieser Stand ist noch nicht für das iPhone übersetzt**).
- Prüfzweig `claude/pruef-formwerk3` (`d7bbc7ad40dd10e009f593a558e44322bd61b3cd`): Prüflauf **52268611554**, voller Fotosatz **52268632686**. Bei der Übergabe: „Übersetzungen und Proxy“ fertig ohne Fehler, App-Bau, App-Tests und Fotos warten noch auf einen Mac.
- Fotolauf 52221363086 abgebrochen, der App-Bau hatte nicht begonnen.
- Kern, gemeinsame Skripte und Proxy nicht geändert. Fund 24 (`81a980115`) und die Cache-Commits nicht übernommen. Prüf-Arbeitsbaum entfernt.

## Mängel
| Nr. | Jetzt | Test |
| --- | --- | --- |
| R1 | Über 7 % an den Schultern zählt nur, wenn der Unterschied nach und nach gewachsen ist und drei Fotos ihn zeigen. Ist er mit einem Sprung da, stand das ältere Foto schräg und dient nicht als Startbild. | `testCrookedFirstPhotoNeverShowsGrowth`, `testCrookedStartAndRealGrowthWithNoise`, `testBigChangeCountsOnceItGrewAndThreePhotosShowIt` |
| R2 | Knopf „Ohne dieses Foto auswerten“ bei Seite und Rücken. Rücken ohne Ohren: alles vom oberen Bildrand bis zum Hals, volle Breite; nur wenn der ganze Körper im Bild ist, Hals und beide Schultern sicher sind, die linke Schulter links steht und kein Punkt im Gesicht gefunden wird. Eigener Rat für Seite, Rücken, schiefen Kopf, verdeckte Knöchel. | `testBackWithLongHairIsCoveredDownToTheNeck`, `testBackWithoutEarsStaysStrict`, `testAdviceFitsThePhoto`; der Knopf selbst ist nur gelesen |
| R3 | Wer keine Auswertung bekommt, sieht auf der Bezahlseite keinen Preis, sondern den Grund, was gratis geht und „Käufe wiederherstellen“. Die Zeile unter „Ich“ entfällt, ein laufendes Abo bleibt dort sichtbar. | `testNothingIsSoldToPeopleWithoutAnalysis`; die Seite selbst über neue Fotos |
| R4 | Beim Teilen zweier Fotos ist „Kopf verdecken“ vorab an. Aus: „Auf dem geteilten Bild ist dein Gesicht zu sehen.“ Nicht sicher verdeckbar: kein Bild, bis man den Schalter selbst ausschaltet. | nur Fotos, kein eigener Test |
| R5 | Maß für den Kopf nie unter 9 % der Körperhöhe. Zusätzlich liegt der Bereich vom Scheitel bis unter das Kinn immer unter der Fläche, denn 9 % allein reichten bei Streuung nicht. Mehr Platz oben für einen Dutt. Vorschau nennt Tätowierung und Hintergrund. | `testNeckTooHighFromTheSideStillCoversTheHead` |
| Rand-Test | `testFaceIsCoveredWithMargin` prüft wieder ein Gesicht am Bildrand. | er selbst |

**Kein Weg sendet ohne Prüfung:** Auch „Ohne dieses Foto auswerten“ läuft wieder durch Verdecken, zweite Gesichtssuche und Vorschau.

## Roter Test aus Prüflauf 52221363522 (`testLockNeedsProofBothWays`, 618 s)
Kein Fehler der Sperre: Sie blieb zu. Im Test landete die ersetzte Antwort bei der falschen der beiden Angaben, deshalb fragte er das echte Gerät und wartete. `fb360026868c97dd4903ba6af50e46ad9ae93b83` gibt beiden Fragen einen eigenen Typ mit Namen (`LockCheck`). Unverändert geprüft: gesperrt ohne Nachweis, wieder gesperrt nach Neustart. Neu: ohne iPhone-Code bleibt es zu, ohne das Gerät zu fragen (`testLockWithoutAPasscodeStaysShutAndNeverWaits`). Auf dem Mac ist das erst mit 52268611554 belegt.

## Gerechnet (Linux, nachgestellte Körper, keine echten Fotos)
Körper gleich, Startfoto gedreht, danach sechs gerade, je 100 Reihen. „Zwischendurch“ heißt: irgendwann in der Reihe stand eine falsche Meldung.

| Startfoto | letztes Foto falsch, sorgfältig / locker | zwischendurch falsch |
| --- | --- | --- |
| 15 Grad | 5 / 2 % | 17 / 13 % |
| 20 Grad | 2 / 6 % | 54 / 36 % |
| 25 Grad | 5 / 8 % | 33 / 33 % |
| 30 Grad | **0 / 2 %** (Ziel höchstens 5) | 4 / 6 % |
| 35 Grad | 0 / 7 % | 0 / 12 % |
| zwei schräge, 25 Grad | 6 / 10 % | 29 / 37 % |
| zwei schräge, 30 Grad | 5 / 5 % | 8 / 12 % |

- **Schwäche:** Bei 20 bis 25 Grad bleibt der falsche Zuwachs unter oder nahe 7 %. Er kann bei den ersten Fotos erscheinen und verschwindet meist, sobald genug Fotos da sind.
- Echte +12 % in einem Jahr: im Mittel **+10,2 / +9,5 %** gezeigt (Ziel mindestens +9), beim letzten Foto in 100 / 81 % der Reihen. +12 % in 12 Wochen, sorgfältig: 79 %.
- Körper gleich, alles gerade: letztes Foto falsch 0 / 1 % (7 Fotos), 0 / 4 % (27 Fotos).
- Kopf von der Seite, Hals 4 % zu hoch, je 4000 Fälle mit Streuung: Mit der 9-%-Regel allein blieb in 0,5 bis 7,6 % der gesendeten Fälle etwas frei, mit der Kinn-Regel in 0. Rücken ohne Ohren: 0. Preis: Bei vorgeschobenem Kopf werden 27 bis 38 % der Seitenfotos abgelehnt, mit passendem Rat und dem neuen Knopf.

## Was geprüft ist und was nicht
- **Unter Linux übersetzt und ausgeführt:** Rechenteil mit 78 Tests, 0 Fehler; der Rand-Test zusätzlich einzeln. Gegenprobe: 11 Regeln einzeln ausgeschaltet, jedes Mal scheitert ein Test. Für zwei davon (Halstiefe, Kinn) fehlte er zuerst und ist ergänzt.
- Langsamster eigener Test dort 5,5 s, ohne Optimierung und bei stark belastetem Rechner.
- **Ausgeführt:** 169 Proxy-Tests und `check_strings.py`, ohne Fehler.
- **Nur auf Schreibfehler geprüft:** Ansichten, `FaceCover`, der Rest von `PrivacyTests`. Ein Übersetzungsfehler ist dort möglich.

## Geänderte vorhandene Tests
- `testBigChangeCountsOnceThreePhotosShowIt` heißt jetzt `…ItGrewAndThreePhotosShowIt`: Er verlangte, dass +12 % sofort nach dem Startfoto gelten. Genau das ist R1.
- `testNothingIsSentWithoutAHead`: neue Schreibweise, prüft jetzt vorn, Seite und Rücken.
- `testFaceIsCoveredWithMargin`: vergleicht die vier Kanten einzeln statt mit `contains`, das unter Linux an einer Rundungsstelle scheiterte. Gleich streng.
- Mein neuer Streuungstest rechnete zuerst mit 1,5 % und fand echten Zuwachs in 159 statt 180 von 200 Reihen. Er rechnet jetzt mit 1,2 % (sorgfältige Aufnahme); die lockere steht oben in der Tabelle.

## Eigene Entscheidungen
- Das weggelassene Foto wird nicht gesendet, aber auf dem iPhone mit gespeichert. Die KI erfährt, welche Fotos da sind.
- Im Zweifel gilt ein Unterschied als Sprung: lieber einen echten Zuwachs später zeigen als einen falschen.
- „Premium“ in den weiteren Einstellungen kommt aus dem Kern und lässt sich aus der App nicht ausblenden. Der Knopf führt bei Betroffenen auf die Seite ohne Angebot.
- Datenschutzseite (Teilen, einzelnes Foto) und `APP.md` angepasst.

## Fotoliste
Neu: Bezahlseite bei Schwangerschaft, „Ich“ bei Schwangerschaft, Bezahlseite bei niedrigem Gewicht mit größter Schrift. Die Vergleichsfotos zeigen jetzt den Schalter.

## Offen
- **Am echten iPhone:** wie sicher Apples Erkennung Hals, Schultern und Ohren findet, vor allem von hinten mit langen Haaren. Die Schwellen sind gesetzt, nicht gemessen.
- N6 (Alterserkennung ohne Gesicht) weiter ungelöst.
- Vor dem Hochladen zu veröffentlichen: Rezept `physique`, `docs/formwerk/privacy.html`, `support.html`.
