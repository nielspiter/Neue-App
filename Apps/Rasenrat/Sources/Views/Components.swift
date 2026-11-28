import SwiftUI
import PhotoCore

/// Farbe und Symbol je Stufe eines Merkmals.
extension TraitLevel {
    var color: Color {
        switch self {
        case .good: return Color(hex: 0x2F7D1E)
        case .fair: return Color(hex: 0xC99A1A)
        case .weak: return Color(hex: 0xB5562A)
        case .notVisible: return Color.secondary
        }
    }

    var symbol: String {
        switch self {
        case .good: return "checkmark.circle.fill"
        case .fair: return "minus.circle.fill"
        case .weak: return "exclamationmark.circle.fill"
        case .notVisible: return "eye.slash"
        }
    }
}

/// Vier Merkmale des Rasens als Grashalme in Stufen (keine Zahl), darunter je ein Satz „woran erkannt“.
struct TraitBoard: View {
    @Environment(\.theme) private var theme
    let traits: LawnTraits
    var showsReasons = true

    @State private var grown = false

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .bottom, spacing: 12) {
                ForEach(traits.all.indices, id: \.self) { index in
                    let key = traits.all[index].key
                    let trait = traits.all[index].trait
                    VStack(spacing: 6) {
                        ZStack(alignment: .bottom) {
                            BladeShape().fill(Color.secondary.opacity(0.12))
                            BladeShape()
                                .fill(LinearGradient(colors: [trait.level.color, trait.level.color.opacity(0.6)], startPoint: .bottom, endPoint: .top))
                                .frame(height: 84 * (grown ? trait.level.height : 0.05))
                        }
                        .frame(height: 84)
                        Text(T("trait.\(key)")).font(theme.font(.caption, weight: .bold))
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Text(T("level.\(trait.level.rawValue)")).font(theme.font(.caption2))
                            .foregroundStyle(trait.level.color)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .frame(maxWidth: .infinity)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(T("trait.\(key)")): \(T("level.\(trait.level.rawValue)"))")
                }
            }
            if showsReasons {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(traits.all.indices, id: \.self) { index in
                        let item = traits.all[index]
                        if item.trait.level != .notVisible && !item.trait.reason.isEmpty {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                Image(systemName: item.trait.level.symbol).foregroundStyle(item.trait.level.color)
                                    .font(.caption)
                                Text("\(T("trait.\(item.key)")): ").font(theme.font(.footnote, weight: .semibold))
                                    + Text(item.trait.reason).font(theme.font(.footnote))
                            }
                        }
                    }
                }
            }
        }
        .onAppear { withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.15)) { grown = true } }
    }
}

/// Verlauf der Merkmale: Zeilen = Merkmale, Spalten = Prüfungen (älteste links), Punkte in der Farbe der Stufe.
struct TraitHistory: View {
    @Environment(\.theme) private var theme
    let checks: [LawnCheck]

    private var columns: [(date: Date, traits: LawnTraits)] {
        checks.compactMap { check in check.analysis.map { (date: check.date, traits: $0.traits) } }
    }

    var body: some View {
        let cols = columns
        VStack(alignment: .leading, spacing: 8) {
            ForEach(["density", "color", "moss", "weeds"], id: \.self) { key in
                HStack(spacing: 8) {
                    Text(T("trait.\(key)")).font(theme.font(.caption, weight: .semibold))
                        .frame(width: 74, alignment: .leading)
                        .lineLimit(1).minimumScaleFactor(0.7)
                    ForEach(cols.indices, id: \.self) { index in
                        let level = cols[index].traits.all.first { $0.key == key }?.trait.level ?? .notVisible
                        Circle().fill(level.color.opacity(level == .notVisible ? 0.25 : 1))
                            .frame(width: 14, height: 14)
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            HStack(spacing: 8) {
                Color.clear.frame(width: 74, height: 1)
                ForEach(cols.indices, id: \.self) { index in
                    Text(cols[index].date.formatted(.dateTime.day().month(.abbreviated)))
                        .font(theme.font(.caption2)).foregroundStyle(.secondary)
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Spitz zulaufender Halm.
struct BladeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + rect.width * 0.18, y: rect.maxY))
        path.addQuadCurve(to: CGPoint(x: rect.midX + rect.width * 0.08, y: rect.minY),
                          control: CGPoint(x: rect.minX + rect.width * 0.1, y: rect.midY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - rect.width * 0.18, y: rect.maxY),
                          control: CGPoint(x: rect.maxX - rect.width * 0.05, y: rect.midY))
        path.closeSubpath()
        return path
    }
}

/// Zeile mit kleinem Symbol vorne.

struct BulletRow: View {
    @Environment(\.theme) private var theme
    let text: String
    var symbol = "circle.fill"
    var tint: Color?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol)
                .font(.caption)
                .foregroundStyle(tint ?? theme.accent)
                .frame(width: 18)
            Text(text).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
    }
}

/// Lösungsweg für ein Unkraut: biologisch, von Hand, Pflege. Ohne Gift.
struct SolutionLadder: View {
    @Environment(\.theme) private var theme
    let solutions: [WeedSolution]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(solutions.enumerated()), id: \.offset) { index, solution in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(theme.font(.footnote, weight: .heavy))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 24, height: 24)
                        .background(index == 0 ? theme.accent : theme.accent.opacity(0.55), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Label(T("method.\(solution.kind.rawValue)"), systemImage: solution.kind.symbol)
                            .font(theme.font(.caption, weight: .bold))
                            .foregroundStyle(theme.accent)
                        Text(solution.step).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            Label(T("weeds.nochem"), systemImage: "hand.raised.fill")
                .font(theme.font(.caption))
                .foregroundStyle(.secondary)
                .padding(.top, 2)
        }
    }
}

/// Kleines Foto oder Platzhalter.
struct LawnThumb: View {
    @Environment(\.theme) private var theme
    let data: Data?
    var size: CGFloat = 56

    var body: some View {
        Group {
            if let data, let image = UIImage(data: data) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    LinearGradient(colors: [theme.accent.opacity(0.8), theme.accent.opacity(0.45)], startPoint: .top, endPoint: .bottom)
                    Image(systemName: "leaf.fill").foregroundStyle(.white.opacity(0.85))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }
}

/// Einblenden mit Verzögerung.
extension View {
    func rise(_ visible: Bool, delay: Double = 0) -> some View {
        opacity(visible ? 1 : 0)
            .offset(y: visible ? 0 : 16)
            .animation(.spring(response: 0.55, dampingFraction: 0.85).delay(delay), value: visible)
    }
}

/// Erster Buchstabe groß ("märz" → "März").
extension String {
    var capitalizedFirst: String { prefix(1).uppercased() + dropFirst() }
}

/// Monatsname kurz und lang in der Sprache des Geräts.
enum MonthName {
    static func short(_ month: Int) -> String {
        let symbols = Calendar.current.shortStandaloneMonthSymbols
        return symbols[max(0, min(11, month - 1))].capitalizedFirst
    }

    static func long(_ month: Int) -> String {
        let symbols = Calendar.current.standaloneMonthSymbols
        return symbols[max(0, min(11, month - 1))].capitalizedFirst
    }
}
