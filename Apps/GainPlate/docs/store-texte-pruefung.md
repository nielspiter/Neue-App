# GainPlate: Store-Texte gegen den Funktionsumfang geprüft (DA-0010)

- Datum: 6.12.2026
- Geprüft: `Apps/GainPlate/docs/store-texte-entwurf.md` (Zweig `claude/project-thread-rszyxa`)
- Stand des Codes: Commit `4066d88b` auf `rszyxa`
- Maßstab: `docs/MESSLATTE.md` A17 und A21, `Apps/GainPlate/APP.md` (Datenblatt), `CLAUDE.md` (ehrliche Bezahlseite)
- Methode: Jede Aussage des deutschen Entwurfs (die englische Fassung sagt dasselbe) mit dem Code verglichen, durch Lesen und Suchen. Nichts gebaut oder gestartet; Swift läuft hier nicht.
- Nicht geändert: der Entwurf, `STORE.md`, Code. Dies ist nur die Prüfung.
- Schreibweise: „Quelle“ ist die Fundstelle im Code unter `Apps/GainPlate/`. „belegt“ heißt: Funktion vorhanden und auf der neuen Oberfläche erreichbar. „nur teilweise“ und „fehlt“ siehe Spalte „Hinweis“.

## Wichtigster Befund vorweg

**Der ganze Entwurf beschreibt die neue Oberfläche, und die ist in der App-Store-Fassung heute aus.**
`Sources/NewSurface.swift`: `NewSurface.released = false`; ab Werk ist sie nur in TestFlight an (`testDefault`, nur bei `sandboxReceipt`). Jede Aussage zu Heute, Plus-Knopf, Suche mit Reitern, Foto-Karte im Hintergrund, Fortschritt und Profil gilt in der Store-Fassung erst, wenn P16 `released = true` setzt. Der Store-Text darf nicht vor dieser Freigabe eingereicht werden. In der Tabelle steht dafür **NO** („nur neue Oberfläche“).

## Tabelle

Status: **belegt** / **teilweise** / **fehlt**. NO = gilt nur mit `NewSurface` an.

