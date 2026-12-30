import Foundation
import PhotoCore

/// Was mit dem Stück passieren soll, bevor es verkauft oder behalten wird.
enum WorkPlan: String, CaseIterable, Identifiable {
    case asIs, refresh, restore

    var id: String { rawValue }
    var title: String { T("mw.plan.\(rawValue)") }
    var detail: String { T("mw.plan.\(rawValue).d") }

    var symbol: String {
        switch self {
        case .asIs: return "hand.thumbsup.fill"
        case .refresh: return "sparkles"
        case .restore: return "hammer.fill"
        }
    }
}

/// Zustand von Hand ändern: Werte werden auf dem Gerät umgerechnet (Faktor zwischen den Zuständen).
enum ConditionAdjust {
    static let grades = ["excellent", "good", "worn", "needs_work", "damaged"]

    static func factor(_ grade: String) -> Double {
        switch grade {
        case "excellent": return 1.2
        case "good": return 1.0
        case "worn": return 0.8
        case "needs_work": return 0.6
        case "damaged": return 0.4
        default: return 1.0
        }
    }

    /// Nur der Wert "so wie es ist" ändert sich; aufgefrischt und restauriert hängen am Stück, nicht am Zustand.
    static func apply(_ analysis: FurnitureAppraisal, ownGrade: String) -> FurnitureAppraisal {
        guard grades.contains(ownGrade), ownGrade != analysis.condition.grade else { return analysis }
        var copy = analysis
        let f = factor(ownGrade) / factor(analysis.condition.grade)
        let e = analysis.value.asIs.normalized
        copy.value.asIs = PriceEstimate(low: e.low * f, typical: e.typical * f, high: e.high * f, currency: e.currency)
        copy.condition.grade = ownGrade
        return copy
    }
}

/// Sicherheitsstufe ehrlich halten: Aus einem einzigen Gesamtfoto wird nie "sicher".
enum FurnitureCertainty {
    static func level(_ confidence: String, photoCount: Int) -> String {
        if photoCount < 2 && confidence == "high" { return "medium" }
        return ["low", "medium", "high"].contains(confidence) ? confidence : "low"
    }

    static func title(_ confidence: String, photoCount: Int) -> String {
        T("mw.certainty.\(level(confidence, photoCount: photoCount))")
    }
}

/// Die Restaurier-Rechnung. Rechnet auf dem Gerät mit den Spannen der KI, damit man sie nachvollziehen kann.
enum RestoreMath {
    struct Outcome: Equatable {
        var plan: WorkPlan
        /// Erwarteter Verkaufswert danach (realistischer Wert).
        var value: Double
        var costLow: Double
        var costHigh: Double
        var hours: Double
        /// Wert danach minus Kosten (Mitte der Spanne).
        var net: Double
        /// Mehr als "so wie es ist"? Kann negativ sein.
        var gain: Double

        var costMid: Double { (costLow + costHigh) / 2 }
    }

    /// Arbeiten, die zu einem Plan gehören: Auffrischen = nur einfache Arbeiten, Restaurieren = alle.
    static func tasks(_ work: [WorkTask], for plan: WorkPlan) -> [WorkTask] {
        switch plan {
        case .asIs: return []
        case .refresh: return work.filter { $0.level == "refresh" }
        case .restore: return work
        }
    }

    /// Kosten einer Arbeit: selbst (Material), wenn gewünscht und machbar, sonst Werkstatt.
    static func cost(of task: WorkTask, diy: Bool, skill: Skill) -> (low: Double, high: Double, hours: Double) {
        if diy && skill.canDo(task.skill) {
            let low = max(0, min(task.diyCostLow, task.diyCostHigh))
            return (low, max(low, task.diyCostHigh), max(0, task.diyHours))
        }
        let low = max(0, min(task.proCostLow, task.proCostHigh))
        return (low, max(low, task.proCostHigh), 0)
    }

    /// Grobe Kosten runden (keine Scheingenauigkeit): auf 5 bis 50 je nach Höhe.
    static func rounded(_ value: Double) -> Double {
        let step: Double = value < 100 ? 5 : value < 1000 ? 10 : 50
        return (value / step).rounded() * step
    }

