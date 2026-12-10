# Ablauf-Runde GainPlate (nur Code gelesen)

Stand: `origin/claude/gp-0341-zunehmen` (788851d82). Alle Pfade relativ zu `Apps/GainPlate/`, Zeilen auf diesem Stand.
Angenommene Schalter: Sollbereich AN, Aussehen „Hafer und Tanne“/„Tiefgrün“, Heute/Mahlzeiten/Profil Platz 1,
Gewichtsstrecke, dazu GP-0334…0341 an (Wochenleiste Kapseln/Balken, Mahlzeiten Platz 3, Messstreifen, weniger Ringe,
Ergebnis-Kopf, Eintragen-Blatt, ein Zunehmen). Nichts ist am Gerät geprüft. Was nur vom Aufbau her vermutet ist, steht als „(vermutet)“ da.

---

## Hoch

### H1 „Ziel neu berechnen“ legt einen echten Abnehm-Plan an, obwohl Abnehmen gesperrt ist
- **Weg/Seite:** Profil › Plan-Karte (oder Ziel-Seite) › „Ziel neu berechnen“ › Ziel „Abnehmen“ › Berechnen › Speichern.
- **Was passiert:** Die Auswahl bietet „Abnehmen“ an. Das Ergebnis sagt „Abnehmen ist hier gerade nicht möglich. GainPlate rechnet deshalb mit Halten.“ Der Sollbereich ist dann auch „Halten“. Gespeichert wird aber ein Plan mit `goal = .lose`: ein Tagesziel unter dem Bedarf, Phase „Abnehmen“. Betroffen sind alle mit einem BMI ab 20 ohne Schutzfall. Danach laufen auch die Abnehm-Regeln (`loseAutoAdjust`).
- **Warum:**
  - `Sources/Views/Z2RecalculateView.swift:92-96`: Die Auswahl hat immer „Abnehmen“. Auf der Ziel-Seite ist es dagegen gesperrt: `Sources/Views/Z2GoalRangeView.swift:24-27`.
  - `Sources/Z2Recalculate.swift:67-73`: Aus `.lose` wird der Wert `"lose"`.
  - `Sources/Z2Recalculate.swift:105-106` ruft `GainPlan.make` auf. `Sources/Plan.swift:150-155` prüft nur `LoseRules.allowed`. `Sources/GoalModes.swift:161-166` prüft die Freigabe `LoseRules.released = false` (`GoalModes.swift:111`) nicht.
  - `Sources/Z2Recalculate.swift:131-146` (`merged`) übernimmt Ziel, Phase und kcal, wenn sich das Ziel ändert.
  - Der Test `Tests/Z2Gp0302RecalculateTests.swift:80-88` prüft nur den Bereich, nicht `preview.plan?.goal`.
- **Vorschlag:** In `Z2Recalculate.questionnaireGoal` „Abnehmen“ zu Halten machen, wenn `!LoseRules.offered` gilt oder der Bereich nicht `.lose` ist. „Abnehmen“ in der Auswahl sperren wie auf der Ziel-Seite. Den Test um `XCTAssertNotEqual(preview.plan?.goal, .lose)` ergänzen.

