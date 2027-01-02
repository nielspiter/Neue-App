import SwiftUI
import UIKit
import PhotoCore

// Neue Gestaltung von „Start“ (`LookVariant.bold`): der ganze Oberkörper mittig im Bild, über den Schultern die Messlinie mit dem Wert.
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

/// Was an der Figur steht. Nur die Messlinie nimmt die Zahl der Überschrift auf, damit Satz und Bild dasselbe zeigen.
struct BoldHomeFacts: Equatable {
    /// Wert der Schultern, wenn die Überschrift ihn nicht nennt: „gleich“, „noch unsicher“ oder eine Zahl am Tag des nächsten Fotos.
    var change: OutlineComparison.Change?
    /// Erklärung zum Zeichen im Spalt, wenn kein Wert mit seinem Wort daneben steht (auch bei ausgeblendeten Zahlen).
    var legend = LineGap.Direction.same
    /// Wert auf der Messlinie über den Schultern („+4 %“), wenn die Überschrift die Veränderung nennt: So ist zu sehen, was gemessen wurde.
    var onLine: OutlineComparison.Change?
    /// Unter der Überschrift steht das Foto, mit dem verglichen wird: immer, wenn ein Ergebnis oder ein Spalt zu sehen ist.
    var namesSince = false
    /// Auf der Seite steht ein gemessenes Ergebnis.
    var namesValue = false

    init(reading: BoldHomeReading, sides: LineGap.Sides, title: BoldHomeTitle) {
        change = title.namesChange ? nil : reading.shoulders
        onLine = title.namesChange ? reading.shoulders : nil
        // Das Blau ist auch dann an der Figur erklärt, wenn die Überschrift die Zahl nennt: Sonst bleibt offen, was die Farbe heißt.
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
    /// Höhe, in der die Schulterbreite gemessen wird: Mitte der Zeilen in `BodyOutline.trace`.
    static let shoulderRow: Double = 0.2
    /// Bogen der Schulter: Darüber ist Platz für die Beschriftung.
    private static let arcRow: Double = 0.182
    /// Auf dieser Höhe zeigt der Strich auf Blau oder Schraffur: im kräftigen Teil, nicht am auslaufenden Ende.
    static let gapRow: Double = 0.212
    /// So viel dicker als der Umriss ist das Blau in seiner Mitte.
    static let bandExtra: CGFloat = 3
    /// Diese Breite braucht ein langes Datum neben dem Kopf.
    private static let dayWidth: CGFloat = 112

    /// Luft zwischen Kopf und Beschriftung: 20 Punkte, weniger nur, wenn sonst das Datum nicht passt.
    private static func headGap(head: CGFloat, place: FigurePlace) -> CGFloat {
        let free: CGFloat = place.axisX - FormLayout.margin - head * place.height
        return min(max(free - dayWidth, 13), 20)
    }

    /// Luft zwischen Figur und Trennlinie: Hände und Hüfte berühren sie nicht.
    static let foot: CGFloat = 20

    /// Ab dieser Höhe am Körper blendet der Rumpf bis `bottom` weich aus; die Hände bleiben ganz.
    static let fadeRow: CGFloat = 0.465

    /// Halbe Breite des Streifens, in dem ausgeblendet wird: die Hüfte mit etwas Luft, nie bis in die Hände.
    static func hip(_ line: [CGPoint]) -> CGFloat {
        let row = Double(bottom) - 0.006
        let sides: [CGFloat] = [false, true].compactMap { LineGap.edge(line, part: .waist, right: $0, at: row).map { abs($0.x) } }
        return min((sides.max() ?? 0.105) + 0.012, 0.13)
    }

    /// So breit ist die Brust über den Achseln: Dort steht, was das Blau heißt.
    static func chest(_ place: FigurePlace) -> CGFloat { place.height * 0.185 }

    /// Auf kleinen Geräten ist die Brust zu schmal für die Erklärung: Dann steht sie wie der Wert mit Strich neben dem Kopf.
    static func legendFits(_ text: String, place: FigurePlace, typeSize: DynamicTypeSize) -> Bool {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let size: CGFloat = UIFont.preferredFont(forTextStyle: .footnote, compatibleWith: traits).pointSize
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let width: CGFloat = (text as NSString).size(withAttributes: [.font: font]).width
        return width * 1.03 <= chest(place)
    }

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
    /// Tag der eigenen Linie. Womit verglichen wird, steht unter der Überschrift. `nil` = ohne Datum (auch beim Schutzhinweis).
    var date: BoldLineDate?
    /// Ergebnis an den Schultern. `nil` = nichts gemessen oder nichts zu nennen.
    var shoulders: OutlineComparison.Change?
    /// Wert auf der Messlinie (`BoldHomeFacts.onLine`).
    var onLine: OutlineComparison.Change?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let place: FigurePlace = BoldHomeMath.place(size: size)
        ZStack(alignment: .topLeading) {
            figure(place)
                .frame(width: size.width, height: max(size.height - BoldHomeMath.foot, 1))
                .mask { hipFade(place) }
                .clipped()
            // Neben einem Wert zeigen Blau und Schraffur selbst, wo gemessen wurde. Nennt die Überschrift ihn, steht er auf der Messlinie.
            if let story, let shoulders, !label.isEmpty, !showsGap { measured(story, place, isOpen: shoulders.isOpen) }
            if let story, onLine != nil || isOnChest(place) { across(story, place) }
            if let story, !label.isEmpty, !isOnChest(place) { placed(story, place) }
            if let story, let date { dated(story, place, date) }
        }
        // Die Zeilen darunter beginnen mit derselben feinen Linie wie überall; die Figur endet mit Abstand darüber.
        .overlay(alignment: .bottom) { Hairline().padding(.horizontal, FormLayout.margin).accessibilityHidden(true) }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }

    private var showsGap: Bool { story.map { $0.sides.shoulders != .same } ?? false }

    private var legendText: String { label.legend == .narrower ? T("legend.narrower") : T("legend.wider") }

    /// Die Erklärung zu Blau oder Schraffur steht auf der Brust, wenn sie dort hineinpasst.
    private func isOnChest(_ place: FigurePlace) -> Bool {
        label.change == nil && label.legend != .same && BoldHomeMath.legendFits(legendText, place: place, typeSize: typeSize)
    }

    /// Der Rumpf endet nicht an einer Kante, er blendet über der Hüfte weich aus. Die Hände daneben bleiben ganz.
    private func hipFade(_ place: FigurePlace) -> some View {
        let half: CGFloat = BoldHomeMath.hip(story?.newest ?? ExampleBody.curve()) * place.height
        let top: CGFloat = place.point(CGPoint(x: 0, y: BoldHomeMath.fadeRow)).y
        let bottom: CGFloat = place.point(CGPoint(x: 0, y: BoldHomeMath.bottom)).y
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(.black)
            LinearGradient(colors: [.black.opacity(0), .black], startPoint: .top, endPoint: .bottom)
                .frame(width: half * 2, height: max(bottom - top, 1))
                .offset(x: place.axisX - half, y: top)
                .blendMode(.destinationOut)
        }
        .compositingGroup()
    }

    /// Messlinie von Schulter zu Schulter mit dem Wert in der Mitte, darunter, was das Blau heißt.
    @ViewBuilder
    private func across(_ story: LineStory, _ place: FigurePlace) -> some View {
        let left: CGPoint = BoldHomeMath.anchor(story.newest, right: false, place: place)
        let right: CGPoint = BoldHomeMath.anchor(story.newest, place: place)
        let wide: CGFloat = BoldHomeMath.chest(place)
        let tall: CGFloat = 26
        if onLine != nil {
            Path { path in
                path.move(to: left)
                path.addLine(to: right)
                for end in [left, right] {
                    path.move(to: CGPoint(x: end.x, y: end.y - 7))
                    path.addLine(to: CGPoint(x: end.x, y: end.y + 7))
                }
            }
            .stroke(Ink.text, style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
        VStack(spacing: 0) {
            if let onLine {
                Text(onLine.text).font(.body.weight(.semibold)).monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(onLine.percent > 0 ? Ink.gapText : Ink.text)
                    .padding(.horizontal, 6)
                    .frame(height: tall)
                    // Die Linie setzt hinter der Zahl aus.
                    .background(Ink.figure)
            }
            if isOnChest(place) {
                Text(legendText).font(.footnote.weight(.semibold)).lineLimit(1)
                    .foregroundStyle(label.legend == .wider ? Ink.gapText : Ink.text)
            }
        }
        .frame(width: wide)
        .fixedSize(horizontal: false, vertical: true)
        .offset(x: (left.x + right.x) / 2 - wide / 2, y: left.y - tall / 2)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func figure(_ place: FigurePlace) -> some View {
        if let story {
            // Nur die Schultern tragen ein Zeichen; die Taille steht ruhig in ihrer Zeile.
            let sides = LineGap.Sides(shoulders: story.sides.shoulders)
            let width: CGFloat = BoldHomeMath.lineWidth(place)
            GrowingGap(id: photoID, storageKey: "formwerk.shown.home", ticks: sides.shoulders != .same) { part in
                ZStack {
                    GapFigure(first: story.first, newest: story.newest, sides: sides, firstOnlyAtHatch: true,
                              place: place, lineWidth: width, bodyColor: Ink.figure, part: part)
                    if sides.shoulders == .wider { widerLine(story, place, width: width).opacity(Double(part)) }
                }
            }
        } else {
            TemplateFigure(place: place)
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
        let anchor: CGPoint = BoldHomeMath.anchor(story.newest, at: row, place: place)
        // Der Strich endet außen am Blau, statt es zu durchschneiden.
        let edge: CGFloat = showsGap ? (BoldHomeMath.lineWidth(place) + BoldHomeMath.bandExtra) / 2 : 0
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

    /// Links vom Kopf: wessen Linie das ist. Auf einer Höhe mit der Beschriftung rechts, ohne Strich.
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

    /// „Verglichen mit 18. November“, für die Zeile unter der Überschrift.
    var line: String { title + " " + day }

    var isCompared: Bool {
        if case .compared = self { return true }
        return false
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

    var isEmpty: Bool { change == nil && legend == .same }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let change {
                Text(T("measure.shoulders")).font(.subheadline)
                strong(change.phrase(.shoulders)).monospacedDigit()
                    .foregroundStyle(change.percent > 0 ? Ink.gapText : Ink.text)
            }
            if legend == .wider { strong(T("legend.wider")).foregroundStyle(Ink.gapText) }
            if legend == .narrower { strong(T("legend.narrower")) }
        }
        .foregroundStyle(Ink.text)
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    /// Lieber etwas kleiner in einer Zeile als hoch gestapelt neben dem Kopf; erst danach bricht der Text um.
    private func strong(_ text: String) -> some View {
        ViewThatFits(in: .horizontal) {
            Text(text).font(.body.weight(.semibold)).lineLimit(1)
            Text(text).font(.subheadline.weight(.semibold)).lineLimit(1)
            Text(text).font(.footnote.weight(.semibold)).lineLimit(1)
            Text(text).font(.body.weight(.semibold)).fixedSize(horizontal: false, vertical: true)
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
