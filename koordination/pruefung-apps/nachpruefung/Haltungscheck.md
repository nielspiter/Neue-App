# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext gelesen; Einheiten, Steigerung, Rekorde, Wochen, Serien, Statistik, Sicherung und die Regeln der Video-Prüfung unter Linux mit dem Quelltext der App nachgerechnet (Speicher, Mitteilungen und Texte dabei durch Platzhalter ersetzt). Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf | `a1fb45748` (22.12.) | Lauf 51164520176: App-Bau und Tests grün, Kern-Tests übersprungen; 116 Tests im Quelltext |
| Letzter Stand mit grünen Tests laut Commit-Text | `5f713b488` (26.12., 02:04) | „200 Tests grün“, kein Lauf dazu bei GitHub |
| Heute | `0bbd62894` (26.12., 07:55) | drei Commits später, alle „ungetestet“, kein Lauf dazu; 199 Tests im Quelltext gezählt |

Der letzte Fotolauf (51180300165, 22.12.) ist rot. Pfade ohne Ordner liegen unter `Apps/Haltungscheck/Sources/`, `Sources/Log/` oder deren `Views/`. „alt“ = `a1fb45748`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren, Rekorde, Serien und Sicherung rechnen richtig. Es gibt fünf mittlere Mängel (N1 bis N5). N4 kam durch den Umbau, N1 bis N3 und N5 waren schon vorher da. Der heutige Stand ist ungetestet.

## 1. Funktionen vorher und heute

| Funktion | Heute | Ergebnis, Beleg |
|---|---|---|
| Training frei oder aus Routine, Sätze, Haken, Aufwärm- und Dropsätze, Supersatz, Tauschen, Verschieben, Notiz, RPE | da | bestanden, WorkoutSession; Fehler N2, Reste K3, K4 |
| Letztes Mal, „Steigern?“ mit Grund | da, der Vorschlag liegt jetzt sofort auf der Stange | N4 |
| kg und lb | da | bestanden: 4000 Werte in lb hin und zurück und 2000 Steigerungen um 5 lb ohne Abweichung; Rest K1 |
| Rekorde im Abschluss, im Verlauf und auf der Übungs-Seite | da, eine Regel für alle | bestanden: 5413 zufällige Trainings, Abschluss = Verlauf = eigene Rechnung |
| Wochen-Serie, Wochensummen, Wochentage | da | bestanden: 600 Verläufe, 8 Zeitzonen mit Zeitumstellung, Wochenbeginn So/Mo/Sa, 0 Abweichungen; Rest K2 |
| Statistik nach Zeitraum | da | N1 |
| Vergessenes Beenden, Training über Mitternacht | da | bestanden, WorkoutSession:26-35; zählt zum Tag des Beginns |
| Verlauf bearbeiten und löschen, eigene Übung löschen, alles löschen | da; gelöschte Übungen behalten im Verlauf ihren Namen | bestanden, HistoryScreen:527-531, LiftsScreen `remove`, ProfileScreen `deleteAll` |
| Sicherung und Einlesen, CSV | da | bestanden: 200 Trainings, Routine, eigene Übung, 30 Maße gleich zurück, zweites Einlesen legt nichts doppelt an. Was fehlt (Technik-Aufnahmen, Einstellungen), steht auf der Seite |
| Scheibenrechner | da, aber ohne 25-kg-Scheibe (alt 25/20/15 …) | klein, K8 |
| Technik-Prüfung per Video | da | N3, Reste K5, K6 |
| Apple Health | nicht eingebaut, nirgends versprochen | entfällt |

**Aussagen zur Haltung:** keine Diagnose gefunden. Winkel stehen auf 5 Grad gerundet da, „aus dem Video geschätzt“ und die Grenze (runder Rücken, einknickende Knie) stehen auf der ersten Seite des Berichts. „Keine medizinische Beratung. Bei Schmerzen sofort aufhören.“ steht im Video-Bericht (VideoReportView:260), auf der Übungs-Seite und beim Plan; wer im Fragebogen Schmerzen angibt, bekommt einen eigenen Hinweis (DiaryPlanView:57).

**Bau ohne KI-Adresse: bestanden.** Version 1.0 hat keine Foto-Prüfung. Der Kern bekommt weder Adresse noch Beispiel-Ergebnis (Recipe:80-88). Das Video läuft nur über die Erkennung auf dem iPhone, es gibt keinen Gratis-Zähler. Datenblatt (`APP.md`) passt dazu: nichts verlässt das Gerät.

**Weiter geprüft:** 8 Sprachen, `check_strings.py` „Übersetzungen OK“. Kamera-Hinweis in allen 8 Sprachen. Erinnerung vor Testende zwei Tage vorher (SetPaywall:403, Reminders:90). Einmal-Mitteilungen mit Sekunden (Reminders:72).

## 2. Neue Mängel

### N1, mittel: „Alles“ in der Statistik lässt die erste Woche weg (war alt auch so)
- **Ablauf:** Erstes Training am Sonntag, 25.10. (1440 kg), heute Montag, 28.12. (520 kg). Statistik auf „Alles“: 520 statt 1960 kg „seit dem ersten Training“. Auf „Ich“ steht die richtige Summe, die Seiten widersprechen sich.
- **Häufigkeit:** Sobald das Tagebuch älter als vier Wochen ist, an rund der Hälfte der Tage (nachgerechnet 1456 von 2548 Fällen, wenn abends begonnen und mittags nachgesehen wird). Betrifft Gewicht, Dauer, Wiederholungen und Trainings.
- **Ursache:** Die Zahl der Wochen kommt aus Tagen geteilt durch sieben (StatsScreen:22-23), gezählt werden aber Kalenderwochen (LogMath `weeklyMetric`).
- **Lösung:** Kalenderwochen vom Wochenbeginn des ersten Trainings bis zur laufenden Woche zählen, plus eins.
- **Test:** das Beispiel oben; Summe von „Alles“ = Summe aller Trainings, für jeden Wochentag als Beginn und als heute.

