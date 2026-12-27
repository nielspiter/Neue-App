# Nachprüfung Funktion: Vorfahrt (Etavo), Stand 11e3e6f, 24.12.2026
**Urteil: nicht bestanden** (0 schwer, 5 mittel, 10 klein). Kern der App (Fragen, Prüfungsregeln, Speichern, Kauf) hält; es fallen Tageswechsel, Etappen-Abschluss, Erinnerung und ein Ladentext durch.
Grundlage: Quelltext; nichts am iPhone oder Simulator ausgeführt. „geht“ heißt: im Quelltext lückenlos verfolgt. Pfade ab Apps/Vorfahrt/Sources, wenn nicht anders genannt.

| Funktion | Stufe | Beleg |
|---|---|---|
| Tagesetappe aus Termin und Lernstand, Start mit 1 Tipp | halb (V1, V2, V3) | Logic/Exam.swift:154, Views/TodayView.swift:121 |
| Lernkasten (falsch zurück, 0/1/3/7 Tage) | geht, Vorziehen V9 | Logic/Leitner.swift:23 |
| Frage: Mehrfachauswahl, Zahl, Punkte, Erklärung, Merken | geht | Views/QuizView.swift:254, Logic/Questions.swift:42 |
| Prüfung 30 (20+10)/10 Punkte, Erweiterung 20/6, zweimal 5 | geht | Logic/Exam.swift:14–33 (FeV Anlage 7) |
| Vor/zurück, Markieren, Übersicht, Abgabe, Zeitablauf | geht | Views/ExamViews.swift:189–219 |
| Neustart mitten in der Prüfung (Antworten bleiben, Zeit läuft) | geht | Views/ExamViews.swift:189, Logic/Store.swift:257, Test testExamSurvivesRestart |
| Verlauf mit eigenen und richtigen Antworten | geht, Satz V7 | Views/ExamViews.swift:345 |
| Prüfungsreife als Spanne mit Begründung | geht (erst nach 1. Prüfung) | Logic/Exam.swift:94, Views/ExamViews.swift:47 |
| Themen, Suche, Zahlenfragen, noch nie gesehen, gemerkte | geht | Views/TopicsView.swift:93–193 |
| Gratis-Grenze 15 Fragen, 1 Prüfung am Tag | halb (V1: nächster Tag) | Logic/Store.swift:139, Views/ExamViews.swift:94 |
| 58 Schilder mit Bedeutung, passende Fragen | geht | Views/SignsView.swift:141, Resources/Fragen/schilder-de.json |
| Schild-Kamera, Ablauf: Zustimmung, Sperre, ohne Netz, Zählung | geht (Erkennung nicht bewertet) | Views/SignsView.swift:287–318 |
| Erinnerung | halb (V4, V8) | Logic/StageReminder.swift:16–33 |
| Einmalkauf, Preis nur von Apple | geht | Views/ProfileView.swift:164–188; Kern PaywallView.swift:89 (Beispielpreise nur DEBUG) |
| Kauf wiederherstellen | geht, Meldung V10 | Kern Access/Purchases.swift:133 |
| Alle Daten löschen (Lernstand, Kopie, Erinnerung, Zwischenspeicher, Zustimmung) | geht, Rest V11 | Views/ProfileView.swift:234, Logic/Store.swift:281 |
| Sprachwechsel (8 Sprachen, Fragen DE/EN) | geht; 285 Texte je Sprache, Platzhalter gleich | VorfahrtApp.swift:42 |
| Beschädigter Lernstand | geht (Kopie und Hinweis) | Logic/Store.swift:78, Views/RootView.swift:84 |
| Land DE/AT und Hinweis für Österreich (SOLL P1, 8) | fehlt (V14) | Recipe.swift:82–105: keine Länderfrage |

## Mängel, mittel
**V1 Am nächsten Tag steht „Heute“ noch auf gestern.** Views/TodayView.swift beobachtet weder den Tageswechsel noch die Rückkehr in die App. RootView.refresh() (RootView.swift:93) setzt nur denselben Kaufstand; gebaut wird mit macos-26/Swift 6.2, dort meldet @Observable gleiche Werte nicht mehr. Nichts zeichnet neu, bis man den Reiter wechselt.
- Beispiel: Gratis, abends 15 Fragen geübt, App bleibt im Speicher, morgens geöffnet: „Ihre 15 Gratis-Fragen für heute sind geschafft“; der Hauptknopf öffnet die Bezahlseite, obwohl 15 neue Fragen frei sind. Auch Wochentag, Resttage und „Heute noch 0 Übungsprüfung“ bleiben alt.
- Änderung: RootView.swift: `@State today = startOfDay(.now)`; in refresh() und bei `NSCalendarDayChanged` (auf dem Hauptfaden) neu setzen; am ZStack der Reiter `.id(today)`. Laufende Vollbild-Runden nicht neu erzeugen.
- Abnahme: Grenze erreichen, App in den Hintergrund, Datum +1 Tag, zurück: neue Etappe ohne Reiterwechsel; ebenso, wenn die App um 0 Uhr offen ist.

