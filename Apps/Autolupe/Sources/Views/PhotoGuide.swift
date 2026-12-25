import SwiftUI

/// Blasse Strichzeichnung im gestrichelten Kreis: So soll das Foto dieser Station aussehen.
enum PhotoGuide: CaseIterable {
    case front, rear, corner, side, quarter, engine, interior, tires, trunk

    static let size = CGSize(width: 100, height: 64)

    /// Linien im Raster 100 × 64: M = Anfang, L = Strich, C = Bogen (zwei Stützpunkte, Ziel), Z = schließen.
    var lines: String {
        switch self {
        case .front:
            return "M 14 38 C 14 31 17 29 21 28 L 29 13 C 30 11 32 10 35 10 L 65 10 C 68 10 70 11 71 13 L 79 28 C 83 29 86 31 "
                + "86 38 L 86 50 L 14 50 Z M 24 28 L 76 28 M 30 25 L 36 14 L 64 14 L 70 25 Z M 18 34 L 30 36 L 30 40 L 18 39 "
                + "Z M 82 34 L 70 36 L 70 40 L 82 39 Z M 38 36 L 62 36 L 60 42 L 40 42 Z M 18 50 L 18 57 L 28 57 L 28 50 M "
                + "72 50 L 72 57 L 82 57 L 82 50 M 20 24 L 12 22 L 12 27 L 20 28 M 80 24 L 88 22 L 88 27 L 80 28"
        case .rear:
            return "M 14 36 C 14 30 17 28 21 27 L 28 12 C 29 10 31 9 34 9 L 66 9 C 69 9 71 10 72 12 L 79 27 C 83 28 86 30 86 "
                + "36 L 86 50 L 14 50 Z M 30 25 L 35 14 L 65 14 L 70 25 Z M 16 31 L 27 31 L 25 39 L 15 39 M 84 31 L 73 31 L "
                + "75 39 L 85 39 M 40 32 L 60 32 L 60 38 L 40 38 Z M 14 44 L 86 44 M 18 50 L 18 57 L 28 57 L 28 50 M 72 50 L "
                + "72 57 L 82 57 L 82 50"
        case .corner:
            return "M 4 14 L 40 14 C 64 15 80 20 90 29 L 94 38 L 94 48 L 72 48 M 4 48 L 24 48 M 24 48 C 25 35 34 28 48 28 C "
                + "62 28 71 35 72 48 M 78 22 L 70 26 L 84 33 L 93 35 M 14 14 L 14 48 M 34 48 C 34 40.3 40.3 34 48 34 C 55.7 "
                + "34 62 40.3 62 48 C 62 55.7 55.7 62 48 62 C 40.3 62 34 55.7 34 48 Z M 41 48 C 41 44.1 44.1 41 48 41 C 51.9 "
                + "41 55 44.1 55 48 C 55 51.9 51.9 55 48 55 C 44.1 55 41 51.9 41 48 Z"
        case .side:
            return "M 9 46 L 4 46 L 4 42 C 4 34 10 31 22 29 C 32 20 40 16 54 16 C 68 16 76 20 84 29 C 92 30 96 33 96 42 L 96 "
                + "46 L 87 46 M 69 46 L 33 46 M 28 29 L 80 29 M 54 16 L 54 46 M 36 28 C 41 22 46 20 52 20 M 57 20 C 66 20 71 "
                + "23 76 28 M 44 34 L 49 34 M 66 34 L 71 34 M 12 46 C 12 41 16 37 21 37 C 26 37 30 41 30 46 C 30 51 26 55 21 "
                + "55 C 16 55 12 51 12 46 Z M 69 46 C 69 41 73 37 78 37 C 83 37 87 41 87 46 C 87 51 83 55 78 55 C 73 55 69 "
                + "51 69 46 Z"
        case .quarter:
            return "M 96 18 L 60 12 C 48 11 36 14 24 23 L 10 27 L 6 38 L 6 48 L 24 48 M 24 48 C 25 35 34 28 48 28 C 62 28 71 "
                + "35 72 48 M 72 48 L 96 48 M 10 27 L 20 28 L 17 38 L 6 38 M 56 16 L 78 18 L 78 25 L 52 23 Z M 84 19 L 84 48 "
                + "M 34 48 C 34 40.3 40.3 34 48 34 C 55.7 34 62 40.3 62 48 C 62 55.7 55.7 62 48 62 C 40.3 62 34 55.7 34 48 Z "
                + "M 41 48 C 41 44.1 44.1 41 48 41 C 51.9 41 55 44.1 55 48 C 55 51.9 51.9 55 48 55 C 44.1 55 41 51.9 41 48 Z"
        case .engine:
            return "M 8 14 C 30 4 70 4 92 14 L 88 54 L 12 54 Z M 16 20 C 36 12 64 12 84 20 M 32 26 L 66 26 L 66 42 L 32 42 Z "
                + "M 38 26 L 38 42 M 46 26 L 46 42 M 54 26 L 54 42 M 72 28 L 82 28 L 81 40 L 72 40 Z M 18 28 L 26 28 L 26 36 "
                + "L 19 36 Z M 22 42 C 22 39 24 38 26 38 C 28 38 30 40 30 42 C 30 45 28 46 26 46 C 24 46 22 45 22 42 Z M 36 "
                + "48 L 64 48"
        case .interior:
            return "M 6 36 C 12 24 26 16 44 16 L 96 16 M 14 40 C 14 29 23 20 34 20 C 45 20 54 29 54 40 C 54 51 45 60 34 60 C "
                + "23 60 14 51 14 40 Z M 27 40 C 27 36.1 30.1 33 34 33 C 37.9 33 41 36.1 41 40 C 41 43.9 37.9 47 34 47 C "
                + "30.1 47 27 43.9 27 40 Z M 14 38 L 27 39 M 54 38 L 41 39 M 34 47 L 34 60 M 62 24 L 90 24 L 90 39 L 62 39 Z "
                + "M 66 47 L 86 47 M 70 53 L 82 53"
        case .tires:
            return "M 22 32 C 22 16.5 34.5 4 50 4 C 65.5 4 78 16.5 78 32 C 78 47.5 65.5 60 50 60 C 34.5 60 22 47.5 22 32 Z M "
                + "31 32 C 31 21.5 39.5 13 50 13 C 60.5 13 69 21.5 69 32 C 69 42.5 60.5 51 50 51 C 39.5 51 31 42.5 31 32 Z M "
                + "45 32 C 45 29.2 47.2 27 50 27 C 52.8 27 55 29.2 55 32 C 55 34.8 52.8 37 50 37 C 47.2 37 45 34.8 45 32 Z M "
                + "50 27 L 50 13 M 55 30 L 68 26 M 53 36 L 61 47 M 47 36 L 39 47 M 45 30 L 32 26"
        case .trunk:
            return "M 22 18 L 30 6 L 70 6 L 78 18 M 12 30 C 12 24 16 20 22 19 L 78 19 C 84 20 88 24 88 30 L 88 52 L 12 52 Z M "
                + "22 26 L 78 26 L 74 40 L 26 40 Z M 34 33 C 34 30 41 28 50 28 C 59 28 66 30 66 33 C 66 36 59 38 50 38 C 41 "
                + "38 34 36 34 33 Z M 12 46 L 88 46 M 14 30 L 20 30 L 20 40 L 13 40 M 86 30 L 80 30 L 80 40 L 87 40"
        }
    }
}