### H2 Nach „Ziel neu berechnen“ zeigen Heute und Profil einen anderen Sollbereich als das Ergebnis
- **Weg/Seite:** Neues Gewicht im Formular eingeben, Speichern, zurück zu Profil oder Heute.
- **Was passiert:** Das Ergebnis rechnet mit dem eingegebenen Gewicht. Dieses Gewicht wird bewusst nicht als Wiegung gespeichert. Heute, Profil, Mahlzeiten und Fortschritt rechnen weiter mit der letzten Wiegung, ohne Wiegung mit dem alten Startgewicht. Bedarf, Sollbereich und Untergrenze weichen also sofort von dem ab, was gerade gespeichert wurde. Ist die Erinnerung an (`gp.recalcReminder`) und gibt es Wiegungen, kommt außerdem sofort „neu berechnen“, weil die alte Wiegung mit dem neuen Bezugsgewicht verglichen wird.
- **Warum:**
  - `Sources/Z2Recalculate.swift:112-114`: Die Vorschau nutzt `input.weightKg`.
  - `Sources/Z2Recalculate.swift:181-196`: Gespeichert wird keine Wiegung, nur `referenceKgKey` (Zeile 191).
  - `Sources/Z2TargetRange.swift:214-219`: `current(latestKg:)` nutzt die Wiegung, sonst `plan.startWeight`, und `merged` lässt das Startgewicht unverändert (`Z2Recalculate.swift:124`).
  - Aufrufer mit `weights.first?.kg`: `Views/NewTodayView.swift:282`, `Views/Z2ProfilePlanCard.swift:166`, `Views/Z2MealsTabView.swift:42`, `Views/NewProgressView.swift:400`.
  - Erinnerung: `Z2TargetRange.swift:337-346` mit `Views/Z2ProfilePlanCard.swift:174-176`.
- **Vorschlag:** Eine einzige Gewichtsquelle für den Bereich: das neuere von letzter Wiegung und Rechen-Gewicht (`referenceKgKey` mit Datum). Alternativ im Formular anbieten: „Als Wiegung von heute speichern“. Die Erinnerung soll erst nach einer neueren Wiegung zählen.

### H3 Das gewählte Tempo (Einstieg oder „Ziel und Tempo“) wird beim ersten Öffnen von „Heute“ still zurückgesetzt
- **Weg/Seite:** Fragebogen › Tempo-Seite (Stufe 2) › z. B. 0,4 kg je Woche › Plan › erstes Öffnen von „Heute“.
- **Was passiert:** Mit Sollbereich setzt `GainPlan.make` das Tagesziel auf die Bereichsmitte (+10 % des Bedarfs). Der Tempo-Schieber rechnet dann ein Plus von 7.700 kcal je kg dazu und kennt den Bereich nicht. Schon ab etwa 0,4 kg je Woche liegt das Ziel über der Obergrenze. Beim ersten „Heute“ rückt `syncTarget` es ohne Hinweis zurück in die Mitte. `weeklyGainKg` und das „Ziel erreicht in …“ der Tempo-Seite bleiben dabei stehen, die kcal passen also nicht mehr zum Tempo. Wer später über „Ziel und Tempo“ ändert, bekommt keinen Abgleich mehr, weil der Abgleich nur einmal läuft. Dann gilt H4.
- **Warum:**
  - `Sources/Plan.swift:202`: Überschuss = `planSurplus`, unabhängig vom Tempo.
  - `Sources/Views/Z2StartViews.swift:158,192` mit `Sources/Z2StartFlow.swift:96-106`: Vorschau und Speichern über `Sources/GoalChange.swift:106-110`, ohne Bereich.
  - `Sources/Views/NewTodayView.swift:308,314-320`: einmaliges `syncTarget`, ohne Meldung.
  - `Sources/Z2TargetRange.swift:371-378`: `synced`.
- **Vorschlag:** Mit Sollbereich begrenzt der Tempo-Schieber auf Tempi, deren kcal im Bereich bleiben (`Z2TargetRange.clampedTarget`). Oder: Tempo-Seite weglassen, solange der Sollbereich an ist. Eine nötige Angleichung immer mit `SafetyNotice`-ähnlicher Zeile melden und `weeklyGainKg` passend setzen.

