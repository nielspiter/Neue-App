# GainPlate: Abgleich Soll-Video „Mein Film 7“ gegen den Code

Grundlage: `docs/auftraege/gainplate-soll-video-2026-12-09.md` auf `cznay1` (alle Abschnitte bis Nachtrag 10.12., 06:50 UTC).
Verglichene Stände (nur gelesen, nichts ausgecheckt):

- **700d324a**: TestFlight-Baunummer 137 (= `origin/claude/project-thread-rszyxa`).
- **gp-0334-vorschau**: `origin/claude/gp-0334-vorschau`, Kopf 45597f0e8 (GP-0334 bis GP-0340b).
- **gp-0341-zunehmen**: `origin/claude/gp-0341-zunehmen`, Kopf 788851d82. Inhalt = gp-0334-vorschau plus GP-0341 (Diff zwischen beiden: nur 7 Dateien, alles GP-0341). Die Commit-Kennungen weichen ab, weil neu aufgesetzt wurde.

Vorab, gilt für die ganze Tabelle:

- „Ab Werk“ heißt hier: **TestFlight-Fassung**. Die neue Oberfläche und Stufe 2 sind nur in TestFlight an (`NewSurface.testDefault` per Beleg „sandboxReceipt“, `NewSurface.released = false` in `Sources/NewSurface.swift`). In einer App-Store-Fassung sähe man heute die alte Oberfläche.
- Die Seite „Vorschau“ (`Sources/Views/Z2PreviewPage.swift`) gibt es nur in TestFlight und nur, solange `TestFeatures.inThisBuild = true` ist (`Sources/TestFeatures.swift`).
- Beide Vorschau-Zweige bestehen nur aus `[skip ci]`-Commits. **Nichts davon ist auf einem Mac übersetzt oder getestet.** Der Mac-Lauf wurde von der Rechteprüfung abgelehnt, die Entscheidung liegt beim Inhaber.
- Alle Sollbereich-Teile hängen an einem Hauptschalter: `gp.targetRangeOn` (`Sources/Z2TargetRange.swift:196`), ab Werk AUS. Ist er an, ersetzt die Sollbereich-Karte die Bilanz-Formen A bis F.

## Tabelle

