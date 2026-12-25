import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Beißzeit“: zuerst die eigene beste Zeit groß, darunter der Tag von 0 bis 24 Uhr mit jedem eigenen Fisch zu seiner Uhrzeit,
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
                    FangTitle(text: T("tab.bite"), size: 22)
                        .padding(.horizontal, FangStyle.gutter)
                    if catches.isEmpty {
                        EmptyTape(title: T("bite.empty.title"), message: T("bite.empty.body"),
                                  actionTitle: T("scan.button"), action: onScan)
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
            BiteClock(counts: CatchInsights.hourCounts(catches), fish: BiteShoal.fish(catches), best: windows.first, now: now, sun: sun)
                .padding(.top, 16)
            Text(T("bite.legend") + " " + T("bite.honest"))
                .font(FangStyle.font(13))
                .foregroundStyle(FangStyle.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, FangStyle.gutter)
                .padding(.top, 8)
        }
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
        let best = times.max { $0.count < $1.count }
        let pressure = CatchInsights.bitePressure(catches)
        let initials = SeasonBandMath.monthInitials
        return VStack(alignment: .leading, spacing: 12) {
            FangLabel(T("bite.months"), ruled: true)
            HStack(alignment: .bottom, spacing: 5) {
                ForEach(0..<12, id: \.self) { index in
                    VStack(spacing: 3) {
                        RoundedRectangle(cornerRadius: 3, style: .continuous)
                            .fill(months[index] > 0 ? FangStyle.petrol : FangStyle.hairline)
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
            if let top = pressure.max(by: { $0.count < $1.count }), pressure.map(\.count).reduce(0, +) >= CatchInsights.minimumForBest {
                Text(T("bite.pressure", top.band.title))
                    .font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.ink)
            }
            if let best, best.count > 0, catches.count >= CatchInsights.minimumForBest {
                Text(T("bite.insight", best.part.title))
                    .font(FangStyle.text(.footnote, bold: true)).foregroundStyle(FangStyle.ink)
            }
        }
    }
}

/// Fische auf dem Tageslineal: Lage in Reihen, damit sich Nachbarn nicht verdecken (reine Logik, getestet).
enum BiteShoal {
    struct Fish: Equatable {
        /// Uhrzeit in Stunden, z. B. 9,2 für 9:12 Uhr.
        let hour: Double
        let species: FishSpecies
    }

    /// So viele Reihen zeigt das Bild; darüber stehen Balken statt einzelner Fische.
    static let maxRows = 7
    /// So breit ist ein Fisch auf dem Lineal, in Stunden, mit etwas Luft.
    static let gap = 1.84
    /// So weit darf ein Fisch in den Seitenrand ragen, in Stunden.
    static let margin = 1.2

    /// Platz eines Fischs: Sein Strich steht genau auf der Uhrzeit, der Fisch hängt rechts oder links daran.
    struct Place: Equatable {
        /// 0 = oben.
        let row: Int
        let onLeft: Bool
    }

    /// Seite des Strichs: rechts, außer dort liefe die Linie „jetzt“ durch den Fisch oder er ragte über den Bildrand.
    static func onLeft(_ hour: Double, now: Double?) -> Bool {
        func fits(_ start: Double) -> Bool {
            let end = start + gap
            guard start >= -margin, end <= 24 + margin else { return false }
            guard let now else { return true }
            return now <= start || now >= end
        }
        if fits(hour) { return false }
        return fits(hour - gap) || hour + gap > 24 + margin
    }

    /// Plätze, auf denen sich Nachbarn nicht verdecken. `hours` aufsteigend.
    static func places(_ hours: [Double], now: Double? = nil) -> [Place] {
        var ends: [Double] = []
        return hours.map { hour -> Place in
            let left = onLeft(hour, now: now)
            let start = left ? hour - gap : hour
            if let free = ends.firstIndex(where: { start >= $0 }) {
                ends[free] = start + gap
                return Place(row: free, onLeft: left)
            }
            ends.append(start + gap)
            return Place(row: ends.count - 1, onLeft: left)
        }
    }

