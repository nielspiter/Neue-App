import SwiftUI

// Große und kleine Zeichen: Jedes sagt etwas über die Prüfung aus, keines ist Schmuck und keines heißt „sicher“.
// Fläche = enthält, Krümel = Spuren. Als Umriss, nie in Beere: Lupe = danach gesucht, Stück mit abgebrochener Ecke = nachfragen,
// durchgebrochenes Stück mit Schraffur = nicht gelesen.

/// Welches Zeichen zu einer Prüfung gehört. Ein Treffer geht immer vor.
enum ProductSign: Equatable {
    case contains(traces: Bool)
    case traces, searched, ask, unread

    /// `nil`, solange nichts ausgewählt ist: Dann gibt es kein Urteil.
    init?(page: ReportPage, verdict: Verdict) {
        if page == .noProfile { return nil }
        if !verdict.contains.isEmpty {
            self = .contains(traces: !verdict.traces.isEmpty)
        } else if !verdict.traces.isEmpty {
            self = .traces
        } else if page == .nothingFound {
            self = .searched
        } else if verdict.kind == .label && verdict.readable != .full {
            self = .unread
        } else {
            self = .ask
        }
    }
}

/// Kleines Zeichen vor einer Zeile. Der Text daneben sagt dasselbe in Worten, VoiceOver überspringt das Zeichen.
struct ProductSignView: View {
    let sign: ProductSign
    private let side: CGFloat = 34

    var body: some View {
        drawing
            .frame(width: side, height: side, alignment: .top)
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var drawing: some View {
        switch sign {
        case .contains(let traces):
            VStack(spacing: 0) {
                Palette.berry.frame(height: traces ? 16 : 27)
                CrumbleEdge(recipe: Crumbs.Recipe(fall: traces ? 15 : 5, seed: 4, cell: traces ? 5 : 4, keep: 0.7, drop: 2, clampsSides: true))
            }
        case .traces:
            CrumbleEdge(recipe: Crumbs.Recipe(fall: 30, seed: 4, cell: 5, keep: 0.8, drop: 3, loose: 0.25, clampsSides: true))
        case .searched:
            Lens(side: side, ring: 2, handle: 3.5)
        case .ask:
            outline(.chipped)
        case .unread:
            MissingLines(height: 8, lineWidth: 1.5, step: 5, spacing: 4)
        }
    }

    private func outline(_ piece: Fragment.Piece) -> some View {
        Fragment(piece: piece, unit: 0.42).stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineJoin: .round)).padding(1)
    }
}

/// Wie Spuren bei dieser Stärke zählen: Die Fläche wird immer gemieden, Krümel in Beere zählen mit, graue sind nur ein Hinweis.
struct SeveritySign: View {
    let tracesCount: Bool
    var width: CGFloat = 72

    private var fall: CGFloat { width * 0.62 }
    private var cell: CGFloat { max(4.5, width * 0.12) }

    var body: some View {
        VStack(spacing: 0) {
            Palette.berry.frame(height: width * 0.5)
            if tracesCount {
                CrumbleEdge(recipe: Crumbs.Recipe(fall: fall, seed: 9, cell: cell, keep: 0.75, drop: 6, clampsSides: true))
            } else {
                CrumbleEdge(recipe: Crumbs.Recipe(fall: fall, seed: 9, cell: cell, keep: 0.75, drop: 6, loose: 0.3, clampsSides: true),
                            color: Palette.soft.opacity(0.55))
            }
        }
        .frame(width: width)
        .accessibilityHidden(true)
    }
}

/// Lupe: „Danach wurde gesucht.“
struct Lens: View {
    let side: CGFloat
    let ring: CGFloat
    let handle: CGFloat

    /// Durchmesser des Glases im Verhältnis zur Seite.
    static let glass: CGFloat = 0.86

    var body: some View {
        ZStack(alignment: .topLeading) {
            Circle().strokeBorder(Palette.ink, lineWidth: ring).frame(width: side * Self.glass, height: side * Self.glass)
            Path { path in
                path.move(to: CGPoint(x: side * 0.75, y: side * 0.75))
                path.addLine(to: CGPoint(x: side * 0.96, y: side * 0.96))
            }
            .stroke(Palette.ink, style: StrokeStyle(lineWidth: handle, lineCap: .round))
        }
        .frame(width: side, height: side, alignment: .topLeading)
        .accessibilityHidden(true)
    }
}

