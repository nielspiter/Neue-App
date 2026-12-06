# GP-0042 (D213): Fehlende Fragebogen-Seiten, was das Rezept ohne Kern-Änderung kann

- Datum: 6.12.2026 · Zugang 2 (Helfer Sonnet) · Stand: Zweig `claude/project-thread-rszyxa`
- Nur Vorschlag, nichts gebaut. Kern (`Packages/PhotoCore`) wurde nur gelesen.

## Wichtiger Vorbehalt: das Inventar fehlt

Das Cal-AI-Inventar `calai-bildschirm-inventar.md` liegt weder im Repo noch in einem der 155 Zweige noch im Drive
(gesucht; `docs/stufe2-vorschlaege.md` Zeile 20 sagt dasselbe). Welche Seite hinter Nr. 3, 8, 12, 15 und 18 steht,
ist hier deshalb **nicht belegt**. Die Nummern 3, 8, 12, 15, 18 sind zugleich Nummern der Stufe-2-Liste
(`stufe2-vorschlaege.md`), dort aber keine Fragebogen-Seiten (Formen, Gruppen, Suche, Plansatz, Gewichtskurve).
Darum ist die Antwort **nach Seitentyp** gegeben (A bis E). Die Spalte „Nr." muss Zugang 1 oder der GainPlate-Strang
anhand des Inventars ausfüllen. Die Typen sind die, die dem Fragebogen heute fehlen und die ein Cal-AI-Einstieg
üblicherweise hat (bekannte Lücke: `AUFGABEN.md` D31/D41 „Vorname geht im Kern nicht“, D47 „Verbrannte Kalorien“).

## Was das Rezept kann (Beleg)

Der Fragebogen ist eine Liste `[OnboardingQuestion]`, die die App an `CoreRoot` gibt (`GainPlateApp.swift:26-27`,
Liste: `NewQuestionnaire.swift:89-187`). Die Seitentypen sind fest im Kern:

| Typ | Kern-Beleg |
|---|---|
| `info` (Symbol + Aufzählung, feste Texte) | `OnboardingModel.swift:40` |
| `showcase` (Foto + Zeilen + Fußsatz, feste Texte) | `OnboardingModel.swift:44` |
| `choice` (Auswahl, geht sofort weiter) / `multiChoice` | `OnboardingModel.swift:46, 48`; Darstellung `OnboardingFlow.swift:269-302` |
| `number` (Zahl mit Einheit, Startwert aus früheren Antworten) | `OnboardingModel.swift:50`; `OnboardingFlow.swift:303-315` |
| `birthYear` | `OnboardingModel.swift:52`; `OnboardingFlow.swift:316-330` |
| Sichtbarkeit nach Antworten (`isVisible`), „Überspringen“ (`isSkippable`) | `OnboardingModel.swift:60, 62`; Überspringen `OnboardingFlow.swift:147-152` |
| Antworten sind nur Text je Schlüssel, lokal | `OnboardingModel.swift:100-116` (`OnboardingAnswers.values`), `OnboardingStore` ab Zeile 119 |

Es gibt **kein** Textfeld (`grep TextField` in `OnboardingFlow.swift`: 0 Treffer) und keine frei gebaute Seite im
Fragebogen. Die Titel sind feste Zeichenketten (`let title: String`, `OnboardingModel.swift:55`), sie reagieren nicht auf Antworten.

Ablauf danach: Fragebogen, dann `plan:`-Block, dann App (`CoreServices.swift:159-175`). Der `plan:`-Block ist ein
**freier ViewBuilder der App** (`CoreServices.swift:133-139`, `plan: (OnboardingAnswers, continue) -> Plan`). GainPlate
schiebt dort schon eigene Seiten vor den Plan: `GainPlateApp.swift:33-42` mit `P8StartSteps`
(`Views/BasicsLessonsView.swift:12-46`: Grundlagen-Seiten, dann Apple-Health-Angebot, dann `PlanRevealView`).
Das ist der Weg für alles, was der Fragebogen-Typ nicht kann. Er liegt in der App, nicht im Kern. Die Antworten sind dort
als `OnboardingAnswers` verfügbar (Parameter `answers` im `plan:`-Block, heute mit `_` ignoriert, `GainPlateApp.swift:33`).

## Die Seitentypen

