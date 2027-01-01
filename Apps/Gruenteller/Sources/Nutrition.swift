import Foundation
import Observation
import PhotoCore

/// Die sechs Nährstoffe, auf die vegan lebende Menschen besonders achten.
enum Nutrient: String, CaseIterable, Codable, Identifiable, Sendable {
    case protein, iron, calcium, iodine, b12, omega3

    var id: String { rawValue }
    var title: String { T("nut.\(rawValue)") }
    var why: String { T("nut.\(rawValue).why") }

    var unit: String {
        switch self {
        case .protein, .omega3: return "g"
        case .iron, .calcium: return "mg"
        case .iodine, .b12: return "µg"
        }
    }

    /// Name mitten im Satz (Englisch klein geschrieben).
    var inSentence: String { T("nut.\(rawValue).in") }

    /// Reihenfolge der Felder auf dem Teller: oben beginnend, im Uhrzeigersinn.
    static let plateOrder: [Nutrient] = [.protein, .b12, .iodine, .calcium, .omega3, .iron]

    /// Geschätzte Menge ohne Scheingenauigkeit: ganze Zahl mit "ca.", unter 1 als "unter 1".
    /// Nur Eiweiß und Eisen lassen sich aus sichtbaren Zutaten grob in Zahlen schätzen. Jod, B12, Calcium und Omega-3
    /// hängen an Unsichtbarem (Salz, Anreicherung, Öl); dafür zeigt die App nur Stufen in Worten, Zahlen nur für
    /// das, was der Nutzer selbst angehakt hat (Messlatte A7, A12).
    var photoEstimable: Bool { self == .protein || self == .iron }

    func estimate(_ value: Double) -> String {
        if value <= 0 { return "0 \(unit)" }
        if value < 1 { return T("amount.below1", unit) }
        return T("amount.approx", Int(value.rounded()), unit)
    }

    /// Messlatte Nr. 38 (keine Scheinzahlen): Was aus einem Foto geschätzt ist, steht nur als breite Spanne mit „etwa“,
    /// z. B. „etwa 16–24 g“. Die Breite folgt der Sicherheit (±20 %, ±30 %, ±50 %).
    func span(_ value: Double, certainty: Certainty = .medium) -> String {
        guard value >= 1 else { return value <= 0 ? "0 \(unit)" : T("amount.below1", unit) }
        return T("amount.span", certainty.roughSpan(value), unit)
    }

    /// Menge eines gespeicherten Tellers: aus der Tabelle gerechnet als Zahl, aus einem Foto nur als Spanne.
    func shown(_ value: Double, source: String, confidence: String) -> String {
        source == "table" ? format(value) : span(value, certainty: .from(confidence))
    }

    /// Richtwert als Zahl und Einheit getrennt, z. B. („1,1“, „g“). Ohne überflüssige Nachkommastelle.
    func parts(_ value: Double) -> (String, String) {
        (value.formatted(.number.precision(.fractionLength(0...1)).grouping(.never)), unit)
    }

    /// Menge lesbar mit sinnvollen Nachkommastellen.
    func format(_ value: Double) -> String {
        let digits: Int
        switch self {
        case .protein, .calcium, .iodine: digits = 0
        case .iron, .b12, .omega3: digits = value < 10 ? 1 : 0
        }
        return value.formatted(.number.precision(.fractionLength(digits))) + " " + unit
    }
}

/// Nährstoffmengen einer Mahlzeit oder eines Tages (Format wie im Proxy, recipes/vegan.ts).
struct NutrientAmounts: Codable, Equatable, Sendable {
    var kcal: Double = 0
    var protein: Double = 0
    var iron: Double = 0
    var calcium: Double = 0
    var iodine: Double = 0
    var b12: Double = 0
    var omega3: Double = 0

    enum CodingKeys: String, CodingKey {
        case kcal, protein = "protein_g", iron = "iron_mg", calcium = "calcium_mg", iodine = "iodine_ug", b12 = "b12_ug", omega3 = "omega3_g"
    }

    static let zero = NutrientAmounts()

    subscript(_ nutrient: Nutrient) -> Double {
        get {
            switch nutrient {
            case .protein: return protein
            case .iron: return iron
            case .calcium: return calcium
            case .iodine: return iodine
            case .b12: return b12
            case .omega3: return omega3
            }
        }
        set {
            switch nutrient {
            case .protein: protein = newValue
            case .iron: iron = newValue
            case .calcium: calcium = newValue
            case .iodine: iodine = newValue
            case .b12: b12 = newValue
            case .omega3: omega3 = newValue
            }
        }
    }

    func scaled(_ factor: Double) -> NutrientAmounts {
        var out = self
        out.kcal *= factor
        for n in Nutrient.allCases { out[n] *= factor }
        return out
    }

    static func + (lhs: NutrientAmounts, rhs: NutrientAmounts) -> NutrientAmounts {
        var out = lhs
        out.kcal += rhs.kcal
        for n in Nutrient.allCases { out[n] += rhs[n] }
        return out
    }
}

/// Ergänzungen, die man in der App abhaken kann.
enum Supplement: String, CaseIterable, Codable, Identifiable, Sendable {
    case b12, iodine, algae

    var id: String { rawValue }
    var title: String { T("sup.\(rawValue)") }
    var covers: Nutrient {
        switch self {
        case .b12: return .b12
        case .iodine: return .iodine
        case .algae: return .omega3
        }
    }
}

