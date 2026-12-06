# GainPlate: Logik-Bestand für den Neuaufbau (Stand 4.12.2026)

## Fassung 1 sichern
- **Commit `454eb830`** auf `claude/project-thread-rszyxa`. Der Stand ist grün (Bau und Tests) und liegt in hebc7k als `ba12e584`.
- Vorschlag: Der Übersicht-Strang legt daraus einen eigenen Sicherungs-Zweig an, z. B. `gainplate-fassung-1`. Ich lege selbst keine fremden Zweige an.
- Die Bildschirmfotos dieses Stands liegen unter `docs/screenshots/GainPlate-*.jpg`.

## Größenordnung
- Logik in `Sources/*.swift`: 111 Dateien, davon 98 ohne SwiftUI.
- Oberfläche: `Sources/Views/` hat 71 Dateien mit 26 858 Zeilen, dazu `Sources/Design/` mit 2 Dateien.
- Tests: 61 Dateien mit rund 13 800 Zeilen. Sie prüfen fast nur Logik und bleiben beim Neuaufbau nutzbar.

## Sauber getrennt (ohne SwiftUI, gut testbar, übernehmen)
| Baustein | Dateien | Bemerkung |
|---|---|---|
| Datenmodell (SwiftData) | `Models.swift` (3 Modelle), `Booking.swift`, `BodyData.swift`, `Exercise.swift`, `Favorites.swift`, `Library.swift`, `OwnDish.swift`, `DiaryPlanning.swift`, `ProductCorrection.swift`, `ProgressPhotos.swift` | 14 `@Model`-Arten. Liste für Sicherung: `GainPlateStore.modelTypes`. |
| Speicherung, Sicherung, Export | `Backup.swift`, `Export.swift`/`ExportTables.swift` (Tabellen-Logik, aber mit SwiftUI-Teilen), `Rollover.swift`, `WidgetSync.swift` | Bei Sicherung ist auch die Migration getestet. |
| Ziele und Verbrauch | `Plan.swift` (`GainPlan`, `PlanStore`), `PlanOptions.swift`, `Expenditure.swift`, `GoalModes.swift` (Halten/Definieren, `LoseRules`), `RecompGoal.swift`, `GoalChange.swift`, `GoalHistory.swift`, `WeeklyCheck*.swift`, `WeekBudget.swift`, `MealGoals.swift`, `NumberSources.swift` | Für Cal-AI-artige Ziele (Typ, Bewegung → Verbrauch, ab-/zunehmen/halten) liegt alles schon vor. Abnehmen ist gebaut und getestet, steht aber hinter `LoseRules.released` (aus). |
| Schutz | `P9Protection.swift`, `Protection.swift`, `ProtectionGate.swift`, `CareState.swift` | Die Prüfer-Auflagen stecken hier, deshalb unbedingt übernehmen. |
| Lebensmittel | `FoodDatabase.swift` (Open Food Facts, Strichcode), `P2BasicFoods.swift` + `Resources/BasicFoods.json`, `USDATables.swift`, `FoodNutrients.swift`, `Nutrients.swift`, `NutritionLabel.swift`/`P1Label.swift` (Etikett) | Eine große deutsche Datenbank gibt es noch nicht, nur Open Food Facts und Grundlebensmittel. Der USDA-Abgleich wartet auf Niels' Ja. |
| Foto-Schätzung | `Estimate.swift` (gesperrt, nicht ändern), `ApproxText.swift`, `MealCorrections.swift`, `CorrectionRules.swift`, `BookingGuard.swift`, `PhotoModes.swift` | Ablauf und Kamera kommen aus dem Kern (`ScanFlowView`), eingestellt in `Recipe.scanConfig`. Die Prompts liegen in `proxy/src/recipes/gainplate.ts`. |
| Kauf und Zugang | `PremiumGate.swift` (Gratis-Kontingent, Tagesgrenze) + Kern `Purchases`/`AccessGate`/`PaywallView` | **Teils verklebt:** `PremiumGate.swift` enthält auch 18 Ansichten. Die Regeln lassen sich herauslösen. |
| Fragebogen | `Recipe.swift` (`questions`, `paywall()`), `P8Questionnaire.swift`, `FirstStart.swift` | Fragen sind Daten für den Kern-`OnboardingFlow`, deshalb leicht neu zu ordnen. |
| Sonstiges | `HealthImport/HealthSync`, `WatchLink`, `GainPlateShortcuts`, `ReminderTimes`, `Insights`, `YearReview`, `WeekPlan*` | Diese Teile gehören zum MacroFactor-Umfang. Wenn sie wegfallen, einfach nicht mehr anzeigen und den Code liegen lassen. |

## Eng verklebt (Logik steckt in der Oberfläche)
- **Speichern direkt aus Ansichten:** 21 View-Dateien legen selbst Einträge an oder löschen sie (`modelContext.insert/delete/save`). Die meisten Stellen sind in `OwnFoodsScreen` (14), `ExerciseViews` (7), `OwnDishViews`/`OwnFoodViews` (je 6), `ProgressScreen` (6) und `CorrectionViews` (5). Beim Neuaufbau sollte das in kleine Dienste wandern (z. B. `DiaryService.add/remove`).
- **Sehr große Ansichten:** `QuickAddView` (1533 Zeilen), `ProgressAreas` (1332), `DiaryView` (1276), `BookingViews` (1228), `MealResultView` (1214), `NutrientViews` (1001). Darin stecken Ablauf-Entscheidungen, etwa wann eine Rückfrage kommt oder was gebucht wird. Beim Neuaufbau besser nicht übernehmen, nur die aufgerufenen Regeln.
- **Texte in der Logik:** `TodayTiles`, `BodyData`, `PremiumGate`, `Estimate`, `SettingsIndex`, `TodayStructure` erzeugen fertige Sätze mit `T()`. Für eine neue Oberfläche funktioniert das, aber Ton und Wortwahl hängen an der Logik.
- **Mit SwiftUI vermischt:** `PremiumGate`, `Export`/`ExportTables`, `DoctorReport`, `WeeklyDigest`, `P2OwnFoodPhoto`, `P1Speech`, `LeftoverPhoto`, `EstimateFeedback`, `DepthTestLog`.
- **Navigation:** `RouteMap.swift` und `SettingsIndex.swift` (Suche, Deep Links) kennen alle heutigen Bildschirme. Beim Neuaufbau müssen sie neu geschrieben werden, die Tests dazu ebenfalls.
- **Bildschirmfoto-Hilfen:** `ScreenshotSupport`, `TaskScreenshots`, `GoalScreenshots`, `DecisionScreenshots`, `ScreenshotDiary` füllen Beispieldaten für die heutigen Bilder. Sie hängen an den heutigen Ansichten und werden neu gebraucht.

## Was „ca.“ nur einmal betrifft
- `ApproxText.swift` steuert, wo „ca.“ steht und ab wann „sehr grob“ gilt (unter 300 kcal, Prüfer-Auflage). Das lässt sich zentral auf eine Stelle je Bildschirm umstellen.

## Empfehlung
- Neue schmale Oberfläche auf diesen Logik-Bausteinen bauen.
- Zuerst die Speicher-Aufrufe aus den Ansichten in Dienste ziehen. Das sind rund 90 Stellen, also ein kleiner, gut testbarer Schritt.
- Danach die Bildschirme nach der Cal-AI-Liste neu schreiben.
- Ausgeblendete Teile wie MacroFactor-Extras und Wochenplan bleiben im Code, damit nichts verloren geht.
