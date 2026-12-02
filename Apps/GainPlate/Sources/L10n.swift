import Foundation

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
/// Zahlen mit „kg“, „cm“ oder „kcal“ im fertigen Text werden in die gewählte Einheit umgerechnet (`Units.localize`).
func T(_ key: String) -> String {
    Units.localize(NSLocalizedString(key, comment: ""))
}

func T(_ key: String, _ args: CVarArg...) -> String {
    Units.localize(String(format: NSLocalizedString(key, comment: ""), locale: Locale.current, arguments: args))
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(0...1))) }
}