### H4 „Dein Tagesziel liegt zum Schutz über dem Bereich“, obwohl kein Schutz greift
- **Weg/Seite:** Heute › Sollbereich-Karte, wenn das Tagesziel über der Obergrenze liegt und der Tag dazwischen.
- **Was passiert:** Der Satz `gp314.range.raised` mit Schild-Symbol kommt bei jedem Tagesziel über dem Bereich. Ursachen können sein: eigenes kcal-Ziel (Tagesziele, Plan-Werte im Einstieg), eigenes Programm, Tempo-Änderung (H3), Rückkehr von Halten zu Aufbau oder ein höheres Ziel nach H2. Die Aussage „zum Schutz“ ist dann falsch.
- **Warum:**
  - `Sources/Z2TargetRange.swift:386-389`: Geprüft wird nur `target > range.high`, nicht, ob die Bremse ausgelöst hat.
  - `Sources/Views/Z2RangeViews.swift:115-123,133`.
  - `Sources/Views/NewTodayView.swift:294`: `targetKcal: summary.targets.kcal`.
  - Eigene Ziele werden nur auf `ProgramRules.kcalRange` begrenzt (`Sources/NutritionGoalEdit.swift:23`).
- **Vorschlag:** Den Satz nur zeigen, wenn der letzte Wochen-Abgleich mit Bremse übernommen wurde (dafür einen Merker setzen). Sonst neutral: „Dein Tagesziel liegt über dem Bereich“ mit Weg „Sollbereich ändern“.

### H5 Fortschritt zählt „Tage im Sollbereich“ und den Wochenschnitt anders als Kalender, Heute und Wochenbericht
- **Weg/Seite:** Fortschritt › Ziel-Karte („x von y Tagen …“), Leisten je Tag, Zahlen-Tabelle, Messstreifen „Kalorien“ und „Verbrauch/Bilanz“, Energiebilanz.
- **Was passiert:**
  1. Der laufende Tag zählt mit. Mittags steht dort z. B. „2 von 3 Tagen“, der Monats-Kalender auf derselben Seite sagt „2 von 2“, weil er den laufenden Tag neutral lässt. Der angefangene Tag drückt auch den Schnitt. Die Bilanz zeigt dann ein „Defizit“, das es nicht gibt, mitten in einer Zunehm-App.
  2. Tage, die als „nicht vollständig eingetragen“ markiert sind, zählen hier mit. Im Wochenbericht und in der Verbrauchsrechnung zählen sie nicht.
  3. Tage vor einer Neu-Berechnung werden hier mit dem heutigen Bereich gewertet. Kalender und „Heute“ (gewählter alter Tag) nutzen den damals gültigen Bereich (`Z2RangeHistory`).
  4. Die Leiste je Tag wertet „Heute“ mit „−“ und Farbe, die Karte auf „Heute“ sagt dagegen „unterwegs“.
- **Warum:**
  - `Sources/NewProgressSummary.swift:215-222`: Woche mit heute, ohne `incompleteDays`.
  - `Sources/Z2ProgressBoard.swift:70-74,149-151`.
  - `Views/NewProgressView.swift:58-64,96-99,379-386,419-423`.
  - `Views/Z2ProgressRangeCards.swift:92`.
  - Zum Vergleich: `Z2ProgressBoard.swift:114-128` (Kalender: neutraler Tag und Verlauf), `Sources/WeeklyDigest.swift:86-98` (ohne unvollständige Tage), `Views/NewTodayView.swift:281,293`.
- **Vorschlag:** Eine Funktion `Z2ProgressBoard.ratedWeek(week:history:incomplete:neutralToday:)` als einzige Quelle für Zähler, Schnitt, Bilanz, Messstreifen, Tabelle und Wochenbericht.

---

## Mittel

### M1 Zwei verschiedene „Noch …“-Zahlen für den Rest des Tages
- **Weg/Seite:** Heute › Kapsel „Noch x kcal“ (Platz 1) gegen Mahlzeiten › „Heute noch x kcal frei“, das Band „Heute noch offen“ (Platz 2) und die Balken je Mahlzeit.
- **Was passiert:** Unter dem Bereich zählt die Kapsel bis zur Untergrenze. Mahlzeiten zählt immer bis zur Obergrenze. Beispiel: Bereich 2.620–2.880, gegessen 2.000 ergibt auf Heute „Noch 620“, auf Mahlzeiten „noch 880 frei“. Auf Englisch heißt beides „kcal left“.
- **Warum:**
  - `Sources/Z2PreviewFlags.swift:131-135` gegen `Sources/Z2MealsTab.swift:58-67`.
  - `Views/Z2RangeViews.swift:35-36`, `Views/Z2MealsTabView.swift:38-45,67`.
  - Texte `gp321.capsule` und `gp300.meals.room`.
