import SwiftUI
import SwiftData
import Charts
import PhotoCore

/// Lüften und Wohnklima: Lüftungsplan mit Erinnerungen, Messwerte vom Hygrometer mit Bewertung.
struct AirView: View {
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(BadgeStore.self) private var badges
    @Environment(ReminderCenter.self) private var reminders
    @Query(sort: \ClimateReading.date, order: .reverse) private var readings: [ClimateReading]
    @AppStorage(AiringLog.activeKey) private var active = false
    @AppStorage(AiringLog.peopleKey) private var people = 2
    @AppStorage(AiringLog.laundryKey) private var laundry = false
    @State private var refresh = 0
    @State private var lastAired: Date?
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .largeTitle) private var nextSize: CGFloat = 44
    @State private var showReading = false
    @State private var showAll = false
    /// Aus dem Fahrplan einer Stelle als Blatt geöffnet: dann mit „Fertig“.
    var closes = false

    private var plan: AiringPlan {
        AiringPlan.make(people: people, laundryInside: laundry, month: TextLanguage.calendar.component(.month, from: .now))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    dayBand
                    airNowCard
                    climateCard
                    planCard
                    whyItWorks
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 6)
                .padding(.bottom, 24)
            }
            .softBottomEdge()
            .statusBarShield()
            .wandBackground()
            .onNewDay { refresh += 1 }
            .toolbar(closes ? .visible : .hidden, for: .navigationBar)
            .toolbar { ToolbarItem(placement: .confirmationAction) { if closes { Button(T("common.done")) { dismiss() } } } }
            .sheet(isPresented: $showReading) {
                ReadingSheet { reading in
                    context.insert(reading)
                    guard context.keep() else { return false }
                    let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
                    Achievements.evaluate(spots: spots, readings: readings.count + 1, badges: badges)
                    return true
                }
                .presentationDetents([.medium, .large])
            }
            .sheet(isPresented: $showAll) { ReadingList() }
            .onChange(of: people) { _, _ in replan() }
            .onChange(of: laundry) { _, _ in replan() }
        }
    }

    // MARK: Lüft-Band des Tages

    /// Titel „Heute 2 von 3 Mal gelüftet“, groß die nächste Lüftzeit, das Tagesband zum Abhaken und ein breiter Knopf „Jetzt gelüftet“.
    /// Die Zeiten stehen nur einmal da: als Band, in den größten Schriften als Liste.
    private var dayBand: some View {
        let _ = refresh
        let done = AiringLog.doneHours().intersection(plan.hours)
        let next = nextOpenSlot(done: done)
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("air.band.title", "\(done.count)", "\(plan.perDay)"))
                .padding(.top, 8)
            if let next { nextTime(next).padding(.top, 12) }
            VStack(alignment: .leading, spacing: 0) {
                if typeSize.isAccessibilitySize {
                    slots(done: done, next: next)
                } else {
                    // Die Marke „jetzt“ wandert mit der Uhr.
                    TimelineView(.everyMinute) { moment in band(done: done, next: next, now: ScreenshotSupport.clock(moment.date)) }
                }
                streakLine
            }
            .padding(.top, 14)
            .padding(.bottom, 16)
            Button {
                guard let next, !AiringLog.isRepeatedTap(last: lastAired, now: .now) else { return }
                lastAired = .now
                toggle(next)
                Haptics.success()
            } label: {
                Text(next == nil ? T("air.band.allDone") : T("air.band.now"))
            }
            .buttonStyle(.chalkPrimary)
            .disabled(next == nil)
        }
    }

    /// Lüftzeit, die „Jetzt gelüftet“ abhakt: die letzte offene bis jetzt, sonst die nächste offene.
    private func nextOpenSlot(done: Set<Int>) -> Int? {
        let hour = Calendar.current.component(.hour, from: ScreenshotSupport.clock())
        let open = plan.hours.filter { !done.contains($0) }
        return open.last(where: { $0 <= hour }) ?? open.first
    }

    /// Der nächste Termin groß: „10:00“ und daneben „Als Nächstes, 5 Min.“
    private func nextTime(_ hour: Int) -> some View {
        AdaptiveRow(spacing: 10) {
            Text(Self.clockText(hour)).font(.system(size: nextSize, weight: .regular)).monospacedDigit().foregroundStyle(Style.ink)
                .fixedSize()
            Text(T("air.next", "\(plan.minutes)")).font(Style.text(17)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private static func clockText(_ hour: Int, _ minute: Int = 0) -> String { String(format: "%d:%02d", hour, minute) }

    /// Tagesband 6 bis 24 Uhr: gefüllt mit Haken = gelüftet, der Kringel liegt um die Zeit, die „Jetzt gelüftet“ abhakt.
    /// Die Uhrzeit von jetzt steht über dem Band, damit sie nie an einem Balken klebt. Antippen hakt eine Zeit ab oder wieder auf.
    private func band(done: Set<Int>, next: Int?, now date: Date) -> some View {
        let clock = Calendar.current.dateComponents([.hour, .minute], from: date)
        let hourNow = clock.hour ?? 0, minuteNow = clock.minute ?? 0
        return GeometryReader { geo in
            let step = max(0, geo.size.width - 14) / 18
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Style.line).frame(height: 1).offset(y: 84)
                if let next {
                    // Nur um den Balken: Die Uhrzeit darunter bleibt frei.
                    HandRing(width: 3, fullness: 2.4).fill(Style.kringel)
                        .frame(width: 40, height: 72)
                        .offset(x: CGFloat(next - 6) * step + 7 - 20, y: 22)
                        .accessibilityHidden(true)
                }
                ForEach(plan.hours, id: \.self) { hour in
                    slotBar(hour, isDone: done.contains(hour), isNext: hour == next)
                        .offset(x: CGFloat(hour - 6) * step + 7 - 24, y: 22)
                }
                if hourNow >= 6 {
                    let middle = (CGFloat(hourNow - 6) + CGFloat(minuteNow) / 60) * step + 7
                    nowMark(Self.clockText(hourNow, minuteNow), at: middle, width: geo.size.width)
                }
            }
        }
        .frame(height: 118)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("air.band.slots", plan.hours.map { Self.clockText($0) }.joined(separator: ", ")))
    }

    /// Ein Balken mit seiner Uhrzeit, 48 pt breit zum Antippen.
    private func slotBar(_ hour: Int, isDone: Bool, isNext: Bool) -> some View {
        Button { toggle(hour); Haptics.tick() } label: {
            VStack(spacing: 14) {
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(isDone ? Style.ink : Style.soft)
                    .overlay {
                        if isDone {
                            Image(systemName: "checkmark").font(.system(size: 8, weight: .bold)).foregroundStyle(Style.paper)
                        } else {
                            RoundedRectangle(cornerRadius: 7, style: .continuous).strokeBorder(Style.mute.opacity(0.35), lineWidth: 1)
                        }
                    }
                    .frame(width: 14, height: 52)
                Text(Self.clockText(hour))
                    .font(Style.label(13, relativeTo: .footnote))
                    // Größer stießen die Uhrzeiten zusammen; die nächste steht groß darüber.
                    .dynamicTypeSize(...DynamicTypeSize.large)
                    .foregroundStyle(isNext ? Style.ink : Style.mute)
                    .fixedSize()
            }
            .padding(.top, 10)
            .frame(width: 48, height: 96, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Self.clockText(hour) + ", " + T(isNext ? "air.next" : "air.slot", "\(plan.minutes)"))
        .accessibilityAddTraits(isDone ? .isSelected : [])
    }

    /// Uhrzeit von jetzt mit kleiner Spitze, die auf das Band zeigt. Am Rand rückt nur die Zahl nach innen.
    private func nowMark(_ text: String, at middle: CGFloat, width: CGFloat) -> some View {
        let textMiddle = min(max(middle, 18), max(18, width - 18))
        return ZStack(alignment: .topLeading) {
            Text(text)
                .font(Style.label(11, relativeTo: .caption)).monospacedDigit()
                .dynamicTypeSize(...DynamicTypeSize.large)
                .foregroundStyle(Style.mute)
                .fixedSize()
                .frame(width: 60)
                .offset(x: textMiddle - 30, y: -2)
            Image(systemName: "arrowtriangle.down.fill")
                .font(.system(size: 6)).foregroundStyle(Style.ink)
                .frame(width: 10, height: 6)
                .offset(x: middle - 5, y: 14)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// „So wirkt es“: drei nummerierte Sätze.
    private var whyItWorks: some View {
        ReportCard(title: T("air.why")) {
            NumberedList(items: [T("air.why.1"), T("air.why.2"), T("air.why.3"), T("air.why.cellar"), T("air.tip.2"), T("air.tip.3")])
        }
    }

    private var planCard: some View {
        ReportCard(title: T("air.plan")) {
            Text(T("air.plan.line", "\(plan.perDay)", "\(plan.minutes)"))
                .font(Style.heading(20, relativeTo: .title3)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("air.plan.sub")).font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
            Hairline()
            Stepper(value: $people, in: 1...8) {
                Text(people == 1 ? T("air.people.one") : T("air.people", "\(people)")).font(Style.text()).foregroundStyle(Style.ink)
            }
            Hairline()
            Toggle(isOn: $laundry) { Text(T("air.laundry")).font(Style.text()).foregroundStyle(Style.ink) }
                .tint(Style.ink)
            Hairline()
            AiringReminderToggle()
        }
    }

    private func toggle(_ hour: Int) {
        AiringLog.toggle(hour: hour, plan: plan)
        refresh += 1
        let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        Achievements.evaluate(spots: spots, readings: readings.count, badges: badges)
    }

    /// Die Lüftzeiten zum Abhaken als Liste, nur in den größten Schriften.
    private func slots(done: Set<Int>, next: Int?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(plan.hours, id: \.self) { hour in
                let isDone = done.contains(hour)
                Button { toggle(hour); Haptics.tick() } label: {
                    HStack(spacing: 12) {
                        Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                            .font(.system(size: 22)).foregroundStyle(isDone ? Style.ink : Style.mute)
                        AdaptiveRow(spacing: 4) {
                            // Alle Uhrzeiten so breit wie „00:00“, damit der Text daneben untereinander steht.
                            Text(verbatim: "00:00").hidden()
                                .overlay(alignment: .leading) { Text(String(format: "%d:00", hour)).fixedSize().foregroundStyle(Style.ink) }
                                .font(Style.text(17, bold: true)).monospacedDigit()
                                .padding(.trailing, 8)
                            Text(T(hour == next ? "air.next" : "air.slot", "\(plan.minutes)")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }
                    }
                    .frame(minHeight: 48)
                    .overlay(alignment: .bottom) { if hour != plan.hours.last { Hairline() } }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isDone ? .isSelected : [])
            }
        }
    }

    @ViewBuilder private var streakLine: some View {
        let streak = Streaks.compute(dates: AiringLog.fullDays()).current
        if streak >= 2 {
            Text(T("air.streak.line", "\(streak)")).font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 8)
        }
    }

    /// „Bringt Lüften jetzt etwas?“ aus dem letzten Innenwert und den Außenwerten.
    private var airNowCard: some View {
        ReportCard(title: T("air.outside.title")) {
            if let latest = readings.first, !Climate.isCurrent(latest.date) {
                Text(T("air.now.old", latest.date.dayAndMonth)).font(Style.text()).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("air.add")) { showReading = true }.buttonStyle(.chalkOutline)
            } else if let latest = readings.first {
                OutsideCheck(insideTemperature: latest.temperature, insideHumidity: latest.humidity)
            } else {
                Text(T("air.now.empty")).font(Style.text()).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Button(T("air.add")) { showReading = true }.buttonStyle(.chalkOutline)
            }
        }
    }

    private var climateCard: some View {
        ReportCard(title: T("air.climate")) {
            if let latest = readings.first {
                let rating = Climate.rating(temperature: latest.temperature, humidity: latest.humidity)
                let dew = Climate.dewPoint(temperature: latest.temperature, humidity: latest.humidity)
                let corner = Climate.surfaceHumidity(temperature: latest.temperature, humidity: latest.humidity)
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(latest.humidity.whole) %").font(theme.heading(.largeTitle)).monospacedDigit()
                    VStack(alignment: .leading) {
                        Text("\(latest.temperature.oneDecimal) °C").font(theme.font(.headline)).monospacedDigit()
                        Text("\(latest.room.title), \(latest.date.shortDay)").font(theme.font(.caption)).foregroundStyle(Style.mute)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                }
                Text(rating.title).font(Style.heading(17)).foregroundStyle(rating.tint)
                Text(rating.detail).font(theme.font(.subheadline)).fixedSize(horizontal: false, vertical: true)
                Divider()
                KeyValueRow(T("air.dew"), value: "\(dew.oneDecimal) °C", systemImage: "drop.degreesign")
                KeyValueRow(T("air.corner"), value: "\(corner.whole) %", systemImage: "thermometer.snowflake")
                Text(corner >= Climate.moldSurfaceHumidity ? T("air.corner.risk") : T("air.corner.ok"))
                    .font(theme.font(.caption)).foregroundStyle(corner >= Climate.moldSurfaceHumidity ? Style.warn : Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("air.limit", Climate.maxRoomHumidity(temperature: latest.temperature), latest.temperature.whole))
                    .font(theme.font(.subheadline, weight: .semibold))
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Text(T("air.climate.empty")).font(theme.font(.subheadline)).foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            let points = chartPoints
            if points.count >= 2 { Hairline(); humidityChart(points) }
            if !readings.isEmpty {
                Button(T("air.add")) { showReading = true }.buttonStyle(.chalkOutline)
                Button { showAll = true } label: { TextLink(text: T("air.readings")) }
                    .buttonStyle(.plain)
            }
        }
    }

    /// Nur Werte aus dem Raum des letzten Messwerts: Bad und Schlafzimmer in einer Linie sähen aus wie ein Auf und Ab.
    private var chartPoints: [ClimateReading] {
        guard let room = readings.first?.roomRaw else { return [] }
        return Array(readings.filter { $0.roomRaw == room }.prefix(14).reversed())
    }

    private func humidityChart(_ points: [ClimateReading]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SmallHeading(text: T("air.chart"))
            Chart {
                RuleMark(y: .value("min", 40))
                    .foregroundStyle(Style.mute.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                RuleMark(y: .value("max", 60))
                    .foregroundStyle(Style.mute.opacity(0.7))
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                ForEach(points) { reading in
                    LineMark(x: .value(T("chart.date"), reading.date), y: .value(T("chart.humidity"), reading.humidity))
                        .foregroundStyle(Style.ink)
                    PointMark(x: .value(T("chart.date"), reading.date), y: .value(T("chart.humidity"), reading.humidity))
                        .foregroundStyle(Style.ink)
                }
            }
            .chartYScale(domain: 20...90)
            .chartYAxisLabel("%")
            .frame(height: 150)
            Text(T("air.chart.sub")).font(theme.font(.caption)).foregroundStyle(Style.mute)
        }
    }

    private func replan() {
        guard active else { return }
        let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let center = reminders
        Task { await center.sync(spots: spots) }
    }
}

/// Alle Messwerte mit Datum und Raum; falsche lassen sich löschen.
private struct ReadingList: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \ClimateReading.date, order: .reverse) private var readings: [ClimateReading]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(readings) { reading in row(reading) }
                }
                .padding(Style.gutter)
            }
            .wandBackground()
            .safeAreaInset(edge: .bottom, spacing: 0) { UndoBar() }
            .navigationTitle(T("air.readings"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } } }
        }
    }

    private func row(_ reading: ClimateReading) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(reading.humidity.whole) %, \(reading.temperature.oneDecimal) °C")
                    .font(Style.heading(17)).foregroundStyle(Style.ink)
                Text("\(reading.room.title), \(reading.date.mediumDay)")
                    .font(Style.text(14, relativeTo: .footnote)).foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Button { delete(reading) } label: {
                Image(systemName: "trash").foregroundStyle(Style.mute).frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("air.readings.delete"))
        }
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) { if reading.id != readings.last?.id { Hairline() } }
    }

    private func delete(_ reading: ClimateReading) {
        withAnimation(Moves.soft) { SpotStore.delete(reading, context: context) }
        if ((try? context.fetchCount(FetchDescriptor<ClimateReading>())) ?? 0) == 0 { dismiss() }
    }
}

