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
