import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Beißzeit“: zuerst die eigene beste Zeit groß, darunter je Art eine Zeile von 0 bis 24 Uhr mit einem Punkt je Fang,
/// dann eine Zeile Schonzeiten. Keine erfundene Vorhersage, nur die eigenen Fänge.
struct BiteView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @AppStorage(WaterView.waterKey) private var water = ""
    @State private var now = FangClock.now
    let onScan: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FangTabTitle(text: T("tab.bite"), onScan: onScan)
                        .padding(.horizontal, FangStyle.gutter)
                    if catches.isEmpty {
                        EmptyTape(title: T("bite.empty.title"), message: T("bite.empty.body"), actionTitle: T("scan.button"), action: onScan)
                            .padding(.top, 18)
                    } else {
                        ownTimes
                    }
                    VStack(spacing: 0) {
                        Rectangle().fill(FangStyle.hairline).frame(height: 1)
                        SeasonRow(profile: profile, water: water, now: now, ruled: false)
                    }
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 20)
                }
                .padding(.top, 10)
                .padding(.bottom, 24)
            }
            .fangBackground()
            .fangTopBar(line: false)
            .navigationTitle(T("tab.bite"))
            .toolbar(.hidden, for: .navigationBar)
            .keepsFresh($now)
        }
    }

    /// Beste eigene Zeit groß, darunter der Tag mit den Fischen.
    private var ownTimes: some View {
        let windows = CatchInsights.ownBestWindows(catches) ?? []
        let sun = SunTimes.hours(on: now, at: SunTimes.place(catches: catches, region: profile.region))
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 6) {
                if let best = windows.first {
                    BigNumber(number: T("result.range.short", best.startLabel, best.endLabel), unit: T("bite.hour.unit"),
                              size: typeSize.isAccessibilitySize ? 68 : 76)
                    Text(sentence(windows, best: best))
                } else {
                    Text(T("bite.tooFew", catches.count, CatchInsights.minimumForBest))
                }
            }
            .font(FangStyle.font(17))
            .foregroundStyle(FangStyle.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, 14)
            .accessibilityElement(children: .combine)
            BiteClock(counts: CatchInsights.hourCounts(catches), lanes: BiteLanes.lanes(catches), best: windows.first, now: now, sun: sun)
                .padding(.top, 16)
            Text(legend(sun))
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 8)
        }
    }

    /// „Jeder Punkt ist ein Fang. Gezählt …“ Sonnenaufgang und -untergang stehen am Bild, nur bei großer Schrift hier.
    private func legend(_ sun: (rise: Double, set: Double)?) -> String {
        var parts = [T("bite.legend")]
        if let sun, typeSize.isAccessibilitySize { parts.append(T("bite.night.range", SunTimes.label(sun.set, on: now), SunTimes.label(sun.rise, on: now))) }
        return (parts + [T("bite.honest")]).joined(separator: " ")
    }

    /// „6 von deinen 12 Fängen. Danach 18–21 Uhr.“
    private func sentence(_ windows: [CatchInsights.BiteWindow], best: CatchInsights.BiteWindow) -> String {
        let first = T("bite.best", best.count, catches.count)
        guard windows.count > 1 else { return first }
        let next = windows[1]
        let span = T("result.range.short", next.startLabel, next.endLabel) + " " + T("bite.hour.unit")
        return first + " " + T("bite.next", span.glued)
    }
}

/// Fänge je Monat, Mond und Luftdruck aus den eigenen Fängen, unter „Rekorde“. Die Uhrzeiten stehen im Reiter „Beißzeit“.
struct BiteSection: View {
    let catches: [Catch]

