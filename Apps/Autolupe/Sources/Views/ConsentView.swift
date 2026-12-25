import SwiftUI
import PhotoCore

/// Zeigt den Inhalt erst, wenn der Auswertung zugestimmt ist.
struct ConsentGate<Content: View>: View {
    @Environment(CoreServices.self) private var core
    let asks: Bool
    let onDecline: () -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        if asks, !core.hasAIConsent {
            ConsentView(onDecline: onDecline)
        } else {
            content()
        }
    }
}

/// Zustimmung vor der ersten Aufnahme (Apple-Regel 5.1.2(i)): was gesendet wird, an wen, was auf dem iPhone bleibt.
/// Drei Absätze ohne Schmuck; Wortlaut aus dem Kern, damit er in allen Apps derselbe ist.
struct ConsentView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onDecline: () -> Void
    @State private var showsDetails = false

    private var service: String { core.config.aiService.name }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                RoundIconButton(glyph: .close, label: T("common.close"), action: onDecline)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                TitleText(text: CoreText.current("consent.title"), size: 28)
                    .padding(.top, 18)
                    .padding(.bottom, 14)
                point(CoreText.current("consent.what.title"), CoreText.current("consent.what.lead") + " " + T("scan.consent"))
                LupeRule()
                point(filled("consent.who.title"), filled("consent.who.lead"))
                LupeRule()
                point(CoreText.current("consent.stays.title"), CoreText.current("consent.stays.lead"))
                LupeRule()
                detailsRow
                if showsDetails { details }
                if typeSize.isAccessibilitySize { buttons.padding(.top, 20) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Lupe.margin)
            .padding(.top, 8)
            .padding(.bottom, Lupe.groupGap)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !typeSize.isAccessibilitySize { buttons.lupeBottomBar() }
        }
        .lupeTopBar()
        .lupeScreen()
    }

    private func filled(_ key: String) -> String { String(format: CoreText.current(key), service) }

    private func point(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).lupe(.rowTitle).foregroundStyle(Lupe.fg)
            Text(text).font(.body).foregroundStyle(Lupe.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 16)
        .accessibilityElement(children: .combine)
    }

    private var detailsRow: some View {
        Button {
            Haptics.tick()
            showsDetails.toggle()
        } label: {
            HStack(spacing: 10) {
                Text(CoreText.current("consent.details")).font(.body).foregroundStyle(Lupe.fg)
                Spacer(minLength: 0)
                Glyph(kind: .chevron, size: 12).foregroundStyle(Lupe.mute)
                    .rotationEffect(.degrees(showsDetails ? -90 : 90))
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(showsDetails ? "a11y.collapse" : "a11y.expand"))
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(CoreText.current("consent.details.text")).font(.body).foregroundStyle(Lupe.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 8)
            LinkRow(title: String(format: CoreText.current("consent.privacyOf"), core.config.displayName)) { openURL(core.config.legal.privacy) }
            LupeRule()
            LinkRow(title: filled("consent.privacyOf")) { openURL(core.config.aiService.privacy) }
        }
    }

    /// Ablehnen ist so groß wie Zustimmen.
    private var buttons: some View {
        VStack(spacing: 10) {
            Button {
                Haptics.tap()
                core.giveAIConsent()
            } label: { Text(CoreText.current("consent.agree")) }
                .buttonStyle(LupeButtonStyle())
            Button(action: onDecline) { Text(CoreText.current("consent.decline")) }
                .buttonStyle(LupeButtonStyle(kind: .frame))
            Text(CoreText.current("consent.fine")).lupe(.note).foregroundStyle(Lupe.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }
}
