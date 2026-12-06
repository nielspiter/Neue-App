# Test: Wie viel von Cal AI steckt in GainPlate? Neu gezählt (6.12.2026, Fassung b)

Fortschreibung von `calai-test-2026-12-06.md` (Zugang 1, Kopf `5a70b8a6`) nach den Paketen GP-0114 bis GP-0137 (D292, Paket GP-0138).
Geprüft am Code von `claude/project-thread-rszyxa`, Kopf `c1756c66`. Gleiche 86 Funktionen wie im ersten Test, gleiche Zählweise.
Kein Gerätetest, keine Bilder oder Texte von Cal AI: geprüft ist nur, ob die Funktion im Code da und erreichbar ist
(Stufe 2 und neue Oberfläche an, wie die TestFlight-Fassung ab Werk).

**Zählregel:** Gezählt wird nur, was in rszyxa steht. Offene Pull Requests (PR) stehen nur in der Spalte „liegt als PR bereit“ und in
den Zahlen „mit offenen PR“. Offene PR am 6.12.2026 gegen rszyxa: 222 (Abnehmen), 229 (Profil a), 231 (Live-Aktivität),
234 (Speichern schlägt fehl), 239 (Wasser-Zahlfeld, „So rechnet GainPlate“), 241 (Mahlzeiten auf Heute), 242 (Leistungstest), 246 (Fotoliste).

## Zusammenfassung

| Bereich | Funktionen | in rszyxa ganz | teilweise | fehlt | Anteil ganz | mit halben Punkten | mit offenen PR: ganz | mit halben Punkten |
|---|---|---|---|---|---|---|---|---|
| Erster Start und Anmeldung | 25 | 19 | 4 | 2 | 76 % | 84 % | 20 | 86 % |
| Heute | 13 | 13 | 0 | 0 | 100 % | 100 % | 13 | 100 % |
| Eintragen | 21 | 21 | 0 | 0 | 100 % | 100 % | 21 | 100 % |
| Fortschritt | 10 | 10 | 0 | 0 | 100 % | 100 % | 10 | 100 % |
| Profil und Einstellungen | 15 | 14 | 0 | 1 | 93 % | 93 % | 14 | 93 % |
| KI-Extras | 2 | 2 | 0 | 0 | 100 % | 100 % | 2 | 100 % |
| **Gesamt** | **86** | **79** | **4** | **3** | **92 %** | **94 %** | **80 (93 %)** | **95 %** |

Vorher (erster Test): 78 % ganz, 83 % mit halben Punkten. Jetzt in rszyxa: **92 % ganz, 94 % mit halben Punkten** (+14 Punkte).
Mit allen offenen PR: **93 % ganz, 95 % mit halben Punkten**. Der erste Start bleibt der schwächste Bereich (76 %).

### Die größten Lücken
1. **Anmelden / Konto (A22)** fehlt: kein Konto, bewusst (Daten nur lokal). Entscheidung des Inhabers.
2. **Empfehlungscode (A18)** und **Freunde einladen (E13)** fehlen: brauchen ein Konto oder einen Server; keine Seite.
3. **Ziel „Abnehmen“ (A7)** nur teilweise: gebaut, aber PR 222 ist noch offen (ein offener PR hebt A7 auf ganz).
4. **Bitte um Bewertung im Einstieg (A19)**: der Kern fragt erst nach vier gelungenen Momenten; ohne Kernänderung nicht nach dem Plan auslösbar (Vorschlag im PR von GP-0120).
5. **Sprache beim Start (A2)** und **Motivations-Seiten (A16)** nur teilweise: Sprache wechselt über die iPhone-Einstellungen; die Mut-Seite hat bewusst keine Grafik „mit App klappt es besser“ (keine Versprechen).

