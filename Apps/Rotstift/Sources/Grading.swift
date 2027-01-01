import Foundation
import SwiftData
import UserNotifications
import PhotoCore

/// Notenschlüssel. Die Note berechnet die App auf dem Gerät aus den Punkten der KI,
/// damit sie nachvollziehbar und einstellbar bleibt.
enum GradingScale: String, CaseIterable, Identifiable {
    /// Deutschland, Noten 1 bis 6 mit Tendenz (+/−).
    case germany
    /// Österreich, Noten 1 bis 5.
    case austria
    /// Oberstufe in Deutschland, 0 bis 15 Punkte.
    case points
    /// Schweiz, 1 bis 6, die 6 ist die beste Note; gleichmäßig aus den Punkten, 4 ist genügend.
    case swiss
    /// Frankreich (ab dem Collège) und Portugal (Sekundarstufe), 0 bis 20.
    case twenty
    /// Portugal, Klassen 1 bis 9, Stufen 1 bis 5, die 5 ist die beste.
    case portugal
    /// Spanien und französische Grundschule, 0 bis 10, ab 5 bestanden.
    case ten
    /// Italien, 0 bis 10, ab 6 bestanden.
    case italy
    /// Niederlande, 1 bis 10, ab 5,5 bestanden.
    case dutch
    /// Länder ohne hinterlegten Schlüssel: nur der Anteil richtiger Punkte.
    case percent

    var id: String { rawValue }
    var title: String { T("scale.\(rawValue)") }
    /// Name mit Herkunft des Schlüssels: eigener Schlüssel der Schule oder üblicher Vorschlag mit Stand.
    var titleWithSource: String {
        if self == .percent { return title }
        if isLinear { return title + " · " + T("scale.source.linear") }
        return title + " · " + (GradingScale.customLimits(for: self) != nil ? T("scale.source.custom") : T("scale.source.default"))
    }
    /// Ob sich die Bestehensgrenze einstellen lässt.
    var hasPassMark: Bool { self == .germany || self == .austria }

    /// Noten, die gleichmäßig mit den Punkten steigen, statt über Prozent-Grenzen.
    var isLinear: Bool {
        switch self {
        case .swiss, .twenty, .ten, .italy, .dutch, .percent: return true
        case .germany, .austria, .points, .portugal: return false
        }
    }

    /// Kleinste und größte Note der gleichmäßigen Schlüssel.
    private var linearRange: (lowest: Double, highest: Double) {
        switch self {
        case .swiss: return (1, 6)
        case .twenty: return (0, 20)
        case .ten, .italy: return (0, 10)
        case .dutch: return (1, 10)
        default: return (0, 100)
        }
    }

    /// Note eines gleichmäßigen Schlüssels: kleinste Note plus Anteil der Punkte, auf eine Nachkommastelle
    /// (0 bis 20: auf halbe Punkte) gerundet.
    func linearValue(percent: Double) -> Double {
        let range = linearRange
        let raw = range.lowest + min(max(percent, 0), 100) / 100 * (range.highest - range.lowest)
        return self == .twenty ? (raw * 2).rounded() / 2 : (raw * 10).rounded() / 10
    }

    /// Erklärung der gleichmäßigen Schlüssel im Profil.
    var linearExplanation: String {
        if self == .percent { return T("key.percent") }
        let range = linearRange
        return T("key.linear", range.lowest.points, range.highest.points, linearValue(percent: passLine()).points)
    }

    static let storageKey = "rotstift.scale"
    static let passMarkKey = "rotstift.passMark"
    static let defaultPassMark = 50.0

    /// Eingestellter Schlüssel; ohne Einstellung passend zu Land und Schulstufe.
    static var current: GradingScale {
        if let raw = UserDefaults.standard.string(forKey: storageKey), let scale = GradingScale(rawValue: raw) { return scale }
        return suggested(region: Locale.current.region?.identifier, level: OnboardingStore.load()["level"])
    }

    static var currentPassMark: Double {
        let stored = UserDefaults.standard.double(forKey: passMarkKey)
        return stored > 0 ? stored : defaultPassMark
    }

