import SwiftUI
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): der ganze Oberkörper mittig im Bild, die Schultern direkt an der Linie beschriftet.
// Die Taille steht nur in einer Zeile. Gezeigt wird nichts, was die bisherige Gestaltung verschweigt.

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

    /// `nil` = Es gibt nichts zu nennen, oder es darf nichts genannt werden: Dann steht nur die Linie da.
    var shoulders: OutlineComparison.Change?
    var waist: OutlineComparison.Change?
    var note: Note?

    /// - Parameters:
    ///   - isProtected: Ein Schutzhinweis steht über der Figur (`Care`). Dann bleibt sie ohne Zahl und Satz.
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

    private static func isChanged(_ change: OutlineComparison.Change?) -> Bool { change.map { !$0.isSame } ?? false }
}

/// Überschrift der Seite. Eine Zahl steht nur da, wenn ein zweites Foto die Veränderung bestätigt hat; nie über die Taille.
enum BoldHomeTitle: Equatable {
    /// Noch kein Foto, Foto heute fällig, Tage bis zum nächsten Foto, Veränderung der Schultern in Prozent.
    case first, due, days(Int), shoulders(Int)

    init(hasPhoto: Bool, days: Int, reading: BoldHomeReading) {
        if !hasPhoto {
            self = .first
        } else if days <= 0 {
            self = .due
        } else if let change = reading.shoulders, !change.isSame, !change.isOpen, change.percent > 0 {
            // Schmaler steht sachlich an der Figur, nie als Überschrift (Schutz: kein Tadel am Körper).
            self = .shoulders(change.percent)
        } else {
            self = .days(days)
        }
    }

    var namesChange: Bool {
        if case .shoulders = self { return true }
        return false
    }

    var text: String {
        switch self {
        case .first: return T("home.first.title")
        case .due: return T("home.due.title")
        case .days(let days): return days == 1 ? T("home.next.one") : T("home.next", days)
        case .shoulders(let percent):
            return T("home.shoulders.wider", percent)
        }
    }

    /// Ohne festen Umbruch, für große Schrift.
    var oneLine: String { text.replacingOccurrences(of: "\n", with: " ") }

    var detail: String? {
        switch self {
        case .first: return T("home.first.d")
        case .due: return T("home.due.d")
        case .days, .shoulders: return nil
        }
    }
}

/// Was an der Schulter und im Satz darunter steht. Nichts davon wiederholt die Überschrift.
struct BoldHomeFacts: Equatable {
    /// Wert der Schultern, wenn die Überschrift ihn nicht nennt: „gleich“, „noch unsicher“ oder eine Zahl am Tag des nächsten Fotos.
    var change: OutlineComparison.Change?
    /// Erklärung zum Zeichen im Spalt, wenn kein Wert mit seinem Wort daneben steht (auch bei ausgeblendeten Zahlen).
    var legend = LineGap.Direction.same
    /// Der Satz nennt das Foto, mit dem verglichen wird: immer, wenn ein Ergebnis oder ein Spalt zu sehen ist.
    var namesSince = false
    /// Auf der Seite steht ein gemessenes Ergebnis.
    var namesValue = false

    init(reading: BoldHomeReading, sides: LineGap.Sides, title: BoldHomeTitle) {
        change = title.namesChange ? nil : reading.shoulders
        legend = change == nil ? sides.shoulders : .same
        namesValue = reading.shoulders?.isOpen == false || reading.waist != nil
        namesSince = namesValue || sides.shoulders != .same
    }
}

/// Lage der Figur: vom Scheitel bis zur Hüfte mit beiden Händen, mittig und ganz im Bild.
enum BoldHomeMath {
    /// Oberste und unterste sichtbare Höhe am Körper. Die Hände enden darüber, darunter beginnen die Beine.
    static let top: CGFloat = -0.012
    static let bottom: CGFloat = 0.548
    /// So breit ist die Figur mit beiden Händen (wie `AlignedPhoto.wide`).
    static let wide: CGFloat = 0.42
    /// Höhe der beschrifteten Stelle: der Bogen der Schulter.
    static let shoulderRow: Double = 0.182
    private static let headGap: CGFloat = 13

