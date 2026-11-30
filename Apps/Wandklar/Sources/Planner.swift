import Foundation

/// Fahrplan je Stelle: vom ersten Foto bis "erledigt".
enum SpotPlanner {
    struct Facts: Equatable {
        var checkCount: Int
        var causeAnswered: Int
        var topCause: Cause?
        var airingActive: Bool
        var diyAllowed: Bool
        var needsPro: Bool
        var isTenant: Bool
        var landlordNotified: Bool
        var manualDone: Set<String>
        var isResolved: Bool
    }

    /// Schritte in Reihenfolge (Kennungen).
    static func steps(_ facts: Facts) -> [String] {
        var ids = ["photo", "cause"]
        if facts.topCause?.airingHelps ?? true { ids.append("air") }
        if facts.needsPro {
            ids.append("pro")
        } else if facts.diyAllowed {
            ids.append("remove")
        }
        if facts.isTenant { ids.append("landlord") }
        ids.append(contentsOf: ["recheck", "resolve"])
        return ids
    }

    static func completed(_ facts: Facts) -> Set<String> {
        var done: Set<String> = []
        for id in steps(facts) {
            switch id {
            case "photo": if facts.checkCount >= 1 { done.insert(id) }
            case "cause": if facts.causeAnswered >= CauseCheck.minimumAnswered { done.insert(id) }
            case "air": if facts.airingActive { done.insert(id) }
            case "landlord": if facts.landlordNotified { done.insert(id) }
            case "recheck": if facts.checkCount >= 2 { done.insert(id) }
            case "resolve": if facts.isResolved { done.insert(id) }
            default: if facts.manualDone.contains(id) { done.insert(id) }
            }
        }
        return done
    }

    /// Der erste offene Schritt.
    static func current(_ facts: Facts) -> String? {
        let done = completed(facts)
        return steps(facts).first { !done.contains($0) }
    }

    static func progress(_ facts: Facts) -> Double {
        let all = steps(facts)
        guard !all.isEmpty else { return 0 }
        return Double(completed(facts).count) / Double(all.count)
    }
}

/// Mängelanzeige an den Vermieter als fertiger Text zum Teilen. Wird nur auf dem Gerät erstellt.
enum DefectLetter {
    struct Input {
        var roomTitle: String
        var label: String
        var description: String
        var firstSeen: Date
        var photoCount: Int
        var trend: Growth.Trend
        var areaCm2: Double
        /// Fläche selbst gemessen (sonst nur grob aus Fotos).
        var areaMeasured: Bool = false
        var deadlineDays: Int = 14
        var today: Date = .now
    }

    static func deadline(from today: Date, days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: today) ?? today
    }

    static func text(_ input: Input) -> String {
        let dates = DateFormatter()
        dates.dateStyle = .long
        dates.timeStyle = .none
        let place = input.label.isEmpty ? input.roomTitle : "\(input.roomTitle) (\(input.label))"
        var trendLine = ""
        switch input.trend {
        case .growing: trendLine = T("letter.trend.growing")
        case .stable: trendLine = T("letter.trend.stable")
        default: break
        }
        var parts: [String] = [
            T("letter.subject"),
            "",
            T("letter.greeting"),
            "",
            T("letter.intro", place),
            input.description,
            T("letter.seen", dates.string(from: input.firstSeen), "\(input.photoCount)")
        ]
        if input.areaCm2 > 0 {
            parts.append(input.areaMeasured ? T("letter.size.measured", AreaText.value(input.areaCm2))
                                            : T("letter.size", AreaText.sizeWord(input.areaCm2)))
        }
        // Vorbehalt geht immer mit: Einschätzung aus Fotos, kein Gutachten (Messlatte Nr. 37).
        parts.append(T("letter.reservation"))
        if !trendLine.isEmpty { parts.append(trendLine) }
        parts.append(contentsOf: [
            "",
            T("letter.request", dates.string(from: deadline(from: input.today, days: input.deadlineDays))),
            T("letter.visit"),
            T("letter.photos"),
            "",
            T("letter.closing"),
            T("letter.name")
        ])
        return parts.joined(separator: "\n")
    }
}
