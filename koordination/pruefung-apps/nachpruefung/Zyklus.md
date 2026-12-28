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

# 28.12., Funktion nach Lauf 1

Frischer Prüfer, nichts gebaut. Geprüft: `a4a53b37c` (Zweig `claude/zyklus-leitbild`) gegen `95b4ee1aa`. Nur Funktion, keine Design-Noten. Spätere Commits (nur Fotofälle) gehören nicht dazu. Pfade liegen unter `Apps/Zyklus/Sources/` oder `Sources/Views/`.

**Urteil: noch nicht bestanden.** Kein schwerer Mangel, keine Funktion verloren. N3, N4 und die Sperre sind behoben, N1 und N2 im Kern auch. Es bleiben zwei mittlere Mängel, beide durch Lauf 1 entstanden: Dauerhaft lange Zyklen fallen aus der Rechnung (M1), und aus „nur der Beginn ist bekannt“ wird im Arztbericht zu leicht „1 Tag“ (M2).

## Belege
- **Xcode:** kein Ergebnis. GitHub-Lauf 52190067927: Übersetzungen und Proxy grün, „App bauen (Zyklus)“ noch ohne Ergebnis. Fotolauf 52190226694 wurde abgebrochen, keine Fotos.
- **Linux:** Rechen- und Tagebuchteil übersetzt (Datenbank durch einfache Liste ersetzt), 108 Tests, 0 Fehler. Dazu eigene Rechnungen: 1.500 zufällige Eingabefolgen im Tagebuch, 5.000 zufällige Vorausschauen, 144.000 Zufallsreihen für das fruchtbare Fenster, 24.000 Reihen mit langen Zyklen.
- **Übersetzungsfehler:** Alle geänderten Ansichten gelesen, nichts gefunden. Regel und Steuerung der Sperre (`LockRule`, `AppLock`) mit nachgebildeten iOS-Teilen übersetzt und durchgespielt: fehlerfrei. Das ersetzt keinen Bau.
- **Tests:** Vorhandene unverändert, 26 neue, nichts abgeschwächt. `check_strings.py`: Übersetzungen OK (8 Sprachen). C617.1 und CA92.1 vorhanden. Weiter kein Netzaufruf, Datenschutzseite nennt die Sperre.

## Gemeldete Punkte

| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 | Eintragen behoben, **Rest M2** | Öffnen trägt nichts ein (CycleStore:35); `continueOpenPeriod` ruft nur noch ein Test auf. Zufallsfolgen: 0 Tage anders als eingegeben, kein verwaister Ende-Vermerk. Alte Einträge bleiben. Erststart: K11 |
| N2 | vergessene Periode behoben (28, 28, 28, 28, 56 ergibt 28), **lange Zyklen nicht, M1** | CycleMath:309-323 |
| N3 | behoben, Rest K12, K13 | Fenster enthält alle eigenen gerechneten Eisprünge ab mehr als 2 Tagen Schwankung; „Heute“, Kalender und Erinnerung nutzen dieselben Tage (5.000 Fälle, davon 2.185 mit Fenster, 0 Abweichungen). Überfällig: keine fruchtbaren Tage |
| N4 | behoben, Rest K14 | Pille, Sex, Tests, Ausfluss weder in Mustern noch im PDF; Vorschau und PDF aus demselben Inhalt (Report:94) |
| K1 | behoben am Quelltext, siehe unten | Lock.swift |
| K2 | behoben für gezählte Zyklen, Rest in M1 | HistoryView:206 |
| K3, K4, K5 | behoben | Tests; Chile nachgerechnet: 5 von 5 Tagen |
| K6 | behoben | ReminderPlan:78 (zwei Tage vor dem frühesten Tag), :126 (angezeigte entfernt) |
| K7 | behoben | Tabelle bekommt alle Zeilen (HistoryView:67), Store-Text angepasst |
| K8 | behoben | deutsches Datum gelesen, ungelesene Zeilen genannt |
| K9 | behoben | alle Schreibwege melden Fehler, Blatt bleibt offen |
| K10 | behoben | ZyklusApp:21 |

**Fenster, nächster Eisprung im genannten Zeitraum** (Eisprung fest 14 Tage vor der Periode; die Schwankung dieser 14 Tage käme dazu):