    static func fish(_ catches: [Catch], calendar: Calendar = .current) -> [Fish] {
        catches.map { Fish(hour: DayLine.position($0.date, calendar: calendar) * 24, species: $0.fishSpecies) }
            .sorted { $0.hour == $1.hour ? $0.species.rawValue < $1.species.rawValue : $0.hour < $1.hour }
    }

    /// Stunden des Fensters auf dem Lineal, über Mitternacht zwei Teile.
    static func spans(_ window: CatchInsights.BiteWindow?) -> [ClosedRange<Double>] {
        guard let window else { return [] }
        let start = Double(window.start), end = Double(window.end)
        return end <= 24 ? [start...end] : [start...24, 0...(end - 24)]
    }
}

/// Der Tag als Lineal von 0 bis 24 Uhr, darunter je Fang ein Fisch zu seiner Uhrzeit. Grau ist Nacht (Sonnenauf- und -untergang auf dem
/// iPhone gerechnet), getönt die beste eigene Zeit, die gestrichelte Linie ist jetzt. Der Strich am Fisch ist seine genaue Uhrzeit.
struct BiteClock: View {
    /// Fänge je Stunde (24 Werte).
    let counts: [Int]
    let fish: [BiteShoal.Fish]
    var best: CatchInsights.BiteWindow? = nil
    var now: Date = FangClock.now
    var sun: (rise: Double, set: Double)? = nil

    private static let scale: CGFloat = 32
    private static let row: CGFloat = 24
    private static let fishWidth: CGFloat = 26
    /// Luft zwischen Lineal, Fischen und Unterkante der Fläche.
    private static let air: CGFloat = 8
    /// Zwei Zeilen unter der Fläche: „Jetzt“, darunter die Sonnenzeiten. Auf dem Grund, damit keine Schrift über eine Farbkante läuft.
    private static let captions: CGFloat = 42

    private var nowHour: Double { DayLine.position(now) * 24 }

    var body: some View {
        let places = BiteShoal.places(fish.map(\.hour), now: nowHour)
        let lanes = (places.map(\.row).max() ?? 0) + 1
        let crowded = lanes > BiteShoal.maxRows
        let height = Self.scale + Self.air * 2 + CGFloat(crowded ? 5 : max(lanes, 3)) * Self.row + Self.captions
        GeometryReader { geo in
            let copy = self
            ZStack(alignment: .topLeading) {
                Canvas { context, size in copy.draw(&context, size, bars: crowded, places: places) }
                if !crowded {
                    ForEach(Array(fish.enumerated()), id: \.offset) { index, item in
                        swimmer(item, at: places[index], width: geo.size.width)
                    }
                }
            }
        }
        .frame(height: height)
        .accessibilityElement(children: .ignore)
        // Wie im Bild: keine „beste Zeit“ unter fünf Fängen, auch nicht beim Vorlesen.
        .accessibilityLabel(Self.accessibilityText(counts))
    }

    private func x(_ hour: Double, _ width: CGFloat) -> CGFloat {
        FangStyle.gutter + CGFloat(min(max(hour / 24, 0), 1)) * (width - FangStyle.gutter * 2)
    }

    private func swimmer(_ item: BiteShoal.Fish, at place: BiteShoal.Place, width: CGFloat) -> some View {
        let inBest = BiteShoal.spans(best).contains { $0.contains(item.hour) }
        let mark = x(item.hour, width)
        return FishView(picture: .drawing(.of(item.species)), width: Self.fishWidth)
            .frame(width: Self.fishWidth, height: Self.row)
            .opacity(inBest || best == nil ? 1 : 0.7)
            .offset(x: place.onLeft ? mark - 2 - Self.fishWidth : mark + 2, y: Self.scale + Self.air + CGFloat(place.row) * Self.row)
    }

