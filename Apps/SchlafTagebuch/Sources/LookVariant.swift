import Foundation

/// Zwei Gestaltungen von Startseite, Verlauf und Bezahlseite zum Vergleichen. Die bisherige ist Standard.
/// Umschalten in Testversionen unter Ich › Einstellungen, auf Bildschirmfotos mit `-lookVariant bold`.
enum LookVariant: String, CaseIterable, Identifiable {
    case classic, bold

    static let key = "lookVariant"
    /// VOR JEDER EINREICHUNG auf `false`: Auch Apples Prüfer haben den Testbeleg „sandboxReceipt“ und sähen sonst den Schalter.
    static let isOffered = true

    var id: String { rawValue }
    var title: String { self == .classic ? T("look.classic") : T("look.bold") }

    /// Entwicklung oder TestFlight. In einer Fassung aus dem App Store nie.
    static var isSwitchable: Bool {
        #if DEBUG
        let isDebug = true
        #else
        let isDebug = false
        #endif
        return isSwitchable(receipt: Bundle.main.appStoreReceiptURL?.lastPathComponent, isDebug: isDebug, isOffered: isOffered)
    }

    static func isSwitchable(receipt: String?, isDebug: Bool, isOffered: Bool) -> Bool {
        isOffered && (isDebug || receipt == "sandboxReceipt")
    }

    /// `stored` = Wert aus den Einstellungen; leer oder unbekannt = bisher.
    static func make(_ stored: String, isSwitchable: Bool) -> LookVariant {
        guard isSwitchable else { return .classic }
        return LookVariant(rawValue: stored) ?? .classic
    }

    static func make(_ stored: String) -> LookVariant { make(stored, isSwitchable: isSwitchable) }

    static var current: LookVariant { make(UserDefaults.standard.string(forKey: key) ?? "") }
}