| Nr. | Aussage (wörtlich, DE-Entwurf) | Status | Beleg (Datei / Funktion) | Hinweis |
|---|---|---|---|---|
| 1 | „Kalorienzähler mit Foto-KI“ (Untertitel) | belegt | `PremiumRules.swift` `PremiumFeature.photoEstimate`; `Recipe.swift` | Foto-KI nur im Test und mit Premium (`freeScans: 0`), siehe Nr. 27 |
| 2 | „Teller fotografieren, eine Zahl mit „ca.“ sehen und mit einem Tipp berichtigen.“ | belegt | `ApproxText.swift`; `MealCorrections.swift`, `Views/CorrectionViews.swift` | |
| 3 | „Zum Aufbauen, Halten oder für einen Körperumbau.“ | belegt | `GoalModes.swift`; `RecompGoal.swift` (`goalFocus == "recomp"`) | Abnehmen bewusst aus (`LoseRules.released = false`) |
| 4 | „Ohne Konto.“ / „Kein Konto.“ | belegt | `Resources/de.lproj/Localizable.strings` `kern.consent.local.detail` („Ohne Konto“); im Code keine Anmeldung | |
| 5 | „ein Kalorienzähler für Erwachsene“ / „Nur für Erwachsene.“ | belegt | `Localizable.strings` `q.birth.sub` („ab 18 Jahren“) | |
| 6 | „Du fotografierst dein Essen, <NAME> schätzt die Nährwerte, und du siehst, wo du heute stehst.“ | belegt | `Views/ScanFlowView` (Kern), `Views/NewTodayView.swift`, `NewTodaySummary.swift` | |
| 7 | „Dein Tagebuch wird auf deinem iPhone geführt.“ | belegt | `Localizable.strings` `kern.consent.local.title`; `APP.md` Datenblatt (kein Weg sendet das Tagebuch) | Aber: „bleibt auf dem Gerät“ ohne Zusatz wäre falsch, siehe Nr. 32 bis 34 |
| 8 | „Ein paar Fragen, dann steht dein Tagesziel für Kalorien, Eiweiß, Kohlenhydrate und Fett, mit der Rechnung dahinter.“ | belegt (NO) | `NewQuestionnaire.swift`; `Views/PlanRevealView.swift`; Rechnung in `Localizable.strings` `sources.*`, `dec5.exp.note.*` | |
| 9 | „Die Werte kannst du jederzeit selbst ändern.“ | belegt | `NutritionGoalEdit.swift`; `Views/GoalFineTuneView.swift` | |
| 10 | „Aufbauen: Tagesziel mit kleinem Überschuss.“ | belegt | `Plan.swift`, `GoalModes.swift` (Phase Aufbau, Überschuss) | |
| 11 | „Nach einer Foto-Schätzung schlägt „Teller aufwerten“ passende Zugaben mit festen Werten vor.“ | belegt (NO) | `Views/MealResultView.swift` `boostCard`, `PlateBoost.suggestions`; `Localizable.strings` `boost.title` | Nicht im Schutzfall und nur bei passendem Ziel (`NewSurfaceWording.allowsEatMoreNudges`) |
| 12 | „Halten: Tagesziel bei deinem geschätzten Verbrauch.“ | belegt | `Expenditure.swift`, `GoalModes.swift` | |
| 13 | „Körperumbau: Tagesziel wie beim Halten, Eiweiß und Maße stehen vorne. Keine Zusage, dass sich dein Körper verändert.“ | belegt | `RecompGoal.swift` (Kopfkommentar: „Eiweiß zuerst, Maße und Fotos im Fortschritt sichtbar. Keine Versprechen“) | |
| 14 | „Foto: <NAME> schätzt Kalorien, Eiweiß, Kohlenhydrate und Fett und zeigt eine Zahl mit „ca.“, zum Beispiel „ca. 650 kcal“.“ | belegt | `Estimate.swift`; `ApproxText.swift` („ca. 650 kcal“, Rundung 25/50) | |
| 15 | „Das ist geschätzt, nicht gewogen, und kann um etwa ein Viertel bis ein Drittel abweichen.“ | belegt | `Localizable.strings` `one.hint` (wörtlich dieselbe Spanne) | |
| 16 | „Menge und Portion passt du mit einem Tipp an.“ | belegt | `MealCorrections.swift`, `Views/CorrectionViews.swift` | |
| 17 | „Ist etwas schwer zu sehen, etwa Öl oder Soße, fragt <NAME> eine Sache nach, statt eine Zahl vorzutäuschen.“ | teilweise | `Estimate.swift` (eine Rückfrage); `proxy/src/recipes/gainplate.ts` `main_uncertainty` (portion, plate, fat) | Die Frage kommt nur bei etwa jedem fünften Teller und betrifft auch Portion oder Tellergröße, nicht nur Öl und Soße. Ersatztext unten (K7) |
| 18 | „Während die Schätzung läuft, kannst du weiter durch die App gehen; das Ergebnis wartet als Karte auf „Heute“.“ | belegt (NO) | `PendingMeals.swift`, `PendingStore.swift` | Eine noch laufende Schätzung geht beim Beenden der App verloren (ohne Zählung); fertige bleiben 7 Tage |
| 19 | „Strichcode scannen“ | belegt (NO) | `NewEntryChoice.barcode`; `Views/NewBarcodeFlowView.swift` | Der Code geht an Open Food Facts, siehe Nr. 33 |
| 20 | „Lebensmittel suchen“ | belegt (NO) | `NewEntryChoice.search`; `Views/NewSearchSheet.swift` | Suchbegriff geht an Open Food Facts, siehe Nr. 33 |
| 21 | „Nährwert-Etikett lesen“ | teilweise (NO) | `NutritionLabel.swift` (`LabelScanner`); auf der neuen Oberfläche nur als `NewBarcodeFlowView.Route.label` (Werte vom Etikett bei unbekanntem Code) | Kein eigener Eintrag im Plus-Blatt (`NewEntryChoice` hat keinen). Als eigener Weg nur in der alten Oberfläche gefunden |
| 22 | „eigene Lebensmittel und Gerichte anlegen“ | belegt (NO) | `Views/NewSearchSheet.swift` (`createDish`, `OwnFood`, `OwnDish`); `Views/OwnFoodsScreen.swift` | |
| 23 | „Oder kurz beschreiben, was du gegessen hast.“ | belegt (NO) | `Views/NewSearchSheet.swift` `describeRow`, `NewDescribeSheet` | Nur im Test und mit Premium (`PremiumFeature.textEstimate`); der Satz steht unter „Ohne Foto“ und klingt gratis. Siehe K5 |
| 24 | „Merken: Was du oft isst, trägst du über „Gespeichert“ mit wenigen Tipps wieder ein.“ | belegt (NO) | `NewEntryChoice.saved`, `NewSearchTab.saved` | |
| 25 | „Versehentlich gelöscht? Ein paar Sekunden lang lässt es sich rückgängig machen.“ | belegt | `Views/MealUndoOverlay.swift`; `MealCorrections.swift` `MealUndo.seconds = 8` | |
| 26 | „Heute: Kalorien übrig oder gegessen, drei Nährwerte, Wochenleiste“ | belegt (NO) | `Views/NewTodayView.swift` (`weekStrip`), `NewSurfacePrefs.kcalShowsEatenKey`, `NewTodaySummary.swift` | |
| 27 | „dazu Ballaststoffe, Zucker, Natrium und Wasser.“ | teilweise (NO) | `NewTodayMicros.swift` (Summe nur aus Einträgen mit Wert, sonst „nicht bekannt“); `Everyday.swift` (Wasser ab Werk aus, `gain.water.on`) | Foto-Schätzungen haben keine Ballaststoff-, Zucker- und Natriumwerte (nur Packung, Etikett, Liste). Wasser nur, wenn eingeschaltet, und nicht im Schutzfall. Siehe K6 |
| 28 | „Training und Gewicht über den Plus-Knopf.“ | belegt (NO) | `NewEntryChoice.training`, `.weight`; `Views/ExerciseViews.swift`, `WeightLogView.swift` | Im Schutzfall bzw. bei Essstörungs-Vorsicht ausgeblendet (`NewEntryChoice.visible`) |
| 29 | „Training zeigt einen Richtwert in kcal; dein Tagesziel bleibt dabei gleich.“ | belegt | `Exercise.swift` (MET, „Nur Information“); `APP.md` („ändert das Tagesziel nie“) | |
| 30 | „Fortschritt: Gewicht mit Verlauf und Veränderung über mehrere Zeiträume, Kalorien je Woche, Fortschrittsfotos.“ | belegt (NO) | `Views/NewProgressView.swift` (`weightRange`, `changesCard`, `weekCard`, `ProgressPhotosCard`) | „Kalorien je Woche“ nicht bei Schutzfall (`showsWeekNumbers`); Fortschrittsfotos nicht bei Schutzfall (`ProtectionGate .bodyPhotos`) |
| 31 | „Wenn dein Gewichtsverlauf nicht zum Plan passt, schlägt <NAME> ein neues Tagesziel vor. Du entscheidest.“ | teilweise | `WeeklyCheck.swift`; `Views/ProgressAreas.swift` `weeklyPremiumLine` („Ohne Premium: kein Vorschlag“); `PremiumFeature.weeklyAdjust` | Der Vorschlag ist Premium. Kein Vorschlag bei zu wenig Wiegungen oder Tagen, im Schutzfall, bei gesperrtem Ziel. Der Text nennt das nicht. Siehe K4 |
| 32 | „Erinnerungen ans Essen und Wiegen, Widgets für Home- und Sperrbildschirm.“ | belegt | `ProtectionGate.mealRemindersKey/weightReminderKey`, `ReminderTimes.swift`; `Widget/GainPlateWidget.swift` (`.systemSmall…`, `.accessoryRectangular/Inline/Circular`) | Erinnerungen ab Werk aus; im Schutzfall eingeschränkt (`Localizable.strings` Abschnitt „Erinnerungen im Schutzfall“) |
| 33 | „Apple Health, jede Art einzeln und nur, wenn du sie einschaltest: liest Gewicht, Körperfett, Trainings und Ernährung aus anderen Apps; schreibt Tagessummen der Nährwerte und deine Wiegungen.“ | belegt | `HealthSync.swift` (`HealthSettings.readWeight/readBodyFat/writeNutrition/writeWeight`); `HealthImport.swift` (Trainings, Ernährung lesen) | |
| 34 | „Export als Tabelle, verschlüsselte Sicherung; „Alle Daten löschen“ im Profil.“ | belegt | `ExportTables.swift`, `Export.swift`; `Backup.swift` (Passwort, Prüfsumme); `Views/NewProfileView.swift` (`.data` mit Export und Sicherung, `.deleteAll`) | |
| 35 | „Gratis: Eintragen von Hand, Suche, Strichcode, Etikett, eigene Lebensmittel und Gerichte, Gewicht und Verlauf, Ziele, Erinnerungen, Widgets, Export und Sicherung.“ | belegt | `Localizable.strings` `paywall.free`; `PremiumRules.swift` (Widgets gratis, 2.12.2026) | |
| 36 | „Premium: Schätzen per Foto oder Beschreibung.“ | teilweise | `PremiumRules.swift` `PremiumFeature` (7 Fälle: Foto, Text, Speisekarte, Rezept, Wochenplan, Wochen-Abgleich, tiefe Auswertungen); `Views/PremiumViews.swift` `PremiumOverviewView` zeigt alle 7 | Der Text nennt weniger als die Bezahlseite. Das verschweigt kein Geld, aber „Premium = nur Schätzen“ ist unvollständig. Siehe K4 |
| 37 | „14 Tage gratis testen, danach Monats- oder Jahresabo, jederzeit kündbar.“ | belegt | `Recipe.swift` (`trialDays: 14`, `monthlyID`, `yearlyID`); `Localizable.strings` `help3.subscription.body` („Vorher kündigen kostet nichts“, iPhone-Einstellungen › Abos) | Kündigen läuft über Apple, nicht in der App. Preise nennt der Entwurf nicht (gut); der 30,99/31,99-Widerspruch bleibt offen und wurde hier nicht geprüft |
| 38 | „Faire Tagesgrenze: im Test 5, im Abo 8 Schätzungen am Tag.“ | belegt | `PremiumRules.swift` `trialDailyCap = 5`, `dailyCap = 8` | Gezählt nur auf diesem iPhone |
| 39 | „Nach Test- oder Abo-Ende bleibt alles Eingetragene lesbar.“ | belegt | `Localizable.strings` `paywall.free`, `help3.subscription.body` | |
| 40 | „Kein Konto. Dein Tagebuch wird auf deinem iPhone geführt. Fotos und Beschreibungen deines Essens werden nur zur Auswertung gesendet, wenn du das wählst und zugestimmt hast“ | teilweise | `Localizable.strings` `kern.consent.local.detail` (fast wörtlich); `AnalysisClient` (`consentMissing`, laut `APP.md`) | Zusätzlich gehen gerundete offene Tageswerte (kcal, Eiweiß) mit (`kern.consent.send.title`, `APP.md`). Die Zustimmung im Entwurf verschweigt das. Siehe K1 |
| 41 | „von uns nicht gespeichert“ | belegt | `Localizable.strings` `kern.consent.who.detail` („Wir und der Vermittler speichern nichts davon“); `proxy/` speichert nichts (`APP.md`) | Geräte-Kennung für die Begrenzung: Cloudflare hält etwa eine Minute einen Zähler (`APP.md`), kein Foto |
| 42 | „und nicht zum Training verwendet.“ | teilweise | `Localizable.strings` `kern.consent.who.detail`: „Nach seinen Bedingungen nutzt OpenAI Anfragen nicht zum Training“ | In der App ist das eine Aussage über die Bedingungen des Dienstes, im Entwurf klingt es wie eigene Zusicherung. Siehe K1 |
| 43 | „Der KI-Dienst kann Anfragen kurz vorhalten.“ | belegt | `Localizable.strings` `kern.consent.who.detail` („kann sie kurz vorhalten, um Missbrauch zu erkennen“) | |
| 44 | „Gewicht, Körpermaße, Fortschrittsfotos und Werte aus Apple Health werden nie zur Auswertung gesendet.“ | belegt | `APP.md` Datenblatt („Nicht gesendet: Gewicht, Körpermaße, Körperfett …“); Test `Tests/DataSheetTests.swift` | Das Datenblatt wurde am Code vom 29.11. geprüft. Offen laut `APP.md`: Mitschnitt am echten iPhone |
| 45 | „Werte aus Foto oder Beschreibung sind immer eine Schätzung mit „ca.“. Packung, Etikett und eigene Zahlen rechnet <NAME> aus den angegebenen Nährwerten.“ | belegt | `ApproxText.swift` (bestätigte Werte ohne „ca.“); `NumberSources.swift` | |
| 46 | „<NAME> ersetzt keine ärztliche Beratung.“ | belegt | `Localizable.strings` `sources.intro` („keine ärztliche Beratung“) | |
| 47 | „Bei Untergewicht, einer Essstörung oder einer Erkrankung bitte mit Ärztin oder Arzt planen.“ | teilweise | `Localizable.strings` `g29.phase.maintain.underweight` (nur beim Halten im Untergewicht); Schutzfall in `Protection.swift`, `ProtectionGate.swift`, `help3.protection.body` | In der App ist der ausdrückliche Arzt-Satz nur an einer Stelle; sonst ruhigere Oberfläche statt Satz. Als Store-Hinweis in Ordnung, aber nicht „wie in der App“ |
| 48 | Neu: „„Heute“ zeigt Kalorien übrig oder gegessen, drei Nährwerte und eine Wochenleiste.“ | belegt (NO) | wie Nr. 26 | |
| 49 | Neu: „Ein Plus-Knopf für Foto, Strichcode, Suchen, Gespeichert, Training und Gewicht.“ | belegt (NO) | `NewEntryChoice.allCases` (photo, barcode, search, saved, training, weight) | Training und Gewicht nicht in jedem Schutzfall |
| 50 | Neu: „Suche mit Reitern für eigene Mahlzeiten, eigene Lebensmittel und Gespeichertes.“ | belegt (NO) | `Views/NewSearchSheet.swift` `NewSearchTab` (all, dishes, foods, saved) | |
| 51 | Neu: „Fortschritt mit Gewichtsverlauf, Kalorien je Woche und Fortschrittsfotos.“ | belegt (NO) | wie Nr. 30 | |
| 52 | Neu: „Löschen lässt sich kurz rückgängig machen.“ | belegt | wie Nr. 25 | |
| 53 | Neu: „Foto-Schätzungen laufen im Hintergrund weiter.“ | belegt (NO) | wie Nr. 18 | |

