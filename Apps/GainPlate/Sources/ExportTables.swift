import Foundation
import SwiftUI
import SwiftData

// Paket P5, Nr. 29 (Vorbild MacroFactor „Datenexport“ 178, 179): komplette Tabelle mit freiem Zeitraum.
// Eine Zeile je Tag mit Daten: Essen (Summen wie im Tagebuch, mit „ca.“ bei Schätzungen), Gewicht und Trend,
// Verbrauch (nur aus Waage und Tagebuch gerechnet, als Spanne), Ziele des Tages, Körperfett, Maße und weitere
// Nährwerte. Zyklus-Tage kommen nie in den Export (APP.md). Immer frei, auch ohne Abo. Reine Rechnung ohne Ansicht,
// damit die Tests sie festhalten; die Bedienung steht unten in `FullExportControls`.

/// Freier Zeitraum: erster und letzter Tag, beide eingeschlossen (Tagesbeginn).
struct ExportRange: Equatable {
    let from: Date
    let to: Date

    /// Reihenfolge egal: der frühere Tag wird Anfang. Beide auf Tagesbeginn.
    static func make(_ a: Date, _ b: Date, calendar: Calendar = .current) -> ExportRange {
        let first: Date = calendar.startOfDay(for: min(a, b))
        let last: Date = calendar.startOfDay(for: max(a, b))
        return ExportRange(from: first, to: last)
    }

    /// Ende des letzten Tages (ausschließlich).
    func end(calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: 1, to: to) ?? to
    }

    func contains(_ date: Date, calendar: Calendar = .current) -> Bool {
        date >= from && date < end(calendar: calendar)
    }

    /// Anzahl Kalendertage im Zeitraum.
    func dayCount(calendar: Calendar = .current) -> Int {
        (calendar.dateComponents([.day], from: from, to: to).day ?? 0) + 1
    }
}

/// Teile der kompletten Tabelle (alle ab Werk an).
enum ExportPart: String, CaseIterable, Identifiable {
    case food, weight, expenditure, targets, bodyFat, measures, nutrients
    var id: String { rawValue }

    var title: String {
        switch self {
        case .food: return T("p5.export.part.food")
        case .weight: return T("p5.export.part.weight")
        case .expenditure: return T("p5.export.part.expenditure")
        case .targets: return T("p5.export.part.targets")
        case .bodyFat: return T("p5.export.part.bodyFat")
        case .measures: return T("p5.export.part.measures")
        case .nutrients: return T("p5.export.part.nutrients")
        }
    }
}

/// Alles, was die komplette Tabelle braucht, ohne SwiftData-Abfragen (die Tests bauen es frei).
struct FullExportInput {
    var meals: [Meal] = []
    var weights: [(date: Date, kg: Double)] = []
    var bodyFat: [(date: Date, percent: Double)] = []
    var measures: [(date: Date, values: [MeasureChange.Part: Double])] = []
    var plan: GainPlan? = nil
    var goalRecords: [GoalRecord] = []
    var incompleteDays: Set<String> = []
    var expenditureSettings: ExpenditureSettings = ExpenditureSettings()
}

enum FullExport {
    /// Bis zu so vielen Tagen rechnet der Export den Verbrauch Tag für Tag (sonst je Woche ein Wert, damit es schnell bleibt).
    static let dailyExpenditureLimit = 400

    static func fileName(_ range: ExportRange) -> String {
        "\(AppName.display)-\(dayString(range.from))-\(dayString(range.to)).csv"
    }

