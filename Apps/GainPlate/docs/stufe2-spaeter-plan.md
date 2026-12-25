# Stufe 2: Spätervorschläge baureif (GP-0030)

- Datum: 6.12.2026 · Zugang 2, Modell Opus 5.5 · nur Doku, kein Code geändert.
- Quelle: Zweig `claude/project-thread-rszyxa`, Commit `5dc55399`. Alle Zeilenangaben unten sind auf diesem Stand
  gelesen; sie verschieben sich, sobald GP-0031 (D203, `MealResultView.swift`) oder GP-0032 (D204, Ring-Farben) zusammengeführt sind.
- Grundlage: `docs/stufe2-vorschlaege.md` (Nr. 1–24), `docs/D155-stufe2-liste.md`, `docs/stufe2-funktionsgleichstand.md`
  (D194), `AUFGABEN.md` Abschnitt „Stufe 2“ (Zeile 295: „Später (nach D193): Nr. 4, 5, 6, 8, 10, 14, 15, 16, 18, 19, 24
  einzeln prüfen und als Pakete geben“).
- D193 ist erledigt (AUFGABEN.md Zeile 296: Blindvergleich 6.12., Stufe 2 in 12 von 14 Bildpaaren besser, 2 gleich, keins
  schlechter). Die Pläne unten können also sofort Pakete werden. Ob ein Paket jetzt gegeben wird, entscheidet Zugang 1.
- Swift wird nur in der CI gebaut (kein Mac). Alles hier stammt aus dem Quelltext, nicht aus einem Lauf.

## Gemeinsame Regeln für alle elf Pakete

1. **Nur hinter Stufe 2.** Stufe 1 bleibt unverändert (Fassung 3, FASSUNGEN.md). Jede Änderung prüft „ist Stufe 2 an?“.
2. **Kein Kern, keine Bezahlseite, kein `Estimate.swift`.** Keins der elf Pakete braucht `Packages/PhotoCore`,
   `PaywallView`, `PremiumViews.swift`, `AccessGate`/`Purchases` oder `Estimate.swift`. Geprüft: Die betroffenen Dateien
   (Liste je Nr.) enthalten keinen Bezug auf „Paywall“, „Premium“, „AccessGate“, „purchases“ oder „hasAccess“
   (`grep -i`, 0 Treffer). **Darum braucht keins der elf Pakete eine Schlussprüfung Klasse X.** Sonderfall Nr. 15 siehe dort.
3. **Funktion bleibt** (D194): Für Nr. 5, 6, 8, 10, 16 gelten die Zeilen A1, A7, A8, A10, C2, D8 der Gleichstand-Tabelle.
   Jedes Paket nennt im PR, welche Zeilen es berührt, und dass sie in Stufe 2 noch da sind.
4. **Schutz:** Zahlen nur, wo `ProtectionGate` sie erlaubt; im Schutzfall und in der zahlenarmen Ansicht nichts Neues mit Zahlen.
   Beim Halten und beim Körperumbau keine Mehr-Essen-Hinweise (`NewSurfaceWording.showsFillUpIdeas`, P16).
5. **Texte DE + EN**, neue Schlüssel mit Vorsilbe `s2.`, `python3 scripts/check_strings.py` muss 0 liefern.
   Höchstens ein „ca.“ je Bildschirm (`NewSurfaceWording.approxCount`, Tests `NewSurfaceWordingTests`).
6. **Tippflächen mind. 44 pt**, Vorlesetext je neuem Bedienelement, Anordnung bei Bedienungshilfen-Schrift prüfen.
7. **Nutzerdaten nur lokal.** Keins der Pakete sendet etwas Neues; neue Merker (UserDefaults) kommen in die jeweilige
   `allKeys`-Liste, damit „Alles löschen“ sie mit entfernt.
8. **Tests im Stil der vorhandenen** (`@testable import GainPlate`, `@MainActor`, reine Logik in einem `enum` ohne SwiftUI,
   Dateiname `Z2…Tests.swift`), immer ein Test „Stufe 1 unverändert“ (Schalter aus).

### Befund am Rande (für Zugang 1, nicht Teil dieses Pakets)

Seit D202 ist Stufe 2 in TestFlight ab Werk an, aber nur `SurfaceStyle.current` kennt diesen Ab-Werk-Wert
(`Sources/Design/SurfaceStyle.swift:160-168`: ohne gespeicherte Wahl gilt `stage2Default`). Fünf Stellen lesen den
Schalter direkt mit `bool(forKey:)`, das ohne gespeicherte Wahl `false` liefert:
`Sources/Views/NewProgressView.swift:65` (Tage mit Einträgen), `Sources/UndoBar.swift:56` (Rückgängig-Leiste),
`Sources/Z2PhotoRange.swift:9` (Spanne im Foto-Ergebnis), `Sources/Z2SearchOrigin.swift:38` (Herkunfts-Etikett),
`Sources/Design/Stage2Wording.swift:20` (Wortwahl). Folge: Wer in TestFlight den Test-Schalter nie angefasst hat, sieht
die Stufe-2-Farben, aber nicht diese fünf Stufe-2-Funktionen. Vorschlag: eine gemeinsame Abfrage
`SurfaceStyle.isStage2(defaults:)` (gleiche Regel wie `current(defaults:)`) und die fünf Stellen darauf umstellen, mit Test
„ohne gespeicherte Wahl, Ab-Werk an ⇒ alle fünf an“. **Die elf Pakete unten sollen diese Abfrage benutzen** (oder bis dahin
`SurfaceStyle.current == SurfaceStyle.stage2` wie `NewTodayView.swift:304`), nie `bool(forKey:)` direkt.

## Übersicht

Aufwand: S = bis 1 Stunde Agentenarbeit, M = 1–2 Stunden, L = mehr (dann teilen). Klasse nach `koordination/SOLL.md`
(R Haiku, S Sonnet, M Opus, X Fable).

