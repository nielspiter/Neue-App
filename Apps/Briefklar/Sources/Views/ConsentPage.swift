import SwiftUI
import PhotoCore

/// Zustimmung vor dem ersten Foto. Wortlaut unverändert aus dem Kern (`consent.*`), nur die Gestaltung ist von Briefklar:
/// oben der Satz, den die App sucht, darunter drei Aussagen ohne Symbole.
struct ConsentPage: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onAgree: () -> Void
    let onDecline: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var service: AIService { core.config.aiService }

    private func text(_ key: String) -> String { CoreText.current(key) }
    private func text(_ key: String, _ name: String) -> String { String(format: CoreText.current(key), name) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if !isLarge { MarkedSentence().padding(.bottom, 24) }
                Text(text("consent.title")).font(.post(size: 28, strong: true, like: .title)).foregroundStyle(Palette.ink).lineSpacing(3)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.bottom, 18)
                statement(text("consent.what.title"), text("consent.what.lead"))
                statement(text("consent.who.title", service.name), text("consent.who.lead", service.name))
                statement(text("consent.stays.title"), text("consent.stays.lead"))
                more
                if isLarge { buttons.padding(.top, 24) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Post.margin)
            .padding(.top, 10)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            TopBar(symbol: "xmark", label: text("common.close"), action: onDecline)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge { FootBar { buttons } }
        }
        .background(Palette.surface.ignoresSafeArea())
    }

    private func statement(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.post(size: 17, strong: true)).foregroundStyle(Palette.ink)
            Text(detail).font(.post(size: 17)).foregroundStyle(Palette.ink).lineSpacing(2)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rule() }
        .accessibilityElement(children: .combine)
    }

    private var more: some View {
        VStack(alignment: .leading, spacing: 0) {
            DisclosureGroup(text("consent.details")) {
                Text(text("consent.details.text")).font(.post(.subheadline)).foregroundStyle(Palette.soft).lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 8)
            }
            .font(.post(size: 17))
            .foregroundStyle(Palette.ink)
            .tint(Palette.soft)
            .padding(.vertical, 10)
            .overlay(alignment: .top) { Rule() }
            link(text("consent.privacyOf", core.config.displayName), core.config.legal.privacy)
            link(text("consent.privacyOf", service.name), service.privacy)
        }
    }

    private func link(_ title: String, _ url: URL) -> some View {
        Button { openURL(url) } label: {
            Text(title).font(.post(.subheadline)).underline().foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Ablehnen ist gleich gut zu treffen wie Zustimmen.
    private var buttons: some View {
        VStack(spacing: 8) {
            Button(text("consent.agree")) {
                Haptics.tap()
                onAgree()
            }
            .buttonStyle(.ink)
            Button(action: onDecline) {
                Text(text("consent.decline")).font(.post(.body, strong: true)).foregroundStyle(Palette.ink)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Palette.field, in: Capsule())
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
            Text(text("consent.fine")).font(.post(size: 14, like: .footnote)).foregroundStyle(Palette.soft)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