- **Vorschlag:** Eine Rest-Funktion in `Z2TargetRange` mit zwei Zahlen (bis Bereich, bis Obergrenze). Überall dieselben Worte: „bis in den Bereich“ und „bis zur Obergrenze“.

### M2 Gegessene kcal: Heute gerundet, Tagesblatt und Mahlzeiten roh, die Lage kann kippen
- **Was passiert:** Mit Schätzungen rundet die Heute-Karte auf 25 oder 50 kcal und bestimmt damit „im Bereich“. Das Tagesblatt, das man aus dieser Karte öffnet, und der Mahlzeiten-Reiter rechnen mit dem genauen Wert. An der Grenze steht dann auf der Karte „im Bereich“ und im Blatt „darunter“.
- **Warum:** `Sources/Z2Balance.swift:114`, `Views/NewDaySheet.swift:81` (genau) gegen Zeile 101-103 (angezeigt), `Views/Z2MealsTabView.swift:38`.
- **Vorschlag:** Die Lage immer mit dem genauen Wert bestimmen, nur die Anzeige runden. `Z2RangeCard` bekommt dafür den genauen Wert plus Anzeigewert.

### M3 „Ziel neu berechnen“ setzt eigenes Tempo und eigene kcal zurück, das Tempo bleibt stehen
- **Was passiert:** Bleibt das Ziel gleich, werden kcal, Eiweiß und Kohlenhydrate neu aus `GainPlan.make` gesetzt. `weeklyGainKg` aus Tempo-Seite oder „Ziel und Tempo“ bleibt. Tempo und Tagesziel passen danach nicht mehr zusammen. Ein Hinweis fehlt.
- **Warum:** `Sources/Z2Recalculate.swift:131-146`.
- **Vorschlag:** Bei gleichem Ziel das Tempo-Plus von `GoalChange.kcalDelta(fromPace: made.weeklyGainKg, toPace: old.weeklyGainKg)` wieder aufschlagen, oder das Tempo auf `made.weeklyGainKg` zurücksetzen und das im Ergebnis sagen.

### M4 „Alles löschen“ lässt die Sollbereich-Daten zurück
- **Was passiert:** Nach dem Löschen bleiben gespeichert: Bereichsverlauf mit Bedarfs-kcal je Datum, eigene Grenzen je Ziel, Bezugsgewicht der Neu-Berechnung, „Tagesziel angeglichen“ und „Einführung gesehen“. Ein neuer Plan wird deshalb nie angeglichen (H3), eigene Grenzen gelten weiter, und Gesundheitsdaten bleiben liegen. Das widerspricht „F9: nichts bleibt zurück“.
- **Warum:** `Views/AppDataScreen.swift:174-235` hat nicht: `Z2RangeHistory.storageKey` (`Z2Recalculate.swift:201`), `gp.range.<ziel>.lower/upper` (`Z2TargetRange.swift:171-172`), `referenceKgKey` (`:331`), `syncedKey` (`:369`), `Z2RangeIntro.seenKey` (`Views/Z2RangeViews.swift:226`).
- **Vorschlag:** `Z2TargetRange.deleteAllKeys` (alle Ziele) plus `Z2RangeHistory.storageKey` in `storedKeys` aufnehmen und mit einem Test prüfen. Ob „Fragen neu beantworten“ diese Daten auch löschen soll, muss Niels entscheiden (unklar).