### Zählung

53 Aussagen. **belegt: 45. teilweise: 8** (Nr. 17, 21, 27, 31, 36, 40, 42, 47). **fehlt: 0** als Funktion; dazu 4 fehlende Datenschutz- und Bezahl-Angaben (F1 bis F4 unten).

Davon gelten **18 Aussagen nur mit der neuen Oberfläche (NO)**; in der Store-Fassung ist sie heute aus.

### Was im Entwurf fehlt, aber zur Datenschutz-Ehrlichkeit gehört (A17, A21)

| Nr. | Fehlende Aussage | Beleg | Hinweis |
|---|---|---|---|
| F1 | Strichcode-Nummer und Suchbegriff gehen an Open Food Facts | `APP.md` Datenblatt (Zeile „Suchbegriff … direkt an Open Food Facts“); `FoodDatabase.swift` | Kein Foto, keine Geräte-Kennung, aber nicht „auf dem iPhone“. Der Entwurf sagt „Kein Konto. Dein Tagebuch …“ und schweigt dazu |
| F2 | Name des KI-Dienstes (OpenAI) | `APP.md`, `Localizable.strings` `text.consent.short` („über unseren Vermittler an OpenAI“) | A21 verlangt die Nennung in der Datenschutzseite, nicht zwingend im Store-Text; im Store-Datenschutz-Etikett muss sie stimmen |
| F3 | Gerundete offene Tageswerte gehen mit dem Foto | `kern.consent.send.title`, `APP.md` | Siehe K1 |
| F4 | Widerspruch Wochen-Abgleich: Er steht in `paywall.free` als frei, in `PremiumGate` und `help3.subscription.body` aber als Premium | `Localizable.strings` `paywall.free` gegen `help3.subscription.body`; `Views/ProgressAreas.swift` `weeklyPremiumLine` | Widerspruch in der App selbst; der Store-Text sollte nichts dazu sagen, bis das geklärt ist (K4) |

