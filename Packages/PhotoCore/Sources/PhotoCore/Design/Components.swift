import SwiftUI

/// Runde Karte im Stil der jeweiligen App.
public struct Card<Content: View>: View {
    @Environment(\.theme) private var theme
    private let padding: CGFloat?
    private let content: Content

    /// Ohne Angabe: Polster 18, bei strenger Gestaltung 16.
    public init(padding: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding ?? (theme.system == .premium ? PremiumMetrics.outer : 18))
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardSurface()
    }
}

/// Zeichnet die Kartenfläche im Stil der App (gefüllt, mit Rand oder mit Schatten).
struct CardSurface: ViewModifier {
    @Environment(\.theme) private var theme
    var selected = false

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous)
        switch theme.surface {
        case .filled:
            content
                .background(Color.cardBackground, in: shape)
                .overlay { shape.strokeBorder(selected ? theme.accent : Color.clear, lineWidth: 2) }
        case .outlined:
            content
                .background(Color.cardBackground, in: shape)
                .overlay {
                    shape.strokeBorder(selected ? theme.accent : Color.secondary.opacity(0.22), lineWidth: selected ? 2 : 1)
                }
        case .elevated:
            content
                .background(Color.cardBackground, in: shape)
                .overlay { shape.strokeBorder(selected ? theme.accent : Color.clear, lineWidth: 2) }
                .shadow(color: .black.opacity(0.07), radius: 14, y: 5)
        }
    }
}

public extension View {
    /// Kartenfläche im Stil der App, für eigene Formen ohne `Card`.
    func cardSurface(selected: Bool = false) -> some View {
        modifier(CardSurface(selected: selected))
    }
}

