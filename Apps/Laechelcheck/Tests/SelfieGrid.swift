import CoreGraphics
import Foundation
@testable import Laechelcheck

/// Gerechnetes Selfie: Kopf in der Mitte, Wand dahinter, auf Wunsch ein Blatt neben der rechten Wange im Bild und ein Fenster.
/// Der Mund ist 18 % der Bildbreite breit, wie bei einem Foto mit ausgestrecktem Arm.
struct SelfieGrid {
    typealias Colour = (Double, Double, Double)

    static let cream: Colour = (0.86, 0.80, 0.68), lightCream: Colour = (0.88, 0.85, 0.78), grey: Colour = (0.70, 0.70, 0.70)
    static let blue: Colour = (0.70, 0.79, 0.88), white: Colour = (0.90, 0.90, 0.90), dark: Colour = (0.30, 0.30, 0.32)
    static let lamp: Colour = (1.04, 0.93, 0.74), daylight: Colour = (1, 1, 1)
    static let mouth = CGRect(x: 0.41, y: 0.60, width: 0.18, height: 0.05)

    var wall: Colour = SelfieGrid.white
    var paper: Colour? = (0.94, 0.94, 0.93)
    /// Blatt von hier bis hier (Anteil der Breite).
    var sheet: ClosedRange<Double> = 0.66...0.98
    var light: Colour = SelfieGrid.daylight
    /// Ausgebranntes Fenster in dieser Spalte, über die ganze Höhe.
    var window: ClosedRange<Double>?

    var grid: ColorGrid {
        let side = 96
        var cells: [ColorGrid.Cell] = []
        for row in 0..<side {
            for column in 0..<side {
                let x = (Double(column) + 0.5) / Double(side), y = (Double(row) + 0.5) / Double(side)
                // Etwas Rauschen, immer gleich.
                let noise = Double(((row * side + column) &* 7919) % 13 - 6) * 0.001
                cells.append(cell(x: x, y: y, noise: noise))
            }
        }
        return ColorGrid(side: side, aspect: 0.75, cells: cells)
    }

    private func cell(x: Double, y: Double, noise: Double) -> ColorGrid.Cell {
        if let window, window.contains(x), !Self.isHead(x, y), y < 0.80 { return ColorGrid.Cell(red: 1, green: 1, blue: 1) }
        let colour = colour(x: x, y: y)
        func lit(_ value: Double, _ factor: Double) -> Double { min(1, max(0, value * factor + noise)) }
        return ColorGrid.Cell(red: lit(colour.0, light.0), green: lit(colour.1, light.1), blue: lit(colour.2, light.2))
    }

    private func colour(x: Double, y: Double) -> Colour {
        if Self.mouth.contains(CGPoint(x: x, y: y)) { return (0.75, 0.45, 0.45) }
        if let paper, sheet.contains(x), (0.42...0.79).contains(y) { return paper }
        if y > 0.80 { return (0.25, 0.28, 0.40) }
        if Self.isInside(x, y, centerY: 0.5, width: 0.16, height: 0.24) { return (0.80, 0.62, 0.52) }
        return Self.isHead(x, y) ? (0.20, 0.15, 0.12) : wall
    }

    /// Haare rund um das Gesicht.
    private static func isHead(_ x: Double, _ y: Double) -> Bool { isInside(x, y, centerY: 0.47, width: 0.22, height: 0.28) }

    private static func isInside(_ x: Double, _ y: Double, centerY: Double, width: Double, height: Double) -> Bool {
        let across = (x - 0.5) / width, down = (y - centerY) / height
        return across * across + down * down < 1
    }

    var cast: LightCheck.Cast? { LightCheck.measure(grid, mouth: Self.mouth)?.cast }
}

/// Misst die Stufe der mittleren Schneidezähne eines Beispielbilds: Farbe im Verhältnis zum Blatt, gegen die Farbleiste der App.
enum ToothMeter {
    static func stage(_ grid: ColorGrid, x: ClosedRange<Double>, y: ClosedRange<Double>) -> Double {
        let tooth = grid.area(x: x, y: y), paper = grid.area(x: 0.02...0.22, y: 0.4...0.6)
        let red = median(tooth.map(\.red)) / median(paper.map(\.red))
        let green = median(tooth.map(\.green)) / median(paper.map(\.green))
        let blue = median(tooth.map(\.blue)) / median(paper.map(\.blue))
        var best = 1.0, smallest = Double.infinity
        for tenth in 10...160 {
            let step = Double(tenth) / 10
            let low = ShadeScale.color(of: Int(step)), high = ShadeScale.color(of: Int(step) + 1), part = step - step.rounded(.down)
            let dRed: Double = red - low.red - (high.red - low.red) * part
            let dGreen: Double = green - low.green - (high.green - low.green) * part
            let dBlue: Double = blue - low.blue - (high.blue - low.blue) * part
            let distance = dRed * dRed + dGreen * dGreen + dBlue * dBlue
            if distance < smallest { (best, smallest) = (step, distance) }
        }
        return best
    }

    private static func median(_ values: [Double]) -> Double { values.isEmpty ? 0 : values.sorted()[values.count / 2] }
}
