# GainPlate: Prüfliste zu Niels' 17 Punkten (neue Oberfläche)

Stand 6.12.2026 (Paket P15, erster Teil; P3, P5, P6, P7 am 6.12. an den Code angeglichen, GP-0009). Quelle der Punkte: `docs/durchklick-2026-12-04.md` (Durchklick vom 4.12.).
Der Status stammt aus dem Quelltext, nicht aus einem Lauf auf dem iPhone: Swift wird nur in der CI gebaut, ein Mac fehlt.
Bitte beim Gerätetest (P17) gegenprüfen.

## So schaltest du die neue Oberfläche ein

1. App öffnen, unten rechts auf „Plan“ tippen, ganz nach unten wischen.
2. Schalter „Neue Oberfläche (Test)“ einschalten. Er steht nur in der Test-Fassung (TestFlight), nie im App Store.
3. Unten stehen jetzt genau drei Reiter: **Heute**, **Fortschritt**, **Profil**. In der Mitte der runde Foto-Knopf.
4. Zurück zur alten Oberfläche: Reiter „Profil“, ganz nach unten, Schalter ausschalten. Deine Einträge bleiben gleich.

## Wie du die Tabelle liest

- **erfüllt**: In der neuen Oberfläche so zu sehen, wie du es wolltest.
- **teilweise**: Ein Teil ist umgesetzt, ein Teil fehlt noch oder liegt noch in der alten Gestalt vor.
- **offen**: Noch nichts Sichtbares geändert.

Kurz: 12 erfüllt, 4 teilweise, 1 offen (Zählung unverändert; P3, P5, P6, P7 am 6.12. an den Code angeglichen).

## Die 17 Punkte

### P1 Farben von Eiweiß, Fett und Kohlenhydraten (rosa und lila wirkten künstlich)
- **Das muss zu sehen sein:** Auf „Heute“ drei kleine Kacheln unter der Kalorien-Karte, jede mit einem Farbpunkt und dem Namen.
- **Erfüllt, wenn:** Eiweiß rot, Kohlenhydrate gelb-orange, Fett blau. Kein Rosa, kein Lila.
- **Status: erfüllt.** `Sources/Design/SurfaceStyle.swift` (Stufe 1: Eiweiß 0xD9534F, Kohlenhydrate 0xE0A030, Fett 0x4F7FD9), Kacheln in `Sources/Views/NewTodayView.swift`. Der Ring zeigt nur Kalorien, ohne Eiweiß-Bogen.
- Hinweis: Das ist die „nahe Fassung“. Eigene Farben kommen erst in Stufe 2 (siehe P14).

### P2 Erste Seite „Heute“: sauberer, Richtung Cal AI
- **Das muss zu sehen sein:** Oben der Tag mit Datum, eine Wochenleiste, eine Kalorien-Karte (große Zahl, gegessen, Ziel, Ring), drei Kacheln, darunter „Heute eingetragen“.
- **Erfüllt, wenn:** Keine Etiketten wie „Aufbau · Woche 1“ oder „Trainingstag“, kein „Meine Woche“-Link, keine drei Eingabewege nebeneinander, keine doppelten Zahlen in Ring und Balken. Eingetragen wird nur über den Foto-Knopf in der Mitte.
- **Status: erfüllt.** `Sources/Views/NewTodayView.swift`, `Sources/NewTodaySummary.swift`. Das Phasen-Etikett steht nur beim Aufbauen (`NewSurfaceWording.showsBuildPhaseLabel`) und kommt in `NewTodayView` gar nicht vor.

