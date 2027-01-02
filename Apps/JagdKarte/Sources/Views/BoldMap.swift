import SwiftUI
import PhotoCore

// Die Karte in der neuen Gestaltung (`LookVariant.bold`), sobald der Wind bekannt ist: oben groß der Sitz und bis wann er passt, darunter frei die
// Karte, unten das Büchsenlicht und der Weg zum Sitz.

/// Die Antwort über der Karte: „Eichenkanzel / passt bis 16:59“. Beide Zeilen sind gleich groß und werden zusammen kleiner, bevor etwas umbricht.
struct MapHeadline: View {
    let title: String
    /// Grüne zweite Zeile, `nil` = nur die Aussage (es passt keiner).
    var verdict: String?
    /// Kein Büchsenlicht: Die zweite Zeile steht dann nicht in Grün.
    var isDark = false
    /// Kleines iPhone: eine Stufe kleiner, damit die Karte groß bleibt.
    var isSmall = false

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Hält zwei große Zeilen frei: Wird der Satz beim Ziehen am Lichtband kleiner, springt die Karte darunter nicht.
            if verdict != nil {
                VStack(spacing: 0) { Text("0").jk(largest, .semibold); Text("0").jk(largest, .semibold) }.hidden().accessibilityHidden(true)
            }
            ViewThatFits(in: .horizontal) {
                lines(largest)
                lines(isSmall ? 26 : 32)
                lines(isSmall ? 25 : 28)
                lines(24)
                wrapped
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var largest: CGFloat { isSmall ? 27 : 36 }

    private var tone: Color { isDark ? AppRecipe.caption : AppRecipe.good }

    private func lines(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).tracking(-0.5).jk(size, .semibold).foregroundStyle(AppRecipe.ink).lineLimit(1)
            if let verdict { Text(verdict).tracking(-0.5).jk(size, .semibold).foregroundStyle(tone).lineLimit(1) }
        }
        .monospacedDigit()
    }

    /// Sehr lange Namen: zwei Zeilen und mehr. Ein einzelnes langes Wort wird kleiner, statt mitten darin umzubrechen.
    private var wrapped: some View {
        VStack(alignment: .leading, spacing: 0) {
            part(title, AppRecipe.ink)
            if let verdict { part(verdict, tone) }
        }
        .monospacedDigit()
    }

    @ViewBuilder private func part(_ text: String, _ color: Color) -> some View {
        if text.contains(" ") {
            Text(text).jk(24, .semibold).foregroundStyle(color).fixedSize(horizontal: false, vertical: true)
        } else {
            Text(text).jk(24, .semibold).foregroundStyle(color).lineLimit(1).minimumScaleFactor(0.5)
        }
    }

    /// „dunkel, nur der Wind passt“, vor Tagesanbruch mit Vorhersage „dunkel, Wind passt bis 16:59“.
    static func dark(_ outlook: SeatOutlook) -> String { SeatText.until(outlook).map { T("fit.windDarkUntil", $0) } ?? T("fit.windDark") }

    /// Ist dann Büchsenlicht? Ohne bekannten Ort wird nichts behauptet.
    static func isDark(_ light: Astro.LightStatus?) -> Bool {
        switch light {
        case .some(.before), .some(.over): return true
        default: return false
        }
    }

    /// Die grüne Zeile. „passt bis …“ nur mit Vorhersage bis zum Lichtende; sonst nur, was der Wind von jetzt sagt, und bei einem älteren Wert dessen
    /// Uhrzeit. Zu einer gewählten Stunde steht sie davor: „14 Uhr, passt bis 16:59“.
    /// `isDark`: kein Büchsenlicht. Dann sagt sie das zuerst und spricht nur vom Wind.
    static func words(_ outlook: SeatOutlook, slot: WindSlot?, isDark: Bool = false) -> String {
        let isPicked = slot?.isNow == false
        let text: String
        if isDark, slot?.old == nil || isPicked {
            text = dark(outlook)
        } else if let end = SeatText.until(outlook) {
            text = T("fit.goodUntil", end)
        } else if isPicked {
            text = outlook.fit.title
        } else if slot?.old != nil {
            let past: String = SeatText.atPresent(outlook.fit, slot: slot)
            return isDark ? T("map.dark") + ", " + past : past
        } else {
            text = T("fit.windNow")
        }
        guard isPicked, let slot else { return text }
        return SeatText.hour(slot.date) + ", " + text
    }
}