**V2 Kurz vor der Prüfung sagt die App „Heute frei“, obwohl fast alles ungesehen ist.** Logic/Exam.swift:159 setzt bei höchstens 3 Resttagen neue Fragen auf 0, ohne Rücksicht auf den Stand.
- Beispiel (nachgerechnet): neu installiert, Termin in 2 Tagen, 253 ungesehene Fragen: Etappe 0, Anzeige „Heute frei. Nichts fällig.“, auch in den Tagen danach.
- Änderung: In den letzten 3 Tagen Wiederholungen zuerst, dann neue Fragen bis mindestens 10 (am Prüfungstag darf 0 bleiben); unseenAtExam nutzt dieselbe Regel. TodayView: Bei ungesehenen Fragen nie „Nichts fällig“, sondern Zahl und Knopf „noch nie gesehen“. Test testDailyPlan (erwartet 0) anpassen.
- Abnahme: Test newLeft 253, due 0, daysLeft 1…3 ergibt mehr als 0; Bild „Heute“ mit Termin in 2 Tagen.

**V3 Fertige Etappe zählt nicht, wenn man die letzte Erklärung mit X verlässt.** finishLeg läuft nur über „Abschließen“ (RootView.swift:187, QuizView.swift:265). X (QuizView.swift:177) oder Beenden der App nach der letzten Antwort überspringt es.
- Beispiel: 15 von 15 beantwortet, X, „Beenden“: kein Eintrag in doneDays, Etappennummer und „Tage in Folge“ gehen verloren, Anzeige „Heute frei“ oder Gratis-Grenze. Gratis lässt es sich am selben Tag nicht nachholen.
- Änderung: In LearningStore.record (Store.swift:103) nach apply finishLeg(now:) aufrufen; Aufruf in SessionView behalten.
- Abnahme: Test: alle Fragen mit record(leg: true) ohne finishLeg: isLegDone wahr, streak 1, auch nach Neuladen der Datei.

**V4 Erinnerung bleibt aus, obwohl der Nutzer sie wie verlangt erlaubt.** Bei abgelehnter Erlaubnis wird nichts vorgemerkt (StageReminder.swift:24). Nach dem Erlauben in den iPhone-Einstellungen prüft ProfileView.swift:66 nur den Stand; StageReminder.refresh wird allein beim Sprachwechsel gerufen (VorfahrtApp.swift:49), entgegen seinem Kommentar „Beim Öffnen der App“.
- Beispiel: Schalter an, ablehnen, „Einstellungen öffnen“, erlauben, zurück: weiter „Mitteilungen sind … ausgeschaltet“ (jetzt falsch), es kommt nie eine Erinnerung.
- Änderung: ProfileView.task(id: phase) erst `await StageReminder.refresh(minutes:)`, dann current; ebenso in RootView.refresh() beim Aktivwerden (nicht nach vergangenem Termin).
- Abnahme: obiger Weg zeigt danach die Uhrzeit, und eine Anfrage „vorfahrt.daily“ ist vorgemerkt.

**V5 Ladentext Niederländisch verspricht Fragen auf Niederländisch.** store/texte.md, nl-NL, Einstieg: „Je kunt in het Nederlands oefenen.“ Fragen gibt es nur auf Deutsch und Englisch; weiter unten steht es richtig, der Text widerspricht sich.
- Änderung: ersetzen durch „De app is in het Nederlands, de oefenvragen zijn in het Duits en Engels. Je kunt het examen niet in het Nederlands afleggen.“ (Prüfungssprachen vor Veröffentlichung prüfen; ich halte den zweiten Satz für richtig, FeV Anlage 7.)
- Abnahme: Kein Ladentext nennt andere Fragensprachen als Deutsch und Englisch.