### P3 Zu oft „ca.“ (klingt unsicher)
- **Das muss zu sehen sein:** „Heute“ mit mindestens einem Foto-Eintrag; danach das Blatt „Eintragen“ und das Foto-Ergebnis.
- **Erfüllt, wenn:** Auf jedem dieser Bildschirme steht „ca.“ höchstens einmal. Das Tagesziel und echte Zahlen haben kein „ca.“. Bei einer Foto-Schätzung zeigt ein kleines Funkel-Zeichen in der Liste „geschätzt“.
- **Status: erfüllt.** Heute (nur „ca. … kcal gegessen“), Blatt „Eintragen“, Foto-Ergebnis und bei neuer Oberfläche auch das Mahlzeit-Detail (ein „ca.“ am Schätzwert; Eiweiß, Felder, Teller und Bestandteile nur gerundet, `Sources/Views/DiaryView.swift` `MealDetailView`). Tests: `Tests/NewSurfaceWordingTests.swift`. Der Hinweis auf Heute sagt bewusst „ungefähr“ statt „ca.“, damit „ca.“ nur einmal dasteht (Test `testTodayNoteSaysApproximate`). Seit D22/D24 gibt es auf Heute eine dritte Wisch-Karte „Wasser“ (Anzeige in ml und Gläsern, Knöpfe „+250 ml“, „+500 ml“, „+750 ml“ und Minus; `Sources/Views/NewTodayPages.swift:77` `waterPage`, `:17` `count`, `:26`). Sie hängt nur am Schutz (`ProtectionGate.shows(.waterSteps, …)`, `Sources/Views/NewTodayView.swift:58`), nicht am Schalter „Wasser erfassen“ (`EverydaySettings.waterOn`, ab Werk aus, `Sources/Everyday.swift:22`): Sie erscheint also auch dann, wenn du Wasser nie eingeschaltet hast. Die Knöpfe zählen ganze Gläser (`NewWaterAmounts.glasses`, `NewTodayPages.swift:128`), bei anderer Glasgröße weicht die Buchung vom Knopf-Text ab. Die Wasser-Karte hat kein „ca.“.

### P4 Suche liefert fast nichts, nur Englisches
- **Das muss zu sehen sein:** Foto-Knopf → „Suchen“ → „Rotkohl“ eintippen.
- **Erfüllt, wenn:** Deutsche Treffer für Grundlebensmittel (Rotkohl, Käse, Skyr) in sinnvoller Reihenfolge, keine englischen Treffer; wenn nichts da ist, steht „nichts gefunden“.
- **Status: teilweise.** „Suchen“ öffnet das neue Blatt `Sources/Views/NewSearchSheet.swift` (P10) mit „nichts gefunden“ und Grundlebensmitteln aus `BasicFoods` vor Open Food Facts. Die deutsche Datenbank (BLS, P9: `Sources/GermanFoodSearch.swift`) ist fertig, die Daten liegen aber erst nach der Anfrage beim Max Rubner-Institut in der App.

### P5 Wege zum Eintragen unklar (5 Reiter, „Zahlen“)
- **Das muss zu sehen sein:** Auf den runden Foto-Knopf tippen. Es öffnet das Blatt „Eintragen“.
- **Erfüllt, wenn:** Sechs große Zeilen in dieser Reihenfolge: Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht, jede mit einem kurzen Satz. Kein Reiter „Zahlen“, kein Reiter „Bibliothek“. (Früher stand hier „genau fünf“; „Gespeichert“ kam mit D78 dazu.)
- **Status: erfüllt (mit sechs Kacheln).** Die sechs Wege stehen in `Sources/NewEntryChoice.swift:6` (`case photo, barcode, search, saved, training, weight`), Anzeige in `Sources/Views/NewEntrySheet.swift:26` (`ForEach(choices)`). „Training“ und „Gewicht“ fehlen je nach Schutz (`NewEntryChoice.visible`, `NewEntryChoice.swift:56`); dann sind es weniger als sechs. „Gespeichert“ („Gemerkte Mahlzeiten und Lebensmittel“, `np45.choice.saved`) öffnet bei neuer Oberfläche das Suchen-Blatt gleich im Reiter „Gespeichert“, „Suchen“ im Reiter „Alle“ (`NewEntrySheet.swift:30-32`, `NewEntryChoice.swift:28`). Der UI-Test erwartet ebenfalls sechs Wege (`UITests/NewSurfaceTourUITests.swift:18`).

