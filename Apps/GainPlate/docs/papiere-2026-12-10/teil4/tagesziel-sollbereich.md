# GainPlate: „im Tagesziel“ gegen „Sollbereich“ (Bestandsaufnahme + ein Vorschlag)

Stand: `origin/claude/gp-0347-texte`, nur gelesen. Pfade relativ zu `Apps/GainPlate/`. „S1/S2“ = Stufe 1/2 der neuen Oberfläche.

## 0. Vorab: Was bei den Schaltern gilt
- `Z2TargetRange.isOn` = `Z2Balance.isOn` (neue Oberfläche **und** Stufe 2) **und** `gp.targetRangeOn` (Sources/Z2TargetRange.swift:201-203).
  **Stufe 1 sieht den Sollbereich nie**, egal wie der Schalter steht.
- Es gibt nicht zwei, sondern **fünf** Regeln für „Kalorienziel getroffen“:
  - **R1 Zone 95–115 % (Budget 95–105 %)**: `Z2Balance.state`/`targetZone` (Z2Balance.swift:55-62, 124-134) aus `NewDayStatus.reachedShare` + `NewDayScore.gainFullUntil/budgetFullUntil`.
  - **R2 nur ≥ 95 %, ohne Obergrenze**: `NewDayStatus.reached` (NewDayStatus.swift:11-13), Tagesblatt.
  - **R3 ≥ 100 % (unteres Ende der Schätzspanne)**: Widget/Uhr/Siri (Shared/WidgetValues.swift:58), `RemainingValue` (TodayDashboard.swift:36-44), Abzeichen `kcal_goal` (Achievements.swift:32: `today.kcal >= kcalTarget`), Wochenbericht + Zeitraum-Karte beim Zunehmen (WeeklyDigest.swift:109-110, PeriodSummary.swift:51-52).
  - **R4 ±10 % ums Ziel bei Budget-Zielen**: dieselben zwei Stellen (`PeriodSummary.budgetBand`, PeriodSummary.swift:26).
  - **R5 Sollbereich** `Z2TargetRange.position` (Z2TargetRange.swift:161-165), Bereich um den **Tagesbedarf**, nicht ums Tagesziel.
  - (alte Oberfläche zusätzlich: Einblicke-Band 95–110 %, Insights.swift `band(target:)`; nur ProgressScreen/ProgressAreas, nicht neue Oberfläche.)

## 1. Wo „Tagesziel“ (R1–R4) gezählt oder gezeigt wird

| Stelle (Datei:Zeile) | Regel | Text | wann sichtbar |
|---|---|---|---|
| Heute, Bilanz-Karte A–D, Satz (Z2Balance.swift:152-160) | R1 | `gp291.delta.in` „Im Tagesziel“ | S2, Schalter **aus** (NewTodayView.swift:282/312, 104) |
| Heute, Bilanz-Karte E „Zonen“ (Z2BalanceCard.swift:184-240) | R1 | `gp330.zone.in`, `gp330.toGo` | S2, Schalter aus, Variante e |
| Tagesblatt, Kalorien-Zeile + Haken (Views/NewDaySheet.swift:29, 113-140) | **R2** | `ns.day.reached` / `ns.day.open`, Haken nur S2 | S1 + S2, Schalter aus (bei an: Sollbereichs-Zeile) |
| Tagesblatt, Nährwerte (ebd. 32-36) | R2 | wie oben; bei Schalter an `gp300.macros.note` | immer |
| Fortschritt, `Z2KcalWeekCard` (Views/Z2ProgressCards.swift:148-200; NewProgressView.swift:124-126) | R1 | `gp295.kcal.average` „… x von y Tagen im Tagesziel“, Zeichen je Tag | S2, Schalter aus; zählt **den laufenden Tag mit** |
| Wochenstreifen-Ringe (NewTodayView.swift:624-650; Z2WeekRings.swift:22; NewTodaySummary.swift:117) | Anteil eaten/Ziel, voll bei **100 %** | kein Wort | S1 (nur Tage mit Eintrag) + S2, **beide Schalterstellungen** |
| Heute S1, große Zahl (NewTodayView.swift:905-925) | R3 | `dash.reached` / `all1.dash.full` | S1 (S2 nur ohne `Z2Balance`) |
| Widget, Uhr (Widget/GainPlateWidget.swift:299, 351, 529; WatchWidget/…:128) | R3 | `widget.reached`, „✓“ | immer (außer ruhig/Schutz) |
| Siri (CareState.swift:169) | R3 | `care9.siri.reached` „Dein Tagesziel ist erreicht“ | immer mit Zahlen |
| Abzeichen `kcal_goal` (Achievements.swift:32; Recipe.swift:140) | R3, ohne Obergrenze | `badge.kcal_goal` „Tagesziel“ / „Kalorienziel … erreicht“ | immer, nicht im Schutzfall (CareState.swift:138) |
| Wochenbericht-Mitteilung (WeeklyDigest.swift:105-111, 134-136) | R3 / R4 | `p5.report.reached` / `p5.report.near` | Schalter aus (bei an: `gp309.report.inRange`), S1 + S2 |
| Alte Oberfläche: PeriodCard, MyWeekView, DiaryView, TodayDayCard, TodayNextStepCard | R3/R4 | `period.reached`, `dash.balance.reached`, `dash.reached`, `nextcard.reached`, `diary.reached` | nur alte Oberfläche |

