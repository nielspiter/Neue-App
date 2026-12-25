# Bauplan gegenüber heutigem Code (`Apps/Wortlaut/Sources`, Stand c668b634), nach Wirkung
Maße in pt bei 393 Breite, Seitenrand 20. Einzelheiten in `entwurf.html`, Bildnummern aus `bilder/`.

1. **`Views/PlusView.swift`, normale Schrift (07, 14)**
   - Kreuz 44 rechts neben die Überschrift (`closeButton` heute in eigener Zeile darüber). Titel 34/40.
   - Beispiel: 26 unter dem Titel; Streifen Spur 14 ohne Fähnchen; Faden endet im leeren Kästchen (28, Radius 8), Text 25/32, darunter „Beispiel aus einem Arzttermin“ 15 grau. `ThreadCaption` „Zu erledigen“ entfällt.
   - `features`, `featureRows`, `summaryNeeds` werden eine Liste, linksbündig, je Eintrag 12 Abstand: Titel Gantari 18/23 halbfett, darunter 15/20 grau. Einträge: „Aufgaben und Kernpunkte“ / „mit Apple Intelligence, ab iOS 26“ · „Unbegrenzt Gespräche und Ordner“ / „statt 3 Gespräche je Woche und 2 Ordner“ · „Auch als PDF und Untertitel teilen“.
   - Fassung ohne Apple Intelligence (`canSummarize == false`): heutiger Titel und Satz mit Faden bleiben, der erste Eintrag entfällt, `plus.f.noSummary` steht als letzte Zeile.
   - `TrialLine`: Höhe 7, Gratis-Tage `voice3`, je Tag 38 + Lücke 2 (Anteil `free` = 280/353 statt 0,74), Rest `ink`. **Alle drei Beschriftungen beginnen links an ihrem Feld**: Tag 0, 5, 7 → `TrialLabels.middle` = Feldanfang `free * reminderDay / days`, nicht Mitte. 13/17: „Heute/gratis“, „22. Dez./Erinnerung“, „24. Dez./Abbuchung“. Reichen 8 Abstand in einer Sprache nicht, fällt die mittlere Beschriftung weg und die Erinnerung steht im Kleingedruckten.
   - Unter dem Knopf neu, **immer**, 15/20 medium `ink`, zentriert, 9 Abstand, darf umbrechen: Betrag und Tag (Texte unten). Erst danach das Kleingedruckte 13/18 grau. Gilt auch ohne Zeitstrahl (monatlich, Gratis-Zeit schon verbraucht).
   - Erinnerung: `.sure` nur im Zeitstrahl; `.ifAllowed` ohne mittlere Beschriftung, dafür `plus.reminder.ask` vorn im Kleingedruckten; `.none` gar nicht. Wie heute, nur an neuer Stelle.
   - Karten bleiben. Bei Monatlich bleibt der Platz des Zeitstrahls frei, damit nichts springt (wie heute). Reihenfolge unten: Zeitstrahl, 14, Karten, 14, Knopf 56, 9, Betrag, 3, Kleingedrucktes, 9, Links 12; Unterkante 30.
   - Kleine Geräte: `ViewThatFits` wie heute, zuerst entfällt das Beispiel; Leistungen und Betrag nie.
2. **`PlusView`, Bedienungshilfen-Größen (11 bis 13)**
   - Reihenfolge: Titel, Leistungen, „Preis wählen“, Jahreskarte, Monatskarte, drei Tage untereinander, Kleingedrucktes, Links. Heute stehen `summaryNeeds` und `planList` vor `featureRows`.
   - Größte Stufe: Titel 56/62, Leistungen, Tarif, Preis und Tag 53/60, Nebentext 49/57. Dafür `.pageText()`, `.keepsWordsWhole()`, `.quietText()` auf dieser Seite nicht anwenden; Trennstellen mit weichem Trennstrich in den Texten („wieder·herstellen“, „Daten·schutz“).
   - Kopf mit Kreuz fest, 52 unter der Statusleiste, Linie erst beim Rollen. Karten Radius 24, Innenabstand 18, Haken 44.
   - Fest unten, 188 hoch: Knopf 62 (Schrift 31), 10 Abstand, zwei Zeilen 27/33: „ab 24. Dezember“ / „29,99 € pro Jahr“. Monatlich: „heute 4,99 €,“ / „danach jeden Monat“. Dieser Fuß ist auf `accessibility1` begrenzt; dieselben Angaben stehen ungebremst in der Seite.
3. **`Views/ConversationBand.swift`, eine Reihe je Stimme (02, 08)**
   - Reihen = vorhandene Stimmen in der Folge `.first`, `.third`, `.me`; Lücke 2. `height` und `laneTop` rechnen mit der Zahl der Reihen statt fest zwei. Ohne „Ich“ (Vorlesung) liegt `.third` in der zweiten Reihe. `.unknown` bleibt auf der Mittellinie.
   - `separatesOthers` entfällt, `.third` ist überall `voiceThird` (0xC76BD4, dunkel 0x9B4FA8, beide vorhanden). Ab vier Personen teilen sich weitere wie heute `.third`.
   - Große Streifen: Spur 14 bei bis zu zwei Reihen (Höhe 30), Spur 9 bei drei (Höhe 31). Miniatur: Spur 5, also 12 oder 19.
   - Vorlesen: Zeile nennt „3 Stimmen“, wenn es mehr als zwei sind.