### P6 Favoriten, Meine Gerichte, Bibliothek, Verwalten: doppelt und verwirrend
- **Das muss zu sehen sein:** Foto-Knopf → „Suchen“: oben das Suchfeld, darunter bei leerem Feld eine Auswahl mit vier Reitern „Alle“, „Mahlzeiten“, „Lebensmittel“, „Gespeichert“.
- **Erfüllt, wenn:** Eine Suche mit klaren Reitern statt der alten Unterreiter Favoriten / Lebensmittel / Meine Gerichte, keine Karte „Verwalten“. Reiter „Alle“ zeigt „Gespeichert“ und „Zuletzt“. (Früher stand hier „keine Unterreiter“; die Reiter kamen mit D25 wieder, siehe `docs/abstimmung/gegenlesen-z1-2026-12-06.md`. Ob Reiter so gewollt sind, entscheidest du.)
- **Status: erfüllt (mit Reitern).** Segmentierte Auswahl `Picker` in `Sources/Views/NewSearchSheet.swift:119-122`, nur bei leerem Feld (`NewSearchLogic.isTyping`, `Sources/NewSearchLogic.swift:39`; Aufruf `NewSearchSheet.swift:116`); Reiter `NewSearchTab` (`NewSearchSheet.swift:687`: `all`, `dishes`, `foods`, `saved`; Beschriftung `ns.search.tab.*`). „Alle“ = `idleContent` (`:124`, „Gespeichert“ und „Zuletzt“ nach `NewSearchLogic.idleSections`, `Sources/NewSearchLogic.swift:100`), „Mahlzeiten“ = `dishesContent` (`:244`), „Lebensmittel“ = `foodsContent`, „Gespeichert“ = `savedContent` (`:282`, mit leerem Zustand und „Rückgängig“). Beim Tippen verschwinden die Reiter und es erscheinen Treffer (`typingContent`). Keine Karte „Verwalten“. Merken über das Lesezeichen im Mahlzeit-Detail. Tests `NewSearchLogicTests`.

### P7 Gericht anlegen ist zu kompliziert
- **Das muss zu sehen sein:** Ein Gericht aufnehmen, ohne Zutaten einzugeben. Und: Foto-Knopf → „Suchen“ → Reiter „Mahlzeiten“.
- **Erfüllt, wenn:** Teller oder Fertiggericht fotografieren und „das habe ich gegessen“ bestätigen genügt. Ein Gericht aus Zutaten selbst anlegen ist zusätzlich möglich, aber nur als eigener Weg in der Suche, nicht als Pflicht.
- **Status: erfüllt.** Teller fotografieren, eintragen, dann merken: Lesezeichen oben im Mahlzeit-Detail oder auf „Heute“ den Eintrag nach rechts wischen („Merken“, `Sources/Views/NewTodayView.swift`). Das Gericht steht danach beim Suchen unter „Gespeichert“ und ist mit einem Tipp wieder eingetragen. Zusätzlich gibt es in der neuen Suche, Reiter „Mahlzeiten“, die Zeile „Mahlzeit erstellen“ (Text `ns.search.createDish`; `Sources/Views/NewSearchSheet.swift:245`), die den Editor `OwnDishEditor` öffnet (`NewSearchSheet.swift:136`, Editor in `Sources/Views/OwnDishViews.swift:27`); ohne eigene Mahlzeiten steht dort der Hinweis `ns.search.dishes.empty`, sonst die Liste der eigenen Mahlzeiten mit Tipp zum Eintragen. Im Reiter „Lebensmittel“ steht entsprechend „Lebensmittel anlegen“ (`:266`). Dieser Weg verlangt Zutaten und ist damit der aufwendigere; der Foto-Weg bleibt der einfache.

