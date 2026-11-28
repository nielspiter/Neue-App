import SwiftUI
import PhotoCore

/// Farbe je Stufe der Rasen-Note.
extension LawnGrade.Level {
    var color: Color {
        switch self {
        case .superb: return Color(hex: 0x2F7D1E)
        case .good: return Color(hex: 0x6E9F1F)
        case .fair: return Color(hex: 0xC99A1A)
        case .poor: return Color(hex: 0xB5562A)
        }
    }

    var symbol: String {
        switch self {
        case .superb: return "trophy.fill"
        case .good: return "leaf.fill"
        case .fair: return "leaf"
        case .poor: return "exclamationmark.triangle.fill"
        }
    }
}

/// Die Rasen-Note als Schild: große Zahl, Stufe in Worten, Grashalme für die fünf Teilnoten.
struct GradePlaque: View {
    @Environment(\.theme) private var theme
    let score: Int
    let scores: LawnScores
    var trend: Int?
    var compact = false

    @State private var grown = false

    private var level: LawnGrade.Level { LawnGrade.level(score) }

    var body: some View {
        VStack(spacing: compact ? 10 : 16) {
            HStack(alignment: .lastTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("grade.title")).font(theme.font(.caption, weight: .semibold))
                        .textCase(.uppercase).foregroundStyle(.secondary)
                    HStack(alignment: .lastTextBaseline, spacing: 4) {
                        CountUp(Double(score), font: .system(size: compact ? 44 : 64, weight: .heavy, design: .serif))
                        Text(T("grade.of100")).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 8)
                VStack(alignment: .trailing, spacing: 6) {
                    Label(T("level.\(level.rawValue)"), systemImage: level.symbol)
                        .font(theme.font(.subheadline, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10).padding(.vertical, 6)
                        .background(level.color, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
                    if let trend, trend != 0 {
                        Label(trend > 0 ? T("grade.trend.up", trend) : T("grade.trend.down", -trend),
                              systemImage: trend > 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(theme.font(.caption, weight: .semibold))
                            .foregroundStyle(trend > 0 ? Color(hex: 0x2F7D1E) : Color(hex: 0xB5562A))
                    }
                }
            }
            GrassBlades(scores: scores, height: compact ? 70 : 96, grown: grown)
        }
        .onAppear { withAnimation(.spring(response: 0.9, dampingFraction: 0.75).delay(0.15)) { grown = true } }
        .accessibilityElement(children: .combine)
    }
}

/// Fünf Grashalme, je höher, desto besser die Teilnote.
struct GrassBlades: View {
    @Environment(\.theme) private var theme
    let scores: LawnScores
    let height: CGFloat
    let grown: Bool

    private var parts: [(String, Int)] {
        let s = scores.clamped
        return [("density", s.density), ("color", s.color), ("evenness", s.evenness), ("weedFree", s.weedFree), ("mossFree", s.mossFree)]
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            ForEach(parts.indices, id: \.self) { index in
                let key = parts[index].0
                let value = parts[index].1
                VStack(spacing: 6) {
                    Text("\(value)").font(theme.font(.caption, weight: .bold)).monospacedDigit()
                    ZStack(alignment: .bottom) {
                        BladeShape().fill(Color.secondary.opacity(0.12))
                        BladeShape()
                            .fill(LinearGradient(colors: [theme.accent, theme.accent.opacity(0.65)], startPoint: .bottom, endPoint: .top))
                            .frame(height: height * (grown ? max(CGFloat(value) / 10, 0.04) : 0.04))
                    }
                    .frame(height: height)
                    Text(T("score.\(key)")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                        .lineLimit(1).minimumScaleFactor(0.7)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(T("score.\(key)")): \(value) / 10")
            }
        }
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

/// Verlauf der Rasen-Note als Linie (älteste links).
struct ScoreTrendLine: View {
    @Environment(\.theme) private var theme
    let values: [Int]

    var body: some View {
        GeometryReader { geo in
            let pts = points(in: geo.size)
            ZStack {
                ForEach([25, 50, 75], id: \.self) { mark in
                    Path { path in
                        let y = geo.size.height * (1 - CGFloat(mark) / 100)
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(Color.secondary.opacity(0.15), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
                Path { path in
                    guard let first = pts.first else { return }
                    path.move(to: first)
                    pts.dropFirst().forEach { path.addLine(to: $0) }
                }
                .stroke(theme.accent, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                ForEach(Array(pts.enumerated()), id: \.offset) { _, point in
                    Circle().fill(theme.accentSecondary).frame(width: 9, height: 9).position(point)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(values.map(String.init).joined(separator: ", "))
    }

    private func points(in size: CGSize) -> [CGPoint] {
        guard !values.isEmpty else { return [] }
        let step = values.count > 1 ? size.width / CGFloat(values.count - 1) : 0
        return values.enumerated().map { index, value in
            CGPoint(x: values.count > 1 ? CGFloat(index) * step : size.width / 2,
                    y: size.height * (1 - CGFloat(min(max(value, 0), 100)) / 100))
        }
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