/// Was Haken, halber Kreis und Kreuz auf der Karte heißen: eine leise Zeile unter der Antwort, mit den Wörtern aus der App. Vorgelesen wird sie
/// nicht, denn jeder Sitz nennt sein Urteil selbst.
struct MapSigns: View {
    var isSmall = false
    /// Neben einer Empfehlung ist das Kreuz ein heller Kreis mit Rand (`FaintCross`), sonst ein gefüllter, wie auf der Karte. Die Farbe ist immer dieselbe.
    var hasChoice = true

    static let fits: [WindFit] = [.good, .borderline, .bad]
    static let gap: CGFloat = 14
    static let inner: CGFloat = 5
    static func size(isSmall: Bool) -> CGFloat { isSmall ? 14 : 15 }
    /// Die Zeile wächst nicht mit, sonst liefe sie in die Grenze. Bei sehr großer Schrift gilt ein anderer Aufbau ohne sie.
    static func height(isSmall: Bool) -> CGFloat { ceil(UIFont.systemFont(ofSize: size(isSmall: isSmall)).lineHeight) }

    var body: some View {
        let size: CGFloat = Self.size(isSmall: isSmall)
        HStack(spacing: Self.gap) {
            ForEach(Self.fits, id: \.rawValue) { fit in
                HStack(spacing: Self.inner) {
                    sign(fit, size)
                    Text(fit.title).font(.system(size: size)).foregroundStyle(AppRecipe.caption).lineLimit(1).minimumScaleFactor(0.7)
                }
            }
        }
        .frame(height: Self.height(isSmall: isSmall))
        .modifier(Halo())
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder private func sign(_ fit: WindFit, _ size: CGFloat) -> some View {
        if fit == .bad, hasChoice {
            FaintCross(radius: size / 2)
        } else if let symbol = fit.symbol {
            Image(systemName: symbol).resizable().scaledToFit().foregroundStyle(AppRecipe.flagColor(fit)).frame(width: size, height: size)
        }
    }
}

/// „Büchsenlicht noch 7 Std. 18 Min. (Richtwert)“ über dem Lichtband. Uhrzeit und Wort für das Ende stehen im Band selbst.
struct LightLeft: View {
    let remaining: String

    var body: some View {
        let full = words(T("sit.guide")), brief = words(T("sit.guide.short"))
        ViewThatFits(in: .horizontal) {
            full.jk(16).lineLimit(1)
            full.jk(15).lineLimit(1)
            // Lange Sprachen: „orient.“ statt „Wartość orientacyjna“, damit es eine Zeile bleibt. Vorgelesen wird es ganz.
            brief.jk(15).lineLimit(1)
            brief.jk(14).lineLimit(1)
            full.jk(15).fixedSize(horizontal: false, vertical: true)
        }
        .monospacedDigit()
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("sit.light") + " " + remaining + ", " + T("sit.guide"))
    }

    private func words(_ guide: String) -> Text {
        let title = Text(T("sit.light")).fontWeight(.semibold).foregroundStyle(AppRecipe.ink)
        let rest = Text(" " + remaining + " (" + guide + ")").foregroundStyle(AppRecipe.caption)
        return title + rest
    }
}

/// „Dein Geruch“ an der Spitze der Fahne des empfohlenen Sitzes.
enum ScentTag {
    static let size: CGFloat = 15
    static var box: CGSize {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        let text = (T("welcome.scent") as NSString).size(withAttributes: [.font: font])
        return CGSize(width: ceil(text.width * 1.06), height: ceil(text.height))
    }

