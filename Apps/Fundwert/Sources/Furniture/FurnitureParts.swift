import SwiftUI
import PhotoCore

/// Herkunfts-Stempel wie auf einem Gutachten: Original, Nachbau, im Stil von, unklar.
struct AttributionStamp: View {
    @Environment(\.theme) private var theme
    let attribution: String

    private var tint: Color {
        switch attribution {
        case "original": return theme.accentSecondary
        case "licensed_reissue": return theme.accent
        case "later_copy", "in_the_style_of": return .orange
        default: return .secondary
        }
    }

    var body: some View {
        Text(T("mw.attribution.\(["original", "licensed_reissue", "later_copy", "in_the_style_of"].contains(attribution) ? attribution : "unknown")").uppercased())
            .font(.system(.caption, design: .serif, weight: .heavy))
            .tracking(1.5)
            .foregroundStyle(tint)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .overlay {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(tint, style: StrokeStyle(lineWidth: 2, dash: [5, 2]))
            }
            .background(.background.opacity(0.9), in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            .rotationEffect(.degrees(-4))
            .accessibilityLabel(T("mw.result.stamp.a11y", T("mw.attribution.\(attribution)")))
    }
}

/// "sicher / wahrscheinlich / unklar" als kleines Schild.
struct CertaintyPill: View {
    @Environment(\.theme) private var theme
    let confidence: String
    let photoCount: Int

    var body: some View {
        let level = FurnitureCertainty.level(confidence, photoCount: photoCount)
        let filled = level == "high" ? 3 : level == "medium" ? 2 : 1
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Circle().fill(i < filled ? theme.accent : Color.secondary.opacity(0.25)).frame(width: 6, height: 6)
            }
            Text(FurnitureCertainty.title(confidence, photoCount: photoCount))
                .font(theme.font(.caption2, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(FurnitureCertainty.title(confidence, photoCount: photoCount))
    }
}

/// Eine bestimmte Angabe (Hersteller, Epoche ...) mit Sicherheit und Grund.
struct FactRow: View {
    @Environment(\.theme) private var theme
    let label: String
    let value: String
    let confidence: String?
    let reason: String
    let photoCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                Spacer()
                if let confidence { CertaintyPill(confidence: confidence, photoCount: photoCount) }
            }
            Text(value).font(theme.font(.headline, weight: .bold)).fixedSize(horizontal: false, vertical: true)
            if !reason.isEmpty {
                Text(T("mw.result.because", reason))
                    .font(theme.font(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 4)
    }
}

/// Foto eines Stücks oder Platzhalter.
struct PieceThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 60

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.12)
                    Image(systemName: "chair.lounge.fill").font(.system(size: size * 0.4)).foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Zeile in Listen: Foto, Name, Epoche, Wert und Entscheidung.
struct PieceRow: View {
    @Environment(\.theme) private var theme
    let piece: Piece