    /// Ziele eines Tages: Liegt nach dem Tag noch eine Änderung im Zielverlauf, gilt das damalige kcal-Ziel aus dem
    /// Verlauf (Eiweiß kennt der Verlauf nicht, dann leer). Sonst gilt der heutige Plan mit seinen Zielen je Tag.
    /// Vor dem ersten Plan gibt es kein Ziel.
    static func targets(on day: Date, plan: GainPlan?, records: [GoalRecord],
                        calendar: Calendar = .current) -> (kcal: Double?, protein: Double?) {
        let start: Date = calendar.startOfDay(for: day)
        let end: Date = calendar.date(byAdding: .day, value: 1, to: start) ?? start
        let sorted: [GoalRecord] = records.sorted { $0.date < $1.date }
        let current: GoalRecord? = sorted.last(where: { $0.date < end })
        if let current, let latest = sorted.last, current.id != latest.id {
            return (kcal: current.kcalTarget > 0 ? current.kcalTarget : nil, protein: nil)
        }
        guard let plan else {
            if let current { return (kcal: current.kcalTarget > 0 ? current.kcalTarget : nil, protein: nil) }
            return (kcal: nil, protein: nil)
        }
        if current == nil && start < calendar.startOfDay(for: plan.startDate) { return (kcal: nil, protein: nil) }
        let t = plan.targets(on: start, calendar: calendar)
        return (kcal: t.kcal, protein: t.protein)
    }