    /// Mitte des Worts auf der Karte: neben der Spitze, sonst darüber oder darunter. `nil`, wo es ein Zeichen, einen Namen, eine Fahne oder die Grenze
    /// berührte. Das Wort erklärt nur; lieber fehlt es, als dass es etwas verdeckt.
    static func spot(tip: CGPoint, size: CGSize, around boxes: [CGRect], in bounds: CGRect, avoiding borders: [[CGPoint]], plumes: [[CGPoint]]) -> CGPoint? {
        let beside: CGFloat = size.width / 2 + 9
        let above: CGFloat = size.height / 2 + 9
        let tries: [CGPoint] = [
            CGPoint(x: tip.x + beside, y: tip.y), CGPoint(x: tip.x - beside, y: tip.y), CGPoint(x: tip.x + beside, y: tip.y + above),
            CGPoint(x: tip.x - beside, y: tip.y + above), CGPoint(x: tip.x, y: tip.y - above), CGPoint(x: tip.x, y: tip.y + above)
        ]
        return tries.first { (middle: CGPoint) -> Bool in
            let box = CGRect(x: middle.x - size.width / 2, y: middle.y - size.height / 2, width: size.width, height: size.height)
            let wide = box.insetBy(dx: -4, dy: -3)
            guard bounds.contains(box), !boxes.contains(where: { $0.intersects(wide) }) else { return false }
            return !borders.contains { NameLayout.crosses($0, wide) } && !plumes.contains { NameLayout.covers($0, box) }
        }
    }
}

/// Namen an den Sitzen (neue Gestaltung). Jeder steht direkt an seinem Zeichen und näher daran als an jedem anderen, sonst entfällt er. Erst bekommt
/// jeder seinen Namen, in der Reihenfolge der Liste, danach die Zeile darunter, wo noch Platz ist. Findet einer keinen, darf ein Nachbar an eine andere
/// Seite seines Zeichens rücken. Nie steht ein Name auf der Grenze oder auf einer Fahne; lieber fehlt er, das Zeichen bleibt antippbar. Nur wer passt
/// oder knapp passt und sonst leer ausginge, darf auf eine Fahne und dichter an die Grenze; fehlt dann noch einer, wird neu verteilt, die am stärksten
/// eingeengten zuerst. Der Name eines Sitzes im Revier steht nie draußen neben der Grenze, sonst sähe es aus, als läge der Sitz dort. Unpassende neben einer Empfehlung (`Item.isSpare`) kommen ganz zuletzt, nur auf wirklich freien Platz. Der gewählte Sitz (`always`) hat immer einen Namen.
struct SeatNames {
    /// Abstand der Schrift zum eigenen Zeichen.
    static let reach: CGFloat = 4
    /// So viel näher steht ein Name mindestens am eigenen Zeichen als an jedem anderen.
    static let margin: CGFloat = 3
    /// Dasselbe für weniger wichtige (`Item.isMinor`): Bei ihnen fehlt der Name eher, als dass man rät, wem er gehört.
    static let minorMargin: CGFloat = 8
    /// Ab so vielen Sitzen im Bild stehen nur noch Namen da (`isMany`), und nur noch wenige (`leading`).
    static let many = 5
    /// So viele heißen dann neben dem empfohlenen beim Namen.
    static let most = 3

    /// Ein Sitz, der neben dem empfohlenen auch passt. `until`: so lange, wenn es die Vorhersage sagt.
    struct Candidate {
        let id: UUID
        let until: Date?
    }

    /// Wer bei vielen Sitzen seinen Namen und das große Zeichen behält: die am längsten passenden, bei Gleichstand in der Reihenfolge der Liste.
    static func leading(_ candidates: [Candidate]) -> Set<UUID> {
        let sorted = candidates.enumerated().sorted { a, b in
            let first: Date = a.element.until ?? .distantPast, second: Date = b.element.until ?? .distantPast
            return first == second ? a.offset < b.offset : first > second
        }
        return Set(sorted.prefix(most).map { $0.element.id })
    }

    /// Viele Sitze im Bild: keine zweite Zeile, kurze Fahnen.
    static func isMany(_ points: [CGPoint], in field: CGRect) -> Bool { points.filter { field.contains($0) }.count >= many }
    /// Ab hier stört ein fremdes Zeichen nicht mehr.
    private static let calm: CGFloat = 14
    /// So viel schlechter darf der Platz mit Zeile sein als der nur für den Namen.
    private static let slack: CGFloat = 24
    /// So ungern steht ein Name auf einer Fahne, wenn er sonst fehlte.
    private static let onPlume: CGFloat = 40
    /// Ein Nachbar rückt nur, wenn es sich lohnt.
    private static let moving: CGFloat = 3
    /// So oft wird höchstens neu verteilt, und nur bei so vielen wichtigen Sitzen: Darüber ist die Karte ohnehin zu voll.
    private static let rounds = 4
    private static let mostRetried = 16