    var body: some View {
        HStack(spacing: 14) {
            PieceThumb(data: piece.photo, size: 62)
            VStack(alignment: .leading, spacing: 4) {
                Text(piece.title).font(theme.font(.headline, weight: .semibold)).lineLimit(2)
                if let analysis = piece.effectiveAnalysis {
                    Text(piece.ownEra.isEmpty ? analysis.piece.era : piece.ownEra)
                        .font(theme.font(.footnote)).foregroundStyle(.secondary).lineLimit(1)
                }
                Label(piece.decision.title, systemImage: piece.decision.symbol)
                    .font(theme.font(.caption, weight: .semibold))
                    .foregroundStyle(piece.decision == .open ? Color.secondary : theme.accent)
            }
            Spacer(minLength: 4)
            if let v = piece.effectiveAnalysis?.value.asIs.normalized {
                VStack(alignment: .trailing, spacing: 2) {
                    Text(piece.decision == .sold ? Money.format(piece.soldPrice, currency: v.currency) : Money.range(v))
                        .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                    if piece.decision == .sold {
                        Text(T("mw.pieces.sold.for")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                    } else if FurnitureCertainty.level(piece.effectiveAnalysis?.valueConfidence ?? "low", photoCount: piece.photoCount) == "low" {
                        // Messlatte Nr. 37: unklarer Wert sieht auch in der Liste nicht sicher aus.
                        Text(T("row.unclear")).font(theme.font(.caption2, weight: .semibold)).foregroundStyle(.orange)
                    } else {
                        Text(T("mw.pieces.worth")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}

/// Merkmal mit Ort und Stärke (Spurensuche).
struct ClueRow: View {
    @Environment(\.theme) private var theme
    let clue: Clue

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: clue.symbol)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(theme.accent)
                .frame(width: 32, height: 32)
                .background(theme.accent.opacity(0.12), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 3) {
                Text(clue.clue).font(theme.font(.subheadline, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                Text(T("mw.clue.points", clue.pointsTo)).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            HStack(spacing: 2) {
                ForEach(0..<3, id: \.self) { i in
                    RoundedRectangle(cornerRadius: 1).fill(i < clue.dots ? theme.accentSecondary : Color.secondary.opacity(0.2))
                        .frame(width: 4, height: 12)
                }
            }
            .accessibilityLabel(T("mw.clue.strength.\(clue.dots)"))
        }
    }
}

/// Die Entscheidung mit Rechnung: Wert jetzt, Kosten, Wert danach, Empfehlung. Rechnet auf dem Gerät.
struct DecisionCard: View {
    @Environment(\.theme) private var theme
    let analysis: FurnitureAppraisal
    let skill: Skill
    let goal: Goal
    @Binding var diy: Bool
    var ownCost: Double = 0

    private var outcomes: [RestoreMath.Outcome] { RestoreMath.outcomes(analysis, diy: diy, skill: skill, ownCost: ownCost) }
    private var recommended: WorkPlan { RestoreMath.recommendation(analysis, diy: diy, skill: skill, ownCost: ownCost) }
    private var currency: String { analysis.currency }

    var body: some View {
        Card(padding: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Text(T("mw.decision.kicker")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                if analysis.keepOriginalFinish {
                    Label(analysis.workWarning.isEmpty ? T("mw.decision.finish.warning") : analysis.workWarning,
                          systemImage: "exclamationmark.triangle.fill")
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(headline).font(theme.heading(.title2)).fixedSize(horizontal: false, vertical: true)
                Text(reason).font(theme.font(.subheadline)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)

                VStack(spacing: 0) {
                    ForEach(outcomes, id: \.plan) { outcome in
                        ladderRow(outcome)
                        if outcome.plan != .restore { Divider() }
                    }
                }
                .padding(.vertical, 2)

                if !analysis.work.isEmpty {
                    Toggle(isOn: $diy) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(T("mw.decision.diy")).font(theme.font(.subheadline, weight: .semibold))
                            Text(T("mw.decision.diy.d")).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                    }
                    .tint(theme.accent)
                }
                Text(T("mw.decision.footnote")).font(theme.font(.caption)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var headline: String {
        if goal == .buy { return T("mw.decision.buy.title", Money.format(analysis.value.asIs.normalized.typical, currency: currency)) }
        switch recommended {
        case .asIs: return goal == .restore ? T("mw.decision.rec.asIs.restore") : T("mw.decision.rec.asIs")
        case .refresh: return T("mw.decision.rec.refresh")
        case .restore: return T("mw.decision.rec.restore")
        }
    }

    private var reason: String {
        if goal == .buy { return T("mw.decision.buy.reason", Money.range(analysis.value.asIs.normalized)) }
        let best = outcomes.first { $0.plan == recommended }
        let other = outcomes.filter { $0.plan != .asIs }.max { $0.gain < $1.gain }
        if recommended == .asIs, let other {
            return other.gain <= 0
                ? T("mw.decision.why.loss", Money.format(-other.gain, currency: currency))
                : T("mw.decision.why.small", Money.format(other.gain, currency: currency))
        }
        return T("mw.decision.why.gain", Money.format(best?.gain ?? 0, currency: currency))
    }

    private func ladderRow(_ outcome: RestoreMath.Outcome) -> some View {
        let estimate = analysis.value.estimate(for: outcome.plan)
        let isRecommended = outcome.plan == recommended && goal != .buy
        return HStack(alignment: .top, spacing: 12) {
            Image(systemName: outcome.plan.symbol)
                .font(.footnote.weight(.bold))
                .foregroundStyle(isRecommended ? theme.onAccent : theme.accent)
                .frame(width: 30, height: 30)
                .background(isRecommended ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(outcome.plan.title).font(theme.font(.subheadline, weight: .bold))
                    if isRecommended {
                        Text(T("mw.decision.recommended")).font(.caption2.weight(.bold)).foregroundStyle(theme.accent)
                    }
                }
                Text(outcome.plan == .asIs
                     ? T("mw.decision.row.asIs")
                     : T("mw.decision.row.cost", Money.format(outcome.costLow, currency: currency), Money.format(outcome.costHigh, currency: currency))
                        + (outcome.hours > 0 ? " · " + T("mw.decision.row.hours", outcome.hours.whole) : ""))
                    .font(theme.font(.caption)).foregroundStyle(.secondary)
            }
            Spacer(minLength: 4)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Money.range(estimate)).font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                if outcome.plan != .asIs {
                    Text(T("mw.decision.row.net", (outcome.gain >= 0 ? "+" : "−") + Money.format(abs(outcome.gain), currency: currency)))
                        .font(theme.font(.caption, weight: .semibold))
                        .foregroundStyle(outcome.gain >= 0 ? theme.accentSecondary : .orange)
                        .monospacedDigit()
                }
            }
        }
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }
}

/// Verkaufswege mit Auszahlung nach Gebühr und Link zu verkauften Vergleichsstücken.
struct ChannelList: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let analysis: FurnitureAppraisal

    var body: some View {
        VStack(spacing: 10) {
            ForEach(Selling.orderedChannels(analysis)) { quote in
                let channel = SaleChannel.find(quote.channel)
                let estimate = PriceEstimate(low: quote.low, typical: quote.typical, high: quote.high, currency: analysis.currency).normalized
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 12) {
                        Image(systemName: channel?.symbol ?? "storefront.fill")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(theme.accent)
                            .frame(width: 34, height: 34)
                            .overlay { RoundedRectangle(cornerRadius: 9).strokeBorder(theme.accent.opacity(0.5), lineWidth: 1.5) }
                        VStack(alignment: .leading, spacing: 2) {
                            HStack(spacing: 6) {
                                Text(channel?.name ?? quote.channel.capitalized).font(theme.font(.headline, weight: .semibold))
                                if quote.channel == analysis.bestChannel {
                                    Text(T("mw.channel.best")).font(.caption2.weight(.bold)).foregroundStyle(theme.accentSecondary)
                                }
                            }
                            Text(T("mw.channel.days", max(quote.sellDays, 1))).font(theme.font(.caption)).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 4)
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(Money.range(estimate)).font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
                            if let channel, channel.fee > 0 {
                                Text(T("mw.channel.payout", Money.format(channel.payout(estimate.typical), currency: analysis.currency)))
                                    .font(theme.font(.caption2)).foregroundStyle(.secondary)
                            }
                        }
                    }
                    if !quote.note.isEmpty {
                        Text(quote.note).font(theme.font(.footnote)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                    if let url = channel?.searchURL(for: analysis.searchQuery.isEmpty ? analysis.piece.title : analysis.searchQuery) {
                        Button { openURL(url) } label: {
                            Label(T("mw.channel.compare"), systemImage: "arrow.up.right.square").font(theme.font(.caption, weight: .semibold))
                        }
                        .tint(theme.accent)
                    }
                }
                .padding(14)
                .cardSurface()
            }
            Text(T("mw.channel.feesNote", SaleChannel.feesAsOf))
                .font(theme.font(.caption)).foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Hinweis auf Gutachter oder Auktionshaus bei möglicherweise hohem Wert.
struct AppraiserNote: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(T("mw.appraiser.title")).font(theme.font(.subheadline, weight: .bold))
                Text(T("mw.appraiser.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } icon: {
            Image(systemName: "person.badge.shield.checkmark.fill").foregroundStyle(theme.accentSecondary)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}
