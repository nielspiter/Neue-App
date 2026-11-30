import SwiftUI
import SwiftData
import PhotoCore

/// Seitenverhältnis einer Sammelkarte (63 × 88 mm).
let cardAspect: CGFloat = 63.0 / 88.0

/// Kartenbild mit Glanz, der sich langsam über die Karte bewegt (wie eine Holo-Karte im Licht).
struct HoloCard: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let image: UIImage?
    var width: CGFloat = 220
    var shine = true
    @State private var phase: CGFloat = -1

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width * 0.05, style: .continuous)
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                CardPlaceholder(game: .other, name: "")
            }
            if shine {
                LinearGradient(
                    colors: [.clear, .white.opacity(0.0), .white.opacity(0.45), Color(hex: 0x9FF5E8).opacity(0.35), Color(hex: 0xB9A4FF).opacity(0.3), .clear],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .frame(width: width * 2.2, height: width * 2.2 / cardAspect)
                .offset(x: phase * width * 1.2, y: phase * width * 1.2 / cardAspect)
                .blendMode(.overlay)
                .allowsHitTesting(false)
            }
        }
        .frame(width: width, height: width / cardAspect)
        .clipShape(shape)
        .overlay { shape.strokeBorder(.white.opacity(0.35), lineWidth: 1) }
        .shadow(color: .black.opacity(0.25), radius: 18, y: 10)
        .rotation3DEffect(.degrees(reduceMotion ? 0 : Double(phase) * 6), axis: (x: 0.3, y: 1, z: 0), perspective: 0.6)
        .onAppear {
            guard shine, !reduceMotion else { phase = 0; return }
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) { phase = 1 }
        }
        .accessibilityHidden(true)
    }
}

