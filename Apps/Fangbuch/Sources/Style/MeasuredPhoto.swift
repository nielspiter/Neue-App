import SwiftUI
import UIKit
import PhotoCore

/// Maul und Schwanzende auf dem Foto, als Anteil von Breite und Höhe (0 bis 1, links oben ist 0). Kommt aus der Auswertung, auf dem
/// Foto stehen dort zwei Striche: So sieht man, was am Maßband abgelesen ist.
struct FishEnds: Codable, Equatable {
    var mouthX: Double
    var mouthY: Double
    var tailX: Double
    var tailY: Double

    enum CodingKeys: String, CodingKey {
        case mouthX = "mouth_x", mouthY = "mouth_y", tailX = "tail_x", tailY = "tail_y"
    }

    /// Nur, was glaubhaft ist: beide Punkte im Bild und weit genug auseinander. Lieber kein Strich als ein falscher (getestet).
    var checked: FishEnds? {
        guard [mouthX, mouthY, tailX, tailY].allSatisfy({ $0.isFinite && (0...1).contains($0) }) else { return nil }
        return hypot(tailX - mouthX, tailY - mouthY) >= 0.25 ? self : nil
    }
}

/// Ausschnitt und Striche eines Fangfotos. Reine Rechnung, getestet.
enum PhotoFrame {
    /// Lage des ganzen Bilds hinter der Fläche `box`: Es füllt sie, und der Fisch liegt in der Mitte, soweit das Bild reicht.
    static func rect(image: CGSize, box: CGSize, ends: FishEnds?) -> CGRect {
        guard image.width > 0, image.height > 0 else { return CGRect(origin: .zero, size: box) }
        let scale = max(box.width / image.width, box.height / image.height)
        let size = CGSize(width: image.width * scale, height: image.height * scale)
        let middle = CGPoint(x: CGFloat(ends.map { ($0.mouthX + $0.tailX) / 2 } ?? 0.5), y: CGFloat(ends.map { ($0.mouthY + $0.tailY) / 2 } ?? 0.5))
        let x = min(max(box.width / 2 - middle.x * size.width, box.width - size.width), 0)
        let y = min(max(box.height / 2 - middle.y * size.height, box.height - size.height), 0)
        return CGRect(origin: CGPoint(x: x, y: y), size: size)
    }

    /// Halbe Länge der Striche als Anteil der Fischlänge: so hoch wie die Schwanzflosse. Sie zeigen auf das Maßband, enden aber davor,
    /// damit die Zahl darauf lesbar bleibt.
    static let share: CGFloat = 0.095

    /// Halbe Länge eines Strichs in Punkten, kurz bis vor das Maßband.
    static func reach(_ ends: FishEnds, in rect: CGRect) -> CGFloat {
        hypot(CGFloat(ends.tailX - ends.mouthX) * rect.width, CGFloat(ends.tailY - ends.mouthY) * rect.height) * share
    }

    /// Je ein Strich durch Maul und Schwanzende, quer zum Fisch, nach beiden Seiten `reach` lang.
    static func marks(_ ends: FishEnds, in rect: CGRect, reach: CGFloat) -> [(from: CGPoint, to: CGPoint)] {
        let mouth = CGPoint(x: rect.minX + CGFloat(ends.mouthX) * rect.width, y: rect.minY + CGFloat(ends.mouthY) * rect.height)
        let tail = CGPoint(x: rect.minX + CGFloat(ends.tailX) * rect.width, y: rect.minY + CGFloat(ends.tailY) * rect.height)
        let long = hypot(tail.x - mouth.x, tail.y - mouth.y)
        guard long > 1 else { return [] }
        let across = CGPoint(x: -(tail.y - mouth.y) / long * reach, y: (tail.x - mouth.x) / long * reach)
        return [mouth, tail].map {
            (from: CGPoint(x: $0.x - across.x, y: $0.y - across.y), to: CGPoint(x: $0.x + across.x, y: $0.y + across.y))
        }
    }
}

