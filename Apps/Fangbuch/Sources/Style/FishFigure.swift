import SwiftUI

/// Gezeichneter Fisch von der Seite: Maulspitze bei x = 0, Schwanzende bei x = 100, Mittellinie bei y = 0.
/// So liegt er auf dem Maßband genau wie beim echten Messen.
struct FishDrawing {
    let fins: Path
    let body: Path
    /// Kiemen, Maul, Brustflosse als feine Striche.
    let marks: Path
    /// Breite Streifen (Barsch, Zander).
    let bars: Path
    /// Barteln (Karpfen, Wels, Rutte, Stör), in der Farbe des Fischs.
    let feelers: Path
    let spots: [CGPoint]
    let eye: CGPoint
    let eyeRadius: CGFloat
    /// Höchster und tiefster Punkt der Zeichnung (y nach unten positiv).
    let top: CGFloat
    let bottom: CGFloat

    init(fins: String, body: String, marks: String, bars: String = "", feelers: String = "", spots: String = "",
         eye: CGPoint, eyeRadius: CGFloat) {
        self.fins = FishPath.path(fins)
        self.body = FishPath.path(body)
        self.marks = FishPath.path(marks)
        self.bars = FishPath.path(bars)
        self.feelers = FishPath.path(feelers)
        self.spots = FishPath.points(spots)
        self.eye = eye
        self.eyeRadius = eyeRadius
        let bounds = self.body.boundingRect.union(self.fins.boundingRect)
        let low = feelers.isEmpty ? bounds.maxY : max(bounds.maxY, self.feelers.boundingRect.maxY)
        let high = feelers.isEmpty ? bounds.minY : min(bounds.minY, self.feelers.boundingRect.minY)
        top = high
        bottom = low
    }

    /// Höhe im Verhältnis zur Länge.
    var ratio: CGFloat { (bottom - top) / 100 }
}

/// Liest die kurzen Pfade der Fischzeichnungen (Befehle M, L, C, Z mit festen Koordinaten). Reine Logik, getestet.
enum FishPath {
    static func path(_ text: String) -> Path {
        var path = Path()
        var command: Character = "M"
        var numbers: [CGFloat] = []

        func flush() {
            switch command {
            case "M":
                if numbers.count >= 2 { path.move(to: CGPoint(x: numbers[0], y: numbers[1])) }
            case "L":
                if numbers.count >= 2 { path.addLine(to: CGPoint(x: numbers[0], y: numbers[1])) }
            case "C":
                var index = 0
                while index + 5 < numbers.count {
                    path.addCurve(to: CGPoint(x: numbers[index + 4], y: numbers[index + 5]),
                                  control1: CGPoint(x: numbers[index], y: numbers[index + 1]),
                                  control2: CGPoint(x: numbers[index + 2], y: numbers[index + 3]))
                    index += 6
                }
            default:
                break
            }
            numbers = []
        }

        for token in text.split(separator: " ") {
            var rest = token
            if let first = rest.first, first.isLetter {
                flush()
                command = first
                rest = rest.dropFirst()
                if first == "Z" { path.closeSubpath() }
            }
            if let value = Double(rest) { numbers.append(CGFloat(value)) }
        }
        flush()
        return path
    }

    /// „34,-4 40,-1“ als Punkte.
    static func points(_ text: String) -> [CGPoint] {
        text.split(separator: " ").compactMap { pair -> CGPoint? in
            let parts = pair.split(separator: ",").compactMap { Double($0) }
            guard parts.count == 2 else { return nil }
            return CGPoint(x: parts[0], y: parts[1])
        }
    }
}