    static func suggested(region: String?, level: String?) -> GradingScale {
        switch region {
        case nil, "DE": return level == "upper" ? .points : .germany
        case "AT": return .austria
        case "CH", "LI": return .swiss
        case "FR": return level == "primary" ? .ten : .twenty
        case "PT": return level == "upper" ? .twenty : .portugal
        case "ES": return .ten
        case "IT": return .italy
        case "NL": return .dutch
        default: return .percent
        }
    }

    /// Untere Grenzen in Prozent für die Noten 1, 2, 3 ... (die letzte Note hat keine Grenze).
    /// Deutschland: üblicher Schlüssel 92/81/67/50/30 bei Bestehensgrenze 50 %.
    /// Österreich: 89/76/63/50. Die Grenzen verschieben sich mit der Bestehensgrenze.
    /// Mit eigenem Schlüssel der Schule gelten dessen Grenzen; die Bestehensgrenze wirkt dann nicht (Rotstift-P8).
    func thresholds(passMark: Double = GradingScale.defaultPassMark, defaults: UserDefaults = .standard) -> [Double] {
        GradingScale.customLimits(for: self, defaults: defaults) ?? defaultThresholds(passMark: passMark)
    }

    /// Ob die eingestellte Bestehensgrenze die Note verschiebt: nur ohne eigenen Schlüssel und nicht bei 0 bis 15 Punkten.
    func usesPassMark(defaults: UserDefaults = .standard) -> Bool {
        hasPassMark && GradingScale.customLimits(for: self, defaults: defaults) == nil
    }

    /// Prozent, ab denen die schwächste bestandene Note beginnt (4 in DE und AT, 5 Punkte in der Oberstufe),
    /// aus dem tatsächlich gültigen Schlüssel. Für die gestrichelte Linie im Verlauf.
    func passLine(passMark: Double = GradingScale.defaultPassMark, defaults: UserDefaults = .standard) -> Double {
        let limits = thresholds(passMark: passMark, defaults: defaults)
        let index: Int
        switch self {
        case .germany, .austria: index = 3
        case .points: index = 10
        case .portugal: index = 2
        // Schweiz: 4 von 1 bis 6; Italien: 6 von 10. Beides liegt bei 60 % der Punkte.
        case .swiss, .italy: return 60
        case .twenty, .ten, .dutch, .percent: return 50
        }
        guard !limits.isEmpty else { return passMark }
        return limits[min(index, limits.count - 1)]
    }

    // MARK: Eigener Schlüssel der Schule

    static func customKey(_ scale: GradingScale) -> String { "rotstift.limits.\(scale.rawValue)" }

    /// Zähler, der bei jeder Änderung eines eigenen Schlüssels steigt: Ansichten beobachten nur ihn statt jeden Schlüssel einzeln.
    static let changeKey = "rotstift.limits.change"

    /// Eigene Grenzen (von oben nach unten), wenn eingestellt und gültig.
    static func customLimits(for scale: GradingScale, defaults: UserDefaults = .standard) -> [Double]? {
        guard let raw = defaults.string(forKey: customKey(scale)) else { return nil }
        let values = raw.split(separator: ";").compactMap { Double($0) }
        return isValid(values, for: scale) ? values : nil
    }

    static func setCustomLimits(_ values: [Double]?, for scale: GradingScale, defaults: UserDefaults = .standard) {
        defer { defaults.set(defaults.integer(forKey: changeKey) + 1, forKey: changeKey) }
        guard let values, isValid(values, for: scale) else {
            defaults.removeObject(forKey: customKey(scale))
            return
        }
        defaults.set(values.map { String($0) }.joined(separator: ";"), forKey: customKey(scale))
    }

    /// Gleich viele Grenzen wie im üblichen Schlüssel, streng fallend, alle zwischen 0 und 100.
    static func isValid(_ values: [Double], for scale: GradingScale) -> Bool {
        guard !scale.isLinear, values.count == scale.defaultThresholds().count else { return false }
        guard values.allSatisfy({ $0 > 0 && $0 <= 100 }) else { return false }
        return zip(values, values.dropFirst()).allSatisfy { $0 > $1 }
    }

