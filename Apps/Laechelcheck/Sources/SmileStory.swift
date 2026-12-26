import Foundation

/// Was groß über den Fotos steht: Titel und die leise Zeile darunter. Gerechnet auf dem iPhone, siehe `ShadeTrend`.
struct SmileStory: Equatable {
    let title: String
    let detail: String

    /// Aussage über alle vergleichbaren Fotos (neueste zuerst): das neueste gegen das erste. `nil` ohne vergleichbares Foto.
    static func overall(_ comparable: [SmileCheck]) -> SmileStory? {
        guard let newest = comparable.first else { return nil }
        guard comparable.count > 1, let first = comparable.last else {
            return SmileStory(title: T("today.one.title"), detail: shade(stage: newest.stage, low: newest.lowStage, high: newest.highStage))
        }
        let trend = ShadeTrend.between(previous: first.stage, previousQuality: first.comparability,
                                       current: newest.stage, currentQuality: newest.comparability)
        return against(trend, date: first.date)
    }

    static func against(_ trend: ShadeTrend, date: Date) -> SmileStory {
        let day = Day.long(date)
        switch trend {
        case .brighter(let steps): return SmileStory(title: T("trend.brighter", steps), detail: T("story.than", day))
        case .darker(let steps): return SmileStory(title: T("trend.darker", steps), detail: T("story.than", day))
        case .withinNoise(0): return SmileStory(title: T("trend.noise"), detail: T("story.since", day))
        case .withinNoise: return SmileStory(title: T("trend.unclear"), detail: T("story.since", day))
        case .notComparable: return SmileStory(title: T("trend.notComparable"), detail: T("story.with", day))
        }
    }

    /// Zweite Aussage im Ergebnis, gegen das letzte Foto. Nennt den kleinen Unterschied statt ihn „unverändert“ zu nennen.
    static func sinceLast(_ trend: ShadeTrend, date: Date) -> SmileStory? {
        let day = Day.long(date)
        switch trend {
        case .withinNoise(0): return SmileStory(title: T("since.same", day), detail: T("since.same.detail"))
        case .withinNoise(let delta):
            let steps = abs(delta)
            return SmileStory(title: steps == 1 ? T("since.atMost.one", day) : T("since.atMost.many", day, steps), detail: T("since.atMost.detail"))
        case .brighter(let steps): return SmileStory(title: T("since.brighter", day, steps), detail: T("trend.real.detail"))
        case .darker(let steps): return SmileStory(title: T("since.darker", day, steps), detail: T("trend.real.detail"))
        case .notComparable: return nil
        }
    }

    /// „Hell, Stufe 5 bis 7“
    static func shade(stage: Int, low: Int, high: Int) -> String {
        T("story.shade", T("group.\(ShadeScale.group(of: stage))"), low, high)
    }

    /// Warum ein Foto nicht zählt, in zwei, drei Wörtern.
    static func poorReason(_ conditions: PhotoConditions?) -> String {
        guard let conditions else { return T("reason.unclear") }
        if ["too_warm", "too_cool", "flash", "too_dark"].contains(conditions.lighting) { return T("reason.\(conditions.lighting)") }
        if !conditions.fullView { return T("reason.covered") }
        return conditions.lighting == "mixed" ? T("reason.mixed") : T("reason.unclear")
    }

    /// Titel und Zeile, wenn das neue Foto nicht zählt. „Gelb statt weiß“ steht nur da, wenn das iPhone es am Blatt gemessen hat.
    static func misleading(_ conditions: PhotoConditions, light: LightCheck.Result?) -> SmileStory {
        if conditions.paper, light?.cast == .warm { return SmileStory(title: T("poor.light"), detail: T("poor.paper.warm")) }
        if conditions.paper, light?.cast == .cool { return SmileStory(title: T("poor.light"), detail: T("poor.paper.cool")) }
        switch conditions.lighting {
        case "too_warm", "too_cool", "flash", "too_dark", "mixed":
            return SmileStory(title: T("poor.light"), detail: T("cond.lighting.\(conditions.lighting)"))
        default:
            if !conditions.fullView { return SmileStory(title: T("poor.covered"), detail: T("cond.view.d")) }
            return SmileStory(title: T("trend.notComparable"), detail: T(conditions.paper ? "cond.view.d" : "poor.noPaper"))
        }
    }

    /// Kurze Begründung der Vergleichbarkeit: was gut war oder was fehlte.
    static func conditions(_ conditions: PhotoConditions, light: LightCheck.Result?) -> String {
        var missing: [String] = []
        if !conditions.daylight { missing.append(T(["too_warm", "too_cool", "flash", "too_dark", "mixed"].contains(conditions.lighting)
                                                    ? "cond.lighting.\(conditions.lighting)" : "cond.light.no")) }
        if !conditions.paper { missing.append(T("cond.paper.no.d")) }
        if !conditions.fullView || !conditions.straight { missing.append(T("cond.view.d")) }
        if conditions.paper, let light, light.cast != .neutral { missing.append(T("cond.cast.\(light.cast.rawValue)")) }
        return missing.isEmpty ? T("cond.allGood") : missing.joined(separator: " ")
    }
}

/// Text zu einer Veränderung zwischen zwei Fotos.
extension ShadeTrend {
    var title: String {
        switch self {
        case .brighter(let steps): return T("trend.brighter", steps)
        case .darker(let steps): return T("trend.darker", steps)
        case .withinNoise(0): return T("trend.noise")
        case .withinNoise: return T("trend.unclear")
        case .notComparable: return T("trend.notComparable")
        }
    }

    /// Ein Satz unter der Farbleiste: Kann es am Licht liegen?
    var verdict: String {
        switch self {
        case .brighter, .darker: return T("trend.real.short")
        case .withinNoise(0): return T("since.same.detail")
        case .withinNoise: return T("since.atMost.detail")
        case .notComparable: return T("trend.notComparable.detail")
        }
    }

    var detail: String {
        switch self {
        case .brighter, .darker: return T("trend.real.detail")
        case .withinNoise(let delta):
            switch abs(delta) {
            case 0: return T("since.same.detail")
            case 1: return T("trend.noise.detail.one")
            default: return T("trend.noise.detail", abs(delta))
            }
        case .notComparable: return T("trend.notComparable.detail")
        }
    }
}
