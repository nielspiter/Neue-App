import SwiftUI
import PhotoCore

/// Zustimmung vor dem ersten Foto: Wortlaut, Reihenfolge und beide Knöpfe des Kerns, gesetzt wie die übrigen Seiten der App.
/// Ohne Zustimmung öffnet sich die Kamera nicht; der Kern prüft sie vor jeder Auswertung zusätzlich selbst.
struct PlateConsent: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    let onAgree: () -> Void
    let onDecline: () -> Void

    private var isLarge: Bool { typeSize.isAccessibilitySize }
    private var service: AIService { core.config.aiService }

    /// Dieselben Bedingungen wie im Kern. Sind die Gratis-Fotos verbraucht, kommt zuerst dessen Bezahlseite.
    @MainActor
    static func isNeeded(_ core: CoreServices) -> Bool {
        guard !core.hasAIConsent, core.gate.canScan else { return false }
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "shotScan"), !defaults.bool(forKey: "shotConsent") { return false }
        if defaults.bool(forKey: "shotCameraPreview") { return false }
        return defaults.string(forKey: "shotCamera") != "denied"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ClosingHeader(title: CoreText.current("consent.title"), onClose: onDecline)
                points.padding(.top, 8)
                more.padding(.top, 2)
                // Beide Datenschutz-Links sind ohne Rollen zu sehen, darum sitzt der Text dicht.
                links
                // Größte Schrift: Die Knöpfe rollen mit, sonst bliebe für den Text kaum Platz.
                if isLarge { buttons.padding(.top, 24) }
            }
            .padding(.horizontal, Gruen.margin)
            .padding(.top, 4)
            .padding(.bottom, isLarge ? 28 : Gruen.tail)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !isLarge { BottomBar { buttons } }
        }
        .background(Gruen.page.ignoresSafeArea())
        .coversStatusBar()
    }

    /// Was wird gesendet, an wen, was bleibt auf dem iPhone.
    private var points: some View {
        VStack(alignment: .leading, spacing: 0) {
            point(CoreText.current("consent.what.title"), CoreText.current("consent.what.lead"))
            Rule()
            point(named("consent.who.title"), named("consent.who.lead"))
            Rule()
            point(CoreText.current("consent.stays.title"), CoreText.current("consent.stays.lead"))
            Rule()
        }
    }

    private func named(_ key: String) -> String {
        String(format: CoreText.current(key), service.name)
    }

    private func point(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.body.weight(.semibold))
            Text(detail)
        }
        .foregroundStyle(Gruen.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
    }

    private var more: some View {
        DisclosureGroup {
            SmallPrint(CoreText.current("consent.details.text")).padding(.top, 8)
        } label: {
            Text(CoreText.current("consent.details")).foregroundStyle(Gruen.ink).frame(minHeight: 44)
        }
        .tint(Gruen.ink)
    }

    private var links: some View {
        VStack(alignment: .leading, spacing: 0) {
            link(core.config.displayName, core.config.legal.privacy)
            link(service.name, service.privacy)
        }
    }

    private func link(_ name: String, _ url: URL) -> some View {
        Button { openURL(url) } label: {
            Text(String(format: CoreText.current("consent.privacyOf"), name))
                .font(.subheadline)
                .underline()
                .foregroundStyle(Gruen.ink)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Ablehnen ist genauso leicht zu treffen wie Zustimmen.
    private var buttons: some View {
        VStack(spacing: 10) {
            Button(CoreText.current("consent.agree")) {
                Haptics.tap()
                onAgree()
            }
            .buttonStyle(PlateButtonStyle())
            Button(CoreText.current("consent.decline"), action: onDecline)
                .buttonStyle(PlateButtonStyle(soft: true))
            Text(CoreText.current("consent.fine"))
                .font(.footnote)
                .foregroundStyle(Gruen.mute)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