## Korrekturvorschläge (wörtlich)

Ersatztexte jeweils für Deutsch und Englisch, in den Kästen der Beschreibung unter „GUT ZU WISSEN“ bzw. an der genannten Stelle.

### K1 Datenschutz-Absatz (Nr. 7, 40 bis 44, F1 bis F3; Messlatte A17)

Ersetzt den ersten Aufzählungspunkt unter „GUT ZU WISSEN“.

DE:
```text
• Kein Konto. Dein Tagebuch wird auf deinem iPhone geführt. Zur Schätzung senden wir das Essensfoto oder deinen Text und gerundete offene Tageswerte (wie viele kcal und Gramm Eiweiß dir heute noch fehlen) über unseren Vermittler an OpenAI, aber nur, wenn du das wählst und vorher zugestimmt hast. Wir und der Vermittler speichern nichts davon. Nach den Bedingungen des Dienstes wird es nicht zum Training genutzt, der Dienst kann Anfragen kurz zur Missbrauchserkennung vorhalten. Beim Suchen und Scannen von Packungen gehen Suchbegriff oder Strichcode-Nummer an die offene Datenbank Open Food Facts. Gewicht, Körpermaße, Fortschrittsfotos und Werte aus Apple Health werden nie zur Auswertung gesendet.
```
EN:
```text
• No account. Your diary is kept on your iPhone. To estimate a meal, we send the food photo or your text and rounded remaining daily values (how many kcal and grams of protein you still have left today) through our relay to OpenAI, but only if you choose that and have agreed first. We and the relay store none of it. Under the service's terms it is not used for training; the service may keep requests briefly to detect abuse. When you search or scan a package, the search term or barcode number goes to the open database Open Food Facts. Weight, body measurements, progress photos and Apple Health values are never sent for analysis.
```
Grund: A17 verbietet „nicht gespeichert“ ohne den Zusatz und verlangt, dass jede „bleibt auf dem iPhone“-Aussage gegen das geprüft wird, was gesendet wird. „Nicht zum Training“ ist eine Angabe des Dienstes, keine eigene Zusage. Die Wortwahl bleibt eine Rechtsfrage des Inhabers. Länge vor der Übernahme nachzählen: die Beschreibung hat laut Entwurf 3559 von 4000 Zeichen, der neue Absatz ist etwas länger als der alte.

