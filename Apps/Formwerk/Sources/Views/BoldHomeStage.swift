import SwiftUI
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): der ganze Oberkörper mittig im Bild, die Schultern direkt an der Figur beschriftet.
// Auf der Figur steht nur, was aus Fotos kommt; das Training hat seine eigene Zeile darunter.
// Die Taille steht nur in einer Zeile. Gezeigt wird nichts, was die bisherige Gestaltung verschweigt.

/// Was auf der Figur und darunter steht.
struct BoldHomeReading: Equatable {
    /// Satz unter der Überschrift, wenn es (noch) keine Zahl gibt.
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

/// Was neben der Figur steht, nie auf dem Körper. Nur `amount` nimmt die Zahl der Überschrift auf, damit Satz und Bild dasselbe zeigen.
struct BoldHomeFacts: Equatable {
    /// Wert der Schultern, wenn die Überschrift ihn nicht nennt: „gleich“, „noch unsicher“ oder eine Zahl am Tag des nächsten Fotos.
    var change: OutlineComparison.Change?
    /// Erklärung zum Zeichen im Spalt, wenn kein Wert mit seinem Wort daneben steht (auch bei ausgeblendeten Zahlen); bei „schmaler“ immer,
    /// denn Streifen erklären sich nicht selbst.
    var legend = LineGap.Direction.same
    /// „+4 %“ über der Erklärung zum Blau, wenn die Überschrift die Veränderung der Schultern nennt.
    var amount: OutlineComparison.Change?
    /// An der Figur steht das Foto, mit dem verglichen wird: immer, wenn ein Ergebnis oder ein Spalt zu sehen ist.
    var namesSince = false
    /// Auf der Seite steht ein gemessenes Ergebnis.
    var namesValue = false