/// Kleines Kartenbild für Ordner und Listen.
struct CardThumb: View {
    let data: Data?
    let game: CardGame
    let name: String
    var width: CGFloat = 52

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                CardPlaceholder(game: game, name: name)
            }
        }
        .frame(width: width, height: width / cardAspect)
        .clipShape(RoundedRectangle(cornerRadius: max(width * 0.07, 4), style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Platzhalter, wenn kein Foto gespeichert ist: Farbfläche mit Symbol und Anfangsbuchstaben.
struct CardPlaceholder: View {
    @Environment(\.theme) private var theme
    let game: CardGame
    let name: String

    var body: some View {
        GeometryReader { proxy in
            let hue = Double(name.unicodeScalars.reduce(0) { ($0 &* 31 &+ Int($1.value)) % 360 }) / 360
            ZStack {
                LinearGradient(
                    colors: [Color(hue: hue, saturation: 0.45, brightness: 0.85), theme.accent.opacity(0.85)],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                RoundedRectangle(cornerRadius: proxy.size.width * 0.05, style: .continuous)
                    .strokeBorder(.white.opacity(0.6), lineWidth: max(proxy.size.width * 0.035, 1.5))
                    .padding(proxy.size.width * 0.06)
                VStack(spacing: proxy.size.width * 0.05) {
                    Image(systemName: game.systemImage)
                        .font(.system(size: proxy.size.width * 0.28, weight: .bold))
                    if proxy.size.width > 40, let first = name.first {
                        Text(String(first).uppercased())
                            .font(.system(size: proxy.size.width * 0.2, weight: .heavy, design: .rounded))
                    }
                }
                .foregroundStyle(.white)
            }
        }
    }
}

/// Zustand als Abzeichen, z. B. "NM".
struct GradeBadge: View {
    @Environment(\.theme) private var theme
    let condition: CardCondition
    var large = false

    var body: some View {
        Text(condition.short)
            .font(.system(size: large ? 22 : 11, weight: .heavy, design: .rounded))
            .foregroundStyle(.white)
            .padding(.horizontal, large ? 12 : 6)
            .padding(.vertical, large ? 6 : 3)
            .background(color, in: Capsule())
            .accessibilityLabel(condition.title)
    }

    private var color: Color {
        switch condition.safeGrade {
        case "mint", "near_mint": return theme.accent
        case "excellent", "good": return Color(hex: 0x2D6BE0)
        case "light_played": return .orange
        default: return .red
        }
    }
}

/// Vier Teilnoten als Balken: Zentrierung, Ecken, Kanten, Oberfläche.
struct SubScores: View {
    @Environment(\.theme) private var theme
    let condition: CardCondition
    @State private var shown = false

    var body: some View {
        VStack(spacing: 10) {
            ForEach(condition.parts) { part in
                HStack(spacing: 10) {
                    Text(T("cond.\(part.key)"))
                        .font(theme.font(.subheadline))
                        .frame(width: 104, alignment: .leading)
                    GeometryReader { proxy in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.secondary.opacity(0.15))
                            Capsule()
                                .fill(barColor(part.value))
                                .frame(width: proxy.size.width * (shown ? CGFloat(part.value) / 10 : 0))
                        }
                    }
                    .frame(height: 8)
                    Text("\(part.value)")
                        .font(theme.font(.subheadline, weight: .bold))
                        .monospacedDigit()
                        .frame(width: 24, alignment: .trailing)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("cond.a11y", T("cond.\(part.key)"), part.value))
            }
        }
        .onAppear { withAnimation(.spring(response: 0.9, dampingFraction: 0.8).delay(0.2)) { shown = true } }
    }

    private func barColor(_ value: Int) -> Color {
        value >= 8 ? theme.accent : value >= 6 ? Color(hex: 0x2D6BE0) : value >= 4 ? .orange : .red
    }
}

/// Zustand mit Abzeichen, Teilnoten und sichtbaren Mängeln.
struct ConditionCard: View {
    @Environment(\.theme) private var theme
    let condition: CardCondition

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .center, spacing: 12) {
                    GradeBadge(condition: condition, large: true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("result.condition")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        Text(condition.title).font(theme.heading(.title3))
                    }
                    Spacer(minLength: 0)
                }
                GradeScale(current: condition.safeGrade)
                Text(T("grade.\(condition.safeGrade).help"))
                    .font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
                SubScores(condition: condition)
                if !condition.summary.isEmpty {
                    Text(condition.summary).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                ForEach(condition.flaws, id: \.self) { flaw in
                    Label(flaw, systemImage: "exclamationmark.triangle.fill")
                        .font(theme.font(.subheadline))
                        .foregroundStyle(.orange)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(T("cond.photoNote")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }
}

/// Lohnt sich eine professionelle Bewertung (Grading)? Rechnung offen gezeigt.
/// Ohne belegten Preis keine Rechnung mit Zahlen (Messlatte Nr. 38); bei Schätzungen steht „etwa“ davor.
struct GradingCard: View {
    @Environment(\.theme) private var theme
    let analysis: CardAnalysis
    let live: LiveQuote?
    var basis: Valuation.PriceBasis = .open
    @AppStorage("kartenwert.gradingCost") private var gradingCost: Double = Valuation.gradingCost

    var body: some View {
        let advice = Valuation.gradingAdvice(for: analysis, live: live, cost: gradingCost)
        let currency = analysis.price.normalized.currency
        let canCalculate = basis.countsInSum
        let prefix = basis.isProven ? "" : T("approx") + " "
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: canCalculate ? icon(advice.verdict) : "hourglass")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(canCalculate ? tint(advice.verdict) : .secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("grading.label")).font(theme.font(.caption, weight: .semibold)).foregroundStyle(.secondary)
                        Text(canCalculate ? title(advice.verdict) : T("grading.needsPrice")).font(theme.heading(.headline))
                    }
                }
                if !analysis.grading.expectedGrade.isEmpty {
                    KeyValueRow(T("grading.expected"), value: analysis.grading.expectedGrade)
                }
                if canCalculate, advice.gradedValue > 0, !analysis.grading.expectedGrade.isEmpty {
                    VStack(spacing: 8) {
                        KeyValueRow(T("grading.gradedValue"), value: T("approx") + " " + Money.format(advice.gradedValue, currency: currency))
                        KeyValueRow(T("grading.raw"), value: "− " + prefix + Money.format(advice.rawValue, currency: currency))
                        KeyValueRow(T("grading.cost"), value: "− " + Money.format(advice.cost, currency: currency))
                        Divider()
                        HStack {
                            Text(T("grading.net")).font(theme.font(.subheadline, weight: .bold))
                            Spacer()
                            Text(T("approx") + " " + (advice.netGain >= 0 ? "+ " : "− ") + Money.format(abs(advice.netGain), currency: currency))
                                .font(theme.font(.headline, weight: .heavy))
                                .monospacedDigit()
                                .foregroundStyle(advice.netGain > 0 ? theme.accent : .secondary)
                        }
                    }
                    SourceNote(.calculated)
                } else if !canCalculate {
                    Text(T("grading.needsPrice.body")).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !analysis.grading.reason.isEmpty {
                    Text(analysis.grading.reason).font(theme.font(.footnote)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func icon(_ verdict: Valuation.GradingVerdict) -> String {
        switch verdict {
        case .worthIt: return "checkmark.seal.fill"
        case .maybe: return "questionmark.circle.fill"
        case .notWorth: return "xmark.circle.fill"
        }
    }

    private func tint(_ verdict: Valuation.GradingVerdict) -> Color {
        switch verdict {
        case .worthIt: return AppRecipe.gold
        case .maybe: return .orange
        case .notWorth: return .secondary
        }
    }

    private func title(_ verdict: Valuation.GradingVerdict) -> String {
        switch verdict {
        case .worthIt: return T("grading.worth")
        case .maybe: return T("grading.maybe")
        case .notWorth: return T("grading.not")
        }
    }
}

/// Live-Marktpreis mit Quelle und Zeitpunkt, oder Hinweis, dass es nur die Schätzung gibt.
struct LivePriceRow: View {
    @Environment(\.theme) private var theme
    let quote: LiveQuote?
    let isLoading: Bool
    let isSupported: Bool
    var onRefresh: (() -> Void)?

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: quote != nil ? "chart.line.uptrend.xyaxis" : "sparkles")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(theme.accent)
                .frame(width: 30, height: 30)
                .background(theme.accent.opacity(0.12), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                if isLoading {
                    Text(T("live.loading")).font(theme.font(.subheadline, weight: .semibold))
                } else if let quote {
                    Text(T("live.trend", Money.format(quote.trend, currency: quote.currency, cents: quote.trend < 10)))
                        .font(theme.font(.subheadline, weight: .semibold))
                    Text(T("live.source", quote.source, quote.fetchedAt.formatted(.relative(presentation: .named))))
                        .font(theme.font(.caption)).foregroundStyle(.secondary)
                    if let link = quote.link {
                        Link(destination: link) {
                            Label(T("live.proof", quote.source), systemImage: "arrow.up.right.square")
                        }
                        .font(theme.font(.caption, weight: .semibold))
                    }
                } else {
                    Text(isSupported ? T("live.none") : T("live.unsupported")).font(theme.font(.subheadline, weight: .semibold))
                    Text(T("live.estimateOnly")).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
            if isLoading {
                ProgressView()
            } else if isSupported, let onRefresh {
                Button(action: onRefresh) {
                    Image(systemName: "arrow.clockwise").font(.subheadline.weight(.bold))
                }
                .accessibilityLabel(T("live.refresh"))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Weitere Karten auf demselben Foto: je Karte „einzeln / Paket / behalten“ und die Summe der Seite.
struct OtherCardsCard: View {
    @Environment(\.theme) private var theme
    let others: [OtherCard]
    let mainBasis: Valuation.PriceBasis
    let currency: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(T("pile.title", others.count))
            ForEach(others, id: \.self) { card in
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(card.label).font(theme.font(.subheadline, weight: .semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(Valuation.pileAdvice(card.typical).title)
                            .font(theme.font(.caption)).foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 6)
                    Text(card.typical > 0 && card.typical < Valuation.proofNeededFrom
                         ? T("pile.value", Money.format(card.typical, currency: currency, cents: card.typical < 10))
                         : card.typical > 0 ? T("tag.unverified") : T("pile.unknown"))
                        .font(theme.font(.subheadline)).monospacedDigit()
                }
                Divider()
            }
            HStack {
                Text(T("pile.total")).font(theme.font(.subheadline, weight: .bold))
                Spacer()
                let total = Valuation.pageTotal(main: mainBasis.range, others: others)
                Text(T("approx.range", Valuation.coarseRangeText(total.low, total.high, currency: currency)))
                    .font(theme.font(.headline)).monospacedDigit()
            }
            if !Valuation.pageIsComplete(main: mainBasis, others: others) {
                Label(T("pile.incomplete"), systemImage: "exclamationmark.magnifyingglass")
                    .font(theme.font(.caption)).foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Label(T("pile.hint"), systemImage: "info.circle")
                .font(theme.font(.caption)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            SourceNote(.estimated)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
    }
}

/// Tipps zur Aufbewahrung bzw. zum Verkauf.
struct CareTipsCard: View {
    @Environment(\.theme) private var theme
    let tips: [String]

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 10) {
                Label(T("result.care"), systemImage: "shield.lefthalf.filled")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(theme.accent)
                ForEach(tips, id: \.self) { tip in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(theme.accent).font(.subheadline)
                        Text(tip).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}

/// Hinweis, wenn etwas an der Echtheit auffällt.
struct AuthenticityCard: View {
    @Environment(\.theme) private var theme
    let authenticity: Authenticity

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 8) {
                Label(T("result.authenticity"), systemImage: "exclamationmark.shield.fill")
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(.orange)
                Text(authenticity.note.isEmpty ? T("result.authenticity.body") : authenticity.note)
                    .font(theme.font(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Wert-Anzeige: Wert pro Karte, bei kleinen Beträgen mit Cent.
func valueText(_ value: Double, currency: String) -> String {
    Money.format(value, currency: currency, cents: value > 0 && value < 10)
}

/// Fragt einen Marktpreis für eine gespeicherte Karte ab und speichert ihn.
@MainActor
enum PriceRefresher {
    static func refresh(_ card: CollectedCard, context: ModelContext) async -> Bool {
        guard card.identityConfirmed, let analysis = card.analysis,
              let quote = await LivePrices.fetch(for: analysis.card, currency: analysis.price.normalized.currency) else { return false }
        card.apply(quote)
        try? context.save()
        return true
    }

    /// Mehrere Karten nacheinander, mit kleiner Pause (die Datenbanken bitten darum).
    static func refreshAll(_ cards: [CollectedCard], context: ModelContext) async -> Int {
        var updated = 0
        for card in cards {
            if await refresh(card, context: context) { updated += 1 }
            try? await Task.sleep(nanoseconds: 150_000_000)
        }
        return updated
    }
}

/// Zustands-Leiste von "neu" bis "stark bespielt" mit Markierung, damit Laien die Stufe einordnen können (Soll V2).
struct GradeScale: View {
    @Environment(\.theme) private var theme
    let current: String

    var body: some View {
        let grades = CardCondition.grades
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 3) {
                ForEach(grades, id: \.self) { grade in
                    Capsule()
                        .fill(grade == current ? AnyShapeStyle(theme.gradient) : AnyShapeStyle(Color.secondary.opacity(0.18)))
                        .frame(height: grade == current ? 10 : 6)
                }
            }
            HStack {
                Text(T("grade.scale.best")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                Spacer()
                Text(T("grade.scale.worst")).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("grade.\(current)"))
    }
}

/// Laien-Urteil ganz oben: wertvoll, mittel oder Kleinkram, mit Verkaufs-Tipp (Soll V1, V3).
struct TierCard: View {
    @Environment(\.theme) private var theme
    let tier: Valuation.Tier
    /// Ohne belegten Preis ist die Einstufung eine Vermutung und wird so benannt (Messlatte Nr. 38).
    var presumed = false

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: tier.systemImage)
                .font(.title3.weight(.bold))
                .foregroundStyle(theme.gradient)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(presumed ? T("tier.\(tier.rawValue).presumed") : tier.title).font(theme.heading(.headline))
                Text(tier.tip).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardSurface()
        .accessibilityElement(children: .combine)
    }
}
