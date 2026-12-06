import SwiftUI
import PhotoCore

/// Paket WW-0012: Karte „Antworten“ im Teil. Feste Textbausteine für Käufer-Nachrichten, je Baustein ein Kopieren-Knopf.
/// Nichts wird gesendet oder gespeichert; kopiert wird nur auf Tippen.
struct BuyerRepliesCard: View {
    @Environment(\.theme) private var theme
    let templates: [ReplyTemplate]
    @State private var copiedID: String?

    var body: some View {
        Card(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                Text(T("reply.card.title")).font(theme.font(.body, weight: .semibold))
                    .accessibilityAddTraits(.isHeader)
                Text(T("reply.card.hint")).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(templates) { template in
                    Divider()
                    VStack(alignment: .leading, spacing: SurfaceStyle.current.spacing.s) {
                        HStack(spacing: 12) {
                            Text(template.title).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                            Spacer()
                            Button {
                                UIPasteboard.general.string = template.text
                                Haptics.tick()
                                copiedID = template.id
                                Task {
                                    try? await Task.sleep(nanoseconds: 1_800_000_000)
                                    if copiedID == template.id { copiedID = nil }
                                }
                            } label: {
                                Label(copiedID == template.id ? T("plan.copied", template.title) : T("plan.copy"),
                                      systemImage: copiedID == template.id ? "checkmark" : "doc.on.doc")
                                    .font(theme.font(.footnote))
                                    .tapTarget()
                            }
                            .tint(theme.accent)
                            .accessibilityLabel(copiedID == template.id ? T("plan.copied", template.title) : T("plan.copy.a11y", template.title))
                        }
                        Text(template.text).font(theme.font(.body))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }
}
