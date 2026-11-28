import Foundation
import PhotoCore

/// Rechenlogik ohne Oberfläche (gut testbar): Flohmarkt-Urteil, Sammlungswert, Zeitstrahl, Fortschritt, Gutachter-Mappe.
enum Valuation {

    // MARK: Flohmarkt

    /// Wie gut ein verlangter Preis im Vergleich zur geschätzten Wertspanne ist.
    enum Verdict: String, CaseIterable {
        case bargain, fair, pricey, tooExpensive

        var title: String { T("verdict.\(rawValue)") }
        var detail: String { T("verdict.\(rawValue).d") }
        var symbol: String {
            switch self {
            case .bargain: return "star.circle.fill"
            case .fair: return "checkmark.circle.fill"
            case .pricey: return "exclamationmark.circle.fill"
            case .tooExpensive: return "xmark.circle.fill"
            }
        }
    }

    static func verdict(asking: Double, value: PriceEstimate) -> Verdict {
        let value = value.normalized
        if asking <= value.low { return .bargain }
        if asking <= value.typical { return .fair }
        if asking <= value.high { return .pricey }
        return .tooExpensive
    }

    /// Vorschlag für das eigene Angebot: deutlich unter dem verlangten Preis, höchstens der schnelle Verkaufswert.
    static func offer(asking: Double, value: PriceEstimate) -> Double {
        let value = value.normalized
        let target = min(asking * 0.8, max(value.low, asking * 0.6))
        return Money.roundedToFriendly(target)
    }

    // MARK: Gutachter

    /// Ab diesem oberen Schätzwert lohnt sich ein Blick vom Fachmann fast immer.
    static let appraisalThreshold: Double = 500

    static func appraisalAdvised(_ analysis: AntiqueAnalysis) -> Bool {
        let high = analysis.value.normalized.high
        return analysis.appraisal.recommended
            || high >= appraisalThreshold
            || (analysis.reproductionRisk == "high" && high >= 150)
            || (analysis.valueConfidence == Certainty.low.rawValue && high >= 100)
    }

    /// Wert ist laut KI unklar und kein Gutachten eingetragen: zählt nicht zur Summe, keine Kaufempfehlung.
    static func isValueUnclear(_ analysis: AntiqueAnalysis) -> Bool {
        analysis.valueConfidence == Certainty.low.rawValue
    }

    /// Flohmarkt: bis zu diesem Bereich lohnt sich der Kauf (schneller bis realistischer Verkaufswert).
    static func worthUpTo(_ value: PriceEstimate) -> PriceEstimate {
        let value = value.normalized
        return PriceEstimate(low: value.low, typical: (value.low + value.typical) / 2, high: value.typical, currency: value.currency)
    }

    // MARK: Empfehlung

    /// Genau ein Hauptschritt je Ergebnis.
    enum Recommendation: Equatable {
        case buyUpTo(PriceEstimate)
        case dontBuyUnclear
        case leave
        case askExpert(String)
        case takePhoto(String)
        case keep
        case sell(String)

        var symbol: String {
            switch self {
            case .buyUpTo: return "cart.fill"
            case .dontBuyUnclear: return "questionmark.circle.fill"
            case .leave: return "figure.walk"
            case .askExpert: return "building.columns.fill"
            case .takePhoto: return "camera.fill"
            case .keep: return "house.fill"
            case .sell: return "arrow.triangle.branch"
            }
        }

        var title: String {
            switch self {
            case .buyUpTo(let range): return T("rec.buyUpTo", Money.range(range))
            case .dontBuyUnclear: return T("rec.unclear")
            case .leave: return T("rec.leave")
            case .askExpert(let who): return T("rec.expert", who)
            case .takePhoto(let what): return T("rec.photo", what)
            case .keep: return T("rec.keep")
            case .sell(let channel): return T("rec.sell", channel)
            }
        }
    }

