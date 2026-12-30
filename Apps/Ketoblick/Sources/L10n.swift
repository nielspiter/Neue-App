import Foundation
import PhotoCore

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
func T(_ key: String) -> String {
    NSLocalizedString(key, comment: "")
}

func T(_ key: String, _ args: CVarArg...) -> String {
    String(format: NSLocalizedString(key, comment: ""), locale: Locale.current, arguments: args)
}

extension Date.FormatStyle {
    /// Immer gregorianisch: Ohne Angabe stünde auf iPhones mit Region Saudi-Arabien ein islamisches Datum da.
    var gregorian: Date.FormatStyle {
        var style = self
        style.calendar = TextLanguage.calendar
        return style
    }
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(1))) }
    /// Höchstens eine Nachkommastelle: „0,4“, aber „20“. Für abgelesene und selbst eingetragene Werte.
    var fine: String { formatted(.number.precision(.fractionLength(0...1))) }
}