| Nr | Soll-Punkt (kurz) | Zustand | 700d324a | gp-0334-vorschau | gp-0341-zunehmen |
|---|---|---|---|---|---|
| 1 | Kopfzeile: GainPlate-Zeichen **rechts** oben, anders als Cal AI (dort links) | teilweise – es fehlt: Zeichen rechts. Im Code steht `Z2HeaderMark()` in `topBar` **links**, daneben das Kalender-Symbol, rechts die Serie (`Views/NewTodayView.swift`, `topBar`). Der Kommentar in `Views/Z2HeaderMark.swift` sagt noch „rechts oben“. Das galt für den alten Kopf (GP-0293), der in Stufe 2 nicht mehr erscheint, weil `Z2TodayHead.isOn` gleich `Z2Balance.isOn` ist. Im Platz-1-Entwurf (`gpaus.py`, `head_open`) steht das Zeichen rechts. Kein Schalter dafür. | Zeichen links | unverändert | unverändert |
| 1a | Wortmarke bleibt vorläufig, endgültiges Logo und Name später (Teil 1) | wartet auf Entscheidung des Inhabers (Logo, Name) | Platzhalter (Symbol `circle.hexagongrid.fill` + App-Name) | gleich | gleich |
| 1b | Wochenleiste mit 7 Tagen ganz oben, zum Wählen des Tages (Teil 1) | teilweise – die Woche steht direkt unter der Zeile mit Wortmarke (`topBar`, dann `calendarRow`, dann `dayLine`). Der Strang hat das selbst als Abweichung von Platz 1 gemeldet, umgebaut ist es nicht. | ab Werk so | gleich | gleich |
| 2a | Kalender klappt an Ort und Stelle auf, Monat mit Dreiecken (Teil 1) | erfüllt ab Werk (`Z2CalendarZoom.toggled` Woche ↔ Monat, `Z2CalendarPanel(inline:)` in `calendarRow`) | ja | ja | ja |
| 2b | Kein Extra-Fenster, Tag direkt in der aufgeklappten Ansicht wählen | erfüllt ab Werk (Auswahl im Panel setzt `selectedDay`) | ja | ja | ja |
| 2c | Umschalter Woche \| Monat \| Jahr | durch Teil 1 ersetzt: Kalender-Symbol klappt Woche ↔ Monat, das Jahr nur über die Monats-Überschrift (`Z2CalendarZoom.headerTapped`) | so gebaut | gleich | gleich |
| 2d | Jahresansicht lesbar, wie iPhone (12 Monate), Tage mit Einträgen markiert; sonst weglassen | erfüllt in Vorschau (Schalter `gp.calendarYear`, `Sources/Z2CalendarZoom.swift:92`, ab Werk AUS); wartet auf Entscheidung des Inhabers (Jahr ja/nein) | Vorschau „Jahresansicht“ | gleich | gleich |
| 2e | Wochenleiste eigen statt Cal-AI-Ringe (Kalender Platz 4 „Kapseln“, Paket 7) | erfüllt in Vorschau | nur `gp.preview.weekBars` (Balken an/aus) | Auswahl Bisher / Balken / Kapseln über `gp.preview.weekStyle` (`Sources/Z2PreviewFlags.swift`, `WeekStyle`; `weekCapsule` in `NewTodayView.swift`); alter Schalter zählt als „Balken“ | gleich |
| 3A | Heute als Bilanz, Form A „Alles auf einen Blick“ (Soll, zugeführt mit Makros, verbraucht mit Schritten und Aktivitäten, Abstand farbig mit Wort) | erfüllt ab Werk (`gp.balanceVariant`, ohne Wert = `a`, `Sources/Z2Balance.swift`), solange `gp.targetRangeOn` aus ist | ja | ja | ja |
| 3B/C | Formen B „Zwei Seiten“, C „Waage“ (dazu D, E, F aus der Auswahl) | erfüllt in Vorschau (`gp.balanceVariant` = b … f). Wirkt nur ohne Sollbereich (Hinweis im Fuß der Vorschau-Seite ab gp-0334) | Auswahl A–F | gleich, plus Fußtext `gp337.balance.footer` | gleich |
| 3c | Wasser ausblenden, Ballaststoffe, Zucker, Natrium per Schalter ausblenden | erfüllt ab Werk (`gp.balanceHidesExtras`, ohne Wert = an; Wasser zusätzlich `EverydaySettings.waterOn = false`, `Sources/Everyday.swift:22`). Nichts gelöscht. | ja | ja | ja |
| 3d | Mahlzeiten-Liste „heute eingetragen“ bleibt, je Mahlzeit Bild und Name | erfüllt ab Werk | ja | ja | ja |
| 3e | „Mahlzeit eintragen“ auf Heute zusätzlich zum Foto-Knopf (08:18) | erfüllt ab Werk (Knopf `gp294.add` in `NewTodayView.swift`) | ja | ja | ja |
| 3f | Feld 1: Kalorien gegen **Sollbereich**, Lage sichtbar (darin, darunter, darüber, weit außerhalb), Defizit/Überschuss gerechnet (Teil 1/2) | erfüllt in Vorschau (`gp.targetRangeOn`, `Z2RangeCard`); wartet auf Entscheidung des Inhabers (Punkt A, siehe E7) | Vorschau „Sollbereich zeigen“ | gleich | gleich |
| 3g | Feld 2: Nährwerte getrennt, nur Info, ohne Wertung, Balken | erfüllt in Vorschau (`Z2MacroInfoCard`, nur mit `gp.targetRangeOn`). Ohne Sollbereich stehen die Makros in der Bilanz-Karte. | Vorschau | gleich | gleich |
| 3h | Platz 1 Startseite: Kapsel „Noch x kcal“, „Sollbereich ändern“, Serie neben dem Datum | erfüllt in Vorschau (`gp.preview.home`); braucht zusätzlich `gp.targetRangeOn` (Kapsel und Link hängen an `Z2RangeCard`) | Vorschau | gleich (Kapsel mit Punkt, GP-0336c) | gleich |
| 4a | Menüleiste: Foto-Knopf in der Mitte, keine „Gruppe“ | erfüllt ab Werk (`NewSurface.stage2Tabs` = Heute, Mahlzeiten, Fortschritt, Profil; Knopf mittig aus dem Kern) | ja | ja | ja |
| 4b | Mahlzeiten: Verbund „Passt noch in deinen Tag“ + „Zuletzt gegessen“ + „nach Tageszeit“ (Teil 2) | erfüllt ab Werk (`Views/Z2MealsTabView.swift`, Rest aus Tagesziel oder Sollbereich) | ja | ja | ja |
| 4c | Mahlzeiten-Formen aus der Auswahl (Platz 1 Balken je Mahlzeit, Platz 2 „Heute noch offen“, Platz 3 Reiter nach Tageszeit) | erfüllt in Vorschau; wartet auf Entscheidung des Inhabers (Verbund und Form) | `gp.preview.mealsVariant` = rank1 / rank2 | zusätzlich rank3 (Tageszeit-Reiter, bei größter Schrift Auswahlmenü, GP-0335b) | gleich |
| 4d | Beim Eintragen sofort kcal sichtbar, Rest wird kleiner | erfüllt ab Werk (Bestätigung mit `roomBefore` in `Z2MealsTabView`) | ja | ja | ja |
| 5a | Fortschritt mindestens: BMI, Energieverbrauch, Tageskalorien, Gewichtsveränderung, Gewichtsfortschritt (10:53) | erfüllt ab Werk (`Z2BmiScaleCard`, `energyCard`, `Z2KcalWeekCard`, `changesCard`, `Z2WeightJourneyCard`, `Z2EnergyBalanceCard` in `Views/NewProgressView.swift`) | ja | ja | ja |
| 5b | Andere Diagrammformen als Cal AI | teilweise – ab Werk BMI-Skala, Weg als Strecke, Tagesleisten. Weitere Formen nur in Vorschau: Gewichtsstrecke `gp.preview.weightStrip`, Energie-Leisten nur bei `gp.look` = `deepGreen`. Die Gewichtskurve selbst ist ab Werk unverändert. | Gewichtsstrecke | dazu „Fünf Messstreifen“ `gp.preview.measureStrips` (`Views/Z2MeasureStripsCard.swift`, `Sources/Z2MeasureStrips.swift`; ersetzt Wegkarte, Energiebilanz und BMI-Karte) | gleich |
| 5c | Ziel und Sollbereich im Fortschritt sichtbar (drin, Annäherung, drüber, drunter) | erfüllt in Vorschau (`gp.targetRangeOn`, `Z2GoalRangeSummaryCard`) | Vorschau | gleich | gleich |
| 5d | „Kalorien im Monat“ mit 8 Farbstufen dunkelgrün bis rot, dazu immer ein Zeichen | erfüllt in Vorschau (`gp.targetRangeOn`, `Z2MonthLevelsCard`); Stufengrenzen vorläufig (`Z2TargetRange.levelSteps` = 100/200/400/600/800), wartet auf Entscheidung des Inhabers | Vorschau | gleich | gleich |
| 5e | Zahlen-Dashboard am Ende („Nur Zahlen“) | teilweise – es fehlt: Anzeige ohne Sollbereich. `Z2AllNumbersCard` erscheint nur mit `gp.targetRangeOn`. | Vorschau | gleich | gleich |
| 6a | Profil: wesentliche Punkte behalten, Reihenfolge ändern, Namen leicht anders, keine Instagram/TikTok/Gruppe | erfüllt ab Werk (`Z2ProfileOrder`: Plan zuerst, 5 Zeilen umbenannt, `Views/NewProfileView.swift`). Instagram/TikTok gibt es nur auf der Teilen-Karte im Ergebnis, nicht im Profil. | ja | ja | ja |
| 6b | „Ziel und Tagesmengen“ heißt „Ziel und Sollbereich“ | erfüllt ab Werk (`gp296.row.goals`). Der Ziel-Bildschirm mit Bereich kommt aber nur mit `gp.targetRangeOn`. | ja | ja | ja |
| 6c | Varianten der Reihenfolge (5 gezeichnet) | erfüllt in Vorschau (`gp.preview.profileVariant` = rank1 … rank5, dazu `gp.profileFlat`); wartet auf Entscheidung des Inhabers | 5 Fassungen | gleich (GP-0337: im Schutzfall keine doppelten Gruppentitel) | gleich |
| 6d | Plan-Karte oben mit „Ziel neu berechnen“ | erfüllt in Vorschau (`gp.profilePlanCard` UND `gp.targetRangeOn`, `Views/Z2ProfilePlanCard.swift`) | Vorschau | gleich | gleich |
| 7a | Gesamtbild: eigene Akzentfarbe, Kartenform, Ecken, Abstände | erfüllt in Vorschau (`gp.look` = Bisher / `deepGreen` / `oatAndFir`, `Design/SurfaceStyle.swift`, `Z2Look`); ab Werk „Bisher“; wartet auf Entscheidung des Inhabers | Auswahl 3 Aussehen | gleich | gleich |
| 7b | Ringe teils durch Balken/Halbkreise ersetzen | teilweise – großer Kalorienring ab Werk durch die Bilanz ersetzt. Kleine Nährwert-Ringe und Wochenringe nur in Vorschau. | nur Wochenleiste `gp.preview.weekBars` | `gp.preview.fewerRings` (`Sources/Z2MicroRings.swift`: Nährwert-Ringe als Balken, Wochenleiste bei „Bisher“ als Balken) | gleich |
| 7c | Jeden Bildschirm prüfen: „Erkennt man sofort Cal AI?“ | teilweise – in Vorschau: eigener Ergebnis-Kopf für Foto, Suche, Strichcode, Tagebuch (`gp.preview.resultHead`, `Views/Z2ResultHead.swift`) und Eintragen-Blatt mit Foto-Hauptknopf (`gp.preview.entrySheet`, `Sources/Z2PlusSheet.swift`). Eine vollständige Prüfung aller Bildschirme ist im Code nicht belegt. Bezahlseite bleibt bewusst (08:14). | fehlt | beides in Vorschau | gleich |
| E1 | Schutz bleibt, Untergrenze hart, „zu wenig“ nicht einstellbar | erfüllt im Code, sichtbar nur mit `gp.targetRangeOn`: `hardLowerOffset` (höchstens 1.000 unter Bedarf, nie unter `KcalFloor`, im Schutzfall nie unter Bedarf), `KcalFloor` mit 1.200 (Frauen) / 1.500 (Männer) (`Sources/GoalModes.swift`), kein Abnehm-Bereich unter BMI 18,5 (`minBmiForLose`) | ja | ja | ja |
| E2 | Bewegung wird nur zusätzlich erfasst, ändert weder Bedarf noch Ziel (E10) | erfüllt ab Werk (`Z2Activity.addsToGoal = false`, `Sources/Z2Activity.swift:69`); mit Sollbereich auch kein Trainingstag-Zuschlag | ja | ja | ja |
| E3 | Zielwerte neu berechnen (Maske, rechnen, Ergebnis), empfohlener Standardbereich je Ziel | erfüllt in Vorschau (`Views/Z2RecalculateView.swift` in zwei Schritten, erreichbar über Plan-Karte und Ziel-Bildschirm, beides nur mit `gp.targetRangeOn`). Ab Werk nur „Fragen neu beantworten“. | Vorschau | gleich | gleich |
| E4 | Drei Ziele Pflicht: Zunehmen, Halten, Abnehmen | wartet auf Entscheidung des Inhabers (Freischaltung Abnehmen). `LoseRules.released = false` (`Sources/GoalModes.swift:111`), PR 222 zurückgehalten | Abnehmen gesperrt | gleich | gleich |
| E5 | Standardwerte: Halten ±200, Abnehmen −700 bis −400, Zunehmen +5 % bis +15 % | erfüllt im Code (`Z2TargetRange.presets`, ohne Wert gilt `.research`), wirkt nur mit `gp.targetRangeOn`. Vorbehalt: Quellen nur in Kurzfassungen gelesen | ja | ja | ja |
| E6 | Aktivitätsfaktoren nach DGE (1,4/1,6/1,8 + 0,3) | wartet auf Entscheidung des Inhabers. Im Code weiter 1,35/1,5/1,7/1,85 (`Sources/Plan.swift:175 ff.`) | alt | alt | alt |
| E7 | Punkt A: Tagesziel beim Zunehmen = Bedarf + 10 % | gebaut hinter `gp.targetRangeOn` (`Plan.swift:202`, `Z2TargetRange.planSurplus`); wartet auf Entscheidung des Inhabers. Davon hängt ab, ob der Sollbereich ab Werk an darf. | hinter Schalter | gleich | gleich |
| E8 | Ein einziges „Zunehmen“ statt Muskeln / Zunehmen / Beides bzw. Tempo | wartet auf Entscheidung des Inhabers; nur in gp-0341 als Vorschau. **Befund:** In TestFlight (Stufe 2) gibt es die Tempo-Frage mit drei Stufen ohnehin nicht. Sie ist durch die Tempo-Seite mit Schieber ersetzt (`Z2StartPace`, `Sources/Z2StartFlow.swift`, `Views/Z2StartViews.swift`). Diese Seite erscheint auch mit `singleGain`, weil `Z2StartPace.shows` nur `plan.goal.isGain` prüft. Der Fußtext `gp341.footer` („ohne die Frage nach dem Tempo“, „etwa 0,25 kg je Woche“) stimmt damit in TestFlight nicht ganz. Mit Sollbereich gilt außerdem +10 % statt +300 kcal. | fehlt | fehlt | Vorschau `gp.preview.singleGain` (`NewQuestionnaire.planAnswers`, `Z2PlanFacts.goalKey`, Test `Z2Gp0341SingleGainTests.swift`) |
| E9 | Laufender Tag nicht als „zu wenig“ werten (Vorschlag Zweitmeinung) | gebaut, nicht entschieden: `gp.rangeNeutralToday` ohne Wert = an, wirkt nur mit Sollbereich | ja | ja | ja |
| E10 | Erinnerung „Ziel neu berechnen“ bei mehr als 3 % Gewichtsänderung | gebaut, ab Werk aus (`gp.recalcReminder`), nicht entschieden, auch nicht in der Vorschau-Seite | aus | aus | aus |
| A | Abnahme: CI grün, Bildschirmfotos, TestFlight | 700d324a: Lauf 48447391452 und TestFlight 137 laut Auftragsdatei grün (von mir nicht nachgeprüft). gp-0334/0341: offen, nicht übersetzt (nur `[skip ci]`). Verschlüsselte Bildschirmfotos der Vorschau-Punkte im Code nicht nachweisbar. | in TestFlight 137 | ohne Mac-Lauf | ohne Mac-Lauf |

