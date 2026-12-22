# Trinota (Bauchgefuehl) – Funktionsprüfung

App `Apps/Bauchgefuehl` · Zweig `claude/schwangerschaft-leitbild` · Commit `3f2d3586b` · geprüft 22.12.2026
**Urteil:** Woche, Essens-Prüfung und Werkzeuge laufen, aber Ende der Schwangerschaft, Warnzeichen, Vorsorge-Zeiten und ein mögliches falsches Grün sind vor jeder Freigabe zu beheben.
Belege: Bilder = `docs/screenshots/Bauchgefuehl-*.jpg` (Stand 15./16.12., älter als der Code); Tests = `Tests/*.swift` (hier nicht neu gelaufen). Nur Quelltext = höchstens „halb“.

| Funktion | Soll-Quelle | Stufe | Beleg |
|---|---|---|---|
| Woche aus dem Termin (23+4) | APP.md | geht | Bild 3-heute; `testWeekFromDueDate` |
| Eingabewege: Termin, Periode, Woche+Tage, Transfer | SOLL.md | fehlt | Fragebogen nur ganze Wochen, Profil nur Termin |
| Zeitzone/Sommerzeit | Messlatte | halb | Termin als Zeitpunkt gespeichert: Reise nach Westen verschiebt ihn um einen Tag |
| Termin überschritten | SOLL.md | halb | „noch 0 Tage“, danach für immer 42+6 |
| Woche für Woche | SOLL.md | halb | Bild 5-woche; Zahlen ohne Quelle, „Grapefruit“ neben 29 cm |
| Vorsorge-Fahrplan | SOLL.md | Schein | Fenster eine Woche zu spät; Vergangenes gilt ungefragt als „erledigt“ |
| Foto-Prüfung mit Ampel und Rückfrage | SOLL.md | geht | Bild 4-ergebnis; `testAnswerDecidesYellow` |
| Nie zu milde Einstufung | Messlatte A12 | halb | Nach einer Antwort entfällt das strengere Gesamturteil; Tabelle/Alkohol nur DE/EN-Wörter |
| Beispiel-Ergebnis ohne Schlüssel | Messlatte | Schein | wird als echte Prüfung samt Koffein gespeichert |
| Lebensmittel-Liste | SOLL.md | halb | `testLexiconSearchFindsEntries`; kein Bild |
| Koffein, Folsäure/Jod | SOLL.md | geht | Bild 3-heute; `testCaffeineTotalsOnlyToday`, `testSupplementStreak` |
| Tritte, Wehen-Timer | SOLL.md | halb | `testFiveOneOneRule`; vor der 37. Woche kein eigener Hinweis, kein Anruf |
| Werte (Gewicht, Blutdruck, Zucker) | SOLL.md | halb | nimmt 5 kg oder 80/120 an; hohe Werte ohne jeden Hinweis |
| Warnzeichen, Notruf, eigene Nummer | Messlatte Gesundheit | fehlt | im Code nirgends |
| Beschwerden | SOLL.md | halb | Baustein „mood“ ohne Text; Knopf bleibt auf „Gespeichert“ |
| Termine mit Erinnerung | SOLL.md | halb | nicht änderbar, Vergangenes nicht löschbar; „Morgen“ auch zwei Stunden vorher |
| Erinnerung bei verweigerter Erlaubnis | BAUER Funde | Schein | Termin-Schalter bleibt an, keine Erklärung |
| Ende der Schwangerschaft/Fehlgeburt | Messlatte Gesundheit | Schein | führt in „In welcher Woche bist du?“; Termin-Mitteilungen kommen weiter |
| Bericht als PDF | SOLL.md | halb | heißt „Bauchgefuehl-Bericht“, bleibt im Zwischenspeicher, kürzt still |
| Listen, Bauchfotos | SOLL.md | halb | nur Quelltext; nach Abo-Ende eigene Einträge gesperrt |
| Alles löschen | Messlatte | halb | Rückfrage nennt nicht, was weg ist; PDF bleibt; löscht auch die Testende-Erinnerung |
| Bezahlseite | Messlatte | halb | Bild 8-bezahlseite; wirbt mit der kostenlosen Kliniktasche |
| Sprache umstellen | SOLL.md | halb | `testLanguageChoice`; Kern-Seiten bleiben in der iPhone-Sprache |
| Datenschutzseite | Messlatte | halb | alter Name; Toxoplasmose-Angabe fehlt bei der Übertragung |

