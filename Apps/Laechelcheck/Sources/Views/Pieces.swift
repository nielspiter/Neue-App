import SwiftUI
import PhotoCore

extension Color {
    /// Farbe einer Stufe der Leiste (nur Darstellung).
    static func shade(_ stage: Int) -> Color {
        let c = ShadeScale.color(of: stage)
        return Color(red: c.red, green: c.green, blue: c.blue)
    }
}

/// Die Farb-Leiste: 16 Felder von hell nach dunkel, die Spanne eingerahmt, die Stufe markiert.
struct ShadeLadder: View {
    @Environment(\.theme) private var theme
    let stage: Int
    let range: ClosedRange<Int>
    var compact = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { geo in
                let gap: CGFloat = 2
                let width = (geo.size.width - gap * CGFloat(ShadeScale.count - 1)) / CGFloat(ShadeScale.count)
                ZStack(alignment: .topLeading) {
                    HStack(spacing: gap) {
                        ForEach(1...ShadeScale.count, id: \.self) { s in
                            RoundedRectangle(cornerRadius: 4, style: .continuous)
                                .fill(Color.shade(s))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                                        .strokeBorder(Color.primary.opacity(0.12), lineWidth: 0.5)
                                )
                                .frame(width: width)
                        }
                    }
                    // Spanne
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .strokeBorder(theme.accentSecondary, lineWidth: 2)
                        .frame(width: CGFloat(range.count) * (width + gap) - gap + 4, height: geo.size.height + 4)
                        .offset(x: CGFloat(range.lowerBound - 1) * (width + gap) - 2, y: -2)
                    // Stufe
                    Image(systemName: "arrowtriangle.down.fill")
                        .font(.system(size: compact ? 10 : 13))
                        .foregroundStyle(theme.accent)
                        .frame(width: width)
                        .offset(x: CGFloat(stage - 1) * (width + gap), y: compact ? -12 : -16)
                }
            }
            .frame(height: compact ? 18 : 30)
            .padding(.top, compact ? 10 : 14)
            if !compact {
                HStack {
                    Text(T("ladder.light")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                    Spacer()
                    Text(T("ladder.dark")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("ladder.a11y", stage, range.lowerBound, range.upperBound))
    }
}

/// Drei kleine Zähne: wie gut sich das Foto vergleichen lässt.
struct ComparabilityMeter: View {
    @Environment(\.theme) private var theme
    let value: Comparability

    var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 2) {
                ForEach(1...3, id: \.self) { i in
                    Image(systemName: i <= value.level ? "shield.fill" : "shield")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(i <= value.level ? theme.accentSecondary : Color.secondary.opacity(0.5))
                }
            }
            Text(T("comparability.\(value.rawValue)"))
                .font(theme.font(.caption, weight: .semibold))
        }
        .padding(.horizontal, 10).padding(.vertical, 6)
        .background(Capsule().fill(theme.accentSecondary.opacity(0.12)))
        .accessibilityElement(children: .combine)
    }
}

/// Eine Aufnahme-Bedingung mit Haken oder Kreuz und kurzer Erklärung.
struct ConditionRow: View {
    @Environment(\.theme) private var theme
    let ok: Bool
    let title: String
    let detail: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: ok ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .foregroundStyle(ok ? theme.accentSecondary : Color.orange)
                .font(.body.weight(.semibold))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.subheadline, weight: .semibold))
                Text(detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Karte mit Überschrift im Stil dieser App (Überschrift farbig, klein, in Großbuchstaben).
struct SmileCard<Content: View>: View {
    @Environment(\.theme) private var theme
    let title: String
    let systemImage: String?
    let content: Content

    init(title: String, systemImage: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.systemImage = systemImage
        self.content = content()
    }

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    if let systemImage { Image(systemName: systemImage).accessibilityHidden(true) }
                    Text(title.uppercased())
                }
                .font(theme.font(.caption, weight: .heavy))
                .foregroundStyle(theme.accent)
                .accessibilityAddTraits(.isHeader)
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

/// Text zu einer Veränderung zwischen zwei Fotos.
extension ShadeTrend {
    var title: String {
        switch self {
        case .brighter(let n): return T("trend.brighter", n)
        case .darker(let n): return T("trend.darker", n)
        case .withinNoise: return T("trend.noise")
        case .notComparable: return T("trend.notComparable")
        }
    }

    var detail: String {
        switch self {
        case .brighter, .darker: return T("trend.real.detail")
        case .withinNoise(let delta): return T("trend.noise.detail", abs(delta))
        case .notComparable: return T("trend.notComparable.detail")
        }
    }

    var symbol: String {
        switch self {
        case .brighter: return "arrow.up.circle.fill"
        case .darker: return "arrow.down.circle.fill"
        case .withinNoise: return "equal.circle.fill"
        case .notComparable: return "questionmark.circle.fill"
        }
    }
}

/// Foto aus Daten oder Platzhalter.
struct CheckPhoto: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var height: CGFloat = 120

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.accent.opacity(0.12)
                    Image(systemName: "mouth").font(.largeTitle).foregroundStyle(theme.accent)
                }
            }
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .accessibilityHidden(true)
    }
}

/// Zeile mit Symbol, fetter Überschrift und Erklärung (ohne „Weil:“, für Hinweise und Beobachtungen).
struct InfoRow: View {
    @Environment(\.theme) private var theme
    let title: String
    let detail: String
    let systemImage: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: systemImage)
                .foregroundStyle(theme.accent)
                .frame(width: 22)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(theme.font(.subheadline, weight: .semibold))
                Text(detail).font(theme.font(.footnote)).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