4. **`ConversationRow` (in `ConversationBand.swift`)**: Zeile 71: Linie, 12, Name 18/23 und rechts „Gestern, 14:15“ 15 grau; 6; Feld 19 hoch mit Miniatur (Breite 282, senkrecht mittig, ohne Fähnchen) und rechts „81 Min.“; 11. Nachbarn derselben Stimme unter 9 Breite verschmelzen, Mindestbreite 4.
   Neuestes Gespräch (`ConversationHeading` 23): Zeit rechts auf der Namenszeile, darunter `BandLegend` links und Minuten rechts (15).
5. **`Views/SpeakerPicker.swift` (06)**
   - Blatt 702 hoch (`.height(702)` statt 640, `.large` bleibt), Rand 36. Titel 28, „Fertig“ 18, darunter „5 von 33 Absätzen benannt“; Pfeile oben, Vorschau „Danach“ und Uhrzeit entfallen.
   - Streifen Spur 14. **Kein Ring:** Das Stück des gefragten Absatzes wird `muted`, der Faden (`muted`) beginnt an seiner Unterkante. `ThreadCanvas` braucht dafür einen Schalter `showsRing = false`; `parts(of:without:)` dann nicht anwenden.
   - Satz 32/41 ohne Anführungszeichen, darunter 22 „Anhören“ (48 hoch).
   - Unten: zwei Namenstasten 76 hoch, Radius 22, Abstand 12. Darunter 12 die Taste „Ab hier abwechselnd“ (60 hoch, volle Breite, zweite Zeile „Ich, Dr. Brandt, Ich …“). Sie erscheint nach denselben Regeln wie heute `alternation`; an derselben Stelle steht sonst `offer`.
   - Darunter 10 eine Zeile 48 hoch, 17 halbfett `ink`: „Zurück“ (`back()`, nimmt den letzten Namen zurück und springt dorthin; blass 0,25, wenn nichts zurückgeht), „Neuer Name“, „Überspringen“ (`skip()`). `undoRow` nach „abwechselnd“ bleibt an der Stelle der Taste. Passt die Zeile nicht in eine Breite, rückt „Neuer Name“ darüber.
   - Drei und mehr Personen: Namen als `ChipLayout` wie heute. „Name entfernen“ kommt ins Menü beim Gedrückthalten der gewählten Taste und als VoiceOver-Aktion. Wischhinweis: 13 grau unter dem Streifen, nur bis zum ersten Wischen (nicht gezeichnet).
6. **`Views/RecordView.swift`, `Views/RecordingTrack.swift` (03)**
   - Neue Palette-Farbe `recording` = Werte von `danger` (0xD92D20, dunkel 0xFF6B5E). Rot sind nur der Punkt an „Nimmt auf“ (13), der Schreibpunkt (11) und sein Hof. Faden `muted` statt `brick`; pausiert wie heute grau.
   - Ist `elapsed > window`, blendet die Spur auf den linken 48 in `paper` aus.
   - „Nimmt auf“ 23 halbfett nach oben, Zeit darunter, dann „Alle sind einverstanden“ mit Haken. Unbestätigt bleibt „Sind alle einverstanden?“ ohne Haken. Ältere Sätze 18/24. Einverständnis-Blatt unverändert.
7. **`Views/TranscriptView.swift`, Zusammenfassung (05)**
   - `playerCard` nur bei „Abschrift“ und „Markiert“; Tipp auf eine Zeit wechselt wie bisher in die Abschrift.
   - `summaryLead`: Überschrift „Zu erledigen“ 20/25, 32 darunter der Streifen (mit Fähnchen); Kästchen 28 links am Fadenende, Aufgabe 28/36, darunter „Dr. Brandt, 06:06“ 15 grau.
   - `taskRow`: Kästchen links (Einzug 22, Abstand 14), `alignment: .top`, Kästchen 3 höher als der Text, also Mitte auf der ersten Zeile. „Besprochen“: Text bis 14 vor die Zeit, Zeiten grau.
8. **`Views/SoundThread.swift`**: `ThreadPath.path` bekommt ein zweites Ende: Bogen 12 nach rechts in die Mitte des Kästchens (x 22). Für 1 und 7.
9. **`BandLegend` statt `BandWho.text`** (02, 04, 09): Marke 16×9, Name 15 grau, ohne Versatz; in der Abschrift unter den Reitern. Der Satz beim allerersten Gespräch entfällt.
10. **`Views/ConversationsView.swift`, Bedienungshilfen-Größen (09, 10)**: Titel 60/66; Name 53/60; Streifen mit Fähnchen; Satz 53/60 am Faden, ungekürzt, ohne Kopfzeile „Dr. Brandt markiert“; danach Farben untereinander (Marke 34×20, Text 49/57), Tag und Uhrzeit, Minuten. Weitere Gespräche ohne Streifen. Knopf 62 hoch, Schrift 29. Obergrenzen `pageText`, `bigTitle`, `quietText`, `keepsWordsWhole` hier aufheben; `BandLegend` ebenso. „Eltern·gespräch“ stammt vom Nutzer, daher Silbentrennung des Systems einschalten.
11. **`Views/WelcomeView.swift` (01)**: Erklärung zu den Namen an den Fuß, über „Ton und Text bleiben …“; Spur 30.

