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

/// Ein stehendes Blatt: ein Kapitel des Tages (oder ein Plan auf der Bezahlseite).
struct BookLeaf: Hashable {
    enum State: Hashable {
        /// Gelesen (golden), als Nächstes dran, noch offen, ohne Zustand (Bezahlseite, Thema).
        case read, now, open, plain
    }
    let ref: ChapterRef
    /// Steht über der Spitze; `nil` = ohne Beschriftung.
    var label: String?
    var state: State = .now

    /// Mehr Blätter nebeneinander wären nicht mehr zu treffen.
    static let most = 7

    /// Die Kapitel eines Plan-Tags als Blätter. Liegt der Tag in einem Buch, reichen die Zahlen; sonst trägt das erste Blatt
    /// jedes Buchs auch dessen Kürzel.
    static func day(_ chapters: [ChapterRef], now: ChapterRef?, isRead: (ChapterRef) -> Bool) -> [BookLeaf] {
        let shown = chapters.prefix(most)
        let oneBook = Set(shown.map(\.book)).count <= 1
        var last: String?
        var result: [BookLeaf] = []
        for ref in shown {
            let isFirst = ref.book != last
            last = ref.book
            let short = Bible.book(ref.book)?.shortName ?? ref.book
            let label = oneBook || !isFirst ? "\(ref.chapter)" : "\(short) \(ref.chapter)"
            result.append(BookLeaf(ref: ref, label: label, state: isRead(ref) ? .read : (ref == now ? .now : .open)))
        }
        return result
    }
}

/// Maße eines gezeichneten Buchs. `bodyHeight` ist die Höhe des Stapels, `size.height` die des ganzen Bildes bis zum Einband:
/// Stehende Blätter dürfen höher sein als der Stapel.
struct BookShape: Equatable {
    var size: CGSize
    var bodyHeight: CGFloat
    /// Wie weit die äußeren stehenden Blätter ausladen (Anteil der Breite).
    var spread: CGFloat = 0.38
    /// Oberkante des mittleren stehenden Blatts.
    var top: CGFloat = 66
}

/// Zeichenwege des aufgeschlagenen Buchs (reine Rechnung, getestet): 66 liegende Blätter, eines je Buch der Bibel. Links liegen
/// die Bücher vor der aufgeschlagenen Stelle, rechts das aufgeschlagene und die danach. Darüber stehen die Kapitel des Tages.
enum BookFan {
    static let count = 66
    /// Abstand zwischen dem Aufgehen zweier Blätter und Dauer eines Blatts („Tag geschafft“).
    static let stagger = 0.18
    static let leafTime = 0.5
    static let glowTime = 0.5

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
    static func base(_ shape: BookShape) -> CGFloat { shape.size.height - 8 }

    /// Abstand zweier Blätter am Rand.
    static func step(_ shape: BookShape) -> CGFloat { shape.bodyHeight * 0.62 / CGFloat(count - 1) }

    /// Liegendes Blatt des Buchs `index`, wenn beim Buch `current` aufgeschlagen ist.
    static func lying(_ index: Int, current: Int, shape: BookShape) -> Leaf {
        let isLeft = index < current
        let place = CGFloat(isLeft ? index : count - 1 - index)
        let side: CGFloat = isLeft ? -1 : 1
        let center = shape.size.width / 2
        let bulge = shape.bodyHeight * 0.2
        let lift = place * step(shape)
        let y = base(shape) - lift
        let half = center - 6 - lift * 0.25
        return Leaf(start: CGPoint(x: center, y: base(shape) + 3),
                    control1: CGPoint(x: center + side * half * 0.05, y: y - bulge),
                    control2: CGPoint(x: center + side * half * 0.42, y: y - bulge * 0.95),
                    end: CGPoint(x: center + side * half, y: y))
    }

