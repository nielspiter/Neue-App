# Zyklus (Calendula), Nachprüfung

# 28.12., Funktion nach Umbau

Frischer Prüfer, nichts gebaut. Nur Funktion, keine Design-Noten. Quelltext der App gelesen; Vorausschau, Tagebuch, Fortführen der Periode, Muster, Sicherung, Zeitzonen und Erinnerungstage mit dem Quelltext der App unter Linux nachgerechnet (Datenbank dabei durch eine einfache Liste ersetzt). Kein iPhone, kein Mac. Frühere Funktionsberichte zu dieser App gibt es nicht.

| Stand | Commit | Beleg |
|---|---|---|
| Letzter grüner Prüflauf bei GitHub | `3bd2ed16b` (19.12., Zweig `claude/zyklus-lauf`) | Lauf 50483215958 grün, Kern-Tests übersprungen. Vor dem Umbau |
| Letzter Stand mit grünen Tests laut Commit-Text | `70b2a4af8` (26.12., 05:16) | „96 Tests grün“, kein Lauf dazu bei GitHub |
| **Geprüft, jüngster Stand** | **`95b4ee1aa`** (26.12., 05:36) | ein Commit später, „ungetestet“; geändert nur Zeichnung der Pflanze und ein Text. 96 Tests im Quelltext, kein Prüflauf |

Pfade liegen unter `Apps/Zyklus/Sources/` oder `Sources/Views/`. „alt“ = `a2e290256` (19.12., vor dem Umbau).

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Hauptfunktion verloren, nirgends „sichere Tage“ oder Verhütung. Der Umbau hat vieles verbessert (Vorhersage immer als Spanne, kein erfundener Zyklus bei Verspätung, Reise, Pille, Wiedereinlesen, neutrale Mitteilungen). Es bleiben vier mittlere Mängel (N1 bis N4): einer davon ist durch den Umbau entstanden, bei ihm trägt die App selbst Blutungstage ein.

## 1. Funktionen vorher und heute

| Funktion vor dem Umbau | Heute | Ergebnis, Beleg |
|---|---|---|
| Periode mit einem Tipp, Rückgängig | da; Rückgängig bleibt den ganzen Tag, die Stärke wird nicht mehr erfunden (alt: immer „mittel“) | bestanden, Diary:56-114, `testUndoIsRememberedForTheDay` |
| Periode beenden | da, fragt jetzt nach dem letzten Tag, lässt sich zurücknehmen | bestanden, TodayView:333-352, Diary:164-172 |
| Laufende Periode zählt weiter | jetzt auch nach mehreren Tagen ohne Öffnen | Funktion da, **Fehler N1** |
| Eintragen: 38 Merkmale, Notiz, Temperatur, „nein“ | da, dazu „Wie gestern“, Warnung bei falscher Temperatur, Rückfrage beim Tageswechsel | bestanden, EntryView:421-463 |
| Kalender, Periodentage ändern, nachtragen | da; Nachgetragenes und Gelöschtes rechnet sofort neu | bestanden, CalendarView:420-433; Rest K4 |
| Kalender zeigt die erwarteten Periodentage (Beginn und Dauer) | zeigt nur noch mögliche Anfänge; die Dauer steht hinter dem Info-Zeichen | kleiner Verlust, ehrlicher als vorher |
| Verlauf, Muster (Premium), Tabelle, Bericht PDF/CSV | da; gratis jetzt drei abgeschlossene Zyklen und der laufende (alt: drei samt laufendem) | bestanden, Report:17-23; Rest N4, K7 |
| „Heute“: letzte Einträge, Phase heute, nächste Erinnerung | nur noch der letzte Eintrag als Blatt; Phase hinter dem Info-Zeichen; Erinnerung unter „Ich“ | klein, nichts Versprochenes verloren |
| Erinnerungen Periode, fruchtbare Tage, Pille | da; anfangs aus, neutraler Text, Vorschau | bestanden, ReminderPlan; Rest K6 |
| Sprache, Daten löschen, Abo verwalten, Quellen | da, dazu Sicherung einlesen | bestanden, MeView |