| Nr | Nutzen in einem Satz | Aufwand | Klasse | Risiko | Bezahlseite / X | Empfehlung |
|---|---|---|---|---|---|---|
| 16 | Man sieht je Wert mit Haken, ob er erreicht ist, ohne Farbe deuten zu müssen. | S | S | gering | nein / nein | **jetzt** |
| 24 | Training ist mit zwei Tipps eingetragen, und man liest gleich, dass das Tagesziel bleibt. | S | S | gering | nein / nein | **jetzt** |
| 14 | Beim wiederholten Scannen derselben Packung steht die Menge vom letzten Mal schon zur Wahl. | M | M | gering bis mittel | nein / nein | **jetzt** |
| 8 | „Heute eingetragen“ ist nach Frühstück, Mittag, Abend geordnet, mit Summe je Mahlzeit. | M | M | gering bis mittel | nein / nein | **jetzt** |
| 19 | Einmal je Woche ein ruhiger Rückblick auf dem Fortschritt, ohne Mitteilung. | M | M | mittel (Wortwahl) | nein / nein | **jetzt** |
| 15 | Der fertige Plan sagt in einem Satz, was er bedeutet, bevor die Zahlen kommen. | S | S | gering bis mittel | nein / nein (Bezahl-Nähe beachten) | **jetzt** |
| 10 | Zutaten im Foto-Ergebnis lassen sich mit „weniger / passt / mehr“ berichtigen, ohne Gramm zu tippen. | M | M | mittel | nein / nein | **später** (nach GP-0031) |
| 18 | Die Gewichtskurve zeigt den Trend statt jeder Tagesschwankung. | M | M | mittel | nein / nein | **später** |
| 6 | Weitere Nährwerte und Wasser sind ohne Wischen erreichbar. | M | M | mittel | nein / nein | **später** |
| 5 | Ein Teller statt Ring zeigt, wann am Tag gegessen wurde. | L | M | hoch | nein / nein | **später** (eigene Prüfung) |
| 4 | Nährwert-Kacheln als schmale Zeilen mit Balken, besser lesbar auf kleinen iPhones. | S | S | gering bis mittel | nein / nein | **später**, sonst nie |

Empfohlene Reihenfolge: 16 → 24 → 14 → 8 → 19 → 15, danach 10 (wenn GP-0031 zusammengeführt ist), 18, 6, 5, 4.
Pakete, die dieselbe Datei ändern, nie gleichzeitig vergeben: `NewTodayView.swift` (Nr. 4, 5, 8, und GP-0032),
`NewTodayPages.swift` (Nr. 6), `NewProgressView.swift` (Nr. 18, 19), `MealResultView.swift` (Nr. 10 und GP-0031).

---

## Nr. 16 Tagesübersicht: Haken statt Farbe

**Nutzen.** Man sieht je Wert mit einem Haken, ob er erreicht ist, ohne Farbe deuten zu müssen (hilft auch bei Farbsehschwäche).

**Ist-Stand.** Schon fast fertig: `NewDaySheet` hat keine Punktzahl und zeigt je Wert „Ziel erreicht“ / „Noch offen“
(`Sources/Views/NewDaySheet.swift:76`, Regel `eaten >= target * 0.95` in Zeile 59). Es fehlt nur das Zeichen ohne Farbe;
die Regel steckt in der Ansicht und ist ungetestet.

**Betroffene Dateien.**
- `Sources/Views/NewDaySheet.swift:57-82` (`row`), Zeile 59 (Regel), Zeile 76-78 (Text).
- neu: `Sources/NewDayStatus.swift` (reine Regel), `Tests/Z2DayStatusTests.swift`.

**Schritte.**
1. Regel herauslösen: `enum NewDayStatus { static func reached(eaten: Double, target: Double) -> Bool }`, gleiche Rechnung
   wie Zeile 59 (Ziel > 0 und gegessen ≥ 95 %). `row` ruft sie auf; Stufe 1 rechnet dadurch genau wie bisher.
2. Nur Stufe 2: vor dem Text in Zeile 76 ein `Image(systemName: reached ? "checkmark.circle.fill" : "circle")` in
   `style.primaryText`, `accessibilityHidden(true)` (der Text sagt es schon; `accessibilityElement(children: .combine)` in Zeile 81 bleibt).
3. Kein Rot, keine neue Farbe, keine Punktzahl.

**Tests.** `reached` bei 0 %, 94,9 %, 95 %, 100 %, 150 %; Ziel 0 ⇒ nie erreicht; Stufe 1: Regel identisch zu vorher.

**Texte.** Keine neuen (vorhanden: `ns.day.reached` „Ziel erreicht“ / „Goal reached“, `ns.day.open` „Noch offen“ / „Still open“).

**Abnahmekriterien.** Haken nur bei Stufe 2; Regel in Logik mit Test; Vorlesetext unverändert; CI grün.

**Risiko.** Bedienbarkeit gering (ein Zeichen mehr). Bezahl-Nähe keine. Datenschutz keiner. Hinweis: „Noch offen“ beim
Halten/Körperumbau ist kein Mehr-Essen-Hinweis, bleibt aber so neutral wie heute; keinen neuen Satz wie „iss noch …“.

**Aufwand / Klasse.** S / S (Sonnet). **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: jetzt.** Kleinster Bau, nimmt nichts weg, macht die Regel testbar.

---

## Nr. 24 Training-Blatt: große Knöpfe, Ergebnis in einer Zeile

**Nutzen.** Training ist mit zwei Tipps eingetragen, und man liest gleich, dass das Tagesziel gleich bleibt.

