import SwiftUI
import SwiftData
import PhotoCore

/// Reiter „Beißzeit“ (Entwurf v3 Beißzeit, Platz 1): keine erfundene Vorhersage, sondern die Beißzeiten aus den eigenen Fängen
/// als 24-Stunden-Bild (je Kästchen ein Fang), die zwei besten Zeitfenster groß und darunter das Schonzeit-Band des Bundeslands.
struct BiteView: View {
    @Query(sort: \Catch.date, order: .reverse) private var catches: [Catch]
    @State private var now = Date.now
    let onScan: () -> Void

    private var profile: AnglerProfile { AnglerProfile(answers: OnboardingStore.load()) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    FangTitle(text: T("tab.bite"), subtitle: catches.isEmpty ? nil : T("bite.sub", catches.count))
                    if catches.isEmpty {
                        EmptyStateView(systemImage: "clock", title: T("bite.empty.title"), message: T("bite.empty.body"),
                                       actionTitle: T("scan.button"), action: onScan)
                    } else {
                        let hours = CatchInsights.hourCounts(catches)
                        BiteClock(counts: hours, now: now)
                        if let best = CatchInsights.ownBestWindows(catches) {
                            windows(best)
                        } else {
                            Text(T("bite.tooFew", catches.count, CatchInsights.minimumForBest))
                                .font(FangStyle.text(.body))
                                .foregroundStyle(FangStyle.ink)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        DayLine(today: CatchInsights.today(catches, now: now), best: CatchInsights.ownBestWindows(catches)?.first, now: now)
                    }
                    SeasonBandTable(region: profile.region, targets: profile.targets, now: now)
                    if !catches.isEmpty {
                        BiteSection(catches: catches, showsClock: false)
                    }
                    calendarLink
                }
                .padding(.horizontal, FangStyle.gutter)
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

    @ViewBuilder
    private func windows(_ windows: [CatchInsights.BiteWindow]) -> some View {
        if !windows.isEmpty {
            FangStack(alignment: .firstTextBaseline, spacing: 28) {
                ForEach(Array(windows.enumerated()), id: \.offset) { index, window in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("result.range.short", window.startLabel, window.endLabel))
                            .font(FangStyle.display(index == 0 ? 56 : 34, relativeTo: index == 0 ? .largeTitle : .title))
                            .monospacedDigit()
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)
                        Text(index == 0 ? T("bite.window.best", window.count) : T("bite.window.other", window.count))
                            .font(FangStyle.text(.footnote))
                    }
                    .foregroundStyle(FangStyle.ink)
                    .accessibilityElement(children: .combine)
                }
            }
        }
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
            .padding(.vertical, 12)
            .overlay(alignment: .top) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .overlay(alignment: .bottom) { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Beißzeiten nur aus den eigenen Fängen: 24-Stunden-Bild, Monate, Mond, Luftdruck. Im Reiter „Beißzeit“ und in der Statistik.
struct BiteSection: View {
    let catches: [Catch]
    /// Das 24-Stunden-Bild zeigen (im Reiter „Beißzeit“ steht es schon oben).
    var showsClock = true

    var body: some View {
        let times = CatchInsights.biteTimes(catches)
        let months = CatchInsights.biteMonths(catches)
        let maxMonth = max(months.max() ?? 1, 1)
        let best = times.max { $0.count < $1.count }
        let pressure = CatchInsights.bitePressure(catches)
        let initials = SeasonBandMath.monthInitials
        return VStack(alignment: .leading, spacing: 12) {
            if showsClock {
                FangLabel(T("bite.title.24"))
                BiteClock(counts: CatchInsights.hourCounts(catches))
            }
            FangLabel(T("bite.months"))
            HStack(alignment: .bottom, spacing: 3) {
                ForEach(0..<12, id: \.self) { index in
                    VStack(spacing: 3) {
                        Rectangle()
                            .fill(months[index] > 0 ? FangStyle.petrol : FangStyle.hairline)
                            .frame(height: months[index] > 0 ? max(40 * CGFloat(months[index]) / CGFloat(maxMonth), 3) : 1)
                        Text(index < initials.count ? initials[index] : "")
                            .font(FangStyle.axis(12))
                            .foregroundStyle(FangStyle.ink)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 58, alignment: .bottom)
            .accessibilityHidden(true)
            FangLabel(T("bite.moon"))
            FangStack(alignment: .top, spacing: 8) {
                ForEach(CatchInsights.biteMoons(catches)) { entry in
                    VStack(alignment: .leading, spacing: 2) {
                        HStack(spacing: 4) {
                            Image(systemName: entry.phase.symbol).font(.footnote)
                            Text(verbatim: String(entry.count)).font(FangStyle.display(22, relativeTo: .title3)).monospacedDigit()
                        }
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

/// 24-Stunden-Bild: je Fang ein Kästchen über seiner Stunde, Nacht grau hinterlegt, auf Wunsch eine gestrichelte Jetzt-Linie.
struct BiteClock: View {
    /// Fänge je Stunde (24 Werte).
    let counts: [Int]
    var now: Date? = nil

    private var nowHour: Double? {
        guard let now else { return nil }
        let calendar = Calendar.current
        return Double(calendar.component(.hour, from: now)) + Double(calendar.component(.minute, from: now)) / 60
    }

    var body: some View {
        let hourValue = nowHour
        let values = counts
        return VStack(alignment: .leading, spacing: 6) {
            Canvas { context, size in
                let axisY = size.height - 18
                let column = size.width / 24
                let x: (Double) -> CGFloat = { CGFloat($0 / 24) * size.width }
                // Nacht (etwa 21 bis 6 Uhr)
                context.fill(Path(CGRect(x: 0, y: 0, width: x(6), height: axisY)), with: .color(FangStyle.shade))
                context.fill(Path(CGRect(x: x(21), y: 0, width: size.width - x(21), height: axisY)), with: .color(FangStyle.shade))
                // Kästchen
                let maxCount = max(values.max() ?? 1, 1)
                let cell = max(min(column - 1, (axisY - 6) / CGFloat(maxCount)), 1.5)
                let box = max(cell - 1.5, 1)
                for hour in 0..<min(values.count, 24) where values[hour] > 0 {
                    for index in 0..<values[hour] {
                        let bx = x(Double(hour)) + (column - box) / 2
                        let by = axisY - 2 - CGFloat(index + 1) * cell
                        context.fill(Path(CGRect(x: bx, y: by, width: box, height: box)), with: .color(FangStyle.petrol))
                    }
                }
                // Achse mit Stunden
                context.fill(Path(CGRect(x: 0, y: axisY, width: size.width, height: FangStyle.rule)), with: .color(FangStyle.hairline))
                for hour in 0...24 {
                    let hx = min(max(x(Double(hour)), 0.5), size.width - 1)
                    let major = hour % 6 == 0
                    context.fill(Path(CGRect(x: hx - 0.5, y: axisY, width: 1, height: major ? 7 : 4)), with: .color(FangStyle.ink))
                    if major {
                        context.draw(Text(verbatim: String(hour)).font(FangStyle.axis(12)).foregroundColor(FangStyle.ink),
                                     at: CGPoint(x: min(max(hx, 6), size.width - 8), y: axisY + 13))
                    }
                }
                // Jetzt
                if let hourValue {
                    var line = Path()
                    line.move(to: CGPoint(x: x(hourValue), y: 0))
                    line.addLine(to: CGPoint(x: x(hourValue), y: axisY))
                    context.stroke(line, with: .color(FangStyle.ink), style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                }
            }
            .frame(height: 140)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityText)
            legend
        }
    }

    private var legend: some View {
        FangStack(spacing: 14) {
            HStack(spacing: 5) {
                Rectangle().fill(FangStyle.shade).frame(width: 14, height: 10)
                Text(T("bite.legend.night"))
            }
            if let now {
                HStack(spacing: 5) {
                    Rectangle().fill(FangStyle.ink).frame(width: 2, height: 12)
                    Text(T("bite.legend.now", CatchTable.timeText(now)))
                }
            }
            HStack(spacing: 5) {
                Rectangle().fill(FangStyle.petrol).frame(width: 7, height: 7)
                Text(T("bite.legend.box"))
            }
        }
        .font(FangStyle.text(.footnote))
        .foregroundStyle(FangStyle.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .accessibilityHidden(true)
    }

    private var accessibilityText: String {
        // Wie im Bild: keine „beste Zeit“ unter fünf Fängen, auch nicht beim Vorlesen.
        Self.accessibilityText(counts)
    }

    static func accessibilityText(_ counts: [Int]) -> String {
        let total = counts.reduce(0, +)
        guard total >= CatchInsights.minimumForBest else { return T("bite.tooFew", total, CatchInsights.minimumForBest) }
        guard let best = CatchInsights.bestWindows(counts, limit: 1).first else { return T("bite.title") }
        return T("bite.clock.a11y", best.startLabel, best.endLabel, best.count)
    }
}

/// Schonzeit-Band je Art (Markenzeichen 4): 12 Monate, Schonzeit schraffiert, eine durchgehende Heute-Linie, rechts das Schonmaß.
struct SeasonBandTable: View {
    let region: FishingRegion
    var targets: [FishSpecies] = []
    var now: Date = .now

    static let nameWidth: CGFloat = 100
    static let sizeWidth: CGFloat = 42
    static let spacing: CGFloat = 8

    @Environment(\.dynamicTypeSize) private var typeSize
    /// Sehr große Schrift: Der Name steht über dem Band statt daneben.
    private var stacked: Bool { typeSize.isAccessibilitySize }
    /// Breite links vom Band.
    private var lead: CGFloat { stacked ? 0 : Self.nameWidth + Self.spacing }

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
            FangLabel(T("bite.seasons", region.title))
            if let table {
                let today = SeasonBandMath.middle(MonthDay(date: now))
                HStack(spacing: Self.spacing) {
                    if !stacked { Color.clear.frame(width: Self.nameWidth, height: 1) }
                    MonthInitialsRow()
                    Text(T("bite.seasons.size"))
                        .font(FangStyle.axis(12))
                        .foregroundStyle(FangStyle.ink)
                        .frame(width: Self.sizeWidth, alignment: .trailing)
                }
                VStack(spacing: 6) {
                    ForEach(Self.species(table: table, targets: targets), id: \.self) { species in
                        row(species: species, rule: table.rule(for: species), proven: table.proof(for: species) != nil,
                            tableHasProofs: table.hasProofs)
                    }
                }
                .padding(.vertical, 4)
                .overlay {
                    GeometryReader { geo in
                        let band = max(geo.size.width - lead - Self.sizeWidth - Self.spacing, 1)
                        Rectangle()
                            .fill(FangStyle.petrol)
                            .frame(width: FangStyle.rule, height: geo.size.height)
                            .position(x: lead + band * CGFloat(today / 12), y: geo.size.height / 2)
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                }
                GeometryReader { geo in
                    let band = max(geo.size.width - lead - Self.sizeWidth - Self.spacing, 1)
                    let x = lead + band * CGFloat(today / 12)
                    Text(T("bite.seasons.today", now.formatted(.dateTime.day().month(.defaultDigits).locale(FangLanguage.locale))))
                        .font(FangStyle.axis(12))
                        .foregroundStyle(FangStyle.ink)
                        .fixedSize()
                        .position(x: min(max(x, 40), geo.size.width - 40), y: 8)
                }
                .frame(height: 16)
                .accessibilityHidden(true)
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
    private func row(species: FishSpecies, rule: FishRule?, proven: Bool, tableHasProofs: Bool) -> some View {
        let seasons = rule?.seasons ?? []
        let segments = SeasonBandMath.segments(seasons)
        let area = SeasonBandMath.areaSegments(seasons)
        let empty: String? = rule == nil ? T("plan.status.unknown") : (seasons.isEmpty ? T(proven ? "calendar.noSeason" : "calendar.noSeason.table") : nil)
        let name = Text(species.title).font(FangStyle.text(.subheadline, bold: true)).lineLimit(1).minimumScaleFactor(0.6)
        return VStack(alignment: .leading, spacing: 4) {
          if stacked { name.padding(.top, 6) }
          HStack(spacing: Self.spacing) {
            if !stacked { name.frame(width: Self.nameWidth, alignment: .leading) }
            SeasonBand(segments: segments, areaSegments: area, height: 24, emptyText: empty)
            Text(sizeText(rule, marked: !proven && tableHasProofs))
                .font(FangStyle.display(17, relativeTo: .body))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(width: Self.sizeWidth, alignment: .trailing)
          }
        }
        .foregroundStyle(FangStyle.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibility(species: species, rule: rule, proven: proven, marked: !proven && tableHasProofs))
    }

    /// Unbelegte Maße neben belegten stehen mit Fragezeichen da.
    private func sizeText(_ rule: FishRule?, marked: Bool) -> String {
        guard let rule else { return "?" }
        let mark = marked ? "?" : ""
        guard let min = rule.minSizeCm else { return marked ? "?" : "–" }
        if let max = rule.maxSizeCm { return T("result.range.short", min.whole, max.whole) + mark }
        return min.whole + mark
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
