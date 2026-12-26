import SwiftUI

/// Maße der Taktlinie. Ohne Ansicht, damit sie prüfbar sind. Alle Striche liegen auf einer Höhe: Höhe heißt in der App nur Tempo.
struct BeatLineGeometry {
    let count: Int
    let size: CGSize
    var thickness: CGFloat = 5
    /// Zählzahlen 20, eng 15.
    var digits: CGFloat = 20
    /// Höchste Note, die gewünscht ist.
    var tallest: CGFloat = 140
    /// Was unter und über der Note mindestens frei bleibt.
    var air: CGFloat = 46
    /// `false`: Hier klickt es nie, die Note steht nur da.
    var hops = true

    private var steps: CGFloat { CGFloat(max(count, 1)) }
    private var gap: CGFloat { count <= 6 ? 10 : 6 }
    var lineWidth: CGFloat { max(2, min(110, (size.width - gap * (steps - 1)) / steps)) }
    var digitSize: CGFloat { count > 9 ? min(digits, 15) : digits }
    /// Höhe der Note vom Fuß bis zur Spitze des Halses; über schmalen Strichen kleiner.
    var noteHeight: CGFloat { max(16, min(tallest, size.height - max(air, digits + 14 + thickness / 2 + 1 + hop), lineWidth * 2.6 + 44)) }
    /// So hoch springt die Note, wenn es klickt: Auch dann bleibt sie im Rahmen, denn darüber steht Text. In flachen Zeilen weniger.
    var hop: CGFloat { hops ? min(14, size.height * 0.12) : 0 }

    /// Mitte des Strichs `index`.
    func line(_ index: Int) -> CGPoint {
        let total = lineWidth * steps + gap * (steps - 1)
        return CGPoint(x: (size.width - total) / 2 + lineWidth / 2 + CGFloat(index) * (lineWidth + gap), y: size.height - digits - 14)
    }

    /// Mitte der Zahl darunter, Grundlinie 28 unter dem Strich (bei Ziffern von 20).
    func digit(_ index: Int) -> CGPoint { CGPoint(x: line(index).x, y: line(index).y + digitSize * 0.625 + 8) }

    /// Bei vielen Schlägen stehen nur 1, 5, 9 und 13, sonst stießen die Zahlen aneinander.
    func showsDigit(_ index: Int) -> Bool {
        let room = lineWidth + gap, needed = digitSize * (count > 9 ? 1.25 : 0.75)
        return (count <= 12 && room >= needed) || index % 4 == 0
    }

    /// Fuß der Note. Sie landet genau mit dem Klick: Der Sprung liegt im letzten Stück davor.
    /// `leap`: Anteil des Schlags, den der Sprung dauert; 0 = ohne Bewegung.
    func foot(_ moment: BeatMoment?, leap: Double) -> CGPoint {
        func rest(_ index: Int) -> CGPoint { CGPoint(x: line(index).x, y: line(index).y - thickness / 2 - 1) }
        guard let moment, count > 0 else { return rest(0) }
        let from = rest(min(moment.beat, count - 1))
        guard leap > 0, moment.share > 1 - leap else { return from }
        let to = rest((moment.beat + 1) % count)
        let t = CGFloat((moment.share - (1 - leap)) / leap)
        return CGPoint(x: from.x + (to.x - from.x) * t, y: from.y - hop * 4 * t * (1 - t))
    }

    /// Der Sprung dauert höchstens eine Fünftelsekunde und nie länger als der halbe Schlag.
    static func leap(bpm: Int) -> Double { min(0.5, 0.2 * Double(bpm) / 60) }
}

/// Die Striche mit ihren Zählzahlen: Farbe hat nur der Schlag, der gerade klingt; Schlag 1 ist an seinem kräftigeren Strich zu erkennen.
private struct BeatMarks: View {
    let g: BeatLineGeometry
    let now: Int

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(0..<g.count, id: \.self) { index in
                Capsule().fill(index == now ? Stil.accent : Stil.staff)
                    .frame(width: g.lineWidth, height: index == 0 ? g.thickness * 1.5 : g.thickness)
                    .position(g.line(index))
                if g.showsDigit(index) {
                    Text(verbatim: "\(index + 1)")
                        .font(.custom(NotenpultStyle.face(index == now ? .medium : .regular), fixedSize: g.digitSize))
                        .foregroundStyle(index == now ? Stil.accent : Stil.muted)
                        .fixedSize()
                        .position(g.digit(index))
                }
            }
        }
    }
}

/// Die Taktlinie: Die Note hüpft von Strich zu Strich, genau mit dem Klick, der zu hören ist. Ohne Ton steht sie auf Schlag 1; mit
/// „Bewegung reduzieren“ wechselt sie ohne Sprung. VoiceOver übergeht sie, sie wechselt zu schnell.
struct BeatLine: View {
    @Environment(Metronome.self) private var metronome
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    var thickness: CGFloat = 5
    var digits: CGFloat = 20
    var tallest: CGFloat = 140
    var air: CGFloat = 46
    var hops = true

    var body: some View {
        let count = metronome.beatsPerBar
        let runs = metronome.isRunning
        let leap = reduceMotion ? 0 : BeatLineGeometry.leap(bpm: metronome.bpm)
        GeometryReader { geo in
            let g = BeatLineGeometry(count: count, size: geo.size, thickness: thickness, digits: digits, tallest: tallest, air: air, hops: hops)
            // Zwei getrennte Bilder statt einer angehaltenen Uhr: So steht die Note schon im ersten Augenblick auf dem richtigen Schlag,
            // auch wenn die Uhr noch nicht läuft.
            if runs {
                TimelineView(.animation) { _ in beat(g, metronome.moment, leap: leap) }
            } else {
                beat(g, nil, leap: leap)
            }
        }
        .accessibilityHidden(true)
    }

    private func beat(_ g: BeatLineGeometry, _ moment: BeatMoment?, leap: Double) -> some View {
        ZStack(alignment: .topLeading) {
            BeatMarks(g: g, now: moment?.beat ?? 0)
            NoteHead(height: g.noteHeight).position(NoteHead.center(foot: g.foot(moment, leap: leap), height: g.noteHeight))
        }
    }
}