Auch den Einleitungssatz „Ohne Konto: Dein Tagebuch wird auf deinem iPhone geführt.“ (Beschreibung, erster Absatz) durch diesen ersetzen, damit er allein nicht als „alles bleibt auf dem Gerät“ gelesen wird:

DE:
```text
Ohne Konto: Dein Tagebuch wird auf deinem iPhone geführt; nur für die Schätzung per Foto oder Text und für die Suche in Packungsdaten gehen Angaben hinaus (siehe „Gut zu wissen“).
```
EN:
```text
No account: your diary is kept on your iPhone; only photo or text estimates and the package-data search send anything out (see "Good to know").
```

### K2 Werbetext (Nr. 2, 3)

Der Werbetext darf bleiben. „Ohne Konto.“ ist belegt, sagt aber nichts über den Datenweg. Kein Ersatz nötig.

### K3 Neue Oberfläche (alle NO-Zeilen)

Kein Ersatztext, sondern Bedingung: Der Entwurf geht erst in App Store Connect, wenn `NewSurface.released = true` im ausgelieferten Stand ist (Paket P16). Bis dahin zeigt die Store-Fassung die alte Oberfläche, und Beschreibung, „Neu in dieser Version“ und Bildschirmfotos würden eine App zeigen, die es so nicht gibt.