## Offen, nicht gebaut

- Zeichen **rechts** oben (Paket 1). Gebaut ist links, und der Kommentar in `Z2HeaderMark.swift` stimmt nicht mehr.
- Wochenleiste als oberste Zeile, also über der Wortmarke (Teil 1, vom Strang als Abweichung gemeldet).
- Zahlen-Dashboard ohne Sollbereich (`Z2AllNumbersCard` nur mit `gp.targetRangeOn`).
- Gewichtskurve in eigener Form ab Werk. Es gibt nur Strecke und Messstreifen in der Vorschau; die Fläche hängt am Aussehen „Tiefgrün“.
- Menüleisten-Formen Platz 2 bis 4 (schwebende Insel, Knopf mit Wort „Foto“, flache Leiste): nicht gebaut. Platz 1 ist gebaut.
- Belegte Prüfung „erkennt man Cal AI“ für jeden Bildschirm. Abgedeckt sind nur Ergebnis-Kopf und Eintragen-Blatt.
- Mac-Lauf (Übersetzen und Tests) für GP-0334 bis GP-0341.
- Vor dem Einreichen: gewählte Vorschau-Punkte als Werkswerte im Code festlegen und `TestFeatures.inThisBuild` auf aus stellen (`STORE.md`).

## Wartet auf Entscheidung des Inhabers