    /// Trendwert am Ende eines Tages: letzter geglätteter Wert bis dahin (nil vor der ersten Wiegung).
    static func trend(on day: Date, in trend: [(date: Date, kg: Double)], calendar: Calendar = .current) -> Double? {
        let end: Date = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: day)) ?? day
        return trend.last(where: { $0.date < end })?.kg
    }

    /// Nährstoffe, die im Zeitraum bei mindestens einem Eintrag bekannt sind, in der Reihenfolge des Katalogs.
    static func nutrientKeys(_ entries: [NutrientEntry]) -> [String] {
        var known = Set<String>()
        for entry in entries { known.formUnion(entry.micros.keys) }
        return NutrientCatalog.all.map(\.key).filter { known.contains($0) }
    }

    /// Gemessene Stellen im Zeitraum, in der Reihenfolge der Maße.
    static func measureParts(_ list: [(date: Date, values: [MeasureChange.Part: Double])]) -> [MeasureChange.Part] {
        var used = Set<MeasureChange.Part>()
        for item in list { used.formUnion(item.values.filter { $0.value > 0 }.keys) }
        return MeasureChange.Part.allCases.filter { used.contains($0) }
    }

    /// Kopfzeile und Zeilen der kompletten Tabelle (Spalten mit „;“ getrennt, wie der bisherige Export).
    static func rows(_ input: FullExportInput, range: ExportRange, parts: Set<ExportPart>,
                     now: Date = .now, calendar: Calendar = .current) -> [[String]] {
        let inRange: (Date) -> Bool = { range.contains($0, calendar: calendar) }
        let meals: [Meal] = input.meals.filter { inRange($0.date) }
        let weights = input.weights.filter { $0.kg > 0 && inRange($0.date) }
        let bodyFat = input.bodyFat.filter { $0.percent > 0 && inRange($0.date) }
        let measures = input.measures.filter { inRange($0.date) }
        let entries: [NutrientEntry] = parts.contains(.nutrients) ? meals.map { NutrientEntry($0) } : []
        let keys: [String] = parts.contains(.nutrients) ? Self.nutrientKeys(entries) : []
        let shownParts: [MeasureChange.Part] = parts.contains(.measures) ? Self.measureParts(measures) : []

        // Kopfzeile
        var header: [String] = [T("export.col.date")]
        if parts.contains(.food) {
            header += ["kcal", "\(T("macro.protein")) g", "\(T("macro.carbs")) g", "\(T("macro.fat")) g", T("export.col.meals")]
        }
        if parts.contains(.weight) { header += [T("p5.export.col.weight") + " kg", T("p5.export.col.trend") + " kg"] }
        if parts.contains(.expenditure) { header += [T("p5.export.col.expLow") + " kcal", T("p5.export.col.expHigh") + " kcal"] }
        if parts.contains(.targets) { header += [T("p5.export.col.kcalTarget") + " kcal", T("p5.export.col.proteinTarget") + " g"] }
        if parts.contains(.bodyFat) { header.append(T("p5.export.col.bodyFat") + " %") }
        for part in shownParts { header.append(clean(part.title) + " cm") }
        for key in keys {
            let unit: String = NutrientCatalog.spec(key)?.unit.symbol ?? ""
            header.append(clean(NutrientCatalog.spec(key).map(NutrientCatalog.title) ?? key) + " " + unit)
        }
        if !keys.isEmpty { header.append(T("p5.export.col.nutrientBasis")) }

        // Tage mit irgendeinem Eintrag in den gewählten Teilen.
        var days = Set<Date>()
        if parts.contains(.food) || parts.contains(.nutrients) || parts.contains(.targets) || parts.contains(.expenditure) {
            for m in meals { days.insert(calendar.startOfDay(for: m.date)) }
        }
        if parts.contains(.weight) || parts.contains(.expenditure) { for w in weights { days.insert(calendar.startOfDay(for: w.date)) } }
        if parts.contains(.bodyFat) { for b in bodyFat { days.insert(calendar.startOfDay(for: b.date)) } }
        if !shownParts.isEmpty { for m in measures { days.insert(calendar.startOfDay(for: m.date)) } }

        let mealsByDay: [Date: [Meal]] = Dictionary(grouping: meals) { calendar.startOfDay(for: $0.date) }
        let entriesByDay: [Date: [NutrientEntry]] = Dictionary(grouping: entries) { calendar.startOfDay(for: $0.date) }
        let weightsByDay = Dictionary(grouping: weights) { calendar.startOfDay(for: $0.date) }
        let fatByDay = Dictionary(grouping: bodyFat) { calendar.startOfDay(for: $0.date) }
        let measuresByDay = Dictionary(grouping: measures) { calendar.startOfDay(for: $0.date) }

        // Trend und Verbrauch aus der ganzen Geschichte (auch vor dem Zeitraum), ab der gewählten neuen Basis.
        let intakeAll: [IntakeDay] = IntakeDay.make(meals: input.meals, incompleteDays: input.incompleteDays, calendar: calendar)
        let allWeights = input.weights.filter { $0.kg > 0 }
        let basis = input.expenditureSettings.filter(intake: intakeAll, weights: allWeights, calendar: calendar)
        let trendLine: [(date: Date, kg: Double)] = parts.contains(.weight) ? WeightTrend.smooth(basis.weights) : []
        var expenditure: [Date: (low: Double, high: Double)] = [:]
        if parts.contains(.expenditure) {
            let step: Int = range.dayCount(calendar: calendar) > dailyExpenditureLimit ? 7 : 1
            let last: Date = min(range.end(calendar: calendar).addingTimeInterval(-1), now)
            for h in Expenditure.history(intake: basis.intake, weights: basis.weights, from: range.from, now: last,
                                         step: step, calendar: calendar) {
                expenditure[calendar.startOfDay(for: h.date)] = (low: h.low, high: h.high)
            }
        }

        var out: [[String]] = [header]
        for day in days.sorted() {
            var row: [String] = [Self.dayString(day, calendar: calendar)]
            let dayMeals: [Meal] = mealsByDay[day] ?? []
            if parts.contains(.food) {
                if dayMeals.isEmpty {
                    row += ["", "", "", "", ""]
                } else {
                    let total = dayMeals.totals
                    let estimate: Bool = dayMeals.hasEstimates
                    row += [ApproxDisplay.exportCell(total.kcal, estimate: estimate, isKcal: true),
                            ApproxDisplay.exportCell(total.protein, estimate: dayMeals.hasProteinEstimates, isKcal: false),
                            ApproxDisplay.exportCell(total.carbs, estimate: estimate, isKcal: false),
                            ApproxDisplay.exportCell(total.fat, estimate: estimate, isKcal: false),
                            String(dayMeals.filter { !$0.isDaySummary }.count)]
                }
            }
            if parts.contains(.weight) {
                let weight = (weightsByDay[day] ?? []).max { $0.date < $1.date }
                row.append(weight.map { Self.decimal($0.kg) } ?? "")
                row.append(Self.trend(on: day, in: trendLine, calendar: calendar).map(Self.decimal) ?? "")
            }
            if parts.contains(.expenditure) {
                if let e = expenditure[day] {
                    row += [String(Int(e.low.rounded())), String(Int(e.high.rounded()))]
                } else {
                    row += ["", ""]
                }
            }
            if parts.contains(.targets) {
                let t = Self.targets(on: day, plan: input.plan, records: input.goalRecords, calendar: calendar)
                row.append(t.kcal.map { String(Int($0.rounded())) } ?? "")
                row.append(t.protein.map { String(Int($0.rounded())) } ?? "")
            }
            if parts.contains(.bodyFat) {
                let fat = (fatByDay[day] ?? []).max { $0.date < $1.date }
                row.append(fat.map { Self.decimal($0.percent) } ?? "")
            }
            if !shownParts.isEmpty {
                let latest = (measuresByDay[day] ?? []).sorted { $0.date < $1.date }
                for part in shownParts {
                    let value: Double? = latest.last(where: { ($0.values[part] ?? 0) > 0 })?.values[part]
                    row.append(value.map(Self.decimal) ?? "")
                }
            }
            if !keys.isEmpty {
                let dayEntries: [NutrientEntry] = entriesByDay[day] ?? []
                for key in keys {
                    let total = NutrientMath.total(key, entries: dayEntries)
                    row.append(total.isKnown ? Self.amount(total.value) : "")
                }
                let coverage = NutrientMath.coverage(dayEntries)
                row.append(dayEntries.isEmpty ? "" : T("p5.export.basis", coverage.knownEntries, dayEntries.count))
            }
            out.append(row)
        }
        return out
    }

    static func csv(_ input: FullExportInput, range: ExportRange, parts: Set<ExportPart>,
                    now: Date = .now, calendar: Calendar = .current) -> String {
        rows(input, range: range, parts: parts, now: now, calendar: calendar)
            .map { $0.joined(separator: ";") }
            .joined(separator: "\n") + "\n"
    }

    /// Jede Mahlzeit und jede Wiegung im freien Zeitraum (wie „ausführlich“ im bisherigen Export).
    static func detailed(meals: [Meal], weights: [WeightEntry], range: ExportRange, calendar: Calendar = .current) -> DiaryExport {
        let m: [Meal] = meals.filter { range.contains($0.date, calendar: calendar) }
        let w: [WeightEntry] = weights.filter { range.contains($0.date, calendar: calendar) }
        var export: DiaryExport = DiaryExport.make(meals: m, weights: w)
        export.fileName = "\(AppName.display)-\(DiaryExport.Style.detailed.rawValue)-\(dayString(range.from))-\(dayString(range.to)).csv"
        return export
    }

    // MARK: Format

    static func dayString(_ date: Date, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    /// Eine Nachkommastelle mit Punkt (wie die Gewichtsspalte des bisherigen Exports).
    static func decimal(_ value: Double) -> String { String(format: "%.1f", value) }

    /// Kleine Werte (Vitamine in µg) mit bis zu zwei Nachkommastellen, große ganz.
    static func amount(_ value: Double) -> String {
        if value >= 10 { return String(Int(value.rounded())) }
        if value >= 1 { return String(format: "%.1f", value) }
        return String(format: "%.2f", value)
    }

    private static func clean(_ text: String) -> String {
        text.replacingOccurrences(of: ";", with: ",").replacingOccurrences(of: "\n", with: " ")
    }
}