    /// Ein möglicher Platz, `cost` = wie ungünstig.
    private struct Place {
        let offset: CGPoint
        let box: CGRect
        let cost: CGFloat
    }

    private struct Named {
        var place: Place
        var isShort: Bool
    }

    private let items: [NameLayout.Item]
    private let bounds: CGRect
    private let borders: [[CGPoint]]
    private let plumes: [(area: [CGPoint], frame: CGRect)]
    private let strict: Bool
    private var brief: [Int: [Place]] = [:]
    private var whole: [Int: [Place]] = [:]
    private var named: [Int: Named] = [:]
    /// Namen auf einem Notplatz (`forced`).
    private var squeezed: Set<Int> = []

    /// `items`: der wichtigste zuerst. `short`: Größe nur mit Namen. `strict` (sehr große Schrift): mehr Luft um Kirrung und Suhle.
    /// `always`: Diese Namen stehen da, solange ihr Zeichen im Bild liegt, notfalls dichter an einem Nachbarn.
    static func spots(_ items: [NameLayout.Item], short: [UUID: CGSize], in bounds: CGRect, avoiding borders: [[CGPoint]] = [],
                      plumes: [[CGPoint]] = [], strict: Bool = false, always: Set<UUID> = []) -> [UUID: NameLayout.Spot] {
        var layout = SeatNames(items: items, bounds: bounds, borders: borders, plumes: plumes, strict: strict)
        layout.fill(short, always: always)
        var result: [UUID: NameLayout.Spot] = [:]
        for (i, name) in layout.named {
            result[items[i].id] = NameLayout.Spot(offset: name.place.offset, isShort: name.isShort)
        }
        return result
    }

    private init(items: [NameLayout.Item], bounds: CGRect, borders: [[CGPoint]], plumes: [[CGPoint]], strict: Bool) {
        self.items = items
        self.bounds = bounds.insetBy(dx: -0.01, dy: -0.01)
        self.borders = borders
        self.plumes = plumes.map { (area: $0, frame: Self.frame($0)) }
        self.strict = strict
    }

    private static func frame(_ area: [CGPoint]) -> CGRect {
        guard let first = area.first else { return .null }
        return area.reduce(CGRect(origin: first, size: .zero)) { $0.union(CGRect(origin: $1, size: .zero)) }
    }

    private mutating func fill(_ short: [UUID: CGSize], always: Set<UUID>) {
        // Wer keine Beschriftung haben soll, braucht auch keinen Platz dafür. Sitze vor Kirrung, Suhle und Co.
        let wanted: [Int] = items.indices.filter { items[$0].size.width > 0 }
        let first: [Int] = wanted.filter { !items[$0].isSpare }
        let order: [Int] = first.filter { items[$0].isSeat } + first.filter { !items[$0].isSeat }
        for i in order {
            let small: CGSize = short[items[i].id] ?? items[i].size
            brief[i] = places(i, small)
            whole[i] = small == items[i].size ? brief[i] : places(i, items[i].size)
        }
        let start: SeatNames = self
        settle(order, short, always: always)
        // Bei sehr großer Schrift bleibt es dabei: lieber kein Name als einer zu dicht an der Grenze.
        if !strict { retry(from: start, order, short, always: always) }
        for i in order {
            guard let now = named[i] else { continue }
            if (short[items[i].id] ?? items[i].size) == items[i].size {
                named[i]?.isShort = false
            } else {
                put(i, isShort: false, below: now.place.cost + Self.slack)
            }
        }
        // Zuletzt die unpassenden: Für sie rückt niemand, und rundum bleibt mehr Luft.
        for i in wanted where items[i].isSpare {
            guard let free = best(places(i, items[i].size), for: i, skipping: [i], below: .infinity) else { continue }
            named[i] = Named(place: free.place, isShort: false)
        }
    }

