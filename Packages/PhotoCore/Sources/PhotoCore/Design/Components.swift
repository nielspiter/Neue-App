import SwiftUI

/// Runde Karte im Stil der jeweiligen App.
public struct Card<Content: View>: View {
    @Environment(\.theme) private var theme
    private let padding: CGFloat
    private let content: Content

    public init(padding: CGFloat = 18, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
    }
}

/// Großer Haupt-Knopf mit Farbverlauf.
public struct PrimaryButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme
    @Environment(\.isEnabled) private var isEnabled

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(theme.font(.headline, weight: .semibold))
            .foregroundStyle(theme.onAccent)
            .frame(maxWidth: .infinity, minHeight: 56)
            .padding(.horizontal, 20)
            .background(theme.gradient.opacity(isEnabled ? 1 : 0.4), in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

/// Zweiter Knopf: hell, mit Akzentfarbe.
public struct SecondaryButtonStyle: ButtonStyle {
    @Environment(\.theme) private var theme

    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(theme.font(.headline, weight: .semibold))
            .foregroundStyle(theme.accent)
            .frame(maxWidth: .infinity, minHeight: 52)
            .padding(.horizontal, 20)
            .background(theme.accent.opacity(0.12), in: Capsule())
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
        Card(padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(theme.accent)
                }
                Text(value)
                    .font(theme.font(.title2, weight: .bold))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(label)
                    .font(theme.font(.caption))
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
                .animation(.spring(response: 0.8, dampingFraction: 0.8), value: progress)
        }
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
            Text(title).font(theme.font(.title3, weight: .bold))
            Spacer()
            if let trailing {
                Text(trailing).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
        }
        .padding(.top, 8)
    }
}

/// Hinweis-Zeile mit Symbol (z. B. Sicherheit der Schätzung).
public struct InfoPill: View {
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
            .font(.footnote.weight(.medium))
            .foregroundStyle(tint)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(tint.opacity(0.12), in: Capsule())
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
                .foregroundStyle(theme.gradient)
            Text(title).font(theme.font(.title3, weight: .bold)).multilineTextAlignment(.center)
            Text(message).font(theme.font(.body)).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if let actionTitle, let action {
                Button(actionTitle, action: action).buttonStyle(.primary).padding(.top, 6)
            }
        }
        .padding(28)
        .frame(maxWidth: .infinity)
    }
}