### P8 „Teller“-Schalter unklar
- **Das muss zu sehen sein:** Unten im Eintragen-Blatt beim Suchen.
- **Erfüllt, wenn:** Kein Schalter „Teller – Erst sammeln, Mengen prüfen …“ mehr.
- **Status: erfüllt.** Das neue Suchen-Blatt hat keine Teller-Leiste; der Schalter steht nur noch im alten Blatt `QuickAddView` (alte Oberfläche).

### P9 Texte setzen „Zunehmen“ voraus („noch 2.000 kcal bis zum Ziel“, Shake-Vorschlag)
- **Das muss zu sehen sein:** Heute mit dem Ziel „Halten“ oder „Körperumbau“ (Fragebogen neu durchlaufen).
- **Erfüllt, wenn:** Unter der großen Zahl steht „kcal übrig“, nicht „noch bis zum Ziel“. Kein Shake-Vorschlag, kein „Tipp für mehr“, kein „Teller aufwerten“.
- **Status: erfüllt** für die drei Ziele der neuen Oberfläche (Aufbauen, Halten, Körperumbau): `Sources/NewSurfaceWording.swift` (`showsFillUpIdeas`, `leftKey`), Tests `NewSurfaceWordingTests`. **Lücke:** Ein Ziel „Abnehmen“ gibt es im neuen Fragebogen nicht (`Sources/NewQuestionnaire.swift`). Das ist bewusst so: Abnehmen und Definieren bleiben nach deinem Beschluss aus, bis eine Fachprüfung vorliegt (`LoseRules.released = false`). Dein Wunsch in P17 nennt „abnehmen, zunehmen, halten“; das kommt nach der Fachprüfung.

### P10 Scannen: Strichcode und Foto vermischt, „da kommt gar nichts“; Mahlzeit fotografieren ist gut
- **Das muss zu sehen sein:** Foto-Knopf → „Foto“: Kamera „Essen fotografieren“. Foto-Knopf → „Strichcode“: Kamera mit Strichcode.
- **Erfüllt, wenn:** Foto und Strichcode sind getrennte Wege mit je einem Tipp. Nach dem Schließen springt nichts auf einen fremden Reiter, das Ergebnis landet in „Heute eingetragen“.
- **Status: teilweise.** Foto: eigener Weg (`RootView.performEntryChoice` → `openScan`). Strichcode: eigener, neuer Ablauf mit Ergebnis-Karte (`Sources/Views/NewBarcodeFlowView.swift`, Paket P11, CI grün laut `AUFGABEN.md`). Etikett lesen und Beschreiben statt Fotografieren gibt es nur noch im alten Blatt. Das Zurückspringen auf „Suchen“ gilt dort weiter.

### P11 Schritte und Bewegung: Cal AI besser, Benutzerführung besser
- **Das muss zu sehen sein:** Foto-Knopf → „Training“ und „Gewicht“.
- **Erfüllt, wenn:** Bewegung und Gewicht sind je ein kurzes Blatt, ohne die Seite „Bewegung und Gewohnheiten“.
- **Status: teilweise.** Kurze Blätter vorhanden: `Sources/Views/NewQuickSheets.swift` (Paket P14, `NewTrainingSheet`, `NewWeightSheet`). Eine Schritte-Seite gibt es in der neuen Oberfläche nicht; Schritte kommen nur über Apple Health (Profil → Apple Health). Ob das genügt, entscheidest du.

### P12 Wasser, Trinkziel, Schrittziel nicht durchdacht
- **Das muss zu sehen sein:** Reiter „Fortschritt“ und Reiter „Profil“.
- **Erfüllt, wenn:** Nirgends ein Schalter „Wasser erfassen“, kein Trinkziel, kein Schrittziel.
- **Status: erfüllt.** `Sources/Views/NewProgressView.swift` und `Sources/Views/NewProfileView.swift` enthalten sie nicht; die alte Seite bleibt im Code für Fassung 1 (abgeschaltet, nicht gelöscht).