    /// Üblicher Schlüssel ohne eigene Grenzen.
    func defaultThresholds(passMark: Double = GradingScale.defaultPassMark) -> [Double] {
        let pass = min(max(passMark, 30), 70)
        func above(_ base: Double) -> Double { pass + (base - 50) / 50 * (100 - pass) }
        switch self {
        case .germany: return [above(92), above(81), above(67), pass, 30 * pass / 50]
        case .austria: return [above(89), above(76), above(63), pass]
        case .points: return [95, 90, 85, 80, 75, 70, 65, 60, 55, 50, 45, 39, 33, 27, 20]
        case .portugal: return [90, 70, 50, 20]
        case .swiss, .twenty, .ten, .italy, .dutch, .percent: return []
        }
    }

    func grade(percent: Double, passMark: Double = GradingScale.defaultPassMark, defaults: UserDefaults = .standard) -> Grade {
        let p = min(max(percent, 0), 100)
        if self == .percent {
            return Grade(scale: self, value: Int(p.rounded()), short: p.percentText, word: T("grade.percent.word"), quality: p / 100)
        }
        if isLinear {
            let value = linearValue(percent: p)
            return Grade(scale: self, value: Int(value.rounded()), short: value.points,
                         word: T("grade.outOf", linearRange.highest.points), quality: p / 100, linearPassing: p >= passLine() - 0.0001)
        }
        let limits = thresholds(passMark: passMark, defaults: defaults)
        let index = limits.firstIndex { p >= $0 - 0.0001 } ?? limits.count
        switch self {
        case .germany:
            let value = index + 1
            var tendency = ""
            if value < 6 {
                let lower = limits[index]
                let upper = index == 0 ? 100 : limits[index - 1]
                let position = upper > lower ? (p - lower) / (upper - lower) : 1
                if position < 1.0 / 3.0 { tendency = "−" } else if position >= 2.0 / 3.0 && value > 1 { tendency = "+" }
            }
            return Grade(scale: self, value: value, short: "\(value)\(tendency)", word: T("grade.de.\(value)"),
                         quality: Double(6 - value) / 5)
        case .austria:
            let value = index + 1
            return Grade(scale: self, value: value, short: "\(value)", word: T("grade.at.\(value)"), quality: Double(5 - value) / 4)
        case .points:
            let value = 15 - index
            return Grade(scale: self, value: value, short: "\(value)", word: T("grade.points", value), quality: Double(value) / 15)
        case .portugal:
            let value = 5 - index
            return Grade(scale: self, value: value, short: "\(value)", word: T("grade.outOf", 5.0.points), quality: Double(value - 1) / 4)
        case .swiss, .twenty, .ten, .italy, .dutch, .percent:
            // Oben schon beantwortet.
            return Grade(scale: self, value: Int(p.rounded()), short: p.percentText, word: T("grade.percent.word"), quality: p / 100)
        }
    }
}

struct Grade: Equatable {
    let scale: GradingScale
    /// Note (1 bis 6 bzw. 1 bis 5) oder Punkte (0 bis 15).
    let value: Int
    /// Kurz, z. B. "2+".
    let short: String
    /// In Worten, z. B. "gut".
    let word: String
    /// 0 (schwach) bis 1 (sehr gut), für Farben.
    let quality: Double
    /// Bei gleichmäßigen Schlüsseln: ob die Bestehensgrenze erreicht ist.
    var linearPassing = false

    /// Für die Bedienungshilfe: „Note 2+, gut“, bei reinen Prozenten „72 %, richtig“.
    var spoken: String {
        scale == .percent ? short + ", " + word : T("a11y.grade", short, word)
    }

    var isPassing: Bool {
        switch scale {
        case .germany: return value <= 4
        case .austria: return value <= 4
        case .points: return value >= 5
        case .portugal: return value >= 3
        case .swiss, .twenty, .ten, .italy, .dutch: return linearPassing
        case .percent: return value >= 50
        }
    }
}