    static func recommendation(for analysis: AntiqueAnalysis, asking: Double) -> Recommendation {
        let value = analysis.value.normalized
        if asking > 0 {
            if isValueUnclear(analysis) { return .dontBuyUnclear }
            return asking <= value.typical ? .buyUpTo(worthUpTo(value)) : .leave
        }
        if appraisalAdvised(analysis) {
            return .askExpert(analysis.appraisal.expert == "none" ? T("expert.certified_appraiser") : analysis.appraisal.expertTitle)
        }
        if Certainty(analysis.valueConfidence) != .high,
           let missing = analysis.checklist.first(where: { $0.status == "not_visible" }) {
            return .takePhoto(missing.place.isEmpty ? missing.title : missing.place)
        }
        if analysis.selling.bestChannel == "keep" { return .keep }
        return .sell(analysis.selling.channelTitle)
    }

    // MARK: Sammlung

    struct Totals: Equatable {
        var count = 0
        var low: Double = 0
        var typical: Double = 0
        var high: Double = 0
        var appraisedCount = 0
        /// Stücke mit unklarem Wert ohne Gutachten: nicht in der Summe, werden genannt.
        var unclearCount = 0
        var currency = "EUR"

        var estimate: PriceEstimate { PriceEstimate(low: low, typical: typical, high: high, currency: currency) }
    }

    /// Gesamtwert der Sammlung. Ein eingetragenes Gutachten ersetzt die Schätzung des Stücks.
    static func totals(of finds: [Find]) -> Totals {
        var totals = Totals()
        for find in finds where find.inCollection && find.decision != .sold {
            guard let analysis = find.analysis else { continue }
            let value = analysis.value.normalized
            if find.appraisedValue <= 0 && isValueUnclear(analysis) {
                totals.unclearCount += 1
                continue
            }
            if totals.count == 0 { totals.currency = value.currency }
            totals.count += 1
            if find.appraisedValue > 0 {
                totals.appraisedCount += 1
                totals.low += find.appraisedValue
                totals.typical += find.appraisedValue
                totals.high += find.appraisedValue
            } else {
                totals.low += value.low
                totals.typical += value.typical
                totals.high += value.high
            }
        }
        return totals
    }

    /// Jahrhundert einer Jahreszahl, z. B. 1885 → 19.
    static func century(of year: Int) -> Int { (year - 1) / 100 + 1 }

    struct Era: Identifiable {
        /// Jahrhundert (z. B. 19); 0 = ohne Datierung.
        let century: Int
        let finds: [Find]
        var id: Int { century }
        var title: String { century == 0 ? T("era.unknown") : T("era.century", century) }
    }

    /// Sammlung als Zeitstrahl nach Jahrhunderten, älteste zuerst, undatierte Stücke am Ende.
    static func eras(of finds: [Find]) -> [Era] {
        var buckets: [Int: [Find]] = [:]
        for find in finds {
            let year = find.analysis?.period.midYear
            buckets[year.map(century(of:)) ?? 0, default: []].append(find)
        }
        return buckets.keys.sorted { lhs, rhs in
            if lhs == 0 || rhs == 0 { return rhs == 0 && lhs != 0 }
            return lhs < rhs
        }.map { key in
            Era(century: key, finds: buckets[key]!.sorted { ($0.analysis?.period.midYear ?? 0) < ($1.analysis?.period.midYear ?? 0) })
        }
    }

    // MARK: Fortschritt je Stück

    /// Anteil der abgehakten Merkmale (0 bis 1).
    static func checkProgress(_ find: Find) -> Double {
        let ids = Set(find.analysis?.checklist.map(\.id) ?? [])
        guard !ids.isEmpty else { return 1 }
        return Double(ids.intersection(find.checked).count) / Double(ids.count)
    }

    /// Wie viele Belegfotos eine vollständige Mappe braucht.
    static func evidenceNeeded(_ find: Find) -> Int {
        min(2, find.analysis?.checklist.count ?? 0)
    }

    /// Stufe aus dem, was der Besitzer schon erledigt hat. Gespeicherte Stufe zählt, wenn sie weiter ist (z. B. übersprungen).
    static func stage(of find: Find) -> FindStage {
        var derived = FindStage.estimated
        if checkProgress(find) >= 1 { derived = .checked }
        if derived == .checked && find.evidence.count >= evidenceNeeded(find) { derived = .documented }
        if find.appraisedValue > 0 { derived = max(derived, .appraised) }
        if find.decision != nil { derived = .decided }
        return max(derived, find.stage)
    }

