import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Beißzeit“: zuerst die eigene beste Zeit groß, darunter der Tag als Band von 0 bis 24 Uhr mit den eigenen Fischen zu ihrer
/// Stunde, dann die Schonzeiten der Zielfische. Keine erfundene Vorhersage, nur die eigenen Fänge.
struct BiteView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var now = Date.now
    let onScan: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    FangTitle(text: T("tab.bite"))
                        .padding(.horizontal, FangStyle.gutter)
                        .padding(.bottom, 16)
                    if catches.isEmpty {
                        EmptyWater(title: T("bite.empty.title"), message: T("bite.empty.body"),
                                   actionTitle: T("scan.button"), action: onScan)
                    } else {
                        ownTimes
                    }
                    VStack(alignment: .leading, spacing: 20) {
                        SeasonBandTable(region: profile.region, targets: profile.targets, now: now)
                        calendarLink
                    }
                    .padding(.horizontal, FangStyle.gutter)
                    .padding(.top, 32)
                }
                .padding(.top, 8)
                .padding(.bottom, FangStyle.dockOverhang + 24)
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
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                if let windows = CatchInsights.ownBestWindows(catches), let best = windows.first {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(T("result.range.short", best.startLabel, best.endLabel))
                            .font(FangStyle.display(72, relativeTo: .largeTitle))
                            .monospacedDigit()
                        Text(T("bite.hour.unit")).font(FangStyle.text(.title3, bold: true))
                    }
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    Text(sentence(windows, best: best))
                        .font(FangStyle.text(.body))
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    Text(T("bite.tooFew", catches.count, CatchInsights.minimumForBest))
                        .font(FangStyle.text(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .foregroundStyle(FangStyle.ink)
            .padding(.horizontal, FangStyle.gutter)
            .accessibilityElement(children: .combine)
            BiteClock(counts: CatchInsights.hourCounts(catches), fish: BiteShoal.fish(catches), now: now)
            VStack(alignment: .leading, spacing: 2) {
                Text(T("bite.legend", CatchTable.timeText(now)))
                Text(T("bite.honest"))
            }
            .font(FangStyle.text(.footnote))
            .foregroundStyle(FangStyle.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, FangStyle.gutter)
        }
    }

    /// „Deine beste Zeit: 3 von 9 Fängen. Danach 16–19 Uhr.“
    private func sentence(_ windows: [CatchInsights.BiteWindow], best: CatchInsights.BiteWindow) -> String {
        let first = T("bite.best", best.count, catches.count)
        guard windows.count > 1 else { return first }
        let next = windows[1]
        let span = T("result.range.short", next.startLabel, next.endLabel) + " " + T("bite.hour.unit")
        return first + " " + T("bite.next", span.glued)
    }

    private var calendarLink: some View {
        NavigationLink {
            SeasonCalendarView(region: profile.region)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("calendar.title")).font(FangStyle.text(.body, bold: true))
                    Text(T("calendar.sub", profile.region.title)).font(FangStyle.text(.footnote)).foregroundStyle(FangStyle.sub)
                }
                Spacer()
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold))
            }
            .foregroundStyle(FangStyle.ink)
            .padding(.vertical, 14)
            .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
            Text(T("bite.basis", catches.count, catches.filter { $0.pressureHPa != nil }.count))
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

/// Fische auf dem Tagesband: Lage in Reihen, damit sich Nachbarn nicht verdecken (reine Logik, getestet).
enum BiteShoal {
    struct Fish: Equatable {
        let hour: Int
        let species: FishSpecies
    }

    /// So viele Reihen passen ins Wasser; darüber zeigt das Bild Balken statt einzelner Fische.
    static let maxRows = 7

    static func fish(_ catches: [Catch], calendar: Calendar = .current) -> [Fish] {
        catches.map { Fish(hour: calendar.component(.hour, from: $0.date), species: $0.fishSpecies) }
            .sorted { $0.hour == $1.hour ? $0.species.rawValue < $1.species.rawValue : $0.hour < $1.hour }
    }

    /// Reihe je Fisch (0 = oben). In einer Reihe liegen Fische mindestens zwei Stunden auseinander. `hours` aufsteigend.
    static func rows(_ hours: [Int]) -> [Int] {
        var last: [Int] = []
        return hours.map { hour -> Int in
            if let free = last.firstIndex(where: { hour - $0 >= 2 }) {
                last[free] = hour
                return free
            }
            last.append(hour)
            return last.count - 1
        }
    }
}

/// Der Tag als Maßband von 0 bis 24 Uhr, darunter das Wasser mit je einem Fisch pro Fang zu seiner Stunde. Die Nacht ist dunkler,
/// die gestrichelte Linie ist jetzt.
struct BiteClock: View {
    /// Fänge je Stunde (24 Werte).
    let counts: [Int]
    let fish: [BiteShoal.Fish]
    var now: Date? = nil