    private func draw(_ context: inout GraphicsContext, _ size: CGSize, bars: Bool, places: [BiteShoal.Place]) {
        let width = size.width
        let top = Self.scale
        let ground = size.height - Self.captions
        let deep = ground - top
        if let sun {
            let shade = GraphicsContext.Shading.color(FangStyle.shade)
            context.fill(Path(CGRect(x: 0, y: top, width: x(sun.rise, width), height: deep)), with: shade)
            context.fill(Path(CGRect(x: x(sun.set, width), y: top, width: width - x(sun.set, width), height: deep)), with: shade)
        }
        let spans = BiteShoal.spans(best)
        for span in spans {
            let rect = CGRect(x: x(span.lowerBound, width), y: top, width: x(span.upperBound, width) - x(span.lowerBound, width), height: deep)
            context.fill(Path(rect), with: .color(FangStyle.petrolSoft))
        }
        for hour in 0...24 {
            let major = hour % 6 == 0
            let tick: CGFloat = major ? 12 : 6
            context.fill(Path(CGRect(x: x(Double(hour), width) - 0.5, y: top - tick, width: 1, height: tick)), with: .color(FangStyle.tick))
            if major { context.draw(small(String(hour)), at: CGPoint(x: x(Double(hour), width), y: 8)) }
        }
        for span in spans {
            let rect = CGRect(x: x(span.lowerBound, width), y: top - 4, width: x(span.upperBound, width) - x(span.lowerBound, width), height: 4)
            context.fill(Path(rect), with: .color(FangStyle.petrol))
        }
        drawNow(&context, width: width, top: top, ground: ground)
        if bars {
            drawBars(&context, width: width, room: deep - Self.air)
        } else {
            drawMarks(&context, width: width, places: places)
        }
        if let sun {
            let y = ground + 31
            context.draw(small(sunText(T("sun.rise"), sun.rise)), at: CGPoint(x: x(0, width), y: y), anchor: .leading)
            context.draw(small(sunText(T("sun.set"), sun.set)), at: CGPoint(x: x(24, width), y: y), anchor: .trailing)
        }
    }

    /// Jetzt: eine Linie vom Lineal bis unter die Fläche, dort steht das Wort. Die Fische weichen ihr aus (`BiteShoal.onLeft`).
    private func drawNow(_ context: inout GraphicsContext, width: CGFloat, top: CGFloat, ground: CGFloat) {
        let position = x(nowHour, width)
        context.fill(Path(CGRect(x: position - 1, y: top - 12, width: 2, height: 12)), with: .color(FangStyle.ink))
        var line = Path()
        line.move(to: CGPoint(x: position, y: top))
        line.addLine(to: CGPoint(x: position, y: ground + 3))
        context.stroke(line, with: .color(FangStyle.ink), style: StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
        let label = context.resolve(Text(T("bite.now")).font(.system(size: 13)).foregroundColor(FangStyle.ink))
        // Kurz vor und nach Mitternacht bleibt das Wort ganz im Bild.
        let half = label.measure(in: CGSize(width: width, height: 40)).width / 2 + 4
        context.draw(label, at: CGPoint(x: min(max(position, half), max(width - half, half)), y: ground + 13))
    }

    /// Je Fang ein Strich genau auf seiner Uhrzeit, daran hängt der Fisch.
    private func drawMarks(_ context: inout GraphicsContext, width: CGFloat, places: [BiteShoal.Place]) {
        for (item, place) in zip(fish, places) {
            let y = Self.scale + Self.air + CGFloat(place.row) * Self.row + 3
            context.fill(Path(CGRect(x: x(item.hour, width) - 0.75, y: y, width: 1.5, height: Self.row - 6)), with: .color(FangStyle.ink))
        }
    }

    /// „Sonnenaufgang 05:13“
    private func sunText(_ word: String, _ hour: Double) -> String {
        word + " " + SunTimes.label(hour, on: now)
    }

    private func drawBars(_ context: inout GraphicsContext, width: CGFloat, room: CGFloat) {
        let most = max(counts.max() ?? 1, 1)
        let step = (width - FangStyle.gutter * 2) / 24
        for hour in 0..<min(counts.count, 24) where counts[hour] > 0 {
            let height = max(room * CGFloat(counts[hour]) / CGFloat(most), 4)
            let bar = CGRect(x: x(Double(hour), width) + 2, y: Self.scale, width: max(step - 4, 2), height: height)
            context.fill(Path(roundedRect: bar, cornerRadius: 3), with: .color(FangStyle.petrol))
        }
    }

    private func small(_ text: String) -> Text {
        Text(text).font(.system(size: 13).monospacedDigit()).foregroundColor(FangStyle.sub)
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
                MonthInitialsRow()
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