/// Schalter „Ans Lüften erinnern“. Er steht nur auf „an“, wenn iOS Mitteilungen erlaubt und die Zeiten wirklich geplant sind.
struct AiringReminderToggle: View {
    @Environment(\.modelContext) private var context
    @Environment(ReminderCenter.self) private var reminders
    @AppStorage(AiringLog.activeKey) private var active = false
    var showsHint = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(isOn: Binding(get: { active && reminders.isAllowed }, set: set)) {
                Text(T("air.reminders")).font(Style.text()).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .tint(Style.ink)
            .disabled(reminders.isDenied)
            if showsHint, reminders.isDenied { ReminderHint() }
        }
    }

    private func set(_ on: Bool) {
        let spots = (try? context.fetch(FetchDescriptor<Spot>())) ?? []
        let center = reminders
        active = on
        Task {
            guard on else { await center.sync(spots: spots); return }
            // Ohne Erlaubnis bleibt der Schalter aus; der Hinweis zeigt den Weg in die Einstellungen.
            if await !center.enable(spots: spots) { active = false }
        }
    }
}

/// Neuer Messwert vom Hygrometer.
struct ReadingSheet: View {
    @Environment(\.theme) private var theme
    @Environment(\.dismiss) private var dismiss
    /// Sagt, ob der Wert wirklich gespeichert ist; sonst bleibt das Blatt offen.
    let onSave: (ClimateReading) -> Bool