## Mängel, klein
- **V6** „Nichts fällig“ nach geschaffter Etappe mit Fehlern ist falsch: Falsches ist sofort fällig (Leitner.swift:50, TodayView.swift:69). Änderung: bei fälligen Fragen Zahl nennen und Runde anbieten. Abnahme: Etappe mit 3 Fehlern, Text nennt 3.
- **V7** Ergebnis: „Diese Fragen liegen jetzt auf unsicher“ gilt nicht für offene Fragen, die der Lernkasten bewusst auslässt (Store.swift:249, ExamViews.swift:413). Änderung: Satz nur für beantwortete falsche Fragen, 8 Sprachen. Abnahme: Prüfung mit nur offenen Fehlern ohne diesen Satz.
- **V8** „Ihre Etappe wartet“ kommt täglich, auch wenn sie geschafft ist, und nach dem Termin weiter, bis man die App öffnet (StageReminder.swift:37, RootView.swift:96). Änderung: einzelne Meldungen für die nächsten Tage bis zum Termin, heute nach finishLeg streichen. Abnahme: nach geschaffter Etappe keine Meldung für heute.
- **V9** Dreimal am selben Tag richtig ergibt „sicher“ (Leitner.swift:28–43 prüft Fälligkeit nicht; Test schreibt es fest). Änderung: vor Fälligkeit richtige Antworten nicht aufrücken lassen, außer „unsicher“ zu „fast“. Abnahme: drei Antworten an einem Tag bleiben „fast“.
- **V10** Wiederherstellen ohne Netz oder abgebrochen meldet „kein früherer Kauf gefunden“ (Purchases.swift:134 verschluckt den Fehler). Änderung: Fehler von AppStore.sync getrennt melden, in ProfileView.swift:213 und PaywallView. Abnahme: Flugmodus zeigt „nicht erreichbar“.
- **V11** Nach „Alle Daten löschen“ ist der Fragebogen mit den alten Antworten vorbelegt, bis die App neu startet (Kern CoreRoot hält `@State answers`, CoreServices.swift:127, 164). Änderung: beim Wechsel auf .questions neu laden. Abnahme: keine Vorauswahl nach dem Löschen.
- **V12** Mitternacht und Kauf: Eine Etappe über 0 Uhr zählt für keinen der beiden Tage (Store.swift:106); eine um 23:50 begonnene Prüfung verbraucht die Gratis-Prüfung von morgen (Store.swift:265). Nach dem Kauf wächst die Etappe zu weit: Termin in 12 Tagen 42 statt 29 Fragen (Store.swift:191). Änderung: Tag des Rundenstarts mitgeben, Startzeit der Prüfung zählen, vollen Umfang bei der ersten Antwort speichern. Abnahme: drei Tests.
- **V13** Fragenbestand: v33 (DE/EN) Verbot links gilt erst für Züge über 7 m oder Kfz über 3,5 t und steht in StVO § 7 Abs. 3c, nicht § 18; b05 „mit Plakette mehr“ gilt nur auf Autobahn und Kraftfahrstraße; e14 Grenzwert 3,5 ng/ml gilt im Blutserum (StVG § 24a Abs. 1a), nicht „im Blut“; b12 EN „extended by 2 to 4 years“ muss „by 2 years to 4 years“ heißen. Datei tools/fragen.py, JSON neu erzeugen.
- **V14** Hinweis für Österreich fehlt (SOLL verlangt ihn); in der App steht nirgends, dass deutsches Recht gilt. Änderung: q.welcome.sub und legal.practice um „in Deutschland“ ergänzen, 8 Sprachen. Abnahme: Fragebogen und „Ich“ zeigen es.
- **V15** Aussagen zum Umfang: „etwa 105 von 253 Fragen“ (gratis, 60 Tage) rechnet mit lauter richtigen Antworten; bei 80 % richtig sind es rund 70 (Exam.swift:166). Änderung: „höchstens“ statt „etwa“ und bei plan.covers die Bedingung nennen. Ladentexte EN, IT, PL versprechen Ergebnisse „nach Thema“; gezeigt wird nur das Thema je Fehler (ExamViews.swift:443).

## Fragenbestand
Alle 253 Fragen auf Deutsch gelesen und mit Englisch verglichen: gleiche Kennungen, Punkte, Zahlen, Bilder und richtige Antworten. Keine falsche Lösung sicher gefunden, nur V13.
Unsicher: g19 (Kinder unter 8 dürfen auch baulich getrennte Radwege nutzen, StVO § 2 Abs. 5; Antwort sagt „müssen auf dem Gehweg“); b15 (Fundstelle FZV § 13 Abs. 6 nicht nachgeschlagen).
## Offen, kein Mangel der Programmierung
Datenschutz- und Hilfeseite (docs/vorfahrt) haben noch Platzhalter für Name, Anschrift, E-Mail: vor Einreichen durch den Inhaber. Unsicher: Ist die Lernstand-Datei beim Start nur vorübergehend nicht lesbar, beginnt Store.swift:75 leer und überschreibt sie beim nächsten Speichern; besser „Datei fehlt“ und „nicht lesbar“ trennen.