**Ist-Stand.** Arten als waagerecht wischbare Reihe von 7 Knöpfen (`Sources/Views/NewQuickSheets.swift:120-141`),
Dauer nur mit +/− in 5-Minuten-Schritten ab 30 (Zeile 143-161, Grenzen `Sources/NewQuickSheetsLogic.swift:11-14`),
Richtwert „Richtwert: etwa %d kcal“ (Zeile 87-91). Das Tagesziel ändert sich durch Training nicht (AUFGABEN.md D26,
Entscheidung D7 offen).

**Betroffene Dateien.**
- `Sources/Views/NewQuickSheets.swift:78-118` (`formView`), `:120-141` (`kindPicker`), `:143-161` (`durationCard`), `:87-91` (Richtwert).
- `Sources/NewQuickSheetsLogic.swift:9` (`trainingKinds`), neu dort `topKinds` und `quickMinutes`.
- `Tests/NewQuickSheetsTests.swift` (erweitern).

**Schritte.**
1. Logik: `static let topKinds: [ExerciseKind] = [.walking, .cycling, .strength]` und
   `static let quickMinutes: [Int] = [15, 30, 45, 60]` (deckt zugleich D155 Nr. 3a ab).
   `static func goalLineKey(changesGoal: Bool) -> String` liefert heute immer den Schlüssel „Ziel bleibt gleich“.
2. Stufe 2: oben drei große Knöpfe für `topKinds` (je volle Breite / 3, `minHeight: style.buttonHeight`), darunter
   „Weitere“ mit der bisherigen Reihe der übrigen Arten. Stufe 1 bleibt die heutige Reihe.
3. Stufe 2: unter der großen Minutenzahl eine Reihe `quickMinutes` (44 pt, gewählt dunkel, `.isSelected`); Stepper bleibt.
4. Stufe 2: Richtwert-Zeile als ein Satz „Etwa %d kcal. Dein Tagesziel bleibt gleich.“ (nur wenn `showsKcal`).
   Ohne kcal (Schutzfall) gar keine Zeile, wie heute.

**Tests.** `topKinds` ⊂ `trainingKinds`; `quickMinutes` alle in `minMinutes...maxMinutes` und auf `minutesStep`;
`goalLineKey` ändert sich nicht ohne D7; `shownKcal` bei `showsKcal == false` weiter `nil`.

**Texte (neu).**
- `s2.training.result` DE „Etwa %d kcal. Dein Tagesziel bleibt gleich.“ / EN „About %d kcal. Your daily goal stays the same.“
- `s2.training.moreKinds` DE „Weitere“ / EN „More“
- `s2.training.minutes.a11y` DE „%d Minuten“ / EN „%d minutes“

**Abnahmekriterien.** Alle 7 Arten bleiben wählbar; Dauer weiter 5–max Minuten; manueller kcal-Wert (D52) unverändert;
Stufe 1 unverändert; check_strings grün; CI grün.

**Risiko.** Bedienbarkeit gering (weniger Tipps). Abhängigkeit: Entscheidet Niels D7 („Verbrauch neben Bilanz“), muss
der Satz „Tagesziel bleibt gleich“ mitziehen – darum über `goalLineKey`, nicht fest im Blatt. Bezahl-Nähe keine.
Datenschutz keiner.

**Aufwand / Klasse.** S / S. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: jetzt.** Spürbar weniger Tippen, der Satz stimmt mit dem heutigen Verhalten überein.

---

## Nr. 14 Strichcode-Ergebnis: „je 100 g“ neben „deine Menge“ und „Wie letztes Mal“

**Nutzen.** Wer dieselbe Packung öfter scannt, hat die Menge vom letzten Mal mit einem Tipp, und sieht die Packungswerte je 100 g zum Vergleich.

**Ist-Stand.** Ergebnis-Karte zeigt nur die Werte der gewählten Menge (`Sources/Views/NewBarcodeFlowView.swift:320-358`,
Kacheln 361-382). Schnellwahl „Portion / 2 Portionen / 100 g“ (`:400-454`, Logik `Sources/NewBarcodeLogic.swift:59-67`),
nur 40 pt hoch (`:444`). Die Ansicht hat schon alle Mahlzeiten (`@Query … meals`, Zeile 22). Eine Strichcode-Nummer
wird in `Meal` nicht gespeichert; der Name lautet „Produkt (Menge)“ (`Sources/FoodDatabase.swift:78-86`), die Menge steht
im ersten Posten (`items[0].grams`).

**Betroffene Dateien.**
- `Sources/NewBarcodeLogic.swift:51-72` (Schnellwahl), neu `Choice.Kind.lastTime` und `lastAmount(...)`.
- `Sources/Views/NewBarcodeFlowView.swift:320-358` (Ergebnis-Karte), `:400-454` (Mengen-Karte), `:444` (40 → 44 pt), `:456-465` (`choiceLabel`), `:556-562` (`show`).
- `Tests/NewBarcodeTests.swift` (erweitern).

**Schritte.**
1. Logik: `static func lastAmount(productName: String, meals: [Meal]) -> Double?` – jüngste Mahlzeit mit Herkunft
   Packung oder Liste, deren Name mit `productName + " ("` beginnt; Rückgabe `items.first?.grams`, nur wenn gültig
   (`minGrams...maxGrams`). Reine Funktion über `[(name: String, grams: Double, date: Date)]`, damit ohne SwiftData testbar.
2. `choices(servingGrams:lastGrams:)`: „Wie letztes Mal: 150 g“ als **erster** Knopf, wenn vorhanden und nicht gleich
   einer anderen Wahl. **Nicht vorausgewählt**, nichts wird automatisch gebucht: `show()` setzt weiter die Packungsportion.
3. Stufe 2: unter der großen Zahl zwei Spalten „Je 100 g“ und „Deine Menge“ (kcal, Eiweiß, Kohlenhydrate, Fett), ohne
   Ampel und ohne Wertung; Werte je 100 g aus `Per100` bzw. `food.values(grams: 100)`. Einheit ml bei Getränken.