    var body: some View {
        let times = CatchInsights.biteTimes(catches)
        let months = CatchInsights.biteMonths(catches)
        let maxMonth = max(months.max() ?? 1, 1)
        let best = CatchInsights.leaders(times.map { ($0.part.title, $0.count) })
        let pressure = CatchInsights.bitePressure(catches)
        let initials = SeasonBandMath.monthInitials
        return VStack(alignment: .leading, spacing: 12) {
            FangLabel(T("bite.months"), ruled: true)
            HStack(alignment: .bottom, spacing: 5) {
                ForEach(0..<12, id: \.self) { index in
                    VStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(months[index] > 0 ? FangStyle.ink : FangStyle.hairline)
                            .frame(height: months[index] > 0 ? max(56 * CGFloat(months[index]) / CGFloat(maxMonth), 6) : 2)
                        Text(index < initials.count ? initials[index] : "")
                            .font(FangStyle.axis(12))
                            .foregroundStyle(FangStyle.ink)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 78, alignment: .bottom)
            .accessibilityHidden(true)
            FangLabel(T("bite.moon"), ruled: true).padding(.top, 16)
            FangStack(alignment: .top, spacing: 8) {
                ForEach(CatchInsights.biteMoons(catches)) { entry in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: String(entry.count)).font(FangStyle.display(24, relativeTo: .title3)).monospacedDigit()
                        Text(entry.phase.title).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                            .lineLimit(1).minimumScaleFactor(0.7)
                    }
                    .foregroundStyle(FangStyle.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                }
            }
            Text(T("bite.basis", catches.count, T("bite.basis.weather", catches.filter { $0.pressureHPa != nil }.count)))
                .font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
            let top = CatchInsights.leaders(pressure.map { ($0.band.title, $0.count) })
            if top.count == 1, pressure.map(\.count).reduce(0, +) >= CatchInsights.minimumForBest {
                Text(T("bite.pressure", top[0]))
                    .font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.ink)
            }
            if !best.isEmpty, catches.count >= CatchInsights.minimumForBest {
                Text(T(best.count == 1 ? "bite.insight" : "bite.insight.tie", best.joined(separator: ", ")))
                    .font(FangStyle.text(.footnote, bold: true)).foregroundStyle(FangStyle.ink)
            }
        }
    }
}

/// Zeilen im Tagesbild: je Art eine, mit der genauen Uhrzeit jedes Fangs (reine Logik, getestet).
enum BiteLanes {
    struct Lane: Equatable, Identifiable {
        let species: FishSpecies
        /// Uhrzeiten in Stunden, z. B. 9,2 für 9:12 Uhr, aufsteigend.
        let hours: [Double]
        var id: String { species.rawValue }
    }

    /// Die häufigste Art zuerst, bei Gleichstand nach Namen.
    static func lanes(_ catches: [Catch], calendar: Calendar = .current) -> [Lane] {
        Dictionary(grouping: catches) { $0.fishSpecies }
            .map { species, items in
                Lane(species: species, hours: items.map { DayLine.position($0.date, calendar: calendar) * 24 }.sorted())
            }
            .sorted { a, b in
                a.hours.count == b.hours.count ? FishSpecies.byTitle(a.species, b.species) : a.hours.count > b.hours.count
            }
    }

    /// Teile einer senkrechten Linie, die um jede Stelle in `around` je `free` Punkte frei lässt. `around` von oben nach unten.
    static func pieces(from: CGFloat, to: CGFloat, around: [CGFloat], free: CGFloat) -> [ClosedRange<CGFloat>] {
        var parts: [ClosedRange<CGFloat>] = []
        var start = from
        for middle in around {
            let end = min(middle - free, to)
            if end > start { parts.append(start...end) }
            start = max(start, middle + free)
        }
        if start < to { parts.append(start...to) }
        return parts
    }

    /// Stunden des Fensters auf dem Lineal, über Mitternacht zwei Teile.
    static func spans(_ window: CatchInsights.BiteWindow?) -> [ClosedRange<Double>] {
        guard let window else { return [] }
        let start = Double(window.start), end = Double(window.end)
        return end <= 24 ? [start...end] : [start...24, 0...(end - 24)]
    }
}

