import SwiftUI
import PhotoCore

/// Kleiner Reiter am Rand des aufgeschlagenen Buchs: In diesem Buch gibt es eine Markierung, Notiz oder ein Lesezeichen.
struct BookTab: Hashable {
    /// Platz in `Bible.books`.
    let book: Int
    /// Index in `MarkColor.all`, -1 = Notiz oder Lesezeichen ohne Farbe.
    let color: Int

    /// Je Buch und Farbe ein Reiter, in Bibel-Reihenfolge.
    static func make(_ marks: [VerseMark]) -> [BookTab] {
        var seen: Set<BookTab> = []
        for mark in marks where !mark.isEmpty {
            guard let index = Bible.order[mark.book] else { continue }
            seen.insert(BookTab(book: index, color: mark.isHighlighted ? min(mark.colorIndex, MarkColor.all.count - 1) : -1))
        }
        return seen.sorted { ($0.book, $0.color) < ($1.book, $1.color) }
    }
}

/// Zeichenwege des aufgeschlagenen Buchs (reine Rechnung, getestet): 66 Blätter, eines je Buch der Bibel. Links liegen
/// die Bücher vor der aufgeschlagenen Stelle, rechts die danach; das aktuelle Blatt steht.
enum BookFan {
    static let count = 66
    /// So nah am Falz werden die Blätter zusammengehalten.
    private static let edge: CGFloat = 10

    struct Leaf {
        let start: CGPoint
        let control1: CGPoint
        let control2: CGPoint
        let end: CGPoint

        var path: Path {
            var p = Path()
            p.move(to: start)
            p.addCurve(to: end, control1: control1, control2: control2)
            return p
        }
    }

    /// Grundlinie, auf der beide Stapel liegen.
    static func base(_ size: CGSize) -> CGFloat { size.height - 8 }

    /// Abstand zweier Blätter am Rand.
    static func step(_ size: CGSize) -> CGFloat { size.height * 0.5 / CGFloat(count - 1) }

    /// Liegendes Blatt des Buchs `index`, wenn beim Buch `current` aufgeschlagen ist.
    static func lying(_ index: Int, current: Int, size: CGSize) -> Leaf {
        let isLeft = index < current
        let place = CGFloat(isLeft ? index : count - 1 - index)
        let side: CGFloat = isLeft ? -1 : 1
        let center = size.width / 2
        let bulge = size.height * 0.16
        let y = base(size) - place * step(size)
        let half = center - edge - place * step(size) * 0.18
        return Leaf(start: CGPoint(x: center, y: base(size) + 3),
                    control1: CGPoint(x: center + side * half * 0.05, y: y - bulge),
                    control2: CGPoint(x: center + side * half * 0.42, y: y - bulge * 0.95),
                    end: CGPoint(x: center + side * half, y: y))
    }

    /// Stehendes Blatt: eines neigt sich zur leereren Seite, bei mehreren stehen sie wie ein Fächer.
    static func standing(_ slot: Int, of total: Int, current: Int, size: CGSize) -> Leaf {
        let lean: CGFloat
        let top: CGFloat
        if total <= 1 {
            lean = current < count / 2 ? 0.21 : -0.21
            top = 0.02
        } else if total == 2 {
            lean = slot == 0 ? -0.22 : 0.22
            top = 0.08
        } else {
            lean = [-0.24, 0.02, 0.25][min(max(0, slot), 2)]
            top = [0.12, 0.0, 0.14][min(max(0, slot), 2)]
        }
        let center = size.width / 2
        let reach = lean * size.width
        let bottom = base(size)
        return Leaf(start: CGPoint(x: center, y: bottom + 3),
                    control1: CGPoint(x: center + reach * 0.02, y: bottom - size.height * 0.38),
                    control2: CGPoint(x: center + reach * 0.24, y: bottom - size.height * 0.62),
                    end: CGPoint(x: center + reach, y: size.height * top + 2))
    }

