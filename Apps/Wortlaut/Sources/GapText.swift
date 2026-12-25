import Foundation

/// Worte für Lücken, gleich in der Abschrift und in geteilten Texten.
enum GapText {
    /// „90 Sekunden“ oder „3 Minuten“; nie „1 Minute“, damit „Hier fehlen …“ immer stimmt.
    static func length(_ seconds: Double) -> String {
        let whole = max(2, Int(seconds.rounded()))
        return whole < 120 ? T("time.seconds", whole) : T("time.minutes", Int((seconds / 60).rounded()))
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

    /// Echte Uhrzeiten einer Stelle ohne Ton: „8:22 bis 8:24 Uhr.“. Die Zeiten in der Abschrift zählen nur aufgenommenen Ton,
    /// deshalb kommen frühere Unterbrechungen dazu.
    static func clock(_ gap: Gap, among gaps: [Gap], startedAt: Date) -> String? {
        guard hasNoAudio(gap) else { return nil }
        let earlier = gaps.filter { $0.id != gap.id && hasNoAudio($0) && $0.start <= gap.start }.reduce(0) { $0 + $1.missing }
        let from = startedAt.addingTimeInterval(gap.start + earlier)
        return T("gap.clock", DayText.time(from), DayText.time(from.addingTimeInterval(gap.missing)))
    }

    /// Hier fehlt der Ton selbst, und die Länge ist bekannt.
    static func hasNoAudio(_ gap: Gap) -> Bool {
        switch gap.kind {
        case .pause, .interruption, .storage: return true
        case .crash, .damaged, .text: return false
        }
    }

    /// Eine Zeile für Text und PDF.
    static func line(_ gap: Gap) -> String { "[" + title(gap) + ". " + reason(gap) + "]" }
}