### N2, mittel: Beim ersten Mal gilt das Gewicht nur für den ersten Satz (war alt auch so)
- **Ablauf:** Einsteiger-Plan starten, bei der Kniebeuge im ersten Satz 60 kg einstellen, „Satz eintragen“. Satz 2 und 3 stehen wieder bei 0 kg, der Knopf ist trotzdem frei, weil die Wiederholungen aus dem Plan kommen. Nachgerechnet: gespeichert werden 60 kg, ohne Gewicht, ohne Gewicht; 480 statt 1440 kg, und beim nächsten Mal gibt es keinen Vorschlag zum Steigern.
- **Häufigkeit:** jede Übung mit Gewicht beim ersten Mal, also im ersten Training jeder neuen Person. Der Hinweis „Nach jedem Satz tippst du einmal“ (`train.first.hint`) führt genau dorthin. Die 0 ist sichtbar und später änderbar, deshalb nicht schwer.
- Ebenso: Wer im ersten Satz von 60 auf 70 kg geht, hat in Satz 2 und 3 wieder 60.
- **Ursache:** Leere Sätze werden nur aus dem letzten Training gefüllt (SetControls:44-51, WorkoutSession:139-160).
- **Lösung:** Ändert jemand das Gewicht eines Arbeitssatzes, die folgenden offenen Arbeitssätze mitnehmen, die noch leer sind oder den alten Wert haben (keine Dropsätze). Ist bei einer Übung mit Gewicht noch nichts eingestellt, einmal nachfragen.
- **Test:** Routine ohne Verlauf, 60 kg nur in Satz 1, drei Haken: dreimal 60 kg, 1440 kg.

### N3, mittel: Die Video-Prüfung bewertet auch das Aufstehen und den Weg zum iPhone (war alt auch so)
- **Ablauf A:** Sauberer Unterarmstütz, am Ende über die Knie aufstehen. Schon wenige Bilder davon genügen: „Körper gerader halten“, 122 statt mindestens 165 Grad. Ohne das Aufstehen: keine Abweichung. Liegestütz ebenso.
- **Ablauf B:** Kniebeugen bis 115 Grad (zu wenig tief, Ziel bis 100). Danach in die Hocke zum iPhone: Das Ergebnis heißt „Tiefe passt“, keine Abweichung, und aus drei Wiederholungen wird eine.
- **Häufigkeit:** Videos aus Fotos beginnen und enden oft so, ebenso Aufnahmen, die man mit „Stopp“ beendet. Beim Selbstauslöser seltener, weil er nach 12 Sekunden selbst stoppt. Nachgerechnet mit angenommenen Körperpunkten; wie oft es wirklich geschieht, zeigen nur echte Videos. Das Standbild steht im Bericht; beim Liegestütz stammt die Abweichung aber aus einem anderen, nicht gezeigten Bild.
- **Ursache:** Es zählt das äußerste Bild des ganzen Videos (Video `keyIndex`, `findings` ab Zeile 105), ohne Anfang und Ende abzutrennen und ohne einzelne Ausreißer zu übergehen.
- **Lösung:** Nur den Teil auswerten, in dem die Haltung zur Übung passt (Unterarmstütz und Liegestütz: Körper liegt waagrecht; Kniebeuge: gezählte Wiederholungen mit Rückkehr in den Stand). Ein Wert zählt erst, wenn er mehrere Bilder hintereinander gilt. Dazu ein Satz: „Ausgewertet werden die ersten 20 Sekunden.“
- **Test:** beide Abläufe; Ergebnis mit und ohne Aufstehen gleich. `testSaggingPlankFoundAnywhereInVideo` legt heute fest, dass ein einziges Bild genügt, und muss mit angepasst werden.

### N4, mittel: Mehr Gewicht liegt ungefragt auf der Stange, auch nach Monaten Pause (durch den Umbau entstanden)
- **Ablauf:** Letztes Training vor 120 Tagen, 3 × 8 mit 100 kg, Gefühl „sehr schwer“, jeder Satz RPE 10. Heute starten: alle Sätze stehen auf 105 kg. Nachgerechnet. Dasselbe bei jemandem, der im Fragebogen Schmerzen bei Bewegung angegeben hat.
- **Häufigkeit:** Pausen durch Urlaub, Krankheit oder Verletzung kommen bei fast jedem vor. Milderung: „Bei 100 kg bleiben“ steht daneben, ein Tipp genügt.
- **Ursache:** Alt war es ein Angebot zum Antippen. Heute übernimmt NextUp:64-70 es beim Start selbst. Die Regel (LogMath `advice`) kennt weder Datum noch Gefühl, RPE 10 oder die Schmerz-Antwort.
- **Lösung:** Nur vorbelegen, wenn das letzte Mal höchstens etwa zwei bis drei Wochen her ist, kein Satz RPE 10 hatte und keine Schmerzen angegeben sind. Sonst das alte Gewicht zeigen, nach langer Pause mit dem Satz „Länger nicht trainiert, fang leichter an“; Steigern bleibt ein Angebot.
- **Test:** 3 Tage → 105, 120 Tage → 100 kg; RPE 10 → 100; Schmerz-Antwort → 100. Startseite und Training zeigen dasselbe.