    static func place(size: CGSize) -> FigurePlace {
        let tall: CGFloat = max(size.height, 1) / (bottom - top)
        let height: CGFloat = min(tall, max(size.width, 1) / wide)
        return FigurePlace(height: height, axisX: size.width / 2, crownY: -top * height)
    }

    /// Auf kleinen Geräten feiner, sonst deckt die Linie den Spalt zu.
    static func lineWidth(_ place: FigurePlace) -> CGFloat { min(max(place.height * 0.0042, 2.2), 3) }

    /// Beschriftete Stelle auf der neuesten Linie, an der im Bild rechten Schulter.
    static func anchor(_ line: [CGPoint], place: FigurePlace) -> CGPoint {
        let found: CGPoint? = LineGap.edge(line, part: .shoulders, right: true, at: shoulderRow)
        return place.point(found ?? CGPoint(x: 0.123, y: CGFloat(shoulderRow)))
    }

    /// Länge des Strichs zwischen Beschriftung und Linie.
    static func stroke(_ place: FigurePlace) -> CGFloat { min(max(place.height * 0.05, 14), 34) }

    /// Linker Rand der Beschriftung: rechts neben Kopf und Hals, aber nie rechts von ihrem Strich.
    static func labelLeft(lines: [[CGPoint]], place: FigurePlace, anchor: CGPoint) -> CGFloat {
        var head: CGFloat = 0
        for point in lines.joined() where point.y < 0.142 { head = max(head, point.x) }
        return min(place.axisX + head * place.height + headGap, anchor.x - 8)
    }

    /// Rechter Rand der Beschriftung auf der anderen Seite: links neben Kopf und Hals.
    static func labelRight(lines: [[CGPoint]], place: FigurePlace) -> CGFloat {
        var head: CGFloat = 0
        for point in lines.joined() where point.y < 0.142 { head = min(head, point.x) }
        return place.axisX + head * place.height - headGap
    }
}

/// Welche Bereiche die erledigten Einheiten dieser Woche als Schwerpunkt hatten und wo sie auf der eigenen Linie liegen.
/// Das ist, was abgehakt wurde, keine Messung am Körper.
enum TrainedAreas {
    /// Von vorn und bis zur Hüfte zu sehen; der erste bekommt den Strich der Beschriftung.
    static let visible: [BodyRegion] = [.shoulders, .arms, .chest, .core]
    private static let armRows: ClosedRange<Double> = 0.285...0.365

    /// - Parameters:
    ///   - week: erledigte Einheiten dieser Woche.
    ///   - line: neueste Körperlinie; ohne sie gibt es nichts zu füllen.
    ///   - isProtected: Ein Schutzhinweis steht über der Figur (`Care`). Dann bleibt sie ohne Aussage.
    static func shown(_ week: [Workout], line: [CGPoint], isProtected: Bool) -> [BodyRegion] {
        guard !isProtected else { return [] }
        var trained: Set<String> = []
        for workout in week { trained.formUnion(workout.focus.split(separator: ",").map(String.init)) }
        return visible.filter { trained.contains($0.rawValue) && target($0, line) != nil }
    }

    /// Alle Bereiche als eine Fläche. Was über den Körper hinausragt, schneidet `GapFigure` ab.
    static func path(_ regions: [BodyRegion], line: [CGPoint], place: FigurePlace) -> Path {
        var path = Path()
        for region in regions {
            for right in [false, true] { path.addPath(piece(region, line, right: right, place: place)) }
        }
        return path
    }

    /// Dorthin zeigt der Strich, an der im Bild linken Seite. `nil` = Die Stelle ist auf dieser Linie nicht zu finden.
    static func target(_ region: BodyRegion, _ line: [CGPoint]) -> CGPoint? {
        switch region {
        case .shoulders: return shoulder(line, right: false)
        case .arms:
            let arm: [CGPoint] = armMiddle(line, right: false).points
            return armMiddle(line, right: true).points.isEmpty ? nil : arm.first
        case .chest: return line.isEmpty ? nil : CGPoint(x: -0.05, y: 0.235)
        case .core: return coreHalf(line) == nil ? nil : CGPoint(x: -0.03, y: 0.36)
        case .back, .legs, .glutes: return nil
        }
    }