## Was sich seit dem ersten Test geändert hat
- Erster Start: GP-0114 (Mut-Seite, andere Apps, Hindernisse, Apple Health im Fragebogen), GP-0116 (Frage verbrannte Kalorien), GP-0120 (Sprache, „Woher kennst du uns?“).
- Heute: GP-0116 (Schritte, Verbrannt), GP-0118 (Tageswertung), GP-0117 (Serie), GP-0119 (Essensvorschläge).
- Fortschritt: GP-0107 (Kalender-Monatsansicht), GP-0117 (Serie-Blatt), GP-0123 (Gewichtsverlauf mit Trend).
- Eintragen war schon 100 %; dazu kamen GP-0098, GP-0105, GP-0109, GP-0124, GP-0131 (Detailseiten, Schnell-Eintrag, Suchtreffer, Training, Menge in oz).

## Einzelliste

Zeichen: ✔ ganz, ◐ teilweise, ✘ fehlt. Spalte „PR“: Nummer des offenen PR, der die Zeile ändert (leer = keiner). Ort = `Apps/GainPlate/…`.

### Erster Start und Anmeldung

| Nr. | Cal-AI-Funktion | In rszyxa | Fundstelle / Grund | PR |
|---|---|---|---|---|
| A1 | Willkommen mit kurzer Vorführung | ✔ ganz | Sources/WelcomeDemo.swift:9 (D234) | |
| A2 | Sprache wählen | ◐ teilweise | Seite im Fragebogen Sources/Z2StartExtras.swift:39 (`languagePage`), eingebaut Sources/NewQuestionnaire.swift:179; umgestellt wird aber in den iPhone-Einstellungen (Z2LanguageStepOpener, Z2StartExtras.swift:83) | |
| A3 | Geschlecht | ✔ ganz | Sources/NewQuestionnaire.swift:186 | |
| A4 | Alter / Geburtsdatum | ✔ ganz | NewQuestionnaire.swift:193 (Jahr, ab 18) | |
| A5 | Größe | ✔ ganz | NewQuestionnaire.swift:195 | |
| A6 | Gewicht | ✔ ganz | NewQuestionnaire.swift:201 | |
| A7 | Ziel: abnehmen, halten, zunehmen | ◐ teilweise | `goalOptions` NewQuestionnaire.swift:164 bietet Aufbauen, Halten, Körperumbau; Abnehmen nicht gewählbar | 222 |
| A8 | Zielgewicht | ✔ ganz | NewQuestionnaire.swift:207 | |
| A9 | Tempo mit Schieber und Zieldatum | ✔ ganz | NewQuestionnaire.swift:233, Sources/Z2Pace.swift (D235) | |
| A10 | Wie oft Training pro Woche | ✔ ganz | NewQuestionnaire.swift:223 | |
| A11 | Woher kennst du uns? | ✔ ganz | `Z2StartExtras.sourcePage` Z2StartExtras.swift:53, eingebaut NewQuestionnaire.swift:243 (GP-0120) | |
| A12 | Schon andere Kalorien-Apps probiert? | ✔ ganz | `otherAppsPage` NewQuestionnaire.swift:68, eingebaut :246 (GP-0114) | |
| A13 | Was hält dich bisher ab? | ✔ ganz | `hurdlesPage` NewQuestionnaire.swift:79, eingebaut :247 (GP-0114) | |
| A14 | Ernährungsform | ✔ ganz | NewQuestionnaire.swift:250 | |
| A15 | Was möchtest du erreichen? | ✔ ganz | NewQuestionnaire.swift:259 | |
| A16 | Motivations-Seiten | ◐ teilweise | `motivationPage` NewQuestionnaire.swift:59, eingebaut :184: eine Mut-Seite ohne Grafik, ohne Versprechen | |
| A17 | Frage: verbrannte Kalorien zum Tagesziel? | ✔ ganz | `Z2Activity.burnedPage` Sources/Z2Activity.swift:87, eingebaut NewQuestionnaire.swift:289 (GP-0116, D47; ab Werk „Nein“) | |
| A18 | Empfehlungscode eingeben | ✘ fehlt | keine Seite (bräuchte Server) | |
| A19 | Bitte um Bewertung | ◐ teilweise | Kern `reviewPrompt` Views/RootView.swift:178, aber nicht im Einstieg (Begründung Z2StartExtras.swift:14) | |
| A20 | Mitteilungen erlauben mit Vorschau | ✔ ganz | Views/ReminderPreviewCard.swift (D48) | |
| A21 | Apple Health im Einstieg verbinden | ✔ ganz | `healthPage` NewQuestionnaire.swift:96, eingebaut :286 (GP-0114; im Schutzfall aus) | |
| A22 | Anmelden / Konto anlegen | ✘ fehlt | kein Konto (bewusst) | |
| A23 | „Plan wird erstellt“ mit Prozentzahl | ✔ ganz | Sources/Z2AnalysisSteps.swift, D60 | |
| A24 | Fertiger Plan, Werte antippen | ✔ ganz | Views/PlanRevealView.swift, Z2PlanEditViews.swift (D236) | |
| A25 | Bezahlseite mit Testphase | ✔ ganz | Kern PaywallView, Sources/PremiumRules.swift | |

