# GainPlate: Store-Texte nach Masterplan Nr. 1 (ENTWURF)

> **ENTWURF, nicht in App Store Connect eingetragen.** Freigabe durch den Inhaber nötig. Einreichen erst nach der
> Freigaberegel der Messlatte (Nr. 11) und erst, wenn die neue Oberfläche **und** Stufe 2 in der App-Store-Fassung ab Werk
> an sind (siehe Abschnitt „Was nur in der neuen Oberfläche gilt“).

- Datum: 8.12.2026
- Grundlage: GainPlate · Masterplan Nr. 1 (8.12.2026, 00:55 Uhr; E1 bis E17, offene Fragen F1 bis F12)
- Code-Stand: `3258b81f` (`git rev-parse --short HEAD`, Zweig `claude/gp-0252-store-texte`)
- Gelesen: `Apps/GainPlate/STORE.md` (3.12.), `docs/store-texte-entwurf.md` (5.12.), `docs/store-texte-pruefung.md` (6.12.),
  `SOLL.md` Abschnitt 0, `APP.md` (Datenblatt, Stand 8.12.), Code unter `Apps/GainPlate/Sources`, `proxy/src/recipes/gainplate.ts`,
  `docs/MESSLATTE.md` auf `claude/project-thread-cznay1` (A17, A21, Nr. 38a)
- `STORE.md` bleibt unverändert. Die Tests `NoLoseAdvertisingTests` und `EstimateHonestyTests` lesen nur `STORE.md`, nicht diese Datei.
  Die Texte unten wurden trotzdem mit beiden Wortlisten geprüft (Python, gleiche Muster): keine Treffer.

## Regeln, nach denen geschrieben wurde

- Neutraler Ton für alle Ziele (E3). Abnehmen ist im Code aus (`Sources/GoalModes.swift:111`, `LoseRules.released = false`) und wird
  nach der Entscheidung vom 4.12. nicht beworben; es steht nur als Platzhalter `{ZIEL_F10}` (leer) im Text.
- Keine Worte wie „genau“, „präzise“, „exakt“, keine Prozentzahlen, keine „Sekunden“, keine Lebensmittel-Anzahl (die 465
  Grundlebensmittel sind nur in TestFlight an, die deutsche Datenbank aus E9 ist noch nicht eingespielt).
- Keine Namen, Bilder oder Texte von Cal AI, keine Vergleiche mit anderen Apps, keine Gesundheits- oder Heilversprechen.
- Datenschutz nach Messlatte A17: nie pauschal „alles bleibt auf dem iPhone“; was hinausgeht, steht dabei (Datenblatt `APP.md`).
- „ca.“ höchstens einmal je Text (Vorschlag zu F4).

## Platzhalter (vor dem Einfügen ersetzen)

| Platzhalter | Heute im Code | Hängt an | Was eintragen |
|---|---|---|---|
| `{APPNAME}` | Arbeitsname GainPlate | Namenswahl | endgültiger Name, höchstens 30 Zeichen |
| `{TESTTAGE}` | 14 (`Sources/Recipe.swift:42`, `trialDays: 14`) | E5 (7 Tage beschlossen, Umsetzung PR 390 zurückgehalten) | Zahl, die in App Store Connect als Einführungsangebot steht |
| `{PREIS_MONAT}`, `{PREIS_JAHR}` | nur Beispielpreise 5,99 / 30,99 € (`Sources/Recipe.swift:44-45`); `APP.md` widersprüchlich | F9 | Preise laut Inhaber; oder den Halbsatz streichen, weil Apple die Preise selbst zeigt |
| `{ZIEL_F10}` | leer lassen | F10 und Entscheidung 4.12. („Abnehmen nicht bewerben“) | nur nach ausdrücklichem Ja zur **Werbung**: DE „, langsam abnehmen“, EN „, lose weight slowly“; dann auch Werbetext und Stichwörter neu fassen |
| `{CA_HINWEIS}` | „ca.“-Zahl (`Sources/ApproxText.swift:68`, Messlatte 38a) | F4 | Variante A (F4 „bleibt“, Vorschlag) oder B (F4 „weg“), Wortlaut unten |
| `{KI_DIENST}` | OpenAI (`Sources/DataStatements.swift:28`, `proxy/wrangler.toml:9` `PROVIDER = "openai"`) | Block 2 (KI-Modell für den Start) | Name des Dienstes, an den der Vermittler am Ende wirklich weitergibt |

