import Foundation
import PhotoCore

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, comment: ""), locale: TextLanguage.numbers, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0)).locale(TextLanguage.numbers)) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1)).locale(TextLanguage.numbers)) }
}
