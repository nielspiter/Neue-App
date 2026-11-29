import Foundation
import PhotoCore

/// Fahrplan, Angebots-Check und Bilanz: reine Rechenlogik ohne Ansichten (getestet in HandfestTests).
enum Planner {
    /// Ein Schritt des Fahrplans.
    struct Step: Equatable {
        let id: String
        let title: String
        let detail: String
    }

    /// Schritte für einen Schaden, je nachdem ob man selbst repariert oder einen Fachbetrieb holt.
    static func steps(path: RepairPath, analysis: RepairAnalysis, isTenant: Bool) -> [Step] {
        var steps: [Step] = []
        if !analysis.safety.immediateActions.isEmpty {
            steps.append(Step(id: "secure", title: T("step.secure"), detail: analysis.safety.immediateActions.first ?? ""))
        }
        if isTenant {
            steps.append(Step(id: "landlord", title: T("step.landlord"), detail: T("step.landlord.d")))
        }
        switch path {
        case .open:
            steps.append(Step(id: "decide", title: T("step.decide"), detail: T("step.decide.d")))
        case .pro:
            steps.append(Step(id: "quotes", title: T("step.quotes"), detail: T("step.quotes.d", analysis.trade)))
            steps.append(Step(id: "compare", title: T("step.compare"), detail: T("step.compare.d")))
            steps.append(Step(id: "book", title: T("step.book"), detail: T("step.book.d")))
            steps.append(Step(id: "finish", title: T("step.finish.pro"), detail: T("step.finish.d")))
        case .diy:
            steps.append(Step(id: "shop", title: T("step.shop"), detail: T("step.shop.d", analysis.diy.materials.count + analysis.diy.tools.count)))
            steps.append(Step(id: "guide", title: T("step.guide"), detail: T("step.guide.d", analysis.diy.steps.count)))
            steps.append(Step(id: "finish", title: T("step.finish.diy"), detail: T("step.finish.d")))
        }
        return steps
    }

    /// Welche Schritte als erledigt gelten: abgehakt oder aus den Daten ableitbar.
    static func completed(_ steps: [Step], done: Set<String>, quotes: [Quote], checkedDIY: Set<Int>, diyStepCount: Int, isFinished: Bool) -> Set<String> {
        var result = done
        if quotes.count >= 2 { result.insert("quotes") }
        if diyStepCount > 0 && checkedDIY.count >= diyStepCount { result.insert("guide") }
        if isFinished { result.formUnion(steps.map(\.id)) }
        return result.intersection(steps.map(\.id))
    }

    /// Erster offener Schritt.
    static func current(_ steps: [Step], completed: Set<String>) -> Step? {
        steps.first { !completed.contains($0.id) }
    }

    static func progress(_ steps: [Step], completed: Set<String>) -> Double {
        steps.isEmpty ? 0 : Double(completed.count) / Double(steps.count)
    }
}

/// Vergleicht ein Angebot mit der geschätzten Spanne.
enum QuoteCheck {
    enum Verdict: String {
        /// Deutlich unter der Spanne: nachfragen, was fehlt.
        case suspiciouslyLow
        case fair
        /// Etwas über der Spanne: begründen lassen.
        case high
        /// Weit über der Spanne: mögliche Gründe erfragen, weiteres Angebot einholen. Kein Urteil "Abzocke":
        /// die Spanne ist selbst nur eine Schätzung aus einem Foto.
        case tooHigh
        /// Die eigene Schätzung ist unsicher: kein Urteil über das Angebot, nur Fragen.
        case unclear

        var title: String { T("quote.\(rawValue)") }
        var detail: String { T("quote.\(rawValue).d") }
    }

    static func verdict(amount: Double, estimate: PriceEstimate, confidence: Confidence = .medium) -> Verdict {
        if confidence == .low { return .unclear }
        let range = estimate.normalized
        if amount < range.low * 0.75 { return .suspiciouslyLow }
        if amount <= range.high { return .fair }
        if amount <= range.high * 1.25 { return .high }
        return .tooHigh
    }