4. Schnellwahl-Knöpfe auf 44 pt (gilt für beide Stufen; eine reine Barrierefreiheits-Korrektur, mit Zugang 1 abstimmen,
   sonst nur Stufe 2).

**Tests.** `lastAmount`: kein Treffer ⇒ nil; zwei Treffer ⇒ der jüngste; Foto-Mahlzeit mit gleichem Namen zählt nicht;
ungültige Menge ⇒ nil. `choices`: „letztes Mal“ zuerst, keine Doppelung mit Portion oder 100 g; `isSelected` am Anfang false.

**Texte (neu).**
- `s2.barcode.lastTime` DE „Wie letztes Mal: %@“ / EN „Same as last time: %@“
- `s2.barcode.per100` DE „Je 100 %@“ / EN „Per 100 %@“
- `s2.barcode.yourAmount` DE „Deine Menge“ / EN „Your amount“
- `s2.barcode.compare.a11y` DE „%1$@: je 100 %2$@ %3$@, deine Menge %4$@“ / EN „%1$@: per 100 %2$@ %3$@, your amount %4$@“

**Abnahmekriterien.** Nie automatisch gebucht (Buchung nur über „Eintragen“, `requestBooking` Zeile 600 unverändert);
Vergleich nur Stufe 2; ohne Vorgeschichte sieht alles aus wie heute; Tests grün.

**Risiko.** Bedienbarkeit gering bis mittel (eine Spalte mehr; bei größter Schrift untereinander). Name-Abgleich kann bei
umbenannten Produkten nichts finden – dann fehlt nur der Knopf. Datenschutz: nur lokale Einträge, nichts geht an Open Food
Facts außer wie bisher die Nummer. **Kein neues Feld im Datenmodell** (sonst Klasse X wegen Datenmodell). Bezahl-Nähe keine.

**Aufwand / Klasse.** M / M (Opus). **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: jetzt.** Wiederholung ist der Alltag einer Tagebuch-App (Apple 4.3, eigener Nutzen).

---

## Nr. 8 „Heute eingetragen“ nach Mahlzeit gruppiert

**Nutzen.** Die Liste ist nach Frühstück, Mittag, Nachmittag, Abend, Spät geordnet, mit kcal-Summe je Gruppe – leichter zu überblicken.

**Ist-Stand.** Eine Zeitliste (`Sources/Views/NewTodayView.swift:151-204`, Zeile 155 `mealRow`). Jede Mahlzeit hat einen
Platz (`Meal.slotID`, `Sources/Models.swift:51`); `MealSlots.resolvedID` nimmt bei leerem Platz die Uhrzeit
(`Sources/Booking.swift:85-88`). Die App kennt fünf eingebaute Plätze plus eigene (`Booking.swift:27-33`), nicht vier.
Das alte Tagebuch gruppiert schon so (`Sources/Views/DiaryView.swift:392`).

**Betroffene Dateien.**
- `Sources/Views/NewTodayView.swift:73-76` (Überschrift), `:151-204` (Liste), `:707-735` (`NewTodayRows`, Logik dazu).
- `Tests/Z2TodayGroupsTests.swift` (neu).

**Schritte.**
1. Logik in `NewTodayRows`: `static func groups(_ meals: [Meal], slots: [MealSlotDef]) -> [(slot: MealSlotDef, meals: [Meal])]`
   in der Reihenfolge der Plätze, leere Gruppen weg; `static func showsGroups(count: Int) -> Bool` = mehr als 2 Einträge.
2. Stufe 2 und `showsGroups`: je Gruppe eine kleine Überschrift (Name aus `MealSlots.title`, rechts „%d kcal“ nur wenn
   `rowsShowNumbers`), darunter die bisherigen Zeilen mit **allen** Wisch- und Kontextaktionen (Merken, Nochmal, Löschen) unverändert.
3. Mit 1–2 Einträgen, im Schutzfall ohne Zahlen und in Stufe 1: Liste wie heute.
4. Training (`:105-119`) und offene Foto-Karten (`:98-103`) bleiben außerhalb der Gruppen, wo sie heute stehen.

**Tests.** Plätze in Reihenfolge; leere Plätze fehlen; Eintrag ohne `slotID` landet nach Uhrzeit; eigener Platz
erscheint; ≤ 2 Einträge ⇒ keine Gruppen; Summe = Summe der Zeilen; Schätzungen gerundet wie `kcalString`.

**Texte (neu).**
- `s2.today.group.kcal` DE „%@ kcal“ / EN „%@ kcal“
- `s2.today.group.a11y` DE „%1$@, %2$d Einträge, %3$@ kcal“ / EN „%1$@, %2$d entries, %3$@ kcal“
(Namen vorhanden: `slot.breakfast` … `slot.late`.)

**Abnahmekriterien.** D194 A10 bleibt: Merken, Löschen mit Rückgängig (UndoBar), Nochmal, Kontextmenü; Summe nie
im Schutzfall; nur ein „ca.“ auf Heute (`todayKeys` um neue Schlüssel ergänzen); Stufe 1 unverändert.

**Risiko.** Bedienbarkeit gering bis mittel (mehr Überschriften, Seite länger). Konflikt: dieselbe Datei wie GP-0032 und
Nr. 4/5 – nacheinander. Datenschutz keiner. Bezahl-Nähe keine.

**Aufwand / Klasse.** M / M. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: jetzt.** Deutsche Essgewohnheit, Daten sind schon da, Gruppen erst ab 3 Einträgen.

---

## Nr. 19 Wochenrückblick als Karte auf Fortschritt

**Nutzen.** Einmal je Woche ein ruhiger Rückblick (Schnitt, Tage mit Einträgen, Gewichtstrend) direkt in der App, ohne Mitteilung.