| Zyklen | ohne eigene | 1 | 2 | 3 | 6 | Breite bei 6 |
|---|---|---|---|---|---|---|
| regelmäßig (28 ±1) | 93 % | 85 % | 92 % | 91 % | 95 % | 8,6 Tage |
| mittel (30 ±3,5) | 59 % | 48 % | 70 % | 81 % | 91 % | 15,8 Tage |
| stark (32 ±6) | 43 % | 31 % | 60 % | 71 % | 87 % | 21,7 Tage |

**Verhütung:** nirgends „sicher“ oder „unfruchtbar“; beim breiten Fenster steht ausdrücklich „Auch an anderen Tagen kannst du schwanger werden“ (8 Sprachen).

**Sperre:** durchgespielt: Schalter nur nach gelungener Abfrage an und aus; Neustart gesperrt; Abbruch zeigt den Knopf, keine Abfrage-Schleife; ohne Code am iPhone lässt sie sich nicht einschalten, und fällt der Code später weg, öffnet die App (kein Aussperren). Abdeckung beim Wechseln der Apps auch ohne Sperre, als eigenes Fenster über Blättern. Mitteilungen anfangs neutral.

## Mängel

### M1, mittel: Dauerhaft lange Zyklen gelten als „Periode fehlt“ und fallen heraus (neu durch N2)
- **Ablauf:** Zwei Jahre lang etwa 28 Tage, dann werden die Zyklen lang (Wechseljahre, PCO-Syndrom, nach dem Absetzen der Pille). Nachgerechnet, solange die Person nichts bestätigt:

| Zyklen | „Verlauf“ nennt | Mittel | Rat zur Ärztin im Verlauf |
|---|---|---|---|
| 12-mal 28, dann 6-mal 50 | keine Länge | 28 | keiner |
| 6-mal 28, dann 50, 52, 51 | „28 Tage“ | 28, fruchtbar Tag 10 bis 16 | keiner |
| 24-mal 28, dann 62, 30, 65, 70, 33, 68 | „30–33 Tage“ | 29 | keiner |
| 62, 65, 70 | keine Länge | 28 (Angabe aus dem Fragebogen) | keiner |

- **Folge:** Ein auffälliger Verlauf wirkt normal, und der Rat zur Ärztin fehlt genau dort. Mit Kinderwunsch sind die fruchtbaren Tage falsch. Vor Lauf 1 zählten 50 Tage mit, das Mittel stimmte nach sechs Zyklen.
- **Milderung:** An jedem Stiel steht „vielleicht fehlt hier eine Periode“. „Der Abstand stimmt“ behebt es, aber nur je Zyklus einzeln; danach kommen Mittel und Rat richtig. Im PDF stehen die Längen mit Sternchen.
- **Häufigkeit:** jede Nutzerin, deren Zyklen sich dauerhaft auf über 45 Tage verlängern, in jedem Zyklus. Bei von Anfang an langen Zyklen selten: bei 45 ±12 Tagen fehlte der Rat in 61 von 3.995 auffälligen Reihen.
- **Ursache:** Verglichen wird mit dem mittleren Wert aller Zyklen, auch jahrealter (CycleMath:317-320); über 60 Tage gilt immer als Lücke (:315). Der Rat sieht nur gezählte Zyklen (HistoryView:82-83).
- **Lösung:** Nur mit den Nachbarn vergleichen (etwa die sechs letzten). Sind zwei der letzten drei Abstände über 45 Tage, nicht mehr als Lücke werten oder einmal für alle fragen. Rat zur Ärztin aus allen Längen ohne positiven Test, bei unbestätigten mit „Fehlt kein Eintrag, sprich mit deiner Frauenärztin“.
- **Test:** die vier Reihen oben: Mittel nahe an den letzten Zyklen, Rat vorhanden; [28, 28, 28, 28, 56] bleibt bei 28.

