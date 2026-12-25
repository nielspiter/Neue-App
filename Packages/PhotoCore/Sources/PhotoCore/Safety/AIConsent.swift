import SwiftUI

/// Merkt sich auf dem iPhone, ob der Nutzer der Auswertung durch den KI-Dienst zugestimmt hat.
/// Die Zustimmung gilt für genau den genannten Dienst: Wechselt der Dienst, wird neu gefragt.
public enum AIConsent {
    static let key = "core.aiConsent.service"

    public static func isGiven(for service: AIService, defaults: UserDefaults = .standard) -> Bool {
        defaults.string(forKey: key) == service.name
    }

    public static func give(for service: AIService, defaults: UserDefaults = .standard) {
        defaults.set(service.name, forKey: key)
    }

    public static func withdraw(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: key)
    }
}

/// Zustimmungs-Bildschirm vor der ersten Auswertung (Apple-Regel 5.1.2(i)): sagt klar, dass das Foto
/// an einen KI-Dienst geht, nennt ihn beim Namen und erklärt, was auf dem iPhone bleibt.
/// Aufbau und Aussehen folgen dem Stil der App (`theme`), damit jede App eigenständig wirkt.
struct AIConsentView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @Environment(\.consentHero) private var hero

    let appName: String
    let service: AIService
    let privacy: URL
    /// Zusätzlicher Hinweis der App, z. B. bei Körper- oder Gesundheitsfotos.
    let note: String?
    let onAgree: () -> Void
    let onDecline: () -> Void

    private struct Point: Identifiable {
        let id: Int
        let symbol: String
        let title: String
        let detail: String
    }

    /// Drei gleich gewichtete Aussagen: Was wird gesendet? An wen? Was bleibt auf dem iPhone?
    /// Dass der Dienst Anfragen kurz vorhalten kann, steht in derselben Größe wie „nicht gespeichert".
    private var points: [Point] {
        [
            Point(id: 0, symbol: "paperplane.fill", title: L("consent.what.title"), detail: L("consent.what.lead")),
            Point(id: 1, symbol: "server.rack", title: L("consent.who.title", service.name), detail: L("consent.who.lead", service.name)),
            Point(id: 2, symbol: "lock.iphone", title: L("consent.stays.title"), detail: L("consent.stays.lead"))
        ]
    }

    private var centered: Bool { theme.layout.onboardingCentered }
    private var isHairline: Bool { theme.layout.resolvedConsent == .hairline }

    var body: some View {
        ScrollView {
            VStack(alignment: centered ? .center : .leading, spacing: 22) {
                header
                if let hero { hero }
                switch theme.layout.resolvedConsent {
                case .rows:
                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(points) { row($0) }
                    }
                case .cards:
                    VStack(spacing: 10) {
                        ForEach(points) { point in
                            Card(padding: 14) { row(point) }
                        }
                    }
                case .panel:
                    Card(padding: 16) {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(points) { point in
                                if point.id > 0 { Divider() }
                                row(point)
                            }
                        }
                    }
                case .hairline:
                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(points) { point in
                            if point.id > 0 { Divider() }
                            row(point)
                        }
                    }
                }
                DisclosureGroup(L("consent.details")) {
                    Text(L("consent.details.text"))
                        .font(theme.font(.subheadline))
                        .foregroundStyle(Color.readableSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                }
                .font(theme.font(.subheadline, weight: .medium))
                .tint(theme.accent)
                if let note {
                    Label(note, systemImage: "exclamationmark.shield")
                        .font(theme.font(.footnote))
                        .foregroundStyle(Color.readableSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                links
            }
            .padding(.horizontal, 24)
            .padding(.top, 64)
            .padding(.bottom, 20)
        }
        .safeAreaInset(edge: .bottom) { buttons }
        .overlay(alignment: .topLeading) {
            Button {
                Haptics.tap()
                onDecline()
            } label: {
                Image(systemName: "xmark")
                    .font(.body.weight(.bold))
                    .foregroundStyle(Color.readableSecondary)
                    // Das Kreuz wächst nur so weit, wie es in den Kreis passt.
                    .dynamicTypeSize(...DynamicTypeSize.xxLarge)
                    .frame(width: 44, height: 44)
                    .background(.thinMaterial, in: Circle())
            }
            .padding(.leading, 16)
            .padding(.top, 8)
            .accessibilityLabel(L("common.close"))
        }
        .screenBackground()
    }

    private var header: some View {
        VStack(alignment: centered ? .center : .leading, spacing: 12) {
            if !isHairline {
                Image(systemName: "checkmark.shield.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(theme.onAccent)
                    .frame(width: 64, height: 64)
                    .background(theme.actionFill, in: RoundedRectangle(cornerRadius: min(theme.cornerRadius, 22), style: .continuous))
                    // Nur Schmuck: Die Überschrift daneben sagt alles.
                    .accessibilityHidden(true)
            }
            Text(L("consent.title"))
                .font(theme.heading(.title2))
                .multilineTextAlignment(centered ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
    }

    private func row(_ point: Point) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: point.symbol)
                .font(isHairline ? .system(size: 18, weight: .regular) : .subheadline.weight(.semibold))
                .foregroundStyle(theme.accent)
                .frame(width: isHairline ? 26 : 36, height: isHairline ? 26 : 36)
                .background(theme.accent.opacity(isHairline ? 0 : 0.12), in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text(point.title)
                    .font(theme.font(.headline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(point.detail)
                    .font(theme.font(.body))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var links: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button { openURL(privacy) } label: {
                Label(L("consent.privacyOf", appName), systemImage: "doc.text")
            }
            Button { openURL(service.privacy) } label: {
                Label(L("consent.privacyOf", service.name), systemImage: "arrow.up.right.square")
            }
        }
        .font(theme.font(.footnote, weight: .medium))
        .tint(theme.accent)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var buttons: some View {
        VStack(spacing: 10) {
            Button(L("consent.agree")) {
                Haptics.tap()
                onAgree()
            }
            .buttonStyle(.primary)
            // Ablehnen ist gleich gut zu treffen wie Zustimmen: voller Knopf, nicht nur ein Textlink.
            Button(L("consent.decline"), action: onDecline)
                .buttonStyle(.secondary)
            Text(L("consent.fine"))
                .font(.caption)
                .foregroundStyle(Color.readableSecondary)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 8)
        // Undurchsichtig wie die Kaufleiste: der Hinweis darauf liegt nie über durchscheinendem Inhalt.
        .background(Color(uiColor: .systemBackground))
        .overlay(alignment: .top) { Divider() }
    }
}