### M5 Suche ohne Netz: kein Ausweg außer der KI-Beschreibung
- **Was passiert:** Ohne Treffer und ohne Verbindung steht nur „Gerade keine Verbindung …“ da. Angeboten wird nur „Beschreiben“, also eine KI-Schätzung, die Netz und Premium braucht. „Selbst anlegen“ und „Noch einmal suchen“ gibt es nur im Fall „keine Treffer“.
- **Warum:** `Views/NewSearchSheet.swift:579-590`, `Sources/NewSearchLogic.swift:136-153`.
- **Vorschlag:** Im Fall `.offline` dieselbe Zeile „Selbst anlegen“ wie bei `.empty` zeigen, dazu „Noch einmal versuchen“. „Beschreiben“ ohne Netz ausblenden oder ruhig ausgrauen.

### M6 Ausweichwege landen im alten Blatt „Schnell eintragen“ statt in der neuen Oberfläche
- **Was passiert:** In Stufe 2 öffnet sich bei diesen Wegen das alte `QuickAddView` (ohne `SurfaceStyle`): KI-Zustimmung abgelehnt, „Von Hand eintragen“ nach einem Netzfehler, Rettungsweg, Premium-Erklärung und Tagesgrenze, Kamera aus, Foto-Grenze, Kurzbefehl „Anders eintragen“ und Direktlinks `log*`. Der Hauptweg nutzt dagegen `NewEntrySheet`, `NewSearchSheet` und `NewBarcodeFlowView`. Das Aussehen wechselt sichtbar, die Bedienung ist eine andere.
- **Warum:** `Views/RootView.swift:133-135,195-200,221-224,258-263,282,287,291,294,387-389,425-428,438-441`. `Views/QuickAddView.swift` kennt `NewSurface` und `SurfaceStyle` nicht (Suche ohne Treffer).
- **Vorschlag:** Bei `NewSurface.isOn` diese Wege auf `NewEntrySheet` bzw. direkt auf `NewSearchSheet`, Strichcode oder eigene Zahlen leiten. Den Rettungsweg mit Uhrzeit braucht dabei eine neue Fassung im neuen Blatt (größer, eigenes Paket).

### M7 Große Schrift auf neuen Karten (vermutet, am Gerät prüfen)
- **Z2RangeCard:** Kopf in einem `HStack` aus Titel, Kapsel „Noch x“ (`lineLimit(1)`) und großer Zahl, ohne Umbruch bei Bedienungshilfen-Größen. Die Kapsel wird vermutlich abgeschnitten, der Titel in Silben umgebrochen. `Views/Z2RangeViews.swift:30-51`.
- **Z2KcalBandWeekCard:** Je Zeile Name, Leiste und „2.450 kcal ✓“ nebeneinander, die Leiste hat Vorrang (`layoutPriority(2)`). Bei AX-Größen bleibt den Texten vermutlich zu wenig Platz. `Views/Z2ProgressRangeCards.swift:93-124`.
- **Ziel-Auswahl der Ziel-Seite:** drei Kästen nebeneinander, ohne gestapelte Fassung. `Views/Z2GoalRangeView.swift:104-125`.
- **Vorschlag:** `Z2XxlReader`/`Z2XxlStack` wie auf der Tempo-Seite; Kapsel unter den Titel; je Tag-Zeile die Zahl unter die Leiste.

---

## Niedrig

