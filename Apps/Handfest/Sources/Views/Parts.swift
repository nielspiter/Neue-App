import SwiftUI
import PhotoCore

/// Farbe je Dringlichkeit.
extension Severity {
    var tint: Color {
        switch self {
        case .cosmetic: return .teal
        case .minor: return .blue
        case .moderate: return .orange
        case .urgent, .emergency: return .red
        }
    }
}

/// Kleines Schild "Dringend" usw.
struct SeverityPill: View {
    @Environment(\.theme) private var theme
    let severity: Severity

    var body: some View {
        Label(severity.title, systemImage: severity.symbol)
            .font(theme.font(.caption, weight: .bold))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .foregroundStyle(.white)
            .background(severity.tint, in: Capsule())
            .accessibilityLabel(T("a11y.severity", severity.title))
    }
}

/// Drei Balken für den Schwierigkeitsgrad.
struct DifficultyBars: View {
    @Environment(\.theme) private var theme
    let level: Int

    var body: some View {
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(1...3, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(index <= level ? theme.accent : Color.secondary.opacity(0.25))
                    .frame(width: 6, height: CGFloat(6 + index * 4))
            }
        }
        .accessibilityElement()
        .accessibilityLabel(T("a11y.difficulty", level))
    }
}

/// Karte mit Überschrift und Symbol.
struct TitledCard<Content: View>: View {
    @Environment(\.theme) private var theme
    let title: String
    let systemImage: String
    var tint: Color?
    @ViewBuilder let content: () -> Content

    var body: some View {
        Card {
            VStack(alignment: .leading, spacing: 12) {
                Label(title, systemImage: systemImage)
                    .font(theme.font(.subheadline, weight: .bold))
                    .foregroundStyle(tint ?? theme.accent)
                content()
            }
        }
    }
}

/// Liste mit Nummern.
struct NumberedList: View {
    @Environment(\.theme) private var theme
    let items: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .top, spacing: 10) {
                    Text("\(index + 1)")
                        .font(theme.font(.caption, weight: .bold))
                        .foregroundStyle(theme.onAccent)
                        .frame(width: 22, height: 22)
                        .background(theme.accent, in: Circle())
                    Text(item).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Liste mit Punkten.
struct BulletList: View {
    @Environment(\.theme) private var theme
    let items: [String]
    var symbol = "circle.fill"
    var tint: Color?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(items, id: \.self) { item in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Image(systemName: symbol)
                        .font(.system(size: symbol == "circle.fill" ? 6 : 13, weight: .bold))
                        .foregroundStyle(tint ?? theme.accent)
                        .frame(width: 14)
                    Text(item).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

/// Erste Hilfe: was jetzt sofort zu tun ist.
struct ImmediateActionsCard: View {
    let safety: Safety

    var body: some View {
        TitledCard(title: T("result.now"), systemImage: "exclamationmark.octagon.fill", tint: .red) {
            NumberedList(items: safety.immediateActions)
            if !safety.warning.isEmpty {
                Text(safety.warning).font(.subheadline.weight(.semibold)).foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

/// Hinweis, dass die App hier bewusst keine Anleitung gibt.
struct ProOnlyCard: View {
    @Environment(\.theme) private var theme
    let safety: Safety

    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: "lock.shield.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(.red)
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("result.proOnly.title")).font(theme.heading(.headline))
                    Text(proOnlyText).font(theme.font(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var proOnlyText: String {
        if let hazard = safety.hazardTitle, Safety.proOnlyHazards.contains(safety.hazard) {
            return T("result.proOnly.hazard", hazard)
        }
        return T("result.proOnly.body")
    }
}

/// Kleines Vorschaubild eines Schadens.
struct CaseThumb: View {
    @Environment(\.theme) private var theme
    let photo: Data?
    let category: String
    var size: CGFloat = 54

    var body: some View {
        Group {
            if let photo, let image = UIImage(data: photo) {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                ZStack {
                    theme.gradient.opacity(0.18)
                    Image(systemName: Issue.symbol(for: category)).font(.system(size: size * 0.38)).foregroundStyle(theme.accent)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: theme.cornerRadius - 2, style: .continuous))
        .accessibilityHidden(true)
    }
}