    /// Posten, die man in einem Angebot erwarten darf: feste Grundposten plus die der KI, ohne doppelte.
    static func expectedItems(_ analysis: RepairAnalysis) -> [String] {
        var seen = Set<String>()
        let base = [T("quote.item.callout"), T("quote.item.labour"), T("quote.item.material"), T("quote.item.vat")]
        return (base + analysis.quoteItems)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0.lowercased()).inserted }
            .prefix(8)
            .map { $0 }
    }

    /// Was im Angebot fehlt (nur, wenn der Nutzer die Posten abgehakt hat).
    static func missing(in quote: Quote, expected: [String]) -> [String] {
        guard let included = quote.included else { return [] }
        let have = Set(included.map { $0.lowercased() })
        return expected.filter { !have.contains($0.lowercased()) }
    }

    /// Günstigstes Angebot, das nicht auffällig billig ist.
    static func best(_ quotes: [Quote], estimate: PriceEstimate) -> Quote? {
        let sensible = quotes.filter { verdict(amount: $0.amount, estimate: estimate) != .suspiciouslyLow }
        return (sensible.isEmpty ? quotes : sensible).min { $0.amount < $1.amount }
    }
}

/// Bilanz über alle Schäden.
enum Ledger {
    struct Summary: Equatable {
        var openCount = 0
        var doneCount = 0
        var diyDoneCount = 0
        /// Was man durch Selbermachen gegenüber dem Profi-Preis gespart hat.
        var saved: Double = 0
        /// Was alle erledigten Reparaturen zusammen gekostet haben.
        var spent: Double = 0
        /// Selbst erledigte Reparaturen mit unsicherer Schätzung: zählen nicht in "gespart" (Messlatte Nr. 37).
        var uncertainCount = 0
    }

    /// Ersparnis eines erledigten Schadens: Profi-Preis (typisch) minus eigene Kosten, nie unter null.
    /// Angezeigt wird sie immer mit "etwa", weil der Profi-Preis eine Schätzung ist.
    static func savings(path: RepairPath, isDone: Bool, finalCost: Double, analysis: RepairAnalysis?) -> Double {
        guard isDone, path == .diy, let analysis, !analysis.isUncertain else { return 0 }
        let own = finalCost > 0 ? finalCost : analysis.diy.costMid
        return max(0, analysis.proCost.normalized.typical - own)
    }

    static func summary(of cases: [RepairCase]) -> Summary {
        var summary = Summary()
        for item in cases {
            if item.isDone {
                summary.doneCount += 1
                if item.path == .diy {
                    summary.diyDoneCount += 1
                    if item.confidence == .low { summary.uncertainCount += 1 }
                }
                summary.spent += item.finalCost
                summary.saved += savings(path: item.path, isDone: true, finalCost: item.finalCost, analysis: item.analysis)
            } else {
                summary.openCount += 1
            }
        }
        return summary
    }

    /// Offene Schäden, dringende zuerst, dann die ältesten.
    static func sortedOpen(_ cases: [RepairCase]) -> [RepairCase] {
        cases.filter { !$0.isDone }.sorted {
            $0.severity != $1.severity ? $0.severity > $1.severity : $0.createdAt < $1.createdAt
        }
    }
}

/// Euro-Beträge kurz, z. B. "120 €" oder "80–150 €".
enum Euro {
    static func amount(_ value: Double, currency: String = "EUR") -> String {
        Money.format(value, currency: currency)
    }

    static func range(_ low: Double, _ high: Double, currency: String = "EUR") -> String {
        Money.range(PriceEstimate(low: low, typical: (low + high) / 2, high: high, currency: currency))
    }

    /// Ungefährer Betrag, gerundet auf 10, z. B. "etwa 170 €".
    static func approx(_ value: Double, currency: String = "EUR") -> String {
        T("approx", Money.format((value / 10).rounded() * 10, currency: currency))
    }

    static func duration(minutes: Int) -> String {
        if minutes < 60 { return T("time.min", minutes) }
        let hours = Double(minutes) / 60
        return T("time.h", hours.rounded() == hours ? hours.whole : hours.oneDecimal)
    }
}