### M2, mittel: Aus „nur der Beginn ist eingetragen“ wird im Arztbericht „1 Tag“ (Rest von N1)
- **Ablauf A:** Vier Monate nur „Periode hat heute begonnen“ getippt. Der Bericht zeigt richtig „–“. Dann im Kalender eine alte Periode nachtragen und speichern: Alle vier stehen mit „1“ im Bericht, Durchschnitt 1,5 Tage. Danach fragt die App auch bei der nächsten Periode nicht mehr nach weiteren Tagen.
- **Ablauf B:** Beginn am 1. getippt, App erst am 5. wieder geöffnet. Frage: „Hattest du auch in dieser Zeit deine Periode: 2.–5.?“ Dauerte sie bis zum 3., ist „Ja“ falsch, und „Nein, sie war vorbei“ macht daraus eine Periode von 1 Tag.
- **Ablauf C:** Am zweiten Tag, vor der Antwort, im Kalender etwas Altes ändern: Die laufende Periode gilt als beendet, die Frage verschwindet.
- **Folge:** falsche Dauer und falscher Durchschnitt in „Verlauf“ und Arztbericht, ohne Hinweis.
- **Häufigkeit:** B, sobald die App ein paar Tage nicht geöffnet wird. A bei allen, die nur den Beginn tippen; der neue Knopf „Periode nachtragen“ führt genau in diesen Kalender.
- **Ursache:** Der Kalender beendet beim Speichern alle Perioden, auch unveränderte (CalendarView:435); „Nein“ setzt das Ende auf den letzten eingetragenen Tag, auch wenn nach mehreren Tagen gefragt wurde (TodayView:164-168). Das Einlesen einer Sicherung macht dasselbe (Diary:380, vom Bauer genannt).
- **Lösung:** Im Kalender nur Perioden beenden, deren Tage geändert wurden, und nicht die, die gestern noch lief. Bei mehreren Tagen nach dem letzten Tag fragen statt Ja oder Nein. Beim Einlesen einzelne Tage als „nur Beginn“ lassen.
- **Test:** vier Beginne, `saveEdit` mit einer alten Periode: Dauer bleibt „–“, Frage bei der nächsten Periode bleibt. Beginn am 1., Antwort „bis zum 3.“ ergibt drei Tage.

### Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| K11 | Beim Erststart werden ab dem gewählten Tag die Tage aus dem Fragebogen eingetragen und stehen als Dauer im Arztbericht. Das Band zeigt sie vorher, der erklärende Satz (`first.footer`) fehlt aber gerade dort (PlanView:21); unter „Heute“ steht er | Satz auch beim Erststart zeigen, oder nur den Beginn eintragen und fragen |
| K12 | Mit keinem oder einem eigenen Zyklus bleibt das Fenster bei sieben Tagen, die Periode zeigt die App dann aber mit ±3 Tagen. Trefferquote bei schwankenden Zyklen 31 bis 59 %. „Noch wenige Zyklen“ steht nur hinter dem Info-Zeichen | auch das Fenster um 3 Tage erweitern, solange es keine zwei Zyklen gibt |
| K13 | Bei starker Schwankung überschneiden sich fruchtbare Tage und mögliche Anfänge der Periode. Der Kalender zeigt dort nur den Umriss der Periode (Estimates:105-110): Bei 24 bis 40 Tagen fehlt das Blau am 25. bis 28.12. Beim Antippen des Tages steht beides da | beide Zeichen übereinander |
| K14 | Die Spalte heißt jetzt „Häufigste Beschwerden“, gezählt werden aber auch ruhig, fröhlich und voller Energie (Models:165, 212) | diese drei ausnehmen oder wieder „Merkmale“ |
| K15 | Periode heute beendet, danach den Vortag des Beginns nachgetragen: Der Ende-Vermerk geht verloren, morgen fragt die App wieder (Diary:322) | nur wieder öffnen, wenn der heutige Tag neu dazukommt |

## Nicht prüfbar
- Bau, 14 der 122 Tests (Oberfläche, Kern, echte Datenbank, darunter `testOpeningTheAppLogsNothing`): erst mit dem GitHub-Lauf.
- Nur am Gerät: Face ID, Abdeckung in der App-Übersicht, Dateischutz bei gesperrtem iPhone, Zustellung der Mitteilungen, voller Speicher.
- Wartet auf Fotos: Frage nach offenen Tagen, breites Fenster, Verlauf mit Lücke, Seite nach einer Schwangerschaft, Berichtsvorschau, Sperre.

# 28.12., Funktion nach Lauf 2

Geprüft: `cb213bc59` (Zweig `claude/zyklus-leitbild`) gegen `a4a53b37c`, nur die Änderungen.

**Urteil: noch nicht bestanden, ein mittlerer Mangel (M3, Rest von M2).** M1 und K11 bis K15 sind behoben. Kein schwerer Mangel, keine Funktion verloren.

