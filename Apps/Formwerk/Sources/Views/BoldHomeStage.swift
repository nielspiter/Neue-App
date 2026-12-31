import SwiftUI
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): der Oberkörper mit einer Messlinie über den Schultern und ihrer Veränderung groß
// darunter. Die Taille steht nur klein da. Gezeigt wird nichts, was die bisherige Gestaltung verschweigt.

/// Was auf der Figur und darunter steht.
struct BoldHomeReading: Equatable {
    /// Satz unter der Figur, wenn es (noch) keine Zahl gibt.
    enum Note: Equatable {
        /// `nextPhoto`: „noch unsicher“ steht schon in der Figur; der Satz sagt nur, was es klärt.
        case onePhoto, notComparable, unsure, nextPhoto, hidden

        var text: String {
            switch self {
            case .onePhoto: return T("compare.empty.one")
            case .notComparable: return T("compare.notComparable")
            case .unsure: return T("measure.waiting")
            case .nextPhoto: return T("measure.waiting.next")
            case .hidden: return T("home.hidden")
            }
        }
    }

    /// `nil` = Es gibt nichts zu nennen, oder es darf nichts genannt werden: Dann fehlt auch die Messlinie.
    var shoulders: OutlineComparison.Change?
    var waist: OutlineComparison.Change?
    var note: Note?

    /// - Parameters:
    ///   - isProtected: Ein Schutzhinweis steht über der Figur (`Care`). Dann bleibt sie ohne Zahl, Messlinie und Satz.
    ///   - photos: Zahl der Fotos im Verlauf.
    init(comparison: OutlineComparison?, isProtected: Bool, hidesNumbers: Bool, photos: Int) {
        guard !isProtected else { return }
        guard let comparison else {
            if photos == 1 { note = .onePhoto }
            return
        }
        guard comparison.isComparable else {
            note = .notComparable
            return
        }
        guard !hidesNumbers else {
            note = .hidden
            return
        }
        shoulders = comparison.shoulders
        // „noch unsicher“ steht nur einmal da, bei den Schultern oder als Satz.
        waist = comparison.waist?.isOpen == true ? nil : comparison.waist
        let isChanged: Bool = Self.isChanged(shoulders) || Self.isChanged(waist)
        if comparison.isOpen, !isChanged { note = shoulders?.isOpen == true ? .nextPhoto : .unsure }
    }

    /// Eine belegte Veränderung oder ein belegtes „gleich“.
    var hasValues: Bool { shoulders?.isOpen == false || waist != nil }

    private static func isChanged(_ change: OutlineComparison.Change?) -> Bool { change.map { !$0.isSame } ?? false }
}

/// Lage der Figur: so groß wie möglich, aber beide Arme bleiben ganz auf der Fläche.
enum BoldHomeMath {
    /// Oberste sichtbare Höhe am Körper: der Hals.
    static let top: CGFloat = 0.12
    /// So tief reicht die Zeichnung mindestens, damit auch die Taille zu sehen ist.
    static let low: CGFloat = 0.425
    static let shoulderRow = 0.215
    static let waistRow = 0.378
    /// Auslauf unten.
    static let fade: CGFloat = 44
    private static let sideGap: CGFloat = 10

    static func place(points: [CGPoint], size: CGSize) -> FigurePlace {
        let half: CGFloat = max(size.width / 2 - sideGap, 60)
        var height: CGFloat = max((size.height - fade) / (low - top), 400)
        while height > 400, reach(points, to: top + size.height / height) * height > half { height -= 6 }
        return FigurePlace(height: height, axisX: size.width / 2, crownY: -top * height)
    }

    /// Größter Abstand der Linie von der Körpermitte im sichtbaren Teil.
    private static func reach(_ points: [CGPoint], to bottom: CGFloat) -> CGFloat {
        var most: CGFloat = 0
        for point in points where point.y > top && point.y < bottom { most = max(most, abs(point.x)) }
        return most
    }

    /// Enden der Messlinie: außen auf der heutigen Körperlinie. `nil`, wenn dort keine Linie läuft.
    static func ruler(_ newest: [CGPoint], place: FigurePlace) -> (left: CGPoint, right: CGPoint)? {
        guard let left = LineGap.edge(newest, part: .shoulders, right: false, at: shoulderRow),
              let right = LineGap.edge(newest, part: .shoulders, right: true, at: shoulderRow) else { return nil }
        return (place.point(left), place.point(right))
    }

    /// Beide Kanten der Messlinie, etwas innerhalb der alten und der neuen Körperlinie: Direkt auf der fast senkrechten Körperlinie
    /// wären die Endstriche nicht zu sehen.
    /// - Parameter first: alte Linie; leer, wenn die Schultern gleich geblieben sind.
    static func dimension(_ newest: [CGPoint], first: [CGPoint], place: FigurePlace) -> (left: CGPoint, right: CGPoint)? {
        guard var ends = ruler(newest, place: place) else { return nil }
        if !first.isEmpty, let old = ruler(first, place: place) {
            ends.left.x = max(ends.left.x, old.left.x)
            ends.right.x = min(ends.right.x, old.right.x)
        }
        ends.left.x += tickGap
        ends.right.x -= tickGap
        return ends
    }

