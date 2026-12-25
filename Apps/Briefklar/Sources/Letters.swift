import Foundation
import SwiftUI
import UserNotifications
import PhotoCore

/// Rechenlogik rund um Briefe: Datum lesen, Fristen, Reihenfolge, Erinnerungen.
enum Letters {
    /// Liest "2026-12-14" als Tag im Kalender des Nutzers.
    static func parseDay(_ text: String) -> Date? {
        let parts = text.trimmingCharacters(in: .whitespaces).split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, (1900...2200).contains(parts[0]), (1...12).contains(parts[1]), (1...31).contains(parts[2]) else { return nil }
        var components = DateComponents()
        components.year = parts[0]
        components.month = parts[1]
        components.day = parts[2]
        components.hour = 12
        return Calendar.current.date(from: components)
    }

    static func dayString(_ date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 2000, c.month ?? 1, c.day ?? 1)
    }

    /// Ganze Tage bis zur Frist (0 = heute, negativ = vorbei).
    static func daysLeft(until deadline: Date, now: Date = .now, calendar: Calendar = .current) -> Int {
        let from = calendar.startOfDay(for: now)
        let to = calendar.startOfDay(for: deadline)
        return calendar.dateComponents([.day], from: from, to: to).day ?? 0
    }

    /// Offene Briefe: zuerst nach Frist (nächste zuerst), ohne Frist nach Dringlichkeit, dann nach Eingang.
    static func sortedOpen(_ cases: [LetterCase]) -> [LetterCase] {
        cases.filter { !$0.isClosed }.sorted { a, b in
            switch (a.deadline, b.deadline) {
            case let (x?, y?): return x < y
            case (.some, nil): return true
            case (nil, .some): return false
            case (nil, nil):
                if a.urgency != b.urgency { return a.urgency > b.urgency }
                return a.createdAt > b.createdAt
            }
        }
    }

    /// Der Brief, um den man sich als Nächstes kümmern sollte.
    static func nextUp(_ cases: [LetterCase]) -> LetterCase? { sortedOpen(cases).first }

    struct Summary: Equatable {
        var open: Int
        var dueThisWeek: Int
        var overdue: Int
        var closed: Int
    }

    static func summary(of cases: [LetterCase], now: Date = .now) -> Summary {
        let open = cases.filter { !$0.isClosed }
        let days = open.compactMap { $0.deadline.map { daysLeft(until: $0, now: now) } }
        return Summary(
            open: open.count,
            dueThisWeek: days.filter { (0...7).contains($0) }.count,
            overdue: days.filter { $0 < 0 }.count,
            closed: cases.count - open.count
        )
    }

    /// Kurzer Text zur Frist, z. B. "Noch 5 Tage" oder "Heute fällig".
    static func countdownText(_ days: Int) -> String {
        switch days {
        case ..<(-1): return T("deadline.overdue.days", -days)
        case -1: return T("deadline.overdue.one")
        case 0: return T("deadline.today")
        case 1: return T("deadline.tomorrow")
        default: return T("deadline.days", days)
        }
    }

    /// Art einer Frist als kurzes Wort („Zahlung“, „Einspruch“ …).
    static func deadlineKindLabel(_ kind: String) -> String {
        ["respond", "pay", "appear", "submit_documents", "objection", "other"].contains(kind) ? T("deadline.kind.\(kind)") : T("deadline.kind.other")
    }

    /// „4 Schritte offen“ statt „0/4 erledigt“.
    static func stepsLeftText(_ item: LetterCase) -> String {
        let left = max(item.steps.count - item.completedSteps, 0)
        switch left {
        case 0: return T("letters.steps.none")
        case 1: return T("letters.steps.one")
        default: return T("letters.steps.left", left)
        }
    }

    /// Farbe einer offenen (nur vorgeschlagenen) Frist: neutral, bis der Ankunftstag bestätigt ist.
    static let openTint = Color.gray

    /// Frist eines gespeicherten Briefs als kurzer Text, offen mit „voraussichtlich“.
    static func deadlineText(_ item: LetterCase, style: Date.FormatStyle = .dateTime.day().month(.abbreviated)) -> String? {
        guard let deadline = item.deadline else { return nil }
        let text = deadline.formatted(style)
        return item.deadlineIsOpen ? T("deadline.probably.short", text) : text
    }

    /// Farbe zur Frist: rot bis 3 Tage oder vorbei, orange bis 14 Tage, sonst ruhig.
    static func tint(days: Int?, urgency: Urgency) -> Color {
        if let days {
            if days <= 3 { return .red }
            if days <= 14 { return .orange }
            return .green
        }
        switch urgency {
        case .high: return .red
        case .medium: return .orange
        case .low: return .green
        }
    }

    static func symbol(forSender kind: String) -> String {
        switch kind {
        case "tax_office": return "building.columns.fill"
        case "job_center", "employment_agency": return "briefcase.fill"
        case "pension": return "figure.walk.circle.fill"
        case "health_insurance": return "cross.case.fill"
        case "insurer": return "umbrella.fill"
        case "landlord": return "house.fill"
        case "bank": return "creditcard.fill"
        case "debt_collector": return "exclamationmark.triangle.fill"
        case "court": return "scalemass.fill"
        case "police": return "shield.lefthalf.filled"
        case "utility": return "bolt.fill"
        case "employer": return "person.2.fill"
        case "school": return "graduationcap.fill"
        case "authority": return "building.2.fill"
        default: return "envelope.fill"
        }
    }

    static func senderLabel(_ kind: String) -> String {
        switch kind {
        case "tax_office": return T("sender.tax_office")
        case "job_center": return T("sender.job_center")
        case "employment_agency": return T("sender.employment_agency")
        case "pension": return T("sender.pension")
        case "health_insurance": return T("sender.health_insurance")
        case "insurer": return T("sender.insurer")
        case "landlord": return T("sender.landlord")
        case "bank": return T("sender.bank")
        case "debt_collector": return T("sender.debt_collector")
        case "court": return T("sender.court")
        case "police": return T("sender.police")
        case "authority": return T("sender.authority")
        case "utility": return T("sender.utility")
        case "employer": return T("sender.employer")
        case "school": return T("sender.school")
        default: return T("sender.other")
        }
    }

    static func letterTypeLabel(_ type: String) -> String {
        switch type {
        case "information": return T("type.information")
        case "request": return T("type.request")
        case "bill": return T("type.bill")
        case "decision": return T("type.decision")
        case "reminder": return T("type.reminder")
        case "warning": return T("type.warning")
        default: return T("type.other")
        }
    }

    static func urgencyLabel(_ urgency: Urgency) -> String {
        switch urgency {
        case .low: return T("urgency.low")
        case .medium: return T("urgency.medium")
        case .high: return T("urgency.high")
        }
    }

    static func money(_ amount: LetterAnalysis.Amount) -> String {
        let code = amount.currency.count == 3 ? amount.currency.uppercased() : "EUR"
        return amount.value.formatted(.currency(code: code))
    }

    /// Fahrplan-Schritte eines Briefs, mit dem Stand des Nutzers.
    static func roadmapStates(stepCount: Int, completed: Int) -> [RoadmapStep.Status] {
        (0..<stepCount).map { index in
            if index < completed { return .done }
            if index == completed { return .current }
            return .upcoming
        }
    }

    // MARK: Land und Erklärsprache

    /// Land für Regeln und Beratungsstellen: Antwort im Fragebogen, sonst Einstellung des iPhones.
    static var country: String {
        if let answer = OnboardingStore.load()["country"], ["DE", "AT", "CH"].contains(answer) { return answer }
        let region = Locale.current.region?.identifier ?? "DE"
        return ["DE", "AT", "CH"].contains(region) ? region : "DE"
    }

    static let languageOptions: [LanguageOption] = [
        LanguageOption(id: "app", title: ""),
        LanguageOption(id: "simple_german", title: ""),
        LanguageOption(id: "English", title: "English"),
        LanguageOption(id: "Turkish", title: "Türkçe"),
        LanguageOption(id: "Arabic", title: "العربية"),
        LanguageOption(id: "Ukrainian", title: "Українська"),
        LanguageOption(id: "Russian", title: "Русский"),
        LanguageOption(id: "Polish", title: "Polski"),
        LanguageOption(id: "Romanian", title: "Română"),
        LanguageOption(id: "Persian", title: "فارسی"),
        LanguageOption(id: "Spanish", title: "Español")
    ]

    static func languageTitle(_ id: String) -> String {
        switch id {
        case "app": return T("lang.app")
        case "simple_german": return T("lang.simple")
        default: return languageOptions.first { $0.id == id }?.title ?? id
        }
    }

    // MARK: Erinnerungen (nur auf dem iPhone)

    static func reminderIDs(_ item: LetterCase) -> [String] {
        ["briefklar.\(item.id.uuidString).early", "briefklar.\(item.id.uuidString).day"]
    }

    /// Erinnert drei Tage vor der Frist und am Tag selbst um 9 Uhr.
    static func scheduleReminders(for item: LetterCase) async {
        let ids = reminderIDs(item)
        Reminders.cancel(ids)
        guard item.remindersOn, !item.isClosed, let deadline = item.deadline else { return }
        guard await Reminders.requestPermission() else { return }
        let calendar = Calendar.current
        // Offene Frist (Ankunftstag nicht bestätigt) heißt auch in der Mitteilung „voraussichtlich“.
        let open = item.deadlineIsOpen
        let plan: [(String, Int, String)] = [
            (ids[0], -3, open ? T("notify.early.open", item.title) : T("notify.early", item.title)),
            (ids[1], 0, open ? T("notify.day.open", item.title) : T("notify.day", item.title))
        ]
        for (id, offset, body) in plan {
            guard let day = calendar.date(byAdding: .day, value: offset, to: deadline) else { continue }
            var components = calendar.dateComponents([.year, .month, .day], from: day)
            components.hour = 9
            guard let fire = calendar.date(from: components), fire > .now else { continue }
            let content = UNMutableNotificationContent()
            content.title = T("notify.title")
            content.body = body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    static func cancelReminders(for item: LetterCase) {
        Reminders.cancel(reminderIDs(item))
    }
}

/// Eine wählbare Sprache für die Erklärung.
struct LanguageOption: Identifiable, Hashable {
    let id: String
    /// Name in der Sprache selbst; leer = übersetzter Name aus der App.
    let title: String
}

/// Eine Stelle, die bei Briefen hilft (Beratung, Anwalt). Nur feste Angaben in der App, keine Daten an Dritte.
struct AdviceCenter: Identifiable, Hashable {
    var id: String { name }
    let name: String
    let detail: String
    let url: URL?
}

enum AdviceCenters {
    /// Wann die Liste zuletzt geprüft wurde.
    static let asOf = "11/2026"

    static func list(topic: String, level: String, country: String) -> [AdviceCenter] {
        var result: [AdviceCenter] = []
        switch country {
        case "AT":
            switch topic {
            case "debt": result.append(center("Schuldenberatung", T("help.at.debt"), "https://www.schuldenberatung.at"))
            case "tenancy": result.append(center("Mietervereinigung Österreich", T("help.at.tenancy"), "https://mietervereinigung.at"))
            default: break
            }
            result.append(center("Arbeiterkammer", T("help.at.ak"), "https://www.arbeiterkammer.at"))
            if level == "lawyer" || topic == "general" {
                result.append(center("Erste anwaltliche Auskunft", T("help.at.lawyer"), "https://www.rechtsanwaelte.at"))
            }
        case "CH":
            switch topic {
            case "debt": result.append(center("Schuldenberatung Schweiz", T("help.ch.debt"), "https://www.schulden.ch"))
            case "tenancy": result.append(center("Mieterinnen- und Mieterverband", T("help.ch.tenancy"), "https://www.mieterverband.ch"))
            case "consumer": result.append(center("Stiftung für Konsumentenschutz", T("help.ch.consumer"), "https://www.konsumentenschutz.ch"))
            default: break
            }
            result.append(center(T("help.ch.lawyer.name"), T("help.ch.lawyer"), "https://www.sav-fsa.ch"))
        default:
            switch topic {
            case "consumer": result.append(center("Verbraucherzentrale", T("help.de.consumer"), "https://www.verbraucherzentrale.de"))
            case "debt": result.append(center(T("help.de.debt.name"), T("help.de.debt"), "https://www.meine-schulden.de"))
            case "tenancy": result.append(center("Deutscher Mieterbund", T("help.de.tenancy"), "https://www.mieterbund.de"))
            case "social": result.append(center("Sozialverband VdK", T("help.de.social"), "https://www.vdk.de"))
            case "tax": result.append(center(T("help.de.tax.name"), T("help.de.tax"), nil))
            case "labour": result.append(center(T("help.de.labour.name"), T("help.de.labour"), "https://www.dgb.de"))
            default: result.append(center("Verbraucherzentrale", T("help.de.consumer"), "https://www.verbraucherzentrale.de"))
            }
            result.append(center(T("help.de.aid.name"), T("help.de.aid"), nil))
            if level == "lawyer" {
                result.append(center("Deutsche Anwaltauskunft", T("help.de.lawyer"), "https://anwaltauskunft.de"))
            }
        }
        return result
    }

    /// Alle Stellen eines Landes für die Hilfe-Seite.
    static func all(country: String) -> [AdviceCenter] {
        var seen = Set<String>()
        return ["consumer", "debt", "tenancy", "social", "tax", "labour", "general"]
            .flatMap { list(topic: $0, level: "lawyer", country: country) }
            .filter { seen.insert($0.name).inserted }
    }

    private static func center(_ name: String, _ detail: String, _ url: String?) -> AdviceCenter {
        AdviceCenter(name: name, detail: detail, url: url.flatMap { URL(string: $0) })
    }
}