## Belege
- **Xcode:** kein Ergebnis. GitHub-Lauf 52193076950 (`858744374`; gegenüber dem geprüften Stand nur Fotolauf-Datei und App-Liste anders): Übersetzungen und Proxy grün, „App bauen (Zyklus)“ wartet.
- **Linux** (Datenbank durch einfache Liste ersetzt): 124 Tests, 0 Fehler. Dazu eigene Rechnungen: 28 feste Reihen, 6.000 zufällige Zyklusreihen, 15.000 mit vergessenen Perioden, 150 zufällige Tagebücher mit je 25 Schritten, 72.000 Fälle für die fruchtbaren Tage.
- **Geänderte Ansichten** auf Übersetzungsfehler gelesen: nichts gefunden. Das ersetzt keinen Bau.
- `check_strings.py`: Übersetzungen OK (8 Sprachen). C617.1 vorhanden. Kein neuer Netzaufruf.

## Gemeldete Punkte

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M1 | behoben, Rest K16 | Jede Länge steht im Verlauf und im Bericht, ungezählte mit Sternchen. 4.102 Reihen mit mindestens zwei auffälligen unter den letzten sechs Zyklen: 0 ohne Rat zur Ärztin |
| M2 | Abläufe A, B, C behoben, **Rest M3** | Tagebücher: 0 falsche Tage, 0-mal „1 Tag“ ohne Angabe, 0 verwaiste Vermerke, keine Frage nach gegebener Antwort. Alte „1 Tag“ bleiben mit Hinweis und lassen sich am Tag im Kalender ändern |
| K11 | behoben | PlanView:25, wartet auf Foto |
| K12 | behoben | Nächster Eisprung im Zeitraum ohne eigene Zyklen: 100 % (28 ±1), 76 % (30 ±3,5), 51 % (32 ±6); zuvor 93, 59, 43 % |
| K13 | behoben | Blaue Fläche hinter der Ziffer, Umriss darüber, beides vorgelesen (CalendarView:198, 246); wartet auf Foto |
| K14 | behoben im Bericht, Rest K17 | eigene Spalte „Wohlbefinden“ |
| K15 | behoben | Test und Tagebücher |

**Vier geänderte alte Tests:** Die neuen Erwartungen sind richtig, keiner ist abgeschwächt. Ohne zwei eigene Zyklen ist der Beginn der Periode um drei Tage unsicher, also auch der Eisprung davor. Nachgerechnet: Zyklus 30 ab 1.12., Eisprung 17.12., Zeitraum 9. bis 21.12.; im nächsten Zyklus sechs Tage je Seite (1. bis 19.1.). Die Erinnerung am 7.12. ist der erste Tag davon. Der breitere Zeitraum nennt keine Tage als sicher.

**Vorschau gleich PDF:** ja, beide aus `CycleReport.Content`, auch die neue Spalte. Die Vorschau zeigt höchstens zwölf Zeilen und nennt den Rest.

**Fotofälle:** erscheinen nie im normalen Betrieb. `DemoData.isRequested` ist in der veröffentlichten Fassung fest „nein“ (Diary:487), sonst nur mit Startargument; die neuen Aufrufe (`report`, `reason`) stehen zusätzlich in `#if DEBUG`.

## Mängel

### M3, mittel: Ab zwei eingetragenen Tagen gilt eine unbekannte Dauer als bekannt (Rest von M2)
- **Ablauf A:** Am 1. „Periode hat heute begonnen“, am 2. „Ja, eintragen“, App erst am 5. wieder geöffnet. Frage nach 3. bis 5.: „Nein, sie war vorbei“, letzter Tag: „Weiß ich nicht“. Bericht: Periode „2“, Durchschnitt 2,0 Tage.
- **Ablauf B:** Dasselbe, aber die Frage bleibt bis zur nächsten Periode unbeantwortet. Bericht: „2“. Nach vier Perioden von 5 Tagen fällt der Durchschnitt auf 4,4.
- **Ablauf C:** Passiert B gleich bei der ersten Periode, gilt 2 als übliche Dauer. In den folgenden Monaten fragt die App ab dem 3. Tag nicht mehr nach (nachgerechnet: fünf Monate mit je „2“).
- **Folge:** falsche Dauer im Verlauf und im Arztbericht, ohne Hinweis, obwohl die Person „Weiß ich nicht“ gesagt hat. Widerspricht `APP.md` und der Hilfeseite („Wissen Sie ihn nicht, bleibt die Dauer offen“).
- **Häufigkeit:** immer, wenn die Person nach dem zweiten Tag ein paar Tage nicht in die App sieht und danach nicht oder mit „Weiß ich nicht“ antwortet.
- **Ursache:** „Dauer unbekannt“ gibt es nur bei genau einem Tag (CycleMath:285); `closeOpenPeriod` setzt ab zwei Tagen „bekannt“ (Diary:194); `suggestedDays` rechnet damit weiter (Diary:168).
- **Lösung:** „Dauer unbekannt“ auch für mehrere Tage: nach „Weiß ich nicht“ und wenn die Frage beim Beginn der nächsten Periode noch offen war. Im Bericht „mind. 2“ oder „–“, nicht im Durchschnitt und nicht in der üblichen Dauer. Im Kalender oder im Eintrag vollständig eingetragene Perioden bleiben bekannt.
- **Test:** Beginn am 1., Ja am 2., „Weiß ich nicht“ am 5.: keine „2“ als Dauer, Durchschnitt „–“. Dasselbe unbeantwortet, nächste Periode beginnt: gleiches Ergebnis, und am 5. Tag fragt die App wieder.

### Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| K16 | Zwei einzeln vergessene Perioden kurz hintereinander (28, 28, 28, 56, 56) zählen als echt: Durchschnitt 39. Dann fehlen am Stiel „Periode nachtragen“ und „Der Abstand stimmt“, und im PDF steht kein Sternchen | Knopf „Periode nachtragen“ und einen kurzen Satz auch bei unbestätigten gezählten Zyklen über 45 Tagen; im PDF ein Hinweis „nicht bestätigt“ |
| K17 | Die Musterseite „Was vor der Periode wiederkehrt“ zählt weiter „ruhig“ und „glücklich“; bei Gleichstand steht „ruhig“ sogar groß vor „Heißhunger“ (Reihenfolge nach Kennung, Estimates:177) | Beschwerden zuerst, Wohlbefinden darunter oder weglassen |

**Zu 56 und 56:** vertretbar, von echten langen Zyklen nicht zu unterscheiden. Vergisst jemand jede zehnte Periode, trifft es etwa 10 von 100 Nutzerinnen, bei jeder zwanzigsten etwa 3. Der Schaden ist gering: Der nächste Beginn lag in rund 80 bis 88 % der betroffenen Fälle in der genannten Spanne, der Eisprung praktisch immer im Zeitraum (der dann aber fünf Wochen breit ist). Die Erklärung „Fehlt kein Eintrag, sprich mit deiner Frauenärztin“ ist verständlich, sagt aber nicht, wie sich ein Eintrag nachtragen lässt. Sind die langen Abstände bis auf einen aus den letzten sechs gefallen, steht nur noch der allgemeine Satz zu schwankenden Zyklen.

**Zu K17:** kein mittlerer Mangel. Titel und Zahlen der Seite stimmen; ungenau ist nur der Store-Text, der „Beschwerden rund um die Periode“ verspricht.

## Nicht prüfbar
- Bau und die Tests, die unter Linux nicht laufen (Oberfläche, Kern, echte Datenbank): erst mit dem GitHub-Lauf.
- Wartet auf Fotos: Satz beim Erststart, beide Zeichen übereinander, fünf Spalten im PDF bei langen Wörtern, Frage nach dem letzten Tag, Berichtsvorschau.
- Übersetzungen in sechs Sprachen nicht von Muttersprachlern gelesen.

# 28.12., Nachbesserung Lauf 2

Geprüft: `6b8a059a1` gegen `cb213bc59`, nur M3, K16, K17 und neue Fehler darin.

**Urteil: Funktion am Quelltext bestanden.** M3, K16 und K17 sind behoben. Kein schwerer oder mittlerer Mangel, zwei neue kleine (K18, K19). Es fehlen Bau und Tests mit Xcode.

## Belege
- **Xcode:** kein Ergebnis. GitHub-Lauf 52197324789 (`e5438b1a9`): Übersetzungen und Proxy grün, „App bauen (Zyklus)“ wartet.
- **Linux:** 135 Tests, 0 Fehler. Dazu 150 eigene Zufalls-Tagebücher mit je 25 Schritten, jedes gesichert und wieder eingelesen, und zehn Nutzungsarten über je zwölf Perioden.
- Geänderte Ansichten auf Übersetzungsfehler gelesen: nichts gefunden. `check_strings.py`: Übersetzungen OK (8 Sprachen).

## Gemeldete Punkte