    /// Welches Buch liegt unter dem Finger? Über den Stapeln gilt das stehende Blatt. Die Blätter liegen nur etwa 1 pt
    /// auseinander: Ein begonnenes Buch in Fingernähe geht vor.
    static func book(at point: CGPoint, size: CGSize, current: Int, started: Set<Int>) -> Int {
        let center = size.width / 2
        let isLeft = point.x < center
        let lying = isLeft ? Array(0..<current) : Array((current + 1)..<count)
        func height(_ index: Int) -> CGFloat {
            // Höhe des Blatts an dieser Stelle: Punkt der Kurve, der dem Finger seitlich am nächsten liegt.
            let leaf = self.lying(index, current: current, size: size)
            var best = leaf.end
            for i in 0...20 {
                let p = self.point(on: leaf, at: CGFloat(i) / 20)
                if abs(p.x - point.x) < abs(best.x - point.x) { best = p }
            }
            return best.y
        }
        let spots = lying.map { (index: $0, distance: abs(height($0) - point.y)) }
        guard let nearest = spots.min(by: { $0.distance < $1.distance }), nearest.distance <= 22 else { return current }
        let begun = spots.filter { $0.distance <= 12 && started.contains($0.index) }
        return begun.min { $0.distance < $1.distance }?.index ?? nearest.index
    }

    /// Höchstens drei Stellen, je Buch eine, in Bibel-Reihenfolge.
    static func oneForEachBook(_ places: [ChapterRef]) -> [ChapterRef] {
        var seen: Set<String> = []
        let unique = places.filter { Bible.order[$0.book] != nil && seen.insert($0.book).inserted }
        return unique.prefix(3).sorted { (Bible.order[$0.book] ?? 0) < (Bible.order[$1.book] ?? 0) }
    }

    /// Zusammenhängende Stücke gelesener Blätter.
    static func runs(_ filled: Set<Int>, count: Int) -> [Range<Int>] {
        var result: [Range<Int>] = []
        for i in filled.sorted() where i >= 0 && i < count {
            if let last = result.last, last.upperBound == i {
                result[result.count - 1] = last.lowerBound..<(i + 1)
            } else {
                result.append(i..<(i + 1))
            }
        }
        return result
    }

    static func point(on leaf: Leaf, at t: CGFloat) -> CGPoint {
        let u = 1 - t
        let a = u * u * u, b = 3 * u * u * t, c = 3 * u * t * t, d = t * t * t
        let x1 = a * leaf.start.x + b * leaf.control1.x
        let x2 = c * leaf.control2.x + d * leaf.end.x
        let y1 = a * leaf.start.y + b * leaf.control1.y
        let y2 = c * leaf.control2.y + d * leaf.end.y
        return CGPoint(x: x1 + x2, y: y1 + y2)
    }
}

/// Das aufgeschlagene Buch (Markenzeichen): 66 Blätter, eines je Buch der Bibel. Gelesenes ist vom Falz her golden, das
/// stehende Blatt mit dem Lesebändchen zeigt, wo man gerade liest; bunte Reiter am Rand sind die eigenen Markierungen.
/// Mit mehreren Stellen (Bezahlseite) stehen mehrere Blätter, jedes mit seinem Namen.
struct OpenBook: View, Animatable {
    let read: Set<ChapterRef>
    let places: [ChapterRef]
    /// Beschriftung am Lesebändchen; ohne Angabe die Stelle selbst.
    let label: String?
    let tabs: [BookTab]
    let height: CGFloat
    /// Einmaliges Vergolden (Begrüßung, „Tag geschafft“): 0 = noch nichts, 1 = alles, was gelesen ist.
    var sweep: Double
    /// Tipp auf ein Blatt öffnet das Buch (nur auf „Ich“).
    let onOpen: ((ChapterRef) -> Void)?
    /// So weit hängt das Lesebändchen unter dem Einband heraus.
    private let drop: CGFloat = 20

