# GainPlate: Prüfliste zu Niels' 17 Punkten (neue Oberfläche)

Stand 6.12.2026, nachgezogen mit DA-0030 auf den Zweig `claude/project-thread-rszyxa` bei `5a8fde0c` (alle Stufe-2-Pakete GP-0020 bis GP-0050, soweit übernommen). Frühere Stände: Paket P15, erster Teil; P3, P5, P6, P7 am 6.12. an den Code angeglichen (GP-0009). Quelle der Punkte: `docs/durchklick-2026-12-04.md` (Durchklick vom 4.12.). Die Funktion-für-Funktion-Liste der Stufe 2 steht in `docs/stufe2-funktionsgleichstand.md`.
Der Status stammt aus dem Quelltext, nicht aus einem Lauf auf dem iPhone: Swift wird nur in der CI gebaut, ein Mac fehlt.
Bitte beim Gerätetest (P17) gegenprüfen. Alle `Datei:Zeile` unten sind in `Apps/GainPlate/Sources/` im Stand `5a8fde0c` nachgesehen.

## So schaltest du die neue Oberfläche ein

1. App öffnen, unten rechts auf „Plan“ tippen, ganz nach unten wischen.
2. Schalter „Neue Oberfläche (Test)“ einschalten. Er steht nur in der Test-Fassung (TestFlight), nie im App Store.
3. In der TestFlight-Fassung ist die neue Oberfläche ab Werk an (`NewSurface.swift:16`, `:25-30`); der Schalter dient nur zum Zurückwechseln. Unten stehen genau drei Reiter: **Heute**, **Fortschritt**, **Profil**. In der Mitte der runde Foto-Knopf.
4. Zurück zur alten Oberfläche: Reiter „Profil“, ganz nach unten, Schalter ausschalten. Deine Einträge bleiben gleich.

## Stufe 2 (eigenes Aussehen): so schaltest du sie ein oder aus

Stufe 2 ist ab Werk in der TestFlight-Fassung an (`Design/SurfaceStyle.swift:183`), in der App-Store-Fassung, in Tests und auf Bildern aus. Zum Zurückwechseln: Reiter „Profil“, ganz nach unten, Schalter „Eigenes Aussehen (Test)“ (`Views/TestSurfaceSwitch.swift:19`). Stufe 1 bleibt als Fassung 3 erhalten. **Achtung (Befund weiter unten):** Sechs Stufe-2-Zusätze (Rückgängig-Leiste 8 s, Spanne im Foto-Ergebnis, „Merken/Gemerkt“ und Tätigkeitswörter, Herkunfts-Etikett, „Tage mit Einträgen“, Profil in Gruppen) lesen den Schalter roh und sind laut Quelltext ab Werk aus, bis der Schalter einmal berührt wurde.

## Wie du die Tabelle liest

- **erfüllt**: In der neuen Oberfläche so zu sehen, wie du es wolltest.
- **teilweise**: Ein Teil ist umgesetzt, ein Teil fehlt noch oder liegt noch in der alten Gestalt vor.
- **offen**: Noch nichts Sichtbares geändert.

Kurz: 12 erfüllt, 5 teilweise, 0 offen (vorher 12 / 4 / 1: P14 ist mit Stufe 2 von „offen“ auf „teilweise“ gerückt).

## Die 17 Punkte

### P1 Farben von Eiweiß, Fett und Kohlenhydraten (rosa und lila wirkten künstlich)
- **Das muss zu sehen sein:** Auf „Heute“ drei kleine Kacheln unter der Kalorien-Karte, jede mit einem Farbpunkt und dem Namen.
- **Erfüllt, wenn:** Eiweiß rot, Kohlenhydrate gelb-orange, Fett blau. Kein Rosa, kein Lila.
- **Status: erfüllt.** `Sources/Design/SurfaceStyle.swift:120` (Stufe 1: Eiweiß 0xD9534F, Kohlenhydrate 0xE0A030, Fett 0x4F7FD9, `:134`), Kacheln in `Sources/Views/NewTodayView.swift:521-531` und `:544` (`tile`). Der Ring zeigt nur Kalorien, ohne Eiweiß-Bogen (`:494`).
- Stufe 2: eigene Farben in `SurfaceStyle.stage2` (`SurfaceStyle.swift:148`), Fett jetzt Oliv und der Fett-Ring mit kräftigerer Restspur (`:163`, `:89-91`, `NewTodayView.swift:557`, GP-0032). Siehe P14.

