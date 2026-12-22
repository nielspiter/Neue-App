import SwiftUI
import PhotoCore

/// Herkunft in Worten mit Statuspunkt: Original, Nachbau, im Stil von, unklar.
struct AttributionLine: View {
    let attribution: String

    private var known: String {
        ["original", "licensed_reissue", "later_copy", "in_the_style_of"].contains(attribution) ? attribution : "unknown"
    }

    var body: some View {
        StatusPunkt(text: T("mw.attribution.\(known)"), color: known == "original" || known == "licensed_reissue" ? Inv.good : Inv.warn)
            .accessibilityLabel(T("mw.result.stamp.a11y", T("mw.attribution.\(known)")))
    }
}

/// Eine bestimmte Angabe (Hersteller, Epoche ...) mit Sicherheit und Grund.
struct FactRow: View {
    let label: String
    let value: String
    let confidence: String?
    let reason: String
    let photoCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
            Text(value).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).fixedSize(horizontal: false, vertical: true)
            if !reason.isEmpty {
                Text(T("mw.result.because", reason)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let confidence {
                let level = FurnitureCertainty.level(confidence, photoCount: photoCount)
                StatusPunkt(text: FurnitureCertainty.title(confidence, photoCount: photoCount),
                            color: level == "high" ? Inv.good : level == "medium" ? Inv.stamp : Inv.warn)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Zeile in Listen: Foto, Name, Epoche, rechts Wert und Entscheidung.
struct PieceRow: View {
    let piece: Piece

    var body: some View {
        HStack(spacing: 14) {
            FindThumb(data: piece.photo, symbol: "chair.lounge", size: 64)
            VStack(alignment: .leading, spacing: 3) {
                Text(piece.title).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    .lineLimit(2).multilineTextAlignment(.leading)
                if let analysis = piece.effectiveAnalysis {
                    Text(piece.ownEra.isEmpty ? analysis.piece.era : piece.ownEra)
                        .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue).lineLimit(1)
                }
            }
            Spacer(minLength: 8)
            if let v = piece.effectiveAnalysis?.value.asIs.normalized {
                VStack(alignment: .trailing, spacing: 3) {
                    Text(piece.decision == .sold ? Money.format(piece.soldPrice, currency: v.currency) : Money.range(v))
                        .font(InvFont.text(17)).foregroundStyle(isUnclear ? Inv.blue : Inv.ink).monospacedDigit().lineLimit(1)
                    Text(note).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                }
                .layoutPriority(1)
            }
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }

    private var isUnclear: Bool {
        piece.decision != .sold
            && FurnitureCertainty.level(piece.effectiveAnalysis?.valueConfidence ?? "low", photoCount: piece.photoCount) == "low"
    }

    /// Unklarer Wert sieht auch in der Liste nicht sicher aus (Messlatte Nr. 37).
    private var note: String {
        if piece.decision == .sold { return T("mw.pieces.sold.for") }
        if isUnclear { return T("row.unclear") }
        return piece.decision == .open ? T("row.estimate") : piece.decision.title
    }
}

/// Merkmal mit dem, was dafür spricht (Spurensuche).
struct ClueRow: View {
    let clue: Clue

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(clue.clue).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("mw.clue.points", clue.pointsTo)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(T("mw.clue.strength.\(clue.dots)"))
    }
}

/// Die Entscheidung für Möbel mit demselben Markenzeichen: Der Regler steht auf „so lassen“, „auffrischen“ oder „restaurieren“;
/// Band und Preis gleiten mit, darunter Kosten und was übrig bleibt. Rechnet auf dem Gerät.
struct DecisionCard: View {
    let analysis: FurnitureAppraisal
    let skill: Skill
    let goal: Goal
    @Binding var diy: Bool
    var ownCost: Double = 0
    /// Gewählter Weg; leer = empfohlener Weg.
    @State private var planID = ""

    private static let plans: [WorkPlan] = [.asIs, .refresh, .restore]

    private var outcomes: [RestoreMath.Outcome] { RestoreMath.outcomes(analysis, diy: diy, skill: skill, ownCost: ownCost) }
    private var recommended: WorkPlan { RestoreMath.recommendation(analysis, diy: diy, skill: skill, ownCost: ownCost) }
    private var plan: WorkPlan { Self.plans.first { $0.rawValue == planID } ?? (goal == .buy ? .asIs : recommended) }
    private var currency: String { analysis.currency }
    private var maxValue: Double {
        Valuation.niceMax((Self.plans.map { analysis.value.estimate(for: $0).normalized.high }.max() ?? 0) * 1.2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Vitrine(
                value: analysis.value.estimate(for: plan).normalized, maxValue: maxValue, note: T("inv.stamp.estimated"),
                stages: Self.plans.map { ($0.rawValue, $0.title) },
                label: T("mw.plan.label"),
                hint: goal == .buy ? "" : T("mw.plan.hint", recommended.title),
                selection: Binding(get: { plan.rawValue }, set: { planID = $0 })
            )
            if let outcome = outcomes.first(where: { $0.plan == plan }) { result(outcome) }
            if analysis.keepOriginalFinish {
                StatusPunkt(text: analysis.workWarning.isEmpty ? T("mw.decision.finish.warning") : analysis.workWarning, color: Inv.warn)
            }
            if !analysis.work.isEmpty {
                Toggle(isOn: $diy) { Text(T("mw.decision.diy")).font(InvFont.text(17)).foregroundStyle(Inv.ink) }
                    .tint(Inv.stamp)
                    .frame(minHeight: 44)
            }
        }
    }

    private func result(_ outcome: RestoreMath.Outcome) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(headline(outcome)).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            if outcome.plan != .asIs {
                Text(T("mw.decision.row.cost", Money.format(outcome.costLow, currency: currency), Money.format(outcome.costHigh, currency: currency))
                    + (outcome.hours > 0 ? " · " + T("mw.decision.row.hours", outcome.hours.whole) : ""))
                    .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Ein Satz zum gewählten Weg; für den empfohlenen steht die Empfehlung da.
    private func headline(_ outcome: RestoreMath.Outcome) -> String {
        if goal == .buy, outcome.plan == .asIs {
            return T("mw.decision.buy.title", Money.format(analysis.value.asIs.normalized.typical, currency: currency))
        }
        if outcome.plan == .asIs { return outcome.plan == recommended ? T("mw.decision.rec.asIs") : T("mw.decision.row.asIs") }
        return T("mw.decision.row.net", (outcome.gain >= 0 ? "+" : "−") + Money.format(abs(outcome.gain), currency: currency))
    }
}

/// Verkaufswege mit Auszahlung nach Gebühr und Link zu verkauften Vergleichsstücken.
struct ChannelList: View {
    @Environment(\.openURL) private var openURL
    let analysis: FurnitureAppraisal

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(Selling.orderedChannels(analysis)) { quote in
                let channel = SaleChannel.find(quote.channel)
                let estimate = PriceEstimate(low: quote.low, typical: quote.typical, high: quote.high, currency: analysis.currency).normalized
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(channel?.name ?? quote.channel.capitalized).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                        Spacer(minLength: 4)
                        Text(Money.range(estimate)).font(InvFont.text(17)).foregroundStyle(Inv.ink).monospacedDigit()
                    }
                    Text(line(quote, channel, estimate)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true)
                    if let url = channel?.searchURL(for: analysis.searchQuery.isEmpty ? analysis.piece.title : analysis.searchQuery) {
                        InvLink(title: T("mw.channel.compare")) { openURL(url) }
                    }
                }
            }
            Text(T("mw.channel.feesNote", SaleChannel.feesAsOf)).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func line(_ quote: ChannelQuote, _ channel: SaleChannel?, _ estimate: PriceEstimate) -> String {
        var parts = [T("mw.channel.days", max(quote.sellDays, 1))]
        if quote.channel == analysis.bestChannel { parts.insert(T("mw.channel.best"), at: 0) }
        if let channel, channel.fee > 0 {
            parts.append(T("mw.channel.payout", Money.format(channel.payout(estimate.typical), currency: analysis.currency)))
        }
        return parts.joined(separator: " · ")
    }
}

/// Hinweis auf Gutachter oder Auktionshaus bei möglicherweise hohem Wert.
struct AppraiserNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T("mw.appraiser.title")).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("mw.appraiser.body")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