**Ist-Stand.** Die Rechnung gibt es schon für die Mitteilung „Wochenbericht“: `WeeklyDigest.summary`
(`Sources/WeeklyDigest.swift:81-112`) und der fertige, schutzgerechte Satz `WeeklyDigest.body` (`:115-131`; zahlenarm
und Schutzfall ⇒ ruhiger Satz ohne Zahl). Die Mitteilung ist ab Werk aus (`:20`). Fortschritt zeigt die Karten in
`Sources/Views/NewProgressView.swift:47-71`.

**Betroffene Dateien.**
- `Sources/Views/NewProgressView.swift:61-71` (neue Karte nach `weekCard`, vor Tage mit Einträgen).
- `Sources/WeeklyDigest.swift:57-61` (`reportRange`) und `:81-131` – nur lesen, nicht ändern.
- neu: `Sources/WeekReview.swift` (wann zeigen), `Tests/Z2WeekReviewTests.swift`.

**Schritte.**
1. Logik `enum WeekReview { static func shows(now: Date, calendar: Calendar) -> Bool }` = Sonntag oder Montag
   (Wochenende Mo–So, D195 Montag zuerst); `static func range(now:)` = letzte volle Woche über `WeeklyDigest.reportRange`.
2. Stufe 2, wenn `shows` und nicht Schutzfall-Pause: Karte „Deine Woche“ mit `WeeklyDigest.body(summary, state: gate)`.
   Kein Pop-up, keine Mitteilung, kein Schließen-Zwang. Optional „Ausblenden bis nächste Woche“ (Merker in einer `allKeys`-Liste).
3. Nicht mit dem „Wochen-Abgleich“ (`WeeklyCheckCard`, Zeile 71, GP-0029 Bezahl-Texte) verwechseln: eigener Titel, keine Ziel-Änderung.

**Tests.** `shows` an So/Mo true, sonst false; Bereich = 7 Tage; zahlenarm/Schutz ⇒ Text ohne Ziffer (Ziffern-Prüfung
auf dem Ergebnis von `body`); keine Einträge ⇒ `p5.report.empty`; Stufe 1 zeigt keine Karte.

**Texte.** Vorhanden und genutzt: `p5.report.title` „Deine Woche“, `p5.report.average`, `.reached`, `.near`, `.trend`,
`.empty`, `.neutral`. Neu nur:
- `s2.weekReview.hide` DE „Bis nächste Woche ausblenden“ / EN „Hide until next week“

**Abnahmekriterien.** Nur Stufe 2; keine Mitteilung; Schutzfall ohne Zahlen; Texte aus `WeeklyDigest` (eine Quelle);
check_strings grün; CI grün.

**Risiko.** Wortwahl: „Ziel erreicht an 3 von 7 Tagen“ kann wie Bewertung wirken – beim Halten steht schon „Nah am Ziel“;
mit Niels ansehen, ob „im Ziel“ ganz wegfallen soll. Bezahl-Nähe gering (nur Namensnähe zum Wochen-Abgleich). Datenschutz
keiner (alles lokal). Konflikt: dieselbe Datei wie Nr. 18.

**Aufwand / Klasse.** M / M. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: jetzt.** Füllt die in SOLL.md genannte Lücke „Wochen-Energiebilanz“ mit vorhandener, getesteter Rechnung.

---

## Nr. 15 Plan nach dem Fragebogen: ein Satz vor den Zahlen

**Nutzen.** Der fertige Plan sagt in einem einfachen Satz, was er bedeutet, auch ohne Fachwissen.

**Ist-Stand.** `Sources/Views/PlanRevealView.swift:97-156`: Titel (101), Untertitel je Ziel (103-106), Karte „Dein
Tagesziel“ mit großer Zahl und drei Kacheln (117-156), Quelle (130). Der Bildschirm liegt direkt vor dem Angebot
(`Sources/GainPlateApp.swift:38-41`, `onContinue` → `next()` des Kerns).

**Betroffene Dateien.**
- `Sources/Views/PlanRevealView.swift:101-106` (neuer Satz unter dem Untertitel).
- `Sources/NewSurfaceWording.swift:74-77` (`planRevealKeys` um den neuen Schlüssel ergänzen), neu dort `planSentenceKey(plan:)`.
- `Tests/NewSurfaceWordingTests.swift:89, 140` (laufen dann über den neuen Text).

**Schritte.**
1. `planSentenceKey(plan:)` je `goalKind`: build / maintain / recomp (siehe Texte). Ohne Plan: nil.
2. Stufe 2 und neue Oberfläche: unter Zeile 106 der Satz mit kcal und Eiweiß aus `plan.kcalTarget` / `plan.proteinTarget`.
   Nichts sonst ändern: Zahlen, Kacheln, Knopf „Werte jetzt anpassen“, `onContinue`, Reihenfolge bleiben.
3. Im Schutzfall (`Protection.showsSafetyNote(plan:)`) kein Satz mit Gewicht.

**Tests.** Je Ziel der richtige Schlüssel; beim Halten/Körperumbau kein „steigt“/„zunehmen“ (wie `NewSurfaceWordingTests`
für P16); `planRevealKeys` ≤ 1 „ca.“ (Zeile 140) mit neuem Satz; Stufe 1 ohne Satz.

**Texte (neu, ohne „ca.“).**
- `s2.plan.sentence.build` DE „Dein Tagesziel: %1$@ kcal und %2$@ g Eiweiß. So steigt dein Gewicht langsam.“ /
  EN „Your daily goal: %1$@ kcal and %2$@ g protein. That way your weight goes up slowly.“
- `s2.plan.sentence.hold` DE „Dein Tagesziel: %1$@ kcal und %2$@ g Eiweiß. So bleibt dein Gewicht etwa gleich.“ /
  EN „Your daily goal: %1$@ kcal and %2$@ g protein. That way your weight stays about the same.“