    init(read: Set<ChapterRef>, places: [ChapterRef], label: String? = nil, tabs: [BookTab] = [], height: CGFloat = 128,
         sweep: Double = 1, onOpen: ((ChapterRef) -> Void)? = nil) {
        self.read = read
        self.places = BookFan.oneForEachBook(places)
        self.label = label
        self.tabs = tabs
        self.height = height
        self.sweep = sweep
        self.onOpen = onOpen
    }

    var animatableData: Double {
        get { sweep }
        set { sweep = newValue }
    }

    private var indices: [Int] { places.compactMap { Bible.order[$0.book] } }
    /// Hier ist das Buch aufgeschlagen.
    private var current: Int { indices.first ?? 0 }
    private var isFan: Bool { places.count > 1 }

    var body: some View {
        let fractions = Shelf.fractions(read: read)
        ZStack(alignment: .top) {
            Canvas { context, size in
                draw(&context, size: CGSize(width: size.width, height: height), fractions: fractions)
            }
            .frame(height: height + drop + 2)
            .contentShape(Rectangle())
            .overlay {
                if onOpen != nil { tapArea }
            }
            if isFan { names } else { ribbonName }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("shelf.label", fractions.filter { $0 >= 1 }.count, Bible.books.count))
        .accessibilityValue(spokenValue(fractions))
        .accessibilityAddTraits(onOpen == nil ? [] : .isButton)
        .accessibilityAction { open(current) }
    }