Nicht im Text, bewusst: Gesundheitswert je Mahlzeit (F1, Vorschlag „ausbauen“), Gratis-Phase (F3), Öl als freiwilliger
Knopf (F5), Wasser auf Heute (F7), Körperfett als Spanne (F11), Nutri-Score (E10, offen). Sobald der Inhaber eines davon
behalten will, wird ein Satz ergänzt; vorher steht dazu nichts im Store.

**Variante A für `{CA_HINWEIS}` (Vorschlag, F4 „bleibt“):**

DE (158 Zeichen):
```text
Foto-Zahlen tragen ein „ca.“: geschätzt, nicht gewogen. Sie können abweichen, bei kleinen Portionen eher nach oben. Lebensmittel und Gramm passt du danach an.
```
EN (147 Zeichen):
```text
Photo numbers carry "approx.": estimated, not weighed. They can be off, with small portions more often too high. Adjust foods and grams afterwards.
```

**Variante B für `{CA_HINWEIS}` (F4 „weg“):**

DE (145 Zeichen):
```text
Foto-Zahlen sind geschätzt, nicht gewogen. Sie können abweichen, bei kleinen Portionen eher nach oben. Lebensmittel und Gramm passt du danach an.
```
EN (134 Zeichen):
```text
Photo numbers are estimated, not weighed. They can be off, with small portions more often too high. Adjust foods and grams afterwards.
```

## Zählweise

Nachgezählt mit Python (`len`, Unicode-Zeichen). „Wie geschrieben“ = mit Platzhaltern im Text und Variante A.
„Ungünstigster Fall“ = Name mit 30 Zeichen, `{ZIEL_F10}` gefüllt, `{TESTTAGE}` = 14, Preise „10,99 €“ / „49,99 €“, Dienst „OpenAI“.
Bei den Stichwörtern zusätzlich Bytes (ä, ö, ü, ß zählen doppelt), falls App Store Connect Bytes zählt.

## Deutsch

**App-Name (höchstens 30):** `{APPNAME}`

**Untertitel (26 von 30):**
```text
Kalorienzähler mit Foto-KI
```

**Werbetext (166 von 170):**
```text
Essen fotografieren, Kalorien und Nährwerte sehen, eintragen. Zum Zunehmen, Halten oder für einen Körperumbau, ohne Konto. Geschätzt, nicht gewogen, leicht anpassbar.
```