/// Wie lange eine abgehakte Ergänzung gilt: täglich nur an ihrem Tag, die B12-Wochendosis am Tag der Einnahme und den sechs
/// Tagen danach. Zählt Kalendertage, damit Zeitumstellung und Reisen nichts verschieben. Einzige Stelle für diese Regel.
enum SupplementCover {
    static let weeklyDays = 7

    static func isWeekly(_ supplement: Supplement, targets: NutrientTargets) -> Bool { supplement == .b12 && targets.b12Weekly }

    /// `weekly`: Art der Dosis, die beim Abhaken galt. Ohne Angabe gilt die Einstellung; gespeicherte Haken
    /// nennen sie immer (`SupplementLog.taken`).
    static func covers(dose: Date, supplement: Supplement, weekly: Bool? = nil, day: Date, targets: NutrientTargets,
                       calendar: Calendar = TextLanguage.calendar) -> Bool {
        let isWeekly = supplement == .b12 && (weekly ?? targets.b12Weekly)
        let from = calendar.startOfDay(for: dose)
        let to = calendar.startOfDay(for: day)
        guard let days = calendar.dateComponents([.day], from: from, to: to).day else { return false }
        return days >= 0 && days < (isWeekly ? weeklyDays : 1)
    }

    static func covers(_ taken: WeekStatus.SupplementTaken, day: Date, targets: NutrientTargets, calendar: Calendar = TextLanguage.calendar) -> Bool {
        covers(dose: taken.date, supplement: taken.supplement, weekly: taken.weekly, day: day, targets: targets, calendar: calendar)
    }

    /// „Sonntag, 22. November“, in derselben Zeitzone geschrieben, in der die Tage gezählt sind.
    static func dayText(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> String {
        var style = Date.FormatStyle.dateTime.weekday(.wide).day().month(.wide)
        style.timeZone = calendar.timeZone
        style.calendar = calendar
        return date.formatted(style)
    }

    /// Letzter Tag, an dem eine Wochendosis noch gilt.
    static func lastDay(of dose: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(byAdding: .day, value: weeklyDays - 1, to: calendar.startOfDay(for: dose)) ?? dose
    }
}

/// Die Zeile einer Ergänzung auf der Woche: was dort steht und was ein Tipp ändert.
struct SupplementRowState: Equatable, Sendable {
    enum Tap: Equatable, Sendable {
        /// Eine Einnahme von jetzt kommt dazu, frühere bleiben stehen.
        case add
        /// Die Einnahmen an diesen Stellen der Liste waren von heute und werden zurückgenommen.
        case remove([Int])
    }

    var isOn: Bool
    /// Letzte laufende Wochendosis; die Zeile nennt, bis wann sie gilt.
    var weeklyDose: Date?
    /// Eine Wochendosis von einem früheren Tag läuft noch: „neu genommen“ trägt die nächste ein.
    var offersNew: Bool
    var tap: Tap

    static func of(_ supplement: Supplement, taken: [WeekStatus.SupplementTaken], targets: NutrientTargets, now: Date,
                   calendar: Calendar = TextLanguage.calendar) -> SupplementRowState {
        let asksWeekly = SupplementCover.isWeekly(supplement, targets: targets)
        func isWeekly(_ index: Int) -> Bool { supplement == .b12 && (taken[index].weekly ?? targets.b12Weekly) }
        let active = taken.indices.filter {
            taken[$0].supplement == supplement && SupplementCover.covers(taken[$0], day: now, targets: targets, calendar: calendar)
        }
        let weekly = active.filter(isWeekly)
        // Die Zeile fragt nach der eingestellten Dosis: Eine Tages-Tablette macht keinen Haken bei der Wochendosis.
        let today = active.filter { calendar.isDate(taken[$0].date, inSameDayAs: now) && (!asksWeekly || isWeekly($0)) }
        let runs = asksWeekly && !weekly.isEmpty
        return SupplementRowState(isOn: !today.isEmpty || runs, weeklyDose: weekly.map { taken[$0].date }.max(),
                                  offersNew: runs && today.isEmpty, tap: today.isEmpty ? .add : .remove(today))
    }
}

/// Was hinter einem Feld steht, das eine abgehakte Ergänzung füllt.
enum DoseStory: Equatable, Sendable {
    /// Tages-Tabletten dieser Woche.
    case ticked(times: Int)
    /// Die jüngste Wochendosis und der letzte Tag, an dem sie gilt.
    case weekly(taken: Date, until: Date)

    /// `doses`: nur Einnahmen, die in der gezeigten Woche gelten.
    static func of(_ doses: [WeekStatus.SupplementTaken], targets: NutrientTargets, calendar: Calendar = TextLanguage.calendar) -> DoseStory? {
        guard let last = doses.max(by: { $0.date < $1.date }) else { return nil }
        func isWeekly(_ dose: WeekStatus.SupplementTaken) -> Bool { dose.supplement == .b12 && (dose.weekly ?? targets.b12Weekly) }
        if isWeekly(last) { return .weekly(taken: last.date, until: SupplementCover.lastDay(of: last.date, calendar: calendar)) }
        return .ticked(times: doses.filter { !isWeekly($0) }.count)
    }