    private static func piece(_ region: BodyRegion, _ line: [CGPoint], right: Bool, place: FigurePlace) -> Path {
        switch region {
        case .shoulders:
            guard let middle = shoulder(line, right: right) else { return Path() }
            return Path(ellipseIn: rect(x: middle.x - 0.034, y: middle.y - 0.05, width: 0.068, height: 0.1, place))
        case .arms:
            let arm = armMiddle(line, right: right)
            guard !arm.points.isEmpty else { return Path() }
            let style = StrokeStyle(lineWidth: arm.width * 0.7 * place.height, lineCap: .round, lineJoin: .round)
            return SmoothLine.open(arm.points.map(place.point)).strokedPath(style)
        case .chest:
            let area: CGRect = rect(x: right ? 0.006 : -0.078, y: 0.203, width: 0.072, height: 0.066, place)
            return Path(roundedRect: area, cornerRadius: 0.024 * place.height)
        case .core:
            // Eine Fläche für beide Seiten.
            guard right, let half = coreHalf(line) else { return Path() }
            let area: CGRect = rect(x: -half, y: 0.31, width: 2 * half, height: 0.145, place)
            return Path(roundedRect: area, cornerRadius: 0.045 * place.height)
        case .back, .legs, .glutes: return Path()
        }
    }

    private static func shoulder(_ line: [CGPoint], right: Bool) -> CGPoint? {
        guard let edge = LineGap.edge(line, part: .shoulders, right: right, at: 0.21) else { return nil }
        return CGPoint(x: edge.x + (right ? -0.022 : 0.022), y: 0.21)
    }

    /// Mitte des Oberarms und seine Breite. Leer, wenn der Arm am Rumpf anliegt: Dann ist er auf der Linie nicht zu trennen.
    private static func armMiddle(_ line: [CGPoint], right: Bool) -> (points: [CGPoint], width: CGFloat) {
        let count: Int = Int(((armRows.upperBound - armRows.lowerBound) / LineGap.step).rounded()) + 1
        var points: [CGPoint] = []
        var width: CGFloat = .infinity
        for (index, found) in LineGap.crossings(line, from: armRows.lowerBound, count: count).enumerated() {
            let side: [CGFloat] = found.filter { right ? $0 > 0 : $0 < 0 }.map { abs($0) }.sorted()
            guard side.count >= 3 else { return ([], 0) }
            let outer: CGFloat = side[side.count - 1]
            let inner: CGFloat = side[side.count - 2]
            let middle: CGFloat = (outer + inner) / 2
            points.append(CGPoint(x: right ? middle : -middle, y: CGFloat(armRows.lowerBound + Double(index) * LineGap.step)))
            width = min(width, outer - inner)
        }
        return points.count > 1 ? (points, width) : ([], 0)
    }

    /// Halbe Breite der Fläche am Rumpf, mit Abstand zur Linie.
    private static func coreHalf(_ line: [CGPoint]) -> CGFloat? {
        var half: CGFloat = .infinity
        for height in [0.33, 0.38, 0.44] {
            for right in [false, true] {
                guard let edge = LineGap.edge(line, part: .waist, right: right, at: height) else { return nil }
                half = min(half, abs(edge.x))
            }
        }
        return half > 0.04 ? min(half * 0.62, 0.07) : nil
    }

    private static func rect(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat, _ place: FigurePlace) -> CGRect {
        let origin: CGPoint = place.point(CGPoint(x: x, y: y))
        return CGRect(x: origin.x, y: origin.y, width: width * place.height, height: height * place.height)
    }
}

/// Der Oberkörper: neueste Linie, erste Linie und der Spalt an den Schultern, alles im selben Maßstab.
struct BoldHomeStage: View {
    /// `nil` = noch kein Foto: gestrichelte Vorlage.
    let story: LineStory?
    /// Kennung des neuesten Fotos.
    let photoID: String
    let size: CGSize
    let label: BoldHomeLabel
    /// Bereiche der erledigten Einheiten dieser Woche (`TrainedAreas.shown`).
    var trained: [BodyRegion] = []

