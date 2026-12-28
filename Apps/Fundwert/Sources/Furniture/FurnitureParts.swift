import SwiftUI
import PhotoCore

/// Herkunft in Worten mit Statuspunkt: Original, Nachbau, im Stil von, unklar.
struct AttributionLine: View {
    let attribution: String
    /// Stilname der Einschätzung; „Im Stil von“ allein bräche mitten im Satz ab.
    var style = ""

    private var words: String {
        known == "in_the_style_of" && !style.isEmpty ? T("mw.result.styleOf", style) : T("mw.attribution.\(known)")
    }

    private var known: String {
        ["original", "licensed_reissue", "later_copy", "in_the_style_of"].contains(attribution) ? attribution : "unknown"
    }

    var body: some View {
        StatusPunkt(text: words, color: known == "original" || known == "licensed_reissue" ? Inv.good : Inv.offen)
            .accessibilityLabel(T("mw.result.stamp.a11y", words))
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
                            color: level == "high" ? Inv.good : level == "medium" ? Inv.stamp : Inv.offen)
            }
        }
        .accessibilityElement(children: .combine)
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

/// Wert eines Möbels wie bei Fundstücken: große Spanne, Name, Herkunft, darunter die drei Wege auf einer Skala (so lassen, auffrischen,
/// herrichten) mit Kosten und dem, was übrig bleibt. Rechnet auf dem Gerät.
struct DecisionCard: View {
    let foto: StueckFoto
    let titel: String
    let analysis: FurnitureAppraisal
    let photoCount: Int
    let skill: Skill
    let goal: Goal
    @Binding var diy: Bool
    var ownCost: Double = 0
    var waechst = false
    /// Gewählter Weg; leer = so, wie es auf dem Foto ist. Der große Preis passt damit zuerst immer zum gezeigten Stück.
    @State private var planID = ""

    private static let plans: [WorkPlan] = [.asIs, .refresh, .restore]