    static func outcome(_ analysis: FurnitureAppraisal, plan: WorkPlan, diy: Bool, skill: Skill, ownCost: Double = 0) -> Outcome {
        let base = analysis.value.asIs.normalized.typical
        let value = analysis.value.estimate(for: plan).typical
        var low = 0.0, high = 0.0, hours = 0.0
        for task in tasks(analysis.work, for: plan) {
            let c = cost(of: task, diy: diy, skill: skill)
            low += c.low
            high += c.high
            hours += c.hours
        }
        if ownCost > 0 && plan != .asIs { low = ownCost; high = ownCost }
        low = rounded(low)
        high = rounded(high)
        let net = value - (low + high) / 2
        return Outcome(plan: plan, value: value, costLow: low, costHigh: high, hours: hours, net: net, gain: net - base)
    }

    static func outcomes(_ analysis: FurnitureAppraisal, diy: Bool, skill: Skill, ownCost: Double = 0) -> [Outcome] {
        WorkPlan.allCases.map { outcome(analysis, plan: $0, diy: diy, skill: skill, ownCost: ownCost) }
    }

    /// Empfehlung: Arbeit lohnt nur, wenn sie spürbar mehr bringt (mindestens 30 Einheiten und 10 % des Werts).
    /// Bei wertvoller Originaloberfläche nie "Restaurieren" empfehlen.
    static func recommendation(_ analysis: FurnitureAppraisal, diy: Bool, skill: Skill, ownCost: Double = 0) -> WorkPlan {
        let base = analysis.value.asIs.normalized.typical
        let threshold = max(30, base * 0.1)
        var candidates = outcomes(analysis, diy: diy, skill: skill, ownCost: ownCost).filter { $0.plan != .asIs }
        if analysis.keepOriginalFinish { candidates.removeAll { $0.plan == .restore } }
        guard let best = candidates.max(by: { $0.gain < $1.gain }), best.gain >= threshold else { return .asIs }
        return best.plan
    }
}

/// Verkaufswege für Möbel mit grober Gebühr (Stand 11/2026, ohne Gewähr).
struct SaleChannel: Identifiable {
    let id: String
    let symbol: String
    /// Anteil, der abgezogen wird (z. B. Provision des Auktionshauses).
    let fee: Double
    let searchTemplate: String?
    let sellURL: URL?

    var name: String { name(region: AppLanguage.region) }

    /// „Kleinanzeigen“ gibt es als Marktplatz nur in Deutschland; anderswo heißt der Weg „Kleinanzeigen am Ort“, ohne Verweis.
    func name(region: String) -> String {
        switch id {
        case "ebay": return "eBay"
        case "kleinanzeigen": return Self.hasKleinanzeigen(region) ? "Kleinanzeigen" : T("mw.channel.local")
        default: return T("mw.channel.\(id)")
        }
    }

    private static func hasKleinanzeigen(_ region: String) -> Bool { region.uppercased() == "DE" }

    func payout(_ price: Double) -> Double { max(0, price * (1 - fee)) }

    /// Verkaufsseite; bei eBay die des Landes, in dem der Nutzer ist.
    func sellLink(region: String = AppLanguage.region) -> URL? {
        if id == "kleinanzeigen", !Self.hasKleinanzeigen(region) { return nil }
        return id == "ebay" ? URL(string: "https://\(SoldItems.host(region: region))/sl/sell") : sellURL
    }

    func searchURL(for query: String, region: String = AppLanguage.region) -> URL? {
        if id == "kleinanzeigen", !Self.hasKleinanzeigen(region) { return nil }
        guard let template = searchTemplate?.replacingOccurrences(of: "www.ebay.de", with: SoldItems.host(region: region)), !query.isEmpty else { return nil }
        let dashed = query.lowercased().split(whereSeparator: { !$0.isLetter && !$0.isNumber }).joined(separator: "-")
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        return URL(string: template.replacingOccurrences(of: "{q-dashed}", with: dashed).replacingOccurrences(of: "{q}", with: encoded))
    }

    static let feesAsOf = "11/2026"

    static let all: [SaleChannel] = [
        SaleChannel(id: "kleinanzeigen", symbol: "mappin.and.ellipse", fee: 0,
                    searchTemplate: "https://www.kleinanzeigen.de/s-{q-dashed}/k0",
                    sellURL: URL(string: "https://www.kleinanzeigen.de/p-anzeige-aufgeben.html")),
        SaleChannel(id: "ebay", symbol: "shippingbox.fill", fee: 0,
                    searchTemplate: "https://www.ebay.de/sch/i.html?_nkw={q}&LH_Sold=1&LH_Complete=1",
                    sellURL: URL(string: "https://www.ebay.de/sl/sell")),
        // Auktionshäuser nehmen beim Verkäufer meist rund 15 bis 30 % plus Kosten; gerechnet wird mit 25 %.
        SaleChannel(id: "auction", symbol: "building.columns.fill", fee: 0.25, searchTemplate: nil, sellURL: nil),
        SaleChannel(id: "dealer", symbol: "storefront.fill", fee: 0, searchTemplate: nil, sellURL: nil)
    ]

