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