- `s2.plan.sentence.recomp` DE „Dein Tagesziel: %1$@ kcal und %2$@ g Eiweiß. Dein Gewicht bleibt etwa gleich, das Eiweiß unterstützt dein Training.“ /
  EN „Your daily goal: %1$@ kcal and %2$@ g protein. Your weight stays about the same; the protein supports your training.“

**Abnahmekriterien.** Nur Text, Ablauf unverändert; kein Wort über Abo, Test, Preis; je Ziel passend; check_strings grün.

**Risiko.** Bezahl-Nähe **mittel**: Der Bildschirm ist der letzte vor dem Angebot. Der Satz darf nichts versprechen
(„So steigt“ ist eine Rechnung wie in `plan.subtitle`, kein Versprechen) und nichts verkaufen. Die Bezahlseite selbst
wird nicht berührt, darum keine X-Prüfung; ändert ein Paket hier mehr als den Satz (Knopf, `onContinue`, Reihenfolge),
wird es Bezahl-Bereich und braucht X. Bedienbarkeit gering (eine Zeile). Datenschutz keiner.

**Aufwand / Klasse.** S / S. **Bezahlseite:** nein, keine X-Prüfung (Bedingung oben).

**Empfehlung: jetzt**, nur als Satz. Wenn Zugang 1 vor dem 12.12. nichts in der Nähe des Angebots will: später (nach 12.12.).

---

## Nr. 10 Foto-Ergebnis: Zutaten mit „weniger / passt / mehr“

**Nutzen.** Gemischte Teller lassen sich je Zutat berichtigen, ohne Gramm zu tippen.

**Ist-Stand.** Zutaten-Karte `Sources/Views/MealResultView.swift:786-861`: Abwählen per Tipp, Gramm über ein
Eingabefenster (Knopf 814-830, Fenster 850-861, Übernahme `saveGrams` 864-878). Rechnung `ItemGrams`
(`Sources/P1Entry.swift:183-223`) skaliert eine Zutat anteilig; die Summe rechnet schon mit (`includedItems`, Zeile 96).

**Betroffene Dateien.**
- `Sources/Views/MealResultView.swift:794-848` (Zeile je Zutat).
- `Sources/P1Entry.swift:183-223` (`ItemGrams`), neu `static func nudged(_ grams: Double, step: Nudge) -> Double`.
- `Tests/P1EntryTests.swift` oder neu `Tests/Z2ItemNudgeTests.swift`.

**Schritte.**
1. Logik: `enum Nudge { case less, fits, more }`, Faktor 0,75 / 1 / 1,25 auf die Gramm je ganzer Portion; Ergebnis
   gerundet auf 5 g, nie unter 5 g, nie über `ItemGrams.parse`-Grenze 5000 g. „passt“ setzt die Änderung zurück.
2. Stufe 2: unter dem Namen je Zutat drei kleine Knöpfe (mind. 44 pt hoch, `.isSelected`), Wert über `gramEdits[index]`
   wie heute das Fenster. Das Gramm-Fenster bleibt als Feinheit (Hauptweg bleibt die Schnellwahl).
3. Nur Anzeige und Entwurf; `Estimate.swift` und Spanne/Stufe nicht ändern. Eine geänderte Menge bleibt eine Schätzung
   (wie Kommentar Zeile 674-675).

**Tests.** less/fits/more mit Rundung; Grenzen; zweimal „mehr“ = 1,25² (oder fest 1,25 vom Original – im Paket
festlegen und testen); `ItemGrams.apply` liefert danach die skalierte Zutat; Summe = Summe der Zutaten.

**Texte (neu).**
- `s2.items.less` DE „Weniger“ / EN „Less“ · `s2.items.fits` DE „Passt“ / EN „About right“ · `s2.items.more` DE „Mehr“ / EN „More“
- `s2.items.nudge.a11y` DE „%1$@: %2$@“ / EN „%1$@: %2$@“ (Zutat, Wahl)

**Abnahmekriterien.** D194 C2 bleibt (Alles/Hälfte/Menge ändern, Regler, Abwählen, Gramm-Fenster); ein „ca.“; Kern und
`Estimate.swift` unberührt; Stufe 1 unverändert.

**Risiko.** Bedienbarkeit mittel: bei vielen Zutaten viele Knöpfe; ggf. erst ab Antippen der Zutat zeigen.
Konflikt: GP-0031 (D203) ändert gerade dieselbe Datei und die Abstände dieser Knöpfe – **erst nach dessen Zusammenführen**
anfangen, Zeilen neu lesen. Datenschutz keiner (die KI wird nicht neu gefragt). Bezahl-Nähe keine.

**Aufwand / Klasse.** M / M. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: später** (nach GP-0031). Nutzen echt, aber dieselbe Stelle wird gerade umgebaut.

---

## Nr. 18 Gewichtskurve als Trend mit Band

**Nutzen.** Die Kurve zeigt den geglätteten Verlauf, Tagesschwankungen verunsichern weniger.

**Ist-Stand.** `Sources/Views/NewProgressView.swift:160-197`: Linie durch jede Wiegung (`LineMark`, 170-175), Satz
„%@ in diesem Zeitraum“ aus dem geglätteten Trend (180-189, Rechnung `Sources/NewProgressSummary.swift:103-117`).
Glättung gibt es: `WeightTrend.smooth` (`Sources/WeeklyCheck.swift:263-281`, Halbwertszeit 5 Tage). Im Schutzfall keine
Kurve (`showsWeightNumbers`, `NewProgressView.swift:51-59`).

**Betroffene Dateien.**
- `Sources/Views/NewProgressView.swift:168-178` (Diagramm), `:180-189` (Satz bleibt).
- `Sources/NewProgressSummary.swift:95-99` (neu `rangeTrend(_:)` = geglättete Punkte im Zeitraum, plus Band min/max je Woche).
- `Tests/NewProgressTests.swift` (erweitern).