/// Der Tag als Lineal von 0 bis 24 Uhr, darunter je Art eine Zeile: links Fisch und Name, rechts ein Punkt je Fang genau auf seiner Uhrzeit.
/// Grau ist Nacht, darunter stehen Sonnenauf- und -untergang (auf dem iPhone gerechnet), getönt die beste eigene Zeit, die gestrichelte Linie ist jetzt.
struct BiteClock: View {
    /// Fänge je Stunde (24 Werte), für die Ansage.
    let counts: [Int]
    let lanes: [BiteLanes.Lane]
    var best: CatchInsights.BiteWindow? = nil
    var now: Date = FangClock.now
    var sun: (rise: Double, set: Double)? = nil
    @Environment(\.dynamicTypeSize) private var typeSize

    private static let scale: CGFloat = 32
    private static let air: CGFloat = 4
    private static let dot: CGFloat = 5
    /// Zeile unter der Fläche, auf dem Grund, damit keine Schrift über eine Farbkante läuft: zuerst die Sonne, dann „Jetzt“.
    private static let caption: CGFloat = 20

    private var nowHour: Double { DayLine.position(now) * 24 }

    /// Maße der Zeilen. Bei sehr großer Schrift steht der Name über seiner Zeile und der Tag nutzt die ganze Breite.
    private struct Frame {
        let isLarge: Bool
        var left: CGFloat { isLarge ? FangStyle.gutter : 112 }
        var row: CGFloat { isLarge ? 64 : 46 }
        var name: CGFloat { isLarge ? 22 : 13 }
        /// Stundenzahlen, und die Höhe der Skala mit ihren Strichen.
        var hours: CGFloat { isLarge ? 20 : 13 }
        var scale: CGFloat { BiteClock.scale + (isLarge ? 32 : 0) }
        /// Mitte der Stundenzahlen. Bei großer Schrift steht „Jetzt“ in einer eigenen Zeile darüber.
        var number: CGFloat { isLarge ? 36 : 8 }
        /// Mitte der Punkte in ihrer Zeile.
        var middle: CGFloat { isLarge ? 46 : 23 }
        /// Halbe Höhe der Tönung um die Punkte; `nil` = eine Fläche über alle Zeilen. Bei großer Schrift steht der Name über seinem Streifen
        /// auf Weiß, sonst liefe er über die Farbkante.
        var strip: CGFloat? { isLarge ? 13 : nil }
        /// Zeilen unter der Fläche; bei großer Schrift keine.
        let captions: Int