### N5, mittel: In der Datenschutz-Datei fehlt der Grund C617.1 (war alt auch so)
- `Resources/PrivacyInfo.xcprivacy` nennt nur CA92.1. Der mitgelieferte Kern liest Änderungszeiten von Dateien (ResultCache:40-65) und bringt keine eigene Datei mit. Gefahr: Rückfrage oder Ablehnung beim Hochladen.
- **Lösung:** Eintrag `NSPrivacyAccessedAPICategoryFileTimestamp` mit C617.1 ergänzen. **Test:** Datei lesen, beide Gründe vorhanden.

## 3. Kleine Punkte

- **K1:** Ab 1000 lb (Beinpresse, selten): Die Zelle zeigt „1,000“ oder „1.000“ und liest das als 1, auf Französisch als leer. Schon das Öffnen der Satz-Tabelle oder des Bearbeitens überschreibt den Wert (ActiveWorkoutView:1202-1242). Beim Anzeigen im Feld keine Tausenderzeichen. Test: 1050 lb hin und zurück in 8 Sprachen.
- **K2, Über Mitternacht offen:** Verlauf und „Ich“ zeichnen beim Zurückkommen nicht ausdrücklich neu (kein Tageswechsel, kein Blick auf das Zurückkommen). Bleibt die App über Sonntag offen, kann am Montag die alte Woche als „diese Woche“ stehen, bis sich etwas ändert. Nur am Gerät sicher zu klären; bestätigt es sich, ist es mittel.
- **K3:** Bei Eigengewicht und Halten sind gleich nach dem Start alle Sätze ausgefüllt (3 von 3). Beim Beenden heißt es „Bei diesen Sätzen sind Wiederholungen eingetragen“, obwohl niemand etwas eingetragen hat; „Mitzählen“ speichert nie gemachte Sätze. Nur zählen, was die Person selbst eingegeben hat. Durch das Vorbelegen (N4) entstanden.
- **K4:** Kniebeuge gegen Unterarmstütz tauschen: Aus 8 Wiederholungen wird ein Ziel von 8 Sekunden (WorkoutSession:215). Ziel nur bei gleicher Art übernehmen.
- **K5:** „Tiefe passt“ steht als Überschrift über dem Video-Ergebnis, alt hieß es „geschätzt erreicht“. Ebenso „In Ordnung: …“ für Winkel im Ziel. Der Vorbehalt steht darunter, trotzdem „Tiefe im Zielbereich (geschätzt)“ schreiben.
- **K6:** Liegestütz: Die Überschrift sagt „Ein Winkel außerhalb des Ziels“, darunter stehen alle Winkel im Ziel, weil die Abweichung aus einem anderen Bild stammt. Dieses Bild und seinen Wert zeigen.
- **K7:** `faults.intro` nennt Schätzungen aus dem Video „Fehler“. Besser „Auffälligkeiten“.
- **K8:** Scheibenrechner ohne 25-kg-Scheibe; 100 kg heißt jetzt 20 + 20 statt 25 + 15 je Seite. Rechnet richtig, passt nur nicht zu jedem Studio.
- **K9:** Muskel-Verteilung zählt die letzten 28 Tage, die Summen darüber vier Kalenderwochen. Die Seiten können um wenige Tage auseinanderliegen.

## 4. Tests

Alle 116 alten Tests sind noch da, 83 neue dazu. Vier wurden geändert:
- `testPlatesPerSide` an die Scheiben ohne 25 kg angepasst, gleich streng.
- `testMotionArcNumbers` 11 → 6 Prüfungen, weil das gezeichnete Bild ein anderes ist. In Ordnung.
- `testVerdictSentence` nur Satzzeichen.
- `testHonestVideoTextsInAllLanguages` ist **etwas schwächer:** Er verlangte „geschätzt“ direkt an der Tiefe, heute nur noch im Satz darunter (K5).

Keiner der Tests deckt N1 bis N4 ab. `EntwurfTests:62` prüft bei „Alles“ nur die Zahl 15, nicht die Summe.

## 5. Nicht prüfbar

- Ob der heutige Stand baut und die Tests grün sind: kein Lauf zu `0bbd62894`.
- Echte Videos (Erkennung, Häufigkeit von N3), Filmen von vorn, Sperrbildschirm-Anzeige, Ton und Mitteilung zum Pausen-Ende, Neuzeichnen nach Mitternacht (K2), Einlesen einer Sicherung über die echte Dateiauswahl, Kauf.
- Aussehen: wartet auf Fotos.

# 28.12., Funktion nach Lauf 1

Geprüft: `d92ca6825` gegen `0bbd62894`. Der Bericht des Bauers (`ergebnis/Haltungscheck-1.md`) galt als Behauptung. Der Rechenteil wurde unter Linux mit eigenen Zufallsverläufen übersetzt und ausgeführt. Die Körperpunkte sind aus einem einfachen Körpermodell gerechnet, mit Zittern, fehlenden und falschen Punkten; je Fall 200 bis 300 Videos. Echte Videos waren nicht dabei.

**Urteil: noch nicht bestanden.** N1, N2, N4, N5 und K1 bis K9 sind behoben. N3 ist für die beiden gemeldeten Abläufe behoben, bringt aber zwei neue mittlere Mängel mit (N6, N7). Beide brauchen nur je eine Bedingung in `Video.swift`, `isInPose`.

