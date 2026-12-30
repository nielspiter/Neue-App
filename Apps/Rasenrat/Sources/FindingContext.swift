import Foundation
import PhotoCore

/// Jahreszeit auf der eigenen Halbkugel.
enum Season: String, CaseIterable {
    case spring, summer, autumn, winter

    static func of(_ month: Int, southern: Bool) -> Season {
        switch Hemisphere.shift(month, southern: southern) {
        case 3...5: return .spring
        case 6...8: return .summer
        case 9...11: return .autumn
        default: return .winter
        }
    }
}

/// Was ein Befund mit dem Tag und dem Tagebuch zu tun hat. Feste Sätze der App („season.<Problem>.<Jahreszeit>“, „diaryline.<Art>“),
/// denn freie Sätze der KI zeigt sie nicht.
enum FindingContext {
    /// Probleme mit eigenem Satz je Jahreszeit; die übrigen teilen sich einen.
    static let topics = ["moss", "weeds", "bare_patches", "yellowing", "thatch", "compaction", "too_much_shade", "other"]

    static func lines(_ analysis: LawnAnalysis, date: Date, southern: Bool, work: [(kind: DiaryKind, date: Date)], calendar: Calendar = TextLanguage.calendar) -> [String] {
        guard analysis.isUsable, !analysis.isWeedPhoto else { return [] }
        return [season(analysis, date: date, southern: southern, calendar: calendar), diary(analysis, date: date, work: work)].compactMap { $0 }
    }

    static func season(_ analysis: LawnAnalysis, date: Date, southern: Bool, calendar: Calendar) -> String {
        let season = Season.of(calendar.component(.month, from: date), southern: southern)
        guard season != .winter else { return T("season.winter") }
        let kind = analysis.problems.first?.kind ?? (analysis.weeds.isEmpty ? "other" : "weeds")
        let topic = kind == "brown_patches" ? "yellowing" : (topics.contains(kind) ? kind : "other")
        return T("season.\(topic).\(season.rawValue)")
    }

    /// Die letzte Arbeit in den sechs Wochen vor dem Foto, die zu diesem Befund gehört.
    static func diary(_ analysis: LawnAnalysis, date: Date, work: [(kind: DiaryKind, date: Date)]) -> String? {
        let wanted: [DiaryKind]
        switch analysis.problems.first?.problemKind {
        case .yellowing?, .brownPatches?, .drought?: wanted = [.feed, .water]
        case .barePatches?, .moss?, .thatch?, .tooMuchShade?, .dogUrine?, .weeds?: wanted = [.seed]
        case .mowing?: wanted = [.mow]
        default: wanted = [.feed, .seed]
        }
        let start = date - Double(Nitrogen.pauseDays) * 86_400
        let last = work.filter { wanted.contains($0.kind) && $0.date > start && $0.date < date + 43_200 }.max { $0.date < $1.date }
        return last.map { T("diaryline.\($0.kind.rawValue)", $0.date.shortDay) }
    }
}