/// Dünne Hülle um das Mitteilungs-Center (Rotstift-P6b): Im Betrieb ist es `UNUserNotificationCenter`,
/// in Tests eine Attrappe, die mitschreibt, welche Kennungen abbestellt werden.
protocol RepeatReminderCenter: AnyObject {
    func removePendingNotificationRequests(withIdentifiers identifiers: [String])
    func removeAllDeliveredNotifications()
    func pendingReminderIDs() async -> [String]
}

extension UNUserNotificationCenter: RepeatReminderCenter {
    func pendingReminderIDs() async -> [String] {
        await pendingNotificationRequests().map(\.identifier)
    }
}

/// Nachbereitung einer Arbeit: besprechen, Fehler verstehen, üben, nach einer Woche wiederholen.
enum FollowUp {
    static let repeatAfterDays = 7

    /// Anfang des siebten Tags nach der Korrektur: Die Erinnerung kommt an diesem Tag um 17 Uhr, dann muss der Schritt
    /// schon offen sein (vorher erst zur Uhrzeit der Korrektur, abends also zu spät).
    static func repeatDate(for correction: Correction, calendar: Calendar = TextLanguage.calendar) -> Date {
        let day = calendar.date(byAdding: .day, value: repeatAfterDays, to: correction.createdAt) ?? correction.createdAt
        return calendar.startOfDay(for: day)
    }

    /// Anfang der Kennung jeder Wiederhol-Erinnerung.
    static let repeatReminderPrefix = "rotstift.repeat."

    static func repeatReminderID(for correction: Correction) -> String {
        repeatReminderPrefix + correction.id.uuidString
    }

    /// Lokale Erinnerung zum Wiederholen nach einer Woche (nur auf dem iPhone, kein Server).
    @MainActor
    static func scheduleRepeatReminder(for correction: Correction) {
        // Ohne Übungen gibt es nichts zu wiederholen, also auch keine Erinnerung.
        guard correction.practiceCount > 0 else { return }
        let id = repeatReminderID(for: correction)
        let topic = correction.topic.isEmpty ? correction.subject.title : correction.topic
        Task {
            guard await Reminders.requestPermission() else { return }
            await Reminders.scheduleOnce(id: id, afterDays: repeatAfterDays, hour: 17,
                                         title: T("reminder.repeat.title"), body: T("reminder.repeat.body", topic))
        }
    }

    /// Nach „Rückgängig“: die Erinnerung zum alten Tag wieder stellen, ohne neu nach der Erlaubnis zu fragen.
    @MainActor
    static func restoreRepeatReminder(for correction: Correction) {
        guard correction.practiceCount > 0, correction.repeatedAt == nil,
              let date = Calendar.current.date(bySettingHour: 17, minute: 0, second: 0, of: repeatDate(for: correction)) else { return }
        let id = repeatReminderID(for: correction)
        let topic = correction.topic.isEmpty ? correction.subject.title : correction.topic
        Task {
            guard await Reminders.isAuthorized() else { return }
            await Reminders.scheduleOnce(id: id, at: date, title: T("reminder.repeat.title"), body: T("reminder.repeat.body", topic))
        }
    }

    /// Schon am Vormittag wiederholt: Die Erinnerung um 17 Uhr fällt weg.
    static func dropRepeatReminder(for correction: Correction, cancel: ([String]) -> Void = { Reminders.cancel($0) }) {
        guard correction.repeatedAt != nil else { return }
        cancel([repeatReminderID(for: correction)])
    }

    /// Arbeiten löschen und danach ihre Erinnerungen beim Mitteilungs-Center abbestellen (Rotstift-P6, P6b):
    /// genau die Kennungen der gelöschten Arbeiten gehen an `removePendingNotificationRequests`.
    /// Im Betrieb das echte Center, in Tests eine Attrappe.
    /// `false` = ließ sich nicht löschen, dann bleibt alles stehen, auch die Erinnerungen.
    @MainActor @discardableResult
    static func delete(_ corrections: [Correction], in context: ModelContext,
                       center: RepeatReminderCenter = UNUserNotificationCenter.current()) -> Bool {
        delete(corrections, in: context, cancel: { center.removePendingNotificationRequests(withIdentifiers: $0) })
    }

