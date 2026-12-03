import SwiftUI
import UIKit

/// Breite, bis zu der Text und Formulare gut lesbar bleiben (iPad, Split View). Auf dem iPhone ohne Wirkung.
public enum ReadableLayout {
    /// Lesespalte für Seiten mit Text, Fragen und Tarifen.
    public static let column: CGFloat = 700
    /// Breite der Menüleiste auf breiten Bildschirmen.
    public static let bar: CGFloat = 560

    /// Höhe des Fensters der App (nicht des Bildschirms): in Split View und Stage Manager kleiner als der Bildschirm.
    @MainActor
    public static var windowHeight: CGFloat {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        return scene?.keyWindow?.bounds.height ?? UIScreen.main.bounds.height
    }
}

public extension View {
    /// Begrenzt den Inhalt auf eine lesbare Breite und stellt ihn in die Mitte. Der Hintergrund dahinter bleibt
    /// so breit wie vorher, wenn er nach diesem Aufruf gesetzt wird.
    func readableWidth(_ width: CGFloat = ReadableLayout.column) -> some View {
        frame(maxWidth: width).frame(maxWidth: .infinity)
    }
}