/// Neue Gestaltung: Beide Striche reichen unter den Fisch, dort verbindet sie eine feine Linie. So gehören sie sichtbar zusammen. Wo das Maßband
/// liegt, nennt die Auswertung nicht; darum behauptet die Linie auch nicht, daran anzuliegen.
extension PhotoFrame {
    /// Abstand der Linie von der Achse des Fischs als Anteil seiner Länge: unter Bauch und Flossen, bei hohen Arten weiter unten (getestet).
    static func joinShare(_ species: FishSpecies) -> CGFloat { max(0.135, FishFigure.of(species).ratio * 0.34) }

    struct Bracket {
        let marks: [(from: CGPoint, to: CGPoint)]
        let line: (from: CGPoint, to: CGPoint)
    }

    /// `nil`, wenn die Linie nicht ganz im Bild läge: Dann bleiben die beiden kurzen Striche.
    static func bracket(_ ends: FishEnds, share: CGFloat, in rect: CGRect, box: CGSize) -> Bracket? {
        guard let mouth = spot(ends, share: 0, in: rect), let tail = spot(ends, share: 1, in: rect) else { return nil }
        let up: CGFloat = reach(ends, in: rect)
        let low: CGFloat = mouth.long * share
        func point(_ start: CGPoint, _ way: CGFloat) -> CGPoint {
            CGPoint(x: start.x + mouth.down.x * way, y: start.y + mouth.down.y * way)
        }
        let from = point(mouth.middle, low), to = point(tail.middle, low)
        let area = CGRect(origin: .zero, size: box).insetBy(dx: 2, dy: 4)
        guard area.contains(from), area.contains(to) else { return nil }
        // Die Striche stehen ein kleines Stück über die Linie hinaus, wie bei einem Maßpfeil.
        let past: CGFloat = low + 4
        let marks = [(from: point(mouth.middle, -up), to: point(mouth.middle, past)), (from: point(tail.middle, -up), to: point(tail.middle, past))]
        return Bracket(marks: marks, line: (from: from, to: to))
    }
}

/// Das Schonmaß im Foto: an welcher Stelle des Fischs es liegt, Maul ist 0, Schwanzende 1. Reine Rechnung, getestet.
struct PhotoMinimum: Equatable {
    let cm: Double
    let share: CGFloat
    let isBelow: Bool

    /// `nil` ohne Länge oder Schonmaß, und wenn eine Schätzung das Schonmaß berührt: Dann wäre eine Linie genauer als das Wissen.
    init?(info: LengthInfo, minSize: Double) {
        guard minSize > 0, let best = info.best, best > 0 else { return nil }
        if let span = info.span, span.contains(minSize) { return nil }
        cm = minSize
        share = CGFloat(minSize / best)
        isBelow = TapeMath.isBelow(info, minSize: minSize)
    }
}

extension PhotoFrame {
    /// Liegen Maul und Schwanzende im sichtbaren Ausschnitt? Nur dann lässt sich im Foto etwas ablesen.
    static func shows(_ ends: FishEnds, image: CGSize, box: CGSize) -> Bool {
        let frame = rect(image: image, box: box, ends: ends)
        let area = CGRect(origin: .zero, size: box)
        let mouth = CGPoint(x: frame.minX + CGFloat(ends.mouthX) * frame.width, y: frame.minY + CGFloat(ends.mouthY) * frame.height)
        let tail = CGPoint(x: frame.minX + CGFloat(ends.tailX) * frame.width, y: frame.minY + CGFloat(ends.tailY) * frame.height)
        return area.contains(mouth) && area.contains(tail)
    }

    /// So weit läuft die Linie des Schonmaßes über den Fisch hinaus, als Anteil der Fischlänge: bis an die Teilung des Maßbands,
    /// aber nicht über seine Ziffern.
    static let minimumShare: CGFloat = 0.15