    static let tickGap: CGFloat = 8
    /// Halbe Höhe eines Endstrichs.
    static let tick: CGFloat = 11
    /// Der Ring der Lupe sitzt knapp unter der Messlinie.
    static let loupeRow = 0.247

    /// Lage der Lupe: in der leeren Ecke über der rechten Schulter, frei von Körperlinie und Seitenrand.
    /// - Parameter headroom: So weit darf sie über die Oberkante der Figur ragen, neben das Datum.
    static func loupe(_ points: [CGPoint], place: FigurePlace, width: CGFloat, headroom: CGFloat) -> (center: CGPoint, diameter: CGFloat) {
        let line: [CGPoint] = points.map(place.point).filter { $0.x > place.axisX }
        var best = (center: CGPoint(x: width - 48, y: 32 - headroom), diameter: CGFloat(64))
        for diameter in stride(from: CGFloat(96), through: 64, by: -4) {
            let radius: CGFloat = diameter / 2
            let far: CGFloat = radius + 8
            let x: CGFloat = width - 16 - radius
            var y: CGFloat = 60
            for point in line where abs(point.x - x) < far && point.y > 0 {
                let aside: CGFloat = point.x - x
                let drop: CGFloat = (far * far - aside * aside).squareRoot()
                y = min(y, point.y - drop)
            }
            best = (CGPoint(x: x, y: max(y, radius - headroom)), diameter)
            if y >= radius - headroom { break }
        }
        return best
    }

    /// Platz für Text im Rumpf auf dieser Höhe.
    static func textWidth(_ newest: [CGPoint], place: FigurePlace, at row: Double) -> CGFloat {
        let left: CGFloat = LineGap.edge(newest, part: .waist, right: false, at: row)?.x ?? -0.085
        let right: CGFloat = LineGap.edge(newest, part: .waist, right: true, at: row)?.x ?? 0.085
        let wide: CGFloat = 2 * min(-left, right) * place.height - 24
        return max(wide, 80)
    }

    /// Größe der Schulter-Zahl: So bleibt bis zur Taille Luft.
    static func numberSize(_ place: FigurePlace) -> CGFloat {
        let room: CGFloat = CGFloat(waistRow - shoulderRow) * place.height
        return min(92, max(40, room * 0.48))
    }
}

/// Messlinie quer über die Schultern, mit einem kurzen Strich an jedem Ende.
private struct ShoulderRuler: Shape {
    let left: CGPoint
    let right: CGPoint
    var showsLine = true
    var showsTicks = true

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let y: CGFloat = (left.y + right.y) / 2
        if showsLine {
            path.move(to: CGPoint(x: left.x, y: y))
            path.addLine(to: CGPoint(x: right.x, y: y))
        }
        guard showsTicks else { return path }
        for x in [left.x, right.x] {
            path.move(to: CGPoint(x: x, y: y - BoldHomeMath.tick))
            path.addLine(to: CGPoint(x: x, y: y + BoldHomeMath.tick))
        }
        return path
    }
}

/// Oberkörper von vorn, Messlinie und Werte.
struct BoldHomeStage: View {
    /// `nil` = noch kein Foto: gestrichelte Vorlage.
    let story: LineStory?
    let reading: BoldHomeReading
    /// Kennung des neuesten Fotos.
    let photoID: String
    let size: CGSize
    /// Freier Platz rechts über der Figur, in den die Lupe ragen darf.
    var headroom: CGFloat = 10

