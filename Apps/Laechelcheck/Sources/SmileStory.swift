import Foundation

/// Was groß über den Fotos steht: Titel und die leise Zeile darunter. Gerechnet auf dem iPhone, siehe `ShadeTrend`.
struct SmileStory: Equatable {
    let title: String
    let detail: String

    /// Aussage über alle vergleichbaren Fotos (neueste zuerst), siehe `ShadeTrend.overall`. `nil` ohne vergleichbares Foto.
    static func overall(_ comparable: [SmileCheck]) -> SmileStory? {
        guard let newest = comparable.first, let first = start(comparable), let trend = comparison(comparable)?.trend else { return nil }
        let story = against(trend, date: first.date)
        guard trend.isTooEarly else { return story }
        // Noch kein Vergleich, aber die aktuelle Stufe.
        let latest = T("early.latest", shade(stage: newest.stage, low: newest.lowStage, high: newest.highStage))
        return SmileStory(title: story.title, detail: [story.detail, latest].joined(separator: " "))
    }

    static func comparison(_ comparable: [SmileCheck]) -> ShadeTrend.Comparison? { ShadeTrend.compare(comparable.reversed().map(\.reading)) }

    /// Das Foto, mit dem der Vergleich beginnt: Titel, Datum und gezeigtes Bild gehören zusammen (neueste zuerst).
    static func start(_ comparable: [SmileCheck]) -> SmileCheck? {
        comparison(comparable).map { comparable[comparable.count - 1 - $0.start] }
    }

    static func against(_ trend: ShadeTrend, date: Date) -> SmileStory {
        let day = Day.long(date)
        switch trend {
        case .brighter, .darker: return SmileStory(title: trend.title, detail: T("story.mean", day))
        case .withinNoise: return SmileStory(title: trend.title, detail: T("story.since", day))
        case .notComparable: return SmileStory(title: trend.title, detail: T("story.with", day))
        case .tooEarly: return SmileStory(title: trend.title, detail: trend.verdict)
        }
    }

    /// Vergleichen (neueste zuerst): Gegen das erste Foto steht die Aussage der ganzen Reihe. Das letzte und das vorige Foto allein
    /// ergeben keine, die Seite zeigt sie nur nebeneinander.
    static func compared(_ comparable: [SmileCheck], isAgainstFirst: Bool) -> (story: SmileStory, reason: String)? {
        guard comparable.count > 1, let first = start(comparable), let trend = comparison(comparable)?.trend else { return nil }
        guard isAgainstFirst || trend.isTooEarly else {
            return (SmileStory(title: T("compare.pair.title"), detail: T("story.with", Day.long(comparable[1].date))), T("compare.pair.why"))
        }
        return (against(trend, date: first.date), trend.detail)
    }

    /// „Hell, Stufe 5 bis 7“
    static func shade(stage: Int, low: Int, high: Int) -> String {
        T("story.shade", T("group.\(ShadeScale.group(of: stage))"), low, high)
    }

    /// Warum ein Foto nicht zählt, in zwei, drei Wörtern.
    static func poorReason(_ conditions: PhotoConditions?, light: LightCheck.Result?) -> String {
        T("reason.\(poorCause(conditions, light: light))")
    }

    /// Derselbe Grund für die schmale Kachel: Wo ein Wort dafür zu lang ist, steht ein kürzeres.
    static func tileReason(_ conditions: PhotoConditions?, light: LightCheck.Result?) -> String {
        let cause: String = poorCause(conditions, light: light)
        switch cause {
        case "too_warm", "too_cool", "mixed", "paper.cool": return T("tile.reason.\(cause)")
        case "paper.clipped": return T("reason.too_bright")
        default: return T("reason.\(cause)")
        }
    }

    private static func poorCause(_ conditions: PhotoConditions?, light: LightCheck.Result?) -> String {
        guard let conditions else { return "unclear" }
        if isBadLight(conditions) { return conditions.lighting }
        if !conditions.fullView { return "covered" }
        if conditions.paper, let light, light.cast != .neutral { return "paper.\(light.cast.rawValue)" }
        return "unclear"
    }