- **N1 Gewichtsstrecke sagt „noch 1 kg bis zum Ziel“, obwohl das Ziel schon überschritten ist:** `abs(leftKg)` ohne Prüfung auf „erreicht“. `Views/Z2ProgressCards.swift:355-358`, `Sources/Z2ProgressBoard.swift:38`. Die Messstreifen machen es richtig: `Sources/Z2MeasureStrips.swift:27-29`, `Views/Z2MeasureStripsCard.swift:37-38`. Vorschlag: dieselbe Prüfung nutzen, Text `gp336.change.reached`.
- **N2 Messstreifen „Kalorien“ sagt nur mit Farbe, ob man im Bereich liegt:** VoiceOver liest Wert und Band, aber nicht „unter/im/über dem Bereich“. `Views/Z2MeasureStripsCard.swift:40-43,72-78`. Vorschlag: Wort mit Zeichen wie `Z2Signs`.
- **N3 Foto-Karte „Kein Essen erkannt“ ohne nächsten Schritt:** nur Tipp und X. Der Fehlerfall hat dagegen Knöpfe. `Views/NewTodayView.swift:788-792` gegen `793-808`. Vorschlag: „Neues Foto“ und „Anders eintragen“ (`onAdd`).
- **N4 „Noch einmal“ auf der Foto-Karte umgeht Tagesgrenze und Premium-Prüfung:** `Views/NewTodayView.swift:712`, `Sources/PendingMeals.swift:32-36`. Im Kern: `PendingScan.retry` (`Packages/PhotoCore/.../PendingScan.swift:56-59`). Vorschlag: vor `retry` `PremiumGate.estimateStart` prüfen, sonst `DailyCapSheet`.
- **N5 Seite „Ziel neu berechnen“:** Ohne Plan bleibt die Seite leer (`Views/Z2RecalculateView.swift:45,75-78`). Nach dem Speichern gibt es nur „Zurück zu den Angaben“, kein „Fertig“, obwohl `dismiss` vorhanden ist (Zeile 10, 49-59). Nach dem Speichern rechnet die Vorschau mit dem neuen Plan als „vorher“, die Zeile „Vorher …“ zeigt dann die neuen Werte (Zeile 191-197). Vorschlag: „Fertig“ ruft `dismiss()` auf, „vorher“ beim Speichern festhalten.
- **N6 „Ein Zunehmen“ (GP-0341) passt nicht ganz zur Beschreibung:**
  - Mit Sollbereich ist der Überschuss nicht „300 kcal“, sondern +10 % des Bedarfs (`Sources/Plan.swift:202` gegen `Sources/Z2PreviewFlags.swift:88-91`).
  - Die Tempo-Seite mit Schieber erscheint in Stufe 2 trotzdem (`Sources/Z2StartFlow.swift:72-80`, kein `singleGain`).
  - Bei „Ziel neu berechnen“ bleibt ein alter Unterweg („gain“, 0,4 kg) erhalten (`Sources/Z2Recalculate.swift:71`).
  - Vorschlag: Beschreibung anpassen, Entscheidung zur Tempo-Seite bei Niels einholen (offen).
- **N7 Wochenring und Wochenbalken messen am Tagesziel, die Karte am Sollbereich:** Ein voller Ring heißt „Tagesziel erreicht“, nicht „im Bereich“. `Views/NewTodayView.swift:556,642-670` (`NewTodayWeek.stripInfo`). Bei Kapseln entfällt das. Vorschlag: mit Sollbereich nur Punkt und Kapsel, oder füllen bis zur Untergrenze.
- **N8 Ziel-Auswahl der Ziel-Seite sieht aus wie Knöpfe, tut aber nichts:** Das Ziel ändert erst die Zeile „Ziel ändern“ darunter. `Views/Z2GoalRangeView.swift:104-125`. Vorschlag: als Anzeige gestalten („Dein Ziel: …“) oder antippbar machen und auf `goalMode` führen.
- **N9 Griff an der harten Untergrenze:** VoiceOver bekommt beim Weiterdrehen nach unten keine Rückmeldung, dass gesperrt ist; der Wert bleibt einfach stehen. `Views/Z2GoalRangeView.swift:278-279,317-321`. Vorschlag: `accessibilityValue` um „Untergrenze erreicht“ ergänzen.
- **N10 Vorschau-Schalter überdecken sich still:** Messstreifen AN blendet die Gewichtsstrecke aus (`Views/NewProgressView.swift:66-83`); Profil Platz 1 schaltet die flache Reihenfolge mit ein (`Views/Z2ProfilePlanCard.swift:30-34`). Der Fußtext `gp337.screens.footer` deckt das nur allgemein ab. Für Niels' Vergleich: in der Vorschau-Seite direkt beim Schalter sagen.

