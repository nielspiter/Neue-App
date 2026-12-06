# GainPlate: Schutzkonzept fürs Abnehmen (zur Prüfung)

Stand 3.12.2026, Zweig rszyxa, Kopf 0818d96c. Code: `Apps/GainPlate/Sources/GoalModes.swift` (`LoseRules`, `startLosing`,
`endLosing`), `Plan.swift` (`GainPlan.make`), `GoalChange.swift`, `WeeklyCheck.swift`, `Protection.swift`,
`PeriodSummary.swift`, `TodayIdeas.swift`. Tests: `Tests/AllGoalsTests.swift`.

**Abnehmen ist gebaut, aber im Fragebogen ausgeblendet** (`LoseRules.offered = false`), bis der Prüfer zugestimmt und
Niels geantwortet hat. „Gewicht halten“ ist schon wählbar (gab es vorher als Phase).

## Regeln

| Punkt | Regel | Wo |
|---|---|---|
| Alter | Ganze App nur ab 18 (Altersgrenze des Fragebogens, unverändert) | Kern |
| Schutzfall | Kein Abnehmen bei niedrigem BMI (< 17,5) oder Essstörung in der Vorgeschichte bzw. „möchte ich nicht sagen“. Wahl „Abnehmen“ wird dann zu „Halten“. | `LoseRules.allowed`, `GainPlan.make` |
| Schutzfall später | Kommt ein Schutzfall dazu (auch über eingelesene Sicherung), wird Abnehmen beim Laden zu Halten; das Kalorienziel steigt dabei nie, sinkt nie. | `GoalModes.leavingDefineIfProtected` → `endLosing` |
| Zielgewicht | Nie unter BMI 18,5; Abnehmen nur, wenn mindestens 1 kg Abstand dazu bleibt. | `LoseRules.minTarget`, `clampTarget`, `GoalLimits.targetRange` |
| Tempo | 0,1 bis höchstens 0,5 kg je Woche (rund 550 kcal am Tag), Start 0,4 kg. | `LoseRules.paceRange`, `maxPace` |
| Kalorien-Untergrenze | Nie unter Grundumsatz × 1,2 (Stufe wählbar höher, nie „keine“) und nie unter dem Programm-Minimum. Gilt im Fragebogen, beim Start der Phase, in „Ziel und Tempo“ und im Wochen-Abgleich. | `KcalFloor`, `DefineRules.boundedBelowMaintenance` |
| Wochen-Abgleich | Misst gegen das geplante Minus; senkt höchstens bis zur Untergrenze; bei Essstörung nie „weniger“ (bestehende Regel). | `WeeklyCheck.evaluate` |
| Keine Belohnung fürs Unterschreiten | Keine Feier „Ziel erreicht“ beim Abnehmen; „Tage im Ziel“ heißt außerhalb des Aufbaus ±10 % ums Tagesziel, viel zu wenig zählt nie. Serien zählen nur Tage mit Einträgen (keine Kalorien) und sind ohnehin ausgeblendet. | `Protection.allowsGoalCelebration`, `PeriodSummary` |
| Kein Druck zum Mehr- oder Wenigeressen | „Teller aufwerten“ und Zunehm-Tipps nur beim Aufbau. „Was passt heute noch?“ zeigt beim Halten/Abnehmen nur, was noch ganz ins Tagesziel passt (eiweißreich, kein Öl, keine Nüsse). | `Protection.allowsEatMoreNudges`, `TodayIdeas.pick(withinBudget:)` |
| Zurück | Aus dem Abnehmen geht es jederzeit zu „Gewicht halten“, auch im Schutzfall. | `GoalModes.endLosing` |
| Eiweiß | Beim Abnehmen je kg höchstens bis zum Gewicht bei BMI 25 gerechnet (sonst unrealistisch hoch). | `GainPlan.make` |

## Offen für die Prüfung

1. Reicht 0,5 kg je Woche als Obergrenze, oder zusätzlich höchstens 1 % des Körpergewichts?
2. Soll Abnehmen bei BMI 18,5 bis 20 zusätzlich einen Hinweis bekommen oder ganz fehlen?
3. Texte „Abnehmen“ in der Ziel-Seite (`all1.lose.*`) wirken neutral genug?

## Umsetzung der Auflagen (Prüfer 3.12.2026, Messlatte Nr. 42 G-A1 bis G-A8)

| Auflage | Umsetzung | Test |
|---|---|---|
| 1 Ende am Ziel / BMI < 18,5, < 17,5 Schutzfall | `LoseRules.adjusted` nach jeder Wiegung (`LoseAutoAdjust` an der Wurzel): zu Halten ohne Feier, Kalorienziel steigt; unter 17,5 `lowBMI = true` | `testLosingEndsAtTheGoalOrBelowBMI185AndSlowsDownBelowBMI22` |
| 2 Zu schnelle Abnahme | Wochen-Abgleich: über 1 % des Gewichts je Woche über mindestens 14 Tage → nie weniger, mindestens +50 kcal, Satz mit ärztlichem Rat (`fastLoss`) | `testTooFastLossRaisesAndNamesMedicalAdvice` |
| 3 BMI < 22 höchstens 0,25 kg | Fragebogen, Start der Phase, „Ziel und Tempo“ und automatisch bei sinkendem Gewicht | `testSlowPaceBelowBMI22`, `…SlowsDownBelowBMI22` |
| 4 Start ab BMI 20 | `LoseRules.allowed`; darunter Halten | `testStartOnlyFromBMI20AgeAndHealthCheck` |
| 5 Abfrage vor dem Start, über 65, ärztlicher Rat | Fragebogen-Frage „loseHealth“ (nur bei Wahl Abnehmen) und dieselbe Abfrage auf der Ziel-Seite; über 65 Halten mit Hinweis; Rat dauerhaft auf der Ziel-Seite (`all1.lose.doctor`) | `testStartOnlyFromBMI20AgeAndHealthCheck` |
| 6 Drei Tage unter der Untergrenze | Ruhige Karte auf „Heute“ mit „Gewicht halten“ und „Hilfe und Unterstützung“ (`UnderFloorHintCard`); unvollständig markierte Tage zählen nicht. Kein Siegel und keine Feier beim Abnehmen: Ring sagt „Tagesziel ausgeschöpft“, „Tage im Ziel“ = ±10 % | `testCalmHintAfterThreeDaysUnderTheFloor`, `testTargetDaysMeanCloseToTheTargetWhenLosing` |
| 7 Schutzfall + Wunsch Abnehmen | Plan auf Erhalt (kein Defizit, kein Überschuss) als interne Phase; sichtbar ist die Schutz-Ansicht ohne Zielzahlen. Halten wird im Schutzfall nicht als Wahl angeboten (`allowsMaintainPhase` bleibt) | `testProtectionPlusWishToLoseShowsTheCalmViewWithoutTargets` |
| 8 Bilder | `screenshots.txt` 24a bis 24i (`-seedLose on/over/under`) | Bildlauf |
| Empfehlung feste Untergrenze | `KcalFloor.kcal` mindestens 1.200 (Frauen) / 1.500 (Männer) / 1.350 (divers) | `testFixedFloorPerSex` |