## 1. Die gemeldeten Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N1, K9 „Alles“ und gleiche Wochen | bestanden | 2240 Tagebücher, 8 Zeitzonen (auch Lord Howe, Beirut, Havanna), alle 7 Wochenanfänge, bis fast 10 Jahre: Summe, Wochenziel, Tage, Serie und Muskelzahl gegen eine eigene Tag-für-Tag-Rechnung, 0 Abweichungen |
| N2 Gewicht gilt weiter | bestanden | 4000 zufällige Trainings: nie ein erledigter oder früherer Satz still geändert. Ziffer für Ziffer getippt (7, 72, 72,5): alle drei Sätze 72,5 |
| N3 Aufstehen, Weg zum iPhone | gemeldete Abläufe bestanden, sonst N6 und N7 | siehe Abschnitt 2 |
| N4 mehr Gewicht nur als Vorschlag | bestanden | 21 Tage: Vorschlag 105 kg; 22, 30 und 120 Tage: keiner. RPE 8,5: Vorschlag; ab 9: keiner. „Sehr schwer“: keiner. Startseite und Training rechnen beide mit `TodayAdvice` |
| N5 C617.1 | bestanden | `PrivacyInfo.xcprivacy:18` und `:26`, beide Gründe |
| K1 große Zahlen | bestanden | 6400 Werte in 8 Sprachen; alles unter 10.000 kommt gleich zurück, darüber gilt die alte Eingabegrenze |
| K2 Mitternacht | im Code bestanden | `DayWatch`, von Verlauf, „Ich“, Statistik und Start gelesen (`RootView:202`). Ein morgens stehen gebliebener Zeitpunkt zählt Trainings vom Abend richtig mit. Am Gerät offen |
| K3, K4 | bestanden | nichts Vorbelegtes zählt mit; 9044 Übungspaare getauscht, Ziel nur bei gleicher Art übernommen |
| K5, K7 | bestanden | Texte in 8 Sprachen gelesen, `check_strings.py` in Ordnung |
| K6 Bild und Wert | bestanden | 3000 Liegestütz-Verläufe, Bild und Wert passen immer zusammen, unter drei Bildern keine Meldung |
| K8 25 kg | bestanden | 20 bis 300 kg in 2,5er-Schritten gehen genau auf |

## 2. N3: sagt die App jetzt zu oft „Nicht sicher zu beurteilen“?

Meist nein. Anteil „nicht sicher“ bei fünf ordentlichen Wiederholungen:

| Fall | nicht sicher |
|---|---|
| Fünf Übungen, 3 Sekunden je Wiederholung | 0 % |
| sehr schnell (1 bis 2 Sekunden, 10 Wiederholungen) | 0 % |
| schlechte Erkennung | 0 bis 6 % |
| flache Kniebeuge (110 bis 140 Grad) | 0 %, richtig als zu wenig tief gemeldet |
| nur zwei Wiederholungen (Kreuzheben siehe N6) | 2 bis 8 % |
| langsam, 6 Sekunden, drei Wiederholungen (Kreuzheben 21 %) | 4 bis 11 % |
| sehr langsam, 8 Sekunden, 4 Sekunden Aufstellen (Kreuzheben 80 %) | 37 bis 51 %; oft passen nur zwei in die 20 Sekunden. Das steht so da |
| eine einzige Wiederholung | praktisch immer, so gewollt |
| Unterarmstütz mit Hinlegen und Aufstehen | 0 %, kein falsches Durchhängen; echtes Durchhängen über 3 Sekunden wird erkannt |
| **Ausfallschritt, hinteres Bein zur Kamera** | **98 %, siehe N7** |

**Zwei Personen im Bild** (die Erkennung springt zwischen beiden): Steht die andere Person nur da, bleibt das Urteil bei Kniebeuge und Unterarmstütz bis 30 % der Bilder richtig, höchstens 4 % falsche Abweichungen. Bewegt sie sich mit (geht oder beugt selbst) und erscheint in 30 % der Bilder am Stück, sind 16 bis 21 % der Urteile falsch. Selten, deshalb klein. Alt nahm die App ebenso die zuerst erkannte Person.

### N6, mittel: Kreuzheben, Schritte zur Stange zählen als Wiederholungen (neu durch Lauf 1)
- **Ablauf:** Video starten, zur Stange gehen, einmal oder zweimal schwer heben, weggehen. Beim Gehen beugt sich die Hüfte um etwa 30 Grad. Das reicht als „Wiederholung“. Sind es mehr Schritte als Hebungen, beurteilt die App das Gehen: Hüfte etwa 146 statt 66 Grad, „Hüfte weiter beugen“, dazu ein Standbild im Gehen.
- **Nachgerechnet:** eine Hebung, 2 Sekunden hin und 3 Sekunden weg: 48 % nicht sicher, vom Rest 61 % falsch. Eine Hebung nach 4,5 Sekunden seitlichem Gehen: fast immer falsch. Zwei Hebungen nach 6 Sekunden: 40 % nicht sicher, vom Rest 55 % falsch. Ab drei Hebungen und kurzem Weg richtig. Wer schräg zur Kamera geht, ist seltener betroffen. Der alte Stand fand in allen diesen Fällen den richtigen Punkt (etwa 64 Grad).
- **Häufigkeit:** Schwere Einzel- und Doppelhebungen werden besonders gern gefilmt. Ausmaß bei echten Videos offen.
- **Ursache:** `isInPose` verlangt beim Kreuzheben nur Knie ab 85 Grad, keine gebeugte Hüfte. Bei Kniebeuge und Ausfallschritt gibt es diese Grenze (145).
- **Lösung:** beim Kreuzheben zusätzlich Hüfte höchstens 130 Grad. Nachgerechnet: alle Fälle oben richtig, höchstens 4 % nicht sicher.
- **Test:** 4,5 Sekunden Gang (Hüfte 146 bis 177 Grad) und danach eine Hebung vom Boden mit Bücken und Ablegen: Hüfte unter 80 Grad; nur Gang: nicht sicher.

