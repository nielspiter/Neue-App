# BAUPLAN Tintono: Änderungen gegenüber dem Code (dbc30eaa), nach Wirkung
Pfade ab `Apps/SchlafTagebuch/Sources`. Maße in Punkt auf 393 × 852. Alles nicht Genannte bleibt. Zeilen „de / en“ sind fertige Texte, die sechs weiteren Sprachen beim Bau übersetzen.

## 0. Nach den Prüfern geändert (Schritt 0, so gebaut; geht den Abschnitten unten vor)
- 03: Griff mit zwei Pfeilen statt der zwei Striche (sah aus wie „Pause“).
- 04/14: Hinweis „App nicht schließen, nur sperren.“ in Schriftfarbe statt grau. 14: Sonne im Dunkeln gedämpft (C98A28 / BF7B15 / B5660A).
- 05: Der Knopf heißt „Ich bin wach“ mit Unterzeile „Wecker bleibt auf 7:00“ statt „Nacht beenden“; die Rückfrage sagt bei jeder Wahl, ob der Wecker aus ist (`night.end.up.off`, `night.end.back`, `night.end.discard.off`). `night.off` bleibt „Wecker ausschalten“ (Pille auf 04), `home.off` gibt es nicht.
- 08: unter der Dauer steht das Wort zum Gefühl.
- 11: zuerst der Vergleich der Abende („Sport: morgens ging es besser.“, zwei Sonnen, Nächte mit und ohne, „Das kann auch Zufall sein.“), darunter die Nächte. Zehn statt sieben je Reihe, Radius 14, Monat nicht fett.
- 12: eine durchgehende Liste; „etwa 7½ Stunden Schlaf“ und darunter „plus 15 Min zum Einschlafen“.
- Klingelt es in Zustand B, tritt der Morgen an die Stelle des Menüs (kein Blatt darüber): So kann nichts Offenes den Knopf zum Ausschalten verdecken.
- Sperre gegen den Doppeltipp: 1 s statt 0,8 s.

## 1. Wecker stellen und Nacht beginnen trennen (Bilder 02, 03, 04, 05, 14, 15)

### So läuft es heute
- Es gibt nur einen Vorgang. Sonne (`NightHomeView.sun`), Hauptknopf der Weckzeit-Seite (`AlarmPage.setAlarm` über `onSet`) und „Ich“ rufen alle `RootView.begin(withAlarm: true)` → `NightStart.begin`.
- `NightStart.begin` tut zweierlei zugleich: `engine.start(alarm:)` (stiller Ton, Zeitgeber, Ersatzwecker) und `Night(bedtime: now)` in die Datenbank. Danach öffnet `showNight()` sofort den schwarzen Nachtbildschirm.
- Folge: Wer um 18:40 stellt, hat Bettzeit 18:40 im Tagebuch, 12 h 21 im Bett und einen falschen Verlauf. Wer das vermeiden will, wählt „Nur Zeit speichern“, und dann klingelt nichts.
- `NightState.startedAt` ist Pflicht, `NightFlowView` verlangt eine `Night`, `continueOpenNight` sucht nur Nächte ohne Aufstehzeit und löscht sonst den `NightState`. Ein gestellter Wecker ohne Nacht ginge heute beim nächsten Öffnen verloren.

### So soll es laufen
| Zustand | Motor | Datenbank | Zu sehen |
|---|---|---|---|
| A nicht gestellt | `.idle` | nichts | 02 |
| B gestellt | läuft, `startedAt == nil` | nichts | 04, 14 |
| C Nacht läuft | läuft, `startedAt` gesetzt | `Night` ohne Aufstehzeit | 05 |
| D klingelt | wie B oder C | wie B oder C | 06 |

Übergänge: A→B „Wecker stellen“ oder 03. B→A „Wecker ausschalten“. B→C „Gute Nacht“. A→C „Nacht ohne Wecker“. C→B „Noch nicht im Bett“. C→D und B→D zur Zeit. D→Morgen „Aufstehen“; kam D aus B, erst 15, dann 07.