Geprüft und in Ordnung (kein Befund): Premium- und Tagesgrenze-Blätter schließen erst und öffnen dann den Weg (`PremiumViews.swift:191-203,244-253`). Kamera abgelehnt: Blatt mit „Ohne Foto“, „Mediathek“ und „Einstellungen“ (`BookingViews.swift:205-224`). Ablehnung erst im Kern: Mediathek und Schließen bleiben da. Strichcode offline: „Noch einmal“ und weitere Wege (`NewBarcodeFlowView.swift:263-330`). Schutzfall und zahlenarme Ansicht verbergen Sollbereich, Kapsel, Rest, Plan-Karte, Ziel-Seite und Messstreifen (`NewTodayView.swift:110`, `Z2MealsTabView.swift:40`, `NewProfileView.swift:324,334,571`, `NewProgressView.swift:58,369`). Harte Untergrenze im Bereich (`Z2TargetRange.swift:134-138,265-275`) und beim Speichern eigener Grenzen (`Z2RecalculateView.swift:278`). Alters-Sperre im Kern und in der Neu-Berechnung.

---

## Vorbereitete Korrektur-Bündel (nur vorbereitet, nichts gebaut)

### Bündel 1 „Ziel neu berechnen sicher“ (Pakete A, B, C)
- **A (H1) Abnehmen sperren:**
  - `Sources/Z2Recalculate.swift:67-73` (`questionnaireGoal` mit `loseOffered`), `:97-119` (Durchreichen).
  - `Sources/Views/Z2RecalculateView.swift:92-98` (Auswahl wie `Z2GoalRangeView.swift:24-27,111-114`).
  - Test `Tests/Z2Gp0302RecalculateTests.swift:80-88` um `plan?.goal != .lose` erweitern.
- **B (H2) Eine Gewichtsquelle:**
  - `Sources/Z2TargetRange.swift:214-219,337-346` (neues `effectiveKg(latest:reference:)` mit Datum).
  - `Sources/Z2Recalculate.swift:181-196` (Datum zu `referenceKgKey`).
  - Aufrufer `Views/NewTodayView.swift:282`, `Views/Z2ProfilePlanCard.swift:166,175`, `Views/Z2MealsTabView.swift:42`, `Views/NewProgressView.swift:400`, `Views/Z2GoalRangeView.swift:34`, `Sources/WeeklyDigest.swift:153-155`, `Sources/WeeklyCheck.swift:141`.
  - Wahlweise im Formular „Als Wiegung speichern“: `Views/Z2RecalculateView.swift:112-114`.
- **C (M3, N5) Tempo behalten, Seite abschließen:**
  - `Sources/Z2Recalculate.swift:131-146`.
  - `Views/Z2RecalculateView.swift:10,45,49-59,191-197`.

### Bündel 2 „Tagesziel und Sollbereich gehören zusammen“ (Pakete D, E, F)
- **D (H3) Tempo-Schieber an den Bereich binden:**
  - `Sources/Z2StartFlow.swift:82-106` (Bereich des Schiebers aus `Z2TargetRange.current`), `Views/Z2StartViews.swift:130-132,192`.
  - Ebenso „Ziel und Tempo“ über `Sources/GoalChange.swift:106-110`.
  - Angleichung melden: `Views/NewTodayView.swift:314-320`, `Sources/Z2TargetRange.swift:371-378` (mit `weeklyGainKg` passend).
- **E (H4) Schutz-Satz nur bei echter Bremse:**
  - `Sources/Z2TargetRange.swift:386-389` (Merker aus dem Wochen-Abgleich, gesetzt in `Sources/WeeklyCheck.swift:137-145`).
  - `Views/Z2RangeViews.swift:115-123,133`, neuer neutraler Text de und en.