    /// Jedem der Reihe nach seinen Namen.
    private mutating func settle(_ order: [Int], _ short: [UUID: CGSize], always: Set<UUID>) {
        for i in order {
            put(i, isShort: true)
            guard named[i] == nil, always.contains(items[i].id) else { continue }
            let small: CGSize = short[items[i].id] ?? items[i].size
            loosen(i, small)
            if named[i] == nil, let place = forced(i, small) {
                named[i] = Named(place: place, isShort: true)
                squeezed.insert(i)
            }
        }
        guard !strict else { return }
        for i in order where named[i] == nil && isNeeded(i) { loosen(i, short[items[i].id] ?? items[i].size) }
    }

    /// Wer passt oder knapp passt, soll seinen Namen haben.
    private func isNeeded(_ i: Int) -> Bool { items[i].isSeat && !items[i].isMinor && !items[i].isSpare }

    /// Blieb ein wichtiger Sitz leer, weil andere ihm den einzigen Platz nahmen: noch einmal von vorn (`start`), er zuerst und gleich mit den
    /// Plätzen aus `loosen`. Von mehreren der am stärksten eingeengte zuerst. Es gilt nur, was mehr Namen ergibt.
    private mutating func retry(from start: SeatNames, _ order: [Int], _ short: [UUID: CGSize], always: Set<UUID>) {
        let needed: [Int] = order.filter { isNeeded($0) }
        guard needed.count <= Self.mostRetried else { return }
        let pinned: [Int] = order.filter { squeezed.contains($0) }
        var last: SeatNames = self
        var early: [Int] = []
        var loose: [Int: [Place]] = [:]
        for _ in 0..<Self.rounds {
            let missing: [Int] = needed.filter { last.named[$0] == nil && !early.contains($0) }
            for i in missing where loose[i] == nil { loose[i] = places(i, short[items[i].id] ?? items[i].size, isLoose: true) }
            // Wer auch allein keinen Platz fände, dem hilft keine Reihenfolge.
            let hopeful: [Int] = missing.filter { !(loose[$0] ?? []).isEmpty }
            guard !hopeful.isEmpty else { return }
            early = (early + hopeful).sorted { (a: Int, b: Int) -> Bool in
                let roomA: Int = loose[a]?.count ?? 0, roomB: Int = loose[b]?.count ?? 0
                return roomA == roomB ? a < b : roomA < roomB
            }
            var next: SeatNames = start
            for i in early { next.brief[i] = loose[i] }
            let front: [Int] = pinned + early
            next.settle(front + order.filter { !front.contains($0) }, short, always: always)
            if next.placed(needed) > placed(needed) { self = next }
            last = next
        }
    }

    private func placed(_ needed: [Int]) -> Int { needed.filter { named[$0] != nil && !squeezed.contains($0) }.count }

    /// Zweiter Versuch für einen Namen ohne Platz: auch auf einer Fahne und dichter an der Grenze, nie auf ihr.
    private mutating func loosen(_ i: Int, _ size: CGSize) {
        brief[i] = places(i, size, isLoose: true)
        put(i, isShort: true)
    }

    /// Letzter Ausweg für `always`: der Platz am Zeichen, an dem am wenigsten stört. Die übrigen Namen weichen ihm aus.
    private func forced(_ i: Int, _ size: CGSize) -> Place? {
        let item = items[i]
        guard size.width > 0, bounds.contains(item.point) else { return nil }
        var result: Place?
        for option in tries(item.radius, size) {
            let box = CGRect(x: item.point.x + option.offset.x - size.width / 2, y: item.point.y + option.offset.y - size.height / 2,
                             width: size.width, height: size.height)
            guard bounds.contains(box) else { continue }
            let text: CGRect = box.insetBy(dx: 0, dy: lead)
            let signs: Int = items.indices.filter { $0 != i && gap(box, items[$0]) < 1 }.count
            let others: Int = named.values.filter { $0.place.box.intersects(box) }.count
            let isOnBorder: Bool = borders.contains { NameLayout.crosses($0, text) }
            var cost: CGFloat = option.cost + 60 * CGFloat(signs) + 120 * CGFloat(others)
            if isOnBorder { cost += 60 }
            if isOutside(text, around(i)) { cost += 90 }
            if cost < result?.cost ?? .infinity { result = Place(offset: option.offset, box: box, cost: cost) }
        }
        return result
    }

