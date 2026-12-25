import SwiftUI

/// Das Markenzeichen: die Straße mit dem eigenen gelben Auto. Jede Markierung zählt etwas: auf Heute eine Frage der Etappe,
/// auf Plan, Themen und Bezahlseite einen Tag bis zur Prüfung. Gefahrene Markierungen sind gelb, am Ende liegt die Ziellinie.
/// Alles wird aus `progress` gezeichnet, darum fährt beim Animieren das Auto und färbt die Markierungen hinter sich.
struct RoadView: View, Animatable {
    /// Zahl der Markierungen (Fragen oder Tage).
    let marks: Int
    /// 0 = Start, 1 = letzte Markierung, `past` = über der Ziellinie.
    var progress: Double
    let label: String
    var height: CGFloat = 150

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    static let band: CGFloat = 58
    static let past = 1.15
    private static let finish = 0.895

    var body: some View {
        Canvas { ctx, size in
            let rect = CGRect(origin: .zero, size: size)
            let shape = RoadShape()
            ctx.stroke(shape.path(in: rect, from: -0.1, to: 1.1), with: .color(Palette.asphalt),
                       style: StrokeStyle(lineWidth: Self.band))
            drawMarks(ctx, shape, rect)
            drawFinish(ctx, shape, rect)
            drawCar(ctx, shape, rect)
        }
        .frame(height: height)
        .accessibilityElement()
        .accessibilityLabel(label)
    }

    private func drawMarks(_ ctx: GraphicsContext, _ shape: RoadShape, _ rect: CGRect) {
        let count = max(1, marks)
        let start = Self.shown(0)
        let end = min(Self.shown(1), Self.dashEnd(length: rect.width))
        let step = (end - start) / Double(count)
        let width: CGFloat = count > 24 ? 4 : 5
        for i in 0..<count {
            let a = start + step * (Double(i) + 0.2)
            let b = start + step * (Double(i) + 0.8)
            let passed = Double(i) + 0.5 <= progress * Double(count)
            ctx.stroke(shape.path(in: rect, from: a, to: b), with: .color(passed ? Palette.marker : .white),
                       style: StrokeStyle(lineWidth: width, lineCap: .round))
        }
    }

    /// Schachbrett quer über die Fahrbahn.
    private func drawFinish(_ base: GraphicsContext, _ shape: RoadShape, _ rect: CGRect) {
        var ctx = base
        let p = shape.point(Self.finish, in: rect)
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: shape.angle(Self.finish, in: rect))
        let rows = 8
        let cell = Self.band / CGFloat(rows)
        for row in 0..<rows {
            for column in 0..<2 {
                let r = CGRect(x: CGFloat(column - 1) * cell, y: -Self.band / 2 + CGFloat(row) * cell, width: cell + 0.3, height: cell + 0.3)
                ctx.fill(Path(r), with: .color((row + column) % 2 == 0 ? Palette.signInk : .white))
            }
        }
    }

    private func drawCar(_ base: GraphicsContext, _ shape: RoadShape, _ rect: CGRect) {
        var ctx = base
        let t = Self.shown(progress)
        let p = shape.point(t, in: rect)
        ctx.translateBy(x: p.x, y: p.y)
        ctx.rotate(by: shape.angle(t, in: rect))
        OwnCar.draw(in: ctx)
    }

    /// Anteil des Wegs, auf dem das Auto steht: Start und Ziellinie bleiben frei.
    static func shown(_ progress: Double) -> Double { 0.1 + min(past, max(0, progress)) * 0.74 }

    /// Ein Tag je Markierung; bei sehr langen Wegen nur jeder zweite, dritte …
    static func milestoneSteps(total: Int) -> [Int] {
        guard total > 1 else { return [] }
        let step = max(1, Int((Double(total) / 45).rounded(.up)))
        return Array(stride(from: 0, through: total, by: step))
    }

    /// Weiter reichen die Markierungen nie: 40 pt vor dem Rand ist Schluss.
    static func dashEnd(length: CGFloat) -> Double { max(0, 1 - 40 / Double(max(41, length - band))) }
}

