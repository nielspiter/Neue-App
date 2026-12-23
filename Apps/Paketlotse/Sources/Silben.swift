import SwiftUI
import UIKit

/// Trennt Wörter, die in keine Zeile passen, an einer Silbe der App-Sprache. So bleibt ein langer Name auch bei größter Schrift groß.
enum Silben {
    /// Weiches Trennzeichen: nur zu sehen, wenn die Zeile dort wirklich umbricht.
    static let weich = "\u{00AD}"

    /// Text mit weichen Trennzeichen in zu langen Wörtern, möglichst in der Mitte. `nil`, wenn ein Wort auch getrennt nicht passt
    /// oder das iPhone für die Sprache keine Silben kennt.
    static func getrennt(_ text: String, sprache: String = AppLang.current, passt: (String) -> Bool) -> String? {
        var fertig: [String] = []
        for wort in text.components(separatedBy: " ") {
            // Nach einem Bindestrich bricht die Zeile ohnehin um.
            let stuecke = wort.components(separatedBy: "-")
            var neu: [String] = []
            for (i, stueck) in stuecke.enumerated() {
                let mitStrich = i < stuecke.count - 1 ? stueck + "-" : stueck
                if passt(mitStrich) {
                    neu.append(mitStrich)
                } else if let geteilt = teile(mitStrich as NSString, stellen(mitStrich, sprache: sprache), passt) {
                    neu.append(geteilt.joined(separator: weich))
                } else {
                    return nil
                }
            }
            fertig.append(neu.joined())
        }
        return fertig.joined(separator: " ")
    }

    /// Teilt an der Silbe, die der Mitte am nächsten liegt, und jede Hälfte weiter, bis alles passt.
    /// `danach` steht hinter dem Wort in derselben Zeile: der Trennstrich, wenn noch ein Teil folgt.
    private static func teile(_ wort: NSString, _ stellen: [Int], danach: String = "", _ passt: (String) -> Bool) -> [String]? {
        guard let stelle = stellen.min(by: { abs(2 * $0 - wort.length) < abs(2 * $1 - wort.length) }) else { return nil }
        let vorn = wort.substring(to: stelle), hinten = wort.substring(from: stelle)
        let links: [String]? = passt(vorn + "-") ? [vorn] : teile(vorn as NSString, stellen.filter { $0 < stelle }, danach: "-", passt)
        let rechts: [String]? = passt(hinten + danach) ? [hinten]
            : teile(hinten as NSString, stellen.filter { $0 > stelle }.map { $0 - stelle }, danach: danach, passt)
        guard let links, let rechts else { return nil }
        return links + rechts
    }

    /// Mögliche Trennstellen aus dem Silbenverzeichnis des iPhones, mindestens drei Buchstaben auf jeder Seite.
    static func stellen(_ wort: String, sprache: String) -> [Int] {
        guard let locale = verzeichnis(sprache) else { return [] }
        let text = wort as CFString
        let laenge = CFStringGetLength(text)
        var gefunden: [Int] = []
        var grenze = laenge
        while grenze > 0 {
            let stelle = CFStringGetHyphenationLocationBeforeIndex(text, grenze, CFRangeMake(0, laenge), 0, locale, nil)
            guard stelle != kCFNotFound, stelle > 0, stelle < grenze else { break }
            if stelle >= 3, laenge - stelle >= 3 { gefunden.append(stelle) }
            grenze = stelle
        }
        return gefunden.reversed()
    }

    static func verzeichnis(_ sprache: String) -> CFLocale? {
        let mitLand = ["en": "en_US", "pt": "pt_PT"][sprache] ?? sprache + "_" + sprache.uppercased()
        for kennung in [sprache, mitLand] {
            let locale = Locale(identifier: kennung) as CFLocale
            if CFStringIsHyphenationAvailableForLocale(locale) { return locale }
        }
        return nil
    }
}

/// Titel oder Name, der nie kleiner wird, sondern sauber getrennt umbricht. VoiceOver liest ihn ohne Trennzeichen.
struct Getrennt: View {
    let text: String
    let stil: Stil
    @Environment(\.dynamicTypeSize) private var stufe

    init(_ text: String, _ stil: Stil = .titel) {
        self.text = text
        self.stil = stil
    }

    var body: some View {
        let schrift = stil.gemessen(stufe)
        let breite = Mass.textBreite
        let getrennt = Silben.getrennt(text) { wort in
            // Bis sieben Buchstaben passt ein Wort immer.
            wort.count <= 7 || (wort as NSString).size(withAttributes: schrift).width <= breite
        }
        // Ohne Silben (Sprache ohne Verzeichnis, Kunstwort) wächst der Text nur so weit, wie sein längstes Wort es zulässt.
        let hoechstens: DynamicTypeSize = getrennt == nil ? Self.grenze(text) : .accessibility5
        Text(getrennt ?? text).schrift(stil)
            .dynamicTypeSize(...hoechstens)
            .accessibilityLabel(text)
    }

    private static func grenze(_ text: String) -> DynamicTypeSize {
        let laengstes = text.split(whereSeparator: { $0 == " " || $0 == "-" }).map(\.count).max() ?? 0
        return laengstes > 16 ? .accessibility1 : laengstes > 12 ? .accessibility2 : laengstes > 10 ? .accessibility3 : .accessibility5
    }
}

extension Stil {
    /// Dieselbe Schrift wie `schrift(_:)`, zum Nachmessen. Nur für Titel und Namen.
    func gemessen(_ stufe: DynamicTypeSize) -> [NSAttributedString.Key: Any] {
        let gross = stufe.isAccessibilitySize
        let titel = self == .titel
        let vorlage = UIFont.preferredFont(forTextStyle: titel && !gross ? .largeTitle : .body,
                                           compatibleWith: UITraitCollection(preferredContentSizeCategory: stufe.kategorie))
        let kern: CGFloat = titel ? (gross ? -1.5 : -0.9) : 0
        return [.font: UIFont.systemFont(ofSize: vorlage.pointSize, weight: titel ? .semibold : .regular), .kern: kern]
    }
}

extension DynamicTypeSize {
    var kategorie: UIContentSizeCategory {
        switch self {
        case .xSmall: return .extraSmall
        case .small: return .small
        case .medium: return .medium
        case .large: return .large
        case .xLarge: return .extraLarge
        case .xxLarge: return .extraExtraLarge
        case .xxxLarge: return .extraExtraExtraLarge
        case .accessibility1: return .accessibilityMedium
        case .accessibility2: return .accessibilityLarge
        case .accessibility3: return .accessibilityExtraLarge
        case .accessibility4: return .accessibilityExtraExtraLarge
        case .accessibility5: return .accessibilityExtraExtraExtraLarge
        @unknown default: return .large
        }
    }
}
