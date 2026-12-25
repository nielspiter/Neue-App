import SwiftUI
import SwiftData
import PhotoCore

/// Nur für automatische Bildschirmfotos in der CI (Startargumente, z. B. `-seedDemo YES -startTab progress`).
/// Im normalen Betrieb ohne Wirkung.
@MainActor
enum ScreenshotSupport {
    static var startTab: String? { UserDefaults.standard.string(forKey: "startTab") }

    /// `-shotGoal recomp` (mit `-shotStage 0`): Ziel im Fragebogen vorbelegt, damit Fragen sichtbar werden, die nur bei
    /// diesem Ziel kommen (Gesundheitsfrage beim Körperumbau, Prüfer 5.12.2026). Ohne das Argument wird eine frühere
    /// Vorbelegung wieder entfernt, damit sie nicht in andere Bilder wandert.
    static func seedOnboardingGoalIfRequested() {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: "shotStage") != nil else { return }
        let markerKey = "shotGoalSeeded"
        var answers = OnboardingStore.load()
        if let goal = defaults.string(forKey: "shotGoal"), !goal.isEmpty {
            answers["goal"] = goal
            OnboardingStore.save(answers)
            defaults.set(true, forKey: markerKey)
        } else if defaults.bool(forKey: markerKey) {
            answers["goal"] = nil
            OnboardingStore.save(answers)
            defaults.removeObject(forKey: markerKey)
        }
    }
    /// `-shotPending YES` (mit `-shotStage`): eine fertige, gesicherte Foto-Auswertung, die nach dem Start als Karte
    /// auf „Heute“ steht (P4, Bild für den Prüfer). Ohne das Argument werden Bild-Sicherungen wieder entfernt.
    static func seedPendingIfRequested() {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: "shotStage") != nil else { return }
        PendingStore.standard.removeAll()
        guard defaults.bool(forKey: "shotPending"),
              let json = Bundle.main.url(forResource: "DemoMeal", withExtension: "json").flatMap({ try? Data(contentsOf: $0) }),
              let output = try? JSONDecoder().decode(MealAnalysis.self, from: MealAnalysis.localizedDemo(json)),
              let photo = Bundle.main.url(forResource: "demo-scan", withExtension: "jpg").flatMap({ try? Data(contentsOf: $0) })
        else { return }
        PendingStore.standard.save(id: UUID(), started: Date().addingTimeInterval(-120), output: output, jpegs: [photo])
    }

    /// `-scrollTo meals`: „Heute“ gleich bei den Mahlzeiten nach Tageszeit.
    static var scrollTarget: String? { UserDefaults.standard.string(forKey: "scrollTo") }
    /// `-showWeekPlan YES`: Wochenplan gleich offen.
    static var showsWeekPlan: Bool { UserDefaults.standard.bool(forKey: "showWeekPlan") }
    /// `-showQuickAdd YES`: Blatt „Eintragen“ gleich offen; `-logTab scan|search|ai|quick|library` wählt den Reiter
    /// (gelesen in `LogTab.initial`), `-logDetail YES` öffnet den ersten Suchtreffer mit allen Nährwerten.
    static var showsQuickAdd: Bool { UserDefaults.standard.bool(forKey: "showQuickAdd") }
    /// `-foodSearch Skyr`: Lebensmittel-Suche gleich mit diesem Begriff (echte Antwort von Open Food Facts).
    nonisolated static var foodSearch: String? { UserDefaults.standard.string(forKey: "foodSearch") }
    /// `-shotPortion 1.5`: Ergebnis mit verschobenem Portionsregler (Beleg, dass die Zahlen mitgehen).
    nonisolated static var portion: Double? {
        let v = UserDefaults.standard.double(forKey: "shotPortion")
        return v > 0 ? v : nil
    }
    /// `-shotEaten half`: Ergebnis mit „Etwa die Hälfte“ gegessen (G-17).
    nonisolated static var eatenShare: EatenShare? { EatenShare(rawValue: UserDefaults.standard.string(forKey: "shotEaten") ?? "") }
    /// `-shotIdeasSkipped YES`: auf „Heute“ ist „Heute nichts vorschlagen“ gewählt (G-19).
    nonisolated static var ideasSkipped: Bool { UserDefaults.standard.bool(forKey: "shotIdeasSkipped") }
    /// `-showWeighIns YES`: im Fortschritt ist „Alle Wiegungen“ gleich offen (G-21).
    nonisolated static var showsWeighIns: Bool { UserDefaults.standard.bool(forKey: "showWeighIns") }
    /// `-shotReminderAsk YES`: Ergebnis zeigt die einmalige Erinnerungsfrage nach der ersten Mahlzeit.
    nonisolated static var asksReminder: Bool { UserDefaults.standard.bool(forKey: "shotReminderAsk") }
    /// `-weekOpenDish YES`: im Wochenplan ist das erste Gericht von heute aufgeklappt (Zutaten mit Mengen).
    static var opensFirstDish: Bool { UserDefaults.standard.bool(forKey: "weekOpenDish") }
    /// `-weekDay 2`: im Plan ist dieser Tag gewählt (0 = Montag), statt heute.
    nonisolated static var weekDay: Int? {
        UserDefaults.standard.object(forKey: "weekDay") == nil ? nil : UserDefaults.standard.integer(forKey: "weekDay")
    }
    /// `-weekRecipe chickenrice`: dieses Rezept ist gleich offen (Zutaten, Nährwerte, Zubereitung).
    nonisolated static var weekRecipe: String? { UserDefaults.standard.string(forKey: "weekRecipe") }
    /// `-openCalendar YES`: im Tagebuch ist der Kalender zum Springen auf einen früheren Tag gleich offen (mit `-startTab diary`).
    static var opensCalendar: Bool { UserDefaults.standard.bool(forKey: "openCalendar") }
    /// `-openCustomize YES`: auf „Heute“ ist „Übersicht anpassen“ gleich offen.
    static var opensCustomize: Bool { UserDefaults.standard.bool(forKey: "openCustomize") }
    /// `-showSources YES`: im Profil ist „Quellen und Methoden“ gleich offen.
    static var showsSources: Bool { UserDefaults.standard.bool(forKey: "showSources") }
    /// `-freshWeights YES`: nur zwei Wiegungen in den letzten Tagen, damit der Zähler bis zum ersten Abgleich zu sehen ist.
    static var freshWeights: Bool { UserDefaults.standard.bool(forKey: "freshWeights") }
    /// `-showHealth YES`: im Profil ist „Apple Health“ gleich offen.
    static var showsHealth: Bool { UserDefaults.standard.bool(forKey: "showHealth") }
    /// `-showProgram YES`: im Profil ist „Programm“ gleich offen.
    static var showsProgram: Bool { UserDefaults.standard.bool(forKey: "showProgram") }
    /// `-programStyle manual`: der Beispielplan bekommt diesen Programmstil.
    static var programStyle: ProgramStyle? { ProgramStyle(rawValue: UserDefaults.standard.string(forKey: "programStyle") ?? "") }

    static func seedIfRequested(context: ModelContext, planStore: PlanStore, badges: BadgeStore) {
        guard UserDefaults.standard.bool(forKey: "seedDemo") else { return }
        // GP-0374: eigener Beispielbestand des Entwurfs; ersetzt alles Frühere und braucht nichts vom Rest.
        if seedPlateDay(context: context, planStore: planStore) { return }
        clearPlateDay(context: context, planStore: planStore)
        defer { seedShotMeals(context: context) }
        seedBody(context: context)
        seedP6Body(context: context)
        seedDiaryPlanning(context: context)
        // Bilder 7i–7k: Wochenbudget, Zielverlauf, Rückblick (läuft auch, wenn unten früh zurückgegeben wird).
        defer { seedGoalExtras(context: context, planStore: planStore) }
        // Bilder des Abnehm-Modus (Prüfer 3.12.2026, Auflage 8): `-seedLose on|over|under`.
        defer { seedLoseIfRequested(context: context, planStore: planStore) }
        let existing = (try? context.fetchCount(FetchDescriptor<Meal>())) ?? 0
        let withED = UserDefaults.standard.bool(forKey: "seedED")
        // Läuft die Aufnahme über Mitternacht, liegen die Beispiel-Mahlzeiten von „heute“ schon gestern: Heute wieder
        // füllen, damit Bilder mit Schutz und zahlenarm einen gefüllten Tag zeigen (Urteil Aufgaben-1, Abschnitt 5).
        if existing > 0 { seedTodayIfEmpty(context: context) }
        // Schutz-Plan eines früheren Bilds (`-seedED YES`) nicht in Bilder ohne Schutzfall mitnehmen: sonst zeigten
        // 12c, 12f und 12h („zahlenarm“) den Schutzfall, und die Bildpaare waren gleich (Urteil Aufgaben-1).
        let staleProtection: Bool = !withED && Protection(plan: planStore.plan).isActive
        // Ebenso einen Abnehm-Plan früherer Bilder (`-seedLose`) nicht in andere Bilder mitnehmen.
        let staleLose: Bool = loseSituation == nil
            && ((planStore.plan?.isLosing ?? false) || UserDefaults.standard.bool(forKey: loseSeededKey))
        guard existing == 0 || withED || freshWeights || programStyle != nil || staleProtection || staleLose else { return }
        UserDefaults.standard.removeObject(forKey: loseSeededKey)
        UserDefaults.standard.removeObject(forKey: LoseEndedNotice.storageKey)
        UserDefaults.standard.removeObject(forKey: FastLossRaiseNote.storageKey)
        UserDefaults.standard.removeObject(forKey: SafetyNotice.storageKey)
        UserDefaults.standard.removeObject(forKey: SafetyNotice.belowCurrentShownKey)
        let year = Calendar.current.component(.year, from: .now) - 27
        let plan = GainPlan.make(
            from: OnboardingAnswers(values: [
                "goal": "both", "sex": "male", "birthYear": String(year), "height": "182",
                "weight": "66", "target": "74", "activity": "medium", "trainingDays": "4",
                // `-seedED YES`: Antwort „Essstörung in der Vorgeschichte“, damit die Hilfe-Karte auf ein Foto kommt.
                "edHistory": withED ? "yes" : "no"
            ]),
            now: Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
        )
        var withTraining = plan
        // Trainingstage Mo, Mi, Fr mit 250 kcal mehr: zeigt Wochentage mit eigenem Ziel auf Profil und Wochenplan.
        withTraining.trainingWeekdays = [2, 4, 6]
        withTraining.trainingExtraKcal = 250
        if let style = programStyle {
            // Programm-Bild: Stil mit eigenen Zielen je Wochentag, Startwerte aus dem Plan.
            withTraining.setStyle(style, now: calendar30DaysAgo())
            withTraining.setSameTargetsEveryDay(false, from: 2)
        }
        planStore.plan = withTraining
        let calendar = Calendar.current
        // Zähler-Bild: Wiegungen früherer Bildschirmfotos auf demselben Simulator ersetzen, sonst ist schon ein Abgleich möglich.
        if freshWeights, existing > 0 {
            try? context.delete(model: WeightEntry.self)
            for (offset, kg) in [(-4, 66.0), (-1, 66.3)] {
                context.insert(WeightEntry(date: calendar.date(byAdding: .day, value: offset, to: .now) ?? .now, kg: kg))
            }
            return
        }
        // Hilfe-Karte: nur der Plan wird ersetzt, Mahlzeiten aus früheren Bildschirmfotos bleiben.
        guard existing == 0 else { return }
        // Mittags eine Foto-Schätzung mit mittlerer Sicherheit: zeigt auf allen Bildern, dass sie als Spanne mitläuft.
        let samples: [(Int, Int, String, Double, Double, String, String, Meal.Origin)] = [
            (0, 8, "Haferflocken mit Banane und Erdnussbutter", 640, 22, "demo-oats", "high", .photo),
            (0, 13, "Tofu-Pfanne mit Gemüse", 620, 38, "demo-tofu", "medium", .photo),
            (0, 16, "Skyr mit Beeren", 260, 24, "", "high", .package)
        ]
        for dayOffset in 0..<6 {
            for sample in samples {
                guard dayOffset > 0 || sample.0 == 0 else { continue }
                let day = calendar.date(byAdding: .day, value: -dayOffset, to: .now) ?? .now
                let date = calendar.date(bySettingHour: sample.1, minute: 15, second: 0, of: day) ?? day
                // Frühere Tage mit anderen Portionen, damit nicht jeder Tag dieselbe Summe zeigt (Gegenprüfung 29.11.).
                let factor = [1.0, 1.2, 0.85, 1.1, 0.9, 1.25][dayOffset]
                let kcal = (sample.3 * (dayOffset == 0 ? 1 : factor) / 10).rounded() * 10
                let range = sample.7 == .photo ? MealEstimate.range(kcal: kcal, confidence: Confidence(sample.6), mixedDish: false) : (low: 0.0, high: 0.0)
                let protein = (sample.4 * kcal / sample.3).rounded()
                // Eiweiß der Foto-Schätzungen ebenfalls als Spanne, gleiche Regel wie im Ergebnis.
                let proteinRange = sample.7 == .photo ? MealEstimate.proteinRange(protein: protein, confidence: Confidence(sample.6), mixedDish: false) : (low: 0.0, high: 0.0)
                let meal = Meal(date: date, name: sample.2, kcal: kcal, protein: protein, carbs: kcal * 0.12, fat: kcal * 0.03,
                                confidence: sample.6, photo: demoPhoto(sample.5), origin: sample.7, kcalLow: range.low, kcalHigh: range.high,
                                proteinLow: proteinRange.low, proteinHigh: proteinRange.high)
                // Packungs-Eintrag mit weiteren Nährwerten aus der Datenbank (Nährstoff-Übersicht, Bilder 7a/7b);
                // die Foto-Schätzungen bleiben ehrlich ohne.
                if sample.7 == .package { meal.micros = demoMicros(factor: kcal / sample.3) }
                context.insert(meal)
                // Ein Favorit (Skyr von heute): zeigt den Stern vorn unter „Oft gegessen“.
                if dayOffset == 0, sample.7 == .package { context.insert(FavoriteMeal(from: meal)) }
            }
        }
        if freshWeights {
            // Zähler „Erster Abgleich in … Tagen“: erste Wiegung vor 4 Tagen, die zweite gestern.
            for (offset, kg) in [(-4, 66.0), (-1, 66.3)] {
                context.insert(WeightEntry(date: calendar.date(byAdding: .day, value: offset, to: .now) ?? .now, kg: kg))
            }
        } else {
            for week in 0..<5 {
                let date = calendar.date(byAdding: .day, value: -30 + week * 7, to: .now) ?? .now
                context.insert(WeightEntry(date: date, kg: 66 + Double(week) * 0.45))
            }
        }
        context.insert(BodyMeasure(date: calendar.date(byAdding: .day, value: -28, to: .now) ?? .now, arm: 31.5, chest: 92, waist: 76, thigh: 51))
        context.insert(BodyMeasure(date: calendar.date(byAdding: .day, value: -1, to: .now) ?? .now, arm: 33, chest: 95, waist: 77, thigh: 53.5))
        // Ein eigenes Gericht für „Meine Gerichte“ im Blatt „Schnell eintragen“.
        let shotDish = OwnDish(name: T("shot.dish"), portions: 4, items: [
            OwnDishMath.item(name: T("shot.dish.rice"), grams: 300, kcal100: 350, protein100: 7),
            MealItem(name: T("shot.dish.mince"), grams: 500, kcal: 1250, protein: 100, carbs: 0, fat: 95),
            OwnDishMath.item(name: T("shot.dish.beans"), grams: 400, kcal100: 90, protein100: 6)
        ])
        // Zubereitung (P3 Nr. 16) für das Bild `p3-gericht-schritte`.
        shotDish.steps = [T("p3.shot.step1"), T("p3.shot.step2"), T("p3.shot.step3")]
        context.insert(shotDish)
        seedOwnFoods(context: context)
        // Fortschrittsfotos für den Vergleich: neutrale Beispielbilder ohne Person (Gegenprüfung 29.11.), deutlich beschriftet.
        for (offset, shade) in [(-28, 0.55), (-1, 0.75)] {
            if let jpeg = neutralSample(shade: shade, label: T("photos.sample")), let name = ProgressPhotoFiles.standard.save(jpeg) {
                context.insert(ProgressPhoto(date: calendar.date(byAdding: .day, value: offset, to: .now) ?? .now, fileName: name))
            }
        }
        seedBody(context: context)
        try? context.save()
        Achievements.evaluate(context: context, badges: badges, plan: withTraining)
        badges.justUnlocked = nil
    }

    /// Die drei Beispiel-Mahlzeiten von heute, falls heute noch nichts eingetragen ist (gleiche Werte wie beim ersten
    /// Füllen, Tag 0).
    /// `-seedLose on|over|under|underdays|fast|goal|maintain`: Plan „Abnehmen“ (90 auf 80 kg, seit 30 Tagen), Wiegungen
    /// mit ruhigem Abwärtstrend und heute gegessen etwa im Ziel, deutlich darüber oder deutlich darunter.
    /// `underdays`: drei Tage zuvor deutlich unter der Untergrenze (Karte „sehr wenig“). `fast`: 5 kg in 30 Tagen (Satz
    /// zu schneller Abnahme im Abgleich). `goal`: Ziel 88 kg, Trend schon darunter (Abnehmen endet von selbst).
    /// `maintain`: Plan „Halten“ ohne Gesundheits-Antwort (Abfrage vor dem Start, mit `-shotLoseOffer YES`).
    /// `recomp`: wie `maintain`, mit dem Ziel Körperumbau (Paket Körperumbau).
    static var loseSituation: String? { UserDefaults.standard.string(forKey: "seedLose") }
    /// Merker, dass ein Plan aus `-seedLose` stammt (auch wenn er inzwischen auf Halten steht).
    static let loseSeededKey = "shot.loseSeeded"

    static func seedLoseIfRequested(context: ModelContext, planStore: PlanStore) {
        guard let situation = loseSituation else { return }
        let calendar = Calendar.current
        let year = calendar.component(.year, from: .now) - 34
        let start: Date = calendar.date(byAdding: .day, value: -30, to: .now) ?? .now
        // `recomp` (Paket Körperumbau): wie `maintain`, nur mit dem Ziel Körperumbau.
        let recomp: Bool = situation == RecompGoal.raw
        let maintain: Bool = situation == "maintain" || recomp
        let target: String = situation == "goal" ? "88" : "80"
        let goal: String = recomp ? RecompGoal.raw : (maintain ? "maintain" : "lose")
        var answers: [String: String] = [
            "goal": goal, "sex": "male", "birthYear": String(year), "height": "180",
            "weight": "90", "target": maintain ? "90" : target, "activity": "medium", "trainingDays": "2", "edHistory": "no"
        ]
        // Körperumbau: Gesundheitsfrage wie im Fragebogen mit „Nichts davon“ beantwortet (Eiweiß auf der höheren Stufe).
        if !maintain || recomp { answers["loseHealth"] = LoseHealthCheck.none }
        let plan = GainPlan.make(from: OnboardingAnswers(values: answers), now: start)
        planStore.plan = plan
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: loseSeededKey)
        defaults.removeObject(forKey: LoseEndedNotice.storageKey)
        defaults.removeObject(forKey: FastLossRaiseNote.storageKey)
        defaults.removeObject(forKey: SafetyNotice.storageKey)
        defaults.removeObject(forKey: SafetyNotice.belowCurrentShownKey)
        if maintain && !recomp {
            defaults.removeObject(forKey: LoseHealthCheck.storageKey)
        } else {
            defaults.set(LoseHealthCheck.none, forKey: LoseHealthCheck.storageKey)
        }
        // Abnahme in 30 Tagen: ruhig 0,4 kg je Woche, „fast“ 5 kg, „goal“ 3,4 kg (Trend unter dem Ziel 88 kg), Halten flach.
        let totalLoss: Double = maintain ? 0 : situation == "fast" ? 5 : situation == "goal" ? 3.4 : 0.4 * 30 / 7
        try? context.delete(model: WeightEntry.self)
        for offset in stride(from: 30, through: 0, by: -2) {
            let kg: Double = ((90 - totalLoss * Double(30 - offset) / 30) * 10).rounded() / 10
            context.insert(WeightEntry(date: calendar.date(byAdding: .day, value: -offset, to: .now) ?? .now, kg: kg))
        }
        let today: Date = calendar.startOfDay(for: .now)
        let end: Date = calendar.date(byAdding: .day, value: 1, to: today) ?? .now
        // Die letzten vier Wochen und heute neu: frühere Tage etwa im Ziel (sonst stünde der Hinweis „sehr wenig“ da).
        let from: Date = calendar.date(byAdding: .day, value: -27, to: today) ?? today
        let old = (try? context.fetch(FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= from && $0.date < end }))) ?? []
        old.forEach { context.delete($0) }
        let parts: [(Int, String, Double, Double)] = [
            (8, "Haferflocken mit Beeren", 0.25, 30), (13, "Hähnchen mit Reis und Gemüse", 0.4, 55),
            (19, "Linsensuppe mit Brot", 0.35, 40)
        ]
        for offset in 0...27 {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            var share: Double = offset > 0 ? [0.96, 1.03, 0.99, 0.94, 1.05, 0.98, 1.0][(offset - 1) % 7]
                : situation == "over" ? 1.2 : situation == "under" ? 0.55 : 0.97
            if situation == "underdays", (1...3).contains(offset) { share = 0.45 }
            let total: Double = plan.kcalTarget * share
            for part in parts {
                let date: Date = calendar.date(bySettingHour: part.0, minute: 10, second: 0, of: day) ?? day
                context.insert(Meal(date: date, name: part.1, kcal: (total * part.2 / 10).rounded() * 10, protein: part.3))
            }
        }
        try? context.save()
    }

    /// Kennungen der Zusatz-Mahlzeiten eines Bilds; der nächste Start entfernt sie wieder.
    private static let shotMealsKey = "shot.addedMeals"

    /// GP-0371: `-shotMeals over` (Tag über dem Ziel), `inside` (Tag im Sollbereich), `many` (viele kleine Mahlzeiten), `often` (an den Vortagen um diese
    /// Uhrzeit, für „Oft um diese Zeit“). Nur Bildschirmfotos (`seedDemo`).
    static func seedShotMeals(context: ModelContext, now: Date = .now) {
        let defaults = UserDefaults.standard
        let old: Set<String> = Set(defaults.stringArray(forKey: shotMealsKey) ?? [])
        if !old.isEmpty, let all = try? context.fetch(FetchDescriptor<Meal>()) {
            for meal in all where old.contains(meal.id.uuidString) { context.delete(meal) }
        }
        defaults.removeObject(forKey: shotMealsKey)
        let calendar = Calendar.current
        var added: [Meal] = []
        switch defaults.string(forKey: "shotMeals") {
        case "over":
            for (hour, name, kcal, protein) in [(18, "Lachs mit Kartoffeln", 980.0, 48.0), (20, "Nudeln mit Pesto", 1_100.0, 32.0)] {
                let date: Date = calendar.date(bySettingHour: hour, minute: 10, second: 0, of: now) ?? now
                added.append(Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: kcal * 0.1, fat: kcal * 0.04))
            }
        case "inside":
            // GP-0373: Tag im Zielbereich (Beispielziel rund 2.840 kcal, davon sind rund 1.500 schon gegessen).
            for (hour, name, kcal, protein) in [(18, "Lachs mit Kartoffeln", 820.0, 44.0), (20, "Skyr mit Beeren", 600.0, 38.0)] {
                let date: Date = calendar.date(bySettingHour: hour, minute: 10, second: 0, of: now) ?? now
                added.append(Meal(date: date, name: name, kcal: kcal, protein: protein, carbs: kcal * 0.1, fat: kcal * 0.04))
            }
        case "many":
            let names: [String] = ["Banane", "Joghurt", "Käsebrot", "Apfel", "Nüsse", "Milchkaffee", "Müsliriegel"]
            for (index, name) in names.enumerated() {
                let date: Date = calendar.date(bySettingHour: 9 + index, minute: 40, second: 0, of: now) ?? now
                let kcal: Double = 90 + Double(index % 4) * 40
                added.append(Meal(date: date, name: name, kcal: kcal, protein: 5, carbs: 15, fat: 4))
            }
        case "often":
            for offset in 1...4 {
                let date: Date = calendar.date(byAdding: .day, value: -offset, to: now) ?? now
                added.append(Meal(date: date, name: "Vollkornbrot mit Käse", kcal: 380, protein: 18, carbs: 40, fat: 16))
                if offset > 1 { added.append(Meal(date: date, name: "Milchkaffee", kcal: 90, protein: 5, carbs: 8, fat: 4)) }
            }
        default: return
        }
        added.forEach { context.insert($0) }
        defaults.set(added.map(\.id.uuidString), forKey: shotMealsKey)
    }

    static func seedTodayIfEmpty(context: ModelContext) {
        let calendar = Calendar.current
        let start: Date = calendar.startOfDay(for: .now)
        let end: Date = calendar.date(byAdding: .day, value: 1, to: start) ?? .now
        var descriptor = FetchDescriptor<Meal>(predicate: #Predicate<Meal> { $0.date >= start && $0.date < end })
        descriptor.fetchLimit = 1
        let today: Int = (try? context.fetchCount(descriptor)) ?? 0
        guard today == 0 else { return }
        let samples: [(Int, String, Double, Double, String, String, Meal.Origin)] = [
            (8, "Haferflocken mit Banane und Erdnussbutter", 640, 22, "demo-oats", "high", .photo),
            (13, "Tofu-Pfanne mit Gemüse", 620, 38, "demo-tofu", "medium", .photo),
            (16, "Skyr mit Beeren", 260, 24, "", "high", .package)
        ]
        for sample in samples {
            let date: Date = calendar.date(bySettingHour: sample.0, minute: 15, second: 0, of: start) ?? start
            let isPhoto: Bool = sample.6 == .photo
            let level = Confidence(sample.5)
            let range: (low: Double, high: Double) = isPhoto
                ? MealEstimate.range(kcal: sample.2, confidence: level, mixedDish: false) : (low: 0.0, high: 0.0)
            let proteinRange: (low: Double, high: Double) = isPhoto
                ? MealEstimate.proteinRange(protein: sample.3, confidence: level, mixedDish: false) : (low: 0.0, high: 0.0)
            let meal = Meal(date: date, name: sample.1, kcal: sample.2, protein: sample.3, carbs: sample.2 * 0.12,
                            fat: sample.2 * 0.03, confidence: sample.5, photo: demoPhoto(sample.4), origin: sample.6,
                            kcalLow: range.low, kcalHigh: range.high, proteinLow: proteinRange.low,
                            proteinHigh: proteinRange.high)
            if sample.6 == .package { meal.micros = demoMicros(factor: 1) }
            context.insert(meal)
        }
        try? context.save()
    }

    /// Beispielwerte für 250 g Skyr mit Beeren (Größenordnung laut Packung), mal Portionsfaktor.
    private static func demoMicros(factor: Double) -> [String: Double] {
        let base: [String: Double] = [
            "sugars": 14, "saturated-fat": 0.4, "fiber": 2.5, "salt": 0.2, "sodium": 80,
            "potassium": 380, "calcium": 290, "magnesium": 30, "phosphorus": 400, "iodine": 40,
            "vitamin-b2": 0.4, "vitamin-b12": 1.2, "vitamin-c": 12
        ]
        return NutrientStorage.scale(base, factor)
    }

    /// Körper-Beispiele (Körperfett, weitere Maße, Zyklus), unabhängig von früheren Bildschirmfotos auf demselben Simulator.
    private static func seedBody(context: ModelContext) {
        let calendar = Calendar.current
        func daysAgo(_ n: Int) -> Date { calendar.date(byAdding: .day, value: -n, to: .now) ?? .now }
        if ((try? context.fetchCount(FetchDescriptor<BodyFatEntry>())) ?? 0) == 0 {
            for (offset, percent) in [(28, 14.2), (14, 14.6), (1, 15.1)] {
                context.insert(BodyFatEntry(date: daysAgo(offset), percent: percent, method: .scale))
            }
        }
        // Weitere Stellen an den beiden Beispiel-Messungen (ältere Bildschirmfotos haben nur vier).
        let measures = (try? context.fetch(FetchDescriptor<BodyMeasure>(sortBy: [SortDescriptor(\.date)]))) ?? []
        if measures.count >= 2, measures.allSatisfy({ $0.neck == 0 }) {
            let extra: [(MeasureChange.Part, Double, Double)] = [(.neck, 37, 38), (.shoulders, 112, 115.5), (.hips, 94, 95.5),
                                                                 (.calfLeft, 36, 36.5), (.calfRight, 36.5, 37)]
            for (part, first, last) in extra {
                measures[0].set(part, first)
                measures[measures.count - 1].set(part, last)
            }
        }
        // Zyklus nur, wenn er für das Bildschirmfoto eingeschaltet ist (`-gain.cycle.enabled YES`).
        if UserDefaults.standard.bool(forKey: BodyMath.cycleEnabledKey),
           ((try? context.fetchCount(FetchDescriptor<CycleDay>())) ?? 0) == 0 {
            for offset in [33, 32, 31, 30, 5, 4, 3, 2] {
                context.insert(CycleDay(day: calendar.startOfDay(for: daysAgo(offset))))
            }
        }
        try? context.save()
    }

    /// Paket P6 (Bilder `p6-…`): `-p6PhotoAngle side|back` legt Beispielbilder von der Seite und von hinten an,
    /// `-p6Measures YES` füllt die neuen Messstellen an den beiden Beispiel-Messungen. Ohne die Schalter ändert sich nichts.
    private static func seedP6Body(context: ModelContext) {
        let calendar = Calendar.current
        func daysAgo(_ n: Int) -> Date { calendar.date(byAdding: .day, value: -n, to: .now) ?? .now }
        if p6PhotoAngle != nil {
            let photos: [ProgressPhoto] = (try? context.fetch(FetchDescriptor<ProgressPhoto>())) ?? []
            for angle in [ProgressPhotoAngle.side, ProgressPhotoAngle.back] where !photos.contains(where: { $0.photoAngle == angle }) {
                for (offset, shade) in [(28, 0.5), (1, 0.7)] {
                    let label: String = T("photos.sample") + " · " + angle.title
                    if let jpeg = neutralSample(shade: shade, label: label), let name = ProgressPhotoFiles.standard.save(jpeg) {
                        context.insert(ProgressPhoto(date: daysAgo(offset), fileName: name, angle: angle))
                    }
                }
            }
        }
        if UserDefaults.standard.bool(forKey: "p6Measures") {
            let measures = (try? context.fetch(FetchDescriptor<BodyMeasure>(sortBy: [SortDescriptor(\.date)]))) ?? []
            if measures.count >= 2, measures.allSatisfy({ $0.upperArmLeftFlexed == 0 }) {
                let extra: [(MeasureChange.Part, Double, Double)] = [
                    (.underChest, 88, 90), (.upperArmLeftFlexed, 34.5, 36), (.upperArmRightFlexed, 35, 36.5),
                    (.upperAbdomen, 78, 79), (.lowerAbdomen, 80, 81.5), (.ankleLeft, 22, 22), (.ankleRight, 22, 22.5)
                ]
                for (part, first, last) in extra {
                    measures[0].set(part, first)
                    measures[measures.count - 1].set(part, last)
                }
            }
        }
        try? context.save()
    }

    private static func calendar30DaysAgo() -> Date {
        Calendar.current.date(byAdding: .day, value: -30, to: .now) ?? .now
    }

    /// Schlichtes Beispielbild ohne Person: Farbverlauf, Rahmen wie ein Spiegel und die Aufschrift „Beispielbild“.
    private static func neutralSample(shade: Double, label: String) -> Data? {
        let size = CGSize(width: 600, height: 800)
        let image = UIGraphicsImageRenderer(size: size).image { ctx in
            let colors = [UIColor(white: shade, alpha: 1).cgColor, UIColor(red: 1, green: 0.62, blue: 0.4, alpha: 1).cgColor] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                ctx.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])
            }
            let frame = UIBezierPath(roundedRect: CGRect(x: 120, y: 90, width: 360, height: 560), cornerRadius: 40)
            UIColor.white.withAlphaComponent(0.55).setStroke()
            frame.lineWidth = 14
            frame.stroke()
            let text = NSAttributedString(string: label, attributes: [
                .font: UIFont.systemFont(ofSize: 44, weight: .semibold), .foregroundColor: UIColor.white
            ])
            let box = text.size()
            text.draw(at: CGPoint(x: (size.width - box.width) / 2, y: 700))
        }
        return image.jpegData(compressionQuality: 0.8)
    }

    /// Echte Beispielfotos (frei nutzbar, Quelle in `Resources/DemoPhotos/LIZENZEN.md`), falls im Paket vorhanden.
    private static func demoPhoto(_ name: String) -> Data? {
        guard let url = Bundle.main.url(forResource: name, withExtension: "jpg") else { return nil }
        return try? Data(contentsOf: url)
    }
}