### P2 Erste Seite „Heute“: sauberer, Richtung Cal AI
- **Das muss zu sehen sein:** Oben der Tag mit Datum, eine Wochenleiste, eine Kalorien-Karte (große Zahl, gegessen, Ziel, Ring), drei Kacheln, darunter „Heute eingetragen“.
- **Erfüllt, wenn:** Keine Etiketten wie „Aufbau · Woche 1“ oder „Trainingstag“, kein „Meine Woche“-Link, keine drei Eingabewege nebeneinander, keine doppelten Zahlen in Ring und Balken. Eingetragen wird nur über den Foto-Knopf in der Mitte.
- **Status: erfüllt.** `Sources/Views/NewTodayView.swift` (Wochenleiste `:263`, Karte `:434`, Kacheln `:544`, Liste `:73`), `Sources/NewTodaySummary.swift:6`. Das Phasen-Etikett steht nur beim Aufbauen (`NewSurfaceWording.swift:40` `showsBuildPhaseLabel`) und kommt in `NewTodayView` gar nicht vor.
- Stufe 2 ergänzt hier: Wochenleiste mit Montag zuerst, deutschen Kürzeln und Punkt für Tage mit Einträgen, der Tagesring bleibt (`NewTodayView.swift:276-310`, `NewTodaySummary.swift:75-99`, GP-0020); „Heute eingetragen“ nach Tageszeit mit Summe je Gruppe (`TodayTimeGroups.swift:48`, `NewTodayView.swift:151-154`, GP-0034); Tagesübersicht mit Haken „erreicht / noch offen“ (`NewDayStatus.swift:16`, `Views/NewDaySheet.swift:78`, GP-0050; im Schutzfall nicht erreichbar); wahlweise eine Karte „Mehr Nährwerte“ nur mit Startargument `-todayOneCard YES` (`Z2TodayOneCard.swift:13`, GP-0039, ab Werk aus).

### P3 Zu oft „ca.“ (klingt unsicher)
- **Das muss zu sehen sein:** „Heute“ mit mindestens einem Foto-Eintrag; danach das Blatt „Eintragen“ und das Foto-Ergebnis.
- **Erfüllt, wenn:** Auf jedem dieser Bildschirme steht „ca.“ höchstens einmal. Das Tagesziel und echte Zahlen haben kein „ca.“. Bei einer Foto-Schätzung zeigt ein kleines Funkel-Zeichen in der Liste „geschätzt“.
- **Status: erfüllt.** Heute (nur „ca. … kcal gegessen“), Blatt „Eintragen“, Foto-Ergebnis und bei neuer Oberfläche auch das Mahlzeit-Detail (ein „ca.“ am Schätzwert; Eiweiß, Felder, Teller und Bestandteile nur gerundet, `Sources/Views/DiaryView.swift` `MealDetailView`). Tests: `Tests/NewSurfaceWordingTests.swift`; in Stufe 2 je Bildschirm-Zustand zusätzlich `Tests/Z2Da0028ApproxRuleTests.swift` (DA-0028; die Spanne im Foto-Ergebnis `Z2PhotoRange.swift:21` und das Herkunfts-Etikett bringen kein zweites „ca.“). Der Hinweis auf Heute sagt bewusst „ungefähr“ statt „ca.“, damit „ca.“ nur einmal dasteht (Test `testTodayNoteSaysApproximate`). Seit D22/D24 gibt es auf Heute eine dritte Wisch-Karte „Wasser“ (Anzeige in ml und Gläsern, Knöpfe „+250 ml“, „+500 ml“, „+750 ml“ und Minus; `Sources/Views/NewTodayPages.swift:82` `waterPage`). Sie erscheint seit D189 nur, wenn der Schutz Wasser zeigt und „Wasser erfassen“ (`EverydaySettings.waterOn`, ab Werk aus) eingeschaltet ist (`NewWaterAmounts.showsCard`, `NewTodayPages.swift:144`); die Knöpfe stehen für 1, 2 und 3 Gläser und zeigen genau die gebuchte Menge (Glasgröße mal Gläser, bei 250 ml also „+250/+500/+750 ml“). Tests: `Tests/NewTodayMicrosTests.swift`. Die Wasser-Karte hat kein „ca.“.