    func text(calendar: Calendar = TextLanguage.calendar) -> String {
        switch self {
        case .ticked(let times): return T(times == 1 ? "field.ticked.once" : "field.ticked", times)
        case .weekly(let taken, let until):
            return T("field.ticked.weekly", SupplementCover.dayText(taken, calendar: calendar), SupplementCover.dayText(until, calendar: calendar))
        }
    }
}

/// Tage, für die sich ein vergessener Haken nachtragen lässt.
enum CatchUp {
    /// Gestern zuerst, sechs Tage zurück.
    static func days(before now: Date, calendar: Calendar = TextLanguage.calendar) -> [Date] {
        (1...6).compactMap { calendar.date(byAdding: .day, value: -$0, to: calendar.startOfDay(for: now)) }
    }

    /// Nachgetragen wird die Dosis, die jetzt eingestellt ist. Bei B12 sagt die Überschrift, welche das ist.
    static func titleKey(_ supplement: Supplement, targets: NutrientTargets) -> String {
        guard supplement == .b12 else { return "detail.catchUp" }
        return SupplementCover.isWeekly(supplement, targets: targets) ? "detail.catchUp.weekly" : "detail.catchUp.daily"
    }

    /// Mittags eingetragen bleibt der Tag auch nach einem Wechsel der Zeitzone meist derselbe.
    static func noon(of day: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: day) ?? day
    }
}

/// Schwangerschaft oder Stillzeit laut Fragebogen.
enum LifeStage: String, Codable, Sendable {
    case pregnant, breastfeeding
    /// Antwort „Ja“ aus der alten Frage, die beides zusammenfasste: Es gilt jeweils der höhere Wert.
    case either = "yes"
}

/// Vorsichtsgrenzen je Tag.
enum SafetyLimit {
    /// Obergrenze der D-A-CH-Gesellschaften für Jod (EFSA: 600 µg). Darüber sagt die App nie „gut“.
    static let iodine = 500.0
    /// EFSA 2024: bis 40 mg Eisen am Tag gelten für Erwachsene als unbedenklich.
    static let iron = 40.0

    /// Einzige Regel, wann Jod „unklar“ heißt: Algen dabei oder so viel, dass es zu viel sein kann.
    static func isIodineUnclear(_ amount: Double, seaweed: Bool) -> Bool { seaweed || amount >= iodine }
}

/// Was an einem Tag außer einem Teller noch gilt: abgehakte Ergänzungen und das Jod der übrigen Mahlzeiten. Damit rechnet ein
/// einzelner Teller mit demselben Tag wie die Woche, und nie steht an einer Stelle „gut“ und an der anderen „unklar“.
struct DayCover: Equatable, Sendable {
    var covered: Set<Nutrient> = []
    /// Jod der übrigen Mahlzeiten und der abgehakten Tablette.
    var iodine: Double = 0
    var seaweed = false

    static let none = DayCover()

    /// `entries`: die Mahlzeiten ohne den Teller, um den es geht.
    static func on(_ day: Date, entries: [WeekStatus.Entry], supplements: [WeekStatus.SupplementTaken], targets: NutrientTargets,
                   calendar: Calendar = TextLanguage.calendar) -> DayCover {
        let active = supplements.filter { SupplementCover.covers($0, day: day, targets: targets, calendar: calendar) }
        let covered = Set(active.map(\.supplement.covers))
        let meals = entries.filter { calendar.isDate($0.date, inSameDayAs: day) }
        let tablet = covered.contains(.iodine) ? targets.daily.iodine : 0
        return DayCover(covered: covered, iodine: meals.reduce(tablet) { $0 + $1.amounts.iodine }, seaweed: meals.contains(where: \.seaweed))
    }

    /// Stufen eines Tellers im Licht des Tages: Wäre Jod hier „gut“, am Tag aber unklar, heißt es auch hier unklar.
    func applied(to insights: [NutrientInsight]) -> [NutrientInsight] {
        insights.map { insight in
            guard insight.nutrient == .iodine else { return insight }
            var next = insight
            next.level = iodine(insight.level, amount: insight.amount, seaweed: false)
            return next
        }
    }

    /// Dieselbe Stufe für eine einzelne Menge, etwa im Export.
    func level(_ nutrient: Nutrient, amounts: NutrientAmounts, seaweed own: Bool, targets: NutrientTargets) -> NutrientInsight.Level {
        let level = NutrientInsight.level(for: amounts[nutrient] / max(targets.daily[nutrient], 0.0001))
        return nutrient == .iodine ? iodine(level, amount: amounts.iodine, seaweed: own) : level
    }

    private func iodine(_ level: NutrientInsight.Level, amount: Double, seaweed own: Bool) -> NutrientInsight.Level {
        if level == .unclear || SafetyLimit.isIodineUnclear(amount, seaweed: own) { return .unclear }
        let couldBeGood = level == .much || covered.contains(.iodine)
        return couldBeGood && SafetyLimit.isIodineUnclear(iodine + amount, seaweed: seaweed) ? .unclear : level
    }
}

/// Persönliche Tagesziele aus dem Fragebogen. Angelehnt an die Referenzwerte von DGE und ÖGE (Omega-3: US-Werte), ohne Gewähr.
struct NutrientTargets: Codable, Equatable, Sendable {
    var daily: NutrientAmounts
    var supplements: [Supplement]
    /// B12 als Wochen-Dosis (eine Tablette pro Woche deckt die ganze Woche).
    var b12Weekly: Bool
    var weightKg: Double
    var pregnancyCaution: Bool
    var createdAt: Date
    /// Gewohnheiten aus dem Fragebogen ("iodsalt", "drink", "linseed"); optional, damit ältere Daten lesbar bleiben.
    var habits: [String]? = nil
    /// Optional, damit ältere Daten lesbar bleiben.
    var stage: LifeStage? = nil
    /// Stand der hinterlegten Werte; ohne Angabe die erste Fassung (siehe `upgraded`).
    var revision: Int? = nil

