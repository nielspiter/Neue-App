/// WW-0204: Name des Bereichs für die UI-Rundgänge (deutsch). Die Rundgänge laufen in einem eigenen Prozess und können
/// `AreaName` der App nicht lesen; beim Umbenennen hier mit `Sources/AreaName.swift` („de“) gleich halten.
enum UIAreaName {
    /// Reiter der Menüleiste.
    static let tab = "Stapel"
    /// Knopf „<Im Bereich> ablegen“ beim Schließen des Ergebnisses.
    static let keepButton = "Im Stapel ablegen"
}