**Beschreibung (3858 von 4000 wie geschrieben; mit Variante B 3845; ungünstigster Fall 3926; 9.12. nach GP-0268 neu gezählt):**
```text
{APPNAME} ist ein Kalorienzähler für Erwachsene, ganz gleich, ob du zunehmen, Muskeln aufbauen, dein Gewicht halten{ZIEL_F10} oder deinen Körper umbauen willst. Foto rein, Kalorien und Nährwerte raus. Ohne Konto: Dein Tagebuch wird auf deinem iPhone geführt; nur für Schätzungen und die Packungssuche gehen Angaben hinaus (siehe „Gut zu wissen“).

DEIN ZIEL
• Ein paar Fragen zu dir und deinem Ziel, dann steht dein Tagesziel für Kalorien, Eiweiß, Kohlenhydrate und Fett, mit der Rechnung dahinter. Du kannst es jederzeit selbst ändern.

ESSEN EINTRAGEN
• Foto: Die Taste in der Mitte öffnet direkt die Kamera. Auslösen, Werte sehen, eintragen: drei Tipper. {APPNAME} schätzt Kalorien, Eiweiß, Kohlenhydrate und Fett.
• {CA_HINWEIS}
• Übliches Öl zum Braten setzt die KI selbst als eigenen Posten an.
• Ohne Foto: Strichcode scannen, Lebensmittel suchen oder Gemerktes wieder eintragen; diese Wege stehen auch direkt unter dem Auslöser. Eigene Lebensmittel und Gerichte legst du einmal an.
• Versehentlich gelöscht? Kurz danach lässt es sich rückgängig machen.

HEUTE UND FORTSCHRITT
• Heute: Kalorien übrig oder gegessen, dazu Eiweiß, Kohlenhydrate und Fett. Kalender zum Blättern und Zoomen: Woche, Monat, Jahr.
• Fortschritt: Soll- und Ist-Kurve deines Gewichts, der Abstand dazwischen und der Weg bis zum Ziel.
• Körperfett und Taille, wenn du sie einträgst oder aus Apple Health übernimmst; nie aus Fotos geschätzt.
• Wochen-Abgleich: wie Waage und Plan zusammenpassen. Einen Vorschlag für ein neues Tagesziel gibt es mit Premium; du entscheidest.
• Training trägst du unter „Fortschritt“ ein. Es zeigt einen Richtwert in kcal; dein Tagesziel bleibt dabei gleich.

MEHR
• Erinnerungen ans Essen und Wiegen, Widgets für Home- und Sperrbildschirm.
• Apple Health, jede Art einzeln und nur, wenn du sie einschaltest: liest Gewicht, Körperfett, Trainings und Ernährung; schreibt Tagessummen der Nährwerte und deine Wiegungen.
• Export als Tabelle, verschlüsselte Sicherung als Datei, „Alle Daten löschen“ im Profil.

GRATIS UND PREMIUM
• Ohne Abo für immer gratis: Tagebuch, Eintragen von Hand, Suche, Strichcode, eigene Lebensmittel und Gerichte, Gewicht und Verlauf, Ziele, Wochen-Abgleich, Erinnerungen, Widgets, Export und Sicherung.
• Premium: unter anderem Schätzen per Foto oder kurzer Beschreibung und der Vorschlag für ein neues Tagesziel. {TESTTAGE} Tage gratis testen, danach {PREIS_MONAT} im Monat oder {PREIS_JAHR} im Jahr, jederzeit in den iPhone-Einstellungen kündbar. Faire Tagesgrenze: im Test 5, im Abo 8 Schätzungen am Tag.
• Nach Test- oder Abo-Ende bleibt alles Eingetragene lesbar.

GUT ZU WISSEN
• Kein Konto. Dein Tagebuch wird auf deinem iPhone geführt. Zur Schätzung senden wir das Essensfoto oder deinen Text und gerundete offene Tageswerte (wie viele kcal und Gramm Eiweiß dir heute noch fehlen) über unseren Vermittler an {KI_DIENST}, aber nur, wenn du das wählst und vorher zugestimmt hast. Wir und der Vermittler speichern nichts davon. Nach den Bedingungen des Dienstes wird es nicht zum Training genutzt; der Dienst kann Anfragen kurz vorhalten, um Missbrauch zu erkennen. Beim Suchen und Scannen von Packungen gehen Suchbegriff oder Strichcode-Nummer an die offene Datenbank Open Food Facts. Gewicht, Körpermaße, Fortschrittsfotos und Werte aus Apple Health werden nie zur Auswertung gesendet.
• Hast du im Fragebogen eine Essstörung angegeben oder ist dein Gewicht sehr niedrig, wird {APPNAME} ruhiger: keine Restzahlen, keine Ess- oder Zielvorschläge. Hilfe-Adressen stehen in der App.
• Nur für Erwachsene ab 18 Jahren. {APPNAME} ersetzt keine ärztliche Beratung. Bei Untergewicht, einer Essstörung oder einer Erkrankung sprich bitte vorher mit einer Ärztin oder einem Arzt.
```

**Schlüsselwörter (97 Zeichen von 100; 99 Bytes):**
```text
kalorien,eiweiß,makros,nährwerte,zunehmen,muskelaufbau,gewicht halten,tagebuch,strichcode,barcode
```
Ohne Wörter aus Name und Untertitel („Kalorienzähler“, „Foto“, „KI“), ohne fremde Marken (Richtlinie 2.3.7). Bei Platzmangel
zuerst „barcode“ streichen.

**Was ist neu (Erstveröffentlichung, 27 Zeichen):**
```text
Erste Fassung im App Store.
```
Bei der allerersten Fassung fragt App Store Connect das Feld meist nicht ab; dann entfällt es.

## English

**App name (max. 30):** `{APPNAME}`

**Subtitle (29 of 30):**
```text
Calorie counter with photo AI
```

