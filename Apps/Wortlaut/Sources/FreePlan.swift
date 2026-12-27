import Foundation
import PhotoCore

/// Was ohne Fonotinta Plus geht. Die Zahl der Gespräche je Woche regelt `Allowance`.
enum FreePlan {
    /// So viele Ordner sind gratis.
    static let folders = 2

    /// Text und Ton immer gratis; PDF und Untertitel gehören zum Abo.
    static func allows(_ format: ExportFormat, hasAccess: Bool) -> Bool {
        switch format {
        case .txt, .audio: return true
        case .pdf, .srt: return hasAccess
        }
    }

    /// Ein weiterer Ordner. Vorhandene bleiben immer benutzbar.
    static func allowsFolder(existing: Int, hasAccess: Bool) -> Bool { hasAccess || existing < folders }

    static func allowsSummary(hasAccess: Bool) -> Bool { hasAccess }
}

extension Purchases {
    /// Ist Fonotinta Plus offen? Überall in der App statt `hasAccess` fragen.
    /// Startargument (nur Debug, für Bedientests): `-qaPlan free` zeigt die Gratisfassung auch dann, wenn im Simulator noch ein Testkauf liegt.
    var hasPlus: Bool {
        #if DEBUG
        if UserDefaults.standard.string(forKey: "qaPlan") == "free" { return false }
        #endif
        return hasAccess
    }
}
