import SwiftUI

/// Schlichte Tierzeichen für die Wahl der Wildart, eigens gezeichnet (Raster 100 × 80, Blick nach rechts).
/// Jede Zeile ist ein Teil: „f“ eine gefüllte Form, „l3“ ein Strich der Breite 3, dahinter die Punkte. Marder, Dachs, Waschbär und andere
/// kleine Räuber teilen sich die Pfote, weil sie in dieser Größe nicht sicher zu unterscheiden wären.
enum GameGlyph: String, CaseIterable {
    case roe, stag, boar, mouflon, chamois, fox, paw, hare, pheasant, duck, bird

    struct Part {
        /// `nil` = gefüllte Form.
        let line: CGFloat?
        let points: [CGPoint]
    }

    static let grid = CGSize(width: 100, height: 80)
    /// Einmal gelesen, dann gemerkt.
    private static let all: [GameGlyph: [Part]] = Dictionary(uniqueKeysWithValues: allCases.map { ($0, read($0.source)) })

    var parts: [Part] { Self.all[self] ?? [] }

    private static func read(_ source: String) -> [Part] {
        source.split(separator: "\n").compactMap { row -> Part? in
            let words = row.split(separator: " ")
            guard let kind = words.first else { return nil }
            let points = words.dropFirst().compactMap { word -> CGPoint? in
                let xy = word.split(separator: ",").compactMap { Double(String($0)) }
                return xy.count == 2 ? CGPoint(x: xy[0], y: xy[1]) : nil
            }
            return Part(line: kind == "f" ? nil : Double(String(kind.dropFirst())).map { CGFloat($0) } ?? 3, points: points)
        }
    }

    private var source: String {
        switch self {
        case .roe: return """
            f 15,38 19,31 33,30 50,32 59,28 65,18 70,12 77,11 88,17 87,21 77,23 73,32 69,43 60,49 46,48 32,50 19,48
            f 18,41 32,43 29,51 26,56 27.5,63 25.5,76 21.5,76 22.5,64 20,56 17,48
            f 26,42 40,44 37,51 34,56 35.5,63 33.5,76 29.5,76 30.5,64 28,56 25,48
            f 52,45 63,45 61,52 59,62 59,76 55,76 54.5,62 53,52
            f 57.5,44 68.5,44 66.5,52 64.5,62 64.5,76 60.5,76 60,62 58.5,52
            f 74,13 67,11 60,3 68,5
            l2.6 76,12 75,5 78,0
            l2.2 75,6 71,2
            """
        case .stag: return """
            f 15,41 19,34 33,33 50,35 59,31 64,24 69,18 76,17 87,23 86,27 76,29 72,38 68,49 59,55 46,51 32,53 19,51
            f 16.6,44 31.4,46 28.4,54 25.4,59 26.9,66 24.9,76 20.1,76 21.1,67 18.6,59 15.6,51
            f 24.6,45 39.4,47 36.4,54 33.4,59 34.9,66 32.9,76 28.1,76 29.1,67 26.6,59 23.6,51
            f 50.6,48 62.4,48 60.4,55 58.4,65 58.4,76 53.6,76 53.1,65 51.6,55
            f 56.1,47 67.9,47 65.9,55 63.9,65 63.9,76 59.1,76 58.6,65 57.1,55
            l2.8 71,19 62,14 58,2
            l2.4 63,15 56,14
            l2.4 60,9 53,6
            l2.4 60,9 66,3
            l2.8 74,18 80,11 82,1
            l2.4 78,13 86,12
            l2.4 81,8 88,5
            """
        case .boar: return """
            f 10,40 14,29 28,23 45,20 58,19 68,25 78,34 92,45 92,51 82,51 72,54 60,57 40,57 20,56 11,50
            l6 20,50 18,62 20,72
            l6 29,52 29,64 28,72
            l6 56,52 56,64 55,72
            l6 65,50 66,62 65,72
            f 62,25 63,14 72,28
            l2.4 11,38 5,43 6,52
            """
        case .mouflon: return """
            f 15,41 19,34 33,33 50,35 59,31 65,21 70,15 77,14 88,20 87,24 77,26 73,35 69,46 60,52 46,51 32,53 19,51
            f 17.2,44 32.8,46 29.8,54 26.8,59 28.3,66 26.3,76 20.7,76 21.7,67 19.2,59 16.2,51
            f 25.2,45 40.8,47 37.8,54 34.8,59 36.3,66 34.3,76 28.7,76 29.7,67 27.2,59 24.2,51
            f 51.2,48 63.8,48 61.8,55 59.8,65 59.8,76 54.2,76 53.7,65 52.2,55
            f 56.7,47 69.3,47 67.3,55 65.3,65 65.3,76 59.7,76 59.2,65 57.7,55
            l5 74,15 68,5 57,5 53,15 59,22 65,19
            """
        case .chamois: return """
            f 15,41 19,34 33,33 50,35 59,31 65,21 70,15 77,14 88,20 87,24 77,26 73,35 69,46 60,52 46,51 32,53 19,51
            f 17.2,44 32.8,46 29.8,54 26.8,59 28.3,66 26.3,76 20.7,76 21.7,67 19.2,59 16.2,51
            f 25.2,45 40.8,47 37.8,54 34.8,59 36.3,66 34.3,76 28.7,76 29.7,67 27.2,59 24.2,51
            f 51.2,48 63.8,48 61.8,55 59.8,65 59.8,76 54.2,76 53.7,65 52.2,55
            f 56.7,47 69.3,47 67.3,55 65.3,65 65.3,76 59.7,76 59.2,65 57.7,55
            l2.8 77,15 77,5 73,1 69,4
            f 74,17 66,15 60,8 68,9
            """
        case .fox: return """
            f 30,40 38,35 52,36 62,33 69,26 77,25 93,34 92,37 80,39 74,46 66,52 52,51 38,52 31,48
            f 34,40 24,42 12,50 2,63 8,66 20,62 30,54 36,47
            f 31,40 43,42 40,52 37,57 38,63 36,73 32.5,73 33,63 31,55 30,48
            f 40,44 50,46 47,54 45,60 45,73 41,73 40.5,60 39,52
            f 57,46 67,46 64,56 62.5,73 59,73 58.5,58
            f 63,42 74,42 71,54 71,73 67.5,73 66.5,56
            f 68,28 68,14 77,26
            f 74,26 78,14 82,28
            """
        case .paw: return """
            f 50,38 62,44 70,56 66,66 56,65 50,62 44,65 34,66 30,56 38,44
            l12 25,37 26,41
            l12 40,20 40,26
            l12 60,20 60,26
            l12 75,37 74,41
            """
        case .hare: return """
            f 18,58 18,44 28,34 44,31 58,35 66,33 72,26 80,27 89,36 86,42 76,44 70,52 66,60 50,62 36,68 22,66
            l5 74,28 66,16 56,8
            l5 78,28 74,14 68,3
            l5 64,54 67,64 72,71
            l6 26,62 34,71 46,71
            l7 17,54 13,52
            """
        case .pheasant: return """
            f 34,44 46,37 58,34 66,26 70,17 76,14 82,17 82,23 77,30 75,42 66,52 52,55 40,51
            f 40,42 20,50 2,64 20,59 42,52
            f 80,17 91,21 80,23
            l2.6 54,53 52,64 50,73 57,74
            l2.6 60,52 61,64 60,73 67,74
            """
        case .duck: return """
            f 6,42 20,44 38,38 56,40 64,36 66,26 70,18 78,16 85,21 85,28 80,36 80,48 72,58 54,63 32,62 16,55
            f 83,20 97,26 96,30 83,29
            """
        case .bird: return """
            f 30,46 44,36 58,32 66,24 74,20 82,23 84,30 80,38 75,48 62,56 46,56 34,54
            f 40,42 22,50 6,62 10,66 30,60 46,53
            f 82,25 93,30 82,31
            l2.6 56,54 54,64 53,72 60,73
            l2.6 62,53 62,64 61,72 68,73
            """
        }
    }
}

