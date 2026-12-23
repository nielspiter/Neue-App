import SwiftUI
import PhotoCore

// Paket WW-0035: Einnahmen und Verkaufs-Fahrplan in der nahen Fassung. Gleiche Werte wie Ergebnis und Stapel (`SurfaceStyle`),
// keine neuen Zahlen, keine neuen Berechnungen. Alles hier fragt nur `NewSurface.isOn`; ist er aus, bleibt die bisherige Oberfläche.

/// Reine Maße der beiden Ansichten, je Zustand des Schalters (testbar ohne Oberfläche).
enum PlanSurface {
    /// Abstand zwischen den Blöcken: bisher 16, neu die mittlere Stufe der Abstandsleiste.
    static func sectionSpacing(on: Bool) -> CGFloat { on ? SurfaceStyle.current.spacing.m : 16 }

    /// Abstand unter dem letzten Block: bisher 24, neu die große Stufe.
    static func bottomPadding(on: Bool) -> CGFloat { on ? SurfaceStyle.current.spacing.l : 24 }

    /// Polster in der Karte: bisher je Stelle (`legacy`), neu das einheitliche der Karte der nahen Fassung.
    static func cardPadding(on: Bool, legacy: CGFloat) -> CGFloat { on ? SurfaceStyle.current.spacing.m : legacy }

    /// Eckenradius der Auswahlzeilen: bisher 12, neu der Tastenradius der nahen Fassung.
    static func rowRadius(on: Bool) -> CGFloat { on ? SurfaceStyle.current.buttonRadius : 12 }

    /// Kennzahlen untereinander statt nebeneinander: nur in der nahen Fassung und nur bei der größten Schrift.
    static func stacksFigures(on: Bool, size: DynamicTypeSize) -> Bool { on && size.isAccessibilitySize }
}

/// Karte: bisher `Card`, in der nahen Fassung die Karte der nahen Fassung (`surfaceCard`).
struct PlanCard<Content: View>: View {
    @Environment(\.plainCards) private var plain
    let padding: CGFloat
    @ViewBuilder let content: () -> Content

    init(padding: CGFloat, @ViewBuilder content: @escaping () -> Content) {
        self.padding = padding
        self.content = content
    }

    var body: some View {
        if NewSurface.isOn, plain {
            content().frame(maxWidth: .infinity, alignment: .leading)
        } else if NewSurface.isOn {
            content()
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()
        } else {
            Card(padding: padding, content: content)
        }
    }
}

/// Hauptknopf: bisher `.primary`, in der nahen Fassung `SurfacePrimaryButtonStyle`.
private struct PlanPrimaryButton: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.buttonStyle(SurfacePrimaryButtonStyle())
        } else {
            content.buttonStyle(.primary)
        }
    }
}

/// Nebenknopf: bisher `.secondary`, in der nahen Fassung `SurfaceSecondaryButtonStyle`.
private struct PlanSecondaryButton: ViewModifier {
    @ViewBuilder
    func body(content: Content) -> some View {
        if NewSurface.isOn {
            content.buttonStyle(SurfaceSecondaryButtonStyle())
        } else {
            content.buttonStyle(.secondary)
        }
    }
}

extension View {
    func planPrimaryButton() -> some View { modifier(PlanPrimaryButton()) }
    func planSecondaryButton() -> some View { modifier(PlanSecondaryButton()) }
}