### K4 Premium und Wochen-Abgleich (Nr. 31, 36, F4)

Ersetzt den Premium-Punkt unter „GRATIS UND PREMIUM“.

DE:
```text
• Premium: Schätzen per Foto oder Beschreibung, Vorschläge für ein neues Tagesziel nach deinem Gewichtsverlauf und weitere Auswertungen. 14 Tage gratis testen, danach Monats- oder Jahresabo, in den iPhone-Einstellungen jederzeit kündbar. Faire Tagesgrenze: im Test 5, im Abo 8 Schätzungen am Tag.
```
EN:
```text
• Premium: estimates by photo or description, suggestions for a new daily goal based on your weight trend, and further analyses. Try it free for 14 days, then a monthly or yearly subscription, cancel any time in your iPhone settings. Fair daily limit: 5 estimates a day in the trial, 8 with the subscription.
```
Und den Satz „Wenn dein Gewichtsverlauf nicht zum Plan passt, schlägt <NAME> ein neues Tagesziel vor. Du entscheidest.“ ersetzen durch:

DE:
```text
• Mit Premium: Passt dein Gewichtsverlauf über mehrere Wochen nicht zum Plan, schlägt <NAME> ein neues Tagesziel vor, sofern genug Wiegungen und Tage eingetragen sind. Du entscheidest.
```
EN:
```text
• With Premium: if your weight trend does not match your plan over several weeks, <NAME> suggests a new daily goal, provided enough weigh-ins and logged days are there. You decide.
```
Vorher klären: In der App steht der Wochen-Abgleich in `paywall.free` bei den freien Funktionen, in `weeklyPremiumLine` und `help3.subscription.body` bei Premium. Eine der beiden Seiten muss geändert werden (Bezahlseite ehrlich, CLAUDE.md). Wird er frei, bleibt der Entwurfssatz wie er ist und der Premium-Punkt entfällt um die zweite Nennung. Ob „weitere Auswertungen“ auf der neuen Oberfläche erreichbar ist, wurde nicht geprüft; sonst weglassen.