    private static let tape: CGFloat = 40
    private static let rowHeight: CGFloat = 28

    var body: some View {
        let hourValue = now.map { DayLine.position($0) * 24 }
        let rows = BiteShoal.rows(fish.map(\.hour))
        let count = (rows.max() ?? 0) + 1
        let crowded = count > BiteShoal.maxRows
        let water = crowded ? 170 : max(CGFloat(count) * Self.rowHeight + 32, 130)
        let values = counts
        let shoal = fish
        ZStack(alignment: .top) {
            WaterFill().padding(.top, Self.tape)
            Canvas { context, size in
                let inner = size.width - FangStyle.gutter * 2
                let x: (Double) -> CGFloat = { FangStyle.gutter + CGFloat(min(max($0 / 24, 0), 1)) * inner }
                let surface = Self.tape
                // Nacht (etwa 21 bis 6 Uhr)
                let night = GraphicsContext.Shading.color(Color.black.opacity(0.22))
                context.fill(Path(CGRect(x: 0, y: surface, width: x(6), height: size.height - surface)), with: night)
                context.fill(Path(CGRect(x: x(21), y: surface, width: size.width - x(21), height: size.height - surface)), with: night)
                // Stunden auf dem Band
                for hour in 0...24 {
                    let major = hour % 6 == 0
                    let tick: CGFloat = major ? 14 : 8
                    context.fill(Path(CGRect(x: x(Double(hour)) - 0.5, y: surface - tick, width: 1, height: tick)), with: .color(FangStyle.ink))
                    if major {
                        let label = Text(verbatim: String(hour)).font(FangStyle.axis(13)).foregroundColor(FangStyle.ink)
                        context.draw(label, at: CGPoint(x: x(Double(hour)), y: surface - 26))
                    }
                }
                // Fische zu ihrer Stunde, bei sehr vielen Fängen Balken
                if crowded {
                    let most = max(values.max() ?? 1, 1)
                    for hour in 0..<min(values.count, 24) where values[hour] > 0 {
                        let height = (size.height - surface - 24) * CGFloat(values[hour]) / CGFloat(most)
                        let bar = CGRect(x: x(Double(hour)) + 2, y: surface, width: max(inner / 24 - 4, 2), height: max(height, 4))
                        context.fill(Path(roundedRect: bar, cornerRadius: 3), with: .color(FangStyle.fish))
                    }
                } else {
                    let width = min(inner / 24 * 1.8, 34)
                    for (index, item) in shoal.enumerated() {
                        let drawing = FishFigure.of(item.species).drawing
                        let middle = x(Double(item.hour) + 0.5)
                        let y = surface + 16 + Self.rowHeight * (CGFloat(rows[index]) + 0.5)
                        FishPainter.draw(drawing, in: context, mouth: CGPoint(x: middle - width / 2, y: y), width: width)
                    }
                }
                // Jetzt
                if let hourValue {
                    var line = Path()
                    line.move(to: CGPoint(x: x(hourValue), y: surface))
                    line.addLine(to: CGPoint(x: x(hourValue), y: size.height))
                    context.stroke(line, with: .color(FangStyle.onWater), style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                }
            }
        }
        .frame(height: Self.tape + water)
        .accessibilityElement(children: .ignore)
        // Wie im Bild: keine „beste Zeit“ unter fünf Fängen, auch nicht beim Vorlesen.
        .accessibilityLabel(Self.accessibilityText(counts))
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
    var now: Date = .now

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
                .font(FangStyle.display(20, relativeTo: .title3))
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
        let empty: String? = rule == nil ? T("plan.status.unknown") : (seasons.isEmpty ? T(proven ? "calendar.noSeason" : "calendar.noSeason.table") : nil)
        let marked = !proven && tableHasProofs
        return VStack(alignment: .leading, spacing: 2) {
            FangStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(species.title).font(FangStyle.text(.body, bold: true)).wholeWords(species.title)
                Spacer(minLength: 0)
                if let size = sizeText(rule, marked: marked) {
                    Text(size)
                        .font(FangStyle.text(.subheadline))
                        .foregroundStyle(FangStyle.sub)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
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
    /// bei Gleichstand das frühere. Nur Fenster mit Fängen.
    static func bestWindows(_ counts: [Int], width: Int = 3, limit: Int = 2) -> [BiteWindow] {
        guard counts.count == 24, width > 0, width < 12, limit > 0 else { return [] }
        let sums = (0..<24).map { start in (0..<width).reduce(0) { $0 + counts[(start + $1) % 24] } }
        let order = (0..<24).sorted { sums[$0] == sums[$1] ? $0 < $1 : sums[$0] > sums[$1] }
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
