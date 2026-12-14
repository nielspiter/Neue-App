import Foundation

/// Wie eine Übergabe gelaufen ist. Sachlich, ohne Bewertung des anderen Elternteils.
enum HandoverOutcome: String, Codable, CaseIterable, Sendable {
    case onTime
    case late
    case missed
}

/// Notiz zu einer Übergabe.
struct HandoverNote: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var day: CivilDay
    var outcome: HandoverOutcome
    /// Verspätung in Minuten (nur bei `late`).
    var minutesLate: Int = 0
    var text: String = ""
    var createdAt = Date()
}

/// Termin der Kinder (z. B. aus einem Elternbrief): Elternabend, schulfrei, Ausflug.
struct FamilyEvent: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    var day: CivilDay
    /// Beginn in Minuten nach Mitternacht; nil = ganztägig.
    var startMinutes: Int?
    var endMinutes: Int?
    /// Was mitgeben oder vorbereiten.
    var bring: [String] = []
    /// Wer hinbringt oder sich kümmert; nil = noch offen.
    var responsible: ParentRole?
    var note: String = ""
}

/// Alles, was die App speichert. Liegt nur auf diesem iPhone (siehe `DataStore`).
struct AppData: Codable, Sendable {
    var version = 1
    var otherParentName: String = ""
    var children: [Child] = []
    var plan: CarePlan?
    var swaps: [SwapRequest] = []
    var expenses: [Expense] = []
    var handoverNotes: [HandoverNote] = []
    var events: [FamilyEvent] = []
    var state: GermanState?
    var holidaySplit = HolidaySplit()
    /// Eigene Ferienzeiten (z. B. wenn ein Land noch nicht in der Daten-Datei steht).
    var ownHolidays: [DayRange] = []
}
