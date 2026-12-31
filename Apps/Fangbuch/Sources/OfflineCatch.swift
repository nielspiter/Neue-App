import UIKit
import PhotoCore

// „Kein Netz“ in der neuen Gestaltung: was von der gescheiterten Aufnahme bleibt und was die Tabelle auf dem iPhone zu den Arten sagt.

/// Eine Aufnahme, die ohne Netz nicht ausgewertet werden konnte. Fotos, eigene Worte und Aufnahmezeit bleiben für den nächsten Versuch
/// und für den Eintrag von Hand.
struct OfflineScan: Identifiable {
    let id = UUID()
    /// Mindestens eines; das erste ist das Hauptfoto.
    let images: [UIImage]
    let note: String
    let capture: UUID
    let origin: PhotoOrigin
    let shot: ShotClock.Time?

    var image: UIImage { images[0] }

    /// Eigene Worte zu diesem Bild: Der neue Versuch beginnt den Ablauf des Kerns von vorn, der kennt die Worte dann nicht mehr. Für ein
    /// anderes Foto gelten sie nicht (reine Logik, getestet).
    static func note(typed: String, image: UIImage, retried: OfflineScan?) -> String {
        guard typed.isEmpty, let retried, retried.images.first === image else { return typed }
        return retried.note
    }
}

/// Vier Arten zum Antippen mit dem, was die Tabelle für den Fangtag hergibt. Reine Logik, getestet.
struct OfflineRules: Equatable {
    struct Row: Equatable, Identifiable {
        let species: FishSpecies
        /// Zuerst das Verbot, sonst das Maß; dann, was noch zu prüfen ist.
        let facts: [String]
        /// Heute oder am Fangtag geschont: mit Zeichen und fett.
        let isClosed: Bool
        var id: String { species.rawValue }
    }

    let rows: [Row]
    /// Gibt es zu mindestens einer der Arten eine Regel auf dem iPhone?
    let hasRules: Bool
    /// Sätze unter den Arten: Schonzeit und Herkunft der Angaben.
    let lines: [String]

    static let count = 4
    /// Füllt auf, wenn weniger Zielfische gewählt sind.
    static let usual: [FishSpecies] = [.pike, .zander, .perch, .brown_trout]

    /// Zuerst die eigenen Zielfische, immer genau vier.
    static func choices(_ targets: [FishSpecies]) -> [FishSpecies] {
        var list: [FishSpecies] = []
        for species in targets + usual where species != .other && !list.contains(species) { list.append(species) }
        return Array(list.prefix(count))
    }

    /// `date` = Fangtag, `nil` = unbekannt: Dann zählt für ein Verbot der heutige Tag, und „keine Schonzeit“ wird nie behauptet.
    init(species: [FishSpecies], region: FishingRegion, date: Date?, now: Date, water: String, club: (FishSpecies) -> ClubRule?) {
        let day: Date = date ?? now
        var rows: [Row] = []
        var outcomes: [RuleOutcome] = []
        var allFree = date != nil && !species.isEmpty
        for one in species {
            let own: ClubRule? = club(one)
            let outcome = RuleCheck.evaluate(species: one, region: region, date: day, length: .unknown, water: water, club: own)
            let text = VerdictText(outcome: outcome, species: one, region: region, length: .unknown, date: day, now: now)
            let isClosed = outcome.verdict == .protected || outcome.verdict == .closedSeason
            let facts: [String] = isClosed ? [text.title] : Self.facts(outcome, region: region, club: own)
            rows.append(Row(species: one, facts: facts, isClosed: isClosed))
            outcomes.append(outcome)
            if !text.isFree || outcome.unproven { allFree = false }
        }
        self.rows = rows
        hasRules = outcomes.contains { $0.rule != nil }

        var lines: [String] = []
        if allFree {
            let isToday = RuleCheck.calendar.isDate(day, inSameDayAs: now)
            lines.append(T(isToday ? "offline.free.today" : "offline.free.day"))
        }
        if hasRules {
            if outcomes.contains(where: { $0.rule != nil && $0.unproven }) {
                lines.append(T("verdict.unproven", region.title) + ".")
                lines.append(T("verdict.noGuarantee"))
            } else {
                lines.append(T("offline.table", region.title))
            }
        } else if let note = outcomes.compactMap(\.areaNote).first(where: { $0 != "club.applied" }) {
            lines.append(T(note))
        } else if outcomes.contains(where: { $0.tableFound }) {
            lines.append(T("verdict.noGuarantee"))
        } else {
            lines.append(T("rules.notVerified", region.phrase))
        }
        self.lines = lines
    }

    private static func facts(_ outcome: RuleOutcome, region: FishingRegion, club: ClubRule?) -> [String] {
        var facts: [String] = []
        let least: Double = outcome.rule?.minSizeCm ?? 0
        if let own = club?.minSize, own > least {
            facts.append(T("offline.size.club", CatchInsights.cm(own).glued))
        } else if let rule = outcome.rule {
            let size: String? = VerdictText.sizeText(rule)?.glued
            if let size {
                let isWindow = rule.maxSizeCm != nil
                facts.append(isWindow ? T("verdict.window.d", size, region.title) : T("offline.size", size))
            } else {
                facts.append(T("verdict.noSize.short"))
            }
        }
        if outcome.rule == nil {
            facts.append(T("verdict.notVerified"))
        } else if let note = outcome.areaNote, note != "club.applied" {
            facts.append(T("verdict.checkArea"))
        }
        return facts
    }
}

/// Maße der Seite „Kein Netz“ zwischen kleinstem und großem iPhone. Reine Rechnung, getestet.
enum OfflineLayout {
    /// Höhe des Fotos samt Statusleiste: 122 auf 667 Punkten, 236 auf 912.
    static func photo(screen: CGFloat, large: Bool) -> CGFloat {
        let height = 122 + (screen - 667) * 0.465
        let most: CGFloat = large ? 140 : 250
        return min(max(height, 110), most)
    }

    static func row(screen: CGFloat) -> CGFloat {
        min(max(69 + (screen - 667) * 0.0776, 66), 88)
    }

    /// Breite des Fischs: hohe Arten schmaler, damit alle Zeilen gleich ruhig sind.
    static func fish(ratio: CGFloat, row: CGFloat) -> CGFloat {
        let widest: CGFloat = row * 1.7
        return min(widest, row * 0.63 / max(ratio, 0.01))
    }
}