**Schritte.**
1. Logik: `rangeTrend` über `WeightTrend.smooth` (ganze Vorgeschichte glätten, dann Zeitraum filtern, wie `change`),
   `rangeBand` = je Kalenderwoche kleinste und größte Wiegung.
2. Stufe 2: `AreaMark` (Band, Akzentfarbe 15 % Deckkraft) + `LineMark` des Trends; einzelne Wiegungen als kleine Punkte bleiben.
3. Kein Satz über die Zukunft. Statt „In 4 Wochen etwa +0,8 kg“ bleibt der vorhandene Rückblick-Satz (`ns.range.change`).
4. Hilfe-Satz zur Rechnung (kurz).

**Tests.** Trend hat so viele Punkte wie Wiegungen im Zeitraum; Band min ≤ Trend ≤ max (bei glatten Daten); < 2 Wiegungen ⇒
leer wie heute; Schutzfall ⇒ keine Punkte (über `showsWeightNumbers`).

**Texte (neu).**
- `s2.weight.trendNote` DE „Die Linie ist geglättet, die helle Fläche zeigt die Schwankung der Woche.“ /
  EN „The line is smoothed; the light area shows the week's ups and downs.“

**Abnahmekriterien.** D194 F1 bleibt (Zeitraum 1 M/3 M/6 M/Alles, Ziel, Zielmonat, Vorlesetext `ns.range.a11y`);
keine Vorhersage; Schutzfall unverändert; Stufe 1 unverändert.

**Risiko.** Bedienbarkeit mittel (Band muss erklärt werden). Ein Satz über die Zukunft wäre eine Vorhersage – darum
weggelassen. Datenschutz keiner. Bezahl-Nähe keine. Konflikt: dieselbe Datei wie Nr. 19.

**Aufwand / Klasse.** M / M. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: später.** Die Veränderung wird schon als Trend gerechnet (Zeile 180); der Gewinn ist vor allem optisch.

---

## Nr. 6 Heute: „Mehr Nährwerte“ aufklappen statt wischen

**Nutzen.** Ballaststoffe, Zucker, Salz und Wasser sind ohne Wischen und ohne übersehene Punkte erreichbar.

**Ist-Stand.** `Sources/Views/NewTodayPages.swift:21-44`: `TabView` mit 2–3 Seiten (23-29) und Punkten (30-38), feste
Höhe `pageHeight` 400 (19). Seite 2 `microPage` (48-73), Seite 3 Wasser (77-119, nur mit „Wasser erfassen“, D189).

**Betroffene Dateien.**
- `Sources/Views/NewTodayPages.swift:21-44` (Aufbau), `:48-119` (Inhalte bleiben).
- `Sources/NewSurface.swift:47-52` (neuer Merker in `NewSurfacePrefs.allKeys`).
- `Tests/NewSurfaceTests.swift:36-39` (`testPrefsKeysListed` mitziehen), neu Logik-Test.

**Schritte.**
1. Merker `ns.todayMoreOpen` (Bool) in `NewSurfacePrefs`, in `allKeys` aufnehmen (sonst bleibt er nach „Alles löschen“).
2. Stufe 2: statt `TabView` ein `VStack`: `first()`, darunter Knopf „Mehr Nährwerte“ (44 pt, Pfeil), aufgeklappt
   `microPage` und – wenn `showsWater` – `waterPage`. Keine feste Höhe.
3. Stufe 1: `TabView` wie heute.

**Tests.** `testPrefsKeysListed` mit neuem Schlüssel; Logik `NewTodayPagesLogic.sections(showsWater:open:)` liefert
[first] zu, [first, micro, water?] auf; Wasser nur mit `showsCard`.

**Texte (neu).**
- `s2.today.more` DE „Mehr Nährwerte“ / EN „More nutrients“ · `s2.today.less` DE „Weniger zeigen“ / EN „Show less“

**Abnahmekriterien.** D194 A8 und A9 bleiben (alle Werte, Wasser-Knöpfe, Minus, Schutz); Zustand wird gemerkt und mit
„Alles löschen“ entfernt; größte Schrift ohne Abschneiden; Stufe 1 unverändert.

**Risiko.** Bedienbarkeit mittel: aufgeklappt wird Heute deutlich länger, „Heute eingetragen“ rutscht nach unten. Funktion
A8 wird umgebaut ⇒ eigene Prüfung gegen die D194-Liste. Datenschutz keiner. Bezahl-Nähe keine.

**Aufwand / Klasse.** M / M. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: später.** D193 hat Heute schon als besser beurteilt; erst ändern, wenn ein Fotolauf oder Niels zeigt,
dass die Wischseiten übersehen werden.

---

## Nr. 5 Heute: „Teller“ statt Ring

**Nutzen.** Ein Teller mit Abschnitten je Mahlzeit zeigt neben dem Tagesstand, wann am Tag gegessen wurde.

**Ist-Stand.** Kalorien-Karte `Sources/Views/NewTodayView.swift:454-492`, Ring `ring(progress:)` 538-548 (84 pt,
`kcalProgress`, `Sources/NewTodaySummary.swift:51`), Antippen öffnet die Tagesübersicht (478). Die Ring-Bedeutung
erklärt `Sources/Views/NewRingsExplainedView.swift:11` (`ns.rings.kcal`). Zahlenlos im Schutzfall (`calmCard`, 436-452).

**Betroffene Dateien.**
- `Sources/Views/NewTodayView.swift:478` (Knopf), `:538-548` (Ring).
- neu `Sources/Views/PlateGauge.swift` (Zeichnung), Logik `NewTodayRows.slotShares(...)` (Anteile je Platz, wie Nr. 8).
- `Sources/Views/NewRingsExplainedView.swift:11` (Erklärung), Texte `ns.rings.kcal`.
- `Tests/Z2PlateGaugeTests.swift` (neu).