    private static func isBadLight(_ conditions: PhotoConditions) -> Bool {
        ["too_warm", "too_cool", "flash", "too_dark", "too_bright", "mixed"].contains(conditions.lighting)
    }

    /// Titel und Zeile, wenn das neue Foto nicht zählt. „Gelb statt weiß“ steht nur da, wenn das iPhone es am Blatt gemessen hat.
    static func misleading(_ conditions: PhotoConditions, light: LightCheck.Result?) -> SmileStory {
        if conditions.paper, light?.cast == .warm { return SmileStory(title: T("poor.light"), detail: T("poor.paper.warm")) }
        if conditions.paper, light?.cast == .cool { return SmileStory(title: T("poor.light"), detail: T("poor.paper.cool")) }
        if conditions.lighting == "too_bright" { return SmileStory(title: T("poor.clipped"), detail: T("cond.lighting.too_bright")) }
        if isBadLight(conditions) { return SmileStory(title: T("poor.light"), detail: T("cond.lighting.\(conditions.lighting)")) }
        if !conditions.fullView { return SmileStory(title: T("poor.covered"), detail: T("cond.view.d")) }
        if conditions.paper, light?.cast == .clipped { return SmileStory(title: T("poor.clipped"), detail: T("poor.paper.clipped")) }
        return SmileStory(title: T("trend.notComparable"), detail: T(conditions.paper ? "cond.view.d" : "poor.noPaper"))
    }

    /// Kurze Begründung der Vergleichbarkeit: was gut war oder was fehlte.
    static func conditions(_ conditions: PhotoConditions, light: LightCheck.Result?) -> String {
        var missing: [String] = []
        if !conditions.daylight { missing.append(T(isBadLight(conditions) ? "cond.lighting.\(conditions.lighting)" : "cond.light.no")) }
        if !conditions.paper { missing.append(T("cond.paper.no.d")) }
        if !conditions.fullView || !conditions.straight { missing.append(T("cond.view.d")) }
        if conditions.paper {
            // „Blatt weiß“ steht nur da, wenn es gemessen ist.
            if let light {
                if light.cast != .neutral { missing.append(T("cond.cast.\(light.cast.rawValue)") + ".") }
            } else {
                missing.append(T("cond.cast.none"))
            }
        }
        return missing.isEmpty ? T("cond.allGood") : missing.joined(separator: " ")
    }
}

/// Text zu einer Veränderung zwischen zwei Fotos.
extension ShadeTrend {
    var title: String {
        switch self {
        case .brighter(let steps): return T("trend.brighter", steps)
        case .darker(let steps): return T("trend.darker", steps)
        case .withinNoise: return T("trend.unclear")
        case .notComparable: return T("trend.notComparable")
        case .tooEarly: return T("early.title")
        }
    }

    var isTooEarly: Bool {
        if case .tooEarly = self { return true }
        return false
    }

    /// Ein Satz unter der Farbleiste: Kann es am Licht liegen?
    var verdict: String {
        switch self {
        case .brighter, .darker: return T("trend.real.short")
        case .withinNoise: return detail
        case .notComparable: return T("trend.notComparable.detail")
        case .tooEarly(let missing):
            let total = Self.photosForMeans
            return missing == 1 ? T("early.left.one", total - 1, total) : T("early.left.many", missing, total - missing, total)
        }
    }

    /// Wann die App von einer Veränderung spricht, mit den Schwellen, die wirklich gelten.
    static var rule: String {
        T("source.trend", step(ShadeUncertainty.meanThreshold(allGood: true)), step(ShadeUncertainty.meanThreshold(allGood: false)))
            + " " + T("source.trend.start")
    }

    /// „3,5“ oder „5“
    static func step(_ value: Double) -> String { value.formatted(.number.precision(.fractionLength(0...1))) }

    var detail: String {
        switch self {
        case .brighter, .darker: return T("trend.real.short")
        case .withinNoise(let delta):
            switch abs(delta) {
            case 0: return T("since.same.detail")
            case 1: return T("trend.noise.detail.one")
            default: return T("trend.noise.detail", abs(delta))
            }
        case .notComparable: return T("trend.notComparable.detail")
        case .tooEarly: return T("early.why")
        }
    }
}