    var body: some View {
        let place: FigurePlace = BoldHomeMath.place(size: size)
        ZStack(alignment: .topLeading) {
            figure(place)
                .frame(width: size.width, height: size.height)
                .clipped()
            if let story, !label.isEmpty { placed(story, place) }
            if let story, let first = trained.first, let target = TrainedAreas.target(first, story.newest) {
                training(story, place, target: place.point(target))
            }
        }
        // Die Figur steht auf einer Linie: ein klarer Abschluss statt eines ausgeblendeten Rands.
        .overlay(alignment: .bottom) {
            Rectangle().fill(Ink.lineOld).frame(height: 1.5)
                .padding(.horizontal, FormLayout.margin)
                .accessibilityHidden(true)
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    @ViewBuilder
    private func figure(_ place: FigurePlace) -> some View {
        if let story {
            // Nur die Schultern tragen ein Zeichen; die Taille steht ruhig in ihrer Zeile.
            let sides = LineGap.Sides(shoulders: story.sides.shoulders)
            let width: CGFloat = BoldHomeMath.lineWidth(place)
            let marks: Path? = trained.isEmpty ? nil : TrainedAreas.path(trained, line: story.newest, place: place)
            GrowingGap(id: photoID, storageKey: "formwerk.shown.home", ticks: sides.shoulders != .same) { part in
                GapFigure(first: story.first, newest: story.newest, sides: sides, place: place, lineWidth: width, marks: marks, part: part)
            }
        } else {
            TemplateFigure(place: place)
        }
    }

    /// Beschriftung über der Schulter, ein kurzer Strich führt bis auf die Linie.
    @ViewBuilder
    private func placed(_ story: LineStory, _ place: FigurePlace) -> some View {
        let anchor: CGPoint = BoldHomeMath.anchor(story.newest, place: place)
        let stroke: CGFloat = BoldHomeMath.stroke(place)
        let lines: [[CGPoint]] = [story.newest, story.first]
        let left: CGFloat = BoldHomeMath.labelLeft(lines: lines, place: place, anchor: anchor)
        let width: CGFloat = max(size.width - FormLayout.margin - left, 80)
        let bottom: CGFloat = max(anchor.y - stroke - 3, 1)
        label
            .frame(width: width, height: bottom, alignment: .bottomLeading)
            .offset(x: left)
        Rectangle().fill(Ink.text)
            .frame(width: 1.5, height: stroke)
            .offset(x: anchor.x - 0.75, y: anchor.y - stroke)
            .accessibilityHidden(true)
        Circle().fill(Ink.text)
            .frame(width: 8, height: 8)
            .offset(x: anchor.x - 4, y: anchor.y - 4)
            .accessibilityHidden(true)
    }

    /// Links vom Kopf, was die gefüllten Bereiche heißen; der Strich endet in einem davon. Auf einer Höhe mit der Beschriftung rechts.
    @ViewBuilder
    private func training(_ story: LineStory, _ place: FigurePlace, target: CGPoint) -> some View {
        let bottom: CGFloat = max(BoldHomeMath.anchor(story.newest, place: place).y - BoldHomeMath.stroke(place) - 3, 1)
        let right: CGFloat = BoldHomeMath.labelRight(lines: [story.newest, story.first], place: place)
        let start = CGPoint(x: min(target.x, right - 8), y: bottom + 3)
        BoldTrainedLabel(regions: trained)
            .frame(width: max(right - FormLayout.margin, 80), height: bottom, alignment: .bottomTrailing)
            .offset(x: FormLayout.margin)
        Path { path in
            path.move(to: start)
            path.addLine(to: target)
        }
        .stroke(Ink.text, lineWidth: 1.5)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        Circle().fill(Ink.text)
            .frame(width: 8, height: 8)
            .offset(x: target.x - 4, y: target.y - 4)
            .accessibilityHidden(true)
    }
}

/// „Im Training: Schultern, Rumpf“ neben den gefüllten Bereichen der Figur.
struct BoldTrainedLabel: View {
    let regions: [BodyRegion]

    private var names: String { regions.map(\.title).joined(separator: ", ") }

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(T("home.figure.training")).font(.subheadline).lineLimit(1).minimumScaleFactor(0.8)
            Text(names).font(.body.weight(.semibold)).lineLimit(2).minimumScaleFactor(0.65)
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.trailing)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("home.week") + ": " + names)
    }
}