    /// Eine Stelle auf dem Fisch (Maul 0, Schwanzende 1) und die Richtung quer zu ihm: bei liegendem Fisch nach unten, bei stehendem
    /// nach links. `nil`, wenn beide Enden aufeinanderliegen.
    private static func spot(_ ends: FishEnds, share: CGFloat, in rect: CGRect) -> (middle: CGPoint, down: CGPoint, long: CGFloat)? {
        let mouth = CGPoint(x: rect.minX + CGFloat(ends.mouthX) * rect.width, y: rect.minY + CGFloat(ends.mouthY) * rect.height)
        let tail = CGPoint(x: rect.minX + CGFloat(ends.tailX) * rect.width, y: rect.minY + CGFloat(ends.tailY) * rect.height)
        let along = CGPoint(x: tail.x - mouth.x, y: tail.y - mouth.y)
        let long = hypot(along.x, along.y)
        guard long > 1 else { return nil }
        let middle = CGPoint(x: mouth.x + along.x * share, y: mouth.y + along.y * share)
        let across = CGPoint(x: -along.y / long, y: along.x / long)
        let isLying = abs(across.y) >= abs(across.x)
        let turns = isLying ? across.y < 0 : across.x > 0
        let down = turns ? CGPoint(x: -across.x, y: -across.y) : across
        return (middle, down, long)
    }

    /// Linie des Schonmaßes vom Bildrand über den Fisch bis vor die Ziffern des Maßbands und die Mitte ihres Schilds; `nil`, wenn sie
    /// neben dem Bild läge. `scale` = wie viel größer als üblich das Schild ist.
    static func minimumLine(_ ends: FishEnds, share: CGFloat, in rect: CGRect, box: CGSize,
                            scale: CGFloat = 1) -> (from: CGPoint, to: CGPoint, label: CGPoint)? {
        guard let place = Self.spot(ends, share: share, in: rect) else { return nil }
        let middle = place.middle, down = place.down
        guard CGRect(origin: .zero, size: box).insetBy(dx: 4, dy: 4).contains(middle) else { return nil }
        let reach = box.width + box.height
        let below = place.long * minimumShare
        let from = CGPoint(x: middle.x - down.x * reach, y: middle.y - down.y * reach)
        let to = CGPoint(x: middle.x + down.x * below, y: middle.y + down.y * below)
        let room = labelRoom(scale)
        // Das Schild sitzt auf der Linie: bei liegendem Fisch am oberen Rand, bei stehendem am rechten.
        guard abs(down.y) >= abs(down.x) else {
            let right = box.width - room.width
            return (from, to, CGPoint(x: right, y: middle.y + (right - middle.x) * down.y / down.x))
        }
        let top = room.height
        let x = middle.x + (top - middle.y) * down.x / down.y
        let least = min(room.width, box.width / 2)
        return (from, to, CGPoint(x: min(max(x, least), box.width - least), y: top))
    }

    /// Schild bei sehr großer Schrift: am unteren Bildrand unter dem Maßband, dort verdeckt es weder Fisch noch Hand. Die Linie zeigt von oben darauf.
    /// `nil` bei stehendem Fisch und wenn zwischen Maßband und Bildrand kein Platz ist: Dann steht es wie sonst auf der Linie.
    static func lowLabel(_ ends: FishEnds, share: CGFloat, in rect: CGRect, box: CGSize, scale: CGFloat) -> CGPoint? {
        guard let place = Self.spot(ends, share: share, in: rect) else { return nil }
        let middle = place.middle, down = place.down
        guard abs(down.y) >= abs(down.x) else { return nil }
        let half = 14 * scale
        let y = box.height - half - 3
        let tapeEnd = middle.y + down.y * place.long * (minimumShare + tapeShare)
        guard y - half >= tapeEnd else { return nil }
        let x = middle.x + (y - middle.y) * down.x / down.y
        let least = min(labelRoom(scale).width, box.width / 2)
        return CGPoint(x: min(max(x, least), box.width - least), y: y)
    }

    /// Vom Ende der Linie bis zur Unterkante des Maßbands, als Anteil der Fischlänge.
    static let tapeShare: CGFloat = 0.05

    /// Die vier Ecken der geschätzten Spanne: so hoch wie die Linie des Schonmaßes, von der kürzesten bis zur längsten Länge.
    static func spanCorners(_ ends: FishEnds, shares: ClosedRange<CGFloat>, in rect: CGRect, box: CGSize) -> [CGPoint] {
        guard let low = Self.spot(ends, share: shares.lowerBound, in: rect),
              let high = Self.spot(ends, share: shares.upperBound, in: rect) else { return [] }
        let up = box.width + box.height
        let below = low.long * minimumShare
        func point(_ start: CGPoint, _ way: CGFloat) -> CGPoint {
            CGPoint(x: start.x + low.down.x * way, y: start.y + low.down.y * way)
        }
        return [point(low.middle, -up), point(high.middle, -up), point(high.middle, below), point(low.middle, below)]
    }