**Promotional text (146 of 170):**
```text
Snap your food, see calories and nutrients, log it. To gain, maintain or recompose, no account needed. Estimated, not weighed, and easy to adjust.
```

**Description (3587 of 4000 as written; with variant B 3574; worst case 3657; recounted 9.12. after GP-0268):**
```text
{APPNAME} is a calorie counter for adults, whether you want to gain weight, build muscle, keep your weight steady{ZIEL_F10} or recompose your body. Photo in, calories and nutrients out. No account: your diary is kept on your iPhone; only estimates and the package search send anything out (see "Good to know").

YOUR GOAL
• Answer a few questions about you and your goal, and get daily goals for calories, protein, carbs and fat, with the maths behind them. You can change them yourself at any time.

LOG YOUR FOOD
• Photo: the middle button opens the camera right away. Shoot, see the values, log it: three taps. {APPNAME} estimates calories, protein, carbs and fat.
• {CA_HINWEIS}
• Usual cooking oil is added by the AI as its own item.
• Without a photo: scan a barcode, search foods or log a saved item again; these options also sit right below the shutter button. Create your own foods and dishes once.
• Deleted something by mistake? You can undo it for a short moment.

TODAY AND PROGRESS
• Today: calories left or eaten, plus protein, carbs and fat. Browse and zoom the calendar: week, month, year.
• Progress: a target line and your actual weight trend, the gap between them and the way to your goal.
• Body fat and waist, if you enter them or bring them in from Apple Health; never estimated from photos.
• Weekly check: shows how your scale and your plan fit together. A suggestion for a new daily goal comes with Premium; you decide.
• Log workouts under Progress. They show a kcal guide value; your daily goal stays the same.

MORE
• Reminders for meals and weighing, widgets for home and lock screen.
• Apple Health, each type on its own and only if you switch it on: reads weight, body fat, workouts and nutrition; writes daily nutrition totals and your weigh-ins.
• Export as a table, encrypted backup as a file, "Delete all data" in your profile.

FREE AND PREMIUM
• Free forever without a subscription: diary, logging by hand, search, barcode, your own foods and dishes, weight and history, goals, weekly check, reminders, widgets, export and backup.
• Premium: among other things, estimates by photo or short description and the suggestion for a new daily goal. Try it free for {TESTTAGE} days, then {PREIS_MONAT} a month or {PREIS_JAHR} a year, cancel any time in your iPhone settings. Fair daily limit: 5 estimates a day in the trial, 8 with the subscription.
• After the trial or subscription ends, everything you logged stays readable.

GOOD TO KNOW
• No account. Your diary is kept on your iPhone. To estimate a meal, we send the food photo or your text and rounded remaining daily values (how many kcal and grams of protein you still have left today) through our relay to {KI_DIENST}, but only if you choose that and have agreed first. We and the relay store none of it. Under the service's terms it is not used for training; the service may keep requests briefly to detect abuse. When you search or scan a package, the search term or barcode number goes to the open database Open Food Facts. Weight, body measurements, progress photos and Apple Health values are never sent for analysis.
• If you stated an eating disorder in the questionnaire or your weight is very low, {APPNAME} becomes calmer: no remaining numbers, no food or goal suggestions. Help contacts are in the app.
• Adults only (18+). {APPNAME} is not medical advice. If you are underweight, have an eating disorder or an illness, please talk to a doctor first.
```

**Keywords (95 of 100; 95 bytes):**
```text
calories,protein,macros,nutrition,gain weight,muscle,maintain weight,food diary,barcode,tracker
```

**What's New (first release, 31 characters):**
```text
First release on the App Store.
```

## Was nur in der neuen Oberfläche gilt

`Sources/NewSurface.swift:10`: `NewSurface.released = false`. Ab Werk ist die neue Oberfläche nur in TestFlight an
(`NewSurface.swift:18-24`, `sandboxReceipt`). Dazu kommt ein **zweiter Schalter**, den die Prüfung vom 6.12. noch nicht kannte:
Stufe 2 (`Sources/Design/SurfaceStyle.swift:194`, `stage2Default = NewSurface.testDefault`) ist in der App-Store-Fassung
ebenfalls aus, und `released = true` allein schaltet sie **nicht** ein. Mittel-Kamera, Soll-/Ist-Kurve, Kalender-Zoom,
Körperwerte-Karte, Training auf „Fortschritt“ und das Plus-Blatt nur für Mahlzeiten hängen an beiden Schaltern.