### Heute

| Nr. | Cal-AI-Funktion | In rszyxa | Fundstelle / Grund | PR |
|---|---|---|---|---|
| B1 | Kalorien-Ring „übrig“ | ✔ ganz | Views/NewTodayView.swift | |
| B2 | Umschalten übrig / gegessen | ✔ ganz | Views/NewTodayView.swift (D23) | |
| B3 | Eiweiß, Kohlenhydrate, Fett | ✔ ganz | Views/NewTodayView.swift | |
| B4 | Wischkarte Ballaststoffe, Zucker, Natrium | ✔ ganz | Sources/NewTodayMicros.swift (D22) | |
| B5 | Schritte-Karte | ✔ ganz | `Z2ActivityCards` Views/Z2ActivityCards.swift:9, eingebaut Views/NewTodayPages.swift:93 (GP-0116; nur mit Apple Health) | |
| B6 | Karte „verbrannte Kalorien“ | ✔ ganz | wie B5; „Verbrannt“ im Schutzfall aus (`Z2Activity.showsBurned`, Z2Activity.swift:49) | |
| B7 | Wasser | ✔ ganz | Sources/Z2WaterSheet.swift (D229) | 239 (Menge in ml tippen) |
| B8 | Wochenleiste oben | ✔ ganz | Views/NewTodayView.swift:291 (D254) | |
| B9 | Tageswertung | ✔ ganz | `NewDayScore` Sources/NewDayScore.swift:11, Karte Views/NewDayScoreViews.swift:6, in Views/NewDaySheet.swift:19 (GP-0118; im Schutzfall ohne Zahl) | |
| B10 | Eintragsliste mit Uhrzeit | ✔ ganz | Views/NewTodayView.swift (D40) | 241 (Gruppen je Mahlzeit) |
| B11 | Laufende Foto-Auswertung als Karte | ✔ ganz | Sources/PendingMeals.swift | |
| B12 | Leerer Tag mit Hinweis | ✔ ganz | Views/NewTodayView.swift:144, Sources/Z2EmptyStates.swift | |
| B13 | Serie (Streak) | ✔ ganz | `Z2StreakChip` Views/Z2StreakViews.swift:6, Blatt :45, auf Heute Views/NewTodayView.swift:276 (GP-0117) | |

### Eintragen (unverändert 21 von 21)