    static let currentRevision = 2

    /// Lebensmittel, die der Nutzer laut Fragebogen schon im Haus hat: nicht noch einmal vorschlagen.
    var ownedFoods: Set<String> {
        var out: Set<String> = []
        let list = habits ?? []
        if list.contains("iodsalt") { out.insert("iodsalt") }
        if list.contains("drink") { out.formUnion(["calciumdrink", "b12drink"]) }
        if list.contains("linseed") { out.insert("linseedoil") }
        return out
    }

    /// Was im Ergebnis schon angetippt ist: Wer mit Jodsalz kocht, bekommt es vorausgewählt (abwählbar).
    var defaultExtras: Set<PlateExtra> {
        (habits ?? []).contains("iodsalt") ? [.iodisedSalt] : []
    }

    /// Am Ergebnis: woran die sechs Felder gemessen werden. So sieht man, was Geschlecht, Alter, Gewicht und Schwangerschaft ändern.
    var goalLine: String {
        let parts: [String] = Nutrient.plateOrder.map { $0.title + " " + $0.format(daily[$0]) }
        let line = T("result.goals", parts.joined(separator: ", "))
        return stage == nil ? line : line + " " + T("result.goals.stage")
    }

    /// Ob der Nutzer diese Zutat laut Fragebogen in der Küche hat.
    func uses(_ extra: PlateExtra) -> Bool {
        let habit: String
        switch extra {
        case .iodisedSalt: habit = "iodsalt"
        case .fortifiedDrink: habit = "drink"
        case .linseedOil: habit = "linseed"
        }
        return (habits ?? []).contains(habit)
    }

    static func make(from answers: OnboardingAnswers, now: Date = .now) -> NutrientTargets {
        let sex = answers["sex"] ?? "other"
        let weight = min(max(answers.double("weight") ?? 65, 35), 200)
        let age = answers.int("birthYear").map { AgeGate.age(birthYear: $0, now: now) } ?? 30
        let stage = sex == "male" ? nil : answers["pregnant"].flatMap(LifeStage.init(rawValue:))
        var proteinFactor: Double
        switch answers["activity"] {
        case "low": proteinFactor = 0.9
        case "high": proteinFactor = 1.2
        default: proteinFactor = 1.0
        }
        switch stage {
        case .pregnant: proteinFactor = max(proteinFactor, 1.0)
        case .breastfeeding, .either: proteinFactor = max(proteinFactor, 1.2)
        case nil: break
        }
        var daily = NutrientAmounts()
        daily.protein = (weight * proteinFactor).rounded()
        // Frauen vor den Wechseljahren 16, danach 14 (Alter 51 als Näherung); ohne Angabe gilt der höhere Wert.
        daily.iron = sex == "male" ? 11 : age >= 51 ? 14 : 16
        daily.calcium = age < 19 ? 1200 : 1000
        daily.iodine = 150
        daily.b12 = 4
        switch sex {
        case "female": daily.omega3 = 1.1
        case "male": daily.omega3 = 1.6
        default: daily.omega3 = 1.6
        }
        switch stage {
        case .pregnant: (daily.iron, daily.iodine, daily.b12, daily.omega3) = (27, 220, 4.5, 1.4)
        case .breastfeeding: (daily.iron, daily.iodine, daily.b12, daily.omega3) = (16, 230, 5.5, 1.3)
        case .either: (daily.iron, daily.iodine, daily.b12, daily.omega3) = (27, 230, 5.5, 1.4)
        case nil: break
        }
        let supplements = answers.list("supplements").compactMap(Supplement.init(rawValue:))
        return NutrientTargets(
            daily: daily,
            supplements: supplements,
            b12Weekly: answers["b12Rhythm"] == "weekly",
            weightKg: weight,
            pregnancyCaution: stage != nil,
            createdAt: now,
            habits: answers.list("habits").filter { $0 != "none" },
            stage: stage,
            revision: currentRevision
        )
    }

    /// Hebt gespeicherte Ziele der ersten Fassung einmalig auf die belegten Werte. Selbst eingestellte Zahlen bleiben.
    func upgraded(answers: OnboardingAnswers, now: Date = .now) -> NutrientTargets {
        guard (revision ?? 1) < Self.currentRevision else { return self }
        var next = self
        next.revision = Self.currentRevision
        guard let sex = answers["sex"] else { return next }
        let fresh = Self.make(from: answers, now: now)
        let age = answers.int("birthYear").map { AgeGate.age(birthYear: $0, now: now) } ?? 30
        let oldIron: Double = sex == "female" ? (age >= 51 ? 11 : 15) : sex == "male" ? 11 : 13
        let oldFactor = answers["activity"] == "low" ? 0.9 : answers["activity"] == "high" ? 1.2 : 1.0
        if next.daily.iron == oldIron { next.daily.iron = fresh.daily.iron }
        if next.daily.protein == (fresh.weightKg * oldFactor).rounded() { next.daily.protein = fresh.daily.protein }
        // Diese vier ließen sich nie von Hand ändern.
        next.daily.calcium = fresh.daily.calcium
        next.daily.iodine = fresh.daily.iodine
        next.daily.b12 = fresh.daily.b12
        next.daily.omega3 = fresh.daily.omega3
        next.stage = fresh.stage
        next.pregnancyCaution = fresh.pregnancyCaution
        return next
    }

    static let fallback = NutrientTargets.make(from: OnboardingAnswers())
}