    @State private var room: Room = .bedroom
    @State private var humidity: Double = 55
    @State private var temperature: Double = 20

    private var hasChanges: Bool { room != .bedroom || humidity != 55 || temperature != 20 }

    var body: some View {
        NavigationStack {
            Form {
                Picker(T("reading.room"), selection: $room) {
                    ForEach(Room.allCases) { item in Label(item.title, systemImage: item.symbol).tag(item) }
                }
                Section {
                    Stepper(value: $humidity, in: 10...99, step: 1) {
                        KeyValueRow(T("reading.humidity"), value: "\(humidity.whole) %", systemImage: "humidity.fill")
                    }
                    Stepper(value: $temperature, in: 5...35, step: 0.5) {
                        KeyValueRow(T("reading.temperature"), value: "\(temperature.oneDecimal) °C", systemImage: "thermometer.medium")
                    }
                } footer: {
                    let rating = Climate.rating(temperature: temperature, humidity: humidity)
                    Text("\(rating.title): \(rating.detail)")
                }
            }
            .scrollContentBackground(.hidden)
            .wandBackground()
            .interactiveDismissDisabled(hasChanges)
            .navigationTitle(T("reading.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { DraftCancel(hasChanges: hasChanges) }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        guard onSave(ClimateReading(room: room, humidity: humidity, temperature: temperature)) else { return }
                        Haptics.success()
                        dismiss()
                    }
                    .fontWeight(.bold)
                }
            }
        }
    }
}