    static func find(_ id: String) -> SaleChannel? { all.first { $0.id == id.lowercased() } }
}

enum Selling {
    /// Empfohlener Weg zuerst, dann nach Auszahlung.
    static func orderedChannels(_ analysis: FurnitureAppraisal) -> [ChannelQuote] {
        analysis.channels.sorted { a, b in
            if a.channel == analysis.bestChannel { return true }
            if b.channel == analysis.bestChannel { return false }
            let pa = SaleChannel.find(a.channel)?.payout(a.typical) ?? a.typical
            let pb = SaleChannel.find(b.channel)?.payout(b.typical) ?? b.typical
            return pa > pb
        }
    }

    /// Ab diesem Wert (in Euro bzw. Landeswährung) raten wir zu einem Gutachter.
    static let appraiserThreshold = 1000.0

    static func needsAppraiser(_ analysis: FurnitureAppraisal) -> Bool {
        analysis.appraiserAdvised || analysis.value.restored.normalized.high >= appraiserThreshold
            || analysis.value.asIs.normalized.high >= appraiserThreshold
    }

    /// Hersteller, wie er in der Anzeige stehen darf: eigene Angabe vor KI; KI-Name nur bei belegter Zuordnung.
    static func makerForListing(_ analysis: FurnitureAppraisal, ownMaker: String) -> String {
        if !ownMaker.trimmingCharacters(in: .whitespaces).isEmpty { return ownMaker }
        let name = [analysis.piece.designer, analysis.piece.maker].first { !$0.isEmpty } ?? ""
        guard !name.isEmpty else { return "" }
        if analysis.attribution == "original" && analysis.attributionConfidence == "high" { return name }
        return ""
    }