    // MARK: Plätze eines Namens

    /// Die Grenzen, in denen der Sitz wirklich steht.
    private func around(_ i: Int) -> [[CGPoint]] {
        let home: CGPoint = items[i].home ?? items[i].point
        return borders.filter { Self.holds($0, home) }
    }

    /// Steht der Name außerhalb des Reviers, in dem sein Sitz steht?
    private func isOutside(_ text: CGRect, _ around: [[CGPoint]]) -> Bool {
        around.contains { !Self.holds($0, CGPoint(x: text.midX, y: text.midY)) }
    }

    private static func holds(_ area: [CGPoint], _ point: CGPoint) -> Bool {
        guard area.count >= 3 else { return false }
        var path = Path()
        path.addLines(area)
        path.closeSubpath()
        return path.contains(point)
    }

    /// Über und unter den Buchstaben ist die Zeile leer; gemessen wird ab der Schrift.
    private var lead: CGFloat { strict ? 5 : 3.5 }

    /// Abstand der Schrift vom Rand eines Zeichens.
    private func gap(_ box: CGRect, _ item: NameLayout.Item) -> CGFloat {
        let dx: CGFloat = max(box.minX - item.point.x, item.point.x - box.maxX, 0)
        let dy: CGFloat = max(box.minY + lead - item.point.y, item.point.y - box.maxY + lead, 0)
        return hypot(dx, dy) - item.radius
    }

    /// Rund um das Zeichen, immer im selben Abstand: am liebsten darunter, dann rechts, links, darüber.
    private func tries(_ radius: CGFloat, _ size: CGSize) -> [(offset: CGPoint, cost: CGFloat)] {
        let half: CGFloat = size.height / 2 - lead
        let down: CGFloat = radius + Self.reach + half
        let side: CGFloat = max(size.width / 2 - radius, 0) + radius * 0.5
        let tall: CGFloat = half + radius * 0.75
        let round: CGFloat = (radius + Self.reach) * (radius + Self.reach)
        var result: [(offset: CGPoint, cost: CGFloat)] = []
        for step in -8...8 {
            let part: CGFloat = CGFloat(step) / 8, far: CGFloat = abs(part)
            let y: CGFloat = part * tall
            let above: CGFloat = max(abs(y) - half, 0)
            let beside: CGFloat = size.width / 2 + max(round - above * above, 0).squareRoot()
            result.append((offset: CGPoint(x: part * side, y: down), cost: 8 * far))
            result.append((offset: CGPoint(x: part * side, y: -down), cost: 6 + 8 * far))
            result.append((offset: CGPoint(x: beside, y: y), cost: 4 + 6 * far))
            result.append((offset: CGPoint(x: -beside, y: y), cost: 5 + 6 * far))
        }
        return result
    }

    /// `isLoose`: siehe `loosen`.
    private func places(_ i: Int, _ size: CGSize, isLoose: Bool = false) -> [Place] {
        let item = items[i]
        var result: [Place] = []
        guard size.width > 0 else { return result }
        // Bei sehr großer Schrift brauchen Kirrung und Suhle mehr Luft: Lieber steht dort nur ihr Zeichen als ein Name dicht an einem Sitz.
        let margin: CGFloat = strict ? (item.isSeat ? 1.5 : 10) : item.isMinor ? Self.minorMargin : Self.margin
        let own: [[CGPoint]] = around(i)
        for option in tries(item.radius, size) {
            let box = CGRect(x: item.point.x + option.offset.x - size.width / 2, y: item.point.y + option.offset.y - size.height / 2,
                             width: size.width, height: size.height)
            guard bounds.contains(box) else { continue }
            let text: CGRect = box.insetBy(dx: 0, dy: lead)
            guard !isOutside(text, own) else { continue }
            guard !items.contains(where: { $0.mark?.intersects(text.insetBy(dx: -2, dy: -2)) ?? false }) else { continue }
            let apart: CGFloat = max(gap(box, item), 0)
            var nearest: CGFloat = .infinity
            for j in items.indices where j != i { nearest = min(nearest, gap(box, items[j])) }
            guard nearest >= apart + margin else { continue }
            var cost: CGFloat = option.cost + 1.5 * max(Self.calm - nearest, 0)
            let under = plumes.filter { $0.frame.intersects(text) && NameLayout.covers($0.area, text.insetBy(dx: -2, dy: -1)) }
            let isCovered: Bool = under.contains { !Self.isWide($0.frame) }
            guard isLoose || !isCovered else { continue }
            if isCovered { cost += Self.onPlume } else if !under.isEmpty { cost += 5 }
            // Samt halber Linie und etwas Luft.
            let clear: CGRect = isLoose ? text.insetBy(dx: -2.5, dy: -2) : text.insetBy(dx: -5, dy: -4)
            guard !borders.contains(where: { NameLayout.crosses($0, clear) }) else { continue }
            result.append(Place(offset: option.offset, box: box, cost: cost))
        }
        return result.sorted { $0.cost < $1.cost }
    }