    /// Wie oben, Abbestellen über eine frei wählbare Funktion (nur für Tests, wie auch `saving`).
    @MainActor @discardableResult
    static func delete(_ corrections: [Correction], in context: ModelContext, cancel: ([String]) -> Void,
                       saving write: ((ModelContext) throws -> Void)? = nil) -> Bool {
        guard !corrections.isEmpty else { return true }
        // Nach dem Löschen lässt sich keine Arbeit mehr lesen: die Kennungen vorher merken.
        let reminders: [String] = corrections.map { repeatReminderID(for: $0) }
        corrections.forEach { context.delete($0) }
        guard context.sichern(write) else { return false }
        cancel(reminders)
        // Das Zwischenergebnis der KI enthält die Abschrift der Antworten und muss mit der Arbeit verschwinden.
        LocalTraces.clearResultCache()
        LocalTraces.clearSheets()
        SheetImages.clear()
        pruneGoals(in: context, cancel: cancel)
        return true
    }

    /// Lernziele, die in keiner übrigen Arbeit mehr vorkommen: aus dem Protokoll nehmen und ihre Erinnerung abbestellen.
    @MainActor
    static func pruneGoals(in context: ModelContext, cancel: ([String]) -> Void = { Reminders.cancel($0) }) {
        let remaining = (try? context.fetch(FetchDescriptor<Correction>())) ?? []
        let gone = GoalLog.prune(keeping: Insights.goalIDs(remaining))
        if !gone.isEmpty { cancel(gone) }
    }

    /// Kennungen aus `pending`, die Wiederhol-Erinnerungen von Margino sind (auch zu längst gelöschten Arbeiten).
    static func repeatReminderIDs(in pending: [String]) -> [String] {
        pending.filter { $0.hasPrefix(repeatReminderPrefix) }
    }

    /// „Alle Daten löschen“: alle Wiederhol-Erinnerungen und Lernziel-Erinnerungen abbestellen, Lernziel-Protokoll leeren.
    /// Auch schon zugestellte Mitteilungen verschwinden: Sie nennen Lernziele und Arbeiten, die es nicht mehr gibt.
    @MainActor
    static func cancelAllReminders(center: RepeatReminderCenter = UNUserNotificationCenter.current(),
                                   cancel: @escaping ([String]) -> Void = { Reminders.cancel($0) }) {
        LocalTraces.clearResultCache()
        LocalTraces.clearSheets()
        cancel(GoalLog.ids)
        GoalLog.clear()
        center.removeAllDeliveredNotifications()
        Task { @MainActor in
            await cancelPendingRepeatReminders(in: center, cancel: cancel)
        }
    }

    /// Alle noch geplanten Wiederhol-Erinnerungen des Centers abbestellen (auch zu längst gelöschten Arbeiten).
    /// Ohne `cancel` geht die Liste direkt an `removePendingNotificationRequests` des Centers. Gibt die Kennungen zurück.
    @MainActor @discardableResult
    static func cancelPendingRepeatReminders(in center: RepeatReminderCenter,
                                             cancel: (([String]) -> Void)? = nil) async -> [String] {
        let ids = repeatReminderIDs(in: await center.pendingReminderIDs())
        guard !ids.isEmpty else { return [] }
        if let cancel { cancel(ids) } else { center.removePendingNotificationRequests(withIdentifiers: ids) }
        return ids
    }

    static func isDone(_ step: FollowUpStep, _ c: Correction) -> Bool {
        switch step {
        case .discuss: return c.discussedAt != nil
        case .understand: return c.understoodAt != nil
        case .practice: return c.practiceCount == 0 || c.practiceOpen == 0
        case .repeatLater: return c.repeatedAt != nil || c.practiceCount == 0
        }
    }

    /// Nächster offener Schritt; `nil`, wenn alles erledigt ist.
    static func nextStep(_ c: Correction) -> FollowUpStep? {
        FollowUpStep.allCases.first { !isDone($0, c) }
    }

