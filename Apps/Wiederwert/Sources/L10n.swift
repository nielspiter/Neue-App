import Foundation

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    // WW-0204: Name des Bereichs („Stapel“) aus `AreaName`.
    AreaName.apply(NSLocalizedString(key, comment: ""))
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: AreaName.apply(NSLocalizedString(key, comment: "")), locale: Locale.current, arguments: args)
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1))) }
}