    private var tapArea: some View {
        GeometryReader { geo in
            Color.clear
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in
                    let started = Set(read.compactMap { Bible.order[$0.book] })
                    let size = CGSize(width: geo.size.width, height: height)
                    open(BookFan.book(at: tap.location, size: size, current: current, started: started))
                })
        }
    }

    /// Name rechts neben dem Lesebändchen, das genau in der Mitte hängt.
    @ViewBuilder
    private var ribbonName: some View {
        if let place = places.first {
            HStack(spacing: 0) {
                Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
                Text(label ?? place.label)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(2)
                    .minimumScaleFactor(0.7)
                    .padding(.leading, 13)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, height + 3)
        }
    }

    /// Bei mehreren stehenden Blättern steht der Name über jeder Spitze.
    private var names: some View {
        GeometryReader { geo in
            let size = CGSize(width: geo.size.width, height: height)
            ForEach(places.indices, id: \.self) { slot in
                let tip = BookFan.standing(slot, of: places.count, current: current, size: size).end
                Text(places[slot].label)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(width: 124)
                    .position(x: tip.x, y: tip.y - 12)
            }
        }
        .frame(height: height)
        .dynamicTypeSize(...DynamicTypeSize.large)
    }

    /// Für VoiceOver: aufgeschlagenes Buch mit gelesenen Kapiteln.
    private func spokenValue(_ fractions: [Double]) -> String {
        guard !places.isEmpty, Bible.books.indices.contains(current), fractions.indices.contains(current) else { return "" }
        let book = Bible.books[current]
        let done = Int((fractions[current] * Double(book.chapters)).rounded())
        return T("shelf.value", book.name, done, book.chapters)
    }

    private func open(_ index: Int) {
        guard let onOpen, Bible.books.indices.contains(index) else { return }
        Haptics.tick()
        onOpen(Shelf.nextChapter(in: Bible.books[index].code, read: read))
    }

    // MARK: Zeichnen

    private func share(_ index: Int, _ fractions: [Double]) -> CGFloat {
        guard fractions.indices.contains(index), fractions[index] > 0 else { return 0 }
        // Auch ein einziges gelesenes Kapitel ist zu sehen.
        return CGFloat(max(0.08, fractions[index]) * Shelf.sweepShare(sweep, index: index))
    }

    private func draw(_ context: inout GraphicsContext, size: CGSize, fractions: [Double]) {
        let up = indices
        let line = min(1.5, max(0.8, BookFan.step(size) * 0.62))
        let thin = StrokeStyle(lineWidth: line, lineCap: .round)
        let gilded = StrokeStyle(lineWidth: max(1.3, line + 0.2), lineCap: .butt)
        let lying = (0..<BookFan.count).filter { !up.contains($0) }

        for index in lying {
            let path = BookFan.lying(index, current: current, size: size).path
            context.stroke(path, with: .color(Palette.leafLine), style: thin)
        }
        for index in lying {
            let part = share(index, fractions)
            guard part > 0 else { continue }
            let path = BookFan.lying(index, current: current, size: size).path.trimmedPath(from: 0, to: part)
            context.stroke(path, with: .color(Palette.gold), style: gilded)
        }
        drawTabs(&context, size: size, up: up)

        // Einband
        var cover = Path()
        cover.move(to: CGPoint(x: 2, y: BookFan.base(size) + 5))
        cover.addLine(to: CGPoint(x: size.width - 2, y: BookFan.base(size) + 5))
        context.stroke(cover, with: .color(Palette.cover), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        for (slot, index) in up.enumerated() {
            let path = BookFan.standing(slot, of: up.count, current: current, size: size).path
            context.stroke(path, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            let part = share(index, fractions)
            if part > 0 {
                context.stroke(path.trimmedPath(from: 0, to: part), with: .color(Palette.gold), style: StrokeStyle(lineWidth: 2.6))
            }
        }
        if up.count == 1 {
            let top = BookFan.base(size) + 4
            let rect = CGRect(x: size.width / 2 - 4, y: top, width: 8, height: size.height + drop - top)
            context.fill(Ribbon().path(in: rect), with: .color(Palette.accent))
        }
    }

    /// Reiter außen am Blatt; mehrere Farben in einem Buch liegen nebeneinander.
    private func drawTabs(_ context: inout GraphicsContext, size: CGSize, up: [Int]) {
        var used: [Int: Int] = [:]
        for tab in tabs where !up.contains(tab.book) {
            let end = BookFan.lying(tab.book, current: current, size: size).end
            let number = used[tab.book, default: 0]
            guard number < 2 else { continue }
            used[tab.book] = number + 1
            let isLeft = tab.book < current
            let shift = CGFloat(number) * 8
            let x = isLeft ? end.x - 8 + shift : end.x - shift
            let rect = CGRect(x: x, y: end.y - 2.5, width: 8, height: 5)
            context.fill(Path(roundedRect: rect, cornerRadius: 1.5), with: .color(MarkColor.tab(tab.color)))
        }
    }
}

/// Die Blätter eines Buchs (oder die Tage eines Plans) als schmale Reihe: golden = gelesen, das Bändchen steckt an der
/// aktuellen Stelle, Reiter oben zeigen eigene Markierungen.
struct LeafStrip: View {
    let count: Int
    /// Gelesene Blätter (0-basiert).
    let filled: Set<Int>
    let current: Int?
    /// Blatt → Farbe der Markierung (-1 = ohne Farbe).
    var tabs: [Int: Int] = [:]
    var height: CGFloat = 16

    var body: some View {
        Canvas { context, size in draw(&context, width: size.width) }
            .frame(height: height + 13)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func draw(_ context: inout GraphicsContext, width: CGFloat) {
        guard count > 0 else { return }
        let gap: CGFloat = count <= 40 ? 1.5 : (count <= 90 ? 0.6 : 0)
        let leaf = (width - gap * CGFloat(count - 1)) / CGFloat(count)
        let top: CGFloat = 4
        let pitch = leaf + gap
        if gap == 0 {
            // Sehr viele Blätter: eine Fläche, Gelesenes als zusammenhängende Stücke.
            let whole = CGRect(x: 0, y: top, width: width, height: height)
            context.fill(Path(roundedRect: whole, cornerRadius: 1.5), with: .color(Palette.leaf))
            for run in BookFan.runs(filled, count: count) {
                let x = CGFloat(run.lowerBound) * pitch
                let part = CGRect(x: x, y: top, width: max(1.4, CGFloat(run.count) * pitch), height: height)
                context.fill(Path(part), with: .color(Palette.gold))
            }
        } else {
            for i in 0..<count {
                let rect = CGRect(x: CGFloat(i) * pitch, y: top, width: leaf, height: height)
                let color = filled.contains(i) ? Palette.gold : Palette.leaf
                context.fill(Path(roundedRect: rect, cornerRadius: min(1.5, leaf / 3)), with: .color(color))
            }
        }
        for (i, color) in tabs where i >= 0 && i < count && i != current {
            let rect = CGRect(x: CGFloat(i) * pitch + leaf / 2 - 1.5, y: 0, width: 3, height: 8)
            context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(MarkColor.tab(color)))
        }
        if let current, current >= 0, current < count {
            let middle = CGFloat(current) * pitch + leaf / 2
            let wide = min(8, max(6, leaf))
            let x = min(max(0, middle - wide / 2), width - wide)
            let rect = CGRect(x: x, y: top - 2, width: wide, height: height + 11)
            context.fill(Ribbon().path(in: rect.insetBy(dx: -1.2, dy: 0)), with: .color(Palette.paper))
            context.fill(Ribbon().path(in: rect), with: .color(Palette.accent))
        }
    }

}

/// Ein Blatt zum Abhaken: offen nur umrandet, gelesen golden mit Haken.
struct LeafMark: View {
    let done: Bool
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let factor = min(scale, 1.6)
        let shape = RoundedRectangle(cornerRadius: 2.5, style: .continuous)
        ZStack {
            shape.fill(done ? Palette.gold : Color.clear)
            shape.strokeBorder(done ? Palette.gold : Palette.ring, lineWidth: 1.5)
            if done {
                Image(systemName: "checkmark")
                    .font(.system(size: 9 * factor, weight: .bold))
                    .foregroundStyle(Palette.onGold)
            }
        }
        .frame(width: 16 * factor, height: 22 * factor)
        .accessibilityHidden(true)
    }
}