    /// Stehendes Blatt: eines neigt sich zur leereren Seite, mehrere stehen gleichmäßig wie ein Fächer.
    /// `lift` 0 = noch im Falz, 1 = ganz aufgerichtet.
    static func standing(_ slot: Int, of total: Int, current: Int, shape: BookShape, lift: CGFloat = 1) -> Leaf {
        let place: CGFloat
        if total <= 1 {
            place = current < count / 2 ? 0.6 : -0.6
        } else {
            place = CGFloat(slot) / CGFloat(total - 1) * 2 - 1
        }
        let center = shape.size.width / 2
        let bottom = base(shape)
        let reach = place * shape.spread * shape.size.width * (0.3 + 0.7 * lift)
        let tip = shape.top + place * place * (shape.size.height - shape.top) * 0.2
        let rise = (bottom - tip) * lift
        return Leaf(start: CGPoint(x: center, y: bottom + 3),
                    control1: CGPoint(x: center + reach * 0.09, y: bottom - rise * 0.42),
                    control2: CGPoint(x: center + reach * 0.44, y: bottom - rise * 0.76),
                    end: CGPoint(x: center + reach, y: bottom - rise))
    }

    /// Dauer, bis alle Blätter aufgegangen sind.
    static func openingTime(_ total: Int) -> Double { Double(max(0, total - 1)) * stagger + leafTime }

    /// Bis hierher läuft `rise` bei „Tag geschafft“: erst gehen die Blätter auf, dann füllt sich der Fächer.
    static func fullRise(_ total: Int) -> Double { 1 + glowTime / openingTime(total) }

    /// Wie weit der Fächer golden gefüllt ist (0 bis 1).
    static func glow(_ rise: Double, of total: Int) -> Double { min(1, max(0, (rise - 1) * openingTime(total) / glowTime)) }

    /// Stand eines Blatts beim Fortschritt `rise` (0 bis 1): Eins nach dem anderen geht auf und schwingt leicht nach.
    static func lift(_ rise: Double, slot: Int, of total: Int) -> CGFloat {
        let t = rise * openingTime(total) - Double(slot) * stagger
        let p = min(1, max(0, t / leafTime)) - 1
        return CGFloat(1 + 2.2 * p * p * p + 1.2 * p * p)
    }

    /// Welches stehende Blatt (oder seine Zahl) liegt unter dem Finger?
    static func leaf(at point: CGPoint, of total: Int, current: Int, shape: BookShape) -> Int? {
        let spots = (0..<total).map { slot -> (slot: Int, distance: CGFloat) in
            let tip = standing(slot, of: total, current: current, shape: shape).end
            let isNear = point.y >= tip.y - 46 && point.y <= tip.y + 28
            return (slot, isNear ? abs(tip.x - point.x) : .infinity)
        }
        guard let nearest = spots.min(by: { $0.distance < $1.distance }), nearest.distance <= 24 else { return nil }
        return nearest.slot
    }

