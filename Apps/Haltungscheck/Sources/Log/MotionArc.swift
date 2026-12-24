import SwiftUI
import PhotoCore

/// Rechnung hinter dem Markenzeichen „Bewegungsbogen“. Nur aus dem, was eingetragen ist: Die Höhe zeigt die geschafften
/// Wiederholungen gegenüber dem Ziel, die Dicke das Gewicht gegenüber dem schwersten Satz der Übung.
enum MotionArc {
    /// Niedrigster Bogen, damit die Uhr darunter immer Platz hat.
    static let lowest = 0.66

    static func height(reps: Int?, target: Int?) -> Double {
        guard let reps, reps > 0 else { return 1 }
        guard let target, target > 0 else { return 1 }
        return lowest + (1 - lowest) * min(Double(reps) / Double(target), 1)
    }

    /// Strichdicke 2 bis 7 pt: halbes Höchstgewicht oder weniger = dünn, Höchstgewicht = dick. Ohne Gewicht 3 pt.
    static func lineWidth(kg: Double?, heaviest: Double) -> Double {
        guard let kg, kg > 0, heaviest > 0 else { return 3 }
        let share = min(max((kg / heaviest - 0.5) / 0.5, 0), 1)
        return 2 + 5 * share
    }

    /// Wie weit die Pause ist: 0 beim Start, 1 am Ende.
    static func progress(end: Date, total: Int, now: Date) -> Double {
        guard total > 0 else { return 1 }
        return min(max(1 - end.timeIntervalSince(now) / Double(total), 0), 1)
    }
}

/// Der Bewegungsbogen im laufenden Training. Fertige Sätze liegen als feine graue Bögen dahinter, der aktuelle Satz ist
/// der Bogen im Akzent. In der Pause zeichnet er sich von links nach rechts neu: Ist er geschlossen, geht es weiter.
struct MotionArcBoard: View {
    @Environment(WorkoutSession.self) private var session
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Erledigte Sätze der Übung (die letzten sechs werden gezeichnet).
    let done: [LoggedSet]
    /// Aktueller Satz mit eingetragenen oder übernommenen Werten, `nil` wenn alle erledigt sind.
    let current: LoggedSet?
    let target: Int?
    /// Zeile in der Mitte, wenn keine Pause läuft („Satz 2 von 4“).
    let title: String
    /// Kleine Zeile darunter („Letztes Mal 67,5 kg × 8“).
    let detail: String

    @ScaledMetric(relativeTo: .largeTitle) private var boardHeight: CGFloat = 148

    var body: some View {
        Group {
            if let end = session.restEnd {
                TimelineView(.periodic(from: .now, by: reduceMotion ? 1 : 0.1)) { context in
                    board(progress: MotionArc.progress(end: end, total: session.restTotal, now: context.date),
                          left: session.restRemaining(at: context.date) ?? 0)
                }
            } else {
                board(progress: 1, left: nil)
            }
        }
        .frame(height: boardHeight)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(.updatesFrequently)
    }

    private var accessibilityText: String {
        if let left = session.restRemaining() { return T("rest.title") + ", " + LogMath.clock(TimeInterval(left)) }
        return detail.isEmpty ? title : title + ", " + detail
    }

    private var heaviest: Double {
        max(done.compactMap(\.kg).max() ?? 0, current?.kg ?? 0)
    }