Weiter nicht gebaut und im Store-Text nicht behauptet: Apple Health (APP.md „Runde 2“; keine Berechtigung im Projekt, der Hinweis „folgt später“ ist aus der App entfernt).

## 2. Schwerpunkte

| Punkt | Ergebnis | Beleg |
|---|---|---|
| Nächste Periode immer als Spanne | bestanden | Plant:15-27: mindestens ±1 Tag, ohne zwei Zyklen ±3; bei 24 bis 40 Tagen „19 – 35 Tage“ nachgerechnet |
| Sehr kurze und lange Zyklen (15 bis 60) | bestanden, darunter und darüber gilt die Angabe aus dem Fragebogen | nachgerechnet 14, 15, 18, 21, 45, 60, 61 |
| Fehlende Periode | **nicht bestanden, N2** | CycleMath:128, 206 |
| Fruchtbare Tage bei Schwankungen | **nicht bestanden, N3** | CycleMath:257-262, 280-284 |
| Überfällig: ehrlich weiterzählen, keine fruchtbaren Tage | bestanden | CycleMath:247-262, `testLateForecastStaysHonest` |
| Positiver Test hält Vorausschau und Erinnerungen an | bestanden, Rest K3 | Diary:199-203, TodayView:257 |
| Pille: keine fruchtbaren Tage (Erinnerung an oder Eintrag in 35 Tagen) | bestanden | Models:282-289, `testPillHidesFertileDays` |
| Nie als Verhütung | bestanden, in allen 8 Sprachen | `note.estimate`, `cal.legend.note`, `today.fertile.until`, `rem.fertile.body`, PDF-Fuß, Pflanze (PlantView:448) |
| Nachtragen, Ändern, Löschen rechnet neu | bestanden | nachgerechnet: Oktober löschen macht aus [28, 28, 28] erst [28, 56], neu gesetzt [28, 26, 30]; Mitteilungen planen mit neu, RootView:24-28, 65 |
| Monats- und Jahreswechsel, Schaltjahr | bestanden | 6 Jahre Tag für Tag gerechnet, `testRangeOverNewYearHasNoYears` |
| Zeitumstellung | bestanden in Europa, USA, Australien, Neuseeland; Rest K5 | nachgerechnet |
| Reise | bestanden | Wien, Tokio, Los Angeles, Kiritimati, Wien: alle Tage gleich, eine Periode; Diary:33-46 |
| Über Mitternacht offen | bestanden | RootView:58-81 |
| Nur auf dem iPhone, kein Netz | bestanden | kein Netzaufruf in der App, Datenblatt und Datenschutzseite stimmen; C617.1 und CA92.1 im Datenschutz-Manifest |
| Alles löschen | bestanden | CycleStore:76-88 (Einträge, Einstellungen, geplante und angezeigte Erinnerungen, Geburtsjahr, Sprache, Datei zum Teilen), `testDeleteAllRemovesEverything` |
| App-Sperre | nicht vorhanden, nirgends versprochen, siehe K1 | keine Fundstelle |
| Ärztlicher Rat ohne Diagnose | bestanden bei ausbleibender Periode, positivem Test, starken Schwankungen; Rest K2 | LateText, HistoryView:173-178 |
| Alter ab 16, kein vorgewähltes Jahr | bestanden (Selbstauskunft nach Geburtsjahr) | StartFlow:141-147 |
| Kauf: Preise nur von Apple, Abbuchungstag, Erinnerung zwei Tage vor Testende mit Weg zum Kündigen | bestanden | CyclePaywall:365-379, 427-431; Text in 8 Sprachen „in zwei Tagen“ |
| Gratis-Grenzen wie versprochen | bestanden | HistoryView:148, 640, 690; CSV-Sicherung immer gratis, MeView:326 |

## 3. Mängel

