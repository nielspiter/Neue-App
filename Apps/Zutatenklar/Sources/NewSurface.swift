import Foundation

/// Schalter für die neue Oberfläche von Zutatenklar (Paket ZK-0004).
/// Ab Werk AUS: ohne Startargument sieht die App aus wie bisher. Zum Ansehen: Startargument `-newSurface YES`.
/// Den Ab-Werk-Wert kennt nur diese Datei; andere Stellen fragen `NewSurface.isOn`, nie den Schlüssel roh ab
/// (Lehre aus GainPlate: rohes Lesen ließ Stellen ab Werk falsch stehen).
enum NewSurface {
    static let defaultsKey = "newSurface"
    /// Freigabe für alle. Bis dahin nur über das Startargument.
    static let released = false
    /// Ab-Werk-Wert, wenn nichts gespeichert ist.
    static let factoryDefault = false

    static var isOn: Bool { isOn(defaults: .standard) }

    /// Ein Startargument `-newSurface YES` kommt als Text „YES“, nicht als Wahrheitswert: darum `bool(forKey:)`,
    /// das beides versteht. Nur wenn nichts gespeichert ist, gilt der Ab-Werk-Wert.
    static func isOn(defaults: UserDefaults, fallback: Bool = NewSurface.factoryDefault) -> Bool {
        released || (defaults.object(forKey: defaultsKey) == nil ? fallback : defaults.bool(forKey: defaultsKey))
    }
}