/// Text an der Schulter: was das Blau oder die Schraffur heißt oder der Wert selbst.
struct BoldHomeLabel: View {
    let change: OutlineComparison.Change?
    let legend: LineGap.Direction

    var isEmpty: Bool { change == nil && legend == .same }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let change {
                Text(T("measure.shoulders")).font(.subheadline)
                Text(change.phrase(.shoulders)).font(.body.weight(.semibold)).monospacedDigit()
                    .foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
            }
            if legend == .wider { Text(T("legend.wider")).font(.body.weight(.semibold)).foregroundStyle(Ink.gapText) }
            if legend == .narrower { Text(T("legend.narrower")).font(.body.weight(.semibold)) }
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Eine Zeile der Hauptseite: links wovon, rechts der Wert und ein Pfeil: Ein Tipp führt weiter.
struct BoldHomeRow: View {
    let title: String
    let value: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) {
                name.lineLimit(1)
                Spacer(minLength: 4)
                amount.lineLimit(1)
                sign
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    name
                    amount
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                sign
            }
        }
        .foregroundStyle(Ink.text)
        .padding(.vertical, 2)
        .frame(maxWidth: .infinity, minHeight: 48)
        .overlay(alignment: .bottom) { Hairline() }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var name: some View { Text(title).font(.body) }

    private var amount: some View { Text(value).font(.body.weight(.semibold)).monospacedDigit() }

    private var sign: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 15, weight: .semibold))
            .foregroundStyle(Ink.sub)
            .accessibilityHidden(true)
    }
}

/// Aufteilung der ersten Bildhöhe in der neuen Gestaltung: Titel und Hinweise stehen immer ganz im Bild. Die Figur
/// bekommt, was übrig bleibt. Zeilen, neben denen sie zu klein würde, beginnen erst unter dem Bildrand.
struct StageStack: Layout {
    enum Role: Equatable {
        /// Steht im ersten Bild. Reicht der Platz auch dafür nicht, rückt der letzte Block ganz darunter.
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
    static let comfortable: CGFloat = 200
    static let most: CGFloat = 520

    /// Unterer Rand des ersten Bilds in den Maßen dieser Fläche.
    var fold: CGFloat
    /// Kleinste brauchbare Höhe der Figur. Reicht der Platz nicht (Schutzhinweis auf kleinen Geräten), steht sie unter dem Bildrand.
    var least: CGFloat
    /// Reicht der Platz nicht für alles, rückt zuerst die Figur unter den Bildrand, nicht die Zeilen.
    var yields = false
    var spacing: CGFloat = 8

    static func frames(_ parts: [Part], fold: CGFloat, least: CGFloat, yields: Bool = false) -> [Frame] {
        var fixed: CGFloat = 0
        var figureGap: CGFloat = 0
        for part in parts {
            if part.role == .fixed { fixed += part.gap + part.height }
            if part.role == .figure { figureGap = part.gap }
        }
        let extras: [Int] = parts.indices.filter { parts[$0].role == .extra }
        let free: CGFloat = fold - fixed
        var rows: CGFloat = 0
        if yields {
            for index in extras { rows += parts[index].gap + parts[index].height }
        }
        let showsFigure: Bool = free - rows - figureGap >= least
        // So viele Blöcke wie möglich, der wichtigste zuerst.
        let target: CGFloat = showsFigure ? figureGap + (yields ? least : comfortable) : 0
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
            case .fixed:
                let end: CGFloat = bottom + parts[index].gap + parts[index].height
                isKept = index == 0 || isOpen || end <= fold + 0.01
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
        return Self.frames(parts, fold: fold, least: least, yields: yields)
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