        func x(_ hour: Double, _ width: CGFloat) -> CGFloat {
            left + CGFloat(min(max(hour / 24, 0), 1)) * (width - FangStyle.gutter - left)
        }
    }

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let frame = Frame(isLarge: large, captions: large ? 0 : (sun == nil ? 1 : 2))
        let copy = self
        ZStack(alignment: .topLeading) {
            Canvas { context, size in copy.draw(&context, size, frame) }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(lanes) { label($0.species, frame) }
            }
            .padding(.top, frame.scale + Self.air)
            .padding(.leading, FangStyle.gutter)
        }
        .frame(height: frame.scale + Self.air * 2 + CGFloat(lanes.count) * frame.row + Self.caption * CGFloat(frame.captions) + 4)
        .accessibilityElement(children: .ignore)
        // Wie im Bild: keine „beste Zeit“ unter fünf Fängen, auch nicht beim Vorlesen.
        .accessibilityLabel(([Self.accessibilityText(counts)] + (frame.isLarge ? [] : sunWords)).joined(separator: " "))
    }

    /// „Sonnenaufgang 05:13“, „Sonnenuntergang 21:14“
    private var sunWords: [String] {
        guard let sun else { return [] }
        return [T("bite.sunrise", SunTimes.label(sun.rise, on: now)), T("bite.sunset", SunTimes.label(sun.set, on: now))]
    }

    /// Fisch und Name einer Zeile. Feste Schriftgrößen: Die Zeilen sind so hoch wie das Bild daneben, vorgelesen wird das Ganze.
    @ViewBuilder private func label(_ species: FishSpecies, _ frame: Frame) -> some View {
        let figure = FishFigure.of(species)
        let name = Text(species.title).font(.system(size: frame.name)).foregroundStyle(FangStyle.sub).lineLimit(1)
        if frame.isLarge {
            name.minimumScaleFactor(0.6).frame(height: frame.row, alignment: .topLeading)
        } else {
            VStack(alignment: .leading, spacing: 1) {
                FishView(picture: .drawing(figure), width: min(56, 24 / figure.ratio)).frame(height: 24)
                name.minimumScaleFactor(0.7)
            }
            .frame(width: frame.left - FangStyle.gutter - 8, height: frame.row, alignment: .leading)
        }
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize, _ frame: Frame) {
        let width = size.width
        let top = frame.scale
        let ground = size.height - Self.caption * CGFloat(frame.captions) - 4
        func area(_ from: Double, _ to: Double) -> Path {
            let left = frame.x(from, width), wide = frame.x(to, width) - frame.x(from, width)
            guard let strip = frame.strip else { return Path(CGRect(x: left, y: top, width: wide, height: ground - top)) }
            var path = Path()
            for index in lanes.indices {
                path.addRect(CGRect(x: left, y: middle(index, frame) - strip, width: wide, height: strip * 2))
            }
            return path
        }
        if let sun {
            context.fill(area(0, sun.rise), with: .color(FangStyle.shade))
            context.fill(area(sun.set, 24), with: .color(FangStyle.shade))
        }
        let spans = BiteLanes.spans(best)
        for span in spans { context.fill(area(span.lowerBound, span.upperBound), with: .color(FangStyle.band)) }
        for hour in 0...24 {
            let major = hour % 6 == 0
            let tick: CGFloat = major ? 12 : 6
            let x = frame.x(Double(hour), width)
            context.fill(Path(CGRect(x: x - 0.5, y: top - tick, width: 1, height: tick)), with: .color(FangStyle.tick))
            if major {
                let number = Text(String(hour)).font(.system(size: frame.hours).monospacedDigit()).foregroundColor(FangStyle.sub)
                // Bei großer Schrift bleiben „0“ und „24“ im Seitenrand, sonst stehen sie mittig unter ihrem Strich.
                let word = context.resolve(number)
                let half = frame.isLarge ? word.measure(in: CGSize(width: width, height: 40)).width / 2 : 0
                let middle = min(max(x, FangStyle.gutter + half), width - FangStyle.gutter - half)
                context.draw(word, at: CGPoint(x: middle, y: frame.number))
            }
        }
        for span in spans {
            let left = frame.x(span.lowerBound, width)
            context.fill(Path(CGRect(x: left, y: top - 4, width: frame.x(span.upperBound, width) - left, height: 4)), with: .color(FangStyle.ink))
        }
        drawNow(&context, at: frame.x(nowHour, width), width: width, top: top, ground: ground, frame)
        if frame.captions > 1, let sun { drawSun(&context, sun, width: width, y: ground + 13, frame) }
        drawDots(&context, width: width, frame)
    }

    /// Mitte der Punkte einer Zeile.
    private func middle(_ index: Int, _ frame: Frame) -> CGFloat {
        frame.scale + Self.air + CGFloat(index) * frame.row + frame.middle
    }

    /// Links endet das Wort am Sonnenaufgang, rechts beginnt es am Untergang oder steht am Seitenrand. Auf eigenem Grund, damit die
    /// Linie „Jetzt“ nicht hindurchläuft.
    private func drawSun(_ context: inout GraphicsContext, _ sun: (rise: Double, set: Double), width: CGFloat, y: CGFloat, _ frame: Frame) {
        let words = sunWords.map { context.resolve(Text($0).font(.system(size: 13)).foregroundColor(FangStyle.sub)) }
        guard words.count == 2 else { return }
        let sizes = words.map { $0.measure(in: CGSize(width: width, height: 40)) }
        let left = max(frame.x(sun.rise, width) - sizes[0].width, FangStyle.gutter)
        let right = min(frame.x(sun.set, width), width - FangStyle.gutter - sizes[1].width)
        // In sehr langen Sprachen und kurzen Nächten rückt das rechte Wort nur so weit, wie Platz ist.
        for (word, x, size) in [(words[0], left, sizes[0]), (words[1], max(right, left + sizes[0].width + 8), sizes[1])] {
            let place = CGRect(x: x, y: y - size.height / 2, width: size.width, height: size.height)
            context.fill(Path(place.insetBy(dx: -3, dy: 0)), with: .color(FangStyle.paper))
            context.draw(word, in: place)
        }
    }

    /// Je Fang ein Punkt mit hellem Rand, so bleiben auch dicht beieinander liegende zählbar.
    private func drawDots(_ context: inout GraphicsContext, width: CGFloat, _ frame: Frame) {
        for (index, lane) in lanes.enumerated() {
            let y = middle(index, frame)
            var last: (x: CGFloat, lift: CGFloat)?
            for hour in lane.hours {
                let x = frame.x(hour, width)
                // Fast gleichzeitige Fänge rücken in der Höhe auseinander, die Uhrzeit bleibt genau.
                var lift: CGFloat = 0
                if let near = last, x - near.x < Self.dot * 1.6 { lift = near.lift < 0 ? Self.dot * 1.2 : -Self.dot * 1.2 }
                last = (x, lift)
                let y = y + lift
                for (radius, color) in [(Self.dot + 1.5, FangStyle.paper), (Self.dot, FangStyle.ink)] {
                    context.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)), with: .color(color))
                }
            }
        }
    }

    /// Jetzt: eine Linie vom Lineal bis unter die Fläche, dort steht das Wort. Bei großer Schrift ist die Tabelle länger als das Bild, dann
    /// steht das Wort oben über den Stunden und ein kurzer Strich führt zum Lineal.
    private func drawNow(_ context: inout GraphicsContext, at x: CGFloat, width: CGFloat, top: CGFloat, ground: CGFloat, _ frame: Frame) {
        var line = Path()
        let word = frame.isLarge ? 12 : ground + 13 + Self.caption * CGFloat(frame.captions - 1)
        if let strip = frame.strip {
            // Nur in den Streifen, nicht durch die Namen.
            for index in lanes.indices {
                line.move(to: CGPoint(x: x, y: middle(index, frame) - strip))
                line.addLine(to: CGPoint(x: x, y: middle(index, frame) + strip))
            }
        } else {
            // Liegt ein Fang fast genau auf „Jetzt“, lässt die Linie seine Zeile frei: Der Punkt bleibt ganz, die Linie läuft darunter weiter.
            let dots = lanes.enumerated().filter { $0.element.hours.contains { abs(frame.x($0, width) - x) < Self.dot + 6 } }
            let gaps = BiteLanes.pieces(from: top, to: word - 10, around: dots.map { middle($0.offset, frame) }, free: Self.dot + 7)
            for piece in gaps {
                line.move(to: CGPoint(x: x, y: piece.lowerBound))
                line.addLine(to: CGPoint(x: x, y: piece.upperBound))
            }
        }
        context.stroke(line, with: .color(FangStyle.ink), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
        if frame.isLarge { context.fill(Path(CGRect(x: x - 1, y: top - 14, width: 2, height: 14)), with: .color(FangStyle.ink)) }
        let label = context.resolve(Text(T("bite.now")).font(.system(size: frame.name, weight: frame.isLarge ? .semibold : .regular)).foregroundColor(FangStyle.ink))
        // Kurz vor und nach Mitternacht bleibt das Wort ganz im Bild.
        let half = label.measure(in: CGSize(width: width, height: 40)).width / 2 + 4
        context.draw(label, at: CGPoint(x: min(max(x, half), max(width - half, half)), y: word))
    }

    static func accessibilityText(_ counts: [Int]) -> String {
        let total = counts.reduce(0, +)
        guard total >= CatchInsights.minimumForBest else { return T("bite.tooFew", total, CatchInsights.minimumForBest) }
        guard let best = CatchInsights.bestWindows(counts, limit: 1).first else { return T("bite.title") }
        return T("bite.clock.a11y", best.startLabel, best.endLabel, best.count)
    }
}