## 2. Wo „Sollbereich“ (R5) gezählt oder gezeigt wird (alles nur S2 + Schalter an)

| Stelle | Text |
|---|---|
| Heute `Z2RangeCard` (NewTodayView.swift:282-310; Views/Z2RangeViews.swift:9-150) | `gp300.range.*`, `gp301.range.onTheWay`, `gp321.capsule`, Sonderfälle `gp314.range.raised`, `gp343.range.targetAbove` |
| Tagesblatt `rangeRow` (NewDaySheet.swift:80-99, 152-160) | `gp300.range.eaten/band`, `gp300.word.below/inside/above` |
| Fortschritt Kopf-Karte (NewProgressView.swift:57-65; Z2ProgressRangeCards.swift:9-30) | `gp300.progress.goal`, `gp300.progress.daysIn` |
| Fortschritt Wochen-Leisten `Z2KcalBandWeekCard` (NewProgressView.swift:118; Z2ProgressRangeCards.swift:75-160) | Wort je Tag |
| Monats-Farben `Z2MonthLevelsCard` (NewProgressView.swift:119-123; Z2ProgressBoard.swift:114, 138; Z2ProgressRangeCards.swift:164-200) | 8 Stufen + `gp300.progress.daysIn` |
| „Alle Zahlen“ (NewProgressView.swift:395-405) | `gp300.numbers.daysIn/daysValue` |
| Zählquelle `Z2ProgressBoard.ratedWeek` (Z2ProgressBoard.swift:195-207): ohne laufenden Tag (`neutralToday`), ohne unvollständige Tage, mit Bereich des Tages (`Z2RangeHistory`) | – |
| Wochenbericht (WeeklyDigest.swift:99-103, 132-133, 157-164) | `gp309.report.inRange` |
| Mahlzeiten-Tab „Platz bis oben“ (Z2MealsTabView.swift:35, 62, 69, 204) | `gp300.meals.room/fits/logged` |
| Profil/Ziel (Z2ProfilePlanCard.swift:162-182; Z2GoalRangeView.swift) | `gp300.goal.*` (zeigt Bedarf + Bereich; das Tagesziel steht als Zahl daneben im Plan) |

Exklusiv geschaltet sind bereits: Heute-Karte, Tagesblatt-Kalorienzeile, Fortschritt-Wochenkarte, Wochenbericht.

## 3. Wo man beide (bzw. widersprüchliche) Zählungen gleichzeitig sieht