    /// Welches Buch liegt unter dem Finger? Über den Stapeln gilt das aufgeschlagene. Die Blätter liegen nur etwa 1 pt
    /// auseinander: Ein begonnenes Buch in Fingernähe geht vor.
    static func book(at point: CGPoint, shape: BookShape, current: Int, started: Set<Int>) -> Int {
        let isLeft = point.x < shape.size.width / 2
        let lying = isLeft ? Array(0..<current) : Array(current..<count)
        func height(_ index: Int) -> CGFloat {
            // Höhe des Blatts an dieser Stelle: Punkt der Kurve, der dem Finger seitlich am nächsten liegt.
            let leaf = self.lying(index, current: current, shape: shape)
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

    static let tabSize = CGSize(width: 10, height: 6)

    /// Plätze der Reiter außen am Buch, je Eintrag einer in derselben Reihenfolge. Jeder sitzt am Blatt seines Buchs; liegen
    /// Bücher so eng, dass sich Reiter berührten, rücken sie nach oben auseinander. Mehrere Farben eines Buchs stehen mit Abstand
    /// nebeneinander, von links nach rechts wie in der Liste auf „Ich“.
    static func tabRects(_ tabs: [BookTab], current: Int, shape: BookShape) -> [CGRect] {
        var result = Array(repeating: CGRect.zero, count: tabs.count)
        let floor = base(shape)
        let range = step(shape) * CGFloat(count - 1)
        for isLeft in [true, false] {
            let own = tabs.indices.filter { (tabs[$0].book < current) == isLeft }
            guard !own.isEmpty else { continue }
            let ends = Dictionary(uniqueKeysWithValues: Set(own.map { tabs[$0].book }).map { book in
                (book, lying(book, current: current, shape: shape).end)
            })
            // Von unten nach oben.
            let books = ends.keys.sorted { (ends[$0]?.y ?? 0) > (ends[$1]?.y ?? 0) }
            // Sehr viele Bücher: Die Reiter werden flacher, damit sie sich auch dann nicht berühren.
            let pitch = min(tabSize.height + 3, range / CGFloat(max(1, books.count - 1)))
            let height = min(tabSize.height, pitch * 0.7)
            var heights = books.map { ends[$0]?.y ?? floor }
            for i in heights.indices.dropFirst() { heights[i] = min(heights[i], heights[i - 1] - pitch) }
            var limit = floor - range
            for i in heights.indices.reversed() {
                heights[i] = max(heights[i], limit)
                limit = heights[i] + pitch
            }
            for (row, book) in books.enumerated() {
                let slots = own.filter { tabs[$0].book == book }
                let edge = ends[book]?.x ?? 0
                let pace = tabSize.width + 3
                let left = isLeft
                    ? max(0, edge - 6)
                    : min(shape.size.width - tabSize.width, edge - 4) - CGFloat(slots.count - 1) * pace
                for (column, slot) in slots.enumerated() {
                    result[slot] = CGRect(x: left + CGFloat(column) * pace, y: heights[row] - height / 2,
                                          width: tabSize.width, height: height)
                }
            }
        }
        return result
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

/// Das aufgeschlagene Buch (Markenzeichen): Unten liegen 66 Blätter, eines je Buch der Bibel, Gelesenes ist vom Falz her golden;
/// oben stehen die Kapitel des Tages. Das Lesebändchen zeigt, wo aufgeschlagen ist, bunte Reiter am Rand sind die eigenen
/// Markierungen.
struct OpenBook: View, Animatable {
    let read: Set<ChapterRef>
    let leaves: [BookLeaf]
    /// Hier ist das Buch aufgeschlagen.
    let place: ChapterRef
    /// Ganzer Bestand: goldene Linien im Stapel und bunte Reiter. Nur auf „Ich“, in „Dein Buch“ (dort erklärt) und in der
    /// Begrüßung; sonst zeigt das Buch allein die Blätter des Tages und versteht sich ohne Legende.
    var showsStock = true
    var tabs: [BookTab] = []
    var height: CGFloat = 282
    var bodyHeight: CGFloat = 106
    var spread: CGFloat = 0.38
    var top: CGFloat = 66
    var labelSize: CGFloat = 17
    /// Name rechts neben dem Lesebändchen.
    var ribbonLabel: String?
    /// So weit hängt das Lesebändchen unter dem Einband heraus (0 = ohne Bändchen).
    var drop: CGFloat = 20
    /// Einmaliges Vergolden der Stapel (Begrüßung): 0 = noch nichts, 1 = alles, was gelesen ist.
    var sweep: Double = 1
    /// Aufgehen der stehenden Blätter („Tag geschafft“): 0 = im Falz, 1 = alle stehen. Über 1 füllt sich der Fächer golden,
    /// bis `BookFan.fullRise` erreicht ist.
    var rise: Double = 1
    /// Tipp irgendwo auf das Buch.
    var onTap: (() -> Void)?
    /// Tipp auf ein Blatt schlägt es auf.
    var onOpen: ((ChapterRef) -> Void)?
    /// Auswahl beim Tipp auf ein stehendes Blatt (Lesen, Abhaken).
    var menu: ((BookLeaf) -> AnyView)?

    var animatableData: AnimatablePair<Double, Double> {
        get { AnimatablePair(sweep, rise) }
        set {
            sweep = newValue.first
            rise = newValue.second
        }
    }

    private var current: Int { Bible.order[place.book] ?? 0 }

    private func makeShape(_ width: CGFloat) -> BookShape {
        BookShape(size: CGSize(width: width, height: height), bodyHeight: bodyHeight, spread: spread, top: top)
    }

    var body: some View {
        let fractions = Shelf.fractions(read: read)
        ZStack(alignment: .top) {
            drawing(fractions)
            labels
            if ribbonLabel != nil { ribbonName }
            if let menu { menus(menu) }
        }
        .frame(maxWidth: .infinity)
    }

    private var isTappable: Bool { onTap != nil || onOpen != nil }

    private func drawing(_ fractions: [Double]) -> some View {
        Canvas { context, size in
            draw(&context, shape: makeShape(size.width), fractions: fractions)
        }
        .frame(height: height + drop)
        .overlay { if isTappable { tapArea } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("shelf.label", fractions.filter { $0 >= 1 }.count, Bible.books.count))
        .accessibilityValue(spokenValue(fractions))
        .accessibilityAddTraits(isTappable ? .isButton : [])
        .accessibilityAction {
            if let onTap { onTap() } else { onOpen?(place) }
        }
    }

    private var tapArea: some View {
        GeometryReader { geo in
            Color.clear
                .contentShape(Rectangle())
                .gesture(SpatialTapGesture().onEnded { tap in tapped(tap.location, width: geo.size.width) })
        }
    }

    private func tapped(_ point: CGPoint, width: CGFloat) {
        Haptics.tick()
        if let onTap { onTap(); return }
        guard let onOpen else { return }
        let shape = makeShape(width)
        if let slot = BookFan.leaf(at: point, of: leaves.count, current: current, shape: shape) {
            onOpen(leaves[slot].ref)
            return
        }
        let started = Set(read.compactMap { Bible.order[$0.book] })
        let index = BookFan.book(at: point, shape: shape, current: current, started: started)
        guard Bible.books.indices.contains(index) else { return }
        onOpen(index == current ? place : Shelf.nextChapter(in: Bible.books[index].code, read: read))
    }

    // MARK: Beschriftung

    /// Name rechts neben dem Lesebändchen, das genau in der Mitte hängt.
    private var ribbonName: some View {
        HStack(spacing: 0) {
            Color.clear.frame(maxWidth: .infinity, maxHeight: 1)
            Text(ribbonLabel ?? "")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.leading, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, height + 1)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    private var labels: some View {
        GeometryReader { geo in
            let shape = makeShape(geo.size.width)
            ForEach(leaves.indices, id: \.self) { slot in
                label(slot, shape: shape)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func label(_ slot: Int, shape: BookShape) -> some View {
        let leaf = leaves[slot]
        if let text = leaf.label {
            let lift = BookFan.lift(rise, slot: slot, of: leaves.count)
            let tip = BookFan.standing(slot, of: leaves.count, current: current, shape: shape, lift: lift).end
            Text(text)
                .font(.system(size: labelSize, weight: weight(leaf.state)))
                .foregroundStyle(color(leaf.state))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: labelWidth(shape))
                .position(x: tip.x, y: tip.y - 11 - labelSize * 0.36)
                .opacity(lift > 0.9 ? 1 : 0)
        }
    }

    private func labelWidth(_ shape: BookShape) -> CGFloat {
        guard leaves.count > 1 else { return 124 }
        return min(124, 2 * shape.spread * shape.size.width / CGFloat(leaves.count - 1) - 4)
    }

    private func weight(_ state: BookLeaf.State) -> Font.Weight {
        switch state {
        case .now: return .bold
        case .read: return .semibold
        case .open, .plain: return .medium
        }
    }

    private func color(_ state: BookLeaf.State) -> Color {
        switch state {
        case .now: return Palette.accent
        case .read: return Palette.ink
        case .open, .plain: return Palette.muted
        }
    }

    /// Unsichtbare Tippflächen über Zahl und Spitze jedes Blatts.
    private func menus(_ content: @escaping (BookLeaf) -> AnyView) -> some View {
        GeometryReader { geo in
            let shape = makeShape(geo.size.width)
            ForEach(leaves.indices, id: \.self) { slot in
                let leaf = leaves[slot]
                let tip = BookFan.standing(slot, of: leaves.count, current: current, shape: shape).end
                Menu {
                    content(leaf)
                } label: {
                    Color.clear.frame(width: 44, height: 68).contentShape(Rectangle())
                }
                .accessibilityLabel(leaf.ref.label)
                .accessibilityValue(leaf.state == .read ? T("week.read") : "")
                .position(x: tip.x, y: tip.y - 8)
            }
        }
        .frame(height: height)
    }

    /// Für VoiceOver: aufgeschlagenes Buch mit gelesenen Kapiteln, dazu die stehenden Blätter, wenn sie nicht selbst antippbar sind.
    private func spokenValue(_ fractions: [Double]) -> String {
        guard Bible.books.indices.contains(current), fractions.indices.contains(current) else { return "" }
        let book = Bible.books[current]
        let done = Int((fractions[current] * Double(book.chapters)).rounded())
        var parts = [T("shelf.value", book.name, done, book.chapters)]
        if menu == nil {
            for leaf in leaves where leaf.label != nil {
                parts.append(leaf.state == .read ? "\(leaf.ref.label) \(T("week.read"))" : leaf.ref.label)
            }
        }
        return parts.joined(separator: ", ")
    }

    // MARK: Zeichnen

    private func share(_ index: Int, _ fractions: [Double]) -> CGFloat {
        guard fractions.indices.contains(index), fractions[index] > 0 else { return 0 }
        // Auch ein einziges gelesenes Kapitel ist zu sehen.
        return CGFloat(max(0.08, fractions[index]) * Shelf.sweepShare(sweep, index: index))
    }

    private func draw(_ context: inout GraphicsContext, shape: BookShape, fractions: [Double]) {
        drawStacks(&context, shape: shape, fractions: fractions)
        if showsStock { drawTabs(&context, shape: shape) }
        let standing = leaves.indices.map { slot in
            BookFan.standing(slot, of: leaves.count, current: current, shape: shape, lift: BookFan.lift(rise, slot: slot, of: leaves.count))
        }
        let glow = BookFan.glow(rise, of: leaves.count)
        if glow > 0 { drawGlow(&context, standing: standing, glow: glow) }

        // Einband
        let bottom = BookFan.base(shape)
        var cover = Path()
        cover.move(to: CGPoint(x: 2, y: bottom + 5))
        cover.addLine(to: CGPoint(x: shape.size.width - 2, y: bottom + 5))
        context.stroke(cover, with: .color(Palette.cover), style: StrokeStyle(lineWidth: 3, lineCap: .round))

        for slot in leaves.indices { drawLeaf(&context, slot: slot, leaf: standing[slot]) }
        if drop > 0 {
            let rect = CGRect(x: shape.size.width / 2 - 4.5, y: bottom + 4, width: 9, height: drop + 4)
            context.fill(Ribbon().path(in: rect), with: .color(Palette.accent))
        }
    }

    /// Alle 66 Blätter liegen, auch das aufgeschlagene: So bleibt der Stapel ohne Lücke und jedes Buch behält seinen Reiter.
    private func drawStacks(_ context: inout GraphicsContext, shape: BookShape, fractions: [Double]) {
        let line = min(1.5, max(0.8, BookFan.step(shape) * 0.62))
        let thin = StrokeStyle(lineWidth: line, lineCap: .round)
        let gilded = StrokeStyle(lineWidth: line + 0.7, lineCap: .butt)
        for index in 0..<BookFan.count {
            let path = BookFan.lying(index, current: current, shape: shape).path
            context.stroke(path, with: .color(Palette.leafLine), style: thin)
        }
        guard showsStock else { return }
        for index in 0..<BookFan.count {
            let part = share(index, fractions)
            guard part > 0 else { continue }
            let path = BookFan.lying(index, current: current, shape: shape).path.trimmedPath(from: 0, to: part)
            context.stroke(path, with: .color(Palette.gold), style: gilded)
        }
    }

    private func drawLeaf(_ context: inout GraphicsContext, slot: Int, leaf: BookFan.Leaf) {
        let state = leaves[slot].state
        switch state {
        case .now:
            context.stroke(leaf.path, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 3.4, lineCap: .round))
        case .open:
            context.stroke(leaf.path, with: .color(Palette.accent.opacity(0.6)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        case .plain:
            context.stroke(leaf.path, with: .color(Palette.accent), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        case .read:
            // Beim Aufgehen zuerst blau, dann vom Falz her golden.
            let time = rise * BookFan.openingTime(leaves.count) - Double(slot) * BookFan.stagger
            let part = CGFloat(min(1, max(0, (time - 0.15) / 0.35)))
            let style = StrokeStyle(lineWidth: 3, lineCap: .round)
            if part < 1 { context.stroke(leaf.path, with: .color(Palette.accent), style: style) }
            if part > 0 { context.stroke(leaf.path.trimmedPath(from: 0, to: part), with: .color(Palette.gold), style: style) }
            if part >= 1 && leaves[slot].label != nil { drawTick(&context, tip: leaf.end) }
        }
    }

    /// Haken über der Zahl: Gelesenes ist nicht nur an der Farbe zu erkennen.
    private func drawTick(_ context: inout GraphicsContext, tip: CGPoint) {
        let y = tip.y - 16 - labelSize
        var tick = Path()
        tick.move(to: CGPoint(x: tip.x - 6, y: y))
        tick.addLine(to: CGPoint(x: tip.x - 1.8, y: y + 4.4))
        tick.addLine(to: CGPoint(x: tip.x + 6.4, y: y - 4.6))
        context.stroke(tick, with: .color(Palette.goldTick), style: StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
    }

    private func drawGlow(_ context: inout GraphicsContext, standing: [BookFan.Leaf], glow: Double) {
        guard standing.count > 1 else { return }
        for i in 0..<(standing.count - 1) {
            let a = standing[i], b = standing[i + 1]
            let middle = CGPoint(x: (a.end.x + b.end.x) / 2, y: (a.end.y + b.end.y) / 2 - 9)
            var area = a.path
            area.addQuadCurve(to: b.end, control: middle)
            area.addCurve(to: b.start, control1: b.control2, control2: b.control1)
            area.closeSubpath()
            let strength = (i % 2 == 0 ? 0.36 : 0.2) * glow
            context.fill(area, with: .color(Palette.glow.opacity(strength)))
        }
    }

    private func drawTabs(_ context: inout GraphicsContext, shape: BookShape) {
        let rects = BookFan.tabRects(tabs, current: current, shape: shape)
        for (tab, rect) in zip(tabs, rects) {
            context.fill(Path(roundedRect: rect, cornerRadius: min(1.5, rect.height / 3)), with: .color(MarkColor.tab(tab.color)))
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
    /// Abstand der Blätter; ohne Angabe nach Anzahl.
    var spacing: CGFloat?

    var body: some View {
        Canvas { context, size in draw(&context, width: size.width) }
            .frame(height: height + 13)
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    private func draw(_ context: inout GraphicsContext, width: CGFloat) {
        guard count > 0 else { return }
        let usual: CGFloat = count <= 40 ? 1.5 : (count <= 90 ? 0.6 : 0)
        let gap = count > 90 ? 0 : (count > 40 ? min(spacing ?? usual, 1.2) : spacing ?? usual)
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

/// Die Tage eines Plans als kleine Blätter (Liste „Neuer Plan“): je Tag eines, höchstens so breit wie die Zeile.
struct PlanLeaves: View {
    let days: Int

    var body: some View {
        LeafStrip(count: days, filled: [], current: nil, height: 12, spacing: 2)
            .frame(height: 17, alignment: .top)
            .frame(maxWidth: CGFloat(days) * 8, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Ein Blatt zum Abhaken: offen nur umrandet, heute kräftig blau umrandet, gelesen golden mit Haken.
struct LeafMark: View {
    let done: Bool
    var isToday = false
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    var body: some View {
        let factor = min(scale, 1.6)
        let shape = RoundedRectangle(cornerRadius: 2.5, style: .continuous)
        ZStack {
            shape.fill(done ? Palette.gold : Color.clear)
            shape.strokeBorder(done ? Palette.gold : (isToday ? Palette.accent : Palette.ring), lineWidth: isToday && !done ? 2.5 : 1.5)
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
            .frame(width: 10, height: 6)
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