# 27.12., Funktion nach Umbau
Frischer Prüfer, nichts gebaut. Geprüft am Quelltext, dazu die Rechenteile (Prüfung, Lernkasten, Speicher, Tagesplan) unter Linux übersetzt und mit der echten Fragensammlung durchgespielt. Kein Mac, kein Gerät. Pfade ohne Zusatz liegen unter `Apps/Vorfahrt/Sources`.

| Stand | Commit | Beleg |
|---|---|---|
| letzte Nachprüfung | 11e3e6f (24.12.) | Abschnitt oben |
| nach Umbau | 64887d96e, Zweig `claude/fuehrerschein-leitbild` | Quelltext |
| Prüflauf zu diesem Stand | **keiner** | spätere Commits tragen „[skip ci]“, die letzten drei nennen sich selbst „ungetestet“ |
| jüngster Prüflauf des Zweigs | 51664899765 (24.12., 32bf0c7ab) | **Baufehler** im Kern (`PaywallView.swift`, ab Zeile 236, Font statt TextStyle); kein Test lief |
| letzter grüner Lauf | 51011476877 (22.12.) | vor den Korrekturen V1–V15 und vor dem Umbau |

**Urteil: noch nicht bestanden.** Kein schwerer Mangel gefunden. Fragen, Prüfungsregeln, Speichern und Fehlerliste halten am Quelltext. Es fehlen drei mittlere Korrekturen (N1–N3) und ein grüner Bau mit Tests.

## 1. Funktionen vorher und heute
| Funktion | Heute | Beleg |
|---|---|---|
| Tagesetappe, Lernkasten, Wiederholung | bestanden | `Logic/Leitner.swift`, `Logic/Store.swift:127–161` |
| Übungsprüfung, Ersterwerb und Erweiterung | bestanden, Auswahl siehe N3 | `Logic/Exam.swift:16–60` |
| Ergebnis: eigene Antwort, richtige Antwort, Begründung | bestanden, Begründung je Antwort neu | `Views/ExamViews.swift:541–573` |
| **Thema je Fehler im Ergebnis** | **verloren** (K1) | früher ExamViews:443 |
| **„Prüfungsreife (Schätzung)“** | **ersetzt durch „Chance zu bestehen“** (N1) | `Views/ExamViews.swift:129` |
| Prüfungsreife und Vorschau auf Wiederholungen/neue Themen auf „Heute“ | entfallen; Prüfungsreife steht unter „Prüfung“ | entfernte Texte `today.review`, `today.newTopic` |
| Anzeige der übrigen Gratis-Prüfungen | entfallen | entfernter Text `exam.freeLeft` |
| Themen, Suche, Merken, Zahlenfragen | bestanden | `Views/TopicsView.swift` |
| Schilder-Übersicht und Schild-Kamera | bestanden bis auf K4 | `Views/SignsView.swift` |
| Neu: Schild des Tages, Tagesziel, Wochenbild, Bilanz nach der Etappe, eigene Bezahlseite | bestanden | Quelltext |

## 2. Neue Mängel
Kein schwerer.

**N1 (mittel) „Chance zu bestehen etwa X bis Y %“ steht ohne Einschränkung da.**
- Häufigkeit: alle, ab der ersten Übungsprüfung, bei jedem Öffnen von „Prüfung“.
- Ablauf: Unter dem Urteil steht die Bestehens-Chance. „Schätzung aus Ihren Antworten, keine Garantie“ erscheint erst nach Tippen auf „So rechnen wir“ (`ExamViews.swift:87–104, 129`).
- Warum: SOLL (Nachtrag 15.12.) und UEBERGABE legen fest: keine „Bestehens-Chance“, nur „Prüfungsreife (Schätzung)“. Gerechnet wird allein mit 253 eigenen Fragen, nie an der echten Prüfung geeicht. Nachgerechnet: Wer gratis übt und alles richtig beantwortet, liest nach 14 Tagen „94 bis 100 %“ und hat erst 105 von 253 Fragen gesehen.
- Lösung: „Prüfungsreife (Schätzung): X bis Y %“, den Satz „keine Garantie“ und die Zahl gesehener Fragen immer sichtbar, 8 Sprachen.
- Test: kein Text in 8 Sprachen nennt eine Chance zu bestehen; der Hinweis ist ohne Aufklappen sichtbar.

**N2 (mittel, vor dem Einreichen) C617.1 fehlt in `Resources/PrivacyInfo.xcprivacy`.**
- Der Kern liest Dateidaten (`Packages/PhotoCore/Sources/PhotoCore/AI/ResultCache.swift:40–41, 62–65`), gemeldet ist nur CA92.1. Für Nutzer unsichtbar, Apple kann das Hochladen beanstanden.
- Lösung: NSPrivacyAccessedAPICategoryFileTimestamp mit C617.1 ergänzen. Test: beide Gründe stehen in der Datei.