**Bedingung zum Einreichen:** Diese Texte gehen erst in App Store Connect, wenn im ausgelieferten Stand beide gelten:
`NewSurface.released = true` **und** Stufe 2 ab Werk an (z. B. `stage2Default` folgt `released`). Bis dahin beschreiben sie
eine App, die Käufer so nicht bekommen. Dasselbe gilt für die Bildschirmfotos.

Kennzeichen in der Tabelle: **NO** = nur mit neuer Oberfläche; **NO+S2** = nur mit neuer Oberfläche und Stufe 2.

## Belegtabelle (DE-Beschreibung)

Pfade unter `Apps/GainPlate/`, Zeilen am Stand `3258b81f`. `strings` = `Resources/de.lproj/Localizable.strings`.

| Nr. | Aussage | Fundstelle | Gilt | Hinweis |
|---|---|---|---|---|
| 1 | Kalorienzähler für Erwachsene | `strings:36` `q.birth.sub` („ab 18 Jahren“) | alle | |
| 2 | Ziele zunehmen/Muskeln aufbauen, Gewicht halten, Körper umbauen | `Sources/NewQuestionnaire.swift:183-190` (Aufbauen, Halten, `RecompGoal.raw`); `Sources/RecompGoal.swift:20` | Fragen: NO | Abnehmen aus: `Sources/GoalModes.swift:111`; nur Platzhalter `{ZIEL_F10}` |
| 3 | Foto rein, Kalorien und Nährwerte raus | `Sources/PremiumRules.swift:20` (`photoEstimate`); Kern `ScanFlowView` | alle | nur im Test und mit Premium (`Sources/Recipe.swift:37` `freeScans: 0`, `PremiumRules.swift:115`) |
| 4 | Ohne Konto | `strings:286` `kern.consent.local.detail` („Ohne Konto“) | alle | im Code keine Anmeldung |
| 5 | Tagebuch auf dem iPhone; nur für Schätzungen und Packungssuche gehen Angaben hinaus | `APP.md` Datenblatt (Zeilen 33–46, „Nicht gesendet“ Zeile 69); `strings:285` | alle | Prüfung K1 umgesetzt |
| 6 | Ein paar Fragen, Tagesziel für kcal, Eiweiß, KH, Fett mit Rechnung dahinter | `Sources/NewQuestionnaire.swift`; `Views/PlanRevealView.swift`; `strings:832` `sources.intro` | NO | |
| 7 | Tagesziel jederzeit selbst ändern | `Sources/NutritionGoalEdit.swift:31`; `Views/GoalFineTuneView.swift` | alle | |
| 8 | Mitte öffnet direkt die Kamera; auslösen, Werte sehen, eintragen: drei Tipper (UI-Test Grenze 3, Lauf 48227123467; Werte auf der Karte, GP-0266) | `Sources/Z2MiddleCamera.swift:4-9` (Kommentar „Mitte, Auslöser, Eintragen = 3 Tipper“), `:18-20`; `Views/RootView.swift:445` | **NO+S2** | nur wenn eine Schätzung starten darf (Test/Premium, unter Tagesgrenze); sonst öffnet die Mitte das Plus-Blatt. Am Gerät noch nicht nachgezählt |
| 9 | schätzt Kalorien, Eiweiß, Kohlenhydrate und Fett | `Sources/Estimate.swift`; `proxy/src/recipes/gainplate.ts` (Schema) | alle | |
| 10 | `{CA_HINWEIS}`: „ca.“, geschätzt, nicht gewogen, kann abweichen, kleine Portionen eher zu hoch, Lebensmittel und Gramm anpassen | `strings:3273` `one.hint`; `Sources/ApproxText.swift:68-99` (kleine Portionen < 300 kcal, `:80`); `MealCorrections.swift` | alle | Platzhalter F4. Die Spanne „Viertel bis Drittel“ bewusst weggelassen: die App sagt sie unter 300 kcal selbst nicht (`ApproxText.swift:96-99`) |
| 11 | Übliches Öl setzt die KI selbst als eigenen Posten an | `proxy/src/recipes/gainplate.ts:118`, `:123` | alle | Bei viel verstecktem Fett fragt die KI heute noch einmal nach (`:116-118`); darum steht „ohne Rückfrage“ nicht im Text. F5 offen |
| 12 | Strichcode, Suche, Gemerkte | `Sources/NewEntryChoice.swift:6`; `Sources/Z2PlusSheet.swift:26`; `Views/NewBarcodeFlowView.swift:9`; `Views/NewSearchSheet.swift:887` (`saved`) | NO | Suchbegriff/Strichcode gehen an Open Food Facts (Nr. 26) |
| 13 | diese Wege stehen direkt unter dem Auslöser | `Sources/Z2MiddleCamera.swift:22-34`; `Views/RootView.swift:350-351` | **NO+S2** | Kern `alternateEntries` (PR 488) |
| 14 | Eigene Lebensmittel und Gerichte anlegen | `Views/NewSearchSheet.swift:31`, `:140` (`OwnDishEditor`); `Views/OwnFoodsScreen.swift` | NO | |
| 15 | Löschen kurz rückgängig | `Sources/MealCorrections.swift:186` (`MealUndo.seconds = 8`); `Views/MealUndoOverlay.swift` | alle | keine Sekundenzahl im Text |
| 16 | Heute: kcal übrig oder gegessen, Eiweiß, KH, Fett | `Views/NewTodayView.swift:27` (`kcalShowsEatenKey`); `Sources/NewTodaySummary.swift` | NO | Natrium bewusst nicht genannt (E12 Rückbau) |
| 17 | Kalender blättern und zoomen: Woche, Monat, Jahr | `Sources/Z2CalendarZoom.swift:3-18`; `Views/NewTodayView.swift:300-305` | **NO+S2** | |
| 18 | Soll- und Ist-Kurve, Abstand, Weg bis zum Ziel | `Sources/Z2PlanCourse.swift:3-11`, `:53-55`, `:84-89`; `Views/NewProgressView.swift:69` | **NO+S2** | nicht im Schutzfall und nicht zahlenarm; erst ab zwei Wiegungen seit Planstart (`:86-89`) |
| 19 | Körperfett und Taille, eingetragen oder aus Apple Health; nie aus Fotos geschätzt | `Sources/Z2BodyValues.swift:4-16`; `Views/NewProgressView.swift:85`; `APP.md:84` | **NO+S2** | im Schutzfall ohne Zahlen. F11 (Spanne, Taille) offen |
| 20 | Wochen-Abgleich frei; Vorschlag für neues Tagesziel mit Premium; du entscheidest | `strings:339` `paywall.free`; `strings:2266` `help3.subscription.body`; `Sources/WeeklyCheck.swift:68-75`; `Views/ProgressAreas.swift:820` | alle | Widerspruch aus Prüfung F4 ist im Code inzwischen aufgelöst. Kein Vorschlag im Schutzfall (`Sources/Protection.swift:28`). Art der Anpassung F2 offen; Text nennt bewusst keine Tage/kcal |
| 21 | Training unter „Fortschritt“, Richtwert in kcal, Tagesziel bleibt gleich | `Sources/Z2PlusSheet.swift:24-29` (`movedOut`); `Views/NewProgressView.swift:77-78`; `Sources/Exercise.swift:24` („Nur Information“); `Sources/Z2Activity.swift:69` (`addsToGoal = false`) | Ort: **NO+S2**; Tagesziel: alle | im Schutzfall kein Trainingsbereich |
| 22 | Erinnerungen ans Essen und Wiegen | `Sources/ProtectionGate.swift:207-208`; `Sources/ReminderTimes.swift` | alle | ab Werk aus; im Schutzfall eingeschränkt |
| 23 | Widgets Home- und Sperrbildschirm | `Widget/GainPlateWidget.swift:152-153` (`.systemSmall…`, `.accessory…`) | alle | |
| 24 | Apple Health: liest Gewicht, Körperfett, Trainings, Ernährung; schreibt Tagessummen und Wiegungen | `Sources/HealthSync.swift:17-20`; `Sources/HealthImport.swift`; `APP.md:77-82` | alle | jede Art einzeln, ab Werk aus |
| 25 | Export als Tabelle, verschlüsselte Sicherung, „Alle Daten löschen“ im Profil | `Sources/ExportTables.swift:39`; `Sources/Backup.swift:63-66` (AES-GCM); `Views/NewProfileView.swift:24` | Profil: NO | |
| 26 | Datenschutz-Absatz: Foto/Text + gerundete offene kcal und Eiweiß über Vermittler an `{KI_DIENST}`, nur nach Wahl und Zustimmung; Vermittler speichert nichts; Training/Vorhalten nach Bedingungen des Dienstes; Suchbegriff/Strichcode an Open Food Facts; Gewicht usw. nie gesendet | `strings:283` `kern.consent.send.title`; `strings:286`; `strings:463` `text.consent.short` („über unseren Vermittler an OpenAI“); `strings:697` `kern.consent.who.detail`; `Sources/DataStatements.swift:28`; `Sources/FoodDatabase.swift:92-111`; `APP.md:33`, `:46`, `:69` | alle | Prüfung K1 wörtlich übernommen. Wortlaut bleibt Rechtsfrage des Inhabers (A17). Mitschnitt am echten iPhone noch offen (`APP.md:119-131`) |
| 27 | Gratis-Liste | `strings:339` `paywall.free`; `Sources/PremiumRules.swift` (Widgets gratis) | alle | „Etikett“ bewusst weggelassen (Prüfung K8). **Hängt an F9** („Was bleibt gratis?“): nach Block 1 neu abgleichen |
| 28 | Premium u. a. Foto/Beschreibung, Vorschlag fürs Tagesziel; `{TESTTAGE}` Tage Test; `{PREIS_MONAT}`/`{PREIS_JAHR}`; kündbar in den iPhone-Einstellungen | `Sources/PremiumRules.swift:19-22` (7 Funktionen); `Sources/Recipe.swift:39-45`; `strings:2266` | alle | Platzhalter E5, F9. „unter anderem“, weil die Bezahlseite mehr nennt (Prüfung K4) |
| 29 | Tagesgrenze 5 im Test, 8 im Abo | `Sources/PremiumRules.swift:101`, `:103` | alle | nur auf diesem iPhone gezählt |
| 30 | Nach Test-/Abo-Ende bleibt alles lesbar | `strings:339` `paywall.free` | alle | |
| 31 | Schutz bei Essstörung/sehr niedrigem Gewicht: ruhiger, keine Restzahlen, keine Ess- oder Zielvorschläge; Hilfe-Adressen | `Sources/Protection.swift:3-7`, `:22-28`; `strings:2145` `help3.protection.body`; `strings:98` `safety.help` | alle | |
| 32 | Nur ab 18; ersetzt keine ärztliche Beratung; Arzt-Hinweis | `strings:36`; `strings:832` `sources.intro` | alle | Wortlaut nach Prüfung K9 |