### N7, mittel: Ausfallschritt mit dem hinteren Bein zur Kamera wird nie beurteilt (neu durch Lauf 1)
- **Ablauf:** Acht saubere Ausfallschritte im Stand, das hintere Bein ist der Kamera näher. Ergebnis: „Dafür waren zu wenige klare Wiederholungen zu sehen.“ Das stimmt nicht, und kein Tipp nennt das Bein als Grund. Noch mal aufnehmen hilft nicht.
- **Häufigkeit:** Kein Hinweis sagt, welches Bein zur Kamera soll, also etwa jedes zweite Video ohne Beinwechsel. Mit Beinwechsel klappt es. Alt kam ein Ergebnis (Knie etwa 85 Grad, im Ziel).
- **Ursache:** Beim hinteren Bein bleibt die Hüfte fast gestreckt (etwa 171 Grad). `isInPose` verlangt höchstens 145.
- **Lösung:** beim Ausfallschritt genügt Hüfte bis 145 **oder** Knie bis 110 Grad. Nachgerechnet: 0 % nicht sicher, Knie 90 Grad; reines Gehen wird dadurch nicht häufiger gewertet.
- **Test:** acht Wiederholungen, Knie 90, Hüfte 171: beurteilt, mindestens zwei Wiederholungen.

## 3. N2: ist die Frage nach dem Gewicht sinnvoll?

Ja. Klimmzug, Unterarmstütz, Liegestütz, Dips, Beinheben und Laufen werden nie gefragt. Gefragt wird einmal je Übung und Training. Lästig wird es nur bei Übungen, die als Hantelübung geführt sind, aber oft ohne Hantel gemacht werden (K10).

## 4. N4: sind die Schwellen vorsichtig genug?

Ja, und als Vorschlag erkennbar: „Vorschlag: 105 kg“ auf der Startseite, ein Knopf „105 kg probieren“ im Training, auf der Stange liegt das alte Gewicht. Drei Wochen hat eine Quelle im Code; die Fundstelle wurde hier nicht nachgeschlagen. RPE ab 9 und „sehr schwer“ sind eigene, vorsichtige Werte und im Code so benannt. Einwand nur bei Schmerzen (K11).

## 5. Neue kleine Punkte

- **K10:** Ausfallschritte (stehend, gehend, rückwärts) und Bulgarische Kniebeuge ohne Hantel: Die Frage kommt in jedem Training wieder. Nicht fragen, wenn das letzte Mal auch ohne Gewicht war.
- **K11:** Schon „Manchmal ein Ziehen“ im Fragebogen schaltet die Vorschläge für alle Übungen auf Dauer ab (`Plan.swift:40`), mit dem Satz „Du hast Schmerzen angegeben, heute nicht steigern“, auch Monate später. Ändern lässt es sich nur über „Fragebogen neu ausfüllen“, darauf weist nichts hin. Sicher, aber die App verspricht gratis Gewichtsvorschläge. Der Vorschlag kam aus der letzten Nachprüfung. Besser: nur bei „Ja“, sonst Vorschlag mit Hinweis, und sagen, wo man es ändert.
- **K12:** Liegestütze auf den Knien und mit den Händen auf einer Bank heißen immer „zu wenige klare Wiederholungen“. Nicht urteilen ist richtig, der Grund passt nicht. Satz ergänzen: „Liegestütz nur mit gestreckten Beinen am Boden.“
- **K13:** Dass es zwei ganze Wiederholungen und die ersten 20 Sekunden braucht, erfährt man erst nach dem Fehlschlag. Vor der Aufnahme sagen.
- **K14:** Kniebeuge oder Ausfallschritt gewählt, im Video 8 Sekunden nur seitliches Gehen: in etwa 3 von 10 Fällen kommt trotzdem ein Urteil. Selten.
- **K15:** Wer in ein Gewichtsfeld selbst „1.050“ mit Punkt tippt, bekommt 1,05. War schon vorher so.

## 6. Angepasste alte Prüfungen

| Prüfung | Urteil |
|---|---|
| `testPlatesPerSide` | berechtigt, 25er-Scheibe, gleich streng |
| `testOldPlatesStayAndOnlyTheGainIsOrange` | berechtigt, nur andere Scheiben; „nur der Zuwachs ist orange“ bleibt geprüft |
| `testDemoPlansAreCompleteAndPlankHolds` | berechtigt, folgt aus N4: letztes Gewicht und Vorschlag einzeln geprüft |
| `testSaggingPlankFoundAnywhereInVideo` | berechtigt, ein einzelnes Bild ist ein Messfehler; drei Bilder am Stück werden weiter gefunden, dazu die Gegenprobe |
| „100 Tage = 15 Wochen“ | berechtigt. Vergleicht jetzt mit derselben Rechnung und sagt für sich wenig; „98 Tage = 15“ und die neuen Summenprüfungen fangen das auf |

`testHonestVideoTextsInAllLanguages` ist wieder strenger. Keine alte Prüfung entfernt, 23 neue in `NachpruefungTests.swift` (der Bericht nennt 21).

Zwei Lücken: Der Gang im Test beugt die Hüfte gar nicht (fest 165 Grad) und gilt nur für die Kniebeuge, deshalb fiel N6 nicht auf. Ausfallschritt und Kreuzheben kommen in `VideoPartTests` nicht vor.

## 7. Bau und Ansichten