/// "Bringt Lüften jetzt etwas?" Außenwerte vom Wetterbericht oder Thermometer eintragen; ohne Standort, nur Rechnung.
private struct OutsideCheck: View {
    @Environment(\.theme) private var theme
    let insideTemperature: Double
    let insideHumidity: Double
    @State private var outsideTemperature: Int?
    @State private var outsideHumidity: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T("air.now.inside", insideHumidity.whole, insideTemperature.oneDecimal))
                .font(Style.text(15, relativeTo: .subheadline)).foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            Stepper(value: Binding(get: { outsideTemperature ?? 10 }, set: { outsideTemperature = $0 }), in: -20...40) {
                KeyValueRow(T("air.outside.temp"), value: outsideTemperature.map { "\($0) °C" } ?? "–")
            }
            Stepper(value: Binding(get: { outsideHumidity ?? 70 }, set: { outsideHumidity = $0 }), in: 10...100, step: 5) {
                KeyValueRow(T("air.outside.humidity"), value: outsideHumidity.map { "\($0) %" } ?? "–")
            }
            if let helps = Climate.outsideAnswer(insideTemperature: insideTemperature, insideHumidity: insideHumidity,
                                                 outsideTemperature: outsideTemperature, outsideHumidity: outsideHumidity) {
                Text(helps ? T("air.outside.yes") : T("air.outside.no"))
                    .font(Style.text(16, bold: true))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