### N1, mittel: Die App trägt Blutungstage ein, die niemand eingetragen hat (durch den Umbau entstanden)
- **Ablauf A:** Am 20.12. über „Eintragen“ drei Tage nachtragen: 10. mittel, 11. mittel, 12. leicht. Beim nächsten Öffnen stehen auch der 13. und 14. als „Periode, eingetragen“ im Kalender.
- **Ablauf B:** Zwischenblutung am 13.12. mit „leicht“ eintragen. Beim nächsten Öffnen sind daraus fünf Tage Periode geworden (13. bis 17.).
- **Ablauf C:** Bei einer längst beendeten Periode (1. bis 5.) den 1. auf „keine Blutung“ berichtigen. Beim nächsten Öffnen kommt der 6. dazu. Ebenso, wenn man vor eine kurze Periode einen Tag davorsetzt.
- **Folge:** falsche Periodendauer im Verlauf und im Bericht für die Ärztin, ohne Hinweis. Alle drei Abläufe nachgerechnet. Über „Periodentage ändern“ im Kalender passiert es nicht, dort lassen sich die Tage auch dauerhaft wieder entfernen.
- **Häufigkeit:** jedes Mal beim Nachtragen über „Eintragen“, wenn die Periode kürzer war als im Fragebogen angegeben.
- **Ursache:** `continueOpenPeriod` füllt jede letzte Periode ohne Ende-Vermerk bis zur üblichen Dauer auf (Diary:125-146). `save` (Diary:207-225) setzt für vergangene Tage keinen Vermerk, und der Vermerk hängt am ersten Tag: Verschiebt sich der Beginn, geht er verloren. Alt wurde nur ergänzt, wenn gestern noch Periodentag war, und nur heute.
- Dazu gehört: Die Dauer aus dem Fragebogen, nach der aufgefüllt wird, lässt sich nach der ersten Periode nicht mehr ändern (MeView:226). Wer 5 angegeben hat, aber 3 Tage blutet, muss jeden Monat rechtzeitig „Periode beendet“ tippen.
- **Lösung:** Nach dem Speichern eines vergangenen Tages die Periode als beendet vermerken, wenn sie nicht bis gestern oder heute reicht. Den Vermerk mitnehmen, wenn sich der Beginn verschiebt. Zum Auffüllen den eigenen Durchschnitt nehmen, sobald es zwei Perioden gibt.
- **Test:** die drei Abläufe mit `Diary.save`, danach `continueOpenPeriod`: Die Tage bleiben, wie sie eingetragen sind. Heute prüft kein Test diesen Weg.

### N2, mittel: Ein vergessener Eintrag verschiebt die Vorausschau um Tage, bis zu sechs Zyklen lang (war alt auch so)
- **Ablauf:** Vier Zyklen mit 28 Tagen, dann eine Periode vergessen (Abstand 56). Nachgerechnet: Mittel 34 statt 28, Spanne „23 – 51 Tage“ statt „22 – 24“, fruchtbare Tage 16. bis 22.12. statt 10. bis 16.12. Der wahrscheinliche Eisprung am 15.12. liegt damit außerhalb. Mit Kinderwunsch zeigt „Heute“ den falschen Beginn groß an.
- **Ursache:** Für den Durchschnitt gelten Längen bis 60 Tage (CycleMath:128). Der Verlauf nennt schon ab 46 Tagen „vielleicht fehlt hier eine eingetragene Periode“ (Estimates:17), rechnet aber trotzdem damit. „Heute“ sagt nichts davon. Dasselbe trifft nach einer frühen Fehlgeburt zu: Zyklus mit positivem Test, 56 Tage, Mittel 35.
- Milderung: Wer den Hinweis im Verlauf findet und nachträgt, bekommt sofort die richtige Rechnung.
- **Lösung:** Einen Zyklus nicht mitrechnen, wenn er einen positiven Test enthält oder wenn er über 45 Tage lang und mindestens anderthalbmal so lang ist wie der mittlere (Median) der übrigen. Wer wirklich lange Zyklen hat, behält sie so. Auf „Heute“ hinter dem Info-Zeichen sagen, dass einer fehlt, mit Weg zum Nachtragen.
- **Test:** [28, 28, 28, 28, 56] ergibt 28; [50, 52, 56] ergibt 53; Zyklus mit positivem Test zählt nicht.