// MARK: - Schutz und Voreinstellungen (Navigationskarte 4.1, F5; Bilder 12a–12k)

extension ScreenshotSupport {
    /// `-openLink AD-ZAHL`: beim Start diesen Direktlink öffnen (geprüft wie `gainplate://open/<ID>`).
    nonisolated static var openLink: ScreenID? { ScreenID(rawValue: UserDefaults.standard.string(forKey: "openLink") ?? "") }
    /// `-weighSaved YES`: „Gewicht eintragen“ zeigt den Zustand nach dem Speichern (Bild 12j).
    nonisolated static var showsWeighSaved: Bool { UserDefaults.standard.bool(forKey: "weighSaved") }
    /// `-weighBasis YES`: danach gleich „Im Wochen-Abgleich ansehen“ (Bild 12k).
    nonisolated static var opensWeighSavedBasis: Bool { UserDefaults.standard.bool(forKey: "weighBasis") }
    /// Paket P6: `-p6PhotoAngle side|back|front` zeigt die Fortschrittsfotos dieses Winkels (Bild `p6-fotos-winkel`).
    nonisolated static var p6PhotoAngle: ProgressPhotoAngle? {
        ProgressPhotoAngle(rawValue: UserDefaults.standard.string(forKey: "p6PhotoAngle") ?? "")
    }
}