    private func board(progress: Double, left: Int?) -> some View {
        ZStack(alignment: .bottom) {
            Canvas { context, size in
                draw(context, size: size, progress: progress, resting: left != nil)
            }
            VStack(spacing: 2) {
                if let left {
                    Text(LogMath.clock(TimeInterval(left)))
                        .font(Brand.big(46))
                        .monospacedDigit()
                        .foregroundStyle(Brand.ink)
                    Text(T("rest.title"))
                        .font(Brand.font(.subheadline))
                        .foregroundStyle(.secondary)
                } else {
                    Text(title)
                        .font(Brand.font(.title3, weight: .medium))
                        .monospacedDigit()
                        .foregroundStyle(Brand.ink)
                    if !detail.isEmpty {
                        Text(detail)
                            .font(Brand.font(.subheadline))
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 64)
            .padding(.bottom, 14)
        }
    }

    private func draw(_ context: GraphicsContext, size: CGSize, progress: Double, resting: Bool) {
        let rect = CGRect(origin: .zero, size: size)
        for set in done.suffix(6) {
            let arc = MotionArcShape(height: MotionArc.height(reps: set.reps, target: target)).path(in: rect)
            context.stroke(arc, with: .color(Brand.oldArc), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
        }
        // In der Pause gehört der Bogen zum nächsten Satz; nach dem letzten Satz zum gerade erledigten.
        guard let set = current ?? (resting ? done.last : nil) else { return }
        let arc = MotionArcShape(height: MotionArc.height(reps: set.reps, target: target)).path(in: rect)
        let width = CGFloat(MotionArc.lineWidth(kg: set.kg, heaviest: heaviest))
        let style = StrokeStyle(lineWidth: width, lineCap: .round)
        guard progress < 1 else {
            context.stroke(arc, with: .color(Brand.accent), style: style)
            return
        }
        context.stroke(arc, with: .color(Brand.oldArc.opacity(0.55)), style: style)
        guard progress > 0.001 else { return }
        let drawn = arc.trimmedPath(from: 0, to: progress)
        context.stroke(drawn, with: .color(Brand.accent), style: style)
        if let head = drawn.currentPoint {
            let r = width / 2 + 3
            context.fill(Path(ellipseIn: CGRect(x: head.x - r, y: head.y - r, width: 2 * r, height: 2 * r)), with: .color(Brand.accent))
        }
    }
}

/// Knöpfe der Pause als ruhige Textzeile: 15 Sekunden weniger, 15 Sekunden mehr, Pause beenden.
struct RestActions: View {
    @Environment(WorkoutSession.self) private var session

    var body: some View {
        AdaptiveStack(spacing: 0) {
            action("−15 s", label: T("rest.minus")) { session.adjustRest(by: -15) }
            action("+15 s", label: T("rest.plus")) { session.adjustRest(by: 15) }
            action(T("rest.skip"), label: T("rest.skip")) { session.stopRest() }
        }
    }

    private func action(_ title: String, label: String, run: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            run()
        } label: {
            Text(title)
                .font(Brand.font(.body, weight: .medium))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(Brand.accentText)
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Eigenes Bild von Setfolio auf Begrüßung und Bezahlseite: Sätze als Bögen, der nächste im Akzent.
struct ArcHero: View {
    var width: CGFloat = 220

    var body: some View {
        ZStack(alignment: .bottom) {
            MotionArcShape(height: 1).stroke(Brand.oldArc, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            MotionArcShape(height: 0.86).stroke(Brand.oldArc, style: StrokeStyle(lineWidth: 2, lineCap: .round))
            MotionArcShape(height: 0.7).stroke(Brand.accent, style: StrokeStyle(lineWidth: 6, lineCap: .round))
        }
        .frame(width: width, height: width * 0.42)
        .accessibilityHidden(true)
    }
}

/// Bögen eines Trainings im Verlauf: je erledigtem Satz einer, Höhe = Wiederholungen, Dicke = Gewicht.
struct SetArcs: View {
    let sets: [LoggedSet]
    var maxCount = 6

    var body: some View {
        Canvas { context, size in
            let shown = Array(sets.prefix(maxCount))
            guard !shown.isEmpty else { return }
            let top = shown.compactMap(\.reps).max() ?? 0
            let heaviest = shown.compactMap(\.kg).max() ?? 0
            let gap: CGFloat = 4
            let width = min(56, (size.width - gap * CGFloat(shown.count - 1)) / CGFloat(shown.count))
            for (index, set) in shown.enumerated() {
                let rect = CGRect(x: CGFloat(index) * (width + gap), y: 0, width: width, height: size.height)
                let height = top > 0 ? 0.35 + 0.65 * Double(set.reps ?? 0) / Double(top) : 0.35
                let line = CGFloat(MotionArc.lineWidth(kg: set.kg, heaviest: heaviest)) * 0.55
                context.stroke(MotionArcShape(height: height).path(in: rect), with: .color(Brand.ink),
                               style: StrokeStyle(lineWidth: line, lineCap: .round))
            }
        }
        .accessibilityHidden(true)
    }
}