Alle geänderten Ansichten auf Typ- und Übersetzungsfehler gelesen: keiner gefunden, keine Reste entfernter Namen. Keine verlorene Funktion, nichts Neues verlässt das Gerät. Lauf 52204353583 (`a911f6c8`, App-Ordner gleich wie `d92ca6825`): Übersetzungen und Proxy grün, der Bau der App wartete beim letzten Nachsehen noch auf einen Rechner. **Ob die App baut und die Tests grün sind, ist damit offen.**

Nicht prüfbar: echte Videos, Mitternacht am Gerät, Aussehen (wartet auf Fotos).

# 28.12., Funktion nach Lauf 2

Geprüft: `d16f93182` gegen `d92ca6825`. Eigenes Körpermodell mit neuen Zufallswerten, alter und neuer Stand mit denselben Fällen, je Fall 400 Videos (300 bei den Zusatzfällen, 1000 beim reinen Gehen). Alles gerechnet, kein echtes Video. Lesehilfe: „flach“ heißt, das Knie beugt sich nur bis 110 bis 130 Grad.

**Urteil: noch nicht bestanden.** N6, N7 und K10 bis K15 sind behoben. Die Änderung für K14 (selten, klein) bringt aber einen neuen mittleren Mangel (N8).

## 1. Die gemeldeten Punkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| N6 Kreuzheben mit Gang | bestanden | 1, 2 und 8 Hebungen, 0, 2 und 4,5 Sekunden Gang, beide Seiten: 0 % nicht beurteilt, 0 % falsch. Vorher bei einer Hebung nach 4,5 Sekunden 99 % falsch |
| N7 hinteres Bein vorn | bei tiefen Ausfallschritten bestanden | Knie 90 Grad: höchstens 5 % nicht beurteilt, höchstens 1 % falsch, vorher 75 bis 100 % nicht beurteilt. Bei flachen siehe N8 |
| K10 „ohne Gewicht“ gemerkt | bestanden | Ausfallschritt fragt nicht wieder, Kniebeuge, Bankdrücken und Beinpresse weiter. Siehe K16 |
| K11 Schmerzfrage | bestanden, im Code gelesen | `Plan.swift:31`, die Frage vor beiden Wegen, eine Routine zu starten. Fenster nur am Gerät prüfbar |
| K12, K13 | bestanden | Texte in 8 Sprachen, `check_strings.py` in Ordnung |
| K14 nur Gehen | bestanden, aber siehe N8 | 1000 Videos je Übung und Richtung: weniger als 1 % beurteilt, vorher bis 28 % |
| K15 „1.050“ | bestanden | 320.000 Werte in 8 Sprachen hin und zurück ohne Fehler; 62,5 und 62.5 gehen überall |

## 2. Alle sechs Übungen, beide Seiten

Knie, Hüfte und Ellbogen an der normalen Tiefe; Gang 0, 2 und 4,5 Sekunden.

| Fall | vorher nicht beurteilt | jetzt nicht beurteilt | jetzt falsch |
|---|---|---|---|
| 2 Wiederholungen (2, 4 und 6,5 Sekunden) | bis 19 % (Kreuzheben 31 %, hinteres Bein 100 %) | bis 5 % | bis 2 % |
| 8 Wiederholungen | 0 % (Kreuzheben 17 %, hinteres Bein 98 %) | 0 % | 0 % |
| 1 Wiederholung (kein Kreuzheben) | 82 bis 100 % | 98 bis 100 %, so gewollt | selten |
| Unterarmstütz | 0 % | 0 % | 0 % |

**Zwei Wiederholungen: nicht schlechter, sondern deutlich besser.** Die Seite macht keinen Unterschied. Einzige Kehrseite bei sehr schlechter Erkennung: Es wird öfter geurteilt, dadurch beim Drücken mit Gang auch öfter falsch (von etwa 4 auf 12 von 100 Videos im schlechtesten Fall). Bei Kniebeuge und Liegestütz sinkt der Anteil falscher Urteile. Klein.

Sehr schnelle Wiederholungen (0,8 Sekunden in einem 20-Sekunden-Video) werden seltener beurteilt als vorher (83 bis 100 statt 62 bis 96 %). Ab einer Sekunde immer. Klein, bei so wenigen Bildern ist Schweigen richtig.

## 3. Neuer Mangel

### N8, mittel: Flache Ausfallschritte und aufrechte flache Kniebeugen werden nicht mehr beurteilt (neu durch K14)
- **Ablauf:** Fünf klare Wiederholungen, aber nicht tief genug, also genau der Fehler, den die App finden soll. Statt „Noch nicht tief genug“ kommt: „Dafür waren zu wenige klare Wiederholungen zu sehen.“ Das stimmt nicht, und das nächste Video hilft auch nicht.

| Fall, Knie 115 bis 120 Grad | Lauf 1 | Lauf 2 |
|---|---|---|
| Ausfallschritt, vorderes Bein, Knie über den Fuß geschoben (Schienbein 25 bis 30 Grad) | 0 bis 2 % nicht beurteilt | **82 bis 98 %** |
| Ausfallschritt, Schienbein 20 Grad | 0 % | 10 bis 29 % |
| Ausfallschritt, hinteres Bein vorn | 98 % | 96 bis 100 % (bei 110 Grad 43 %) |
| Kniebeuge aufrecht (Schienbein 33, Rumpf 13 Grad) | 0 % | **86 bis 95 %** |
| Kniebeuge mit normal geneigtem Rumpf | 0 % | 0 % |