    /// Nah herangezoomt deckt eine Fahne in echter Länge halbe Bilder; dort darf ein Name auf ihr stehen, sonst hätte keiner mehr Platz.
    private static func isWide(_ frame: CGRect) -> Bool { hypot(frame.width, frame.height) > PlumeRoom.leadLongest * 1.15 }

    // MARK: Namen untereinander

    private func air(_ i: Int) -> CGSize {
        if items[i].isSpare { return CGSize(width: 8, height: 6) }
        if strict { return items[i].isSeat ? CGSize(width: 4, height: 2) : CGSize(width: 14, height: 10) }
        // Zwei Namen dicht übereinander läsen sich wie einer.
        return CGSize(width: 6, height: 6)
    }

    private func blocks(_ box: CGRect, _ other: CGRect, for i: Int) -> Bool {
        let air = self.air(i)
        return other.intersects(box.insetBy(dx: -air.width, dy: -air.height))
    }

    /// Was der Platz neben den schon gesetzten Namen kostet; `nil` = er läge auf einem. `skipping`: Namen, die gerade selbst einen Platz suchen.
    private func cost(_ place: Place, for i: Int, skipping: Set<Int>, and extra: CGRect? = nil) -> CGFloat? {
        var others: [CGRect] = named.filter { !skipping.contains($0.key) }.map { $0.value.place.box }
        if let extra { others.append(extra) }
        guard !others.contains(where: { blocks(place.box, $0, for: i) }) else { return nil }
        let near: CGRect = place.box.insetBy(dx: -8, dy: -5)
        return place.cost + 8 * CGFloat(others.filter { $0.intersects(near) }.count)
    }

    private func best(_ places: [Place], for i: Int, skipping: Set<Int>, and extra: CGRect? = nil, below limit: CGFloat) -> (place: Place, cost: CGFloat)? {
        var result: (place: Place, cost: CGFloat)?, least = limit
        for place in places {
            guard place.cost < least else { break }
            guard let sum = cost(place, for: i, skipping: skipping, and: extra), sum < least else { continue }
            least = sum
            result = (place: place, cost: sum)
        }
        return result
    }

    /// Setzt den Namen an den günstigsten Platz unter `limit`; dafür darf ein Nachbar ausweichen.
    private mutating func put(_ i: Int, isShort: Bool, below limit: CGFloat = .infinity) {
        let places: [Place] = (isShort ? brief[i] : whole[i]) ?? []
        let direct = best(places, for: i, skipping: [i], below: limit)
        var least: CGFloat = direct?.cost ?? limit
        var chosen: Place? = direct?.place
        var moved: (index: Int, place: Place)?
        for place in places {
            guard place.cost + Self.moving < least else { break }
            let blocking: [Int] = named.keys.filter { $0 != i && blocks(place.box, named[$0]?.place.box ?? .null, for: i) }
            guard blocking.count == 1, let k = blocking.first, let other = named[k] else { continue }
            guard let sum = cost(place, for: i, skipping: [i, k]) else { continue }
            let free: [Place] = (other.isShort ? brief[k] : whole[k]) ?? []
            let rest: CGFloat = least - sum - Self.moving + other.place.cost
            guard let next = best(free, for: k, skipping: [i, k], and: place.box, below: rest) else { continue }
            least = sum + Self.moving + next.cost - other.place.cost
            chosen = place
            moved = (index: k, place: next.place)
        }
        guard let chosen else { return }
        if let moved { named[moved.index]?.place = moved.place }
        named[i] = Named(place: chosen, isShort: isShort)
    }
}

