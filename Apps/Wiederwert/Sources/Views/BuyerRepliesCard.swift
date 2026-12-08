import SwiftUI
import PhotoCore

/// Paket WW-0012: Karte „Antworten“ im Teil. Feste Textbausteine für Käufer-Nachrichten, je Baustein ein Kopieren-Knopf.
/// Nichts wird gesendet oder gespeichert; kopiert wird nur auf Tippen.
struct BuyerRepliesCard: View {
    @Environment(\.theme) private var theme
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let templates: [ReplyTemplate]
    /// WW-0076: Teil und Plattform, zu denen der kopierte Text gehört (`Selling.clipboardOwner`), für die W-12-Regel.
    let clipboardOwner: String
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
                        // WW-0023: Bei sehr großer Schrift steht der Kopieren-Knopf unter dem Titel statt daneben.
                        let layout = dynamicTypeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                                                                         : AnyLayout(HStackLayout(spacing: 12))
                        layout {
                            Text(template.title).font(theme.font(.footnote)).foregroundStyle(Color.quietText)
                                .fixedSize(horizontal: false, vertical: true)
                            if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                            Button {
                                // WW-0076: nur dieses Gerät, mit Ablauf (wie alle Felder des Assistenten).
                                BoerseClipboard.write(template.text)
                                HandoverClipboard.noteCopied(owner: clipboardOwner)
                                Haptics.tick()
                                copiedID = template.id
                                Announce.say(Announce.copiedText(field: template.title))  // WW-0153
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
