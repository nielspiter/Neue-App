import SwiftUI
import PhotoCore

/// Digitales Messbrett: der Fisch als Balken auf einem Maßband, die Schätzspanne hell dahinter
/// und das Schonmaß als rote Linie. So sieht man auf einen Blick, ob der Fang maßig ist.
struct MeasureBoard: View {
    @Environment(\.theme) private var theme
    let length: Double
    /// Schätzspanne (nur wenn nicht selbst gemessen).
    let range: ClosedRange<Double>?
    /// 0 = kein Schonmaß bekannt.
    let minSize: Double

    @State private var shown: Double = 0

    /// Ende des Maßbands in cm, auf volle 10 cm gerundet.
    var scaleMax: Double {
        Self.scaleMax(length: length, range: range, minSize: minSize)
    }

    static func scaleMax(length: Double, range: ClosedRange<Double>?, minSize: Double) -> Double {
        let top = max(minSize * 1.35, (range?.upperBound ?? length) * 1.2, 30)
        return (top / 10).rounded(.up) * 10
    }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let x: (Double) -> CGFloat = { cm in CGFloat(min(max(cm / scaleMax, 0), 1)) * width }
            ZStack(alignment: .topLeading) {
                // Brett
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(theme.accentSecondary.opacity(0.16))
                    .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(theme.accentSecondary.opacity(0.45), lineWidth: 1))
                    .frame(height: 70)
                    .offset(y: 22)
                ticks(width: width)
                    .frame(height: 70)
                    .offset(y: 22)
                // Schätzspanne
                if let range, range.upperBound > range.lowerBound {
                    Capsule()
                        .fill(theme.accent.opacity(0.18))
                        .frame(width: max(x(range.upperBound) - x(range.lowerBound), 6), height: 24)
                        .offset(x: x(range.lowerBound), y: 60)
                }
                // Fisch
                Capsule()
                    .fill(theme.gradient)
                    .frame(width: max(x(shown), 6), height: 14)
                    .offset(y: 65)
                Image(systemName: "fish.fill")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(theme.accent)
                    .scaleEffect(x: -1)
                    .offset(x: max(x(shown) - 14, 0), y: 40)
                // Schonmaß
                if minSize > 0 {
                    Rectangle()
                        .fill(Color.red)
                        .frame(width: 2, height: 78)
                        .offset(x: x(minSize) - 1, y: 18)
                    Text(T("board.min", CatchInsights.cm(minSize)))
                        .font(theme.font(.caption2, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.red, in: Capsule())
                        .fixedSize()
                        .offset(x: min(max(x(minSize) - 34, 0), max(width - 80, 0)), y: 0)
                }
            }
        }
        .frame(height: 96)
        .onAppear { withAnimation(.spring(response: 1.1, dampingFraction: 0.8).delay(0.2)) { shown = length } }
        .onChange(of: length) { _, new in withAnimation(.spring(response: 0.5, dampingFraction: 0.85)) { shown = new } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func ticks(width: CGFloat) -> some View {
        let maxCm = scaleMax
        let tickColor = theme.accent
        return Canvas { context, size in
            var cm = 0.0
            while cm <= maxCm {
                let x = CGFloat(cm / maxCm) * size.width
                let major = cm.truncatingRemainder(dividingBy: 10) == 0
                var path = Path()
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: major ? 16 : 9))
                context.stroke(path, with: .color(tickColor.opacity(major ? 0.8 : 0.45)), lineWidth: major ? 1.5 : 1)
                if major, cm > 0, cm < maxCm {
                    context.draw(Text(cm.whole).font(.system(size: 9, weight: .semibold)).foregroundColor(tickColor),
                                 at: CGPoint(x: x, y: 26))
                }
                cm += 5
            }
        }
        .frame(width: width)
        .allowsHitTesting(false)
    }

    private var accessibilityText: String {
        var parts = [T("board.a11y.length", CatchInsights.cm(length))]
        if minSize > 0 { parts.append(T("board.a11y.min", CatchInsights.cm(minSize))) }
        return parts.joined(separator: ", ")
    }
}

/// Farbiges Band mit der Einordnung (maßig, knapp, untermaßig, Schonzeit, geschützt).
struct VerdictBanner: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    /// Gebiets-Hinweis (Schlüssel für `T`), z. B. "nur im Rheinhauptstrom".
    var areaNote: String? = nil
    /// Verwechslungsart, deren Regel gerade gilt.
    var lookalike: FishSpecies? = nil

    var tint: Color { Self.tint(verdict, theme: theme) }

    static func tint(_ verdict: Verdict, theme: Theme) -> Color {
        switch verdict {
        case .legal: return theme.accent
        case .borderline, .measure, .confirmSpecies, .checkArea: return .orange
        case .undersized, .oversized, .protected: return .red
        case .closedSeason: return .purple
        case .notVerified: return .secondary
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: verdict.symbol)
                .font(.title2)
                .foregroundStyle(tint)
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 3) {
                Text(verdict.decision.uppercased())
                    .font(theme.font(.caption, weight: .bold)).tracking(0.6).foregroundStyle(tint)
                Text(verdict.title).font(theme.font(.headline, weight: .semibold)).foregroundStyle(tint)
                Text(verdict.detail).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                if let lookalike {
                    Text(T("verdict.lookalike", lookalike.title)).font(theme.font(.caption, weight: .semibold)).foregroundStyle(tint)
                }
                if let areaNote {
                    Text(T(areaNote)).font(theme.font(.caption, weight: .semibold)).foregroundStyle(tint)
                }
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.1), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay(alignment: .leading) {
            Rectangle().fill(tint).frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
