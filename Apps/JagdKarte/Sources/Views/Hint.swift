import SwiftUI
import PhotoCore

/// Hinweis an der Stelle des späteren Inhalts, mit dem nächsten Schritt als Knopf – statt eines zentrierten Leer-Zustands.
struct JKHint: View {
    let title: String
    let message: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(JKFont.heading(20)).fixedSize(horizontal: false, vertical: true)
            Text(message).font(JKFont.sub).foregroundStyle(Color.readableSecondary)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle).font(JKFont.bodyStrong).underline()
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .jkCard()
    }
}