| Nr. | Ergebnis | Beleg |
|---|---|---|
| M3 | behoben | Abläufe A, B, C: Dauer „–“, Durchschnitt „–“, und am 5. Tag fragt die App in jedem Monat wieder nach drei Tagen. Zufalls-Tagebücher: 0 erfundene Dauern, 0 falsche Tage |
| K16 | behoben | „56 **“ mit Erklärung in Bericht und Tabelle; „Periode nachtragen“ und „Der Abstand stimmt“ stehen auch bei mitgezählten langen Zyklen |
| K17 | behoben | Beschwerden zuerst, Wohlbefinden als eigener Abschnitt |

## Ist die strengere Regel zu streng?
Nein. Wer täglich einträgt, muss je Periode einmal etwas zum Ende sagen, sonst steht „–“. Gerechnet mit zwölf Perioden zu je 5 Tagen:

| Verhalten | Dauer im Bericht | Fragen je Periode |
|---|---|---|
| Trägt täglich ein, sagt am 6. Tag „Nein, sie war vorbei“ | 12-mal 5, Durchschnitt 5,0 | 1 |
| Trägt täglich ein, tippt „Periode beendet“ oder am 6. Tag „keine Blutung“ | 12-mal 5 | 0 |
| Beantwortet nur die Frage auf „Heute“ | 12-mal 5 | 5, eine je Tag |
| Trägt jeden Tag einen Tag später ein und antwortet | 12-mal 5 | 1 |
| Trägt täglich ein und beantwortet die Frage nie | 12-mal „–“ | 1, bleibt stehen (rund 23 Tage) |
| Trägt täglich ein und öffnet die App erst zur nächsten Periode | 12-mal „–“ | 0 |
| Trägt zwei oder mehr Tage später einzeln ein | 12-mal „–“ | **0, siehe K18** |

- „–“ ist ehrlich und unter der Tabelle erklärt. Die Dauer lässt sich später mit einem Tipp am Tag im Kalender nennen.
- Zu oft gefragt wird niemand: höchstens eine Frage am Tag, neu ist nur die eine Frage nach der üblichen Dauer.

## Alte Daten und Sicherung
- Alte Enden ohne Zusatz bleiben und stehen als „5 °“ mit Hinweis, auch nach Sichern und Einlesen.
- Neue Sicherung: 150 von 150 Tagebüchern danach mit gleichem Bericht, zweimal einlesen ändert nichts.
- Alte Sicherung: alle Zeilen gelesen, kein Tag verloren, Dauern „–“ (außer bei „keine Blutung“ am Folgetag).

## Geänderte Erwartungen in drei Tests
Alle drei berechtigt, nichts abgeschwächt.
- `testSuggestionUsesTheOwnLength`: gleiche Erwartung, das Ende wird jetzt genannt.
- `testOldOneDayCanBeChanged`: „1 °“ statt „1“, weil niemand das Ende genannt hat.
- `testImportWithoutEndsKeepsTheLengthUnknown`: „–“ statt „3“, folgt aus der neuen Regel; ein Gegenstück prüft die Sicherung mit bekannten Enden.

## Kleine Mängel

| Nr. | Mangel | Lösung |
|---|---|---|
| K18 | Wer die Tage einzeln zwei oder mehr Tage später im Eintrag nachträgt, wird nie nach dem Ende gefragt: Die Periode gilt sofort als vorbei mit unbekannter Dauer (`moveEnds` in Diary). Ebenso wird aus bekannten 4 Tagen „–“, wenn später ein 5. Tag nachgetragen wird. Keine falsche Angabe, aber sorgfältige Nutzerinnen sehen nur „–“ | Die jüngste Periode offen lassen, dann fragt „Heute“ nach dem Folgetag; oder nach dem Speichern „War das der letzte Tag?“ |
| K19 | Sind alle Dauern unbekannt, verschwindet in der Tabelle die ganze Zeile „Ø“, auch der Durchschnitt der Zyklen (`sumLine` in HistoryView). War schon so, kommt mit der strengeren Regel öfter vor. Im Kopf des Verlaufs und im PDF steht er weiter | Zeile zeigen, bei der Periode „–“ |

## Nicht prüfbar
Bau und Oberflächentests (Lauf wartet noch); Fotos der neuen Rückfrage im Kalender, der Zeichen „**“ und „°“ und des Abschnitts „Wohlbefinden“.
