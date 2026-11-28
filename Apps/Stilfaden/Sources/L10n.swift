import Foundation

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, comment: ""), locale: Locale.current, arguments: args)
}

extension Double {
    /// Betrag in der Währung des Geräts, z. B. "2,40 €".
    var money: String {
        formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(2)))
    }

    /// Betrag ohne Nachkommastellen, z. B. "480 €".
    var moneyWhole: String {
        formatted(.currency(code: Locale.current.currency?.identifier ?? "EUR").precision(.fractionLength(0)))
    }
}
