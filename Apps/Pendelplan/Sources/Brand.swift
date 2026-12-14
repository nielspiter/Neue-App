import Foundation

/// Anzeigename der App. Einzige Stelle im Code (dazu `CFBundleDisplayName` in project.yml).
/// Der Name ist vorläufig und kann sich nach der Namens-Abstimmung ändern.
enum Brand {
    static let name = "Tando"
    /// Name des Abos, z. B. „Tando Plus“.
    static var plusName: String { "\(name) Plus" }
}
