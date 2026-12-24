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
    /// Beide Eltern gehen hin (dann ist `responsible` nil). Optional, damit ältere Daten lesbar bleiben.
    var together: Bool?
}

/// Was bei der Übergabe mitgeht (Rucksack, Turnbeutel …). Abgehakt gilt nur für die eine Übergabe.
struct PackItem: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    /// Tag der Übergabe, für die das Teil zuletzt abgehakt wurde.
    var checkedFor: CivilDay?

    init(id: UUID = UUID(), title: String, checkedFor: CivilDay? = nil) {
        self.id = id
        self.title = title
        self.checkedFor = checkedFor
    }

    /// Abgehakt für diese Übergabe? Bei der nächsten Übergabe ist die Liste wieder leer.
    func isChecked(for day: CivilDay) -> Bool { checkedFor == day }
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
    /// Mitgabe-Liste für Übergaben. Optional, damit ältere Daten lesbar bleiben (gilt für alles Folgende).
    var packList: [PackItem]?
    /// Frühere Pläne, damit Kalender und Berichte über vergangene Monate stimmen.
    var pastPlans: [PastPlan]?
    /// Übliche Aufteilung je Kategorie: mein Anteil in Prozent (Schlüssel = `ExpenseCategory.rawValue`).
    var categoryShares: [String: Int]?
    /// Währung aller Beträge (ISO-Kürzel); nil = Euro.
    var currency: String?
    /// Erinnerung am Abend vor jeder Übergabe.
    var handoverReminder: Bool?

    /// Mein üblicher Anteil für eine Kategorie, 50 ohne eigene Angabe.
    func share(for category: ExpenseCategory) -> Int { min(max(categoryShares?[category.rawValue] ?? 50, 0), 100) }

    /// Neuen Plan übernehmen; der bisherige bleibt für die Zeit davor erhalten.
    mutating func adopt(_ new: CarePlan) {
        let archived = PastPlan.archive(pastPlans ?? [], replacing: plan, with: new)
        pastPlans = archived.isEmpty ? nil : archived
        plan = new
    }
}