Nicht belegt und darum nicht im Text: Genauigkeit (E8, Messung steht aus), „alle deutschen Lebensmittel“ (E9, BLS nicht
eingespielt), Tempo in Sekunden, Nutzerzahlen, Bewertungen.

## Abweichungen zur alten `STORE.md` (3.12.)

| Thema | `STORE.md` 3.12. | Neu | Grund |
|---|---|---|---|
| Zielgruppe | „Muskeln aufbauen, zunehmen oder Gewicht halten“ | dazu Körperumbau, neutraler Ton | E3, Masterplan Abschnitt 1 |
| Einstiegssatz | „Ohne Konto: Dein Tagebuch wird auf deinem iPhone geführt.“ | mit Zusatz, was hinausgeht | A17, Prüfung K1 |
| Foto-Weg | nicht genannt | Mitte öffnet die Kamera, drei Tipper (gemessen 3 nach GP-0266) | GP-0245, `Z2MiddleCamera.swift` |
| Rückfrage zu Öl/Soße | „fragt eine Sache nach“ | „Übliches Öl setzt die KI selbst an“ | E7; Prüfung Nr. 17 (Frage nur selten) |
| Abweichung der Schätzung | „etwa ein Viertel bis ein Drittel“ | „kann abweichen, bei kleinen Portionen eher nach oben“ | App sagt die Spanne unter 300 kcal selbst nicht (`ApproxText.swift:96-99`) |
| Etikett, Sprache, Speisekarte, Rezept, Wochenplan, Einkaufsliste, Serie, zahlenarme Ansicht, PDF-Bericht, Schritte | genannt | gestrichen | auf der neuen Oberfläche kein eigener Weg sicher belegt (Entwurf 5.12., Prüfung K8); Serie und Zahlenarm in Prüfung |
| „Teller aufwerten“, Trainingstag-Zuschlag | genannt | gestrichen | neutraler Ton für alle Ziele (E3) |
| Heute, Kalender, Soll-/Ist-Kurve, Körperwerte | nicht genannt | neu | E11, E14 |
| Training und Gewicht | „Plus-Knopf“ (Entwurf 5.12.) | Training unter „Fortschritt“ | E13, `Z2PlusSheet.swift:24-29` |
| Wochen-Abgleich | ganz bei Premium | Abgleich frei, Vorschlag Premium | Code heute (`paywall.free`, `help3.subscription.body`) |
| Testzeit | „14 Tage“ fest | `{TESTTAGE}` | E5 (7 Tage) noch nicht umgesetzt |
| Preise | keine | `{PREIS_MONAT}`, `{PREIS_JAHR}` | F9 |
| KI-Dienst | nicht genannt | `{KI_DIENST}` mit Vermittler | A17/A21, Prüfung F2 |
| Open Food Facts | nicht genannt | genannt | Prüfung F1 |
| Ballaststoffe, Zucker, Natrium, Wasser | Entwurf 5.12.: genannt | gestrichen | E12 (Natrium raus), F7 offen, Prüfung K6 |
| „Circa-Zahl“ | mehrfach | „ca.“ einmal | Vorschlag F4 |
| Stichwörter | „ernährung“, „bulk“ | „nährwerte“, „barcode“ | „bulk“ passt nicht zum neutralen Ton |
| Variante Abnehmen | eigener Abschnitt | nur Platzhalter `{ZIEL_F10}` | Entscheidung 4.12., F10 |

