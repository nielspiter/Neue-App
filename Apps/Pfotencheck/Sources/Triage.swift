import Foundation

/// Ein Warnzeichen, bei dem man nicht auf ein Foto wartet, sondern sofort zum Tierarzt fährt.
struct RedFlag: Identifiable, Hashable {
    let id: String
    let systemImage: String
    var title: String { T("flag.\(id)") }
}

/// Angaben vor dem Foto (Kurz-Abfrage).
struct CheckSession: Equatable {
    var petID: UUID?
    var area: BodyArea = .skin
    /// "today", "days", "week"
    var since: String = "days"
    /// "normal", "quiet", "ill"
    var general: String = "normal"
    var flags: Set<String> = []
    /// Kontrollfoto zu diesem früheren Check.
    var followUpOf: UUID?
}

/// Sicherheitsregeln der App. Sie gelten zusätzlich zur Einschätzung der KI und können sie nur
/// dringender machen, nie harmloser.
enum Triage {
    static func redFlags(for species: Species) -> [RedFlag] {
        var flags = [
            RedFlag(id: "breathing", systemImage: "lungs.fill"),
            RedFlag(id: "collapse", systemImage: "bolt.heart.fill"),
            RedFlag(id: "bleeding", systemImage: "drop.fill"),
            RedFlag(id: "poison", systemImage: "exclamationmark.triangle.fill"),
            RedFlag(id: "eye_injury", systemImage: "eye.trianglebadge.exclamationmark.fill"),
            RedFlag(id: "heat", systemImage: "thermometer.sun.fill"),
            RedFlag(id: "urine", systemImage: "drop.triangle.fill")
        ]
        switch species {
        case .dog:
            flags.insert(RedFlag(id: "belly", systemImage: "circle.circle.fill"), at: 3)
        case .cat:
            flags.append(RedFlag(id: "cat_food", systemImage: "fork.knife"))
        case .rabbit, .small_pet:
            flags.append(RedFlag(id: "rabbit_food", systemImage: "fork.knife"))
        case .bird:
            flags.append(RedFlag(id: "bird_fluffed", systemImage: "wind"))
        case .other:
            break
        }
        return flags
    }

    /// Mindest-Dringlichkeit aus den eigenen Angaben, unabhängig vom Foto.
    static func floor(session: CheckSession, species: Species, ageGroup: AgeGroup) -> Urgency {
        if !session.flags.isEmpty { return .emergency }
        var level: Urgency = .watch
        switch session.general {
        case "ill": level = .today
        case "quiet": level = (species.isFragile || ageGroup != .adult) ? .today : .soon
        default: break
        }
        if session.since == "week" { level = max(level, .soon) }
        return level
    }

    /// Endgültige Dringlichkeit: das Strengere aus KI und eigenen Angaben.
    /// Ist das Foto schlecht, gibt es kein "nur beobachten".
    static func finalUrgency(analysis: PetCheckAnalysis, floor: Urgency) -> Urgency {
        var level = max(Urgency(raw: analysis.urgency), floor)
        if analysis.photoQuality == "poor" { level = max(level, .soon) }
        return level
    }

    static func followUpDate(from date: Date, days: Int, urgency: Urgency, calendar: Calendar = .current) -> Date? {
        guard urgency != .emergency, days > 0 else { return nil }
        return calendar.date(byAdding: .day, value: min(days, 30), to: date)
    }

    /// Empfohlener Abstand der Vorsorge: jährlich, bei älteren Tieren halbjährlich.
    static func checkupIntervalMonths(_ ageGroup: AgeGroup) -> Int {
        ageGroup == .senior ? 6 : 12
    }

    static func nextCheckup(last: Date?, ageGroup: AgeGroup, calendar: Calendar = .current) -> Date? {
        guard let last else { return nil }
        return calendar.date(byAdding: .month, value: checkupIntervalMonths(ageGroup), to: last)
    }

    /// Ungefähres Datum der letzten Vorsorge aus der Antwort im Fragebogen.
    static func estimatedLastCheckup(answer: String?, now: Date = .now, calendar: Calendar = .current) -> Date? {
        switch answer {
        case "lt6": return calendar.date(byAdding: .month, value: -3, to: now)
        case "lt12": return calendar.date(byAdding: .month, value: -9, to: now)
        case "gt12": return calendar.date(byAdding: .month, value: -15, to: now)
        default: return nil
        }
    }

    /// Zählt diese Auswertung als Gratis-Check? Nicht bei unbrauchbarem Foto und nicht beim Kontrollfoto,
    /// sonst stimmt die Tabelle der Bezahlseite ("Kontrollfotos inklusive") nicht.
    static func countsAsCheck(_ analysis: PetCheckAnalysis, isFollowUp: Bool) -> Bool {
        analysis.isUsable && analysis.photoQuality != "poor" && !isFollowUp
    }

    /// Antworten der Kurz-Abfrage als lesbarer Satz für die Praxis, z. B. "Seit ein paar Tagen · wirkt ruhiger".
    static func answersText(since: String, general: String, flags: String) -> String {
        var parts: [String] = []
        if ["today", "days", "week"].contains(since) { parts.append(T("report.since.\(since)")) }
        if ["normal", "quiet", "ill"].contains(general) { parts.append(T("report.general.\(general)")) }
        let signs = flags.split(separator: ",").map { T("flag.\($0)") }
        if !signs.isEmpty { parts.append(T("report.signs", signs.joined(separator: ", "))) }
        return parts.joined(separator: " · ")
    }

    /// Text zum Teilen mit der Tierarztpraxis.
    static func vetReport(petName: String, speciesName: String, checks: [HealthCheck]) -> String {
        let dateStyle = Date.FormatStyle(date: .abbreviated, time: .omitted)
        var lines = [T("report.title", petName, speciesName), ""]
        for check in checks.sorted(by: { $0.date > $1.date }) {
            lines.append("• \(check.date.formatted(dateStyle)) · \(T("area.\(check.areaRaw)")) · \(T("urgency.\(check.urgencyRaw).short"))")
            lines.append("  \(check.headline)")
            let answers = answersText(since: check.sinceRaw, general: check.generalRaw, flags: check.flagsRaw)
            if !answers.isEmpty { lines.append("  " + answers) }
            if let analysis = check.analysis {
                for observation in analysis.observations { lines.append("  – \(observation)") }
            }
            if check.bodyScore > 0 { lines.append("  " + T("report.body", check.bodyScore)) }
            if !check.note.isEmpty { lines.append("  " + T("report.note", check.note)) }
        }
        lines.append("")
        lines.append(T("report.footer"))
        return lines.joined(separator: "\n")
    }
}