/// Stufe eines Nährstoffs in der Woche.
enum Light: String, Sendable {
    case green, yellow, red, empty
    /// Jod aus Algen oder über der Obergrenze: weder „gut“ noch „noch Platz“.
    case unclear

    var label: String { T("light.\(rawValue)") }
    /// Füllstand des Felds auf dem Teller: 2 = voll, 1 = teilweise, 0 = noch Platz.
    var fill: Int {
        switch self {
        case .green: return 2
        case .yellow: return 1
        case .red, .empty, .unclear: return 0
        }
    }

    static func from(ratio: Double) -> Light {
        ratio >= 0.9 ? .green : ratio >= 0.6 ? .yellow : .red
    }
}

/// Deckung eines Nährstoffs im Wochenschnitt.
struct Coverage: Equatable, Sendable {
    var nutrient: Nutrient
    /// Anteil am Tagesziel im Schnitt der erfassten Tage (1 = genau erreicht).
    var ratio: Double
    var light: Light
    /// Durchschnitt pro erfasstem Tag.
    var averagePerDay: Double
}

/// Wochenteller: Schnitt der erfassten Tage einer Kalenderwoche, Ergänzungen eingerechnet. Der laufende Tag zählt erst
/// ab zwei Mahlzeiten mit, sonst sähe jeder Morgen nach einer Lücke aus.
struct WeekStatus: Equatable, Sendable {
    struct Entry: Sendable {
        var date: Date
        var amounts: NutrientAmounts
        /// KI war unsicher („low“). Zählt mit, wird aber überall als unsicher ausgewiesen (Messlatte Nr. 37).
        var uncertain: Bool = false
        /// Algen dabei: Ihr Jod schwankt so stark, dass keine Zahl stimmt.
        var seaweed: Bool = false
    }

    struct SupplementTaken: Sendable {
        var date: Date
        var supplement: Supplement
        /// Galt beim Abhaken die B12-Wochendosis? Ein späteres Umschalten ändert daran nichts.
        var weekly: Bool?
    }

    var weekStart: Date
    var loggedDays: Int
    var coverage: [Coverage]
    /// Gezählte Teller dieser Woche und wie viele davon unsicher geschätzt sind (gleiche Grundmenge wie der Wochenteller).
    var plateCount: Int = 0
    var uncertainCount: Int = 0
    /// Tage (Tagesbeginn), die im Schnitt stecken.
    var countedDays: Set<Date> = []
    /// Heute liegt genau eine Mahlzeit vor, die noch nicht mitzählt.
    var todayPending: Bool = false
    /// Algen in dieser Woche.
    var hasSeaweed: Bool = false
    /// An einem Tag lag Jod oder Eisen über der Vorsichtsgrenze.
    var highIodine: Bool = false
    var highIron: Bool = false

    /// Ab so vielen Mahlzeiten zählt der laufende Tag im Schnitt mit.
    static let mealsUntilTodayCounts = 2

    var greenCount: Int { coverage.filter { $0.light == .green }.count }
    /// Wie viele Felder „noch Platz“ melden.
    var openCount: Int { coverage.filter { $0.light.fill == 0 && $0.light != .unclear }.count }
    /// Lücken, die größte zuerst.
    var gaps: [Coverage] { coverage.filter { $0.light == .red || $0.light == .yellow }.sorted { $0.ratio < $1.ratio } }
    func coverage(for nutrient: Nutrient) -> Coverage? { coverage.first { $0.nutrient == nutrient } }

    /// Tageswert wird je Nährstoff bei 150 % gedeckelt, damit ein einzelner Ausreißer keine ganze Woche "grün" macht.
    static let dayCap = 1.5