/// Das eigene Auto von oben, gelb wie in den gezeichneten Kreuzungen. Fährt nach rechts, Mitte im Nullpunkt.
enum OwnCar {
    static func draw(in ctx: GraphicsContext) {
        ctx.fill(Path(roundedRect: CGRect(x: -21, y: -11.5, width: 42, height: 23), cornerRadius: 7), with: .color(Palette.marker))
        ctx.fill(Path(roundedRect: CGRect(x: 2, y: -8.5, width: 9, height: 17), cornerRadius: 2.5), with: .color(Palette.signInk.opacity(0.85)))
        ctx.fill(Path(roundedRect: CGRect(x: -15, y: -7.5, width: 5, height: 15), cornerRadius: 2), with: .color(Palette.signInk.opacity(0.85)))
    }
}

/// Mittellinie der Straße: eine ruhige Kurve von links unten nach rechts oben.
struct RoadShape {
    func point(_ t: Double, in r: CGRect) -> CGPoint {
        let swing = max(0, (r.height - RoadView.band) / 2 - 2)
        return CGPoint(x: r.minX + CGFloat(t) * r.width, y: r.midY + swing * CGFloat(sin(t * .pi * 1.6 + 0.35)))
    }

    func angle(_ t: Double, in r: CGRect) -> Angle {
        let a = point(t - 0.005, in: r), b = point(t + 0.005, in: r)
        return .radians(Double(atan2(b.y - a.y, b.x - a.x)))
    }

    func path(in r: CGRect, from a: Double, to b: Double) -> Path {
        var p = Path()
        let steps = max(4, Int((b - a) * 60))
        p.move(to: point(a, in: r))
        for i in 1...steps { p.addLine(to: point(a + (b - a) * Double(i) / Double(steps), in: r)) }
        return p
    }
}

/// Schmaler, gerader Straßenstreifen: Fortschritt in Fragerunde und Prüfung, Fehlerpunkte im Ergebnis.
struct RoadStrip: View {
    let total: Int
    let done: Int
    /// Haltelinie nach so vielen Markierungen (Grenze der Fehlerpunkte).
    var stop: Int?

    var body: some View {
        Canvas { ctx, size in
            let y = size.height / 2
            let band = CGRect(x: 0, y: y - 8, width: size.width, height: 16)
            ctx.fill(Path(roundedRect: band, cornerRadius: 8), with: .color(Palette.asphalt))
            let count = max(1, total)
            let step = (size.width - 24) / CGFloat(count)
            for i in 0..<count {
                let x = 12 + step * CGFloat(i)
                let mark = CGRect(x: x + step * 0.2, y: y - 1.5, width: step * 0.6, height: 3)
                ctx.fill(Path(roundedRect: mark, cornerRadius: 1.5), with: .color(i < done ? Palette.marker : .white))
            }
            if let stop {
                let x = 12 + step * CGFloat(min(stop, count))
                ctx.fill(Path(CGRect(x: x - 1.5, y: 0, width: 3, height: size.height)), with: .color(Palette.ink))
            }
            let x = 12 + step * CGFloat(min(max(0, done), count))
            let dot = CGRect(x: x - 8, y: y - 8, width: 16, height: 16)
            ctx.fill(Path(ellipseIn: dot), with: .color(Palette.asphalt))
            ctx.fill(Path(ellipseIn: dot.insetBy(dx: 2, dy: 2)), with: .color(Palette.marker))
        }
        .frame(height: 28)
        .accessibilityHidden(true)
    }
}

/// Beschriftung unter der Straße: links, wo man steht, rechts das Ziel. Wächst mit der Schriftgröße mit.
struct RoadLabels: View {
    let left: String
    let right: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        layout {
            Text(left).font(AppFont.text(15)).foregroundStyle(Palette.muted)
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Text(right).font(AppFont.text(15, weight: .semibold)).foregroundStyle(Palette.ink)
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, 6)
        .accessibilityHidden(true)
    }
}