    /// Erledigte Schritte; sie stehen über dem nächsten, so liest sich die Reihe 1, 2, 3, 4 von oben nach unten.
    static func doneSteps(_ c: Correction) -> [FollowUpStep] {
        FollowUpStep.allCases.filter { isDone($0, c) }
    }

    /// Was nach dem nächsten Schritt noch kommt.
    static func laterSteps(_ c: Correction) -> [FollowUpStep] {
        let next = nextStep(c)
        return FollowUpStep.allCases.filter { $0 != next && !isDone($0, c) }
    }

    static func isComplete(_ c: Correction) -> Bool { nextStep(c) == nil }

    /// Ob der nächste Schritt heute machbar ist (Wiederholen erst nach einer Woche).
    static func isActionable(_ c: Correction, now: Date = .now) -> Bool {
        guard let step = nextStep(c) else { return false }
        return step != .repeatLater || now >= repeatDate(for: c)
    }

    /// Was als Nächstes dran ist, über alle Arbeiten: zuerst die neueste machbare.
    static func nextUp(_ corrections: [Correction], now: Date = .now) -> Correction? {
        corrections.sorted { $0.createdAt > $1.createdAt }.first { isActionable($0, now: now) }
    }
}

/// Kennzahlen für den Lernstand.
enum Insights {
    struct SubjectSummary: Identifiable {
        let subject: Subject
        let count: Int
        let average: Double
        /// Veränderung der letzten Arbeit gegenüber dem Schnitt davor (Prozentpunkte); `nil` bei nur einer Arbeit.
        let trend: Double?
        var id: String { subject.rawValue }
    }

    static func subjects(_ corrections: [Correction]) -> [SubjectSummary] {
        // Arbeiten mit offenen (unsicher gelesenen) Aufgaben zählen erst, wenn sie geklärt sind; freie Texte zählen nicht.
        Dictionary(grouping: corrections.filter(\.countsForProgress), by: \.subject).map { subject, items in
            let sorted = items.sorted { $0.createdAt < $1.createdAt }
            let average = sorted.map(\.percent).reduce(0, +) / Double(sorted.count)
            var trend: Double?
            if sorted.count >= 2, let last = sorted.last {
                let before = sorted.dropLast().map(\.percent)
                trend = last.percent - before.reduce(0, +) / Double(before.count)
            }
            return SubjectSummary(subject: subject, count: sorted.count, average: average, trend: trend)
        }
        .sorted { $0.count == $1.count ? $0.subject.rawValue < $1.subject.rawValue : $0.count > $1.count }
    }

    /// "Das kommt immer wieder": Sprachregeln und Übungsschwerpunkte, die in mindestens zwei Arbeiten auftauchen.
    static func recurring(_ corrections: [Correction], minWorks: Int = 2) -> [(text: String, works: Int)] {
        var texts: [String: String] = [:]
        var counts: [String: Int] = [:]
        for analysis in corrections.compactMap(\.analysis) {
            let rules = (analysis.shownTextReview?.corrections ?? []).map(\.rule)
            var inThisWork = Set<String>()
            for raw in rules + analysis.practiceFocus {
                let text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                let key = text.lowercased()
                guard !key.isEmpty, inThisWork.insert(key).inserted else { continue }
                if texts[key] == nil { texts[key] = text }
                counts[key, default: 0] += 1
            }
        }
        let all: [(text: String, works: Int)] = counts.compactMap { key, works in
            guard works >= minWorks, let text = texts[key] else { return nil }
            return (text: text, works: works)
        }
        return all.sorted { a, b in a.works == b.works ? a.text < b.text : a.works > b.works }
    }

    /// Fehlerarten über alle Arbeiten, häufigste zuerst.
    static func errorCounts(_ corrections: [Correction]) -> [(ErrorType, Int)] {
        let all = corrections.compactMap(\.analysis).flatMap(\.mistakes).map(\.errorKind).filter { $0 != .none }
        return Dictionary(grouping: all, by: { $0 }).map { ($0.key, $0.value.count) }
            .sorted { $0.1 == $1.1 ? $0.0.rawValue < $1.0.rawValue : $0.1 > $1.1 }
    }