### P4 Suche liefert fast nichts, nur Englisches
- **Das muss zu sehen sein:** Foto-Knopf → „Suchen“ → „Rotkohl“ eintippen.
- **Erfüllt, wenn:** Deutsche Treffer für Grundlebensmittel (Rotkohl, Käse, Skyr) in sinnvoller Reihenfolge, keine englischen Treffer; wenn nichts da ist, steht „nichts gefunden“.
- **Status: teilweise.** „Suchen“ öffnet das neue Blatt `Sources/Views/NewSearchSheet.swift:9` mit „nichts gefunden“ und Grundlebensmitteln vor Open Food Facts. Seit GP-0044 nutzt die neue Suche die Grundlebensmittel-Liste wirklich (`Sources/NewSearchLogic.swift:82` `basicSearch`, Aufruf `NewSearchSheet.swift:73`, `P2BasicFoods.swift:75`): Milch, Brot, Apfel, Reis, Ei, Butter, Kartoffel, Banane, Joghurt und Hähnchenbrust landen auf Platz 1 (Tests `Z2SucheGrundlebensmittelTests`, `Z2SucheAlltagsbegriffeTests`). Die deutsche Datenbank (BLS, `Sources/GermanFoodSearch.swift`) ist fertig, die Daten liegen aber erst nach der Anfrage beim Max Rubner-Institut in der App (D20, `AUFGABEN.md:103`). Umlaut-Schreibweisen (ae/oe/ue/ss) und Mehrzahl: PR offen (#130). Stufe 2 ergänzt je Treffer ein Herkunfts-Etikett (`Z2SearchOrigin.swift:5`, `NewSearchSheet.swift:532`, GP-0023; ab Werk aus, siehe Befund).

### P5 Wege zum Eintragen unklar (5 Reiter, „Zahlen“)
- **Das muss zu sehen sein:** Auf den runden Foto-Knopf tippen. Es öffnet das Blatt „Eintragen“.
- **Erfüllt, wenn:** Sechs große Zeilen in dieser Reihenfolge: Foto, Strichcode, Suchen, Gespeichert, Training, Gewicht, jede mit einem kurzen Satz. Kein Reiter „Zahlen“, kein Reiter „Bibliothek“. (Früher stand hier „genau fünf“; „Gespeichert“ kam mit D78 dazu.)
- **Status: erfüllt (mit sechs Kacheln).** Die sechs Wege stehen in `Sources/NewEntryChoice.swift:6` (`case photo, barcode, search, saved, training, weight`), Anzeige in `Sources/Views/NewEntrySheet.swift:26` (`ForEach(choices)`). „Training“ und „Gewicht“ fehlen je nach Schutz (`NewEntryChoice.visible`, `NewEntryChoice.swift:56`); dann sind es weniger als sechs. „Gespeichert“ („Gemerkte Mahlzeiten und Lebensmittel“, `np45.choice.saved`) öffnet bei neuer Oberfläche das Suchen-Blatt gleich im Reiter „Gespeichert“, „Suchen“ im Reiter „Alle“ (`NewEntrySheet.swift:30-32`, `NewEntryChoice.swift:28`). Der UI-Test erwartet ebenfalls sechs Wege (`UITests/NewSurfaceTourUITests.swift:18`). Stufe 2 benennt die sechs Wege als Tätigkeit: Foto machen, Strichcode scannen, Suchen, Gemerkte wählen, Training eintragen, Gewicht eintragen; Reihenfolge fest (`Design/Stage2Wording.swift:7`, `UITests/NewSurfaceTourUITests.swift:20`, GP-0025; ab Werk aus, siehe Befund).

### P6 Favoriten, Meine Gerichte, Bibliothek, Verwalten: doppelt und verwirrend
- **Das muss zu sehen sein:** Foto-Knopf → „Suchen“: oben das Suchfeld, darunter bei leerem Feld eine Auswahl mit vier Reitern „Alle“, „Mahlzeiten“, „Lebensmittel“, „Gespeichert“.
- **Erfüllt, wenn:** Eine Suche mit klaren Reitern statt der alten Unterreiter Favoriten / Lebensmittel / Meine Gerichte, keine Karte „Verwalten“. Reiter „Alle“ zeigt „Gespeichert“ und „Zuletzt“. (Früher stand hier „keine Unterreiter“; die Reiter kamen mit D25 wieder, siehe `docs/abstimmung/gegenlesen-z1-2026-12-06.md`. Ob Reiter so gewollt sind, entscheidest du.)
- **Status: erfüllt (mit Reitern).** Segmentierte Auswahl `Picker` in `Sources/Views/NewSearchSheet.swift:119-122`, nur bei leerem Feld (`NewSearchLogic.isTyping`, `Sources/NewSearchLogic.swift:39`); Reiter `NewSearchTab` (`NewSearchSheet.swift:705`: `all`, `dishes`, `foods`, `saved`; Beschriftung `ns.search.tab.*`, in Stufe 2 „Gemerkt“ über `Stage2Wording.key`, `:120`). „Alle“ = `idleContent` (`:210`, „Gespeichert“ und „Zuletzt“ nach `NewSearchLogic.idleSections`, `Sources/NewSearchLogic.swift:109`), „Mahlzeiten“ = `dishesContent` (`:246`), „Lebensmittel“ = `foodsContent` (`:267`), „Gespeichert“ = `savedContent` (`:284`, mit leerem Zustand und „Rückgängig“, `:325`). Beim Tippen verschwinden die Reiter und es erscheinen Treffer (`typingContent`, `:414`). Keine Karte „Verwalten“. Merken über das Lesezeichen im Mahlzeit-Detail. Tests `NewSearchLogicTests`.

### P7 Gericht anlegen ist zu kompliziert
- **Das muss zu sehen sein:** Ein Gericht aufnehmen, ohne Zutaten einzugeben. Und: Foto-Knopf → „Suchen“ → Reiter „Mahlzeiten“.
- **Erfüllt, wenn:** Teller oder Fertiggericht fotografieren und „das habe ich gegessen“ bestätigen genügt. Ein Gericht aus Zutaten selbst anlegen ist zusätzlich möglich, aber nur als eigener Weg in der Suche, nicht als Pflicht.
- **Status: erfüllt.** Teller fotografieren, eintragen, dann merken: Lesezeichen oben im Mahlzeit-Detail oder auf „Heute“ den Eintrag nach rechts wischen („Merken“, `Sources/Views/NewTodayView.swift`). Das Gericht steht danach beim Suchen unter „Gespeichert“ und ist mit einem Tipp wieder eingetragen. Zusätzlich gibt es in der neuen Suche, Reiter „Mahlzeiten“, die Zeile „Mahlzeit erstellen“ (Text `ns.search.createDish`; `Sources/Views/NewSearchSheet.swift:247`), die den Editor `OwnDishEditor` öffnet (`NewSearchSheet.swift:136`, Editor in `Sources/Views/OwnDishViews.swift:27`); ohne eigene Mahlzeiten steht dort der Hinweis `ns.search.dishes.empty`, sonst die Liste der eigenen Mahlzeiten mit Tipp zum Eintragen. Im Reiter „Lebensmittel“ steht entsprechend „Lebensmittel anlegen“ (`:268`). Stufe 2 zeigt „Eigene Mahlzeit“ und „Eigenes Lebensmittel“ als Formulare mit Karten, Zahlenfeldern mit Einheit und Hauptknopf „Speichern“ unten (`OwnFormRules.swift:8`, `OwnDishViews.swift:271`, `OwnFoodViews.swift:394-398`, GP-0047; das alte Formular bleibt für Stufe 1; Optik noch nicht gesehen). Dieser Weg verlangt Zutaten und ist damit der aufwendigere; der Foto-Weg bleibt der einfache.

### P8 „Teller“-Schalter unklar
- **Das muss zu sehen sein:** Unten im Eintragen-Blatt beim Suchen.
- **Erfüllt, wenn:** Kein Schalter „Teller – Erst sammeln, Mengen prüfen …“ mehr.
- **Status: erfüllt.** Das neue Suchen-Blatt hat keine Teller-Leiste; der Schalter steht nur noch im alten Blatt `QuickAddView` (alte Oberfläche).

### P9 Texte setzen „Zunehmen“ voraus („noch 2.000 kcal bis zum Ziel“, Shake-Vorschlag)
- **Das muss zu sehen sein:** Heute mit dem Ziel „Halten“ oder „Körperumbau“ (Fragebogen neu durchlaufen).
- **Erfüllt, wenn:** Unter der großen Zahl steht „kcal übrig“, nicht „noch bis zum Ziel“. Kein Shake-Vorschlag, kein „Tipp für mehr“, kein „Teller aufwerten“.
- **Status: erfüllt** für die drei Ziele der neuen Oberfläche (Aufbauen, Halten, Körperumbau): `Sources/NewSurfaceWording.swift` (`showsFillUpIdeas`, `leftKey`), Tests `NewSurfaceWordingTests`. **Lücke:** Ein Ziel „Abnehmen“ gibt es im neuen Fragebogen nicht (`Sources/NewQuestionnaire.swift`). Das ist bewusst so: Abnehmen und Definieren bleiben nach deinem Beschluss aus, bis eine Fachprüfung vorliegt (`LoseRules.released = false`, `GoalModes.swift:111`). Dein Wunsch in P17 nennt „abnehmen, zunehmen, halten“; das kommt nach der Fachprüfung.

### P10 Scannen: Strichcode und Foto vermischt, „da kommt gar nichts“; Mahlzeit fotografieren ist gut
- **Das muss zu sehen sein:** Foto-Knopf → „Foto“: Kamera „Essen fotografieren“. Foto-Knopf → „Strichcode“: Kamera mit Strichcode.
- **Erfüllt, wenn:** Foto und Strichcode sind getrennte Wege mit je einem Tipp. Nach dem Schließen springt nichts auf einen fremden Reiter, das Ergebnis landet in „Heute eingetragen“.
- **Status: teilweise.** Foto: eigener Weg (`RootView.performEntryChoice` → `openScan`). Strichcode: eigener, neuer Ablauf mit Ergebnis-Karte (`Sources/Views/NewBarcodeFlowView.swift:9`, Paket P11). Stufe 2 zeigt dort „Je 100 g“ neben „Deine Menge“ und bei bekanntem Produkt „Wie letztes Mal: N g“ als ersten Knopf (`:340`, `:388`, `NewBarcodeLogic.swift:84`, GP-0036). Etikett lesen und Beschreiben statt Fotografieren gibt es nur noch im alten Blatt. Das Zurückspringen auf „Suchen“ gilt dort weiter.

### P11 Schritte und Bewegung: Cal AI besser, Benutzerführung besser
- **Das muss zu sehen sein:** Foto-Knopf → „Training“ und „Gewicht“.
- **Erfüllt, wenn:** Bewegung und Gewicht sind je ein kurzes Blatt, ohne die Seite „Bewegung und Gewohnheiten“.
- **Status: teilweise.** Kurze Blätter vorhanden: `Sources/Views/NewQuickSheets.swift:7` (`NewTrainingSheet`), `:270` (`NewWeightSheet`). Stufe 2 bringt dem Training-Blatt eine Ergebniszeile („Etwa N kcal, dein Tagesziel bleibt gleich“), drei große Knöpfe für die häufigsten Arten und eine Dauer-Schnellwahl 15/30/45/60/90 (`Stage2Training.swift:9`, `NewQuickSheets.swift:29`, `:133-145`, `:236`, GP-0035). Eine Schritte-Seite gibt es in der neuen Oberfläche nicht; Schritte kommen nur über Apple Health (Profil → Apple Health). Ob das genügt, entscheidest du.

### P12 Wasser, Trinkziel, Schrittziel nicht durchdacht
- **Das muss zu sehen sein:** Reiter „Fortschritt“ und Reiter „Profil“.
- **Erfüllt, wenn:** Nirgends ein Schalter „Wasser erfassen“, kein Trinkziel, kein Schrittziel.
- **Status: erfüllt.** `Sources/Views/NewProgressView.swift` und `Sources/Views/NewProfileView.swift` enthalten sie nicht; die alte Seite bleibt im Code für Fassung 1 (abgeschaltet, nicht gelöscht).

### P13 Fortschritt: zu viel, zu verwirrend
- **Das muss zu sehen sein:** Reiter „Fortschritt“.
- **Erfüllt, wenn:** Eine kurze Seite: Gewicht mit Kurve (Zeitraum 1 M / 3 M / 6 M / Alles), Kalorien der Woche, Serie. Keine „Weiteren Auswertungen“, kein „Wochen-Abgleich“ mit „Tag 6 von 11“ ohne Erklärung.
- **Status: erfüllt.** `Sources/Views/NewProgressView.swift:11`, `Sources/NewProgressSummary.swift`. Der Wochen-Vorschlag erscheint nur, wenn heute einer vorliegt (`NewProgressView.swift:77`, `WeeklyCheckCard` in `ProgressAreas.swift:527`; der Vorschlag selbst nur mit Premium, GP-0029). Er trägt noch den alten Namen; ob er klar genug ist, zeigt der Gerätetest.
- Stufe 2 ergänzt: Gewichtskurve mit geglättetem Wochenwert, hellem Band und Richtungssatz ohne Versprechen (`WeightWeekCurve.swift:20`, `NewProgressView.swift:176`, `:207-210`, GP-0037); „Tage mit Einträgen: 5 von 7“ statt Serie, nie im Schutzfall (`DaysWithEntries.swift:21`, `NewProgressView.swift:65-67`, `:505`, GP-0021; ab Werk aus, siehe Befund; die Serie `:529` bleibt für Stufe 1); **Wochenrückblick** am Sonntag/Montag mit Ø kcal, Tagen mit Einträgen, Gewichtsänderung und einem Satz, keine Mitteilung, im Schutzfall nur der Satz (`WeekReview.swift:20`, `:39`, `:59`, `NewProgressView.swift:72-76`, GP-0040).

### P14 Eigenes Aussehen, nicht wie Cal AI (Symbole, Icons)
- **Das muss zu sehen sein:** Alle drei Reiter, Symbole in Listen und Knöpfen.
- **Erfüllt, wenn:** Eigene Farben, Knopfformen und Symbole, erkennbar anders als Cal AI.
- **Status: teilweise.** Stufe 1 ist absichtlich nah an Cal AI (`SurfaceStyle.swift:120`). Stufe 2 ist gebaut (`SurfaceStyle.swift:148`): eigene Nährwert-Farben, Papier-Grund und Tiefgrün-Hauptknopf, Anthrazit im dunklen Design, abgerundet-eckige Formen mit Rand statt Schatten, gerundete Zahlenschrift (`:172`), Kontrast-Grau (GP-0016, GP-0020, GP-0031, GP-0032). Das Blindurteil vom 6.12. sah 12 von 14 Bildpaaren besser, 2 gleich, keins schlechter (`AUFGABEN.md:296`, D193). In der TestFlight-Fassung gilt Stufe 2 ab Werk (D202). Offen: Die Profil-Symbole und -Gruppen (`NewProfileView.swift:90`, `:186`) sind laut Quelltext ab Werk noch aus (Befund), das zweite Blindurteil (D214, GP-0043) lief noch nicht, und ob die Symbole für dich „eigen genug“ sind, entscheidest du.

### P15 Plan / Tageziele: unklar, 35 Nährstoffzeilen, „Kein Richtwert“
- **Das muss zu sehen sein:** Reiter „Profil“ → „Meine Ziele“.
- **Erfüllt, wenn:** Kurze Liste: Ziel und Tempo, Tagesziele. Keine „Trainingstage“, „Phase und Sperre“, „Feineinstellungen“. Auf der Tagesziel-Seite nur Kalorien, Eiweiß, Fett, Kohlenhydrate, nicht 35 Zeilen.
- **Status: erfüllt.** Schlankes Profil (`Sources/Views/NewProfileView.swift`). Die Seite „Tagesziele“ zeigt bei neuer Oberfläche nur vier Zeilen Kalorien, Eiweiß, Kohlenhydrate, Fett (`Sources/Views/NewNutritionGoalsSection.swift`, Rechnung `Sources/NutritionGoalEdit.swift`, Tests `NutritionGoalEditTests`); die Nährstoffliste liegt eine Seite tiefer.

### P16 Zunehm-Reste („Aufbau · Woche 1“, „Muskeln aufbauen“, Zuschläge, Shakes)
- **Das muss zu sehen sein:** Heute, Foto-Ergebnis, Plan nach dem Fragebogen, jeweils mit Ziel Halten.
- **Erfüllt, wenn:** Kein Wort aus dem Aufbau-Bereich, solange das Ziel nicht Aufbauen ist.
- **Status: erfüllt.** Heute, Foto-Ergebnis und Plan-Quelle sind je nach Ziel getrennt (`NewSurfaceWording`). „Ziel und Tempo“ zeigt beim Halten und Körperumbau kein Zielgewicht und kein Tempo mehr, sondern einen Satz mit Verweis auf „Tagesziele“ (`NewSurfaceWording.showsGoalAndPace`, Test `testGoalAndPaceOnlyWhenBuilding`). Das Ziel „Aufbauen“ behält seine Texte bewusst. Das Wort „GainPlate“ im App-Namen bleibt. Der neue Plan-Satz oben auf „Dein Plan ist fertig“ (Stufe 2) beschreibt nur das Ziel und verspricht kein Ergebnis; im Schutzfall steht nur das Tagesziel (`Z2PlanSentence.swift:21`, `:47`, `Views/PlanRevealView.swift:108`, GP-0038, Test `Z2PlanSentenceTests`).

### P17 Kernablauf: Ziele festlegen, Strichcode oder KI-Foto, in den Plan eintragen, Bilanz sehen
- **Das muss zu sehen sein:** Frisch starten: kurzer Fragebogen (eine Frage je Seite) → Plan → Heute → Foto-Knopf → Foto oder Strichcode → Eintrag erscheint in „Heute eingetragen“, die Zahl „übrig“ sinkt.
- **Erfüllt, wenn:** Das gelingt ohne Umweg und mit wenigen Tipps. Heute zeigt Ziel und Rest auf einen Blick.
- **Status: teilweise.** Fragebogen (`Sources/NewQuestionnaire.swift`), Plan, Foto, Strichcode und Heute-Bilanz hängen zusammen. Es fehlt (Beleg im Code): Ziel „Abnehmen“ im neuen Fragebogen (bewusst aus bis zur Fachprüfung), der Verbrauch (Fortschritt › Geschätzter Verbrauch) als eigene Anzeige neben der Tagesbilanz, und ein Lauf auf dem iPhone als Beleg.

## Zusammenfassung

| Status | Anzahl | Punkte |
|---|---|---|
| erfüllt | 12 | P1, P2, P3, P5, P6, P7, P8, P9, P12, P13, P15, P16 |
| teilweise | 5 | P4, P10, P11, P14, P17 |
| offen | 0 | – |

Größte Hebel jetzt: BLS-Daten (P4, braucht Niels' Ja zur Anfrage), der Gerätetest (P17) und der Schalter-Befund unten (P14).

## Stufe 2: Was seit der ersten Fassung dieser Liste dazugekommen ist

Alle Punkte sind in `rszyxa` übernommen. Jeder hängt an Stufe 2; Stufe 1 bleibt, wenn der Schalter aus ist. Die Spalte „ab Werk“ sagt, ob die Funktion in der TestFlight-Fassung ohne gesetzten Schalter wirkt (Quelltext, kein Lauf).

| Funktion | Paket | Code-Stelle | ab Werk |
|---|---|---|---|
| Wochenleiste Montag zuerst, Mo–So, Punkt, gerundete Zahlen | GP-0020 | `NewTodaySummary.swift:75-99`, `Views/NewTodayView.swift:263-310` | ja |
| „Tage mit Einträgen: 5 von 7“ | GP-0021 | `DaysWithEntries.swift:21`, `Views/NewProgressView.swift:65`, `:505` | **nein** |
| Spanne und Herkunft im Foto-Ergebnis | GP-0022 | `Z2PhotoRange.swift:9`, `:21`, `Views/MealResultView.swift:582` | **nein** |
| Herkunfts-Etikett je Suchtreffer | GP-0023 | `Z2SearchOrigin.swift:37`, `Views/NewSearchSheet.swift:532` | **nein** |
| Eine Rückgängig-Leiste, 8 Sekunden | GP-0024 | `UndoBar.swift:17`, `:55-56` | **nein** |
| Tätigkeitswörter, „Merken/Gemerkt“ | GP-0025 | `Design/Stage2Wording.swift:20`, `:23` | **nein** |
| Profil in Gruppen, Datenkarte | GP-0026, GP-0028 | `Views/NewProfileView.swift:116-138`, `:186`, `:276` | **nein** |
| Foto-Ergebnis lesbar (Kontrast, Karte nicht verdeckt) | GP-0031 | `Z2PhotoContrast.swift:6`, `Views/MealResultView.swift:204`, `:565-575` | ja |
| Fett-Ring deutlicher | GP-0032 | `Design/SurfaceStyle.swift:89-91`, `:163`, `Views/NewTodayView.swift:557` | ja |
| „Heute eingetragen“ nach Tageszeit | GP-0034 | `TodayTimeGroups.swift:48`, `Views/NewTodayView.swift:151-154` | ja |
| Training-Blatt: Ergebniszeile, große Knöpfe, Dauer-Schnellwahl | GP-0035 | `Stage2Training.swift:9`, `Views/NewQuickSheets.swift:29`, `:133-145` | ja |
| Strichcode: je 100 g, „Wie letztes Mal“ | GP-0036 | `Views/NewBarcodeFlowView.swift:340`, `:388`, `NewBarcodeLogic.swift:84` | ja |
| Gewichtskurve: Wochenwert, Band, Satz | GP-0037 | `WeightWeekCurve.swift:20`, `Views/NewProgressView.swift:207` | ja |
| Plan-Satz auf „Dein Plan ist fertig“ | GP-0038 | `Z2PlanSentence.swift:47`, `Views/PlanRevealView.swift:108` | ja |
| Eine Karte „Mehr Nährwerte“ (Startargument) | GP-0039 | `Z2TodayOneCard.swift:13`, `Views/NewTodayPages.swift:23` | bewusst aus |
| Wochenrückblick | GP-0040 | `WeekReview.swift:59`, `Views/NewProgressView.swift:72-76` | ja |
| „Funktion vorschlagen“ (Mail-App, nur Betreff) | GP-0041 | `FeatureSuggestion.swift:8`, `Views/HelpCenterView.swift:161` | ausgeblendet, solange die Adresse leer ist |
| Grundlebensmittel in der neuen Suche | GP-0044 | `NewSearchLogic.swift:82`, `Views/NewSearchSheet.swift:73` | ja (auch Stufe 1) |
| Eintrag-Detail: Ändern und Löschen mit der einen Leiste | GP-0046 | `Z2EntryDetail.swift:18`, `Views/DiaryView.swift:1183-1228` | nein (hängt an der Leiste) |
| Eigene Mahlzeit, Eigenes Lebensmittel als Formulare | GP-0047 | `OwnFormRules.swift:8`, `Views/OwnDishViews.swift:271`, `Views/OwnFoodViews.swift:394` | ja |
| Antworten: Häufige Fragen in der Hilfe | GP-0048 | `HelpFAQ.swift:6`, `Views/HelpCenterView.swift:38` | ja |
| Tagesübersicht mit Haken | GP-0050 | `NewDayStatus.swift:16`, `Views/NewDaySheet.swift:78` | ja |
| „ca.“ höchstens einmal je Bildschirm (Test) | DA-0028 | `Tests/Z2Da0028ApproxRuleTests.swift` | nur Test |

Nicht beschrieben, weil nicht übernommen: GP-0043 (zweites Blindurteil, offen), GP-0045 Mengen-Blatt (PR offen, #120), GP-0049 Weitere Nährwerte als Ringe (PR offen, #119), GP-0051 Teller statt Ring (PR offen, #123), GP-0052 (offen).

### Befund: Schalter ohne Ab-Werk-Wert (echte Lücke)

Sechs Stufe-2-Zusätze lesen `bool(forKey: "surfaceStage2")` statt `SurfaceStyle.current(defaults:)`: `UndoBar.swift:56`, `Z2PhotoRange.swift:9`, `Design/Stage2Wording.swift:20`, `Z2SearchOrigin.swift:37-38`, `Views/NewProgressView.swift:65`, `Views/NewProfileView.swift:186`. Ohne gespeicherten Schalter (TestFlight ab Werk) liefert das `false`; das Aussehen ist Stufe 2, diese sechs Zusätze verhalten sich wie Stufe 1. Kein Stufe-1-Verhalten geht verloren. Einzelheiten und Vorschlag: `docs/stufe2-funktionsgleichstand.md`, Befunde, Nr. 1.

## UI-Rundgang

`Apps/GainPlate/project.yml` hat ein UI-Test-Ziel `GainPlateUITests` (Typ `bundle.ui-testing`, `project.yml:215`) mit eigenem Schema (`:241-248`). Die CI baut und testet nur das Schema `GainPlate` (`.github/workflows/ci.yml:116`), die UI-Tests laufen also nur von Hand. Die Testdatei `Apps/GainPlate/UITests/NewSurfaceTourUITests.swift` startet mit `-newSurface YES -seedDemo YES -shotStage 2` auf Deutsch und prüft die Reiter Heute, Fortschritt und Profil, das Blatt „Eintragen“ mit sechs Wegen (Stufe 1: `:18`; Stufe 2 mit `-surfaceStage2 YES`: `:20`, `:35`, `:90`) und Profil → „Meine Angaben“. Fünf weitere Schritte (Kamera `:112`, Strichcode-Nummer `:116`, deutsche Suche `:120`, Test-Schalter `:124`, Gewicht `:128`) sind `XCTSkip` und warten auf Kennungen bzw. Testwege. Eine Prüfung mit leerem Schalter (Ab-Werk-Verhalten, siehe Befund oben) gibt es nicht.