### Motor · `AlarmEngine.swift`
- `NightState`: `startedAt: Date?` (`nil` = gestellt, Nacht noch nicht begonnen); neu `setAt: Date?` (wann gestellt) und `goal: Date?` (gestellte Weckzeit ohne Schlummern). Alle neuen Felder optional, damit eine beim Update laufende Nacht lesbar bleibt; fehlt `goal`, gilt `alarm`.
- `set(alarm:windowMinutes:now:)` neu: `run(NightState(startedAt: nil, alarm:, window: effectiveWindow, setAt: now, goal: alarm))`. Stiller Ton, Zeitgeber und Ersatzwecker laufen ab hier. Das muss so sein: Eine ausgesetzte App kann sich nicht selbst wecken.
- `beginNight(now:) -> Bool` neu: nur wenn gestellt und nicht begonnen. Setzt `startedAt = now`, verkürzt das Fenster mit `effectiveWindow(window, alarm:, now:)`, speichert, wirft den stillen Ton mit `keepAwake()` neu an. **Plant den Ersatzwecker nicht neu**, die Weckzeit ist dieselbe; `plan` und `safety` bleiben.
- `backToSet()` neu: `startedAt = nil`, sonst alles behalten.
- `start(alarm: nil, …)` bleibt für die Nacht ohne Wecker. `change` behält `startedAt` und setzt `goal`. `snooze` lässt `goal` stehen.
- Neu beobachtbar: `isSet` (läuft, Wecker da, `startedAt == nil`), `hasNight` (`startedAt != nil`) und `rings` (in `tick` gesetzt: Fenster hat begonnen; beim Schlummern und Beenden zurück). Bisherige Abfragen `isRunning` einzeln durchgehen: „läuft eine Nacht?“ heißt jetzt `hasNight`.
- `preview(_:)`: heute nur bei `.idle`. Auch in B erlauben, solange es nicht klingelt, sonst bleibt „Weckton“ nach dem Stellen stumm. Das Ende der Hörprobe darf den stillen Ton nicht anhalten.

### Nacht · `AlarmDraft.swift` `NightStart`
- `set(engine:defaults:now:)`: `draft.alarm(after:)`, `engine.set(…)`. **Keine `Night`, keine Notizen.** `false`, wenn schon etwas läuft.
- `begin(in:engine:now:)`: aus B `engine.beginNight()`, dann `Night(bedtime: now, alarmTime: goal, windowMinutes:, notes: EveningDraft.take())`.
- `beginWithoutAlarm(in:engine:now:)`: nur aus A, sonst wie heute mit `withAlarm: false`.
- `wake(in:engine:now:)`: aus B aufgestanden. Legt `Night(bedtime: Vorschlag, …)` mit `bedtimeIsOpen = true` und `wakeTime = now` an.
- `change(_:to:…)`: `Night` wird optional, in B gibt es keine.
- Vorschlag der Bettzeit: `setAt`, wenn zwischen 20:00 und 4:00 gestellt; sonst `SleepPlan.bedtime`, auf die Nacht vor der Aufstehzeit gelegt; nie nach der Aufstehzeit.

### Datenbank · `Models.swift`
- `Night.bedtimeIsOpen: Bool = false`. Vorgabewert, deshalb übernimmt SwiftData alte Einträge ohne Eingriff.
- Solche Nächte zählen nirgends mit: aus `TrendView`, `SleepMath`-Aufrufen, Protokoll und Tabelle herausfiltern (eine gemeinsame Abfrage `isUsable = wakeTime != nil && !bedtimeIsOpen`). Im Tagebuch stehen sie ohne Linie und Dauer mit „Bettzeit fehlt“, ein Tipp öffnet 15.

