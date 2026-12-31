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

    /// Halbe Breite und halbe Höhe eines Endstrichs. Er kreuzt die Körperlinie schräg: Ein senkrechter Strich fiele mit ihr zusammen.
    static let tick = CGSize(width: 7, height: 9)

    /// Höhe am Körper, auf die der Ring der Lupe zeigt: knapp unter der Messlinie und frei von ihrem Endstrich.
    static func loupeRow(_ place: FigurePlace, diameter: CGFloat) -> Double {
        let ring: CGFloat = diameter / ShoulderLoupe.zoom / 2
        let drop: CGFloat = (ring + tick.height + 4) / place.height
        return max(0.247, shoulderRow + Double(drop))
    }

    /// Abstand der Lupe vom rechten Bildrand.
    static let loupeMargin: CGFloat = 28

    /// Lage der Lupe: in der leeren Ecke über der rechten Schulter, frei von Körperlinie und Seitenrand.
    /// - Parameter headroom: So weit darf sie über die Oberkante der Figur ragen, neben das Datum.
    static func loupe(_ points: [CGPoint], place: FigurePlace, width: CGFloat, headroom: CGFloat) -> (center: CGPoint, diameter: CGFloat) {
        let line: [CGPoint] = points.map(place.point).filter { $0.x > place.axisX }
        var best = (center: CGPoint(x: width - loupeMargin - 32, y: 32 - headroom), diameter: CGFloat(64))
        for diameter in stride(from: CGFloat(96), through: 64, by: -4) {
            let radius: CGFloat = diameter / 2
            let far: CGFloat = radius + 8
            let x: CGFloat = width - loupeMargin - radius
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

    /// Größe der Schulter-Zahl: So bleibt bis zur Taille Luft, auch auf einer kleinen Figur.
    static func numberSize(_ place: FigurePlace) -> CGFloat {
        let room: CGFloat = CGFloat(waistRow - shoulderRow) * place.height
        let fitting: CGFloat = (room - 48) / 1.2
        return min(92, max(28, min(room * 0.48, fitting)))
    }

    /// Größe von „gleich“ und „noch unsicher“.
    static func wordSize(_ place: FigurePlace) -> CGFloat { min(28, max(16, place.height * 0.031)) }

    /// So niedrig darf die Figur höchstens werden: Mit Zahlen braucht sie Platz für beide Werte untereinander.
    static func leastHeight(_ reading: BoldHomeReading) -> CGFloat { reading.hasValues ? 200 : 140 }
}

/// Messlinie quer über die Schultern, von Körperkante zu Körperkante, mit einem schrägen Strich an jedem Ende.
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
            path.move(to: CGPoint(x: x + BoldHomeMath.tick.width, y: y - BoldHomeMath.tick.height))
            path.addLine(to: CGPoint(x: x - BoldHomeMath.tick.width, y: y + BoldHomeMath.tick.height))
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
        let row: Double = BoldHomeMath.loupeRow(place, diameter: spot.diameter)
        return ShoulderLoupe(first: story.first, newest: story.newest, sides: story.sides, place: place, center: spot.center,
                             diameter: spot.diameter, right: true, row: row, isUpright: true)
    }

    // MARK: Schultern

    @ViewBuilder
    private func shoulders(_ change: OutlineComparison.Change, _ story: LineStory, _ place: FigurePlace) -> some View {
        if let ends = BoldHomeMath.ruler(story.newest, place: place) {
            let y: CGFloat = (ends.left.y + ends.right.y) / 2
            // Gestrichelt, solange der Wert nicht feststeht.
            let style = StrokeStyle(lineWidth: 2, lineCap: .butt, dash: change.isOpen ? [6, 5] : [])
            ShoulderRuler(left: ends.left, right: ends.right, showsTicks: false).stroke(Ink.text, style: style)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            // Die Endstriche sind immer durchgezogen.
            let tickStyle = StrokeStyle(lineWidth: 3.2, lineCap: .round)
            ShoulderRuler(left: ends.left, right: ends.right, showsLine: false).stroke(Ink.text, style: tickStyle)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            VStack(spacing: 0) {
                Text(T("measure.shoulders")).font(.headline).frame(height: 24)
                Color.clear.frame(height: 14)
                shoulderValue(change, place)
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
    private func shoulderValue(_ change: OutlineComparison.Change, _ place: FigurePlace) -> some View {
        if change.isSame {
            // „gleich“ oder „noch unsicher“: ein Wort statt einer Zahl, ruhiger gesetzt.
            // Auf einer kleinen Figur bricht „noch unsicher“ um, statt über die Arme zu laufen.
            Text(change.amount).font(.system(size: BoldHomeMath.wordSize(place), weight: .semibold))
                .lineLimit(change.isOpen ? 2 : 1)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 10)
        } else {
            let color: Color = change.percent > 0 ? Ink.gapText : Ink.text
            number(abs(change.percent), size: BoldHomeMath.numberSize(place)).foregroundStyle(color)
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

/// Unter der Figur, klein und ruhig: eine Zeile, was Blau und Schraffur heißen, eine Zeile, seit wann verglichen wird.
/// Ohne Zahl steht dort ein ehrlicher Satz, warum keine da ist.
struct BoldHomeCaption: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let sides: LineGap.Sides
    let note: BoldHomeReading.Note?
    let since: String?
    let showsExampleNote: Bool

    private var isWider: Bool { !sides.only(.wider).isEmpty }
    private var isNarrower: Bool { !sides.only(.narrower).isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            if isWider || isNarrower { oneLine { signs } }
            if since != nil || showsExampleNote { oneLine { facts }.foregroundStyle(Ink.sub) }
            if let note { Text(note.text).font(.subheadline).fixedSize(horizontal: false, vertical: true) }
        }
        .font(.footnote)
        .foregroundStyle(Ink.text)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Bei normaler Schrift immer genau eine Zeile, notfalls etwas kleiner. Erst große Schrift stellt die Teile untereinander.
    @ViewBuilder
    private func oneLine<Parts: View>(@ViewBuilder _ parts: () -> Parts) -> some View {
        let content: Parts = parts()
        if typeSize <= .large {
            HStack(spacing: 14) { content }
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) { content }
                VStack(alignment: .leading, spacing: 3) { content }
            }
        }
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
        HStack(spacing: 6) {
            mark().frame(width: 13, height: 13).accessibilityHidden(true)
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

/// Aufteilung der ersten Bildhöhe in der neuen Gestaltung: Titel, Zeichenerklärung und Gesundheitshinweis stehen immer ganz im Bild. Die Figur
/// bekommt, was übrig bleibt. Übungen und Training stehen nur dann über dem Hinweis, wenn die Figur dabei groß bleibt, sonst beginnen sie unter dem Bildrand.
struct StageStack: Layout {
    enum Role: Equatable {
        /// Steht immer im ersten Bild.
        case fixed
        /// Bekommt den übrigen Platz.
        case figure
        /// Darf unter den Bildrand rücken, der letzte Block zuerst.
        case extra
        /// Aufgeklappter Teil des Blocks davor. Er zählt nicht mit: Beim Aufklappen soll die Figur nicht springen.
        case unfolded
    }

    struct Part: Equatable {
        var role: Role
        var height: CGFloat = 0
        var gap: CGFloat = 0
    }

    struct Frame: Equatable {
        var top: CGFloat = 0
        var height: CGFloat = 0
        var bottom: CGFloat { top + height }
    }

    struct RoleKey: LayoutValueKey {
        static let defaultValue: Role = .fixed
    }

    /// Ab dieser Höhe der Figur ist Platz für weitere Blöcke.
    static let comfortable: CGFloat = 215
    static let most: CGFloat = 440

    /// Unterer Rand des ersten Bilds in den Maßen dieser Fläche.
    var fold: CGFloat
    /// Kleinste brauchbare Höhe der Figur. Reicht der Platz nicht (Schutzhinweis auf kleinen Geräten), steht sie unter dem Bildrand.
    var least: CGFloat
    var spacing: CGFloat = 8

    static func frames(_ parts: [Part], fold: CGFloat, least: CGFloat) -> [Frame] {
        var fixed: CGFloat = 0
        var figureGap: CGFloat = 0
        for part in parts {
            if part.role == .fixed { fixed += part.gap + part.height }
            if part.role == .figure { figureGap = part.gap }
        }
        let extras: [Int] = parts.indices.filter { parts[$0].role == .extra }
        let free: CGFloat = fold - fixed
        let showsFigure: Bool = free - figureGap >= least
        // So viele Blöcke wie möglich, der wichtigste zuerst.
        let target: CGFloat = showsFigure ? figureGap + comfortable : 0
        var kept: Set<Int> = []
        var used: CGFloat = 0
        for index in extras {
            let need: CGFloat = parts[index].gap + parts[index].height
            guard free - used - need >= target else { break }
            kept.insert(index)
            used += need
        }
        let left: CGFloat = free - used - figureGap
        let figure: CGFloat = showsFigure ? min(left, most) : 300

        var result = [Frame](repeating: Frame(), count: parts.count)
        var isKept = true
        var later: [Int] = []
        var bottom: CGFloat = 0
        var isOpen = false
        for index in parts.indices {
            switch parts[index].role {
            case .fixed: isKept = true
            case .figure: isKept = showsFigure
            case .extra: isKept = kept.contains(index)
            case .unfolded: isOpen = isOpen || isKept
            }
            guard isKept else {
                later.append(index)
                continue
            }
            let height: CGFloat = parts[index].role == .figure ? figure : parts[index].height
            result[index] = Frame(top: bottom + parts[index].gap, height: height)
            bottom = result[index].bottom
        }
        // Der Rest beginnt ganz unter dem Bildrand, damit keine Zeile angeschnitten ist.
        var isFirst = true
        for index in later {
            let height: CGFloat = parts[index].role == .figure ? figure : parts[index].height
            var top: CGFloat = bottom + parts[index].gap
            if isFirst, !isOpen { top = max(top, fold + FoldStack.edge) }
            isFirst = false
            result[index] = Frame(top: top, height: height)
            bottom = result[index].bottom
        }
        return result
    }

    private func arranged(_ width: CGFloat?, _ subviews: Subviews) -> [Frame] {
        let proposal = ProposedViewSize(width: width, height: nil)
        var parts: [Part] = []
        for index in subviews.indices {
            let role: Role = subviews[index][RoleKey.self]
            let gap: CGFloat = subviews[index][FoldStack.Gap.self] ?? spacing
            let height: CGFloat = role == .figure ? 0 : subviews[index].sizeThatFits(proposal).height
            parts.append(Part(role: role, height: height, gap: index == 0 ? 0 : gap))
        }
        return Self.frames(parts, fold: fold, least: least)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let frames: [Frame] = arranged(proposal.width, subviews)
        let height: CGFloat = frames.map(\.bottom).max() ?? 0
        if let width = proposal.width, width.isFinite { return CGSize(width: width, height: height) }
        let widths: [CGFloat] = subviews.map { $0.sizeThatFits(.unspecified).width }
        return CGSize(width: widths.max() ?? 0, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames: [Frame] = arranged(bounds.width, subviews)
        for index in subviews.indices {
            let isFigure: Bool = subviews[index][RoleKey.self] == .figure
            let height: CGFloat? = isFigure ? frames[index].height : nil
            let spot = CGPoint(x: bounds.minX, y: bounds.minY + frames[index].top)
            subviews[index].place(at: spot, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: height))
        }
    }
}

extension View {
    /// Aufgabe eines Blocks in einem `StageStack`.
    func stageRole(_ role: StageStack.Role) -> some View { layoutValue(key: StageStack.RoleKey.self, value: role) }
}
