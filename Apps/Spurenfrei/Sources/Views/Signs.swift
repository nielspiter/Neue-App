import SwiftUI

// Große und kleine Zeichen: Jedes sagt etwas über die Prüfung aus, keines ist Schmuck und keines heißt „sicher“.
// Fläche = enthält, Krümel = Spuren, Lupe = danach gesucht, Sprechblase = nachfragen, abgerissenes Blatt mit Schraffur = nicht gelesen.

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
            SpeechBubble(corner: 7, tail: 7).stroke(Palette.ink, style: StrokeStyle(lineWidth: 2, lineJoin: .round)).padding(1)
        case .unread:
            MissingLines(height: 8, lineWidth: 1.5, step: 5, spacing: 4)
        }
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

/// Sprechblase mit Spitze unten links: „Danach fragen.“ Die Spitze liegt innerhalb der Höhe.
struct SpeechBubble: Shape {
    let corner: CGFloat
    let tail: CGFloat

    func path(in rect: CGRect) -> Path {
        let bottom = rect.maxY - tail
        let start = rect.minX + corner
        var path = Path()
        path.move(to: CGPoint(x: start, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - corner, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + corner), control: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: bottom - corner))
        path.addQuadCurve(to: CGPoint(x: rect.maxX - corner, y: bottom), control: CGPoint(x: rect.maxX, y: bottom))
        path.addLine(to: CGPoint(x: start + tail * 1.9, y: bottom))
        path.addLine(to: CGPoint(x: start + tail * 0.6, y: rect.maxY))
        path.addLine(to: CGPoint(x: start + tail * 0.6, y: bottom))
        path.addLine(to: CGPoint(x: start, y: bottom))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: bottom - corner), control: CGPoint(x: rect.minX, y: bottom))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + corner))
        path.addQuadCurve(to: CGPoint(x: start, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}

/// Blatt mit abgerissener Unterkante: „Hier fehlt etwas.“
struct TornSheet: Shape {
    func path(in rect: CGRect) -> Path {
        var dice = Crumbs.Dice(state: 3)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.maxY - 8))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - 8))
        var x = rect.maxX - 12
        while x > rect.minX + 8 {
            path.addLine(to: CGPoint(x: x, y: rect.maxY - 14 + dice.roll() * 14))
            x -= 12 + dice.roll() * 10
        }
        path.closeSubpath()
        return path
    }
}