    var body: some View {
        let points: [CGPoint] = story.map { $0.newest + $0.first } ?? ExampleBody.curve()
        let place = BoldHomeMath.place(points: points, size: size)
        ZStack(alignment: .topLeading) {
            figure(place)
                .frame(width: size.width, height: size.height)
                .fadesOut(top: 36, bottom: BoldHomeMath.fade)
            if let story {
                loupe(story, place)
                if let change = reading.shoulders { shoulders(change, story, place) }
                if let change = reading.waist { waist(change, story, place) }
            }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    @ViewBuilder
    private func figure(_ place: FigurePlace) -> some View {
        if let story {
            GrowingGap(id: photoID, storageKey: "formwerk.shown.home", ticks: story.showsGap) { part in
                GapFigure(first: story.first, newest: story.newest, sides: story.sides, place: place, lineWidth: 2.8, part: part)
            }
        } else {
            TemplateFigure(place: place)
        }
    }

    /// Dieselbe Stelle dreimal so groß: Ein paar Prozent sind auf der ganzen Figur nur ein feiner Rand.
    private func loupe(_ story: LineStory, _ place: FigurePlace) -> some View {
        let spot = BoldHomeMath.loupe(story.newest + story.first, place: place, width: size.width, headroom: headroom)
        return ShoulderLoupe(first: story.first, newest: story.newest, sides: story.sides, place: place, center: spot.center,
                             diameter: spot.diameter, right: true, row: BoldHomeMath.loupeRow, isUpright: true)
    }

    // MARK: Schultern

    @ViewBuilder
    private func shoulders(_ change: OutlineComparison.Change, _ story: LineStory, _ place: FigurePlace) -> some View {
        let first: [CGPoint] = story.sides.shoulders == .same ? [] : story.first
        if let ends = BoldHomeMath.dimension(story.newest, first: first, place: place) {
            let y: CGFloat = (ends.left.y + ends.right.y) / 2
            // Gestrichelt, solange der Wert nicht feststeht.
            let style = StrokeStyle(lineWidth: 2, lineCap: .butt, dash: change.isOpen ? [6, 5] : [])
            ShoulderRuler(left: ends.left, right: ends.right, showsTicks: false).stroke(Ink.text, style: style)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            // Die Endstriche sind immer durchgezogen.
            ShoulderRuler(left: ends.left, right: ends.right, showsLine: false).stroke(Ink.text, lineWidth: 2.4)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            VStack(spacing: 0) {
                Text(T("measure.shoulders")).font(.headline).frame(height: 24)
                Color.clear.frame(height: 14)
                shoulderValue(change, size: BoldHomeMath.numberSize(place))
            }
            .foregroundStyle(Ink.text)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .dynamicTypeSize(...DynamicTypeSize.large)
            .frame(width: BoldHomeMath.textWidth(story.newest, place: place, at: 0.29))
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("measure.shoulders") + " " + change.phrase(.shoulders))
            .offset(y: y - 30)
        }
    }

    @ViewBuilder
    private func shoulderValue(_ change: OutlineComparison.Change, size: CGFloat) -> some View {
        if change.isSame {
            // „gleich“ oder „noch unsicher“: ein Wort statt einer Zahl, ruhiger gesetzt.
            Text(change.amount).font(.system(size: 28, weight: .semibold)).padding(.top, 10)
        } else {
            let color: Color = change.percent > 0 ? Ink.gapText : Ink.text
            number(abs(change.percent), size: size).foregroundStyle(color)
            Text(change.word(.shoulders)).font(.title3.weight(.semibold))
        }
    }

    private func number(_ percent: Int, size: CGFloat) -> Text {
        let digits = Text(verbatim: "\(percent)").font(.system(size: size, weight: .semibold))
        let sign = Text(verbatim: "\u{2009}%").font(.system(size: size * 0.6, weight: .semibold))
        return digits + sign
    }

    // MARK: Taille

    /// Immer klein, nie eine Überschrift.
    private func waist(_ change: OutlineComparison.Change, _ story: LineStory, _ place: FigurePlace) -> some View {
        let middle: CGPoint = place.point(CGPoint(x: 0, y: BoldHomeMath.waistRow))
        return VStack(spacing: 0) {
            Text(T("measure.waist")).font(.footnote)
            Text(change.phrase(.waist)).font(.subheadline.weight(.semibold)).monospacedDigit()
        }
        .foregroundStyle(Ink.text)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .dynamicTypeSize(...DynamicTypeSize.large)
        .frame(width: BoldHomeMath.textWidth(story.newest, place: place, at: BoldHomeMath.waistRow))
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("measure.waist") + " " + change.phrase(.waist))
        .offset(y: middle.y - 14)
    }
}

/// Unter der Figur: was Blau und Schraffur heißen, seit wann verglichen wird, oder ein ehrlicher Satz, warum keine Zahl da steht.
struct BoldHomeCaption: View {
    let sides: LineGap.Sides
    let note: BoldHomeReading.Note?
    let since: String?
    let showsExampleNote: Bool

    private var isWider: Bool { !sides.only(.wider).isEmpty }
    private var isNarrower: Bool { !sides.only(.narrower).isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if isWider || isNarrower {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 18) { signs }
                    VStack(alignment: .leading, spacing: 6) { signs }
                }
            }
            if since != nil || showsExampleNote {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 18) { facts }
                    VStack(alignment: .leading, spacing: 4) { facts }
                }
            }
            if let note { Text(note.text).fixedSize(horizontal: false, vertical: true) }
        }
        .font(.subheadline)
        .foregroundStyle(Ink.text)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder private var signs: some View {
        if isWider {
            sign(T("legend.wider")) { RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Ink.gap) }
        }
        if isNarrower {
            sign(T("legend.narrower")) { HatchSign().stroke(Ink.text, lineWidth: Hatch.width) }
        }
    }

    @ViewBuilder private var facts: some View {
        if let since { Text(since) }
        if showsExampleNote { Text(T("example.values")) }
    }

    private func sign<Mark: View>(_ title: String, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 7) {
            mark().frame(width: 14, height: 14).accessibilityHidden(true)
            Text(title)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Dasselbe Zeichen wie auf der Figur: schräge Striche zwischen zwei Kanten.
private struct HatchSign: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for x in [rect.minX, rect.maxX] {
            path.move(to: CGPoint(x: x, y: rect.minY))
            path.addLine(to: CGPoint(x: x, y: rect.maxY))
        }
        var y: CGFloat = rect.minY + 1
        while y < rect.maxY - 2 {
            path.move(to: CGPoint(x: rect.minX, y: y))
            path.addLine(to: CGPoint(x: rect.maxX, y: y + 2.5))
            y += Hatch.spacing
        }
        return path
    }
}