    static func compute(
        entries: [Entry], supplements: [SupplementTaken], targets: NutrientTargets,
        weekOf day: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar, now: Date = AppClock.now
    ) -> WeekStatus {
        let interval = calendar.dateInterval(of: .weekOfYear, for: day)
            ?? DateInterval(start: calendar.startOfDay(for: day), duration: 7 * 86_400)
        // Ohne das Ende: Montag 0:00 Uhr gehört nur zur neuen Woche.
        let inWeek: (Date) -> Bool = { $0 >= interval.start && $0 < interval.end }
        let weekEntries = entries.filter { inWeek($0.date) }

        var perDay: [Date: NutrientAmounts] = [:]
        for entry in weekEntries {
            let key = calendar.startOfDay(for: entry.date)
            perDay[key] = (perDay[key] ?? .zero) + entry.amounts
        }
        var suppDays: [Supplement: Set<Date>] = [:]
        for taken in supplements where inWeek(taken.date) {
            suppDays[taken.supplement, default: []].insert(calendar.startOfDay(for: taken.date))
        }
        // Esstage sind nur Tage mit Mahlzeit. Ein Tag, an dem nur ein Haken gesetzt ist, sagt nichts über Protein oder Eisen.
        var days = Set(perDay.keys)
        let today = calendar.startOfDay(for: now)
        let mealsToday = weekEntries.filter { calendar.startOfDay(for: $0.date) == today }.count
        // Der allererste erfasste Tag der Woche zählt sofort, sonst bliebe der Teller nach dem ersten Foto leer.
        let hasOtherMeals = perDay.keys.contains { $0 != today }
        var todayPending = false
        if days.contains(today), mealsToday < mealsUntilTodayCounts, hasOtherMeals {
            days.remove(today)
            todayPending = mealsToday > 0
        }
        guard !days.isEmpty || !suppDays.isEmpty else {
            return WeekStatus(
                weekStart: interval.start, loggedDays: 0,
                coverage: Nutrient.allCases.map { Coverage(nutrient: $0, ratio: 0, light: .empty, averagePerDay: 0) }
            )
        }

        func isCovered(_ supplement: Supplement, on day: Date) -> Bool {
            supplements.contains { $0.supplement == supplement && SupplementCover.covers($0, day: day, targets: targets, calendar: calendar) }
        }
        // Für Warnungen zählt auch der laufende Tag mit seiner ersten Mahlzeit.
        let hasSeaweed = weekEntries.contains(where: \.seaweed)
        var highIodine = false
        for (dayKey, amounts) in perDay {
            let tablet = isCovered(.iodine, on: dayKey) ? targets.daily.iodine : 0
            if SafetyLimit.isIodineUnclear(amounts.iodine + tablet, seaweed: false) { highIodine = true }
        }
        let highIron = perDay.values.contains { $0.iron > SafetyLimit.iron }

        let coverage = Nutrient.allCases.map { nutrient -> Coverage in
            let target = max(targets.daily[nutrient], 0.0001)
            let own = Supplement.allCases.filter { $0.covers == nutrient }
            // Beim Nährstoff einer Ergänzung zählt auch der Tag, an dem nur sie abgehakt ist.
            let days = own.reduce(days) { $0.union(suppDays[$1] ?? []) }
            guard !days.isEmpty else { return Coverage(nutrient: nutrient, ratio: 0, light: .empty, averagePerDay: 0) }
            var ratioSum = 0.0
            var amountSum = 0.0
            for dayKey in days {
                var amount = perDay[dayKey]?[nutrient] ?? 0
                for supplement in own where isCovered(supplement, on: dayKey) { amount += target }
                amountSum += amount
                ratioSum += min(amount / target, dayCap)
            }
            let ratio = ratioSum / Double(days.count)
            let light: Light = nutrient == .iodine && (hasSeaweed || highIodine) ? .unclear : .from(ratio: ratio)
            return Coverage(nutrient: nutrient, ratio: ratio, light: light, averagePerDay: amountSum / Double(days.count))
        }
        let counted = weekEntries.filter { days.contains(calendar.startOfDay(for: $0.date)) }
        return WeekStatus(weekStart: interval.start, loggedDays: days.count, coverage: coverage,
                          plateCount: counted.count, uncertainCount: counted.filter(\.uncertain).count,
                          countedDays: days, todayPending: todayPending, hasSeaweed: hasSeaweed,
                          highIodine: highIodine, highIron: highIron)
    }
}

/// Lebensmittel, die eine Lücke schließen (für Einkaufsliste und Tipps). Feste, geprüfte Liste in der App.
enum GapFoods {
    struct Food: Identifiable, Equatable, Sendable {
        var id: String
        var nutrient: Nutrient
        var title: String { T("food.\(id)") }
        var detail: String { T("food.\(id).d") }
        /// Im Blatt des Nährstoffs steht sein Name schon oben: „ca. 2 mg je 50 g“ statt „ca. 2 mg Eisen je 50 g“.
        var shortDetail: String { Self.short(detail, without: nutrient.inSentence) }

        /// Zwischen Menge und Nährstoff steht je nach Sprache nichts, „de“, „di“ oder „d’“; Polnisch nennt ihn vorn mit Doppelpunkt.
        static func short(_ detail: String, without name: String) -> String {
            if detail.lowercased().hasPrefix(name.lowercased() + ": ") { return String(detail.dropFirst(name.count + 2)) }
            for link in [" ", " de ", " di ", " d’"] {
                let next = detail.replacingOccurrences(of: "g" + link + name + " ", with: "g ")
                if next != detail { return next }
            }
            return detail
        }
    }

    static let table: [Nutrient: [String]] = [
        .protein: ["tofu", "lentils", "tempeh", "soydrink", "peanuts"],
        .iron: ["oats", "pumpkinseeds", "chickpeas", "millet", "lentils_iron"],
        .calcium: ["calciumdrink", "calciumtofu", "mineralwater", "kale", "sesame"],
        .iodine: ["iodsalt", "iodbread", "iodtablet"],
        .b12: ["b12tablet", "b12drink", "yeastflakes"],
        .omega3: ["linseedoil", "walnuts", "linseeds", "chia", "algaeoil"]
    ]

    static func foods(for nutrient: Nutrient) -> [Food] {
        (table[nutrient] ?? []).map { Food(id: $0, nutrient: nutrient) }
    }

    /// Vorschläge für die Einkaufsliste: je Lücke die ersten Lebensmittel, größte Lücke zuerst.
    static func suggestions(for status: WeekStatus, perGap: Int = 3, skipping existing: Set<String> = []) -> [Food] {
        status.gaps.flatMap { gap in
            foods(for: gap.nutrient).filter { !existing.contains($0.id) }.prefix(perGap)
        }
    }
}

/// Lädt und speichert die Ziele. Nur auf dem iPhone.
@MainActor
@Observable
final class TargetsStore {
    private static let key = "gruen.targets"

    var targets: NutrientTargets? {
        didSet { save() }
    }

    var current: NutrientTargets { targets ?? .fallback }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            targets = (try? JSONDecoder().decode(NutrientTargets.self, from: data))?.upgraded(answers: OnboardingStore.load())
            // In `init` läuft `didSet` nicht: die angehobenen Ziele gleich sichern.
            save()
        }
    }

    private func save() {
        if let targets, let data = try? JSONEncoder().encode(targets) {
            UserDefaults.standard.set(data, forKey: Self.key)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.key)
        }
    }
}

