import SwiftUI
import PhotoCore

// Setfolio hat keine Karten: Abschnitte stehen auf dem weißen Grund und sind durch eine Haarlinie getrennt.
// Diese beiden Bausteine ersetzen in dieser App die gleichnamigen des Kerns.

/// Abschnitt mit Haarlinie oben statt Rahmen und Fläche.
struct Card<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Divider().overlay(Brand.line)
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 14)
                .padding(.bottom, 4)
        }
    }
}

/// Eine Zahl mit ihrem Namen darunter, ohne Kachel und ohne Symbol.
struct StatTile: View {
    let value: String
    let label: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(Brand.number(.title2))
                .monospacedDigit()
                .foregroundStyle(Brand.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(Brand.font(.subheadline))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}