    /// Bezugsgröße für die Strichliste: alle bewerteten Aufgaben (ohne unsichere und ausgenommene).
    static func gradedTaskCount(_ corrections: [Correction]) -> Int {
        corrections.compactMap(\.analysis).reduce(0) { sum, analysis in
            sum + analysis.tasks.filter { !$0.needsCheck && !$0.excluded }.count
        }
    }

    static func practiceSolved(_ corrections: [Correction]) -> Int {
        corrections.reduce(0) { $0 + $1.practiceDone.count }
    }

    /// Ob sich ein Fach bei der letzten Arbeit um mindestens 10 Prozentpunkte verbessert hat.
    static func hasImproved(_ corrections: [Correction]) -> Bool {
        subjects(corrections).contains { ($0.trend ?? 0) >= 10 }
    }
}

/// Ein Lernziel je Kind und Fach: der Schwerpunkt, der in den letzten Arbeiten am häufigsten vorkam.
struct LearningGoal: Equatable, Identifiable {
    let learner: Learner
    let subject: Subject
    let text: String
    /// In wie vielen der letzten Arbeiten (Kind + Fach) der Punkt vorkam.
    let works: Int
    /// Datum der neuesten Arbeit dieser Gruppe: Eine Übung davor gilt nicht mehr als „geübt“.
    var latest: Date = .distantPast
    var id: String { LearningGoal.id(learner: learner.rawValue, subject: subject.rawValue, text: text) }

    static func id(learner: String, subject: String, text: String) -> String {
        "\(learner)|\(subject)|\(text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased())"
    }
}

extension Insights {
    /// Ein Ziel je Kind und Fach, nur aus Arbeiten mit feststehendem Ergebnis, häufigstes zuerst.
    static func goals(_ corrections: [Correction]) -> [LearningGoal] {
        let groups = Dictionary(grouping: corrections.filter(\.isSettled)) { "\($0.learnerRaw)|\($0.subjectRaw)" }
        let goals: [(goal: LearningGoal, latest: Date)] = groups.compactMap { _, items in
            let recent = Array(items.sorted { $0.createdAt > $1.createdAt }.prefix(5))
            guard let first = recent.first, let top = recurring(recent, minWorks: 1).first else { return nil }
            return (LearningGoal(learner: first.learner, subject: first.subject, text: top.text, works: top.works,
                                 latest: first.createdAt), first.createdAt)
        }
        return goals.sorted { $0.goal.works == $1.goal.works ? $0.latest > $1.latest : $0.goal.works > $1.goal.works }.map(\.goal)
    }

    /// Kennungen aller Lernziele, die aus diesen Arbeiten entstehen können.
    static func goalIDs(_ corrections: [Correction]) -> Set<String> {
        var ids = Set<String>()
        for correction in corrections {
            guard let analysis = correction.analysis else { continue }
            let rules = (analysis.shownTextReview?.corrections ?? []).map(\.rule)
            for text in rules + analysis.practiceFocus {
                ids.insert(LearningGoal.id(learner: correction.learner.rawValue, subject: correction.subject.rawValue, text: text))
            }
        }
        return ids
    }
}

/// Wann ein Lernziel zuletzt als geübt markiert wurde. Nur auf dem Gerät; zählt nicht als Lernfortschritt.
enum GoalLog {
    private static let key = "rotstift.goals.practiced"
    /// Zu welchen Zielen das Übungsblatt schon geöffnet war: Erst dann lässt sich „Geübt“ abhaken.
    private static let startedKey = "rotstift.goals.started"

    static func hasStarted(_ goal: LearningGoal) -> Bool {
        guard let stamp = all(startedKey)[goal.id] else { return false }
        return Date(timeIntervalSince1970: stamp) >= goal.latest
    }

    static func markStarted(_ goal: LearningGoal, at date: Date = .now) {
        var log = all(startedKey)
        log[goal.id] = date.timeIntervalSince1970
        save(log, startedKey)
    }