extension Species {
    /// Zeichen der Art; „Sonstige“ hat keines.
    var glyph: GameGlyph? {
        switch self {
        case .reh: return .roe
        case .rotwild, .damwild, .sikawild: return .stag
        case .schwarzwild: return .boar
        case .muffelwild: return .mouflon
        case .gamswild: return .chamois
        case .fuchs: return .fox
        case .dachs, .waschbaer, .marderhund, .steinmarder, .iltis, .nutria: return .paw
        case .feldhase, .kaninchen: return .hare
        case .fasan, .rebhuhn: return .pheasant
        case .stockente, .wildgans: return .duck
        case .ringeltaube, .waldschnepfe: return .bird
        case .sonstige: return nil
        }
    }
}

/// Tierzeichen in der Farbe der umgebenden Schrift; ohne eigenes Zeichen drei Punkte.
struct GameIcon: View {
    let species: Species?
    var height: CGFloat = 30

    var body: some View {
        Group {
            if let glyph = species?.glyph {
                Canvas { ctx, size in
                    let scale = min(size.width / GameGlyph.grid.width, size.height / GameGlyph.grid.height)
                    let left = (size.width - GameGlyph.grid.width * scale) / 2
                    for part in glyph.parts {
                        let points = part.points.map { CGPoint(x: left + $0.x * scale, y: $0.y * scale) }
                        // Zwei Punkte sind eine Gerade, dafür gibt es keine Rundung.
                        let path = points.count > 2 ? WindArt.smooth(points, tension: 0.5, closed: part.line == nil) : Path { $0.addLines(points) }
                        if let line = part.line {
                            ctx.stroke(path, with: .foreground, style: StrokeStyle(lineWidth: line * scale, lineCap: .round, lineJoin: .round))
                        } else {
                            ctx.fill(path, with: .foreground)
                        }
                    }
                }
            } else {
                Image(systemName: "ellipsis").font(.system(size: height * 0.6, weight: .semibold))
            }
        }
        .frame(width: height * GameGlyph.grid.width / GameGlyph.grid.height, height: height)
        .accessibilityHidden(true)
    }
}