// MARK: - Bedienung

/// Freier Zeitraum und Auswahl der Teile, dann „Tabelle erstellen“ und teilen. Steht im Export unter der
/// bisherigen Auswahl und hinter derselben Zustimmung „Werte einschließen“ (zahlenarm, Schutzfall). Immer frei.
struct FullExportControls: View {
    let meals: [Meal]
    let weights: [WeightEntry]
    @Environment(PlanStore.self) private var planStore
    @AppStorage(ExpenditureSettings.storageKey) private var expSettingsData = Data()
    @Query(sort: \BodyFatEntry.date) private var bodyFatEntries: [BodyFatEntry]
    @Query(sort: \BodyMeasure.date) private var measureEntries: [BodyMeasure]

    enum Kind: String, CaseIterable, Identifiable {
        case daily, detailed
        var id: String { rawValue }
        var title: String { self == .daily ? T("p5.export.kind.daily") : T("p5.export.kind.detailed") }
    }

    @State private var from: Date = Calendar.current.date(byAdding: .day, value: -29, to: Calendar.current.startOfDay(for: .now)) ?? .now
    @State private var to: Date = .now
    @State private var kind: Kind = .daily
    @State private var parts: Set<ExportPart> = Set(ExportPart.allCases)
    @State private var file: DiaryExport?
    @State private var building = false