/// Schonzeiten je Art: Name und Schonmaß in einer Zeile, darunter das Jahr als schmale Bahn mit der Schonzeit in Rot und heute als Strich.
struct SeasonBandTable: View {
    let region: FishingRegion
    var targets: [FishSpecies] = []
    var now: Date = FangClock.now

    private var table: RegionTable? { RulesTables.table(for: region, now: now) }

    /// Zeilen: die Zielfische (steht einer nicht in der Tabelle, heißt es dort „nicht geprüft“), sonst die Arten mit Schonzeit nach Name, höchstens `limit`.
    static func species(table: RegionTable?, targets: [FishSpecies], limit: Int = 8) -> [FishSpecies] {
        guard let table else { return [] }
        let chosen = targets.filter { $0 != .other }
        if !chosen.isEmpty { return chosen }
        let withSeason = table.rules.filter { !$0.value.seasons.isEmpty }.map(\.key)
        return Array(withSeason.sorted(by: FishSpecies.byTitle).prefix(limit))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("bite.seasons", region.title))
                .font(FangStyle.font(20, .semibold))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let table {
                let today = SeasonBandMath.middle(MonthDay(date: now))
                MonthInitialsRow(today: today)
                VStack(spacing: 14) {
                    ForEach(Self.species(table: table, targets: targets), id: \.self) { species in
                        row(species: species, rule: table.rule(for: species), proven: table.proof(for: species) != nil,
                            tableHasProofs: table.hasProofs, today: today)
                    }
                }
                .padding(.bottom, 6)
                if hasAreaSeason(table) {
                    Text(T("band.area"))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                }
                Text(SeasonToday.footer(Self.species(table: table, targets: targets), table: table) + "\n" + T("rules.stricter"))
                    .fixedSize(horizontal: false, vertical: true)
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
            } else {
                Text(T("rules.notVerified", region.phrase))
                    .font(FangStyle.text(.subheadline))
                    .foregroundStyle(FangStyle.ink)
            }
        }
    }

    private func hasAreaSeason(_ table: RegionTable) -> Bool {
        Self.species(table: table, targets: targets).contains { species in
            table.rule(for: species)?.seasons.contains { $0.area != nil } ?? false
        }
    }

    /// `rule` = `nil`: Art steht nicht in der Regel-Tabelle.
    /// Marken „nicht bestätigt“ gibt es nur neben belegten Zeilen; ist nichts belegt, sagt es der Satz unter der Tabelle einmal.
    private func row(species: FishSpecies, rule: FishRule?, proven: Bool, tableHasProofs: Bool, today: Double) -> some View {
        let seasons = rule?.seasons ?? []
        let segments = SeasonBandMath.segments(seasons)
        let area = SeasonBandMath.areaSegments(seasons)
        let none = T(proven ? "calendar.noSeason" : "calendar.noSeason.table")
        let empty: String? = rule == nil ? T("plan.status.unknown") : (seasons.isEmpty ? none : nil)
        let marked = !proven && tableHasProofs
        return VStack(alignment: .leading, spacing: 2) {
            FangStack(alignment: .center, spacing: 8) {
                SpeciesName(species: species).layoutPriority(1)
                Spacer(minLength: 0)
                if let size = sizeText(rule, marked: marked) {
                    Text(size)
                        .font(FangStyle.text(.subheadline))
                        .foregroundStyle(FangStyle.sub)
                        .layoutPriority(2)
                }
            }
            SeasonBand(segments: segments, areaSegments: area, today: today, emptyText: empty)
        }
        .foregroundStyle(FangStyle.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibility(species: species, rule: rule, proven: proven, marked: marked))
    }

    /// „Schonmaß 50 cm“; unbelegte Maße neben belegten stehen mit Fragezeichen da. Ohne Maß `nil`.
    private func sizeText(_ rule: FishRule?, marked: Bool) -> String? {
        guard let rule, let min = rule.minSizeCm else { return nil }
        let span = rule.maxSizeCm.map { T("result.range.short", min.whole, $0.whole) } ?? min.whole
        return T("calendar.min", T("unit.cm", span).glued) + (marked ? " ?" : "")
    }

    private func accessibility(species: FishSpecies, rule: FishRule?, proven: Bool, marked: Bool) -> String {
        var parts = [species.title]
        guard let rule else { return species.title + ", " + T("plan.status.unknown") }
        if marked { parts.append(T("plan.status.unproven")) }
        if rule.seasons.isEmpty {
            parts.append(T(proven ? "calendar.noSeason" : "calendar.noSeason.table"))
        } else {
            parts.append(rule.seasons.map { $0.area == nil ? $0.text : T("calendar.areaOnly", $0.text) }.joined(separator: ", "))
        }
        if let min = rule.minSizeCm { parts.append(T("calendar.min", CatchInsights.cm(min))) }
        return parts.joined(separator: ", ")
    }
}