    /// Lage der geschätzten Spanne auf dem Fisch, das Schwanzende ist 1; `nil` ohne Schätzung.
    static func spanShares(_ info: LengthInfo) -> ClosedRange<CGFloat>? {
        guard let span = info.span, let best = info.best, best > 0 else { return nil }
        return CGFloat(span.lowerBound / best)...CGFloat(span.upperBound / best)
    }

    /// Abstand der Schildmitte zum Rand: halbe Breite samt Seitenrand, halbe Höhe samt Luft.
    static func labelRoom(_ scale: CGFloat) -> CGSize { CGSize(width: 70 * scale + 8, height: 14 * scale + 10) }
}

/// Das eigene Foto über die volle Breite, der Fisch ganz und in der Mitte, mit kurzen Strichen an Maul und Schwanzende, wenn sie bekannt
/// sind. Mit `minimum` läuft das Schonmaß als einzige lange Linie über den Fisch bis an das Maßband, mit `span` liegt die geschätzte
/// Spanne als graues Band dahinter.
struct MeasuredPhoto: View {
    let image: UIImage
    var ends: FishEnds? = nil
    let height: CGFloat
    var minimum: PhotoMinimum? = nil
    var span: ClosedRange<CGFloat>? = nil
    /// Feste Lage des Bilds (neue Gestaltung); `nil` = es füllt die Fläche, der Fisch in der Mitte.
    var frame: CGRect? = nil
    /// Neue Gestaltung: Linie unter dem Fisch, die beide Striche verbindet; `nil` = keine.
    var join: CGFloat? = nil

