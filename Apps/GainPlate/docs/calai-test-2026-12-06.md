# Test: Wie viel von Cal AI steckt in GainPlate? (6.12.2026)

Gemacht von Zugang 1 (Koordinator, Chat „Apps · Koordination · Teil 1“) auf Wunsch von Niels, 6.12.2026.
Geprüft am Code des GainPlate-Zweigs `claude/project-thread-rszyxa`, Kopf `5a70b8a6`, so wie die TestFlight-Fassung ab Werk läuft
(neue Oberfläche und Stufe 2 an). Jede Zeile ist eine einzelne Cal-AI-Funktion, mit Fundstelle im Code.

**Grenzen des Tests:** Die Bildschirmliste von Cal AI (Inventar Nr. 1 bis etwa 105) liegt nur im Projektordner des
GainPlate-Strangs, nicht im Repo. Diese Liste ist darum neu aufgestellt: aus den Inventar-Nummern, die `AUFGABEN.md` nennt,
dem Funktionsvergleich `docs/branche/funktionen/GainPlate.md` und dem bekannten Ablauf von Cal AI. Kein Gerätetest, kein
Bildvergleich; geprüft ist, ob die Funktion im Code da und für Nutzer erreichbar ist. Bewusst Weggelassenes (Serie-Rettung
kaufen, Rabatt nach Ablehnen, Werbung) zählt nicht mit.

## Ergebnis

| Bereich | Funktionen | ganz | teilweise | fehlt | Anteil ganz | mit halben Punkten |
|---|---|---|---|---|---|---|
| Erster Start und Anmeldung | 25 | 14 | 4 | 7 | 56 % | 64 % |
| Heute | 13 | 9 | 2 | 2 | 69 % | 77 % |
| Eintragen | 21 | 21 | 0 | 0 | 100 % | 100 % |
| Fortschritt | 10 | 8 | 1 | 1 | 80 % | 85 % |
| Profil und Einstellungen | 15 | 14 | 0 | 1 | 93 % | 93 % |
| KI-Extras | 2 | 1 | 1 | 0 | 50 % | 75 % |
| **Gesamt** | 86 | 67 | 8 | 11 | 78 % | 83 % |

**Gesamt: 78 % ganz umgesetzt, 83 % wenn „teilweise“ halb zählt.** Schwächster Bereich ist der erste Start (56 %):
Niels' Beobachtung stimmt. Eintragen ist vollständig (100 %).

## Was GainPlate hat und Cal AI nicht
- Ziel passt sich jede Woche an das echte Gewicht an (`WeeklyCheck`, auf Fortschritt verdrahtet).
- Schutz: ab 18, Essstörungs-Frage, keine Zahlen im Schutzfall.
- Kein Konto, alle Einträge nur auf dem iPhone; Export und Sicherung.
- Apple-Watch-App und Watch-Widget, Siri-Kurzbefehle.
- Spanne statt scheinbar genauer Zahl im Foto-Ergebnis.

## Einzelliste

### Erster Start und Anmeldung