**Schalter an (S2):**
1. Heute: `Z2RangeCard` „im Sollbereich“ **und** darüber die Ringe, die gegen das Tagesziel (100 %) füllen.
2. App gegen Widget/Uhr/Siri (R3, „Ziel erreicht“/„noch x kcal“) und Abzeichen `kcal_goal` (R3).
3. Karte gegen Wochen-/Monatszählung im Bremsfall: Karte sagt neutral `gp314.range.raised`/`gp343.range.targetAbove`, `ratedWeek`/Monat/Bericht zählen denselben Tag als „über“ (Orange).

**Schalter aus (S2):** Bilanz-Karte (R1) → Antippen → Tagesblatt (R2); Fortschritt-Wochenkarte (R1) gegen Wochenbericht-Mitteilung (R3/R4); App gegen Widget/Siri/Abzeichen (R3).

**Stufe 1:** große Zahl + Widget (R3) gegen Tagesblatt (R2).

### Beispiele (Zunehmen, Rechercheregel +5…+15 %)
Bedarf 2.500 kcal → Sollbereich 2.630–2.880; Tagesziel nach Angleichung 2.760 (Mitte); R1-Zone 2.622–3.174.
- 2.625 kcal: Sollbereich „unter“; R1/R2 „im Tagesziel/erreicht“; Widget „noch 135 kcal“; Ring 95 %.
- 2.700 kcal: „im Sollbereich“ ✓; Widget „noch 60 kcal“, kein Abzeichen, Ring nicht geschlossen.
- 3.000 kcal: „über dem Sollbereich +120“ (Monat orange); R1 „im Tagesziel“; Widget ✓.
- Handplan/gesperrtes Ziel 3.200 (keine Angleichung, Z2TargetRange.swift:467): 3.100 kcal → Karte neutral „Tagesziel liegt darüber“, Woche/Monat zählen „über“, Widget „noch 100 kcal“.

Schalter aus, Ziel 3.000: Woche 2.900 / 2.950 / 3.500 kcal → Wochenkarte „2 von 3 im Tagesziel“, Mitteilung „Ziel erreicht an 1 von 3 Tagen“ (nur 3.500). 3.500 kcal: Bilanz-Karte „600 kcal drüber“, Tagesblatt „Ziel erreicht ✓“.
Halten, Ziel 2.200, 2.350 kcal (107 %): Karte „über“, Mitteilung „Nah am Ziel“ (±10 %).

## 4. Vorschlag: ein Begriff, eine Zählung je Schalterstellung

**Schalter an → nur „Sollbereich“, gezählt nur mit `Z2TargetRange.position` über `Z2ProgressBoard.ratedWeek`.** Die 95–115-%-Regel und das Wort „Tagesziel erreicht“ kommen nirgends mehr vor. Das Tagesziel bleibt nur als Planwert (Mitte des Bereichs) im Profil.
**Schalter aus (und ganze Stufe 1) → nur „im Tagesziel“, gezählt nur mit `Z2Balance.state` (R1).** R2, R3 und R4 entfallen für Kalorien. Begründung für „im Tagesziel“ statt „Tagesziel erreicht“: R1 hat eine Obergrenze. Bei „erreicht“ wäre 130 % auch ein Treffer.

### Was sich ändern würde (nicht gebaut)
**A. Schalter an**
- Ringe/Balken: `Z2WeekRings.ring`, `NewTodaySummary.progress/stripInfo` → voll = im Bereich (Anteil an `range.low`). Laufender Tag neutral. Neuer Vorlesetext zu `np45.day.*`.
- Widget/Uhr/Siri: `GainWidgetValues` bekommt `low/high` des Bereichs, `reached` → „im Sollbereich“. Neue Schlüssel statt `widget.reached`, `widget.inline`, `care9.siri.reached/open` (z. B. „noch 135–385 kcal bis in den Sollbereich“ wie `gp301.range.onTheWay`).
- Abzeichen: Achievements.swift:32 → Tag im Bereich. `badge.kcal_goal(.d)` neutral formulieren, z. B. „Kalorien im Ziel“, weil der Text für beide Schalter gilt.
- Bremse/Ziel darüber: `ratedWeek` (Z2ProgressBoard.swift:197-206), `monthDays` (:114), WeeklyDigest.swift:100 → Tag mit `raisedForSafety`/`targetAbove` zählt wie die Karte (neutral oder „im Bereich“), nicht „über“.
- Texte mit „Tagesziel“ in diesem Modus bleiben nur dort, wo das Planwert-Ziel gemeint ist (`gp314.range.raised`, `gp343.range.targetAbove`, Sync-Hinweis). Den Begriff dort prüfen.

