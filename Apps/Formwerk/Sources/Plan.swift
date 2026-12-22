import Foundation
import Observation
import UserNotifications
import PhotoCore

/// Persönlicher 12-Wochen-Plan aus dem Fragebogen. Wird nur auf dem iPhone gespeichert.
struct BodyPlan: Codable, Equatable {
    enum Goal: String, Codable { case muscle, recomp, defined, health }
    enum Sex: String, Codable { case male, female, other }

    static let blockWeeks = 12
    /// Der Kern rechnet nur mit dem Jahr. Erst im Jahr nach dem 18. Geburtstag ist sicher, dass niemand noch 17 ist
    /// (Körperfotos: im Zweifel strenger).
    static let minimumYears = 19

    var goal: Goal
    var sex: Sex
    var age: Int
    var heightCm: Double
    var weightKg: Double
    var experience: String
    var trainingDays: Int
    var rhythmWeeks: Int
    var focusWish: [String]
    var hideBodyFat: Bool
    /// Angabe "oft unzufrieden", "kämpfe damit" oder "möchte ich nicht sagen": behutsamer Ton und Hilfe-Hinweis.
    var wellbeingCaution: Bool
    var startDate: Date

    var bmi: Double {
        let m = heightCm / 100
        return m > 0 ? weightKg / (m * m) : 0
    }

    /// Niedriger BMI: kein Abnehm-Ziel, Hinweis auf ärztliche Begleitung.
    var lowBMI: Bool { bmi > 0 && bmi < 18.5 }

    /// Unterhalb dieser Körperfett-Schätzung rät die App von weiterem Definieren ab.
    var leanFloor: Double {
        switch sex {
        case .male: return 10
        case .female: return 18
        case .other: return 14
        }
    }

    /// Eiweiß-Empfehlung für Krafttraining (allgemeine Orientierung, 1,6–2,0 g je kg).
    var proteinLow: Double { (weightKg * 1.6 / 5).rounded() * 5 }
    var proteinHigh: Double { (weightKg * 2.0 / 5).rounded() * 5 }

    var blockEnd: Date {
        Calendar.current.date(byAdding: .weekOfYear, value: Self.blockWeeks, to: startDate) ?? startDate
    }

    /// Geplante Check-in-Termine im 12-Wochen-Block (erster Termin = Startbild).
    var checkInDates: [Date] {
        let step = max(rhythmWeeks, 1)
        return stride(from: 0, through: Self.blockWeeks, by: step).compactMap {
            Calendar.current.date(byAdding: .weekOfYear, value: $0, to: startDate)
        }
    }

    /// Welche Termine schon einen Check-in haben (höchstens 3 Tage davor, sonst bis zum nächsten Termin).
    func doneDates(checkIns: [Date], calendar: Calendar = .current) -> [Bool] {
        let dates = checkInDates
        return dates.indices.map { index in
            let from = calendar.date(byAdding: .day, value: -3, to: dates[index]) ?? dates[index]
            let until = index + 1 < dates.count ? (calendar.date(byAdding: .day, value: -3, to: dates[index + 1]) ?? dates[index]) : Date.distantFuture
            return checkIns.contains { $0 >= from && $0 < until }
        }
    }