/// Artname einer Schonzeit-Zeile mit der Zeichnung davor (bei großer Schrift nur der Name).
struct SpeciesName: View {
    let species: FishSpecies
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let figure = FishFigure.of(species)
        HStack(spacing: 10) {
            if !typeSize.isAccessibilitySize {
                // Hohe Fische (Brachse, Karpfen) etwas schmaler, damit alle Zeilen gleich hoch bleiben.
                FishView(picture: .drawing(figure), width: min(48, 24 / figure.ratio)).frame(width: 48, height: 24)
            }
            // Alle Namen einer Liste gleich groß: Ein langer bricht um, statt allein zu schrumpfen.
            Text(species.title).font(FangStyle.text(.body, bold: true)).fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Beißzeit je Stunde und beste Zeitfenster (reine Logik, getestet).
extension CatchInsights {
    /// Erst ab so vielen eigenen Fängen nennt die App eine „beste Zeit“; darunter wäre es Zufall.
    static let minimumForBest = 5

    /// Beste Zeitfenster, `nil` bei zu wenigen Fängen.
    static func ownBestWindows(_ catches: [Catch], calendar: Calendar = .current) -> [BiteWindow]? {
        guard catches.count >= minimumForBest else { return nil }
        return bestWindows(hourCounts(catches, calendar: calendar))
    }

    /// Fänge je Stunde (0 bis 23).
    static func hourCounts(_ catches: [Catch], calendar: Calendar = .current) -> [Int] {
        var counts = Array(repeating: 0, count: 24)
        for item in catches {
            let hour = calendar.component(.hour, from: item.date)
            if (0..<24).contains(hour) { counts[hour] += 1 }
        }
        return counts
    }

    /// Zeitfenster von `start` bis `end` Uhr (end kann über Mitternacht gehen, z. B. 22 bis 1).
    struct BiteWindow: Equatable {
        let start: Int
        let end: Int
        let count: Int

        var startLabel: String { String(start % 24) }
        var endLabel: String { end % 24 == 0 ? "24" : String(end % 24) }
    }

    /// Die besten Zeitfenster (je `width` Stunden, auch über Mitternacht), die sich nicht überschneiden; meiste Fänge zuerst,
    /// bei Gleichstand das, das mit einem Fang beginnt, dann das frühere. Nur Fenster mit Fängen.
    static func bestWindows(_ counts: [Int], width: Int = 3, limit: Int = 2) -> [BiteWindow] {
        guard counts.count == 24, width > 0, width < 12, limit > 0 else { return [] }
        let sums = (0..<24).map { start in (0..<width).reduce(0) { $0 + counts[(start + $1) % 24] } }
        let order = (0..<24).sorted { a, b in
            if sums[a] != sums[b] { return sums[a] > sums[b] }
            // Gleich viele: lieber das Fenster, in dessen erster Stunde wirklich etwas gebissen hat.
            if (counts[a] > 0) != (counts[b] > 0) { return counts[a] > 0 }
            return a < b
        }
        var picked: [BiteWindow] = []
        for start in order where sums[start] > 0 {
            if picked.count >= limit { break }
            let overlaps = picked.contains { other in
                let distance = abs(other.start - start)
                return min(distance, 24 - distance) < width
            }
            if !overlaps { picked.append(BiteWindow(start: start, end: start + width, count: sums[start])) }
        }
        return picked
    }
}
