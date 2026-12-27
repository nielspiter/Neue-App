# Nachprüfung Funktion: SchlafTagebuch (Tintono)
Stand aad9c95 (/home/user/wt/schlaf). Nur Quelltext gelesen, kein Mac, nichts gebaut.
**Urteil: nicht bestanden** (1 schwer, 3 mittel, 8 klein). Weckablauf nach „Gute Nacht“, Wiederaufnahme und Datenhaltung sind schlüssig gebaut; die Startseite behauptet aber einen Wecker, der noch nicht gestellt ist.
„geht“ = Weg im Quelltext lückenlos; am Gerät nicht belegt. Pfade ab `Apps/SchlafTagebuch/Sources`, K = `Packages/PhotoCore/Sources/PhotoCore`.

| Funktion | Stufe | Beleg |
|---|---|---|
| Wecker, App offen/gesperrt (stiller Ton, Rampe, 30 Min) | geht (Gerät offen) | AlarmEngine.swift:144-156, 236-275 |
| Wecker bei Stummschalter/Fokus, App läuft | geht (Gerät offen) | AlarmEngine.swift:285-289 (`.playback`) |
| App beendet, iOS 26 mit Erlaubnis: System-Wecker +1 Min | geht (Gerät offen) | SystemAlarm.swift:75-103 |
| App beendet, sonst: 6 Mitteilungen; stumm bleiben sie still | geht, in der App ehrlich gesagt | AlarmEngine.swift:364-374; AlarmSettingsSheet.swift, `facts.*` |
| Anzeige „Sicherung“ auf Startseite | Schein (S1) | NightHomeView.swift:36, 172-179 |
| Anzeige „Sicherung“ auf Nachtbildschirm | geht | NightFlowView.swift:253-268; AlarmEngine.swift:347-359 |
| Warnung leise / anderer Lautsprecher | geht | AlarmEngine.swift:297-301 |
| Schlummern in App und am System-Wecker | geht (S9) | AlarmEngine.swift:159-172, 209-212 |
| App-Neustart nachts, Eintrag geht nicht verloren | geht | RootView.swift:55-74; SleepMath.swift:204-225 |
| Über Mitternacht | geht | SleepMath.swift:125-133 |
| Zeitumstellung | halb (S10) | SleepMath.swift:132 |
| Töne: 3 Dateien 16-20 s, unter 30 s | geht (nachgemessen) | Resources/*.wav |
| Ton anhören | halb (S8) | AlarmEngine.swift:219-232 |
| Abend-Notizen, Morgen-Eintrag, Nachtragen, Löschen | geht | NightFlowView.swift:75-116; MorningEntryView.swift:35-59 |
| Tagebuch, Verlauf 7/30/Alle, Balken | geht | DiaryView.swift; TrendView.swift:24-58, 108-113 |
| Zeit im Bett | geht | Models.swift:115 |
| Schlafzeit (Verlauf, PDF) | halb (S4) | SleepMath.swift:6-8; SleepProtocol.swift:14-18 |
| Mittlere Zubettgehzeit | halb (S5) | SleepMath.swift:11-36 |
| Vergleich der Abende | geht (S11) | SleepMath.swift:67-80; TrendView.swift:196-221 |
| PDF 14 Nächte, Tabelle gratis | geht (Inhalt siehe S4) | SleepProtocol.swift:22-62; SleepExport.swift:22-55 |
| Erinnerung Schlafenszeit | halb (S6) | AlarmEngine.swift:409-443; PlanView.swift:60-116 |
| Kauf, Wiederherstellen, kein erfundener Preis | geht (Sandbox offen) | K/Access/Purchases.swift:113-150; IntroView.swift:154-158 |
| Erinnerung vor Testende | halb, zu spät (S2) | K/Shell/Reminders.swift:88-97 |
| Alle Daten löschen | geht (S7) | ProfileScreen.swift:241-252 |
| 8 Sprachen, Wechsel sofort | geht (je 247 Schlüssel, Platzhalter gleich) | L10n.swift; NachtbuchApp.swift:32-37 |
| Apple Health | nicht versprochen, nicht vorhanden | APPREVIEW.md; LEITBILD.md („später“) |
| Medizinische Aussagen | geht: keine Diagnose, Arzt-Hinweis | `profile.disclaimer`, `pdf.footer` |

## Mängel
**S1 schwer. Startseite nennt einen gestellten Wecker, bevor etwas gestellt ist.** Geplant wird erst in `begin()` (NightFlowView.swift:75-94) nach „Gute Nacht“. `SafetyLine` prüft nur die Erlaubnis und schreibt trotzdem „Sicherung: System-Wecker um 07:01“; dazu „Wecker an“ und großes Datum mit Uhrzeit. Kein Satz bei Startseite, Wecker-Einstellungen oder „So klingelt der Wecker“ sagt, dass ohne „Gute Nacht“ nichts klingelt.
Beispiel: Weckzeit 7:00 gestellt, Zeile gelesen, iPhone weggelegt, „Gute Nacht“ nicht getippt: nichts klingelt, auch kein System-Wecker.
Änderung: NightHomeView.swift: unter der Weckzeit „Klingelt erst, wenn Sie ‚Gute Nacht‘ tippen“; `SafetyLevel.line` für die Startseite ohne Uhrzeit („System-Wecker erlaubt“ / „Mitteilungen erlaubt“). AlarmFactsSheet: erster Punkt „Sie haben nicht ‚Gute Nacht‘ getippt: Dann klingelt nichts.“ Texte in 8 Sprachen. „Sicherung … um …“ nur auf dem Nachtbildschirm.
Abnahme: Test, dass die Startzeile bei `idle` keine Uhrzeit enthält; Fotos Startseite und Erklärseite zeigen den Satz.

**S2 mittel. Erinnerung vor Testende kommt zu spät (Kern-Fund e5e4f9f78 fehlt).** Reminders.swift:95 plant genau 24 Stunden vor Ende; laut eigener Bezahlseite muss man bis 24 Stunden vorher kündigen. Der eigene Text sagt „endet morgen … müssen Sie nichts tun“ und nennt keinen Weg zum Kündigen. PaywallView.swift:109-110 zeigt „Tag 6“.
Beispiel: Test ab 1.1. 20:00, Meldung 7.1. 20:00, die Frist läuft im selben Moment ab.
Änderung: `git cherry-pick e5e4f9f78` (nur Packages/). `core.trial.notification` in 8 Sprachen: „Ihr Gratis-Test endet in zwei Tagen. Wenn Sie nicht weitermachen möchten, kündigen Sie bis morgen unter Ich, Abo verwalten.“ `core.paywall.trialNote(.ask)` und `core.paywall.calm.cancel` („Jederzeit … auch in den Gratis-Tagen“) mit der Frist abgleichen.
Abnahme: Test: bei 7 Tagen Plan auf Tag 5, Text enthält den Kündigungsweg; Bezahlseite zeigt denselben Tag.

**S3 mittel. Laden-Texte in 7 Sprachen versprechen eine tönende Sicherung.** STORE.md:109, 166, 223, 280, 337, 394, 451 (EN bis PL): „Mitteilungen mit Ton zur Weckzeit“. Dass sie bei Stumm/Fokus still bleiben, und der System-Wecker ab iOS 26, stehen nur im deutschen Text (Zeile 52).
Beispiel: iOS 18, iPhone nachts stumm, App beendet: Es bleibt still.
Änderung: Satz aus Zeile 52 in alle 7 Texte übertragen; dabei „30 Tage“ um „alle Monate“ ergänzen; Zeichenzahlen neu zählen.
Abnahme: Jede Sprache nennt System-Wecker ab iOS 26, Erlaubnis und „still bei stummem iPhone“.

**S4 mittel. PDF für den Arzt zeigt Zeit im Bett als „Schlaf“, wenn die Einschlafdauer fehlt, und „Wach 0“ ohne Angabe.** Beide Angaben sind freiwillig; „weiß nicht“ zählt als 0 Minuten Abzug (Models.swift:35, SleepMath.swift:6-8), `wakeups` startet mit 0. Die Fußnote behauptet den Abzug. Gleiches gilt für „Geschätzter Schlaf“ im Verlauf; die Tabelle schreibt ebenfalls „0“.
Beispiel: 23:00-7:00, nur das Gefühl getippt: PDF „Schlaf 8 h 00 · weiß nicht · Wach 0“, Schnitt 8 h 00.
Änderung: SleepProtocol.swift: Spalte und Schnitt „Im Bett“ immer; „Schlaf“ nur mit Einschlafdauer, sonst „–“; Schnitt nur aus Nächten mit Angabe und mit Anzahl. `wakeups` mit Zustand „keine Angabe“ (z. B. -1, alte Daten beachten) in Models, MorningEntryView, PDF, CSV. `averageDuration` überspringt `latencyMinutes == 0`. Fußnote: Wachzeiten werden nicht abgezogen.
Abnahme: Test mit einer Nacht ohne Angaben: „–“ bei Schlaf und Wach, `averageDuration == nil`.

**S5 klein. Mittlere Zubettgehzeit bricht um 18:00.** SleepMath.swift:11-16. Beispiel (nachgerechnet): 17:50 und 18:10 ergeben „06:00 ± 710 Min“, auch im PDF; betrifft Frühschicht. Änderung: Kreismittel der Uhrzeiten oder Schnitt am Mittag wie `BedSpan.evening`. Abnahme: Test ergibt 18:00 ± 10.

**S6 klein. Schlafbedarf und Erinnerung nach dem Einstieg.** `need` ist nur in IntroView änderbar, obwohl `plan.sub` „alles jederzeit ändern“ sagt; ändert man die Weckzeit, bleibt die Erinnerung auf der alten Zeit (Laden-Text: „passend zu Ihrer Weckzeit“). Wird die Erlaubnis entzogen, während die App im Speicher bleibt, steht der Schalter weiter auf „an“ (`refresh` nur in RootView `.task`). Änderung: Zeile „Schlafbedarf“ in ProfileScreen; neue Zeit anbieten; `refresh` auch bei `scenePhase == .active`. Abnahme: Test und Foto.

**S7 klein (Wirkung unsicher). Reihenfolge beim Löschen.** ProfileScreen.swift:60 ruft gleich nach dem Löschen `prepareFiles()`; ist `nights` da noch der alte Stand, greift es auf gelöschte Einträge zu und kann PDF/Tabelle neu anlegen. Der spätere Lauf mit leerer Liste setzt nur die Adressen zurück, entfernt aber keine Datei (:214-218). Änderung: Aufruf streichen, Adressen auf `nil`; in `prepareFiles` bei leerer Liste `ShareFiles.clear()`. Abnahme: Test: Ordner „teilen“ nach dem Löschen nicht vorhanden.

**S8 klein. Probeton kann in die Nacht laufen.** `preview` beendet den endlos laufenden Ton nur bei `state == .idle` (AlarmEngine.swift:228); `run()` räumt `chime` nicht weg. Beispiel: Ton antippen, Fertig, zweimal „Gute Nacht“ binnen 4 s: Ton läuft weiter. Änderung: in `run()` zuerst `chime?.stop(); chime = nil`. Abnahme: Test preview, dann start: `isSounding == false`.

**S9 klein. Schlummern beginnt 2 Minuten zu früh,** auch bei „Ohne Anlauf, genau zur Weckzeit“ (AlarmEngine.swift:165). Beispiel: 5 Min gewählt, Ton nach 3. Änderung: Fenster 0, wenn die Einstellung 0 ist, sonst im Text sagen. Abnahme: Test.

**S10 klein. Weckzeit 2:00-2:59 am Abend nach der Umstellung auf Sommerzeit.** `nextAlarm` bildet erst „heute 2:30“ (gibt es nicht, wird 3:30) und zählt einen Tag dazu: 3:30 statt 2:30. Änderung: Tag erhöhen, dann `date(from:)`. Abnahme: Test 28.3.2027 20:00, Europe/Vienna, 2:30 ergibt 29.3. 2:30.

**S11 klein. „Welche Abende Ihnen guttun“ (`paywall.b.compare`) klingt nach Ursache;** die App sagt sonst „keine Ursache“. Der Vergleich gilt ab 2 Nächten, ohne die Anzahl zu zeigen, obwohl `nightsWith` vorliegt. Änderung: „Ihre Abende im Vergleich“; Zahl der Nächte je Balken. Abnahme: Foto.

**S12 klein, braucht Inhaber.** Datenschutz- und Hilfeseite enthalten Platzhalter für Name, Anschrift, E-Mail (docs/nachtbuch/*.html); vor dem Einreichen füllen.

## Nur am iPhone prüfbar
Ganze Nacht gesperrt; beendet; Neustart des iPhones; Anruf nachts; Kopfhörer; Tasten des System-Weckers bei beendeter App; Vibration im Hintergrund; Kauf im Sandbox-Konto.

# 27.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext der App gelesen; Schlafdauer, Mittelwerte, Weckzeiten, Zeitumstellung, Zeitzonen und Wiederaufnahme mit den Original-Rechnungen unter Linux nachgerechnet. Kein iPhone, kein Mac.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter Stand mit grünem Prüflauf | `aad9c9506` (22.12.) | Lauf 51073231145 grün, Kern-Tests übersprungen; 33 Tests im Quelltext |
| Heute | `0e94c8a07` (26.12., 08:07) | Commit-Text „117 Tests grün“, im Quelltext sind es 117; **kein Lauf dazu bei GitHub** |

Pfade ohne Ordner liegen unter `Apps/SchlafTagebuch/Sources/` oder `Sources/Views/`. „alt“ = `aad9c9506`.

**Urteil: noch nicht bestanden**, wegen vier mittlerer Mängel (N1 bis N4). Kein schwerer Mangel. Der alte schwere Mangel S1 ist behoben, der Weckablauf ist im Quelltext schlüssig und durch Tests gut gedeckt.

## 1. Frühere Mängel S1 bis S12

| Nr. | Ergebnis | Beleg |
|---|---|---|
| S1 Startseite nennt ungestellten Wecker | bestanden | „Noch nicht gestellt“ ohne Uhrzeit, der Tipp auf die Sonne stellt wirklich (NightHomeView:213-234, NightStart.set); `testHomeLineNamesNoTimeBeforeTheAlarmIsSet` |
| S2 Erinnerung vor Testende | bestanden | Zwei Tage vorher, mit Weg zum Kündigen (PlusScreen:409-413, Reminders:90); `testTrialReminderNamesTheWayToCancel` |
| S3 Laden-Texte | bestanden | Ersatzwecker ab iOS 26, Erlaubnis und „still bei stummem iPhone“ in allen 8 Sprachen (STORE.md:53, 111, 169, 227, 285, 343, 401, 459) |
| S4 „Schlaf“ ohne Angabe | bestanden | „–“ statt Zahl, Schnitt nur aus Nächten mit Angabe (Models:139-142, SleepProtocol:12-34); drei Tests |
| S5 Mittlere Zubettgehzeit | bestanden | 17:50 und 18:10 ergeben 18:00 ± 10, nachgerechnet |
| S6 Schlafbedarf, Erinnerung | bestanden | ProfileScreen:211-220, ReminderOffer, RootView:86 |
| S7 Löschen | bestanden | ProfileScreen:318-330; `testNoNightsMeansNoShareFolder` |
| S8 Probeton | bestanden | AlarmEngine:243-245 |
| S9 Schlummern | bestanden | SleepMath:182, Text `settings.snooze.footer` |
| S10 Zeitumstellung | bestanden | 28.3.2027, 20 Uhr, 2:30 ergibt 29.3., 2:30 |
| S11 Klingt nach Ursache | halb | Vorteilszeile geändert, dieselbe Aussage steht jetzt als Titel der Bezahlseite (K7) |
| S12 Platzhalter auf Datenschutz- und Hilfeseite | offen, Inhaber | `docs/nachtbuch/privacy.html`, `support.html` |

## 2. Funktionen heute

| Funktion | Ergebnis | Beleg |
|---|---|---|
| Wecker läuft ab dem Stellen, auch ohne „Bettzeit merken“ | bestanden | AlarmEngine:197-260; `testForgottenGoodNightRingsAndAsksForTheBedtime` |
| Sanfter Anstieg, kurzes Fenster bei naher Weckzeit, höchstens 30 Minuten | bestanden | AlarmEngine:371-391, SleepMath:187-215 |
| Schlummern nie vor der Weckzeit, Ersatzwecker zieht mit | bestanden | SleepMath:176-182; `testBackupMovesWithSnoozeAndIsGoneAfterGettingUp` |
| Ändern, Ausschalten, „Noch nicht im Bett“ | bestanden | `testChangingBeforeGoodNightMovesTheBackup`, `testNotInBedYetKeepsAlarmAndBackup` |
| Überholte Planung lässt keinen Geisterwecker stehen | bestanden | AlarmEngine:478-499; zwei Tests |
| Stummschalter, Fokus | bestanden (Gerät offen) | Ton als `.playback`; Mitteilungen bleiben still, `facts.closed.notification` sagt das |
| App beendet | bestanden, ehrlich gesagt | Ohne Erlaubnis Warnung auf Startseite und Nachtbildschirm (NightHomeView:423, NightFlowView:157-163); Rest K1, K2 |
| iPhone neu gestartet | halb | Wird beim Öffnen fortgesetzt (RootView:145-181), in der App aber nicht erwähnt (K1) |
| Verweigerte Erlaubnis | bestanden | „Es klingelt nur, solange Tintono offen ist“, Weg in die Einstellungen; Rest K2 |
| Lautstärke unten, Kopfhörer | halb | Warnung nur bei offener App; Erklärung verloren (N2) |
| Über Mitternacht | bestanden | nachgerechnet; `testSettingAfterMidnightWakesTheSameMorning` |
| Zeitumstellung | bestanden | 23 bis 7 Uhr: Frühjahr 7 h, Herbst 9 h; Wecker 7:00 bleibt 7:00 |
| Zeitzonenwechsel | nicht bestanden | N3, K3 |
| Mittagsschlaf | nicht bestanden | N1 |
| Nachtragen | bestanden | Entsteht erst beim Speichern; `testMissedNightIsOnlyCreatedOnSave`; doppelte Nächte K4 |
| Einträge gehen nicht verloren | bestanden | App-Neustart, fehlende Nacht, Nacht aus alter Fassung, je ein Test; neues Feld mit Vorgabewert (Models:82); Rest K11 |
| Verlauf 7 Tage gratis, 30 Tage, alle, Vergleich, PDF mit Plus | bestanden | TrendView:49, 345; ProfileScreen:174-182 |
| Tabelle gratis | halb | K5 |
| Kauf, Wiederherstellen, Kündigen, kein erfundener Preis | bestanden (Sandbox offen) | PlusScreen:77-90, 361-370, 387-425; Beispielpreise nur im Testbau (:66-75) |
| Apple Health | nicht versprochen, nicht vorhanden | STORE.md:13, APPREVIEW.md; keine Berechtigung in project.yml |
| Datenblatt „nichts verlässt das iPhone“ | bestanden | Kein Netzaufruf in den App-Quellen außer Apples Laden; Teilen nur von Hand |
| Keine Diagnose, Arzt-Hinweis | bestanden | `profile.disclaimer`, `pdf.footer`, Laden-Text in 8 Sprachen |
| 8 Sprachen | bestanden | `check_strings.py`: „Übersetzungen OK“; je 318 Schlüssel, Platzhalter gleich |

**Verloren beim Umbau:** (1) der Punkt „Die Lautstärke ist ganz unten“ auf „So klingelt der Wecker“ (N2); (2) die Karte „Letzte Nacht“ auf der Startseite, die Angaben stehen im Tagebuch, kein Mangel. Alle anderen Funktionen sind da.

**Tests:** nicht abgeschwächt. `testRampHandlesSetWindowAndTime` entfiel mit der alten Weckrampe, Ersatz ist `testHandleAndRingsShowTheChosenMinutes`. Kein Test deckt Mittagsschlaf, Zeitzonenwechsel, doppelte Nächte und geschätzte Aufstehzeit.

## 3. Neue Mängel

### N1, mittel: Mittagsschlaf verfälscht Tagebuch, Schnitt und Protokoll
- **Alltag:** jeder, der sich für einen Mittagsschlaf wecken lässt oder ihn einträgt; bei manchen mehrmals pro Woche.
- **Ablauf A:** Zwei Mittagsschläfe von 45 Minuten zu sieben Nächten von 23 bis 7 Uhr. Nachgerechnet: „Im Bett“ fällt von 8 h 00 auf 6 h 23, die Zubettgehzeit rückt von 23:00 auf 20:47 ± 249 Minuten. Beides steht auch im PDF für den Arzt.
- **Ablauf B:** Sieben Nächte ab 0:30 Uhr („Okay“) und zwei Mittagsschläfe („Sehr gut“): Der Verlauf sagt groß „Vor Mitternacht im Bett: morgens ging es besser“, obwohl keine Nacht vor Mitternacht begann. 13 Uhr zählt als „vor Mitternacht“ (BedSpan:19-24, 96-98).
- **Ablauf C, neu durch den Umbau:** Wecker um 13:00 auf 13:45 stellen, ohne „Bettzeit merken“. Beim Aufstehen entsteht immer eine Nacht, Vorschlag 6:00 Uhr, „7 h 45 im Bett“, mit der Frage nach gestern Abend. „Nein, keine Nacht“ gibt es nicht, nur „Später“. Dann bleibt „Bettzeit fehlt“ stehen und verdeckt im Kalender die echte Nacht dieses Tages (AlarmDraft:96-119, DiaryView:239-245). Außerdem ist 13:45 abends die vorgeschlagene Weckzeit.
- **Lösung:** Schlaf, der zwischen etwa 9 und 18 Uhr beginnt und kürzer als 4 Stunden ist, als „Mittagsschlaf“ führen: im Tagebuch sichtbar, nicht in Schnitt, Vergleich und Protokoll-Schnitt, änderbar im Eintrag (Schichtarbeit). Bei der Frage nach der Bettzeit eine Wahl „Nicht eintragen“. Eine Weckzeit für den Mittagsschlaf nicht als neue Vorgabe merken.
- **Test:** Sieben Nächte plus zwei Mittagsschläfe ergeben denselben Schnitt wie ohne; Wecker 13:00 auf 13:45, „Nicht eintragen“: Tagebuch unverändert.

### N2, mittel: Zu leises iPhone, Erklärung verloren und Warnung leicht zu übersehen
- **Alltag:** wer abends im Bett ein Video leise schaut; häufig.
- **Ablauf:** Um 18 Uhr Wecker stellen, um 23 Uhr Video leise drehen, sperren. „Bettzeit merken“ ist freiwillig, also öffnet niemand Tintono noch einmal. Der sanfte Ton folgt der leise gestellten Lautstärke und ist morgens kaum zu hören. Mit Ersatzwecker klingelt es eine Minute später; vor iOS 26 oder ohne Erlaubnis bleiben nur Mitteilungen, bei stummem iPhone nichts.
- **Ursache:** Die App bemerkt es alle fünf Sekunden (AlarmEngine:437-441), zeigt es aber nur auf ihren eigenen Seiten (NightFlowView:157-163). „So klingelt der Wecker“ nannte den Fall früher (`facts.volume`, alt AlarmSettingsSheet:140), heute fehlt er in der Liste „Er klingelt nicht, wenn“ (AlarmPage:244-252). Auch der Laden-Text nennt die Lautstärke nicht, nur die Hilfeseite.
- **Lösung:** Punkt „das iPhone sehr leise gestellt ist oder Kopfhörer verbunden sind“ zurück in die Liste, 8 Sprachen. Dazu bei gestelltem Wecker abends eine Mitteilung, wenn die Lautstärke unter die Grenze fällt, höchstens einmal je Wecker.
- **Test:** `facts(rings: false, …)` enthält die Lautstärke bei jeder Erlaubnis; Lautstärke fällt nach dem Stellen: genau eine Mitteilung.

### N3, mittel: Nach einer Fernreise stehen falsche Uhrzeiten im Tagebuch (war alt auch so)
- **Alltag:** selten, dann aber alle Nächte der Reise und dauerhaft.
- **Ablauf:** Eine Woche Tokio, dort 23 bis 7 Uhr. Wieder in Wien zeigen Tagebuch, Verlauf, PDF und Tabelle 15 bis 23 Uhr, Zubettgehzeit im Schnitt 15:00; die Nacht vom 6. auf den 7. steht am 6. New York: 5:00 Uhr. Auf der Reise gilt das umgekehrt für die Nächte zu Hause. Die Dauer stimmt.
- **Ursache:** `Night` speichert nur Zeitpunkte, keine Zeitzone; überall gilt die heutige Zone des iPhones.
- **Lösung:** Zeitzone beim Merken und Aufstehen mitspeichern (freies Feld mit Vorgabewert) und für Anzeige, Tag, Schnitt, PDF und Tabelle benutzen.
- **Test:** Nacht in Tokio gespeichert, in Wien gelesen: 23:00 bis 7:00, Tag 7.

### N4, mittel: „Nacht ohne Wecker“ bekommt eine erfundene Aufstehzeit (war alt auch so)
- **Alltag:** freie Tage. Ohne Wecker hält nichts die App wach, iOS beendet sie nachts leicht.
- **Ablauf:** 23:30 „Nacht ohne Wecker“, morgens nicht geöffnet, um 22 Uhr geöffnet. Nachgerechnet: Aufgestanden 7:30, immer genau acht Stunden. Der Eintrag zeigt „8 h 00 im Bett“ ohne Hinweis, dass die App geraten hat. Auch mit „Später“ zählt die Nacht sofort in Schnitt, PDF und Tabelle (SleepMath:274-277, RootView:174-178, Models:115). Das PDF sagt „Alle Angaben stammen aus den eigenen Einträgen“.
- Verwandt: Wird die App erst über drei Stunden nach der Weckzeit geöffnet, gilt die Weckzeit als Aufstehzeit, ebenfalls ohne Hinweis (SleepMath:254).
- **Lösung:** wie bei der Bettzeit fragen: „Wann sind Sie aufgestanden?“, Vorschlag stehen lassen, bis zur Antwort nicht mitzählen.
- **Test:** Beginn 23:30, geöffnet 22:00: Aufstehzeit offen, `isUsable == false`; nach dem Speichern zählt sie.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| K1 | Nirgends steht, dass ein Neustart des iPhones (etwa nächtliches Update) wie „App beendet“ wirkt und dass der Wecker nur einmal klingelt. Sind nur Mitteilungen erlaubt, nennt die Startseite diese Grenze nicht (AlarmPage:244-260, NightHomeView:472) | `facts.closed`: „Tintono beendet oder das iPhone neu gestartet wurde“; „Der Wecker gilt für ein Mal“. Texttest in 8 Sprachen |
| K2 | iOS 26: Beim Stellen nur Mitteilungen erlaubt, Wecker-Erlaubnis danach in den Einstellungen gegeben. Für diese Nacht wird nichts nachgestellt (`secureAgain` nur, wenn gar nichts steht, AlarmEngine:226-231), die Erklärseite verspricht trotzdem den Ersatzwecker. Wurde er abgelehnt und sind Mitteilungen erlaubt, führt kein Knopf mehr dorthin | auch nachstellen, wenn `system` fehlt und jetzt erlaubt ist; Weg in die Einstellungen anbieten. Test wie `testRefusedBackupIsTriedAgain` |
| K3 | Zeitzone wechselt bei gestelltem Wecker: Ton und Ersatzwecker halten den Zeitpunkt, die Mitteilungen die Uhrzeit (AlarmEngine:522). Wien nach Athen: Mitteilungen klingeln eine Stunde zu früh, nach London eine Stunde zu spät | Zeitzone in den Auslöser schreiben oder nach Wechsel neu planen. Test mit zwei Zonen |
| K4 | Doppelte oder überlappende Nächte werden ohne Hinweis gespeichert und zählen doppelt (MorningEntryView:59-75); ebenso Nächte beliebiger Länge | beim Speichern melden: „Für diese Zeit gibt es schon einen Eintrag“, mit Weg dorthin. Test |
| K5 | „Alle Nächte als Tabelle sichern“ lässt Nächte mit fehlender Bettzeit still weg, samt Gefühl und Notiz (ProfileScreen:48, 312) | mit leerer Bettzeit aufnehmen. Test |
| K6 | Morgens „Später“ getippt: Abends steht statt „Abend notieren“ nur „Letzte Nacht eintragen“ (NightHomeView:340-368). Speichern geht nur mit Gefühl, der heutige Abend ist also gesperrt | ab dem Abend beide Wege zeigen. Test |
| K7 | Titel der Bezahlseite „Sehen Sie, welche Abende Ihnen guttun“ (`plus.title`, 8 Sprachen) behauptet eine Wirkung; der Verlauf sagt „Das kann auch Zufall sein“. Verglichen wird ab je zwei Nächten | „Ihre Abende im Vergleich“ |
| K8 | Hilfeseite spricht noch von „Gute Nacht“ und nennt alte Wege unter „Ich“; der Laden-Text nennt „Ich“ › „Sprache“, sie liegt unter „Einstellungen“. APPREVIEW.md schickt Apples Prüfer für „Log the night“ auf die Sonne, die gestellt kein Knopf mehr ist | nachziehen, vor dem Einreichen Pflicht |
| K9 | **C617.1 fehlt** in `Resources/PrivacyInfo.xcprivacy`; der Kern liest Datei-Zeitstempel (ResultCache:40-65) und hat keine eigene Datei | ergänzen wie bei JagdKarte, Pflicht vor dem Hochladen. Test liest die Datei aus der gebauten App |
| K10 | Klingelt es, während niemand da ist, endet nach 30 Minuten nur der Weckton. Der stille Ton läuft weiter, bis jemand Tintono öffnet (AlarmEngine:381-385), und kostet Akku | danach auch den stillen Ton beenden, Zustand behalten. Test: 31 Minuten später `isHoldingAwake == false` |
| K11 | Schlägt das Sichern fehl (Speicher voll), meldet die App nichts (`try? context.save()`, MorningEntryView:73, AlarmDraft:142). Sehr selten | Blatt offen lassen und melden |

## 4. Nicht prüfbar
Ganze Nacht gesperrt; Abend mit Video, Anruf und Spiel nach dem Stellen; App beendet; iPhone neu gestartet, auch vor dem ersten Entsperren; Ersatzwecker mit „Aufstehen“ und „Schlummern“ bei beendeter App; Kopfhörer; Vibrieren im Hintergrund; Akkuverbrauch; Kauf im Sandbox-Konto. Ergebnis der 117 Tests nur laut Commit-Text. Wartet auf Fotos: „So klingelt der Wecker“ mit und ohne Erlaubnis, Frage nach der Bettzeit, Bezahlseite.


# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut, kein Mac-Lauf gestartet. Geprüft: `c68f98e10` gegen `0e94c8a07`. Quelltext gelesen, Rechenteile (Models, SleepMath, BedSpan, AlarmDraft, MorningDraft, Tabelle) unter Linux übersetzt: 12 der neuen Tests ohne Fehler, dazu eigene Fälle zu Mittagsschlaf, Schicht, sechs Zeitzonenpaaren, Umstellung und vermuteten Zeiten. SwiftData und Ton sind dabei nachgebaut oder weggelassen.

| Lauf | Stand |
|---|---|
| Mac des Inhabers | 140 Tests ohne Fehler, laut Hauptstrang; Protokoll nicht gesehen. Im Quelltext sind es 140 |
| GitHub 52178682094 (Bau und Tests), 52183384560 (Fotos), beide `f13817d23` | warten noch auf einen Mac. App-Code gleich `c68f98e10` |

**Urteil: noch nicht bestanden, wegen eines mittleren Mangels (M1).** Kein schwerer Mangel. N3, N4 und zehn der elf kleinen Mängel sind behoben, N1 und N2 je halb, K11 zum Teil. Keine Funktion verloren. Ist M1 behoben, steht aus Sicht der Funktion nichts Mittleres mehr im Weg.

## 1. Frühere Mängel

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 Mittagsschlaf | halb | 9 bis 18 Uhr: Schnitt bleibt 8 h 00, 23:00 ± 0; „Nicht eintragen“ da; Weckzeit wird keine Vorgabe (AlarmPage:132); Kalender zeigt die Nacht (DiaryView:248). Ab 18 Uhr und vor 9 Uhr unverändert falsch: M1 |
| N2 Lautstärke | halb | Satz in der Liste bei jeder Erlaubnis, 8 Sprachen (AlarmPage:251). Die damals verlangte Mitteilung beim Leiserstellen fehlt, laut Bauer so im Auftrag. Die App sagt die Grenze ehrlich |
| N3 Zeitzone | bestanden | Tokio, New York, Wien in sechs Richtungen: immer 23:00 bis 7:00, Tag 7, Beginn an derselben Stelle, Mittagsschlaf bleibt einer. Flug Wien–New York: echte Dauer. Rest M3 |
| N4 Vermutete Aufstehzeit | bestanden | Alle Wege ohne Tipp liefern „vermutet“ (SleepMath:276, 279, 286, 298, 303; RootView:159, 169); `isUsable` schließt sie aus (Models:146), Tabelle lässt sie leer. Erst „Eintrag speichern“ bestätigt |
| K1 Neustart, einmal | bestanden | AlarmPage:252, `facts.once`; Startseite nennt die Grenze (NightHomeView:241) |
| K2 Ersatzwecker nachstellen | bestanden | AlarmEngine:230-236; Weg in die Einstellungen AlarmPage:345 |
| K3 Mitteilungen auf Reisen | bestanden | fester Zeitpunkt (AlarmEngine:543-549); `nextTriggerDate` prüft WakeTests:221 |
| K4 Überschneidung | bestanden | MorningEntryView:70-79; Rest M4 |
| K5 Tabelle | bestanden | SleepExport; leere Zelle statt fehlender Zeile |
| K6 Abend notieren | bestanden | NightHomeView, ab 17 Uhr beide Wege |
| K7 Titel Bezahlseite | bestanden | in allen Sprachen gleich dem Titel im Verlauf |
| K8 Hilfe, Laden, Apple-Hinweis | bestanden | gegen die App gelesen; Zeichenzahlen in 8 Sprachen nachgezählt, höchstens 4000 |
| K9 C617.1 | bestanden | PrivacyInfo.xcprivacy:26 |
| K10 Akku nach 30 Minuten | bestanden | AlarmEngine:383-411; Schlummern danach hält wieder wach (:297) |
| K11 Sichern misslingt | zum Teil | Morgen-Eintrag bleibt offen und meldet es. Stellen, Aufstehen und Löschen sichern weiter ohne Meldung (AlarmDraft, `insert`, `decline`; NightFlowView:63). Sehr selten |

8 Sprachen: `check_strings.py` „Übersetzungen OK“. Neu gespeichert wird nur die Zeitzone; sie bleibt auf dem iPhone und steht in der Datenschutzseite. Kern, Proxy und Skripte unverändert.

## 2. Die Schwerpunkte

**Alte Einträge am Tag als Mittagsschlaf.** Nichts wird gelöscht oder umgeschrieben, die Einstufung wird bei jedem Lesen neu berechnet. Nachgerechnet: Tagschlaf nach der Nachtschicht zählt weiter, wenn er vor 9 Uhr beginnt (8:30 bis 15:00) oder mindestens vier Stunden dauert (9:30 bis 14:00). Ein echter Tagschlaf von 9:30 bis 13:00 fällt dagegen **still** aus Schnitt, Vergleich, PDF und Kalender. Zu sehen ist es nur im Tagebuch („Mittagsschlaf“) und im geöffneten Eintrag („Zählt nicht in Schnitt …“), nicht im Verlauf: M2. Umstellen geht, aber nur einzeln.

**Alte Daten.** Alle vier neuen Felder haben Vorgabewerte, das ist für die Datenbank die einfache, verlustfreie Art der Umstellung. Alte Einträge gelten nicht als vermutet. Eine laufende Nacht beim Update bekommt ihre Zeitzone, bevor sie fortgesetzt wird (RootView:79-80). Kein Test öffnet aber eine echte Datei der alten Fassung, alle laufen im Arbeitsspeicher.

**Wecker.** Keine Änderung macht ihn unzuverlässiger. Beim Nachstellen (K2) wird der alte Schutz nicht vorher abgebaut, die Mitteilungen werden mit derselben Kennung ersetzt. Die 30-Minuten-Grenze gilt ab der jeweils geltenden Weckzeit, auch nach dem Schlummern. Einziger Unterschied: Kommt die App erst mehr als 30 Minuten nach der Weckzeit wieder zu sich, bleibt sie still; vorher klingelte sie höchstens einen Takt von 5 Sekunden. Ein Mittagswecker übernimmt seine Zeit direkt vom Blatt, nicht aus der Vorgabe (RootView:110-118, ProfileScreen:76, NightFlowView:34).

**Zeitumstellung.** Frühjahr 7 h, Herbst 9 h, Tag und Beginn stimmen. 2:30 am Umstellungstag im Frühjahr wird 3:30, richtig, weil es 2:30 nicht gibt.

**Vier geänderte Erwartungen** (StellenTests:282-283, WakeTests:121-122): nicht abgeschwächt. Die Uhrzeiten sind dieselben, verlangt wird zusätzlich „vermutet“. Das ist richtig, niemand hatte „Aufstehen“ getippt. Der Fall mit Tipp am Ersatzwecker gilt weiter als belegt. Kein Test entfernt.

## 3. Mängel

### M1, mittel: Schläfchen nach Feierabend und am frühen Morgen zählen weiter als Nacht (Rest von N1)
- **Alltag:** wer sich nach der Arbeit um 18 oder 19 Uhr kurz hinlegt; bei manchen mehrmals pro Woche. Die Grenze 9 bis 18 Uhr stammt aus der letzten Nachprüfung, der Bauer hat sie richtig umgesetzt. Sie ist zu eng.
- **Ablauf A:** Sieben Nächte 23 bis 7 Uhr und zwei Schläfchen 18:30 bis 19:15, mit „Bettzeit merken“. Nachgerechnet: „Im Bett“ 6 h 23 statt 8 h 00, Zubettgehzeit 22:00 ± 112 Minuten statt 23:00 ± 0, auch im PDF. Bei 8:30 bis 9:15 Uhr: 1:07 ± 237 Minuten.
- **Ablauf B:** Um 18:30 Wecker auf 19:15, ohne „Bettzeit merken“: Vorschlag 11:30 Uhr, „7 h 45 im Bett“, mit dem Satz über gestern. 19:15 wird zur neuen Vorgabe; abends steht „Wecker auf 19:15 stellen“ da. „Nicht eintragen“ hilft beim Eintrag, nicht bei der Vorgabe.
- **Dazu:** Der Schalter „Mittagsschlaf“ ist bei solchen Einträgen erst nach Tipp auf die Zeiten zu sehen (MorningEntryView:480).
- **Lösung:** Beginn etwa 6 bis 21 Uhr und kürzer als vier Stunden, ab 18 Uhr nur, wenn man vor 23 Uhr wieder auf ist. Den Schalter bei jedem Schlaf unter vier Stunden zeigen. Den Namen prüfen, abends passt „Schläfchen“ besser als „Mittagsschlaf“.
- **Test:** 18:30 bis 19:15 und 8:30 bis 9:15 ändern den Schnitt nicht; Wecker 18:30 auf 19:15 lässt die Vorgabe 7:00; 22:30 bis 1:30 und 20:30 bis 0:00 bleiben Nacht.

### Kleine Mängel

| Nr. | Ablauf und Ursache | Lösung und Test |
|---|---|---|
| M2 | Schichtarbeit, fünfmal 9:30 bis 13:00: Der Verlauf sagt „Noch keine Nacht in diesem Zeitraum“, obwohl fünf Einträge im Tagebuch stehen; im Kalender sehen die Tage leer aus und bieten 23 bis 7 Uhr zum Nachtragen an. Kein Hinweis, warum. Die Wahl „Nacht“ muss bei jedem Eintrag neu getroffen werden. Selten, dann dauerhaft | Zeile im Verlauf, auch im leeren: „5 Mittagsschläfe nicht mitgezählt“, mit Weg zum Tagebuch. Test: Anzahl der weggelassenen Einträge |
| M3 | Wird die neue Fassung zum ersten Mal auf einer Reise geöffnet, bekommen alle alten Einträge die Zeitzone des Reiseziels, dauerhaft (Models:219-230). Nachgerechnet: Wien 23:00 steht nach der Rückkehr als 7:00 da. Vorher war das nur während der Reise falsch. Einmalig, die App ist noch nicht im Laden: heute ohne Schaden | Vor dem ersten Verkauf hinnehmbar. Sonst Zeitzone im Eintrag änderbar machen |
| M4 | Einträge, die sich schon früher überschnitten, lassen sich nicht mehr ändern, auch nicht nur Gefühl oder Notiz: Die Meldung kommt bei jedem Speichern. „Vorhandenen Eintrag öffnen“ verwirft zudem ohne Rückfrage, was gerade getippt wurde (MorningEntryView:310) | nur prüfen, wenn Zeiten neu oder geändert sind; vor dem Wechsel fragen. Test: zwei alte Doppelte, Notiz ändern, speichern geht |
| M5 | „Nicht eintragen“ steht auch bei einer echten Nacht direkt unter „Weiter“ und löscht sie ohne Rückfrage; die Abend-Notizen sind mit weg (AlarmDraft, `decline`) | bei Nächten nachfragen oder die Notizen zurücklegen wie bei `backToSet`. Test |
| M6 | Mittagsschlaf über „Nacht ohne Wecker“: Die Abend-Notiz wandert an den Mittagsschlaf und fehlt der Nacht (AlarmDraft, `beginWithoutAlarm`). Ebenso bei Wecker 10:00 auf 13:50 mit Schlummern bis 14:10: Der Schlaf zählt dann als Nacht | Notizen erst beim Aufstehen zuordnen; Art nach der gestellten Weckzeit bestimmen. Test je Fall |

Test, der noch fehlt: eine auf die Platte geschriebene Datenbank der alten Fassung mit der neuen öffnen, Anzahl und Uhrzeiten vergleichen.

## 4. Wartet auf Fotos
Vorschlag Mittagsschlaf, Aufstehzeit fehlt, Mittagsschlaf im Tagebuch, unterer Teil von „So klingelt der Wecker“. Ohne bestelltes Foto: Startseite mit beiden Wegen am Abend, Startseite bei nur Mitteilungen, Meldung bei Überschneidung.

## 5. Nicht prüfbar
Übersetzung auf dem Mac und Testprotokoll; Aktualisierung einer echten alten Datenbank; Ersatzwecker nach Neustart des iPhones; Mitteilung nach Zeitzonenwechsel am Gerät; Uhrzeit-Auswahl in fremder Zeitzone; Ton über Nacht, Akku nach 30 Minuten; voller Speicher; Kauf.


# 28.12., Funktion nach Lauf 2

Frischer Prüfer, nichts gebaut, kein Mac-Lauf gestartet. Geprüft: `9dadd9c94` gegen `c68f98e10`. Alle Änderungen gelesen. Rechenteile unter Linux übersetzt (SwiftData, Ton und Bildschirme nachgebaut oder weggelassen): 23 der 34 Tests aus `FunktionTests` ohne Fehler, dazu eigene Fälle und 4000 zufällige Tagebücher.

| Lauf | Stand |
|---|---|
| Mac des Inhabers | 151 Tests ohne Fehler, laut Hauptstrang; Protokoll nicht gesehen. Im Quelltext sind es 151 |
| GitHub 52186349314 (Fotos), `600585959` | wartet auf einen Mac. App-Code gleich `9dadd9c94`. Kein Lauf mit Bau und Tests zu diesem Stand |

**Urteil: bestanden.** Kein schwerer und kein mittlerer Mangel. M1 bis M6 sind im Kern behoben, K11 bis auf Randfälle. Sieben kleine Mängel, R1 zuerst. Keine Funktion verloren.

## 1. Gemeldete Mängel

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M1 Schläfchen zu jeder Uhrzeit | bestanden | Woche 23 bis 7 Uhr plus je ein Schläfchen um 7:30, 8:30, 13:00, 18:30, 19:45, 20:30 oder 21:00: immer 8 h 00, 23:00 ± 0, sieben Nächte in Schnitt, PDF und Kalender. Wecker 18:30 auf 19:15: Vorschlag 18:30, Vorgabe bleibt 7:00 (AlarmDraft, `suggestedBedtime`, `isForNap`). Schalter bei jedem Schlaf unter vier Stunden (MorningEntryView, `showsKind`) |
| M2 Schichtarbeit, Hinweis | bestanden | 9:30 bis 13:00 zählt in Schnitt, PDF und Kalender. „Nicht mitgezählt“ mit Weg ins Tagebuch, auch im leeren Verlauf (TrendView, `left`, `leftRow`) |
| M3 Falsche Zeitzone | bestanden | Zeitpunkte bleiben, nur die Lesart wechselt (`foreignZone`, `use`). Rest R6 |
| M4 Alte Überschneidungen | bestanden | `hasNewTimes`; Rückfrage vor dem Wechsel nur, wenn etwas eingegeben ist |
| M5 „Nicht eintragen“ | bestanden | Rückfrage auf beiden Wegen; Notizen zurück, am nächsten Abend verfallen |
| M6 Notizen, Schlummern | bestanden | nachgerechnet: Schlaf 20:30 bis 21:15, die Notiz steht danach der Nacht zur Verfügung. Rest R3 |
| K11 Sichern misslingt | bestanden | alle im letzten Bericht genannten Wege melden es (`DiaryStore`, `SaveAlert`); Löschen ganz oder gar nicht. Rest R7 |
| N2 Lautstärke | entschieden | der ehrliche Satz steht unverändert da |

## 2. Die Schwerpunkte

**Schnitt, PDF, Kalender und Verlauf** benutzen dieselbe Einstufung (`SleepDays.naps`). Zufallsprobe: Eintrag und Liste sagen immer dasselbe, das PDF lässt nichts zusätzlich weg, der Schalter wirkt immer auf den geöffneten Eintrag. Einzige Abweichung ist der Kalender, er zeigt je Tag nur einen Eintrag (R2).

**Reihenfolge und spätere Änderungen.** Die Reihenfolge des Eintragens ist egal (je Fall 20-mal gemischt). Es wird bei jedem Lesen neu gerechnet: Siesta 14:00 bis 16:15 zählt allein, nach dem Nachtragen der Nacht ist sie ein Schläfchen.

**Zwei etwa gleich lange Blöcke, Neugeborenen-Nächte.** Nur der längste zählt, bei Gleichstand der frühere. 23:00 bis 2:30 und 3:30 bis 7:00 ergibt „im Bett 3 h 30“; 22 bis 1, 2 bis 4:30 und 5:30 bis 8 Uhr ergibt 3 h 00. Der Rest steht unter „Nicht mitgezählt“ und lässt sich umstellen: R1.

**`testShiftWorkersChooseTheKindThemselves`.** Die umgekehrte Erwartung ist richtig: 10 bis 13 Uhr als einziger Schlaf ist der Hauptschlaf, so gewollt. Nicht abgeschwächt, der Test prüft jetzt beide Richtungen und zusätzlich den Fall neben einer Nacht. Zwei alte Prüfungen fielen weg (9 bis 15 Uhr und 23 bis 1 Uhr sind eine Nacht); beides gilt weiter, der zweite Fall ähnlich in `testOnlySleepOfTheDayCountsAlsoWhenShort`. Die drei anderen geänderten Tests erwarten dasselbe wie vorher. Kein Test entfernt.

**Alte Datenbank.** `testDiaryFileOfTheOldVersionOpensUnchanged` schreibt eine echte Datei. Der Aufbau darin stimmt Feld für Feld mit `0e94c8a07` überein. Läse die neue Fassung sie nicht, wäre die Liste leer und der Test rot. Seit `c68f98e10` ist kein Feld dazugekommen.

**Wecker.** `AlarmEngine.swift` und `SystemAlarm.swift` sind unverändert. Gesichert wird beim Stellen, Ändern und „Bettzeit merken“ erst, wenn der Wecker schon läuft; misslingt es, läuft er weiter.

Übersetzungen in 8 Sprachen OK, C617.1 vorhanden, Kern, Proxy und Skripte unverändert. Nichts Neues verlässt das Gerät. Erinnerung zwei Tage vor Ende des Gratis-Tests ist drin (PlusScreen:411).

## 3. Mängel, alle klein

| Nr. | Alltag, Ablauf, Ursache | Lösung und Test |
|---|---|---|
| R1 | **Unterbrochene Nacht.** Trifft nur, wer nachts „Ich bin wach“ tippt und danach neu beginnt; wer die Nacht laufen lässt, ist nicht betroffen. 22 bis 3 und 4 bis 7:30 Uhr: Der zweite Teil heißt „Schläfchen“ und fehlt im Schnitt. Das PDF für den Arzt sagt nur allgemein „Schläfchen sind nicht enthalten“, nicht wie viele. Bei zwei Blöcken unter vier Stunden macht das Umstellen des einen den anderen ohne Hinweis zum Schläfchen; erst wenn beide umgestellt sind, zählen beide, dann als zwei Nächte zu 3 h 30 | Teile, die zwischen etwa 20 und 9 Uhr liegen und höchstens zwei Stunden auseinander sind, als eine Nacht rechnen, oder mindestens die Zahl der weggelassenen Einträge ins PDF und beim Umstellen den anderen Teil als Nacht behalten. Test: beide Blöcke, einer umgestellt, beide zählen |
| R2 | Abends 20:30 bis 22:45 eingenickt: Bis die folgende Nacht eingetragen ist, zählt das als Hauptschlaf (Schnitt 5 h 08 statt 8 h 00 bei einer Nacht davor) und verdeckt im Kalender die echte Nacht desselben Tages. Am nächsten Morgen stimmt alles wieder; wird die Nacht nie eingetragen, bleibt es | im Kalender den Tag aus `SleepDays` nehmen statt des Aufstehtags. Test: `byDay` zeigt die Nacht |
| R3 | Derselbe Schlaf ab zwei Stunden, oder ein kürzerer über Mitternacht: Die Abend-Notiz bleibt an ihm hängen und fehlt der Nacht (Rest von M6, `NightStart.getUp`) | Notizen zurücklegen, sobald der Eintrag zum Schläfchen wird. Test: 20:30 bis 22:45, dann Nacht |
| R4 | Nacht nicht eingetragen, aber eine Siesta ab zwei Stunden: Sie zählt als Hauptschlaf (zwei Nächte 23 bis 7 Uhr plus 14:00 bis 16:15: im Bett 6 h 05, Beginn 20:00 ± 255 Minuten). Folge der gewollten Regel, sichtbar und umstellbar | hinnehmbar |
| R5 | Wer regelmäßig weniger als vier Stunden vor dem Klingeln stellt (Gastronomie, 3:10 auf 6:30 Uhr), dessen Weckzeit wird nie zur Vorgabe, ohne Hinweis. Vorher galt das nur tagsüber | nachts zwischen 0 und 5 Uhr die Zeit merken, wenn sie zweimal gleich gestellt wurde. Test |
| R6 | Der Ort der Zeitzone steht immer in der Form der Systemkennung: „Auf Vienna umstellen“ auch in der deutschen Fassung (MorningEntryView, `city`) | Ortsnamen von iOS in der App-Sprache nehmen. Test: Europe/Vienna ergibt „Wien“ |
| R7 | Speicher voll und „Nacht abbrechen“: Die Nacht bleibt samt Weckzeit stehen, beim nächsten Öffnen läuft der abgebrochene Wecker wieder (NightFlowView, `cancel`; RootView, `continueOpenNight`). Extrem selten; der Text spricht vom Sichern, nicht vom Abbrechen | vor dem Löschen die Weckzeit aus der Nacht nehmen |

Ohne Test sind weiter die Rückfragen aus M4 und M5 und die Anzeige der Meldung bei vollem Speicher; am Quelltext schlüssig. Vor dem Einreichen offen: Name, Anschrift und E-Mail auf Hilfe- und Datenschutzseite.

## 4. Wartet auf Fotos
Verlauf mit „Nicht mitgezählt“, Tagebuch bei Schichtarbeit, Meldung bei Überschneidung, Vorschlag Schläfchen, Schläfchen im Tagebuch, Aufstehzeit fehlt. Ohne bestelltes Foto: die beiden Rückfragen, Zeitzonen-Zeile, Meldung bei vollem Speicher.

## 5. Nicht prüfbar
Testprotokoll vom Mac; echte ältere App auf dem iPhone aktualisieren; Wecker über Nacht, nach Neustart, mit Kopfhörern; Mitteilung nach Zeitzonenwechsel am Gerät; voller Speicher; Kauf.