### Ablauf · `Views/RootView.swift`
- `begin(withAlarm:)` ersetzen durch `setAlarm()` (bleibt auf der Startseite), `beginNight()` (dann `showNight()`), `beginFreeNight()`, `switchOff()` (`engine.stop()`).
- `NightEntry.night` und `NightFlowView.night` werden optional. `.onChange(of: engine.rings)`: klingelt es in B, `evening = NightEntry(night: nil)`, von jedem Reiter aus; offene Blätter vorher schließen.
- `continueOpenNight`: **zuerst** `NightState.load()` prüfen. Ohne `startedAt`, aber mit `alarm`: `stoppedAt` gesetzt → `NightStart.wake` mit dieser Zeit und 15. Vor der Weckzeit → `engine.resume`, Startseite zeigt 04. Bis 3 h danach → `wake` mit jetzt, später mit der Weckzeit. Erst danach die heutige Suche nach offenen Nächten. `NightRecovery.decide` um diesen Fall erweitern, damit er ohne Oberfläche testbar ist. Läuft der Motor in B schon, `tick(now:)` aufrufen (wirft den stillen Ton wieder an).
- Den Empfang von `AlarmEngine.stoppedBySystem` nach `RootView` holen, solange `NightFlowView` nicht offen ist: „Aufstehen“ auf dem Sperrbildschirm muss auch in B den Morgen öffnen.
- Bildschirmfotos: `-shotOpen set` für 04, `bedtime` für 15; `night` und `ringing` rufen erst `setAlarm`, dann `beginNight`.

### Startseite · `Views/NightHomeView.swift`
- **A (02):** wie heute, aber in der Sonne nur „Wecker stellen“, 32 halbfett, eine Zeile. `home.sun.sub` als große Zeile, `sleep.button` hier nicht. Tipp → `setAlarm()`. Rechte Pille „Nacht ohne Wecker“.
- **B (04):** Uhrzeit `ink` statt `horizon`. Statt „Noch nicht gestellt“ Haken 32 (`StateCircle`) und „Wecker gestellt“ 28, Abstand 12. Darunter 18: „Leise ab 6:40, laut um 7:00“ (ohne Vorlauf `night.loud`), Oberkante y 290. Darunter 16 `muted`, y 327: „App nicht schließen, nur sperren.“ Warnungen aus `NightScreen.warnings` ersetzen diese graue Zeile, wenn eine zutrifft. In der Sonne „Gute Nacht“ 32 halbfett, „Beim Hinlegen tippen“ 18. Rechte Pille „Wecker ausschalten“ mit Rückfrage `night.wake.confirm`, Knöpfe „Wecker ausschalten“ (zerstörend) und „Abbrechen“.
- Fehlt die Sicherung nach dem Stellen (`safety.checked && safety.isEmpty`), steht `night.safety.none` an der Stelle der grauen Zeile.
- Pillen: so breit wie ihr Text plus Rest gleichmäßig, Innenrand mindestens 16, Höhe 52. Passt es nicht, untereinander wie heute.
- Übergang A→B: Sonne bleibt stehen, Uhrzeit blendet in 0,25 s auf Tinte, Haken und Text der Sonne blenden über, Erfolgs-Haptik. Danach nimmt die Sonne 0,8 s keinen Tipp an, sonst beginnt ein Doppeltipp die Nacht. B→C: die heutige Bewegung (`nightfall`), die Sonne sinkt erst hier.
- VoiceOver: A „Wecker auf 7:00 stellen“. B „Gute Nacht, beim Hinlegen tippen“; nach dem Stellen Ansage „Wecker gestellt, morgen, Samstag, 7:00“.

### Weckzeit · `Views/AlarmPage.swift`
- Ein Knopf unten, 58 hoch: „Wecker auf 7:00 stellen“, in A und B gleich, ruft in A `set`, in B und C `change`. `alarm.set.sub`, „Nur Zeit speichern“ mit Unterzeile und `saveOnly` entfallen, auch in der Rückfrage beim Schließen.
- „Morgen, Samstag“ wandert rechts neben das X (17 `muted`). Titel 26 statt 27 an y 120, Rad ab y 182, „Wird 20 Minuten lang lauter“ y 428, Horizont y 570, Uhrzeiten y 598, Weckton-Zeile y 652 (56 hoch), Knopf y 742.
- Nach dem Stellen aus „Ich“ zum Reiter Nacht wechseln, damit man 04 sieht.