    private var range: ExportRange { ExportRange.make(from, to) }

    var body: some View {
        Group {
            Text(T("p5.export.title"))
                .font(.headline)
            DatePicker(T("p5.export.from"), selection: $from, in: ...Date.now, displayedComponents: .date)
            DatePicker(T("p5.export.to"), selection: $to, in: ...Date.now, displayedComponents: .date)
            Picker(T("export.style"), selection: $kind) {
                ForEach(Kind.allCases) { Text($0.title).tag($0) }
            }
            if kind == .daily {
                ForEach(ExportPart.allCases) { part in
                    Toggle(part.title, isOn: partBinding(part))
                }
            }
            if let file {
                ShareLink(item: file, preview: SharePreview(file.fileName)) {
                    Label(T("p5.export.share"), systemImage: "square.and.arrow.up")
                }
            } else {
                Button {
                    build()
                } label: {
                    Label(building ? T("p5.export.building") : T("p5.export.build"), systemImage: "tablecells")
                }
                .disabled(building || (kind == .daily && parts.isEmpty))
            }
            Text(T("p5.export.footer"))
                .font(.footnote)
                .foregroundStyle(Color.surfaceSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onChange(of: from) { _, _ in file = nil }
        .onChange(of: to) { _, _ in file = nil }
        .onChange(of: kind) { _, _ in file = nil }
        .onChange(of: parts) { _, _ in file = nil }
        .onAppear {
            if let first = [meals.first?.date, weights.first?.date].compactMap({ $0 }).min(), first > from {
                from = first
            }
        }
    }

    private func partBinding(_ part: ExportPart) -> Binding<Bool> {
        Binding(get: { parts.contains(part) }, set: { on in
            if on { parts.insert(part) } else { parts.remove(part) }
        })
    }

    private func build() {
        building = true
        let selected: ExportRange = range
        if kind == .detailed {
            file = FullExport.detailed(meals: meals, weights: weights, range: selected)
            building = false
            return
        }
        // Einmal lesen, dann rechnen (SwiftData-Einträge nur hier auf dem Haupt-Thread anfassen).
        var input = FullExportInput()
        input.meals = meals
        input.weights = weights.map { (date: $0.date, kg: $0.kg) }
        input.bodyFat = bodyFatEntries.map { (date: $0.date, percent: $0.percent) }
        input.measures = measureEntries.map { (date: $0.date, values: $0.allValues) }
        input.plan = planStore.plan
        input.goalRecords = GoalHistory.load()
        input.incompleteDays = DayCompleteness.incompleteDays(DayCompleteness.load())
        input.expenditureSettings = ExpenditureSettings.decode(expSettingsData)
        let text: String = FullExport.csv(input, range: selected, parts: parts)
        file = DiaryExport(csv: text, fileName: FullExport.fileName(selected))
        building = false
    }
}