/// Umriss eines Bruchstücks der Fläche. Leer und schwarz gezeichnet: Hier steht kein Treffer.
struct Fragment: Shape {
    enum Piece {
        /// Eine Ecke ist abgebrochen und liegt daneben: „Hier fehlt eine Auskunft, danach fragen.“
        case chipped
        /// Obere und untere Hälfte eines durchgebrochenen Stücks: „Hier fehlt etwas von der Liste.“
        case upper, lower
    }

    let piece: Piece
    /// 1 = groß; kleiner für die Zeichen vor einer Zeile.
    var unit: CGFloat = 1

    /// So viel Platz braucht die abgebrochene Ecke am unteren Rand.
    static let chipHeight: CGFloat = 44
    /// Die Bruchlinie reicht höchstens so weit in jede Hälfte.
    static let crackDepth: CGFloat = 20

    /// Bruchlinie von links nach rechts: Anteil der Breite und Höhe unter der Oberkante. Beide Hälften teilen sie sich.
    private static let crack: [(x: CGFloat, y: CGFloat)] = [
        (0, 6), (0.14, 15), (0.27, 4), (0.45, 17), (0.58, 7), (0.76, 19), (0.88, 8), (1, 13)
    ]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        switch piece {
        case .chipped:
            add(chipped(rect), to: &path)
            add(chip(rect), to: &path)
        case .upper:
            let line = crackLine(rect, top: rect.maxY - Self.crackDepth * unit)
            let top = [CGPoint(x: rect.minX, y: rect.minY + 5 * unit), CGPoint(x: rect.minX + rect.width * 0.6, y: rect.minY),
                       CGPoint(x: rect.maxX, y: rect.minY + 7 * unit)]
            add(top + line.reversed(), to: &path)
        case .lower:
            let line = crackLine(rect, top: rect.minY)
            let bottom = [CGPoint(x: rect.maxX, y: rect.maxY - 6 * unit), CGPoint(x: rect.minX + rect.width * 0.4, y: rect.maxY),
                          CGPoint(x: rect.minX, y: rect.maxY - 4 * unit)]
            add(line + bottom, to: &path)
        }
        return path
    }

    private func add(_ points: [CGPoint], to path: inout Path) {
        path.addLines(points)
        path.closeSubpath()
    }

    private func crackLine(_ rect: CGRect, top: CGFloat) -> [CGPoint] {
        Self.crack.map { CGPoint(x: rect.minX + rect.width * $0.x, y: top + $0.y * unit) }
    }

    private func chipped(_ rect: CGRect) -> [CGPoint] {
        [
            CGPoint(x: rect.minX, y: rect.minY + 5 * unit),
            CGPoint(x: rect.minX + rect.width * 0.55, y: rect.minY),
            CGPoint(x: rect.maxX, y: rect.minY + 8 * unit),
            CGPoint(x: rect.maxX - 3 * unit, y: rect.maxY - Self.chipHeight * unit),
            CGPoint(x: rect.maxX - 34 * unit, y: rect.maxY - 30 * unit),
            CGPoint(x: rect.maxX - 52 * unit, y: rect.maxY - 6 * unit),
            CGPoint(x: rect.minX + 4 * unit, y: rect.maxY - 10 * unit)
        ]
    }

    /// Die abgebrochene Ecke, ein Stück abgerückt.
    private func chip(_ rect: CGRect) -> [CGPoint] {
        [
            CGPoint(x: rect.maxX - 26 * unit, y: rect.maxY - 22 * unit),
            CGPoint(x: rect.maxX - 1 * unit, y: rect.maxY - 33 * unit),
            CGPoint(x: rect.maxX - 5 * unit, y: rect.maxY - 3 * unit),
            CGPoint(x: rect.maxX - 40 * unit, y: rect.maxY)
        ]
    }
}