- **Häufigkeit:** Zu flach ist ein typischer Anfängerfehler. Betroffen sind flache Ausfallschritte mit dem hinteren Bein zur Kamera oder weit vorgeschobenem Knie und aufrechte Kniebeugen, etwa mit Hantel vor der Brust. Gewöhnliche Kniebeugen nicht. Wie oft bei echten Videos, ist offen.
- **Ursache:** `isInPose`: Beugt sich das Knie nur bis über 110 Grad, darf die Hüfte höchstens 15 Grad gestreckter sein. Bei aufrechtem Rumpf ist sie das von Natur aus.
- **Lösung:** Gehen am Becken erkennen, nicht am Winkel. Beim Gehen bleibt es fast auf einer Höhe, bei Kniebeuge und Ausfallschritt sinkt es. Zusätzlich zählen lassen, wenn das Becken im Bild gegenüber dem Beginn der Wiederholung um mindestens 8 % der Beinhöhe (Hüfte bis Knöchel) sinkt. Nachgerechnet: alle Fälle oben 0 % nicht beurteilt und 0 % falsch, reines Gehen weiter unter 1 % beurteilt, zwei Wiederholungen mit Gang weiter richtig.
- **Test:** Ausfallschritt mit Knie 120 und Schienbein 25, hinteres Bein mit Knie 120, Kniebeuge mit Knie 120, Schienbein 33 und Rumpf 13: beurteilt und als zu wenig tief gemeldet. `testWalkingAloneIsNeverJudged` bleibt. Der Test für K14 (Knie 116, Hüfte 138, ohne Körperpunkte) muss Körperpunkte bekommen, denn diese Winkel hat auch eine echte flache Wiederholung.

## 4. Die gestellten Fragen

- **Kreuzheben, eine Wiederholung zu viel: klein (K17).** Die Zahl steht nur unter „Mehr zum Video“ (`VideoReportView:282`). Sie geht nicht ins Tagebuch, nicht in Rekorde und nicht in Vorschläge; gespeichert werden nur Winkel und Bild. Aus einer Hebung werden aber „2 Wiederholungen“. Lösung: beim Kreuzheben die Zahl weglassen oder das erste Bücken abziehen.
- **Schmerzfrage nach 14 Tagen: weder lästig noch gefährlich.** Sie kommt nur bei Leuten, die Schmerzen angegeben haben, höchstens alle zwei Wochen, ein Tipp genügt. „Nein“ legt kein Gewicht auf, es erlaubt nur wieder Vorschläge. Ohne Antwort bleibt die Bremse. Beim leeren Training kommt sie nicht, dort bleibt die Bremse ebenfalls.
- **„Ohne Gewicht“ gemerkt: nicht gefährlich, selten ungünstig (K16).** Es gilt für alle 32 Übungen mit Kurzhantel, Kettlebell oder sonstigem Gerät, auch Kurzhantel-Bankdrücken und Bizepscurls. Wer dort beim ersten Mal in Eile „Ohne Gewicht eintragen“ tippt, wird nie wieder gefragt. Die Person hat es selbst gewählt und sieht die 0. Besser nur bei Ausfallschritten, Bulgarischer Kniebeuge, Aufsteigen und Ähnlichem merken.

## 5. Tests, Bau, Ansichten

Keine alte Prüfung abgeschwächt oder entfernt; die drei geänderten Zeilen in `testTooFewClearRepsAreNotJudged` folgen nur dem neuen Aufruf und prüfen mehr. Die neue Übungsreihe ist gut, kennt aber nur eine Tiefe je Übung, deshalb fiel N8 nicht auf.

Geänderte Ansichten auf Typ- und Übersetzungsfehler gelesen: keiner gefunden. Am Gerät ansehen: Start aus der Routinen-Liste mit Schmerzfrage, dort schließen sich Frage und Liste direkt nacheinander.

Lauf 52207481544 (`d5826c00`, App-Ordner gleich wie `d16f93182`): Übersetzungen und Proxy grün, der App-Bau wartete beim letzten Nachsehen noch. Lauf 52204353583 ist abgebrochen, bevor der Bau begann. **Ob die App baut und die Tests grün sind, ist weiter offen.**

Nicht prüfbar: echte Videos, die neuen Fenster, Aussehen (wartet auf Fotos).

# 28.12., Funktion nach Runde 3

Stand `f78222829` gegen `d16f93182`. Mit eigenem Rechenprogramm geprüft (nicht mit den Tests des Bauers), 200 bis 1.000 gerechnete Videos je Fall. Echte Videos gibt es nicht.

**Urteil: Funktion bestanden, soweit unter Linux prüfbar. N8, K16 und K17 sind behoben. Kein neuer schwerer oder mittlerer Mangel, zwei kleine (K18, K19).** Offen bleibt, ob die App baut.

## 1. Die drei Punkte

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N8 | bestanden | `Video.swift`, `sinks` und `isInPose`. Kniebeuge Knie 110 bis 125 und Ausfallschritt vorn 110 bis 120 mit je fünf Haltungen, hinteres Bein 105 bis 135: überall 0 % nicht beurteilt, 0 % falsch, mit und ohne Gang (Lauf 2: bis 100 % nicht beurteilt). Nur zwei oder drei flache Wiederholungen (Knie 118): höchstens 3 % nicht beurteilt, vorher 94 bis 99 % |
| K16 | bestanden | `Lift.isCommonWithoutWeight`: gemerkt wird nur noch bei fünf Übungen, alle fünf gibt es in der Bibliothek. Goblet-Kniebeuge, Bizepscurl, Kurzhantel-Bankdrücken und Kniebeuge fragen in jedem Training wieder, je Übung einmal |
| K17 | bestanden | `MotionRules.shownReps`, einzige Anzeige in `VideoReportView.facts`. Beim Kreuzheben steht keine Zahl mehr da, sonst unverändert |

