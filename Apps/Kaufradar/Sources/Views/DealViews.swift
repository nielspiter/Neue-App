import SwiftUI
import PhotoCore

/// Schräger Stempel mit dem Urteil, liegt auf dem Foto.
struct VerdictStamp: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    var compact = false

    var body: some View {
        Label(verdict.title.uppercased(), systemImage: verdict.systemImage)
            .font(theme.font(compact ? .caption : .headline, weight: .heavy))
            .tracking(compact ? 0.5 : 1.5)
            .foregroundStyle(verdict.color)
            .padding(.horizontal, compact ? 8 : 14)
            .padding(.vertical, compact ? 4 : 8)
            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(verdict.color, lineWidth: compact ? 1.5 : 3)
            }
            .rotationEffect(.degrees(compact ? 0 : -6))
            .accessibilityLabel(T("a11y.verdict", verdict.title))
    }
}

/// Preis-Skala in vier Zonen (Schnäppchen, gut, okay, zu teuer) mit Markierung für den verlangten Preis.
struct DealMeter: View {
    @Environment(\.theme) private var theme
    let market: PriceEstimate
    let asking: Double

    private var value: PriceEstimate { market.normalized }
    /// Sichtbarer Bereich: etwas unter "schnell" bis deutlich über "mit Geduld".
    private var lower: Double { value.low * 0.6 }
    private var upper: Double { max(value.high * 1.35, asking * 1.05, lower + 1) }

    private func fraction(_ price: Double) -> CGFloat {
        CGFloat(min(max((price - lower) / (upper - lower), 0), 1))
    }

    var body: some View {
        VStack(spacing: 10) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let zones: [(Double, Double, Verdict)] = [
                    (lower, value.low, .steal), (value.low, value.typical, .good),
                    (value.typical, value.high, .fair), (value.high, upper, .pricey)
                ]
                ZStack(alignment: .topLeading) {
                    HStack(spacing: 3) {
                        ForEach(Array(zones.enumerated()), id: \.offset) { _, zone in
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(zone.2.color.opacity(0.85))
                                .frame(width: max((fraction(zone.1) - fraction(zone.0)) * width - 3, 4))
                        }
                    }
                    .frame(height: 14)
                    .padding(.top, 18)
                    if asking > 0 {
                        VStack(spacing: 2) {
                            Image(systemName: "arrowtriangle.down.fill")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.primary)
                            Rectangle().fill(Color.primary).frame(width: 3, height: 22)
                        }
                        .offset(x: fraction(asking) * width - 7)
                        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: asking)
                    }
                }
            }
            .frame(height: 44)
            HStack {
                tick(value.low, T("meter.low"))
                Spacer()
                tick(value.typical, T("meter.typical"))
                Spacer()
                tick(value.high, T("meter.high"))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("a11y.meter", Money.range(value), Money.format(asking, currency: value.currency)))
    }

    private func tick(_ price: Double, _ label: String) -> some View {
        VStack(spacing: 1) {
            Text(Money.format(price, currency: value.currency))
                .font(theme.font(.subheadline, weight: .bold)).monospacedDigit()
            Text(label).font(theme.font(.caption2)).foregroundStyle(.secondary)
        }
    }
}

/// Radar mit kreisendem Strahl. Jeder offene Fund ist ein Punkt: je besser der Preis, desto näher an der Mitte.
struct RadarScope: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let blips: [Blip]

    struct Blip: Identifiable {
        let id: UUID
        let score: Int
        let color: Color
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: reduceMotion)) { timeline in
            let angle = reduceMotion ? 300 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 4) / 4 * 360
            GeometryReader { proxy in
                let size = min(proxy.size.width, proxy.size.height)
                let radius = size / 2
                ZStack {
                    ForEach(1...3, id: \.self) { ring in
                        Circle()
                            .stroke(theme.onAccent.opacity(0.25), lineWidth: 1.2)
                            .frame(width: size * CGFloat(ring) / 3, height: size * CGFloat(ring) / 3)
                    }
                    Rectangle().fill(theme.onAccent.opacity(0.18)).frame(width: 1, height: size)
                    Rectangle().fill(theme.onAccent.opacity(0.18)).frame(width: size, height: 1)
                    Circle()
                        .fill(AngularGradient(
                            colors: [theme.onAccent.opacity(0), theme.onAccent.opacity(0), theme.onAccent.opacity(0.45)],
                            center: .center, startAngle: .degrees(0), endAngle: .degrees(360)
                        ))
                        .frame(width: size, height: size)
                        .rotationEffect(.degrees(angle))
                    ForEach(Array(blips.enumerated()), id: \.offset) { index, blip in
                        let distance = radius * CGFloat(0.15 + 0.8 * (1 - Double(blip.score) / 100))
                        let blipAngle = Double(index) * 137.5 * .pi / 180
                        Circle()
                            .fill(blip.color)
                            .overlay { Circle().stroke(theme.onAccent, lineWidth: 2) }
                            .frame(width: 14, height: 14)
                            .offset(x: distance * CGFloat(cos(blipAngle)), y: distance * CGFloat(sin(blipAngle)))
                    }
                    Circle().fill(theme.onAccent).frame(width: 8, height: 8)
                }
                .frame(width: size, height: size)
                .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Vorschaubild eines Funds.
struct FindThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 52

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.14)
                    Image(systemName: "shippingbox.fill").foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.28, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Zeile eines Funds mit Urteil und Preis.
struct FindRow: View {
    @Environment(\.theme) private var theme
    let find: Find

    var body: some View {
        Card(padding: 12) {
            HStack(spacing: 14) {
                FindThumb(data: find.photo, size: 52)
                VStack(alignment: .leading, spacing: 6) {
                    Text(find.title).font(theme.font(.headline, weight: .semibold)).lineLimit(1)
                    HStack(spacing: 8) {
                        VerdictStamp(verdict: find.verdict, compact: true)
                        Text(statusText).font(theme.font(.caption)).foregroundStyle(.secondary).lineLimit(1)
                    }
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(Money.format(shownPrice, currency: find.currency))
                        .font(theme.font(.headline, weight: .bold)).monospacedDigit()
                    if let analysis = find.analysis {
                        Text(T("row.market", Money.format(analysis.market.normalized.typical, currency: find.currency)))
                            .font(theme.font(.caption2)).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var shownPrice: Double {
        find.status.isBought && find.paidPrice > 0 ? find.paidPrice : find.askingPrice
    }

    private var statusText: String { T("status.\(find.status.rawValue)") }
}