**N3 (mittel, schon vor dem Umbau da) In jeder Übungsprüfung stehen dieselben drei Fragen.**
- Häufigkeit: jede Prüfung, ab der zweiten zu merken.
- Ablauf: 200 Prüfungen mit dem echten Code gezogen: u06, u09 und u13 in allen 200; v10, v11, v13, v33, v51 in 116 bis 130.
- Ursache: Die 10 Fragen Zusatzstoff werden reihum aus nur vier Themen genommen (`Exam.swift:42–53`). Umwelt hat dort 3 Fragen, Verhalten 5, Bedienung 20, Technik 17.
- Folge: 3 bis 6 von 30 Fragen sind bald auswendig bekannt, Ergebnis und Schätzung werden zu gut.
- Lösung: höchstens eine Umwelt- und zwei Verhaltensfragen je Prüfung oder nach Zahl der Fragen gewichten; besser mehr Fragen in diesen zwei Themen.
- Test: 200 Prüfungen, keine Frage in mehr als der Hälfte.

| Nr. | Schwere | Mangel | Lösung und Test |
|---|---|---|---|
| K1 | klein | Thema je Fehler im Ergebnis fehlt; die Ladentexte EN, IT, PL versprechen es | Thema wieder in die Zeile; Test auf den Text |
| K2 | klein | Ungefährer Termin aus dem Fragebogen („in etwa 2 Wochen“) gilt als echter Termin. Ist er vorbei, schaltet die App die Erinnerung still für immer ab (`Views/RootView.swift:126–129`), auch wenn man danach einen neuen Termin einträgt | Wunschzeit behalten, nur pausieren; beim geschätzten Termin nachfragen. Test: Termin vorbei, neuer Termin, Erinnerung wieder geplant |
| K3 | klein | Prüfung angefangen, App beendet: „Heute“ sagt nichts davon, während die Zeit läuft; nur „Prüfung“ zeigt es (war früher auch so) | Zeile „Angefangene Prüfung, noch x Minuten“ auf „Heute“ |
| K4 | klein | Mehrere Schilder auf einem Foto: gezeigt wird nur das erste, ohne Hinweis (`SignsView.swift:180, 214`) | alle zeigen oder „weitere Schilder erkannt“ |
| K5 | klein | Dieselben Fragen am selben Tag mehrfach richtig heben die Trefferquote (`Store.swift:152–161`), obwohl die Karte zu Recht nicht aufrückt | je Frage und Tag nur die erste Antwort in die Quote |
| K6 | klein, selten | Etappe abends geöffnet, morgens beantwortet: zählt für gestern, verbraucht aber die Gratis-Fragen von heute (nachgestellt: noch 7 von 15 frei) | Verbrauch dem Starttag zurechnen |
| K7 | klein | „Fragen am Tag“ wirkt nach der ersten Antwort erst morgen, und gratis bleiben 25/40 bei 15; beides wird nicht gesagt | ein Satz unter der Auswahl |
| K8 | klein | Gratis-Prüfung lässt sich durch Verwerfen beliebig oft neu beginnen | Start zählen |
| K9 | klein | 82 von 253 Erklärungen ohne Fundstelle, auch bei Rechtsfragen (z. B. p02–p05, s01–s07, b01, b02, v50, v51, b33, e06); keine Frage nennt einen Stand, der Ladentext verspricht Verweise auf die Vorschriften | Fundstellen nachtragen, einen gemeinsamen Stand der Sammlung zeigen |
| K10 | klein | Speichern bei vollem Gerät scheitert ohne Meldung (`Store.save`) | einmaliger Hinweis |
| K11 | klein, ab Frühjahr 2027 wichtiger | Liegt der eingetragene Termin nach dem 1.7.2027, steht der Hinweis auf neue Regeln nur unter „So rechnen wir“ | bei solchem Termin offen zeigen |