/// Was ein Foto nicht zeigen kann: angereicherte Zutaten. Der Nutzer tippt sie an, die App rechnet sie auf dem Gerät dazu.
enum PlateExtra: String, CaseIterable, Identifiable, Sendable {
    /// Mit Jodsalz gekocht (etwa 1,5 g Salz je Portion, ca. 20 µg Jod je Gramm).
    case iodisedSalt
    /// 200 ml Pflanzendrink mit Calcium und B12 (typisch 120 mg Calcium und 0,4 µg B12 je 100 ml).
    case fortifiedDrink
    /// 1 Esslöffel Leinöl (ca. 5 g Omega-3).
    case linseedOil

    var id: String { rawValue }
    var title: String { T("extra.\(rawValue)") }
    var detail: String { T("extra.\(rawValue).d") }

    var amounts: NutrientAmounts {
        switch self {
        case .iodisedSalt: return NutrientAmounts(iodine: 30)
        case .fortifiedDrink: return NutrientAmounts(kcal: 70, protein: 6, calcium: 240, b12: 0.8)
        case .linseedOil: return NutrientAmounts(kcal: 90, omega3: 5)
        }
    }

    static func total(_ extras: Set<PlateExtra>) -> NutrientAmounts {
        extras.reduce(NutrientAmounts.zero) { $0 + $1.amounts }
    }
}

/// Rechnungen am Ergebnis, auf dem Gerät.
enum PlateMath {
    /// Summe des Tellers ohne die abgewählten Zutaten. Ohne Abwahl gilt die Summe der KI.
    static func total(analysis: PlateAnalysis, removing removed: Set<String>) -> NutrientAmounts {
        guard !removed.isEmpty else { return analysis.total }
        return analysis.items.filter { !removed.contains($0.id) }.reduce(NutrientAmounts.zero) { $0 + $1.amounts }
    }

    /// Was wirklich zählt. B12 aus dem Foto zählt erst, wenn der Nutzer es auf der Packung bestätigt hat; Jod aus Algen zählt nie.
    static func counted(analysis: PlateAnalysis, removing removed: Set<String>, portion: Double, extras: Set<PlateExtra>,
                        b12Confirmed: Bool, added: [AddedFood] = []) -> NutrientAmounts {
        var photo = total(analysis: analysis, removing: removed).scaled(portion)
        if !b12Confirmed { photo.b12 = 0 }
        if hasSeaweed(analysis, removing: removed) { photo.iodine = 0 }
        let ticked = PlateExtra.total(extras)
        var out = photo + ticked
        // Der bestätigte Drink im Foto und „Ein Glas Pflanzendrink“ sind meist dasselbe Glas.
        if extras.contains(.fortifiedDrink) { out.b12 = max(photo.b12, ticked.b12) }
        // Ergänztes hat eigene Portionen und wächst nicht mit dem Regler für das Fotografierte.
        return out + AddedFood.total(added)
    }

    /// Was der Nutzer selbst angehakt oder aus der Tabelle ergänzt hat: Nur dafür nennt „Zahlen zeigen“ bei Nährstoffen, die
    /// ein Foto nicht hergibt, eine Zahl. Bestätigtes B12 aus dem Foto gehört dazu, so passt die Zahl zur Stufe.
    static func ownAmount(_ insight: NutrientInsight, extras: Set<PlateExtra>, b12Confirmed: Bool, added: [AddedFood]) -> Double {
        if insight.nutrient == .b12, b12Confirmed { return insight.amount }
        return PlateExtra.total(extras)[insight.nutrient] + AddedFood.total(added)[insight.nutrient]
    }

    /// Die Auswertung vermutet B12 auf dem Teller: Dann fragt die App nach der Packung.
    static func asksForB12(analysis: PlateAnalysis, removing removed: Set<String>) -> Bool {
        total(analysis: analysis, removing: removed).b12 > 0
    }

    static func hasSeaweed(_ analysis: PlateAnalysis, removing removed: Set<String> = [], added: [AddedFood] = [],
                           language: String = FoodWords.appLanguage) -> Bool {
        if added.contains(where: { $0.id == "seaweed" }) { return true }
        let kept = analysis.items.filter { !removed.contains($0.id) }
        if kept.contains(where: { $0.seaweed ?? FoodWords.hasSeaweed($0.name, language: language) }) { return true }
        // Nennt nur der Name des Gerichts Algen („Sushi“), gilt das, solange keine Zutat dafür abgewählt ist.
        let wasRemoved = analysis.items.contains { removed.contains($0.id) && ($0.seaweed ?? FoodWords.hasSeaweed($0.name, language: language)) }
        return !wasRemoved && FoodWords.hasSeaweed(analysis.mealName, language: language)
    }
}

/// Ideen aus dem Foto, auf dem Gerät geordnet: Die Auswertung erfährt weder deine Lücken noch deine Ergänzungen.
enum PlateIdeas {
    static func sorted(_ swaps: [Swap], gaps: [Nutrient], supplements: [Supplement], language: String = FoodWords.appLanguage) -> [Swap] {
        let covered = Set(supplements.map(\.covers))
        func rank(_ swap: Swap) -> Int { swap.nutrientValue.flatMap { gaps.firstIndex(of: $0) } ?? gaps.count }
        return swaps
            .filter { swap in
                // Algen sind nie eine Empfehlung, und was eine Ergänzung schon deckt, braucht keine Idee.
                !FoodWords.hasSeaweed(swap.to, language: language) && !(swap.nutrientValue.map(covered.contains) ?? false)
            }
            .enumerated()
            .sorted { rank($0.element) == rank($1.element) ? $0.offset < $1.offset : rank($0.element) < rank($1.element) }
            .map(\.element)
    }
}

