import SwiftUI
import PhotoCore

/// Zustimmung vor der ersten Auswertung (Apple-Regel 5.1.2(i)) im Aufbau dieser App: ein Fund auf dem Brett, drei kurze Absätze, beide
/// Datenschutz-Seiten. Nennt den Empfänger beim Namen, was er bekommt, was gespeichert wird und was auf dem iPhone bleibt.
struct ZustimmungView: View {
    @Environment(CoreServices.self) private var core
    @Environment(\.openURL) private var openURL
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Zusätzlicher Satz, z. B. bei Möbeln.
    var hinweis: String?
    let onAgree: () -> Void
    let onDecline: () -> Void
    @State private var mehr = false

    private var gross: Bool { typeSize.isAccessibilitySize }
    private var dienst: String { core.config.aiService.name }

    /// Titel und kurzer Satz je Absatz.
    static func absaetze(_ dienst: String) -> [(titel: String, satz: String)] {
        [(T("core.consent.send.title", dienst), T("core.consent.send.lead")),
         (T("core.consent.store.title"), T("core.consent.store.lead", dienst)),
         (T("core.consent.local.title"), T("core.consent.local.lead"))]
    }

    /// Hinter „Mehr dazu“: alles Übrige in ganzen Sätzen.
    static var einzelheiten: String {
        [T("core.consent.send.detail"), T("core.consent.local.detail"), T("core.consent.control.detail")].joined(separator: "\n\n")
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Weißes Brett ohne Preis: Hier wird noch nichts geschätzt.
                StueckAufBrett(foto: StueckFoto(beispiel: .vase), hoehe: UIScreen.main.bounds.height < 750 ? 90 : 150)
                    .accessibilityHidden(true)
                Text(T("core.consent.title")).font(InvFont.head(28, relativeTo: .title)).foregroundStyle(Inv.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, 22).padding(.bottom, 8)
                ForEach(Array(Self.absaetze(dienst).enumerated()), id: \.offset) { index, absatz in
                    if index > 0 { Rectangle().fill(Inv.line).frame(height: 1) }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(absatz.titel).font(InvFont.text(17, weight: .semibold)).foregroundStyle(Inv.ink)
                        Text(absatz.satz).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.vertical, 10)
                    .accessibilityElement(children: .combine)
                }
                if let hinweis {
                    Text(hinweis).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 2)
                }
                verweise
                if mehr {
                    Text(Self.einzelheiten).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                }
                if gross { knoepfe.padding(.top, 16) }
            }
            .padding(.horizontal, Inv.edge)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) { Kopfzeile(onClose: onDecline) { EmptyView() } }
        .safeAreaInset(edge: .bottom, spacing: 0) { if !gross { KnopfLeiste(linie: false) { knoepfe } } }
        .background(Inv.paper.ignoresSafeArea())
    }

    /// Alle drei nebeneinander; reicht die Breite nicht, steht „Mehr dazu“ darüber, bei sehr großer Schrift alles untereinander.
    private var verweise: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { mehrKnopf; seiten }
            VStack(alignment: .leading, spacing: 0) {
                mehrKnopf
                HStack(spacing: 18) { seiten }
            }
            VStack(alignment: .leading, spacing: 0) { mehrKnopf; seiten }
        }
    }

    private var mehrKnopf: some View {
        verweis(CoreText.current("consent.details")) { withAnimation(.easeOut(duration: 0.2)) { mehr.toggle() } }
            .accessibilityValue(mehr ? T("inv.section.open") : T("inv.section.closed"))
    }

    @ViewBuilder
    private var seiten: some View {
        verweis(datenschutz(core.config.displayName)) { openURL(core.config.legal.privacy) }
        verweis(datenschutz(dienst)) { openURL(core.config.aiService.privacy) }
    }

    private func datenschutz(_ name: String) -> String { String(format: CoreText.current("consent.privacyOf"), name) }

    private func verweis(_ titel: String, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(titel).font(InvFont.text(13, relativeTo: .footnote, weight: .semibold)).foregroundStyle(Inv.stamp)
                .lineLimit(gross ? nil : 1)
                .frame(minHeight: 40).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var knoepfe: some View {
        VStack(spacing: 4) {
            Text(T("core.consent.fine")).font(InvFont.text(13, relativeTo: .footnote)).foregroundStyle(Inv.blue)
                .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 6)
            Button(T("core.consent.agree")) {
                Haptics.tap()
                onAgree()
            }
            .buttonStyle(.haupt)
            Button(action: onDecline) {
                Text(CoreText.current("consent.decline")).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                    .frame(maxWidth: .infinity, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}