## Schwerpunkte im Einzelnen
| Punkt | Ergebnis | Beleg |
|---|---|---|
| Lösungen richtig | bestanden | alle 253 deutschen Fragen samt neuen Begründungen gelesen, keine falsche Lösung gefunden; Englisch: gleiche Kennungen, Punkte, richtige Antworten und Zahlen (Skript), Begründungen nur in Stichprobe gelesen |
| Quelle und Stand je Frage | teilweise | K9 |
| Keine amtlichen Fragen behauptet | bestanden | „eigene Übungsfragen, keine amtlichen“ (`exam.own`), Willkommen, Themen, Ladentexte, Hilfe. Ob einzelne Fragen dem amtlichen Katalog im Wortlaut gleichen, ist ohne den Katalog nicht prüfbar |
| Regeln Klasse B | bestanden | 30 Fragen (20+10), höchstens 10 Punkte; Erweiterung 20 (10+10), höchstens 6; zwei falsche 5er = durchgefallen. FeV Anlage 7 nur über Suchergebnis abgeglichen, die amtliche Seite war gesperrt |
| Prüfungszeit | bestanden | 45/30 Minuten stehen als eigene Übungszeit da |
| Andere Länder und Klassen | bestanden | nur Deutschland, Klasse B, und so gesagt. Einen Fragenkatalog für Österreich gibt es nicht |
| Reform | bestanden bis auf K11 | „sollen gelten“ ist richtig vorsichtig; ob der Bundesrat am 18.12.2026 endgültig zugestimmt hat, ließ sich nicht sicher belegen |
| App-Ende mitten in der Prüfung | bestanden | nachgestellt: 12 Antworten nach Neustart da, Zeit läuft weiter; abgelaufene Prüfung wird gewertet und zählt für den Starttag |
| Nichts geht verloren | bestanden | nachgestellt: 30 Tage mit täglichem Neustart, 445 Antworten gegeben und 445 gezählt, 30 Tage Serie; beschädigte Datei bleibt als Kopie erhalten; gesperrte Datei wird nicht überschrieben (`Store.swift:81–109`, nur gelesen) |
| Tageswechsel | bestanden | `RootView.swift:54, 81, 113–123`; Rest K6 |
| Keine Bestehensgarantie | teilweise | keine Garantie versprochen, aber N1 |
| Schilder und Bilder passen | bestanden | jede Schildfrage hat eine Zeichnung, 9 Kreuzungsbilder stimmen mit der Lösung; Aussehen erst auf Fotos |
| Gratis-Grenzen | bestanden bis auf K6, K8 | 15 Fragen am Tag, 1 Prüfung am Tag, 3 Schildfotos |
| Kauf | bestanden am Quelltext | Einmalkauf, Preis nur von Apple, wartend/abgebrochen/nicht erreichbar getrennt, Wiederherstellen vorhanden |
| Eigenes Foto zeigt nie ein Beispiel | bestanden | `Recipe.swift:70` (kein Beispielergebnis), Fehler wird gezeigt |
| Datenblatt | bestanden | nennt Gespeichertes und Gesendetes. Offen: Platzhalter für Name, Anschrift, E-Mail (Inhaber) |

## 3. Übersetzung und Tests
- `scripts/check_strings.py`: OK, 8 Sprachen, je 351 Texte.
- Tests: vorher 39, heute 73. Keiner entfernt. Einige Prüfzeilen wurden an neues Verhalten angepasst; eine echte Abschwächung habe ich nicht gefunden. Neu u. a. Etappe über Mitternacht, zwei 5er, Prüfung zählt für ihren Start.
- **Keiner der neuen Tests ist auf GitHub gelaufen.** Es fehlen Tests zu N1, N2, N3 und K2.

## 4. Offene Punkte der letzten Nachprüfung
| Punkt | Stand (am Quelltext) |
|---|---|
| V1–V8, V10–V12, V14 | behoben. V11: der Fragebogen lädt nach dem Löschen neu (`CoreServices.swift:164`) |
| V9 | behoben, Rest siehe K5 |
| V13 | behoben, auch b12 auf Englisch; g19 ebenfalls angepasst |
| V15 | teilweise: Umfang jetzt mit „Gerechnet ohne Fehler“; Ladentext zum Thema offen (K1) |

## Nicht prüfbar
Bau und Tests dieses Stands, Kauf bei Apple, Mitteilungen auf dem Gerät, Schild-Kamera mit echter Auswertung, amtliche Gesetzestexte (Seiten gesperrt), Wortgleichheit mit dem amtlichen Fragenkatalog.
**Wartet auf Fotos:** Schilder, Kreuzungsbilder, große Schrift, Bezahlseite in 8 Sprachen (letzter erfolgreicher Fotolauf 18.12., vor dem Umbau).
**Zum Vorgehen:** Der zweite Linux-Lauf wurde bei nur 2 GB freiem Speicher gestartet (Regel: 6 GB); er lief durch, danach waren wieder 14 GB frei. Einmal wurde `awk` zum Lesen benutzt.


# 27.12., Funktion nach Lauf 1
Frischer Prüfer, nichts gebaut. Verglichen: 64887d96e (zuletzt geprüft) mit 7acc14fca, Zweig `claude/fuehrerschein-leitbild`. Quelltext gelesen, Rechenteile unter Linux übersetzt (14 GB frei), dazu ein eigenes Prüfprogramm mit der echten Fragensammlung. Kein Mac, kein Gerät. Pfade ohne Zusatz: `Apps/Vorfahrt/Sources`.

