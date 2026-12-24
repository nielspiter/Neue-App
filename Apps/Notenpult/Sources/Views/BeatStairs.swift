import SwiftUI

/// Maße der Schlag-Stufen. Ohne Ansicht, damit sie prüfbar sind.
struct BeatStairsGeometry {
    let count: Int
    let width: CGFloat
    /// Kleine Fassung für die Übe-Seite.
    var isSmall = false

    /// Höhe der Note vom Fuß bis zur Spitze des Halses.
    var noteHeight: CGFloat { isSmall ? 20 : 56 }
    var lineHeight: CGFloat { isSmall ? 3 : 4 }
    private var wanted: CGFloat { isSmall ? 20 : 44 }
    /// Viele Schläge rücken zusammen, bleiben aber eine Reihe.
    private var gap: CGFloat { count > 6 ? 5 : isSmall ? 6 : 12 }
    var lineWidth: CGFloat {
        let steps = CGFloat(max(count, 1))
        return min(wanted, max(4, (width - gap * (steps - 1)) / steps))
    }
    /// Jede Stufe 6 Punkte höher, bei vielen Schlägen flacher: Die ganze Treppe bleibt gleich hoch.
    var rise: CGFloat {
        let most: CGFloat = isSmall ? 7 : 30
        return min(isSmall ? 2 : 6, most / CGFloat(max(count - 1, 1)))
    }
    /// So hoch springt die Note über die Stufe.
    var hop: CGFloat { isSmall ? 3 : 12 }
    /// Feste Höhe, damit beim Ändern der Schläge nichts darunter wandert.
    var height: CGFloat { noteHeight + hop + lineHeight + (isSmall ? 7 : 30) }

    /// Mitte des Strichs `index`.
    func line(_ index: Int) -> CGPoint {
        let total = lineWidth * CGFloat(count) + gap * CGFloat(count - 1)
        let x = (width - total) / 2 + lineWidth / 2 + CGFloat(index) * (lineWidth + gap)
        return CGPoint(x: x, y: height - lineHeight / 2 - CGFloat(index) * rise)
    }

    /// Fuß der Note. Sie landet genau mit dem Klick: Der Sprung liegt im letzten Stück davor.
    /// `leap`: Anteil des Schlags, den der Sprung dauert; 0 = ohne Bewegung.
    func foot(_ moment: BeatMoment?, leap: Double) -> CGPoint {
        func rest(_ index: Int) -> CGPoint {
            let p = line(index)
            return CGPoint(x: p.x, y: p.y - lineHeight / 2)
        }
        guard let moment, count > 0 else { return rest(0) }
        let from = rest(min(moment.beat, count - 1))
        guard leap > 0, moment.share > 1 - leap else { return from }
        let to = rest((moment.beat + 1) % count)
        let t = CGFloat((moment.share - (1 - leap)) / leap)
        return CGPoint(x: from.x + (to.x - from.x) * t, y: from.y + (to.y - from.y) * t - hop * 4 * t * (1 - t))
    }

    /// Der Sprung dauert höchstens eine Fünftelsekunde und nie länger als der halbe Schlag.
    static func leap(bpm: Int) -> Double { min(0.5, 0.2 * Double(bpm) / 60) }
}

/// Die Note von NotaVolta springt im Takt: je Schlag eine Stufe, danach zurück auf die erste. Sie folgt dem Klick, der zu hören ist.
/// Ohne Ton steht sie auf Schlag 1; mit „Bewegung reduzieren“ wechselt sie die Stufe ohne Sprung.
struct BeatStairs: View {
    @Environment(Metronome.self) private var metronome
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var isSmall = false

    var body: some View {
        let count = metronome.beatsPerBar
        let leap = reduceMotion ? 0 : BeatStairsGeometry.leap(bpm: metronome.bpm)
        GeometryReader { geo in
            let g = BeatStairsGeometry(count: count, width: geo.size.width, isSmall: isSmall)
            ZStack(alignment: .topLeading) {
                ForEach(0..<count, id: \.self) { index in
                    Capsule().fill(index == 0 ? Stil.ink : Stil.staff)
                        .frame(width: g.lineWidth, height: g.lineHeight)
                        .position(g.line(index))
                }
                TimelineView(.animation(paused: !metronome.isRunning)) { _ in
                    note(g).position(noteCenter(g, g.foot(metronome.moment, leap: leap)))
                }
            }
        }
        .frame(height: BeatStairsGeometry(count: count, width: 300, isSmall: isSmall).height)
        .accessibilityHidden(true)
    }

    /// `NoteHead` ist vom Fuß bis zur Halsspitze 42 Punkte hoch, der Fuß liegt 7 unter der Mitte.
    private func note(_ g: BeatStairsGeometry) -> some View { NoteHead().scaleEffect(g.noteHeight / 42) }

    private func noteCenter(_ g: BeatStairsGeometry, _ foot: CGPoint) -> CGPoint {
        CGPoint(x: foot.x, y: foot.y - 7 * g.noteHeight / 42)
    }
}