**Gehen wird durch N8 nicht zur Übung:** Nur Gang, auch auf die Kamera zu oder von ihr weg, wird bei gewöhnlicher Erkennung in höchstens 1 % beurteilt. Bei sehr schlechter Erkennung steigt es bei Kniebeuge und Ausfallschritt von 8 bis 10 auf 16 bis 18 %. Das betrifft nur Videos ganz ohne Übung. Klein, nichts zu tun.

## 2. Kreuzheben ab 65 Grad Knie

- **Bücken zum iPhone:** Beim Starten und Stoppen zählt es in der Regel nicht, weil davor oder danach kein Stehen im Bild ist. Bückt sich jemand mitten im Video ganz hinunter und wieder hoch, zählt das jetzt mit, wenn die Knie dabei etwa 65 bis 85 Grad haben. Eine tiefe Hocke (55 Grad) zählt weiter nicht, Bücken mit 100 Grad zählte schon vorher.
- **Folge:** Ab drei Hebungen praktisch keine. Beurteilt wird die mittlere Wiederholung, und die ist echt. Nur wenn das Bücken so häufig ist wie die Hebungen, kann es selbst beurteilt werden (K18).
- **Gewicht aufnehmen und ablegen:** Das erste Bücken zur Stange zählt wie bisher als Wiederholung. Es hat dieselbe Haltung, das Urteil bleibt richtig.
- **1 und 2 schwere Hebungen** mit 0, 2 und 4,5 Sekunden Gang davor und 3 danach: 0 % nicht beurteilt, 0 % falsch.
- **Halbe Hebung, steife Beine, zu tiefe Hocke:** werden beurteilt. Mit 2 und 5 Hebungen höchstens 3 % nicht beurteilt. Eine einzelne halbe Hebung mit fast aufrechtem Rumpf 14 %.

**Überkopfdrücken ab 75 Grad:** keine Verschlechterung. Hantel holen, Arm zum iPhone strecken, Arme lockern: mit 2, 3 und 5 Wiederholungen höchstens 1 % falsch, gleich wie vorher. Eine einzelne Wiederholung wird wie gewollt nicht beurteilt.

## 3. Neue Mängel, beide klein

### K18, klein: Zweimal in die Hocke und nur ein bis zwei Hebungen
- **Ablauf:** Zweimal ganz bücken und aufstehen, im Bild, Knie 70 bis 80 Grad (etwa Scheiben auflegen), dann nur ein oder zwei Hebungen. Beurteilt wird oft die Hocke: „Knie zu stark gebeugt“ oder „Rumpf zu aufrecht“, obwohl die Hebung stimmt. Gerechnet bis 1,6 falsche Hinweise je Video, Lauf 2 fast keine.
- **Häufigkeit:** selten. Mit steifen Beinen beim Bücken gab es denselben Fehler schon vorher.
- **Lösung:** keine Änderung an der 65 nötig, sie hilft bei der zu tiefen Hocke. An echten Videos prüfen.

### K19, klein: Einzelne schwere Hebung und stark vorgebeugtes Gehen
- **Ablauf:** Eine Hebung, davor und danach Gang mit durchgehend etwa 15 bis 20 Grad geneigtem Rumpf. Die Schritte gelten als halbe Hebungen: in 61 bis 100 % der beurteilten Videos falscher Winkel, in Lauf 2 höchstens 3 %. Bei zwei oder fünf Hebungen bis 40 % nicht beurteilt, aber fast nie falsch.
- **Häufigkeit:** selten. Bei gewöhnlichem Gang (bis etwa 10 Grad zusätzlich) in jedem Fall 0 %.
- **Ursache:** `isInPose` lässt die Hüfte bis 150 Grad zu, wenn der Rumpf 18 Grad geneigt ist. Ob er sich erst bei der Bewegung geneigt hat, wird nicht geprüft.
- **Lösung:** Beim Kreuzheben zusätzlich verlangen, dass der Rumpf im tiefsten Punkt mindestens 12 Grad weiter geneigt ist als zu Beginn der Wiederholung. Nachgerechnet: alle Fälle mit Gang 0 % falsch und 0 % nicht beurteilt, halbe, steife, tiefe und richtige Hebungen unverändert.
- **Test:** Gang mit 15 und 20 Grad geneigtem Rumpf, 4,5 Sekunden, dann eine und zwei Hebungen: beurteilt wird die Hebung. Dazu die Fehlerreihe unverändert grün.

## 4. Tests, Bau, Ansichten

- Keine Prüfung abgeschwächt. Der alte K14-Test verlangte genau den Fehler N8; der neue `testStepsKeepTheHipsUp` prüft mit Körperpunkten beide Seiten und ist richtig. `testEveryKnownFaultIsNamed` schließt die Lücke, dass bisher nur eine Tiefe je Übung geprüft wurde.
- Übersetzungen in 8 Sprachen OK, keine neuen Texte. Es verlässt nichts Neues das Gerät. `Equipment.isOptional` ist restlos entfernt. Die geänderte Stelle in `VideoReportView` gelesen, kein Fehler gefunden.
- Lauf 52209619365 (`c69af22d`, App-Ordner gleich wie `f78222829`): Übersetzungen und Proxy grün, der App-Bau wartete beim letzten Nachsehen noch. **Ob die App baut und die Tests grün sind, ist offen.**

Nicht prüfbar: echte Videos, Oberfläche und Aussehen (wartet auf Fotos).