/// Zeichnung je Gruppe von Arten: Ein Barsch sieht nach Barsch aus, ein Aal nach Aal.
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

    /// Einmal gelesen, dann gemerkt.
    private static let cache: [FishFigure: FishDrawing] = {
        var result: [FishFigure: FishDrawing] = [:]
        for figure in FishFigure.allCases { result[figure] = figure.make() }
        return result
    }()

    var drawing: FishDrawing { Self.cache[self] ?? make() }

    private func make() -> FishDrawing {
        switch self {
        case .pike:
            return FishDrawing(
                fins: "M87 -2.2 C92 -4.6 96 -8 100 -8.6 C96 -3 96 3 100 8.6 C96 8 92 4.6 87 2.2 Z M69 -6 C72 -11.6 77 -12.8 83 -11 C81.6 -8 81.8 -5.4 83.5 -3 Z M71 5.4 C74 10.6 78 11.8 83 10 C81.8 7.4 82 5 83.5 3 Z M46 6.8 C47.5 10.6 50.5 12.2 54.5 12 C54.4 10 53.4 8.2 52 6.6 Z",
                body: "M0 0.6 C4 -1 9 -1.8 14 -3 C21 -6.6 34 -8 50 -7.8 C64 -7.6 76 -5.4 88 -2.4 C89 -0.8 89 0.8 88 2.4 C76 5.2 64 7 50 7.2 C34 7.4 21 6.2 14 4 C9 3 4 2.6 0 0.6 Z",
                marks: "M22.5 -5 C25.4 -2 25.4 2.4 22 5.4 M1.5 1 C6 1.2 10 1.4 13.5 1.6 M26 2.6 C29 5.6 32 6.4 35 5.8",
                spots: "34,-4 40,-1 46,-4.6 52,-1.4 58,-4.4 64,-1.2 70,-3.4 76,-1 37,2.4 43,3.4 49,2 55,3.4 61,2 67,2.8 73,1.6 81,-0.6",
                eye: CGPoint(x: 14.6, y: -1.6), eyeRadius: 0.95
            )
        case .perch:
            return FishDrawing(
                fins: "M87 -3 C92 -5.4 96 -10 100 -10.6 C96 -4.2 96 4.2 100 10.6 C96 10 92 5.4 87 3 Z M27 -12 C29 -18.6 32 -21 35 -20.4 C37 -20.6 39 -20.2 41 -19.4 C44 -18.6 47 -17 50 -15 C52 -14 54 -12.6 55 -11 Z M57 -10.6 C59 -16 62 -17 65 -15.6 C69 -14 72 -11 74.5 -6.6 Z M61 9.4 C63 15 66 16.4 69 15.4 C70 12 71.6 9.4 73.5 7 Z M33 12 C34.6 16.6 37.6 19 41.5 19 C42 16.4 41.6 14 40.4 12 Z",
                body: "M0 1.4 C6 -4 14 -9.4 25 -12 C38 -14 52 -12.4 64 -9 C74 -6.2 82 -4 88 -3.2 C89 -1 89 1 88 3.2 C82 4 74 6 66 8.4 C54 12 42 13.4 30 12.6 C17 11.4 7 7.4 0 1.4 Z",
                marks: "M22 -9 C27 -4.4 27 3 22.4 9 M1 2 C4 3.6 7 3.8 9 3.4 M26 3 C30 1.6 35 2.6 38 6 C34 8 29 7.4 26 3",
                bars: "M34 -12.4 C35.4 -8 35.2 -2 34 3.4 M43 -12.6 C44.4 -8 44.2 -1 43 4 M52 -11.6 C53.2 -7 53 -1 52 3.6 M61 -9.4 C62 -5.6 62 -1 61 3 M70 -6.8 C70.8 -4 70.8 0 70 2.4 M78 -4.6 C78.6 -2.4 78.6 0 78 1.6",
                eye: CGPoint(x: 11.5, y: -3), eyeRadius: 1.7
            )
        case .zander:
            return FishDrawing(
                fins: "M88 -2.6 C93 -5 96.6 -8.6 100 -9.2 C96.2 -3.6 96.2 3.6 100 9.2 C96.6 8.6 93 5 88 2.6 Z M30 -8.2 C31.5 -14 34 -16 37 -15.6 C42 -15.4 47 -13.6 52 -10 L53.5 -7.8 Z M56 -7.6 C57.6 -13 60.6 -14.6 64 -13.6 C69 -12 74 -9 78 -5 Z M62 6.8 C63.6 11.6 66.4 13 70 12 C70.8 9.4 72 7.4 74 5.4 Z M33 8.4 C34.6 12.6 37.6 14.4 41 14 C41.2 12 40.6 10 39.4 8.2 Z",
                body: "M0 1 C7 -2.6 15 -5.8 25 -7.6 C38 -9.4 52 -8.6 64 -6.8 C75 -5 83 -3.4 89 -2.8 C90 -0.8 90 0.8 89 2.8 C83 3.4 75 4.8 66 6.4 C54 8.4 40 9 28 8 C17 6.8 7 4.6 0 1 Z",
                marks: "M22.5 -5.6 C26 -2 26 3 22.5 6.2 M1 1.6 C6 3 10 3 13 2.6 M27 2 C31 1.2 35 2.4 37.6 5 C33.6 6.4 29.6 5.6 27 2",
                bars: "M36 -8.4 C37 -6 37 -3 36 -0.6 M45 -8.4 C46 -6 46 -3 45 -0.6 M54 -7.6 C55 -5.4 55 -3 54 -0.6 M63 -6.4 C63.8 -4.6 63.8 -2.6 63 -0.6 M72 -5 C72.6 -3.6 72.6 -2 72 -0.6",
                eye: CGPoint(x: 11.4, y: -1.8), eyeRadius: 1.3
            )
        case .trout:
            return FishDrawing(
                fins: "M88 -3.6 C93 -6.4 96.4 -9.6 100 -10.2 C98.4 -4.4 98.4 4.4 100 10.2 C96.4 9.6 93 6.4 88 3.6 Z M42 -10.8 C44.6 -16.4 48 -17.6 51.6 -16.2 C54.6 -14.4 56.4 -12.2 58 -9.6 Z M74 -6.4 C75.4 -9.4 77.6 -10.4 79.6 -9.6 C79.4 -8 79 -6.6 78.6 -5.4 Z M66 7.8 C67.6 12.6 70.6 14.2 74.4 13.4 C74.8 10.8 75.6 8.4 77 6 Z M47 10.4 C48.6 14.2 51.4 15.8 55 15.4 C55 13.2 54.2 11.4 53 9.8 Z",
                body: "M0 0.8 C5 -4 12 -7.4 21 -9.4 C34 -11.8 48 -11.4 61 -9 C73 -6.8 82 -4.6 89 -3.8 C90 -1.2 90 1.2 89 3.8 C82 4.6 74 6.4 66 8.2 C53 10.8 38 11.4 26 10.2 C15 8.8 6 5.4 0 0.8 Z",
                marks: "M19.4 -7 C23.4 -3 23.4 3.6 19.4 7.8 M1 1.4 C5 3.2 9 3.6 12.4 3 M23 3.6 C27 3 31 4.6 33.4 7.6 C29.4 8.6 25.6 7.4 23 3.6",
                spots: "28,-6 33,-3 38,-7.6 43,-4 48,-7.6 53,-3.6 58,-6.4 63,-3 68,-5.6 73,-2.4 80,-2.8 30,0.6 40,0 50,0.6 60,0.4 70,1 35,-9.6 25,-1.6",
                eye: CGPoint(x: 9.6, y: -2.8), eyeRadius: 1.3
            )
        case .carp:
            return FishDrawing(
                fins: "M87 -4 C92 -7.4 96 -11.4 100 -12 C95.6 -4.6 95.6 4.6 100 12 C96 11.4 92 7.4 87 4 Z M35 -15.4 C37.4 -22.6 40 -24 43 -22 C46 -19.6 50 -18.4 56 -17.6 C62 -16.8 67 -14.6 70 -10.2 Z M66 10.2 C67.4 16 70 17.4 73.4 16 C73.6 12.8 74.4 10 76 7.4 Z M38 15 C39.6 19.4 42.8 21.4 47 21 C47 18.6 46.2 16.4 45 14.6 Z",
                body: "M0 2.4 C5 -4 12 -10 22 -13.8 C34 -17.4 48 -16.6 60 -13 C72 -9.4 81 -5.8 88 -4.2 C89 -1.4 89 1.4 88 4.2 C81 5.8 73 8.4 64 11.4 C52 15.2 38 16.6 27 15.2 C15 13.4 5 8.6 0 2.4 Z",
                marks: "M21 -9.8 C26 -4.6 26 4.6 21 10.6 M1 3.2 C3.4 5 5.6 5.4 7.6 4.8 M25 5 C29.6 4.4 33.6 6.4 36 10 C31.6 11.2 27.6 9.8 25 5",
                feelers: "M4.6 5 C4.4 7 5 8.6 6.4 9.8",
                eye: CGPoint(x: 10.8, y: -2.2), eyeRadius: 1.5
            )
        case .bream:
            return FishDrawing(
                fins: "M87 -3.6 C92 -7.6 96 -12.6 100 -13.4 C94.4 -5 94.8 6 100 15 C95.6 13.6 91.6 8 87 3.6 Z M43 -19.6 C45 -29 47.4 -31.4 50.4 -29.6 C53 -24.6 56 -20 60 -15.4 Z M53 16.8 C54.6 22.6 57 24 59.6 21 C64 16 71 11.6 80 7.2 L82 4.2 Z M37 19.2 C38.6 23.4 41.4 25.4 45 25 C45 22.6 44.4 20.4 43.2 18.6 Z",
                body: "M0 2 C4 -3 9 -8 15 -12 C24 -18.6 35 -21.6 46 -19.6 C59 -17 71 -9.6 80 -5.6 C83 -4.4 86 -3.8 88 -3.6 C89 -1.2 89 1.2 88 3.6 C80 5 70 10.4 60 15 C50 19.4 38 20.4 28 17.6 C15 14 5 8 0 2 Z",
                marks: "M19.6 -9.4 C24.4 -4.4 24.4 4.8 19.6 10.4 M1 2.8 C3 4.2 5 4.4 6.6 3.8 M23.6 5.4 C28 4.6 32 6.6 34.4 10.4 C30 11.6 26 10 23.6 5.4",
                eye: CGPoint(x: 9.6, y: -2.6), eyeRadius: 1.7
            )
        case .roach:
            return FishDrawing(
                fins: "M87 -3.2 C92 -6.6 96 -10.6 100 -11.2 C95.4 -4.4 95.4 4.4 100 11.2 C96 10.6 92 6.6 87 3.2 Z M43 -12.6 C45 -20 47.6 -22 51 -20.4 C54 -17.4 56 -14.2 57.6 -10.8 Z M63 9.2 C64.6 14.6 67.4 16.2 71 14.8 C72 12 73.4 9.4 75.4 6.8 Z M42 12.4 C43.6 16.6 46.4 18.4 50 18 C50 15.8 49.2 13.8 48 12 Z",
                body: "M0 1.4 C5 -3.6 12 -8.4 21 -11 C33 -14 46 -13.8 58 -10.8 C70 -7.8 80 -4.4 88 -3.4 C89 -1.2 89 1.2 88 3.4 C80 4.4 72 6.8 63 9.6 C51 13 38 13.8 27 12.4 C15 10.8 5 6.8 0 1.4 Z",
                marks: "M20 -8 C24.6 -3.6 24.6 4 20 9 M1 2 C3.6 3.6 6 3.8 8 3.2 M24 4 C28 3.4 32 5 34.4 8.4 C30.4 9.4 26.4 8 24 4",
                eye: CGPoint(x: 10, y: -2.2), eyeRadius: 1.6
            )
        case .eel:
            return FishDrawing(
                fins: "M26 -3 C34 -5.4 50 -5.6 66 -5 C80 -4.6 93 -3.6 100 0 C93 3.6 80 5 66 5 C58 5 50 4.8 44 3.4 Z",
                body: "M0 0.6 C5 -1.8 12 -3 22 -3.2 C40 -3.6 60 -3.2 76 -2.6 C86 -2.2 94 -1.2 100 0 C94 1.2 86 2.2 76 2.6 C60 3.4 40 3.8 22 3.4 C12 3.2 5 2.4 0 0.6 Z",
                marks: "M1 1 C3 1.6 5 1.6 6.6 1.4 M15.6 0.4 C18 -1 20.4 -0.8 21.8 0.8 C19.6 2 17.2 1.8 15.6 0.4",
                eye: CGPoint(x: 5.6, y: -0.9), eyeRadius: 0.6
            )
        case .burbot:
            return FishDrawing(
                fins: "M86 -2.4 C92 -5.4 97 -5 100 0 C97 5 92 5.4 86 2.4 Z M35 -6.4 C36.6 -10 39.4 -10.6 42.6 -9.4 L44.6 -6.6 Z M46.6 -6.4 C54 -9.4 70 -8.8 82 -6.4 L85 -2.6 Z M44 6.6 C54 9.4 70 8.8 82 6.4 L85 2.6 Z M20 6.6 C21 10.6 23.6 12.6 27 12.2 C27 9.8 26.2 8 25 6.6 Z",
                body: "M0 1.4 C3 -3.8 10 -6.8 20 -7.4 C34 -8 52 -6.4 68 -4.6 C76 -3.6 83 -2.8 88 -2.4 C89 -0.8 89 0.8 88 2.4 C80 3.4 68 5 56 6.4 C42 8 26 8.6 16 7.4 C8 6.2 2.4 4.4 0 1.4 Z",
                marks: "M18.4 -5 C21.6 -2 21.6 3 18.4 6 M1 2 C5 3.4 9 3.6 12 3",
                feelers: "M8 4.6 C8 7 9 9.2 10.8 10.6",
                eye: CGPoint(x: 8.4, y: -2.8), eyeRadius: 1
            )
        case .catfish:
            return FishDrawing(
                fins: "M88 -2.2 C93 -5.4 97.6 -5.4 100 -2.4 C99.4 1 99.4 3 99 5.4 C95 6.4 91 5 88 2.6 Z M29 -7.4 C30 -11.4 32 -12.6 34 -11.4 C34.6 -9.6 34.6 -8.4 34.4 -7 Z M46 7 C56 10.6 72 9.4 88 5.2 L88 2.4 Z M36 7.6 C37 11 39.4 12.4 42.4 11.8 C42.2 9.8 41.6 8.4 40.6 7.2 Z",
                body: "M0 0.4 C3 -4 10 -7.2 20 -8 C34 -8.8 52 -6.6 68 -4.6 C77 -3.4 84 -2.6 89 -2.4 C90 -0.6 90 1 89 2.6 C80 4 68 5.8 56 7.2 C42 8.8 24 9.4 14 8 C6 6.6 1.6 4 0 0.4 Z",
                marks: "M18.6 -5.4 C22.4 -2 22.4 3.6 18.6 7 M1 1.4 C5 2.8 10 3 14 2.4 M23 3.4 C27 3 30.4 4.6 32.4 7.4 C28.6 8 25 6.6 23 3.4",
                feelers: "M3.6 -2 C7 -7 13 -12 20 -13.6 M5 5 C6 8 8.6 10.4 12 11.4",
                eye: CGPoint(x: 8.6, y: -2.4), eyeRadius: 0.8
            )
        case .sturgeon:
            return FishDrawing(
                fins: "M84 -2.4 C90 -7 95 -12.6 100 -14 C97 -7 94 -2 93.4 1 C95 3.6 96 5.6 96 7.4 C92 6.6 88 4.6 84 2.2 Z M70 -4.6 C72 -9.4 75 -10.4 79 -9 L81.6 -3.4 Z M72 4 C73.6 8 76 9 79.4 8 L80.6 2.8 Z M58 5.8 C59.4 9.2 62 10.4 65 9.8 L65.4 4.8 Z",
                body: "M0 -1.4 C6 -3.6 13 -5 21 -7 C34 -8.8 50 -7.6 64 -5.4 C74 -3.8 82 -2.8 88 -2.6 C89 -1 89 0.6 88 2 C78 3 68 4.8 56 6.2 C42 7.4 28 7.4 19 5.6 C12 3.4 5 0.8 0 -1.4 Z",
                marks: "M19.4 -5 C22.8 -2 22.8 2.4 19.4 5",
                feelers: "M8.6 1.2 C8.2 3.4 8.6 5 9.6 6.2 M10.8 2 C10.6 4 11 5.6 12 6.8",
                spots: "27,-6.6 34,-7.2 41,-7 48,-6.4 55,-5.6 62,-4.6 69,-3.6 30,-0.4 38,-0.2 46,0 54,0 62,0 70,0 78,-0.2",
                eye: CGPoint(x: 11.6, y: -2), eyeRadius: 0.8
            )
        }
    }
}