| Typ | Nr. (zu bestätigen) | Ohne Kern-Änderung? | Wie | Kern-Wunsch (ein Satz) |
|---|---|---|---|---|
| A. Auswahl-Seite, z. B. „Hindernisse“, „Woher kennst du uns“, „Verbrannte kcal zum Tagesziel?“ | ? | **ja** | Eine `OnboardingQuestion` mit `.choice` oder `.multiChoice` in `NewQuestionnaire.questions`, wie Ernährungsform und Wünsche (`NewQuestionnaire.swift:150-168`). Antwort liegt in `OnboardingAnswers`, ändert den Plan nur, wenn `planAnswers` (`:71`) sie nutzt. Nutzen muss vorhanden sein („jede Frage nützt“, `SOLL.md` A18); Datenschutz: nur lokal. D47 bleibt aus, bis Niels Frage 7 beantwortet. | keiner |
| B. Zahl-/Datumsseite (Zahl, Jahr) | ? | **ja** | `.number` oder `.birthYear` (`:103-121`). Ein Datum mit Tag und Monat geht nicht, nur Jahr. | optional: Datumsart (`.birthDate`) |
| C. Info-Seite mit festem Text oder Beispiel („So arbeitet GainPlate“, „Ergebnisse“) | ? | **ja, mit Grenze** | `.info` (Symbol + Zeilen) oder `.showcase` (echtes Foto, `Recipe.questions[0]` nutzt es, `Recipe.swift:166-176`). Kein Diagramm, keine eigene Gestaltung; Texte fest. Alternativ als eigene Seite im `plan:`-Block (`P8StartSteps`-Weg), dort ist alles SwiftUI möglich. Ehrlichkeit: keine Erfolgs- oder Gesundheitsversprechen, keine erfundenen Zahlen. | keiner nötig; Wunsch nur, wenn die Seite *im* Fragebogen mit Fortschrittsbalken und Zurück-Knopf stehen soll und ein Diagramm braucht: ein Seitentyp `custom(view)` |
| D. Info-Seite, die auf Antworten reagiert („Dein Ziel ist realistisch“, Plansatz) | ? | **teilweise** | Im Fragebogen: je Fall eine eigene Seite mit `isVisible` (z. B. je Ziel Aufbauen/Halten/Körperumbau, `OnboardingModel.swift:60`), Texte fest, **keine** eingesetzten Zahlen. Mit Zahlen (z. B. kcal, Wochen): nur im `plan:`-Block, dort ist `answers` da und `GainPlan` ist rechenbar (`PlanRevealView` tut es, `Views/PlanRevealView.swift:101-179`); Plan-Seite selbst nicht ändern (Stufe 2: Nr. 15 liegt als GP-0038). | Titel und Aufzählung als Funktion der Antworten (`(OnboardingAnswers) -> String`) statt fester Zeichenkette |
| E. Textfeld (Vorname) | ? | **nein** im Fragebogen | Kein Textfeld-Typ (s. o.; `AUFGABEN.md` D31/D41 hält das schon fest). Ersatz: eigene Seite im `plan:`-Block mit `TextField`, Speicherung lokal in der App (`UserDefaults`), nicht in `OnboardingAnswers` (der Kern würde sie nach `core.onboarding.answers` schreiben, nur lokal, das wäre aber ohne Zugriff aus dem Fragebogen). Der Name käme erst nach den Fragen, nicht mittendrin. | `.text(placeholder:)` als neuer Seitentyp mit Speichern in `OnboardingAnswers` |
| F. Systemabfragen als Seite (Apple Health, Mitteilungen, Bewertung) | ? | **ja, aber außerhalb des Fragebogens** | Nicht als Fragetyp, aber als App-Seite im `plan:`-Block: Apple Health gibt es so schon (`HealthStartOfferView`, `BasicsLessonsView.swift:35-39`). Mitteilungen: Vorschau-Karte existiert (D48), die iPhone-Abfrage kommt nach dem ersten Foto. | keiner |

## Empfehlung

1. Zugang 1 trägt in der Spalte „Nr." ein, welcher Typ A bis F hinter 3, 8, 12, 15, 18 steht (Inventar öffnen).
2. Typen A, B, C, F: ohne Kern machbar, auf dem Weg wie D41. Jeweils mit Tests in `NewQuestionnaireTests` (Reihenfolge,
   Schutzfragen und Altersgrenze bleiben, `NewQuestionnaireTests.swift:58-69`) und Texten DE+EN.
3. Typ D: nur Fälle ohne eingesetzte Zahlen im Fragebogen, sonst im `plan:`-Block. Satz mit Zahlen („etwa 2.600 kcal“)
   gehört zu GP-0038 (D209), nicht hierher.
4. Typ E (Vorname): nur mit Kern-Wunsch sauber, sonst Notlösung im `plan:`-Block. Nur nach Entscheidung von Niels; der Nutzen
   (Anrede) ist gering, die Regel „jede App braucht echten Nutzen“ spricht nicht dagegen, „jede Frage nützt“ aber zögern.
5. Alles hinter dem Schalter `surfaceStage2` bzw. nur neue Oberfläche (`Recipe.activeQuestions`, `NewQuestionnaire.swift:195`);
   Bezahlseite und `Estimate.swift` bleiben unberührt.

## Kern-Wünsche gesammelt (für Zugang 1, nichts davon gebaut)

- Seitentyp `custom(view)` oder Diagramm-Info-Seite im Fragebogen (Typ C).
- Titel und Aufzählung als Funktion der Antworten (Typ D).
- Textfeld-Seitentyp mit Speicherung in `OnboardingAnswers` (Typ E).
- Datum mit Tag und Monat (Typ B, nur falls das Inventar es verlangt).