**B. Schalter aus / Stufe 1**
- Tagesblatt Kalorienzeile: NewDaySheet.swift:115, 134, 140 → `Z2Balance.state`. Neuer Schlüssel für „über dem Tagesziel“. `ns.day.reached` → „Im Tagesziel“. Nährwerte behalten R2 (Eiweiß darüber ist kein Fehler).
- Wochenbericht: WeeklyDigest.swift:109-111 → `Z2Balance.state`. `p5.report.reached` + `p5.report.near` → ein Satz „Im Tagesziel an %d von %d Tagen.“
- `Z2KcalWeekCard`: den laufenden Tag wie `ratedWeek` neutral lassen (heute zählt er halb gegessen als „unter“).
- Widget/Uhr/Siri/`RemainingValue`/S1-Großzahl: `reached` → `Z2Balance.state == .inTarget`. Texte `widget.reached`, `care9.siri.reached`, `dash.reached`, `nextcard.reached` → „Im Tagesziel“. Über der Zone: „über dem Tagesziel“, nie rot.
- Abzeichen `kcal_goal` → `.inTarget`.
- Ringe: voll ab 95 % (oder bleiben reiner Anteil ohne Wort; dann ausdrücklich so festhalten).
- Begriffe vereinheitlichen: `gp291.delta.in`, `gp330.zone.in`, `gp295.kcal.average` behalten. `period.reached`, `dash.balance.reached` (alte Oberfläche) nur, wenn die alte Oberfläche mitzieht. PeriodSummary (R3/R4) und das Einblicke-Band 95–110 % sind nur alte Oberfläche. Empfehlung: dort nichts ändern, aber im Handbuch als Altregel markieren.

### Schutzfall
- Heute schon: Schutzfall → `ProtectionGate.display` = keine Zahlen (ProtectionGate.swift:142-145). Keine Bilanz- oder Bereichskarte, keine Fortschritts-Zähler (`showsWeekNumbers`), Bericht `p5.report.neutral`, Widget ruhig, `kcal_goal` gesperrt, Tagesblatt nicht angeboten. **Das muss so bleiben**: Jede neue Zählung (Ringe, Widget, Abzeichen) wird nur hinter denselben Abfragen gezeigt.
- Der Bereich wird im Schutzfall trotzdem gerechnet: Halten statt Abnehmen, nichts unter dem Bedarf, keine Angleichung (Z2TargetRange.swift:131-134, 467). Er ist aber unsichtbar. Kein Text darf beim Verlassen des Schutzfalls rückwirkend „unter dem Sollbereich“ für Schutztage zählen. Vorschlag: Schutztage = nicht gewertet, wie unvollständige Tage.
- Die Schutz-Bremse wirkt auch außerhalb des Schutzfalls (Gewicht fällt). Dafür ist die Bremsen-Änderung in A nötig, sonst zeigt der Monat Orange für einen gewollten Tag.

### Stufe 1
- Stufe 1 kann den Sollbereich nicht haben (Schalter wirkt nur in S2). Für S1 gilt also immer B.
- B ändert S1 spürbar: Tagesblatt-Wort, große Zahl „Ziel erreicht“ ab 95 % statt 100 %, Widget. Laut NewDayStatus.swift:3-4 „rechnet Stufe 1 unverändert“. **Entscheidung nötig:** S1 mitziehen (eine Regel überall; Widget ist ohnehin stufenübergreifend) oder S1 einfrieren (dann bleibt S1 bei R2/R3 und das Widget braucht eine Stufenweiche).
- Empfehlung: mitziehen, weil Widget und Siri sonst in S2 weiter widersprechen.