/// Das freie Kartenfeld zwischen Kopf und Blatt (neue Gestaltung): Nur dort stehen Namen.
enum MapField {
    /// Abstand der Namen zum Kopf: Erst hier ist sein Auslauf zu Ende.
    static let headGap: CGFloat = 20
    /// So viel Karte bleibt mindestens über dem Revier frei, damit die Grenze nicht am Titel klebt.
    static let topRoom: CGFloat = 16
    /// Kleines iPhone: beides knapper, damit das Revier die Höhe füllt.
    static let smallHeadGap: CGFloat = 12
    static let smallTopRoom: CGFloat = 5

    /// Um so viel liegt die Umrechnung der Karte neben dem Bild: Sie zählt nicht verlässlich ab der Bildschirmecke, sondern um die Ränder versetzt.
    /// `middle`: wo sie die Kartenmitte sieht. Wirklich liegt die in der Mitte zwischen den Rändern `top` und `bottom`.
    static func shift(middle: CGPoint?, size: CGSize, top: CGFloat, bottom: CGFloat) -> CGVector {
        guard let middle else { return .zero }
        return CGVector(dx: middle.x - size.width / 2, dy: middle.y - (top + size.height - bottom) / 2)
    }

    /// Das Feld in der Umrechnung der Karte. `top`, `bottom`: was oben und unten verdeckt oder für Apples Angaben frei bleibt.
    static func open(size: CGSize, top: CGFloat, bottom: CGFloat, shift: CGVector = .zero) -> CGRect {
        CGRect(x: 8 + shift.dx, y: top + shift.dy, width: max(size.width - 16, 1), height: max(size.height - top - bottom, 1))
    }

    /// Rand über dem Revier als Anteil seiner Höhe, sodass mindestens `top` Punkte frei bleiben. `room`: Platz darunter (`CreditRoom`).
    static func above(map: CGFloat, room: CGFloat, least: Double, top: CGFloat = topRoom) -> Double {
        guard map > 0 else { return least }
        return max(least, Double(top / max(map - top - room, room * 2)))
    }

    /// Um so viel (Anteil der Revierhöhe) rückt das Revier nach unten, damit `MapSigns` darüber Platz hat: höchstens sechs Punkte und nur, was unten
    /// über `room` hinaus frei ist. Oben kommt dazu, was unten wegfällt; das Revier bleibt gleich groß.
    static func raise(map: CGFloat, room: CGFloat, above: Double, below: Double) -> Double {
        guard map > 0 else { return 0 }
        let tall: Double = Double(map) / (1 + above + below)
        let spare: Double = below - Double(room) / tall
        return max(0, min(spare, 6 / tall))
    }
}

/// Platz über dem Blatt für Apples „Rechtliche Informationen“ und die Wetterquelle.
enum CreditRoom {
    /// Eine Zeile mit Luft nach oben und unten.
    static let least: CGFloat = 34
    /// Kleines iPhone: Die Zeile selbst bleibt frei, nur die Luft darüber ist knapper.
    static let small: CGFloat = 29

    /// `credit`: gemessene Höhe unserer Zeile; in langen Sprachen steht sie über Apples Angabe, dann braucht es mehr.
    static func height(credit: CGFloat, isSmall: Bool = false) -> CGFloat { isSmall ? max(small, credit + 13) : max(least, credit + 16) }

    /// Rand unter dem Revier als Anteil seiner Höhe, sodass zwischen Grenze und Blatt mindestens `room` Punkte frei bleiben.
    /// `map`: freie Höhe der Karte, `above`: Rand darüber als Anteil.
    static func below(map: CGFloat, room: CGFloat, above: Double, least: Double) -> Double {
        guard map > 0 else { return least }
        let whole = max(map, room * 3)
        return max(least, Double(room / (whole - room)) * (1 + above))
    }
}