### Nachtbildschirm · `Views/NightFlowView.swift`
- `setPage`: Knopf „Nacht beenden“ statt „Wecker ausschalten“. Rückfrage „Möchten Sie die Nacht beenden?“ mit „Ich bin aufgestanden“ · „Noch nicht im Bett, Wecker bleibt an“ (`backToSet()`, `Night` löschen, ihre Notizen zurück in `EveningDraft`) · „Nacht verwerfen, Wecker aus“ · „Weiterschlafen“. Ohne Wecker entfällt die zweite Zeile. Kurz vor dem Wecken heißt der Knopf wie heute „Ich bin wach“.
- Horizont 666668 statt F3F4F6 (`Palette.nightHorizon` neu), auch auf 06. Schein 0,42 statt 0,5, Höhe 150 statt 170.
- Hinweise: 17 halbfett „App nicht schließen, nur sperren.“ und „Am besten laden.“, darunter 16 `nightMuted`: „Falls die App ausgeht, weckt Sie der Ersatzwecker um 7:01.“
- `night == nil` (aus B geweckt): Aufstehen ruft `NightStart.wake`, danach 15.

### Bettzeit nachfragen · `Views/MorningEntryView.swift`, neu `BedtimeQuestion`
- Erscheint im selben Blatt vor 07, wenn `draft.night?.bedtimeIsOpen == true`. Kopf wie 07 (X = Später). Titel 28 y 120, Text 17 `muted`, `TimeWheel` mit Ziffern 104 ab y 262, Horizont y 610 von 20 bis 373 mit Punkt 14 links und halber Sonne Radius 30 rechts, darunter Bettzeit · Dauer halbfett · Aufstehzeit, live. Knopf „Weiter“ → 07.
- Eine Uhrzeit nach der Aufstehzeit meint den Vortag. Erst „Eintrag speichern“ auf 07 setzt `bedtimeIsOpen = false`. X lässt die Nacht offen; auf 02 steht dann wie heute „Letzte Nacht eintragen“ (`openNight`).

### Texte
| Schlüssel | de | en |
|---|---|---|
| `home.sun.sub` | Wecker stellen | Set the alarm |
| `home.sun.night` neu | Beim Hinlegen tippen | Tap when you lie down |
| `home.free` | Nacht ohne Wecker | Night without alarm |
| `home.off` neu | Wecker ausschalten | Turn alarm off |
| `night.off` | Nacht beenden | End the night |
| `night.end.back` neu | Noch nicht im Bett, Wecker bleibt an | Not in bed yet, keep the alarm on |
| `night.end.discard` | Nacht verwerfen, Wecker aus | Discard night, alarm off |
| `night.keep` | App nicht schließen, nur sperren. | Don’t close the app, just lock it. |
| `night.charge` | Am besten laden. | Best kept charging. |
| `night.backup.system` | Falls die App ausgeht, weckt Sie der Ersatzwecker um %@. | If the app stops, the backup alarm wakes you at %@. |
| `night.backup.notification` | Falls die App ausgeht, kommt um %@ nur eine Mitteilung. | If the app stops, you only get a notification at %@. |
| `bed.ask.title` neu | Wann waren Sie im Bett? | When did you go to bed? |
| `bed.ask.sub` neu | Ungefähr genügt. Sie haben gestern nicht auf „Gute Nacht“ getippt. | A rough time is fine. You didn’t tap “Good night” yesterday. |
| `diary.bed.missing` neu | Bettzeit fehlt | Bedtime missing |
| `plan.promise` | Um %@ klingelt es, sobald Sie den Wecker stellen. | It rings at %@ once you set the alarm. |
| `evening.tip` | Beim Hinlegen tippen Sie auf „Gute Nacht“. iPhone laden und sperren, Tintono offen lassen. | Tap “Good night” when you lie down. Charge and lock your iPhone, leave Tintono open. |
| `diary.empty.body` | Stellen Sie abends den Wecker und tippen Sie beim Hinlegen auf „Gute Nacht“. | Set the alarm in the evening and tap “Good night” when you lie down. |