**Urteil: Funktion bestanden** (am Quelltext; 0 schwer, 0 mittel, 5 klein). N1–N3 und K1–K11 ließen sich nicht widerlegen. Offen bleibt der GitHub-Lauf mit Kauf-Test.

## Prüflauf
| Lauf | Stand bei dieser Prüfung |
|---|---|
| Mac des Inhabers | 89 Tests ohne Fehler, Angabe des Hauptstrangs; Protokoll nicht gesehen |
| GitHub 52177959347 (b24127651) | Übersetzungen und Proxy grün, App-Bau und Tests ohne Ergebnis |
| Fotolauf 52179329146 | noch nicht fertig |
| Linux, hier wiederholt | 53 Tests ohne Fehler; 36 weitere brauchen iOS |

## Punkte
| Nr. | Ergebnis | Beleg |
|---|---|---|
| N1 | behoben | `Views/ExamViews.swift:151–167`: Prozente nur nach einer Prüfung und ab 127 von 253 gesehenen Fragen, „keine Garantie“ immer daneben. Nachgerechnet, gratis: erste Schätzung an Tag 17 (alles richtig) bzw. Tag 25 (80 % richtig, 28–62 %) |
| N2 | behoben | CA92.1 und C617.1 in `Resources/PrivacyInfo.xcprivacy` gelesen |
| N3 | behoben | je 4000 Prüfungen: häufigste Frage in 24 % aller Prüfungen, u06/u09/u13 in 21–23 % (vorher 100 %); keine Frage kommt nie; keine doppelt; zwei Prüfungen nacheinander teilen im Schnitt 4,1 von 30 Fragen. Beim Ersterwerb jedes Thema in jeder Prüfung |
| K1 | behoben | Thema in jeder Fehlerzeile (`MistakeRow`) |
| K2 | behoben | Termin vorbei: 0 Mitteilungen, Uhrzeit bleibt; neuer Termin in 9 Tagen: wieder 8 bzw. 9; ungefährer Termin: läuft weiter, „Heute“ fragt nach |
| K3 | behoben | `Views/TodayView.swift` (`openExam`), Restzeit aktualisiert sich alle 15 Sekunden |
| K4 | behoben am Quelltext | `Views/SignsView.swift` (`others`); mit echtem Foto nicht prüfbar |
| K5 | behoben | 30 Tage nachgestellt: gezählt = je Frage und Tag eine Antwort (670 = 670, 623 = 623, 580 = 580) |
| K6 | behoben | Etappe 23:50 begonnen, nach 0 Uhr beendet: zählt ganz für gestern, heute 15 frei, neue Etappe |
| K7 | behoben | Text und Rechnung passen: heute bleibt 15, morgen 10; 40 gratis bleibt 15 |
| K8 | behoben | siehe Schwerpunkte |
| K9 | behoben, Rest M1 | 27 Fundstellen, Stand unter „Themen“ |
| K10 | behoben, Rest M3 | `Logic/Store.swift` (`save`) |
| K11 | behoben | Hinweis offen bei Termin ab 1.7.2027 |

## Schwerpunkte
- **Zurückgeholte Anzeigen:** da. „Heute“ nennt Wiederholungen und neue Fragen mit Themen, „Prüfung“ die übrige Gratis-Prüfung, das Ergebnis das Thema je Fehler. Die Gratis-Anzeige hat keinen eigenen Test.
- **Gratis-Prüfung:** Vor dem Start steht „Heute noch 1 Übungsprüfung gratis“. Beim Verlassen steht vor dem Verwerfen, dass sie damit verbraucht ist; ohne Antwort kostet Verwerfen nichts. Der Test prüft die Zählung, nicht den Hinweis.
- **App-Ende und Tageswechsel:** 12 Antworten nach Neustart da, Zeit läuft weiter; am nächsten Tag geöffnet: gewertet, zählt für den Starttag, neue Prüfung frei. 30 Tage mit täglichem Neustart: keine Antwort verloren, Serie 30. Lernstand ohne die neuen Felder lädt.
- **Tests:** nur ergänzt (16 neu), keine alte Zeile geändert oder entfernt.
- **Texte:** `check_strings.py` OK, 8 Sprachen, je 367 Texte. Kein App-Text nennt eine Chance zu bestehen.

## Die 27 neuen Fundstellen, einzeln
Amtliche Seite gesperrt. Geprüft aus Fachwissen; § 15, § 45 Abs. 1c, § 2 Abs. 3a StVO, FeV Anlage 9 und die Neunte Ausnahmeverordnung zusätzlich über Suchergebnisse, nicht am Gesetzestext selbst. Deutsch und Englisch nennen dieselben Stellen.