- **F (N6, N7) Ein Zunehmen und Wochenleiste:**
  - `Sources/Z2PreviewFlags.swift:88-91` (Beschreibung), `Sources/Z2StartFlow.swift:72-80` (nach Entscheidung Niels).
  - `Views/NewTodayView.swift:642-670` (Ring und Balken mit Sollbereich).

### Bündel 3 „Eine Zahl überall“ (Pakete G, H, I)
- **G (H5) Bewertete Woche als einzige Quelle:**
  - `Sources/Z2ProgressBoard.swift:70-74,149-151` (neu `ratedWeek`), `Sources/NewProgressSummary.swift:215-222`.
  - `Views/NewProgressView.swift:58-64,96-99,121-127,379-386,419-423`.
  - `Views/Z2ProgressRangeCards.swift:90-130` (heute neutral), `Sources/WeeklyDigest.swift:83-118` (Verlauf).
- **H (M1) Ein Rest-Begriff:**
  - `Sources/Z2PreviewFlags.swift:131-142`, `Sources/Z2MealsTab.swift:58-67`.
  - `Views/Z2RangeViews.swift:35-36`, `Views/Z2MealsTabView.swift:39-45,67,186-196,215-239`.
  - Texte `gp321.capsule`, `gp300.meals.room`, `gp329.banner.*` (de und en).
- **I (M2) Lage aus dem genauen Wert:**
  - `Sources/Z2Balance.swift:114` (zweites Feld `eatenExact`).
  - `Views/Z2RangeViews.swift:9-26,111-128`, `Views/NewTodayView.swift:292`, `Views/NewDaySheet.swift:81,101-103`.

### Bündel 4 „Ränder ohne Sackgasse“ (Pakete J, K, L)
- **J (M5, N3) Ausweg ohne Netz und bei „kein Essen“:**
  - `Views/NewSearchSheet.swift:579-590`, `Sources/NewSearchLogic.swift:151-153`.
  - `Views/NewTodayView.swift:788-792`.
- **K (M4) Alles löschen vollständig:**
  - `Views/AppDataScreen.swift:189-229` plus neue Liste `Z2TargetRange.deleteAllKeys` (`Sources/Z2TargetRange.swift:171-172,331,369`), `Sources/Z2Recalculate.swift:201`, `Views/Z2RangeViews.swift:226`.
  - Test neben den bestehenden Lösch-Tests.
- **L (N1, N4) Ziel überschritten, „Noch einmal“ prüfen:**
  - `Views/Z2ProgressCards.swift:355-358`.
  - `Views/NewTodayView.swift:712` mit `Sources/PendingMeals.swift:32-36` (Prüfung vor `retry`, sonst `DailyCapSheet` über `RootView`).

### Bündel 5 „Große Schrift, VoiceOver, einheitliche Blätter“ (Pakete M, N, O)
- **M (M7) XXL-Fassungen:**
  - `Views/Z2RangeViews.swift:30-51`, `Views/Z2ProgressRangeCards.swift:93-124`, `Views/Z2GoalRangeView.swift:104-125`.
  - Muster `Z2XxlStack`/`Z2TwoPart` wie in `Views/Z2StartViews.swift:145`.
- **N (N2, N8, N9) Vorlesen:**
  - `Views/Z2MeasureStripsCard.swift:40-43,72-78,131`.
  - `Views/Z2GoalRangeView.swift:104-125,298-321`.
- **O (M6) Neue Blätter auf allen Ausweichwegen:**
  - `Views/RootView.swift:133-135,195-200,221-224,258-263,282-294,387-389,425-443` (bei `NewSurface.isOn` auf `NewEntrySheet`/`NewSearchSheet`).
  - Der Rettungsweg mit Uhrzeit braucht eine neue Fassung. Größeres Paket, eventuell allein ausliefern.

Reihenfolge-Empfehlung: Bündel 1 (Sicherheit und falscher Plan) vor 2 und 3; 4 und 5 unabhängig.