extension StationID {
    var guide: PhotoGuide {
        switch self {
        case .front: return .front
        case .fenderFR, .fenderFL: return .corner
        case .sideR, .sideL: return .side
        case .rearR, .rearL: return .quarter
        case .rear: return .rear
        case .engine: return .engine
        case .interior: return .interior
        case .tires: return .tires
        case .trunk: return .trunk
        }
    }

    /// Die Zeichnungen zeigen die rechte Seite; links ist alles gespiegelt.
    var isGuideMirrored: Bool { [StationID.fenderFL, .sideL, .rearL].contains(self) }

    /// Seite vom Fahrersitz aus; `nil` vorn, hinten, innen und bei den Reifen.
    var sideKey: String? {
        switch self {
        case .fenderFR, .sideR, .rearR: return "walk.side.right"
        case .fenderFL, .sideL, .rearL: return "walk.side.left"
        default: return nil
        }
    }

    /// Auf Fotos dieser Station ist der Lack zu sehen, also auch seine Farbe.
    var showsPaint: Bool { ![StationID.engine, .interior, .tires, .trunk].contains(self) }
}

struct GuideShape: Shape {
    let guide: PhotoGuide

    func path(in rect: CGRect) -> Path {
        let k = min(rect.width / PhotoGuide.size.width, rect.height / PhotoGuide.size.height)
        let left = rect.midX - PhotoGuide.size.width * k / 2
        let top = rect.midY - PhotoGuide.size.height * k / 2
        var path = Path()
        var command = Substring("")
        var numbers: [CGFloat] = []
        func point(_ index: Int) -> CGPoint { CGPoint(x: left + numbers[index] * k, y: top + numbers[index + 1] * k) }
        for token in guide.lines.split(separator: " ") {
            guard let value = Double(token) else {
                command = token
                numbers = []
                if token == "Z" { path.closeSubpath() }
                continue
            }
            numbers.append(CGFloat(value))
            if command == "M", numbers.count == 2 {
                path.move(to: point(0))
            } else if command == "L", numbers.count == 2 {
                path.addLine(to: point(0))
            } else if command == "C", numbers.count == 6 {
                path.addCurve(to: point(4), control1: point(0), control2: point(2))
            }
        }
        return path
    }
}