| Fragen | Fundstelle | Urteil |
|---|---|---|
| g01 | StVO § 3 Abs. 2a (Kinder) | passt |
| g17, g27, g34 | StVO § 3 Abs. 1 (Tempo nach Wetter und Straße) | passt |
| v03, v42 | StVO § 4 Abs. 1 (Abstand) | passt; die Faustregel selbst steht nicht dort, der Text sagt das richtig |
| v11 | Autobahn-Richtgeschwindigkeits-Verordnung § 1 | passt |
| v50 | StVO § 45 Abs. 1c, § 8 Abs. 1 | passt |
| v51 | Neunte Ausnahmeverordnung zur StVO | passt |
| p02, p03 | Zeichen 205, 206, Anlage 2 | passt |
| p04, p05 | Zeichen 306, 301, Anlage 3 | passt |
| s01–s06 | Zeichen 274, 267, 250, 283, 286, 220, Anlage 2 | passt |
| s07 | Zeichen 101, Anlage 1 | passt |
| s25 | Zusatzzeichen zu 274, Anlage 2 | passt |
| b01, b33 | FeV § 4 Abs. 2 (Führerschein mitführen) | passt; für Teil I bei b01 fehlt die Stelle, der Text beschränkt sich richtig auf den Führerschein |
| t02 | StVO § 2 Abs. 3a, StVZO § 36 Abs. 4 | passt |
| e21 | FeV Anlage 9 (Schlüsselzahl 01) | passt |
| **b02** | StVO § 15 | **zweifelhaft**, M1 |
| **b08** | StVO § 15 | **zweifelhaft**, M1 |

Keine Fundstelle ist als falsch erkannt. Von den 67 Erklärungen ohne Paragraf nennen 12 die Zeichennummer; die übrigen 55 sind Faustregeln, Technik, Gesundheit, Umwelt und Verhalten.

## Mängel, alle klein
| Nr. | Mangel | Häufigkeit | Lösung und Test |
|---|---|---|---|
| M1 | b02: Lösung 200 m auf der Autobahn, § 15 nennt für schnellen Verkehr aber „etwa 100 m“. Wer nachschlägt, hält die Antwort für falsch. b08: § 15 regelt Warnblinker und Warnzeichen, nicht Weste und Schutzplanke | zwei Fragen | b02: „§ 15 nennt etwa 100 m bei schnellem Verkehr; auf der Autobahn sind rund 200 m üblich“. b08: „Warnblinker und Warndreieck: StVO § 15“. Test auf beide Texte |
| M2 | Hilfeseite `docs/vorfahrt/support.html` sagt, die Prüfungsreife erscheine „erst nach der ersten Übungsprüfung“; die Hälfte der Fragen als Bedingung fehlt | wer die Hilfe liest | Satz ergänzen |
| M3 | Hinweis „lässt sich nicht speichern“ hängt an der Hauptseite. Während einer Runde oder Prüfung liegt eine Vollbildseite darüber, er kommt voraussichtlich erst danach. Wer die App dort beendet, erfährt nichts | sehr selten (iPhone voll) | Hinweis auch in `SessionView`; am Gerät prüfen |
| M4 | Prüfung vor Mitternacht begonnen, danach verworfen: Text sagt „für heute verbraucht“, gezählt wird gestern (nachgestellt: heute 0). Zugunsten des Nutzers | sehr selten | Satz nur zeigen, wenn der Beginn heute war |
| M5 | „Stand der Fragen: Dezember 2026“ steht in der App, die 27 neuen Fundstellen hat aber noch niemand am Gesetzestext geprüft | alle, unsichtbar | vor dem Einreichen einmal amtlich abgleichen |

Kein Mangel, nur Hinweis: Wer alles richtig beantwortet, liest bei 131 gesehenen Fragen „94 bis 100 %“ und „Es sieht gut aus“; Vorbehalt und „131 von 253 gesehen“ stehen offen darunter.

## Verlorene Funktionen
Keine.

## Nicht prüfbar
Kauf bei Apple, Mitteilungen auf dem Gerät, Schild-Kamera, amtlicher Gesetzestext und Fragenkatalog, Stil der sechs übrigen Sprachen.
**Wartet auf Fotos:** „Heute“ mit neuer Zeile, „Prüfung“ mit mehr Text (große Schrift, Französisch), Ergebnis mit Thema, „Themen“, angefangene Prüfung auf „Heute“, vergangener Termin, mehrere Schilder, ruhende Erinnerung, Termin nach dem 1.7.2027.
