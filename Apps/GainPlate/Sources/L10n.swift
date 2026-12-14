import Foundation

/// Übersetzter Text dieser App (Resources/<sprache>.lproj/Localizable.strings).
/// Zahlen mit „kg“, „cm“ oder „kcal“ im fertigen Text werden in die gewählte Einheit umgerechnet (`Units.localize`).
func T(_ key: String) -> String {
    // GP-0357: Sprache aus der Auswahl in der App (`AppLanguage`), sonst wie das iPhone.
    Units.localize(AppLanguage.string(key))
}

func T(_ key: String, _ args: CVarArg...) -> String {
    Units.localize(String(format: AppLanguage.string(key), locale: Locale.current, arguments: args))
}

extension Double {
    /// Ganze Zahl mit Tausenderpunkt, z. B. "2.450".
    var whole: String { formatted(.number.precision(.fractionLength(0))) }
    /// Eine Nachkommastelle, z. B. "72,5".
    var oneDecimal: String { formatted(.number.precision(.fractionLength(0...1))) }
}

/// Sichtbarer App-Name aus der Info.plist (`CFBundleDisplayName`), damit ein neuer Name nur an einer Stelle steht
/// (`tools/anzeigename.py`). Kennungen, Abo-IDs und Schlüssel behalten „gainplate“.
enum AppName {
    static var display: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String) ?? "Kalorama"
    }
}
