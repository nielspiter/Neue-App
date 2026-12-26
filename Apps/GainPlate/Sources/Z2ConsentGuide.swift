import SwiftUI
import PhotoCore

/// GP-0375: die eine Quelle für „Was geht zur Auswertung hinaus?“. Vier Aussagen auf einen Blick vor dem ersten Foto, alle
/// Einzelheiten gegliedert unter „Ganz genau“. Dieselben Abschnitte stehen hinter „Mehr“ an der Kamera, unter den
/// Textfeldern (`TextEntrySection`, `DecisionViews`) und im Profil unter „Datenschutz“. Inhalt nach dem Datenblatt in `APP.md`.
enum Z2ConsentGuide {
    static var serviceName: String { AIService.fromInfoPlist().name }

    static func points(service: String = serviceName) -> [ConsentGuide.Point] {
        [
            ConsentGuide.Point(symbol: "paperplane", title: T("gp375.consent.send.t", service), detail: T("gp375.consent.send.d")),
            ConsentGuide.Point(symbol: "nosign", title: T("gp375.consent.not.t"), detail: T("gp375.consent.not.d")),
            ConsentGuide.Point(symbol: "clock", title: T("gp375.consent.keep.t"), detail: T("gp375.consent.keep.d", service)),
            ConsentGuide.Point(symbol: "arrow.uturn.backward", title: T("gp375.consent.back.t"), detail: T("gp375.consent.back.d"))
        ]
    }

    static func sections(service: String = serviceName) -> [ConsentGuide.Section] {
        let sent: [String] = [T("gp375.consent.out.photo"), T("gp375.consent.out.text"), T("gp375.consent.out.open"),
                              T("gp375.consent.out.note"), T("gp375.consent.out.kind"), T("gp375.consent.out.locale"),
                              T("gp375.consent.out.ids")]
        return [
            ConsentGuide.Section(title: T("gp375.consent.out.h"), items: sent),
            ConsentGuide.Section(title: T("gp375.consent.who.h"),
                                 items: [T("gp375.consent.who.relay", service), T("gp375.consent.who.train", service)]),
            ConsentGuide.Section(title: T("gp375.consent.why.h"),
                                 items: [T("gp375.consent.why.only"), T("gp375.consent.why.diary")]),
            ConsentGuide.Section(title: T("gp375.consent.depth.h"), items: [T("gp375.consent.depth")]),
            ConsentGuide.Section(title: T("gp375.consent.off.h"), items: [T("gp375.consent.off")]),
            ConsentGuide.Section(title: T("gp375.consent.search.h"), items: [T("gp375.consent.search")])
        ]
    }

    /// Dieselben Abschnitte als ein Text (Kern-Text `consent.details.text`).
    static func plainText(service: String = serviceName) -> String {
        sections(service: service).map { ([$0.title] + $0.items).joined(separator: "\n") }.joined(separator: "\n\n")
    }

    /// Inhalt des Zustimmungs-Bildschirms, mit dem kleinen Teller neben der Überschrift.
    static func guide() -> ConsentGuide {
        let picture: AnyView? = Z2PaywallHero.example.map { example in
            AnyView(Z2PlateRing(plate: example.plate, side: 104, photos: example.photos))
        }
        return ConsentGuide(points: points(), sections: sections(), detailsTitle: T("gp375.consent.exact"), picture: picture)
    }
}

/// GP-0387: Die Zustimmungsseite zeichnet der Kern. Hier bekommt sie die dunkelblaue Schrift der App, und gerollter Text läuft unter
/// dem Schließen-Knopf weich aus, statt mitten in der Zeile abzubrechen. Nur, solange die Zustimmung fehlt.
private struct Z2ConsentLook: ViewModifier {
    let core: CoreServices
    /// Der Kern hält oben 52 pt für den Schließen-Knopf frei (`AIConsentView`).
    private static let head: CGFloat = 52
    private static let fade: CGFloat = 14

    private var isAsking: Bool { Recipe.chalkCobaltActive() && !core.hasAIConsent && !Self.skipsConsent }

    /// Bildschirmfotos, bei denen der Kern die Zustimmung überspringt.
    private static var skipsConsent: Bool {
        let defaults = UserDefaults.standard
        if defaults.bool(forKey: "shotConsent") { return false }
        return defaults.bool(forKey: "shotScan") || defaults.bool(forKey: "shotCameraPreview")
            || defaults.string(forKey: "shotCamera") == "denied"
    }

    func body(content: Content) -> some View {
        let style: SurfaceStyle = SurfaceStyle.current
        let ground: Color = style.background.color
        content
            .foregroundColor(isAsking ? style.primaryText.color : nil)
            .overlay(alignment: .top) {
                if isAsking {
                    LinearGradient(colors: [ground, ground.opacity(0)], startPoint: .top, endPoint: .bottom)
                        .frame(height: Self.fade)
                        .padding(.top, Self.head)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
            }
    }
}

extension View {
    func z2ConsentLook(_ core: CoreServices) -> some View { modifier(Z2ConsentLook(core: core)) }
}