### N3, mittel: Fruchtbare Tage bleiben auch bei stark schwankenden Zyklen genau sieben Tage (war alt auch so)
- **Ablauf:** Zyklen von 24, 35, 28, 40, 26 und 31 Tagen. Die Periode zeigt die App ehrlich als „19 – 35 Tage“, die fruchtbaren Tage aber fest als 13. bis 19.12. Nach derselben Regel (14 Tage vor der Periode) lag der Eisprung nur in 3 von 6 dieser Zyklen in diesem Fenster; bei 21 bis 45 Tagen in 2 von 6. Möglich wäre 6. bis 28.12. Bei Kinderwunsch steht groß eine einzelne Zahl bis zum Beginn.
- **Folge:** Mit Kinderwunsch verpasst man Tage, ohne Kinderwunsch wirken die Tage daneben unfruchtbar. „Geschätzt“ und „nicht zur Verhütung“ stehen da, die Unsicherheit nicht.
- **Häufigkeit:** jede Nutzerin mit mehr als etwa 7 Tagen Schwankung, in jedem Zyklus.
- **Ursache:** Das Fenster hängt nur am Mittelwert (CycleMath:257-262, 280-284). `nextRange` für Schwankungen über 7 Tage wird gerechnet, aber nirgends benutzt.
- **Lösung:** ab mehr als 7 Tagen Schwankung das Fenster vom kürzesten bis zum längsten Zyklus rechnen und so zeigen, oder keine fruchtbaren Tage nennen und den Grund sagen („Deine Zyklen schwanken zu stark dafür“), mit Hinweis auf LH-Test und ärztlichen Rat. In Kalender, „Heute“ und Erinnerung gleich.
- **Test:** Für die Reihe oben enthält das Fenster alle sechs Eisprünge; für [28, 29, 28, 30, 29] bleibt es bei sieben Tagen.

### N4, mittel: Muster (Premium) und Bericht zeigen die Pille als häufigste „Beschwerde“ (war alt auch so)
- **Ablauf:** Wer täglich „Pille genommen“ einträgt, sieht unter „Was vor der Periode wiederkehrt“ „Pille genommen, 5 von 5 Zyklen“, groß obenan, sobald keine Beschwerde in allen fünf notiert ist. Nachgerechnet; im PDF steht unter „Häufigste Merkmale“ in jeder Zeile „Pille genommen“ zuerst. Ebenso „Sex ohne Schutz“, „LH-Test negativ“ und „gut geschlafen“.
- **Folge:** Die bezahlte Auswertung zeigt etwas Nutzloses statt der versprochenen Beschwerden. Außerdem steht Intimes im PDF, ohne dass die Vorschau es zeigt: Sie nennt je Zyklus nur Länge und Dauer (HistoryView:737-740).
- **Ursache:** gezählt wird jedes Merkmal außer „kein Ausfluss“ (Estimates:161, CycleMath:119, Report:36).
- **Lösung:** nur Stimmung, Körper, Schlaf und Verdauung zählen (`RepeatSuggestion.groups` gibt es schon). Im PDF ebenso, oder die Merkmale in der Vorschau zeigen.
- **Test:** 28 Tage Pille und zweimal Heißhunger in fünf Zyklen: erste Zeile Heißhunger, Pille kommt nicht vor.

### Kleine Mängel

