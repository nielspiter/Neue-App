import SwiftUI

/// Aussehen einer App. Jede App hat eigene Farben, Schrift und Formen,
/// damit man die gemeinsame Basis nicht erkennt.
public struct Theme: Sendable {
    public var accent: Color
    public var accentSecondary: Color
    /// Farbe für Text/Symbole auf der Akzentfarbe.
    public var onAccent: Color
    public var fontDesign: Font.Design
    public var cornerRadius: CGFloat
    /// Symbol für den Kamera-Knopf (SF Symbol).
    public var scanSymbol: String

    public init(
        accent: Color,
        accentSecondary: Color,
        onAccent: Color = .white,
        fontDesign: Font.Design = .rounded,
        cornerRadius: CGFloat = 22,
        scanSymbol: String = "camera.fill"
    ) {
        self.accent = accent
        self.accentSecondary = accentSecondary
        self.onAccent = onAccent
        self.fontDesign = fontDesign
        self.cornerRadius = cornerRadius
        self.scanSymbol = scanSymbol
    }

    public var gradient: LinearGradient {
        LinearGradient(colors: [accent, accentSecondary], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    public func font(_ style: Font.TextStyle, weight: Font.Weight = .regular) -> Font {
        .system(style, design: fontDesign, weight: weight)
    }

    public static let `default` = Theme(accent: .blue, accentSecondary: .purple)
}

private struct ThemeKey: EnvironmentKey {
    static let defaultValue = Theme.default
}

public extension EnvironmentValues {
    var theme: Theme {
        get { self[ThemeKey.self] }
        set { self[ThemeKey.self] = newValue }
    }
}

public extension Color {
    /// Farbe aus Hex-Wert, z. B. `Color(hex: 0xFF6A3D)`.
    init(hex: UInt32, opacity: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: opacity
        )
    }

    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    static let screenBackground = Color(uiColor: .systemGroupedBackground)
}