    /// Laufende Woche des Blocks, ab 1.
    func week(now: Date = .now, calendar: Calendar = .current) -> Int {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: startDate), to: calendar.startOfDay(for: now)).day ?? 0
        return max(days, 0) / 7 + 1
    }

    /// Nächster Check-in: Rhythmus ab dem letzten Check-in, sonst sofort.
    func nextCheckIn(after last: Date?) -> Date {
        guard let last else { return startDate }
        return Calendar.current.date(byAdding: .day, value: rhythmWeeks * 7, to: last) ?? last
    }

    /// Schutz: Bei Hinweisen auf Untergewicht oder sehr wenig Körperfett kein weiteres Definieren empfehlen.
    func needsCare(bodyFat: BodyFatRange?) -> Bool {
        if lowBMI { return true }
        guard let bodyFat, bodyFat.high > 0 else { return false }
        return bodyFat.mid < leanFloor
    }

    static func make(from answers: OnboardingAnswers, now: Date = .now) -> BodyPlan {
        let goal = Goal(rawValue: answers["goal"] ?? "") ?? .recomp
        let sex = Sex(rawValue: answers["sex"] ?? "") ?? .other
        let year = answers.int("birthYear") ?? Calendar.current.component(.year, from: now) - 25
        let feel = answers["bodyFeel"] ?? "good"
        let rhythm = answers.int("rhythm") ?? 2
        return BodyPlan(
            goal: goal,
            sex: sex,
            age: max(18, AgeGate.age(birthYear: year, now: now)),
            heightCm: answers.double("height") ?? 175,
            weightKg: answers.double("weight") ?? 75,
            experience: answers["experience"] ?? "beginner",
            trainingDays: min(max(answers.int("trainingDays") ?? 3, 1), 7),
            rhythmWeeks: [1, 2, 4].contains(rhythm) ? rhythm : 2,
            focusWish: answers.list("focusWish"),
            hideBodyFat: feel == "struggle" || answers["numbers"] == "hide",
            wellbeingCaution: feel != "good",
            startDate: now
        )
    }
}

extension BodyPlan.Goal {
    var title: String {
        switch self {
        case .muscle: return T("q.goal.muscle")
        case .recomp: return T("q.goal.recomp")
        case .defined: return T("q.goal.defined")
        case .health: return T("q.goal.health")
        }
    }

    /// Ziel in einfachen englischen Worten für die KI.
    var promptText: String {
        switch self {
        case .muscle: return "build muscle"
        case .recomp: return "lose some fat and build muscle"
        case .defined: return "moderate definition, not extreme leanness"
        case .health: return "general fitness and health"
        }
    }
}

/// Lädt und speichert den Plan.
@MainActor
@Observable
final class PlanStore {
    private static let key = "formwerk.plan"
    /// Steigt nach „Alle Daten löschen“: Der Fragebogen beginnt dann wirklich leer.
    private(set) var resets = 0
    var plan: BodyPlan? {
        didSet { save() }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key) {
            plan = try? JSONDecoder().decode(BodyPlan.self, from: data)
        }
    }

    func reset() {
        plan = nil
        resets += 1
    }

    private func save() {
        if let plan, let data = try? JSONEncoder().encode(plan) {
            UserDefaults.standard.set(data, forKey: Self.key)
        } else {
            UserDefaults.standard.removeObject(forKey: Self.key)
        }
    }
}

/// Erinnerung an den nächsten Check-in, passend zum gewählten Rhythmus (1, 2 oder 4 Wochen).
/// Eine einzige Mitteilung am Termin um 9 Uhr; nach jedem Check-in wird sie neu gesetzt.
enum CheckInReminder {
    static let id = "formwerk.checkin"
    static let storageKey = "formwerk.reminders.checkin"

    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }

    /// Termin der Mitteilung: Tag des nächsten Check-ins, 9 Uhr; liegt er in der Vergangenheit, morgen 9 Uhr.
    static func date(plan: BodyPlan, last: Date?, now: Date = .now, calendar: Calendar = .current) -> Date {
        let day = plan.nextCheckIn(after: last)
        let atNine = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day) ?? day
        if atNine > now { return atNine }
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) ?? now
        return calendar.date(bySettingHour: 9, minute: 0, second: 0, of: tomorrow) ?? tomorrow
    }

    /// Setzt die Mitteilung neu, wenn Erinnerungen an sind. Gibt `false` zurück, wenn der Nutzer Mitteilungen verbietet.
    /// - Parameter asks: `false` = nicht nach der Erlaubnis fragen (z. B. beim Start der App).
    @MainActor @discardableResult
    static func reschedule(plan: BodyPlan?, last: Date?, asks: Bool = true) async -> Bool {
        Reminders.cancel([id])
        guard isOn, let plan else { return true }
        let allowed = asks ? await Reminders.requestPermission() : await Reminders.isAuthorized()
        guard allowed else { return false }
        await Reminders.scheduleOnce(id: id, at: date(plan: plan, last: last), title: "Formwerk", body: T("rem.checkin"))
        return true
    }

    /// Wann iOS die Mitteilung wirklich zeigt. `nil` = es ist keine geplant.
    static func scheduledDate() async -> Date? {
        let pending = await UNUserNotificationCenter.current().pendingNotificationRequests()
        let trigger = pending.first { $0.identifier == id }?.trigger as? UNCalendarNotificationTrigger
        return trigger?.nextTriggerDate()
    }
}