/// Farbiger Reiter einer Markierung (in Listen, wie am Rand des Buchs).
struct ColorTab: View {
    let index: Int

    var body: some View {
        RoundedRectangle(cornerRadius: 2, style: .continuous)
            .fill(MarkColor.tab(index))
            .frame(width: 13, height: 7)
    }
}

/// Ein Blatt mit Zahl (Tag eines Plans, Kapitel eines Buchs): gelesen golden, aktuell mit Lesebändchen.
struct LeafCell: View {
    let text: String
    let isDone: Bool
    let isCurrent: Bool
    var height: CGFloat = 48
    var fill: Color = .clear
    var outlined = false
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 4, style: .continuous) }
    private var ground: Color { isDone ? Palette.goldTint : fill }

    var body: some View {
        number
            .background(ground)
            .overlay(alignment: .bottom) {
                if isDone { Rectangle().fill(Palette.gold).frame(height: 4) }
            }
            .clipShape(shape)
            .overlay { rim }
            .overlay(alignment: .topTrailing) {
                if isCurrent {
                    Ribbon().fill(Palette.accent).frame(width: 9, height: 19).offset(x: -5, y: -5)
                }
            }
            .contentShape(Rectangle())
    }

    private var number: some View {
        Text(text)
            .font(.system(size: min(16 * scale, 24), weight: isCurrent ? .bold : .medium))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: height)
    }

    @ViewBuilder
    private var rim: some View {
        if isCurrent {
            shape.strokeBorder(Palette.accent, lineWidth: 1.5)
        } else if outlined && !isDone {
            shape.strokeBorder(Palette.leafLine, lineWidth: 1)
        }
    }
}