/// Großer Haupt-Knopf mit Farbverlauf.
public struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        if theme.system == .premium {
            // Streng: vollflächig, Radius 12, mindestens 50 hoch; Druck sofort sichtbar, kurzes Ausklingen ohne Federn.
            HStack(spacing: 12) {
                configuration.label
                    .multilineTextAlignment(theme.buttonArrow ? .leading : .center)
                    .frame(maxWidth: .infinity, alignment: theme.buttonArrow ? .leading : .center)
                if theme.buttonArrow { Image(systemName: "arrow.right").fontWeight(.regular).accessibilityHidden(true) }
            }
                .font(theme.text(.body, weight: .semibold))
                .foregroundStyle(theme.onAccent)
                .frame(minHeight: theme.buttonArrow ? 66 : PremiumMetrics.buttonHeight)
                .padding(.horizontal, PremiumMetrics.outer)
                .background(theme.accent.opacity(isEnabled ? 1 : 0.4), in: theme.actionShape)
                .opacity(configuration.isPressed ? 0.82 : 1)
                .animation(configuration.isPressed ? nil : Motion.releaseAnimation, value: configuration.isPressed)
        } else {
            classicBody(configuration: configuration)
        }
    }

    private func classicBody(configuration: Configuration) -> some View {
        configuration.label
            .font(theme.font(.headline, weight: .semibold))
            // Gesperrt: graue Fläche mit dunkler Schrift, damit das Wort lesbar bleibt (Weiß auf blasser Akzentfarbe war es nicht).
            .foregroundStyle(isEnabled ? theme.onAccent : Color.primary.opacity(0.65))
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .background(isEnabled ? AnyShapeStyle(theme.actionFill) : AnyShapeStyle(Color.primary.opacity(0.1)), in: theme.actionShape)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Zweiter Knopf: hell, mit Akzentfarbe.
public struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        if theme.system == .premium {
            // Streng: neutrale Fläche, dunkle Schrift. Die Akzentfarbe bleibt der einen Haupttaste vorbehalten.
            configuration.label
                .font(theme.text(.body, weight: .semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: PremiumMetrics.buttonHeight)
                .padding(.horizontal, PremiumMetrics.outer)
                .background(Color(uiColor: .tertiarySystemFill), in: theme.actionShape)
                .opacity(configuration.isPressed ? 0.7 : 1)
                .animation(configuration.isPressed ? nil : Motion.releaseAnimation, value: configuration.isPressed)
        } else {
            classicBody(configuration: configuration)
        }
    }

    private func classicBody(configuration: Configuration) -> some View {
        configuration.label
            .font(theme.font(.headline, weight: .semibold))
            .foregroundStyle(theme.readableAccent)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 20)
            .background(theme.readableAccent.opacity(theme.accentInk == nil ? 0.12 : 0.06), in: theme.actionShape)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

public extension ButtonStyle where Self == PrimaryButtonStyle {
    static var primary: PrimaryButtonStyle { PrimaryButtonStyle() }
}

public extension ButtonStyle where Self == SecondaryButtonStyle {
    static var secondary: SecondaryButtonStyle { SecondaryButtonStyle() }
}

/// Kleine Kennzahl-Kachel: Wert groß, Beschriftung klein.
public struct StatTile: View {
    @Environment(\.theme) private var theme
    let value: String
    let label: String
    let systemImage: String?

    public init(value: String, label: String, systemImage: String? = nil) {
        self.value = value
        self.label = label
        self.systemImage = systemImage
    }

    public var body: some View {
        Card(padding: theme.system == .premium ? PremiumMetrics.outer : 14) {
            VStack(alignment: .leading, spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.system == .premium ? AnyShapeStyle(.secondary) : AnyShapeStyle(theme.accent))
                }
                Text(value)
                    .font(theme.font(.title2, weight: .bold), premium: .figure)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(label)
                    .font(theme.font(.caption), premium: .note)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Fortschrittsring, z. B. für Tagesziele.
public struct ProgressRing: View {
    @Environment(\.theme) private var theme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let progress: Double
    let lineWidth: CGFloat
    let color: Color?

    public init(progress: Double, lineWidth: CGFloat = 14, color: Color? = nil) {
        self.progress = progress
        self.lineWidth = lineWidth
        self.color = color
    }

    public var body: some View {
        ZStack {
            Circle().stroke(Color.secondary.opacity(0.15), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(
                    color.map { AnyShapeStyle($0) } ?? AnyShapeStyle(theme.gradient),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(fillAnimation, value: progress)
        }
    }

    /// „Bewegung reduzieren": der Ring springt ohne Bewegung auf den Wert. Streng: ohne Nachfedern.
    private var fillAnimation: Animation? {
        if reduceMotion { return nil }
        if theme.system == .premium { return .easeOut(duration: 0.5) }
        return .spring(response: 0.8, dampingFraction: 0.8)
    }
}

/// Abschnitts-Überschrift.
public struct SectionHeader: View {
    @Environment(\.theme) private var theme
    let title: String
    let trailing: String?

    public init(_ title: String, trailing: String? = nil) {
        self.title = title
        self.trailing = trailing
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).font(theme.heading(.title3), premium: .bodyStrong)
            Spacer()
            if let trailing {
                Text(trailing).font(theme.font(.subheadline), premium: .note).foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }
}

/// Hinweis-Zeile mit Symbol (z. B. Sicherheit der Schätzung).
public struct InfoPill: View {
    @Environment(\.theme) private var theme
    let text: String
    let systemImage: String
    let tint: Color

    public init(_ text: String, systemImage: String, tint: Color = .secondary) {
        self.text = text
        self.systemImage = systemImage
        self.tint = tint
    }

    public var body: some View {
        Label(text, systemImage: systemImage)
            .font(.footnote.weight(.medium), premium: .note)
            .foregroundStyle(tint)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(theme.system == .premium ? AnyShapeStyle(Color(uiColor: .tertiarySystemFill)) : AnyShapeStyle(tint.opacity(0.12)), in: Capsule())
    }
}

/// Leerer Zustand mit Erklärung, was als Nächstes zu tun ist.
public struct EmptyStateView: View {
    @Environment(\.theme) private var theme
    let systemImage: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?

    public init(systemImage: String, title: String, message: String, actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: 14) {
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(theme.system == .premium ? AnyShapeStyle(.secondary) : AnyShapeStyle(theme.gradient))
            Text(title).font(theme.font(.title3, weight: .bold), premium: .bodyStrong).multilineTextAlignment(.center)
            Text(message).font(theme.font(.body), premium: .body).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action).buttonStyle(.primary).padding(.top, 6)
            }
        }
        .padding(theme.system == .premium ? PremiumMetrics.section : 28)
        .frame(maxWidth: .infinity)
    }
}

/// Fließ-Layout: Elemente nebeneinander, bei Platzmangel in die nächste Zeile (z. B. für Chips).
public struct FlowLayout: Layout {
    public var spacing: CGFloat

    public init(spacing: CGFloat = 8) { self.spacing = spacing }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? 360
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: width, height: nil))
            if x + size.width > width, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: width, height: y + rowHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for view in subviews {
            let size = view.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

/// Kleiner Chip mit Text, z. B. für erkannte Merkmale.
public struct Chip: View {
    @Environment(\.theme) private var theme
    let text: String
    let systemImage: String?

    public init(_ text: String, systemImage: String? = nil) {
        self.text = text
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(spacing: 6) {
            if let systemImage { Image(systemName: systemImage).font(.caption.weight(.semibold)) }
            Text(text).font(theme.font(.subheadline), premium: .note)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(theme.system == .premium ? AnyShapeStyle(Color(uiColor: .tertiarySystemFill)) : AnyShapeStyle(theme.accent.opacity(0.12)), in: Capsule())
    }
}

/// Halbkreis-Anzeige für eine Bewertung von 0 bis 1 mit Zahl in der Mitte.
public struct ScoreGauge: View {
    @Environment(\.theme) private var theme
    let score: Double
    let label: String
    let caption: String?
    @State private var shown: Double = 0

    /// - Parameters:
    ///   - score: 0 bis 1.
    ///   - label: Text in der Mitte, z. B. "82".
    ///   - caption: kleine Zeile darunter, z. B. "von 100".
    public init(score: Double, label: String, caption: String? = nil) {
        self.score = min(max(score, 0), 1)
        self.label = label
        self.caption = caption
    }

    public var body: some View {
        ZStack(alignment: .bottom) {
            HalfRing()
                .stroke(Color.secondary.opacity(0.15), style: StrokeStyle(lineWidth: 16, lineCap: .round))
            HalfRing()
                .trim(from: 0, to: shown)
                .stroke(theme.gradient, style: StrokeStyle(lineWidth: 16, lineCap: .round))
            VStack(spacing: 0) {
                Text(label)
                    .font(.system(size: 44, weight: .heavy, design: theme.fontDesign))
                    .monospacedDigit()
                if let caption {
                    Text(caption).font(theme.font(.caption)).foregroundStyle(.secondary)
                }
            }
        }
        .aspectRatio(2, contentMode: .fit)
        .padding(8)
        .onAppear { withAnimation(.spring(response: 1.0, dampingFraction: 0.85)) { shown = score } }
        .onChange(of: score) { _, new in withAnimation(.spring) { shown = new } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([label, caption].compactMap { $0 }.joined(separator: " "))
    }

    private struct HalfRing: Shape {
        func path(in rect: CGRect) -> Path {
            var path = Path()
            path.addArc(center: CGPoint(x: rect.midX, y: rect.maxY), radius: min(rect.width / 2, rect.height),
                        startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
            return path
        }
    }
}

/// Zeile "Beschriftung … Wert", z. B. in Ergebnis-Karten.
public struct KeyValueRow: View {
    @Environment(\.theme) private var theme
    let key: String
    let value: String
    let systemImage: String?

    public init(_ key: String, value: String, systemImage: String? = nil) {
        self.key = key
        self.value = value
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            if let systemImage {
                Image(systemName: systemImage).foregroundStyle(theme.accent).frame(width: 24)
            }
            Text(key).foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value).fontWeight(.semibold).multilineTextAlignment(.trailing)
        }
        .font(theme.font(.subheadline))
        .accessibilityElement(children: .combine)
    }
}

/// Hinweis, dass gerade ein Beispiel-Ergebnis gezeigt wird (Demo-Modus). Schrift in der normalen Textfarbe auf hellem
/// Grau (Orange auf hellem Orange war zu schwach).
public struct DemoPill: View {
    public init() {}

    public var body: some View {
        InfoPill(L("demo.pill"), systemImage: "theatermasks.fill", tint: .primary)
    }
}