| Nr. | Cal-AI-Funktion | In rszyxa | Fundstelle / Grund | PR |
|---|---|---|---|---|
| C1 | Plus-Knopf mit Auswahl | ✔ ganz | Sources/Z2PlusSheet.swift:9 | |
| C2 | Essen fotografieren | ✔ ganz | Kern ScanFlowView | |
| C3 | Strichcode | ✔ ganz | Views/NewBarcodeFlowView.swift | |
| C4 | Nährwert-Etikett fotografieren | ✔ ganz | Views/NewBarcodeFlowView.swift (Etikett) | |
| C5 | Lebensmittel suchen | ✔ ganz | Views/NewSearchSheet.swift; Treffer mit Portion und Plus-Knopf (GP-0124), Vorschläge und Weitere Nährwerte Sources/Z2SearchExtras.swift:11 (GP-0131); deutsche BLS-Liste fehlt noch (D20) | |
| C6 | Mahlzeit in Worten beschreiben | ✔ ganz | Views/NewSearchSheet.swift | |
| C7 | Mahlzeit einsprechen | ✔ ganz | Sources/Z2Voice.swift | |
| C8 | Gespeichert / Lesezeichen | ✔ ganz | Sources/Z2SavedCards.swift:11 (D278) | |
| C9 | Zuletzt gegessen | ✔ ganz | Sources/NewSearchLogic.swift | |
| C10 | Eigenes Lebensmittel anlegen | ✔ ganz | Views/OwnFoodsScreen.swift (D217) | |
| C11 | Eigene Mahlzeit anlegen | ✔ ganz | Views/OwnDishViews.swift (D217) | |
| C12 | Mengen-Blatt mit Portionen | ✔ ganz | Sources/Z2EntryAmount.swift:8, Z2ItemAmounts.swift | |
| C13 | Foto-Ergebnis: Posten einzeln ändern | ✔ ganz | Views/Z2ItemAmountViews.swift (D215) | |
| C14 | Ergebnis berichtigen | ✔ ganz | Sources/MealCorrections.swift, Views/CorrectionViews.swift | |
| C15 | Training eintragen | ✔ ganz | Sources/Z2TrainingModes.swift:12, Sources/Stage2Training.swift:9 (GP-0131) | |
| C16 | Gewicht eintragen | ✔ ganz | Sources/Z2WeightEntry.swift (D253) | 234 (Fehlerkarte beim Speichern) |
| C17 | Kurzanleitung vor dem ersten Foto | ✔ ganz | Views/NewPhotoIntroView.swift (D54) | |
| C18 | Eintrag-Detail | ✔ ganz | Sources/Z2EntryDetail.swift (D216, D275, Menge in oz GP-0131) | |
| C19 | Auf Ursprungswert zurücksetzen | ✔ ganz | Sources/Z2EntryDetail.swift (D245) | |
| C20 | Eintrag kopieren / wiederholen | ✔ ganz | Sources/Z2EntryCopy.swift (D266) | |
| C21 | Löschen mit Rückgängig | ✔ ganz | Sources/UndoBar.swift | |

### Fortschritt

| Nr. | Cal-AI-Funktion | In rszyxa | Fundstelle / Grund | PR |
|---|---|---|---|---|
| D1 | Gewichtskurve mit Zeitraum | ✔ ganz | Sources/Z2WeightHistory.swift:13, Views/Z2WeightHistoryView.swift, aufgerufen Views/NewProgressView.swift:176 (GP-0123 Trend und Zeitraum-Chips) | |
| D2 | Ziel und „noch X kg“ | ✔ ganz | Views/NewProgressView.swift | |
| D3 | Nächstes Wiegen in N Tagen | ✔ ganz | Views/NewProgressView.swift (D51) | |
| D4 | Gewichtsveränderung 3 bis 90 Tage | ✔ ganz | Sources/NewProgressSummary.swift (D50) | |
| D5 | Tageskalorien-Balken mit Wochen-Umschalter | ✔ ganz | Views/NewProgressView.swift (D28) | |
| D6 | Energieverbrauch | ✔ ganz | Sources/Expenditure.swift (D68) | |
| D7 | BMI mit Erklärung | ✔ ganz | Sources/Z2BmiExplain.swift (D230) | |
| D8 | Fortschrittsfotos | ✔ ganz | Views/ProgressPhotosCard.swift (D231) | |
| D9 | Serie / Abzeichen | ✔ ganz | Serie Views/Z2StreakViews.swift:45 (GP-0117), Abzeichen Sources/Achievements.swift | |
| D10 | Kalender-Monatsansicht | ✔ ganz | `Z2MonthDots` Sources/Z2MonthDots.swift:7, Monatsraster Views/BookingViews.swift:1037 (GP-0107, D277) | |

### Profil und Einstellungen

