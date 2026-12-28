import SwiftUI

/// Kennung des sichtbaren Bildschirms, nur für automatische Bildschirmfotos (`-shotExpect ergebnis-pizza/de`): Die App legt sie in ihrem
/// temporären Ordner ab, sobald der Bildschirm wirklich steht. `scripts/screenshots.sh` nimmt erst dann auf und bricht ab, wenn eine andere
/// da liegt. Vorher zählte nur, ob das Bild ruhig ist; auf langsamen Macs war das schon die Startseite, bevor das Ergebnis aufging.
@MainActor
enum ShotScreen {
    nonisolated static let argument = "shotExpect"
    nonisolated static let fileName = "shot-screen"

    /// Was übereinander liegt: Seite, Vollbild darüber, Blatt darüber.
    enum Layer: Int { case page, cover, sheet }

    private static var top = Layer.page

    nonisolated static func isOn(_ defaults: UserDefaults = .standard) -> Bool { defaults.string(forKey: argument) != nil }

    /// Name und Sprache, zum Beispiel „ergebnis-pizza/fr“.
    nonisolated static func label(_ name: String, language: String = AppLanguageChoice.current) -> String { "\(name)/\(language)" }

    /// Eine Seite darunter überschreibt nie, was darüber liegt.
    static func show(_ name: String, layer: Layer, in folder: URL = FileManager.default.temporaryDirectory) {
        guard layer.rawValue >= top.rawValue else { return }
        top = layer
        try? Data(label(name).utf8).write(to: folder.appendingPathComponent(fileName), options: .atomic)
    }

    static func reset() { top = .page }

    /// Schlüssel des Beispiel-Produkts („pizza“) zu einem Namen in der App-Sprache.
    static func product(_ name: String) -> String {
        ScreenshotSupport.samples.first { DemoData.title($0.key) == name }?.key ?? "eigenes"
    }
}

private struct ShotScreenMark: ViewModifier {
    let name: String
    let layer: ShotScreen.Layer

    func body(content: Content) -> some View {
        content.task(id: name) {
            guard ShotScreen.isOn() else { return }
            // Erst nach dem Aufblenden: So lange dauert das Einblenden eines Vollbilds oder Blattes.
            try? await Task.sleep(nanoseconds: 900_000_000)
            if !Task.isCancelled { ShotScreen.show(name, layer: layer) }
        }
    }
}

extension View {
    /// Meldet diesen Bildschirm für die automatischen Bildschirmfotos. Ohne Startargument geschieht nichts.
    func shotScreen(_ name: String, layer: ShotScreen.Layer = .page) -> some View { modifier(ShotScreenMark(name: name, layer: layer)) }
}