Löschen in allen acht Sprachen: `alarm.set.sub`, `alarm.save.only`, `alarm.save.only.sub`.

### Tests
- Ändern: `testOnlyTheMainButtonSetsTheAlarm` (Stellen legt keine Nacht an), `testChangingTheAlarmKeepsTheNight`, `testInterruptedNightIsResumedOrFinishedNeverLost`, `testNightStateSurvivesRestart`, `testSnooze…` und `testHomeLineNamesNoTimeBeforeGoodNight` (`plan.promise` nennt „Gute Nacht“ nicht mehr; `night.snooze.backup` entfällt, siehe Punkt 2).
- Neu: 18:40 stellen, 23:12 „Gute Nacht“ → Bettzeit 23:12, Weckzeit 7:00, Ersatzwecker genau einmal geplant. · Stellen, App neu gestartet → B mit gleicher Weckzeit. · Stellen, nie „Gute Nacht“ → klingelt ab 6:40; Aufstehen ergibt eine Nacht mit offener Bettzeit, die in Verlauf, Protokoll und Tabelle fehlt. · „Aufstehen“ auf dem Sperrbildschirm in B. · „Noch nicht im Bett“ behält Wecker und Ersatzwecker, löscht die Nacht, Notizen sind zurück. · Ausschalten in B löscht den Ersatzwecker. · „Gute Nacht“ um 6:50 bei 7:00 → Fenster 5 Min. · Alter gespeicherter `NightState` ohne neue Felder lädt. · Doppeltipp auf die Sonne beginnt keine Nacht.

### Risiko, am Gerät prüfen
Der stille Ton muss jetzt auch den Abend überstehen, während das iPhone benutzt wird. Unsere Sitzung ist mischbar und sollte neben Videos weiterlaufen; Anrufe unterbrechen sie. Probe: 18 Uhr stellen, Video, Anruf, Kamera, Spiel, Sperren, nie „Gute Nacht“. Fällt der stille Ton aus, weckt nur der Ersatzwecker um 7:01, vor iOS 26 nur Mitteilungen. Akkuverbrauch über den Abend mitmessen. Übersteht er den Abend nicht, muss 04 das ehrlich sagen, bevor diese Fassung hinausgeht.

## 2. Klingeln: Knöpfe aus dem Bereich der Home-Leiste (Bild 06) · `NightFlowView.swift` `ringingPage`, `ringingButtons`
- Horizont 16 höher, y 640 (`belowHorizon + 16` nur hier). Hauptknopf 68 hoch, 20 unter dem Horizont; Abstand 20; Schlummern 58 hoch, endet bei 806, 33 über dem Strich.
- Unterzeile bei Schlummern statt des Ersatzweckers: „4 Minuten nach Ihrer Weckzeit“, nur wenn `snoozeEnd` nach `goal` liegt und jetzt noch vor `goal` ist. Sonst keine Unterzeile. Rechnung bleibt `AlarmPlan.snoozeEnd`.
- `night.snooze.late`: %d Minuten nach Ihrer Weckzeit / %d minutes after your alarm time. `night.snooze.late.one`: 1 Minute nach Ihrer Weckzeit / 1 minute after your alarm time. `night.snooze.backup` löschen.