## Prüfung vom 6.12.: was umgesetzt ist

| Befund | Umgesetzt? |
|---|---|
| Wichtigster Befund (nur neue Oberfläche) / K3 | ja, verschärft: zusätzlich Stufe 2 als Bedingung (Abschnitt oben) |
| K1 Datenschutz-Absatz und Einleitungssatz | ja, fast wörtlich; Dienstname als `{KI_DIENST}` |
| K2 Werbetext | ja, neu gefasst, „ohne Konto“ bleibt |
| K4 Premium und Wochen-Abgleich | ja; Widerspruch F4 ist im Code aufgelöst, Text folgt dem Code |
| K5 Beschreiben nur mit Premium | ja, Beschreiben steht nur im Premium-Punkt |
| K6 Heute (Mikronährwerte, Wasser) | ja, durch Streichung |
| K7 Rückfrage | ja, durch Streichung der Rückfrage; Öl-Satz nach Vermittler-Regel |
| K8 Etikett | ja, gestrichen (auch in der Gratis-Liste) |
| K9 Gesundheitshinweis | ja, „sprich bitte vorher mit …“ |
| F1 Open Food Facts | ja |
| F2 Name des KI-Dienstes | ja, als Platzhalter |
| F3 gerundete offene Tageswerte | ja |
| F4 Widerspruch Wochen-Abgleich | erledigt im Code |
| Preis-Widerspruch (nicht geprüft) | offen, als `{PREIS_*}`, F9 |

## Offen vor dem Einreichen

1. Freigabe des Inhabers für Wortlaut und Platzhalter (F4, F9, F10, E5, Block 2 für `{KI_DIENST}`).
2. Neue Oberfläche und Stufe 2 in der App-Store-Fassung ab Werk an (Abschnitt oben).
3. Am Gerät nachsehen: Tipper beim Foto (Simulator 9.12.: 3 nach GP-0266), Wege unter dem Auslöser, Kalender-Zoom, Soll-/Ist-Kurve.
4. Datenschutz-Angaben in App Store Connect und Datenschutzseite mit diesem Absatz abgleichen (`STORE.md`, Abschnitt „Datenschutz-Angaben“).
5. Bildschirmfotos neu, passend zu Stufe 2 und ohne Abnehmen.