    /// Kam der Punkt nach dem Üben in einer neuen Arbeit wieder vor, ist das Ziel wieder offen.
    static func practicedAt(_ goal: LearningGoal) -> Date? {
        guard let stamp = all(key)[goal.id] else { return nil }
        let date = Date(timeIntervalSince1970: stamp)
        return date >= goal.latest ? date : nil
    }

    /// Entfernt Einträge, deren Lernziel es nicht mehr gibt, und gibt ihre Kennungen zurück.
    static func prune(keeping ids: Set<String>) -> [String] {
        save(all(startedKey).filter { ids.contains($0.key) }, startedKey)
        let log = all(key)
        let gone = log.keys.filter { !ids.contains($0) }.sorted()
        guard !gone.isEmpty else { return [] }
        save(log.filter { ids.contains($0.key) }, key)
        return gone
    }

    static func markPracticed(_ goal: LearningGoal, at date: Date = .now) {
        var log = all(key)
        log[goal.id] = date.timeIntervalSince1970
        save(log, key)
    }

    /// Kennungen aller als geübt markierten Ziele (dieselben wie ihre Erinnerungen).
    static var ids: [String] { Array(all(key).keys) }

    /// Beide Protokolle, wie sie gerade stehen (für „Rückgängig“).
    static func snapshot() -> [[String: Double]] { [all(key), all(startedKey)] }

    /// Holt zurück, was seit der Aufnahme verschwunden ist; Neueres bleibt.
    static func restore(_ snapshot: [[String: Double]]) {
        for (name, old) in zip([key, startedKey], snapshot) {
            save(all(name).merging(old) { now, _ in now }, name)
        }
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
        UserDefaults.standard.removeObject(forKey: startedKey)
    }

    private static func save(_ log: [String: Double], _ key: String) {
        if let data = try? JSONEncoder().encode(log) { UserDefaults.standard.set(data, forKey: key) }
    }

    private static func all(_ key: String) -> [String: Double] {
        guard let data = UserDefaults.standard.data(forKey: key) else { return [:] }
        return (try? JSONDecoder().decode([String: Double].self, from: data)) ?? [:]
    }
}

/// Dateien, die neben den gespeicherten Arbeiten auf dem iPhone entstehen und beim Löschen mit weg müssen.
enum LocalTraces {
    /// Zwischenergebnisse der Auswertung (legt der Kern an, höchstens 14 Tage alt): dieselbe Aufnahme kostet so kein zweites Mal.
    static var resultFolder: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent("PhotoCoreResults", isDirectory: true)
    }

    static func clearResultCache(in folder: URL? = resultFolder) {
        guard let folder else { return }
        try? FileManager.default.removeItem(at: folder)
    }

    /// Zum Teilen erzeugte PDFs (Korrekturbogen, Übungsblatt). Beim Start und beim Löschen aufräumen.
    static func clearSheets(in folder: URL = FileManager.default.temporaryDirectory) {
        let files = (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
        for file in files where file.pathExtension.lowercased() == "pdf" {
            try? FileManager.default.removeItem(at: file)
        }
    }
}

extension GradeHold {
    /// Grund ist eine unsicher gelesene Stelle (dafür gibt es die eigene Leseprüfung).
    var isReadingCheck: Bool { if case .needsCheck = self { return true } else { return false } }
}

extension CorrectionAnalysis {
    /// Vermerk für Aufgaben, die ohne Wertung bleiben (Nr. 37: in allen Ansichten gleich).
    var excludedNote: String? {
        switch excludedCount {
        case 0: return nil
        case 1: return T("excluded.one")
        default: return T("excluded.many", excludedCount)
        }
    }

    /// Alles, was neben Punkten und Note zu wissen ist: ohne Wertung, vielleicht nicht erkannt.
    var sideNote: String? {
        let notes = [excludedNote].compactMap { $0 } + missed.filter { $0.count == 2 }.map { T("missed.between", $0[0], $0[1]) }
        return notes.isEmpty ? nil : notes.joined(separator: "\n")
    }
}