    var body: some View {
        GeometryReader { geo in
            let rect = frame ?? PhotoFrame.rect(image: image.size, box: geo.size, ends: ends)
            ZStack(alignment: .topLeading) {
                Image(uiImage: image)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: rect.width, height: rect.height)
                    .offset(x: rect.minX, y: rect.minY)
                if let ends {
                    if let span { SpanBand(ends: ends, shares: span, rect: rect, box: geo.size) }
                    EndMarks(ends: ends, rect: rect, join: join)
                    if let minimum {
                        MinimumMark(ends: ends, minimum: minimum, rect: rect, box: geo.size)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
            .clipped()
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Das Foto bei großer Schrift: so hoch wie üblich, aber niedriger, wenn die Worte darunter (`below`) sonst nicht ganz über der festen
/// Leiste stünden. Liegen Maul und Schwanzende dann nicht mehr beide im Bild, fallen die Striche weg.
struct FoldPhoto: View {
    @Environment(\.fangFold) private var fold
    let image: UIImage
    let ends: FishEnds?
    let usual: CGFloat
    let least: CGFloat
    let below: CGFloat
    var minimum: PhotoMinimum? = nil
    var span: ClosedRange<CGFloat>? = nil
    var join: CGFloat? = nil

    var body: some View {
        let height = FangFold.photo(usual: usual, least: least, below: below, fold: fold)
        let box = CGSize(width: FangScreen.bounds.width, height: height)
        let isWhole = ends.map { PhotoFrame.shows($0, image: image.size, box: box) } ?? false
        let keepsEnds = height >= usual || isWhole
        MeasuredPhoto(image: image, ends: keepsEnds ? ends : nil, height: height, minimum: minimum, span: span, join: join)
    }
}

/// Die beiden Striche. Weiß mit dunklem Rand, damit sie auf Gras, Matte und Kies zu sehen sind.
struct EndMarks: View {
    let ends: FishEnds
    /// Lage des ganzen Bilds; `nil` = es füllt die Fläche genau.
    var rect: CGRect? = nil
    var join: CGFloat? = nil

    var body: some View {
        Canvas { context, size in
            let frame = rect ?? CGRect(origin: .zero, size: size)
            let reach = PhotoFrame.reach(ends, in: frame)
            let bracket = join.flatMap { PhotoFrame.bracket(ends, share: $0, in: frame, box: size) }
            if let bracket {
                var thin = Path()
                thin.move(to: bracket.line.from)
                thin.addLine(to: bracket.line.to)
                context.stroke(thin, with: .color(.black.opacity(0.35)), lineWidth: 3)
                context.stroke(thin, with: .color(.white), lineWidth: 1)
            }
            for mark in bracket?.marks ?? PhotoFrame.marks(ends, in: frame, reach: reach) {
                var line = Path()
                line.move(to: mark.from)
                line.addLine(to: mark.to)
                context.stroke(line, with: .color(.black.opacity(0.35)), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                context.stroke(line, with: .color(.white), style: StrokeStyle(lineWidth: 2, lineCap: .round))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Die geschätzte Spanne im Foto: ein durchscheinendes graues Band mit feinen Kanten, dort liegt das Schwanzende.
struct SpanBand: View {
    let ends: FishEnds
    let shares: ClosedRange<CGFloat>
    let rect: CGRect
    let box: CGSize

    var body: some View {
        Canvas { context, _ in
            let corners = PhotoFrame.spanCorners(ends, shares: shares, in: rect, box: box)
            guard corners.count == 4 else { return }
            var area = Path()
            area.addLines(corners)
            area.closeSubpath()
            context.fill(area, with: .color(Color(white: 0.88).opacity(0.42)))
            for (start, end) in [(corners[0], corners[3]), (corners[1], corners[2])] {
                var edge = Path()
                edge.move(to: start)
                edge.addLine(to: end)
                context.stroke(edge, with: .color(.white.opacity(0.85)), lineWidth: 1)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Das Schonmaß im Foto: eine Linie mit Schild „Schonmaß 26 cm“, rot nur, wenn der Fisch sicher darunter liegt.
struct MinimumMark: View {
    let ends: FishEnds
    let minimum: PhotoMinimum
    let rect: CGRect
    let box: CGSize

    /// Auf dem Foto immer das kräftige Rot, auch im Dunkelmodus.
    private static let red = Color(red: 0.776, green: 0.157, blue: 0.157)
    /// Wächst mit der Schrift, aber nur so weit, dass das Schild den Fisch nicht verdeckt.
    @ScaledMetric(relativeTo: .body) private var textSize: CGFloat = 13
    @Environment(\.dynamicTypeSize) private var typeSize
    /// So groß passt das Schild noch unter das Maßband.
    private static let lowSize: CGFloat = 19

    /// Platz unter dem Maßband, nur bei sehr großer Schrift gesucht: Oben läge das Schild über der Hand am Fisch.
    private func low(_ size: CGFloat) -> CGPoint? {
        guard typeSize.isAccessibilitySize else { return nil }
        return PhotoFrame.lowLabel(ends, share: minimum.share, in: rect, box: box, scale: size / 13)
    }

    var body: some View {
        // Gibt das Foto bei großer Schrift nach, bleibt das Schild oben so klein, dass der Fischrücken frei ist.
        let largest: CGFloat = typeSize.isAccessibilitySize && box.height < 200 ? 16 : 23
        let usual: CGFloat = min(max(textSize, 12), largest)
        let low: CGPoint? = self.low(Self.lowSize)
        let size: CGFloat = low == nil ? usual : Self.lowSize
        let scale = size / 13
        if let place = PhotoFrame.minimumLine(ends, share: minimum.share, in: rect, box: box, scale: scale) {
            ZStack(alignment: .topLeading) {
                Canvas { context, _ in
                    var line = Path()
                    line.move(to: place.from)
                    line.addLine(to: place.to)
                    context.stroke(line, with: .color(edge), lineWidth: 4)
                    context.stroke(line, with: .color(tint), lineWidth: 2)
                }
                Text(T("board.a11y.min", CatchInsights.cm(minimum.cm).glued))
                    .font(.system(size: size, weight: .semibold))
                    .foregroundStyle(minimum.isBelow ? Color.white : Color.black)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 10)
                    .frame(height: 28 * scale)
                    .background(Capsule().fill(tint))
                    .frame(width: (PhotoFrame.labelRoom(scale).width - 8) * 2)
                    .position(low ?? place.label)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    private var tint: Color { minimum.isBelow ? Self.red : .white }
    private var edge: Color { minimum.isBelow ? .white.opacity(0.7) : .black.opacity(0.35) }
}

/// Fang mit Foto als Hauptbild: Fisch, Maßband und Schonmaß in einem Bild, darunter links die Art, rechts die Länge.
struct MeasuredHero<Head: View>: View {
    let image: UIImage
    let ends: FishEnds
    let info: LengthInfo
    var minSize: Double = 0
    let height: CGFloat
    /// Woher die Länge kommt.
    let note: String
    /// Weg zum Nachmessen, `nil` = keiner.
    var action: (() -> Void)? = nil
    /// Die Zahl führt zum Nachmessen; sonst steht unter der Art ein Knopf.
    var tapsNumber = false
    var noteTint: Color = FangStyle.sub
    /// Neue Gestaltung: nur die Striche an Maul und Schwanzende, das Schonmaß steht in der Antwort.
    var isPlain = false
    var join: CGFloat? = nil
    /// „Nachmessen“ immer als Wort unter der Länge (neue Gestaltung).
    var saysMeasure = false
    var urgesMeasure = false
    @ViewBuilder let head: Head

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Das Foto selbst ist stumm, darum trägt die Hülle die Ansage.
            ZStack {
                MeasuredPhoto(image: image, ends: ends, height: height, minimum: isPlain ? nil : PhotoMinimum(info: info, minSize: minSize),
                              span: isPlain ? nil : PhotoFrame.spanShares(info), join: join)
            }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(HangingFish.spoken(info, minSize: minSize))
            HeroWords(info: info, note: note, action: action, tapsNumber: tapsNumber, saysMeasure: saysMeasure,
                      urgesMeasure: urgesMeasure, noteTint: noteTint) { head }
        }
    }
}

/// Unter dem Foto: links die Art mit „Nachmessen“, rechts die Länge in einer Zeile.
struct HeroWords<Head: View>: View {
    let info: LengthInfo
    let note: String
    var action: (() -> Void)? = nil
    var tapsNumber = false
    /// „Nachmessen“ steht rechts unter der Länge: bei einer Schätzung als Knopf, nach eigener Messung nur als Wort.
    var saysMeasure = false
    /// Nachmessen ist der nächste Schritt: derselbe Knopf an derselben Stelle auf voller Fläche.
    var urgesMeasure = false
    private var isButton: Bool { urgesMeasure || info.span != nil }
    var noteTint: Color = FangStyle.sub
    @ViewBuilder let head: Head

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                head
                if let action, !tapsNumber, !saysMeasure { MeasureAgainButton(action: action) }
            }
            .padding(.top, 8)
            // Ein langer Name wird kleiner, die Länge behält ihren Platz.
            .frame(minWidth: 140, maxWidth: .infinity, alignment: .leading)
            VStack(alignment: .trailing, spacing: 0) {
                LengthNumber(info: info, size: info.span == nil ? CardLayout.measured : CardLayout.guessed, note: note,
                             action: tapsNumber && !saysMeasure ? action : nil)
                if !note.isEmpty {
                    Text(note)
                        .font(FangStyle.font(15))
                        .foregroundStyle(noteTint)
                        .multilineTextAlignment(.trailing)
                }
                if let action, saysMeasure { measureWord(action) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .layoutPriority(1)
        }
        .padding(.horizontal, FangStyle.gutter)
        .padding(.top, 8)
        // Art und Länge teilen sich die Breite. Ab den Bedienungshilfen-Größen stehen sie untereinander (`largeTop`).
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
    }

    /// 44 Punkte Tippfläche, dicht unter der Herkunft der Länge.
    private func measureWord(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(T("result.measure.action"))
                .font(FangStyle.font(15, .semibold))
                .foregroundStyle(urgesMeasure ? FangStyle.onChartreuse : FangStyle.chartreuse)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, isButton ? 16 : 0)
                .frame(minHeight: isButton ? 36 : 20)
                .background { if isButton { Capsule().fill(urgesMeasure ? FangStyle.chartreuse : FangStyle.petrolSoft) } }
                .frame(minWidth: 44, minHeight: 44, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        // Der leere Teil der Tippfläche zählt nicht als Abstand zu den Worten darüber und darunter.
        .padding(.vertical, isButton ? -4 : -12)
    }
}