    private var outcomes: [RestoreMath.Outcome] { RestoreMath.outcomes(analysis, diy: diy, skill: skill, ownCost: ownCost) }
    private var recommended: WorkPlan { RestoreMath.recommendation(analysis, diy: diy, skill: skill, ownCost: ownCost) }
    private var plan: WorkPlan { Self.plans.first { $0.rawValue == planID } ?? .asIs }
    private var currency: String { analysis.currency }
    private var stufen: [Brettstufe] {
        Self.plans.map { Brettstufe(id: $0.rawValue, titel: $0.title, wert: analysis.value.estimate(for: $0)) }
    }
    private var skala: Preisskala { Preisskala(ende: Valuation.niceMax(stufen.map { $0.wert.normalized.high }.max() ?? 0), currency: currency) }
    private var unklar: Bool { FurnitureCertainty.level(analysis.valueConfidence, photoCount: photoCount) == "low" }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 0) {
                WertZahl(estimate: analysis.value.estimate(for: plan).normalized, size: 60, color: unklar ? Inv.blue : Inv.ink)
                VStack(alignment: .leading, spacing: 2) {
                    Text(titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink).accessibilityAddTraits(.isHeader)
                    if unklar { StatusPunkt(text: T("row.unclear"), color: Inv.offen) }
                    // Gilt der große Preis nicht für das Foto, steht dabei, wofür er gilt.
                    if plan != .asIs {
                        Text(T("vitrine.if", plan.title)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    }
                    AttributionLine(attribution: analysis.attribution, style: analysis.piece.style)
                    Text(T("result.hint.short")).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
                Brettvergleich(foto: foto, stufen: stufen, eigene: WorkPlan.asIs.rawValue, skala: skala,
                               auswahl: Binding(get: { plan.rawValue }, set: { planID = $0 }), unklar: unklar, waechst: waechst)
                    .padding(.top, 20)
            }
            if let outcome = outcomes.first(where: { $0.plan == plan }) { result(outcome) }
            if analysis.keepOriginalFinish {
                StatusPunkt(text: analysis.workWarning.isEmpty ? T("mw.decision.finish.warning") : analysis.workWarning, color: Inv.offen)
            }
            if !analysis.work.isEmpty {
                Toggle(isOn: $diy) { Text(T("mw.decision.diy")).font(InvFont.text(17)).foregroundStyle(Inv.ink) }
                    .tint(Inv.stamp)
                    // Der Schalter zeichnet etwas über seine Fläche hinaus.
                    .padding(.trailing, 6)
                    .frame(minHeight: 44)
            }
        }
    }

    private func result(_ outcome: RestoreMath.Outcome) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(headline(outcome)).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
            if goal != .buy, plan == .asIs, plan != recommended, let gain = mehr(recommended) {
                Text(recommended.title + ": " + gain).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            } else if goal != .buy, plan != recommended {
                Text(T("mw.plan.hint", recommended.title)).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if outcome.plan != .asIs {
                Text(T("mw.decision.row.cost", Geld.format(outcome.costLow, currency: currency), Geld.format(outcome.costHigh, currency: currency))
                    + (outcome.hours > 0 ? " · " + T("mw.decision.row.hours", outcome.hours.whole) : ""))
                    .font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// „etwa 35 € mehr“, wenn der Weg nach Abzug der Kosten spürbar etwas bringt.
    private func mehr(_ way: WorkPlan) -> String? {
        guard let gain = outcomes.first(where: { $0.plan == way })?.gain else { return nil }
        let value = RestoreMath.rounded(abs(gain))
        return gain > 0 && value >= 5 ? T("mw.decision.row.more", Geld.format(value, currency: currency)) : nil
    }

    /// Ein Satz zum gewählten Weg; für den empfohlenen steht die Empfehlung da.
    private func headline(_ outcome: RestoreMath.Outcome) -> String {
        if goal == .buy, outcome.plan == .asIs {
            return T("mw.decision.buy.title", Geld.format(analysis.value.asIs.normalized.typical, currency: currency))
        }
        // Was sich lohnt, steht schon da, bevor man umschaltet: „Auffrischen lohnt sich“, darunter der Mehrwert.
        if outcome.plan == .asIs { return T("mw.decision.rec.\(recommended.rawValue)") }
        // Auf glatte Beträge gerundet: Aus geschätzten Spannen wird keine genaue Zahl.
        let gain = RestoreMath.rounded(abs(outcome.gain))
        if gain < 5 { return T("mw.decision.row.even") }
        return T(outcome.gain > 0 ? "mw.decision.row.more" : "mw.decision.row.less", Geld.format(gain, currency: currency))
    }
}

/// Verkaufswege mit Auszahlung nach Gebühr und Link zu verkauften Vergleichsstücken.
struct ChannelList: View {
    @Environment(\.openURL) private var openURL
    let analysis: FurnitureAppraisal

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VerkaufHinweis()
            ForEach(Selling.orderedChannels(analysis)) { quote in
                let channel = SaleChannel.find(quote.channel)
                let estimate = PriceEstimate(low: quote.low, typical: quote.typical, high: quote.high, currency: analysis.currency).normalized
                VStack(alignment: .leading, spacing: 4) {
                    Reihe {
                        Text(channel?.name ?? quote.channel.capitalized).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                    } trailing: {
                        Text(Geld.range(estimate)).font(InvFont.text(17)).foregroundStyle(Inv.ink).monospacedDigit()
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
        var parts = [TZ("mw.channel.days", max(quote.sellDays, 1), max(quote.sellDays, 1))]
        if quote.channel == analysis.bestChannel { parts.insert(T("mw.channel.best"), at: 0) }
        if let channel, channel.fee > 0 {
            parts.append(T("mw.channel.payout", Geld.grob(channel.payout(estimate.typical), currency: analysis.currency)))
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