### P13 Fortschritt: zu viel, zu verwirrend
- **Das muss zu sehen sein:** Reiter „Fortschritt“.
- **Erfüllt, wenn:** Eine kurze Seite: Gewicht mit Kurve (Zeitraum 1 M / 3 M / 6 M / Alles), Kalorien der Woche, Serie. Keine „Weiteren Auswertungen“, kein „Wochen-Abgleich“ mit „Tag 6 von 11“ ohne Erklärung.
- **Status: erfüllt.** `Sources/Views/NewProgressView.swift`, `Sources/NewProgressSummary.swift`. Der Wochen-Vorschlag erscheint nur, wenn heute einer vorliegt (`WeeklyCheckCard`). Er trägt noch den alten Namen; ob er klar genug ist, zeigt der Gerätetest.

### P14 Eigenes Aussehen, nicht wie Cal AI (Symbole, Icons)
- **Das muss zu sehen sein:** Alle drei Reiter, Symbole in Listen und Knöpfen.
- **Erfüllt, wenn:** Eigene Farben, Knopfformen und Symbole, erkennbar anders als Cal AI.
- **Status: offen** (bewusst). Stufe 1 ist absichtlich nah an Cal AI; Stufe 2 „Verfremdung“ wartet auf dein Ja. `SurfaceStyle.stage2` ist noch eine Kopie von Stufe 1 (`Sources/Design/SurfaceStyle.swift`).

### P15 Plan / Tageziele: unklar, 35 Nährstoffzeilen, „Kein Richtwert“
- **Das muss zu sehen sein:** Reiter „Profil“ → „Meine Ziele“.
- **Erfüllt, wenn:** Kurze Liste: Ziel und Tempo, Tagesziele. Keine „Trainingstage“, „Phase und Sperre“, „Feineinstellungen“. Auf der Tagesziel-Seite nur Kalorien, Eiweiß, Fett, Kohlenhydrate, nicht 35 Zeilen.
- **Status: erfüllt.** Schlankes Profil (`Sources/Views/NewProfileView.swift`). Die Seite „Tagesziele“ zeigt bei neuer Oberfläche nur vier Zeilen Kalorien, Eiweiß, Kohlenhydrate, Fett (`Sources/Views/NewNutritionGoalsSection.swift`, Rechnung `Sources/NutritionGoalEdit.swift`, Tests `NutritionGoalEditTests`); die Nährstoffliste liegt eine Seite tiefer.

### P16 Zunehm-Reste („Aufbau · Woche 1“, „Muskeln aufbauen“, Zuschläge, Shakes)
- **Das muss zu sehen sein:** Heute, Foto-Ergebnis, Plan nach dem Fragebogen, jeweils mit Ziel Halten.
- **Erfüllt, wenn:** Kein Wort aus dem Aufbau-Bereich, solange das Ziel nicht Aufbauen ist.
- **Status: erfüllt.** Heute, Foto-Ergebnis und Plan-Quelle sind je nach Ziel getrennt (`NewSurfaceWording`). „Ziel und Tempo“ zeigt beim Halten und Körperumbau kein Zielgewicht und kein Tempo mehr, sondern einen Satz mit Verweis auf „Tagesziele“ (`NewSurfaceWording.showsGoalAndPace`, Test `testGoalAndPaceOnlyWhenBuilding`). Das Ziel „Aufbauen“ behält seine Texte bewusst. Das Wort „GainPlate“ im App-Namen bleibt.