    /// Fertiger Anzeigentext mit Maßen, Transport und Privatverkauf-Hinweis.
    static func listingText(_ analysis: FurnitureAppraisal, measurements: Measurements, ownMaker: String, ownNote: String,
                            klaerung: [Klaerung]? = nil) -> String {
        // Kein Anzeigentext, solange etwas mit der zuständigen Behörde zu klären ist.
        if !(klaerung ?? Klaerung.fuer(analysis, eigenes: [ownMaker, ownNote])).isEmpty { return T("clear.lead") }
        var parts = [analysis.listing.description]
        if analysis.listing.description.isEmpty {
            // Bei einem Hinweis schreibt die KI keinen Anzeigentext; nach dem Aufheben entsteht er aus der Bestimmung.
            parts = [([analysis.piece.title, analysis.piece.era] + analysis.piece.materials).filter { !$0.isEmpty }.joined(separator: ", "),
                     ([analysis.condition.summary] + analysis.condition.issues).filter { !$0.isEmpty }.joined(separator: ". ")]
        }
        let maker = makerForListing(analysis, ownMaker: ownMaker)
        if !maker.isEmpty && !analysis.listing.description.localizedCaseInsensitiveContains(maker) {
            parts.append(T("mw.listing.maker", maker))
        }
        if !ownNote.isEmpty { parts.append(ownNote) }
        if measurements.isComplete { parts.append(T("mw.listing.measure", measurements.line)) }
        parts.append(T("mw.listing.transport.\(["parcel", "freight", "pickup_only"].contains(analysis.transport) ? analysis.transport : "pickup_only")"))
        parts.append(T("mw.listing.private"))
        if !analysis.listing.keywords.isEmpty { parts.append(analysis.listing.keywords.joined(separator: ", ")) }
        return parts.filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    /// Liste aller Stücke als Text zum Teilen (CSV, frei ohne Abo).
    static func exportCSV(_ pieces: [Piece]) -> String {
        var lines = [T("mw.export.header")]
        for piece in pieces {
            guard let analysis = piece.effectiveAnalysis else { continue }
            let v = wert(piece) ?? analysis.value.asIs.normalized
            let aiMaker = [analysis.piece.designer, analysis.piece.maker].first(where: { !$0.isEmpty }) ?? ""
            let maker = piece.ownMaker.isEmpty ? aiMaker : piece.ownMaker
            let era = piece.ownEra.isEmpty ? analysis.piece.era : piece.ownEra
            let row = [piece.title, maker, era, T("mw.attribution.\(analysis.attribution)"), piece.beispiel ? "" : Money.plain(v.low),
                       piece.beispiel ? "" : Money.plain(v.typical),
                       piece.beispiel ? "" : Money.plain(v.high), piece.beispiel ? "" : v.currency, piece.decision.title, piece.measurements.isComplete ? piece.measurements.line : "",
                       piece.purchasePrice > 0 ? Money.plain(piece.purchasePrice) : "",
                       piece.purchaseDate.map { Datum.kurz($0) } ?? "",
                       // Messlatte Nr. 37: Sicherheit von Wert und Einordnung wandert mit in den Export.
                       piece.beispiel ? T("export.example") : piece.checkedValue > 0 ? T("export.source.checked")
                        : FurnitureCertainty.title(analysis.valueConfidence, photoCount: piece.photoCount),
                       FurnitureCertainty.title(analysis.attributionConfidence, photoCount: piece.photoCount)]
            lines.append(row.map { "\"" + $0.replacingOccurrences(of: "\"", with: "'") + "\"" }.joined(separator: ";"))
        }
        return lines.joined(separator: "\n")
    }

    struct Summary {
        var count = 0
        var low = 0.0
        var typical = 0.0
        var high = 0.0
        var open = 0
        var forSale = 0
        var sold = 0
        var earned = 0.0
        /// Stücke mit unklarem Wert: nicht in der Summe (wie bei den Fundstücken, Messlatte Nr. 37).
        var unclear = 0
        /// In anderer Währung geschätzt: nicht in der Summe.
        var foreign = 0
        /// Gesicherte Beispiele früherer Fassungen: nie in der Summe.
        var example = 0
        var currency = "EUR"
    }

    /// Der Wert, mit dem gerechnet wird: selbst nachgesehen, sonst die Schätzung mit dem selbst gewählten Zustand. `nil` ohne Auswertung.
    static func wert(_ piece: Piece) -> PriceEstimate? {
        guard let value = piece.effectiveAnalysis?.value.asIs.normalized else { return nil }
        let own = piece.checkedValue
        return own > 0 ? PriceEstimate(low: own, typical: own, high: own, currency: value.currency) : value
    }

    static func isUnclear(_ piece: Piece) -> Bool {
        piece.checkedValue <= 0 && FurnitureCertainty.level(piece.analysis?.valueConfidence ?? "low", photoCount: piece.photoCount) == "low"
    }

    /// Entscheidung setzen oder ändern: Was nur zu einem Verkauf gehört, fällt weg, wenn nicht mehr verkauft wird.
    static func decide(_ option: PieceDecision, for piece: Piece) {
        piece.decision = option
        if option != .sold {
            piece.soldPrice = 0
            piece.soldAt = nil
        }
        if option != .sell && option != .sold { piece.listedAt = nil }
    }

    /// Wert eines Möbels in einer Zeile, für Listen zum Teilen.
    static func valueLine(for piece: Piece) -> String {
        guard let analysis = piece.effectiveAnalysis else { return T("export.value.none") }
        if piece.beispiel { return T("export.example") }
        let range = analysis.value.asIs.normalized
        if piece.decision == .sold {
            return piece.soldPrice > 0 ? T("piece.sold.for", Geld.format(piece.soldPrice, currency: range.currency)) : T("mw.decision.sold")
        }
        if piece.checkedValue > 0 { return T("detail.checked", Geld.format(piece.checkedValue, currency: range.currency)) }
        return isUnclear(piece) ? T("export.value.unclear", Geld.range(range)) : T("inventory.estimated", Geld.range(range))
    }

    static func summary(of pieces: [Piece]) -> Summary {
        var s = Summary()
        s.currency = Valuation.mainCurrency(pieces.filter { !$0.beispiel && $0.decision != .sold && !isUnclear($0) }.compactMap { $0.analysis?.currency })
        for piece in pieces {
            if piece.beispiel {
                s.example += 1
                continue
            }
            s.count += 1
            switch piece.decision {
            case .open: s.open += 1
            case .sell: s.forSale += 1
            case .sold:
                s.sold += 1
                s.earned += piece.soldPrice
                continue
            default: break
            }
            if isUnclear(piece) {
                s.unclear += 1
                continue
            }
            // Mit dem eigenen Wert oder dem selbst gewählten Zustand, wie in der Liste und im Stück.
            if let v = wert(piece) {
                guard v.currency == s.currency else {
                    s.foreign += 1
                    continue
                }
                s.low += v.low
                s.typical += v.typical
                s.high += v.high
            }
        }
        return s
    }
}