## Texte (de / en; es, fr, it, nl, pl, pt ergänzen)
| Schlüssel | de | en |
|---|---|---|
| `plus.f.tasks` neu | Aufgaben und Kernpunkte | Tasks and key points |
| `plus.f.needs` | mit Apple Intelligence, ab iOS 26 | with Apple Intelligence, iOS 26 or later |
| `plus.f.unlimited` neu | Unbegrenzt Gespräche und Ordner | Unlimited conversations and folders |
| `plus.f.instead` neu | statt %1$d Gespräche je Woche und %2$d Ordner | instead of %1$d conversations a week and %2$d folders |
| `plus.f.files` | Auch als PDF und Untertitel teilen | Share as PDF and subtitles too |
| `plus.sample` | Beispiel aus einem Arzttermin | Example from a doctor’s visit |
| `plus.line.charge` neu | Abbuchung | Charge |
| `plus.line.firstCharge` neu | erste Abbuchung %@ | first charge %@ |
| `plus.due.trial` neu | Heute gratis, ab %1$@ %2$@ | Free today, then %2$@ from %1$@ |
| `plus.due.trial.short` neu (Fuß große Schrift) | ab %1$@\n%2$@ | from %1$@\n%2$@ |
| `plus.due.yearly` neu (ohne Gratis-Tage) | Heute %@, danach jedes Jahr | %@ today, then every year |
| `plus.due.monthly` neu | Heute %@, danach jeden Monat | %@ today, then every month |
| `plus.renews.yearly.trial` neu | Verlängert sich jährlich. Kündbar bei Apple bis 24 Stunden vor der Abbuchung. | Renews yearly. Cancel with Apple up to 24 hours before the charge. |
| `plus.renews.yearly` / `.monthly` neu | Verlängert sich jährlich / monatlich. Kündbar bei Apple bis 24 Stunden vor der nächsten Abbuchung. | Renews yearly / monthly. Cancel with Apple up to 24 hours before the next charge. |
| `plus.choose` neu | Preis wählen | Choose a price |
| `speaker.listen` neu | Anhören | Listen |
| `welcome.names` neu | Wer gesprochen hat, tragen Sie danach ein. | You add who spoke afterwards. |
| `band.voices` neu (Vorlesen) | %d Stimmen | %d voices |
In `plus.due.trial` ist %2$@ der ganze Preis mit Zeitraum (`plus.perYear` oder `plus.perMonth`), der Tag „24. Dezember“ ohne Jahr. „Zurück“ = vorhandenes `q.back`.
Entfallen: `plus.f.week`, `plus.f.count`, `plus.f.summary`, `plus.fine`, `plus.fine.trial`, `plus.fine.trial.monthly`, `band.who`, `band.who.others`, `home.strip.names`, `home.strip.unnamed`, `speaker.next` (vor dem Löschen Fundstellen prüfen).
Tests anpassen: `Tests/SafetyTests.swift` (um Zeile 441 bis 455) und `Tests/TitleTests.swift` (um 102) prüfen `PlusPlan.finePrint`; Betrag und Tag müssen danach in der neuen Zeile nachgewiesen werden.
Unabhängig vom Entwurf aus geraet5 zu prüfen: Sprung in der Abschrift (`show`, Kopfhöhe), „3 Stellen in 1 Gesprächen“, Ring über einer Lücke.

## Nachtrag nach den zwei Prüfern (Schritt 0, gilt vor dem Text oben)
- 04: Alle Absätze eine Größe (Gantari 20/28); beim Abspielen treten die anderen grau zurück.
- 05: Streifen über der Überschrift „Zu erledigen“; Fußzeile bittet um den Vergleich mit der Abschrift.
- 06: Ring bleibt, Blatt 650 (`.height(620)` und der sichere Bereich unten), Abschrift gedimmt dahinter. „Später weiter“ und „Weiß ich nicht“ statt „Fertig“ und „Überspringen“; „Fertig“ erst, wenn nichts offen ist.
- 07/14: Links 44 über dem Home-Strich, zwei Leistungen (PDF und Untertitel in der zweiten). 14 hat einen eigenen Zeitstrahl (heute und nächste Abbuchung) statt einer Lücke.
- 09/10: Zeit, Dauer und Name vor dem Satz, Legende entfällt. 11: Beispiel nach den Leistungen, Kästchen über dem Text.
- Code: statt weicher Trennstriche und Silbentrennung macht `FitText` ein zu langes Wort etwas kleiner. `band.voices` entfällt, VoiceOver liest die Namen. `welcome.names` heißt weiter `q.welcome.names`.
