import SwiftUI
import PhotoCore

/// Hinweis an der Stelle des späteren Inhalts, statt eines zentrierten Leer-Zustands mit Symbol, Satz und Knopf
/// (SOLL.md 6a „Kein KI-Look“). Linksbündig in einer feinen Karte, links ein kurzer gelber Akzentstrich.
struct JKHint: View {
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Capsule().fill(AppRecipe.signal)
                .frame(width: 4, height: 36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).jkRole(.bodyStrong)
                Text(message).jkRole(.note).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .jkCard()
        .accessibilityElement(children: .combine)
    }
}