- Punkt A (Zunehmen = Bedarf + 10 %). Davon hängt ab, ob der Sollbereich ab Werk an darf (`gp.targetRangeOn`).
- Ein einziges „Zunehmen“ (`gp.preview.singleGain`, nur auf gp-0341). Vorher den Befund zur Tempo-Seite klären.
- Freischaltung Abnehmen (`LoseRules.released`).
- Aktivitätsfaktoren alt gegen DGE.
- Grenzen der 8 Farbstufen (`levelSteps`), laufender Tag neutral (`gp.rangeNeutralToday`), Erinnerung neu berechnen (`gp.recalcReminder`).
- Wahl je Bildschirm in der Vorschau: Aussehen (`gp.look`), Bilanz-Form (`gp.balanceVariant`), Startseite Platz 1 (`gp.preview.home`), Wochenleiste (`gp.preview.weekStyle`), Jahresansicht (`gp.calendarYear`), Mahlzeiten (`gp.preview.mealsVariant`), Profil (`gp.preview.profileVariant`, `gp.profileFlat`, `gp.profilePlanCard`), Fortschritt (`gp.preview.weightStrip`, `gp.preview.measureStrips`), weniger Ringe (`gp.preview.fewerRings`), Ergebnis-Kopf (`gp.preview.resultHead`), Eintragen-Blatt (`gp.preview.entrySheet`).
- Endgültiges Logo und App-Name.
- Mac-Lauf für die Vorschau-Zweige (von der Rechteprüfung abgelehnt, nicht umgangen).

Stand: 10.12.2026, geprüft am Code

> Nachtrag 10.12.2026 Nachmittag: siehe `teil4/soll-abgleich-nachtrag.md` (Stand nach Bündel 8 bis 11, Liste „hängt nur am Inhaber“).
