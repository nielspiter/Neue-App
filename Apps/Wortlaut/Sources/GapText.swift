import Foundation

/// Worte für Lücken, gleich in der Abschrift und in geteilten Texten.
enum GapText {
    /// „90 Sek.“ oder „3 Min.“; nie „1 Min.“, damit „Hier fehlen …“ immer stimmt.
    static func length(_ seconds: Double) -> String {
        let whole = max(2, Int(seconds.rounded()))
        return whole < 120 ? T("time.seconds", whole) : T("folders.minutes", Int((seconds / 60).rounded()))
    }

    static func title(_ gap: Gap) -> String {
        switch gap.kind {
        case .pause: return T("gap.title.pause", length(gap.missing))
        case .crash: return T("gap.title.crash")
        case .text: return T("gap.title.text", length(gap.missing))
        case .interruption, .storage, .damaged: return T("gap.title.audio", length(gap.missing))
        }
    }

    static func reason(_ gap: Gap) -> String {
        switch gap.kind {
        case .pause: return T("gap.why.pause")
        case .crash: return T("gap.why.crash")
        case .text: return T("gap.why.text")
        case .interruption: return T("gap.why.interruption")
        case .storage: return T("gap.why.storage")
        case .damaged: return T("gap.why.damaged")
        }
    }

    /// Eine Zeile für Text und PDF.
    static func line(_ gap: Gap) -> String { "[" + title(gap) + " " + reason(gap) + "]" }
}