| Nr. | Cal-AI-Funktion | In rszyxa | Fundstelle / Grund | PR |
|---|---|---|---|---|
| E1 | Persönliche Angaben ändern | ✔ ganz | Views/NewPersonalDataView.swift | |
| E2 | Ziele ändern | ✔ ganz | Views/NewNutritionGoalsSection.swift, Z2GoalCardsSection.swift (D258) | |
| E3 | Einheiten | ✔ ganz | Sources/Z2Units.swift:9 (GP-0111, D281) | |
| E4 | Hell / Dunkel | ✔ ganz | Sources/Z2Appearance.swift (D233) | |
| E5 | Sprache | ✔ ganz | Sources/Z2LanguageRow.swift (D269) | |
| E6 | Erinnerungen | ✔ ganz | Sources/Z2ReminderCards.swift:8 (GP-0110, D280) | |
| E7 | Apple Health | ✔ ganz | Sources/HealthSync.swift, Views/HealthViews.swift | |
| E8 | Abo verwalten / wiederherstellen | ✔ ganz | Views/PremiumViews.swift | |
| E9 | Alles löschen | ✔ ganz | Views/AppDataScreen.swift (D66) | |
| E10 | Hilfe und häufige Fragen | ✔ ganz | Views/HelpCenterView.swift, Sources/Z2HelpArticles.swift | 239 („So rechnet GainPlate“) |
| E11 | Funktion vorschlagen | ✔ ganz | Sources/FeatureSuggestion.swift (D270) | |
| E12 | Rechtliches | ✔ ganz | Views/AboutViews.swift | |
| E13 | Freunde einladen | ✘ fehlt | keine Seite (bräuchte Empfehlungsweg) | |
| E14 | Ringfarben erklärt | ✔ ganz | Views/NewRingsExplainedView.swift (D232) | |
| E15 | Widget auf dem Home-Bildschirm | ✔ ganz | Widget/GainPlateWidget.swift | |

### KI-Extras

| Nr. | Cal-AI-Funktion | In rszyxa | Fundstelle / Grund | PR |
|---|---|---|---|---|
| F1 | Essensvorschläge passend zum Rest des Tages | ✔ ganz | `NewTodayIdeasCard` Views/NewTodayIdeasCard.swift:10, auf Heute Views/NewTodayView.swift:172 (GP-0119; nur Stufe 2, nie im Schutzfall) | |
| F2 | Wochenrückblick | ✔ ganz | Sources/WeekReview.swift (D211) | |

## Zusatz: Funktionen, die in den 86 nicht stehen (nicht mitgezählt)
Beim Durchsehen der offenen PR fielen Cal-AI-Funktionen auf, die die erste Liste nicht hatte. Sie sind keine Zeilen der 86 und ändern die Prozente oben nicht.

| Funktion | In rszyxa | PR |
|---|---|---|
| Profil in Gruppen („Ich“, „Ziele und Tracking“, „Daten“, „Support und Rechtliches“) | ✘ fehlt | 229 |
| PDF-Bericht (7/30/90 Tage, gesamt) | ✘ fehlt (Export als Tabelle ist da: Sources/Export.swift) | 229 |
| Support per E-Mail (Mail-Entwurf; bleibt aus, bis `HelpCenter.supportEmail` gesetzt ist) | ✘ fehlt | 229 |
| Übrige Kalorien auf morgen übertragen in den Einstellungen (Regel `Rollover` ist da: Sources/Rollover.swift:24) | ◐ teilweise | 229 |
| Live-Aktivität „Noch offen heute“ (Sperrbildschirm, Dynamic Island) | ✘ fehlt | 231 |
| Wassermenge in ml eintippen | ✘ fehlt | 239 |
| Seite „So rechnet GainPlate“ | ✘ fehlt | 239 |
| Fehlerkarte „Speichern schlägt fehl“ | ◐ teilweise (allgemeine Fehlerzustände: Sources/Z2ErrorStates.swift:39) | 234 |
| Mahlzeiten als Kopfzeilen auf Heute | ✘ fehlt | 241 |

## Bewusst nicht gezählt
Serie-Rettung kaufen, Rabatt nach Ablehnen, Werbung. Offene Bedingungen des Inhabers: Konto (A22), Empfehlungscode (A18), Freunde einladen (E13) brauchen eine Entscheidung zu Konto und Server.
