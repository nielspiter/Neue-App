import SwiftUI

/// Gezeichneter Fisch von der Seite, Maul links. Bild und Kontur sind so beschnitten, dass die linke Kante das Maul und die rechte das
/// Schwanzende ist: Breite = Länge. So liegt er am Lineal genau wie beim echten Messen.
/// Die Konturen und Seitenverhältnisse stehen in `FishOutlines.swift`.
enum FishFigure: String, CaseIterable {
    case pike, perch, zander, trout, carp, bream, roach, eel, burbot, catfish, sturgeon

    static func of(_ species: FishSpecies) -> FishFigure {
        switch species {
        case .pike: return .pike
        case .perch, .ruffe: return .perch
        case .zander: return .zander
        case .brown_trout, .rainbow_trout, .lake_trout, .sea_trout, .brook_trout, .char, .grayling, .huchen, .salmon, .whitefish:
            return .trout
        case .carp, .crucian_carp, .prussian_carp, .tench: return .carp
        case .bream, .white_bream, .bitterling: return .bream
        case .eel: return .eel
        case .burbot, .bullhead: return .burbot
        case .catfish: return .catfish
        case .sturgeon: return .sturgeon
        case .asp, .roach, .rudd, .chub, .ide, .dace, .nase, .barbel, .vimba, .bleak, .gudgeon, .minnow, .other:
            return .roach
        }
    }

    /// Bild im Asset-Katalog.
    var assetName: String {
        switch self {
        case .pike: return "fisch-hecht"
        case .perch: return "fisch-barsch"
        case .zander: return "fisch-zander"
        case .trout: return "fisch-forelle"
        case .carp: return "fisch-karpfen"
        case .bream: return "fisch-brachse"
        case .roach: return "fisch-rotauge"
        case .eel: return "fisch-aal"
        case .burbot: return "fisch-rutte"
        case .catfish: return "fisch-wels"
        case .sturgeon: return "fisch-stoer"
        }
    }

    /// Konturpunkte (Breite 1000), einmal gelesen, dann gemerkt.
    private static let points: [FishFigure: [CGPoint]] = {
        var result: [FishFigure: [CGPoint]] = [:]
        for figure in FishFigure.allCases { result[figure] = read(figure.outlineText) }
        return result
    }()

    var outline: [CGPoint] { Self.points[self] ?? [] }

    /// Liest „x,y x,y …“; Unlesbares fällt weg (reine Logik, getestet).
    static func read(_ text: String) -> [CGPoint] {
        text.split(separator: " ").compactMap { pair in
            let numbers = pair.split(separator: ",").compactMap { Double($0) }
            guard numbers.count == 2 else { return nil }
            return CGPoint(x: numbers[0], y: numbers[1])
        }
    }
}

/// Kontur eines Fischs, füllt die Breite des Rahmens.
struct FishOutline: Shape {
    let figure: FishFigure

    func path(in rect: CGRect) -> Path {
        let points = figure.outline
        guard let first = points.first else { return Path() }
        let scale = rect.width / 1000
        func place(_ point: CGPoint) -> CGPoint { CGPoint(x: rect.minX + point.x * scale, y: rect.minY + point.y * scale) }
        var path = Path()
        path.move(to: place(first))
        for point in points.dropFirst() { path.addLine(to: place(point)) }
        path.closeSubpath()
        return path
    }
}