| Nr. | Cal-AI-Funktion | GainPlate | Fundstelle / Grund |
|---|---|---|---|
| A1 | Willkommen mit kurzer Vorführung | ✔ ganz | WelcomeDemo.swift, FirstStartViews.swift (D234) |
| A2 | Sprache wählen | ◐ teilweise | nur über iPhone-Einstellungen (Z2LanguageRow), keine eigene Wahl beim Start |
| A3 | Geschlecht | ✔ ganz | NewQuestionnaire „sex“ |
| A4 | Alter / Geburtsdatum | ✔ ganz | „birthYear“ (Jahr statt Datum, ab 18) |
| A5 | Größe | ✔ ganz | „height“ |
| A6 | Gewicht | ✔ ganz | „weight“ |
| A7 | Ziel: abnehmen, halten, zunehmen | ◐ teilweise | Aufbauen, Halten, Körperumbau; Abnehmen fehlt |
| A8 | Zielgewicht | ✔ ganz | „target“ |
| A9 | Tempo mit Schieber und Zieldatum | ✔ ganz | Z2Pace (D235) |
| A10 | Wie oft Training pro Woche | ✔ ganz | „trainingDays“ |
| A11 | Woher kennst du uns? | ✘ fehlt | keine Seite |
| A12 | Schon andere Kalorien-Apps probiert? | ✘ fehlt | keine Seite |
| A13 | Was hält dich bisher ab? (Hindernisse) | ✘ fehlt | keine Seite |
| A14 | Ernährungsform | ✔ ganz | „diet“ (D41) |
| A15 | Was möchtest du erreichen? | ✔ ganz | „wishes“ (D41) |
| A16 | Motivations-Seiten (Grafik „mit App klappt es besser“, „du schaffst das“) | ✘ fehlt | keine Seite |
| A17 | Frage: verbrannte Kalorien zum Tagesziel? | ✘ fehlt | D47 vorbereitet, aus |
| A18 | Empfehlungscode eingeben | ✘ fehlt | keine Seite |
| A19 | Bitte um Bewertung | ◐ teilweise | vorhanden (CoreServices), aber nicht im Einstieg |
| A20 | Mitteilungen erlauben mit Vorschau | ✔ ganz | D48 |
| A21 | Apple Health im Einstieg verbinden | ◐ teilweise | nur später im Profil |
| A22 | Anmelden / Konto anlegen (Apple, Google, E-Mail) | ✘ fehlt | kein Konto (bisher bewusst: Daten nur auf dem iPhone) |
| A23 | „Plan wird erstellt“ mit mitlaufender Prozentzahl | ✔ ganz | D60 |
| A24 | Fertiger Plan, Werte antippen zum Ändern | ✔ ganz | PlanRevealView, D42, D236 |
| A25 | Bezahlseite mit kostenloser Testphase | ✔ ganz | Kern PaywallView, PremiumRules |

### Heute

| Nr. | Cal-AI-Funktion | GainPlate | Fundstelle / Grund |
|---|---|---|---|
| B1 | Kalorien-Ring „übrig“ | ✔ ganz | NewTodayView |
| B2 | Umschalten übrig / gegessen | ✔ ganz | D23 |
| B3 | Eiweiß, Kohlenhydrate, Fett als Kacheln | ✔ ganz | NewTodayView |
| B4 | Wischkarte Ballaststoffe, Zucker, Natrium | ✔ ganz | D22, D219 |
| B5 | Schritte-Karte aus Apple Health | ✘ fehlt | D7 wartet auf Niels |
| B6 | Karte „verbrannte Kalorien“ | ✘ fehlt | D7 wartet auf Niels |
| B7 | Wasser | ✔ ganz | D24, D229 |
| B8 | Wochenleiste oben | ✔ ganz | D254 |
| B9 | Tageswertung (Health Score) | ◐ teilweise | Tagesübersicht bewusst ohne Punktzahl |
| B10 | Eintragsliste mit Uhrzeit | ✔ ganz | D40 |
| B11 | Laufende Foto-Auswertung als Karte auf Heute | ✔ ganz | PendingMeals (P4) |
| B12 | Leerer Tag mit Hinweis | ✔ ganz | D57, D83 |
| B13 | Serie (Streak) | ◐ teilweise | „Tage mit Einträgen“ statt Serie |

### Eintragen

| Nr. | Cal-AI-Funktion | GainPlate | Fundstelle / Grund |
|---|---|---|---|
| C1 | Plus-Knopf mit Auswahl | ✔ ganz | Z2PlusSheet |
| C2 | Essen fotografieren | ✔ ganz | Kern ScanFlowView |
| C3 | Strichcode | ✔ ganz | NewBarcodeFlowView |
| C4 | Nährwert-Etikett fotografieren | ✔ ganz | NewBarcodeFlowView labelScan |
| C5 | Lebensmittel suchen | ✔ ganz | NewSearchSheet (deutsche BLS-Liste fehlt noch, D20) |
| C6 | Mahlzeit in Worten beschreiben | ✔ ganz | NewSearchSheet describeRow |
| C7 | Mahlzeit einsprechen | ✔ ganz | DictationButton in TextEntrySection |
| C8 | Gespeichert / Lesezeichen | ✔ ganz | D25, D78 |
| C9 | Zuletzt gegessen | ✔ ganz | NewSearchLogic |
| C10 | Eigenes Lebensmittel anlegen | ✔ ganz | D217 |
| C11 | Eigene Mahlzeit anlegen | ✔ ganz | D217 |
| C12 | Mengen-Blatt mit Portionen | ✔ ganz | D34, D53, D215 |
| C13 | Foto-Ergebnis: Posten einzeln ändern | ✔ ganz | D215 |
| C14 | Ergebnis berichtigen („Fix result“) | ✔ ganz | MealCorrections, CorrectionViews |
| C15 | Training eintragen | ✔ ganz | D26, D206 |
| C16 | Gewicht eintragen | ✔ ganz | D253 |
| C17 | Kurzanleitung vor dem ersten Foto | ✔ ganz | D54 |
| C18 | Eintrag-Detail | ✔ ganz | D216 |
| C19 | Auf Ursprungswert zurücksetzen | ✔ ganz | D245 |
| C20 | Eintrag kopieren / wiederholen | ✔ ganz | D266 |
| C21 | Löschen mit Rückgängig | ✔ ganz | D199 |