## 3. Verlauf (Bilder 09, 11) · `Drawings.swift` `SunShape`, `SunRows`; `TrendView.swift`; `BedSpan.swift`
- `SunShape.steps`: `[0, 0.14, 0.30, 0.54, 0.78, 1]`, gilt überall. Auf 07 „Schlecht“ in 26 statt 28, sonst stößt es an den Bogen.
- `trend.say.early`: „Vor Mitternacht im Bett: morgens ging es besser.“ / “In bed before midnight: mornings felt better.” `trend.say.late`: „Nach Mitternacht im Bett: morgens ging es besser.“ / “In bed after midnight: mornings felt better.” `trend.group.early` / `late`: „Vor Mitternacht“, „Nach Mitternacht“ / “Before midnight”, “After midnight”. Der Punkt am Satzende bleibt.
- 7 Tage: Zeile `diary.legend` streichen; Tag und Uhrzeit unter der Sonne 14 statt 13.
- 30 Tage (`isDense`): 7 statt 15 Spalten, Radius 21 statt 9, Schwebe bei „Sehr gut“ 3, 72 von Horizont zu Horizont. Darunter der Tag des Aufstehens 14 `muted`, Grundlinie 19 unter dem Horizont. An der ersten Sonne jeder Gruppe und beim Monatswechsel mit Monat, halbfett in Tinte („27.11.“, „2.12.“; Format Tag und Monat der Sprache). `SunItem` bekommt `day: Date` aus `wakeTime`.
- `groupTitle` rechts: „im Schnitt **Gut**“ / “on average **Good**” (`trend.average` neu; bei gleichem Wort liefert `Feeling.contrast` Zahlen).
- Legende neu `SunLegend`: fünf Sonnen Radius 13 auf einem Horizont 1,5 in `horizon`, Wörter 13 `muted`. Darunter 13 „Aus 28 Nächten. Das kann auch Zufall sein.“ Die Zeile mit dem Zeitraum entfällt.
- `lockedPreview` nutzt dieselben Reihen. Größte Schrift: 4 Spalten, Radius 30, Datum bis 30; Legende als fünf Zeilen.
- Tests: `testSunRisesWithTheFeeling` bleibt gültig (4,5 → 0,89). Neu: 28 Nächte ergeben 21 (3 Reihen) und 7 (1 Reihe), Monat an „27.11.“, „2.12.“, „1.12.“.

## 4. „So klingelt der Wecker“ als Bild und zwei Listen (Bild 13) · `AlarmPage.swift` `AlarmFactsSheet`
- `fullScreenCover` statt Blatt (zweimal `NightHomeView`, einmal `ProfileScreen`), `RoundHeadButton` statt `SheetHeader`, Titel 28 y 116.
- Zeichnung aus `LouderEditor` als eigene Ansicht `LouderPicture(window:)` ohne Griff: Horizont von Rand zu Rand y 262, Sonne Radius 30 bei x 264. Darunter „6:40 / leise“, „7:00 / laut“ aus den Einstellungen; ohne Vorlauf nur „7:00 / laut“.
- „Er klingelt auch, wenn“ (21 halbfett, y 338): das iPhone stumm oder im Fokus ist · Sie „Gute Nacht“ nicht getippt haben · Tintono beendet wurde, darunter 15 `muted` „Dann weckt der Ersatzwecker um 7:01, sofort laut.“
- „Er klingelt nicht, wenn“ (y 550): Sie ihn nicht gestellt haben · das iPhone aus oder der Akku leer ist.
- en: “It also rings if” – your iPhone is silent or in a Focus · you didn’t tap “Good night” · Tintono was closed / “Then the backup alarm rings at 7:01, at full volume.” “It doesn’t ring if” – you haven’t set it · your iPhone is off or out of battery.
- **Ehrlich nach `SafetyLevel`:** nur bei `.system` wie gezeichnet. Bei `.notification` steht „Tintono beendet wurde“ in der zweiten Liste mit „Dann kommen nur Mitteilungen mit Ton. Ist das iPhone stumm, bleiben auch sie still.“ Bei `.open` und `.missing` ebenfalls zweite Liste mit „Dafür fehlt die Erlaubnis.“, der Knopf ist dann schwarz: „Sicherung erlauben“ oder „Einstellungen öffnen“.
- Knopf leise, fest unten: „Ersatzwecker ausprobieren“ / “Try the backup alarm”, bei `.notification` „Mitteilung ausprobieren“ / “Try the notification”. Seine Rückmeldung steht 15 `muted` darüber.
- Die 30 Minuten Klingeldauer stehen künftig als Satz auf „Weckton“. `facts.start.*`, `facts.open.*`, `facts.volume.*`, `facts.off.*`, `facts.silent.*`, `facts.closed.*` durch die neuen Zeilen ersetzen; `testHomeLineNamesNoTimeBeforeGoodNight` anpassen.