## Aufgaben (nach Wirkung)
1. **Bauchgefuehl-P1 Ende der Schwangerschaft.** Problem: Nach einem Verlust kommt „Morgen: Ultraschall“ und die Wochenfrage. Änderung: ruhiger eigener Zustand für Geburt und Verlust, keine Baby-Inhalte, alle App-Erinnerungen aus, Hilfe-Wege, Einträge/Bericht/Abo/Löschen erreichbar, Neubeginn nur auf Wunsch (`Pregnancy.swift`, neu `Views/ClosingView.swift`, `RootView`, `ProfileScreen`). Abnahme: Test „Erinnerungen und Termin weg, Einträge da“, Bilder beider Wege. Inhaber: nein.
2. **Bauchgefuehl-P2 Warnzeichen.** Problem: nirgends klar, wann man anruft. Änderung: Seite „Wann sofort anrufen“ mit eigener Nummer und Notruf je Land; Verweise aus Heute, Tritte, Wehen, Beschwerden, Werte; Wehen vor 37+0; Hinweis ab 140/90 und 160/110; sinnvolle Wertebereiche (neu `Warning.swift`, `Views/UrgentView.swift`, `EntryTools`, `TimerTools`). Abnahme: Tests der Schwellen und Nummern, Bild. Inhaber: nein.
3. **Bauchgefuehl-P3 Nie falsches Grün.** Änderung: strengeres Gesamturteil bleibt nach Antworten; Stichwörter für alle 8 Sprachen; Beispiel nie speichern (`Pregnancy.swift`, `Lexicon.swift`, `FoodResultView`). Abnahme: Tests je Sprache. Inhaber: nein.
4. **Bauchgefuehl-P4 Termin und Woche.** Änderung: Speicherung als Kalendertag mit Übernahme alter Werte; vier Eingabewege mit Sofort-Ergebnis in Start und Profil; „x Tage über Termin“; danach sanfte Nachfrage (`Pregnancy.swift`, neu `Views/DueDateView.swift`, `HomeView`, `ProfileScreen`). Abnahme: Tests Zeitzone, Sommerzeit, 40+x, alle Wege. Inhaber: nein.
5. **Bauchgefuehl-P5 Vorsorge-Fahrplan.** Änderung: 8+0–11+6, 18+0–21+6, 28+0–31+6 (Mutterschafts-Richtlinien); Haken nur selbst gesetzt, sonst „Zeitraum vorbei“ (`CarePlanView`, `Weeks.swift`, Texte). Abnahme: Test der Fenster, Bild. Inhaber: nein.
6. **Bauchgefuehl-P6 Größe und Gewicht mit Quelle.** Änderung: gerechnet statt getippt: Robinson/Fleming 1975, Haase-Regel, Hadlock 1991; Vergleich passt zum Gewicht; Quelle in der App (`Weeks.swift`, Texte). Abnahme: Tests gegen Formelwerte. Inhaber: nein.
7. **Bauchgefuehl-P7 Erinnerungen und Termine.** Änderung: Schalter nur an, wenn geplant; Hinweis mit Weg zu den iPhone-Einstellungen; Termine ändern/löschen; richtiger Mitteilungstext; nur eigene Mitteilungen löschen (`EntryTools`, `ProfileScreen`, `Pregnancy.swift`). Abnahme: Tests Zeitpunkt und Text. Inhaber: nein.
8. **Bauchgefuehl-P8 Daten, Bezahlseite, Sprache.** Änderung: Lösch-Rückfrage nennt alles, PDF wird gelöscht; Datenschutzseite vollständig; Bezahlseite nur echte Plus-Inhalte, eigene Einträge bleiben offen; Kern-Texte in der App-Sprache (`Recipe`, `Report`, `ToolsView`, `docs/bauchgefuehl/*.html`). Abnahme: Tests, Bilder. Inhaber: nein; der Name des Verantwortlichen auf der Datenschutzseite: ja.