### Fortschritt

| Nr. | Cal-AI-Funktion | GainPlate | Fundstelle / Grund |
|---|---|---|---|
| D1 | Gewichtskurve mit Zeitraum | ✔ ganz | WeightWeekCurve, D208 |
| D2 | Ziel und „noch X kg“ | ✔ ganz | D101 |
| D3 | Nächstes Wiegen in N Tagen | ✔ ganz | D51 |
| D4 | Gewichtsveränderung 3 bis 90 Tage | ✔ ganz | D50 |
| D5 | Tageskalorien-Balken mit Wochen-Umschalter | ✔ ganz | D28, D63 |
| D6 | Energieverbrauch und seine Änderungen | ✔ ganz | D68 |
| D7 | BMI mit Erklärung | ✔ ganz | D230 |
| D8 | Fortschrittsfotos | ✔ ganz | ProgressPhotos, D231 |
| D9 | Serie / Abzeichen-Seite | ◐ teilweise | Abzeichen ja, Serie bewusst aus |
| D10 | Kalender-Monatsansicht | ✘ fehlt | D277 offen |

### Profil und Einstellungen

| Nr. | Cal-AI-Funktion | GainPlate | Fundstelle / Grund |
|---|---|---|---|
| E1 | Persönliche Angaben ändern | ✔ ganz | NewPersonalDataView |
| E2 | Ziele ändern | ✔ ganz | D258 |
| E3 | Einheiten | ✔ ganz | D85 |
| E4 | Hell / Dunkel | ✔ ganz | D233 |
| E5 | Sprache | ✔ ganz | D269 |
| E6 | Erinnerungen | ✔ ganz | D89, D97 |
| E7 | Apple Health | ✔ ganz | HealthSync, D65 |
| E8 | Abo verwalten / wiederherstellen | ✔ ganz | PremiumViews |
| E9 | Alles löschen | ✔ ganz | D66 |
| E10 | Hilfe und häufige Fragen | ✔ ganz | D218 |
| E11 | Funktion vorschlagen | ✔ ganz | D270 |
| E12 | Rechtliches | ✔ ganz | AboutViews |
| E13 | Freunde einladen | ✘ fehlt | keine Seite |
| E14 | Ringfarben erklärt | ✔ ganz | D33, D232 |
| E15 | Widget auf dem Home-Bildschirm | ✔ ganz | Widget/ |

### KI-Extras

| Nr. | Cal-AI-Funktion | GainPlate | Fundstelle / Grund |
|---|---|---|---|
| F1 | Essensvorschläge passend zum Rest des Tages | ◐ teilweise | TodayIdeas nur auf der alten Oberfläche |
| F2 | Wochenrückblick | ✔ ganz | D211 |

## Was jetzt passiert
- Paket GP-0114 (Zugang 2): fehlende Einstiegs-Seiten, die ohne Kern-Änderung gehen.
- Frage an Niels: Anmelden/Konto, „Woher kennst du uns?“, Empfehlungscode (siehe Chat 6.12.).
- Schon offen und auf Niels wartend: Schritte- und Verbrannt-Karte (D7), Frage „verbrannte Kalorien zum Ziel“ (D47).
- Offene Pakete: Kalender-Monatsansicht (D277). Essensvorschläge auf die neue Oberfläche holen: neues Paket, wenn GP-0114 läuft.
