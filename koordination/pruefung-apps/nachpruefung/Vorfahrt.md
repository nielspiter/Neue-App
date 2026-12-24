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