    init(reading: BoldHomeReading, sides: LineGap.Sides, title: BoldHomeTitle) {
        change = title.namesChange ? nil : reading.shoulders
        amount = title.namesChange ? reading.shoulders : nil
        // Das Blau ist auch dann an der Figur erklärt, wenn die Überschrift die Zahl nennt: Sonst bleibt offen, was die Farbe heißt.
        legend = change == nil || sides.shoulders == .narrower ? sides.shoulders : .same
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
    /// Höhe, in der die Schulterbreite gemessen wird: Mitte der Zeilen in `BodyOutline.trace`.
    static let shoulderRow: Double = 0.2
    /// Bogen der Schulter: Darüber ist Platz für die Beschriftung.
    private static let arcRow: Double = 0.182
    /// Auf dieser Höhe zeigt der Strich auf Blau oder Schraffur: im kräftigen Teil, nicht am auslaufenden Ende.
    static let gapRow: Double = 0.212
    /// So viel dicker als der Umriss ist das Blau in seiner Mitte.
    static let bandExtra: CGFloat = 3
    /// „Schmaler“ ist ein Band in Schriftfarbe mit hellen Streifen, so kräftig wie das Blau. Es füllt genau den gemessenen Abstand.
    static let hatchWidth: CGFloat = 2.2
    static let hatchSpacing: CGFloat = 5.5
    static let hatchEdge: CGFloat = 1.2
    /// Diese Breite braucht ein langes Datum neben dem Kopf.
    private static let dayWidth: CGFloat = 112

    /// Luft zwischen Kopf und Beschriftung: 20 Punkte, weniger nur, wenn sonst das Datum nicht passt.
    private static func headGap(head: CGFloat, place: FigurePlace) -> CGFloat {
        let free: CGFloat = place.axisX - FormLayout.margin - head * place.height
        return min(max(free - dayWidth, 13), 20)
    }

    /// Luft zwischen Figur und Trennlinie: Hände und Hüfte berühren sie nicht.
    static let foot: CGFloat = 10

    static func place(size: CGSize) -> FigurePlace {
        let tall: CGFloat = max(size.height - foot, 1) / (bottom - top)
        let height: CGFloat = min(tall, max(size.width, 1) / wide)
        return FigurePlace(height: height, axisX: size.width / 2, crownY: -top * height)
    }

    /// Auf kleinen Geräten feiner, sonst deckt die Linie den Spalt zu.
    static func lineWidth(_ place: FigurePlace) -> CGFloat { min(max(place.height * 0.0042, 2.2), 3) }

    /// Gemessene Stelle auf der neuesten Linie, an der im Bild linken oder rechten Schulter.
    static func anchor(_ line: [CGPoint], right: Bool = true, at row: Double = shoulderRow, place: FigurePlace) -> CGPoint {
        let found: CGPoint? = LineGap.edge(line, part: .shoulders, right: right, at: row)
        return place.point(found ?? CGPoint(x: right ? 0.134 : -0.134, y: CGFloat(row)))
    }

    /// Oberhalb dieser Stelle stehen die Beschriftungen.
    static func arc(_ line: [CGPoint], place: FigurePlace) -> CGPoint {
        let found: CGPoint? = LineGap.edge(line, part: .shoulders, right: true, at: arcRow)
        return place.point(found ?? CGPoint(x: 0.123, y: CGFloat(arcRow)))
    }

    /// Kräftiger Strich entlang `line` (Punkte im Bild): in der Mitte um `extra` dicker, an beiden Enden so dünn wie der Umriss. So gehört er zur Linie
    /// und klebt nicht wie ein Stück darauf.
    static func band(_ line: [CGPoint], width: CGFloat, extra: CGFloat) -> [CGPoint] {
        guard line.count > 2 else { return [] }
        let last: Int = line.count - 1
        var outer: [CGPoint] = [], inner: [CGPoint] = []
        for index in line.indices {
            let before: CGPoint = line[max(index - 1, 0)]
            let after: CGPoint = line[min(index + 1, last)]
            let dx: CGFloat = after.x - before.x, dy: CGFloat = after.y - before.y
            let length: CGFloat = max(hypot(dx, dy), 0.001)
            let ease: CGFloat = min(1, CGFloat(min(index, last - index)) / 6)
            let half: CGFloat = (width + extra * ease) / 2
            let shift = CGPoint(x: dy / length * half, y: -dx / length * half)
            let point: CGPoint = line[index]
            outer.append(CGPoint(x: point.x + shift.x, y: point.y + shift.y))
            inner.append(CGPoint(x: point.x - shift.x, y: point.y - shift.y))
        }
        return outer + inner.reversed()
    }

    /// Abstand der Beschriftung zum Bogen der Schulter.
    static func stroke(_ place: FigurePlace) -> CGFloat { min(max(place.height * 0.05, 14), 34) }

    /// Linker Rand der Beschriftung: rechts neben Kopf und Hals, aber nie rechts von ihrem Strich.
    static func labelLeft(lines: [[CGPoint]], place: FigurePlace, anchor: CGPoint) -> CGFloat {
        var head: CGFloat = 0
        for point in lines.joined() where point.y < 0.142 { head = max(head, point.x) }
        return min(place.axisX + head * place.height + headGap(head: head, place: place), anchor.x - 8)
    }

    /// Rechter Rand der Beschriftung auf der anderen Seite: links neben Kopf und Hals.
    static func labelRight(lines: [[CGPoint]], place: FigurePlace) -> CGFloat {
        var head: CGFloat = 0
        for point in lines.joined() where point.y < 0.142 { head = min(head, point.x) }
        return place.axisX + head * place.height - headGap(head: -head, place: place)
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
    /// `nil` = ohne Datum (Schutzhinweis).
    var date: BoldLineDate?
    /// Ergebnis an den Schultern. `nil` = nichts gemessen oder nichts zu nennen.
    var shoulders: OutlineComparison.Change?

    var body: some View {
        let place: FigurePlace = BoldHomeMath.place(size: size)
        ZStack(alignment: .topLeading) {
            figure(place)
                .frame(width: size.width, height: max(size.height - BoldHomeMath.foot, 1))
                .clipped()
            // Blau und Schraffur zeigen selbst, wo gemessen wurde; eine Messlinie deckte sie nur zu.
            if let story, let shoulders, !label.isEmpty, !showsGap { measured(story, place, isOpen: shoulders.isOpen) }
            if let story, !label.isEmpty { placed(story, place) }
            if let story, let date { dated(story, place, date) }
        }
        // Die Zeilen darunter beginnen mit derselben feinen Linie wie überall; die Figur steht auf ihr (Blindvergleich r81: besser als mit Spalt).
        .overlay(alignment: .bottom) { Hairline().padding(.horizontal, FormLayout.margin).accessibilityHidden(true) }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private var showsGap: Bool { story.map { $0.sides.shoulders != .same } ?? false }

    @ViewBuilder
    private func figure(_ place: FigurePlace) -> some View {
        if let story {
            // Nur die Schultern tragen ein Zeichen; die Taille steht ruhig in ihrer Zeile.
            let sides = LineGap.Sides(shoulders: story.sides.shoulders)
            let width: CGFloat = BoldHomeMath.lineWidth(place)
            GrowingGap(id: photoID, storageKey: "formwerk.shown.home", ticks: sides.shoulders != .same) { part in
                ZStack {
                    GapFigure(first: story.first, newest: story.newest, sides: sides, firstOnlyAtHatch: true,
                              place: place, lineWidth: width, oldWidth: BoldHomeMath.hatchEdge, oldColor: Ink.text,
                              hatchWidth: BoldHomeMath.hatchWidth, hatchSpacing: BoldHomeMath.hatchSpacing, hatchColor: Ink.ground,
                              bodyColor: Ink.figure, part: part)
                    FigureBase(line: story.newest, place: place, width: width)
                    if sides.shoulders == .wider { widerLine(story, place, width: width).opacity(Double(part)) }
                }
            }
        } else {
            ZStack {
                TemplateFigure(place: place)
                FigureBase(line: ExampleBody.curve(), place: place, color: Ink.lineOld)
            }
        }
    }

    /// Der Umriss selbst ist blau, wo er breiter wurde: genau auf der gemessenen Linie, nur kräftiger. So ist auch ein kleiner Zuwachs zu sehen.
    private func widerLine(_ story: LineStory, _ place: FigurePlace, width: CGFloat) -> some View {
        var path = Path()
        for edge in LineGap.widerEdges(from: story.first, to: story.newest) {
            path.addPath(SmoothLine.closed(BoldHomeMath.band(edge.map(place.point), width: width, extra: BoldHomeMath.bandExtra)))
        }
        return path.fill(Ink.gap)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Messlinie von Schulter zu Schulter, genau dort, wo Formwerk misst. Gepunktet, solange das Ergebnis noch unsicher ist.
    @ViewBuilder
    private func measured(_ story: LineStory, _ place: FigurePlace, isOpen: Bool) -> some View {
        let left: CGPoint = BoldHomeMath.anchor(story.newest, right: false, place: place)
        let right: CGPoint = BoldHomeMath.anchor(story.newest, place: place)
        let dash: [CGFloat] = isOpen ? [0.1, 5] : []
        Path { path in
            path.move(to: left)
            path.addLine(to: right)
        }
        .stroke(Ink.text, style: StrokeStyle(lineWidth: isOpen ? 2 : 1.5, lineCap: .round, dash: dash))
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        dot(at: left)
        dot(at: right)
    }

    private func dot(at point: CGPoint) -> some View {
        Circle().fill(Ink.text)
            .frame(width: 8, height: 8)
            .offset(x: point.x - 4, y: point.y - 4)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    /// Beschriftung über der Schulter. Ein kurzer Strich führt bis auf die Messlinie oder, wo sich etwas verändert hat, bis an das Blau oder die Schraffur.
    @ViewBuilder
    private func placed(_ story: LineStory, _ place: FigurePlace) -> some View {
        let row: Double = showsGap ? BoldHomeMath.gapRow : BoldHomeMath.shoulderRow
        // Bei „schmaler“ liegt die Schraffur außen an der neuen Linie; der Strich endet an ihrem Rand, der ersten Linie.
        let outer: [CGPoint] = story.sides.shoulders == .narrower ? story.first : story.newest
        let anchor: CGPoint = BoldHomeMath.anchor(outer, at: row, place: place)
        // Der Strich endet außen am Blau oder an den Streifen, statt sie zu durchschneiden.
        let isNarrower: Bool = story.sides.shoulders == .narrower
        let blue: CGFloat = (BoldHomeMath.lineWidth(place) + BoldHomeMath.bandExtra) / 2
        let marked: CGFloat = isNarrower ? BoldHomeMath.hatchEdge / 2 : blue
        let edge: CGFloat = showsGap ? marked : 0
        let top: CGFloat = BoldHomeMath.arc(story.newest, place: place).y - BoldHomeMath.stroke(place)
        let lines: [[CGPoint]] = [story.newest, story.first]
        let left: CGFloat = BoldHomeMath.labelLeft(lines: lines, place: place, anchor: anchor)
        // Bevor ein Wort in die nächste Zeile und damit neben den Kopf rutscht, darf es etwas in den Rand ragen.
        let width: CGFloat = max(size.width - FormLayout.margin + 8 - left, 80)
        let bottom: CGFloat = max(top - 3, 1)
        label
            .frame(width: width, height: bottom, alignment: .bottomLeading)
            .offset(x: left)
        Rectangle().fill(Ink.text)
            .frame(width: 1.5, height: max(anchor.y - edge - top, 1))
            .offset(x: anchor.x - 0.75, y: top)
            .accessibilityHidden(true)
        if !showsGap { dot(at: anchor) }
    }

    /// Links vom Kopf: wessen Linie das ist oder womit sie verglichen wird. Auf einer Höhe mit der Beschriftung rechts, ohne Strich.
    private func dated(_ story: LineStory, _ place: FigurePlace, _ note: BoldLineDate) -> some View {
        let bottom: CGFloat = max(BoldHomeMath.arc(story.newest, place: place).y - BoldHomeMath.stroke(place) - 3, 1)
        let right: CGFloat = BoldHomeMath.labelRight(lines: [story.newest, story.first], place: place)
        return BoldLineDateLabel(date: note)
            .frame(width: max(right - FormLayout.margin, 80), height: bottom, alignment: .bottomTrailing)
            .offset(x: FormLayout.margin)
    }
}

/// Was die Linie zeigt: den Tag des eigenen Fotos oder, sobald es ein Ergebnis gibt, das Foto, mit dem verglichen wird.
enum BoldLineDate: Equatable {
    case own(Date), compared(Date)

    /// `nil` bei einem Schutzhinweis (`Care`): Dann bleibt die Figur ohne Aussage.
    init?(newest: Date?, since: Date?, namesSince: Bool, isProtected: Bool) {
        guard !isProtected else { return nil }
        if namesSince, let since {
            self = .compared(since)
        } else if let newest {
            self = .own(newest)
        } else {
            return nil
        }
    }

    var title: String {
        switch self {
        case .own: return T("home.figure.line")
        case .compared: return T("home.figure.compared")
        }
    }

    /// Tag und Monat bleiben in einer Zeile.
    var day: String {
        switch self {
        case .own(let date), .compared(let date): return date.dayWithYearIfOld().replacingOccurrences(of: " ", with: "\u{00A0}")
        }
    }

    var spoken: String {
        switch self {
        case .own: return title + ": " + day
        case .compared: return T("home.compared", day)
        }
    }
}

/// „Deine Linie, 30. Dezember“ neben dem Kopf der Figur.
struct BoldLineDateLabel: View {
    let date: BoldLineDate

    var body: some View {
        VStack(alignment: .trailing, spacing: 0) {
            Text(date.title).font(.subheadline)
            Text(date.day).font(.body.weight(.semibold))
        }
        .lineLimit(1)
        .minimumScaleFactor(0.65)
        .foregroundStyle(Ink.text)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(date.spoken)
    }
}

/// Text an der Schulter: was das Blau oder die Schraffur heißt oder der Wert selbst.
struct BoldHomeLabel: View {
    let change: OutlineComparison.Change?
    let legend: LineGap.Direction
    /// Siehe `BoldHomeFacts.amount`.
    var amount: OutlineComparison.Change?

    var isEmpty: Bool { change == nil && legend == .same && amount == nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let change, legend == .narrower {
                // „Schultern 5 %“, darunter wie beim Blau, was die Streifen heißen.
                ViewThatFits(in: .horizontal) {
                    HStack(alignment: .firstTextBaseline, spacing: 5) { narrowerAmount(change) }.fixedSize()
                    VStack(alignment: .leading, spacing: 0) { narrowerAmount(change) }
                }
            } else if let change {
                Text(T("measure.shoulders")).font(.subheadline)
                // Breiter und schmaler gleich groß, beides ohne Wertung.
                strong(change.phrase(.shoulders), isLarge: !change.isSame && !change.isOpen).monospacedDigit()
                    .foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
            }
            if let amount { strong(amount.text).monospacedDigit().foregroundStyle(amount.percent > 0 ? Ink.gapText : Ink.text) }
            if legend == .wider { strong(T("legend.wider")).foregroundStyle(Ink.gapText) }
            if legend == .narrower { strong(T("home.legend.narrower"), wrapped: .subheadline) }
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func narrowerAmount(_ change: OutlineComparison.Change) -> some View {
        Text(T("measure.shoulders")).font(.subheadline)
        Text(change.amount).font(.body.weight(.semibold)).monospacedDigit()
    }

    /// Lieber etwas kleiner in einer Zeile als hoch gestapelt neben dem Kopf; erst danach bricht der Text um.
    private func strong(_ text: String, isLarge: Bool = false, wrapped: Font = .body) -> some View {
        ViewThatFits(in: .horizontal) {
            if isLarge { Text(text).font(.title3.weight(.bold)).lineLimit(1) }
            Text(text).font(.body.weight(.semibold)).lineLimit(1)
            Text(text).font(.subheadline.weight(.semibold)).lineLimit(1)
            Text(text).font(.footnote.weight(.semibold)).lineLimit(1)
            Text(text).font(wrapped.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
        }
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
    static let comfortable: CGFloat = 184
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