### K5 „Oder kurz beschreiben“ (Nr. 23)

Ersetzt den Punkt „Ohne Foto: …“.

DE:
```text
• Ohne Foto: Strichcode scannen, Lebensmittel suchen, eigene Lebensmittel und Gerichte anlegen. Oder kurz beschreiben, was du gegessen hast (Schätzung, mit Premium).
```
EN:
```text
• Without a photo: scan a barcode, search foods, create your own foods and dishes. Or briefly describe what you ate (an estimate, with Premium).
```
„Nährwert-Etikett lesen“ ist darin weggelassen, siehe K8.

### K6 Heute (Nr. 27)

DE:
```text
• Heute: Kalorien übrig oder gegessen, drei Nährwerte, Wochenleiste. Ballaststoffe, Zucker und Natrium siehst du, soweit die Einträge sie nennen (zum Beispiel Packungen); Wasser, wenn du es einschaltest.
```
EN:
```text
• Today: calories left or eaten, three macros, a week bar. Fibre, sugar and sodium show as far as your entries state them (for example packages); water if you switch it on.
```

### K7 Rückfrage (Nr. 17)

DE:
```text
• Ist die Menge schwer zu sehen, etwa bei Öl, Soße oder einer tiefen Schüssel, fragt <NAME> manchmal eine Sache nach, statt eine Zahl vorzutäuschen.
```
EN:
```text
• If the amount is hard to see, such as with oil, sauce or a deep bowl, <NAME> sometimes asks one thing instead of pretending to know.
```

### K8 Etikett (Nr. 21)

Entweder „Nährwert-Etikett lesen“ aus der Liste streichen (siehe K5) oder erst vor dem Einreichen am Gerät prüfen, ob es auf der neuen Oberfläche einen sichtbaren Weg gibt. Im Code ist es dort nur Teil des Strichcode-Ablaufs bei unbekanntem Code. Dieselbe Streichung gilt im Gratis-Punkt (Nr. 35: „Etikett“ weglassen oder als „Werte vom Etikett bei unbekanntem Strichcode“ beschreiben).

### K9 Gesundheitshinweis (Nr. 47)

DE:
```text
• Nur für Erwachsene. <NAME> ersetzt keine ärztliche Beratung. Bei Untergewicht, einer Essstörung oder einer Erkrankung sprich bitte vorher mit einer Ärztin oder einem Arzt.
```
EN:
```text
• Adults only. <NAME> is not medical advice. If you are underweight, have an eating disorder or an illness, please talk to a doctor first.
```
„Planen“ durch „vorher sprechen“ ersetzt, weil die App selbst nur so spricht (`g29.phase.maintain.underweight`). Wortlaut zusätzlich von Zugang 1 / Inhaber rechtlich prüfen lassen (wie im Entwurf, Offene Punkte Nr. 2).

## Nicht geprüft

- Preise (30,99 oder 31,99 € im Jahr): der Entwurf nennt keine, daher kein Befund. Der Widerspruch `APP.md` / `SOLL.md` bleibt offen.
- Wirkliches Verhalten am Gerät: nichts gestartet, alles aus dem Code gelesen. Besonders „fragt eine Sache nach“, „Teller aufwerten“ und der Etikett-Weg sollten beim nächsten TestFlight-Durchlauf angesehen werden.
- Stichwörter, Zeichenzählung, Cal-AI-Vergleich: nicht Teil dieser Prüfung.