/// Tägliche Erinnerung ans Training um 18 Uhr.
enum TrainingReminder {
    static let id = "formwerk.training"
    static let storageKey = "formwerk.reminders.training"
    static var isOn: Bool { UserDefaults.standard.bool(forKey: storageKey) }

    @MainActor @discardableResult
    static func reschedule(asks: Bool = true) async -> Bool {
        Reminders.cancel([id])
        guard isOn else { return true }
        let allowed = asks ? await Reminders.requestPermission() : await Reminders.isAuthorized()
        guard allowed else { return false }
        await Reminders.scheduleDaily(id: id, hour: 18, minute: 0, title: "Formwerk", body: T("rem.training"))
        return true
    }
}

/// Reine Rechenlogik rund um Check-ins (testbar ohne Ansichten).
enum CheckInMath {
    /// Veränderung je Bereich zwischen zwei Check-ins (nur Bereiche, die beide Male sichtbar waren).
    static func regionDeltas(from before: PhysiqueAnalysis, to after: PhysiqueAnalysis) -> [RegionDelta] {
        after.visibleRegions.compactMap { rating in
            guard let old = before.visibleRegions.first(where: { $0.region == rating.region }) else { return nil }
            return RegionDelta(region: rating.region, before: old.score, after: rating.score)
        }
    }

    /// Tage bis zum nächsten Check-in (negativ = überfällig).
    static func daysUntil(_ date: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
    }

    /// Ein neuer Check-in so kurz nach dem letzten zeigt kaum Veränderung.
    static func isTooSoon(last: Date?, now: Date = .now) -> Bool {
        guard let last else { return false }
        return now.timeIntervalSince(last) < 3 * 24 * 3600
    }
}

extension CheckInMath {
    /// Ein Satz, was sich verändert hat. Nennt nur Stufen, keine Noten.
    static func summary(of deltas: [RegionDelta]) -> String? {
        guard !deltas.isEmpty else { return nil }
        func names(_ trend: Trend) -> String {
            deltas.filter { Trend(before: $0.before, after: $0.after) == trend }.map { BodyRegion.title(for: $0.region) }.joined(separator: ", ")
        }
        let up = names(.up), down = names(.down)
        if up.isEmpty, down.isEmpty { return T("compare.sum.same") }
        var parts: [String] = []
        if !up.isEmpty { parts.append(T("compare.sum.up", up)) }
        if !down.isEmpty { parts.append(T("compare.sum.down", down)) }
        return parts.joined(separator: " ")
    }

    /// Gewicht aus Check-ins und Einträgen von Hand, nach Datum.
    static func weights(checkIns: [CheckIn], measures: [BodyMeasure]) -> [(date: Date, kg: Double)] {
        let fromCheckIns = checkIns.filter { $0.weightKg > 0 }.map { (date: $0.date, kg: $0.weightKg) }
        let fromHand = measures.filter { $0.weightKg > 0 }.map { (date: $0.date, kg: $0.weightKg) }
        return (fromCheckIns + fromHand).sorted { $0.date < $1.date }
    }
}

struct RegionDelta: Identifiable, Equatable {
    var id: String { region }
    let region: String
    let before: Double
    let after: Double
}