| Nr. | Mangel | Lösung, Test |
|---|---|---|
| K1 | Keine Sperre mit Face ID oder Code, und in der Übersicht der offenen Apps bleibt der Inhalt sichtbar. Die Datenbank ist nach dem ersten Entsperren des iPhones lesbar (Voreinstellung von Apple, kein eigener Schutz). Nicht versprochen, bei diesen Daten aber sinnvoll | Schalter „Mit Face ID öffnen“ unter „Ich“, Inhalt beim Wechseln der App verdecken, Datenbank mit vollem Dateischutz. Prüfung am Gerät |
| K2 | Kein Rat zur Ärztin bei gleichmäßig zu kurzen (18, 18, 18) oder zu langen Zyklen (45, 45, 45): Der Satz mit „kürzer als 21 oder länger als 35 Tage“ erscheint nur, wenn die Zyklen um mehr als 7 Tage schwanken (HistoryView:176). Auch bei sehr langer Blutung kein Hinweis | Bedingung um „mindestens zwei Zyklen unter 21 oder über 35“ und lange Blutung ergänzen; Test mit diesen Reihen |
| K3 | Vorausschau nach einer Schwangerschaft ohne neue Periode fortgesetzt: „273 Tage später als geschätzt“ und „dreimal ausgeblieben“. Nach langer Lücke rechnet die App mit den alten Zyklen weiter, ohne es zu sagen. War der positive Test ein Fehltipp und wird gelöscht, bleibt „Du hast einen positiven Test eingetragen“ stehen, bis man selbst fortsetzt | Beim Fortsetzen nach der ersten Periode danach fragen; nach mehr als 60 Tagen Lücke „mit Zyklen von vor …“ dazusagen; Pause aufheben, wenn der auslösende Test gelöscht wird |
| K4 | Einen Tag mit Schmierblutung im Kalender als Periodentag antippen: Er zählt als Periode, sieht aber weiter aus wie Schmierblutung (Diary:239-241, Estimates:99) | beim Setzen die Schmierblutung entfernen wie bei „Periode hat begonnen“ |
| K5 | In Ländern, die um Mitternacht umstellen (Chile, Kuba, Libanon, Ägypten), wird an einem Tag im Jahr ein Tag zu wenig gezählt. Beginnt die Periode in Chile genau am 6.9.2026, zählen vier statt fünf Tage | Tage mittags vergleichen (12 Uhr statt Mitternacht); Test mit `America/Santiago` |
| K6 | Die Erinnerung kommt zwei Tage vor dem mittleren Tag. Bei 24 bis 40 Tagen ist das der 30.12., möglich ist die Periode ab dem 25.12. Eine schon angezeigte Mitteilung bleibt stehen, auch wenn die Periode inzwischen eingetragen ist | zwei Tage vor dem frühesten Tag; `removeDeliveredNotifications` beim Neuplanen nach einem Eintrag |
| K7 | Verlauf und Tabelle enden nach sechs Zyklen, auch mit Premium (HistoryView:23, 40). Der Store-Text sagt „jeder Zyklus als Stiel im Verlauf“ | Tabelle über alle Zyklen, oder Text „deine letzten Zyklen“ |
| K8 | Sicherung in Excel geöffnet und gespeichert: Tage mit deutschem Datum fallen beim Einlesen still weg („Keine neuen Tage in dieser Datei“). Ziel und Werte aus dem Fragebogen sind nicht in der Sicherung | auch „31.12.2026“ lesen, übersprungene Zeilen nennen; Test mit geändertem Datum |
| K9 | Schlägt das Speichern fehl (Speicher voll), schließt sich das Blatt wie nach Erfolg (`try? context.save()`, Diary, überall) | Fehler melden, Blatt offen lassen |
| K10 | Wird die App beim Teilen beendet, bleibt die Datei (PDF oder CSV) bis zum nächsten Teilen im Zwischenspeicher, verschlüsselt solange das iPhone gesperrt ist | `SharedFile.removeAll()` auch beim Start |

## 4. Tests und Texte
- Tests: alt 52, heute 96. 18 alte sind weg; nach ihren Namen prüften sie Bogen, Lineal, alte Legende, alte Achse und alte Textzeilen, die es nicht mehr gibt. In drei gebliebenen ist etwas geändert: `testProjectedCalendarDays` prüft keine erwarteten Periodentage mehr (die zeigt der Kalender nicht mehr), einer die alte Achse nicht mehr, einer prüft jetzt mehr. Keine Abschwächung bei gebliebenen Funktionen.
- 8 Sprachen: `check_strings.py` meldet „Übersetzungen OK“; die Warnungen betreffen andere Apps.
- Mängelsatz „Erinnerung vor Testende zu spät“ aus ABLAUF: in Kern, Bezahlseite und Text behoben.

## 5. Nicht prüfbar
- Bau und Tests des heutigen Stands: kein Prüflauf bei GitHub, letzter grüner vor dem Umbau.
- Zustellung der Mitteilungen, echter Kauf, Übernahme alter Daten in die neue Datenbankfassung, Datei-Auswahl: nur am Gerät.
- Wartet auf Fotos: alle Bildschirme nach dem Umbau, auch in größter Schrift.
- Vor dem Einreichen weiter beim Inhaber: Ja zu den fruchtbaren Tagen, Marke, Anschrift in der Datenschutzerklärung.