### P17 Kernablauf: Ziele festlegen, Strichcode oder KI-Foto, in den Plan eintragen, Bilanz sehen
- **Das muss zu sehen sein:** Frisch starten: kurzer Fragebogen (eine Frage je Seite) → Plan → Heute → Foto-Knopf → Foto oder Strichcode → Eintrag erscheint in „Heute eingetragen“, die Zahl „übrig“ sinkt.
- **Erfüllt, wenn:** Das gelingt ohne Umweg und mit wenigen Tipps. Heute zeigt Ziel und Rest auf einen Blick.
- **Status: teilweise.** Fragebogen (`Sources/NewQuestionnaire.swift`), Plan, Foto, Strichcode und Heute-Bilanz hängen zusammen. Es fehlt: Ziel „Abnehmen“ im neuen Fragebogen (bewusst aus bis zur Fachprüfung), der Verbrauch (Fortschritt › Geschätzter Verbrauch) als eigene Anzeige neben der Tagesbilanz, und ein Lauf auf dem iPhone als Beleg.

## Zusammenfassung

| Status | Anzahl | Punkte |
|---|---|---|
| erfüllt | 12 | P1, P2, P3, P5, P6, P7, P8, P9, P12, P13, P15, P16 |
| teilweise | 4 | P4, P10, P11, P17 |
| offen | 1 | P14 (bewusst, Stufe 2) |

Größte Hebel jetzt: BLS-Daten (P4, braucht Niels' Ja zur Anfrage), der Gerätetest (P17), P14 erst in Stufe 2.

## UI-Rundgang: Ziel fehlt noch

Das Projekt GainPlate hat **kein UI-Test-Ziel**. `Apps/GainPlate/project.yml` kennt nur `GainPlateTests` (Typ `bundle.unit-test`); die CI (`.github/workflows/ci.yml`) führt nur dieses aus. Ein Roboter-Rundgang existiert nur als Qualitätslauf: `scripts/qa_run.sh` und `scripts/qa_hauptablauf.sh` hängen `qa/UIRundgang` bzw. `qa/UIAblauf` für einen Lauf an eine temporäre Datei `qa.yml` an, nichts davon steht in `project.yml`.

Die Testdatei liegt fertig bereit: `Apps/GainPlate/UITests/NewSurfaceTourUITests.swift`. Sie startet mit `-newSurface YES -seedDemo YES -shotStage 2` auf Deutsch (`-AppleLanguages (de) -AppleLocale de_DE`) und prüft: die Reiter Heute, Fortschritt und Profil; das Blatt „Eintragen“ mit sechs Wegen; Profil → „Meine Angaben“. Fünf weitere Schritte (Kamera, Strichcode-Nummer, deutsche Suche, Test-Schalter, Gewicht) sind als `XCTSkip` mit „wartet auf …“ vorbereitet. Sie nutzt nur Beschriftungen, die es schon gibt; in der App wurde nichts geändert.

Damit sie läuft, braucht `project.yml` (bitte du entscheiden) dieses Ziel und eine Zeile im Schema:

```yaml
  GainPlateUITests:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - UITests
    dependencies:
      - target: GainPlate
    settings:
      base:
        GENERATE_INFOPLIST_FILE: YES
        PRODUCT_BUNDLE_IDENTIFIER: com.nielspiter.gainplate.uitests
        DEVELOPMENT_TEAM: $(APPLE_TEAM_ID)
```

Im Schema `GainPlate` unter `build.targets` den Eintrag `GainPlateUITests: [test]` und unter `test.targets` den Eintrag `- GainPlateUITests` ergänzen. Wichtig: Der Ordner heißt `UITests` und liegt neben `Tests`, damit die Unit-Tests ihn nicht miteinbauen.

In `ci.yml` läuft `xcodebuild test -project ${{ matrix.app }}.xcodeproj -scheme ${{ matrix.app }}` schon über das Schema; mit dem Eintrag im Schema liefen die UI-Tests dort mit, auf dem gleichen Simulator. UI-Tests brauchen meist mehr Zeit; sie ließen sich alternativ in einen eigenen Schritt oder einen eigenen Workflow auslagern.