**Schritte.**
1. Logik: Anteile je Platz = kcal je Platz / Tagesziel, Summe höchstens 1 (wie `kcalProgress`); Reihenfolge der Plätze.
2. Stufe 2: Kreis mit hellem Rand („Teller“), Abschnitte im Uhrzeigersinn je Platz in **einer** Farbe (`kcalAccent`)
   mit dünnen Trennlinien – keine fünf Farben. Gleiche Größe und gleicher Knopf (öffnet weiter die Tagesübersicht).
3. Vorlesetext: „%d von %d kcal, Frühstück %d, Mittag %d …“.
4. Erklärseite: Stufe-2-Text für den Teller.

**Tests.** Anteile summieren ≤ 1; leerer Tag ⇒ leerer Teller; über Ziel ⇒ voll; Reihenfolge = Plätze; Stufe 1 Ring.

**Texte (neu).**
- `s2.plate.a11y` DE „%1$@ von %2$@ kcal. %3$@“ / EN „%1$@ of %2$@ kcal. %3$@“
- `s2.rings.plate` DE „Der Teller füllt sich mit jeder Mahlzeit. Jedes Stück ist eine Mahlzeit des Tages.“ /
  EN „The plate fills with each meal. Each piece is one meal of the day.“

**Abnahmekriterien.** D194 A1 und A7 bleiben (große Zahl, gegessen, Ziel, nie negativ, Antippen ⇒ Tagesübersicht,
Umschalter übrig/gegessen); Schutzfall unverändert ohne Teller; Blindvergleich gegen den Ring nicht schlechter.

**Risiko.** **Hoch** für Bedienbarkeit: Der Ring ist bekannt und wurde in D193 als besser beurteilt; ein Teller kann
verspielt wirken. Konflikt mit GP-0032 (Ringfarben) und Nr. 8. Baut Funktion A1 um ⇒ eigene D194-Prüfung und neuer
Blindvergleich (wie D193). Datenschutz keiner. Bezahl-Nähe keine.

**Aufwand / Klasse.** L (Zeichnung + Logik + Erklärung + Vergleich; als zwei Pakete: Logik/Test, dann Ansicht) / M.
**Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: später**, nur mit Niels' Ja und neuem Vergleich. Der eigenständigste Vorschlag, aber der mit dem größten Risiko.

---

## Nr. 4 Heute: Nährwert-Kacheln senkrecht mit Balken

**Nutzen.** Eiweiß, Kohlenhydrate und Fett als schmale Zeilen mit Balken sind auf kleinen iPhones besser lesbar.

**Ist-Stand.** Der Schalter ist da: `SurfaceStyle.tileArrangement` (`Sources/Design/SurfaceStyle.swift:81`, Stufe 2 =
`stage1.tileArrangement` Zeile 148). `macroTiles` kennt schon `.vertical` (`Sources/Views/NewTodayView.swift:559-578`),
nutzt aber dieselbe hohe Kachel (`tile`, 588-630) und stapelt sie nur. Bei Bedienungshilfen-Schrift steht schon jetzt alles
untereinander (562).

**Betroffene Dateien.**
- `Sources/Design/SurfaceStyle.swift:148` (`tileArrangement: .vertical` in `stage2`).
- `Sources/Views/NewTodayView.swift:567-570` (Fall `.vertical`), neu `tileRow(_:_:)`: Farbpunkt, Name, „98 von 119 g“, Balken.
- `Tests/SurfaceStyleTests.swift` (Wert), Test „jede Fassung hat jeden Nährwert genau einmal“ bleibt.

**Schritte.**
1. `tileRow`: eine Zeile (`HStack`: Name links, Zahl rechts, darunter Balken 6 pt wie `NewDaySheet.swift:68-74`), gleicher
   Vorlesetext wie `tile` (Zeile 628-629).
2. `.vertical` nutzt `tileRow`; Bedienungshilfen-Größen weiter `tile` untereinander (bewährt, D158).
3. `stage2.tileArrangement = .vertical`.

**Tests.** `SurfaceStyle.stage2.tileArrangement == .vertical`, `stage1` unverändert `.horizontal`; Reihenfolge `macroOrder`.

**Texte.** Keine neuen (`nt3.tile.of`, `ns.tile.a11y.of` vorhanden).

**Abnahmekriterien.** D194 A3, A4 bleiben; iPhone-SE-Fotolauf: Karte passt in die Wischseite (`pageHeight` 400,
`NewTodayPages.swift:19`) ohne Abschneiden; Stufe 1 unverändert.

**Risiko.** Bedienbarkeit gering bis mittel: drei Zeilen sind höher als eine Kachelreihe; mit Ring-Karte zusammen kann
die feste Seitenhöhe 400 zu knapp werden. Konflikt mit GP-0032 (Ringe der Kacheln). Datenschutz keiner. Bezahl-Nähe keine.

**Aufwand / Klasse.** S / S. **Bezahlseite:** nein, keine X-Prüfung.

**Empfehlung: später, sonst nie.** D193 hat Heute mit den Kacheln nebeneinander schon als besser beurteilt, und der
Hauptnutzen (große Schrift) ist durch D158 schon abgedeckt. Nur bauen, wenn ein Fotolauf auf dem kleinsten iPhone
abgeschnittene Zahlen zeigt.

---

## Nicht geprüft

- Kein Lauf, keine Bilder: Zeilenangaben stammen aus dem Quelltext auf `5dc55399`.
- Die Vorschläge Nr. 1–3, 7, 9, 11–13, 17, 20–23 sind gebaut oder ausgeschlossen und hier nicht Thema.
- Der D193-Bericht liegt außerhalb des Repos (`/mnt/project-files/…`) und war hier nicht lesbar; benutzt wurde die
  Zusammenfassung in AUFGABEN.md Zeile 296.