/// Wie sicher eine Schätzung ist.
enum Certainty: Int, Comparable, Sendable {
    case low = 0, medium = 1, high = 2

    static func < (a: Certainty, b: Certainty) -> Bool { a.rawValue < b.rawValue }
    static func from(_ text: String) -> Certainty { text == "high" ? .high : text == "low" ? .low : .medium }
    var label: String { T("certainty.\(self)") }
    /// Halbe Breite der angezeigten Spanne (z. B. 0,25 = ±25 %).
    var spread: Double {
        switch self {
        case .high: return 0.2
        case .medium: return 0.3
        case .low: return 0.5
        }
    }
    var lowered: Certainty { Certainty(rawValue: max(rawValue - 1, 0)) ?? .low }

    /// Spanne um einen geschätzten Wert, z. B. „80–120“ (Nr. 38). `step` rundet die Grenzen grob (Gramm in 5er-Schritten).
    func roughSpan(_ value: Double, step: Double = 1) -> String {
        let lo = max(((value * (1 - spread)) / step).rounded(.down) * step, 0)
        let hi = max(((value * (1 + spread)) / step).rounded(.up) * step, lo + step)
        return "\(Int(lo))–\(Int(hi))"
    }
}

/// Erklärung je Nährstoff für ein Ergebnis: Stufe, Spanne, Sicherheit und Grund. Alles auf dem Gerät gerechnet.
struct NutrientInsight: Equatable, Sendable {
    enum Level: String, Sendable { case much, some, little, unclear }

    var nutrient: Nutrient
    var amount: Double
    var ratio: Double
    var level: Level
    var certainty: Certainty
    /// Zutaten, die am meisten beitragen (höchstens zwei).
    var sources: [String]
    var low: Double
    var high: Double

    var levelLabel: String { T("level.\(level.rawValue)") }

    /// Spanne ohne Nachkommastellen, z. B. "20–35 µg".
    var rangeText: String {
        let lo = Int(low.rounded(.down))
        let hi = max(Int(high.rounded(.up)), lo)
        return lo == hi ? "\(lo) \(nutrient.unit)" : "\(lo)–\(hi) \(nutrient.unit)"
    }

    static func level(for ratio: Double) -> Level {
        ratio >= 0.3 ? .much : ratio >= 0.1 ? .some : .little
    }

    /// - Parameters:
    ///   - items: erkannte Zutaten (bereits ohne abgewählte), noch ohne Portionsfaktor.
    ///   - extras: angetippte Ergänzungen; machen die betroffenen Nährstoffe sicherer.
    ///   - added: selbst ergänzte Zutaten aus der Tabelle, in `total` schon enthalten.
    static func make(
        total: NutrientAmounts, items: [PlateItem], portion: Double, extras: Set<PlateExtra>,
        confidence: String, targets: NutrientTargets, b12Confirmed: Bool = false, seaweed: Bool = false,
        added: [AddedFood] = []
    ) -> [NutrientInsight] {
        var base = Certainty.from(confidence)
        // Gemischte Gerichte (Eintopf, Bowl, Curry) sind schwerer zu schätzen als Einzelzutaten (Messlatte B1.2).
        if items.count >= 4 { base = base.lowered }
        let extraTotal = PlateExtra.total(extras)
        let addedB12 = AddedFood.total(added).b12 > 0
        return Nutrient.allCases.map { nutrient in
            let amount = total[nutrient]
            let ratio = amount / max(targets.daily[nutrient], 0.0001)
            var certainty = base
            let fromExtras = extraTotal[nutrient]
            if nutrient == .iodine || nutrient == .b12 {
                // Jodsalz und B12 sieht man auf keinem Foto; sicherer nur, wenn der Nutzer es angetippt hat.
                certainty = fromExtras > 0 || (nutrient == .b12 && (b12Confirmed || addedB12)) ? .medium : .low
            }
            let isUnclear = nutrient == .iodine && SafetyLimit.isIodineUnclear(amount, seaweed: seaweed)
            let shares: [(String, Double)] = items.map { ($0.name, $0.amounts[nutrient] * portion) }
                + added.map { ($0.food.title, $0.amounts[nutrient]) }
            let contributors = shares
                .filter { $0.1 > 0 && amount > 0 && $0.1 >= amount * 0.15 }
                .sorted { $0.1 > $1.1 }
                .prefix(2)
                .map { $0.0 }
            let extraNames = PlateExtra.allCases.filter { extras.contains($0) && $0.amounts[nutrient] > 0 }.map(\.title)
            // Was der Nutzer selbst angetippt hat, ist sicher; nur der geschätzte Teil bekommt eine Spanne.
            let estimated = max(amount - fromExtras, 0)
            return NutrientInsight(
                nutrient: nutrient, amount: amount, ratio: ratio, level: isUnclear ? .unclear : level(for: ratio), certainty: certainty,
                sources: Array((extraNames + contributors).prefix(2)),
                low: fromExtras + estimated * (1 - certainty.spread),
                high: fromExtras + estimated * (1 + certainty.spread)
            )
        }
    }
}
