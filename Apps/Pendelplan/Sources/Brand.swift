import Foundation

/// Anzeigename der App. Einzige Stelle im Code (dazu `CFBundleDisplayName` in project.yml und in den
/// InfoPlist.strings der acht Sprachen). Name aus der Abstimmung Claude + Astra (marke/NAME.md, 15.12.2026).
enum Brand {
    static let name = "Alternio"
    /// Name des Abos, z. B. „Alternio Plus“.
    static var plusName: String { "\(name) Plus" }
}
