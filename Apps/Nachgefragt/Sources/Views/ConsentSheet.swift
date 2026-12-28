import SwiftUI
import PhotoCore

/// Zustimmung zur KI-Auswertung vor der ersten Frage (Apple-Regel 5.1.2(i)). Nennt den KI-Dienst beim Namen
/// (`AppConfig.aiService`) und sagt, was gesendet wird und was auf dem iPhone bleibt. Gespeichert wird die
/// Zustimmung über den Kern (`CoreServices.giveAIConsent`), zurücknehmen lässt sie sich im Profil.
struct ConsentSheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onAgree: () -> Void
    let onDecline: () -> Void

    var body: some View {
        let service = core.config.aiService
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Look.gap) {
                    Text(T("consent.title"))
                        .font(Look.noteTitle)
                        .foregroundStyle(Look.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    // Große Schrift: oben im Text, damit unten Platz für die Knöpfe bleibt. In beiden Fällen ohne Rollen zu sehen.
                    if typeSize.isAccessibilitySize { NeedLine() }
                    point(T("consent.what.title"), T("consent.what.text"))
                    point(T("consent.who.title", service.name), T("consent.who.text", service.name))
                    point(T("consent.stays.title"), T("consent.stays.text"))
                    Button(T("consent.privacy.app")) { openURL(core.config.legal.privacy) }
                        .font(Look.bodyStrong)
                        .foregroundStyle(Look.accentText)
                        .frame(minHeight: 44)
                    Button(T("consent.privacy.service", service.name)) { openURL(service.privacy) }
                        .font(Look.bodyStrong)
                        .foregroundStyle(Look.accentText)
                        .frame(minHeight: 44)
                }
                .padding(Look.gutter)
            }
            VStack(spacing: Look.tight) {
                Button(T("consent.agree"), action: onAgree)
                    .buttonStyle(.word)
                Button(T("consent.decline"), action: onDecline)
                    .buttonStyle(.wordOutlined)
                if !typeSize.isAccessibilitySize { NeedLine() }
            }
            .padding(.horizontal, Look.gutter)
            .padding(.vertical, 12)
        }
        .background(Look.paper.ignoresSafeArea())
    }

    private func point(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Look.sectionTitle)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(text)
                .font(Look.lead)
                .foregroundStyle(Look.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