## 5. Ich (Bild 12) · `ProfileScreen.swift`, `Drawings.swift` `PlanLine`, `PlanOverview`
- Überschrift „Ihr Schlafplan“ entfällt. `PlanLine`: Horizont y 218, Punkt 14, Sonne Radius 30 mit drei Bögen wie auf 03 (Radien 47, 69, 91). Auf der Linie links 17 `muted` „etwa 7½ Stunden Schlaf“ (`plan.need`: „%@ Schlaf“ / “%@ of sleep”; `IntroView.needTitle` liefert „etwa 7½ Stunden“).
- Uhrzeiten 44 light statt 26, darunter 15 `muted` „Ins Bett ›“ und „Weckzeit ›“ mit kleinem Pfeil. „Weckzeit“ statt „Wecker“, weil dort nichts gestellt ist (`plan.short.wake`: Weckzeit / Wake-up time).
- Zeile „Schlafbedarf“ entfällt, „Ins Bett“ öffnet diese Unterseite. Zeile „Erinnerung“ heißt „Erinnerung ans Schlafengehen“ / “Bedtime reminder”. „So klingelt der Wecker“ ohne Wert, nur bei fehlender Erlaubnis „ohne Sicherung“.
- Protokoll wird eine zweizeilige `ListRow` (62) statt Karte; `ProtocolExcerpt` samt Test-Bezug löschen. Gesperrt mit Schloss wie heute. Ohne Plus steht bei „Tintono Plus“ kein Wert.
- Erste Gruppe ab y 326, zweite ab y 516; Zeilen 54, zweizeilige 62. `ReminderOffer` bleibt zwischen den Gruppen.

## 6. Tagebuch (Bild 08) · `DiaryView.swift`, `Drawings.swift` `NightLine`
- „Nachtragen“ als `PillLabel` (44) statt Wort. Kalender: Sonnen Radius 15 statt 11, je Woche ein durchgehender Horizont 2 in `skyline` statt sieben kurzer Striche, 68 von Horizont zu Horizont. Tage ohne Eintrag: Horizont ohne Sonne.
- Zeilen: Sonne Radius 15 statt 10, 104 hoch; unter der Nacht die ganze Zeitachse 2 stark in `line`, damit die Sonne nicht in der Luft hängt.
- Größte Schrift: Liste wie heute.

## 7. Startseite in größter Schrift (Bilder 16, 17) · `NightHomeView.swift` `big`
- Alle Grenzen auf 53 (Tag, Zustand, Zeilen, Sonne), Zeilenhöhe 56 bis 58. Uhrzeit 140. Sonne Radius 150, 80 % sichtbar, „Wecker / stellen“ 53 zweizeilig; im Zustand B „Gute / Nacht“ ohne Unterzeile (VoiceOver behält sie).
- 24 unter dem Horizont bis zur ersten Zeile. Die Seite rollt; bei `isBig` eigener Rollbalken, 3 breit, dauerhaft.
- In B stehen Haken, Zustand, „Leise ab …“ und Hinweis vor der Sonne; die Sonne ist dann erst nach dem Rollen ganz zu sehen.

## 8. Bezahlseite ruhiger (Bild 10) · `PlusScreen.swift`
- `plus.includes`: „Dazu der ganze Verlauf und das Protokoll als PDF.“ / “Plus your full history and the sleep log as a PDF.” Horizont y 384, Unterschriften der Sonnen 16. Preise und Pflichtangaben unverändert.

## 9. Morgen (Bild 07) · `MorningEntryView.swift`
- Leiste der fünf Wörter: jedes Feld mindestens 62 breit, Innenrand 10, damit „Gut“ keine Kugel wird. Titel 28.

Danach `scripts/check_strings.py`, alle Tests, Geräteprobe aus Punkt 1.