    /// Das Stück, an dem als Nächstes etwas zu tun ist: noch nicht entschieden, am weitesten fortgeschritten, sonst das neueste.
    static func nextUp(_ finds: [Find]) -> Find? {
        finds.filter { $0.inCollection && stage(of: $0) < .decided }.max { lhs, rhs in
            let l = stage(of: lhs), r = stage(of: rhs)
            if l != r { return l < r }
            return lhs.createdAt < rhs.createdAt
        }
    }

    /// Erstes Merkmal, das noch nicht abgehakt ist.
    static func nextCheck(_ find: Find) -> CheckItem? {
        find.analysis?.checklist.first { !find.checked.contains($0.id) }
    }

    // MARK: Mappe für den Gutachter

    /// Text zum Teilen mit Gutachter, Auktionshaus oder Versicherung.
    static func dossier(for find: Find) -> String {
        guard let analysis = find.analysis else { return find.title }
        let object = analysis.object
        var lines: [String] = [find.title]
        let facts: [(String, String)] = [
            (T("dossier.category"), object.categoryTitle),
            (T("dossier.period"), analysis.period.label),
            (T("dossier.maker"), object.maker),
            (T("dossier.style"), object.style),
            (T("dossier.origin"), object.origin),
            (T("dossier.material"), object.material),
            (T("dossier.condition"), analysis.condition.title)
        ]
        lines.append("")
        lines += facts.filter { !$0.1.isEmpty }.map { "\($0.0): \($0.1)" }
        if !analysis.condition.damages.isEmpty {
            lines.append(T("dossier.damages") + ": " + analysis.condition.damages.joined(separator: "; "))
        }
        if !analysis.marks.isEmpty {
            lines.append("")
            lines.append(T("dossier.marks"))
            lines += analysis.marks.map { "• \($0.name) (\($0.location))" }
        }
        let checked = analysis.checklist.filter { find.checked.contains($0.id) }
        if !checked.isEmpty {
            lines.append("")
            lines.append(T("dossier.checked"))
            lines += checked.map { "• \($0.title)" }
        }
        if !find.ownerFacts.isEmpty {
            lines.append("")
            lines.append(T("dossier.ownerFacts") + ": " + find.ownerFacts)
        }
        if !find.notes.isEmpty {
            lines.append("")
            lines.append(T("dossier.notes") + ": " + find.notes)
        }
        lines.append("")
        lines.append(T("dossier.estimate", Money.range(analysis.value.normalized)))
        lines.append(T("dossier.footer"))
        return lines.joined(separator: "\n")
    }

    /// Bestandsliste der ganzen Sammlung zum Teilen (immer frei, auch ohne Abo).
    /// Trennt geschätzte und begutachtete Werte, nennt Kauf- und Flohmarktpreis.
    static func inventory(of finds: [Find]) -> String {
        let pieces = finds.filter { $0.inCollection }
        let date = Date.now.formatted(date: .long, time: .omitted)
        var lines: [String] = [T("inventory.title", date), ""]
        for (index, find) in pieces.enumerated() {
            guard let analysis = find.analysis else { continue }
            let currency = analysis.value.normalized.currency
            var line = "\(index + 1). \(find.title)"
            if !analysis.period.label.isEmpty { line += " · \(analysis.period.label)" }
            lines.append(line)
            if find.appraisedValue > 0 {
                lines.append("   " + T("inventory.appraised", Money.format(find.appraisedValue, currency: currency)))
            } else {
                lines.append("   " + T("inventory.estimated", Money.range(analysis.value.normalized)))
                if isValueUnclear(analysis) { lines.append("   " + T("inventory.unclear")) }
            }
            if find.paidPrice > 0 {
                lines.append("   " + T("inventory.paid", Money.format(find.paidPrice, currency: currency)))
            }
            lines.append("   " + T("inventory.added", find.createdAt.formatted(date: .numeric, time: .omitted)))
            if let decision = find.decision { lines.append("   " + decision.title) }
        }
        let sum = Valuation.totals(of: pieces)
        lines.append("")
        lines.append(T("inventory.total", Money.range(sum.estimate), sum.count))
        lines.append(T("inventory.footer"))
        return lines.joined(separator: "\n")
    }
}