/// Die Etappe von heute als Straße: eine Markierung je Frage, das Auto steht hinter der letzten Antwort.
struct StageRoad: View {
    @Environment(LearningStore.self) private var store

    var body: some View {
        let p = store.legProgress()
        let stage = store.road().stage
        let ready = p.total == 0 || p.done >= p.total
        VStack(alignment: .leading, spacing: 0) {
            RoadView(marks: p.total == 0 ? 15 : p.total, progress: ready ? RoadView.past : Double(p.done) / Double(p.total),
                     label: T("road.stage.a11y", stage, p.done, p.total))
                .padding(.horizontal, -24)
            RoadLabels(left: p.total == 0 ? T("today.free") : T("road.of", p.done, p.total), right: T("road.stage", stage))
        }
    }
}

/// Der ganze Weg bis zur Prüfung: eine Markierung je Tag. Auf Plan, Themen und Bezahlseite.
struct ExamRoad: View {
    @Environment(LearningStore.self) private var store
    var height: CGFloat = 150

    var body: some View {
        let road = store.road()
        let goal = RoadText.goal(store)
        VStack(alignment: .leading, spacing: 0) {
            RoadView(marks: max(1, RoadView.milestoneSteps(total: road.total).count - 1), progress: road.progress,
                     label: T("road.a11y", road.stage, goal), height: height)
                .padding(.horizontal, -24)
            RoadLabels(left: T("road.stage", road.stage), right: goal)
        }
    }
}

/// Erste Seite: keine Häkchenliste, sondern gleich eine echte Etappe und eine echte Frage mit Begründung.
struct WelcomeRoad: View {
    @Environment(LearningStore.self) private var store

    var body: some View {
        let sample = store.bank.first { $0.id == "p02" }
        VStack(alignment: .leading, spacing: 0) {
            RoadView(marks: 15, progress: 0, label: T("road.stage.a11y", 1, 0, 15)).padding(.horizontal, -24)
            RoadLabels(left: T("topics.count", 15), right: T("road.stage", 1))
            if let sample, let sign = sample.sign, let answer = sample.answers.first(where: \.correct) {
                HStack(alignment: .center, spacing: 18) {
                    SignView(number: sign, size: 76)
                    Text(sample.text).font(AppFont.head(19, relativeTo: .title3)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.top, 28)
                AnswerRow(text: answer.text, chosen: true, correct: true, why: answer.why, showsNote: false).padding(.top, 14)
            }
            Text(T("q.welcome.sub") + " " + T("q.welcome.b3")).font(AppFont.small).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 20)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .multilineTextAlignment(.leading)
    }
}

/// Texte rund um Termin und Strecke, an einer Stelle, damit überall dasselbe steht.
@MainActor
enum RoadText {
    static func short(_ d: Date) -> String {
        d.formatted(.dateTime.day(.twoDigits).month(.twoDigits).locale(AppLang.locale))
    }

    /// Ziel der Straße: „31. Januar“, ungefähr „ca. 31.01.“, ohne Termin einfach „Prüfung“.
    static func goal(_ store: LearningStore) -> String {
        guard let d = store.data.examDate, store.examDay() != .past else { return T("tab.exam") }
        if store.data.examDateIsRough == true { return T("road.about", short(d)) }
        return glued(d.formatted(.dateTime.day().month(.wide).locale(AppLang.locale)))
    }

    /// Tag und Monat bleiben in einer Zeile.
    static func glued(_ s: String) -> String { s.replacingOccurrences(of: " ", with: "\u{00A0}") }

    static func caption(_ store: LearningStore) -> String {
        switch store.examDay() {
        case .none: return T("road.captionNone")
        case .past: return T("road.captionPast")
        case .today: return T("road.captionToday")
        case .ahead(let n):
            if store.data.examDateIsRough == true { return T("road.captionAbout", n) }
            return T("road.caption", n, store.data.examDate.map(short) ?? "")
        }
    }
}
