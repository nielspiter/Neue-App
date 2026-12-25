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

/// Eigener Inhalt des Zustimmungs-Bildschirms einer App: wenige Aussagen auf einen Blick, alle Einzelheiten gegliedert
/// unter einer Zeile zum Aufklappen. Dieselben Abschnitte zeigt die Kamera hinter „Mehr“ (`capturePrivacyShort`).
public struct ConsentGuide {
    /// Eine Aussage mit Zeichen (SF Symbol).
    public struct Point: Equatable, Sendable {
        public let symbol: String
        public let title: String
        public let detail: String

        public init(symbol: String, title: String, detail: String) {
            self.symbol = symbol
            self.title = title
            self.detail = detail
        }
    }

    /// Ein Abschnitt der Einzelheiten: Überschrift und kurze Sätze.
    public struct Section: Equatable, Sendable {
        public let title: String
        public let items: [String]

        public init(title: String, items: [String]) {
            self.title = title
            self.items = items
        }
    }

    public var points: [Point]
    public var sections: [Section]
    /// Beschriftung der Zeile zum Aufklappen, z. B. „Ganz genau“.
    public var detailsTitle: String
    /// Bild neben der Überschrift (reiner Schmuck, 104 Punkt breit); fehlt bei sehr großer Schrift. `nil` = keines.
    public var picture: AnyView?

    public init(points: [Point], sections: [Section], detailsTitle: String, picture: AnyView? = nil) {
        self.points = points
        self.sections = sections
        self.detailsTitle = detailsTitle
        self.picture = picture
    }
}

/// Abschnitte der Einzelheiten als ruhiger Text; für Zustimmung, Kamera („Mehr“) und eigene Seiten der App.
public struct ConsentDetails: View {
    @Environment(\.theme) private var theme
    let sections: [ConsentGuide.Section]

    public init(sections: [ConsentGuide.Section]) {
        self.sections = sections
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(Array(sections.enumerated()), id: \.offset) { _, section in
                VStack(alignment: .leading, spacing: 6) {
                    Text(section.title)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(Color.primary)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Array(section.items.enumerated()), id: \.offset) { _, item in
                        Text(item)
                            .font(theme.font(.subheadline))
                            .foregroundStyle(Color.readableSecondary)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .multilineTextAlignment(.leading)
    }
}

/// Zustimmungs-Bildschirm vor der ersten Auswertung (Apple-Regel 5.1.2(i)): sagt klar, dass das Foto
/// an einen KI-Dienst geht, nennt ihn beim Namen und erklärt, was auf dem iPhone bleibt.
/// Aufbau und Aussehen folgen dem Stil der App (`theme`), damit jede App eigenständig wirkt.
struct AIConsentView: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Einzelheiten aufgeklappt (nur mit `guide`). Bildschirmfotos: `-shotConsentDetails YES`.
    @State private var showsDetails = UserDefaults.standard.bool(forKey: "shotConsentDetails")

    let appName: String
    let service: AIService
    let privacy: URL
    /// Zusätzlicher Hinweis der App, z. B. bei Körper- oder Gesundheitsfotos.
    let note: String?
    /// Eigene Aussagen und Einzelheiten der App; `nil` = die drei Aussagen des Kerns.
    var guide: ConsentGuide?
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

    /// Nur mit eigenem Inhalt: Ab den Bedienungshilfe-Größen rollen die Knöpfe mit, statt den halben Bildschirm zu füllen.
    private var scrollsButtons: Bool { guide != nil && dynamicTypeSize.isAccessibilitySize }

    @ViewBuilder private var page: some View {
        if let guide {
            guidePage(guide)
        } else {
            corePage
        }
    }

    private func guidePage(_ guide: ConsentGuide) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack(alignment: .bottom, spacing: 12) {
                    Text(L("consent.title"))
                        .font(theme.heading(.title))
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityAddTraits(.isHeader)
                    if let picture = guide.picture, !dynamicTypeSize.isAccessibilitySize {
                        picture
                            .frame(width: 104, height: 104)
                            .accessibilityHidden(true)
                    }
                }
                VStack(alignment: .leading, spacing: 18) {
                    ForEach(Array(guide.points.enumerated()), id: \.offset) { _, point in
                        guidePoint(point)
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                    Divider()
                    Button {
                        Haptics.tick()
                        showsDetails.toggle()
                    } label: {
                        HStack(spacing: 12) {
                            Text(guide.detailsTitle)
                                .font(theme.font(.body, weight: .semibold))
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: showsDetails ? "chevron.up" : "chevron.down")
                                .font(theme.text(.footnote, weight: .bold))
                                .accessibilityHidden(true)
                        }
                        .foregroundStyle(theme.accentInk ?? theme.accent)
                        .frame(minHeight: 52)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityValue(L(showsDetails ? "consent.details.open" : "consent.details.closed"))
                    if showsDetails {
                        ConsentDetails(sections: guide.sections)
                            .padding(.bottom, 12)
                        links
                    }
                }
                if let note {
                    Text(note)
                        .font(theme.font(.footnote))
                        .foregroundStyle(Color.readableSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if scrollsButtons { buttonStack }
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .padding(.bottom, 20)
            .readableWidth()
        }
        .defaultScrollAnchor(PaywallView.shotAnchor(UserDefaults.standard.string(forKey: "shotConsentScroll")))
    }

    private func guidePoint(_ point: ConsentGuide.Point) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: point.symbol)
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(theme.accent)
                .frame(width: 28, height: 26)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                Text(point.title)
                    .font(theme.font(.headline, weight: .semibold))
                Text(point.detail)
                    .font(theme.font(.subheadline))
                    .foregroundStyle(Color.readableSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    var body: some View {
        page
        // Die Zeile mit dem Kreuz bleibt frei: Gerollter Text endet darunter, statt hinter Kreuz und Uhr zu stehen.
        .padding(.top, 52)
        .safeAreaInset(edge: .bottom) { if !scrollsButtons { buttons } }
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

    private var corePage: some View {
        ScrollView {
            VStack(alignment: centered ? .center : .leading, spacing: 22) {
                header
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
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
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
        VStack(alignment: .leading, spacing: guide == nil ? 10 : 0) {
            Button { openURL(privacy) } label: {
                Label(L("consent.privacyOf", appName), systemImage: "doc.text")
                    .frame(minHeight: guide == nil ? nil : 44)
            }
            Button { openURL(service.privacy) } label: {
                Label(L("consent.privacyOf", service.name), systemImage: "arrow.up.right.square")
                    .frame(minHeight: guide == nil ? nil : 44)
            }
        }
        .font(theme.font(.footnote, weight: .medium))
        .tint(theme.accent)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var buttons: some View {
        buttonStack
        .padding(.horizontal, 22)
        .padding(.top, 12)
        .padding(.bottom, 8)
        // Undurchsichtig wie die Kaufleiste: der Hinweis darauf liegt nie über durchscheinendem Inhalt.
        .background(guide == nil ? Color(uiColor: .systemBackground) : (theme.page ?? Color(uiColor: .systemBackground)))
        .overlay(alignment: .top) { Divider() }
    }

    private var buttonStack: some View {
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
    }
}
